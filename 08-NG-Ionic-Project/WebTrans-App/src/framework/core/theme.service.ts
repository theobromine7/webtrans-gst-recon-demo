import { Injectable } from '@angular/core';

export type ThemeMode = 'system' | 'light' | 'dark';

const MODE_KEY = 'themeMode';
/** Pre-2026-09 key: a plain boolean with no "follow the device" state. */
const LEGACY_KEY = 'darkMode';

/**
 * Light/dark palette.
 *
 * Default is 'system': the app follows the device setting and keeps following
 * it as the device flips (e.g. at sunset). Only an explicit toggle writes a
 * preference, and that preference then wins until cleared.
 *
 * Ionic's dark.class.css palette is imported in global.scss, so switching is
 * just the .ion-palette-dark class on <html>.
 */
@Injectable({ providedIn: 'root' })
export class ThemeService {
  private media = window.matchMedia('(prefers-color-scheme: dark)');
  private mode: ThemeMode = 'system';

  /** Call once at app start, before any screen renders. */
  init(): void {
    this.mode = this.readMode();
    this.apply();
    // Only meaningful while following the device.
    this.media.addEventListener('change', () => {
      if (this.mode === 'system') { this.apply(); }
    });
  }

  /** True when dark is currently showing, whatever the reason. */
  isDark(): boolean {
    return this.mode === 'system' ? this.media.matches : this.mode === 'dark';
  }

  /** Explicit user choice from the sidebar toggle. */
  setDark(dark: boolean): void {
    this.setMode(dark ? 'dark' : 'light');
  }

  /** Hands control back to the device setting. */
  useSystem(): void {
    this.setMode('system');
  }

  getMode(): ThemeMode {
    return this.mode;
  }

  setMode(mode: ThemeMode): void {
    this.mode = mode;
    try {
      if (mode === 'system') { localStorage.removeItem(MODE_KEY); }
      else { localStorage.setItem(MODE_KEY, mode); }
    } catch { /* private mode / storage disabled */ }
    this.apply();
  }

  private readMode(): ThemeMode {
    try {
      const stored = localStorage.getItem(MODE_KEY);
      if (stored === 'light' || stored === 'dark') { return stored; }

      /* Migrate the old boolean once. It had no "system" state, so a stored
         `false` used to pin everyone to light — drop it and follow the device
         unless the user had actually opted into dark. */
      const legacy = localStorage.getItem(LEGACY_KEY);
      localStorage.removeItem(LEGACY_KEY);
      if (legacy === 'true') {
        localStorage.setItem(MODE_KEY, 'dark');
        return 'dark';
      }
    } catch { /* ignore */ }
    return 'system';
  }

  private apply(): void {
    document.documentElement.classList.toggle('ion-palette-dark', this.isDark());
  }
}
