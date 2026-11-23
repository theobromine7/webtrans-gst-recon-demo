using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Backend for the dashboard AI Scan-to-Create CN flow. Takes a document image
    /// (and the EWB number the phone decoded on-device, if any) and returns a
    /// pre-filled CN the operator reviews and confirms - it never saves anything.
    ///
    /// Two branches (see the pasted spec):
    ///   EWB present -> the structured E-Way Bill lookup is the SOURCE OF TRUTH;
    ///                  Claude runs in gap-fill mode for only the hand-entered extras
    ///                  (weights, vehicle, date). On any overlap the EWB value wins.
    ///   No EWB      -> Claude extracts every CN field, and the parties it reads are
    ///                  matched against the master through the same resolver SP the
    ///                  EWB path uses. A missing party with a valid GSTIN is created
    ///                  there and then (party + address + branch link, like an EWB
    ///                  walk-in); any other missing party waits for the operator's
    ///                  "Create party" (see <see cref="CreateParty"/>). The CN itself
    ///                  is still never saved here.
    ///
    /// GSTINs are format+checksum validated before they are trusted. Low-confidence
    /// fields are flagged so the confirmation screen can highlight them.
    /// </summary>
    public static class CnScanExtractionService
    {
        private const double LowConfidenceThreshold = 0.60;

        public static ApiOutputWrap Extract(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap { DataOutPackets = new Dictionary<string, string>() };
            List<string> aWarnings = new List<string>();

            try
            {
                string sImageBase64 = readPacket(oPostData, "ImageBase64");
                string sEwbNumber = firstTwelveDigits(readPacket(oPostData, "EwbNumber"));
                string sModeHint = readPacket(oPostData, "Mode");

                if (string.IsNullOrWhiteSpace(sImageBase64))
                {
                    return fail(oApiOutput, "No document image was received.");
                }

                IConfiguration? oConfiguration = oHttpContext?.RequestServices?.GetService<IConfiguration>();
                // Provider (Claude / OpenAI-compatible / Ollama) is chosen from config; see
                // VisionProviderFactory. Nothing below this line knows which model is used.
                IVisionProvider oProvider = VisionProviderFactory.Create(oConfiguration);
                if (!oProvider.IsConfigured())
                {
                    return fail(oApiOutput, "The AI document reader is not configured on this server (set Vision:Provider and that provider's key/url).");
                }

                // The EWB number drives the mode; an explicit "full" hint can force a full read.
                bool lHasEwb = sEwbNumber.Length == 12 && !string.Equals(sModeHint, "full", StringComparison.OrdinalIgnoreCase);

                JObject oResponse = new JObject();
                JObject oHead = new JObject();
                JArray aItems = new JArray();
                JObject oParties = new JObject();
                bool lEwbUsed = false;

                if (lHasEwb)
                {
                    lEwbUsed = buildFromEwayBill(oPostData, oHttpContext, oConfiguration!, sEwbNumber,
                        oHead, aItems, oParties, aWarnings);
                }

                if (!lEwbUsed)
                {
                    buildFromAiOnly(oPostData, oProvider, sImageBase64, oHead, aItems, oParties, aWarnings);
                }
                else
                {
                    // EWB was authoritative; the model gap-fills only the extras it does not carry.
                    gapFillWithAi(oProvider, sImageBase64, oHead, aItems, aWarnings);
                }

                oResponse["ewbUsed"] = lEwbUsed;
                oResponse["head"] = oHead;
                oResponse["items"] = aItems;
                oResponse["parties"] = oParties;
                oResponse["warnings"] = JArray.FromObject(aWarnings);

                oApiOutput.Result = 1;
                oApiOutput.DataOutPackets["CnScan"] = oResponse.ToString(Formatting.None);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.Extract()", oException);
                return fail(oApiOutput, "Could not read the document. " + oException.Message);
            }

            return oApiOutput;
        }

        // ---- EWB branch (source of truth) -------------------------------------

        private static bool buildFromEwayBill(
            ApiInputWrap oPostData, HttpContext oHttpContext, IConfiguration oConfiguration, string sEwbNumber,
            JObject oHead, JArray aItems, JObject oParties, List<string> aWarnings)
        {
            // Reuse the exact E-Way Bill lookup the manual CN screen uses - same
            // provider call, same party resolution - rather than a second path.
            oPostData.DataInPackets ??= new Dictionary<string, string>();
            oPostData.DataInPackets["EwayBillNo"] = sEwbNumber;
            oPostData.DataInPackets["Target"] = "head";
            oPostData.DataInPackets["Gstin"] = "";

            ApiOutputWrap oEwb = EwayBillLookup.Get_EwayBillData(oPostData, oHttpContext);
            if (oEwb.Result < 0 || oEwb.DataOutPackets == null || !oEwb.DataOutPackets.ContainsKey("EwayBillHead"))
            {
                // Fall back to a full AI read; the number still pre-fills so the operator can retry.
                aWarnings.Add("E-Way Bill " + sEwbNumber + " could not be fetched; reading the whole document instead. "
                    + (oEwb.ErrorMsg ?? ""));
                return false;
            }

            JObject oEwbHead = JObject.Parse(oEwb.DataOutPackets["EwayBillHead"]);
            JArray oEwbItems = oEwb.DataOutPackets.ContainsKey("EwayBillItems")
                ? JArray.Parse(oEwb.DataOutPackets["EwayBillItems"]) : new JArray();

            putRef(oHead, "Consignor", str(oEwbHead, "ConsignorCode"), str(oEwbHead, "ConsignorText"), 1.0, "ewb");
            putRef(oHead, "CollectionArea", str(oEwbHead, "CollectionAreaCode"), str(oEwbHead, "CollectionAreaText"), 1.0, "ewb");
            putRef(oHead, "Consignee", str(oEwbHead, "ConsigneeCode"), str(oEwbHead, "ConsigneeText"), 1.0, "ewb");
            putRef(oHead, "DeliveryArea", str(oEwbHead, "DeliveryAreaCode"), str(oEwbHead, "DeliveryAreaText"), 1.0, "ewb");
            putText(oHead, "EwayBillNumber", firstNonEmpty(str(oEwbHead, "EwayBillNo"), sEwbNumber), 1.0, "ewb");

            addParty(oParties, "consignor", str(oEwbHead, "ConsignorCode"), str(oEwbHead, "ConsignorText"),
                str(oEwbHead, "ConsignorGstNo"), boolOf(oEwbHead, "ConsignorIsNew"), aWarnings);
            addParty(oParties, "consignee", str(oEwbHead, "ConsigneeCode"), str(oEwbHead, "ConsigneeText"),
                str(oEwbHead, "ConsigneeGstNo"), boolOf(oEwbHead, "ConsigneeIsNew"), aWarnings);

            foreach (JToken oItemToken in oEwbItems)
            {
                JObject oEwbItem = (JObject)oItemToken;
                JObject oItem = new JObject();
                putText(oItem, "PartNo", firstNonEmpty(str(oEwbItem, "PartNo"), str(oEwbItem, "ProductName")), 1.0, "ewb");
                putText(oItem, "ItemDescription", str(oEwbItem, "ItemDescription"), 1.0, "ewb");
                putText(oItem, "ItemQty", str(oEwbItem, "ItemQty"), 1.0, "ewb");
                putText(oItem, "InvoiceNo", str(oEwbItem, "InvoiceNo"), 1.0, "ewb");
                putText(oItem, "InvoiceAmount", str(oEwbItem, "InvoiceAmount"), 1.0, "ewb");
                aItems.Add(oItem);
            }

            return true;
        }

        private static void gapFillWithAi(
            IVisionProvider oProvider, string sImageBase64,
            JObject oHead, JArray aItems, List<string> aWarnings)
        {
            VisionResult oAi = runVision(oProvider, sImageBase64, true, aWarnings);
            if (oAi == null) { return; }

            // Head extras the EWB API does not return. EWB-provided fields are already
            // on oHead; only fill what is still missing (EWB wins on any overlap).
            mergeAiHead(oHead, oAi.Head, fillOnlyMissing: true);
            // Pay type / payable by are printed on the GC, never on the e-way bill.
            applyAiPayTerms(oHead, oAi.Head, fillOnlyMissing: true);

            // Merge Claude weights into the EWB item lines by position.
            for (int i = 0; i < aItems.Count && i < oAi.Items.Count; i++)
            {
                JObject oItem = (JObject)aItems[i];
                mergeAiItem(oItem, oAi.Items[i], fillOnlyMissing: true);
            }
            // Any extra AI lines beyond the EWB bill are appended (nothing dropped).
            for (int i = aItems.Count; i < oAi.Items.Count; i++)
            {
                JObject oItem = new JObject();
                mergeAiItem(oItem, oAi.Items[i], fillOnlyMissing: false);
                if (oItem.HasValues) { aItems.Add(oItem); }
            }
        }

        // ---- No-EWB branch (full AI read) -------------------------------------

        private static void buildFromAiOnly(
            ApiInputWrap oPostData, IVisionProvider oProvider, string sImageBase64,
            JObject oHead, JArray aItems, JObject oParties, List<string> aWarnings)
        {
            VisionResult oAi = runVision(oProvider, sImageBase64, false, aWarnings);
            if (oAi == null) { return; }

            mergeAiHead(oHead, oAi.Head, fillOnlyMissing: false);
            applyAiPayTerms(oHead, oAi.Head, fillOnlyMissing: false);
            foreach (Dictionary<string, VisionField> oRow in oAi.Items)
            {
                JObject oItem = new JObject();
                mergeAiItem(oItem, oRow, fillOnlyMissing: false);
                if (oItem.HasValues) { aItems.Add(oItem); }
            }

            // Match the parties the model read against the master; create the ones with a valid GSTIN.
            resolveAiParties(oPostData, oAi, oHead, oParties, aWarnings);
        }

        /// <summary>One AI-read party, in the shape the resolver SP takes for each side.</summary>
        private sealed class AiPartySide
        {
            public string Role = "";       // "consignor" / "consignee"
            public string Name = "";
            public string Gstin = "";
            public string Address = "";
            public string Pincode = "";
            public string Place = "";
            /// <summary>The area master row the printed place name resolved to, when no PIN was read.</summary>
            public PlaceArea? Area;

            /// <summary>
            /// Only a party whose GSTIN passes the format + checksum test is created
            /// without asking: the GSTIN is a strong identity, so a misread name cannot
            /// spawn a duplicate. Anything else waits for the operator's "Create party".
            /// </summary>
            public bool CanAutoCreate => !GstinValidator.IsUnregistered(Gstin) && GstinValidator.IsValid(Gstin);
            public bool IsEmpty => Name.Length == 0 && Gstin.Length == 0;
        }

        /// <summary>
        /// Matches the AI-read consignor/consignee against the party master through
        /// lgt_sp_ResolveEwayBillEntities - the same SP, sequences and insert logic the
        /// E-Way Bill fetch uses - and creates the ones that are missing:
        ///   1. match-only over both sides;
        ///   2. a second call in create mode for each still-unmatched side whose GSTIN is
        ///      valid (party + primary/billing address + branch link, stamped
        ///      IsAutoCreatedFromEway like an e-way bill walk-in);
        ///   3. anything left (no GSTIN, or one that fails the checksum) is returned as
        ///      "needs creation" with its address/PIN, for the operator's Create button.
        /// Fills the resolved Code/Text and collection/delivery area onto the head.
        /// </summary>
        private static void resolveAiParties(
            ApiInputWrap oPostData, VisionResult oAi, JObject oHead, JObject oParties, List<string> aWarnings)
        {
            AiPartySide oConsignor = new AiPartySide
            {
                Role = "consignor",
                Name = aiValue(oAi.Head, "ConsignorName").Trim(),
                Gstin = cleanGstin(aiValue(oAi.Head, "ConsignorGstNo")),
                Address = aiValue(oAi.Head, "ConsignorAddress").Trim(),
                Place = aiValue(oAi.Head, "FromLocation").Trim(),
            };
            oConsignor.Pincode = pincodeOf(aiValue(oAi.Head, "ConsignorPincode"), oConsignor.Address);

            AiPartySide oConsignee = new AiPartySide
            {
                Role = "consignee",
                Name = aiValue(oAi.Head, "ConsigneeName").Trim(),
                Gstin = cleanGstin(aiValue(oAi.Head, "ConsigneeGstNo")),
                Address = aiValue(oAi.Head, "ConsigneeAddress").Trim(),
                Place = aiValue(oAi.Head, "ToLocation").Trim(),
            };
            oConsignee.Pincode = pincodeOf(aiValue(oAi.Head, "ConsigneePincode"), oConsignee.Address);

            // A GC often prints only "FROM DEWAS NAKA / TO SOLAPUR", no address or PIN. The
            // resolver works off PIN codes, so turn the printed place into an area (and its PIN).
            resolvePlace(oConsignor);
            resolvePlace(oConsignee);

            validateGstin("consignor", oConsignor.Gstin, aWarnings);
            validateGstin("consignee", oConsignee.Gstin, aWarnings);

            int nBusAccRowId = toInt(oPostData.LogisticSessionData?.LoginAccount?.Code);
            int nLoginBranchRowId = toInt(oPostData.LogisticSessionData?.LoginBranch?.Code);
            if (nBusAccRowId <= 0)
            {
                aWarnings.Add("Could not match parties to the master (no business account on the session).");
                addParty(oParties, oConsignor, "", "", false);
                addParty(oParties, oConsignee, "", "", false);
                return;
            }

            // 1. Match both sides; create nothing.
            Dictionary<string, object?> oResolved = runResolver(oConsignor, oConsignee, nBusAccRowId, nLoginBranchRowId,
                false, aWarnings, "Could not match parties to the master.");

            // 2. Create the unmatched sides that carry a valid GSTIN. The other side is
            //    blanked out of this payload so the SP cannot create it as well.
            bool lCreateConsignor = !isResolved(dictStr(oResolved, "ConsignorCode")) && oConsignor.CanAutoCreate;
            bool lCreateConsignee = !isResolved(dictStr(oResolved, "ConsigneeCode")) && oConsignee.CanAutoCreate;
            if (lCreateConsignor || lCreateConsignee)
            {
                Dictionary<string, object?> oCreated = runResolver(
                    lCreateConsignor ? oConsignor : null, lCreateConsignee ? oConsignee : null,
                    nBusAccRowId, nLoginBranchRowId, true, aWarnings, "Could not add the new party to the master.");
                foreach (string sSide in new[] { "Consignor", "Consignee" })
                {
                    bool lTake = sSide == "Consignor" ? lCreateConsignor : lCreateConsignee;
                    if (!lTake || !isResolved(dictStr(oCreated, sSide + "Code"))) { continue; }
                    foreach (string sField in new[] { "Code", "Text", "IsNew", "AddressCode" })
                    {
                        oResolved[sSide + sField] = oCreated.TryGetValue(sSide + sField, out object? oValue) ? oValue : null;
                    }
                    string sAreaKey = sSide == "Consignor" ? "CollectionArea" : "DeliveryArea";
                    oResolved[sAreaKey + "Code"] = oCreated.TryGetValue(sAreaKey + "Code", out object? oArea) ? oArea : null;
                    oResolved[sAreaKey + "Text"] = oCreated.TryGetValue(sAreaKey + "Text", out object? oAreaText) ? oAreaText : null;

                    AiPartySide oCreatedSide = sSide == "Consignor" ? oConsignor : oConsignee;
                    if (isTrue(oResolved[sSide + "IsNew"]))
                    {
                        pinAddressToPlace(dictStr(oResolved, sSide + "AddressCode"), oCreatedSide);
                    }
                }
            }

            // The printed place is what the document says the route is: when it resolved to an
            // area, use that area for From / To Location rather than the first area of its PIN.
            foreach (string sSide in new[] { "Consignor", "Consignee" })
            {
                AiPartySide oSide = sSide == "Consignor" ? oConsignor : oConsignee;
                if (oSide.Area == null) { continue; }
                string sAreaKey = sSide == "Consignor" ? "CollectionArea" : "DeliveryArea";
                oResolved[sAreaKey + "Code"] = oSide.Area.AreaId;
                oResolved[sAreaKey + "Text"] = oSide.Area.AreaName;
            }

            // 3. Head refs + party summary for each side.
            applySide(oHead, oParties, oResolved, oConsignor, "Consignor", "CollectionArea", aWarnings);
            applySide(oHead, oParties, oResolved, oConsignee, "Consignee", "DeliveryArea", aWarnings);
        }

        private static void applySide(
            JObject oHead, JObject oParties, Dictionary<string, object?> oResolved, AiPartySide oSide,
            string sSide, string sAreaKey, List<string> aWarnings)
        {
            string sCode = dictStr(oResolved, sSide + "Code");
            string sText = firstNonEmpty(dictStr(oResolved, sSide + "Text"), oSide.Name);
            bool lIsNew = isTrue(oResolved.TryGetValue(sSide + "IsNew", out object? oIsNew) ? oIsNew : null);

            if (isResolved(sCode))
            {
                string sSource = lIsNew ? "created" : "match";
                putRef(oHead, sSide, sCode, sText, 1.0, sSource);
                putRef(oHead, sAreaKey, dictStr(oResolved, sAreaKey + "Code"), dictStr(oResolved, sAreaKey + "Text"), 1.0, sSource);
                if (lIsNew)
                {
                    aWarnings.Add("New " + oSide.Role + " \"" + sText + "\" (GSTIN " + oSide.Gstin
                        + ") was added to the party master from this scan - check its address before saving.");
                }
            }

            addParty(oParties, oSide, sCode, sText, lIsNew);
        }

        /// <summary>
        /// Runs the resolver over one or both sides. A null side is sent blank, which the
        /// SP neither matches nor creates. Returns the head row (empty on failure).
        /// </summary>
        private static Dictionary<string, object?> runResolver(
            AiPartySide? oConsignor, AiPartySide? oConsignee, int nBusAccRowId, int nLoginBranchRowId,
            bool lCreateMissingParties, List<string>? aWarnings, string sFailureWarning)
        {
            var oPayload = new
            {
                // The resolver SP hard-rejects an empty EwayBillNo (it is built for the EWB
                // flow). It never stores this value - only party/address rows are written -
                // so the AI path passes a clearly-synthetic marker to clear that guard.
                EwayBillNo = "AI-SCAN",
                FromGstin = oConsignor?.Gstin ?? "",
                FromTrdName = oConsignor?.Name ?? "",
                FromAddr1 = oConsignor?.Address ?? "",
                FromPlace = oConsignor?.Place ?? "",
                FromPincode = oConsignor?.Pincode ?? "",
                ToGstin = oConsignee?.Gstin ?? "",
                ToTrdName = oConsignee?.Name ?? "",
                ToAddr1 = oConsignee?.Address ?? "",
                ToPlace = oConsignee?.Place ?? "",
                ToPincode = oConsignee?.Pincode ?? "",
                ItemList = new object[0],
            };

            Dictionary<string, object?> oHeadRow = new Dictionary<string, object?>();
            try
            {
                EwayBillLookup.ResolveEntities(JsonConvert.SerializeObject(oPayload),
                    nBusAccRowId, nLoginBranchRowId, lCreateMissingParties, oHeadRow, new List<Dictionary<string, object?>>());
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.runResolver(create="
                    + lCreateMissingParties + ")", oException);
                aWarnings?.Add(sFailureWarning);
                if (aWarnings == null) { throw; }
            }
            return oHeadRow;
        }

        // ---- Place name -> area master ----------------------------------------

        /// <summary>An area master row with the city / district / state / country above it.</summary>
        private sealed class PlaceArea
        {
            public string AreaId = "";
            public string AreaName = "";
            public string Pincode = "";
            public object? CityId, DistrictId, StateId, CountryId;
        }

        /// <summary>
        /// When no PIN was read for a party but its place was ("FROM DEWAS NAKA"), finds that
        /// place in the area master and adopts the area's PIN, so the resolver can fill the
        /// area / city / state exactly as it does from an e-way bill PIN. An exact area-name
        /// match wins over a city-name match; the state from the party's GSTIN breaks ties.
        /// </summary>
        private static void resolvePlace(AiPartySide oSide)
        {
            if (oSide.Pincode.Length > 0 || oSide.Place.Length == 0) { return; }
            try
            {
                string sStateCode = oSide.Gstin.Length == 15 ? oSide.Gstin.Substring(0, 2) : "";
                const string sQuery = @"
                    select top (1) a.row_id, ltrim(rtrim(a.name)) as area_name, ltrim(rtrim(a.pincode)) as pincode,
                           c.row_id as city_id, d.row_id as district_id, s.row_id as state_id, s.state2country as country_id
                    from TBL_AREA a
                    left join TBL_CITY c on c.row_id = a.area_belongs2city
                    left join TBL_DISTRICT d on d.row_id = coalesce(c.city2district, a.area_belongs2district)
                    left join TBL_STATE s on s.row_id = d.district2state
                    where isnull(ltrim(rtrim(a.pincode)), '') <> ''
                      and (upper(ltrim(rtrim(a.name))) = @sPlace or upper(ltrim(rtrim(c.city_name))) = @sPlace)
                    order by case when @sState <> '' and s.state_code = @sState then 0 else 1 end,
                             case when upper(ltrim(rtrim(a.name))) = @sPlace then 0 else 1 end,
                             a.row_id;";
                using SqlConnection oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using SqlCommand oCmd = new SqlCommand(sQuery, oConn) { CommandTimeout = 30 };
                oCmd.Parameters.Add("@sPlace", SqlDbType.VarChar, 200).Value = oSide.Place.ToUpperInvariant();
                oCmd.Parameters.Add("@sState", SqlDbType.VarChar, 2).Value = sStateCode;
                oConn.Open();
                using SqlDataReader oReader = oCmd.ExecuteReader();
                if (!oReader.Read()) { return; }
                oSide.Area = new PlaceArea
                {
                    AreaId = Convert.ToString(oReader["row_id"]) ?? "",
                    AreaName = Convert.ToString(oReader["area_name"]) ?? "",
                    Pincode = Convert.ToString(oReader["pincode"]) ?? "",
                    CityId = oReader["city_id"] is DBNull ? null : oReader["city_id"],
                    DistrictId = oReader["district_id"] is DBNull ? null : oReader["district_id"],
                    StateId = oReader["state_id"] is DBNull ? null : oReader["state_id"],
                    CountryId = oReader["country_id"] is DBNull ? null : oReader["country_id"],
                };
                if (System.Text.RegularExpressions.Regex.IsMatch(oSide.Area.Pincode, "^[1-9]\\d{5}$"))
                {
                    oSide.Pincode = oSide.Area.Pincode;
                }
            }
            catch (Exception oException)
            {
                // A failed lookup only means the address stays without an area, as before.
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.resolvePlace(" + oSide.Place + ")", oException);
            }
        }

        /// <summary>
        /// The resolver gives a new address the FIRST area of its PIN (452010 alone has 22
        /// areas). When the party's place resolved to a specific area, point the new address
        /// at that area and its city / district / state instead. Only touches the address the
        /// resolver just created for this scan (IsAutoCreatedFromEway = 1).
        /// </summary>
        private static void pinAddressToPlace(string sAddressCode, AiPartySide oSide)
        {
            if (oSide.Area == null || !int.TryParse(sAddressCode, out int nAddressRowId) || nAddressRowId <= 0) { return; }
            try
            {
                const string sQuery = @"
                    update tbl_address
                       set address2area = @nArea, address2city = @nCity, address2district = @nDistrict,
                           address2state = @nState, address2country = @nCountry,
                           pincode = coalesce(nullif(pincode, ''), @sPincode), updatedate = sysdatetime()
                     where row_id = @nAddress and IsAutoCreatedFromEway = 1;";
                using SqlConnection oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using SqlCommand oCmd = new SqlCommand(sQuery, oConn) { CommandTimeout = 30 };
                oCmd.Parameters.AddWithValue("@nArea", int.Parse(oSide.Area.AreaId));
                oCmd.Parameters.AddWithValue("@nCity", oSide.Area.CityId ?? DBNull.Value);
                oCmd.Parameters.AddWithValue("@nDistrict", oSide.Area.DistrictId ?? DBNull.Value);
                oCmd.Parameters.AddWithValue("@nState", oSide.Area.StateId ?? DBNull.Value);
                oCmd.Parameters.AddWithValue("@nCountry", oSide.Area.CountryId ?? DBNull.Value);
                oCmd.Parameters.Add("@sPincode", SqlDbType.VarChar, 10).Value = oSide.Area.Pincode;
                oCmd.Parameters.AddWithValue("@nAddress", nAddressRowId);
                oConn.Open();
                oCmd.ExecuteNonQuery();
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.pinAddressToPlace(" + sAddressCode + ")", oException);
            }
        }

        // ---- Freight terms ------------------------------------------------------

        /// <summary>
        /// Maps the pay type and "payable by" printed on a GC onto the CN's Billing Type
        /// (LR_PAYMENT_TYPES) and Payable By (GC_PAYABLE_BY) list elements, as head refs.
        /// Anything the model returned that is not one of the known values is ignored, so
        /// the CN keeps its client default.
        /// </summary>
        private static void applyAiPayTerms(JObject oHead, Dictionary<string, VisionField> oAiHead, bool fillOnlyMissing)
        {
            mapListRef(oHead, "PaymentType", "LR_PAYMENT_TYPES", oAiHead, "PayType", fillOnlyMissing, sValue =>
            {
                string s = System.Text.RegularExpressions.Regex.Replace(sValue.ToUpperInvariant(), "[^A-Z]", "");
                if (s == "TOPAY" || s == "TOPAID" || s == "TP") { return "TO_PAY"; }
                if (s == "PAID") { return "PAID"; }
                if (s == "TBB" || s == "TOBEBILLED" || s == "BILLED") { return "TBB"; }
                return "";
            });
            mapListRef(oHead, "PayableBy", "GC_PAYABLE_BY", oAiHead, "PayableBy", fillOnlyMissing, sValue =>
            {
                string s = System.Text.RegularExpressions.Regex.Replace(sValue.ToUpperInvariant(), "[^A-Z]", "");
                if (s.StartsWith("CONSIGNOR")) { return "CONSIGNOR"; }
                if (s.StartsWith("CONSIGNEE")) { return "CONSIGNEE"; }
                if (s.StartsWith("BILLING")) { return "BILLING_PARTY"; }
                return "";
            });
        }

        private static void mapListRef(JObject oHead, string sHeadKey, string sListRef,
            Dictionary<string, VisionField> oAiHead, string sAiKey, bool fillOnlyMissing, Func<string, string> fnToElmRef)
        {
            if (fillOnlyMissing && oHead[sHeadKey] != null) { return; }
            if (!oAiHead.TryGetValue(sAiKey, out VisionField? oField) || string.IsNullOrWhiteSpace(oField.Value)) { return; }
            string sElmRef = fnToElmRef(oField.Value);
            if (sElmRef.Length == 0) { return; }
            try
            {
                const string sQuery = @"
                    select top (1) e.row_id, ltrim(rtrim(e.name)) as name
                    from tbl_app_list l
                    join tbl_app_list_elm e on e.list_elm2app_list = l.row_id
                    where l.list_ref = @sList and ltrim(rtrim(e.elm_ref)) = @sElm
                    order by e.row_id;";
                using SqlConnection oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using SqlCommand oCmd = new SqlCommand(sQuery, oConn) { CommandTimeout = 30 };
                oCmd.Parameters.Add("@sList", SqlDbType.VarChar, 100).Value = sListRef;
                oCmd.Parameters.Add("@sElm", SqlDbType.VarChar, 100).Value = sElmRef;
                oConn.Open();
                using SqlDataReader oReader = oCmd.ExecuteReader();
                if (oReader.Read())
                {
                    putRef(oHead, sHeadKey, Convert.ToString(oReader["row_id"]), Convert.ToString(oReader["name"]),
                        oField.Confidence, "ai");
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.mapListRef(" + sListRef + ")", oException);
            }
        }

        // ---- Operator-confirmed party creation ---------------------------------

        /// <summary>
        /// "Create party" from the scan review banner, for a party the scan could not
        /// create on its own (no GSTIN, or one that failed the checksum). The operator
        /// confirms or corrects the name/GSTIN first. Runs the same resolver in create
        /// mode for that one side, so an existing match (e.g. a second tap) is returned
        /// instead of a duplicate. Never touches the CN itself.
        /// </summary>
        public static ApiOutputWrap CreateParty(ApiInputWrap oPostData)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap { DataOutPackets = new Dictionary<string, string>() };
            try
            {
                string sRole = readPacket(oPostData, "Role").Trim().ToLowerInvariant();
                if (sRole != "consignor" && sRole != "consignee")
                {
                    return fail(oApiOutput, "Say whether the party is the consignor or the consignee.");
                }

                AiPartySide oSide = new AiPartySide
                {
                    Role = sRole,
                    Name = readPacket(oPostData, "Name").Trim(),
                    Gstin = cleanGstin(readPacket(oPostData, "Gstin")),
                    Address = readPacket(oPostData, "Address").Trim(),
                    Place = readPacket(oPostData, "Place").Trim(),
                };
                oSide.Pincode = pincodeOf(readPacket(oPostData, "Pincode"), oSide.Address);
                resolvePlace(oSide);

                if (oSide.Name.Length == 0)
                {
                    return fail(oApiOutput, "Enter the party name.");
                }
                if (oSide.Gstin.Length > 0 && !GstinValidator.IsUnregistered(oSide.Gstin) && !GstinValidator.IsValid(oSide.Gstin))
                {
                    return fail(oApiOutput, "GSTIN " + oSide.Gstin + " is not valid. Correct it, or leave it blank for an unregistered party.");
                }
                if (GstinValidator.IsUnregistered(oSide.Gstin)) { oSide.Gstin = ""; }

                int nBusAccRowId = toInt(oPostData.LogisticSessionData?.LoginAccount?.Code);
                int nLoginBranchRowId = toInt(oPostData.LogisticSessionData?.LoginBranch?.Code);
                if (nBusAccRowId <= 0)
                {
                    return fail(oApiOutput, "No business account on the session; sign in again.");
                }

                bool lConsignor = sRole == "consignor";
                Dictionary<string, object?> oRow = runResolver(lConsignor ? oSide : null, lConsignor ? null : oSide,
                    nBusAccRowId, nLoginBranchRowId, true, null, "");

                string sSide = lConsignor ? "Consignor" : "Consignee";
                string sAreaKey = lConsignor ? "CollectionArea" : "DeliveryArea";
                string sCode = dictStr(oRow, sSide + "Code");
                if (!isResolved(sCode))
                {
                    return fail(oApiOutput, "The party could not be added to the master.");
                }

                bool lIsNew = isTrue(oRow.TryGetValue(sSide + "IsNew", out object? oIsNew) ? oIsNew : null);
                if (lIsNew) { pinAddressToPlace(dictStr(oRow, sSide + "AddressCode"), oSide); }

                JObject oParty = new JObject
                {
                    ["role"] = sRole,
                    ["code"] = sCode,
                    ["text"] = firstNonEmpty(dictStr(oRow, sSide + "Text"), oSide.Name),
                    ["gstNo"] = oSide.Gstin,
                    ["isNew"] = lIsNew,
                    ["areaCode"] = oSide.Area?.AreaId ?? dictStr(oRow, sAreaKey + "Code"),
                    ["areaText"] = oSide.Area?.AreaName ?? dictStr(oRow, sAreaKey + "Text"),
                };
                oApiOutput.Result = 1;
                oApiOutput.DataOutPackets["Party"] = oParty.ToString(Formatting.None);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.CreateParty()", oException);
                return fail(oApiOutput, "Could not add the party. " + oException.Message);
            }
            return oApiOutput;
        }

        // ---- Claude + merge helpers -------------------------------------------

        private static VisionResult? runVision(
            IVisionProvider oProvider, string sImageBase64, bool lGapFill, List<string> aWarnings)
        {
            try
            {
                return oProvider.ExtractAsync(sImageBase64, lGapFill).GetAwaiter().GetResult();
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.runVision()", oException);
                aWarnings.Add(oException.Message);
                return null;
            }
        }

        private static readonly HashSet<string> aHeadTextKeys = new HashSet<string>(StringComparer.Ordinal)
        { "VehicleNo", "LrDate", "EwayBillNumber" };

        private static void mergeAiHead(JObject oHead, Dictionary<string, VisionField> oAiHead, bool fillOnlyMissing)
        {
            foreach (var oField in oAiHead)
            {
                // The resolver owns the party/route reference fields; here only the
                // plain head text fields Claude is asked for are written.
                if (!aHeadTextKeys.Contains(oField.Key)) { continue; }
                if (fillOnlyMissing && oHead[oField.Key] != null) { continue; }
                string sAiValue = oField.Value.Value;
                if (oField.Key == "EwayBillNumber")
                {
                    // An e-way bill number is exactly 12 digits. Anything else the model put
                    // here (a GSTIN, an ENRL / enrolment no., a GC no.) is dropped rather than
                    // pre-filled into the CN.
                    sAiValue = System.Text.RegularExpressions.Regex.Replace(sAiValue ?? "", "[\\s-]", "");
                    if (!System.Text.RegularExpressions.Regex.IsMatch(sAiValue, "^\\d{12}$")) { continue; }
                }
                putText(oHead, oField.Key, sAiValue, oField.Value.Confidence, "ai");
            }
        }

        private static readonly string[] aItemKeys =
            { "PartNo", "ItemDescription", "ItemQty", "InvoiceNo", "InvoiceAmount", "ItemActualWeight", "ItemChargedWeight" };

        private static void mergeAiItem(JObject oItem, Dictionary<string, VisionField> oAiItem, bool fillOnlyMissing)
        {
            foreach (string sKey in aItemKeys)
            {
                if (!oAiItem.ContainsKey(sKey)) { continue; }
                if (fillOnlyMissing && oItem[sKey] != null) { continue; }
                putText(oItem, sKey, oAiItem[sKey].Value, oAiItem[sKey].Confidence, "ai");
            }
        }

        // ---- field / party emitters -------------------------------------------

        private static void putText(JObject oTarget, string sKey, string? sValue, double nConfidence, string sSource)
        {
            if (string.IsNullOrWhiteSpace(sValue)) { return; }
            oTarget[sKey] = new JObject
            {
                ["value"] = sValue.Trim(),
                ["confidence"] = nConfidence,
                ["lowConfidence"] = isLow(nConfidence),
                ["source"] = sSource,
            };
        }

        private static void putRef(JObject oTarget, string sKey, string? sCode, string? sText, double nConfidence, string sSource)
        {
            if (!isResolved(sCode) && string.IsNullOrWhiteSpace(sText)) { return; }
            oTarget[sKey] = new JObject
            {
                ["value"] = sText ?? "",
                ["code"] = sCode ?? "",
                ["text"] = sText ?? "",
                ["confidence"] = nConfidence,
                ["lowConfidence"] = isLow(nConfidence),
                ["source"] = sSource,
            };
        }

        private static void addParty(
            JObject oParties, string sRole, string? sCode, string? sText, string? sGstNo, bool lIsNew, List<string> aWarnings)
        {
            bool lMatched = isResolved(sCode);
            bool lGstinValid = !GstinValidator.IsUnregistered(sGstNo) && GstinValidator.IsValid(sGstNo);

            oParties[sRole] = new JObject
            {
                ["code"] = sCode ?? "",
                ["text"] = sText ?? "",
                ["gstNo"] = sGstNo ?? "",
                ["gstinValid"] = GstinValidator.IsUnregistered(sGstNo) ? (JToken)JValue.CreateNull() : lGstinValid,
                ["matched"] = lMatched,
                ["needsCreation"] = !lMatched,
                ["isNew"] = lIsNew,
            };
        }

        /// <summary>
        /// The party summary for an AI-read side. Carries the address/PIN/place it was
        /// read with, so the phone's "Create party" can send them back unchanged.
        /// </summary>
        private static void addParty(JObject oParties, AiPartySide oSide, string? sCode, string? sText, bool lIsNew)
        {
            addParty(oParties, oSide.Role, sCode, firstNonEmpty(sText, oSide.Name), oSide.Gstin, lIsNew, new List<string>());
            JObject oParty = (JObject)oParties[oSide.Role]!;
            oParty["address"] = oSide.Address;
            oParty["pincode"] = oSide.Pincode;
            oParty["place"] = oSide.Place;
            // Nothing to create for a side the document did not name at all.
            if (oSide.IsEmpty) { oParty["needsCreation"] = false; }
        }

        private static void validateGstin(string sRole, string? sGstin, List<string> aWarnings)
        {
            if (GstinValidator.IsUnregistered(sGstin)) { return; }
            if (!GstinValidator.IsValid(sGstin))
            {
                aWarnings.Add("The " + sRole + " GSTIN read from the document (" + sGstin
                    + ") is not a valid GSTIN - please check it.");
            }
        }

        // ---- small readers -----------------------------------------------------

        private static bool isLow(double nConfidence) => nConfidence > 0 && nConfidence < LowConfidenceThreshold;

        private static bool isResolved(string? sCode)
        {
            string sValue = (sCode ?? "").Trim();
            return sValue.Length > 0 && sValue != "-1" && sValue != "0";
        }

        private static string aiValue(Dictionary<string, VisionField> oFields, string sKey)
        {
            return oFields.TryGetValue(sKey, out VisionField? oField) ? (oField.Value ?? "") : "";
        }

        private static string aiFirstItemValue(VisionResult oAi, string sKey)
        {
            return oAi.Items.Count > 0 ? aiValue(oAi.Items[0], sKey) : "";
        }

        private static string str(JObject oObject, string sKey)
        {
            JToken? oToken = oObject[sKey];
            return oToken == null || oToken.Type == JTokenType.Null ? "" : oToken.ToString();
        }

        private static bool boolOf(JObject oObject, string sKey)
        {
            JToken? oToken = oObject[sKey];
            if (oToken == null || oToken.Type == JTokenType.Null) { return false; }
            if (oToken.Type == JTokenType.Boolean) { return oToken.Value<bool>(); }
            string sValue = oToken.ToString().Trim().ToLowerInvariant();
            return sValue == "1" || sValue == "true" || sValue == "y" || sValue == "yes";
        }

        private static string dictStr(Dictionary<string, object?> oDict, string sKey)
        {
            return oDict.TryGetValue(sKey, out object? oValue) && oValue != null
                ? Convert.ToString(oValue, System.Globalization.CultureInfo.InvariantCulture) ?? "" : "";
        }

        private static bool isTrue(object? oValue)
        {
            if (oValue == null) { return false; }
            if (oValue is bool lValue) { return lValue; }
            string sValue = Convert.ToString(oValue, System.Globalization.CultureInfo.InvariantCulture)?.Trim().ToLowerInvariant() ?? "";
            return sValue == "1" || sValue == "true";
        }

        /// <summary>Upper-cases a read GSTIN and drops the spaces / dashes OCR often leaves in it.</summary>
        private static string cleanGstin(string? sRaw)
        {
            return System.Text.RegularExpressions.Regex.Replace((sRaw ?? "").ToUpperInvariant(), "[\\s\\-.]", "");
        }

        /// <summary>
        /// A 6-digit Indian PIN code: the model's own pincode field if it holds one,
        /// otherwise the last 6-digit run in the address it read. "" when neither does.
        /// </summary>
        private static string pincodeOf(string? sPincodeField, string? sAddress)
        {
            string sDigits = System.Text.RegularExpressions.Regex.Replace(sPincodeField ?? "", "\\s", "");
            if (System.Text.RegularExpressions.Regex.IsMatch(sDigits, "^[1-9]\\d{5}$")) { return sDigits; }
            var aMatches = System.Text.RegularExpressions.Regex.Matches(sAddress ?? "", "(?<!\\d)[1-9]\\d{2}\\s?\\d{3}(?!\\d)");
            return aMatches.Count > 0 ? aMatches[aMatches.Count - 1].Value.Replace(" ", "") : "";
        }

        private static string firstTwelveDigits(string sRaw)
        {
            if (string.IsNullOrEmpty(sRaw)) { return ""; }
            var oMatch = System.Text.RegularExpressions.Regex.Match(sRaw, "\\d{12}");
            return oMatch.Success ? oMatch.Value : "";
        }

        private static string firstNonEmpty(params string?[] aValues)
        {
            foreach (string? sValue in aValues)
            {
                if (!string.IsNullOrWhiteSpace(sValue)) { return sValue!.Trim(); }
            }
            return "";
        }

        private static string readPacket(ApiInputWrap oPostData, string sKey)
        {
            if (oPostData.DataInPackets != null && oPostData.DataInPackets.ContainsKey(sKey))
            {
                return oPostData.DataInPackets[sKey] ?? "";
            }
            return "";
        }

        private static int toInt(string? sValue) => int.TryParse(sValue, out int nValue) ? nValue : 0;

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
