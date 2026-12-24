using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DataServices.Reconciliation.ReconParsers;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    /// <summary>
    /// Data access for the TDS receivable reconciliation MVP (component
    /// 'LGT_RECON_TDS').  Mirrors the GST data access shape: one public
    /// method per flow context.
    /// </summary>
    public static class TdsReconciliationDataAccess
    {
        private const string MatchScopeBookVsStatement = "BOOK_VS_STATEMENT";
        private const string MatchScopeReceiptVsLedger = "RECEIPT_VS_LEDGER";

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
        public static Dictionary<string, string> getTdsReconPageData(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRet = new Dictionary<string, string>();
            int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
            var oSession = tryGetSession(oCoreSessionData);

            oRet["CompanyRowId"] = nCompanyRowId.ToString(CultureInfo.InvariantCulture);
            oRet["LogisticSessionData"] = JsonConvert.SerializeObject(oSession);
            oRet["Settings"] = JsonConvert.SerializeObject(getSettings(nCompanyRowId));
            oRet["Imports"] = JsonConvert.SerializeObject(getImportList(nCompanyRowId, 20));
            oRet["ReconSource"] = ReconSourceLabel;

            using var oConn = new SqlConnection(ReconConnectionString);
            oConn.Open();
            oRet["SchemaVariant"] = getSchemaVariant(oConn);
            var oCompany = getCompanyInfo(oConn, nCompanyRowId);
            oRet["CompanyName"] = oCompany.Name;
            oRet["CompanyTan"] = oCompany.Tan;
            oRet["LatestTaxYear"] = getLatestPeriod(nCompanyRowId, "TAX_YEAR");
            oRet["LatestQuarter"] = getLatestPeriod(nCompanyRowId, "QUARTER");
            return oRet;
        }

        public static Dictionary<string, string> getTdsReconImportList(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
            return new Dictionary<string, string>
            {
                ["Imports"] = JsonConvert.SerializeObject(getImportList(nCompanyRowId, 50))
            };
        }

        // ------------------------------------------------------------------
        // Book extract
        // ------------------------------------------------------------------
        public static ApiOutputWrap refreshTdsReconBook(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sFromDate = get(oDataInPackets, "FromDate");
                string sToDate = get(oDataInPackets, "ToDate");
                string sBookSource = get(oDataInPackets, "BookSource");
                if (string.IsNullOrWhiteSpace(sBookSource)) sBookSource = "ALL";

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                string sVariant = getSchemaVariant(oConn);

                using (var oCmd = new SqlCommand("lgt_sp_recon_tds_book_extract", oConn)
                {
                    CommandType = CommandType.StoredProcedure,
                    CommandTimeout = 240
                })
                {
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sFromDate", sFromDate ?? "");
                    oCmd.Parameters.AddWithValue("@sToDate", sToDate ?? "");
                    oCmd.Parameters.AddWithValue("@sBookSource", sBookSource);
                    oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                    using var oReader = oCmd.ExecuteReader();
                    oRetData["Summary"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                oRetData["SchemaVariant"] = sVariant;
                oRetData["ReconSource"] = ReconSourceLabel;
                oRetData["StatusMsg"] = $"TDS book extract refreshed ({sBookSource}). Re-run the match to rebuild results.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "TDS reconciliation - refresh book extract", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Statement import
        // ------------------------------------------------------------------
        public static ApiOutputWrap importTdsReconFile(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sSourceType = normaliseSourceType(get(oDataInPackets, "SourceType"));
                string sFileName = get(oDataInPackets, "FileName");
                string sFileContent = get(oDataInPackets, "FileContent");
                string sTaxYear = get(oDataInPackets, "TaxYear");
                string sQuarter = get(oDataInPackets, "Quarter");
                string sReplaceBatch = get(oDataInPackets, "ReplaceBatch");

                if (string.IsNullOrWhiteSpace(sFileContent))
                    throw new InvalidOperationException("The selected file is empty.");

                var aErrors = new List<string>();
                var aEntries = TdsStatementParser.Parse(sFileContent, sTaxYear, sQuarter, sSourceType, out aErrors);

                if (aEntries.Count == 0)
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

                // Effective tax year / quarter for the import header.
                string sEffTaxYear = (!string.IsNullOrWhiteSpace(sTaxYear) ? sTaxYear : (aEntries[0].TaxYear ?? ""))!;
                string sEffQuarter = (!string.IsNullOrWhiteSpace(sQuarter) ? sQuarter : (aEntries[0].Quarter ?? ""))!;
                string sFileHash = computeSha256(sFileContent);

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                using var oTransaction = oConn.BeginTransaction();

                // Duplicate guard: same company + source + period + file content.
                using (var oCheck = new SqlCommand(@"
                    SELECT TOP (1) row_id
                    FROM TBL_RECON_IMPORT
                    WHERE company2bus_acc = @nCompanyRowId
                      AND recon_type = 'TDS'
                      AND source_type = @sSourceType
                      AND return_period = @sReturnPeriod
                      AND file_hash = @sFileHash
                      AND status IN ('IMPORTED', 'PARTIAL');", oConn, oTransaction))
                {
                    oCheck.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCheck.Parameters.AddWithValue("@sSourceType", sSourceType);
                    oCheck.Parameters.AddWithValue("@sReturnPeriod", (object?)sEffQuarter ?? DBNull.Value);
                    oCheck.Parameters.AddWithValue("@sFileHash", sFileHash);
                    object? oExisting = oCheck.ExecuteScalar();
                    if (oExisting != null && sReplaceBatch != "1")
                    {
                        oTransaction.Rollback();
                        return new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = "Duplicate import. Re-import with ReplaceBatch=1 only after confirming the earlier batch should be replaced.",
                            DataOutPackets = oRetData
                        };
                    }
                }

                int nImportRowId = insertImport(oConn, oTransaction, nCompanyRowId, sSourceType,
                    sEffTaxYear ?? "", sEffQuarter ?? "", sFileName ?? "", sFileHash, nLoginUserRowId, aEntries.Count, aErrors.Count);

                foreach (var oEntry in aEntries)
                {
                    insertEntry(oConn, oTransaction, nImportRowId, nCompanyRowId, oEntry, nLoginUserRowId);
                }

                updateImportStatus(oConn, oTransaction, nImportRowId, aEntries.Count, aErrors);

                oTransaction.Commit();

                oRetData["ImportRowId"] = nImportRowId.ToString(CultureInfo.InvariantCulture);
                oRetData["TotalRows"] = aEntries.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["SuccessRows"] = aEntries.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorRows"] = aErrors.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["ErrorReport"] = JsonConvert.SerializeObject(aErrors);
                oRetData["TaxYear"] = sEffTaxYear ?? "";
                oRetData["Quarter"] = sEffQuarter ?? "";
                oRetData["StatusMsg"] = $"Imported {aEntries.Count} TDS statement line(s) from {sFileName ?? ""}.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "TDS reconciliation - import statement", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Matching
        // ------------------------------------------------------------------
        public static ApiOutputWrap runTdsReconMatch(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sTaxYear = get(oDataInPackets, "TaxYear");
                string sQuarter = get(oDataInPackets, "Quarter");
                string sMatchScope = get(oDataInPackets, "MatchScope");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsStatement;

                using var oConn = new SqlConnection(ReconConnectionString);
                using var oCmd = new SqlCommand("lgt_sp_recon_tds_match_run", oConn)
                {
                    CommandType = CommandType.StoredProcedure,
                    CommandTimeout = 300
                };
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oCmd.Parameters.AddWithValue("@sTaxYear", (object?)sTaxYear ?? DBNull.Value);
                oCmd.Parameters.AddWithValue("@sQuarter", (object?)sQuarter ?? DBNull.Value);
                oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope);
                oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);

                oConn.Open();
                using (var oReader = oCmd.ExecuteReader())
                {
                    var aRows = readRows(oReader);
                    oRetData["Summary"] = JsonConvert.SerializeObject(aRows.FirstOrDefault() ?? new Dictionary<string, object?>());
                }
                oRetData["MatchScope"] = sMatchScope;

                string sAgentNote = "";
                if (columnExists(oConn, "TBL_RECON_TDS_MATCH", "exception_type"))
                {
                    try
                    {
                        var oAgentSummary = TdsReconExceptionAgent.AnalyzePeriod(oConn, nCompanyRowId, sTaxYear, sQuarter, null, nLoginUserRowId);
                        oRetData["AgentSummary"] = JsonConvert.SerializeObject(oAgentSummary);
                        sAgentNote = $" AI exception review flagged {oAgentSummary.ExceptionsFound} item(s).";
                    }
                    catch (Exception oAgentException)
                    {
                        sAgentNote = " AI exception review could not complete: " + oAgentException.Message;
                    }
                }
                oRetData["StatusMsg"] = (sMatchScope == MatchScopeReceiptVsLedger
                    ? "Receipt vs ledger control completed."
                    : "Book vs statement match completed.") + sAgentNote;
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "TDS reconciliation - run match", oRetData);
            }
        }

        public static ApiOutputWrap runTdsReconExceptionAgent(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sTaxYear = get(oDataInPackets, "TaxYear");
                string sQuarter = get(oDataInPackets, "Quarter");
                string sMatchScope = get(oDataInPackets, "MatchScope");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!columnExists(oConn, "TBL_RECON_TDS_MATCH", "exception_type"))
                    throw new InvalidOperationException("The AI exception columns are not installed. Run TBL_RECON_AI_EXCEPTIONS.sql first.");
                var oSummary = TdsReconExceptionAgent.AnalyzePeriod(oConn, nCompanyRowId, sTaxYear, sQuarter,
                    string.IsNullOrWhiteSpace(sMatchScope) ? null : sMatchScope, nLoginUserRowId);
                oRetData["Summary"] = JsonConvert.SerializeObject(oSummary);
                oRetData["ExceptionsFound"] = oSummary.ExceptionsFound.ToString(CultureInfo.InvariantCulture);
                oRetData["StatusMsg"] = $"AI exception review completed: {oSummary.ExceptionsFound} exception(s) across {oSummary.TotalRowsAnalyzed} row(s).";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "TDS reconciliation - AI exception review", oRetData);
            }
        }

        public static ApiOutputWrap getTdsReconExceptionQueue(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sTaxYear = get(oDataInPackets, "TaxYear");
                string sQuarter = get(oDataInPackets, "Quarter");
                string sMatchScope = get(oDataInPackets, "MatchScope");
                string sExceptionType = get(oDataInPackets, "ExceptionType");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sMatchStatus = get(oDataInPackets, "MatchStatus");
                int nPageNo = Math.Max(1, parseInt(get(oDataInPackets, "PageNo"), 1));
                int nPageSize = Math.Min(500, Math.Max(10, parseInt(get(oDataInPackets, "PageSize"), 100)));

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!columnExists(oConn, "TBL_RECON_TDS_MATCH", "exception_type"))
                    throw new InvalidOperationException("The AI exception columns are not installed. Run TBL_RECON_AI_EXCEPTIONS.sql first.");

                string sWhere = @"
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                      AND (@sQuarter = '' OR m.quarter = @sQuarter)
                      AND m.exception_type IS NOT NULL
                      AND (@sMatchScope = '' OR m.match_scope = @sMatchScope)
                      AND (@sExceptionType = '' OR m.exception_type = @sExceptionType)
                      AND (@sActionStatus = '' OR m.action_status = @sActionStatus)
                      AND (@sMatchStatus = '' OR m.match_status = @sMatchStatus)";

                using (var oCount = new SqlCommand("SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m " + sWhere, oConn))
                {
                    addExceptionQueueParameters(oCount, nCompanyRowId, sTaxYear, sQuarter, sMatchScope, sExceptionType, sActionStatus, sMatchStatus);
                    oRetData["TotalCount"] = Convert.ToInt64(oCount.ExecuteScalar()).ToString(CultureInfo.InvariantCulture);
                }

                using (var oByType = new SqlCommand(@"
                    SELECT m.exception_type AS ExceptionType, m.exception_action AS RecommendedAction, COUNT(*) AS ExceptionCount
                    FROM TBL_RECON_TDS_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                      AND (@sQuarter = '' OR m.quarter = @sQuarter)
                      AND m.exception_type IS NOT NULL
                    GROUP BY m.exception_type, m.exception_action
                    ORDER BY COUNT(*) DESC;", oConn))
                {
                    oByType.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oByType.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
                    oByType.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
                    using var oTypeReader = oByType.ExecuteReader();
                    oRetData["ByType"] = JsonConvert.SerializeObject(readRows(oTypeReader));
                }

                string sSql = @"
                    SELECT
                        m.row_id                    AS MatchRowId,
                        m.match_scope               AS MatchScope,
                        m.tax_year                  AS TaxYear,
                        m.quarter                   AS Quarter,
                        m.section_code              AS SectionCode,
                        m.counterparty_name         AS CounterpartyName,
                        m.counterparty_tan          AS DeductorTan,
                        m.counterparty_pan          AS DeductorPan,
                        m.book_doc_count            AS BookDocs,
                        m.entry_doc_count           AS StatementDocs,
                        m.book_gross                AS BookGross,
                        m.book_tds                  AS BookTds,
                        m.statement_gross           AS StatementGross,
                        m.statement_tds             AS StatementTds,
                        m.difference_gross          AS DifferenceGross,
                        m.difference_tds            AS DifferenceTds,
                        m.match_status              AS MatchStatus,
                        m.match_type                AS MatchType,
                        m.reason_code               AS ReasonCode,
                        m.action_status             AS ActionStatus,
                        m.remarks                   AS Remarks,
                        m.exception_type            AS ExceptionType,
                        m.exception_action          AS RecommendedAction,
                        m.exception_detail          AS ExceptionDetail,
                        m.exception_confidence      AS ExceptionConfidence,
                        m.exception_candidate_row_id AS SuggestedCandidateRowId,
                        m.exception_candidate_side  AS SuggestedCandidateSide,
                        CONVERT(VARCHAR(19), m.exception_analyzed_on, 120) AS AnalyzedOn
                    FROM TBL_RECON_TDS_MATCH m
                    " + sWhere + @"
                    ORDER BY CASE WHEN m.action_status = 'OPEN' THEN 0 ELSE 1 END,
                             ISNULL(m.exception_confidence, 0) DESC,
                             m.row_id DESC
                    OFFSET @nOffset ROWS FETCH NEXT @nPageSize ROWS ONLY;";

                using var oCmd = new SqlCommand(sSql, oConn);
                addExceptionQueueParameters(oCmd, nCompanyRowId, sTaxYear, sQuarter, sMatchScope, sExceptionType, sActionStatus, sMatchStatus);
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
                return ApiResult.Failed(oException, "TDS reconciliation - exception queue", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Workbench / dashboard
        // ------------------------------------------------------------------
        public static ApiOutputWrap getTdsReconWorkbench(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sTaxYear = get(oDataInPackets, "TaxYear");
                string sQuarter = get(oDataInPackets, "Quarter");
                string sMatchScope = get(oDataInPackets, "MatchScope");
                if (string.IsNullOrWhiteSpace(sMatchScope)) sMatchScope = MatchScopeBookVsStatement;
                string sMatchStatus = get(oDataInPackets, "MatchStatus");
                string sActionStatus = get(oDataInPackets, "ActionStatus");
                string sExceptionType = get(oDataInPackets, "ExceptionType");
                int nPageNo = Math.Max(1, parseInt(get(oDataInPackets, "PageNo"), 1));
                int nPageSize = Math.Min(500, Math.Max(10, parseInt(get(oDataInPackets, "PageSize"), 100)));

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                bool bException = columnExists(oConn, "TBL_RECON_TDS_MATCH", "exception_type");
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
                      AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                      AND (@sQuarter = '' OR m.quarter = @sQuarter)
                      AND (@sMatchStatus = '' OR m.match_status = @sMatchStatus)
                      AND (@sActionStatus = '' OR m.action_status = @sActionStatus)
                      {sExceptionFilter}";

                using (var oCount = new SqlCommand("SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m " + sWhere, oConn))
                {
                    addFilterParameters(oCount, nCompanyRowId, sTaxYear, sQuarter, sMatchScope, sMatchStatus, sActionStatus, sExceptionType);
                    oRetData["TotalCount"] = Convert.ToInt64(oCount.ExecuteScalar()).ToString(CultureInfo.InvariantCulture);
                }

                string sSql = $@"
                    SELECT
                        m.row_id            AS MatchRowId,
                        m.match_scope       AS MatchScope,
                        m.tax_year          AS TaxYear,
                        m.quarter           AS Quarter,
                        m.section_code      AS SectionCode,
                        m.counterparty_name AS CounterpartyName,
                        m.counterparty_tan  AS DeductorTan,
                        m.counterparty_pan  AS DeductorPan,
                        m.book_doc_count    AS BookDocs,
                        m.entry_doc_count   AS StatementDocs,
                        m.book_gross        AS BookGross,
                        m.book_tds          AS BookTds,
                        m.statement_gross   AS StatementGross,
                        m.statement_tds     AS StatementTds,
                        m.difference_gross  AS DifferenceGross,
                        m.difference_tds    AS DifferenceTds,
                        m.match_status      AS MatchStatus,
                        m.match_type        AS MatchType,
                        m.reason_code       AS ReasonCode,
                        m.action_status     AS ActionStatus,
                        m.remarks           AS Remarks
                        {sExceptionColumns}
                    FROM TBL_RECON_TDS_MATCH m " + sWhere + @"
                    ORDER BY CASE m.match_status WHEN 'MATCHED' THEN 3 ELSE 0 END, m.row_id DESC
                    OFFSET @nOffset ROWS FETCH NEXT @nPageSize ROWS ONLY;";
                using var oCmd = new SqlCommand(sSql, oConn);
                addFilterParameters(oCmd, nCompanyRowId, sTaxYear, sQuarter, sMatchScope, sMatchStatus, sActionStatus, sExceptionType);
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
                return ApiResult.Failed(oException, "TDS reconciliation - workbench", oRetData);
            }
        }

        public static ApiOutputWrap getTdsReconDashboard(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sTaxYear = get(oDataInPackets, "TaxYear");
                string sQuarter = get(oDataInPackets, "Quarter");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();

                using (var oSummary = new SqlCommand(@"
                    SELECT
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_BOOK b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'RECEIPT'
                            AND (@sTaxYear = '' OR b.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR b.quarter = @sQuarter)) AS ReceiptRows,
                        (SELECT ISNULL(SUM(b.tds_amount), 0) FROM TBL_RECON_TDS_BOOK b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'RECEIPT'
                            AND (@sTaxYear = '' OR b.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR b.quarter = @sQuarter)) AS ReceiptTds,
                        (SELECT ISNULL(SUM(b.tds_amount), 0) FROM TBL_RECON_TDS_BOOK b
                          WHERE b.company2bus_acc = @nCompanyRowId AND b.book_source = 'LEDGER'
                            AND (@sTaxYear = '' OR b.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR b.quarter = @sQuarter)) AS LedgerTds,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_ENTRY e
                          WHERE e.company2bus_acc = @nCompanyRowId
                            AND (@sTaxYear = '' OR e.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR e.quarter = @sQuarter)) AS StatementRows,
                        (SELECT ISNULL(SUM(e.tds_amount), 0) FROM TBL_RECON_TDS_ENTRY e
                          WHERE e.company2bus_acc = @nCompanyRowId
                            AND (@sTaxYear = '' OR e.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR e.quarter = @sQuarter)) AS StatementTds,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_STATEMENT'
                            AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR m.quarter = @sQuarter)) AS MatchRows,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_STATEMENT'
                            AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR m.quarter = @sQuarter)
                            AND m.match_status = 'MATCHED') AS MatchedRows,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_STATEMENT'
                            AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR m.quarter = @sQuarter)
                            AND m.match_status = 'MISSING_IN_STATEMENT') AS MissingInStatement,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'BOOK_VS_STATEMENT'
                            AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR m.quarter = @sQuarter)
                            AND m.match_status IN ('TDS_SHORT_CREDITED', 'TDS_EXCESS_CREDITED')) AS ShortOrExcess,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_MATCH m
                          WHERE m.company2bus_acc = @nCompanyRowId AND m.match_scope = 'RECEIPT_VS_LEDGER'
                            AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                            AND (@sQuarter = '' OR m.quarter = @sQuarter)
                            AND m.match_status = 'RECEIPT_LEDGER_GAP') AS ReceiptLedgerGapRows;", oConn))
                {
                    oSummary.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oSummary.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
                    oSummary.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
                    using var oReader = oSummary.ExecuteReader();
                    oRetData["Summary"] = JsonConvert.SerializeObject(readRows(oReader).FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                using (var oStatus = new SqlCommand(@"
                    SELECT ISNULL(m.match_status, 'UNKNOWN') AS MatchStatus, COUNT(*) AS MatchCount
                    FROM TBL_RECON_TDS_MATCH m
                    WHERE m.company2bus_acc = @nCompanyRowId
                      AND m.match_scope = 'BOOK_VS_STATEMENT'
                      AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                      AND (@sQuarter = '' OR m.quarter = @sQuarter)
                    GROUP BY m.match_status
                    ORDER BY MatchCount DESC;", oConn))
                {
                    oStatus.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oStatus.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
                    oStatus.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
                    using var oReader = oStatus.ExecuteReader();
                    oRetData["ByStatus"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                if (columnExists(oConn, "TBL_RECON_TDS_MATCH", "exception_type"))
                {
                    using var oExceptions = new SqlCommand(@"
                        SELECT m.exception_type AS ExceptionType, m.exception_action AS RecommendedAction, COUNT(*) AS ExceptionCount
                        FROM TBL_RECON_TDS_MATCH m
                        WHERE m.company2bus_acc = @nCompanyRowId
                          AND (@sTaxYear = '' OR m.tax_year = @sTaxYear)
                          AND (@sQuarter = '' OR m.quarter = @sQuarter)
                          AND m.exception_type IS NOT NULL
                        GROUP BY m.exception_type, m.exception_action
                        ORDER BY COUNT(*) DESC;", oConn);
                    oExceptions.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oExceptions.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
                    oExceptions.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
                    using var oReader = oExceptions.ExecuteReader();
                    oRetData["Exceptions"] = JsonConvert.SerializeObject(readRows(oReader));
                }

                string sTdsAgentTime = columnExists(oConn, "TBL_RECON_TDS_MATCH", "exception_analyzed_on")
                    ? "(SELECT CONVERT(VARCHAR(19), MAX(exception_analyzed_on), 120) FROM TBL_RECON_TDS_MATCH WHERE company2bus_acc = @nCompanyRowId AND (@sTaxYear = '' OR tax_year = @sTaxYear) AND (@sQuarter = '' OR quarter = @sQuarter))"
                    : "CAST(NULL AS VARCHAR(19))";
                string sTdsImportDeleted = columnExists(oConn, "TBL_RECON_IMPORT", "is_deleted") ? " AND ISNULL(is_deleted, 0) = 0" : "";
                using (var oFresh = new SqlCommand($@"
                    SELECT
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_TDS_BOOK WHERE company2bus_acc = @nCompanyRowId AND (@sTaxYear = '' OR tax_year = @sTaxYear) AND (@sQuarter = '' OR quarter = @sQuarter)) AS LastBookExtract,
                        (SELECT CONVERT(VARCHAR(19), MAX(imported_on), 120) FROM TBL_RECON_IMPORT WHERE company2bus_acc = @nCompanyRowId AND recon_type = 'TDS' AND (@sQuarter = '' OR return_period = @sQuarter){sTdsImportDeleted}) AS LastStatementImport,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_TDS_MATCH WHERE company2bus_acc = @nCompanyRowId AND match_scope = 'BOOK_VS_STATEMENT' AND (@sTaxYear = '' OR tax_year = @sTaxYear) AND (@sQuarter = '' OR quarter = @sQuarter)) AS LastBookVsStatement,
                        (SELECT CONVERT(VARCHAR(19), MAX(create_date), 120) FROM TBL_RECON_TDS_MATCH WHERE company2bus_acc = @nCompanyRowId AND match_scope = 'RECEIPT_VS_LEDGER' AND (@sTaxYear = '' OR tax_year = @sTaxYear) AND (@sQuarter = '' OR quarter = @sQuarter)) AS LastReceiptVsLedger,
                        {sTdsAgentTime} AS LastAgentRun,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_BOOK WHERE company2bus_acc = @nCompanyRowId AND (@sTaxYear = '' OR tax_year = @sTaxYear) AND (@sQuarter = '' OR quarter = @sQuarter) AND NULLIF(LTRIM(RTRIM(ISNULL(counterparty_pan, ''))), '') IS NULL) AS MissingPanBooks,
                        (SELECT COUNT(*) FROM TBL_RECON_TDS_ENTRY WHERE company2bus_acc = @nCompanyRowId AND (@sTaxYear = '' OR tax_year = @sTaxYear) AND (@sQuarter = '' OR quarter = @sQuarter) AND NULLIF(LTRIM(RTRIM(ISNULL(deductor_pan, ''))), '') IS NULL) AS MissingPanStatement;", oConn))
                {
                    oFresh.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oFresh.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
                    oFresh.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
                    using var oReader = oFresh.ExecuteReader();
                    oRetData["Freshness"] = JsonConvert.SerializeObject(readRows(oReader).FirstOrDefault() ?? new Dictionary<string, object?>());
                }

                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "TDS reconciliation - dashboard", oRetData);
            }
        }

        // ------------------------------------------------------------------
        // Manual decisions
        // ------------------------------------------------------------------
        public static ApiOutputWrap saveTdsReconDecision(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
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
                        FROM TBL_RECON_TDS_MATCH
                        WHERE row_id = @nMatchRowId AND company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
                    {
                        oRead.Parameters.AddWithValue("@nMatchRowId", nMatchRowId);
                        oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                        sOldValue = oRead.ExecuteScalar()?.ToString() ?? "";
                    }

                    using (var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_TDS_MATCH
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
                            (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'TDS_MATCH', @nMatchRowId, @sActionStatus,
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
                return ApiResult.Failed(oException, "TDS reconciliation - save decision", oRetData);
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
                nCompanyRowId = parseInt(get(oDataInPackets, "CompanyRowId"), 0);
            if (nCompanyRowId <= 0)
                throw new InvalidOperationException("Company could not be resolved from the session. Sign in again, or supply CompanyRowId for a smoke test.");
            return nCompanyRowId;
        }

        private static int resolveUserRowId(CoreSessionData? oCoreSessionData)
        {
            var oSession = tryGetSession(oCoreSessionData);
            return parseInt(oSession?.LoginUser?.Code, -1);
        }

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

        private static (string Name, string Tan) getCompanyInfo(SqlConnection oConn, int nCompanyRowId)
        {
            string sTanExpr = columnExists(oConn, "TBL_BUS_ACC", "tan") ? "ISNULL(tan, '')" : "''";
            using var oCmd = new SqlCommand($@"
                SELECT TOP (1) ISNULL(name, ''), {sTanExpr}
                FROM TBL_BUS_ACC WHERE row_id = @nCompanyRowId;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            using var oReader = oCmd.ExecuteReader();
            if (!oReader.Read()) return ("", "");
            return (oReader.IsDBNull(0) ? "" : oReader.GetString(0), oReader.IsDBNull(1) ? "" : oReader.GetString(1));
        }

        private static string getLatestPeriod(int nCompanyRowId, string sKind)
        {
            using var oConn = new SqlConnection(ReconConnectionString);
            string sSql = sKind == "TAX_YEAR"
                ? @"SELECT COALESCE((SELECT MAX(tax_year) FROM TBL_RECON_TDS_BOOK WHERE company2bus_acc = @nCompanyRowId),
                                   (SELECT MAX(tax_year) FROM TBL_RECON_TDS_ENTRY WHERE company2bus_acc = @nCompanyRowId), '')"
                : @"SELECT COALESCE((SELECT MAX(quarter) FROM TBL_RECON_TDS_BOOK WHERE company2bus_acc = @nCompanyRowId),
                                    (SELECT MAX(quarter) FROM TBL_RECON_TDS_ENTRY WHERE company2bus_acc = @nCompanyRowId), '')";
            using var oCmd = new SqlCommand(sSql, oConn);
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

        private static List<Dictionary<string, object?>> getSettings(int nCompanyRowId)
        {
            using var oConn = new SqlConnection(ReconConnectionString);
            using var oCmd = new SqlCommand(@"
                SELECT row_id, recon_type, date_tolerance_days, amount_tolerance_abs,
                       amount_tolerance_percent, rounding_writeoff_limit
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
                    row_id AS ImportRowId, source_type AS SourceType, return_period AS Quarter,
                    file_name AS FileName, status AS Status, total_rows AS TotalRows,
                    success_rows AS SuccessRows, error_rows AS ErrorRows,
                    CONVERT(VARCHAR(19), imported_on, 120) AS ImportedOn
                FROM TBL_RECON_IMPORT
                WHERE company2bus_acc = @nCompanyRowId AND recon_type = 'TDS'
                ORDER BY row_id DESC;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oConn.Open();
            using var oReader = oCmd.ExecuteReader();
            return readRows(oReader);
        }

        private static int insertImport(SqlConnection oConn, SqlTransaction oTransaction, int nCompanyRowId,
            string sSourceType, string sTaxYear, string sQuarter, string sFileName, string sFileHash,
            int nLoginUserRowId, int nTotalRows, int nErrorRows)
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
                    NEXT VALUE FOR seq_RECON_IMPORT, @nCompanyRowId, 'TDS', @sSourceType, @sFy, @sQuarter,
                    NULL, NULL, NULL, @sFileName, @sFileHash, @sParserVersion,
                    'IMPORTING', @nTotalRows, 0, @nErrorRows, @nLoginUserRowId, SYSUTCDATETIME(), @nLoginUserRowId
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sSourceType", sSourceType);
            oCmd.Parameters.AddWithValue("@sFy", (object?)sTaxYear ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sQuarter", (object?)sQuarter ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sFileName", (object?)sFileName ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sFileHash", sFileHash);
            oCmd.Parameters.AddWithValue("@sParserVersion", TdsStatementParser.ParserVersion);
            oCmd.Parameters.AddWithValue("@nTotalRows", nTotalRows);
            oCmd.Parameters.AddWithValue("@nErrorRows", nErrorRows);
            oCmd.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
            return Convert.ToInt32(oCmd.ExecuteScalar());
        }

        private static void insertEntry(SqlConnection oConn, SqlTransaction oTransaction, int nImportRowId,
            int nCompanyRowId, ReconTdsEntry oEntry, int nLoginUserRowId)
        {
            string sMatchKey = string.Join("|", new[]
            {
                oEntry.DeductorTan ?? "",
                oEntry.DeductorPan ?? "",
                oEntry.DeductorName ?? "",
                oEntry.Quarter ?? ""
            });

            using var oCmd = new SqlCommand(@"
                INSERT INTO TBL_RECON_TDS_ENTRY
                (
                    row_id, import2recon_import, company2bus_acc, source_type, tax_year, quarter, return_period,
                    deductor_tan, deductor_pan, deductor_name, section_code, transaction_date,
                    gross_amount, tds_amount, certificate_no, status, match_key, raw_json, create_date, create_user
                )
                VALUES
                (
                    NEXT VALUE FOR seq_RECON_TDS_ENTRY, @nImportRowId, @nCompanyRowId, @sSourceType, @sTaxYear, @sQuarter, @sReturnPeriod,
                    @sTan, @sPan, @sName, @sSection, @dTransactionDate,
                    @nGross, @nTds, @sCertificate, 'UNMATCHED', @sMatchKey, @sRawJson, SYSUTCDATETIME(), @nLoginUserRowId
                );", oConn, oTransaction);
            oCmd.Parameters.AddWithValue("@nImportRowId", nImportRowId);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sSourceType", oEntry.SourceType ?? "TEMPLATE");
            oCmd.Parameters.AddWithValue("@sTaxYear", (object?)oEntry.TaxYear ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sQuarter", (object?)oEntry.Quarter ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", (object?)oEntry.ReturnPeriod ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sTan", (object?)oEntry.DeductorTan ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sPan", (object?)oEntry.DeductorPan ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sName", (object?)oEntry.DeductorName ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sSection", (object?)oEntry.SectionCode ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@dTransactionDate", (object?)oEntry.TransactionDate ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@nGross", oEntry.GrossAmount);
            oCmd.Parameters.AddWithValue("@nTds", oEntry.TdsAmount);
            oCmd.Parameters.AddWithValue("@sCertificate", (object?)oEntry.CertificateNo ?? DBNull.Value);
            oCmd.Parameters.AddWithValue("@sMatchKey", sMatchKey);
            oCmd.Parameters.AddWithValue("@sRawJson", (object?)oEntry.RawJson ?? DBNull.Value);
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

        private static void addFilterParameters(SqlCommand oCmd, int nCompanyRowId, string sTaxYear, string sQuarter,
            string sMatchScope, string sMatchStatus, string sActionStatus, string sExceptionType = "")
        {
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
            oCmd.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
            oCmd.Parameters.AddWithValue("@sMatchScope", string.IsNullOrWhiteSpace(sMatchScope) ? MatchScopeBookVsStatement : sMatchScope);
            oCmd.Parameters.AddWithValue("@sMatchStatus", sMatchStatus ?? "");
            oCmd.Parameters.AddWithValue("@sActionStatus", sActionStatus ?? "");
            oCmd.Parameters.AddWithValue("@sExceptionType", sExceptionType ?? "");
        }

        private static void addExceptionQueueParameters(SqlCommand oCmd, int nCompanyRowId, string sTaxYear,
            string sQuarter, string sMatchScope, string sExceptionType, string sActionStatus, string sMatchStatus)
        {
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
            oCmd.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
            oCmd.Parameters.AddWithValue("@sMatchScope", sMatchScope ?? "");
            oCmd.Parameters.AddWithValue("@sExceptionType", sExceptionType ?? "");
            oCmd.Parameters.AddWithValue("@sActionStatus", sActionStatus ?? "");
            oCmd.Parameters.AddWithValue("@sMatchStatus", sMatchStatus ?? "");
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

        private static string normaliseSourceType(string sSourceType)
        {
            string sValue = (sSourceType ?? "").Trim().ToUpperInvariant().Replace("-", "").Replace(" ", "");
            return sValue switch
            {
                "26AS" => "26AS",
                "AIS" => "AIS",
                "16A" => "16A",
                "FORM16A" => "16A",
                _ => "TEMPLATE"
            };
        }

        private static string computeSha256(string sContent)
        {
            using var oSha = SHA256.Create();
            byte[] aBytes = Encoding.UTF8.GetBytes(sContent ?? "");
            return Convert.ToHexString(oSha.ComputeHash(aBytes)).ToLowerInvariant();
        }
    }
}
