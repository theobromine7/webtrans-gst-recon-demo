/**
 * Shapes for the centralized, client-wise AI feature configuration.
 *
 * One root object (`AiRootConfig`) carries a master switch plus a map of per-feature
 * configs. Every feature has at least `enabled`; individual features add their own
 * settings. The actual values come from the active client's backend (see
 * AiFeatureConfigService); these types only describe the normalized in-memory shape.
 *
 * Adding a new AI feature is: add its key to `AiFeatureKey`, add an entry to
 * AI_FEATURE_REGISTRY (ai-feature-registry.ts), and - if it has settings - add a
 * settings interface here. No other wiring changes.
 */

/** Every AI capability the app knows about. The registry is the single source of truth. */
export type AiFeatureKey =
  | 'chatAssistant'
  | 'documentScanner'
  | 'voiceAssistant'
  | 'aiLrCreation'
  | 'aiDocumentVerification'
  | 'aiAnalytics';

/** Common to every feature config. Unknown extra keys are preserved as settings. */
export interface AiFeatureConfigBase {
  enabled: boolean;
  [setting: string]: unknown;
}

export interface ChatAssistantConfig extends AiFeatureConfigBase {
  /** Show the app-wide floating launcher button. */
  floatingButton: boolean;
  /** Persisted, backend-backed conversation history. */
  chatHistory: boolean;
  /** Allow attaching a document/image to a message (requires backend support). */
  fileAttachment: boolean;
}

export interface DocumentScannerConfig extends AiFeatureConfigBase {
  autoCapture: boolean;
  documentEnhancement: boolean;
  fieldAutofill: boolean;
}

/** The root AI configuration for one client. */
export interface AiRootConfig {
  /** Master switch. When false, NO feature is available regardless of its own flag. */
  enabled: boolean;
  /** Display name for the assistant (header, welcome screen). */
  assistantName: string;
  /** Per-feature configuration, keyed by AiFeatureKey. */
  features: Partial<Record<AiFeatureKey, AiFeatureConfigBase>>;
}

/** What `getAiConfig` returns on the wire (mirrors the dispatcher contract, camelCase). */
export interface AiConfigApiEnvelope {
  status?: boolean;
  clientCode?: string;
  ai?: Partial<AiRootConfig>;
}
