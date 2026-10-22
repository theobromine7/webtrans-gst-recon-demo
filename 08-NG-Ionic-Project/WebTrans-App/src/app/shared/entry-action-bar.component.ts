import { CommonModule } from '@angular/common';
import { Component, EventEmitter, Input, Output } from '@angular/core';
import { Router } from '@angular/router';
import { IonButton, IonFooter, IonIcon } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { printOutline, saveOutline } from 'ionicons/icons';

/**
 * The bottom action bar of every entry page: a secondary button (Cancel, or
 * the page's own "Back to list"), optionally Save & Print, and Save.
 *
 * Sizes are fixed here once: bar 8px x 12px padding (+ safe area, so about
 * 56px), buttons 40px high, 14px semi-bold, 18px icons, 12px radius, 8px gap,
 * 1px outline. Save takes the remaining width on phones; from 768px the bar is
 * held to the page width and the content-sized buttons sit on the right.
 * Disabled / busy states only change colour, never size.
 *
 * Extra page actions can be projected between the secondary and Save buttons:
 *   <app-entry-action-bar ...><ion-button extraAction fill="outline">Approve</ion-button></app-entry-action-bar>
 */
@Component({
  selector: 'app-entry-action-bar',
  standalone: true,
  imports: [CommonModule, IonFooter, IonButton, IonIcon],
  template: `
    <ion-footer class="ion-no-border entry-action-bar" [class.is-behind-popup]="inert">
      <div class="entry-action-bar__row">
        <ion-button *ngIf="showCancel" class="entry-action-bar__cancel" fill="outline" color="medium"
          [disabled]="inert || busy || cancelDisabled" (click)="onCancel()">
          {{ cancelLabel }}
        </ion-button>
        <ng-content select="[extraAction]"></ng-content>
        <ion-button *ngIf="showSaveAndPrint" class="entry-action-bar__print" fill="outline" color="primary"
          [disabled]="inert || busy || saveDisabled" (click)="saveAndPrint.emit()">
          <ion-icon slot="start" name="print-outline" aria-hidden="true"></ion-icon>{{ printLabel }}
        </ion-button>
        <ion-button *ngIf="showSave" class="entry-action-bar__primary" [color]="saveColor"
          [disabled]="inert || busy || saveDisabled" [attr.aria-busy]="busy || null" (click)="save.emit()">
          <ion-icon slot="start" [name]="saveIcon" aria-hidden="true"></ion-icon>{{ saveLabel }}
        </ion-button>
      </div>
    </ion-footer>
  `,
  styles: [`
    :host { display:block; }
    .entry-action-bar { background:var(--app-surface); border-top:1px solid var(--app-border); box-shadow:0 -6px 18px rgba(16,24,40,.06); }
    .entry-action-bar__row {
      display:flex; align-items:center; gap:8px; box-sizing:border-box;
      padding:8px 12px calc(8px + var(--ion-safe-area-bottom, env(safe-area-inset-bottom, 0px)));
    }
    .entry-action-bar__row ion-button,
    .entry-action-bar__row ::ng-deep ion-button[extraAction] {
      flex:0 0 auto; margin:0; height:40px; min-height:40px;
      --border-radius:12px; --border-width:1px; --box-shadow:none;
      --padding-start:14px; --padding-end:14px; --padding-top:0; --padding-bottom:0;
      font-size:14px; font-weight:600; text-transform:none; letter-spacing:0;
    }
    .entry-action-bar__row ion-button::part(native),
    .entry-action-bar__row ::ng-deep ion-button[extraAction]::part(native) { white-space:nowrap; }
    .entry-action-bar__row ion-icon,
    .entry-action-bar__row ::ng-deep ion-button[extraAction] ion-icon { font-size:18px; margin-inline-end:6px; }
    /* Save takes what is left on a phone. */
    .entry-action-bar__primary { flex:1 1 auto !important; min-width:96px; }
    /* Dimmed and inert while a sheet is open: ion-footer is a sibling of
       ion-content, so a backdrop inside the content cannot cover it. */
    .entry-action-bar.is-behind-popup { opacity:.35; filter:blur(2px); pointer-events:none; }
    @media (max-width:360px) {
      .entry-action-bar__row { gap:6px; padding-inline:10px; }
      .entry-action-bar__row ion-button { --padding-start:11px; --padding-end:11px; }
    }
    @media (min-width:768px) {
      .entry-action-bar__row { max-width:760px; margin:0 auto; justify-content:flex-end; }
      .entry-action-bar__primary { flex:0 0 auto !important; min-width:140px; }
    }
  `],
})
export class EntryActionBarComponent {
  /** True while a modal/sheet is open: the bar is dimmed and cannot be tapped. */
  @Input() inert = false;
  @Input() busy = false;
  @Input() saveDisabled = false;
  @Input() showCancel = true;
  /** Only pages that have a save-then-print flow (CN, Short GC). */
  @Input() showSaveAndPrint = false;
  @Input() showSave = true;
  @Input() cancelLabel = 'Cancel';
  @Input() printLabel = 'Save & Print';
  @Input() saveLabel = 'Save';
  @Input() saveIcon = 'save-outline';
  @Input() saveColor = 'primary';
  @Input() cancelDisabled = false;
  /** Where the secondary button goes when the page has no handler of its own (was routerLink). */
  @Input() cancelRoute = '';
  @Output() cancel = new EventEmitter<void>();
  @Output() saveAndPrint = new EventEmitter<void>();
  @Output() save = new EventEmitter<void>();

  constructor(private router: Router) {
    addIcons({ printOutline, saveOutline });
  }

  onCancel(): void {
    if (this.cancelRoute && !this.cancel.observed) { void this.router.navigateByUrl(this.cancelRoute); return; }
    this.cancel.emit();
  }
}
