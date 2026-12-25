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
    public sealed class ReconExceptionAgentSummary
    {
        public int TotalRowsAnalyzed { get; set; }
        public int ExceptionsFound { get; set; }
        public Dictionary<string, int> ByType { get; set; } = new Dictionary<string, int>();
    }

    internal static class ReconAgentHelpers
    {
        private static readonly Regex GstinPattern = new Regex(
            @"^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z]$",
            RegexOptions.CultureInvariant);

        public static string NormalizeDocNo(string? sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return "";
            string sClean = Regex.Replace(sValue.Trim().ToUpperInvariant(), @"\s+", "");
            if (Regex.IsMatch(sClean, @"^\d+$"))
            {
                sClean = sClean.TrimStart('0');
                if (sClean.Length == 0) sClean = "0";
            }
            return sClean;
        }

        public static string AlnumKey(string? sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return "";
            string sClean = Regex.Replace(sValue.Trim().ToUpperInvariant(), @"[^A-Z0-9]", "");
            if (Regex.IsMatch(sClean, @"^\d+$"))
            {
                sClean = sClean.TrimStart('0');
                if (sClean.Length == 0) sClean = "0";
            }
            return sClean;
        }

        public static int LevenshteinDistance(string sA, string sB)
        {
            if (string.IsNullOrEmpty(sA)) return sB?.Length ?? 0;
            if (string.IsNullOrEmpty(sB)) return sA.Length;
            int nA = sA.Length, nB = sB.Length;
            var aPrev = new int[nB + 1];
            var aCurr = new int[nB + 1];
            for (int j = 0; j <= nB; j++) aPrev[j] = j;
            for (int i = 1; i <= nA; i++)
            {
                aCurr[0] = i;
                for (int j = 1; j <= nB; j++)
                {
                    int nCost = sA[i - 1] == sB[j - 1] ? 0 : 1;
                    aCurr[j] = Math.Min(Math.Min(aCurr[j - 1] + 1, aPrev[j] + 1), aPrev[j - 1] + nCost);
                }
                var aSwap = aPrev; aPrev = aCurr; aCurr = aSwap;
            }
            return aPrev[nB];
        }

        public static double Similarity(string? sA, string? sB)
        {
            string sKeyA = AlnumKey(sA);
            string sKeyB = AlnumKey(sB);
            if (sKeyA.Length == 0 && sKeyB.Length == 0) return 0;
            if (sKeyA.Length == 0 || sKeyB.Length == 0) return 0;
            if (sKeyA == sKeyB) return 1;
            int nMax = Math.Max(sKeyA.Length, sKeyB.Length);
            int nDist = LevenshteinDistance(sKeyA, sKeyB);
            return 1.0 - ((double)nDist / nMax);
        }

        public static bool AmountClose(decimal nA, decimal nB, decimal nAbsTol, decimal nPctTol)
        {
            decimal nDiff = Math.Abs(nA - nB);
            decimal nLimit = nAbsTol + (Math.Abs(nB) * nPctTol / 100m);
            return nDiff <= nLimit;
        }

        public static bool IsValidGstin(string? sGstin)
        {
            return !string.IsNullOrWhiteSpace(sGstin) &&
                   GstinPattern.IsMatch(sGstin.Trim().ToUpperInvariant());
        }

        public static string FormatDate(DateTime? dValue)
        {
            return dValue.HasValue ? dValue.Value.ToString("dd-MM-yyyy", CultureInfo.InvariantCulture) : "(no date)";
        }

        public static string FormatAmount(decimal nValue)
        {
            return nValue.ToString("0.00", CultureInfo.InvariantCulture);
        }
    }

    internal sealed class AgentGstMatch
    {
        public int RowId { get; set; }
        public string Scope { get; set; } = "";
        public string Period { get; set; } = "";
        public string Status { get; set; } = "";
        public string MatchType { get; set; } = "";
        public string BookSource { get; set; } = "";
        public int? BookRowId { get; set; }
        public int? PortalRowId { get; set; }
        public string Section { get; set; } = "";
        public decimal? BookValue { get; set; }
        public decimal? ReturnValue { get; set; }
        public decimal? BookTax { get; set; }
        public decimal? ReturnTax { get; set; }
        public decimal? DifferenceValue { get; set; }
        public decimal? DifferenceTax { get; set; }
        public string ReasonCode { get; set; } = "";
        public int BookDocCount { get; set; }
        public int ReturnDocCount { get; set; }
        public string CounterpartyGstin { get; set; } = "";
        public string CounterpartyName { get; set; } = "";
    }

    internal sealed class AgentGstBookDoc
    {
        public int RowId { get; set; }
        public string Source { get; set; } = "";
        public string DocType { get; set; } = "";
        public string DocNo { get; set; } = "";
        public string DocNoRaw { get; set; } = "";
        public DateTime? DocDate { get; set; }
        public string Gstin { get; set; } = "";
        public string PartyName { get; set; } = "";
        public decimal Taxable { get; set; }
        public decimal Tax { get; set; }
        public decimal InvoiceValue { get; set; }
        public bool ReverseCharge { get; set; }
        public string Period { get; set; } = "";
    }

    internal sealed class AgentGstPortalDoc
    {
        public int RowId { get; set; }
        public string ReturnType { get; set; } = "";
        public string Section { get; set; } = "";
        public string DocType { get; set; } = "";
        public string DocNo { get; set; } = "";
        public DateTime? DocDate { get; set; }
        public string Gstin { get; set; } = "";
        public string PartyName { get; set; } = "";
        public decimal Taxable { get; set; }
        public decimal Tax { get; set; }
        public decimal InvoiceValue { get; set; }
        public bool ReverseCharge { get; set; }
        public bool? ItcAvailable { get; set; }
        public string ItcEligibility { get; set; } = "";
        public string Period { get; set; } = "";
    }

    internal sealed class AgentGstSettings
    {
        public decimal AbsTolerance { get; set; } = 1m;
        public decimal PctTolerance { get; set; } = 0.5m;
        public int DateToleranceDays { get; set; } = 0;
    }

    internal sealed class ExceptionDecision
    {
        public string Type { get; set; } = "";
        public string Action { get; set; } = "";
        public string Detail { get; set; } = "";
        public decimal Confidence { get; set; } = 75m;
        public int? CandidateRowId { get; set; }
        public string CandidateSide { get; set; } = "";
    }

    internal sealed class CandidateResult
    {
        public int RowId { get; set; }
        public string Side { get; set; } = "";
        public string DocNo { get; set; } = "";
        public DateTime? DocDate { get; set; }
        public decimal Taxable { get; set; }
        public decimal Tax { get; set; }
        public string Period { get; set; } = "";
        public string Gstin { get; set; } = "";
        public int Score { get; set; }
    }

    /// <summary>
    /// Deterministic, offline exception agent for GST reconciliation.
    /// It detects the likely cause behind an unmatched or differing row
    /// (invoice reference, date/period, amount, GSTIN, duplicate, RCM,
    /// ineligible ITC) and stores a recommended action. It never approves,
    /// ignores, files or changes tax treatment; a user still decides.
    /// </summary>
    internal static class GstReconExceptionAgent
    {
        private const string TypeInvoiceNumberMismatch = "INVOICE_NUMBER_MISMATCH";
        private const string TypeDateMismatch = "DATE_MISMATCH";
        private const string TypeMissingInGstr2B = "MISSING_IN_GSTR2B";
        private const string TypeMissingInWebtrans = "MISSING_IN_WEBTRANS";
        private const string TypeGstAmountMismatch = "GST_AMOUNT_MISMATCH";
        private const string TypeDuplicateInvoice = "DUPLICATE_INVOICE";
        private const string TypeIncorrectGstin = "INCORRECT_GSTIN";
        private const string TypeRcmMismatch = "RCM_MISMATCH";
        private const string TypeIneligibleItc = "INELIGIBLE_ITC";
        private const string TypeMissingInGstr1 = "MISSING_IN_GSTR1";
        private const string TypeMissingInBooks = "MISSING_IN_BOOKS";

        public static ReconExceptionAgentSummary AnalyzePeriod(SqlConnection oConn, int nCompanyRowId,
            string sReturnPeriod, string? sScope, int nLoginUserRowId, string? sGstin = null)
        {
            var oSummary = new ReconExceptionAgentSummary();
            if (string.IsNullOrWhiteSpace(sReturnPeriod)) return oSummary;
            string sFilterGstin = string.IsNullOrWhiteSpace(sGstin) ? "" : sGstin.Trim().ToUpperInvariant();

            var oSettings = loadSettings(oConn, nCompanyRowId);
            var aPeriods = new List<string> { sReturnPeriod };
            if (DateTime.TryParseExact(sReturnPeriod + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture,
                DateTimeStyles.None, out DateTime dPeriod))
            {
                aPeriods.Add(dPeriod.AddMonths(-1).ToString("yyyy-MM", CultureInfo.InvariantCulture));
                aPeriods.Add(dPeriod.AddMonths(1).ToString("yyyy-MM", CultureInfo.InvariantCulture));
            }

            var aMatches = loadMatches(oConn, nCompanyRowId, sReturnPeriod, sScope, sFilterGstin);
            if (aMatches.Count == 0) return oSummary;

            var aBookDocs = loadBookDocs(oConn, nCompanyRowId, aPeriods, sFilterGstin);
            var aPortalDocs = loadPortalDocs(oConn, nCompanyRowId, aPeriods, sFilterGstin);
            var oBookMap = aBookDocs.GroupBy(x => x.RowId).ToDictionary(g => g.Key, g => g.First());
            var oPortalMap = aPortalDocs.GroupBy(x => x.RowId).ToDictionary(g => g.Key, g => g.First());
            var oBookDupCounts = buildBookDupCounts(aBookDocs);
            var oPortalDupCounts = buildPortalDupCounts(aPortalDocs);
            var oLinkedBookIds = aMatches
                .Where(m => m.BookRowId.HasValue && m.PortalRowId.HasValue)
                .Select(m => m.BookRowId!.Value)
                .ToHashSet();
            var oLinkedPortalIds = aMatches
                .Where(m => m.BookRowId.HasValue && m.PortalRowId.HasValue)
                .Select(m => m.PortalRowId!.Value)
                .ToHashSet();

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
                oPortalMap.TryGetValue(oMatch.PortalRowId ?? 0, out var oPortal);

                ExceptionDecision? oDecision = classify(oMatch, oBook, oPortal, oBookMap, oPortalMap,
                    oBookDupCounts, oPortalDupCounts, oLinkedBookIds, oLinkedPortalIds, aBookDocs, aPortalDocs, oSettings);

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
                CREATE TABLE #AgentGstDecisions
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
                oBulk.DestinationTableName = "#AgentGstDecisions";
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
                FROM TBL_RECON_GST_MATCH m
                INNER JOIN #AgentGstDecisions d ON d.RowId = m.row_id
                WHERE m.company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR ISNULL(m.our_gstin, '') = @sGstin);", oConn, oTransaction))
            {
                oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oUpdate.Parameters.AddWithValue("@sGstin", sFilterGstin);
                oUpdate.ExecuteNonQuery();
            }

            using (var oAudit = new SqlCommand(@"
                INSERT INTO TBL_RECON_AUDIT
                    (row_id, company2bus_acc, entity_type, entity_row_id, action, old_value, new_value, reason, action_by, action_on)
                VALUES
                    (NEXT VALUE FOR seq_RECON_AUDIT, @nCompanyRowId, 'GST_EXCEPTION_AGENT', 0, 'RUN',
                     NULL, @sSummary, @sPeriod, @nLoginUserRowId, SYSUTCDATETIME());", oConn, oTransaction))
            {
                oAudit.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                oAudit.Parameters.AddWithValue("@sSummary", Newtonsoft.Json.JsonConvert.SerializeObject(oSummary));
                oAudit.Parameters.AddWithValue("@sPeriod", sReturnPeriod);
                oAudit.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId);
                oAudit.ExecuteNonQuery();
            }

            oTransaction.Commit();
            return oSummary;
        }

        private static ExceptionDecision? classify(AgentGstMatch oMatch, AgentGstBookDoc? oBook, AgentGstPortalDoc? oPortal,
            Dictionary<int, AgentGstBookDoc> oBookMap, Dictionary<int, AgentGstPortalDoc> oPortalMap,
            Dictionary<string, int> oBookDupCounts, Dictionary<string, int> oPortalDupCounts,
            HashSet<int> oLinkedBookIds, HashSet<int> oLinkedPortalIds,
            List<AgentGstBookDoc> aBookDocs, List<AgentGstPortalDoc> aPortalDocs, AgentGstSettings oSettings)
        {
            if (oMatch.Scope == "BOOK_VS_GSTR1" || oMatch.Scope == "BOOK_VS_GSTR2B")
                return classifyWorkbench(oMatch, oBook, oPortal, oBookDupCounts, oPortalDupCounts,
                    oLinkedBookIds, oLinkedPortalIds, aBookDocs, aPortalDocs, oSettings);
            return classifyControl(oMatch);
        }

        private static ExceptionDecision? classifyControl(AgentGstMatch oMatch)
        {
            switch ((oMatch.Status ?? "").ToUpperInvariant())
            {
                case "UNDER_REPORTED_IN_3B":
                    return new ExceptionDecision
                    {
                        Type = "GSTR3B_UNDER_REPORTED", Action = "Review GSTR-3B liability summary",
                        Detail = "GSTR-3B summary is lower than the GSTR-1 baseline. Check the 3B table row and the invoices that feed it.",
                        Confidence = 85m
                    };
                case "OVER_REPORTED_IN_3B":
                    return new ExceptionDecision
                    {
                        Type = "GSTR3B_OVER_REPORTED", Action = "Review GSTR-3B liability summary",
                        Detail = "GSTR-3B summary is higher than the GSTR-1 baseline. Check for extra or duplicated reporting.",
                        Confidence = 85m
                    };
                case "ITC_SHORT_CLAIMED":
                    return new ExceptionDecision
                    {
                        Type = "ITC_SHORT_CLAIMED", Action = "Review ITC claim in GSTR-3B",
                        Detail = "GSTR-3B ITC is lower than GSTR-2B available ITC. Check whether the balance is eligible and carried forward.",
                        Confidence = 80m
                    };
                case "ITC_EXCESS_CLAIMED":
                    return new ExceptionDecision
                    {
                        Type = "ITC_EXCESS_CLAIMED", Action = "Review excess ITC claim",
                        Detail = "GSTR-3B ITC is higher than GSTR-2B available ITC. Verify eligibility and whether ineligible credit was claimed.",
                        Confidence = 85m
                    };
                case "REVERSAL_MISMATCH":
                    return new ExceptionDecision
                    {
                        Type = "ITC_REVERSAL_MISMATCH", Action = "Review ITC reversal in GSTR-3B",
                        Detail = "GSTR-3B 4B reversal differs from GSTR-2B reversed ITC. Check rules 42/43 and section 17(5) reversals.",
                        Confidence = 80m
                    };
                case "INELIGIBLE_CLAIMED":
                    return new ExceptionDecision
                    {
                        Type = TypeIneligibleItc, Action = "Flag for eligibility review",
                        Detail = "GSTR-3B 4D differs from GSTR-2B ineligible ITC. Review ineligible or blocked credit before finalising the return.",
                        Confidence = 85m
                    };
                default:
                    return null;
            }
        }

        private static ExceptionDecision? classifyWorkbench(AgentGstMatch oMatch, AgentGstBookDoc? oBook,
            AgentGstPortalDoc? oPortal, Dictionary<string, int> oBookDupCounts, Dictionary<string, int> oPortalDupCounts,
            HashSet<int> oLinkedBookIds, HashSet<int> oLinkedPortalIds,
            List<AgentGstBookDoc> aBookDocs, List<AgentGstPortalDoc> aPortalDocs, AgentGstSettings oSettings)
        {
            bool lPurchase = oMatch.Scope == "BOOK_VS_GSTR2B";
            bool lBookDup = oBook != null && isBookDuplicate(oBook, oBookDupCounts);
            bool lPortalDup = oPortal != null && isPortalDuplicate(oPortal, oPortalDupCounts);
            int nBookDupCount = oBook != null && lBookDup ? oBookDupCounts[bookKey(oBook)] : 0;
            int nPortalDupCount = oPortal != null && lPortalDup ? oPortalDupCounts[portalKey(oPortal)] : 0;
            bool lDupRisk = nBookDupCount > 1 || nPortalDupCount > 1;
            if (nBookDupCount > 1 && nPortalDupCount > 1 && nBookDupCount == nPortalDupCount)
                lDupRisk = false; // same document count on both sides: numbering anomaly, not a duplicate claim
            bool lIneligible = lPurchase && oPortal != null && isIneligible(oPortal);
            bool lGstinProblem = hasGstinProblem(oBook, oPortal, lPurchase);
            bool lRcmDiff = hasRcmDifference(oBook, oPortal, lPurchase);

            string sStatus = (oMatch.Status ?? "").ToUpperInvariant();

            if (sStatus == "MATCHED")
            {
                if (lIneligible) return inEligibleDecision(oPortal);
                if (lRcmDiff) return rcmDecision(oBook, oPortal, lPurchase);
                if (lGstinProblem) return gstinDecision(oBook, oPortal, lPurchase);
                if (lDupRisk)
                    return duplicateDecision(oMatch, oBook, oPortal, lBookDup, lPortalDup, oBookDupCounts, oPortalDupCounts);
                if (string.Equals(oMatch.MatchType, "AUTO_AGGREGATE", StringComparison.OrdinalIgnoreCase))
                {
                    return new ExceptionDecision
                    {
                        Type = TypeInvoiceNumberMismatch, Action = "Suggest reference mapping",
                        Detail = $"Supplier-period aggregate: book docs {oMatch.BookDocCount} vs portal docs {oMatch.ReturnDocCount}. Totals agree but invoice numbers did not match. Review the invoice references.",
                        Confidence = 70m
                    };
                }
                return null;
            }

            if (sStatus == "MATCHED_WITH_DIFFERENCE")
            {
                if (lIneligible) return inEligibleDecision(oPortal);
                if (lRcmDiff) return rcmDecision(oBook, oPortal, lPurchase);
                if (lGstinProblem) return gstinDecision(oBook, oPortal, lPurchase);
                if (lDupRisk)
                    return duplicateDecision(oMatch, oBook, oPortal, lBookDup, lPortalDup, oBookDupCounts, oPortalDupCounts);

                if (string.Equals(oMatch.MatchType, "AUTO_AGGREGATE", StringComparison.OrdinalIgnoreCase))
                {
                    if (!amountsMatch(oMatch.BookValue ?? 0m, oMatch.ReturnValue ?? 0m,
                            oMatch.BookTax ?? 0m, oMatch.ReturnTax ?? 0m, oSettings))
                        return amountDecision(oMatch.BookValue ?? 0m, oMatch.ReturnValue ?? 0m,
                            oMatch.BookTax ?? 0m, oMatch.ReturnTax ?? 0m, "aggregate");
                    return new ExceptionDecision
                    {
                        Type = TypeInvoiceNumberMismatch, Action = "Suggest reference mapping",
                        Detail = $"Aggregate total differs only because invoice references did not line up (book docs {oMatch.BookDocCount} vs portal docs {oMatch.ReturnDocCount}). Review the underlying invoices.",
                        Confidence = 75m
                    };
                }

                if (oBook != null && oPortal != null)
                {
                    string sBookKey = ReconAgentHelpers.AlnumKey(oBook.DocNo);
                    string sPortalKey = ReconAgentHelpers.AlnumKey(oPortal.DocNo);
                    if (!string.Equals(sBookKey, sPortalKey, StringComparison.OrdinalIgnoreCase))
                    {
                        return new ExceptionDecision
                        {
                            Type = TypeInvoiceNumberMismatch, Action = "Suggest reference mapping",
                            Detail = $"Book document '{oBook.DocNo}' does not match portal document '{oPortal.DocNo}'.",
                            Confidence = 85m
                        };
                    }
                    if (!ReconAgentHelpers.AmountClose(oBook.Taxable, oPortal.Taxable, oSettings.AbsTolerance, oSettings.PctTolerance) ||
                        !ReconAgentHelpers.AmountClose(oBook.Tax, oPortal.Tax, oSettings.AbsTolerance, oSettings.PctTolerance))
                    {
                        return amountDecision(oBook.Taxable, oPortal.Taxable, oBook.Tax, oPortal.Tax, "document");
                    }
                    if (oBook.DocDate.HasValue && oPortal.DocDate.HasValue &&
                        Math.Abs((oBook.DocDate.Value - oPortal.DocDate.Value).TotalDays) > oSettings.DateToleranceDays)
                    {
                        return dateDecision(oBook, oPortal);
                    }
                }

                string sReason = (oMatch.ReasonCode ?? "").ToUpperInvariant();
                if (sReason.Contains("DATE")) return dateDecision(oBook, oPortal);
                if (sReason.Contains("VALUE") || sReason.Contains("AMOUNT") || sReason.Contains("TAX"))
                    return amountDecision(oMatch.BookValue ?? 0m, oMatch.ReturnValue ?? 0m,
                        oMatch.BookTax ?? 0m, oMatch.ReturnTax ?? 0m, "row");
                return new ExceptionDecision
                {
                    Type = TypeInvoiceNumberMismatch, Action = "Suggest reference mapping",
                    Detail = "Matched with difference. Compare the book and portal document references.",
                    Confidence = 65m
                };
            }

            if (sStatus == "MISSING_IN_GSTR1" || sStatus == "MISSING_IN_GSTR2B")
            {
                if (lBookDup)
                    return duplicateDecision(oMatch, oBook, oPortal, true, false, oBookDupCounts, oPortalDupCounts);
                if (oBook != null)
                {
                    var oCandidate = findPortalCandidate(oBook, aPortalDocs, oLinkedPortalIds, lPurchase ? "GSTR2B" : "GSTR1",
                        oSettings);
                    if (oCandidate != null) return candidateDecision(oBook.DocNo, oBook.DocDate, oBook.Period, oBook.Gstin,
                        oBook.Taxable, oBook.Tax, oCandidate, "portal");
                }
                if (lPurchase && oBook != null && oBook.ReverseCharge)
                {
                    return new ExceptionDecision
                    {
                        Type = TypeRcmMismatch, Action = "Review applicable GTA tax treatment",
                        Detail = "Purchase is marked reverse charge and is not in GSTR-2B. Verify whether the supplier is a GTA under RCM and whether self-assessment and ITC treatment are correct.",
                        Confidence = 72m
                    };
                }
                if (lPurchase)
                {
                    return new ExceptionDecision
                    {
                        Type = TypeMissingInGstr2B, Action = "Initiate supplier follow-up",
                        Detail = "No near match was found in GSTR-2B for this period. The supplier may not have reported the invoice, may have used a different GSTIN, or may have filed in another period.",
                        Confidence = 82m
                    };
                }
                return new ExceptionDecision
                {
                    Type = TypeMissingInGstr1, Action = "Verify GSTR-1 reporting",
                    Detail = "Sales invoice is not in the imported GSTR-1. Check whether it was omitted, reported in another period, or treated as B2C aggregate.",
                    Confidence = 80m
                };
            }

            if (sStatus == "MISSING_IN_BOOKS")
            {
                if (lIneligible) return inEligibleDecision(oPortal);
                if (lPortalDup)
                    return duplicateDecision(oMatch, oBook, oPortal, false, true, oBookDupCounts, oPortalDupCounts);
                if (oPortal != null)
                {
                    var oCandidate = findBookCandidate(oPortal, aBookDocs, oLinkedBookIds, lPurchase ? "PURCHASE" : "SALES",
                        oSettings);
                    if (oCandidate != null) return candidateDecision(oPortal.DocNo, oPortal.DocDate, oPortal.Period,
                        oPortal.Gstin, oPortal.Taxable, oPortal.Tax, oCandidate, "book");
                }
                if (lPurchase)
                {
                    string sExtra = oPortal != null && !ReconAgentHelpers.IsValidGstin(oPortal.Gstin)
                        ? " The portal record has a missing or invalid supplier GSTIN."
                        : "";
                    return new ExceptionDecision
                    {
                        Type = TypeMissingInWebtrans, Action = "Request purchase entry verification",
                        Detail = "Portal document is not in the purchase books for this period. Check whether it is unbooked, booked under another GSTIN/entity, or a duplicate portal entry." + sExtra,
                        Confidence = 82m
                    };
                }
                return new ExceptionDecision
                {
                    Type = TypeMissingInBooks, Action = "Verify sales booking against GSTR-1",
                    Detail = "GSTR-1 document is not in the sales books for this period. Check booking period, entity and GSTIN.",
                    Confidence = 80m
                };
            }

            return null;
        }

        private static ExceptionDecision inEligibleDecision(AgentGstPortalDoc? oPortal)
        {
            string sElig = oPortal?.ItcEligibility ?? "";
            if (oPortal != null && oPortal.ItcAvailable == false && string.IsNullOrWhiteSpace(sElig))
                sElig = "ITC not available";
            return new ExceptionDecision
            {
                Type = TypeIneligibleItc, Action = "Flag for eligibility review",
                Detail = $"GSTR-2B marks this document's ITC as ineligible/unavailable ({sElig}). Review eligibility before claiming credit.",
                Confidence = 92m
            };
        }

        private static ExceptionDecision rcmDecision(AgentGstBookDoc? oBook, AgentGstPortalDoc? oPortal, bool lPurchase)
        {
            string sDetail = lPurchase
                ? "Reverse-charge treatment differs between the purchase book and GSTR-2B. Review the GTA / RCM tax treatment before claiming ITC."
                : "Reverse-charge treatment differs between the sales book and GSTR-1. Review how the supply was reported.";
            return new ExceptionDecision
            {
                Type = TypeRcmMismatch, Action = "Review applicable GTA tax treatment",
                Detail = sDetail,
                Confidence = 78m
            };
        }

        private static ExceptionDecision gstinDecision(AgentGstBookDoc? oBook, AgentGstPortalDoc? oPortal, bool lPurchase)
        {
            string sDetail;
            string? sBookGstin = oBook?.Gstin;
            string? sPortalGstin = oPortal?.Gstin;
            if (string.IsNullOrWhiteSpace(sBookGstin) || !ReconAgentHelpers.IsValidGstin(sBookGstin))
                sDetail = "Supplier/customer GSTIN is missing or invalid in the book record. Verify the party master and source document.";
            else if (string.IsNullOrWhiteSpace(sPortalGstin) || !ReconAgentHelpers.IsValidGstin(sPortalGstin))
                sDetail = "Supplier/customer GSTIN is missing or invalid in the portal record. Verify the source document and party master.";
            else
                sDetail = "Book and portal GSTINs differ. Verify the source document and party master data.";
            return new ExceptionDecision
            {
                Type = TypeIncorrectGstin, Action = "Suggest master-data verification",
                Detail = sDetail,
                Confidence = 88m
            };
        }

        private static ExceptionDecision duplicateDecision(AgentGstMatch oMatch, AgentGstBookDoc? oBook,
            AgentGstPortalDoc? oPortal, bool lBookDup, bool lPortalDup,
            Dictionary<string, int> oBookDupCounts, Dictionary<string, int> oPortalDupCounts)
        {
            int nBookCount = oBook != null && lBookDup ? oBookDupCounts[bookKey(oBook)] : 0;
            int nPortalCount = oPortal != null && lPortalDup ? oPortalDupCounts[portalKey(oPortal)] : 0;
            string sWhere = lBookDup && lPortalDup
                ? $"books ({nBookCount} times) and GSTR-2B ({nPortalCount} times)"
                : lBookDup ? $"books ({nBookCount} times)" : $"GSTR-2B ({nPortalCount} times)";
            bool lPurchase = oMatch.Scope == "BOOK_VS_GSTR2B";
            return new ExceptionDecision
            {
                Type = TypeDuplicateInvoice,
                Action = lPurchase ? "Flag potential duplicate ITC" : "Review duplicate invoice reporting",
                Detail = $"The same document key appears in {sWhere} for this period. Check for duplicate booking or duplicate credit.",
                Confidence = 84m
            };
        }

        private static ExceptionDecision amountDecision(decimal nBookTaxable, decimal nPortalTaxable,
            decimal nBookTax, decimal nPortalTax, string sScopeLabel)
        {
            decimal nDiffValue = nPortalTaxable - nBookTaxable;
            decimal nDiffTax = nPortalTax - nBookTax;
            return new ExceptionDecision
            {
                Type = TypeGstAmountMismatch, Action = "Identify tax or taxable-value difference",
                Detail = $"Taxable value book {ReconAgentHelpers.FormatAmount(nBookTaxable)} vs portal {ReconAgentHelpers.FormatAmount(nPortalTaxable)}; tax book {ReconAgentHelpers.FormatAmount(nBookTax)} vs portal {ReconAgentHelpers.FormatAmount(nPortalTax)} (difference value {ReconAgentHelpers.FormatAmount(nDiffValue)}, tax {ReconAgentHelpers.FormatAmount(nDiffTax)}). Compare the invoice lines, discounts, rounding and tax components.",
                Confidence = 86m
            };
        }

        private static ExceptionDecision dateDecision(AgentGstBookDoc? oBook, AgentGstPortalDoc? oPortal)
        {
            string sBookDate = ReconAgentHelpers.FormatDate(oBook?.DocDate);
            string sPortalDate = ReconAgentHelpers.FormatDate(oPortal?.DocDate);
            return new ExceptionDecision
            {
                Type = TypeDateMismatch, Action = "Identify probable reporting period",
                Detail = $"Invoice date differs: book {sBookDate} vs portal {sPortalDate}. Check which return period each side reported.",
                Confidence = 82m
            };
        }

        private static ExceptionDecision candidateDecision(string sSubjectDocNo, DateTime? dSubjectDate,
            string sSubjectPeriod, string sSubjectGstin, decimal nSubjectTaxable, decimal nSubjectTax,
            CandidateResult oCandidate, string sCandidateSideLabel)
        {
            bool lGstinDiff = !string.IsNullOrWhiteSpace(sSubjectGstin) &&
                              !string.IsNullOrWhiteSpace(oCandidate.Gstin) &&
                              !string.Equals(sSubjectGstin.Trim(), oCandidate.Gstin.Trim(), StringComparison.OrdinalIgnoreCase);
            string sDetail = $"Possible match: {sCandidateSideLabel} document '{oCandidate.DocNo}' dated {ReconAgentHelpers.FormatDate(oCandidate.DocDate)} in period {oCandidate.Period}, taxable {ReconAgentHelpers.FormatAmount(oCandidate.Taxable)}, tax {ReconAgentHelpers.FormatAmount(oCandidate.Tax)} (score {oCandidate.Score}). Verify and link manually if correct.";

            if (lGstinDiff)
            {
                return new ExceptionDecision
                {
                    Type = TypeIncorrectGstin, Action = "Suggest master-data verification",
                    Detail = "A near-matching document exists but the GSTIN differs. " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            if (!string.Equals(ReconAgentHelpers.AlnumKey(sSubjectDocNo), ReconAgentHelpers.AlnumKey(oCandidate.DocNo), StringComparison.OrdinalIgnoreCase))
            {
                return new ExceptionDecision
                {
                    Type = TypeInvoiceNumberMismatch, Action = "Suggest reference mapping",
                    Detail = $"Invoice reference differs ('{sSubjectDocNo}' vs '{oCandidate.DocNo}'). " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            if (!string.Equals(sSubjectPeriod, oCandidate.Period, StringComparison.OrdinalIgnoreCase))
            {
                return new ExceptionDecision
                {
                    Type = TypeDateMismatch, Action = "Identify probable reporting period",
                    Detail = $"Same document appears in another period ({sSubjectPeriod} vs {oCandidate.Period}). " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            if (!ReconAgentHelpers.AmountClose(nSubjectTaxable, oCandidate.Taxable, 1m, 0.5m) ||
                !ReconAgentHelpers.AmountClose(nSubjectTax, oCandidate.Tax, 1m, 0.5m))
            {
                return new ExceptionDecision
                {
                    Type = TypeGstAmountMismatch, Action = "Identify tax or taxable-value difference",
                    Detail = "A near-matching document exists with a different amount. " + sDetail,
                    Confidence = Math.Min(95m, oCandidate.Score),
                    CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
                };
            }
            return new ExceptionDecision
            {
                Type = TypeInvoiceNumberMismatch, Action = "Suggest reference mapping",
                Detail = sDetail,
                Confidence = Math.Min(95m, oCandidate.Score),
                CandidateRowId = oCandidate.RowId, CandidateSide = oCandidate.Side
            };
        }

        private static CandidateResult? findPortalCandidate(AgentGstBookDoc oBook, List<AgentGstPortalDoc> aPortalDocs,
            HashSet<int> oLinkedPortalIds, string sReturnType, AgentGstSettings oSettings)
        {
            CandidateResult? oBest = null;
            foreach (var oPortal in aPortalDocs)
            {
                if (!string.Equals(oPortal.ReturnType, sReturnType, StringComparison.OrdinalIgnoreCase)) continue;
                if (oLinkedPortalIds.Contains(oPortal.RowId)) continue;
                var oCandidate = scoreCandidate(oBook.DocNo, oBook.DocDate, oBook.Period, oBook.Gstin,
                    oBook.Taxable, oBook.Tax, oBook.DocType,
                    oPortal.RowId, "PORTAL", oPortal.DocNo, oPortal.DocDate, oPortal.Period, oPortal.Gstin,
                    oPortal.Taxable, oPortal.Tax, oPortal.DocType, oSettings);
                if (oCandidate == null) continue;
                if (oBest == null || oCandidate.Score > oBest.Score) oBest = oCandidate;
            }
            return oBest;
        }

        private static CandidateResult? findBookCandidate(AgentGstPortalDoc oPortal, List<AgentGstBookDoc> aBookDocs,
            HashSet<int> oLinkedBookIds, string sBookSource, AgentGstSettings oSettings)
        {
            CandidateResult? oBest = null;
            foreach (var oBook in aBookDocs)
            {
                if (!string.Equals(oBook.Source, sBookSource, StringComparison.OrdinalIgnoreCase)) continue;
                if (oLinkedBookIds.Contains(oBook.RowId)) continue;
                var oCandidate = scoreCandidate(oPortal.DocNo, oPortal.DocDate, oPortal.Period, oPortal.Gstin,
                    oPortal.Taxable, oPortal.Tax, oPortal.DocType,
                    oBook.RowId, "BOOK", oBook.DocNo, oBook.DocDate, oBook.Period, oBook.Gstin,
                    oBook.Taxable, oBook.Tax, oBook.DocType, oSettings);
                if (oCandidate == null) continue;
                if (oBest == null || oCandidate.Score > oBest.Score) oBest = oCandidate;
            }
            return oBest;
        }

        private static CandidateResult? scoreCandidate(string sSubjectDocNo, DateTime? dSubjectDate, string sSubjectPeriod,
            string sSubjectGstin, decimal nSubjectTaxable, decimal nSubjectTax, string sSubjectType,
            int nCandidateRowId, string sCandidateSide, string sCandidateDocNo, DateTime? dCandidateDate,
            string sCandidatePeriod, string sCandidateGstin, decimal nCandidateTaxable, decimal nCandidateTax,
            string sCandidateType, AgentGstSettings oSettings)
        {
            string sSubjectKey = ReconAgentHelpers.AlnumKey(sSubjectDocNo);
            string sCandidateKey = ReconAgentHelpers.AlnumKey(sCandidateDocNo);
            double dSimilarity = ReconAgentHelpers.Similarity(sSubjectKey, sCandidateKey);
            bool lDocSimilar = sSubjectKey.Length > 0 && sCandidateKey.Length > 0 &&
                               (string.Equals(sSubjectKey, sCandidateKey, StringComparison.OrdinalIgnoreCase) || dSimilarity >= 0.75);
            bool lAmountClose = ReconAgentHelpers.AmountClose(nSubjectTaxable, nCandidateTaxable, oSettings.AbsTolerance, oSettings.PctTolerance) &&
                                ReconAgentHelpers.AmountClose(nSubjectTax, nCandidateTax, oSettings.AbsTolerance, oSettings.PctTolerance);
            bool lDateClose = dSubjectDate.HasValue && dCandidateDate.HasValue &&
                              Math.Abs((dSubjectDate.Value - dCandidateDate.Value).TotalDays) <= 60;
            bool lSameGstin = !string.IsNullOrWhiteSpace(sSubjectGstin) &&
                              string.Equals(sSubjectGstin.Trim(), sCandidateGstin.Trim(), StringComparison.OrdinalIgnoreCase);
            bool lGstinConflict = !string.IsNullOrWhiteSpace(sSubjectGstin) && !string.IsNullOrWhiteSpace(sCandidateGstin) && !lSameGstin;

            if (!lDocSimilar && !(lAmountClose && (lDateClose || string.Equals(sSubjectPeriod, sCandidatePeriod, StringComparison.OrdinalIgnoreCase)) && (lSameGstin || lGstinConflict)))
                return null;

            int nScore = 0;
            if (string.Equals(sSubjectKey, sCandidateKey, StringComparison.OrdinalIgnoreCase)) nScore += 45;
            else if (dSimilarity >= 0.75) nScore += 25;
            if (lSameGstin) nScore += 20;
            if (lAmountClose) nScore += 25;
            else if (ReconAgentHelpers.AmountClose(nSubjectTaxable, nCandidateTaxable, oSettings.AbsTolerance, oSettings.PctTolerance)) nScore += 10;
            if (dSubjectDate.HasValue && dCandidateDate.HasValue)
            {
                double nDays = Math.Abs((dSubjectDate.Value - dCandidateDate.Value).TotalDays);
                if (nDays <= 7) nScore += 15;
                else if (nDays <= 45) nScore += 5;
            }
            if (string.Equals(sSubjectType ?? "", sCandidateType ?? "", StringComparison.OrdinalIgnoreCase)) nScore += 5;

            if (nScore < 55) return null;
            return new CandidateResult
            {
                RowId = nCandidateRowId,
                Side = sCandidateSide,
                DocNo = sCandidateDocNo,
                DocDate = dCandidateDate,
                Taxable = nCandidateTaxable,
                Tax = nCandidateTax,
                Period = sCandidatePeriod,
                Gstin = sCandidateGstin,
                Score = nScore
            };
        }

        private static bool isIneligible(AgentGstPortalDoc oPortal)
        {
            if (oPortal.ItcAvailable == false) return true;
            string sElig = (oPortal.ItcEligibility ?? "").ToUpperInvariant();
            return sElig.Contains("INELIGIBLE") || sElig.Contains("BLOCKED");
        }

        private static bool hasGstinProblem(AgentGstBookDoc? oBook, AgentGstPortalDoc? oPortal, bool lPurchase)
        {
            if (oBook != null)
            {
                if (lPurchase && !ReconAgentHelpers.IsValidGstin(oBook.Gstin)) return true;
                if (!string.IsNullOrWhiteSpace(oBook.Gstin) && !ReconAgentHelpers.IsValidGstin(oBook.Gstin)) return true;
            }
            if (oPortal != null)
            {
                if (lPurchase && !ReconAgentHelpers.IsValidGstin(oPortal.Gstin)) return true;
                if (!string.IsNullOrWhiteSpace(oPortal.Gstin) && !ReconAgentHelpers.IsValidGstin(oPortal.Gstin)) return true;
            }
            if (oBook != null && oPortal != null &&
                !string.IsNullOrWhiteSpace(oBook.Gstin) && !string.IsNullOrWhiteSpace(oPortal.Gstin) &&
                !string.Equals(oBook.Gstin.Trim(), oPortal.Gstin.Trim(), StringComparison.OrdinalIgnoreCase))
                return true;
            return false;
        }

        private static bool hasRcmDifference(AgentGstBookDoc? oBook, AgentGstPortalDoc? oPortal, bool lPurchase)
        {
            if (oBook != null && oPortal != null && oBook.ReverseCharge != oPortal.ReverseCharge) return true;
            return false;
        }

        private static bool amountsMatch(decimal nBookTaxable, decimal nPortalTaxable, decimal nBookTax, decimal nPortalTax,
            AgentGstSettings oSettings)
        {
            return ReconAgentHelpers.AmountClose(nBookTaxable, nPortalTaxable, oSettings.AbsTolerance, oSettings.PctTolerance) &&
                   ReconAgentHelpers.AmountClose(nBookTax, nPortalTax, oSettings.AbsTolerance, oSettings.PctTolerance);
        }

        private static string bookKey(AgentGstBookDoc oDoc)
        {
            return $"{oDoc.Source}|{oDoc.Gstin}|{ReconAgentHelpers.AlnumKey(oDoc.DocNo)}|{oDoc.DocType}|{oDoc.Period}";
        }

        private static string portalKey(AgentGstPortalDoc oDoc)
        {
            return $"{oDoc.ReturnType}|{oDoc.Gstin}|{ReconAgentHelpers.AlnumKey(oDoc.DocNo)}|{oDoc.DocType}|{oDoc.Period}";
        }

        private static Dictionary<string, int> buildBookDupCounts(List<AgentGstBookDoc> aDocs)
        {
            var oCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            foreach (var oDoc in aDocs)
            {
                if (string.IsNullOrWhiteSpace(oDoc.DocNo)) continue;
                string sKey = bookKey(oDoc);
                oCounts[sKey] = oCounts.ContainsKey(sKey) ? oCounts[sKey] + 1 : 1;
            }
            return oCounts;
        }

        private static Dictionary<string, int> buildPortalDupCounts(List<AgentGstPortalDoc> aDocs)
        {
            var oCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            foreach (var oDoc in aDocs)
            {
                if (string.IsNullOrWhiteSpace(oDoc.DocNo)) continue;
                string sKey = portalKey(oDoc);
                oCounts[sKey] = oCounts.ContainsKey(sKey) ? oCounts[sKey] + 1 : 1;
            }
            return oCounts;
        }

        private static bool isBookDuplicate(AgentGstBookDoc oDoc, Dictionary<string, int> oCounts)
        {
            return !string.IsNullOrWhiteSpace(oDoc.DocNo) &&
                   oCounts.TryGetValue(bookKey(oDoc), out int nCount) && nCount > 1;
        }

        private static bool isPortalDuplicate(AgentGstPortalDoc oDoc, Dictionary<string, int> oCounts)
        {
            return !string.IsNullOrWhiteSpace(oDoc.DocNo) &&
                   oCounts.TryGetValue(portalKey(oDoc), out int nCount) && nCount > 1;
        }

        private static string truncate(string? sValue, int nMax)
        {
            if (string.IsNullOrEmpty(sValue)) return "";
            return sValue.Length <= nMax ? sValue : sValue.Substring(0, nMax);
        }

        private static AgentGstSettings loadSettings(SqlConnection oConn, int nCompanyRowId)
        {
            var oSettings = new AgentGstSettings();
            using var oCmd = new SqlCommand(@"
                SELECT TOP (1) date_tolerance_days, amount_tolerance_abs, amount_tolerance_percent
                FROM TBL_RECON_SETTING
                WHERE company2bus_acc = @nCompanyRowId AND recon_type = 'GST' AND active = 1
                ORDER BY row_id;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            using var oReader = oCmd.ExecuteReader();
            if (oReader.Read())
            {
                oSettings.DateToleranceDays = oReader.IsDBNull(0) ? 0 : Convert.ToInt32(oReader.GetValue(0), CultureInfo.InvariantCulture);
                oSettings.AbsTolerance = oReader.IsDBNull(1) ? 1m : Convert.ToDecimal(oReader.GetValue(1), CultureInfo.InvariantCulture);
                oSettings.PctTolerance = oReader.IsDBNull(2) ? 0.5m : Convert.ToDecimal(oReader.GetValue(2), CultureInfo.InvariantCulture);
            }
            return oSettings;
        }

        private static List<AgentGstMatch> loadMatches(SqlConnection oConn, int nCompanyRowId, string sReturnPeriod, string? sScope, string? sGstin = null)
        {
            var aRows = new List<AgentGstMatch>();
            using var oCmd = new SqlCommand(@"
                SELECT row_id, match_scope, return_period, match_status, match_type, book_source,
                       book_row_id, gst_doc2recon_gst_doc, section, book_value, return_value,
                       book_tax, return_tax, difference_value, difference_tax, reason_code,
                       book_doc_count, return_doc_count, counterparty_gstin, counterparty_name
                FROM TBL_RECON_GST_MATCH
                WHERE company2bus_acc = @nCompanyRowId
                  AND return_period = @sReturnPeriod
                  AND (@sGstin = '' OR ISNULL(our_gstin, '') = @sGstin)
                  AND (@sScope = '' OR match_scope = @sScope)
                  AND match_scope IN ('BOOK_VS_GSTR1', 'BOOK_VS_GSTR2B', 'GSTR1_VS_3B', 'GSTR2B_VS_3B')
                ORDER BY row_id;", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
            oCmd.Parameters.AddWithValue("@sScope", sScope ?? "");
            oCmd.Parameters.AddWithValue("@sGstin", string.IsNullOrWhiteSpace(sGstin) ? "" : sGstin.Trim().ToUpperInvariant());
            using var oReader = oCmd.ExecuteReader();
            while (oReader.Read())
            {
                aRows.Add(new AgentGstMatch
                {
                    RowId = oReader.GetInt32(0),
                    Scope = oReader.IsDBNull(1) ? "" : oReader.GetString(1),
                    Period = oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                    Status = oReader.IsDBNull(3) ? "" : oReader.GetString(3),
                    MatchType = oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                    BookSource = oReader.IsDBNull(5) ? "" : oReader.GetString(5),
                    BookRowId = oReader.IsDBNull(6) ? (int?)null : oReader.GetInt32(6),
                    PortalRowId = oReader.IsDBNull(7) ? (int?)null : oReader.GetInt32(7),
                    Section = oReader.IsDBNull(8) ? "" : oReader.GetString(8),
                    BookValue = oReader.IsDBNull(9) ? (decimal?)null : oReader.GetDecimal(9),
                    ReturnValue = oReader.IsDBNull(10) ? (decimal?)null : oReader.GetDecimal(10),
                    BookTax = oReader.IsDBNull(11) ? (decimal?)null : oReader.GetDecimal(11),
                    ReturnTax = oReader.IsDBNull(12) ? (decimal?)null : oReader.GetDecimal(12),
                    DifferenceValue = oReader.IsDBNull(13) ? (decimal?)null : oReader.GetDecimal(13),
                    DifferenceTax = oReader.IsDBNull(14) ? (decimal?)null : oReader.GetDecimal(14),
                    ReasonCode = oReader.IsDBNull(15) ? "" : oReader.GetString(15),
                    BookDocCount = oReader.IsDBNull(16) ? 0 : oReader.GetInt32(16),
                    ReturnDocCount = oReader.IsDBNull(17) ? 0 : oReader.GetInt32(17),
                    CounterpartyGstin = oReader.IsDBNull(18) ? "" : oReader.GetString(18),
                    CounterpartyName = oReader.IsDBNull(19) ? "" : oReader.GetString(19)
                });
            }
            return aRows;
        }

        private static List<AgentGstBookDoc> loadBookDocs(SqlConnection oConn, int nCompanyRowId, List<string> aPeriods, string? sGstin = null)
        {
            var aRows = new List<AgentGstBookDoc>();
            using var oCmd = new SqlCommand(@"
                SELECT row_id, book_source, doc_type, doc_no, doc_no_raw, doc_date,
                       counterparty_gstin, counterparty_name,
                       ISNULL(taxable_value, 0),
                       ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0),
                       ISNULL(invoice_value, 0), ISNULL(reverse_charge, 0), ISNULL(period, '')
                FROM TBL_RECON_BOOK_DOC
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR UPPER(ISNULL(gstin, '')) = @sGstin)
                  AND period IN (@sPeriod0, @sPeriod1, @sPeriod2);", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sGstin", string.IsNullOrWhiteSpace(sGstin) ? "" : sGstin.Trim().ToUpperInvariant());
            addPeriodParameters(oCmd, aPeriods);
            using var oReader = oCmd.ExecuteReader();
            while (oReader.Read())
            {
                aRows.Add(new AgentGstBookDoc
                {
                    RowId = oReader.GetInt32(0),
                    Source = oReader.IsDBNull(1) ? "" : oReader.GetString(1),
                    DocType = oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                    DocNo = oReader.IsDBNull(3) ? "" : oReader.GetString(3),
                    DocNoRaw = oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                    DocDate = oReader.IsDBNull(5) ? (DateTime?)null : oReader.GetDateTime(5),
                    Gstin = oReader.IsDBNull(6) ? "" : oReader.GetString(6),
                    PartyName = oReader.IsDBNull(7) ? "" : oReader.GetString(7),
                    Taxable = oReader.IsDBNull(8) ? 0m : oReader.GetDecimal(8),
                    Tax = oReader.IsDBNull(9) ? 0m : oReader.GetDecimal(9),
                    InvoiceValue = oReader.IsDBNull(10) ? 0m : oReader.GetDecimal(10),
                    ReverseCharge = !oReader.IsDBNull(11) && oReader.GetBoolean(11),
                    Period = oReader.IsDBNull(12) ? "" : oReader.GetString(12)
                });
            }
            return aRows;
        }

        private static List<AgentGstPortalDoc> loadPortalDocs(SqlConnection oConn, int nCompanyRowId, List<string> aPeriods, string? sGstin = null)
        {
            var aRows = new List<AgentGstPortalDoc>();
            using var oCmd = new SqlCommand(@"
                SELECT row_id, return_type, section, doc_type, doc_no, doc_date,
                       counterparty_gstin, counterparty_name,
                       ISNULL(taxable_value, 0),
                       ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0),
                       ISNULL(invoice_value, 0), ISNULL(reverse_charge, 0),
                       itc_available, ISNULL(itc_eligibility, ''), ISNULL(return_period, '')
                FROM TBL_RECON_GST_DOC
                WHERE company2bus_acc = @nCompanyRowId
                  AND (@sGstin = '' OR UPPER(ISNULL(our_gstin, '')) = @sGstin)
                  AND return_period IN (@sPeriod0, @sPeriod1, @sPeriod2);", oConn);
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sGstin", string.IsNullOrWhiteSpace(sGstin) ? "" : sGstin.Trim().ToUpperInvariant());
            addPeriodParameters(oCmd, aPeriods);
            using var oReader = oCmd.ExecuteReader();
            while (oReader.Read())
            {
                aRows.Add(new AgentGstPortalDoc
                {
                    RowId = oReader.GetInt32(0),
                    ReturnType = oReader.IsDBNull(1) ? "" : oReader.GetString(1),
                    Section = oReader.IsDBNull(2) ? "" : oReader.GetString(2),
                    DocType = oReader.IsDBNull(3) ? "" : oReader.GetString(3),
                    DocNo = oReader.IsDBNull(4) ? "" : oReader.GetString(4),
                    DocDate = oReader.IsDBNull(5) ? (DateTime?)null : oReader.GetDateTime(5),
                    Gstin = oReader.IsDBNull(6) ? "" : oReader.GetString(6),
                    PartyName = oReader.IsDBNull(7) ? "" : oReader.GetString(7),
                    Taxable = oReader.IsDBNull(8) ? 0m : oReader.GetDecimal(8),
                    Tax = oReader.IsDBNull(9) ? 0m : oReader.GetDecimal(9),
                    InvoiceValue = oReader.IsDBNull(10) ? 0m : oReader.GetDecimal(10),
                    ReverseCharge = !oReader.IsDBNull(11) && oReader.GetBoolean(11),
                    ItcAvailable = oReader.IsDBNull(12) ? (bool?)null : oReader.GetBoolean(12),
                    ItcEligibility = oReader.IsDBNull(13) ? "" : oReader.GetString(13),
                    Period = oReader.IsDBNull(14) ? "" : oReader.GetString(14)
                });
            }
            return aRows;
        }

        private static void addPeriodParameters(SqlCommand oCmd, List<string> aPeriods)
        {
            oCmd.Parameters.AddWithValue("@sPeriod0", aPeriods.ElementAtOrDefault(0) ?? "");
            oCmd.Parameters.AddWithValue("@sPeriod1", aPeriods.ElementAtOrDefault(1) ?? aPeriods.ElementAtOrDefault(0) ?? "");
            oCmd.Parameters.AddWithValue("@sPeriod2", aPeriods.ElementAtOrDefault(2) ?? aPeriods.ElementAtOrDefault(0) ?? "");
        }
    }
}
