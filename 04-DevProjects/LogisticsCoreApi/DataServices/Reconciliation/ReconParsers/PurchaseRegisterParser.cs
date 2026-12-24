using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation;

namespace LogisticsCoreApi.DataServices.Reconciliation.ReconParsers
{
    /// <summary>
    /// Parses a purchase register exported as CSV (comma, semicolon or tab
    /// separated). The first non-empty row must contain column names.
    /// Pure parser: no database writes.
    /// </summary>
    public static class PurchaseRegisterParser
    {
        public const string ParserVersion = "PURCHASE-CSV-1.0";

        private static readonly string[] DateFormats =
        {
            "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "dd-MMM-yyyy", "dd MMM yyyy",
            "MM/dd/yyyy", "d/M/yyyy", "d-M-yyyy"
        };

        public static List<ReconGstDoc> Parse(string sCsv, string sOurGstin, string sReturnPeriod, out List<string> aErrors)
        {
            aErrors = new List<string>();
            var aDocs = new List<ReconGstDoc>();
            if (string.IsNullOrWhiteSpace(sCsv))
            {
                aErrors.Add("The purchase register file is empty.");
                return aDocs;
            }

            string[] aLines = sCsv.Replace("\r\n", "\n").Replace('\r', '\n').Split('\n');
            char cDelimiter = DetectDelimiter(aLines);
            var aHeader = new List<string>();
            int nHeaderLine = -1;
            for (int i = 0; i < aLines.Length; i++)
            {
                if (string.IsNullOrWhiteSpace(aLines[i])) continue;
                aHeader = SplitLine(aLines[i], cDelimiter).Select(NormaliseHeader).ToList();
                nHeaderLine = i;
                break;
            }

            if (nHeaderLine < 0 || aHeader.Count == 0)
            {
                aErrors.Add("No header row was found in the purchase register.");
                return aDocs;
            }

            var oColumns = BuildColumnMap(aHeader);
            if (!oColumns.ContainsKey("DOCNO") && !oColumns.ContainsKey("INVOICENO"))
            {
                aErrors.Add("The header must contain an invoice number column (for example Invoice No or Doc No).");
                return aDocs;
            }
            if (!oColumns.ContainsKey("TAXABLE") && !oColumns.ContainsKey("INVOICE"))
            {
                aErrors.Add("The header must contain a taxable value or invoice value column.");
                return aDocs;
            }

            for (int i = nHeaderLine + 1; i < aLines.Length; i++)
            {
                string sLine = aLines[i];
                if (string.IsNullOrWhiteSpace(sLine)) continue;

                string[] aFields = SplitLine(sLine, cDelimiter);
                if (aFields.All(string.IsNullOrWhiteSpace)) continue;

                string sRowNo = (i + 1).ToString(CultureInfo.InvariantCulture);
                try
                {
                    var oDoc = BuildDoc(aFields, oColumns, sOurGstin, sReturnPeriod);
                    if (oDoc == null)
                    {
                        aErrors.Add($"Row {sRowNo}: the invoice number and taxable value are both empty.");
                        continue;
                    }
                    if (string.IsNullOrWhiteSpace(oDoc.CounterpartyGstin))
                        aErrors.Add($"Row {sRowNo}: supplier GSTIN is missing. The row will not match GSTR-2B automatically.");
                    if (!oDoc.DocDate.HasValue)
                        aErrors.Add($"Row {sRowNo}: invoice date is missing or not understood.");
                    oDoc.RawJson = sLine.Length > 4000 ? sLine.Substring(0, 4000) : sLine;
                    aDocs.Add(oDoc);
                }
                catch (Exception oException)
                {
                    aErrors.Add($"Row {sRowNo}: {oException.Message}");
                }
            }

            if (aDocs.Count == 0 && aErrors.Count == 0)
                aErrors.Add("No purchase rows were found in the file.");
            return aDocs;
        }

