using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;

using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Newtonsoft.Json;

using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;

using EwayBillUtility.Core.Abstractions;
using EwayBillUtility.Core.Models;

namespace LogisticsCoreApi.ExternalDataServices
{
    /*
     * CN Entry's E-Way Bill auto-fill.
     *
     * Calls the very same IEwayBillService.GetEwayBill that
     * ExternalAPI.GetEwayBill exposes, resolved straight off the request's
     * service provider. No HTTP hop back into our own process, so there is no
     * second access-key check, no endpoint URL to configure per environment and
     * no extra socket per keystroke.
     *
     * The portal answers in free text - a consignor is a GSTIN and a trade name,
     * an item is a product name. lgt_sp_ResolveEwayBillEntities matches those
     * against tbl_bus_cust / TBL_APP_LIST_ELM, creating any party that is still
     * unknown, so the screen only ever receives resolved Code/Text references.
     */
    public static class EwayBillLookup
    {
        public static ApiOutputWrap Get_EwayBillData(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            oApiOutput.DataOutPackets = oRetValue;

            try
            {
                string sEwayBillNo = readPacket(oPostData, "EwayBillNo").Trim();
                string sTarget = readPacket(oPostData, "Target");   // "head" or "detail", echoed back to the page
                string sGstin = readPacket(oPostData, "Gstin").Trim();

                if (string.IsNullOrEmpty(sEwayBillNo))
                {
                    return fail(oApiOutput, "Enter an E-Way Bill number.");
                }

                LogisticSessionData oSession = oPostData.LogisticSessionData;
                int nBusAccRowId = toInt(oSession?.LoginAccount?.Code);
                int nLoginBranchRowId = toInt(oSession?.LoginBranch?.Code);

                if (nBusAccRowId <= 0)
                {
                    return fail(oApiOutput, "No business account on the session; sign in again.");
                }

                IEwayBillService? oEwayBillService = oHttpContext?.RequestServices?.GetService<IEwayBillService>();
                if (oEwayBillService == null)
                {
                    return fail(oApiOutput, "The E-Way Bill service is not registered on this API.");
                }

                IConfiguration? oConfiguration = oHttpContext?.RequestServices?.GetService<IConfiguration>();

                /* The GSTIN is the transporter's own, and it is what picks the
                   provider account and auth token - the utility exposes no
                   operation that takes only an E-Way Bill number.

                   More than one candidate is tried because a branch's state can be
                   mapped to a GSTIN that was never provisioned with the provider;
                   that one fails at the encryption step ("Unable to encrypt data
                   using configured provider public key") while the company default
                   works fine. Trying the branch first keeps per-state billing
                   correct where it is set up, without a missing key taking the
                   screen down. */
                List<string> aGstinCandidates = buildGstinCandidates(sGstin, nLoginBranchRowId, oConfiguration);
                if (aGstinCandidates.Count == 0)
                {
                    return fail(oApiOutput,
                        "No E-Way Bill GSTIN is configured. Map this branch's state in TBL_STATEWISEUSERDATA, "
                        + "or set EwayBillUtility:DefaultGstin in appsettings.json.");
                }

                /* Provider and company come from the same EwayBillUtility section the
                   utility itself binds, so there is one block to edit rather than
                   loose keys at the root. Empty is fine - the utility falls back to
                   its own DefaultProviderCode. */
                string sCompanyCode = setting(oConfiguration, "CompanyCode", "EwayBillCompanyCode");
                string sProviderCode = setting(oConfiguration, "DefaultProviderCode", "EwayBillProviderCode");

                EwayBillResponse<EwayBillDetails>? oResponse = null;
                string sLastError = "";
                string sUsedGstin = "";

                foreach (string sCandidate in aGstinCandidates)
                {
                    EwayBillRequestContext oContext =
                        EwayBillApiService.createRequestContext(sCandidate, null, sCompanyCode, sProviderCode);
                    oContext.RequestedBy = "CNEntry";

                    try
                    {
                        oResponse = oEwayBillService.GetEwayBill(
                            new GetEwayBillRequest { EwayBillNo = sEwayBillNo }, oContext);
                    }
                    catch (Exception oProviderException)
                    {
                        /* A misconfigured provider account throws rather than
                           answering, so the next candidate still gets a turn. */
                        ApiLogService.writeExceptionApiLog(
                            "E-Way Bill provider call failed for GSTIN " + sCandidate, oProviderException);
                        sLastError = oProviderException.Message;
                        oResponse = null;
                        continue;
                    }

                    if (oResponse != null && oResponse.IsSuccess)
                    {
                        sUsedGstin = sCandidate;
                        break;
                    }

                    sLastError = firstNonEmpty(oResponse?.ErrorMessage, oResponse?.StatusDescription, sLastError);
                    oResponse = null;
                }

                if (oResponse == null || !oResponse.IsSuccess)
                {
                    return fail(oApiOutput, string.IsNullOrWhiteSpace(sLastError)
                        ? "E-Way Bill " + sEwayBillNo + " could not be fetched."
                        : sLastError);
                }

                if (oResponse.Data == null)
                {
                    return fail(oApiOutput, "E-Way Bill " + sEwayBillNo + " returned no details.");
                }

                ApiLogService.writeApiLog(LogType.Debug, "Get_EwayBillData",
                    "Fetched E-Way Bill " + sEwayBillNo + " using GSTIN " + sUsedGstin);

                string sDetailsJson = toResolverJson(oResponse.Data);

                Dictionary<string, object?> oHead = new Dictionary<string, object?>();
                List<Dictionary<string, object?>> aItems = new List<Dictionary<string, object?>>();

                resolveEntities(sDetailsJson, nBusAccRowId, nLoginBranchRowId, oHead, aItems);

                if (oHead.Count == 0)
                {
                    return fail(oApiOutput, "E-Way Bill " + sEwayBillNo + " could not be matched to any party.");
                }

                oRetValue.Add("Target", sTarget);
                oRetValue.Add("EwayBillHead", JsonConvert.SerializeObject(oHead));
                oRetValue.Add("EwayBillItems", JsonConvert.SerializeObject(aItems));
                oApiOutput.Result = 1;
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in Get_EwayBillData()", oException);
                return fail(oApiOutput, "Could not read the E-Way Bill. " + oException.Message);
            }

            return oApiOutput;
        }

