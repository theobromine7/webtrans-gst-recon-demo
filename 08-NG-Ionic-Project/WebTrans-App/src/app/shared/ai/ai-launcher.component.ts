import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit, computed, effect, inject, signal, untracked } from '@angular/core';
import { NavigationEnd, Router } from '@angular/router';
import { Subscription, filter } from 'rxjs';
import { IonIcon, MenuController } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { sparklesOutline } from 'ionicons/icons';
import { App } from '@capacitor/app';
import { Preferences } from '@capacitor/preferences';
import { AiFeatureConfigService } from 'src/framework/ai/ai-feature-config.service';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { AiChatService } from 'src/framework/ai/chat/ai-chat.service';
import { AiShellService } from 'src/framework/ai/ai-shell.service';
import { AiChatComponent } from './ai-chat.component';

const FAB_POS_KEY = 'webtrans.ai.fab.pos';

/**
 * App-wide AI entry point. Always mounted at the app shell (app.component), it:
 *  - loads/refreshes the active client's AI config (cold start, navigation, app resume),
 *  - clears chat state when the client changes so nothing leaks across clients,
 *  - shows a DRAGGABLE floating launcher (move anywhere, snap to either side, tuck into the
 *    edge as a peek handle) ONLY when chat is enabled for the client and a user is signed in,
 *  - hosts the chat overlay.
 */
