import { AiFeatureConfigBase, AiFeatureKey, AiRootConfig } from './ai-feature.model';

/**
 * The centralized AI feature registry.
 *
 * Every AI capability is declared here once: its key, a human description, and its
 * DEFAULT config (used when the backend omits the feature or a specific setting, and
 * as the fail-safe baseline). Defaults are intentionally conservative - a feature is
 * OFF unless a client's config turns it on.
 *
 * To add a future feature (e.g. aiVoiceAssistant), add one entry here and, if it has
 * settings, a type in ai-feature.model.ts. Nothing else in the app hardcodes feature
 * lists, so no component changes are required.
 */
export interface AiFeatureDefinition<T extends AiFeatureConfigBase = AiFeatureConfigBase> {
  key: AiFeatureKey;
  /** Short label for settings/admin surfaces. */
  label: string;
  description: string;
  /** Default config for this feature. `enabled: false` keeps new features dark by default. */
  defaults: T;
}

export const AI_FEATURE_REGISTRY: readonly AiFeatureDefinition[] = [
  {
    key: 'chatAssistant',
    label: 'Chat Assistant',
    description: 'Conversational AI assistant with a floating launcher and chat history.',
    defaults: { enabled: false, floatingButton: true, chatHistory: true, fileAttachment: false },
  },
  {
    key: 'documentScanner',
    label: 'Document Scanner',
    description: 'AI camera/document scanning (e.g. Scan-to-Create CN).',
    defaults: { enabled: false, autoCapture: true, documentEnhancement: true, fieldAutofill: true },
  },
  {
    key: 'voiceAssistant',
    label: 'Voice Assistant',
    description: 'Voice-based AI interaction (future).',
    defaults: { enabled: false },
  },
  {
    key: 'aiLrCreation',
    label: 'AI LR Creation',
    description: 'AI-assisted LR/consignment creation (future).',
    defaults: { enabled: false },
  },
  {
    key: 'aiDocumentVerification',
    label: 'AI Document Verification',
    description: 'AI document verification (future).',
    defaults: { enabled: false },
  },
  {
    key: 'aiAnalytics',
    label: 'AI Analytics',
    description: 'AI-powered analytics and insights (future).',
    defaults: { enabled: false },
  },
] as const;

/** Fast lookup by key. */
export const AI_FEATURE_BY_KEY: ReadonlyMap<AiFeatureKey, AiFeatureDefinition> = new Map(
  AI_FEATURE_REGISTRY.map((f) => [f.key, f]),
);

/** The default assistant name when a client's config does not set one. */
export const DEFAULT_ASSISTANT_NAME = 'WebTrans AI';

/**
 * The fail-safe root config: master switch OFF and every feature at its (off) default.
 * Used before any config loads and whenever a config cannot be loaded or is invalid.
 */
export function buildDefaultAiConfig(): AiRootConfig {
  const features: AiRootConfig['features'] = {};
  for (const def of AI_FEATURE_REGISTRY) {
    features[def.key] = { ...def.defaults };
  }
  return { enabled: false, assistantName: DEFAULT_ASSISTANT_NAME, features };
}
