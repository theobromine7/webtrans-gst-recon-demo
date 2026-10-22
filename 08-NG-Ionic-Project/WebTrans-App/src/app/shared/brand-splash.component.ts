import { ChangeDetectionStrategy, Component, OnInit, inject, signal } from '@angular/core';
import { SplashScreen } from '@capacitor/splash-screen';
import { ClientConfigService } from 'src/framework/core/client-config.service';

const SHOW_MS = 800;
const FADE_MS = 300;

/**
 * Stage 2 of the launch: drawn by the web app as its first frame, on the same colour as the OS
 * splash (stage 1, the neutral W) so the hand-over looks like one animation.
 * Unregistered: the neutral mark. Registered: the client's cached logo and name.
 * It never blocks: the OS splash is released as soon as this is painted, and this hides itself after ~0.8 s.
 */
@Component({
  selector: 'app-brand-splash',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @if (visible()) {
      <div class="brand-splash" [class.leaving]="leaving()" role="presentation">
        <img class="mark" [src]="logo()" [alt]="config.clientName() || 'WebTrans'" (error)="onError()" />
        @if (config.isRegistered() && config.clientName()) { <p class="name">{{ config.clientName() }}</p> }
        <span class="loader" aria-hidden="true"></span>
      </div>
    }`,
  styles: [`
    .brand-splash {
      position: fixed; inset: 0; z-index: 99999; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 14px;
      background: var(--brand-splash-bg, #ffffff); opacity: 1; transition: opacity ${FADE_MS}ms ease;
    }
    .brand-splash.leaving { opacity: 0; pointer-events: none; }
    .mark { max-width: 55vw; max-height: 22vh; object-fit: contain; animation: pop 450ms ease-out both; }
    .name { margin: 0; font-size: 13px; letter-spacing: .04em; color: #64748b; }
    .loader { width: 22px; height: 22px; margin-top: 10px; border-radius: 50%; border: 2px solid rgba(100,116,139,.25); border-top-color: #FFAE02; animation: spin .8s linear infinite; }
    @media (prefers-color-scheme: dark) { .brand-splash { --brand-splash-bg: #0f172a; } .name { color: #94a3b8; } }
    @keyframes spin { to { transform: rotate(360deg); } }
    @keyframes pop { from { opacity: 0; transform: scale(.94); } to { opacity: 1; transform: none; } }
  `],
})
export class BrandSplashComponent implements OnInit {
  readonly config = inject(ClientConfigService);
  readonly visible = signal(true);
  readonly leaving = signal(false);
  private failed = signal(false);

  logo(): string { return this.failed() ? this.config.fallbackLogo : this.config.logoSrc(); }
  onError(): void { this.failed.set(true); }

  ngOnInit(): void {
    // Release the OS splash once this frame exists, then fade ourselves out.
    requestAnimationFrame(() => { void SplashScreen.hide({ fadeOutDuration: 150 }).catch(() => undefined); });
    setTimeout(() => this.leaving.set(true), SHOW_MS);
    setTimeout(() => this.visible.set(false), SHOW_MS + FADE_MS);
  }
}
