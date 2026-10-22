import { Injectable, NgZone, inject } from '@angular/core';

const DEFAULT_MSG = 'Loading…';

/** Wait below this and no overlay is shown at all — fast calls stop flashing. */
const SHOW_DELAY_MS = 250;

/** Hard stop so a lost close() can never wedge the UI behind an overlay. */
const SAFETY_TIMEOUT_MS = 30000;

interface WaitToken { released: boolean; }

/**
 * Full-screen "please wait" overlay.
 *
 * Was a MatDialog opened and destroyed per API call: an overlay container,
 * focus trap and component instantiation every time, plus a 23 KB animated GIF.
 * Now it is one reused DOM node toggled outside Angular, so it costs nothing
 * per call and triggers no change detection.
 *
 * Reference counted: N concurrent requests show one overlay, and it only
 * disappears when the last one finishes.
 */
@Injectable({ providedIn: 'root' })
export class WaitDialogService {
  private zone = inject(NgZone);

  private host: HTMLElement | null = null;
  private label: HTMLElement | null = null;
  private pending = 0;
  private showTimer: any = null;
  private safetyTimer: any = null;
  private visible = false;

  /** Returns a token to hand back to closeModalDialog(). */
  public openWaitDialog(sUserWaitMsg?: string): WaitToken {
    const token: WaitToken = { released: false };
    this.pending++;

    if (this.pending === 1) {
      this.zone.runOutsideAngular(() => {
        clearTimeout(this.showTimer);
        this.showTimer = setTimeout(() => this.show(sUserWaitMsg || DEFAULT_MSG), SHOW_DELAY_MS);

        clearTimeout(this.safetyTimer);
        this.safetyTimer = setTimeout(() => this.forceHide(), SAFETY_TIMEOUT_MS);
      });
    }

    return token;
  }

  public closeModalDialog(oDialogRef: any): void {
    // Tokens are single-use; a double close must not drive the count negative.
    if (!oDialogRef || oDialogRef.released) { return; }
    oDialogRef.released = true;

    this.pending = Math.max(0, this.pending - 1);
    if (this.pending === 0) { this.forceHide(); }
  }

  /** Drops every outstanding request, e.g. when leaving a screen. */
  public reset(): void {
    this.pending = 0;
    this.forceHide();
  }

  private forceHide(): void {
    clearTimeout(this.showTimer);
    clearTimeout(this.safetyTimer);
    this.showTimer = null;
    this.safetyTimer = null;
    this.pending = 0;
    if (!this.visible || !this.host) { return; }
    this.visible = false;
    this.host.classList.remove('is-visible');
  }

  private show(message: string): void {
    const host = this.ensureHost();
    if (this.label) { this.label.textContent = message; }
    this.visible = true;
    host.classList.add('is-visible');
  }

  /** Builds the overlay once and reuses it for the life of the app. */
  private ensureHost(): HTMLElement {
    if (this.host) { return this.host; }

    const host = document.createElement('div');
    host.className = 'app-wait';
    host.setAttribute('role', 'status');
    host.setAttribute('aria-live', 'polite');

    const card = document.createElement('div');
    card.className = 'app-wait__card';

    const spinner = document.createElement('span');
    spinner.className = 'app-wait__spinner';
    spinner.setAttribute('aria-hidden', 'true');

    const label = document.createElement('span');
    label.className = 'app-wait__label';
    label.textContent = DEFAULT_MSG;

    card.appendChild(spinner);
    card.appendChild(label);
    host.appendChild(card);
    document.body.appendChild(host);

    this.host = host;
    this.label = label;
    return host;
  }
}
