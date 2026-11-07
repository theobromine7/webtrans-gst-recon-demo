using System.Collections.Generic;
using System.Threading.Tasks;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>One extracted field: the value the model read (null if absent) and how sure it is.</summary>
    public sealed class VisionField
    {
        public string? Value { get; set; }
        public double Confidence { get; set; }
    }

    /// <summary>The head + item fields a vision model read off a document. Provider-neutral.</summary>
    public sealed class VisionResult
    {
        public Dictionary<string, VisionField> Head { get; } = new Dictionary<string, VisionField>();
        public List<Dictionary<string, VisionField>> Items { get; } = new List<Dictionary<string, VisionField>>();
    }

    /// <summary>
    /// A document-reading model behind the AI Scan-to-Create CN flow. Implementations
    /// wrap a specific API (Anthropic Claude, any OpenAI-compatible endpoint such as
    /// Zhipu GLM / Alibaba Qwen / OpenRouter, or a self-hosted Ollama server). They all
    /// take the same image + gap-fill request and return the same <see cref="VisionResult"/>,
    /// so the provider can be switched entirely from configuration (Vision:Provider) with
    /// no change to the extraction/merge logic in CnScanExtractionService.
    ///
    /// The API key is read from configuration server-side and never leaves the process -
    /// the phone only ever sends the image.
    /// </summary>
    public interface IVisionProvider
    {
        /// <summary>Short name for logs / error messages (e.g. "Claude", "GLM-4V-Flash").</summary>
        string Name { get; }

        /// <summary>True when this provider has everything it needs (key / url) to run.</summary>
        bool IsConfigured();

        /// <param name="sImageBase64">Base64 image data, with or without a data: URL prefix.</param>
        /// <param name="lGapFill">True when an E-Way Bill already supplied the authoritative
        ///   fields, so only the hand-entered extras are requested.</param>
        Task<VisionResult> ExtractAsync(string sImageBase64, bool lGapFill);
    }
}