        private static ReconGstDoc? BuildDoc(string[] aFields, Dictionary<string, int> oColumns,
            string sOurGstin, string sReturnPeriod)
        {
            string sDocNoRaw = GetField(aFields, oColumns, "DOCNO", "INVOICENO");
            decimal nTaxable = ParseDecimal(GetField(aFields, oColumns, "TAXABLE"));
            decimal nInvoice = ParseDecimal(GetField(aFields, oColumns, "INVOICE"));
            if (string.IsNullOrWhiteSpace(sDocNoRaw) && nTaxable == 0 && nInvoice == 0) return null;

            DateTime? dDocDate = ParseDate(GetField(aFields, oColumns, "DATE"));
            string sDocType = NormaliseDocType(GetField(aFields, oColumns, "DOCTYPE"));
            string sGstin = GetField(aFields, oColumns, "GSTIN").Trim().ToUpperInvariant();
            string sName = GetField(aFields, oColumns, "NAME").Trim();

            decimal nIgst = ParseDecimal(GetField(aFields, oColumns, "IGST"));
            decimal nCgst = ParseDecimal(GetField(aFields, oColumns, "CGST"));
            decimal nSgst = ParseDecimal(GetField(aFields, oColumns, "SGST"));
            decimal nCess = ParseDecimal(GetField(aFields, oColumns, "CESS"));
            if (nInvoice == 0) nInvoice = nTaxable + nIgst + nCgst + nSgst + nCess;

            string sDocNo = Gstr1Parser.NormalizeDocNo(sDocNoRaw);
            if (string.IsNullOrWhiteSpace(sDocNo))
            {
                sDocNo = Gstr1Parser.NormalizeDocNo(
                    $"{(string.IsNullOrWhiteSpace(sGstin) ? "NOGSTIN" : sGstin)}-{dDocDate:yyyyMMdd}-{nInvoice:0.00}");
            }

            var oDoc = new ReconGstDoc
            {
                ReturnType = "PURCHASE",
                Section = "PURCHASE_REGISTER",
                DocType = sDocType,
                OurGstin = sOurGstin ?? "",
                ReturnPeriod = sReturnPeriod ?? "",
                CounterpartyGstin = sGstin,
                CounterpartyName = sName,
                DocNo = sDocNo,
                DocNoRaw = string.IsNullOrWhiteSpace(sDocNoRaw) ? sDocNo : sDocNoRaw.Trim(),
                DocDate = dDocDate,
                PlaceOfSupply = NullIfEmpty(GetField(aFields, oColumns, "POS")),
                ReverseCharge = ParseBool(GetField(aFields, oColumns, "RCM")),
                TaxableValue = nTaxable,
                Igst = nIgst,
                Cgst = nCgst,
                Sgst = nSgst,
                Cess = nCess,
                InvoiceValue = nInvoice,
            };
            return oDoc;
        }

        private static Dictionary<string, int> BuildColumnMap(List<string> aHeader)
        {
            var oMap = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            for (int i = 0; i < aHeader.Count; i++)
            {
                string sKey = MapHeader(aHeader[i]);
                if (!string.IsNullOrWhiteSpace(sKey) && !oMap.ContainsKey(sKey))
                    oMap[sKey] = i;
            }
            return oMap;
        }

        private static string MapHeader(string sHeader)
        {
            switch (sHeader)
            {
                case "INVOICENO":
                case "INVOICENUMBER":
                case "INVOICE":
                case "BILLNO":
                case "BILLNUMBER":
                case "DOCNO":
                case "DOCUMENTNO":
                case "INUM":
                case "VOUCHERNO":
                    return "DOCNO";
                case "INVOICEDATE":
                case "BILLDATE":
                case "DOCDATE":
                case "DATE":
                case "VOUCHERDATE":
                    return "DATE";
                case "GSTIN":
                case "SUPPLIERGSTIN":
                case "VENDORGSTIN":
                case "PARTYGSTIN":
                case "COUNTERPARTYGSTIN":
                case "GSTNO":
                case "GSTINNO":
                    return "GSTIN";
                case "SUPPLIERNAME":
                case "VENDORNAME":
                case "PARTYNAME":
                case "TRADENAME":
                case "LEGALNAME":
                case "NAME":
                    return "NAME";
                case "TAXABLEVALUE":
                case "TAXABLEAMOUNT":
                case "TAXABLE":
                case "ASSESSABLEVALUE":
                case "NETAMOUNT":
                    return "TAXABLE";
                case "IGST":
                case "IGSTAMOUNT":
                    return "IGST";
                case "CGST":
                case "CGSTAMOUNT":
                    return "CGST";
                case "SGST":
                case "SGSTAMOUNT":
                case "UTGST":
                    return "SGST";
                case "CESS":
                case "CESSAMOUNT":
                    return "CESS";
                case "INVOICEVALUE":
                case "INVOICEAMOUNT":
                case "TOTALVALUE":
                case "TOTAL":
                case "GROSSAMOUNT":
                case "BILLAMOUNT":
                    return "INVOICE";
                case "DOCTYPE":
                case "TYPE":
                case "INVOICETYPE":
                case "VOUCHERTYPE":
                    return "DOCTYPE";
                case "PLACEOFSUPPLY":
                case "POS":
                case "STATE":
                    return "POS";
                case "REVERSECHARGE":
                case "RCM":
                    return "RCM";
                default:
                    return "";
            }
        }

