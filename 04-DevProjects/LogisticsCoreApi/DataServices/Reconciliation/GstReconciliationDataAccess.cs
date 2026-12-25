using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Reconciliation.Providers;
using LogisticsCoreApi.DataServices.Reconciliation.ReconParsers;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    /// <summary>
    /// Data access for the GST reconciliation MVP. Static class, one public
    /// method per flow context - same shape as TDSDataAccess / ReportsDataAccess.
    /// </summary>
    public static partial class GstReconciliationDataAccess
    {
        private const string MatchScopeBookVsGstr1 = "BOOK_VS_GSTR1";
        private const string MatchScopeBookVsGstr2B = "BOOK_VS_GSTR2B";
        private const string MatchScopeGstr1Vs3B = "GSTR1_VS_3B";
        private const string MatchScopeGstr2BVs3B = "GSTR2B_VS_3B";

        private static string ReconConnectionString =>
            string.IsNullOrWhiteSpace(AppGlobalConfigData.Webtrans_Recon_MSSQL_Conn)
                ? RafaiWFOrmConfig.Main_MSSQL_Conn
                : AppGlobalConfigData.Webtrans_Recon_MSSQL_Conn;

        private static string ReconSourceLabel =>
            string.IsNullOrWhiteSpace(AppGlobalConfigData.Webtrans_Recon_Label)
                ? "MAIN"
                : AppGlobalConfigData.Webtrans_Recon_Label;

        // ------------------------------------------------------------------
        // Page load
        // ------------------------------------------------------------------
        public static Dictionary<string, string> getGstReconPageData(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRet = new Dictionary<string, string>();
            int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
            var oSession = tryGetSession(oCoreSessionData);
            string sDefaultGstin = "";
            string sSelectedGstin = normaliseGstin(get(oDataInPackets, "Gstin"));
            List<Dictionary<string, object?>> aGstins;

            using (var oConn = new SqlConnection(ReconConnectionString))
            {
                oConn.Open();
                aGstins = getGstRegistrations(oConn, nCompanyRowId);
                if (string.IsNullOrWhiteSpace(sSelectedGstin))
                {
                    var oDefault = aGstins.FirstOrDefault();
                    sSelectedGstin = oDefault != null ? normaliseGstin(oDefault["Gstin"]?.ToString()) : "";
                }
                sDefaultGstin = sSelectedGstin;
                oRet["SchemaVariant"] = getSchemaVariant(oConn);
                var oCompany = getCompanyInfo(oConn, nCompanyRowId);
                oRet["CompanyName"] = oCompany.Name;
                oRet["CompanyGstin"] = string.IsNullOrWhiteSpace(sSelectedGstin) ? oCompany.Gstin : sSelectedGstin;
                oRet["DefaultCompanyGstin"] = normaliseGstin(oCompany.Gstin);
                oRet["Settings"] = JsonConvert.SerializeObject(getSettings(nCompanyRowId));
                oRet["Imports"] = JsonConvert.SerializeObject(getImportList(nCompanyRowId, 20, sSelectedGstin));
                oRet["LatestPeriod"] = getLatestPeriod(nCompanyRowId, sSelectedGstin);
            }

            oRet["CompanyRowId"] = nCompanyRowId.ToString(CultureInfo.InvariantCulture);
            oRet["GstinList"] = JsonConvert.SerializeObject(aGstins);
            oRet["SelectedGstin"] = sSelectedGstin;
            oRet["LogisticSessionData"] = JsonConvert.SerializeObject(oSession);
            oRet["ReconSource"] = ReconSourceLabel;
            oRet["ProviderStatus"] = JsonConvert.SerializeObject(GstApiProviderRegistry.GetStatus());
            oRet["EmailProvider"] = JsonConvert.SerializeObject(ReconEmailService.GetStatus());

            oRet["AppVariables"] = "{}";
            return oRet;
        }

        public static Dictionary<string, string> getGstReconImportList(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
            string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
            return new Dictionary<string, string>
            {
                ["Imports"] = JsonConvert.SerializeObject(getImportList(nCompanyRowId, 50, sGstin))
            };
        }

        // ------------------------------------------------------------------
        // Book adapter
        // ------------------------------------------------------------------
        public static ApiOutputWrap refreshGstReconBook(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sFromDate = get(oDataInPackets, "FromDate");
                string sToDate = get(oDataInPackets, "ToDate");
                string sOurGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                string sVariant = getSchemaVariant(oConn);
                string sProc = sVariant == "LEGACY"
                    ? "lgt_sp_recon_gst_book_extract_legacy"
                    : "lgt_sp_recon_gst_book_extract";

                using (var oCmd = new SqlCommand(sProc, oConn)
                {
                    CommandType = CommandType.StoredProcedure,
                    CommandTimeout = 180
                })
                {
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sFromDate", sFromDate);
                    oCmd.Parameters.AddWithValue("@sToDate", sToDate);
                    oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oCmd.Parameters.AddWithValue("@sOurGstin", sOurGstin ?? "");
                    if (sVariant == "LEGACY")
                        oCmd.Parameters.AddWithValue("@sBookSource", "SALES");

                    using var oReader = oCmd.ExecuteReader();
                    var aRows = readRows(oReader);
                    oRetData["Summary"] = JsonConvert.SerializeObject(aRows.FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                if (sVariant == "LEGACY")
                {
                    int nNormalised = normaliseLegacyBookRows(oConn, nCompanyRowId, sFromDate, sToDate, "SALES", nLoginUserRowId, sOurGstin);
                    oRetData["NormalisedRows"] = nNormalised.ToString(CultureInfo.InvariantCulture);
                }

                clearAutoMatches(oConn, nCompanyRowId, sFromDate, sToDate, MatchScopeBookVsGstr1, sOurGstin);
                oRetData["SchemaVariant"] = sVariant;
                oRetData["ReconSource"] = ReconSourceLabel;
                oRetData["StatusMsg"] = $"Sales book extract refreshed ({sVariant}). Re-run Book vs GSTR-1 to rebuild matches.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - refresh book extract", oRetData);
            }
        }

        public static ApiOutputWrap refreshGstReconPurchase(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sFromDate = get(oDataInPackets, "FromDate");
                string sToDate = get(oDataInPackets, "ToDate");
                string sOurGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                string sVariant = getSchemaVariant(oConn);
                if (sVariant != "LEGACY")
                {
                    oRetData["SchemaVariant"] = sVariant;
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = "The purchase adapter is implemented for the LEGACY (TBL_VMASTER) schema. Set Webtrans_Recon_MSSQL_Conn to the legacy database.",
                        DataOutPackets = oRetData
                    };
                }

                using (var oCmd = new SqlCommand("lgt_sp_recon_gst_book_extract_legacy", oConn)
                {
                    CommandType = CommandType.StoredProcedure,
                    CommandTimeout = 180
                })
                {
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sFromDate", sFromDate);
                    oCmd.Parameters.AddWithValue("@sToDate", sToDate);
                    oCmd.Parameters.AddWithValue("@sBookSource", "PURCHASE");
                    oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oCmd.Parameters.AddWithValue("@sOurGstin", sOurGstin ?? "");

                    using var oReader = oCmd.ExecuteReader();
                    var aRows = readRows(oReader);
                    oRetData["Summary"] = JsonConvert.SerializeObject(aRows.FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                int nNormalised = normaliseLegacyBookRows(oConn, nCompanyRowId, sFromDate, sToDate, "PURCHASE", nLoginUserRowId, sOurGstin);
                clearAutoMatches(oConn, nCompanyRowId, sFromDate, sToDate, MatchScopeBookVsGstr2B, sOurGstin);
                oRetData["NormalisedRows"] = nNormalised.ToString(CultureInfo.InvariantCulture);
                oRetData["SchemaVariant"] = sVariant;
                oRetData["ReconSource"] = ReconSourceLabel;
                oRetData["StatusMsg"] = $"Purchase book extract refreshed ({nNormalised} invoice number(s) normalised). Re-run Book vs GSTR-2B to rebuild matches.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - refresh purchase extract", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Import
        // ------------------------------------------------------------------
        public static ApiOutputWrap previewGstReconImport(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sSourceType = NormaliseSourceType(get(oDataInPackets, "SourceType"));
                string sFileName = get(oDataInPackets, "FileName");
                string sFileContent = get(oDataInPackets, "FileContent");
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sOurGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);

                if (string.IsNullOrWhiteSpace(sFileContent))
                    throw new InvalidOperationException("The selected file is empty.");

                if (sSourceType == "GSTR1" || sSourceType == "GSTR2B")
                    sReturnPeriod = Gstr1Parser.GetReturnPeriod(sReturnPeriod);

                if (string.IsNullOrWhiteSpace(sReturnPeriod))
                    throw new InvalidOperationException("Return period is required (yyyy-MM).");
                if (sReturnPeriod.Length != 7)
                    throw new InvalidOperationException("Return period must be in yyyy-MM format.");

                var aErrors = new List<string>();
                var aDocs = new List<ReconGstDoc>();
                var a3BRows = new List<ReconGstr3BRow>();

                if (sSourceType == "GSTR1")
                {
                    aDocs = Gstr1Parser.Parse(sFileContent, sOurGstin, sReturnPeriod, out aErrors);
                }
                else if (sSourceType == "GSTR2B")
                {
                    aDocs = Gstr2BParser.Parse(sFileContent, sOurGstin, sReturnPeriod, out aErrors);
                }
                else if (sSourceType == "GSTR3B")
                {
                    a3BRows = Gstr3BParser.Parse(sFileContent, sReturnPeriod, out aErrors);
                }
                else
                {
                    throw new InvalidOperationException("Unsupported source type. Supported values: GSTR1, GSTR2B, GSTR3B.");
                }

                var aDocGstins = aDocs
                    .Select(oDoc => (oDoc.OurGstin ?? "").Trim())
                    .Where(sGstin => !string.IsNullOrWhiteSpace(sGstin))
                    .Distinct(StringComparer.OrdinalIgnoreCase)
                    .ToList();
                var aDocPeriods = aDocs
                    .Select(oDoc => (oDoc.ReturnPeriod ?? "").Trim())
                    .Where(sPeriod => !string.IsNullOrWhiteSpace(sPeriod))
                    .Distinct(StringComparer.OrdinalIgnoreCase)
                    .ToList();

                string sDetectedGstin = aDocGstins.FirstOrDefault() ?? sOurGstin;
                string sDetectedPeriod = aDocPeriods.FirstOrDefault() ?? sReturnPeriod;
                var aWarnings = new List<string>();

                if (string.IsNullOrWhiteSpace(sOurGstin) && string.IsNullOrWhiteSpace(sDetectedGstin))
                    aWarnings.Add("No GSTIN was found in the file. Select the company GSTIN before importing.");
                else if (aDocGstins.Count == 0 && sSourceType != "GSTR3B")
                    aWarnings.Add("No GSTIN was found in the file. The selected company GSTIN will be used.");
                if (!string.IsNullOrWhiteSpace(sOurGstin) && aDocGstins.Count > 0 &&
                    aDocGstins.Any(sGstin => !string.Equals(sGstin, sOurGstin, StringComparison.OrdinalIgnoreCase)))
                {
                    string sMsg = $"The file GSTIN ({string.Join(", ", aDocGstins)}) does not match the selected GSTIN ({sOurGstin}). Select the matching GSTIN before importing.";
                    aWarnings.Add(sMsg);
                    aErrors.Add(sMsg);
                }
                if (aDocPeriods.Count == 0 && sSourceType != "GSTR3B")
                    aWarnings.Add("No return period was found in the file. The selected period will be used.");
                if (!string.IsNullOrWhiteSpace(sReturnPeriod) && aDocPeriods.Count > 0 &&
                    aDocPeriods.Any(sPeriod => !string.Equals(sPeriod, sReturnPeriod, StringComparison.OrdinalIgnoreCase)))
                    aWarnings.Add($"The file return period ({string.Join(", ", aDocPeriods)}) does not match the selected period ({sReturnPeriod}).");
                if (sSourceType == "GSTR3B")
                    aWarnings.Add("GSTR-3B files do not carry a GSTIN. The selected company GSTIN will be used.");
                if (aErrors.Count > 0)
                    aWarnings.Add($"{aErrors.Count} row(s) could not be parsed and will not be imported.");

                string sFileHash = computeSha256(sFileContent);
                using (var oConn = new SqlConnection(ReconConnectionString))
                using (var oCmd = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'GST'
                      AND source_type = @sSourceType
                      AND return_period = @sReturnPeriod
                      AND UPPER(ISNULL(gstin, '')) = @sGstin
                      AND file_hash = @sFileHash
                      AND status IN ('IMPORTED', 'PARTIAL');", oConn))
                {
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sSourceType", sSourceType);
                    oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oCmd.Parameters.AddWithValue("@sGstin", sOurGstin ?? "");
                    oCmd.Parameters.AddWithValue("@sFileHash", sFileHash);
                    oConn.Open();
                    if (oCmd.ExecuteScalar() != null)
                        aWarnings.Add("This exact file has already been imported for this company and period. Use replace/delete before importing it again.");
                }

                decimal nTaxable = aDocs.Sum(oDoc => oDoc.TaxableValue) + a3BRows.Sum(oRow => oRow.TaxableValue);
                decimal nIgst = aDocs.Sum(oDoc => oDoc.Igst) + a3BRows.Sum(oRow => oRow.Igst);
                decimal nCgst = aDocs.Sum(oDoc => oDoc.Cgst) + a3BRows.Sum(oRow => oRow.Cgst);
                decimal nSgst = aDocs.Sum(oDoc => oDoc.Sgst) + a3BRows.Sum(oRow => oRow.Sgst);
                decimal nCess = aDocs.Sum(oDoc => oDoc.Cess) + a3BRows.Sum(oRow => oRow.Cess);
                decimal nInvoice = aDocs.Sum(oDoc => oDoc.InvoiceValue);
                int nLineCount = aDocs.Sum(oDoc => oDoc.Lines.Count);

                var aPreviewRows = aDocs
                    .Take(10)
                    .Select(oDoc => (object)new
                    {
                        DocNo = oDoc.DocNo,
                        DocDate = oDoc.DocDate?.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture),
                        Section = oDoc.Section,
                        Party = oDoc.CounterpartyName,
                        Gstin = oDoc.CounterpartyGstin,
                        Taxable = oDoc.TaxableValue,
                        Tax = oDoc.Igst + oDoc.Cgst + oDoc.Sgst + oDoc.Cess
                    })
                    .ToList();
                if (sSourceType == "GSTR3B")
                {
                    aPreviewRows = a3BRows
                        .Take(10)
                        .Select(oRow => (object)new
                        {
                            DocNo = oRow.TableNo,
                            DocDate = (string?)null,
                            Section = oRow.TableNo,
                            Party = oRow.Description,
                            Gstin = sOurGstin,
                            Taxable = oRow.TaxableValue,
                            Tax = oRow.Igst + oRow.Cgst + oRow.Sgst + oRow.Cess
                        })
                        .ToList();
                }

                oRetData["SourceType"] = sSourceType;
                oRetData["FileName"] = sFileName;
                oRetData["FileHash"] = sFileHash;
                oRetData["DetectedGstin"] = sDetectedGstin;
                oRetData["DetectedPeriod"] = sDetectedPeriod;
                oRetData["DocGstins"] = JsonConvert.SerializeObject(aDocGstins);
                oRetData["DocPeriods"] = JsonConvert.SerializeObject(aDocPeriods);
                oRetData["DocumentCount"] = aDocs.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["SummaryRowCount"] = a3BRows.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["TotalRows"] = (aDocs.Count + a3BRows.Count).ToString(CultureInfo.InvariantCulture);
                oRetData["LineCount"] = nLineCount.ToString(CultureInfo.InvariantCulture);
                oRetData["TaxableValue"] = nTaxable.ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Igst"] = nIgst.ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Cgst"] = nCgst.ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Sgst"] = nSgst.ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Cess"] = nCess.ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["InvoiceValue"] = nInvoice.ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Warnings"] = JsonConvert.SerializeObject(aWarnings);
                oRetData["Errors"] = JsonConvert.SerializeObject(aErrors);
                oRetData["PreviewRows"] = JsonConvert.SerializeObject(aPreviewRows);
                oRetData["StatusMsg"] = aDocs.Count + a3BRows.Count == 0
                    ? "Preview completed, but no importable rows were found."
                    : $"Preview ready: {aDocs.Count + a3BRows.Count} row(s) found.";

                if (aDocs.Count + a3BRows.Count == 0)
                {
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = aErrors.FirstOrDefault() ?? "No importable rows were found.",
                        DataOutPackets = oRetData
                    };
                }

                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - preview import", oRetData);
            }
        }

        public static ApiOutputWrap importGstReconFile(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sSourceType = NormaliseSourceType(get(oDataInPackets, "SourceType"));
                string sFileName = get(oDataInPackets, "FileName");
                string sFileContent = get(oDataInPackets, "FileContent");
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sOurGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sReplaceBatch = get(oDataInPackets, "ReplaceBatch");
                int nReplaceImportRowId = parseInt(get(oDataInPackets, "ReplaceImportRowId"), 0);

                if (string.IsNullOrWhiteSpace(sOurGstin))
                    throw new InvalidOperationException("Select a GSTIN before importing.");
                if (string.IsNullOrWhiteSpace(sFileContent))
                    throw new InvalidOperationException("The selected file is empty.");

                if (sSourceType == "GSTR1" || sSourceType == "GSTR2B")
                {
                    sReturnPeriod = Gstr1Parser.GetReturnPeriod(sReturnPeriod);
                }
                if (string.IsNullOrWhiteSpace(sReturnPeriod))
                    throw new InvalidOperationException("Return period is required (yyyy-MM).");
                if (sReturnPeriod.Length != 7)
                    throw new InvalidOperationException("Return period must be in yyyy-MM format.");

                string sFileHash = computeSha256(sFileContent);
                DateTime dPeriodFrom = DateTime.ParseExact(sReturnPeriod + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture);
                DateTime dPeriodTo = dPeriodFrom.AddMonths(1).AddDays(-1);

                var aErrors = new List<string>();
                List<ReconGstDoc> aDocs = new List<ReconGstDoc>();
                List<ReconGstr3BRow> a3BRows = new List<ReconGstr3BRow>();

                if (sSourceType == "GSTR1")
                {
                    aDocs = Gstr1Parser.Parse(sFileContent, sOurGstin, sReturnPeriod, out aErrors);
                }
                else if (sSourceType == "GSTR2B")
                {
                    aDocs = Gstr2BParser.Parse(sFileContent, sOurGstin, sReturnPeriod, out aErrors);
                }
                else if (sSourceType == "GSTR3B")
                {
                    a3BRows = Gstr3BParser.Parse(sFileContent, sReturnPeriod, out aErrors);
                }
                else
                {
                    throw new InvalidOperationException("Unsupported source type. Supported values: GSTR1, GSTR2B, GSTR3B.");
                }

                if (sSourceType != "GSTR3B")
                {
                    var aFileGstins = aDocs
                        .Select(oDoc => normaliseGstin(oDoc.OurGstin))
                        .Where(sGstin => !string.IsNullOrWhiteSpace(sGstin))
                        .Distinct(StringComparer.OrdinalIgnoreCase)
                        .ToList();
                    if (aFileGstins.Any(sGstin => !string.Equals(sGstin, sOurGstin, StringComparison.OrdinalIgnoreCase)))
                        throw new InvalidOperationException($"The file GSTIN ({string.Join(", ", aFileGstins)}) does not match the selected GSTIN ({sOurGstin}). Select the matching GSTIN before importing.");
                }

                int nTotalRows = aDocs.Count + a3BRows.Count;
                if (nTotalRows == 0)
                {
                    oRetData["ErrorReport"] = JsonConvert.SerializeObject(aErrors);
                    oRetData["TotalRows"] = "0";
                    oRetData["SuccessRows"] = "0";
                    oRetData["ErrorRows"] = Math.Max(aErrors.Count, 1).ToString(CultureInfo.InvariantCulture);
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = aErrors.FirstOrDefault() ?? "No importable rows were found.",
                        DataOutPackets = oRetData
                    };
                }

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();

                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, sOurGstin, oTransaction);

                int nActiveImportRowId = 0;
                using (var oActive = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'GST'
                      AND source_type = @sSourceType
                      AND return_period = @sReturnPeriod
                      AND UPPER(ISNULL(gstin, '')) = @sOurGstin
                      AND is_active = 1
                      AND is_deleted = 0
                    ORDER BY row_id DESC;", oConn, oTransaction))
                {
                    oActive.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oActive.Parameters.AddWithValue("@sSourceType", sSourceType);
                    oActive.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oActive.Parameters.AddWithValue("@sOurGstin", sOurGstin);
                    object? oValue = oActive.ExecuteScalar();
                    if (oValue != null) nActiveImportRowId = Convert.ToInt32(oValue, CultureInfo.InvariantCulture);
                }

                int nImportToReplace = nReplaceImportRowId;
                if (nActiveImportRowId > 0 && nImportToReplace == 0)
                {
                    oTransaction.Rollback();
                    oRetData["ErrorReport"] = JsonConvert.SerializeObject(new[] { "An active import already exists for this return and period." });
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = "An active import already exists for this return and period. Use Replace on the import history row.",
                        DataOutPackets = oRetData
                    };
                }

                if (nImportToReplace > 0)
                {
                    validateImportForReplacement(oConn, oTransaction, nCompanyRowId, nImportToReplace, sSourceType, sReturnPeriod);
                    removeImportData(oConn, oTransaction, nCompanyRowId, nImportToReplace);
                }

                int nVersionNo = nextImportVersion(oConn, oTransaction, nCompanyRowId, sSourceType, sReturnPeriod);
                int nImportRowId = insertImport(oConn, oTransaction, nCompanyRowId, sSourceType, sReturnPeriod,
                    dPeriodFrom, dPeriodTo, sOurGstin, sFileName, sFileHash, nLoginUserRowId, nTotalRows,
                    aErrors.Count, nVersionNo, nImportToReplace, sFileContent);

                foreach (var oDoc in aDocs)
                {
                    int nDocRowId = insertGstDoc(oConn, oTransaction, nImportRowId, nCompanyRowId, sSourceType, oDoc, nLoginUserRowId);
                    foreach (var oLine in oDoc.Lines)
                    {
                        insertGstDocLine(oConn, oTransaction, nDocRowId, oLine);
                    }
                }

                foreach (var oRow in a3BRows)
                {
                    insertGstr3BRow(oConn, oTransaction, nImportRowId, nCompanyRowId, sOurGstin, sReturnPeriod, oRow, nLoginUserRowId);
                }

                insertImportErrors(oConn, oTransaction, nImportRowId, nCompanyRowId, aErrors);
                updateImportStatus(oConn, oTransaction, nImportRowId, aDocs.Count + a3BRows.Count, aErrors);

                if (nImportToReplace > 0)
                {
                    using var oSupersede = new SqlCommand(@"
                        UPDATE TBL_RECON_IMPORT
                        SET status = 'REPLACED',
                            is_active = 0,
                            superseded_by_import_id = @nNewImportRowId
                        WHERE row_id = @nOldImportRowId
                          AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                    oSupersede.Parameters.AddWithValue("@nNewImportRowId", nImportRowId);
                    oSupersede.Parameters.AddWithValue("@nOldImportRowId", nImportToReplace);
                    oSupersede.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSupersede.ExecuteNonQuery();
                }

                oTransaction.Commit();

                /* The imported return invalidates the automatic rows produced
                   from the previous version of that return.  Manual decisions
                   are preserved. */
                clearAutoMatchesForSource(oConn, nCompanyRowId, sReturnPeriod, sSourceType, sOurGstin);

                oRetData["ImportRowId"] = nImportRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["VersionNo"] = nVersionNo.ToString(CultureInfo.InvariantCulture);
                oRetData["TotalRows"] = nTotalRows.ToString(CultureInfo.InvariantCulture);
                oRetData["SuccessRows"] = (aDocs.Count + a3BRows.Count).ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorRows"] = aErrors.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorReport"] = JsonConvert.SerializeObject(aErrors);
                oRetData["StatusMsg"] = $"Imported version {nVersionNo} ({aDocs.Count + a3BRows.Count} row(s)) from {sFileName}.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - import file", oRetData);
            }
        }

        public static ApiOutputWrap previewGstReconPurchaseRegister(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sFileName = get(oDataInPackets, "FileName");
                string sFileContent = get(oDataInPackets, "FileContent");
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sOurGstin = get(oDataInPackets, "Gstin");

                if (string.IsNullOrWhiteSpace(sFileContent))
                    throw new InvalidOperationException("The selected purchase register file is empty.");
                if (string.IsNullOrWhiteSpace(sReturnPeriod) || sReturnPeriod.Length != 7)
                    throw new InvalidOperationException("Return period is required in yyyy-MM format.");

                var aDocs = PurchaseRegisterParser.Parse(sFileContent, sOurGstin, sReturnPeriod, out List<string> aErrors);
                var aWarnings = new List<string>();
                if (string.IsNullOrWhiteSpace(sOurGstin))
                    aWarnings.Add("Select the company GSTIN before importing. It is needed to match purchase invoices with GSTR-2B.");
                int nNoGstin = aDocs.Count(oDoc => string.IsNullOrWhiteSpace(oDoc.CounterpartyGstin));
                if (nNoGstin > 0)
                    aWarnings.Add($"{nNoGstin} row(s) have no supplier GSTIN and cannot be matched automatically.");
                int nNoDate = aDocs.Count(oDoc => !oDoc.DocDate.HasValue);
                if (nNoDate > 0)
                    aWarnings.Add($"{nNoDate} row(s) have no readable invoice date. Date tolerance matching will not work for them.");
                if (aErrors.Count > 0)
                    aWarnings.Add($"{aErrors.Count} row(s) have warnings or could not be imported. Review the error list.");

                string sFileHash = computeSha256(sFileContent);
                using (var oConn = new SqlConnection(ReconConnectionString))
                using (var oCmd = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'GST'
                      AND source_type = 'PURCHASE_BOOK'
                      AND return_period = @sReturnPeriod
                      AND UPPER(ISNULL(gstin, '')) = @sGstin
                      AND file_hash = @sFileHash
                      AND status IN ('IMPORTED', 'PARTIAL');", oConn))
                {
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oCmd.Parameters.AddWithValue("@sGstin", normaliseGstin(sOurGstin));
                    oCmd.Parameters.AddWithValue("@sFileHash", sFileHash);
                    oConn.Open();
                    if (oCmd.ExecuteScalar() != null)
                        aWarnings.Add("This exact purchase register has already been imported for this company and period.");
                }

                var aPreviewRows = aDocs.Take(10).Select(oDoc => (object)new
                {
                    DocNo = oDoc.DocNo,
                    DocDate = oDoc.DocDate?.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture),
                    Section = "PURCHASE",
                    Party = oDoc.CounterpartyName,
                    Gstin = oDoc.CounterpartyGstin,
                    Taxable = oDoc.TaxableValue,
                    Tax = oDoc.Igst + oDoc.Cgst + oDoc.Sgst + oDoc.Cess
                }).ToList();

                oRetData["SourceType"] = "PURCHASE_BOOK";
                oRetData["FileName"] = sFileName;
                oRetData["FileHash"] = sFileHash;
                oRetData["DetectedGstin"] = sOurGstin;
                oRetData["DetectedPeriod"] = sReturnPeriod;
                oRetData["TotalRows"] = aDocs.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["TaxableValue"] = aDocs.Sum(oDoc => oDoc.TaxableValue).ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Igst"] = aDocs.Sum(oDoc => oDoc.Igst).ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Cgst"] = aDocs.Sum(oDoc => oDoc.Cgst).ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Sgst"] = aDocs.Sum(oDoc => oDoc.Sgst).ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Cess"] = aDocs.Sum(oDoc => oDoc.Cess).ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["InvoiceValue"] = aDocs.Sum(oDoc => oDoc.InvoiceValue).ToString("0.00", CultureInfo.InvariantCulture);
                oRetData["Warnings"] = JsonConvert.SerializeObject(aWarnings);
                oRetData["Errors"] = JsonConvert.SerializeObject(aErrors);
                oRetData["PreviewRows"] = JsonConvert.SerializeObject(aPreviewRows);
                oRetData["StatusMsg"] = aDocs.Count == 0
                    ? "Preview completed, but no purchase rows were found."
                    : $"Preview ready: {aDocs.Count} purchase row(s) found.";
                if (aDocs.Count == 0)
                {
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = aErrors.FirstOrDefault() ?? "No purchase rows were found.",
                        DataOutPackets = oRetData
                    };
                }
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - preview purchase register", oRetData);
            }
        }

        public static ApiOutputWrap importGstReconPurchaseRegister(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sFileName = get(oDataInPackets, "FileName");
                string sFileContent = get(oDataInPackets, "FileContent");
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sOurGstin = get(oDataInPackets, "Gstin");
                int nReplaceImportRowId = parseInt(get(oDataInPackets, "ReplaceImportRowId"), 0);

                if (string.IsNullOrWhiteSpace(sFileContent))
                    throw new InvalidOperationException("The selected purchase register file is empty.");
                if (string.IsNullOrWhiteSpace(sReturnPeriod) || sReturnPeriod.Length != 7)
                    throw new InvalidOperationException("Return period is required in yyyy-MM format.");
                if (string.IsNullOrWhiteSpace(sOurGstin))
                    throw new InvalidOperationException("Select the company GSTIN before importing the purchase register.");

                var aDocs = PurchaseRegisterParser.Parse(sFileContent, sOurGstin, sReturnPeriod, out List<string> aErrors);
                if (aDocs.Count == 0)
                {
                    oRetData["ErrorReport"] = JsonConvert.SerializeObject(aErrors);
                    oRetData["TotalRows"] = "0";
                    oRetData["SuccessRows"] = "0";
                    oRetData["ErrorRows"] = Math.Max(aErrors.Count, 1).ToString(CultureInfo.InvariantCulture);
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = aErrors.FirstOrDefault() ?? "No purchase rows were found.",
                        DataOutPackets = oRetData
                    };
                }

                string sFileHash = computeSha256(sFileContent);
                DateTime dPeriodFrom = DateTime.ParseExact(sReturnPeriod + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture);
                DateTime dPeriodTo = dPeriodFrom.AddMonths(1).AddDays(-1);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                string sVariant = getSchemaVariant(oConn);
                using var oTransaction = oConn.BeginTransaction();
                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, sOurGstin, oTransaction);

                int nActiveImportRowId = 0;
                using (var oActive = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'GST'
                      AND source_type = 'PURCHASE_BOOK'
                      AND return_period = @sReturnPeriod
                      AND UPPER(ISNULL(gstin, '')) = @sOurGstin
                      AND is_active = 1
                      AND is_deleted = 0
                    ORDER BY row_id DESC;", oConn, oTransaction))
                {
                    oActive.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oActive.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oActive.Parameters.AddWithValue("@sOurGstin", normaliseGstin(sOurGstin));
                    object? oValue = oActive.ExecuteScalar();
                    if (oValue != null) nActiveImportRowId = Convert.ToInt32(oValue, CultureInfo.InvariantCulture);
                }

                int nImportToReplace = nReplaceImportRowId;
                if (nActiveImportRowId > 0 && nImportToReplace == 0)
                {
                    oTransaction.Rollback();
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = "An active purchase register already exists for this period. Use Replace on the import history row.",
                        DataOutPackets = oRetData
                    };
                }
                if (nImportToReplace > 0)
                {
                    validateImportForReplacement(oConn, oTransaction, nCompanyRowId, nImportToReplace, "PURCHASE_BOOK", sReturnPeriod);
                    removeImportData(oConn, oTransaction, nCompanyRowId, nImportToReplace);
                }

                int nVersionNo = nextImportVersion(oConn, oTransaction, nCompanyRowId, "PURCHASE_BOOK", sReturnPeriod);
                int nImportRowId = insertImport(oConn, oTransaction, nCompanyRowId, "PURCHASE_BOOK", sReturnPeriod,
                    dPeriodFrom, dPeriodTo, sOurGstin, sFileName, sFileHash, nLoginUserRowId, aDocs.Count,
                    aErrors.Count, nVersionNo, nImportToReplace, sFileContent);

                for (int i = 0; i < aDocs.Count; i++)
                {
                    insertBookDoc(oConn, oTransaction, nImportRowId, nCompanyRowId, sVariant, aDocs[i], i + 1, nLoginUserRowId);
                }

                insertImportErrors(oConn, oTransaction, nImportRowId, nCompanyRowId, aErrors);
                updateImportStatus(oConn, oTransaction, nImportRowId, aDocs.Count, aErrors);

                if (nImportToReplace > 0)
                {
                    using var oSupersede = new SqlCommand(@"
                        UPDATE TBL_RECON_IMPORT
                        SET status = 'REPLACED',
                            is_active = 0,
                            superseded_by_import_id = @nNewImportRowId
                        WHERE row_id = @nOldImportRowId
                          AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                    oSupersede.Parameters.AddWithValue("@nNewImportRowId", nImportRowId);
                    oSupersede.Parameters.AddWithValue("@nOldImportRowId", nImportToReplace);
                    oSupersede.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSupersede.ExecuteNonQuery();
                }

                oTransaction.Commit();
                clearAutoMatchesForSource(oConn, nCompanyRowId, sReturnPeriod, "PURCHASE_BOOK", getSelectedGstin(oDataInPackets, nCompanyRowId));

                oRetData["ImportRowId"] = nImportRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["VersionNo"] = nVersionNo.ToString(CultureInfo.InvariantCulture);
                oRetData["TotalRows"] = aDocs.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["SuccessRows"] = aDocs.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorRows"] = aErrors.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorReport"] = JsonConvert.SerializeObject(aErrors);
                oRetData["StatusMsg"] = $"Imported purchase register version {nVersionNo} ({aDocs.Count} row(s)) from {sFileName}.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - import purchase register", oRetData);
            }
        }

        public static ApiOutputWrap fetchGstReconApiStatement(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnType = get(oDataInPackets, "ReturnType");
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = get(oDataInPackets, "Gstin");
                var oProvider = GstApiProviderRegistry.Current;
                var oStatus = oProvider.GetStatus();
                if (!oStatus.IsConfigured)
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = string.IsNullOrWhiteSpace(oStatus.Message)
                            ? "No GST API provider is configured. Upload the portal JSON file instead."
                            : oStatus.Message,
                        DataOutPackets = oRetData
                    };
                if (!oProvider.Supports(sReturnType))
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = "The configured GST API provider does not support this return type.",
                        DataOutPackets = oRetData
                    };

                var oResult = oProvider.FetchStatement(new GstProviderStatementRequest
                {
                    CompanyRowId = nCompanyRowId,
                    Gstin = sGstin,
                    ReturnType = sReturnType,
                    ReturnPeriod = sReturnPeriod
                });
                if (!oResult.Success)
                {
                    return new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = string.IsNullOrWhiteSpace(oResult.Message) ? "The provider did not return a statement." : oResult.Message,
                        DataOutPackets = oRetData
                    };
                }
                oRetData["FileName"] = oResult.FileName;
                oRetData["FileContent"] = oResult.FileContent;
                oRetData["ProviderReference"] = oResult.ProviderReference;
                oRetData["SourceType"] = NormaliseSourceType(sReturnType);
                oRetData["StatusMsg"] = "Statement fetched from the configured GST API provider. Preview it before importing.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - fetch statement from provider", oRetData);
            }
        }

        public static ApiOutputWrap deleteGstReconImport(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                int nImportRowId = parseInt(get(oDataInPackets, "ImportRowId"), 0);
                if (nImportRowId <= 0)
                    throw new InvalidOperationException("Select an import to delete.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();

                string sSourceType = "";
                string sReturnPeriod = "";
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) source_type, return_period
                    FROM TBL_RECON_IMPORT
                    WHERE row_id = @nImportRowId
                      AND company2bus_acc = @nCompanyRowId
                      AND is_deleted = 0;", oConn, oTransaction))
                {
                    oRead.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    using var oReader = oRead.ExecuteReader();
                    if (!oReader.Read())
                        throw new InvalidOperationException("The import was not found or is already deleted.");
                    sSourceType = oReader["source_type"]?.ToString() ?? "";
                    sReturnPeriod = oReader["return_period"]?.ToString() ?? "";
                }

                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, "", oTransaction);
                removeImportData(oConn, oTransaction, nCompanyRowId, nImportRowId);

                using (var oUpdate = new SqlCommand(@"
                    UPDATE TBL_RECON_IMPORT
                    SET status = 'DELETED',
                        is_active = 0,
                        is_deleted = 1,
                        deleted_on = SYSUTCDATETIME(),
                        deleted_by = @nLoginUserRowId
                    WHERE row_id = @nImportRowId
                      AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                {
                    oUpdate.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                    oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oUpdate.ExecuteNonQuery();
                }

                using (var oAudit = new SqlCommand(@"
                    INSERT INTO TBL_RECON_AUDIT
                        (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                    VALUES
                        (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'GST_IMPORT', @nImportRowId, 'DELETED',
                         NULL, NULL, 'Import deleted by user.', @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
                {
                    oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oAudit.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                    oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oAudit.ExecuteNonQuery();
                }

                oTransaction.Commit();
                clearAutoMatchesForSource(oConn, nCompanyRowId, sReturnPeriod, sSourceType, getSelectedGstin(oDataInPackets, nCompanyRowId));

                oRetData["ImportRowId"] = nImportRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["StatusMsg"] = "Import deleted and its documents removed from the active reconciliation.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - delete import", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconImportErrors(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nImportRowId = parseInt(get(oDataInPackets, "ImportRowId"), 0);
                if (nImportRowId <= 0)
                    throw new InvalidOperationException("Select an import to view errors.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                if (hasTable(oConn, "TBL_RECON_IMPORT_ERROR"))
                {
                    using var oCmd = new SqlCommand(@"
                        SELECT row_no AS RowNo, field_name AS FieldName, raw_value AS RawValue,
                               error_message AS ErrorMessage
                        FROM TBL_RECON_IMPORT_ERROR
                        WHERE company2bus_acc = @nCompanyRowId
                          AND import2recon_import = @nImportRowId
                        ORDER BY row_id;", oConn);
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                    using var oReader = oCmd.ExecuteReader();
                    oRetData["Rows"] = JsonConvert.SerializeObject(readRows(oReader));
                }
                else
                {
                    using var oCmd = new SqlCommand(@"
                        SELECT TOP (1) error_report
                        FROM TBL_RECON_IMPORT
                        WHERE row_id = @nImportRowId
                          AND company2bus_acc = @nCompanyRowId;", oConn);
                    oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    string sReport = oCmd.ExecuteScalar()?.ToString() ?? "[]";
                    var aErrors = JsonConvert.DeserializeObject<List<string>>(sReport) ?? new List<string>();
                    var aRows = aErrors.Select((sError, nIndex) => new
                    {
                        RowNo = nIndex + 1,
                        FieldName = "Parser",
                        RawValue = (string?)null,
                        ErrorMessage = sError
                    }).ToList();
                    oRetData["Rows"] = JsonConvert.SerializeObject(aRows);
                }

                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - import errors", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconPeriodStatus(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = get(oDataInPackets, "Gstin");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasTable(oConn, "TBL_RECON_PERIOD"))
                {
                    oRetData["Status"] = "DRAFT";
                    oRetData["StatusMsg"] = "Period status table is not installed; showing the default draft state.";
                    return success(oRetData);
                }

                using var oCmd = new SqlCommand(@"
                    SELECT TOP (1)
                        row_id AS PeriodRowId, status AS Status,
                        CONVERT(VARCHAR(19), prepared_on, 120) AS PreparedOn,
                        CONVERT(VARCHAR(19), reviewed_on, 120) AS ReviewedOn,
                        CONVERT(VARCHAR(19), locked_on, 120) AS LockedOn,
                        reopen_reason AS ReopenReason, remarks AS Remarks
                    FROM TBL_RECON_PERIOD
                    WHERE company2bus_acc = @nCompanyRowId
                      AND return_period = @sReturnPeriod
                      AND (@sGstin = '' OR gstin IS NULL OR gstin = @sGstin)
                    ORDER BY CASE WHEN ISNULL(gstin, '') = @sGstin THEN 0 ELSE 1 END, row_id DESC;", oConn);
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
                oCmd.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                using var oReader = oCmd.ExecuteReader();
                var aRows = readRows(oReader);
                var oRow = aRows.FirstOrDefault();
                oRetData["Status"] = oRow?["Status"]?.ToString() ?? "DRAFT";
                oRetData["Period"] = JsonConvert.SerializeObject(oRow ?? new Dictionary<string, object?> { ["Status"] = "DRAFT" });
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - period status", oRetData);
            }
        }

        public static ApiOutputWrap saveGstReconPeriodStatus(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = get(oDataInPackets, "Gstin");
                string sStatus = get(oDataInPackets, "Status").ToUpperInvariant();
                string sReason = get(oDataInPackets, "Reason");
                string sRemarks = get(oDataInPackets, "Remarks");

                if (string.IsNullOrWhiteSpace(sReturnPeriod))
                    throw new InvalidOperationException("Return period is required.");
                if (!new[] { "DRAFT", "IN_REVIEW", "APPROVED", "LOCKED" }.Contains(sStatus))
                    throw new InvalidOperationException("Status must be DRAFT, IN_REVIEW, APPROVED or LOCKED.");
                if (sStatus == "DRAFT" && string.IsNullOrWhiteSpace(sReason))
                    throw new InvalidOperationException("A reopen reason is required when moving a period back to draft.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasTable(oConn, "TBL_RECON_PERIOD"))
                    throw new InvalidOperationException("The period status table is not installed. Run the Phase 1 reconciliation migration first.");

                using var oTransaction = oConn.BeginTransaction();
                int nPeriodRowId = 0;
                string sOldStatus = "";
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) row_id, status
                    FROM TBL_RECON_PERIOD
                    WHERE company2bus_acc = @nCompanyRowId
                      AND return_period = @sReturnPeriod
                      AND (@sGstin = '' OR gstin IS NULL OR gstin = @sGstin)
                    ORDER BY CASE WHEN ISNULL(gstin, '') = @sGstin THEN 0 ELSE 1 END, row_id DESC;", oConn, oTransaction))
                {
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oRead.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oRead.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oReader = oRead.ExecuteReader();
                    if (oReader.Read())
                    {
                        nPeriodRowId = Convert.ToInt32(oReader["row_id"], CultureInfo.InvariantCulture);
                        sOldStatus = oReader["status"]?.ToString() ?? "";
                    }
                }

                if (nPeriodRowId == 0)
                {
                    using var oInsert = new SqlCommand(@"
                        INSERT INTO TBL_RECON_PERIOD
                        (
                            row_id, company2bus_acc, gstin, return_period, status,
                            prepared_by, prepared_on, reviewed_by, reviewed_on, locked_by, locked_on,
                            reopened_by, reopened_on, reopen_reason, remarks, create_user
                        )
                        OUTPUT INSERTED.row_id
                        VALUES
                        (
                            NEXT VALUE FOR seq_RECON_PERIOD, @nCompanyRowId, @sGstin, @sReturnPeriod, @sStatus,
                            CASE WHEN @sStatus = 'IN_REVIEW' THEN @nLoginUserRowId END,
                            CASE WHEN @sStatus = 'IN_REVIEW' THEN SYSUTCDATETIME() END,
                            CASE WHEN @sStatus = 'APPROVED' THEN @nLoginUserRowId END,
                            CASE WHEN @sStatus = 'APPROVED' THEN SYSUTCDATETIME() END,
                            CASE WHEN @sStatus = 'LOCKED' THEN @nLoginUserRowId END,
                            CASE WHEN @sStatus = 'LOCKED' THEN SYSUTCDATETIME() END,
                            NULL, NULL, NULL, @sRemarks, @nLoginUserRowId
                        );", oConn, oTransaction);
                    oInsert.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oInsert.Parameters.AddWithValue("@sGstin", string.IsNullOrWhiteSpace(sGstin) ? DBNull.Value : sGstin);
                    oInsert.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oInsert.Parameters.AddWithValue("@sStatus", sStatus);
                    oInsert.Parameters.AddWithValue("@sRemarks", (object?)sRemarks ?? DBNull.Value);
                    oInsert.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    nPeriodRowId = Convert.ToInt32(oInsert.ExecuteScalar(), CultureInfo.InvariantCulture);
                }
                else
                {
                    using var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_PERIOD
                        SET status = @sStatus,
                            prepared_by = CASE WHEN @sStatus = 'IN_REVIEW' THEN @nLoginUserRowId ELSE prepared_by END,
                            prepared_on = CASE WHEN @sStatus = 'IN_REVIEW' THEN SYSUTCDATETIME() ELSE prepared_on END,
                            reviewed_by = CASE WHEN @sStatus = 'APPROVED' THEN @nLoginUserRowId ELSE reviewed_by END,
                            reviewed_on = CASE WHEN @sStatus = 'APPROVED' THEN SYSUTCDATETIME() ELSE reviewed_on END,
                            locked_by = CASE WHEN @sStatus = 'LOCKED' THEN @nLoginUserRowId ELSE locked_by END,
                            locked_on = CASE WHEN @sStatus = 'LOCKED' THEN SYSUTCDATETIME() ELSE locked_on END,
                            reopened_by = CASE WHEN @sStatus = 'DRAFT' THEN @nLoginUserRowId ELSE reopened_by END,
                            reopened_on = CASE WHEN @sStatus = 'DRAFT' THEN SYSUTCDATETIME() ELSE reopened_on END,
                            reopen_reason = CASE WHEN @sStatus = 'DRAFT' THEN @sReason ELSE reopen_reason END,
                            remarks = COALESCE(@sRemarks, remarks),
                            modify_date = SYSUTCDATETIME(),
                            modify_user = @nLoginUserRowId
                        WHERE row_id = @nPeriodRowId
                          AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                    oUpdate.Parameters.AddWithValue("@sStatus", sStatus);
                    oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oUpdate.Parameters.AddWithValue("@sReason", (object?)sReason ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@sRemarks", (object?)sRemarks ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nPeriodRowId", nPeriodRowId);
                    oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oUpdate.ExecuteNonQuery();
                }

                using (var oAudit = new SqlCommand(@"
                    INSERT INTO TBL_RECON_AUDIT
                        (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                    VALUES
                        (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'PERIOD', @nPeriodRowId, @sStatus,
                         @sOldStatus, @sStatus, @sReason, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
                {
                    oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oAudit.Parameters.AddWithValue("@nPeriodRowId", nPeriodRowId > 0 ? nPeriodRowId : 0);
                    oAudit.Parameters.AddWithValue("@sStatus", sStatus);
                    oAudit.Parameters.AddWithValue("@sOldStatus", (object?)sOldStatus ?? DBNull.Value);
                    oAudit.Parameters.AddWithValue("@sReason", (object?)sReason ?? DBNull.Value);
                    oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oAudit.ExecuteNonQuery();
                }

                oTransaction.Commit();
                oRetData["Status"] = sStatus;
                oRetData["StatusMsg"] = $"Period moved to {sStatus.Replace('_', ' ')}.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - save period status", oRetData);
            }
        }

        public static ApiOutputWrap saveGstReconGstr3BManual(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sOurGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sRows = get(oDataInPackets, "Rows");
                if (string.IsNullOrWhiteSpace(sReturnPeriod))
                    throw new InvalidOperationException("Return period is required.");
                if (string.IsNullOrWhiteSpace(sRows))
                    throw new InvalidOperationException("Enter at least one GSTR-3B row.");

                List<ReconGstr3BRow> aRows;
                try
                {
                    aRows = JsonConvert.DeserializeObject<List<ReconGstr3BRow>>(sRows) ?? new List<ReconGstr3BRow>();
                }
                catch (Exception oException)
                {
                    throw new InvalidOperationException("The GSTR-3B rows are not valid JSON: " + oException.Message);
                }
                aRows = aRows.Where(oRow => !string.IsNullOrWhiteSpace(oRow.TableNo)).ToList();
                if (aRows.Count == 0)
                    throw new InvalidOperationException("Enter at least one GSTR-3B table row with a table number.");

                string sHash = computeSha256(sRows);
                DateTime dPeriodFrom = DateTime.ParseExact(sReturnPeriod + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture);
                DateTime dPeriodTo = dPeriodFrom.AddMonths(1).AddDays(-1);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();
                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, sOurGstin, oTransaction);

                int nOldImportRowId = 0;
                using (var oOld = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'GST'
                      AND source_type = 'GSTR3B'
                      AND return_period = @sReturnPeriod
                      AND UPPER(ISNULL(gstin, '')) = @sOurGstin
                      AND is_active = 1
                      AND is_deleted = 0
                    ORDER BY row_id DESC;", oConn, oTransaction))
                {
                    oOld.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oOld.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oOld.Parameters.AddWithValue("@sOurGstin", normaliseGstin(sOurGstin));
                    object? oValue = oOld.ExecuteScalar();
                    if (oValue != null) nOldImportRowId = Convert.ToInt32(oValue, CultureInfo.InvariantCulture);
                }

                if (nOldImportRowId > 0)
                    removeImportData(oConn, oTransaction, nCompanyRowId, nOldImportRowId);

                int nVersionNo = nextImportVersion(oConn, oTransaction, nCompanyRowId, "GSTR3B", sReturnPeriod);
                int nImportRowId = insertImport(oConn, oTransaction, nCompanyRowId, "GSTR3B", sReturnPeriod,
                    dPeriodFrom, dPeriodTo, sOurGstin, "Manual GSTR-3B entry", sHash, nLoginUserRowId,
                    aRows.Count, 0, nVersionNo, nOldImportRowId, sRows);

                foreach (var oRow in aRows)
                    insertGstr3BRow(oConn, oTransaction, nImportRowId, nCompanyRowId, sOurGstin, sReturnPeriod, oRow, nLoginUserRowId);

                updateImportStatus(oConn, oTransaction, nImportRowId, aRows.Count, new List<string>());

                if (nOldImportRowId > 0)
                {
                    using var oSupersede = new SqlCommand(@"
                        UPDATE TBL_RECON_IMPORT
                        SET status = 'REPLACED', is_active = 0, superseded_by_import_id = @nNewImportRowId,
                            modify_date = SYSUTCDATETIME(), modify_user = @nLoginUserRowId
                        WHERE row_id = @nOldImportRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                    oSupersede.Parameters.AddWithValue("@nNewImportRowId", nImportRowId);
                    oSupersede.Parameters.AddWithValue("@nOldImportRowId", nOldImportRowId);
                    oSupersede.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSupersede.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oSupersede.ExecuteNonQuery();
                }

                oTransaction.Commit();
                clearAutoMatchesForSource(oConn, nCompanyRowId, sReturnPeriod, "GSTR3B", sOurGstin);

                oRetData["ImportRowId"] = nImportRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["VersionNo"] = nVersionNo.ToString(CultureInfo.InvariantCulture);
                oRetData["StatusMsg"] = $"GSTR-3B version {nVersionNo} saved with {aRows.Count} row(s).";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - manual GSTR-3B", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Matching
        // ------------------------------------------------------------------
        public static ApiOutputWrap runGstReconMatch(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sMatchScope = get(oDataInPackets, "MatchScope");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsGstr1;

                string sProc =
                    sMatchScope == MatchScopeGstr1Vs3B ? "lgt_sp_recon_gstr3b_control_run"
                    : sMatchScope == MatchScopeGstr2BVs3B ? "lgt_sp_recon_gstr2b_3b_control_run"
                    : sMatchScope == MatchScopeBookVsGstr2B ? "lgt_sp_recon_gst_match_run_2b"
                    : "lgt_sp_recon_gst_match_run";

                using var oConn = new SqlConnection(ReconConnectionString);
                using var oCmd = new SqlCommand(sProc, oConn)
                {
                    CommandType = CommandType.StoredProcedure,
                    CommandTimeout = 300
                };
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                oCmd.Parameters.AddWithValue("@sOurGstin", sGstin);
                if (sMatchScope != MatchScopeGstr1Vs3B && sMatchScope != MatchScopeGstr2BVs3B)
                {
                    oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope);
                }
                oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);

                oConn.Open();
                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, sGstin);
                using (var oReader = oCmd.ExecuteReader())
                {
                    var aRows = readRows(oReader);
                    oRetData["Summary"] = JsonConvert.SerializeObject(aRows.FirstOrDefault() ?? new Dictionary<string, object?>());
                }
                oRetData["MatchScope"] = sMatchScope;

                string sAgentNote = "";
                try
                {
                    var oAgentSummary = GstReconExceptionAgent.AnalyzePeriod(oConn, nCompanyRowId, sReturnPeriod, null, nLoginUserRowId, sGstin);
                    oRetData["AgentSummary"] = JsonConvert.SerializeObject(oAgentSummary);
                    sAgentNote = $" AI exception review flagged {oAgentSummary.ExceptionsFound} item(s).";
                }
                catch (Exception oAgentException)
                {
                    sAgentNote = " AI exception review could not complete: " + oAgentException.Message;
                }

                oRetData["StatusMsg"] = (sMatchScope == MatchScopeBookVsGstr2B
                    ? "GSTR-2B match completed."
                    : sMatchScope == MatchScopeGstr2BVs3B
                        ? "GSTR-2B vs GSTR-3B ITC control completed."
                        : "Match run completed.") + sAgentNote;
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - run match", oRetData);
            }
        }

        public static ApiOutputWrap runGstReconExceptionAgent(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sMatchScope = get(oDataInPackets, "MatchScope");
                if (string.IsNullOrWhiteSpace(sReturnPeriod))
                    throw new InvalidOperationException("Return period is required (yyyy-MM).");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, sGstin);
                var oSummary = GstReconExceptionAgent.AnalyzePeriod(oConn, nCompanyRowId, sReturnPeriod,
                    string.IsNullOrWhiteSpace(sMatchScope) ? null : sMatchScope, nLoginUserRowId, sGstin);
                oRetData["Summary"] = JsonConvert.SerializeObject(oSummary);
                oRetData["ExceptionsFound"] = oSummary.ExceptionsFound.ToString(CultureInfo.InvariantCulture);
                oRetData["StatusMsg"] = $"AI exception review completed: {oSummary.ExceptionsFound} exception(s) across {oSummary.TotalRowsAnalyzed} row(s).";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - AI exception review", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconExceptionQueue(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sMatchScope = get(oDataInPackets, "MatchScope");
                string sExceptionType = get(oDataInPackets, "ExceptionType");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sMatchStatus = get(oDataInPackets, "MatchStatus");
                int nPageNo = Math.Max(1, parseInt(get(oDataInPackets, "PageNo"), 1));
                int nPageSize = Math.Min(500, Math.Max(10, parseInt(get(oDataInPackets, "PageSize"), 100)));

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasColumn(oConn, "TBL_RECON_GST_MATCH", "exception_type"))
                    throw new InvalidOperationException("The AI exception columns are not installed. Run TBL_RECON_AI_EXCEPTIONS.sql first.");

                string sWhere = @"
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.return_period = @sReturnPeriod
                      AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                      AND m.exception_type IS NOT NULL
                      AND (@sMatchScope = '' OR m.match_scope = @sMatchScope)
                      AND (@sExceptionType = '' OR m.exception_type = @sExceptionType)
                      AND (@sActionStatus = '' OR m.action_status = @sActionStatus)
                      AND (@sMatchStatus = '' OR m.match_status = @sMatchStatus)";

                using (var oCount = new SqlCommand("SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m " + sWhere, oConn))
                {
                    addExceptionQueueParameters(oCount, nCompanyRowId, sReturnPeriod, sMatchScope, sExceptionType, sActionStatus, sMatchStatus, sGstin);
                    oRetData["TotalCount"] = Convert.ToInt64(oCount.ExecuteScalar()).ToString(CultureInfo.InvariantCulture);
                }

                using (var oByType = new SqlCommand(@"
                    SELECT m.exception_type AS ExceptionType, m.exception_action AS RecommendedAction, COUNT(*) AS ExceptionCount
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.return_period = @sReturnPeriod
                      AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                      AND m.exception_type IS NOT NULL
                    GROUP BY m.exception_type, m.exception_action
                    ORDER BY COUNT(*) DESC;", oConn))
                {
                    oByType.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oByType.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
                    oByType.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oTypeReader = oByType.ExecuteReader();
                    oRetData["ByType"] = JsonConvert.SerializeObject(readRows(oTypeReader));
                }

                string sSql = @"
                    SELECT
                        m.row_id                    AS MatchRowId,
                        m.match_scope               AS MatchScope,
                        m.return_period             AS ReturnPeriod,
                        m.match_status              AS MatchStatus,
                        m.match_type                AS MatchType,
                        m.action_status             AS ActionStatus,
                        m.section                   AS Section,
                        m.exception_type            AS ExceptionType,
                        m.exception_action          AS RecommendedAction,
                        m.exception_detail          AS ExceptionDetail,
                        m.exception_confidence      AS ExceptionConfidence,
                        m.exception_candidate_row_id AS SuggestedCandidateRowId,
                        m.exception_candidate_side  AS SuggestedCandidateSide,
                        CONVERT(VARCHAR(19), m.exception_analyzed_on, 120) AS AnalyzedOn,
                        m.reason_code               AS ReasonCode,
                        m.remarks                   AS Remarks,
                        m.book_row_id               AS BookRowId,
                        COALESCE(b.doc_no,
                            CASE WHEN m.book_doc_count IS NOT NULL THEN CONCAT('AGG (', m.book_doc_count, ' docs)') END) AS BookDocNo,
                        CONVERT(VARCHAR(10), b.doc_date, 23) AS BookDocDate,
                        b.doc_type                  AS BookDocType,
                        COALESCE(b.counterparty_name, m.counterparty_name) AS BookParty,
                        COALESCE(b.counterparty_gstin, m.counterparty_gstin) AS BookGstin,
                        COALESCE(b.taxable_value,
                            CASE WHEN m.book_doc_count IS NOT NULL THEN m.book_value END) AS BookTaxable,
                        m.gst_doc2recon_gst_doc     AS PortalDocRowId,
                        COALESCE(d.doc_no,
                            CASE WHEN m.return_doc_count IS NOT NULL THEN CONCAT('AGG (', m.return_doc_count, ' docs)') END) AS PortalDocNo,
                        CONVERT(VARCHAR(10), d.doc_date, 23) AS PortalDocDate,
                        d.doc_type                  AS PortalDocType,
                        COALESCE(d.counterparty_name, m.counterparty_name) AS PortalParty,
                        COALESCE(d.counterparty_gstin, m.counterparty_gstin) AS PortalGstin,
                        COALESCE(d.taxable_value,
                            CASE WHEN m.return_doc_count IS NOT NULL THEN m.return_value END) AS PortalTaxable,
                        m.book_doc_count            AS BookDocCount,
                        m.return_doc_count          AS ReturnDocCount,
                        m.counterparty_gstin        AS MatchGstin,
                        m.counterparty_name         AS MatchParty,
                        m.book_value                AS BookValue,
                        m.return_value              AS ReturnValue,
                        m.book_tax                  AS BookTax,
                        m.return_tax                AS ReturnTax,
                        m.difference_value          AS DifferenceValue,
                        m.difference_tax            AS DifferenceTax
                    FROM TBL_RECON_GST_MATCH m
                    LEFT JOIN TBL_RECON_BOOK_DOC b ON b.row_id = m.book_row_id
                    LEFT JOIN TBL_RECON_GST_DOC d ON d.row_id = m.gst_doc2recon_gst_doc
                    " + sWhere + @"
                    ORDER BY CASE WHEN m.action_status = 'OPEN' THEN 0 ELSE 1 END,
                             ISNULL(m.exception_confidence, 0) DESC,
                             m.row_id DESC
                    OFFSET @nOffset ROWS FETCH NEXT @nPageSize ROWS ONLY;";

                using var oCmd = new SqlCommand(sSql, oConn);
                addExceptionQueueParameters(oCmd, nCompanyRowId, sReturnPeriod, sMatchScope, sExceptionType, sActionStatus, sMatchStatus, sGstin);
                oCmd.Parameters.AddWithValue("@nOffset", (nPageNo - 1) * nPageSize);
                oCmd.Parameters.AddWithValue("@nPageSize", nPageSize);
                using var oReader = oCmd.ExecuteReader();
                oRetData["Rows"] = JsonConvert.SerializeObject(readRows(oReader));
                oRetData["PageNo"] = nPageNo.ToString(CultureInfo.InvariantCulture);
                oRetData["PageSize"] = nPageSize.ToString(CultureInfo.InvariantCulture);
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - exception queue", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Workbench / summary / dashboard
        // ------------------------------------------------------------------
        public static ApiOutputWrap getGstReconWorkbench(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sMatchStatus = get(oDataInPackets, "MatchStatus");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sMatchScope = get(oDataInPackets, "MatchScope");
                string sExceptionType = get(oDataInPackets, "ExceptionType");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsGstr1;
                int nPageNo = Math.Max(1, parseInt(get(oDataInPackets, "PageNo"), 1));
                int nPageSize = Math.Min(500, Math.Max(10, parseInt(get(oDataInPackets, "PageSize"), 100)));

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                bool bPhase1 = hasColumn(oConn, "TBL_RECON_GST_MATCH", "reviewed_on");
                bool bException = hasColumn(oConn, "TBL_RECON_GST_MATCH", "exception_type");
                string sReviewColumns = bPhase1
                    ? @",
                        m.assigned_to               AS AssignedTo,
                        m.manual_origin             AS ManualOrigin,
                        CONVERT(VARCHAR(19), m.reviewed_on, 120) AS ReviewedOn,
                        CONVERT(VARCHAR(19), m.reopened_on, 120) AS ReopenedOn,
                        m.reopen_reason             AS ReopenReason,
                        CONVERT(VARCHAR(19), m.last_action_on, 120) AS LastActionOn"
                    : @",
                        m.assigned_to               AS AssignedTo,
                        CAST(NULL AS VARCHAR(40))    AS ManualOrigin,
                        CAST(NULL AS VARCHAR(19))    AS ReviewedOn,
                        CAST(NULL AS VARCHAR(19))    AS ReopenedOn,
                        CAST(NULL AS VARCHAR(500))   AS ReopenReason,
                        CAST(NULL AS VARCHAR(19))    AS LastActionOn";
                string sExceptionColumns = bException
                    ? @",
                        m.exception_type            AS ExceptionType,
                        m.exception_action          AS RecommendedAction,
                        m.exception_detail          AS ExceptionDetail,
                        m.exception_confidence      AS ExceptionConfidence,
                        m.exception_candidate_row_id AS SuggestedCandidateRowId,
                        m.exception_candidate_side  AS SuggestedCandidateSide"
                    : @",
                        CAST(NULL AS VARCHAR(40))   AS ExceptionType,
                        CAST(NULL AS VARCHAR(120))  AS RecommendedAction,
                        CAST(NULL AS NVARCHAR(1000)) AS ExceptionDetail,
                        CAST(NULL AS DECIMAL(5,2))  AS ExceptionConfidence,
                        CAST(NULL AS INT)           AS SuggestedCandidateRowId,
                        CAST(NULL AS VARCHAR(10))   AS SuggestedCandidateSide";
                string sExceptionFilter = bException
                    ? " AND (@sExceptionType = '' OR m.exception_type = @sExceptionType)"
                    : "";

                string sWhere = $@"
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = @sMatchScope
                      AND m.return_period = @sReturnPeriod
                      AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                      AND (@sMatchStatus = '' OR m.match_status = @sMatchStatus)
                      AND (@sActionStatus = '' OR m.action_status = @sActionStatus)
                      {sExceptionFilter}";

                using (var oCount = new SqlCommand("SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m " + sWhere, oConn))
                {
                    addMatchFilterParameters(oCount, nCompanyRowId, sReturnPeriod, sMatchStatus, sActionStatus, sMatchScope, sExceptionType, sGstin);
                    oRetData["TotalCount"] = Convert.ToInt64(oCount.ExecuteScalar()).ToString(CultureInfo.InvariantCulture);
                }

                string sSql = $@"
                    SELECT
                        m.row_id                    AS MatchRowId,
                        m.match_scope               AS MatchScope,
                        m.return_period             AS ReturnPeriod,
                        m.match_status              AS MatchStatus,
                        m.match_type                AS MatchType,
                        m.action_status             AS ActionStatus,
                        m.section                   AS Section,
                        m.reason_code               AS ReasonCode,
                        m.book_row_id               AS BookRowId,
                        COALESCE(b.doc_no,
                            CASE WHEN m.book_doc_count IS NOT NULL THEN CONCAT('AGG (', m.book_doc_count, ' docs)') END) AS BookDocNo,
                        CONVERT(VARCHAR(10), b.doc_date, 23) AS BookDocDate,
                        b.doc_type                  AS BookDocType,
                        COALESCE(b.counterparty_name, m.counterparty_name) AS BookParty,
                        COALESCE(b.counterparty_gstin, m.counterparty_gstin) AS BookGstin,
                        COALESCE(b.taxable_value,
                            CASE WHEN m.book_doc_count IS NOT NULL THEN m.book_value END) AS BookTaxable,
                        b.igst                      AS BookIgst,
                        b.cgst                      AS BookCgst,
                        b.sgst                      AS BookSgst,
                        b.cess                      AS BookCess,
                        b.invoice_value             AS BookInvoice,
                        m.gst_doc2recon_gst_doc     AS PortalDocRowId,
                        COALESCE(d.doc_no,
                            CASE WHEN m.return_doc_count IS NOT NULL THEN CONCAT('AGG (', m.return_doc_count, ' docs)') END) AS PortalDocNo,
                        CONVERT(VARCHAR(10), d.doc_date, 23) AS PortalDocDate,
                        d.doc_type                  AS PortalDocType,
                        COALESCE(d.counterparty_name, m.counterparty_name) AS PortalParty,
                        COALESCE(d.counterparty_gstin, m.counterparty_gstin) AS PortalGstin,
                        COALESCE(d.taxable_value,
                            CASE WHEN m.return_doc_count IS NOT NULL THEN m.return_value END) AS PortalTaxable,
                        d.igst                      AS PortalIgst,
                        d.cgst                      AS PortalCgst,
                        d.sgst                      AS PortalSgst,
                        d.cess                      AS PortalCess,
                        d.invoice_value             AS PortalInvoice,
                        m.book_doc_count            AS BookDocCount,
                        m.return_doc_count          AS ReturnDocCount,
                        m.counterparty_gstin        AS MatchGstin,
                        m.counterparty_name         AS MatchParty,
                        m.book_value                AS BookValue,
                        m.return_value              AS ReturnValue,
                        m.book_tax                  AS BookTax,
                        m.return_tax                AS ReturnTax,
                        m.difference_value          AS DifferenceValue,
                        m.difference_tax            AS DifferenceTax,
                        m.remarks                   AS Remarks
                        {sReviewColumns}
                        {sExceptionColumns}
                    FROM TBL_RECON_GST_MATCH m
                    LEFT JOIN TBL_RECON_BOOK_DOC b ON b.row_id = m.book_row_id
                    LEFT JOIN TBL_RECON_GST_DOC d ON d.row_id = m.gst_doc2recon_gst_doc
                    " + sWhere + @"
                    ORDER BY m.match_status, m.row_id DESC
                    OFFSET @nOffset ROWS FETCH NEXT @nPageSize ROWS ONLY;";

                using var oCmd = new SqlCommand(sSql, oConn);
                addMatchFilterParameters(oCmd, nCompanyRowId, sReturnPeriod, sMatchStatus, sActionStatus, sMatchScope, sExceptionType, sGstin);
                oCmd.Parameters.AddWithValue("@nOffset", (nPageNo - 1) * nPageSize);
                oCmd.Parameters.AddWithValue("@nPageSize", nPageSize);

                using var oReader = oCmd.ExecuteReader();
                oRetData["Rows"] = JsonConvert.SerializeObject(readRows(oReader));
                oRetData["PageNo"] = nPageNo.ToString(CultureInfo.InvariantCulture);
                oRetData["PageSize"] = nPageSize.ToString(CultureInfo.InvariantCulture);
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - workbench", oRetData);
            }
        }

        public static ApiOutputWrap exportGstReconWorkbench(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sMatchStatus = get(oDataInPackets, "MatchStatus");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sMatchScope = get(oDataInPackets, "MatchScope");
                string sExceptionType = get(oDataInPackets, "ExceptionType");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsGstr1;

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                bool bPhase1 = hasColumn(oConn, "TBL_RECON_GST_MATCH", "last_action_on");
                bool bException = hasColumn(oConn, "TBL_RECON_GST_MATCH", "exception_type");
                string sLastActionColumn = bPhase1
                    ? "CONVERT(VARCHAR(19), m.last_action_on, 120)"
                    : "CAST(NULL AS VARCHAR(19))";
                string sExceptionColumns = bException
                    ? @",
                        m.exception_type            AS ExceptionType,
                        m.exception_action          AS RecommendedAction,
                        m.exception_detail          AS ExceptionDetail,
                        m.exception_confidence      AS ExceptionConfidence,
                        m.exception_candidate_row_id AS SuggestedCandidateRowId,
                        m.exception_candidate_side  AS SuggestedCandidateSide"
                    : @",
                        CAST(NULL AS VARCHAR(40))   AS ExceptionType,
                        CAST(NULL AS VARCHAR(120))  AS RecommendedAction,
                        CAST(NULL AS NVARCHAR(1000)) AS ExceptionDetail,
                        CAST(NULL AS DECIMAL(5,2))  AS ExceptionConfidence,
                        CAST(NULL AS INT)           AS SuggestedCandidateRowId,
                        CAST(NULL AS VARCHAR(10))   AS SuggestedCandidateSide";
                string sExceptionFilter = bException
                    ? " AND (@sExceptionType = '' OR m.exception_type = @sExceptionType)"
                    : "";

                string sWhere = $@"
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = @sMatchScope
                      AND m.return_period = @sReturnPeriod
                      AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                      AND (@sMatchStatus = '' OR m.match_status = @sMatchStatus)
                      AND (@sActionStatus = '' OR m.action_status = @sActionStatus)
                      {sExceptionFilter}";

                string sSql = $@"
                    SELECT
                        m.row_id                    AS MatchRowId,
                        m.match_scope               AS MatchScope,
                        m.return_period             AS ReturnPeriod,
                        m.match_status              AS MatchStatus,
                        m.match_type                AS MatchType,
                        m.action_status             AS ActionStatus,
                        m.section                   AS Section,
                        m.reason_code               AS ReasonCode,
                        m.book_row_id               AS BookRowId,
                        COALESCE(b.doc_no,
                            CASE WHEN m.book_doc_count IS NOT NULL THEN CONCAT('AGG (', m.book_doc_count, ' docs)') END) AS BookDocNo,
                        CONVERT(VARCHAR(10), b.doc_date, 23) AS BookDocDate,
                        b.doc_type                  AS BookDocType,
                        COALESCE(b.counterparty_name, m.counterparty_name) AS BookParty,
                        COALESCE(b.counterparty_gstin, m.counterparty_gstin) AS BookGstin,
                        COALESCE(b.taxable_value,
                            CASE WHEN m.book_doc_count IS NOT NULL THEN m.book_value END) AS BookTaxable,
                        b.igst                      AS BookIgst,
                        b.cgst                      AS BookCgst,
                        b.sgst                      AS BookSgst,
                        b.cess                      AS BookCess,
                        b.invoice_value             AS BookInvoice,
                        m.gst_doc2recon_gst_doc     AS PortalDocRowId,
                        COALESCE(d.doc_no,
                            CASE WHEN m.return_doc_count IS NOT NULL THEN CONCAT('AGG (', m.return_doc_count, ' docs)') END) AS PortalDocNo,
                        CONVERT(VARCHAR(10), d.doc_date, 23) AS PortalDocDate,
                        d.doc_type                  AS PortalDocType,
                        COALESCE(d.counterparty_name, m.counterparty_name) AS PortalParty,
                        COALESCE(d.counterparty_gstin, m.counterparty_gstin) AS PortalGstin,
                        COALESCE(d.taxable_value,
                            CASE WHEN m.return_doc_count IS NOT NULL THEN m.return_value END) AS PortalTaxable,
                        d.igst                      AS PortalIgst,
                        d.cgst                      AS PortalCgst,
                        d.sgst                      AS PortalSgst,
                        d.cess                      AS PortalCess,
                        d.invoice_value             AS PortalInvoice,
                        m.counterparty_gstin        AS MatchGstin,
                        m.counterparty_name         AS MatchParty,
                        m.book_value                AS BookValue,
                        m.return_value              AS ReturnValue,
                        m.book_tax                  AS BookTax,
                        m.return_tax                AS ReturnTax,
                        m.difference_value          AS DifferenceValue,
                        m.difference_tax            AS DifferenceTax,
                        m.remarks                   AS Remarks,
                        {sLastActionColumn}         AS LastActionOn
                        {sExceptionColumns}
                    FROM TBL_RECON_GST_MATCH m
                    LEFT JOIN TBL_RECON_BOOK_DOC b ON b.row_id = m.book_row_id
                    LEFT JOIN TBL_RECON_GST_DOC d ON d.row_id = m.gst_doc2recon_gst_doc
                    " + sWhere + @"
                    ORDER BY m.match_status, m.row_id DESC;";

                using var oCmd = new SqlCommand(sSql, oConn) { CommandTimeout = 300 };
                addMatchFilterParameters(oCmd, nCompanyRowId, sReturnPeriod, sMatchStatus, sActionStatus, sMatchScope, sExceptionType, sGstin);
                using var oReader = oCmd.ExecuteReader();
                var aRows = readRows(oReader);
                oRetData["Rows"] = JsonConvert.SerializeObject(aRows);
                oRetData["TotalCount"] = aRows.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["MatchScope"] = sMatchScope;
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - full export", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconMatchCandidates(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nMatchRowId = parseInt(get(oDataInPackets, "MatchRowId"), 0);
                string sSearch = get(oDataInPackets, "SearchText");
                if (nMatchRowId <= 0) throw new InvalidOperationException("Select a workbench row first.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                int nBookRowId = 0;
                int nPortalRowId = 0;
                string sMatchScope = "";
                string sReturnPeriod = "";
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) book_row_id, gst_doc2recon_gst_doc, match_scope, return_period
                    FROM TBL_RECON_GST_MATCH
                    WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn))
                {
                    oRead.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    using var oReader = oRead.ExecuteReader();
                    if (!oReader.Read()) throw new InvalidOperationException("The selected workbench row was not found.");
                    nBookRowId = oReader["book_row_id"] == DBNull.Value ? 0 : Convert.ToInt32(oReader["book_row_id"], CultureInfo.InvariantCulture);
                    nPortalRowId = oReader["gst_doc2recon_gst_doc"] == DBNull.Value ? 0 : Convert.ToInt32(oReader["gst_doc2recon_gst_doc"], CultureInfo.InvariantCulture);
                    sMatchScope = oReader["match_scope"]?.ToString() ?? MatchScopeBookVsGstr1;
                    sReturnPeriod = oReader["return_period"]?.ToString() ?? "";
                }

                if (nBookRowId > 0 && nPortalRowId > 0)
                    throw new InvalidOperationException("This row is already linked on both sides. Unlink the manual match before searching again.");
                if (nBookRowId <= 0 && nPortalRowId <= 0)
                    throw new InvalidOperationException("This row has neither a book document nor a portal document to match from.");

                if (nBookRowId > 0)
                {
                    string sReturnType = sMatchScope == MatchScopeBookVsGstr2B ? "GSTR2B" : "GSTR1";
                    using var oCmd = new SqlCommand(@"
                        SELECT TOP (100)
                            d.row_id                 AS CandidateRowId,
                            'PORTAL'                 AS Side,
                            d.doc_no                 AS DocNo,
                            CONVERT(VARCHAR(10), d.doc_date, 23) AS DocDate,
                            d.doc_type               AS DocType,
                            d.counterparty_name      AS PartyName,
                            d.counterparty_gstin     AS PartyGstin,
                            d.taxable_value          AS TaxableValue,
                            d.igst                   AS Igst,
                            d.cgst                   AS Cgst,
                            d.sgst                   AS Sgst,
                            d.cess                   AS Cess,
                            d.invoice_value          AS InvoiceValue,
                            (CASE WHEN LTRIM(RTRIM(ISNULL(d.doc_no, ''))) = LTRIM(RTRIM(ISNULL(b.doc_no, ''))) THEN 40 ELSE 0 END)
                          + (CASE WHEN ABS(ISNULL(d.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= 1 THEN 30
                                  WHEN ABS(ISNULL(d.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= 10 THEN 15 ELSE 0 END)
                          + (CASE WHEN d.doc_date = b.doc_date THEN 20
                                  WHEN b.doc_date IS NOT NULL AND ABS(DATEDIFF(day, d.doc_date, b.doc_date)) <= 7 THEN 10 ELSE 0 END)
                          + (CASE WHEN ISNULL(d.counterparty_gstin, '') <> '' AND d.counterparty_gstin = b.counterparty_gstin THEN 10 ELSE 0 END)
                            AS Score
                        FROM TBL_RECON_GST_DOC d
                        LEFT JOIN TBL_RECON_BOOK_DOC b ON b.row_id = @nBookRowId
                        WHERE d.company2bus_acc = @nCompanyRowId
                          AND d.return_type = @sReturnType
                          AND d.return_period = @sReturnPeriod
                          AND (@sSearch = '' OR d.doc_no LIKE '%' + @sSearch + '%'
                               OR d.counterparty_name LIKE '%' + @sSearch + '%'
                               OR d.counterparty_gstin LIKE '%' + @sSearch + '%')
                          AND NOT EXISTS
                          (
                              SELECT 1 FROM TBL_RECON_GST_MATCH x
                              WHERE x.company2bus_acc = @nCompanyRowId
                                AND x.gst_doc2recon_gst_doc = d.row_id
                                AND x.book_row_id IS NOT NULL
                          )
                        ORDER BY Score DESC, ABS(ISNULL(d.taxable_value, 0) - ISNULL(b.taxable_value, 0)), d.doc_date DESC;", oConn);
                    oCmd.Parameters.AddWithValue("@nBookRowId", nBookRowId);
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sReturnType", sReturnType);
                    oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oCmd.Parameters.AddWithValue("@sSearch", sSearch ?? "");
                    using var oReader = oCmd.ExecuteReader();
                    oRetData["Candidates"] = JsonConvert.SerializeObject(readRows(oReader));
                    oRetData["Side"] = "PORTAL";
                }
                else
                {
                    string sBookSource = sMatchScope == MatchScopeBookVsGstr2B ? "PURCHASE" : "SALES";
                    using var oCmd = new SqlCommand(@"
                        SELECT TOP (100)
                            b.row_id                 AS CandidateRowId,
                            'BOOK'                   AS Side,
                            b.doc_no                 AS DocNo,
                            CONVERT(VARCHAR(10), b.doc_date, 23) AS DocDate,
                            b.doc_type               AS DocType,
                            b.counterparty_name      AS PartyName,
                            b.counterparty_gstin     AS PartyGstin,
                            b.taxable_value          AS TaxableValue,
                            b.igst                   AS Igst,
                            b.cgst                   AS Cgst,
                            b.sgst                   AS Sgst,
                            b.cess                   AS Cess,
                            b.invoice_value          AS InvoiceValue,
                            (CASE WHEN LTRIM(RTRIM(ISNULL(b.doc_no, ''))) = LTRIM(RTRIM(ISNULL(d.doc_no, ''))) THEN 40 ELSE 0 END)
                          + (CASE WHEN ABS(ISNULL(b.taxable_value, 0) - ISNULL(d.taxable_value, 0)) <= 1 THEN 30
                                  WHEN ABS(ISNULL(b.taxable_value, 0) - ISNULL(d.taxable_value, 0)) <= 10 THEN 15 ELSE 0 END)
                          + (CASE WHEN b.doc_date = d.doc_date THEN 20
                                  WHEN d.doc_date IS NOT NULL AND ABS(DATEDIFF(day, b.doc_date, d.doc_date)) <= 7 THEN 10 ELSE 0 END)
                          + (CASE WHEN ISNULL(b.counterparty_gstin, '') <> '' AND b.counterparty_gstin = d.counterparty_gstin THEN 10 ELSE 0 END)
                            AS Score
                        FROM TBL_RECON_BOOK_DOC b
                        LEFT JOIN TBL_RECON_GST_DOC d ON d.row_id = @nPortalRowId
                        WHERE b.company2bus_acc = @nCompanyRowId
                          AND b.book_source = @sBookSource
                          AND b.period = @sReturnPeriod
                          AND (@sSearch = '' OR b.doc_no LIKE '%' + @sSearch + '%'
                               OR b.counterparty_name LIKE '%' + @sSearch + '%'
                               OR b.counterparty_gstin LIKE '%' + @sSearch + '%')
                          AND NOT EXISTS
                          (
                              SELECT 1 FROM TBL_RECON_GST_MATCH x
                              WHERE x.company2bus_acc = @nCompanyRowId
                                AND x.book_row_id = b.row_id
                                AND x.gst_doc2recon_gst_doc IS NOT NULL
                          )
                        ORDER BY Score DESC, ABS(ISNULL(b.taxable_value, 0) - ISNULL(d.taxable_value, 0)), b.doc_date DESC;", oConn);
                    oCmd.Parameters.AddWithValue("@nPortalRowId", nPortalRowId);
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sBookSource", sBookSource);
                    oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oCmd.Parameters.AddWithValue("@sSearch", sSearch ?? "");
                    using var oReader = oCmd.ExecuteReader();
                    oRetData["Candidates"] = JsonConvert.SerializeObject(readRows(oReader));
                    oRetData["Side"] = "BOOK";
                }

                oRetData["MatchRowId"] = nMatchRowId.ToString(CultureInfo.InvariantCulture);
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - match candidates", oRetData);
            }
        }

        public static ApiOutputWrap saveGstReconManualMatch(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                int nMatchRowId = parseInt(get(oDataInPackets, "MatchRowId"), 0);
                int nCandidateRowId = parseInt(get(oDataInPackets, "CandidateRowId"), 0);
                string sReasonCode = get(oDataInPackets, "ReasonCode");
                string sNote = get(oDataInPackets, "Note");
                if (nMatchRowId <= 0 || nCandidateRowId <= 0)
                    throw new InvalidOperationException("Select a workbench row and a candidate row.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();

                int nBookRowId = 0;
                int nPortalRowId = 0;
                string sMatchScope = "";
                string sReturnPeriod = "";
                string sOriginStatus = "";
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) book_row_id, gst_doc2recon_gst_doc, match_scope, return_period, match_status
                    FROM TBL_RECON_GST_MATCH
                    WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                {
                    oRead.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    using var oReader = oRead.ExecuteReader();
                    if (!oReader.Read()) throw new InvalidOperationException("The selected workbench row was not found.");
                    nBookRowId = oReader["book_row_id"] == DBNull.Value ? 0 : Convert.ToInt32(oReader["book_row_id"], CultureInfo.InvariantCulture);
                    nPortalRowId = oReader["gst_doc2recon_gst_doc"] == DBNull.Value ? 0 : Convert.ToInt32(oReader["gst_doc2recon_gst_doc"], CultureInfo.InvariantCulture);
                    sMatchScope = oReader["match_scope"]?.ToString() ?? MatchScopeBookVsGstr1;
                    sReturnPeriod = oReader["return_period"]?.ToString() ?? "";
                    sOriginStatus = oReader["match_status"]?.ToString() ?? "";
                }

                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, get(oDataInPackets, "Gstin"), oTransaction);

                string sSide;
                if (nBookRowId <= 0)
                {
                    nBookRowId = nCandidateRowId;
                    sSide = "BOOK";
                }
                else if (nPortalRowId <= 0)
                {
                    nPortalRowId = nCandidateRowId;
                    sSide = "PORTAL";
                }
                else
                {
                    throw new InvalidOperationException("This row is already linked on both sides.");
                }

                decimal? nBookTaxable = null, nBookTax = null, nPortalTaxable = null, nPortalTax = null;
                string sBookGstin = "", sBookName = "";
                string sPortalGstin = "", sPortalName = "";

                if (nBookRowId > 0)
                {
                    using var oBook = new SqlCommand(@"
                        SELECT TOP (1) counterparty_gstin, counterparty_name, taxable_value, invoice_value,
                                       igst, cgst, sgst, cess
                        FROM TBL_RECON_BOOK_DOC
                        WHERE row_id = @nBookRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                    oBook.Parameters.AddWithValue("@nBookRowId", nBookRowId);
                    oBook.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    using var oReader = oBook.ExecuteReader();
                    if (!oReader.Read()) throw new InvalidOperationException("The book document was not found.");
                    sBookGstin = oReader["counterparty_gstin"]?.ToString() ?? "";
                    sBookName = oReader["counterparty_name"]?.ToString() ?? "";
                    nBookTaxable = toNullableDecimal(oReader["taxable_value"]);
                    nBookTax = (toNullableDecimal(oReader["igst"]) ?? 0) + (toNullableDecimal(oReader["cgst"]) ?? 0) +
                               (toNullableDecimal(oReader["sgst"]) ?? 0) + (toNullableDecimal(oReader["cess"]) ?? 0);
                }

                if (nPortalRowId > 0)
                {
                    using var oDoc = new SqlCommand(@"
                        SELECT TOP (1) counterparty_gstin, counterparty_name, taxable_value, invoice_value,
                                       igst, cgst, sgst, cess
                        FROM TBL_RECON_GST_DOC
                        WHERE row_id = @nPortalRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                    oDoc.Parameters.AddWithValue("@nPortalRowId", nPortalRowId);
                    oDoc.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    using var oReader = oDoc.ExecuteReader();
                    if (!oReader.Read()) throw new InvalidOperationException("The portal document was not found.");
                    sPortalGstin = oReader["counterparty_gstin"]?.ToString() ?? "";
                    sPortalName = oReader["counterparty_name"]?.ToString() ?? "";
                    nPortalTaxable = toNullableDecimal(oReader["taxable_value"]);
                    nPortalTax = (toNullableDecimal(oReader["igst"]) ?? 0) + (toNullableDecimal(oReader["cgst"]) ?? 0) +
                                 (toNullableDecimal(oReader["sgst"]) ?? 0) + (toNullableDecimal(oReader["cess"]) ?? 0);
                }

                decimal? nDiffValue = (nBookTaxable ?? 0) - (nPortalTaxable ?? 0);
                decimal? nDiffTax = (nBookTax ?? 0) - (nPortalTax ?? 0);
                string sMatchStatus = Math.Abs(nDiffValue ?? 0) <= 1 && Math.Abs(nDiffTax ?? 0) <= 1
                    ? "MATCHED" : "MATCHED_WITH_DIFFERENCE";

                using (var oClear = new SqlCommand(@"
                    DELETE FROM TBL_RECON_GST_MATCH
                    WHERE company2bus_acc = @nCompanyRowId
                      AND match_scope = @sMatchScope
                      AND return_period = @sReturnPeriod
                      AND row_id <> @nMatchRowId
                      AND ISNULL(match_type, '') <> 'MANUAL'
                      AND ((@sSide = 'PORTAL' AND gst_doc2recon_gst_doc = @nCandidateRowId AND book_row_id IS NULL)
                        OR (@sSide = 'BOOK' AND book_row_id = @nCandidateRowId AND gst_doc2recon_gst_doc IS NULL));", oConn, oTransaction))
                {
                    oClear.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oClear.Parameters.AddWithValue("@sMatchScope", sMatchScope);
                    oClear.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oClear.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oClear.Parameters.AddWithValue("@sSide", sSide);
                    oClear.Parameters.AddWithValue("@nCandidateRowId", nCandidateRowId);
                    oClear.ExecuteNonQuery();
                }

                using (var oUpdate = new SqlCommand(@"
                    UPDATE TBL_RECON_GST_MATCH
                    SET book_row_id = @nBookRowId,
                        gst_doc2recon_gst_doc = @nPortalRowId,
                        book_value = @nBookTaxable,
                        return_value = @nPortalTaxable,
                        book_tax = @nBookTax,
                        return_tax = @nPortalTax,
                        difference_value = @nDiffValue,
                        difference_tax = @nDiffTax,
                        match_status = @sMatchStatus,
                        match_type = 'MANUAL',
                        match_score = 100,
                        reason_code = COALESCE(NULLIF(@sReasonCode, ''), 'MANUAL_MATCH'),
                        remarks = CASE WHEN @sNote = '' THEN remarks ELSE @sNote END,
                        counterparty_gstin = COALESCE(NULLIF(@sBookGstin, ''), NULLIF(@sPortalGstin, '')),
                        counterparty_name = COALESCE(NULLIF(@sBookName, ''), NULLIF(@sPortalName, '')),
                        manual_origin = COALESCE(NULLIF(manual_origin, ''), @sOriginStatus),
                        action_status = 'OPEN',
                        resolved_by = NULL,
                        resolved_on = NULL,
                        last_action_on = SYSUTCDATETIME(),
                        modify_date = SYSUTCDATETIME(),
                        modify_user = @nLoginUserRowId
                    WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                {
                    oUpdate.Parameters.AddWithValue("@nBookRowId", nBookRowId);
                    oUpdate.Parameters.AddWithValue("@nPortalRowId", nPortalRowId);
                    oUpdate.Parameters.AddWithValue("@nBookTaxable", (object?)nBookTaxable ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nPortalTaxable", (object?)nPortalTaxable ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nBookTax", (object?)nBookTax ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nPortalTax", (object?)nPortalTax ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nDiffValue", (object?)nDiffValue ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nDiffTax", (object?)nDiffTax ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@sMatchStatus", sMatchStatus);
                    oUpdate.Parameters.AddWithValue("@sReasonCode", sReasonCode ?? "");
                    oUpdate.Parameters.AddWithValue("@sNote", sNote ?? "");
                    oUpdate.Parameters.AddWithValue("@sBookGstin", sBookGstin ?? "");
                    oUpdate.Parameters.AddWithValue("@sPortalGstin", sPortalGstin ?? "");
                    oUpdate.Parameters.AddWithValue("@sBookName", sBookName ?? "");
                    oUpdate.Parameters.AddWithValue("@sPortalName", sPortalName ?? "");
                    oUpdate.Parameters.AddWithValue("@sOriginStatus", sOriginStatus ?? "");
                    oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oUpdate.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oUpdate.ExecuteNonQuery();
                }

                using (var oAudit = new SqlCommand(@"
                    INSERT INTO TBL_RECON_AUDIT
                        (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                    VALUES
                        (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'GST_MATCH', @nMatchRowId, 'MANUAL_MATCH',
                         @sOriginStatus, @sMatchStatus, @sNote, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
                {
                    oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oAudit.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oAudit.Parameters.AddWithValue("@sOriginStatus", (object?)sOriginStatus ?? DBNull.Value);
                    oAudit.Parameters.AddWithValue("@sMatchStatus", sMatchStatus);
                    oAudit.Parameters.AddWithValue("@sNote", (object?)sNote ?? DBNull.Value);
                    oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oAudit.ExecuteNonQuery();
                }

                oTransaction.Commit();
                oRetData["MatchRowId"] = nMatchRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["MatchStatus"] = sMatchStatus;
                oRetData["StatusMsg"] = sMatchStatus == "MATCHED"
                    ? "Documents manually matched."
                    : "Documents manually matched with a difference.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - manual match", oRetData);
            }
        }

        public static ApiOutputWrap removeGstReconManualMatch(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                int nMatchRowId = parseInt(get(oDataInPackets, "MatchRowId"), 0);
                string sReason = get(oDataInPackets, "Reason");
                if (nMatchRowId <= 0) throw new InvalidOperationException("Select a workbench row first.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();

                int nBookRowId = 0;
                int nPortalRowId = 0;
                string sMatchScope = "";
                string sReturnPeriod = "";
                string sManualOrigin = "";
                string sMatchType = "";
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) book_row_id, gst_doc2recon_gst_doc, match_scope, return_period,
                                   manual_origin, match_type
                    FROM TBL_RECON_GST_MATCH
                    WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                {
                    oRead.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    using var oReader = oRead.ExecuteReader();
                    if (!oReader.Read()) throw new InvalidOperationException("The selected workbench row was not found.");
                    nBookRowId = oReader["book_row_id"] == DBNull.Value ? 0 : Convert.ToInt32(oReader["book_row_id"], CultureInfo.InvariantCulture);
                    nPortalRowId = oReader["gst_doc2recon_gst_doc"] == DBNull.Value ? 0 : Convert.ToInt32(oReader["gst_doc2recon_gst_doc"], CultureInfo.InvariantCulture);
                    sMatchScope = oReader["match_scope"]?.ToString() ?? MatchScopeBookVsGstr1;
                    sReturnPeriod = oReader["return_period"]?.ToString() ?? "";
                    sManualOrigin = oReader["manual_origin"]?.ToString() ?? "";
                    sMatchType = oReader["match_type"]?.ToString() ?? "";
                }

                if (!string.Equals(sMatchType, "MANUAL", StringComparison.OrdinalIgnoreCase) && string.IsNullOrWhiteSpace(sManualOrigin))
                    throw new InvalidOperationException("Only manually matched rows can be unlinked.");
                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, get(oDataInPackets, "Gstin"), oTransaction);

                bool bKeepBook = string.Equals(sManualOrigin, "MISSING_IN_GSTR1", StringComparison.OrdinalIgnoreCase)
                                 || string.Equals(sManualOrigin, "MISSING_IN_GSTR2B", StringComparison.OrdinalIgnoreCase)
                                 || (string.IsNullOrWhiteSpace(sManualOrigin) && nBookRowId > 0);
                string sStatus = bKeepBook
                    ? (sMatchScope == MatchScopeBookVsGstr2B ? "MISSING_IN_GSTR2B" : "MISSING_IN_GSTR1")
                    : "MISSING_IN_BOOKS";
                string sReasonCode = string.IsNullOrWhiteSpace(sReason) ? "MANUAL_UNLINKED" : sReason;

                using (var oUpdate = new SqlCommand(@"
                    UPDATE TBL_RECON_GST_MATCH
                    SET book_row_id = CASE WHEN @bKeepBook = 1 THEN book_row_id ELSE NULL END,
                        gst_doc2recon_gst_doc = CASE WHEN @bKeepBook = 1 THEN NULL ELSE gst_doc2recon_gst_doc END,
                        book_value = CASE WHEN @bKeepBook = 1 THEN book_value ELSE NULL END,
                        book_tax = CASE WHEN @bKeepBook = 1 THEN book_tax ELSE NULL END,
                        return_value = CASE WHEN @bKeepBook = 1 THEN NULL ELSE return_value END,
                        return_tax = CASE WHEN @bKeepBook = 1 THEN NULL ELSE return_tax END,
                        difference_value = NULL,
                        difference_tax = NULL,
                        match_status = @sStatus,
                        match_type = 'AUTO_NONE',
                        match_score = NULL,
                        reason_code = @sReasonCode,
                        manual_origin = NULL,
                        action_status = 'OPEN',
                        resolved_by = NULL,
                        resolved_on = NULL,
                        last_action_on = SYSUTCDATETIME(),
                        modify_date = SYSUTCDATETIME(),
                        modify_user = @nLoginUserRowId
                    WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                {
                    oUpdate.Parameters.AddWithValue("@bKeepBook", bKeepBook);
                    oUpdate.Parameters.AddWithValue("@sStatus", sStatus);
                    oUpdate.Parameters.AddWithValue("@sReasonCode", sReasonCode);
                    oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oUpdate.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oUpdate.ExecuteNonQuery();
                }

                using (var oAudit = new SqlCommand(@"
                    INSERT INTO TBL_RECON_AUDIT
                        (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                    VALUES
                        (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'GST_MATCH', @nMatchRowId, 'MANUAL_UNLINK',
                         'MANUAL', @sStatus, @sReason, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
                {
                    oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oAudit.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                    oAudit.Parameters.AddWithValue("@sStatus", sStatus);
                    oAudit.Parameters.AddWithValue("@sReason", (object?)sReasonCode ?? DBNull.Value);
                    oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oAudit.ExecuteNonQuery();
                }

                oTransaction.Commit();
                oRetData["MatchRowId"] = nMatchRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["MatchStatus"] = sStatus;
                oRetData["StatusMsg"] = "Manual link removed. The row is back in the unmatched bucket.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - unlink manual match", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconMatchHistory(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nMatchRowId = parseInt(get(oDataInPackets, "MatchRowId"), 0);
                if (nMatchRowId <= 0) throw new InvalidOperationException("Select a workbench row first.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oCmd = new SqlCommand(@"
                    SELECT TOP (100)
                        action          AS Action,
                        old_value       AS OldValue,
                        new_value       AS NewValue,
                        reason          AS Reason,
                        action_by       AS ActionBy,
                        CONVERT(VARCHAR(19), action_on, 120) AS ActionOn
                    FROM TBL_RECON_AUDIT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND entity_type = 'GST_MATCH'
                      AND entity_row_id = @nMatchRowId
                    ORDER BY row_id DESC;", oConn);
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oCmd.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                using var oReader = oCmd.ExecuteReader();
                oRetData["Rows"] = JsonConvert.SerializeObject(readRows(oReader));
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - match history", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconVendorSummary(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                bool bFollowup = hasTable(oConn, "TBL_RECON_VENDOR_FOLLOWUP") && hasColumn(oConn, "TBL_RECON_VENDOR_FOLLOWUP", "our_gstin");
                bool bContact = hasTable(oConn, "TBL_RECON_VENDOR_CONTACT");
                bool bLog = hasTable(oConn, "TBL_RECON_EMAIL_LOG");
                string sFollowupSelect = bFollowup
                    ? @", MAX(f.followup_status) AS FollowupStatus,
                         MAX(CONVERT(VARCHAR(10), f.last_contact_on, 23)) AS LastContactOn,
                         MAX(f.note) AS FollowupNote"
                    : @", CAST(NULL AS VARCHAR(30)) AS FollowupStatus,
                         CAST(NULL AS VARCHAR(10)) AS LastContactOn,
                         CAST(NULL AS VARCHAR(1000)) AS FollowupNote";
                string sContactSelect = bContact
                    ? @", MAX(c.contact_name) AS ContactName, MAX(c.email_to) AS EmailTo, MAX(c.email_cc) AS EmailCc"
                    : @", CAST(NULL AS VARCHAR(200)) AS ContactName, CAST(NULL AS VARCHAR(1000)) AS EmailTo, CAST(NULL AS VARCHAR(1000)) AS EmailCc";
                string sLogSelect = bLog
                    ? @", MAX(l.status) AS LastEmailStatus, MAX(CONVERT(VARCHAR(19), l.sent_on, 120)) AS LastEmailOn"
                    : @", CAST(NULL AS VARCHAR(20)) AS LastEmailStatus, CAST(NULL AS VARCHAR(19)) AS LastEmailOn";
                string sFollowupApply = bFollowup
                    ? @"OUTER APPLY
                       (
                           SELECT TOP (1) followup_status, last_contact_on, note
                           FROM TBL_RECON_VENDOR_FOLLOWUP f
                           WHERE f.company2bus_acc = m.company2bus_acc
                             AND f.return_period = m.return_period
                             AND (@sGstin = '' OR UPPER(ISNULL(f.our_gstin, '')) = @sGstin)
                             AND ISNULL(f.supplier_gstin, '') = ISNULL(m.counterparty_gstin, '')
                           ORDER BY f.row_id DESC
                       ) f"
                    : "";
                string sContactApply = bContact
                    ? @"OUTER APPLY
                       (
                           SELECT TOP (1) contact_name, email_to, email_cc
                           FROM TBL_RECON_VENDOR_CONTACT c
                           WHERE c.company2bus_acc = m.company2bus_acc
                             AND c.supplier_gstin = ISNULL(m.counterparty_gstin, '')
                             AND c.active = 1
                           ORDER BY c.row_id DESC
                       ) c"
                    : "";
                string sLogApply = bLog
                    ? @"OUTER APPLY
                       (
                           SELECT TOP (1) status, sent_on
                           FROM TBL_RECON_EMAIL_LOG l
                           WHERE l.company2bus_acc = m.company2bus_acc
                             AND l.return_period = m.return_period
                             AND (@sGstin = '' OR UPPER(ISNULL(l.our_gstin, '')) = @sGstin)
                             AND ISNULL(l.supplier_gstin, '') = ISNULL(m.counterparty_gstin, '')
                             AND l.status IN ('SENT', 'MOCK_SENT')
                           ORDER BY l.row_id DESC
                       ) l"
                    : "";

                using var oCmd = new SqlCommand($@"
                    SELECT
                        m.counterparty_gstin AS SupplierGstin,
                        MAX(m.counterparty_name) AS SupplierName,
                        COUNT(*) AS TotalRows,
                        SUM(CASE WHEN m.match_status = 'MISSING_IN_GSTR2B' THEN 1 ELSE 0 END) AS MissingIn2BCount,
                        SUM(CASE WHEN m.match_status = 'MISSING_IN_GSTR2B' THEN ISNULL(m.book_value, 0) ELSE 0 END) AS MissingIn2BValue,
                        SUM(CASE WHEN m.match_status = 'MISSING_IN_BOOKS' THEN 1 ELSE 0 END) AS MissingInBooksCount,
                        SUM(CASE WHEN m.match_status = 'MISSING_IN_BOOKS' THEN ISNULL(m.return_value, 0) ELSE 0 END) AS MissingInBooksValue,
                        SUM(CASE WHEN m.match_status = 'MATCHED_WITH_DIFFERENCE' THEN 1 ELSE 0 END) AS DifferenceCount
                        {sFollowupSelect}
                        {sContactSelect}
                        {sLogSelect}
                    FROM TBL_RECON_GST_MATCH m
                    {sFollowupApply}
                    {sContactApply}
                    {sLogApply}
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = 'BOOK_VS_GSTR2B'
                      AND m.return_period = @sReturnPeriod
                      AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin)
                    GROUP BY m.counterparty_gstin
                    ORDER BY MissingIn2BValue DESC, MissingInBooksValue DESC, SupplierName;", oConn);
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
                oCmd.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                using var oReader = oCmd.ExecuteReader();
                oRetData["Rows"] = JsonConvert.SerializeObject(readRows(oReader));
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - vendor summary", oRetData);
            }
        }

        public static ApiOutputWrap saveGstReconVendorFollowup(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sSupplierGstin = get(oDataInPackets, "SupplierGstin");
                string sStatus = get(oDataInPackets, "FollowupStatus").ToUpperInvariant();
                string sNote = get(oDataInPackets, "Note");
                string sLastContact = get(oDataInPackets, "LastContactOn");
                if (string.IsNullOrWhiteSpace(sSupplierGstin))
                    throw new InvalidOperationException("Supplier GSTIN is required.");
                if (!new[] { "NOT_STARTED", "CONTACTED", "AWAITING_REPLY", "RESOLVED", "NO_ACTION" }.Contains(sStatus))
                    throw new InvalidOperationException("Invalid vendor follow-up status.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasTable(oConn, "TBL_RECON_VENDOR_FOLLOWUP"))
                    throw new InvalidOperationException("The vendor follow-up table is not installed. Run the Phase 1 reconciliation migration first.");
                ensurePeriodWritable(oConn, nCompanyRowId, sReturnPeriod, sGstin);

                int nExistingRowId = 0;
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_VENDOR_FOLLOWUP
                    WHERE company2bus_acc = @nCompanyRowId
                      AND return_period = @sReturnPeriod
                      AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin)
                      AND ISNULL(supplier_gstin, '') = @sSupplierGstin
                    ORDER BY row_id DESC;", oConn))
                {
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oRead.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
                    oRead.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    oRead.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
                    object? oValue = oRead.ExecuteScalar();
                    if (oValue != null) nExistingRowId = Convert.ToInt32(oValue, CultureInfo.InvariantCulture);
                }

                if (nExistingRowId == 0)
                {
                    using var oInsert = new SqlCommand(@"
                        INSERT INTO TBL_RECON_VENDOR_FOLLOWUP
                            (row_id, company2bus_acc, our_gstin, return_period, supplier_gstin, supplier_name,
                             followup_status, owner_user_id, last_contact_on, note, create_user)
                        VALUES
                            (NEXT VALUE FOR seq_RECON_VENDOR_FOLLOWUP, @nCompanyRowId, @sGstin, @sReturnPeriod, @sSupplierGstin,
                             @sSupplierName, @sStatus, @nLoginUserRowId, TRY_CONVERT(date, @sLastContact), @sNote, @nLoginUserRowId);", oConn);
                    oInsert.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oInsert.Parameters.AddWithValue("@sGstin", (object?)sGstin ?? DBNull.Value);
                    oInsert.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oInsert.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
                    oInsert.Parameters.AddWithValue("@sSupplierName", get(oDataInPackets, "SupplierName"));
                    oInsert.Parameters.AddWithValue("@sStatus", sStatus);
                    oInsert.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oInsert.Parameters.AddWithValue("@sLastContact", string.IsNullOrWhiteSpace(sLastContact) ? DBNull.Value : sLastContact);
                    oInsert.Parameters.AddWithValue("@sNote", (object?)sNote ?? DBNull.Value);
                    oInsert.ExecuteNonQuery();
                }
                else
                {
                    using var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_VENDOR_FOLLOWUP
                        SET followup_status = @sStatus,
                            owner_user_id = @nLoginUserRowId,
                            last_contact_on = TRY_CONVERT(date, @sLastContact),
                            note = @sNote,
                            supplier_name = COALESCE(NULLIF(@sSupplierName, ''), supplier_name),
                            modify_date = SYSUTCDATETIME(),
                            modify_user = @nLoginUserRowId
                        WHERE row_id = @nExistingRowId AND company2bus_acc = @nCompanyRowId;
                        UPDATE TBL_RECON_VENDOR_FOLLOWUP SET our_gstin = COALESCE(NULLIF(our_gstin, ''), @sGstin) WHERE row_id = @nExistingRowId;
                    ", oConn);
                    oUpdate.Parameters.AddWithValue("@sStatus", sStatus);
                    oUpdate.Parameters.AddWithValue("@sGstin", (object?)sGstin ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    oUpdate.Parameters.AddWithValue("@sLastContact", string.IsNullOrWhiteSpace(sLastContact) ? DBNull.Value : sLastContact);
                    oUpdate.Parameters.AddWithValue("@sNote", (object?)sNote ?? DBNull.Value);
                    oUpdate.Parameters.AddWithValue("@sSupplierName", get(oDataInPackets, "SupplierName"));
                    oUpdate.Parameters.AddWithValue("@nExistingRowId", nExistingRowId);
                    oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oUpdate.ExecuteNonQuery();
                }

                oRetData["StatusMsg"] = "Vendor follow-up saved.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - vendor follow-up", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconGstr3BSummary(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                using (var oControl = new SqlCommand(@"
                    SELECT
                        m.row_id                AS MatchRowId,
                        m.section               AS TableNo,
                        m.book_value            AS Gstr1Value,
                        m.return_value          AS Gstr3BValue,
                        m.book_tax              AS Gstr1Tax,
                        m.return_tax            AS Gstr3BTax,
                        m.difference_value      AS DifferenceValue,
                        m.difference_tax        AS DifferenceTax,
                        m.match_status          AS MatchStatus,
                        m.reason_code           AS ReasonCode,
                        m.action_status         AS ActionStatus
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                      AND m.match_scope = 'GSTR1_VS_3B'
                      AND m.return_period = @sReturnPeriod
                      AND m.section NOT LIKE '4%'
                    ORDER BY m.section;", oConn))
                {
                    oControl.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oControl.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    oControl.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oControl.ExecuteReader();
                    oRetData["ControlRows"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                using (var oSummary = new SqlCommand(@"
                    SELECT
                        row_id              AS SummaryRowId,
                        table_no            AS TableNo,
                        description         AS Description,
                        taxable_value       AS TaxableValue,
                        igst                AS Igst,
                        cgst                AS Cgst,
                        sgst                AS Sgst,
                        cess                AS Cess,
                        itc_available       AS ItcAvailable,
                        itc_reversed        AS ItcReversed,
                        itc_net             AS ItcNet,
                        paid_cash           AS PaidCash,
                        paid_credit         AS PaidCredit
                    FROM TBL_RECON_GSTR3B_SUMMARY
                    WHERE company2bus_acc = @nCompanyRowId
                      AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin)
                      AND return_period = @sReturnPeriod
                    ORDER BY table_no, row_id;", oConn))
                {
                    oSummary.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSummary.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    oSummary.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oSummary.ExecuteReader();
                    oRetData["SummaryRows"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                using (var oItc = new SqlCommand(@"
                    SELECT
                        m.row_id            AS MatchRowId,
                        m.section           AS TableNo,
                        m.book_tax          AS Gstr2BItc,
                        m.return_tax        AS Gstr3BItc,
                        m.difference_tax    AS DifferenceTax,
                        m.match_status      AS MatchStatus,
                        m.reason_code       AS ReasonCode,
                        m.action_status     AS ActionStatus
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                      AND m.match_scope = 'GSTR2B_VS_3B'
                      AND m.return_period = @sReturnPeriod
                    ORDER BY m.section;", oConn))
                {
                    oItc.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oItc.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    oItc.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oItc.ExecuteReader();
                    oRetData["ItcControlRows"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - GSTR-3B summary", oRetData);
            }
        }

        public static ApiOutputWrap getGstReconDashboard(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                using (var oSummary = new SqlCommand(@"
                    SELECT
                        (SELECT COUNT(*) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin) AND b.book_source = 'SALES' AND b.period = @sReturnPeriod) AS BookDocs,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR1' AND d.return_period = @sReturnPeriod) AS Gstr1Docs,
                        (SELECT COUNT(*) FROM TBL_RECON_GSTR3B_SUMMARY s
                          WHERE s.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(s.our_gstin, '')) = @sGstin) AND s.return_period = @sReturnPeriod) AS Gstr3BRows,
                        (SELECT COUNT(*) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin) AND b.book_source = 'PURCHASE' AND b.period = @sReturnPeriod) AS PurchaseDocs,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR2B' AND d.return_period = @sReturnPeriod) AS Gstr2BDocs,
                        (SELECT ISNULL(SUM(b.taxable_value), 0) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin) AND b.book_source = 'SALES' AND b.period = @sReturnPeriod) AS BookTaxable,
                        (SELECT ISNULL(SUM(d.taxable_value), 0) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR1' AND d.return_period = @sReturnPeriod) AS Gstr1Taxable,
                        (SELECT ISNULL(SUM(s.taxable_value), 0) FROM TBL_RECON_GSTR3B_SUMMARY s
                          WHERE s.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(s.our_gstin, '')) = @sGstin) AND s.return_period = @sReturnPeriod AND s.table_no = '3.1(a)') AS Gstr3BTaxable,
                        (SELECT ISNULL(SUM(b.taxable_value), 0) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin) AND b.book_source = 'PURCHASE' AND b.period = @sReturnPeriod) AS PurchaseTaxable,
                        (SELECT ISNULL(SUM(d.taxable_value), 0) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR2B' AND d.return_period = @sReturnPeriod) AS Gstr2BTaxable,
                        (SELECT ISNULL(SUM(ISNULL(b.igst,0) + ISNULL(b.cgst,0) + ISNULL(b.sgst,0) + ISNULL(b.cess,0)), 0)
                           FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin) AND b.book_source = 'PURCHASE' AND b.period = @sReturnPeriod) AS PurchaseTax,
                        (SELECT ISNULL(SUM(ISNULL(d.igst,0) + ISNULL(d.cgst,0) + ISNULL(d.sgst,0) + ISNULL(d.cess,0)), 0)
                           FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR2B' AND d.return_period = @sReturnPeriod) AS Gstr2BTax,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED') AS MatchedRows,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED_WITH_DIFFERENCE') AS DifferenceRows,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_GSTR1') AS MissingInGstr1,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_BOOKS') AS MissingInBooks,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED') AS PurchaseMatched,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED_WITH_DIFFERENCE') AS PurchaseDifference,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_GSTR2B') AS MissingInGstr2B,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_BOOKS') AS MissingInPurchase,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_type = 'AUTO_AGGREGATE') AS AggregateRows,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR1' AND d.return_period = @sReturnPeriod
                            AND d.section IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')) AS B2cDocs,
                        (SELECT ISNULL(SUM(d.taxable_value), 0) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(d.our_gstin, '')) = @sGstin) AND d.return_type = 'GSTR1' AND d.return_period = @sReturnPeriod
                            AND d.section IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')) AS B2cTaxable,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'GSTR2B_VS_3B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED') AS ItcMatched,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'GSTR2B_VS_3B' AND m.return_period = @sReturnPeriod AND m.match_status = 'ITC_SHORT_CLAIMED') AS ItcShort,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'GSTR2B_VS_3B' AND m.return_period = @sReturnPeriod AND m.match_status = 'ITC_EXCESS_CLAIMED') AS ItcExcess,
                        (SELECT ISNULL(SUM(m.book_tax), 0) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'GSTR2B_VS_3B' AND m.return_period = @sReturnPeriod AND m.section = '4A') AS Itc2BAvailable,
                        (SELECT ISNULL(SUM(m.return_tax), 0) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin) AND m.match_scope = 'GSTR2B_VS_3B' AND m.return_period = @sReturnPeriod AND m.section = '4A') AS Itc3BClaimed;", oConn))
                {
                    oSummary.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSummary.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oSummary.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oReader = oSummary.ExecuteReader();
                    oRetData["Summary"] = JsonConvert.SerializeObject(readRows(oReader).FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                using (var oStatus = new SqlCommand(@"
                    SELECT ISNULL(m.match_status, 'UNKNOWN') AS MatchStatus, COUNT(*) AS MatchCount
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin)
                      AND m.match_scope = 'BOOK_VS_GSTR1'
                      AND m.return_period = @sReturnPeriod
                    GROUP BY m.match_status
                    ORDER BY MatchCount DESC;", oConn))
                {
                    oStatus.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oStatus.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oStatus.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oReader = oStatus.ExecuteReader();
                    oRetData["ByStatus"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                using (var oStatus2B = new SqlCommand(@"
                    SELECT ISNULL(m.match_status, 'UNKNOWN') AS MatchStatus, COUNT(*) AS MatchCount
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin)
                      AND m.match_scope = 'BOOK_VS_GSTR2B'
                      AND m.return_period = @sReturnPeriod
                    GROUP BY m.match_status
                    ORDER BY MatchCount DESC;", oConn))
                {
                    oStatus2B.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oStatus2B.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oStatus2B.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oReader = oStatus2B.ExecuteReader();
                    oRetData["ByStatus2B"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                if (hasColumn(oConn, "TBL_RECON_GST_MATCH", "exception_type"))
                {
                    using var oExceptions = new SqlCommand(@"
                        SELECT m.exception_type AS ExceptionType, m.exception_action AS RecommendedAction, COUNT(*) AS ExceptionCount
                        FROM TBL_RECON_GST_MATCH m
                        WHERE m.company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(m.our_gstin, '')) = @sGstin)
                          AND m.return_period = @sReturnPeriod
                          AND m.exception_type IS NOT NULL
                        GROUP BY m.exception_type, m.exception_action
                        ORDER BY COUNT(*) DESC;", oConn);
                    oExceptions.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oExceptions.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oExceptions.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oReader = oExceptions.ExecuteReader();
                    oRetData["Exceptions"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                string sAgentTime = hasColumn(oConn, "TBL_RECON_GST_MATCH", "exception_analyzed_on")
                    ? "(SELECT CONVERT(VARCHAR(19), MAX(exception_analyzed_on), 120) FROM TBL_RECON_GST_MATCH WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin) AND return_period = @sReturnPeriod)"
                    : "CAST(NULL AS VARCHAR(19))";
                string sImportDeleted = hasColumn(oConn, "TBL_RECON_IMPORT", "is_deleted") ? " AND ISNULL(is_deleted, 0) = 0" : "";
                using (var oFresh = new SqlCommand($@"
                    SELECT
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_BOOK_DOC WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND book_source = 'SALES' AND period = @sReturnPeriod) AS LastSalesExtract,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_BOOK_DOC WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND book_source = 'PURCHASE' AND period = @sReturnPeriod) AS LastPurchaseExtract,
                        (SELECT CONVERT(VARCHAR(19), MAX(imported_on), 120) FROM TBL_RECON_IMPORT WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND recon_type = 'GST' AND source_type = 'GSTR1' AND return_period = @sReturnPeriod{sImportDeleted}) AS LastGstr1Import,
                        (SELECT CONVERT(VARCHAR(19), MAX(imported_on), 120) FROM TBL_RECON_IMPORT WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND recon_type = 'GST' AND source_type = 'GSTR2B' AND return_period = @sReturnPeriod{sImportDeleted}) AS LastGstr2bImport,
                        (SELECT CONVERT(VARCHAR(19), MAX(imported_on), 120) FROM TBL_RECON_IMPORT WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND recon_type = 'GST' AND source_type = 'GSTR3B' AND return_period = @sReturnPeriod{sImportDeleted}) AS LastGstr3bImport,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_GST_MATCH WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin) AND match_scope = 'BOOK_VS_GSTR1' AND return_period = @sReturnPeriod) AS LastSalesMatch,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_GST_MATCH WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin) AND match_scope = 'BOOK_VS_GSTR2B' AND return_period = @sReturnPeriod) AS LastPurchaseMatch,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_GST_MATCH WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin) AND match_scope = 'GSTR1_VS_3B' AND return_period = @sReturnPeriod) AS LastGstr1Vs3B,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_GST_MATCH WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin) AND match_scope = 'GSTR2B_VS_3B' AND return_period = @sReturnPeriod) AS LastGstr2bVs3B,
                        {sAgentTime} AS LastAgentRun,
                        (SELECT COUNT(*) FROM TBL_RECON_BOOK_DOC WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND book_source = 'PURCHASE' AND period = @sReturnPeriod AND NULLIF(LTRIM(RTRIM(ISNULL(counterparty_gstin, ''))), '') IS NULL) AS MissingGstinPurchases,
                        (SELECT COUNT(*) FROM TBL_RECON_BOOK_DOC WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin) AND book_source = 'SALES' AND period = @sReturnPeriod AND NULLIF(LTRIM(RTRIM(ISNULL(doc_no, ''))), '') IS NULL) AS MissingDocNoSales;", oConn))
                {
                    oFresh.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oFresh.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oFresh.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    using var oReader = oFresh.ExecuteReader();
                    oRetData["Freshness"] = JsonConvert.SerializeObject(readRows(oReader).FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - dashboard", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Manual decisions
        // ------------------------------------------------------------------
        public static ApiOutputWrap saveGstReconDecision(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sMatchRowIds = get(oDataInPackets, "MatchRowIds");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sRemarks = get(oDataInPackets, "Remarks");
                string sReasonCode = get(oDataInPackets, "ReasonCode");
                string sNote = get(oDataInPackets, "Note");
                string sReopenReason = get(oDataInPackets, "ReopenReason");
                bool bReopen = string.Equals(sActionStatus, "REOPENED", StringComparison.OrdinalIgnoreCase);

                if (string.IsNullOrWhiteSpace(sMatchRowIds))
                    throw new InvalidOperationException("Select at least one workbench row.");
                if (!new[] { "ACCEPTED", "IGNORED", "RESOLVED", "OPEN", "IN_REVIEW", "WAITING_ON_CLIENT", "REOPENED" }.Contains(sActionStatus))
                    throw new InvalidOperationException("ActionStatus must be ACCEPTED, IGNORED, RESOLVED, OPEN, IN_REVIEW, WAITING_ON_CLIENT or REOPENED.");
                if (bReopen && string.IsNullOrWhiteSpace(sReopenReason))
                    throw new InvalidOperationException("A reopen reason is required.");

                var aRowIds = sMatchRowIds.Split(',', StringSplitOptions.RemoveEmptyEntries)
                    .Select(v => parseInt(v.Trim(), -1))
                    .Where(v => v > 0)
                    .Distinct()
                    .ToList();

                if (aRowIds.Count == 0)
                    throw new InvalidOperationException("No valid match row ids were supplied.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();
                ensurePeriodWritable(oConn, nCompanyRowId, get(oDataInPackets, "ReturnPeriod"),
                    get(oDataInPackets, "Gstin"), oTransaction);
                int nUpdated = 0;
                string sStoredStatus = bReopen ? "OPEN" : sActionStatus;

                foreach (int nMatchRowId in aRowIds)
                {
                    string sOldValue = "";
                    using (var oRead = new SqlCommand(@"
                        SELECT TOP (1) CONCAT(ISNULL(match_status, ''), '|', ISNULL(action_status, ''), '|',
                                               ISNULL(reason_code, ''), '|', ISNULL(remarks, ''))
                        FROM TBL_RECON_GST_MATCH
                        WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                    {
                        oRead.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                        oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                        sOldValue = oRead.ExecuteScalar()?.ToString() ?? "";
                    }

                    string sNewValue = string.Join("|", new[] { sStoredStatus, sReasonCode, sReopenReason, sNote });
                    using (var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_GST_MATCH
                        SET action_status = @sStoredStatus,
                            reason_code = CASE WHEN @sReasonCode = '' THEN reason_code ELSE @sReasonCode END,
                            remarks = CASE WHEN @sNote = '' THEN remarks ELSE @sNote END,
                            match_type = CASE WHEN @sActionStatus = 'REOPENED' THEN match_type ELSE 'MANUAL' END,
                            reviewed_by = CASE WHEN @sActionStatus IN ('ACCEPTED', 'IGNORED', 'RESOLVED', 'WAITING_ON_CLIENT')
                                               THEN @nLoginUserRowId ELSE reviewed_by END,
                            reviewed_on = CASE WHEN @sActionStatus IN ('ACCEPTED', 'IGNORED', 'RESOLVED', 'WAITING_ON_CLIENT')
                                               THEN SYSUTCDATETIME() ELSE reviewed_on END,
                            reopened_by = CASE WHEN @bReopen = 1 THEN @nLoginUserRowId ELSE reopened_by END,
                            reopened_on = CASE WHEN @bReopen = 1 THEN SYSUTCDATETIME() ELSE reopened_on END,
                            reopen_reason = CASE WHEN @bReopen = 1 THEN @sReopenReason ELSE reopen_reason END,
                            resolved_by = CASE WHEN @sStoredStatus = 'OPEN' THEN NULL ELSE @nLoginUserRowId END,
                            resolved_on = CASE WHEN @sStoredStatus = 'OPEN' THEN NULL ELSE SYSUTCDATETIME() END,
                            last_action_on = SYSUTCDATETIME(),
                            modify_date = SYSUTCDATETIME(),
                            modify_user = @nLoginUserRowId
                        WHERE row_id = @nMatchRowId
                          AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                    {
                        oUpdate.Parameters.AddWithValue("@sStoredStatus", sStoredStatus);
                        oUpdate.Parameters.AddWithValue("@sActionStatus", sActionStatus);
                        oUpdate.Parameters.AddWithValue("@sReasonCode", sReasonCode ?? "");
                        oUpdate.Parameters.AddWithValue("@sNote", sNote ?? "");
                        oUpdate.Parameters.AddWithValue("@bReopen", bReopen);
                        oUpdate.Parameters.AddWithValue("@sReopenReason", (object?)sReopenReason ?? DBNull.Value);
                        oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                        oUpdate.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                        oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                        nUpdated += oUpdate.ExecuteNonQuery();
                    }

                    using (var oAudit = new SqlCommand(@"
                        INSERT INTO TBL_RECON_AUDIT
                            (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                        VALUES
                            (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'GST_MATCH', @nMatchRowId, @sActionStatus,
                             @sOldValue, @sNewValue, @sReason, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
                    {
                        oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                        oAudit.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                        oAudit.Parameters.AddWithValue("@sActionStatus", sActionStatus);
                        oAudit.Parameters.AddWithValue("@sOldValue", (object?)sOldValue ?? DBNull.Value);
                        oAudit.Parameters.AddWithValue("@sNewValue", sNewValue);
                        oAudit.Parameters.AddWithValue("@sReason", (object?)(sReopenReason ?? sNote ?? sRemarks) ?? DBNull.Value);
                        oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                        oAudit.ExecuteNonQuery();
                    }
                }

                oTransaction.Commit();
                oRetData["UpdatedRows"] = nUpdated.ToString(CultureInfo.InvariantCulture);
                oRetData["StatusMsg"] = $"Updated {nUpdated} row(s).";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - save decision", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Helpers
        // ------------------------------------------------------------------
        private static int resolveCompanyRowId(Dictionary<string, string> oDataInPackets, CoreSessionData? oCoreSessionData)
        {
            var oSession = tryGetSession(oCoreSessionData);
            int nCompanyRowId = parseInt(oSession?.LoginAccount?.Code, 0);
            if (nCompanyRowId <= 0)
            {
                // Development/API smoke-test fallback. Production UI always carries a session.
                nCompanyRowId = parseInt(get(oDataInPackets, "CompanyRowId"), 0);
            }
            if (nCompanyRowId <= 0)
                throw new InvalidOperationException("Company could not be resolved from the session. Sign in again, or supply CompanyRowId for a smoke test.");
            return nCompanyRowId;
        }

        private static int resolveUserRowId(CoreSessionData? oCoreSessionData)
        {
            var oSession = tryGetSession(oCoreSessionData);
            return parseInt(oSession?.LoginUser?.Code, -1);
        }

        /// <summary>
        /// Session lookup that tolerates a missing/anonymous session. Production
        /// calls always carry a LegacySessionId; smoke tests may not.
        /// </summary>
        private static LogisticSessionData? tryGetSession(CoreSessionData? oCoreSessionData)
        {
            if (oCoreSessionData == null || string.IsNullOrWhiteSpace(oCoreSessionData.LegacySessionId))
                return null;
            try
            {
                return AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
            }
            catch
            {
                return null;
            }
        }

        private static string getSchemaVariant(SqlConnection oConn)
        {
            using var oCmd = new SqlCommand(@"
                SELECT CASE
                         WHEN OBJECT_ID('TBL_CHALLEN_HEAD_SALES', 'U') IS NOT NULL THEN 'MIGRATED'
                         WHEN OBJECT_ID('TBL_CHALLAN_HEAD_SALES', 'U') IS NOT NULL THEN 'MIGRATED'
                         WHEN OBJECT_ID('TBL_VMASTER', 'U') IS NOT NULL THEN 'LEGACY'
                         ELSE 'UNKNOWN'
                       END;", oConn);
            return oCmd.ExecuteScalar()?.ToString() ?? "UNKNOWN";
        }

        private static string getLatestPeriod(int nCompanyRowId, string? sGstin = null)
        {
            string sFilterGstin = normaliseGstin(sGstin);
            using var oConn = new SqlConnection(ReconConnectionString);
            using var oCmd = new SqlCommand(@"
                SELECT COALESCE
                (
                    (SELECT MAX(return_period) FROM TBL_RECON_GST_DOC WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin)),
                    (SELECT MAX(return_period) FROM TBL_RECON_GSTR3B_SUMMARY WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin)),
                    (SELECT MAX(period) FROM TBL_RECON_BOOK_DOC WHERE company2bus_acc = @nCompanyRowId AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin)),
                    ''
                );", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sGstin", sFilterGstin);
            oConn.Open();
            return oCmd.ExecuteScalar()?.ToString() ?? "";
        }

        private static bool columnExists(SqlConnection oConn, string sTable, string sColumn)
        {
            using var oCmd = new SqlCommand(@"
                SELECT CASE WHEN EXISTS
                (
                    SELECT 1 FROM sys.columns
                    WHERE object_id = OBJECT_ID(@sTable) AND name = @sColumn
                ) THEN 1 ELSE 0 END;", oConn);
            oCmd.Parameters.AddWithValue("@sTable", sTable);
            oCmd.Parameters.AddWithValue("@sColumn", sColumn);
            return Convert.ToInt32(oCmd.ExecuteScalar()) == 1;
        }

        private static (string Name, string Gstin) getCompanyInfo(SqlConnection oConn, int nCompanyRowId)
        {
            /* MIGRATED uses TBL_BUS_ACC.gstin; legacy FTCUAT uses GST_NO. */
            string sGstColumn = columnExists(oConn, "TBL_BUS_ACC", "GST_NO") ? "GST_NO"
                : columnExists(oConn, "TBL_BUS_ACC", "gstin") ? "gstin"
                : null;
            string sGstExpression = sGstColumn == null ? "''" : $"ISNULL({sGstColumn}, '')";

            using var oCmd = new SqlCommand($@"
                SELECT TOP (1)
                    ISNULL(name, '') AS name,
                    UPPER(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM({sGstExpression})), ' ', ''), '-', ''), ':', '')) AS gstin
                FROM TBL_BUS_ACC
                WHERE row_id = @nCompanyRowId;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            using var oReader = oCmd.ExecuteReader();
            if (!oReader.Read()) return ("", "");
            return (
                oReader.IsDBNull(0) ? "" : oReader.GetString(0),
                oReader.IsDBNull(1) ? "" : oReader.GetString(1)
            );
        }

        /// <summary>
        /// Rewrites the LEGACY book rows after the SQL adapter has run:
        /// - purchase invoice number and bill date from free-text remarks
        /// - supplier GSTIN normalisation and validation
        /// - match_key rebuild so the matcher sees the corrected values
        /// </summary>
        private static int normaliseLegacyBookRows(SqlConnection oConn, int nCompanyRowId, string sFromDate,
            string sToDate, string sBookSource, int nLoginUserRowId, string? sFilterGstin = null)
        {
            var aRows = new List<(int RowId, string DocNo, string RawRef, DateTime? DocDate, string Gstin, string DocType, string OurGstin)>();

            using (var oRead = new SqlCommand(@"
                SELECT b.row_id, b.doc_no, b.raw_ref, b.doc_date, b.counterparty_gstin, b.doc_type, b.gstin
                FROM TBL_RECON_BOOK_DOC b
                WHERE b.company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin)
                  AND b.schema_variant = 'LEGACY'
                  AND b.book_source = @sBookSource
                  AND EXISTS
                  (
                      SELECT 1 FROM TBL_VMASTER v
                      WHERE v.row_id = b.source_row_id
                        AND v.vch_date >= TRY_CONVERT(DATE, @sFromDate)
                        AND v.vch_date < DATEADD(DAY, 1, TRY_CONVERT(DATE, @sToDate))
                  );", oConn))
            {
                oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oRead.Parameters.AddWithValue("@sGstin", normaliseGstin(sFilterGstin));
                oRead.Parameters.AddWithValue("@sBookSource", sBookSource);
                oRead.Parameters.AddWithValue("@sFromDate", sFromDate ?? "");
                oRead.Parameters.AddWithValue("@sToDate", sToDate ?? "");
                using var oReader = oRead.ExecuteReader();
                while (oReader.Read())
                {
                    aRows.Add((
                        oReader.GetInt32(0),
                        oReader.IsDBNull(1) ? "" : oReader.GetString(1),
                        oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                        oReader.IsDBNull(3) ? (DateTime?)null : oReader.GetDateTime(3),
                        oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                        oReader.IsDBNull(5) ? "INV" : oReader.GetString(5),
                        oReader.IsDBNull(6) ? "" : oReader.GetString(6)
                    ));
                }
            }

            int nUpdated = 0;
            using var oTransaction = oConn.BeginTransaction();

            foreach (var oRow in aRows)
            {
                string sDocNo = oRow.DocNo;
                DateTime? dDocDate = oRow.DocDate;
                string sGstin = oRow.Gstin;
                bool lChanged = false;

                string sNormalisedGstin = LegacyBookNormalizer.NormalizeGstin(sGstin);
                if (!string.Equals(sNormalisedGstin, sGstin, StringComparison.Ordinal))
                {
                    sGstin = sNormalisedGstin;
                    lChanged = true;
                }

                if (string.Equals(sBookSource, "PURCHASE", StringComparison.OrdinalIgnoreCase))
                {
                    var oParsed = LegacyBookNormalizer.ParsePurchaseRemarks(oRow.RawRef);
                    if (!string.IsNullOrWhiteSpace(oParsed.BillNo) &&
                        !string.Equals(oParsed.BillNo, sDocNo, StringComparison.Ordinal))
                    {
                        sDocNo = oParsed.BillNo;
                        lChanged = true;
                    }
                    if (oParsed.BillDate.HasValue &&
                        (!dDocDate.HasValue || dDocDate.Value.Date != oParsed.BillDate.Value.Date))
                    {
                        dDocDate = oParsed.BillDate;
                        lChanged = true;
                    }
                }

                if (!lChanged) continue;

                string sMatchKey = string.Join("|", new[]
                {
                    oRow.OurGstin ?? "",
                    sGstin ?? "",
                    sDocNo ?? "",
                    dDocDate?.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture) ?? "",
                    oRow.DocType ?? "INV"
                });

                using var oUpdate = new SqlCommand(@"
                    UPDATE TBL_RECON_BOOK_DOC
                    SET doc_no = @sDocNo,
                        doc_date = @dDocDate,
                        counterparty_gstin = NULLIF(@sGstin, ''),
                        match_key = @sMatchKey,
                        modify_date = SYSUTCDATETIME(),
                        modify_user = @nLoginUserRowId
                    WHERE row_id = @nRowId
                      AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction)
                {
                    CommandType = CommandType.Text
                };
                oUpdate.Parameters.AddWithValue("@sDocNo", (object?)sDocNo ?? DBNull.Value);
                oUpdate.Parameters.AddWithValue("@dDocDate", (object?)dDocDate ?? DBNull.Value);
                oUpdate.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                oUpdate.Parameters.AddWithValue("@sMatchKey", sMatchKey);
                oUpdate.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                oUpdate.Parameters.AddWithValue("@nRowId", oRow.RowId);
                oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                nUpdated += oUpdate.ExecuteNonQuery();
            }

            oTransaction.Commit();
            return nUpdated;
        }

        private static bool hasTable(SqlConnection oConn, string sTableName, SqlTransaction? oTransaction = null)
        {
            using var oCmd = new SqlCommand(@"
                SELECT CASE WHEN OBJECT_ID(@sTableName, 'U') IS NULL THEN 0 ELSE 1 END;", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@sTableName", sTableName);
            return Convert.ToInt32(oCmd.ExecuteScalar(), CultureInfo.InvariantCulture) == 1;
        }

        private static bool hasColumn(SqlConnection oConn, string sTableName, string sColumnName,
            SqlTransaction? oTransaction = null)
        {
            using var oCmd = new SqlCommand(@"
                SELECT CASE WHEN COL_LENGTH(@sTableName, @sColumnName) IS NULL THEN 0 ELSE 1 END;", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@sTableName", sTableName);
            oCmd.Parameters.AddWithValue("@sColumnName", sColumnName);
            return Convert.ToInt32(oCmd.ExecuteScalar(), CultureInfo.InvariantCulture) == 1;
        }

        private static void ensurePeriodWritable(SqlConnection oConn, int nCompanyRowId, string sReturnPeriod,
            string sGstin, SqlTransaction? oTransaction = null)
        {
            if (!hasTable(oConn, "TBL_RECON_PERIOD", oTransaction)) return;

            using var oCmd = new SqlCommand(@"
                SELECT TOP (1) status
                FROM TBL_RECON_PERIOD
                WHERE company2bus_acc = @nCompanyRowId
                  AND return_period = @sReturnPeriod
                  AND (@sGstin = '' OR gstin IS NULL OR gstin = @sGstin)
                ORDER BY CASE WHEN ISNULL(gstin, '') = @sGstin THEN 0 ELSE 1 END, row_id DESC;", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
            oCmd.Parameters.AddWithValue("@sGstin", sGstin ?? "");
            string sStatus = oCmd.ExecuteScalar()?.ToString() ?? "";
            if (string.Equals(sStatus, "LOCKED", StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException("This reconciliation period is locked. Reopen the period before changing imports, matches or decisions.");
        }

        private static void validateImportForReplacement(SqlConnection oConn, SqlTransaction oTransaction,
            int nCompanyRowId, int nImportRowId, string sSourceType, string sReturnPeriod)
        {
            using var oCmd = new SqlCommand(@"
                SELECT TOP (1) CONCAT(source_type, '|', return_period)
                FROM TBL_RECON_IMPORT
                WHERE row_id = @nImportRowId
                  AND company2bus_acc = @nCompanyRowId
                  AND is_deleted = 0;", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            string sValue = oCmd.ExecuteScalar()?.ToString() ?? "";
            if (string.IsNullOrWhiteSpace(sValue))
                throw new InvalidOperationException("The import selected for replacement was not found or is already deleted.");

            string[] aParts = sValue.Split('|');
            if (!string.Equals(aParts[0], sSourceType, StringComparison.OrdinalIgnoreCase) ||
                !string.Equals(aParts.ElementAtOrDefault(1) ?? "", sReturnPeriod, StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException("A replacement must use the same return type and period as the import being replaced.");
        }

        private static void removeImportData(SqlConnection oConn, SqlTransaction oTransaction,
            int nCompanyRowId, int nImportRowId)
        {
            using (var oMatch = new SqlCommand(@"
                DELETE m
                FROM TBL_RECON_GST_MATCH m
                INNER JOIN TBL_RECON_GST_DOC d ON d.row_id = m.gst_doc2recon_gst_doc
                WHERE m.company2bus_acc = @nCompanyRowId
                  AND d.import2recon_import = @nImportRowId;", oConn, oTransaction))
            {
                oMatch.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oMatch.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oMatch.ExecuteNonQuery();
            }

            using (var oLine = new SqlCommand(@"
                DELETE l
                FROM TBL_RECON_GST_DOC_LINE l
                INNER JOIN TBL_RECON_GST_DOC d ON d.row_id = l.doc2recon_gst_doc
                WHERE d.import2recon_import = @nImportRowId
                  AND d.company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
            {
                oLine.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oLine.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oLine.ExecuteNonQuery();
            }

            using (var oDoc = new SqlCommand(@"
                DELETE FROM TBL_RECON_GST_DOC
                WHERE import2recon_import = @nImportRowId
                  AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
            {
                oDoc.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oDoc.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oDoc.ExecuteNonQuery();
            }

            using (var oBookMatch = new SqlCommand(@"
                DELETE m
                FROM TBL_RECON_GST_MATCH m
                INNER JOIN TBL_RECON_BOOK_DOC b ON b.row_id = m.book_row_id
                WHERE m.company2bus_acc = @nCompanyRowId
                  AND b.import2recon_import = @nImportRowId;", oConn, oTransaction))
            {
                oBookMatch.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oBookMatch.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oBookMatch.ExecuteNonQuery();
            }

            using (var oBook = new SqlCommand(@"
                DELETE FROM TBL_RECON_BOOK_DOC
                WHERE import2recon_import = @nImportRowId
                  AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
            {
                oBook.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oBook.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oBook.ExecuteNonQuery();
            }

            using (var o3B = new SqlCommand(@"
                DELETE FROM TBL_RECON_GSTR3B_SUMMARY
                WHERE import2recon_import = @nImportRowId
                  AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
            {
                o3B.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                o3B.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                o3B.ExecuteNonQuery();
            }

            if (hasTable(oConn, "TBL_RECON_IMPORT_ERROR", oTransaction))
            {
                using var oError = new SqlCommand(@"
                    DELETE FROM TBL_RECON_IMPORT_ERROR
                    WHERE import2recon_import = @nImportRowId
                      AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction);
                oError.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oError.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oError.ExecuteNonQuery();
            }
        }

        private static int nextImportVersion(SqlConnection oConn, SqlTransaction oTransaction,
            int nCompanyRowId, string sSourceType, string sReturnPeriod)
        {
            using var oCmd = new SqlCommand(@"
                SELECT ISNULL(MAX(version_no), 0) + 1
                FROM TBL_RECON_IMPORT
                WHERE company2bus_acc = @nCompanyRowId
                  AND recon_type = 'GST'
                  AND source_type = @sSourceType
                  AND return_period = @sReturnPeriod;", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sSourceType", sSourceType);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
            return Convert.ToInt32(oCmd.ExecuteScalar(), CultureInfo.InvariantCulture);
        }

        private static void insertImportErrors(SqlConnection oConn, SqlTransaction oTransaction,
            int nImportRowId, int nCompanyRowId, List<string> aErrors)
        {
            if (!hasTable(oConn, "TBL_RECON_IMPORT_ERROR", oTransaction) || aErrors.Count == 0) return;
            int nRowNo = 0;
            foreach (string sError in aErrors)
            {
                nRowNo++;
                using var oCmd = new SqlCommand(@"
                    INSERT INTO TBL_RECON_IMPORT_ERROR
                        (row_id, import2recon_import, company2bus_acc, row_no, field_name, raw_value, error_message)
                    VALUES
                        (NEXT VALUE FOR seq_RECON_IMPORT_ERROR, @nImportRowId, @nCompanyRowId, @nRowNo,
                         'Parser', NULL, @sErrorMessage);", oConn, oTransaction);
                oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oCmd.Parameters.AddWithValue("@nRowNo", nRowNo);
                string sMessage = string.IsNullOrEmpty(sError) ? "Import error" : sError;
                if (sMessage.Length > 1000) sMessage = sMessage.Substring(0, 1000);
                oCmd.Parameters.AddWithValue("@sErrorMessage", sMessage);
                oCmd.ExecuteNonQuery();
            }
        }

        private static void clearAutoMatchesForSource(SqlConnection oConn, int nCompanyRowId,
            string sReturnPeriod, string sSourceType, string sGstin = "")
        {
            if (sSourceType == "GSTR1")
            {
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeBookVsGstr1, sGstin);
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeGstr1Vs3B, sGstin);
            }
            else if (sSourceType == "GSTR2B")
            {
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeBookVsGstr2B, sGstin);
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeGstr2BVs3B, sGstin);
            }
            else if (sSourceType == "GSTR3B")
            {
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeGstr1Vs3B, sGstin);
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeGstr2BVs3B, sGstin);
            }
            else if (sSourceType == "PURCHASE_BOOK")
            {
                clearAutoMatchesForPeriod(oConn, nCompanyRowId, sReturnPeriod, MatchScopeBookVsGstr2B, sGstin);
            }
        }

        private static void clearAutoMatchesForPeriod(SqlConnection oConn, int nCompanyRowId,
            string sReturnPeriod, string sMatchScope, string sGstin = "")
        {
            using var oCmd = new SqlCommand(@"
                DELETE FROM TBL_RECON_GST_MATCH
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR ISNULL(our_gstin, '') = @sGstin)
                  AND match_scope = @sMatchScope
                  AND return_period = @sReturnPeriod
                  AND ISNULL(match_type, '') <> 'MANUAL';", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sGstin", normaliseGstin(sGstin));
            oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
            oCmd.ExecuteNonQuery();
        }

        private static void clearAutoMatches(SqlConnection oConn, int nCompanyRowId, string sFromDate,
            string sToDate, string sMatchScope, string sGstin = "")
        {
            /* Remove rows whose book/portal document no longer exists. This can
               happen because the adapters replace book rows for the window;
               the audit row is still preserved in TBL_RECON_AUDIT. */
            using (var oOrphan = new SqlCommand(@"
                DELETE m
                FROM TBL_RECON_GST_MATCH m
                WHERE m.company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin)
                  AND m.match_scope = @sMatchScope
                  AND
                  (
                      (m.book_row_id IS NOT NULL AND NOT EXISTS
                          (SELECT 1 FROM TBL_RECON_BOOK_DOC b WHERE b.row_id = m.book_row_id))
                      OR
                      (m.gst_doc2recon_gst_doc IS NOT NULL AND NOT EXISTS
                          (SELECT 1 FROM TBL_RECON_GST_DOC d WHERE d.row_id = m.gst_doc2recon_gst_doc))
                  );", oConn))
            {
                oOrphan.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oOrphan.Parameters.AddWithValue("@sGstin", normaliseGstin(sGstin));
                oOrphan.Parameters.AddWithValue("@sMatchScope", sMatchScope);
                oOrphan.ExecuteNonQuery();
            }

            using var oCmd = new SqlCommand(@"
                DELETE FROM TBL_RECON_GST_MATCH
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR ISNULL(our_gstin, '') = @sGstin)
                  AND match_scope = @sMatchScope
                  AND ISNULL(match_type, '') <> 'MANUAL'
                  AND return_period >= CONVERT(char(7), TRY_CONVERT(date, @sFromDate), 120)
                  AND return_period <= CONVERT(char(7), TRY_CONVERT(date, @sToDate), 120);", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sGstin", normaliseGstin(sGstin));
            oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope);
            oCmd.Parameters.AddWithValue("@sFromDate", sFromDate ?? "");
            oCmd.Parameters.AddWithValue("@sToDate", sToDate ?? "");
            oCmd.ExecuteNonQuery();
        }

        private static List<Dictionary<string, object?>> getSettings(int nCompanyRowId)
        {
            using var oConn = new SqlConnection(ReconConnectionString);
            using var oCmd = new SqlCommand(@"
                SELECT row_id, recon_type, date_tolerance_days, amount_tolerance_abs,
                       amount_tolerance_percent, rounding_writeoff_limit,
                       allow_fuzzy_invoice_no, allow_aggregate_match
                FROM TBL_RECON_SETTING
                WHERE company2bus_acc = @nCompanyRowId AND active = 1
                ORDER BY recon_type;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oConn.Open();
            using var oReader = oCmd.ExecuteReader();
            return readRows(oReader);
        }

        private static List<Dictionary<string, object?>> getImportList(int nCompanyRowId, int nTop, string? sGstin = null)
        {
            using var oConn = new SqlConnection(ReconConnectionString);
            oConn.Open();
            bool bPhase1 = hasColumn(oConn, "TBL_RECON_IMPORT", "version_no");
            string sExtra = bPhase1
                ? @",
                    version_no AS VersionNo, is_active AS IsActive, is_deleted AS IsDeleted,
                    replaced_import_id AS ReplacedImportId, superseded_by_import_id AS SupersededByImportId,
                    amendment_type AS AmendmentType"
                : @",
                    1 AS VersionNo, CAST(1 AS BIT) AS IsActive, CAST(0 AS BIT) AS IsDeleted,
                    CAST(NULL AS INT) AS ReplacedImportId, CAST(NULL AS INT) AS SupersededByImportId,
                    CAST(NULL AS VARCHAR(20)) AS AmendmentType";
            using var oCmd = new SqlCommand($@"
                SELECT TOP ({Math.Max(1, nTop)})
                    row_id AS ImportRowId, source_type AS SourceType, return_period AS ReturnPeriod,
                    ISNULL(gstin, '') AS Gstin,
                    file_name AS FileName, status AS Status, total_rows AS TotalRows,
                    success_rows AS SuccessRows, error_rows AS ErrorRows,
                    CONVERT(VARCHAR(19), imported_on, 120) AS ImportedOn {sExtra}
                FROM TBL_RECON_IMPORT
                WHERE company2bus_acc = @nCompanyRowId AND recon_type = 'GST'
                  AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin)
                ORDER BY row_id DESC;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sGstin", normaliseGstin(sGstin));
            using var oReader = oCmd.ExecuteReader();
            return readRows(oReader);
        }

        private static int insertImport(SqlConnection oConn, SqlTransaction oTransaction, int nCompanyRowId,
            string sSourceType, string sReturnPeriod, DateTime dPeriodFrom, DateTime dPeriodTo, string sGstin,
            string sFileName, string sFileHash, int nLoginUserRowId, int nTotalRows, int nErrorRows,
            int nVersionNo, int nReplacedImportRowId, string sFileContent)
        {
            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_IMPORT
                (
                    row_id, company2bus_acc, recon_type, source_type, fy, return_period,
                    period_from, period_to, gstin, file_name, file_hash, parser_version,
                    status, total_rows, success_rows, error_rows, imported_by, imported_on, create_user,
                    version_no, is_active, is_deleted, replaced_import_id, file_content
                )
                OUTPUT INSERTED.row_id
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_IMPORT, @nCompanyRowId, 'GST', @sSourceType, @sFy, @sReturnPeriod,
                    @dPeriodFrom, @dPeriodTo, @sGstin, @sFileName, @sFileHash, @sParserVersion,
                    'IMPORTING', @nTotalRows, 0, @nErrorRows, @nLoginUserRowId, SYSUTCDATETIME(), @nLoginUserRowId,
                    @nVersionNo, 1, 0, @nReplacedImportRowId, @sFileContent
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sSourceType", sSourceType);
            oCmd.Parameters.AddWithValue("@sFy", financialYear(dPeriodFrom));
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
            oCmd.Parameters.AddWithValue("@dPeriodFrom", dPeriodFrom);
            oCmd.Parameters.AddWithValue("@dPeriodTo", dPeriodTo);
            oCmd.Parameters.AddWithValue("@sGstin", (object?)sGstin ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sFileName", (object?)sFileName ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sFileHash", sFileHash);
            oCmd.Parameters.AddWithValue("@sParserVersion",
                sSourceType == "GSTR1" ? Gstr1Parser.ParserVersion
                : sSourceType == "GSTR2B" ? Gstr2BParser.ParserVersion
                : sSourceType == "PURCHASE_BOOK" ? PurchaseRegisterParser.ParserVersion
                : Gstr3BParser.ParserVersion);
            oCmd.Parameters.AddWithValue("@nTotalRows", nTotalRows);
            oCmd.Parameters.AddWithValue("@nErrorRows", nErrorRows);
            oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
            oCmd.Parameters.AddWithValue("@nVersionNo", nVersionNo);
            oCmd.Parameters.AddWithValue("@nReplacedImportRowId", nReplacedImportRowId > 0 ? nReplacedImportRowId : DBNull.Value);
            oCmd.Parameters.AddWithValue("@sFileContent", string.IsNullOrWhiteSpace(sFileContent) ? DBNull.Value : (object)sFileContent);
            return Convert.ToInt32(oCmd.ExecuteScalar());
        }

        private static void insertBookDoc(SqlConnection oConn, SqlTransaction oTransaction, int nImportRowId,
            int nCompanyRowId, string sSchemaVariant, ReconGstDoc oDoc, int nSourceRowId, int nLoginUserRowId)
        {
            DateTime dFyDate = oDoc.DocDate
                ?? (DateTime.TryParseExact((oDoc.ReturnPeriod ?? "") + "-01", "yyyy-MM-dd",
                    CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dPeriodDate)
                    ? dPeriodDate : DateTime.Today);
            string sMatchKey = string.Join("|", new[]
            {
                oDoc.OurGstin ?? "",
                oDoc.CounterpartyGstin ?? "",
                oDoc.DocNo ?? "",
                oDoc.DocType ?? ""
            });
            if (sMatchKey.Length > 250) sMatchKey = sMatchKey.Substring(0, 250);

            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_BOOK_DOC
                (
                    row_id, import2recon_import, company2bus_acc, gstin, schema_variant, book_source,
                    source_table, source_row_id, doc_type, doc_no, doc_no_raw, doc_date, fy, period,
                    counterparty_name, counterparty_gstin, taxable_value, igst, cgst, sgst, cess,
                    invoice_value, place_of_supply, reverse_charge, match_key, raw_ref,
                    create_date, create_user
                )
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_BOOK_DOC, @nImportRowId, @nCompanyRowId, @sOurGstin, @sSchemaVariant, 'PURCHASE',
                    'PURCHASE_REGISTER_CSV', @nSourceRowId, @sDocType, @sDocNo, @sDocNoRaw, @dDocDate, @sFy, @sPeriod,
                    @sCounterpartyName, @sCounterpartyGstin, @nTaxableValue, @nIgst, @nCgst, @nSgst, @nCess,
                    @nInvoiceValue, @sPlaceOfSupply, @lReverseCharge, @sMatchKey, @sRawRef,
                    SYSUTCDATETIME(), @nLoginUserRowId
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sOurGstin", (object?)oDoc.OurGstin ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sSchemaVariant", sSchemaVariant);
            oCmd.Parameters.AddWithValue("@nSourceRowId", nSourceRowId);
            oCmd.Parameters.AddWithValue("@sDocType", oDoc.DocType ?? "INV");
            oCmd.Parameters.AddWithValue("@sDocNo", (object?)oDoc.DocNo ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sDocNoRaw", (object?)oDoc.DocNoRaw ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@dDocDate", (object?)oDoc.DocDate ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sFy", financialYear(dFyDate));
            oCmd.Parameters.AddWithValue("@sPeriod", (object?)oDoc.ReturnPeriod ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sCounterpartyName", (object?)oDoc.CounterpartyName ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sCounterpartyGstin", (object?)oDoc.CounterpartyGstin ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nTaxableValue", oDoc.TaxableValue);
            oCmd.Parameters.AddWithValue("@nIgst", oDoc.Igst);
            oCmd.Parameters.AddWithValue("@nCgst", oDoc.Cgst);
            oCmd.Parameters.AddWithValue("@nSgst", oDoc.Sgst);
            oCmd.Parameters.AddWithValue("@nCess", oDoc.Cess);
            oCmd.Parameters.AddWithValue("@nInvoiceValue", oDoc.InvoiceValue);
            oCmd.Parameters.AddWithValue("@sPlaceOfSupply", (object?)oDoc.PlaceOfSupply ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@lReverseCharge", oDoc.ReverseCharge);
            oCmd.Parameters.AddWithValue("@sMatchKey", sMatchKey);
            oCmd.Parameters.AddWithValue("@sRawRef", (object?)oDoc.RawJson ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
            oCmd.ExecuteNonQuery();
        }

        private static int insertGstDoc(SqlConnection oConn, SqlTransaction oTransaction, int nImportRowId,
            int nCompanyRowId, string sReturnType, ReconGstDoc oDoc, int nLoginUserRowId)
        {
            string sMatchKey = string.Join("|", new[]
            {
                oDoc.OurGstin ?? "",
                oDoc.CounterpartyGstin ?? "",
                oDoc.DocNo ?? "",
                oDoc.DocDate?.ToString("yyyy-MM-dd") ?? "",
                oDoc.DocType ?? ""
            });

            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_GST_DOC
                (
                    row_id, import2recon_import, company2bus_acc, return_type, section, doc_type,
                    our_gstin, return_period, counterparty_gstin, counterparty_name,
                    doc_no, doc_no_raw, doc_date, original_doc_no, original_doc_date,
                    place_of_supply, reverse_charge, taxable_value, igst, cgst, sgst, cess,
                    invoice_value, gst_rate, hsn_sac, irn, itc_available, itc_eligibility,
                    itc_period, match_key, raw_json, create_date, create_user
                )
                OUTPUT INSERTED.row_id
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_GST_DOC, @nImportRowId, @nCompanyRowId, @sReturnType, @sSection, @sDocType,
                    @sOurGstin, @sReturnPeriod, @sCounterpartyGstin, @sCounterpartyName,
                    @sDocNo, @sDocNoRaw, @dDocDate, @sOriginalDocNo, @dOriginalDocDate,
                    @sPlaceOfSupply, @lReverseCharge, @nTaxableValue, @nIgst, @nCgst, @nSgst, @nCess,
                    @nInvoiceValue, @nGstRate, @sHsnSac, @sIrn, @lItcAvailable, @sItcEligibility,
                    @sItcPeriod, @sMatchKey, @sRawJson, SYSUTCDATETIME(), @nLoginUserRowId
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sReturnType", sReturnType);
            oCmd.Parameters.AddWithValue("@sSection", oDoc.Section ?? "");
            oCmd.Parameters.AddWithValue("@sDocType", oDoc.DocType ?? "INV");
            oCmd.Parameters.AddWithValue("@sOurGstin", (object?)oDoc.OurGstin ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", oDoc.ReturnPeriod ?? "");
            oCmd.Parameters.AddWithValue("@sCounterpartyGstin", (object?)oDoc.CounterpartyGstin ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sCounterpartyName", (object?)oDoc.CounterpartyName ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sDocNo", (object?)oDoc.DocNo ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sDocNoRaw", (object?)oDoc.DocNoRaw ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@dDocDate", (object?)oDoc.DocDate ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sOriginalDocNo", (object?)oDoc.OriginalDocNo ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@dOriginalDocDate", (object?)oDoc.OriginalDocDate ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sPlaceOfSupply", (object?)oDoc.PlaceOfSupply ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@lReverseCharge", oDoc.ReverseCharge);
            oCmd.Parameters.AddWithValue("@nTaxableValue", oDoc.TaxableValue);
            oCmd.Parameters.AddWithValue("@nIgst", oDoc.Igst);
            oCmd.Parameters.AddWithValue("@nCgst", oDoc.Cgst);
            oCmd.Parameters.AddWithValue("@nSgst", oDoc.Sgst);
            oCmd.Parameters.AddWithValue("@nCess", oDoc.Cess);
            oCmd.Parameters.AddWithValue("@nInvoiceValue", oDoc.InvoiceValue);
            oCmd.Parameters.AddWithValue("@nGstRate", (object?)oDoc.GstRate ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sHsnSac", (object?)oDoc.HsnSac ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sIrn", (object?)oDoc.Irn ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@lItcAvailable", (object?)oDoc.ItcAvailable ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sItcEligibility", (object?)oDoc.ItcEligibility ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sItcPeriod", DBNull.Value);
            oCmd.Parameters.AddWithValue("@sMatchKey", sMatchKey);
            oCmd.Parameters.AddWithValue("@sRawJson", (object?)oDoc.RawJson ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
            return Convert.ToInt32(oCmd.ExecuteScalar());
        }

        private static void insertGstDocLine(SqlConnection oConn, SqlTransaction oTransaction, int nDocRowId, ReconGstDocLine oLine)
        {
            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_GST_DOC_LINE
                (
                    row_id, doc2recon_gst_doc, line_no, hsn_sac, gst_rate,
                    taxable_value, igst, cgst, sgst, cess, raw_json, create_date
                )
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_GST_DOC_LINE, @nDocRowId, @nLineNo, @sHsnSac, @nGstRate,
                    @nTaxableValue, @nIgst, @nCgst, @nSgst, @nCess, @sRawJson, SYSUTCDATETIME()
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nDocRowId", nDocRowId);
            oCmd.Parameters.AddWithValue("@nLineNo", oLine.LineNo);
            oCmd.Parameters.AddWithValue("@sHsnSac", (object?)oLine.HsnSac ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nGstRate", (object?)oLine.GstRate ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nTaxableValue", oLine.TaxableValue);
            oCmd.Parameters.AddWithValue("@nIgst", oLine.Igst);
            oCmd.Parameters.AddWithValue("@nCgst", oLine.Cgst);
            oCmd.Parameters.AddWithValue("@nSgst", oLine.Sgst);
            oCmd.Parameters.AddWithValue("@nCess", oLine.Cess);
            oCmd.Parameters.AddWithValue("@sRawJson", (object?)oLine.RawJson ?? DBNull.Value);
            oCmd.ExecuteNonQuery();
        }

        private static void insertGstr3BRow(SqlConnection oConn, SqlTransaction oTransaction, int nImportRowId,
            int nCompanyRowId, string sOurGstin, string sReturnPeriod, ReconGstr3BRow oRow, int nLoginUserRowId)
        {
            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_GSTR3B_SUMMARY
                (
                    row_id, import2recon_import, company2bus_acc, our_gstin, return_period,
                    table_no, description, taxable_value, igst, cgst, sgst, cess,
                    itc_available, itc_reversed, itc_net, paid_cash, paid_credit,
                    raw_json, create_date, create_user
                )
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_GSTR3B_SUMMARY, @nImportRowId, @nCompanyRowId, @sOurGstin, @sReturnPeriod,
                    @sTableNo, @sDescription, @nTaxableValue, @nIgst, @nCgst, @nSgst, @nCess,
                    @nItcAvailable, @nItcReversed, @nItcNet, @nPaidCash, @nPaidCredit,
                    @sRawJson, SYSUTCDATETIME(), @nLoginUserRowId
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sOurGstin", (object?)sOurGstin ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
            oCmd.Parameters.AddWithValue("@sTableNo", oRow.TableNo ?? "");
            oCmd.Parameters.AddWithValue("@sDescription", oRow.Description ?? "");
            oCmd.Parameters.AddWithValue("@nTaxableValue", oRow.TaxableValue);
            oCmd.Parameters.AddWithValue("@nIgst", oRow.Igst);
            oCmd.Parameters.AddWithValue("@nCgst", oRow.Cgst);
            oCmd.Parameters.AddWithValue("@nSgst", oRow.Sgst);
            oCmd.Parameters.AddWithValue("@nCess", oRow.Cess);
            oCmd.Parameters.AddWithValue("@nItcAvailable", (object?)oRow.ItcAvailable ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nItcReversed", (object?)oRow.ItcReversed ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nItcNet", (object?)oRow.ItcNet ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nPaidCash", (object?)oRow.PaidCash ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nPaidCredit", (object?)oRow.PaidCredit ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sRawJson", (object?)oRow.RawJson ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
            oCmd.ExecuteNonQuery();
        }

        private static void updateImportStatus(SqlConnection oConn, SqlTransaction oTransaction, int nImportRowId,
            int nSuccessRows, List<string> aErrors)
        {
            using var oCmd = new SqlCommand(@"
                UPDATE TBL_RECON_IMPORT
                SET status = @sStatus,
                    success_rows = @nSuccessRows,
                    error_rows = @nErrorRows,
                    error_report = @sErrorReport
                WHERE row_id = @nImportRowId;", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@sStatus", aErrors.Count == 0 ? "IMPORTED" : "PARTIAL");
            oCmd.Parameters.AddWithValue("@nSuccessRows", nSuccessRows);
            oCmd.Parameters.AddWithValue("@nErrorRows", aErrors.Count);
            oCmd.Parameters.AddWithValue("@sErrorReport", JsonConvert.SerializeObject(aErrors));
            oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
            oCmd.ExecuteNonQuery();
        }

        private static void addMatchFilterParameters(SqlCommand oCmd, int nCompanyRowId, string sReturnPeriod,
            string sMatchStatus, string sActionStatus, string sMatchScope, string sExceptionType = "", string sGstin = "")
        {
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sMatchScope", string.IsNullOrWhiteSpace(sMatchScope) ? MatchScopeBookVsGstr1 : sMatchScope);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
            oCmd.Parameters.AddWithValue("@sGstin", normaliseGstin(sGstin));
            oCmd.Parameters.AddWithValue("@sMatchStatus", sMatchStatus ?? "");
            oCmd.Parameters.AddWithValue("@sActionStatus", sActionStatus ?? "");
            oCmd.Parameters.AddWithValue("@sExceptionType", sExceptionType ?? "");
        }

        private static void addExceptionQueueParameters(SqlCommand oCmd, int nCompanyRowId, string sReturnPeriod,
            string sMatchScope, string sExceptionType, string sActionStatus, string sMatchStatus, string sGstin = "")
        {
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
            oCmd.Parameters.AddWithValue("@sGstin", normaliseGstin(sGstin));
            oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope ?? "");
            oCmd.Parameters.AddWithValue("@sExceptionType", sExceptionType ?? "");
            oCmd.Parameters.AddWithValue("@sActionStatus", sActionStatus ?? "");
            oCmd.Parameters.AddWithValue("@sMatchStatus", sMatchStatus ?? "");
        }

        private static decimal? toNullableDecimal(object? oValue)
        {
            if (oValue == null || oValue == DBNull.Value) return null;
            return Convert.ToDecimal(oValue, CultureInfo.InvariantCulture);
        }

        private static List<Dictionary<string, object?>> readRows(SqlDataReader oReader)
        {
            var aRows = new List<Dictionary<string, object?>>();
            while (oReader.Read())
            {
                var oRow = new Dictionary<string, object?>(StringComparer.OrdinalIgnoreCase);
                for (int i = 0; i < oReader.FieldCount; i++)
                {
                    string sName = oReader.GetName(i);
                    if (oReader.IsDBNull(i))
                    {
                        oRow[sName] = null;
                    }
                    else
                    {
                        object oValue = oReader.GetValue(i);
                        if (oValue is DateTime dValue)
                            oRow[sName] = dValue.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
                        else if (oValue is DateTimeOffset dOffset)
                            oRow[sName] = dOffset.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
                        else
                            oRow[sName] = oValue;
                    }
                }
                aRows.Add(oRow);
            }
            return aRows;
        }

        private static ApiOutputWrap success(Dictionary<string, string> oData)
        {
            return new ApiOutputWrap { Result = 1, ErrorMsg = "", DataOutPackets = oData };
        }

        private static string get(Dictionary<string, string> oData, string sName)
        {
            return oData != null && oData.TryGetValue(sName, out string? sValue) ? (sValue ?? "") : "";
        }

        private static int parseInt(string? sValue, int nDefault)
        {
            return int.TryParse(sValue, NumberStyles.Any, CultureInfo.InvariantCulture, out int nValue) ? nValue : nDefault;
        }

        private static string NormaliseSourceType(string sSourceType)
        {
            string sValue = (sSourceType ?? "").Trim().ToUpperInvariant().Replace("-", "").Replace(" ", "");
            if (sValue == "GSTR1") return "GSTR1";
            if (sValue == "GSTR3B") return "GSTR3B";
            if (sValue == "GSTR2B") return "GSTR2B";
            if (sValue == "PURCHASE" || sValue == "PURCHASEBOOK" || sValue == "PURCHASEREGISTER" ||
                sValue == "PURCHASEBOOKCSV" || sValue == "BOOKPURCHASE")
                return "PURCHASE_BOOK";
            return sValue;
        }

        private static string computeSha256(string sContent)
        {
            using var oSha = SHA256.Create();
            byte[] aBytes = Encoding.UTF8.GetBytes(sContent ?? "");
            return Convert.ToHexString(oSha.ComputeHash(aBytes)).ToLowerInvariant();
        }

        private static string financialYear(DateTime dDate)
        {
            int nStartYear = dDate.Month >= 4 ? dDate.Year : dDate.Year - 1;
            return $"{nStartYear}-{(nStartYear + 1) % 100:00}";
        }
    }
}
