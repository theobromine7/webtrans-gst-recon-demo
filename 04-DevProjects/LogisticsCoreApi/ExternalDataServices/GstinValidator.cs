using System;
using System.Text.RegularExpressions;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Format and checksum validation for a GSTIN, used before any party-master
    /// lookup on the AI Scan-to-Create CN path. A model can read a plausible-looking
    /// 15-character string off a blurry invoice that is not a real GSTIN; checking
    /// the structure and the GSTN check digit here stops a wrong number reaching the
    /// duplicate-check SPs or the saved CN (a tax document - a wrong GSTIN is costly).
    ///
    /// This does not prove the GSTIN is registered or active - only that it is
    /// well-formed. "URP" (unregistered person) is treated as a valid absence, as the
    /// E-Way Bill flow already does.
    /// </summary>
    public static class GstinValidator
    {
        // 2-digit state code, 10-char PAN (AAAAA9999A), 1 entity code, 'Z', 1 checksum char.
        private static readonly Regex oGstinPattern =
            new Regex("^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$",
                RegexOptions.Compiled);

        private const string sCodePoints = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";

        /// <summary>True when the GSTIN is blank or the unregistered marker "URP".</summary>
        public static bool IsUnregistered(string? sGstin)
        {
            string sValue = (sGstin ?? "").Trim();
            return sValue.Length == 0 || string.Equals(sValue, "URP", StringComparison.OrdinalIgnoreCase);
        }

        /// <summary>
        /// True when the GSTIN is the right shape and its 15th character matches the
        /// GSTN check digit computed over the first 14. Blank / "URP" return false
        /// here (they are "no GSTIN", not "a valid GSTIN") - callers decide whether an
        /// absent GSTIN is acceptable via <see cref="IsUnregistered"/>.
        /// </summary>
        public static bool IsValid(string? sGstin)
        {
            string sValue = (sGstin ?? "").Trim().ToUpperInvariant();
            if (!oGstinPattern.IsMatch(sValue)) { return false; }
            return sValue[14] == computeCheckDigit(sValue);
        }

        /// <summary>
        /// The GSTN check digit: a base-36 Luhn-style scheme over the first 14
        /// characters, read right to left with the multiplier alternating 2, 1, 2 ...
        /// </summary>
        private static char computeCheckDigit(string sGstin)
        {
            int nMod = sCodePoints.Length; // 36
            int nFactor = 2;
            int nSum = 0;

            for (int nIndex = 13; nIndex >= 0; nIndex--)
            {
                int nCodePoint = sCodePoints.IndexOf(sGstin[nIndex]);
                int nDigit = nFactor * nCodePoint;
                nFactor = (nFactor == 2) ? 1 : 2;
                nDigit = (nDigit / nMod) + (nDigit % nMod);
                nSum += nDigit;
            }

            int nCheckCodePoint = (nMod - (nSum % nMod)) % nMod;
            return sCodePoints[nCheckCodePoint];
        }
    }
}
