import { Preferences } from '@capacitor/preferences';
import { CLIENT_KEY_PREFIX } from './client-config.service';
import { environment } from 'src/environments/environment';
import { Injectable } from '@angular/core';
import { LogisticSessionData, ObjectReference, CoreSessionData, CoreSessionService } from '../core/core-models';

@Injectable({
  providedIn: 'root'
})
export class LocalStorageService {
  private currentAppVersion = environment.version;

  constructor() {}

  /* The client registration lives in Capacitor Preferences. On the web that plugin is backed by
     localStorage (CapacitorStorage.*), so a blanket clear() on logout would wipe it in a browser.
     On Android the keys are in SharedPreferences and never touched here. */
  private clearKeepingRegistration(): void {
    const keep: [string, string][] = [];
    for (let i = 0; i < localStorage.length; i++) {
      const key = localStorage.key(i);
      if (key?.startsWith('CapacitorStorage.' + CLIENT_KEY_PREFIX)) keep.push([key, localStorage.getItem(key) ?? '']);
    }
    localStorage.clear();
    keep.forEach(([key, value]) => localStorage.setItem(key, value));
  }

  clearInMemoryCache() {
    this.clearKeepingRegistration();
  }

  /** The stored session exactly as saved (no parsing), for cheap change detection. */
  public getRawSessionData(): string | null {
    return localStorage.getItem('LegacySessionData');
  }

  // Get session data sync
  public getSessionData(): LogisticSessionData | null {
    const raw = localStorage.getItem('LegacySessionData');
    if (!raw) return null;
    try {
      return JSON.parse(raw);
    } catch {
      return null;
    }
  }

  // Update session data
  public updateSessionData(updatedData: Partial<LogisticSessionData>): void {
    const raw = localStorage.getItem('LegacySessionData');
    let sessionData: LogisticSessionData = raw ? JSON.parse(raw) : {} as LogisticSessionData;
    sessionData = { ...sessionData, ...updatedData };
    localStorage.setItem('LegacySessionData', JSON.stringify(sessionData));
  }

  public clearData() {
    this.clearKeepingRegistration();
  }

  public saveData(key: string, value: any) {
    let jsonValue: string;
    try {
      jsonValue = typeof value === 'string' ? value : JSON.stringify(value);
    } catch {
      jsonValue = '';
    }
    localStorage.setItem(key, jsonValue);
  }

  public getData(key: string): string | null {
    return localStorage.getItem(key);
  }

  public removeData(key: string) {
    localStorage.removeItem(key);
  }

  public setDarkModePreference(isDark: boolean) {
    this.saveData('darkMode', isDark);
  }

  public getDarkModePreference(): boolean {
    const raw = this.getData('darkMode');
    if (raw === null) return false;
    if (raw === 'true') return true;
    if (raw === 'false') return false;
    try {
      return !!JSON.parse(raw);
    } catch {
      return false;
    }
  }
}