@Component({
  selector: 'app-ai-launcher',
  standalone: true,
  imports: [CommonModule, IonIcon, AiChatComponent],
  template: `
    <ng-container *ngIf="showButton()">
      <!-- Draggable bubble (full-size, on the Home page) -->
      <button
        *ngIf="!tucked()"
        type="button"
        class="ai-fab"
        [class.open]="open()"
        [class.dragging]="dragging()"
        [style.left.px]="fabX()"
        [style.top.px]="fabY()"
        title="{{ aiConfig.assistantName() }}"
        aria-label="Open AI assistant (drag to move)"
        (pointerdown)="onPointerDown($event)"
        (pointermove)="onPointerMove($event)"
        (pointerup)="onPointerUp($event)"
        (pointercancel)="onPointerCancel($event)"
        (keyup.enter)="toggle()">
        <ion-icon name="sparkles-outline"></ion-icon>
        <span class="ai-fab-ring"></span>
      </button>

      <!-- Tucked peek handle (shown on every page except Home, or when manually tucked).
           Tap = open the chat; drag up/down = slide it along the edge. -->
      <button
        *ngIf="tucked()"
        type="button"
        class="ai-peek"
        [class.left]="side() === 'left' && !peekDragging()"
        [class.right]="side() === 'right' && !peekDragging()"
        [class.dragging]="peekDragging()"
        [style.top.px]="fabY()"
        [style.left.px]="peekDragging() ? fabX() : null"
        title="{{ aiConfig.assistantName() }}"
        aria-label="Open AI assistant"
        (pointerdown)="onPeekDown($event)"
        (pointermove)="onPeekMove($event)"
        (pointerup)="onPeekUp($event)"
        (pointercancel)="onPeekCancel($event)">
        <ion-icon name="sparkles-outline"></ion-icon>
      </button>
    </ng-container>

    <app-ai-chat [open]="open()" (closed)="open.set(false)"></app-ai-chat>
  `,
  styles: [`
    .ai-fab {
      position: fixed;
      z-index: 15000;
      width: 56px; height: 56px;
      border: none; border-radius: 50%;
      color: #fff;
      background: linear-gradient(140deg, #2a5ee0, #4f7cff);
      box-shadow: 0 6px 20px rgba(42, 94, 224, 0.5), 0 2px 6px rgba(0,0,0,0.25);
      display: grid; place-items: center;
      font-size: 26px; cursor: grab;
      touch-action: none;                 /* we own the gesture */
      transition: left 0.26s cubic-bezier(0.22,1,0.36,1), top 0.26s cubic-bezier(0.22,1,0.36,1), transform 0.18s ease, opacity 0.18s ease;
      animation: ai-fab-in 0.3s ease both;
    }
    .ai-fab.dragging { transition: transform 0.18s ease; cursor: grabbing; }
    .ai-fab:active { transform: scale(0.92); }
    .ai-fab.open { transform: scale(0.85); opacity: 0.55; }
    .ai-fab ion-icon { position: relative; z-index: 1; pointer-events: none; }
    .ai-fab-ring {
      position: absolute; inset: 0; border-radius: 50%; pointer-events: none;
      box-shadow: 0 0 0 0 rgba(79, 124, 255, 0.5);
      animation: ai-fab-pulse 2.6s infinite;
    }
    .ai-fab.dragging .ai-fab-ring { animation: none; }
    @keyframes ai-fab-pulse {
      0% { box-shadow: 0 0 0 0 rgba(79, 124, 255, 0.45); }
      70% { box-shadow: 0 0 0 14px rgba(79, 124, 255, 0); }
      100% { box-shadow: 0 0 0 0 transparent; }
    }
    @keyframes ai-fab-in { from { transform: scale(0); opacity: 0; } to { transform: scale(1); opacity: 1; } }

    /* Thin handle shown when the bubble is tucked off the edge */
    .ai-peek {
      position: fixed; z-index: 15000;
      width: 22px; height: 56px;
      border: none;
      color: #fff; font-size: 17px;
      background: linear-gradient(140deg, #2a5ee0, #4f7cff);
      box-shadow: 0 4px 14px rgba(42, 94, 224, 0.45);
      display: grid; place-items: center;
      cursor: pointer;
      touch-action: none;                 /* we own the vertical drag gesture */
      transition: width 0.15s ease;
      animation: ai-peek-in 0.22s ease both;
    }
    .ai-peek ion-icon { pointer-events: none; opacity: 0.92; }
    .ai-peek.right { right: 0; border-radius: 16px 0 0 16px; padding-right: 3px; }
    .ai-peek.left { left: 0; border-radius: 0 16px 16px 0; padding-left: 3px; }
    .ai-peek.right:hover { width: 28px; }
    .ai-peek.left:hover { width: 28px; }
    /* While being dragged out, the handle morphs into the full round bubble under the finger. */
    .ai-peek.dragging {
      right: auto; left: auto;                 /* positioned by inline left/top instead */
      width: 56px; height: 56px;
      border-radius: 50%;
      padding: 0; font-size: 26px;
      box-shadow: 0 6px 20px rgba(42, 94, 224, 0.55), 0 2px 6px rgba(0,0,0,0.25);
      transition: none; cursor: grabbing;
      animation: none;
    }
    @keyframes ai-peek-in { from { opacity: 0; } to { opacity: 1; } }
  `],
})
export class AiLauncherComponent implements OnInit, OnDestroy {
  readonly aiConfig = inject(AiFeatureConfigService);
  private readonly clientConfig = inject(ClientConfigService);
  private readonly storage = inject(LocalStorageService);
  private readonly chat = inject(AiChatService);
  private readonly router = inject(Router);
  private readonly menu = inject(MenuController);
  private readonly aiShell = inject(AiShellService);

  /** Shared with AppComponent's Back handler (so Back closes the sheet before leaving the page). */
  readonly open = this.aiShell.open;
  private readonly onDomainRoute = signal(this.isDomainUrl(this.router.url));
  /** True only on the Home page; elsewhere the bubble tucks to the edge as a peek handle. */
  readonly isHome = signal(this.isHomeUrl(this.router.url));
  private sub?: Subscription;
  private resumeHandle?: { remove: () => Promise<void> };
  private lastClient = '';

  // ---- draggable FAB state ----
  private readonly SIZE = 56;
  private readonly MARGIN = 12;
  readonly fabX = signal(-999);          // placed properly in ngOnInit
  readonly fabY = signal(-999);
  readonly side = signal<'left' | 'right'>('right');
  readonly hidden = signal(false);
  readonly dragging = signal(false);
  /** True while the user is pulling the edge peek back out (the handle morphs into the bubble). */
  readonly peekDragging = signal(false);
  /** Ephemeral: the user pulled the button off the edge on a non-Home page. Reset on navigation. */
  readonly pulledOut = signal(false);
  private drag?: { px: number; py: number; ox: number; oy: number; moved: boolean };
  private peekDrag?: { px: number; py: number; moved: boolean };
  private readonly onResize = () => this.clampIntoView();

