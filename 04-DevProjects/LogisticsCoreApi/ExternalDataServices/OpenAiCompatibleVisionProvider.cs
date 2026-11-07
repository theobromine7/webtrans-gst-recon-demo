using System;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Any OpenAI-compatible chat/completions vision endpoint: Zhipu GLM-4V, Alibaba
    /// Qwen-VL, OpenRouter, OpenAI itself, and a self-hosted Ollama server (which exposes
    /// the same /v1/chat/completions shape). One class serves them all - the factory just
    /// points it at a different config section (Vision:OpenAi or Vision:Ollama).
    ///
    /// Ollama needs no API key; when <c>lRequireKey</c> is false the Authorization header
    /// is omitted if no key is set, and the provider still counts as configured.
    /// </summary>
    public sealed class OpenAiCompatibleVisionProvider : IVisionProvider
    {
        private readonly IConfiguration oConfiguration;
        private readonly string sSection;
        private readonly bool lRequireKey;

        public OpenAiCompatibleVisionProvider(IConfiguration oConfig, string sConfigSection, bool lKeyRequired, string sName)
        {
            oConfiguration = oConfig;
            sSection = sConfigSection;
            lRequireKey = lKeyRequired;
            Name = sName;
        }

        public string Name { get; }

        private string apiUrl() => VisionConfig.ReadOne(oConfiguration, sSection + ":ApiUrl");
        private string apiKey() => VisionConfig.ReadOne(oConfiguration, sSection + ":ApiKey");

        public bool IsConfigured()
        {
            if (string.IsNullOrWhiteSpace(apiUrl())) { return false; }
            return !lRequireKey || !string.IsNullOrWhiteSpace(apiKey());
        }

        public async Task<VisionResult> ExtractAsync(string sImageBase64, bool lGapFill)
        {
            string sApiUrl = apiUrl();
            if (string.IsNullOrEmpty(sApiUrl))
            {
                throw new InvalidOperationException(sSection + ":ApiUrl is not configured on the server.");
            }
            string sApiKey = apiKey();
            if (lRequireKey && string.IsNullOrEmpty(sApiKey))
            {
                throw new InvalidOperationException(sSection + ":ApiKey is not configured on the server.");
            }

            string sModel = VisionConfig.ReadOne(oConfiguration, sSection + ":Model");
            if (string.IsNullOrEmpty(sModel))
            {
                throw new InvalidOperationException(sSection + ":Model is not configured on the server.");
            }
            int nMaxTokens = VisionConfig.ReadIntOne(oConfiguration, sSection + ":MaxTokens", 4096);
            int nTimeoutSeconds = VisionConfig.ReadIntOne(oConfiguration, sSection + ":TimeoutSeconds", 60);

            object oRequestBody = new
            {
                model = sModel,
                max_tokens = nMaxTokens,
                messages = new object[]
                {
                    new { role = "system", content = VisionPrompt.BuildSystemPrompt() },
                    new
                    {
                        role = "user",
                        content = new object[]
                        {
                            new { type = "text", text = VisionPrompt.BuildUserPrompt(lGapFill) },
                            new { type = "image_url", image_url = new { url = VisionPrompt.ToDataUrl(sImageBase64) } },
                        },
                    },
                },
            };

            string sJsonBody = JsonConvert.SerializeObject(oRequestBody);

            using var oClient = new HttpClient { Timeout = TimeSpan.FromSeconds(nTimeoutSeconds) };

            // Free / shared vision endpoints (Gemini especially) intermittently return 503
            // "model is experiencing high demand"; a couple of quick retries turn most of
            // those transient failures into a success. The request is rebuilt each attempt
            // because an HttpRequestMessage can only be sent once.
            const int nMaxAttempts = 3;
            for (int nAttempt = 1; ; nAttempt++)
            {
                using var oRequest = new HttpRequestMessage(HttpMethod.Post, sApiUrl);
                if (!string.IsNullOrEmpty(sApiKey))
                {
                    oRequest.Headers.Authorization = new AuthenticationHeaderValue("Bearer", sApiKey);
                }
                oRequest.Content = new StringContent(sJsonBody, Encoding.UTF8, "application/json");

                HttpResponseMessage oResponse = await oClient.SendAsync(oRequest);
                string sResponseBody = await oResponse.Content.ReadAsStringAsync();

                if (oResponse.IsSuccessStatusCode)
                {
                    return VisionPrompt.ParseModelText(extractText(sResponseBody));
                }

                int nCode = (int)oResponse.StatusCode;
                bool lTransient = nCode == 429 || nCode == 500 || nCode == 502 || nCode == 503 || nCode == 504 || nCode == 529;
                if (lTransient && nAttempt < nMaxAttempts)
                {
                    await Task.Delay(TimeSpan.FromMilliseconds(900 * nAttempt));
                    continue;
                }

                ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                    Name + " API error " + nCode + " (attempt " + nAttempt + "): " + VisionConfig.Truncate(sResponseBody, 500));
                throw new InvalidOperationException(
                    "The document reader (" + Name + ") returned an error (" + nCode + ")."
                    + (lTransient ? " It is busy right now - please scan again." : ""));
            }
        }

        /// <summary>Pulls the assistant text out of an OpenAI-style chat/completions response.
        /// content is normally a string; some gateways return it as an array of parts.</summary>
        private static string extractText(string sResponseBody)
        {
            JObject oRoot = JObject.Parse(sResponseBody);
            JToken? oMessage = oRoot["choices"]?.FirstOrDefault()?["message"];
            JToken? oContent = oMessage?["content"];
            if (oContent == null || oContent.Type == JTokenType.Null) { return ""; }

            if (oContent.Type == JTokenType.Array)
            {
                StringBuilder oText = new StringBuilder();
                foreach (JToken oPart in (JArray)oContent)
                {
                    JToken? oInner = oPart["text"] ?? oPart["content"];
                    if (oInner != null && oInner.Type != JTokenType.Null) { oText.Append(oInner.ToString()); }
                }
                return oText.ToString();
            }

            return oContent.ToString();
        }
    }
}