        /*
         * Three ways to find the transporter GSTIN, most specific first:
         *   1. the branch's own state, via TBL_STATEWISEUSERDATA
         *   2. EwayBillUtility:DefaultGstin in appsettings.json
         *   3. the only GSTIN in TBL_STATEWISEUSERDATA, when there is exactly one
         *
         * Step 3 exists because a single-state operator has one company GSTIN and
         * no reason to maintain a branch mapping; it deliberately refuses to guess
         * once a second GSTIN is on file.
         */
        /*
         * Builds the exact JSON shape lgt_sp_ResolveEwayBillEntities reads.
         *
         * Serializing EwayBillDetails directly does not work: its properties carry
         * the provider's own wire names via [JsonProperty], so the output is
         * camelCase portal vocabulary rather than the C# property names, and every
         * OPENJSON path in the SP misses. Writing the payload out by hand pins the
         * contract between this method and the SP, and the compiler checks each
         * property actually exists.
         */
        private static string toResolverJson(EwayBillDetails oDetails)
        {
            // The header carries no vehicle; it lives on the last vehicle leg.
            EwayBillVehicleDetails? oLastLeg = (oDetails.VehicleListDetails ?? new List<EwayBillVehicleDetails>())
                .LastOrDefault(oLeg => !string.IsNullOrWhiteSpace(oLeg.VehicleNo));

            var oPayload = new
            {
                // EwbNo, not EwayBillNo - the model names it after the portal field.
                EwayBillNo = asText(oDetails.EwbNo),
                EwayBillDate = asDate(oDetails.EwayBillDate),
                ValidUpto = asDate(oDetails.ValidUpto),
                DocNo = asText(oDetails.DocNo),
                DocDate = asDate(oDetails.DocDate),
                TotInvValue = asNumber(oDetails.TotInvValue),

                FromGstin = asText(oDetails.FromGstin),
                FromTrdName = asText(oDetails.FromTrdName),
                FromAddr1 = asText(oDetails.FromAddr1),
                FromAddr2 = asText(oDetails.FromAddr2),
                FromPlace = asText(oDetails.FromPlace),
                FromPincode = asText(oDetails.FromPincode),

                ToGstin = asText(oDetails.ToGstin),
                ToTrdName = asText(oDetails.ToTrdName),
                ToAddr1 = asText(oDetails.ToAddr1),
                ToAddr2 = asText(oDetails.ToAddr2),
                ToPlace = asText(oDetails.ToPlace),
                ToPincode = asText(oDetails.ToPincode),

                TransporterId = asText(oDetails.TransporterId),
                TransporterName = asText(oDetails.TransporterName),
                VehicleNo = asText(oLastLeg?.VehicleNo),
                Status = asText(oDetails.Status),

                ItemList = (oDetails.ItemList ?? new List<EwayBillItemDetails>())
                    .Select((oItem, nIndex) => new
                    {
                        // The portal does not number the lines; position is the order.
                        ItemNo = nIndex + 1,
                        ProductName = asText(oItem.ProductName),
                        ProductDesc = asText(oItem.ProductDesc),
                        HsnCode = asText(oItem.HsnCode),
                        Quantity = asNumber(oItem.Quantity),
                        QtyUnit = asText(oItem.QtyUnit),
                        TaxableAmount = asNumber(oItem.TaxableAmount)
                    })
                    .ToList()
            };

            return JsonConvert.SerializeObject(oPayload);
        }