  /** Show the edge peek (vs the full bubble) when off Home or manually hidden — unless the user
   *  has just pulled it back out onto the current page. */
  readonly tucked = computed(() => !this.pulledOut() && (this.hidden() || !this.isHome()));

  readonly showButton = computed(() =>
    this.onDomainRoute() &&
    this.aiConfig.isFeatureEnabled('chatAssistant') &&
    this.aiConfig.getFeatureSetting('chatAssistant', 'floatingButton', true) === true &&
    this.hasSession());

  constructor() {
    addIcons({ sparklesOutline });
    // Keep Android's Back-gesture exclusion zone on the button whenever the feature turns on/off or
    // the button switches between bubble and edge-peek. Position-only moves call syncExclusion()
    // directly at their rest points, so this effect does not track fabX/fabY (no per-frame churn).
    effect(() => {
      this.showButton();
      this.tucked();
      this.side();
      untracked(() => this.syncExclusion());
    });
  }

  async ngOnInit(): Promise<void> {
    await this.aiConfig.init();
    await this.syncClient();
    await this.loadPosition();
    window.addEventListener('resize', this.onResize);

    this.sub = this.router.events
      .pipe(filter((e): e is NavigationEnd => e instanceof NavigationEnd))
      .subscribe((e) => {
        const url = e.urlAfterRedirects || e.url;
        this.onDomainRoute.set(this.isDomainUrl(url));
        const home = this.isHomeUrl(url);
        this.isHome.set(home);
        this.pulledOut.set(false);                 // a page change re-tucks the button to the edge
        // Home -> restore the bubble on its side; any other page -> keep the peek Y in range.
        if (home) this.snapToSide(this.side());
        else this.fabY.set(this.clampY(this.fabY()));
        this.syncExclusion();
        void this.syncClient();
      });

    App.addListener('appStateChange', ({ isActive }) => { if (isActive) void this.syncClient(); })
      .then((h) => (this.resumeHandle = h)).catch(() => undefined);
  }

  ngOnDestroy(): void {
    this.sub?.unsubscribe();
    void this.resumeHandle?.remove();
    window.removeEventListener('resize', this.onResize);
    this.pushExclusion([]);                       // drop the Back-gesture exclusion zone
  }

  toggle(): void { this.open.update((v) => !v); }

  // ---- peek handle (edge) gesture ----

  /** Tap on the peek: open the chat straight away (one tap, no long-press needed). */
  private onPeekTap(): void { this.open.set(true); }

  onPeekDown(ev: PointerEvent): void {
    (ev.target as HTMLElement).setPointerCapture?.(ev.pointerId);
    this.setMenuSwipe(false);                                // don't let the side menu grab the edge drag
    this.peekDrag = { px: ev.clientX, py: ev.clientY, moved: false };
  }

  onPeekMove(ev: PointerEvent): void {
    if (!this.peekDrag) return;
    const dx = ev.clientX - this.peekDrag.px;
    const dy = ev.clientY - this.peekDrag.py;
    if (!this.peekDrag.moved && Math.hypot(dx, dy) < 6) return;   // tap vs drag threshold
    this.peekDrag.moved = true;
    this.peekDragging.set(true);
    // Follow the finger (the handle has morphed into the bubble), so the user can pull it out.
    this.fabX.set(this.clampX(ev.clientX - this.SIZE / 2));
    this.fabY.set(this.clampY(ev.clientY - this.SIZE / 2));
  }

  onPeekUp(ev: PointerEvent): void {
    const d = this.peekDrag; this.peekDrag = undefined;
    (ev.target as HTMLElement).releasePointerCapture?.(ev.pointerId);
    this.setMenuSwipe(true);
    if (!d) return;
    if (!d.moved) { this.onPeekTap(); return; }             // it was a tap -> open chat
    this.peekDragging.set(false);
    this.settleFromPeek();
  }

  onPeekCancel(ev: PointerEvent): void {
    this.peekDrag = undefined;
    this.peekDragging.set(false);
    (ev.target as HTMLElement).releasePointerCapture?.(ev.pointerId);
    this.setMenuSwipe(true);
  }

