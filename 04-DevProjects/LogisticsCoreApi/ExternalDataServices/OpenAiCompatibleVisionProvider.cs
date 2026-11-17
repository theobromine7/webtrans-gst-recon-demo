using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading;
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
            // TimeoutSeconds is the budget for the WHOLE read (all attempts together);
            // AttemptTimeoutSeconds caps one call, so a stalled request is abandoned and
            // retried on the next model instead of hanging the operator for a full minute.
            int nTimeoutSeconds = VisionConfig.ReadIntOne(oConfiguration, sSection + ":TimeoutSeconds", 60);
            int nAttemptSeconds = VisionConfig.ReadIntOne(oConfiguration, sSection + ":AttemptTimeoutSeconds", 25);
            // JsonMode asks the endpoint to guarantee a JSON object (response_format). Off by
            // default because not every OpenAI-compatible gateway accepts the field.
            bool lJsonMode = string.Equals(VisionConfig.ReadOne(oConfiguration, sSection + ":JsonMode"), "true", StringComparison.OrdinalIgnoreCase);

            // Free / shared vision endpoints (Gemini especially) intermittently return 503
            // "model is experiencing high demand". That is per-model capacity, so instead of
            // waiting and asking the same busy model again, the next attempt goes straight to
            // the next model in FallbackModels (comma-separated); the primary Model is always
            // tried first. With no fallbacks configured it retries the primary with a backoff.
            List<string> aModels = new List<string> { sModel };
            foreach (string sFallback in VisionConfig.ReadOne(oConfiguration, sSection + ":FallbackModels")
                         .Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries))
            {
                string sTrimmed = sFallback.Trim();
                if (sTrimmed.Length > 0 && !aModels.Contains(sTrimmed, StringComparer.OrdinalIgnoreCase)) { aModels.Add(sTrimmed); }
            }
            int nMaxAttempts = Math.Max(3, aModels.Count);

            string sSystemPrompt = VisionPrompt.BuildSystemPrompt();
            string sUserPrompt = VisionPrompt.BuildUserPrompt(lGapFill);
            string sImageUrl = VisionPrompt.ToDataUrl(sImageBase64);

            using var oClient = new HttpClient { Timeout = System.Threading.Timeout.InfiniteTimeSpan };
            Stopwatch oBudget = Stopwatch.StartNew();
            string sLastFailure = "";
            bool lLastTransient = false;

            for (int nAttempt = 1; nAttempt <= nMaxAttempts; nAttempt++)
            {
                string sAttemptModel = aModels[(nAttempt - 1) % aModels.Count];
                double nRemaining = nTimeoutSeconds - oBudget.Elapsed.TotalSeconds;
                if (nRemaining < 3) { break; }

                JObject oRequestBody = new JObject
                {
                    ["model"] = sAttemptModel,
                    ["max_tokens"] = nMaxTokens,
                    ["messages"] = JArray.FromObject(new object[]
                    {
                        new { role = "system", content = sSystemPrompt },
                        new
                        {
                            role = "user",
                            content = new object[]
                            {
                                new { type = "text", text = sUserPrompt },
                                new { type = "image_url", image_url = new { url = sImageUrl } },
                            },
                        },
                    }),
                };
                if (lJsonMode) { oRequestBody["response_format"] = new JObject { ["type"] = "json_object" }; }

                // An HttpRequestMessage can only be sent once, so it is rebuilt each attempt.
                using var oRequest = new HttpRequestMessage(HttpMethod.Post, sApiUrl);
                if (!string.IsNullOrEmpty(sApiKey))
                {
                    oRequest.Headers.Authorization = new AuthenticationHeaderValue("Bearer", sApiKey);
                }
                oRequest.Content = new StringContent(oRequestBody.ToString(Formatting.None), Encoding.UTF8, "application/json");

                using var oCts = new CancellationTokenSource(TimeSpan.FromSeconds(Math.Min(nAttemptSeconds, nRemaining)));
                int nCode;
                string sResponseBody;
                try
                {
                    HttpResponseMessage oResponse = await oClient.SendAsync(oRequest, oCts.Token);
                    sResponseBody = await oResponse.Content.ReadAsStringAsync(oCts.Token);
                    nCode = (int)oResponse.StatusCode;
                    if (oResponse.IsSuccessStatusCode)
                    {
                        if (nAttempt > 1)
                        {
                            ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                                Name + " read OK on attempt " + nAttempt + " using " + sAttemptModel + " after: " + sLastFailure);
                        }
                        return VisionPrompt.ParseModelText(extractText(sResponseBody));
                    }
                }
                catch (Exception oEx) when (oEx is OperationCanceledException || oEx is HttpRequestException)
                {
                    // Attempt timed out or the connection dropped - treat as transient.
                    sLastFailure = sAttemptModel + ": " + (oEx is OperationCanceledException ? "timed out" : oEx.Message);
                    lLastTransient = true;
                    continue;
                }

                bool lTransient = nCode == 429 || nCode == 500 || nCode == 502 || nCode == 503 || nCode == 504 || nCode == 529;
                sLastFailure = sAttemptModel + ": HTTP " + nCode;
                lLastTransient = lTransient;
                ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                    Name + " API error " + nCode + " on " + sAttemptModel + " (attempt " + nAttempt + "): "
                    + VisionConfig.Truncate(sResponseBody, 500));

                if (!lTransient) { break; }
                // A different model next: go almost immediately. Same model again: back off.
                bool lSwitching = aModels.Count > 1;
                await Task.Delay(TimeSpan.FromMilliseconds(lSwitching ? 250 : 900 * nAttempt));
            }

            ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                Name + " gave up after " + oBudget.Elapsed.TotalSeconds.ToString("0.0") + "s; last: " + sLastFailure);
            throw new InvalidOperationException(
                "The document reader (" + Name + ") could not read the document (" + sLastFailure + ")."
                + (lLastTransient ? " It is busy right now - please scan again." : ""));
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