        /*
         * The portal hands every field over as a string, and its dates are not all
         * in one shape - ValidUpto arrives ISO-like while EwayBillDate and DocDate
         * come day-first, which try_convert(datetime2, ...) rejected outright and
         * turned into nulls. Normalising to ISO here means the SP reads them the
         * same way whatever the server's locale is.
         */
        private static readonly string[] aDateFormats =
        {
            "dd/MM/yyyy hh:mm:ss tt", "dd/MM/yyyy HH:mm:ss", "dd/MM/yyyy HH:mm", "dd/MM/yyyy",
            "dd-MM-yyyy hh:mm:ss tt", "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy HH:mm", "dd-MM-yyyy",
            "yyyy-MM-dd HH:mm:ss", "yyyy-MM-ddTHH:mm:ss", "yyyy-MM-dd"
        };

        private static string asDate(string? sValue)
        {
            string sRaw = (sValue ?? "").Trim();
            if (sRaw.Length == 0) { return ""; }

            if (DateTime.TryParseExact(sRaw, aDateFormats,
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out DateTime oExact))
            {
                return oExact.ToString("yyyy-MM-ddTHH:mm:ss");
            }

            if (DateTime.TryParse(sRaw, System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out DateTime oLoose))
            {
                return oLoose.ToString("yyyy-MM-ddTHH:mm:ss");
            }

            // Unrecognised: hand it over as-is rather than dropping it, and let the
            // SP's try_convert decide.
            return sRaw;
        }

        private static string asText(object? oValue)
        {
            if (oValue == null) { return ""; }
            if (oValue is DateTime oDate) { return oDate.ToString("yyyy-MM-ddTHH:mm:ss"); }
            return Convert.ToString(oValue, System.Globalization.CultureInfo.InvariantCulture) ?? "";
        }

        private static double? asNumber(object? oValue)
        {
            if (oValue == null) { return null; }
            if (oValue is IConvertible)
            {
                try { return Convert.ToDouble(oValue, System.Globalization.CultureInfo.InvariantCulture); }
                catch { return null; }
            }
            return null;
        }

        private static List<string> buildGstinCandidates(
            string sExplicitGstin, int nLoginBranchRowId, IConfiguration? oConfiguration)
        {
            List<string> aCandidates = new List<string>();

            // An explicitly passed GSTIN is a deliberate override; nothing follows it.
            if (!string.IsNullOrEmpty(sExplicitGstin))
            {
                aCandidates.Add(sExplicitGstin);
                return aCandidates;
            }

            addCandidate(aCandidates, getGstinByBranch(nLoginBranchRowId));
            addCandidate(aCandidates, setting(oConfiguration, "DefaultGstin", "EwayBillDefaultGstin"));
            addCandidate(aCandidates, getSoleConfiguredGstin());

            return aCandidates;
        }

        private static void addCandidate(List<string> aCandidates, string sGstin)
        {
            string sTrimmed = (sGstin ?? "").Trim();
            if (sTrimmed.Length > 0 && !aCandidates.Contains(sTrimmed, StringComparer.OrdinalIgnoreCase))
            {
                aCandidates.Add(sTrimmed);
            }
        }

        private static string firstNonEmpty(params string?[] aValues)
        {
            foreach (string? sValue in aValues)
            {
                if (!string.IsNullOrWhiteSpace(sValue)) { return sValue!; }
            }
            return "";
        }

        /* Looks for the setting under EwayBillUtility, under that section with the
           longer prefixed name, then at the root. Both spellings are accepted
           because "EwayBillDefaultGstin" inside an "EwayBillUtility" block is the
           natural thing to write, and silently ignoring it costs an afternoon. */
        private static string setting(IConfiguration? oConfiguration, string sKey, string sLegacyRootKey)
        {
            string[] aPaths =
            {
                "EwayBillUtility:" + sKey,
                "EwayBillUtility:" + sLegacyRootKey,
                sLegacyRootKey,
                sKey
            };

            foreach (string sPath in aPaths)
            {
                string sValue = (oConfiguration?[sPath] ?? "").Trim();
                if (sValue.Length > 0) { return sValue; }
            }
            return "";
        }

        /* Branch -> its primary address -> state -> the GSTIN registered for that
           state. nchar(160) is a non-breaking space; stored GSTINs carry them. */
        private static string getGstinByBranch(int nLoginBranchRowId)
        {
            if (nLoginBranchRowId <= 0) { return ""; }

            const string sQuery =
                "select top (1) replace(ltrim(rtrim(u.GSTIN)), nchar(160), '') " +
                "from TBL_BRANCH b " +
                "join TBL_ADDRESS a on b.br_primary_add2address = a.row_id " +
                "join TBL_STATE s on a.address2state = s.row_id " +
                "join TBL_STATEWISEUSERDATA u on s.row_id = u.STATEROW_ID " +
                "where b.row_id = @nLoginBranchRowId and isnull(u.GSTIN,'') <> '' " +
                "order by u.id";

            return scalarOrEmpty(sQuery, oSqlCmd => oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId));
        }

