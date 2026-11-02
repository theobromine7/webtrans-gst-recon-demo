import { Component, inject, signal } from '@angular/core';
import { IonIcon, IonSpinner } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { arrowForward, checkmarkCircle, cloudDownloadOutline, refreshOutline, shieldCheckmark, sparkles } from 'ionicons/icons';
import { AppUpdateService } from 'src/framework/core/app-update.service';
import { NEUTRAL_MARK } from 'src/framework/core/client-config.service';

/**
 * The app-update card, in the app's own theme (light and dark):
 *   MAJOR (required) - covers the whole app; only "Update now" / "Check again", back leaves the app.
 *   MINOR (optional) - centred card over the dimmed app; "Update now" or "Maybe later" (not shown again for that version).
 */
@Component({
  selector: 'app-update-required',
  standalone: true,
  imports: [IonIcon, IonSpinner],
  template: `
    @if (update.required(); as r) {
      <div class="upd-overlay upd-major">
        <section class="upd-card" role="alertdialog" aria-modal="true" aria-labelledby="upd-title" aria-describedby="upd-lead">
          <header class="upd-hero">
            <span class="upd-orb upd-orb-a"></span><span class="upd-orb upd-orb-b"></span>
            <span class="upd-tile"><img [src]="mark" alt=""></span>
          </header>
          <div class="upd-body">
            <span class="upd-badge upd-badge-major"><ion-icon name="shield-checkmark"></ion-icon>Required update</span>
            <h2 id="upd-title">Update required</h2>
            <p id="upd-lead" class="upd-lead">This version of Rafai Connect is no longer supported. Install the update to keep working.</p>
            <div class="upd-versions" aria-label="Version change">
              @if (update.installedVersion) { <span class="upd-chip">v{{ update.installedVersion }}</span><ion-icon name="arrow-forward"></ion-icon> }
              <span class="upd-chip upd-chip-new">v{{ r.versionName }}</span>
            </div>
            @if (r.notes) {
              <div class="upd-notes"><h3><ion-icon name="sparkles"></ion-icon>What's new</h3><p>{{ r.notes }}</p></div>
            }
            <button class="upd-primary" (click)="update.openStore()"><ion-icon name="cloud-download-outline"></ion-icon>Update now</button>
            <button class="upd-secondary" [disabled]="checking()" (click)="recheck()">
              @if (checking()) { <ion-spinner name="crescent"></ion-spinner> } @else { <ion-icon name="refresh-outline"></ion-icon> }
              Check again
            </button>
          </div>
        </section>
      </div>
    }
    @if (!update.required()) { @if (update.offered(); as o) {
      <div class="upd-overlay upd-minor">
        <section class="upd-card" role="dialog" aria-modal="true" aria-labelledby="upd-title" aria-describedby="upd-lead">
          <header class="upd-hero">
            <span class="upd-orb upd-orb-a"></span><span class="upd-orb upd-orb-b"></span>
            <span class="upd-tile"><img [src]="mark" alt=""></span>
          </header>
          <div class="upd-body">
            <span class="upd-badge"><ion-icon name="checkmark-circle"></ion-icon>New version</span>
            <h2 id="upd-title">A new version is ready</h2>
            <p id="upd-lead" class="upd-lead">Update Rafai Connect to get the latest improvements. It only takes a moment.</p>
            <div class="upd-versions" aria-label="Version change">
              @if (update.installedVersion) { <span class="upd-chip">v{{ update.installedVersion }}</span><ion-icon name="arrow-forward"></ion-icon> }
              <span class="upd-chip upd-chip-new">v{{ o.versionName }}</span>
            </div>
            @if (o.notes) {
              <div class="upd-notes"><h3><ion-icon name="sparkles"></ion-icon>What's new</h3><p>{{ o.notes }}</p></div>
            }
            <button class="upd-primary" (click)="update.acceptOffer()"><ion-icon name="cloud-download-outline"></ion-icon>Update now</button>
            <button class="upd-secondary upd-plain" (click)="update.skipOffer()">Maybe later</button>
          </div>
        </section>
      </div>
    } }
  `,
  styles: [`
    .upd-overlay { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; padding: 20px;
      font-family: var(--ion-font-family, inherit); animation: upd-fade .22s ease-out both; }
    .upd-minor { z-index: 2147482000; background: rgba(8, 13, 30, .55); backdrop-filter: blur(6px); -webkit-backdrop-filter: blur(6px); }
    .upd-major { z-index: 2147483000; background: var(--ion-background-color, #f2f5fb); overflow: auto; }
    .upd-major::before { content: ''; position: absolute; inset: 0 0 auto 0; height: 46%; background: var(--app-hero); opacity: .14; pointer-events: none; }

    .upd-card { position: relative; width: 100%; max-width: 400px; margin: auto; overflow: hidden;
      background: var(--app-surface, #fff); color: var(--ion-text-color, #121a2f);
      border: 1px solid var(--app-border, #dfe4ef); border-radius: 24px; box-shadow: var(--app-shadow-lg, 0 18px 40px rgba(20,40,110,.18));
      animation: upd-rise .32s cubic-bezier(.2, .9, .3, 1.15) both; }

    .upd-hero { position: relative; height: 132px; background: var(--app-hero, linear-gradient(140deg, #0f2a8a, #1f4fd8 52%, #3f7bff));
      display: flex; align-items: center; justify-content: center; overflow: hidden; }
    .upd-orb { position: absolute; border-radius: 50%; background: rgba(255,255,255,.12); }
    .upd-orb-a { width: 180px; height: 180px; top: -90px; right: -50px; }
    .upd-orb-b { width: 120px; height: 120px; bottom: -70px; left: -30px; background: rgba(255,255,255,.08); }
    .upd-tile { position: relative; width: 76px; height: 76px; border-radius: 22px; background: #fff; display: grid; place-items: center;
      box-shadow: 0 10px 24px rgba(5, 14, 50, .35); animation: upd-float 3.2s ease-in-out infinite; }
    .upd-tile img { width: 54px; height: 54px; object-fit: contain; }
    .upd-badge { display: inline-flex; align-items: center; gap: 5px; margin: 0 0 10px; padding: 5px 11px 5px 9px; border-radius: 999px;
      font-size: 11.5px; font-weight: 800; letter-spacing: .04em; text-transform: uppercase;
      background: rgba(255, 175, 0, .14); color: #b77900; border: 1px solid rgba(255, 175, 0, .35); }
    .upd-badge ion-icon { font-size: 14px; }
    .upd-badge-major { background: rgba(var(--ion-color-danger-rgb, 235, 68, 90), .12); color: var(--ion-color-danger, #eb445a);
      border-color: rgba(var(--ion-color-danger-rgb, 235, 68, 90), .32); }
    :host-context(.ion-palette-dark) .upd-badge:not(.upd-badge-major) { color: #ffc24d; }

    .upd-body { padding: 22px 22px 18px; text-align: center; }
    h2 { margin: 0 0 8px; font-size: 21px; font-weight: 800; letter-spacing: -.01em; }
    .upd-lead { margin: 0 auto 16px; max-width: 320px; font-size: 14px; line-height: 1.55; color: var(--ion-color-medium, #6b7489); }

    .upd-versions { display: flex; align-items: center; justify-content: center; gap: 8px; margin-bottom: 16px; }
    .upd-versions ion-icon { font-size: 16px; color: var(--ion-color-medium, #6b7489); }
    .upd-chip { padding: 5px 11px; border-radius: 999px; font-size: 13px; font-weight: 700; background: var(--app-muted-bg, #eef1f8);
      color: var(--ion-color-medium, #6b7489); border: 1px solid var(--app-border, #dfe4ef); }
    .upd-chip-new { background: rgba(var(--ion-color-primary-rgb, 31,79,216), .12); color: var(--ion-color-primary, #1f4fd8);
      border-color: rgba(var(--ion-color-primary-rgb, 31,79,216), .28); }

    .upd-notes { text-align: left; margin: 0 0 18px; padding: 12px 14px; border-radius: 16px; background: var(--app-muted-bg, #eef1f8);
      border: 1px solid var(--app-border, #dfe4ef); max-height: 30vh; overflow: auto; }
    .upd-notes h3 { display: flex; align-items: center; gap: 6px; margin: 0 0 6px; font-size: 12px; font-weight: 800; letter-spacing: .06em;
      text-transform: uppercase; color: var(--ion-color-primary, #1f4fd8); }
    .upd-notes p { margin: 0; font-size: 13.5px; line-height: 1.55; white-space: pre-line; }

    button { width: 100%; height: 50px; border-radius: 15px; font: inherit; font-size: 15px; font-weight: 700; cursor: pointer;
      display: flex; align-items: center; justify-content: center; gap: 8px; transition: transform .12s ease, opacity .12s ease; }
    button:active { transform: scale(.98); }
    button ion-icon { font-size: 19px; }
    .upd-primary { border: 0; color: #fff; background: var(--app-hero, linear-gradient(140deg, #0f2a8a, #1f4fd8 52%, #3f7bff));
      box-shadow: 0 10px 22px rgba(31, 79, 216, .32); margin-bottom: 10px; }
    .upd-secondary { background: transparent; color: var(--ion-text-color, #121a2f); border: 1px solid var(--app-border, #dfe4ef); }
    .upd-secondary[disabled] { opacity: .6; }
    .upd-plain { border-color: transparent; color: var(--ion-color-medium, #6b7489); height: 42px; }
    ion-spinner { width: 18px; height: 18px; }

    @keyframes upd-fade { from { opacity: 0; } to { opacity: 1; } }
    @keyframes upd-rise { from { opacity: 0; transform: translateY(18px) scale(.97); } to { opacity: 1; transform: none; } }
    @keyframes upd-float { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-4px); } }
    @media (prefers-reduced-motion: reduce) { .upd-overlay, .upd-card, .upd-tile { animation: none; } }
  `],
})
export class UpdateRequiredComponent {
  readonly update = inject(AppUpdateService);
  readonly checking = signal(false);
  readonly mark = NEUTRAL_MARK;

  constructor() { addIcons({ arrowForward, checkmarkCircle, cloudDownloadOutline, refreshOutline, shieldCheckmark, sparkles }); }

  async recheck(): Promise<void> {
    this.checking.set(true);
    try { await this.update.check(true); } finally { this.checking.set(false); }
  }
}