        private static string NormaliseHeader(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return "";
            return Regex.Replace(sValue.Trim().ToUpperInvariant(), @"[^A-Z0-9]", "");
        }

        private static char DetectDelimiter(string[] aLines)
        {
            foreach (string sLine in aLines)
            {
                if (string.IsNullOrWhiteSpace(sLine)) continue;
                if (sLine.Contains('\t')) return '\t';
                if (sLine.Contains(';') && !sLine.Contains(',')) return ';';
                return ',';
            }
            return ',';
        }

        private static string[] SplitLine(string sLine, char cDelimiter)
        {
            var aValues = new List<string>();
            var oValue = new StringBuilder();
            bool bQuoted = false;
            for (int i = 0; i < sLine.Length; i++)
            {
                char c = sLine[i];
                if (c == '"')
                {
                    if (bQuoted && i + 1 < sLine.Length && sLine[i + 1] == '"')
                    {
                        oValue.Append('"');
                        i++;
                    }
                    else
                    {
                        bQuoted = !bQuoted;
                    }
                    continue;
                }
                if (c == cDelimiter && !bQuoted)
                {
                    aValues.Add(oValue.ToString().Trim());
                    oValue.Clear();
                    continue;
                }
                oValue.Append(c);
            }
            aValues.Add(oValue.ToString().Trim());
            return aValues.ToArray();
        }

        private static string GetField(string[] aFields, Dictionary<string, int> oColumns, params string[] aNames)
        {
            foreach (string sName in aNames)
            {
                if (oColumns.TryGetValue(sName, out int nIndex) && nIndex < aFields.Length)
                    return aFields[nIndex] ?? "";
            }
            return "";
        }

        private static decimal ParseDecimal(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return 0;
            string sClean = sValue.Trim().Replace("₹", "").Replace("Rs.", "", StringComparison.OrdinalIgnoreCase)
                .Replace(",", "").Replace(" ", "");
            if (sClean.StartsWith("(") && sClean.EndsWith(")"))
                sClean = "-" + sClean.Substring(1, sClean.Length - 2);
            return decimal.TryParse(sClean, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal nValue)
                ? nValue : 0;
        }

        private static DateTime? ParseDate(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return null;
            string sClean = sValue.Trim();
            if (DateTime.TryParseExact(sClean, DateFormats, CultureInfo.InvariantCulture,
                DateTimeStyles.None, out DateTime dValue))
                return dValue;
            if (DateTime.TryParse(sClean, CultureInfo.InvariantCulture, DateTimeStyles.None, out dValue))
                return dValue;
            if (double.TryParse(sClean, NumberStyles.Any, CultureInfo.InvariantCulture, out double nOaDate))
                return DateTime.FromOADate(nOaDate);
            return null;
        }

        private static bool ParseBool(string sValue)
        {
            if (string.IsNullOrWhiteSpace(sValue)) return false;
            string sClean = sValue.Trim().ToUpperInvariant();
            return sClean == "Y" || sClean == "YES" || sClean == "TRUE" || sClean == "1" || sClean == "RCM";
        }

        private static string NormaliseDocType(string sValue)
        {
            string sClean = (sValue ?? "").Trim().ToUpperInvariant();
            if (sClean.Contains("CREDIT") || sClean == "CR" || sClean == "CRN") return "CRN";
            if (sClean.Contains("DEBIT") || sClean == "DR" || sClean == "DBN") return "DBN";
            return "INV";
        }

        private static string? NullIfEmpty(string sValue)
        {
            return string.IsNullOrWhiteSpace(sValue) ? null : sValue.Trim();
        }
    }
}
