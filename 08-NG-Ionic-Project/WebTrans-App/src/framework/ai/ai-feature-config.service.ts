import { Injectable, Signal, computed, inject, signal } from '@angular/core';
import { Preferences } from '@capacitor/preferences';
import { environment } from 'src/environments/environment';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { RestApiService } from 'src/services/api.service';
import {
  AiConfigApiEnvelope,
  AiFeatureConfigBase,
  AiFeatureKey,
  AiRootConfig,
} from './ai-feature.model';
import {
  AI_FEATURE_BY_KEY,
  AI_FEATURE_REGISTRY,
  DEFAULT_ASSISTANT_NAME,
  buildDefaultAiConfig,
} from './ai-feature-registry';

/** Dispatcher contract for AI config. See docs/ai-platform-contract.md. */
const AI_COMPONENT_ID = 'LGT_AI';
const AI_CONFIG_CONTEXT = 'getAiConfig';
/** Per-client cache key (Capacitor Preferences, like the registration store). */
const AI_CONFIG_KEY_PREFIX = 'webtrans.ai.config.';

interface CachedConfig {
  clientCode: string;
  config: AiRootConfig;
  loadedAt: string;
}

/**
 * Centralized, client-wise AI feature configuration.
 *
 * ONE service owns the whole AI config for the active client. Components never read
 * client codes or make their own enablement checks - they ask this service:
 *
 *   if (aiConfig.isFeatureEnabled('chatAssistant')) { ... }
 *   const scanner = aiConfig.getFeatureConfig('documentScanner');
 *
 * Rules enforced here (see the spec, Part B):
 *  - The root `enabled` flag is a master switch: no feature is available when it is off.
 *  - Missing config / missing settings fall back to the registry defaults (all off).
 *  - If the config cannot be loaded, it FAILS SAFE: AI stays disabled.
 *  - Config is loaded for the ACTIVE client only, cached per client, and cleared on a
 *    client switch, so one client's config can never leak into another's session.
 *
 * Reactivity: `config` is a signal; `isAiEnabled`, `assistantName` are computed. UI can
 * also call the boolean helpers directly (they read the signal).
 */
@Injectable({ providedIn: 'root' })
export class AiFeatureConfigService {
  private readonly clientConfig = inject(ClientConfigService);
  private readonly storage = inject(LocalStorageService);
  private readonly api = inject(RestApiService);

  /** The normalized, master-gating-aware root config. Starts at the safe default (all off). */
  private readonly _config = signal<AiRootConfig>(buildDefaultAiConfig());
  private readonly _loading = signal(false);
  /** True once a real (backend or cached) config has been applied for the current client. */
  private readonly _loaded = signal(false);
  /** The client code the current config belongs to (lowercased); '' when none/default. */
  private loadedForClient = '';
  private inFlight: Promise<void> | null = null;

  /** Reactive access to the whole config. */
  readonly config: Signal<AiRootConfig> = this._config.asReadonly();
  readonly loading = this._loading.asReadonly();
  readonly loaded = this._loaded.asReadonly();

  /** Master switch. */
  readonly isAiEnabled = computed(() => this._config().enabled === true);
  readonly assistantName = computed(() => this._config().assistantName || DEFAULT_ASSISTANT_NAME);

  // ---- reads --------------------------------------------------------------------------------

  /**
   * True when the feature is enabled AND the master switch is on. Unknown keys are false.
   * This is the one check every AI-aware component should use.
   */
  isFeatureEnabled(key: AiFeatureKey): boolean {
    const root = this._config();
    if (!root.enabled) return false;
    return root.features[key]?.enabled === true;
  }

  /** The feature's config merged over its registry defaults; null when the key is unknown. */
  getFeatureConfig<T extends AiFeatureConfigBase = AiFeatureConfigBase>(key: AiFeatureKey): T | null {
    const def = AI_FEATURE_BY_KEY.get(key);
    if (!def) return null;
    const stored = this._config().features[key] ?? {};
    return { ...(def.defaults as object), ...(stored as object) } as T;
  }

  /** A single setting with a typed fallback (registry default, then the provided fallback). */
  getFeatureSetting<T>(key: AiFeatureKey, setting: string, fallback: T): T {
    const cfg = this.getFeatureConfig(key);
    const value = cfg ? (cfg as Record<string, unknown>)[setting] : undefined;
    return (value === undefined || value === null ? fallback : (value as T));
  }

  // ---- lifecycle ----------------------------------------------------------------------------

  /**
   * Load the last cached config for the CURRENT client into memory (offline-friendly, like
   * ClientConfigService). Safe to call at app start. Does not hit the network.
   */
  async init(): Promise<void> {
    const client = this.currentClient();
    if (!client) return;
    try {
      const { value } = await Preferences.get({ key: AI_CONFIG_KEY_PREFIX + client });
      if (!value) return;
      const cached = JSON.parse(value) as CachedConfig;
      if (cached?.clientCode?.toLowerCase() === client && cached.config) {
        this.apply(cached.config, client);
      }
    } catch {
      /* unreadable cache behaves as "not loaded" - fail safe */
    }
  }

  /**
   * Ensures the config in memory belongs to the active client, loading it once per client.
   * Cheap and idempotent - call it on navigation / app resume / when the AI shell mounts.
   * Does nothing until the device is registered to a client.
   */
  async syncForSession(): Promise<void> {
    const client = this.currentClient();
    if (!client) {
      // Not registered: make sure nothing from a previous client is exposed.
      if (this.loadedForClient) this.resetToDefault();
      return;
    }
    if (client !== this.loadedForClient) {
      // Client changed (or first load): drop the old config, then load the new one.
      if (this.loadedForClient) this.resetToDefault();
      await this.refresh();
      return;
    }
    if (!this._loaded()) await this.refresh();
  }

