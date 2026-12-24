using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation;

namespace LogisticsCoreApi.DataServices.Reconciliation.ReconParsers
{
    /// <summary>
    /// Parses a TDS statement exported as CSV (26AS / AIS / 16A or the
    /// documented template) into normalized <see cref="ReconTdsEntry"/> rows.
    ///
    /// Header names are matched case-insensitively and ignore spaces, so
    /// "TDS Deducted", "tds_deducted" and "TDSDeducted" all map to the same
    /// field.  Pure parser: no database writes.
    /// </summary>
    public static class TdsStatementParser
    {
        public const string ParserVersion = "TDS-1.0";

        private static readonly string[] sDateFormats =
        {
            "yyyy-MM-dd", "yyyy/MM/dd", "dd-MM-yyyy", "dd/MM/yyyy",
            "d-M-yyyy", "d/M/yyyy", "dd-MMM-yyyy", "dd MMM yyyy", "MM/dd/yyyy"
        };

        public static List<ReconTdsEntry> Parse(string sCsv, string sDefaultTaxYear, string sDefaultQuarter,
            string sSourceType, out List<string> aErrors)
        {
            aErrors = new List<string>();
            var aEntries = new List<ReconTdsEntry>();
            if (string.IsNullOrWhiteSpace(sCsv))
            {
                aErrors.Add("The file is empty.");
                return aEntries;
            }

            var aLines = SplitCsvLines(sCsv);
            if (aLines.Count < 2)
            {
                aErrors.Add("The file must have a header row and at least one data row.");
                return aEntries;
            }

            var aHeader = aLines[0].Select(NormaliseHeader).ToList();
            var oIndex = new Dictionary<string, int>();
            for (int i = 0; i < aHeader.Count; i++)
                if (!string.IsNullOrEmpty(aHeader[i]) && !oIndex.ContainsKey(aHeader[i]))
                    oIndex[aHeader[i]] = i;

            int iTan = IndexOf(oIndex, "deductortan", "tan");
            int iPan = IndexOf(oIndex, "deductorpan", "pan");
            int iName = IndexOf(oIndex, "deductorname", "deductor", "name");
            int iSection = IndexOf(oIndex, "sectioncode", "section");
            int iDate = IndexOf(oIndex, "transactiondate", "paymentdate", "date");
            int iGross = IndexOf(oIndex, "grossamount", "gross", "amountpaid", "amount");
            int iTds = IndexOf(oIndex, "tdsamount", "traded", "tdsdeducted", "tds");
            int iTaxYear = IndexOf(oIndex, "taxyear", "assessmentyear");
            int iQuarter = IndexOf(oIndex, "quarter");
            int iCert = IndexOf(oIndex, "certificateno", "certificatenumber", "certificate");

            if (iTds < 0 && iGross < 0)
            {
                aErrors.Add("The file must contain a TDS amount and/or a gross amount column.");
                return aEntries;
            }

            for (int nLine = 1; nLine < aLines.Count; nLine++)
            {
                var aCells = aLines[nLine];
                if (aCells.All(string.IsNullOrWhiteSpace)) continue;

                try
                {
                    string sRaw = string.Join(",", aCells);
                    var oEntry = new ReconTdsEntry
                    {
                        SourceType = string.IsNullOrWhiteSpace(sSourceType) ? "TEMPLATE" : sSourceType.Trim().ToUpperInvariant(),
                        DeductorTan = Cell(aCells, iTan),
                        DeductorPan = Cell(aCells, iPan),
                        DeductorName = Cell(aCells, iName),
                        SectionCode = Cell(aCells, iSection),
                        CertificateNo = Cell(aCells, iCert),
                        TransactionDate = ParseDate(Cell(aCells, iDate)),
                        GrossAmount = ParseDecimal(Cell(aCells, iGross)),
                        TdsAmount = ParseDecimal(Cell(aCells, iTds)),
                        TaxYear = NullIfEmpty(Cell(aCells, iTaxYear)) ?? "",
                        Quarter = NullIfEmpty(Cell(aCells, iQuarter)) ?? "",
                    };

                    if (string.IsNullOrWhiteSpace(oEntry.DeductorTan) &&
                        string.IsNullOrWhiteSpace(oEntry.DeductorPan) &&
                        string.IsNullOrWhiteSpace(oEntry.DeductorName))
                    {
                        aErrors.Add($"Line {nLine + 1}: no deductor TAN, PAN or name.");
                        continue;
                    }

                    if (oEntry.TransactionDate.HasValue)
                    {
                        if (string.IsNullOrWhiteSpace(oEntry.TaxYear))
                            oEntry.TaxYear = TaxYear(oEntry.TransactionDate.Value);
                        if (string.IsNullOrWhiteSpace(oEntry.Quarter))
                            oEntry.Quarter = Quarter(oEntry.TransactionDate.Value);
                    }
                    if (string.IsNullOrWhiteSpace(oEntry.TaxYear))
                        oEntry.TaxYear = sDefaultTaxYear ?? "";
                    if (string.IsNullOrWhiteSpace(oEntry.Quarter))
                        oEntry.Quarter = sDefaultQuarter ?? "";

                    oEntry.ReturnPeriod = PeriodFromQuarter(oEntry.Quarter);
                    oEntry.RawJson = sRaw;
                    aEntries.Add(oEntry);
                }
                catch (Exception oException)
                {
                    aErrors.Add($"Line {nLine + 1} skipped: {oException.Message}");
                }
            }

            if (aEntries.Count == 0 && aErrors.Count == 0)
                aErrors.Add("No data rows were found in the file.");
            return aEntries;
        }