        private static string getSoleConfiguredGstin()
        {
            const string sQuery =
                "select case when count(distinct replace(ltrim(rtrim(GSTIN)), nchar(160), '')) = 1 " +
                "            then min(replace(ltrim(rtrim(GSTIN)), nchar(160), '')) else '' end " +
                "from TBL_STATEWISEUSERDATA where isnull(GSTIN,'') <> ''";

            return scalarOrEmpty(sQuery, null);
        }

        private static string scalarOrEmpty(string sQuery, Action<SqlCommand>? fnAddParameters)
        {
            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand(sQuery, oSqlConn))
                {
                    fnAddParameters?.Invoke(oSqlCmd);
                    oSqlConn.Open();
                    return Convert.ToString(oSqlCmd.ExecuteScalar()) ?? "";
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception resolving E-Way Bill GSTIN", oException);
                return "";
            }
        }

        private static void resolveEntities(
            string sDetailsJson, int nBusAccRowId, int nLoginBranchRowId,
            Dictionary<string, object?> oHead, List<Dictionary<string, object?>> aItems)
        {
            // The E-Way Bill path creates any party the portal names but the master
            // does not yet carry, exactly as before.
            ResolveEntities(sDetailsJson, nBusAccRowId, nLoginBranchRowId, true, oHead, aItems);
        }

        /// <summary>
        /// Runs lgt_sp_ResolveEwayBillEntities over a payload shaped like
        /// <see cref="toResolverJson"/> (From/To party + ItemList) and reads the
        /// resolved header row and item rows into the supplied dictionaries.
        ///
        /// Exposed so the AI Scan-to-Create CN path can resolve the parties and
        /// items Claude reads off a document through the same matching/creation
        /// logic the E-Way Bill auto-fill already uses, rather than a second code
        /// path. That path passes <paramref name="lCreateMissingParties"/> = false:
        /// an AI-read consignor is only matched against the master, and anything
        /// unmatched is flagged "needs creation" for the operator to confirm -
        /// nothing is created until they Proceed.
        /// </summary>
        public static void ResolveEntities(
            string sDetailsJson, int nBusAccRowId, int nLoginBranchRowId,
            bool lCreateMissingParties,
            Dictionary<string, object?> oHead, List<Dictionary<string, object?>> aItems)
        {
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_ResolveEwayBillEntities", oSqlConn))
            {
                oSqlCmd.CommandType = CommandType.StoredProcedure;
                oSqlCmd.CommandTimeout = 120;
                oSqlCmd.Parameters.Add("@json", SqlDbType.NVarChar, -1).Value = sDetailsJson;
                oSqlCmd.Parameters.AddWithValue("@nBusAccRowId", nBusAccRowId);
                oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                oSqlCmd.Parameters.AddWithValue("@lCreateMissingParties", lCreateMissingParties);

                oSqlConn.Open();

                using (SqlDataReader oReader = oSqlCmd.ExecuteReader())
                {
                    if (oReader.Read())
                    {
                        readRowInto(oReader, oHead);
                    }

                    if (oReader.NextResult())
                    {
                        while (oReader.Read())
                        {
                            Dictionary<string, object?> oItem = new Dictionary<string, object?>();
                            readRowInto(oReader, oItem);
                            aItems.Add(oItem);
                        }
                    }
                }
            }
        }

        private static void readRowInto(SqlDataReader oReader, Dictionary<string, object?> oTarget)
        {
            for (int nField = 0; nField < oReader.FieldCount; nField++)
            {
                string sName = oReader.GetName(nField);
                oTarget[sName] = oReader.IsDBNull(nField) ? null : oReader.GetValue(nField);
            }
        }

        private static string readPacket(ApiInputWrap oPostData, string sKey)
        {
            if (oPostData.DataInPackets != null && oPostData.DataInPackets.ContainsKey(sKey))
            {
                return oPostData.DataInPackets[sKey] ?? "";
            }
            return "";
        }

        private static int toInt(string? sValue)
        {
            return int.TryParse(sValue, out int nValue) ? nValue : 0;
        }

        private static ApiOutputWrap fail(ApiOutputWrap oApiOutput, string sMessage)
        {
            oApiOutput.Result = -1;
            oApiOutput.ErrorMsg = sMessage;
            oApiOutput.DataOutPackets ??= new Dictionary<string, string>();
            oApiOutput.DataOutPackets["StatusMsg"] = sMessage;
            return oApiOutput;
        }
    }
}