  /** Forces a reload from the active client's backend. Fail-safe on any error. */
  async refresh(): Promise<void> {
    if (this.inFlight) return this.inFlight;
    this.inFlight = this.doRefresh().finally(() => (this.inFlight = null));
    return this.inFlight;
  }

  /**
   * Clears all AI config (back to the safe default) and forgets the cache for the given
   * client. Called on a client switch and on logout so no config survives into a new session.
   */
  async clear(clientCode?: string): Promise<void> {
    this.resetToDefault();
    const client = (clientCode ?? this.loadedForClient ?? '').toLowerCase();
    if (client) {
      try { await Preferences.remove({ key: AI_CONFIG_KEY_PREFIX + client }); } catch { /* ignore */ }
    }
  }

  // ---- internals ----------------------------------------------------------------------------

  private async doRefresh(): Promise<void> {
    const client = this.currentClient();
    if (!client) { this.resetToDefault(); return; }
    this._loading.set(true);
    try {
      // A failed fetch (network/404/server) and an empty body are treated the same: fall through
      // to extractRoot, which supplies the dev fallback in non-production and null in production.
      const envelope = await this.fetchConfig().catch(() => null);
      const raw = this.extractRoot(envelope);
      if (raw) {
        const normalized = this.normalize(raw);
        this.apply(normalized, client);
        await this.cache(normalized, client);
        return;
      }
      // Nothing usable (production with no backend, or genuinely empty): fail safe (AI off),
      // unless a cached config for this client already exists.
      this.failSafe(client);
    } finally {
      this._loading.set(false);
    }
  }

  /** Calls the dispatcher's getAiConfig context. Resolves the parsed envelope or null. */
  private fetchConfig(): Promise<AiConfigApiEnvelope | null> {
    return new Promise((resolve, reject) => {
      try {
        this.api.getPostApiResponse(
          AI_COMPONENT_ID,
          AI_CONFIG_CONTEXT,
          {},
          false, // never show the global wait overlay for a config fetch
          (response: any) => {
            try {
              if (response?.Result != null && Number(response.Result) < 0) { resolve(null); return; }
              const raw = response?.DataOutPackets?.AiConfig;
              if (!raw) { resolve(null); return; }
              resolve(typeof raw === 'string' ? JSON.parse(raw) : raw);
            } catch { resolve(null); }
          },
          { onError: (err: any) => reject(err) },
        );
      } catch (err) {
        reject(err);
      }
    });
  }

  private extractRoot(envelope: AiConfigApiEnvelope | null): Partial<AiRootConfig> | null {
    if (!envelope) {
      // Dev/demo fallback: use a bundled config so the UI is exercisable before the backend
      // exists. Disabled in production (there, no config => AI stays off, per spec §10).
      return environment.production ? null : (environment as any).aiDevConfig ?? null;
    }
    if (envelope.ai && typeof envelope.ai === 'object') return envelope.ai;
    // Tolerate a bare root object (no `ai` wrapper).
    if ((envelope as any).enabled !== undefined || (envelope as any).features) return envelope as Partial<AiRootConfig>;
    return null;
  }

  /** Merges a raw/partial config onto the registry defaults and coerces types. */
  private normalize(raw: Partial<AiRootConfig>): AiRootConfig {
    const base = buildDefaultAiConfig();
    const result: AiRootConfig = {
      enabled: raw.enabled === true,
      assistantName: typeof raw.assistantName === 'string' && raw.assistantName.trim()
        ? raw.assistantName.trim()
        : base.assistantName,
      features: base.features,
    };
    const rawFeatures = (raw.features ?? {}) as Record<string, unknown>;
    for (const def of AI_FEATURE_REGISTRY) {
      const incoming = rawFeatures[def.key];
      if (incoming && typeof incoming === 'object') {
        const merged: AiFeatureConfigBase = { ...def.defaults, ...(incoming as object) } as AiFeatureConfigBase;
        merged.enabled = (incoming as any).enabled === true;
        result.features[def.key] = merged;
      } else {
        result.features[def.key] = { ...def.defaults };
      }
    }
    return result;
  }

  private apply(config: AiRootConfig, client: string): void {
    this._config.set(config);
    this.loadedForClient = client;
    this._loaded.set(true);
  }

  /** Keep a cached config for this client if present; otherwise disable AI. */
  private failSafe(client: string): void {
    if (this._loaded() && this.loadedForClient === client) return; // keep what we have
    this._config.set(buildDefaultAiConfig());
    this.loadedForClient = client;
    this._loaded.set(true); // "loaded" = we resolved to a definite (safe) state
  }

  private resetToDefault(): void {
    this._config.set(buildDefaultAiConfig());
    this.loadedForClient = '';
    this._loaded.set(false);
  }

  private async cache(config: AiRootConfig, client: string): Promise<void> {
    try {
      const payload: CachedConfig = { clientCode: client, config, loadedAt: new Date().toISOString() };
      await Preferences.set({ key: AI_CONFIG_KEY_PREFIX + client, value: JSON.stringify(payload) });
    } catch { /* non-fatal */ }
  }

  /** The active client code, lowercased; '' when the device is not registered. */
  private currentClient(): string {
    return (this.clientConfig.clientCode() || '').trim().toLowerCase();
  }
}
