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
    public static class GstReconciliationDataAccess
    {
        private const string MatchScopeBookVsGstr1 = "BOOK_VS_GSTR1";
        private const string MatchScopeBookVsGstr2B = "BOOK_VS_GSTR2B";
        private const string MatchScopeGstr1Vs3B = "GSTR1_VS_3B";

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

            oRet["CompanyRowId"] = nCompanyRowId.ToString(CultureInfo.InvariantCulture);
            oRet["LogisticSessionData"] = JsonConvert.SerializeObject(oSession);
            oRet["Settings"] = JsonConvert.SerializeObject(getSettings(nCompanyRowId));
            oRet["Imports"] = JsonConvert.SerializeObject(getImportList(nCompanyRowId, 20));
            oRet["ReconSource"] = ReconSourceLabel;
            oRet["LatestPeriod"] = getLatestPeriod(nCompanyRowId);

            using (var oConn = new SqlConnection(ReconConnectionString))
            {
                oConn.Open();
                oRet["SchemaVariant"] = getSchemaVariant(oConn);
                var oCompany = getCompanyInfo(oConn, nCompanyRowId);
                oRet["CompanyName"] = oCompany.Name;
                oRet["CompanyGstin"] = oCompany.Gstin;
            }

            oRet["AppVariables"] = "{}";
            return oRet;
        }

        public static Dictionary<string, string> getGstReconImportList(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
            return new Dictionary<string, string>
            {
                ["Imports"] = JsonConvert.SerializeObject(getImportList(nCompanyRowId, 50))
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
                string sOurGstin = get(oDataInPackets, "OurGstin");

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
                    int nNormalised = normaliseLegacyBookRows(oConn, nCompanyRowId, sFromDate, sToDate, "SALES", nLoginUserRowId);
                    oRetData["NormalisedRows"] = nNormalised.ToString(CultureInfo.InvariantCulture);
                }

                clearAutoMatches(oConn, nCompanyRowId, sFromDate, sToDate, MatchScopeBookVsGstr1);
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
                string sOurGstin = get(oDataInPackets, "OurGstin");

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

                int nNormalised = normaliseLegacyBookRows(oConn, nCompanyRowId, sFromDate, sToDate, "PURCHASE", nLoginUserRowId);
                clearAutoMatches(oConn, nCompanyRowId, sFromDate, sToDate, MatchScopeBookVsGstr2B);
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
                string sOurGstin = get(oDataInPackets, "Gstin");
                string sReplaceBatch = get(oDataInPackets, "ReplaceBatch");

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

                // Duplicate guard: same company + source + period + file content.
                using (var oCheck = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'GST'
                      AND source_type = @sSourceType
                      AND return_period = @sReturnPeriod
                      AND file_hash = @sFileHash
                      AND status IN ('IMPORTED', 'PARTIAL');", oConn, oTransaction))
                {
                    oCheck.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCheck.Parameters.AddWithValue("@sSourceType", sSourceType);
                    oCheck.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oCheck.Parameters.AddWithValue("@sFileHash", sFileHash);
                    object? oExisting = oCheck.ExecuteScalar();
                    if (oExisting != null && sReplaceBatch != "1")
                    {
                        oTransaction.Rollback();
                        oRetData["ErrorReport"] = JsonConvert.SerializeObject(new[] { "This file has already been imported for the same company and period." });
                        return new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = "Duplicate import. Re-import with ReplaceBatch=1 only after confirming the earlier batch should be replaced.",
                            DataOutPackets = oRetData
                        };
                    }
                }

                int nImportRowId = insertImport(oConn, oTransaction, nCompanyRowId, sSourceType, sReturnPeriod,
                    dPeriodFrom, dPeriodTo, sOurGstin, sFileName, sFileHash, nLoginUserRowId, nTotalRows, aErrors.Count);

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

                updateImportStatus(oConn, oTransaction, nImportRowId, aDocs.Count + a3BRows.Count, aErrors);

                oTransaction.Commit();

                oRetData["ImportRowId"] = nImportRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["TotalRows"] = nTotalRows.ToString(CultureInfo.InvariantCulture);
                oRetData["SuccessRows"] = (aDocs.Count + a3BRows.Count).ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorRows"] = aErrors.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorReport"] = JsonConvert.SerializeObject(aErrors);
                oRetData["StatusMsg"] = $"Imported {aDocs.Count + a3BRows.Count} row(s) from {sFileName}.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - import file", oRetData);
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
                string sMatchScope = get(oDataInPackets, "MatchScope");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsGstr1;

                string sProc =
                    sMatchScope == MatchScopeGstr1Vs3B ? "lgt_sp_recon_gstr3b_control_run"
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
                if (sMatchScope != MatchScopeGstr1Vs3B)
                {
                    oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope);
                }
                oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);

                oConn.Open();
                using var oReader = oCmd.ExecuteReader();
                var aRows = readRows(oReader);
                oRetData["Summary"] = JsonConvert.SerializeObject(aRows.FirstOrDefault() ?? new Dictionary<string, object?>());
                oRetData["MatchScope"] = sMatchScope;
                oRetData["StatusMsg"] = sMatchScope == MatchScopeBookVsGstr2B
                    ? "GSTR-2B match completed."
                    : "Match run completed.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - run match", oRetData);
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
                string sMatchStatus = get(oDataInPackets, "MatchStatus");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sMatchScope = get(oDataInPackets, "MatchScope");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsGstr1;
                int nPageNo = Math.Max(1, parseInt(get(oDataInPackets, "PageNo"), 1));
                int nPageSize = Math.Min(500, Math.Max(10, parseInt(get(oDataInPackets, "PageSize"), 100)));

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                string sWhere = @"
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = @sMatchScope
                      AND m.return_period = @sReturnPeriod
                      AND (@sMatchStatus = '' OR m.match_status = @sMatchStatus)
                      AND (@sActionStatus = '' OR m.action_status = @sActionStatus)";

                using (var oCount = new SqlCommand("SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m " + sWhere, oConn))
                {
                    addMatchFilterParameters(oCount, nCompanyRowId, sReturnPeriod, sMatchStatus, sActionStatus, sMatchScope);
                    oRetData["TotalCount"] = Convert.ToInt64(oCount.ExecuteScalar()).ToString(CultureInfo.InvariantCulture);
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
                    FROM TBL_RECON_GST_MATCH m
                    LEFT JOIN TBL_RECON_BOOK_DOC b ON b.row_id = m.book_row_id
                    LEFT JOIN TBL_RECON_GST_DOC d ON d.row_id = m.gst_doc2recon_gst_doc
                    " + sWhere + @"
                    ORDER BY m.match_status, m.row_id DESC
                    OFFSET @nOffset ROWS FETCH NEXT @nPageSize ROWS ONLY;";

                using var oCmd = new SqlCommand(sSql, oConn);
                addMatchFilterParameters(oCmd, nCompanyRowId, sReturnPeriod, sMatchStatus, sActionStatus, sMatchScope);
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

        public static ApiOutputWrap getGstReconGstr3BSummary(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");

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
                      AND m.match_scope = 'GSTR1_VS_3B'
                      AND m.return_period = @sReturnPeriod
                    ORDER BY m.section;", oConn))
                {
                    oControl.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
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
                      AND return_period = @sReturnPeriod
                    ORDER BY table_no, row_id;", oConn))
                {
                    oSummary.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSummary.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oSummary.ExecuteReader();
                    oRetData["SummaryRows"] = JsonConvert.SerializeObject(readRows(oReader));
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

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                using (var oSummary = new SqlCommand(@"
                    SELECT
                        (SELECT COUNT(*) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'SALES' AND b.period = @sReturnPeriod) AS BookDocs,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND d.return_type = 'GSTR1' AND d.return_period = @sReturnPeriod) AS Gstr1Docs,
                        (SELECT COUNT(*) FROM TBL_RECON_GSTR3B_SUMMARY s
                          WHERE s.company2bus_acc = @nCompanyRowId AND s.return_period = @sReturnPeriod) AS Gstr3BRows,
                        (SELECT COUNT(*) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'PURCHASE' AND b.period = @sReturnPeriod) AS PurchaseDocs,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND d.return_type = 'GSTR2B' AND d.return_period = @sReturnPeriod) AS Gstr2BDocs,
                        (SELECT ISNULL(SUM(b.taxable_value), 0) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'SALES' AND b.period = @sReturnPeriod) AS BookTaxable,
                        (SELECT ISNULL(SUM(d.taxable_value), 0) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND d.return_type = 'GSTR1' AND d.return_period = @sReturnPeriod) AS Gstr1Taxable,
                        (SELECT ISNULL(SUM(s.taxable_value), 0) FROM TBL_RECON_GSTR3B_SUMMARY s
                          WHERE s.company2bus_acc = @nCompanyRowId AND s.return_period = @sReturnPeriod AND s.table_no = '3.1(a)') AS Gstr3BTaxable,
                        (SELECT ISNULL(SUM(b.taxable_value), 0) FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'PURCHASE' AND b.period = @sReturnPeriod) AS PurchaseTaxable,
                        (SELECT ISNULL(SUM(d.taxable_value), 0) FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND d.return_type = 'GSTR2B' AND d.return_period = @sReturnPeriod) AS Gstr2BTaxable,
                        (SELECT ISNULL(SUM(ISNULL(b.igst,0) + ISNULL(b.cgst,0) + ISNULL(b.sgst,0) + ISNULL(b.cess,0)), 0)
                           FROM TBL_RECON_BOOK_DOC b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'PURCHASE' AND b.period = @sReturnPeriod) AS PurchaseTax,
                        (SELECT ISNULL(SUM(ISNULL(d.igst,0) + ISNULL(d.cgst,0) + ISNULL(d.sgst,0) + ISNULL(d.cess,0)), 0)
                           FROM TBL_RECON_GST_DOC d
                          WHERE d.company2bus_acc = @nCompanyRowId AND d.return_type = 'GSTR2B' AND d.return_period = @sReturnPeriod) AS Gstr2BTax,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED') AS MatchedRows,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED_WITH_DIFFERENCE') AS DifferenceRows,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_GSTR1') AS MissingInGstr1,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR1' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_BOOKS') AS MissingInBooks,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED') AS PurchaseMatched,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MATCHED_WITH_DIFFERENCE') AS PurchaseDifference,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_GSTR2B') AS MissingInGstr2B,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_status = 'MISSING_IN_BOOKS') AS MissingInPurchase,
                        (SELECT COUNT(*) FROM TBL_RECON_GST_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_GSTR2B' AND m.return_period = @sReturnPeriod AND m.match_type = 'AUTO_AGGREGATE') AS AggregateRows;", oConn))
                {
                    oSummary.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSummary.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oSummary.ExecuteReader();
                    oRetData["Summary"] = JsonConvert.SerializeObject(readRows(oReader).FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                using (var oStatus = new SqlCommand(@"
                    SELECT ISNULL(m.match_status, 'UNKNOWN') AS MatchStatus, COUNT(*) AS MatchCount
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = 'BOOK_VS_GSTR1'
                      AND m.return_period = @sReturnPeriod
                    GROUP BY m.match_status
                    ORDER BY MatchCount DESC;", oConn))
                {
                    oStatus.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oStatus.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oStatus.ExecuteReader();
                    oRetData["ByStatus"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                using (var oStatus2B = new SqlCommand(@"
                    SELECT ISNULL(m.match_status, 'UNKNOWN') AS MatchStatus, COUNT(*) AS MatchCount
                    FROM TBL_RECON_GST_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = 'BOOK_VS_GSTR2B'
                      AND m.return_period = @sReturnPeriod
                    GROUP BY m.match_status
                    ORDER BY MatchCount DESC;", oConn))
                {
                    oStatus2B.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oStatus2B.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    using var oReader = oStatus2B.ExecuteReader();
                    oRetData["ByStatus2B"] = JsonConvert.SerializeObject(readRows(oReader));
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

                if (string.IsNullOrWhiteSpace(sMatchRowIds))
                    throw new InvalidOperationException("Select at least one workbench row.");
                if (!new[] { "ACCEPTED", "IGNORED", "RESOLVED", "OPEN" }.Contains(sActionStatus))
                    throw new InvalidOperationException("ActionStatus must be ACCEPTED, IGNORED, RESOLVED or OPEN.");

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
                int nUpdated = 0;

                foreach (int nMatchRowId in aRowIds)
                {
                    string sOldValue = "";
                    using (var oRead = new SqlCommand(@"
                        SELECT TOP (1) CONCAT(ISNULL(match_status, ''), '|', ISNULL(action_status, ''), '|', ISNULL(remarks, ''))
                        FROM TBL_RECON_GST_MATCH
                        WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                    {
                        oRead.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                        oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                        sOldValue = oRead.ExecuteScalar()?.ToString() ?? "";
                    }

                    using (var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_GST_MATCH
                        SET action_status = @sActionStatus,
                            remarks = @sRemarks,
                            match_type = 'MANUAL',
                            resolved_by = @nLoginUserRowId,
                            resolved_on = CASE WHEN @sActionStatus = 'OPEN' THEN NULL ELSE SYSUTCDATETIME() END,
                            modify_date = SYSUTCDATETIME(),
                            modify_user = @nLoginUserRowId
                        WHERE row_id = @nMatchRowId
                          AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                    {
                        oUpdate.Parameters.AddWithValue("@sActionStatus", sActionStatus);
                        oUpdate.Parameters.AddWithValue("@sRemarks", (object?)sRemarks ?? DBNull.Value);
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
                             @sOldValue, @sRemarks, @sRemarks, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
                    {
                        oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                        oAudit.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                        oAudit.Parameters.AddWithValue("@sActionStatus", sActionStatus);
                        oAudit.Parameters.AddWithValue("@sOldValue", (object?)sOldValue ?? DBNull.Value);
                        oAudit.Parameters.AddWithValue("@sRemarks", (object?)sRemarks ?? DBNull.Value);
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

        private static string getLatestPeriod(int nCompanyRowId)
        {
            using var oConn = new SqlConnection(ReconConnectionString);
            using var oCmd = new SqlCommand(@"
                SELECT COALESCE
                (
                    (SELECT MAX(return_period) FROM TBL_RECON_GST_DOC WHERE company2bus_acc = @nCompanyRowId),
                    (SELECT MAX(return_period) FROM TBL_RECON_GSTR3B_SUMMARY WHERE company2bus_acc = @nCompanyRowId),
                    (SELECT MAX(period) FROM TBL_RECON_BOOK_DOC WHERE company2bus_acc = @nCompanyRowId),
                    ''
                );", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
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
            string sToDate, string sBookSource, int nLoginUserRowId)
        {
            var aRows = new List<(int RowId, string DocNo, string RawRef, DateTime? DocDate, string Gstin, string DocType, string OurGstin)>();

            using (var oRead = new SqlCommand(@"
                SELECT b.row_id, b.doc_no, b.raw_ref, b.doc_date, b.counterparty_gstin, b.doc_type, b.gstin
                FROM TBL_RECON_BOOK_DOC b
                WHERE b.company2bus_acc = @nCompanyRowId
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

        private static void clearAutoMatches(SqlConnection oConn, int nCompanyRowId, string sFromDate,
            string sToDate, string sMatchScope)
        {
            /* Remove rows whose book/portal document no longer exists. This can
               happen because the adapters replace book rows for the window;
               the audit row is still preserved in TBL_RECON_AUDIT. */
            using (var oOrphan = new SqlCommand(@"
                DELETE m
                FROM TBL_RECON_GST_MATCH m
                WHERE m.company2bus_acc = @nCompanyRowId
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
                oOrphan.Parameters.AddWithValue("@sMatchScope", sMatchScope);
                oOrphan.ExecuteNonQuery();
            }

            using var oCmd = new SqlCommand(@"
                DELETE FROM TBL_RECON_GST_MATCH
                WHERE company2bus_acc = @nCompanyRowId
                  AND match_scope = @sMatchScope
                  AND ISNULL(match_type, '') <> 'MANUAL'
                  AND return_period >= CONVERT(char(7), TRY_CONVERT(date, @sFromDate), 120)
                  AND return_period <= CONVERT(char(7), TRY_CONVERT(date, @sToDate), 120);", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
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

        private static List<Dictionary<string, object?>> getImportList(int nCompanyRowId, int nTop)
        {
            using var oConn = new SqlConnection(ReconConnectionString);
            using var oCmd = new SqlCommand($@"
                SELECT TOP ({Math.Max(1, nTop)})
                    row_id AS ImportRowId, source_type AS SourceType, return_period AS ReturnPeriod,
                    file_name AS FileName, status AS Status, total_rows AS TotalRows,
                    success_rows AS SuccessRows, error_rows AS ErrorRows,
                    CONVERT(VARCHAR(19), imported_on, 120) AS ImportedOn
                FROM TBL_RECON_IMPORT
                WHERE company2bus_acc = @nCompanyRowId AND recon_type = 'GST'
                ORDER BY row_id DESC;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oConn.Open();
            using var oReader = oCmd.ExecuteReader();
            return readRows(oReader);
        }

        private static int insertImport(SqlConnection oConn, SqlTransaction oTransaction, int nCompanyRowId,
            string sSourceType, string sReturnPeriod, DateTime dPeriodFrom, DateTime dPeriodTo, string sGstin,
            string sFileName, string sFileHash, int nLoginUserRowId, int nTotalRows, int nErrorRows)
        {
            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_IMPORT
                (
                    row_id, company2bus_acc, recon_type, source_type, fy, return_period,
                    period_from, period_to, gstin, file_name, file_hash, parser_version,
                    status, total_rows, success_rows, error_rows, imported_by, imported_on, create_user
                )
                OUTPUT INSERTED.row_id
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_IMPORT, @nCompanyRowId, 'GST', @sSourceType, @sFy, @sReturnPeriod,
                    @dPeriodFrom, @dPeriodTo, @sGstin, @sFileName, @sFileHash, @sParserVersion,
                    'IMPORTING', @nTotalRows, 0, @nErrorRows, @nLoginUserRowId, SYSUTCDATETIME(), @nLoginUserRowId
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
                : Gstr3BParser.ParserVersion);
            oCmd.Parameters.AddWithValue("@nTotalRows", nTotalRows);
            oCmd.Parameters.AddWithValue("@nErrorRows", nErrorRows);
            oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
            return Convert.ToInt32(oCmd.ExecuteScalar());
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
            string sMatchStatus, string sActionStatus, string sMatchScope)
        {
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sMatchScope", string.IsNullOrWhiteSpace(sMatchScope) ? MatchScopeBookVsGstr1 : sMatchScope);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod ?? "");
            oCmd.Parameters.AddWithValue("@sMatchStatus", sMatchStatus ?? "");
            oCmd.Parameters.AddWithValue("@sActionStatus", sActionStatus ?? "");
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
