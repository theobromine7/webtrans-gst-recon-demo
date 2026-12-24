using System;
using System.Collections.Generic;

namespace LogisticsCoreApi.DataServices.Reconciliation.Providers
{
    /// <summary>
    /// Safe description of the configured GST API provider. The default
    /// implementation reports "not configured"; no endpoint, credential or
    /// capability is invented until an approved GSP/ASP is connected.
    /// </summary>
    public sealed class GstProviderStatus
    {
        public string ProviderName { get; set; } = "Not configured";
        public bool IsConfigured { get; set; }
        public bool IsConnected { get; set; }
        public List<string> Capabilities { get; set; } = new List<string>();
        public string Message { get; set; } = "No GST API provider is configured. Download the return JSON from the GST portal and upload it here.";
    }

    public sealed class GstProviderStatementRequest
    {
        public int CompanyRowId { get; set; }
        public string Gstin { get; set; } = "";
        public string ReturnType { get; set; } = "";
        public string ReturnPeriod { get; set; } = "";
    }

    public sealed class GstProviderStatementResult
    {
        public bool Success { get; set; }
        public string FileName { get; set; } = "";
        public string FileContent { get; set; } = "";
        public string Message { get; set; } = "";
        public string ProviderReference { get; set; } = "";
    }

    /// <summary>
    /// Adapter seam for a future approved GSP/ASP provider. A provider
    /// implementation owns its own authentication, encryption, endpoint and
    /// capability checks. Reconciliation code only talks to this interface.
    /// </summary>
    public interface IGstApiProvider
    {
        GstProviderStatus GetStatus();
        bool Supports(string sReturnType);
        GstProviderStatementResult FetchStatement(GstProviderStatementRequest oRequest);
    }

    /// <summary>
    /// Default provider used until an approved GST API provider is bought and
    /// registered. It never calls an external URL and never reports a fake
    /// connection or filing status.
    /// </summary>
    public sealed class NotConfiguredGstApiProvider : IGstApiProvider
    {
        public GstProviderStatus GetStatus()
        {
            return new GstProviderStatus
            {
                ProviderName = "Not configured",
                IsConfigured = false,
                IsConnected = false,
                Capabilities = new List<string>(),
                Message = "No GST API provider is configured. Download the return JSON from the GST portal and upload it here."
            };
        }

        public bool Supports(string sReturnType) => false;

        public GstProviderStatementResult FetchStatement(GstProviderStatementRequest oRequest)
        {
            return new GstProviderStatementResult
            {
                Success = false,
                Message = "No GST API provider is configured. Upload the portal JSON file instead."
            };
        }
    }

    /// <summary>
    /// Single registration point for the future provider adapter. Call
    /// Register(...) once at application start-up after the approved provider
    /// is implemented and configured.
    /// </summary>
    public static class GstApiProviderRegistry
    {
        private static readonly object oSync = new object();
        private static IGstApiProvider oCurrent = new NotConfiguredGstApiProvider();

        public static IGstApiProvider Current
        {
            get { lock (oSync) return oCurrent; }
        }

        public static void Register(IGstApiProvider oProvider)
        {
            lock (oSync)
            {
                oCurrent = oProvider ?? new NotConfiguredGstApiProvider();
            }
        }

        public static GstProviderStatus GetStatus()
        {
            return Current.GetStatus();
        }
    }
}
