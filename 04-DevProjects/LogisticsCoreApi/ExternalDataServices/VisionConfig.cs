using Microsoft.Extensions.Configuration;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>Small config readers shared by the vision providers.</summary>
    public static class VisionConfig
    {
        /// <summary>First non-empty of the primary key, then the legacy key, then the fallback.</summary>
        public static string Read(IConfiguration? oConfig, string sPrimary, string sLegacy, string sFallback = "")
        {
            string? sValue = oConfig?[sPrimary];
            if (string.IsNullOrWhiteSpace(sValue)) { sValue = oConfig?[sLegacy]; }
            return string.IsNullOrWhiteSpace(sValue) ? sFallback : sValue!.Trim();
        }

        /// <summary>A single config key, or the fallback.</summary>
        public static string ReadOne(IConfiguration? oConfig, string sKey, string sFallback = "")
        {
            string? sValue = oConfig?[sKey];
            return string.IsNullOrWhiteSpace(sValue) ? sFallback : sValue!.Trim();
        }

        public static int ReadInt(IConfiguration? oConfig, string sPrimary, string sLegacy, int nFallback)
        {
            return int.TryParse(Read(oConfig, sPrimary, sLegacy, ""), out int nValue) && nValue > 0 ? nValue : nFallback;
        }

        public static int ReadIntOne(IConfiguration? oConfig, string sKey, int nFallback)
        {
            return int.TryParse(ReadOne(oConfig, sKey, ""), out int nValue) && nValue > 0 ? nValue : nFallback;
        }

        public static string Truncate(string sValue, int nMax)
        {
            if (string.IsNullOrEmpty(sValue) || sValue.Length <= nMax) { return sValue ?? ""; }
            return sValue.Substring(0, nMax) + "...";
        }
    }
}
