using Microsoft.Extensions.Configuration;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Picks the vision provider from configuration. Switching the model/vendor for the
    /// AI Scan-to-Create CN flow is a one-line change - set Vision:Provider and fill in
    /// that provider's section:
    ///
    ///   "Vision": {
    ///     "Provider": "claude",      // claude | openai | ollama
    ///     "Claude": { "ApiKey": "", "Model": "claude-opus-5-5", ... },
    ///     "OpenAi": { "ApiKey": "", "ApiUrl": ".../chat/completions", "Model": "glm-4v-flash", ... },
    ///     "Ollama": { "ApiUrl": "http://localhost:11434/v1/chat/completions", "Model": "qwen2.5vl:7b", ... }
    ///   }
    ///
    /// "openai" covers every OpenAI-compatible cloud (Zhipu GLM, Alibaba Qwen, OpenRouter,
    /// OpenAI). "ollama" is the same wire format pointed at a self-hosted server (no key).
    /// Default is claude. Nothing else in the pipeline changes.
    /// </summary>
    public static class VisionProviderFactory
    {
        public static IVisionProvider Create(IConfiguration? oConfiguration)
        {
            string sProvider = VisionConfig.ReadOne(oConfiguration, "Vision:Provider", "claude").ToLowerInvariant();

            switch (sProvider)
            {
                case "openai":
                case "openai-compatible":
                case "glm":
                case "zhipu":
                case "qwen":
                case "dashscope":
                case "openrouter":
                    return new OpenAiCompatibleVisionProvider(oConfiguration!, "Vision:OpenAi", lKeyRequired: true,
                        sName: VisionConfig.ReadOne(oConfiguration, "Vision:OpenAi:Model", "OpenAI-compatible"));

                case "ollama":
                case "local":
                    return new OpenAiCompatibleVisionProvider(oConfiguration!, "Vision:Ollama", lKeyRequired: false,
                        sName: "Ollama (" + VisionConfig.ReadOne(oConfiguration, "Vision:Ollama:Model", "local") + ")");

                case "claude":
                case "anthropic":
                default:
                    return new ClaudeVisionProvider(oConfiguration!);
            }
        }
    }
}
