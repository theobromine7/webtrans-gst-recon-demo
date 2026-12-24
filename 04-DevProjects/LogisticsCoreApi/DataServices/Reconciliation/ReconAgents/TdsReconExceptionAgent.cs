using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;
using LogisticsCoreApi.DataServices.Reconciliation;
using Microsoft.Data.SqlClient;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    internal sealed class AgentTdsMatch
    {
        public int RowId { get; set; }
        public string Scope { get; set; } = "";
        public string TaxYear { get; set; } = "";
        public string Quarter { get; set; } = "";
        public string Section { get; set; } = "";
        public int? BookRowId { get; set; }
        public int? EntryRowId { get; set; }
        public string PartyName { get; set; } = "";
        public string Tan { get; set; } = "";
        public string Pan { get; set; } = "";
        public decimal? BookGross { get; set; }
        public decimal? BookTds { get; set; }
        public decimal? StatementGross { get; set; }
        public decimal? StatementTds { get; set; }
        public decimal? DiffGross { get; set; }
        public decimal? DiffTds { get; set; }
        public string Status { get; set; } = "";
        public string MatchType { get; set; } = "";
        public string Reason { get; set; } = "";
        public int BookCount { get; set; }
        public int EntryCount { get; set; }
    }

    internal sealed class AgentTdsBook
    {
        public int RowId { get; set; }
        public string Source { get; set; } = "";
        public string DocNo { get; set; } = "";
        public DateTime? DocDate { get; set; }
        public string PartyName { get; set; } = "";
        public string Tan { get; set; } = "";
        public string Pan { get; set; } = "";
        public string Section { get; set; } = "";
        public decimal Gross { get; set; }
        public decimal Tds { get; set; }
        public string TaxYear { get; set; } = "";
        public string Quarter { get; set; } = "";
    }

    internal sealed class AgentTdsEntry
    {
        public int RowId { get; set; }
        public DateTime? TransactionDate { get; set; }
        public string Tan { get; set; } = "";
        public string Pan { get; set; } = "";
        public string PartyName { get; set; } = "";
        public string Section { get; set; } = "";
        public decimal Gross { get; set; }
        public decimal Tds { get; set; }
        public string TaxYear { get; set; } = "";
        public string Quarter { get; set; } = "";
    }

    internal sealed class TdsCandidateResult
    {
        public int RowId { get; set; }
        public string Side { get; set; } = "";
        public string PartyName { get; set; } = "";
        public string Tan { get; set; } = "";
        public string Pan { get; set; } = "";
        public string Section { get; set; } = "";
        public string Quarter { get; set; } = "";
        public decimal Gross { get; set; }
        public decimal Tds { get; set; }
        public int Score { get; set; }
    }

    /// <summary>
    /// Deterministic, offline exception agent for TDS receivable reconciliation.
    /// Covers the existing scopes (Book vs Statement and Receipt vs Ledger).
    /// It suggests a likely cause and action only; a user decides.
    /// </summary>
    internal static class TdsReconExceptionAgent
    {
        private const string TypeCreditMissing = "TDS_CREDIT_MISSING";
        private const string TypeCreditShort = "TDS_CREDIT_SHORT";
        private const string TypeCreditExcess = "TDS_CREDIT_EXCESS";
        private const string TypeCreditDuplicate = "TDS_CREDIT_DUPLICATE";
        private const string TypePeriodMismatch = "TDS_PERIOD_MISMATCH";
        private const string TypePanTanMismatch = "TDS_PAN_TAN_MISMATCH";
        private const string TypeSectionMismatch = "TDS_SECTION_MISMATCH";
        private const string TypeGrossMismatch = "TDS_GROSS_MISMATCH";
        private const string TypeCreditNotInBooks = "TDS_CREDIT_NOT_IN_BOOKS";
        private const string TypeReceiptLedgerGap = "TDS_RECEIPT_LEDGER_GAP";

        private static readonly Regex TanPattern = new Regex(@"^[A-Z]{4}[0-9]{5}[A-Z]$", RegexOptions.CultureInvariant);
        private static readonly Regex PanPattern = new Regex(@"^[A-Z]{5}[0-9]{4}[A-Z]$", RegexOptions.CultureInvariant);

        public static ReconExceptionAgentSummary AnalyzePeriod(SqlConnection oConn, int nCompanyRowId,
            string sTaxYear, string sQuarter, string? sScope, int nLoginUserRowId)
        {
            var oSummary = new ReconExceptionAgentSummary();
            if (string.IsNullOrWhiteSpace(sTaxYear) && string.IsNullOrWhiteSpace(sQuarter)) return oSummary;

            var aMatches = loadMatches(oConn, nCompanyRowId, sTaxYear, sQuarter, sScope);
            if (aMatches.Count == 0) return oSummary;

            var aBookRows = loadBookRows(oConn, nCompanyRowId, sTaxYear);
            var aEntries = loadEntries(oConn, nCompanyRowId, sTaxYear);
            var oBookMap = aBookRows.GroupBy(x => x.RowId).ToDictionary(g => g.Key, g => g.First());
            var oEntryMap = aEntries.GroupBy(x => x.RowId).ToDictionary(g => g.Key, g => g.First());
            var oBookDup = buildBookDupCounts(aBookRows);
            var oEntryDup = buildEntryDupCounts(aEntries);
            var oLinkedBookIds = aMatches.Where(m => m.BookRowId.HasValue && m.EntryRowId.HasValue)
                .Select(m => m.BookRowId!.Value).ToHashSet();
            var oLinkedEntryIds = aMatches.Where(m => m.BookRowId.HasValue && m.EntryRowId.HasValue)
                .Select(m => m.EntryRowId!.Value).ToHashSet();

            var oDecisions = new DataTable();
            oDecisions.Columns.Add("RowId", typeof(int));
            oDecisions.Columns.Add("Type", typeof(string));
            oDecisions.Columns.Add("Action", typeof(string));
            oDecisions.Columns.Add("Detail", typeof(string));
            oDecisions.Columns.Add("Confidence", typeof(decimal));
            oDecisions.Columns.Add("CandidateId", typeof(int));
            oDecisions.Columns.Add("CandidateSide", typeof(string));

            foreach (var oMatch in aMatches)
            {
                oSummary.TotalRowsAnalyzed++;
                oBookMap.TryGetValue(oMatch.BookRowId ?? 0, out var oBook);
                oEntryMap.TryGetValue(oMatch.EntryRowId ?? 0, out var oEntry);

                ExceptionDecision? oDecision = classify(oMatch, oBook, oEntry, oBookDup, oEntryDup,
                    oLinkedBookIds, oLinkedEntryIds, aBookRows, aEntries);

                var oRow = oDecisions.NewRow();
                oRow["RowId"] = oMatch.RowId;
                if (oDecision != null && !string.IsNullOrWhiteSpace(oDecision.Type))
                {
                    oSummary.ExceptionsFound++;
                    if (oSummary.ByType.ContainsKey(oDecision.Type)) oSummary.ByType[oDecision.Type]++;
                    else oSummary.ByType[oDecision.Type] = 1;
                    oRow["Type"] = truncate(oDecision.Type, 40);
                    oRow["Action"] = truncate(oDecision.Action, 120);
                    oRow["Detail"] = truncate(oDecision.Detail, 1000);
                    oRow["Confidence"] = Math.Max(0m, Math.Min(100m, oDecision.Confidence));
                    oRow["CandidateId"] = oDecision.CandidateRowId.HasValue ? (object)oDecision.CandidateRowId.Value : DBNull.Value;
                    oRow["CandidateSide"] = string.IsNullOrWhiteSpace(oDecision.CandidateSide) ? (object)DBNull.Value : truncate(oDecision.CandidateSide, 10);
                }
                else
                {
                    oRow["Type"] = DBNull.Value;
                    oRow["Action"] = DBNull.Value;
                    oRow["Detail"] = DBNull.Value;
                    oRow["Confidence"] = DBNull.Value;
                    oRow["CandidateId"] = DBNull.Value;
                    oRow["CandidateSide"] = DBNull.Value;
                }
                oDecisions.Rows.Add(oRow);
            }

            using var oTransaction = oConn.BeginTransaction();
            using (var oCreate = new SqlCommand(@"
                CREATE TABLE #AgentTdsDecisions
                (
                    RowId INT NOT NULL PRIMARY KEY,
                    Type VARCHAR(40) NULL,
                    Action VARCHAR(120) NULL,
                    Detail NVARCHAR(1000) NULL,
                    Confidence DECIMAL(5,2) NULL,
                    CandidateId INT NULL,
                    CandidateSide VARCHAR(10) NULL
                );", oConn, oTransaction))
            {
                oCreate.ExecuteNonQuery();
            }
            using (var oBulk = new SqlBulkCopy(oConn, SqlBulkCopyOptions.Default, oTransaction))
            {
                oBulk.DestinationTableName = "#AgentTdsDecisions";
                oBulk.BatchSize = 500;
                oBulk.ColumnMappings.Add("RowId", "RowId");
                oBulk.ColumnMappings.Add("Type", "Type");
                oBulk.ColumnMappings.Add("Action", "Action");
                oBulk.ColumnMappings.Add("Detail", "Detail");
                oBulk.ColumnMappings.Add("Confidence", "Confidence");
                oBulk.ColumnMappings.Add("CandidateId", "CandidateId");
                oBulk.ColumnMappings.Add("CandidateSide", "CandidateSide");
                oBulk.WriteToServer(oDecisions);
            }
            using (var oUpdate = new SqlCommand(@"
                UPDATE m
                SET m.exception_type = d.Type,
                    m.exception_action = d.Action,
                    m.exception_detail = d.Detail,
                    m.exception_confidence = d.Confidence,
                    m.exception_candidate_row_id = d.CandidateId,
                    m.exception_candidate_side = d.CandidateSide,
                    m.exception_analyzed_on = SYSUTCDATETIME()
                FROM TBL_RECON_TDS_MATCH m
                INNER JOIN #AgentTdsDecisions d ON d.RowId = m.row_id
                WHERE m.company2bus_acc = @nCompanyRowId;", oConn, oTransaction))
            {
                oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oUpdate.ExecuteNonQuery();
            }

            using (var oAudit = new SqlCommand(@"
                INSERT INTO TBL_RECON_AUDIT
                    (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                VALUES
                    (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'TDS_EXCEPTION_AGENT', 0, 'RUN',
                     NULL, @sSummary, @sPeriod, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
            {
                oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oAudit.Parameters.AddWithValue("@sSummary", Newtonsoft.Json.JsonConvert.SerializeObject(oSummary));
                oAudit.Parameters.AddWithValue("@sPeriod", (sTaxYear ?? "") + " " + (sQuarter ?? ""));
                oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                oAudit.ExecuteNonQuery();
            }

            oTransaction.Commit();
            return oSummary;
        }

        private static ExceptionDecision? classify(AgentTdsMatch oMatch, AgentTdsBook? oBook, AgentTdsEntry? oEntry,
            Dictionary<string, int> oBookDup, Dictionary<string, int> oEntryDup,
            HashSet<int> oLinkedBookIds, HashSet<int> oLinkedEntryIds,
            List<AgentTdsBook> aBookRows, List<AgentTdsEntry> aEntries)
        {
            if (oMatch.Scope == "RECEIPT_VS_LEDGER")
            {
                if (string.Equals(oMatch.Status, "RECEIPT_LEDGER_GAP", StringComparison.OrdinalIgnoreCase))
                {
                    decimal nBook = oMatch.BookTds ?? 0m;
                    decimal nLedger = oMatch.StatementTds ?? 0m;
                    return new ExceptionDecision
                    {
                        Type = TypeReceiptLedgerGap,
                        Action = "Reconcile receipt TDS with ledger posting",
                        Detail = $"Receipt TDS total {ReconAgentHelpers.FormatAmount(nBook)} differs from the TDS Receivable ledger total {ReconAgentHelpers.FormatAmount(nLedger)} for this quarter. Check missing ledger postings and timing.",
                        Confidence = 85m
                    };
                }
                return null;
            }

            bool lBookDup = oBook != null && isBookDuplicate(oBook, oBookDup);
            bool lEntryDup = oEntry != null && isEntryDuplicate(oEntry, oEntryDup);
            bool lIdProblem = hasIdProblem(oBook, oEntry);
            bool lSectionMismatch = oBook != null && oEntry != null &&
                                    !string.IsNullOrWhiteSpace(oBook.Section) && !string.IsNullOrWhiteSpace(oEntry.Section) &&
                                    !string.Equals(oBook.Section.Trim(), oEntry.Section.Trim(), StringComparison.OrdinalIgnoreCase);

            string sStatus = (oMatch.Status ?? "").ToUpperInvariant();
            if (sStatus == "MATCHED")
            {
                if (lEntryDup || lBookDup)
                    return duplicateDecision(oMatch, oBook, oEntry, lBookDup, lEntryDup, oBookDup, oEntryDup);
                if (lIdProblem) return idDecision(oBook, oEntry, lBookDuplicate: false);
                if (lSectionMismatch) return sectionDecision(oBook, oEntry);
                return null;
            }

            if (sStatus == "MISSING_IN_STATEMENT")
            {
                if (lBookDup) return duplicateDecision(oMatch, oBook, oEntry, true, false, oBookDup, oEntryDup);
                if (lIdProblem) return idDecision(oBook, oEntry, lBookDuplicate: true);
                if (oBook != null)
                {
                    var oCandidate = findEntryCandidate(oBook, aEntries, oLinkedEntryIds);
                    if (oCandidate != null) return candidateDecision(oBook, oBook.Tan, oBook.Pan, oBook.Section,
                        oBook.Quarter, oBook.Gross, oBook.Tds, oCandidate, "statement");
                }
                return new ExceptionDecision
                {
                    Type = TypeCreditMissing,
                    Action = "Initiate deductor follow-up",
                    Detail = "No matching TDS credit was found in the imported 26AS/AIS/16A statement for this quarter. Verify deductor TAN/PAN, tax year, quarter and whether the deductor filed the statement.",
                    Confidence = 82m
                };
            }

            if (sStatus == "MISSING_IN_BOOKS")
            {
                if (lEntryDup) return duplicateDecision(oMatch, oBook, oEntry, false, true, oBookDup, oEntryDup);
                if (lIdProblem) return idDecision(oBook, oEntry, lBookDuplicate: false);
                if (oEntry != null)
                {
                    var oCandidate = findBookCandidate(oEntry, aBookRows, oLinkedBookIds);
                    if (oCandidate != null) return candidateDecision(oEntry, oEntry.Tan, oEntry.Pan, oEntry.Section,
                        oEntry.Quarter, oEntry.Gross, oEntry.Tds, oCandidate, "book");
                }
                return new ExceptionDecision
                {
                    Type = TypeCreditNotInBooks,
                    Action = "Request receipt or ledger verification",
                    Detail = "Statement TDS credit is not in the TDS books/receivable ledger for this quarter. Check whether the receipt or ledger posting is missing or booked under another entity/quarter.",
                    Confidence = 82m
                };
            }

            if (sStatus == "TDS_SHORT_CREDITED")
            {
                if (lIdProblem) return idDecision(oBook, oEntry, lBookDuplicate: false);
                if (lSectionMismatch) return sectionDecision(oBook, oEntry);
                if (lEntryDup || lBookDup)
                    return duplicateDecision(oMatch, oBook, oEntry, lBookDup, lEntryDup, oBookDup, oEntryDup);
                decimal nBook = oMatch.BookTds ?? 0m;
                decimal nStatement = oMatch.StatementTds ?? 0m;
                return new ExceptionDecision
                {
                    Type = TypeCreditShort,
                    Action = "Request deductor correction or verify booking",
                    Detail = $"Statement TDS {ReconAgentHelpers.FormatAmount(nStatement)} is lower than book TDS {ReconAgentHelpers.FormatAmount(nBook)}. Check whether the deductor deducted fewer TDS or the receipt/ledger amount is wrong.",
                    Confidence = 88m
                };
            }

            if (sStatus == "TDS_EXCESS_CREDITED")
            {
                if (lIdProblem) return idDecision(oBook, oEntry, lBookDuplicate: false);
                if (lSectionMismatch) return sectionDecision(oBook, oEntry);
                if (lEntryDup || lBookDup)
                    return duplicateDecision(oMatch, oBook, oEntry, lBookDup, lEntryDup, oBookDup, oEntryDup);
                decimal nBook = oMatch.BookTds ?? 0m;
                decimal nStatement = oMatch.StatementTds ?? 0m;
                if (!ReconAgentHelpers.AmountClose(oMatch.BookGross ?? 0m, oMatch.StatementGross ?? 0m, 1m, 0.5m))
                {
                    return new ExceptionDecision
                    {
                        Type = TypeGrossMismatch,
                        Action = "Compare gross amount / receipt booking",
                        Detail = $"Gross amount differs: book {ReconAgentHelpers.FormatAmount(oMatch.BookGross ?? 0m)} vs statement {ReconAgentHelpers.FormatAmount(oMatch.StatementGross ?? 0m)}. Verify the receipt or invoice the TDS relates to.",
                        Confidence = 80m
                    };
                }
                return new ExceptionDecision
                {
                    Type = TypeCreditExcess,
                    Action = "Verify excess credit and booking",
                    Detail = $"Statement TDS {ReconAgentHelpers.FormatAmount(nStatement)} is higher than book TDS {ReconAgentHelpers.FormatAmount(nBook)}. Check whether a credit was double-booked or another receipt's TDS is included.",
                    Confidence = 85m
                };
            }

            return null;
        }

        private static ExceptionDecision duplicateDecision(AgentTdsMatch oMatch, AgentTdsBook? oBook,
            AgentTdsEntry? oEntry, bool lBookDup, bool lEntryDup,
            Dictionary<string, int> oBookDup, Dictionary<string, int> oEntryDup)
        {
            int nBookCount = oBook != null && lBookDup ? oBookDup[bookKey(oBook)] : 0;
            int nEntryCount = oEntry != null && lEntryDup ? oEntryDup[entryKey(oEntry)] : 0;
            string sWhere = lBookDup && lEntryDup
                ? $"books ({nBookCount} times) and statement ({nEntryCount} times)"
                : lBookDup ? $"books ({nBookCount} times)" : $"statement ({nEntryCount} times)";
            return new ExceptionDecision
            {
                Type = TypeCreditDuplicate,
                Action = "Flag duplicate credit; require evidence and review",
                Detail = $"The same deductor/section/quarter/amount key appears in {sWhere}. Check for duplicate TDS credit or duplicate receipt.",
                Confidence = 84m
            };
        }

        private static ExceptionDecision idDecision(AgentTdsBook? oBook, AgentTdsEntry? oEntry, bool lBookDuplicate)
        {
            string sDetail;
            if (oBook != null && (!isValidTan(oBook.Tan) || !isValidPan(oBook.Pan)))
                sDetail = "Deductor TAN or PAN is missing or invalid in the book record. Verify deductor master data and the TDS certificate.";
            else if (oEntry != null && (!isValidTan(oEntry.Tan) || !isValidPan(oEntry.Pan)))
                sDetail = "Deductor TAN or PAN is missing or invalid in the statement. Verify the 26AS/AIS/16A record and deductor master.";
            else
                sDetail = "Book and statement deductor TAN/PAN differ. Verify the deductor master and source statement.";
            return new ExceptionDecision
            {
                Type = TypePanTanMismatch,
                Action = "Suggest deductor master-data verification",
                Detail = sDetail,
                Confidence = 88m
            };
        }

        private static ExceptionDecision sectionDecision(AgentTdsBook? oBook, AgentTdsEntry? oEntry)
        {
            return new ExceptionDecision
            {
                Type = TypeSectionMismatch,
                Action = "Verify TDS section and rate",
                Detail = $"TDS section differs: book '{oBook?.Section}' vs statement '{oEntry?.Section}'. Check the nature of payment and applicable section/rate.",
                Confidence = 80m
            };
        }

        private static ExceptionDecision candidateDecision(object subject, string sTan, string sPan, string sSection,
            string sQuarter, decimal nGross, decimal nTds, TdsCandidateResult oCandidate, string sCandidateLabel)
        {
            bool lTanDiff = !string.IsNullOrWhiteSpace(sTan) && !string.IsNullOrWhiteSpace(oCandidate.Tan) &&
                            !string.Equals(sTan.Trim(), oCandidate.Tan.Trim(), StringComparison.OrdinalIgnoreCase);
            bool lPanDiff = !string.IsNullOrWhiteSpace(sPan) && !string.IsNullOrWhiteSpace(oCandidate.Pan) &&
                            !string.Equals(sPan.Trim(), oCandidate.Pan.Trim(), StringComparison.OrdinalIgnoreCase);
            string sDetail = $"Possible match: {sCandidateLabel} entry for {oCandidate.PartyName} (TAN {oCandidate.Tan}, section {oCandidate.Section}, quarter {oCandidate.Quarter}, gross {ReconAgentHelpers.FormatAmount(oCandidate.Gross)}, TDS {ReconAgentHelpers.FormatAmount(oCandidate.Tds)}, score {oCandidate.Score}). Verify and link if correct.";
            if (lTanDiff || lPanDiff)
            {
                return new ExceptionDecision
                {
                    Type = TypePanTanMismatch, Action = "Suggest deductor master-data verification",
                    Detail = "A near-matching TDS entry exists but the deductor TAN/PAN differs. " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            if (!string.Equals(sSection ?? "", oCandidate.Section ?? "", StringComparison.OrdinalIgnoreCase))
            {
                return new ExceptionDecision
                {
                    Type = TypeSectionMismatch, Action = "Verify TDS section and rate",
                    Detail = $"TDS section differs ('{sSection}' vs '{oCandidate.Section}'). " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            if (!string.Equals(sQuarter ?? "", oCandidate.Quarter ?? "", StringComparison.OrdinalIgnoreCase))
            {
                return new ExceptionDecision
                {
                    Type = TypePeriodMismatch, Action = "Identify probable quarter / tax year",
                    Detail = $"Same deductor and section appears in another quarter ({sQuarter} vs {oCandidate.Quarter}). " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            if (!ReconAgentHelpers.AmountClose(nTds, oCandidate.Tds, 1m, 0.5m) ||
                !ReconAgentHelpers.AmountClose(nGross, oCandidate.Gross, 1m, 0.5m))
            {
                bool lShort = oCandidate.Tds < nTds;
                return new ExceptionDecision
                {
                    Type = lShort ? TypeCreditShort : TypeCreditExcess,
                    Action = lShort ? "Request deductor correction or verify booking" : "Verify excess credit and booking",
                    Detail = "A near-matching TDS entry exists with a different amount. " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            return new ExceptionDecision
            {
                Type = TypeCreditMissing, Action = "Initiate deductor follow-up",
                Detail = sDetail,
                Confidence = Math.Min(95m, oCandidate.Score),
                CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
            };
        }

        private static TdsCandidateResult? findEntryCandidate(AgentTdsBook oBook, List<AgentTdsEntry> aEntries,
            HashSet<int> oLinkedEntryIds)
        {
            TdsCandidateResult? oBest = null;
            foreach (var oEntry in aEntries)
            {
                if (oLinkedEntryIds.Contains(oEntry.RowId)) continue;
                var oCand = scoreCandidate(oBook.Tan, oBook.Pan, oBook.PartyName, oBook.Section, oBook.Quarter,
                    oBook.Gross, oBook.Tds, oEntry.RowId, "STATEMENT", oEntry.Tan, oEntry.Pan, oEntry.PartyName,
                    oEntry.Section, oEntry.Quarter, oEntry.Gross, oEntry.Tds);
                if (oCand == null) continue;
                if (oBest == null || oCand.Score > oBest.Score) oBest = oCand;
            }
            return oBest;
        }

        private static TdsCandidateResult? findBookCandidate(AgentTdsEntry oEntry, List<AgentTdsBook> aBookRows,
            HashSet<int> oLinkedBookIds)
        {
            TdsCandidateResult? oBest = null;
            foreach (var oBook in aBookRows)
            {
                if (oLinkedBookIds.Contains(oBook.RowId)) continue;
                var oCand = scoreCandidate(oEntry.Tan, oEntry.Pan, oEntry.PartyName, oEntry.Section, oEntry.Quarter,
                    oEntry.Gross, oEntry.Tds, oBook.RowId, "BOOK", oBook.Tan, oBook.Pan, oBook.PartyName,
                    oBook.Section, oBook.Quarter, oBook.Gross, oBook.Tds);
                if (oCand == null) continue;
                if (oBest == null || oCand.Score > oBest.Score) oBest = oCand;
            }
            return oBest;
        }

        private static TdsCandidateResult? scoreCandidate(string sTan, string sPan, string sName, string sSection,
            string sQuarter, decimal nGross, decimal nTds,
            int nCandId, string sCandSide, string sCandTan, string sCandPan, string sCandName,
            string sCandSection, string sCandQuarter, decimal nCandGross, decimal nCandTds)
        {
            bool lTanSame = !string.IsNullOrWhiteSpace(sTan) && !string.IsNullOrWhiteSpace(sCandTan) &&
                            string.Equals(sTan.Trim(), sCandTan.Trim(), StringComparison.OrdinalIgnoreCase);
            bool lPanSame = !string.IsNullOrWhiteSpace(sPan) && !string.IsNullOrWhiteSpace(sCandPan) &&
                            string.Equals(sPan.Trim(), sCandPan.Trim(), StringComparison.OrdinalIgnoreCase);
            bool lTanDiff = !string.IsNullOrWhiteSpace(sTan) && !string.IsNullOrWhiteSpace(sCandTan) && !lTanSame;
            bool lPanDiff = !string.IsNullOrWhiteSpace(sPan) && !string.IsNullOrWhiteSpace(sCandPan) && !lPanSame;
            bool lTdsClose = ReconAgentHelpers.AmountClose(nTds, nCandTds, 1m, 0.5m);
            bool lGrossClose = ReconAgentHelpers.AmountClose(nGross, nCandGross, 1m, 0.5m);
            bool lNameSimilar = !string.IsNullOrWhiteSpace(sName) && !string.IsNullOrWhiteSpace(sCandName) &&
                                ReconAgentHelpers.Similarity(sName, sCandName) >= 0.70;
            bool lSectionSame = !string.IsNullOrWhiteSpace(sSection) &&
                                string.Equals(sSection.Trim(), sCandSection.Trim(), StringComparison.OrdinalIgnoreCase);
            bool lQuarterSame = !string.IsNullOrWhiteSpace(sQuarter) &&
                                string.Equals(sQuarter.Trim(), sCandQuarter.Trim(), StringComparison.OrdinalIgnoreCase);

            if (!lTanSame && !lPanSame && !lNameSimilar && !(lTdsClose && lGrossClose)) return null;

            int nScore = 0;
            if (lTanSame) nScore += 30;
            if (lPanSame) nScore += 25;
            if (lNameSimilar) nScore += 10;
            if (lSectionSame) nScore += 15;
            if (lQuarterSame) nScore += 10;
            if (lTdsClose) nScore += 25;
            else if (ReconAgentHelpers.AmountClose(nTds, nCandTds, 10m, 2m)) nScore += 10;
            if (lGrossClose) nScore += 10;
            if (nScore < 45) return null;
            return new TdsCandidateResult
            {
                RowId = nCandId,
                Side = sCandSide,
                Tan = sCandTan,
                Pan = sCandPan,
                PartyName = sCandName,
                Section = sCandSection,
                Quarter = sCandQuarter,
                Gross = nCandGross,
                Tds = nCandTds,
                Score = nScore
            };
        }

        private static bool hasIdProblem(AgentTdsBook? oBook, AgentTdsEntry? oEntry)
        {
            if (oBook != null && (!isValidTan(oBook.Tan) || !isValidPan(oBook.Pan))) return true;
            if (oEntry != null && (!isValidTan(oEntry.Tan) || !isValidPan(oEntry.Pan))) return true;
            if (oBook != null && oEntry != null &&
                !string.IsNullOrWhiteSpace(oBook.Tan) && !string.IsNullOrWhiteSpace(oEntry.Tan) &&
                !string.Equals(oBook.Tan.Trim(), oEntry.Tan.Trim(), StringComparison.OrdinalIgnoreCase))
                return true;
            if (oBook != null && oEntry != null &&
                !string.IsNullOrWhiteSpace(oBook.Pan) && !string.IsNullOrWhiteSpace(oEntry.Pan) &&
                !string.Equals(oBook.Pan.Trim(), oEntry.Pan.Trim(), StringComparison.OrdinalIgnoreCase))
                return true;
            return false;
        }

        private static bool isValidTan(string? sValue)
        {
            return !string.IsNullOrWhiteSpace(sValue) && TanPattern.IsMatch(sValue.Trim().ToUpperInvariant());
        }

        private static bool isValidPan(string? sValue)
        {
            return !string.IsNullOrWhiteSpace(sValue) && PanPattern.IsMatch(sValue.Trim().ToUpperInvariant());
        }

        private static string bookKey(AgentTdsBook oDoc)
        {
            return $"{oDoc.Source}|{oDoc.Tan}|{oDoc.Pan}|{oDoc.Section}|{oDoc.Quarter}|{oDoc.Gross:0.00}|{oDoc.Tds:0.00}";
        }

        private static string entryKey(AgentTdsEntry oEntry)
        {
            return $"{oEntry.Tan}|{oEntry.Pan}|{oEntry.Section}|{oEntry.Quarter}|{oEntry.Gross:0.00}|{oEntry.Tds:0.00}";
        }

        private static Dictionary<string, int> buildBookDupCounts(List<AgentTdsBook> aDocs)
        {
            var oCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            foreach (var oDoc in aDocs)
            {
                string sKey = bookKey(oDoc);
                oCounts[sKey] = oCounts.ContainsKey(sKey) ? oCounts[sKey] + 1 : 1;
            }
            return oCounts;
        }

        private static Dictionary<string, int> buildEntryDupCounts(List<AgentTdsEntry> aDocs)
        {
            var oCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            foreach (var oEntry in aDocs)
            {
                string sKey = entryKey(oEntry);
                oCounts[sKey] = oCounts.ContainsKey(sKey) ? oCounts[sKey] + 1 : 1;
            }
            return oCounts;
        }

        private static bool isBookDuplicate(AgentTdsBook oDoc, Dictionary<string, int> oCounts)
        {
            return oCounts.TryGetValue(bookKey(oDoc), out int nCount) && nCount > 1;
        }

        private static bool isEntryDuplicate(AgentTdsEntry oEntry, Dictionary<string, int> oCounts)
        {
            return oCounts.TryGetValue(entryKey(oEntry), out int nCount) && nCount > 1;
        }

        private static string truncate(string? sValue, int nMax)
        {
            if (string.IsNullOrEmpty(sValue)) return "";
            return sValue.Length <= nMax ? sValue : sValue.Substring(0, nMax);
        }

        private static List<AgentTdsMatch> loadMatches(SqlConnection oConn, int nCompanyRowId, string sTaxYear,
            string sQuarter, string? sScope)
        {
            var aRows = new List<AgentTdsMatch>();
            using var oCmd = new SqlCommand(@"
                SELECT row_id, match_scope, tax_year, quarter, section_code, book_row_id, tds_entry_row_id,
                       counterparty_name, counterparty_tan, counterparty_pan, book_gross, book_tds,
                       statement_gross, statement_tds, difference_gross, difference_tds,
                       match_status, match_type, reason_code, book_doc_count, entry_doc_count
                FROM TBL_RECON_TDS_MATCH
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sTaxYear = '' OR tax_year = @sTaxYear)
                  AND (@sQuarter = '' OR quarter = @sQuarter)
                  AND (@sScope = '' OR match_scope = @sScope)
                  AND match_scope IN ('BOOK_VS_STATEMENT', 'RECEIPT_VS_LEDGER')
                ORDER BY row_id;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
            oCmd.Parameters.AddWithValue("@sQuarter", sQuarter ?? "");
            oCmd.Parameters.AddWithValue("@sScope", sScope ?? "");
            using var oReader = oCmd.ExecuteReader();
            while (oReader.Read())
            {
                aRows.Add(new AgentTdsMatch
                {
                    RowId = oReader.GetInt32(0),
                    Scope = oReader.IsDBNull(1) ? "" : oReader.GetString(1),
                    TaxYear = oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                    Quarter = oReader.IsDBNull(3) ? "" : oReader.GetString(3),
                    Section = oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                    BookRowId = oReader.IsDBNull(5) ? (int?)null : oReader.GetInt32(5),
                    EntryRowId = oReader.IsDBNull(6) ? (int?)null : oReader.GetInt32(6),
                    PartyName = oReader.IsDBNull(7) ? "" : oReader.GetString(7),
                    Tan = oReader.IsDBNull(8) ? "" : oReader.GetString(8),
                    Pan = oReader.IsDBNull(9) ? "" : oReader.GetString(9),
                    BookGross = oReader.IsDBNull(10) ? (decimal?)null : oReader.GetDecimal(10),
                    BookTds = oReader.IsDBNull(11) ? (decimal?)null : oReader.GetDecimal(11),
                    StatementGross = oReader.IsDBNull(12) ? (decimal?)null : oReader.GetDecimal(12),
                    StatementTds = oReader.IsDBNull(13) ? (decimal?)null : oReader.GetDecimal(13),
                    DiffGross = oReader.IsDBNull(14) ? (decimal?)null : oReader.GetDecimal(14),
                    DiffTds = oReader.IsDBNull(15) ? (decimal?)null : oReader.GetDecimal(15),
                    Status = oReader.IsDBNull(16) ? "" : oReader.GetString(16),
                    MatchType = oReader.IsDBNull(17) ? "" : oReader.GetString(17),
                    Reason = oReader.IsDBNull(18) ? "" : oReader.GetString(18),
                    BookCount = oReader.IsDBNull(19) ? 0 : oReader.GetInt32(19),
                    EntryCount = oReader.IsDBNull(20) ? 0 : oReader.GetInt32(20)
                });
            }
            return aRows;
        }

        private static List<AgentTdsBook> loadBookRows(SqlConnection oConn, int nCompanyRowId, string sTaxYear)
        {
            var aRows = new List<AgentTdsBook>();
            using var oCmd = new SqlCommand(@"
                SELECT row_id, book_source, doc_no, doc_date, counterparty_name, counterparty_tan,
                       counterparty_pan, section_code, ISNULL(gross_amount, 0), ISNULL(tds_amount, 0),
                       ISNULL(tax_year, ''), ISNULL(quarter, '')
                FROM TBL_RECON_TDS_BOOK
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sTaxYear = '' OR tax_year = @sTaxYear);", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
            using var oReader = oCmd.ExecuteReader();
            while (oReader.Read())
            {
                aRows.Add(new AgentTdsBook
                {
                    RowId = oReader.GetInt32(0),
                    Source = oReader.IsDBNull(1) ? "" : oReader.GetString(1),
                    DocNo = oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                    DocDate = oReader.IsDBNull(3) ? (DateTime?)null : oReader.GetDateTime(3),
                    PartyName = oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                    Tan = oReader.IsDBNull(5) ? "" : oReader.GetString(5),
                    Pan = oReader.IsDBNull(6) ? "" : oReader.GetString(6),
                    Section = oReader.IsDBNull(7) ? "" : oReader.GetString(7),
                    Gross = oReader.IsDBNull(8) ? 0m : oReader.GetDecimal(8),
                    Tds = oReader.IsDBNull(9) ? 0m : oReader.GetDecimal(9),
                    TaxYear = oReader.IsDBNull(10) ? "" : oReader.GetString(10),
                    Quarter = oReader.IsDBNull(11) ? "" : oReader.GetString(11)
                });
            }
            return aRows;
        }

        private static List<AgentTdsEntry> loadEntries(SqlConnection oConn, int nCompanyRowId, string sTaxYear)
        {
            var aRows = new List<AgentTdsEntry>();
            using var oCmd = new SqlCommand(@"
                SELECT row_id, transaction_date, deductor_tan, deductor_pan, deductor_name, section_code,
                       ISNULL(gross_amount, 0), ISNULL(tds_amount, 0), ISNULL(tax_year, ''), ISNULL(quarter, '')
                FROM TBL_RECON_TDS_ENTRY
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sTaxYear = '' OR tax_year = @sTaxYear);", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sTaxYear", sTaxYear ?? "");
            using var oReader = oCmd.ExecuteReader();
            while (oReader.Read())
            {
                aRows.Add(new AgentTdsEntry
                {
                    RowId = oReader.GetInt32(0),
                    TransactionDate = oReader.IsDBNull(1) ? (DateTime?)null : oReader.GetDateTime(1),
                    Tan = oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                    Pan = oReader.IsDBNull(3) ? "" : oReader.GetString(3),
                    PartyName = oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                    Section = oReader.IsDBNull(5) ? "" : oReader.GetString(5),
                    Gross = oReader.IsDBNull(6) ? 0m : oReader.GetDecimal(6),
                    Tds = oReader.IsDBNull(7) ? 0m : oReader.GetDecimal(7),
                    TaxYear = oReader.IsDBNull(8) ? "" : oReader.GetString(8),
                    Quarter = oReader.IsDBNull(9) ? "" : oReader.GetString(9)
                });
            }
            return aRows;
        }
    }
}