  /** After dragging the peek: if it was dropped back at the edge keep it tucked, otherwise it has
   *  been pulled onto the screen as a full bubble for this page. */
  private settleFromPeek(): void {
    const w = window.innerWidth;
    const offLeft = Math.max(0, -this.fabX());
    const offRight = Math.max(0, this.fabX() + this.SIZE - w);
    if (offLeft > this.SIZE * 0.3 || offRight > this.SIZE * 0.3) {
      this.side.set(offLeft >= offRight ? 'left' : 'right');
      this.pulledOut.set(false);                            // dropped back -> stay as the peek
      this.snapToSide(this.side());
    } else {
      this.pulledOut.set(true);                             // pulled out -> full bubble on this page
      this.hidden.set(false);
      const near: 'left' | 'right' = (this.fabX() + this.SIZE / 2) < w / 2 ? 'left' : 'right';
      this.side.set(near);
      this.snapToSide(near);
    }
    void this.persist();
    this.syncExclusion();
  }

  // ---- drag gesture ----

  onPointerDown(ev: PointerEvent): void {
    if (this.open()) return;
    (ev.target as HTMLElement).setPointerCapture?.(ev.pointerId);
    // Stop the side-menu's edge-swipe from opening while we drag the bubble (e.g. dragging
    // it off the left edge where the menu lives). Re-enabled on pointer up/cancel.
    this.setMenuSwipe(false);
    this.drag = { px: ev.clientX, py: ev.clientY, ox: this.fabX(), oy: this.fabY(), moved: false };
  }

  onPointerMove(ev: PointerEvent): void {
    if (!this.drag) return;
    const dx = ev.clientX - this.drag.px;
    const dy = ev.clientY - this.drag.py;
    if (!this.drag.moved && Math.hypot(dx, dy) < 6) return;   // tap vs drag threshold
    this.drag.moved = true;
    this.dragging.set(true);
    this.fabX.set(this.clampX(this.drag.ox + dx));
    this.fabY.set(this.clampY(this.drag.oy + dy));
  }

  onPointerUp(ev: PointerEvent): void {
    const d = this.drag; this.drag = undefined;
    (ev.target as HTMLElement).releasePointerCapture?.(ev.pointerId);
    this.setMenuSwipe(true);
    if (!d) return;
    if (!d.moved) { this.toggle(); return; }                  // it was a tap
    this.dragging.set(false);
    this.settle();
  }

  onPointerCancel(ev: PointerEvent): void {
    this.drag = undefined;
    this.dragging.set(false);
    (ev.target as HTMLElement).releasePointerCapture?.(ev.pointerId);
    this.setMenuSwipe(true);
    this.settle();
  }

  /** Toggle the side-menu edge-swipe so it never fights the bubble drag. Best-effort. */
  private setMenuSwipe(enable: boolean): void {
    try { void this.menu.swipeGesture(enable); } catch { /* no menu present */ }
  }

  /** After a drag: hide into the edge if pushed far enough off; otherwise snap to the near side. */
  private settle(): void {
    const w = window.innerWidth;
    const offLeft = Math.max(0, -this.fabX());
    const offRight = Math.max(0, this.fabX() + this.SIZE - w);
    const hideAt = this.SIZE * 0.3;
    if (offLeft > hideAt) { this.side.set('left'); this.hidden.set(true); this.pulledOut.set(false); }
    else if (offRight > hideAt) { this.side.set('right'); this.hidden.set(true); this.pulledOut.set(false); }
    else {
      const near: 'left' | 'right' = (this.fabX() + this.SIZE / 2) < w / 2 ? 'left' : 'right';
      this.side.set(near);
      this.snapToSide(near);
    }
    void this.persist();
    this.syncExclusion();
  }

  private snapToSide(side: 'left' | 'right'): void {
    const w = window.innerWidth;
    this.fabX.set(side === 'right' ? w - this.SIZE - this.MARGIN : this.MARGIN);
    this.fabY.set(this.clampY(this.fabY()));
  }

  // ---- bounds ----

