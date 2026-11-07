using System;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Anthropic Claude Messages API provider. Raw HttpClient on purpose: every external
    /// integration in this API is hand-rolled HTTP on .NET 6 and there is no Anthropic SDK
    /// in the build. Config under Vision:Claude:* (falls back to the legacy ClaudeVision:*
    /// keys so an existing deployment keeps working).
    /// </summary>
    public sealed class ClaudeVisionProvider : IVisionProvider
    {
        private readonly IConfiguration oConfiguration;

        public ClaudeVisionProvider(IConfiguration oConfig) { oConfiguration = oConfig; }

        public string Name => "Claude";

        public bool IsConfigured() => !string.IsNullOrWhiteSpace(apiKey());

        private string apiKey() => VisionConfig.Read(oConfiguration, "Vision:Claude:ApiKey", "ClaudeVision:ApiKey");

        public async Task<VisionResult> ExtractAsync(string sImageBase64, bool lGapFill)
        {
            string sApiKey = apiKey();
            if (string.IsNullOrEmpty(sApiKey))
            {
                throw new InvalidOperationException(
                    "Vision:Claude:ApiKey is not configured on the server. Set it in appsettings.json.");
            }

            string sApiUrl = VisionConfig.Read(oConfiguration, "Vision:Claude:ApiUrl", "ClaudeVision:ApiUrl", "https://api.anthropic.com/v1/messages");
            string sVersion = VisionConfig.Read(oConfiguration, "Vision:Claude:AnthropicVersion", "ClaudeVision:AnthropicVersion", "2023-06-01");
            string sModel = VisionConfig.Read(oConfiguration, "Vision:Claude:Model", "ClaudeVision:Model", "claude-opus-5-5");
            int nMaxTokens = VisionConfig.ReadInt(oConfiguration, "Vision:Claude:MaxTokens", "ClaudeVision:MaxTokens", 4096);
            int nTimeoutSeconds = VisionConfig.ReadInt(oConfiguration, "Vision:Claude:TimeoutSeconds", "ClaudeVision:TimeoutSeconds", 60);

            (string sMediaType, string sData) = VisionPrompt.SplitImage(sImageBase64);

            object oRequestBody = new
            {
                model = sModel,
                max_tokens = nMaxTokens,
                system = VisionPrompt.BuildSystemPrompt(),
                messages = new[]
                {
                    new
                    {
                        role = "user",
                        content = new object[]
                        {
                            new { type = "image", source = new { type = "base64", media_type = sMediaType, data = sData } },
                            new { type = "text", text = VisionPrompt.BuildUserPrompt(lGapFill) },
                        },
                    },
                },
            };

            string sJsonBody = JsonConvert.SerializeObject(oRequestBody);

            using var oClient = new HttpClient { Timeout = TimeSpan.FromSeconds(nTimeoutSeconds) };
            using var oRequest = new HttpRequestMessage(HttpMethod.Post, sApiUrl);
            oRequest.Headers.TryAddWithoutValidation("x-api-key", sApiKey);
            oRequest.Headers.TryAddWithoutValidation("anthropic-version", sVersion);
            oRequest.Content = new StringContent(sJsonBody, Encoding.UTF8, "application/json");

            HttpResponseMessage oResponse = await oClient.SendAsync(oRequest);
            string sResponseBody = await oResponse.Content.ReadAsStringAsync();

            if (!oResponse.IsSuccessStatusCode)
            {
                ApiLogService.writeApiLog(LogType.Debug, "ClaudeVisionProvider",
                    "Claude API error " + (int)oResponse.StatusCode + ": " + VisionConfig.Truncate(sResponseBody, 500));
                throw new InvalidOperationException(
                    "The document reader (Claude) returned an error (" + (int)oResponse.StatusCode + ").");
            }

            return VisionPrompt.ParseModelText(extractText(sResponseBody));
        }

        /// <summary>Concatenates the text blocks of a Messages response (skipping thinking),
        /// and rejects an explicit refusal stop reason.</summary>
        private static string extractText(string sResponseBody)
        {
            JObject oRoot = JObject.Parse(sResponseBody);
            if (oRoot["stop_reason"]?.ToString() == "refusal")
            {
                throw new InvalidOperationException("The document reader declined to process this image.");
            }

            StringBuilder oText = new StringBuilder();
            foreach (JToken oBlock in oRoot["content"] as JArray ?? new JArray())
            {
                if (oBlock["type"]?.ToString() == "text")
                {
                    oText.Append(oBlock["text"]?.ToString());
                }
            }
            return oText.ToString();
        }
    }
}
