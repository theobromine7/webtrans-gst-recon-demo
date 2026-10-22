import { Injectable, computed, signal } from '@angular/core';
import { Capacitor } from '@capacitor/core';
import { Directory, Filesystem } from '@capacitor/filesystem';
import { Preferences } from '@capacitor/preferences';

/** Everything the registration lookup returns, normalised, plus when it was stored. */
export interface ClientRegistration {
  clientCode: string;
  clientName: string;
  serviceUrl: string;
  logoImage: string;
  /** Optional square icon (512x512 PNG). When absent a square icon is generated from the logo. */
  iconUrl: string;
  podApiUrl: string;
  googleDrivePodUrl: string;
  latestApkVersion: string;
  isForceUpdate: boolean;
  registeredAt: string;
}

export const CLIENT_KEY_PREFIX = 'webtrans.client.';
const REGISTRATION_KEY = `${CLIENT_KEY_PREFIX}registration`;
const LOGO_KEY = `${CLIENT_KEY_PREFIX}logoData`;
const ICON_KEY = `${CLIENT_KEY_PREFIX}iconData`;
const IMAGE_DIR = 'webtrans-client';
/** Neutral WebTrans mark: shown before registration and whenever a client logo is missing or broken. */
export const NEUTRAL_MARK = 'assets/icon/webtrans-mark.png';
const MAX_IMAGE_BYTES = 2 * 1024 * 1024;