  private clampX(x: number): number {
    // allow ~60% overflow past each edge so the user can push it off to hide
    return Math.max(-this.SIZE * 0.6, Math.min(window.innerWidth - this.SIZE * 0.4, x));
  }
  private clampY(y: number): number {
    const top = this.MARGIN + 44;                             // keep clear of the status bar / header
    const bottom = window.innerHeight - this.SIZE - this.MARGIN - 8;
    return Math.max(top, Math.min(bottom, y));
  }
  private clampIntoView(): void {
    if (this.hidden()) { this.fabY.set(this.clampY(this.fabY())); } else { this.snapToSide(this.side()); }
    this.syncExclusion();
  }

  // ---- persistence ----

  private async loadPosition(): Promise<void> {
    try {
      const { value } = await Preferences.get({ key: FAB_POS_KEY });
      const w = window.innerWidth;
      if (value) {
        const p = JSON.parse(value) as { side?: 'left' | 'right'; y?: number; hidden?: boolean };
        this.side.set(p.side === 'left' ? 'left' : 'right');
        this.fabY.set(this.clampY(typeof p.y === 'number' ? p.y : window.innerHeight - 160));
        this.hidden.set(!!p.hidden);
        this.fabX.set(this.side() === 'right' ? w - this.SIZE - this.MARGIN : this.MARGIN);
        return;
      }
    } catch { /* fall through to default */ }
    // default: bottom-right, above the safe area
    this.side.set('right');
    this.fabY.set(this.clampY(window.innerHeight - 160));
    this.fabX.set(window.innerWidth - this.SIZE - this.MARGIN);
  }

  private async persist(): Promise<void> {
    try {
      await Preferences.set({ key: FAB_POS_KEY, value: JSON.stringify({ side: this.side(), y: this.fabY(), hidden: this.hidden() }) });
    } catch { /* non-critical */ }
  }

  // ---- Android Back-gesture exclusion ----

  /** Push the current rectangles to the native bridge (physical px). No-op off Android / old API. */
  private pushExclusion(rects: number[][]): void {
    try { (window as { WebTransGestures?: { setRects?: (s: string) => void } }).WebTransGestures?.setRects?.(JSON.stringify(rects)); }
    catch { /* not running in the native WebView */ }
  }

  /** Mark where the button sits now as a system-gesture exclusion zone, so an edge touch on it is
   *  not swallowed by Android's Back swipe. Clears the zone when the button is not shown. */
  private syncExclusion(): void {
    if (!this.showButton()) { this.pushExclusion([]); return; }
    const dpr = window.devicePixelRatio || 1;
    const w = window.innerWidth;
    const pad = 16;
    const y = this.fabY();
    const top = Math.max(0, y - pad);
    const bottom = Math.min(window.innerHeight, y + this.SIZE + pad);
    let left: number, right: number;
    if (this.tucked()) {
      const PEEK = 26;                                  // peek handle width + a little slack
      if (this.side() === 'right') { left = w - PEEK; right = w; }
      else { left = 0; right = PEEK; }
    } else {
      const x = this.fabX();
      left = Math.max(0, x - pad);
      right = Math.min(w, x + this.SIZE + pad);
    }
    const rect = [Math.round(left * dpr), Math.round(top * dpr), Math.round(right * dpr), Math.round(bottom * dpr)];
    this.pushExclusion([rect]);
  }

  // ---- client/session plumbing (unchanged) ----

  private async syncClient(): Promise<void> {
    const client = (this.clientConfig.clientCode() || '').toLowerCase();
    if (client !== this.lastClient) {
      this.chat.reset();
      this.open.set(false);
      this.lastClient = client;
    }
    await this.aiConfig.syncForSession();
  }

  private hasSession(): boolean { return !!this.storage.getSessionData(); }
  private isDomainUrl(url: string): boolean { return (url || '').toLowerCase().includes('/domain'); }
  /** Home is /domain (which redirects to /domain/home) or /domain/home — nothing else. */
  private isHomeUrl(url: string): boolean {
    const p = (url || '').toLowerCase().split('?')[0].split('#')[0].replace(/\/+$/, '');
    return p === '/domain' || p === '/domain/home';
  }
}
