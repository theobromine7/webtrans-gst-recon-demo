import { Injectable, signal } from '@angular/core';

/**
 * Owns the single app-wide "is the AI chat sheet open" flag. It lives in a service (not in the
 * launcher component) so the global hardware-Back handler in AppComponent can see the sheet and
 * close it first — instead of navigating the page behind it and eventually exiting the app.
 */
@Injectable({ providedIn: 'root' })
export class AiShellService {
  /** True while the full-screen chat sheet is open. The launcher binds its overlay to this. */
  readonly open = signal(false);

  toggle(): void { this.open.update((v) => !v); }
  show(): void { this.open.set(true); }
  close(): void { this.open.set(false); }
}