/** Trims, requires http(s) and returns the URL with exactly one trailing slash, or '' when unusable. */
export function normaliseServiceUrl(raw: unknown): string {
  const text = String(raw ?? '').trim();
  if (!/^https?:\/\//i.test(text)) return '';
  try { new URL(text); } catch { return ''; }
  return `${text.replace(/\/+$/, '')}/`;
}

/** Optional URLs (logo/icon): http(s) only, trimmed, empty when unusable. */
function normaliseOptionalUrl(raw: unknown): string {
  const text = String(raw ?? '').trim();
  return /^https?:\/\//i.test(text) ? text : '';
}

/** PNG / JPEG / WebP by magic bytes (the server's Content-Type is not trusted). SVG and everything else is rejected. */
export function sniffImageMime(bytes: Uint8Array): string {
  if (bytes.length > 8 && bytes[0] === 0x89 && bytes[1] === 0x50 && bytes[2] === 0x4e && bytes[3] === 0x47) return 'image/png';
  if (bytes.length > 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) return 'image/jpeg';
  if (bytes.length > 12 && String.fromCharCode(...bytes.slice(0, 4)) === 'RIFF' && String.fromCharCode(...bytes.slice(8, 12)) === 'WEBP') return 'image/webp';
  return '';
}

function toBase64(bytes: Uint8Array): string {
  let binary = '';
  for (let i = 0; i < bytes.length; i += 0x8000) binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  return btoa(binary);
}

/**
 * Durable client registration and branding. Stored with Capacitor Preferences (SharedPreferences on
 * Android) - NOT localStorage - so logout, WebView cache clears and process kills keep it.
 * Loaded into memory once by the APP_INITIALIZER so reads and route guards stay synchronous.
 * On Android the downloaded logo/icon live as files in the app data dir; on the web they are data URLs in Preferences.
 */
@Injectable({ providedIn: 'root' })
export class ClientConfigService {
  private readonly registration = signal<ClientRegistration | null>(null);
  private readonly cachedLogo = signal('');
  private readonly cachedIcon = signal('');

  readonly isRegistered = computed(() => !!this.registration());
  readonly clientName = computed(() => this.registration()?.clientName ?? '');
  readonly clientCode = computed(() => this.registration()?.clientCode ?? '');
  /** Cached copy first (works offline), then the remote URL, then the neutral mark. */
  readonly logoSrc = computed(() => this.cachedLogo() || this.registration()?.logoImage || NEUTRAL_MARK);
  /** True when a real client logo is available (cached or remote), false when only the neutral mark would show. */
  readonly hasClientLogo = computed(() => !!(this.cachedLogo() || this.registration()?.logoImage));
  /** Square icon data URL (client iconUrl, or generated from the logo); '' when none. */
  readonly iconDataUrl = computed(() => this.cachedIcon());
  readonly fallbackLogo = NEUTRAL_MARK;

  /** Service base URL with one trailing slash; '' when unregistered. Read at call time, never cached by callers. */
  get apiUrl(): string {
    // Local API override disabled. Always use the registered hosted API, also on localhost.
    // Former development override: new URL('/local-api/', window.location.origin).href
    return this.registration()?.serviceUrl ?? '';
  }
  get podApiUrl(): string { return this.registration()?.podApiUrl ?? ''; }
  get googleDrivePodUrl(): string { return this.registration()?.googleDrivePodUrl ?? ''; }
  get latestApkVersion(): string { return this.registration()?.latestApkVersion ?? ''; }
  get isForceUpdate(): boolean { return this.registration()?.isForceUpdate ?? false; }
  get current(): ClientRegistration | null { return this.registration(); }

  async init(): Promise<void> {
    try {
      const { value } = await Preferences.get({ key: REGISTRATION_KEY });
      const parsed = value ? JSON.parse(value) : null;
      if (parsed && normaliseServiceUrl(parsed.serviceUrl)) this.registration.set({ iconUrl: '', ...parsed } as ClientRegistration);
      this.cachedLogo.set(await this.readImage(LOGO_KEY, 'logo'));
      this.cachedIcon.set(await this.readImage(ICON_KEY, 'icon'));
    } catch { /* unreadable store behaves as unregistered */ }
  }

  /** Validates, normalises and persists. Throws when serviceUrl is unusable. */
  async save(input: Partial<Record<keyof ClientRegistration, unknown>>): Promise<ClientRegistration> {
    const serviceUrl = normaliseServiceUrl(input.serviceUrl);
    if (!serviceUrl) throw new Error('Registration has no valid service URL.');
    const previous = this.registration();
    const next: ClientRegistration = {
      clientCode: String(input.clientCode ?? '').trim(),
      clientName: String(input.clientName ?? '').trim(),
      serviceUrl,
      logoImage: normaliseOptionalUrl(input.logoImage),
      iconUrl: normaliseOptionalUrl(input.iconUrl),
      podApiUrl: String(input.podApiUrl ?? '').trim(),
      googleDrivePodUrl: String(input.googleDrivePodUrl ?? '').trim(),
      latestApkVersion: String(input.latestApkVersion ?? '').trim(),
      isForceUpdate: input.isForceUpdate === true,
      registeredAt: new Date().toISOString(),
    };
    const logoChanged = next.logoImage !== (previous?.logoImage ?? '');
    const iconChanged = next.iconUrl !== (previous?.iconUrl ?? '') || logoChanged;
    this.registration.set(next);
    await Preferences.set({ key: REGISTRATION_KEY, value: JSON.stringify(next) });
    if (logoChanged || (next.logoImage && !this.cachedLogo())) await this.cacheLogo(next.logoImage);
    if (iconChanged || !this.cachedIcon()) await this.cacheIcon(next);
    return next;
  }

  /** Forgets the registration and every cached image (back to the neutral default). Only "change registration" calls this. */
  async clear(): Promise<void> {
    this.registration.set(null);
    this.cachedLogo.set('');
    this.cachedIcon.set('');
    await Preferences.remove({ key: REGISTRATION_KEY });
    await this.removeImage(LOGO_KEY, 'logo');
    await this.removeImage(ICON_KEY, 'icon');
  }

  // ---- image cache -------------------------------------------------------------------------

  /** Downloads the logo once. Any failure leaves the remote-URL fallback in place and never throws. */
  private async cacheLogo(url: string): Promise<void> {
    this.cachedLogo.set('');
    await this.removeImage(LOGO_KEY, 'logo');
    if (!url) return;
    try {
      const dataUrl = await this.download(url);
      if (!dataUrl) return;
      this.cachedLogo.set(dataUrl);
      await this.writeImage(LOGO_KEY, 'logo', dataUrl);
    } catch { /* broken/blocked logo must never block registration */ }
  }

  /** Square icon: the client's iconUrl if present, otherwise generated (letterboxed on white) from the logo. */
  private async cacheIcon(reg: ClientRegistration): Promise<void> {
    this.cachedIcon.set('');
    await this.removeImage(ICON_KEY, 'icon');
    try {
      let dataUrl = reg.iconUrl ? await this.download(reg.iconUrl) : '';
      if (!dataUrl && this.cachedLogo()) dataUrl = await this.squareFromLogo(this.cachedLogo());
      if (!dataUrl) return;
      this.cachedIcon.set(dataUrl);
      await this.writeImage(ICON_KEY, 'icon', dataUrl);
    } catch { /* optional */ }
  }

  private squareFromLogo(logoDataUrl: string, size = 512): Promise<string> {
    return new Promise(resolve => {
      const img = new Image();
      img.onload = () => {
        try {
          const canvas = document.createElement('canvas');
          canvas.width = canvas.height = size;
          const ctx = canvas.getContext('2d');
          if (!ctx) return resolve('');
          ctx.fillStyle = '#ffffff';
          ctx.fillRect(0, 0, size, size);
          const pad = size * 0.1, box = size - pad * 2;
          const scale = Math.min(box / img.width, box / img.height);
          const w = img.width * scale, h = img.height * scale;
          ctx.drawImage(img, (size - w) / 2, (size - h) / 2, w, h);
          resolve(canvas.toDataURL('image/png'));
        } catch { resolve(''); }
      };
      img.onerror = () => resolve('');
      img.src = logoDataUrl;
    });
  }

  /** Fetches an image and returns it as a data URL, or '' when it is not a PNG/JPEG/WebP within the size limit. */
  private async download(url: string): Promise<string> {
    let bytes: Uint8Array;
    if (Capacitor.isNativePlatform()) {
      // Native HTTP avoids the WebView's CORS rules for an image hosted on another origin.
      const path = `${IMAGE_DIR}/download.tmp`;
      await Filesystem.downloadFile({ url, path, directory: Directory.Cache, recursive: true });
      try {
        const file = await Filesystem.readFile({ path, directory: Directory.Cache });
        const binary = atob(String(file.data));
        bytes = Uint8Array.from(binary, c => c.charCodeAt(0));
      } finally {
        await Filesystem.deleteFile({ path, directory: Directory.Cache }).catch(() => undefined);
      }
    } else {
      const response = await fetch(url);
      if (!response.ok) return '';
      bytes = new Uint8Array(await response.arrayBuffer());
    }
    if (bytes.length > MAX_IMAGE_BYTES) return '';
    const mime = sniffImageMime(bytes);
    return mime ? `data:${mime};base64,${toBase64(bytes)}` : '';
  }

  private async writeImage(key: string, name: string, dataUrl: string): Promise<void> {
    if (!Capacitor.isNativePlatform()) { await Preferences.set({ key, value: dataUrl }); return; }
    const mime = dataUrl.slice(5, dataUrl.indexOf(';'));
    await Filesystem.writeFile({ path: `${IMAGE_DIR}/${name}`, directory: Directory.Data, recursive: true, data: dataUrl.slice(dataUrl.indexOf(',') + 1) });
    await Preferences.set({ key, value: mime });
  }

  private async readImage(key: string, name: string): Promise<string> {
    const { value } = await Preferences.get({ key });
    if (!value) return '';
    if (!Capacitor.isNativePlatform()) return value;
    try {
      const file = await Filesystem.readFile({ path: `${IMAGE_DIR}/${name}`, directory: Directory.Data });
      return `data:${value};base64,${String(file.data)}`;
    } catch { return ''; }
  }

  private async removeImage(key: string, name: string): Promise<void> {
    await Preferences.remove({ key });
    if (Capacitor.isNativePlatform()) await Filesystem.deleteFile({ path: `${IMAGE_DIR}/${name}`, directory: Directory.Data }).catch(() => undefined);
  }
}
