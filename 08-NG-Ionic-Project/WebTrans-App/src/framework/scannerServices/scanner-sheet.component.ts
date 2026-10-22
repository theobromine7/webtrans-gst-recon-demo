import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, Component, Input } from '@angular/core';
import { IonButton, IonIcon, IonProgressBar } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { alertCircleOutline, cameraOutline, cloudDownloadOutline, qrCodeOutline, settingsOutline } from 'ionicons/icons';
import { Observable } from 'rxjs';

export type ScannerSheetActionId = 'retry' | 'cancel' | 'manual' | 'continue' | 'settings' | 'close';

export interface ScannerSheetAction {
  id: ScannerSheetActionId;
  label: string;
  primary?: boolean;
}

export interface ScannerSheetState {
  kind: 'installing' | 'paused' | 'failed' | 'permission-explain' | 'permission-denied'
    | 'permission-blocked' | 'unsupported' | 'scan-failed';
  title: string;
  message: string;
  /** 0-100 while downloading; null shows an indeterminate bar; undefined hides it. */
  progress?: number | null;
  actions: ScannerSheetAction[];
}

/**
 * The single "preparing / problem" sheet of the shared scanner flow. It is only
 * shown by ScannerPromptService when something is actually happening (module
 * download, permission question, failure); a ready scanner opens directly.
 */
@Component({
  selector: 'app-scanner-sheet',
  standalone: true,
  imports: [CommonModule, IonButton, IonIcon, IonProgressBar],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <section class="scanner-sheet" *ngIf="state$ | async as state" role="dialog" aria-modal="true"
      [attr.aria-busy]="state.kind === 'installing'" aria-labelledby="scanner-sheet-title">
      <div class="scanner-sheet__icon" [attr.data-kind]="state.kind" aria-hidden="true">
        <ion-icon [name]="icon(state.kind)"></ion-icon>
      </div>
      <h2 id="scanner-sheet-title">{{ state.title }}</h2>
      <p class="scanner-sheet__message" role="status" aria-live="polite">{{ state.message }}</p>
      <div class="scanner-sheet__progress" *ngIf="state.progress !== undefined">
        <ion-progress-bar [type]="state.progress === null ? 'indeterminate' : 'determinate'"
          [value]="(state.progress || 0) / 100"></ion-progress-bar>
        <span *ngIf="state.progress !== null">{{ state.progress }}%</span>
      </div>
      <div class="scanner-sheet__actions">
        <ion-button *ngFor="let action of state.actions; trackBy: trackAction"
          [fill]="action.primary ? 'solid' : 'outline'" [color]="action.primary ? 'primary' : 'medium'"
          (click)="act(action.id)">
          {{ action.label }}
        </ion-button>
      </div>
    </section>
  `,
  styles: [`
    :host { display:block; }
    .scanner-sheet { padding:22px 20px calc(18px + var(--ion-safe-area-bottom, env(safe-area-inset-bottom, 0px))); color:var(--ion-text-color); background:var(--app-surface); text-align:center; }
    .scanner-sheet__icon { width:56px; height:56px; margin:0 auto 12px; border-radius:18px; display:grid; place-items:center; color:var(--ion-color-primary); background:rgba(var(--ion-color-primary-rgb), .12); }
    .scanner-sheet__icon ion-icon { font-size:28px; }
    .scanner-sheet__icon[data-kind=failed], .scanner-sheet__icon[data-kind=scan-failed], .scanner-sheet__icon[data-kind=permission-blocked], .scanner-sheet__icon[data-kind=unsupported] { color:var(--ion-color-danger); background:rgba(var(--ion-color-danger-rgb), .12); }
    .scanner-sheet__icon[data-kind=paused], .scanner-sheet__icon[data-kind=permission-denied] { color:var(--ion-color-warning-shade); background:rgba(var(--ion-color-warning-rgb), .16); }
    h2 { margin:0 0 6px; font-size:18px; font-weight:800; }
    .scanner-sheet__message { margin:0 auto; max-width:340px; color:var(--app-placeholder, var(--ion-color-medium)); font-size:14px; line-height:1.45; }
    .scanner-sheet__progress { margin:16px auto 0; max-width:340px; display:flex; align-items:center; gap:10px; }
    .scanner-sheet__progress ion-progress-bar { flex:1; height:6px; border-radius:99px; }
    .scanner-sheet__progress span { min-width:36px; font-size:12px; font-weight:750; text-align:right; }
    .scanner-sheet__actions { margin-top:18px; display:flex; flex-wrap:wrap; justify-content:center; gap:8px; }
    .scanner-sheet__actions ion-button { flex:1 1 120px; max-width:200px; min-height:46px; margin:0; --border-radius:14px; font-weight:700; text-transform:none; letter-spacing:0; }
  `],
})
export class ScannerSheetComponent {
  @Input() state$!: Observable<ScannerSheetState>;
  @Input() onAction: (action: ScannerSheetActionId) => void = () => {};

  constructor() {
    addIcons({ alertCircleOutline, cameraOutline, cloudDownloadOutline, qrCodeOutline, settingsOutline });
  }

  icon(kind: ScannerSheetState['kind']): string {
    switch (kind) {
      case 'installing': case 'paused': return 'cloud-download-outline';
      case 'permission-explain': case 'permission-denied': return 'camera-outline';
      case 'permission-blocked': return 'settings-outline';
      case 'unsupported': return 'qr-code-outline';
      default: return 'alert-circle-outline';
    }
  }

  act(action: ScannerSheetActionId): void { this.onAction(action); }

  trackAction = (_: number, action: ScannerSheetAction): string => action.id;
}
