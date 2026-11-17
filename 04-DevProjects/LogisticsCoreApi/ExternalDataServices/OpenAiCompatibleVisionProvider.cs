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
            // Every model once, then one more go at the primary.
            int nMaxAttempts = Math.Max(3, aModels.Count + 1);

            // Hedging: if the model being asked has not answered within HedgeAfterSeconds, the
            // next model is asked IN PARALLEL and whichever returns a readable result first
            // wins (the others are cancelled). On a congested free tier one stalled model no
            // longer holds the operator for the full attempt timeout. 0 disables hedging.
            int nHedgeSeconds = VisionConfig.ReadIntOne(oConfiguration, sSection + ":HedgeAfterSeconds", 8);
            const int nMaxInFlight = 2;

            string sSystemPrompt = VisionPrompt.BuildSystemPrompt();
            string sUserPrompt = VisionPrompt.BuildUserPrompt(lGapFill);
            string sImageUrl = VisionPrompt.ToDataUrl(sImageBase64);

            using var oClient = new HttpClient { Timeout = System.Threading.Timeout.InfiniteTimeSpan };
            Stopwatch oBudget = Stopwatch.StartNew();
            List<string> aFailures = new List<string>();
            bool lLastTransient = false;
            int nStarted = 0;
            var aRunning = new List<(Task<AttemptOutcome> Task, CancellationTokenSource Cts, string Model)>();

            void startNext()
            {
                double nRemaining = nTimeoutSeconds - oBudget.Elapsed.TotalSeconds;
                if (nStarted >= nMaxAttempts || nRemaining < 3) { return; }
                string sAttemptModel = aModels[nStarted % aModels.Count];
                nStarted++;
                var oCts = new CancellationTokenSource(TimeSpan.FromSeconds(Math.Min(nAttemptSeconds, nRemaining)));
                Task<AttemptOutcome> oTask = attemptAsync(oClient, sApiUrl, sApiKey, sAttemptModel, nMaxTokens, lJsonMode,
                    sSystemPrompt, sUserPrompt, sImageUrl, nStarted, oCts.Token);
                aRunning.Add((oTask, oCts, sAttemptModel));
            }

            try
            {
                startNext();
                while (aRunning.Count > 0)
                {
                    double nRemaining = nTimeoutSeconds - oBudget.Elapsed.TotalSeconds;
                    bool lCanHedge = nHedgeSeconds > 0 && aRunning.Count < nMaxInFlight && nStarted < nMaxAttempts;
                    TimeSpan oWait = TimeSpan.FromSeconds(Math.Max(0.1, lCanHedge ? Math.Min(nHedgeSeconds, nRemaining) : nRemaining));

                    List<Task> aWaitOn = aRunning.Select(r => (Task)r.Task).ToList();
                    Task oTimer = Task.Delay(oWait);
                    aWaitOn.Add(oTimer);
                    Task oFirst = await Task.WhenAny(aWaitOn);

                    if (oFirst == oTimer)
                    {
                        if (oBudget.Elapsed.TotalSeconds >= nTimeoutSeconds) { break; }
                        if (lCanHedge)
                        {
                            ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                                Name + " no answer from " + string.Join(", ", aRunning.Select(r => r.Model))
                                + " after " + oBudget.Elapsed.TotalSeconds.ToString("0.0") + "s - also asking the next model");
                            startNext();
                        }
                        continue;
                    }

                    var oDone = aRunning.First(r => r.Task == oFirst);
                    aRunning.Remove(oDone);
                    oDone.Cts.Dispose();
                    AttemptOutcome oOutcome = await oDone.Task;

                    if (oOutcome.Result != null)
                    {
                        if (nStarted > 1)
                        {
                            ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                                Name + " read OK in " + oBudget.Elapsed.TotalSeconds.ToString("0.0") + "s using " + oDone.Model
                                + (aFailures.Count > 0 ? " after: " + string.Join("; ", aFailures) : " (hedged)"));
                        }
                        return oOutcome.Result;
                    }

                    aFailures.Add(oOutcome.Failure);
                    lLastTransient = oOutcome.Transient;
                    if (aRunning.Count < nMaxInFlight)
                    {
                        // A slot is free: go to the next model straight away (a short pause if it
                        // is the same model again, i.e. no fallbacks configured).
                        if (aModels.Count == 1 && aRunning.Count == 0) { await Task.Delay(TimeSpan.FromMilliseconds(900 * nStarted)); }
                        startNext();
                    }
                }
            }
            finally
            {
                foreach (var oLeft in aRunning)
                {
                    try { oLeft.Cts.Cancel(); } catch { }
                }
            }

            ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                Name + " gave up after " + oBudget.Elapsed.TotalSeconds.ToString("0.0") + "s; "
                + (aFailures.Count > 0 ? string.Join("; ", aFailures) : "no model answered in time"));
            // Operator-facing wording only - the model names and codes are in the API log.
            throw new InvalidOperationException(lLastTransient || aFailures.Count == 0
                ? "The AI reader is busy right now and could not read the document. Please scan again, or fill in the CN manually."
                : "The AI reader could not read the document. Please scan again, or fill in the CN manually.");
        }

        private sealed class AttemptOutcome
        {
            public VisionResult? Result;
            public bool Transient;
            public string Failure = "";
        }

        /// <summary>One call to one model. Never throws: failures come back as an outcome.</summary>
        private async Task<AttemptOutcome> attemptAsync(HttpClient oClient, string sApiUrl, string sApiKey, string sModel,
            int nMaxTokens, bool lJsonMode, string sSystemPrompt, string sUserPrompt, string sImageUrl, int nAttempt,
            CancellationToken oToken)
        {
            try
            {
                JObject oRequestBody = new JObject
                {
                    ["model"] = sModel,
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

                using var oRequest = new HttpRequestMessage(HttpMethod.Post, sApiUrl);
                if (!string.IsNullOrEmpty(sApiKey))
                {
                    oRequest.Headers.Authorization = new AuthenticationHeaderValue("Bearer", sApiKey);
                }
                oRequest.Content = new StringContent(oRequestBody.ToString(Formatting.None), Encoding.UTF8, "application/json");

                HttpResponseMessage oResponse = await oClient.SendAsync(oRequest, oToken);
                string sResponseBody = await oResponse.Content.ReadAsStringAsync(oToken);
                int nCode = (int)oResponse.StatusCode;

                if (oResponse.IsSuccessStatusCode)
                {
                    try
                    {
                        return new AttemptOutcome { Result = VisionPrompt.ParseModelText(extractText(sResponseBody)) };
                    }
                    catch (Exception oParseEx)
                    {
                        // A 200 with an empty / truncated / non-JSON reply (seen intermittently on
                        // the free Gemini tier) is treated like a busy model: try the next one.
                        ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                            Name + " unreadable reply from " + sModel + " (attempt " + nAttempt + "): "
                            + oParseEx.Message + " | body: " + VisionConfig.Truncate(sResponseBody, 800));
                        return new AttemptOutcome { Transient = true, Failure = sModel + ": unreadable reply" };
                    }
                }

                bool lTransient = nCode == 429 || nCode == 500 || nCode == 502 || nCode == 503 || nCode == 504 || nCode == 529;
                ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleVisionProvider",
                    Name + " API error " + nCode + " on " + sModel + " (attempt " + nAttempt + "): "
                    + VisionConfig.Truncate(sResponseBody, 500));
                return new AttemptOutcome { Transient = lTransient, Failure = sModel + ": HTTP " + nCode };
            }
            catch (OperationCanceledException)
            {
                return new AttemptOutcome { Transient = true, Failure = sModel + ": timed out / cancelled" };
            }
            catch (Exception oEx)
            {
                return new AttemptOutcome { Transient = true, Failure = sModel + ": " + oEx.Message };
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
