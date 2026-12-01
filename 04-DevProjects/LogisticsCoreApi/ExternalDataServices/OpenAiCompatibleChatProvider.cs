using System;
using System.Collections.Generic;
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
    /// Any OpenAI-compatible chat/completions endpoint used as the AI CHAT assistant:
    /// a self-hosted Ollama server (same /v1/chat/completions shape, no API key), Groq,
    /// Cerebras, OpenRouter, Mistral, OpenAI itself. One class serves them all - the
    /// factory just points it at a different config section (Ai:Chat:Ollama or Ai:Chat:OpenAi).
    ///
    /// This is the free / self-hosted counterpart to <see cref="ClaudeChatProvider"/> and
    /// mirrors <see cref="OpenAiCompatibleVisionProvider"/>. The important difference from the
    /// vision provider is TOOL CALLING: the curated read-only tools in AiTools are defined in
    /// the Anthropic schema (name/description/input_schema), so this provider translates them
    /// to the OpenAI "tools"/"tool_calls" shape on the way out and back. The toolExecutor
    /// contract (name, inputJson) -> result string is identical for both providers, so nothing
    /// in AiTools changes.
    ///
    ///   "Ai": {
    ///     "Chat": {
    ///       "Provider": "ollama",                 // claude | ollama | openai | groq | ...
    ///       "Ollama": {
    ///         "ApiUrl": "http://host:port/v1/chat/completions",
    ///         "Model":  "qwen2.5",                 // a model that supports tool calling
    ///         "ApiKey": "",                        // not needed for Ollama
    ///         "MaxTokens": 1024,
    ///         "TimeoutSeconds": 120
    ///       }
    ///     }
    ///   }
    ///
    /// SECURITY: a self-hosted endpoint keeps client financial data on infrastructure you
    /// control. A hosted tier (Groq etc.) is third-party egress - do not point it at a live
    /// tenant's real data without accepting that trade-off.
    /// </summary>
    public sealed class OpenAiCompatibleChatProvider : IChatProvider
    {
        private readonly IConfiguration oConfiguration;
        private readonly string sSection;
        private readonly bool lRequireKey;

        public OpenAiCompatibleChatProvider(IConfiguration oConfig, string sConfigSection, bool lKeyRequired, string sName)
        {
            oConfiguration = oConfig;
            sSection = sConfigSection;
            lRequireKey = lKeyRequired;
            Name = sName;
        }

        public string Name { get; }

        private string apiUrl() => VisionConfig.ReadOne(oConfiguration, sSection + ":ApiUrl");
        private string apiKey() => VisionConfig.ReadOne(oConfiguration, sSection + ":ApiKey");
        private string model() => VisionConfig.ReadOne(oConfiguration, sSection + ":Model");

        public bool IsConfigured()
        {
            if (string.IsNullOrWhiteSpace(apiUrl()) || string.IsNullOrWhiteSpace(model())) { return false; }
            return !lRequireKey || !string.IsNullOrWhiteSpace(apiKey());
        }

        public async Task<ChatResult> CompleteAsync(IEnumerable<ChatTurn> messages, string? systemPrompt)
        {
            JArray aMessages = toOpenAiMessages(messages, effectiveSystem(systemPrompt));
            JObject oBody = new JObject
            {
                ["model"] = model(),
                ["max_tokens"] = maxTokens(),
                ["messages"] = aMessages,
            };
            JObject oRoot = await post(oBody);
            JToken? oMsg = oRoot["choices"]?.FirstOrDefault()?["message"];
            return new ChatResult
            {
                Text = extractText(oMsg).Trim(),
                StopReason = oRoot["choices"]?.FirstOrDefault()?["finish_reason"]?.ToString(),
            };
        }

        public async Task<ChatResult> CompleteWithToolsAsync(IEnumerable<ChatTurn> messages, string? systemPrompt,
            JArray tools, Func<string, string, string> toolExecutor)
        {
            if (!IsConfigured())
                throw new InvalidOperationException(sSection + ":ApiUrl / :Model is not configured on the server.");

            JArray aMessages = toOpenAiMessages(messages, effectiveSystem(systemPrompt));
            JArray aTools = toOpenAiTools(tools);          // seam #1: input_schema -> function.parameters

            const int maxRounds = 5;
            string sLastText = "";
            for (int round = 0; round < maxRounds; round++)
            {
                JObject oBody = new JObject
                {
                    ["model"] = model(),
                    ["max_tokens"] = maxTokens(),
                    ["messages"] = aMessages,
                    ["tools"] = aTools,
                    ["tool_choice"] = "auto",
                };
                JObject oRoot = await post(oBody);

                JObject oMsg = oRoot["choices"]?.FirstOrDefault()?["message"] as JObject ?? new JObject();
                string sFinish = oRoot["choices"]?.FirstOrDefault()?["finish_reason"]?.ToString() ?? "";
                string sText = extractText(oMsg);
                if (!string.IsNullOrWhiteSpace(sText)) sLastText = sText.Trim();

                JArray? aToolCalls = oMsg["tool_calls"] as JArray;
                if (sFinish != "tool_calls" && (aToolCalls == null || aToolCalls.Count == 0))
                    return new ChatResult { Text = sLastText, StopReason = sFinish };
                if (aToolCalls == null || aToolCalls.Count == 0)
                    return new ChatResult { Text = sLastText, StopReason = sFinish };

                // Echo the assistant turn (carries the tool_calls), then one tool message per call. (seam #2)
                aMessages.Add(oMsg);
                foreach (JObject oCall in aToolCalls.OfType<JObject>())
                {
                    string sToolName = oCall["function"]?["name"]?.ToString() ?? "";
                    JToken? oArgs = oCall["function"]?["arguments"];
                    // OpenAI spec: arguments is a JSON *string*; some gateways return an object.
                    string sInput = oArgs == null ? "{}"
                        : (oArgs.Type == JTokenType.String ? oArgs.ToString() : oArgs.ToString(Formatting.None));
                    string sResult;
                    try { sResult = toolExecutor(sToolName, sInput) ?? ""; }
                    catch (Exception ex) { sResult = "{\"error\":\"" + ex.Message.Replace("\"", "'") + "\"}"; }
                    aMessages.Add(new JObject
                    {
                        ["role"] = "tool",
                        ["tool_call_id"] = oCall["id"]?.ToString(),
                        ["content"] = sResult,
                    });
                }
            }
            return new ChatResult { Text = string.IsNullOrEmpty(sLastText) ? "(no response)" : sLastText, StopReason = "max_rounds" };
        }

        // --- config helpers -------------------------------------------------

        private int maxTokens() => VisionConfig.ReadIntOne(oConfiguration, sSection + ":MaxTokens", 1024);
        private int timeoutSeconds() => VisionConfig.ReadIntOne(oConfiguration, sSection + ":TimeoutSeconds", 120);

        private string effectiveSystem(string? systemPrompt)
        {
            if (!string.IsNullOrWhiteSpace(systemPrompt)) return systemPrompt!;
            return VisionConfig.ReadOne(oConfiguration, "Ai:Chat:SystemPrompt", DefaultSystemPrompt);
        }

        // --- translation seams ----------------------------------------------

        /// <summary>Anthropic tools (name/description/input_schema) -> OpenAI tools (function.parameters).</summary>
        private static JArray toOpenAiTools(JArray anthropicTools)
        {
            JArray aOut = new JArray();
            foreach (JObject oTool in anthropicTools.OfType<JObject>())
            {
                aOut.Add(new JObject
                {
                    ["type"] = "function",
                    ["function"] = new JObject
                    {
                        ["name"] = oTool["name"],
                        ["description"] = oTool["description"],
                        ["parameters"] = oTool["input_schema"] ?? new JObject
                        {
                            ["type"] = "object",
                            ["properties"] = new JObject(),
                        },
                    },
                });
            }
            return aOut;
        }

        private static JArray toOpenAiMessages(IEnumerable<ChatTurn> messages, string? systemPrompt)
        {
            JArray aOut = new JArray();
            if (!string.IsNullOrWhiteSpace(systemPrompt))
                aOut.Add(new JObject { ["role"] = "system", ["content"] = systemPrompt });
            foreach (ChatTurn m in messages)
            {
                if (string.IsNullOrWhiteSpace(m.Content)) continue;
                aOut.Add(new JObject
                {
                    ["role"] = m.Role == "assistant" ? "assistant" : "user",
                    ["content"] = m.Content,
                });
            }
            return aOut;
        }

        /// <summary>Pulls assistant text out of an OpenAI chat message; content is usually a
        /// string, some gateways return an array of parts, and on a tool_calls turn it is null.</summary>
        private static string extractText(JToken? oMessage)
        {
            JToken? oContent = oMessage?["content"];
            if (oContent == null || oContent.Type == JTokenType.Null) return "";
            if (oContent.Type == JTokenType.Array)
            {
                StringBuilder oText = new StringBuilder();
                foreach (JToken oPart in (JArray)oContent)
                {
                    JToken? oInner = oPart["text"] ?? oPart["content"];
                    if (oInner != null && oInner.Type != JTokenType.Null) oText.Append(oInner.ToString());
                }
                return oText.ToString();
            }
            return oContent.ToString();
        }

        // --- HTTP -----------------------------------------------------------

        private async Task<JObject> post(JObject oBody)
        {
            string sApiUrl = apiUrl();
            if (string.IsNullOrEmpty(sApiUrl))
                throw new InvalidOperationException(sSection + ":ApiUrl is not configured on the server.");
            string sApiKey = apiKey();

            using var oClient = new HttpClient { Timeout = TimeSpan.FromSeconds(timeoutSeconds()) };
            using var oRequest = new HttpRequestMessage(HttpMethod.Post, sApiUrl);
            if (!string.IsNullOrEmpty(sApiKey))
                oRequest.Headers.Authorization = new AuthenticationHeaderValue("Bearer", sApiKey);
            oRequest.Content = new StringContent(oBody.ToString(Formatting.None), Encoding.UTF8, "application/json");

            HttpResponseMessage oResponse = await oClient.SendAsync(oRequest);
            string sResponseBody = await oResponse.Content.ReadAsStringAsync();
            if (!oResponse.IsSuccessStatusCode)
            {
                ApiLogService.writeApiLog(LogType.Debug, "OpenAiCompatibleChatProvider",
                    Name + " API error " + (int)oResponse.StatusCode + ": " + VisionConfig.Truncate(sResponseBody, 500));
                throw new InvalidOperationException(
                    "The assistant (" + Name + ") returned an error (" + (int)oResponse.StatusCode + ").");
            }
            return JObject.Parse(sResponseBody);
        }

        private const string DefaultSystemPrompt =
            "You are WebTrans AI, a concise, professional assistant embedded in an enterprise logistics " +
            "application (consignments/LRs, loading sheets, deliveries, settlements). Help operators understand " +
            "and use the app. Use short paragraphs, bullet lists and Markdown tables when useful. If you are " +
            "unsure or a request needs data you don't have, say so plainly. Never invent record numbers or figures.";
    }
}
