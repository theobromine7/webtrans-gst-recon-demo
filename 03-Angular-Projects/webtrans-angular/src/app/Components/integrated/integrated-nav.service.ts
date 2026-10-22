import { Injectable } from '@angular/core';

@Injectable({
  providedIn: 'root',
})
export class IntegratedNavService {
  src: string | null = null;
  sessionId: string | null = null;

  setData(src: string, sessionId: string | null): void {
    this.src = src;
    this.sessionId = sessionId;
    // Persist to localStorage
    localStorage.setItem('integratedSrc', src);
    localStorage.setItem('integratedSessionId', sessionId || '');
  }

  loadFromStorage(): void {
    this.src = localStorage.getItem('integratedSrc');
    const sid = localStorage.getItem('integratedSessionId');
    this.sessionId = sid && sid.length > 0 ? sid : null;
  }

  clear(): void {
    this.src = null;
    this.sessionId = null;
    localStorage.removeItem('integratedSrc');
    localStorage.removeItem('integratedSessionId');
  }
}
