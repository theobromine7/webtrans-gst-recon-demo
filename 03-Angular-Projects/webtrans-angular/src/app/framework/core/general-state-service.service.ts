import { Injectable } from '@angular/core';

@Injectable({
  providedIn: 'root'
})
export class GeneralStateService {

  private prefix = 'APP_STATE_';

  constructor() {}

  set<T>(key: string, value: T): void {
    sessionStorage.setItem(
      this.prefix + key,
      JSON.stringify(value)
    );
  }

  // 👈 Read once + auto clear
  getOnce<T>(key: string): T | null {
    const fullKey = this.prefix + key;
    const raw = sessionStorage.getItem(fullKey);

    if (!raw) return null;

    sessionStorage.removeItem(fullKey);   // 🔥 auto clear
    return JSON.parse(raw) as T;
  }

  get<T>(key: string): T | null {
    const raw = sessionStorage.getItem(this.prefix + key);
    return raw ? JSON.parse(raw) : null;
  }

  clear(key: string): void {
    sessionStorage.removeItem(this.prefix + key);
  }

  clearAll(): void {
    Object.keys(sessionStorage)
      .filter(k => k.startsWith(this.prefix))
      .forEach(k => sessionStorage.removeItem(k));
  }
}