        // ------------------------------------------------------------------
        // CSV helpers
        // ------------------------------------------------------------------
        private static List<List<string>> SplitCsvLines(string sCsv)
        {
            var aLines = new List<List<string>>();
            var oCurrent = new List<string>();
            var sbField = new StringBuilder();
            bool lInQuotes = false;

            for (int i = 0; i < sCsv.Length; i++)
            {
                char c = sCsv[i];
                if (lInQuotes)
                {
                    if (c == '"')
                    {
                        if (i + 1 < sCsv.Length && sCsv[i + 1] == '"') { sbField.Append('"'); i++; }
                        else lInQuotes = false;
                    }
                    else sbField.Append(c);
                }
                else if (c == '"') lInQuotes = true;
                else if (c == ',') { oCurrent.Add(sbField.ToString()); sbField.Clear(); }
                else if (c == '\r') { /* skip */ }
                else if (c == '\n')
                {
                    oCurrent.Add(sbField.ToString());
                    sbField.Clear();
                    aLines.Add(oCurrent);
                    oCurrent = new List<string>();
                }
                else sbField.Append(c);
            }

            if (sbField.Length > 0 || oCurrent.Count > 0)
            {
                oCurrent.Add(sbField.ToString());
                aLines.Add(oCurrent);
            }
            return aLines;
        }

        private static string NormaliseHeader(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return "";
            return new string(sValue.Where(char.IsLetterOrDigit).ToArray()).ToLowerInvariant();
        }

        private static int IndexOf(Dictionary<string, int> oIndex, params string[] aNames)
        {
            foreach (var sName in aNames)
                if (oIndex.TryGetValue(sName, out int i)) return i;
            return -1;
        }

        private static string Cell(List<string> aCells, int iIndex)
        {
            if (iIndex < 0 || iIndex >= aCells.Count) return "";
            return (aCells[iIndex] ?? "").Trim();
        }

        private static string? NullIfEmpty(string sValue)
            => string.IsNullOrWhiteSpace(sValue) ? null : sValue;

        private static decimal ParseDecimal(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return 0m;
            string sClean = sValue.Replace("₹", "").Replace(",", "").Replace(" ", "");
            return decimal.TryParse(sClean, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal n) ? n : 0m;
        }

        private static DateTime? ParseDate(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return null;
            string sClean = sValue.Trim();
            if (DateTime.TryParseExact(sClean, sDateFormats, CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out DateTime dExact))
                return dExact.Date;
            if (DateTime.TryParse(sClean, CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dAny))
                return dAny.Date;
            return null;
        }

        public static string TaxYear(DateTime dDate)
        {
            int nStart = dDate.Month >= 4 ? dDate.Year : dDate.Year - 1;
            return $"{nStart}-{(nStart + 1) % 100:00}";
        }

        public static string Quarter(DateTime dDate)
        {
            int nStart = dDate.Month >= 4 ? dDate.Year : dDate.Year - 1;
            int nQuarter = dDate.Month switch
            {
                4 or 5 or 6 => 1,
                7 or 8 or 9 => 2,
                10 or 11 or 12 => 3,
                _ => 4
            };
            return $"{nStart}-Q{nQuarter}";
        }

        public static string PeriodFromQuarter(string sQuarter)
        {
            if (string.IsNullOrWhiteSpace(sQuarter) || sQuarter.Length != 7) return "";
            string sYear = sQuarter.Substring(0, 4);
            string sQ = sQuarter.Substring(6, 1);
            string sMonth = sQ switch { "1" => "03", "2" => "06", "3" => "09", "4" => "12", _ => "12" };
            return $"{sYear}-{sMonth}";
        }
    }
}
