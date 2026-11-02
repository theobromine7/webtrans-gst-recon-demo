import { Injectable, effect, inject, signal } from '@angular/core';
import { App } from '@capacitor/app';
import { Capacitor, CapacitorHttp, registerPlugin } from '@capacitor/core';
import { Preferences } from '@capacitor/preferences';
import { environment } from 'src/environments/environment';
import { ClientConfigService } from './client-config.service';

/** Response of POST /api/v1/app/update-check (WebTransRegistrationApi). */
export interface UpdateCheckResponse {
  status: 'none' | 'optional' | 'mandatory';
  currentVersionCode: number;
  latestVersionCode: number | null;
  latestVersionName: string | null;
  minRequiredVersionCode: number | null;
  minRequiredVersionName: string | null;
  releaseNotes: string | null;
  storeUrl: string | null;
}

/** A MAJOR update the installed build is below: the app is blocked until it is installed. */
export interface RequiredUpdate { minVersionCode: number; versionName: string; notes: string; }

export interface UpdateDecision {
  /** Non-null: block the app. Null: unblock (and forget any remembered block). */
  required: RequiredUpdate | null;
  /** A MINOR the user has not skipped yet: offer it once. */
  offer: { versionCode: number; versionName: string; notes: string } | null;
}

/** Pure decision from a server answer (kept separate so it can be unit tested). */
export function decideUpdate(res: UpdateCheckResponse, skippedVersionCode: number | null): UpdateDecision {
  if (res.status === 'mandatory' && res.minRequiredVersionCode) {
    return {
      required: { minVersionCode: res.minRequiredVersionCode, versionName: res.minRequiredVersionName || res.latestVersionName || '',
        notes: res.releaseNotes || '' },
      offer: null,
    };
  }
  if (res.status === 'optional' && res.latestVersionCode && res.latestVersionCode !== skippedVersionCode) {
    return { required: null, offer: { versionCode: res.latestVersionCode, versionName: res.latestVersionName || '', notes: res.releaseNotes || '' } };
  }
  return { required: null, offer: null };
}

/** A block remembered from an earlier check still applies while the installed build is below it (works offline). */
export function rememberedBlock(saved: RequiredUpdate | null, currentVersionCode: number): RequiredUpdate | null {
  return saved && saved.minVersionCode > currentVersionCode ? saved : null;
}

