using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>One turn of a chat conversation sent to / received from the model.</summary>
    public sealed class ChatTurn
    {
        public string Role { get; set; } = "user";   // "user" | "assistant"
        public string Content { get; set; } = "";
    }

    public sealed class ChatResult
    {
        public string Text { get; set; } = "";
        public string? StopReason { get; set; }
    }

    public interface IChatProvider
    {
        string Name { get; }
        bool IsConfigured();
        Task<ChatResult> CompleteAsync(IEnumerable<ChatTurn> messages, string? systemPrompt);

        /// <summary>
        /// Multi-turn completion with READ-ONLY tool use. `tools` is the Anthropic tool schema array;
        /// `toolExecutor(toolName, inputJson)` runs a tool and returns its result as a string. Loops
        /// tool_use/tool_result until the model returns a final answer (bounded).
        /// </summary>
        Task<ChatResult> CompleteWithToolsAsync(IEnumerable<ChatTurn> messages, string? systemPrompt,
            JArray tools, Func<string, string, string> toolExecutor);
    }

    /// <summary>
    /// Anthropic Claude Messages API provider for the AI CHAT assistant (text, multi-turn).
    ///
    /// Deliberately parallels ClaudeVisionProvider (raw HttpClient; no Anthropic SDK in the
    /// build). Config under Ai:Chat:* and falls back to the Vision:Claude:* keys so a single
    /// Anthropic key already configured for the Scan-to-Create CN flow also powers chat:
    ///
    ///   "Ai": {
    ///     "Chat": {
    ///       "ApiKey": "",                       // falls back to Vision:Claude:ApiKey
    ///       "Model": "claude-opus-5-5",
    ///       "MaxTokens": 1024,
    ///       "TimeoutSeconds": 60,
    ///       "SystemPrompt": "You are WebTrans AI, an assistant inside a logistics app..."
    ///     }
    ///   }
    ///
    /// SECURITY: the API key never leaves the server; the mobile app only ever talks to the
    /// UiFlowDispatcher. Do not place customer-identifying data in the prompt beyond what the
    /// client's data policy permits.
    /// </summary>
    public sealed class ClaudeChatProvider : IChatProvider
    {
        private readonly IConfiguration oConfiguration;

        public ClaudeChatProvider(IConfiguration oConfig) { oConfiguration = oConfig; }

        public string Name => "Claude";

        public bool IsConfigured() => !string.IsNullOrWhiteSpace(apiKey());

        private string apiKey() => VisionConfig.Read(oConfiguration, "Ai:Chat:ApiKey", "Vision:Claude:ApiKey", "");

        public async Task<ChatResult> CompleteAsync(IEnumerable<ChatTurn> messages, string? systemPrompt)
        {
            string sApiKey = apiKey();
            if (string.IsNullOrEmpty(sApiKey))
            {
                throw new InvalidOperationException(
                    "Ai:Chat:ApiKey (or Vision:Claude:ApiKey) is not configured on the server.");
            }

            string sApiUrl = VisionConfig.Read(oConfiguration, "Ai:Chat:ApiUrl", "Vision:Claude:ApiUrl", "https://api.anthropic.com/v1/messages");
            string sVersion = VisionConfig.Read(oConfiguration, "Ai:Chat:AnthropicVersion", "Vision:Claude:AnthropicVersion", "2023-06-01");
            string sModel = VisionConfig.Read(oConfiguration, "Ai:Chat:Model", "Vision:Claude:Model", "claude-opus-5-5");
            int nMaxTokens = VisionConfig.ReadInt(oConfiguration, "Ai:Chat:MaxTokens", "Vision:Claude:MaxTokens", 1024);
            int nTimeoutSeconds = VisionConfig.ReadInt(oConfiguration, "Ai:Chat:TimeoutSeconds", "Vision:Claude:TimeoutSeconds", 60);
            string sSystem = !string.IsNullOrWhiteSpace(systemPrompt)
                ? systemPrompt!
                : VisionConfig.Read(oConfiguration, "Ai:Chat:SystemPrompt", "Ai:Chat:SystemPrompt", DefaultSystemPrompt);

            var aMessages = messages
                .Where(m => !string.IsNullOrWhiteSpace(m.Content))
                .Select(m => new { role = (m.Role == "assistant" ? "assistant" : "user"), content = m.Content })
                .ToArray();

            object oRequestBody = new
            {
                model = sModel,
                max_tokens = nMaxTokens,
                system = sSystem,
                messages = aMessages,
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
                ApiLogService.writeApiLog(LogType.Debug, "ClaudeChatProvider",
                    "Claude API error " + (int)oResponse.StatusCode + ": " + VisionConfig.Truncate(sResponseBody, 500));
                throw new InvalidOperationException(
                    "The assistant (Claude) returned an error (" + (int)oResponse.StatusCode + ").");
            }

            JObject oRoot = JObject.Parse(sResponseBody);
            string? sStop = oRoot["stop_reason"]?.ToString();
            if (sStop == "refusal")
            {
                return new ChatResult { Text = "I can't help with that request.", StopReason = sStop };
            }

            var oText = new StringBuilder();
            foreach (JToken oBlock in oRoot["content"] as JArray ?? new JArray())
            {
                if (oBlock["type"]?.ToString() == "text") oText.Append(oBlock["text"]?.ToString());
            }
            return new ChatResult { Text = oText.ToString().Trim(), StopReason = sStop };
        }

        public async Task<ChatResult> CompleteWithToolsAsync(IEnumerable<ChatTurn> messages, string? systemPrompt,
            JArray tools, Func<string, string, string> toolExecutor)
        {
            if (!IsConfigured())
                throw new InvalidOperationException("Ai:Chat:ApiKey (or Vision:Claude:ApiKey) is not configured on the server.");

            string sModel = VisionConfig.Read(oConfiguration, "Ai:Chat:Model", "Vision:Claude:Model", "claude-sonnet-5-5");
            int nMaxTokens = VisionConfig.ReadInt(oConfiguration, "Ai:Chat:MaxTokens", "Vision:Claude:MaxTokens", 1024);
            string sSystem = !string.IsNullOrWhiteSpace(systemPrompt) ? systemPrompt! : DefaultSystemPrompt;

            var aMessages = new JArray();
            foreach (var m in messages)
            {
                if (string.IsNullOrWhiteSpace(m.Content)) continue;
                aMessages.Add(new JObject { ["role"] = m.Role == "assistant" ? "assistant" : "user", ["content"] = m.Content });
            }

            const int maxRounds = 5;
            string lastText = "";
            for (int round = 0; round < maxRounds; round++)
            {
                var body = new JObject
                {
                    ["model"] = sModel,
                    ["max_tokens"] = nMaxTokens,
                    ["system"] = sSystem,
                    ["tools"] = tools,
                    ["messages"] = aMessages,
                };
                JObject root = await postMessages(body.ToString(Formatting.None));

                string? stop = root["stop_reason"]?.ToString();
                if (stop == "refusal") return new ChatResult { Text = "I can't help with that request.", StopReason = stop };
                var content = root["content"] as JArray ?? new JArray();

                var text = new StringBuilder();
                var toolUses = new List<JObject>();
                foreach (JObject block in content.OfType<JObject>())
                {
                    string type = block["type"]?.ToString() ?? "";
                    if (type == "text") text.Append(block["text"]?.ToString());
                    else if (type == "tool_use") toolUses.Add(block);
                }
                if (text.Length > 0) lastText = text.ToString().Trim();

                if (stop != "tool_use" || toolUses.Count == 0)
                    return new ChatResult { Text = lastText, StopReason = stop };

                // Echo the assistant turn (with its tool_use blocks), then return each tool's result.
                aMessages.Add(new JObject { ["role"] = "assistant", ["content"] = content });
                var results = new JArray();
                foreach (JObject use in toolUses)
                {
                    string toolName = use["name"]?.ToString() ?? "";
                    string input = use["input"]?.ToString(Formatting.None) ?? "{}";
                    string result;
                    try { result = toolExecutor(toolName, input) ?? ""; }
                    catch (Exception ex) { result = "{\"error\":\"" + ex.Message.Replace("\"", "'") + "\"}"; }
                    results.Add(new JObject
                    {
                        ["type"] = "tool_result",
                        ["tool_use_id"] = use["id"]?.ToString(),
                        ["content"] = result,
                    });
                }
                aMessages.Add(new JObject { ["role"] = "user", ["content"] = results });
            }
            return new ChatResult { Text = string.IsNullOrEmpty(lastText) ? "(no response)" : lastText, StopReason = "max_rounds" };
        }

        /// <summary>POSTs a Messages request body and returns the parsed JSON (throws on HTTP error).</summary>
        private async Task<JObject> postMessages(string sJsonBody)
        {
            string sApiKey = apiKey();
            string sApiUrl = VisionConfig.Read(oConfiguration, "Ai:Chat:ApiUrl", "Vision:Claude:ApiUrl", "https://api.anthropic.com/v1/messages");
            string sVersion = VisionConfig.Read(oConfiguration, "Ai:Chat:AnthropicVersion", "Vision:Claude:AnthropicVersion", "2023-06-01");
            int nTimeoutSeconds = VisionConfig.ReadInt(oConfiguration, "Ai:Chat:TimeoutSeconds", "Vision:Claude:TimeoutSeconds", 60);

            using var oClient = new HttpClient { Timeout = TimeSpan.FromSeconds(nTimeoutSeconds) };
            using var oRequest = new HttpRequestMessage(HttpMethod.Post, sApiUrl);
            oRequest.Headers.TryAddWithoutValidation("x-api-key", sApiKey);
            oRequest.Headers.TryAddWithoutValidation("anthropic-version", sVersion);
            oRequest.Content = new StringContent(sJsonBody, Encoding.UTF8, "application/json");

            HttpResponseMessage oResponse = await oClient.SendAsync(oRequest);
            string sResponseBody = await oResponse.Content.ReadAsStringAsync();
            if (!oResponse.IsSuccessStatusCode)
            {
                ApiLogService.writeApiLog(LogType.Debug, "ClaudeChatProvider",
                    "Claude API error " + (int)oResponse.StatusCode + ": " + VisionConfig.Truncate(sResponseBody, 500));
                throw new InvalidOperationException("The assistant (Claude) returned an error (" + (int)oResponse.StatusCode + ").");
            }
            return JObject.Parse(sResponseBody);
        }

        private const string DefaultSystemPrompt =
            "You are WebTrans AI, a concise, professional assistant embedded in an enterprise logistics " +
            "application (consignments/LRs, loading sheets, deliveries, settlements). Help operators understand " +
            "and use the app. Use short paragraphs, bullet lists and Markdown tables when useful. If you are " +
            "unsure or a request needs data you don't have, say so plainly. Never invent record numbers or figures.";
    }

    /// <summary>
    /// Selects the chat provider from configuration. Mirrors VisionProviderFactory - switching
    /// the model/vendor for the AI chat assistant is a one-line change: set Ai:Chat:Provider and
    /// fill in that provider's section.
    ///
    ///   "Ai": {
    ///     "Chat": {
    ///       "Provider": "claude",      // claude | ollama | openai (groq/cerebras/openrouter/mistral)
    ///       "Model": "claude-opus-5-5", "ApiKey": "", ...        // claude (flat keys, back-compatible)
    ///       "Ollama": { "ApiUrl": "http://host:port/v1/chat/completions", "Model": "qwen2.5" },
    ///       "OpenAi": { "ApiUrl": ".../v1/chat/completions", "Model": "llama-3.3-70b-versatile", "ApiKey": "" }
    ///     }
    ///   }
    ///
    /// "ollama" is a self-hosted OpenAI-compatible server (no key, data stays on your infra).
    /// "openai" covers every OpenAI-compatible cloud (Groq, Cerebras, OpenRouter, Mistral, OpenAI).
    /// Default is claude; nothing else in the pipeline changes.
    /// </summary>
    public static class ChatProviderFactory
    {
        public static IChatProvider Create(IConfiguration? oConfiguration)
        {
            string sProvider = VisionConfig.ReadOne(oConfiguration, "Ai:Chat:Provider", "claude").ToLowerInvariant();

            switch (sProvider)
            {
                case "ollama":
                case "local":
                    return new OpenAiCompatibleChatProvider(oConfiguration!, "Ai:Chat:Ollama", lKeyRequired: false,
                        sName: "Ollama (" + VisionConfig.ReadOne(oConfiguration, "Ai:Chat:Ollama:Model", "local") + ")");

                case "openai":
                case "openai-compatible":
                case "groq":
                case "cerebras":
                case "openrouter":
                case "mistral":
                    return new OpenAiCompatibleChatProvider(oConfiguration!, "Ai:Chat:OpenAi", lKeyRequired: true,
                        sName: VisionConfig.ReadOne(oConfiguration, "Ai:Chat:OpenAi:Model", "OpenAI-compatible"));

                case "claude":
                case "anthropic":
                default:
                    return new ClaudeChatProvider(oConfiguration!);
            }
        }
    }
}
