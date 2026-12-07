using System;
using System.Globalization;
using System.Text.RegularExpressions;

namespace LogisticsCoreApi.DataServices.Reconciliation.ReconParsers
{
    /// <summary>
    /// Normalises free-text legacy book data. Purchase invoice numbers and
    /// bill dates live in TBL_VMASTER.vch_remarks, not in a column, so they
    /// have to be recovered before GSTR-2B matching can use them.
    /// </summary>
    public static class LegacyBookNormalizer
    {
        private static readonly Regex BillNoPattern = new Regex(
            @"\bBILL\s*NO\.?\s*[-:.]?\s*(.+?)(?=\s*,|\s+(?:DT|DTD|DATE|AMT|AMOUNT|PER|VEH|FOR|TOWARDS|REMARK|BN|TOTAL|BASIC|TAXABLE)\b|$)",
            RegexOptions.IgnoreCase | RegexOptions.CultureInvariant | RegexOptions.Singleline);

        private static readonly Regex InvNoPattern = new Regex(
            @"\bINV\.?\s*NO\.?\s*[-:.]?\s*(.+?)(?=\s*,|\s+(?:DT|DTD|DATE|AMT|AMOUNT|PER|VEH|FOR|TOWARDS|REMARK|BN|TOTAL|BASIC|TAXABLE)\b|$)",
            RegexOptions.IgnoreCase | RegexOptions.CultureInvariant | RegexOptions.Singleline);

        private static readonly Regex BillDatePattern = new Regex(
            @"\b(?:DTD|DT|DATE)\.?\s*[-:.]?\s*(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})",
            RegexOptions.IgnoreCase | RegexOptions.CultureInvariant);

        private static readonly Regex GstinPattern = new Regex(
            @"^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z]$",
            RegexOptions.CultureInvariant);

        /// <summary>
        /// Extract the supplier bill number and bill date from a purchase
        /// voucher's remarks. Returns an empty bill number when none is found.
        /// </summary>
        public static (string BillNo, DateTime? BillDate) ParsePurchaseRemarks(string? sRemarks)
        {
            string sText = Regex.Replace(sRemarks ?? "", @"\s+", " ").Trim();
            string sBillNo = "";

            Match oBill = BillNoPattern.Match(sText);
            if (oBill.Success)
                sBillNo = CleanDocNo(oBill.Groups[1].Value);

            if (string.IsNullOrWhiteSpace(sBillNo))
            {
                Match oInv = InvNoPattern.Match(sText);
                if (oInv.Success)
                    sBillNo = CleanDocNo(oInv.Groups[1].Value);
            }

            DateTime? dBillDate = null;
            Match oDate = BillDatePattern.Match(sText);
            if (oDate.Success)
                dBillDate = TryParseDayFirstDate(oDate.Groups[1].Value);

            return (Gstr1Parser.NormalizeDocNo(sBillNo), dBillDate);
        }

        /// <summary>
        /// Uppercase and strip separators, then validate the 15-character GSTIN
        /// shape. Invalid values return an empty string so the matcher never
        /// compares dirty identifiers.
        /// </summary>
        public static string NormalizeGstin(string? sGstin)
        {
            if (string.IsNullOrWhiteSpace(sGstin)) return "";
            string sValue = "";
            foreach (char c in sGstin.Trim().ToUpperInvariant())
            {
                if (char.IsLetterOrDigit(c)) sValue += c;
            }
            return GstinPattern.IsMatch(sValue) ? sValue : "";
        }

        private static string CleanDocNo(string sValue)
        {
            string sClean = (sValue ?? "").Trim();
            sClean = sClean.Trim('.', '-', '_', '/', ':', ' ');
            sClean = Regex.Replace(sClean, @"^(?:INV|INVOICE|BILL|NO)\s+", "", RegexOptions.IgnoreCase).Trim();
            if (sClean.Length > 50) sClean = sClean.Substring(0, 50);
            if (IsGenericToken(sClean)) return "";
            return sClean;
        }

        private static bool IsGenericToken(string sValue)
        {
            string sUpper = (sValue ?? "").Trim().ToUpperInvariant();
            if (sUpper.Length < 2) return true;
            switch (sUpper)
            {
                case "INV":
                case "INVOICE":
                case "BILL":
                case "NO":
                case "DT":
                case "DTD":
                case "DATE":
                case "AMT":
                case "AMOUNT":
                case "PER":
                case "VEH":
                case "REMARK":
                case "BN":
                case "GST":
                case "GSTIN":
                    return true;
            }
            return Regex.IsMatch(sUpper, @"^\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4}$");
        }

        private static DateTime? TryParseDayFirstDate(string sValue)
        {
            string[] aParts = (sValue ?? "").Split('/', '-');
            if (aParts.Length != 3) return null;

            if (!int.TryParse(aParts[0], NumberStyles.Integer, CultureInfo.InvariantCulture, out int nDay)) return null;
            if (!int.TryParse(aParts[1], NumberStyles.Integer, CultureInfo.InvariantCulture, out int nMonth)) return null;
            if (!int.TryParse(aParts[2], NumberStyles.Integer, CultureInfo.InvariantCulture, out int nYear)) return null;

            if (nYear < 100) nYear += 2000;
            try
            {
                return new DateTime(nYear, nMonth, nDay);
            }
            catch
            {
                return null;
            }
        }
    }
}