/** RFC 4122 v4 id; crypto.randomUUID is missing in older Android WebViews. */
function randomId(): string {
  if (typeof crypto.randomUUID === 'function') return crypto.randomUUID();
  const b = crypto.getRandomValues(new Uint8Array(16));
  b[6] = (b[6] & 0x0f) | 0x40; b[8] = (b[8] & 0x3f) | 0x80;
  const h = [...b].map(x => x.toString(16).padStart(2, '0')).join('');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20)}`;
}

const INSTALL_ID_KEY = 'webtrans.app.installId';
const REQUIRED_KEY = 'webtrans.app.requiredUpdate';
const SKIPPED_KEY = 'webtrans.app.skippedVersionCode';
/** Resume checks at most this often; app start always checks. */
const RESUME_INTERVAL_MS = 30 * 60 * 1000;

const StoreLauncher = registerPlugin<{ open(): Promise<void> }>('StoreLauncher');

/**
 * MAJOR / MINOR app updates. On every start (and on resume, throttled) the installed Android versionCode is sent with
 * the client code and a random install id to the registry, which records it per client and answers:
 *   mandatory -> `required` is set and <app-update-required> covers the app until the update is installed. The block
 *                is remembered, so going offline does not bypass it.
 *   optional  -> the user is offered the update once per version and may choose "Later".
 * Only runs in the Android app (a browser has no installed versionCode). Network errors never block the app.
 */
@Injectable({ providedIn: 'root' })
export class AppUpdateService {
  private client = inject(ClientConfigService);

  readonly required = signal<RequiredUpdate | null>(null);
  /** MINOR update being offered (drawn by <app-update-required>); null when none. */
  readonly offered = signal<NonNullable<UpdateDecision['offer']> | null>(null);

  private versionCode = 0;
  private versionName = '';
  private lastCheck = 0;
  private running?: Promise<void>;
  private started = false;

  constructor() {
    // The first check after a fresh install happens once the user registers a client.
    effect(() => { if (this.client.isRegistered() && this.started) void this.check(true); });
  }

  async start(): Promise<void> {
    if (this.started || !Capacitor.isNativePlatform()) return;
    const info = await App.getInfo();
    this.versionCode = parseInt(info.build, 10) || 0;
    this.versionName = info.version;
    this.required.set(rememberedBlock(await this.readJson<RequiredUpdate>(REQUIRED_KEY), this.versionCode));
    this.started = true;
    await App.addListener('resume', () => void this.check(false));
    await this.check(true);
  }

  /** Asks the registry; `force` ignores the resume throttle (app start, "Check again"). */
  check(force: boolean): Promise<void> {
    if (!this.started || !this.client.isRegistered()) return Promise.resolve();
    if (!force && Date.now() - this.lastCheck < RESUME_INTERVAL_MS) return Promise.resolve();
    this.running ??= this.runCheck(false).then(() => undefined).finally(() => (this.running = undefined));
    return this.running;
  }

  /** Installed version name (e.g. "1.1.0"); '' outside the Android app. */
  get installedVersion(): string { return this.versionName; }

  /**
   * "Check for updates" in the sidebar: always asks the registry and reports the outcome. A MINOR the user skipped
   * with "Later" is offered again, since they asked.
   *   'none' up to date · 'optional' dialog shown · 'mandatory' block shown · 'offline' registry unreachable
   *   'unavailable' not the Android app, or no client registered yet
   */
  async checkNow(): Promise<'none' | 'optional' | 'mandatory' | 'offline' | 'unavailable'> {
    if (!this.started || !this.client.isRegistered()) return 'unavailable';
    if (this.running) await this.running.catch(() => undefined);
    const run = this.runCheck(true);
    this.running = run.then(() => undefined).finally(() => (this.running = undefined));
    return run;
  }

  /** Opens the app's Play Store page (native), or the Play website as a fallback. */
  async openStore(): Promise<void> {
    try { await StoreLauncher.open(); }
    catch { window.open(`https://play.google.com/store/apps/details?id=com.rafai.WebTransV2`, '_system'); }
  }

  /** `manual`: re-offer a skipped MINOR (the user asked). Returns the outcome for checkNow(). */
  private async runCheck(manual: boolean): Promise<'none' | 'optional' | 'mandatory' | 'offline'> {
    let res: UpdateCheckResponse;
    try {
      res = await this.post({
        code: this.client.clientCode(), installId: await this.installId(),
        versionCode: this.versionCode, versionName: this.versionName,
      });
    } catch {
      return 'offline'; // offline / registry down / not deployed: keep whatever state we had
    }
    this.lastCheck = Date.now();
    const decision = decideUpdate(res, manual ? null : Number(await this.readJson<number>(SKIPPED_KEY)) || null);
    this.required.set(decision.required);
    if (decision.required) await Preferences.set({ key: REQUIRED_KEY, value: JSON.stringify(decision.required) });
    else await Preferences.remove({ key: REQUIRED_KEY });
    if (decision.offer) this.offer(decision.offer);
    else this.offered.set(null);
    return decision.required ? 'mandatory' : decision.offer ? 'optional' : 'none';
  }

  private offer(update: NonNullable<UpdateDecision['offer']>): void {
    if (this.offered()?.versionCode !== update.versionCode) this.offered.set(update);
  }

  /** MINOR card: "Update now". */
  acceptOffer(): void {
    this.offered.set(null);
    void this.openStore();
  }

  /** MINOR card: "Later" - not offered again for this version (a manual "Check for updates" still shows it). */
  async skipOffer(): Promise<void> {
    const update = this.offered();
    this.offered.set(null);
    if (update) await Preferences.set({ key: SKIPPED_KEY, value: String(update.versionCode) });
  }

  private async post(body: object): Promise<UpdateCheckResponse> {
    const url = environment.updateCheckUrl;
    if (!url) throw new Error('update check not configured');
    // Native HTTP: the WebView origin is http://localhost, so a browser-style call would be subject to CORS.
    const res = await CapacitorHttp.post({ url, headers: { 'Content-Type': 'application/json' }, data: body, connectTimeout: 8000, readTimeout: 8000 });
    if (res.status >= 400) throw new Error(`update check failed: ${res.status}`);
    return typeof res.data === 'string' ? JSON.parse(res.data) : res.data;
  }

  /** Random per-install id (no personal data), kept across logouts and re-registrations. */
  private async installId(): Promise<string> {
    const { value } = await Preferences.get({ key: INSTALL_ID_KEY });
    if (value) return value;
    const id = randomId();
    await Preferences.set({ key: INSTALL_ID_KEY, value: id });
    return id;
  }

  private async readJson<T>(key: string): Promise<T | null> {
    try { const { value } = await Preferences.get({ key }); return value ? JSON.parse(value) as T : null; }
    catch { return null; }
  }
}
