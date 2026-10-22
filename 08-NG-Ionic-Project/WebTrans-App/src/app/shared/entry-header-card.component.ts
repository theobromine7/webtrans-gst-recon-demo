import { CommonModule } from '@angular/common';
import { Component, EventEmitter, Input, Output, ViewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { IonDatetime, IonIcon, IonModal, ToastController } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { calendarOutline, checkmarkOutline, chevronDownOutline, copyOutline, qrCodeOutline } from 'ionicons/icons';
import { formatAppDate, formatAppDateTime, parseAppDate } from './date-time';

export type EntryStatusColorKey = 'primary' | 'success' | 'warning' | 'danger' | 'neutral';

@Component({
  selector: 'app-entry-header-card',
  standalone: true,
  imports: [CommonModule, FormsModule, IonIcon, IonModal, IonDatetime],
  template: `
    <section class="entry-header-card" aria-label="Entry summary">
      <div class="entry-header-card__top">
        <span class="entry-status" [attr.data-color]="statusColorKey">
          <span class="entry-status__dot" aria-hidden="true"></span>{{ statusLabel }}
        </span>
        <button *ngIf="dateEditable; else staticDate" type="button" class="entry-date entry-date--picker"
          [attr.aria-label]="'Change ' + dateLabel + ', ' + formattedDate" (click)="openDatePicker()">
          <span class="entry-date__label">{{ dateLabel }}:</span>
          <ion-icon name="calendar-outline" aria-hidden="true"></ion-icon>
          <strong>{{ formattedDate }}</strong>
          <ion-icon class="entry-date__chevron" name="chevron-down-outline" aria-hidden="true"></ion-icon>
        </button>
        <ng-template #staticDate>
          <span class="entry-date">
            <span class="entry-date__label">{{ dateLabel }}:</span>
            <ion-icon name="calendar-outline" aria-hidden="true"></ion-icon>
            <strong>{{ formattedDate }}</strong>
          </span>
        </ng-template>
      </div>

      <!-- Skin, OK/Cancel buttons and backdrop come from AppDatePickerService,
           which normalises every ion-datetime inside an ion-modal. OK commits
           (ionChange) and closes the modal; Cancel closes without a change. -->
      <ion-modal #dateModal class="entry-date-modal">
        <ng-template>
          <ion-datetime [presentation]="datePresentation" hourCycle="h12" [value]="pickerValue"
            [min]="dateMin || undefined" [max]="dateMax || undefined"
            (ionChange)="onDatePicked($event)">
            <span slot="title">{{ dateLabel }}</span>
          </ion-datetime>
        </ng-template>
      </ion-modal>

      <div class="entry-header-card__divider"></div>

      <div class="entry-number-head">
        <div class="entry-number-meta">
          <span class="entry-number-label">{{ numberLabel }} <b *ngIf="numberRequired" aria-hidden="true">*</b></span>
          <span class="entry-mode-badge" [class.is-manual]="isManual">
            <span aria-hidden="true"></span>{{ isManual ? 'Manual' : 'Auto-generated' }}
          </span>
        </div>
        <div class="entry-number-actions">
          <label class="entry-manual-toggle" *ngIf="showManualToggle" [class.is-disabled]="!canToggleManual">
            <input type="checkbox" [checked]="isManual" [disabled]="!canToggleManual"
              (change)="manualChange.emit($any($event.target).checked)" />
            <span>{{ manualLabel }}</span>
          </label>
          <button *ngIf="showScanAction" type="button" class="entry-scan" [attr.aria-label]="scanLabel"
            [title]="scanLabel" (click)="scan.emit()">
            <ion-icon name="qr-code-outline" aria-hidden="true"></ion-icon>
          </button>
        </div>
      </div>

      <div class="entry-number-field" [class.is-editable]="numberEditable"
        [class.is-manual]="isManual" [class.has-error]="!!numberError">
        <input type="text" inputmode="numeric" [attr.aria-label]="numberLabel"
          [readonly]="!numberEditable" [value]="numberValue || ''"
          [placeholder]="numberPlaceholder"
          (input)="numberChange.emit($any($event.target).value)" />
        <button type="button" class="entry-copy" [disabled]="!numberValue" (click)="copyNumber()">
          <ion-icon [name]="copied ? 'checkmark-outline' : 'copy-outline'" aria-hidden="true"></ion-icon>
          {{ copied ? 'Copied' : 'Copy' }}
        </button>
      </div>
      <small class="entry-number-error" *ngIf="numberError" role="alert">{{ numberError }}</small>
    </section>
  `,
  styles: [`
    :host { display:block; width:100%; }
    .entry-header-card {
      box-sizing:border-box; width:100%; padding:14px 16px 16px; border:1px solid var(--app-border);
      border-radius:var(--app-radius); background:var(--app-surface); color:var(--ion-text-color);
      box-shadow:var(--app-shadow);
    }
    .entry-header-card__top, .entry-number-head { display:flex; align-items:center; justify-content:space-between; gap:12px; }
    .entry-status { min-height:30px; padding:0 11px; border:1px solid var(--app-border); border-radius:999px; display:inline-flex; flex:0 0 auto; align-items:center; gap:7px; background:var(--app-muted-bg); font-size:12px; font-weight:750; white-space:nowrap; }
    .entry-status__dot, .entry-mode-badge > span { width:7px; height:7px; flex:0 0 7px; border-radius:50%; background:var(--ion-color-medium); }
    .entry-status[data-color=primary] { color:var(--ion-color-primary); background:rgba(var(--ion-color-primary-rgb),.1); border-color:rgba(var(--ion-color-primary-rgb),.32); }
    .entry-status[data-color=primary] .entry-status__dot { background:var(--ion-color-primary); }
    .entry-status[data-color=success] { color:var(--ion-color-success); background:rgba(var(--ion-color-success-rgb),.1); border-color:rgba(var(--ion-color-success-rgb),.32); }
    .entry-status[data-color=success] .entry-status__dot { background:var(--ion-color-success); }
    .entry-status[data-color=warning] { color:var(--ion-color-warning-shade); background:rgba(var(--ion-color-warning-rgb),.12); border-color:rgba(var(--ion-color-warning-rgb),.36); }
    .entry-status[data-color=warning] .entry-status__dot { background:var(--ion-color-warning); }
    .entry-status[data-color=danger] { color:var(--ion-color-danger); background:rgba(var(--ion-color-danger-rgb),.1); border-color:rgba(var(--ion-color-danger-rgb),.32); }
    .entry-status[data-color=danger] .entry-status__dot { background:var(--ion-color-danger); }
    .entry-date { display:flex; align-items:center; justify-content:flex-end; gap:6px; min-width:0; color:var(--ion-color-medium); font-size:11px; text-transform:uppercase; letter-spacing:.04em; }
    .entry-date ion-icon { flex:0 0 auto; font-size:16px; color:var(--ion-color-primary); }
    .entry-date strong { color:var(--ion-text-color); font-size:13px; letter-spacing:0; white-space:nowrap; }
    .entry-date--picker { min-height:44px; margin:0 -8px 0 0; padding:0 8px; border:1px solid transparent; border-radius:var(--app-radius-sm); background:transparent; font:inherit; font-size:11px; cursor:pointer; }
    .entry-date--picker:active { background:var(--app-muted-bg); }
    .entry-date--picker:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:1px; }
    .entry-date__chevron { font-size:14px !important; color:var(--ion-color-medium) !important; }
    .entry-header-card__divider { height:1px; margin:10px 0 0; background:var(--app-border); }
    .entry-number-head { min-height:44px; flex-wrap:wrap; }
    .entry-number-meta { display:flex; align-items:center; flex-wrap:wrap; gap:7px; min-width:0; }
    .entry-number-label { font-size:11px; font-weight:800; text-transform:uppercase; letter-spacing:.055em; color:var(--ion-color-medium); }
    .entry-number-label b { color:var(--ion-color-danger); }
    .entry-mode-badge { min-height:22px; padding:0 8px; border-radius:999px; display:inline-flex; align-items:center; gap:5px; background:var(--app-muted-bg); color:var(--ion-color-medium); font-size:10px; font-weight:750; }
    .entry-mode-badge:not(.is-manual) > span { background:var(--ion-color-primary); }
    .entry-mode-badge.is-manual { color:var(--ion-color-warning-shade); background:rgba(var(--ion-color-warning-rgb),.12); }
    .entry-mode-badge.is-manual > span { background:var(--ion-color-warning); }
    .entry-number-actions { display:flex; align-items:center; gap:7px; margin-left:auto; }
    .entry-manual-toggle { min-height:44px; display:inline-flex; align-items:center; gap:8px; cursor:pointer; color:var(--ion-text-color); font-size:12px; font-weight:700; }
    .entry-manual-toggle input { width:16px; height:16px; margin:0; accent-color:var(--ion-color-primary); }
    .entry-manual-toggle.is-disabled { opacity:.55; cursor:default; }
    .entry-scan { width:44px; height:44px; flex:0 0 44px; padding:0; border:1px solid var(--app-border); border-radius:var(--app-radius-sm); display:grid; place-items:center; background:var(--app-surface); color:var(--ion-color-primary); }
    .entry-scan ion-icon { font-size:21px; }
    .entry-scan:active { background:var(--app-muted-bg); }
    /* One surface: the container paints the background and owns the only
       border; the input and the Copy button sit on it transparently. Auto
       numbers use the normal field surface, manual entry the muted one, so the
       state is readable at a glance without a second box appearing. */
    .entry-number-field { height:44px; min-height:44px; padding:2px 4px 2px 12px; display:flex; align-items:center; gap:8px; border:1px solid var(--app-border); border-radius:var(--app-radius-sm); background:var(--app-field-bg); transition:border-color 150ms ease-out; overflow:hidden; }
    .entry-number-field.is-manual { background:var(--app-muted-bg); }
    /* Focus is a border colour change only - no width change (which would shift
       the row) and no glow ring. */
    .entry-number-field:focus-within.is-editable { border-color:var(--ion-color-primary); }
    .entry-number-field.has-error { border-color:var(--ion-color-danger); }
    :host .entry-number-field > input { min-width:0; width:100%; height:38px !important; min-height:38px !important; flex:1; padding:0 !important; border:0 !important; border-radius:0 !important; outline:0 !important; box-shadow:none !important; appearance:none; background-color:transparent !important; background-image:none !important; color:var(--ion-text-color) !important; font:inherit; font-size:15px; font-weight:800; }
    .entry-number-field input::placeholder { color:var(--app-placeholder, var(--ion-color-medium)); font-weight:600; opacity:1; }
    .entry-number-field input[readonly] { cursor:default; }
    .entry-copy { min-width:74px; height:38px; min-height:38px; padding:0 11px; border:1px solid var(--app-border); border-radius:999px; display:inline-flex; align-items:center; justify-content:center; gap:6px; background:transparent; color:var(--ion-color-primary); font:inherit; font-size:12px; font-weight:750; }
    .entry-copy ion-icon { font-size:17px; }
    .entry-copy:active:not(:disabled) { background:var(--app-muted-bg); }
    .entry-copy:disabled { opacity:.45; }
    .entry-number-error { display:block; margin:6px 4px 0; color:var(--ion-color-danger); font-size:11px; }
    /* With the time shown ("02/10/2026 07:51 PM") the "CN Date:" label no
       longer fits beside the status on phones; the calendar icon carries it. */
    @media (max-width:440px) { .entry-date__label { display:none; } }
    @media (max-width:380px) {
      .entry-header-card { padding-inline:13px; }
      .entry-date__label { display:none; }
      .entry-date strong { font-size:12px; }
      .entry-number-head { gap:4px 10px; }
      .entry-number-meta { flex:1 1 170px; }
      .entry-manual-toggle { margin-left:auto; }
    }
  `],
})
export class EntryHeaderCardComponent {
  @Input() statusLabel = '';
  @Input() statusColorKey: EntryStatusColorKey = 'primary';
  @Input() dateLabel = 'Date';
  @Input() dateValue = '';
  /** When true the date is a button that opens a date + time picker. */
  @Input() dateEditable = false;
  /** Picker bounds, local 'YYYY-MM-DDTHH:mm'. */
  @Input() dateMin = '';
  @Input() dateMax = '';
  @Input() numberLabel = 'Number';
  @Input() numberValue: string | number | null | undefined = '';
  @Input() manualLabel = 'Is Manual';
  /** Only pages that support manual numbers today (CN, Short GC) show the checkbox. */
  @Input() showManualToggle = false;
  @Input() numberRequired = true;
  /** 'date' for pages whose document date has no time (picker and display). */
  @Input() datePresentation: 'date-time' | 'date' = 'date-time';
  @Input() isManual = false;
  @Input() canToggleManual = true;
  @Input() numberEditable = false;
  @Input() numberError = '';
  @Input() numberPlaceholder = 'Auto-generated on save';
  @Input() showScanAction = false;
  @Input() scanLabel = 'Scan';
  @Output() manualChange = new EventEmitter<boolean>();
  @Output() numberChange = new EventEmitter<string>();
  @Output() copy = new EventEmitter<string>();
  @Output() scan = new EventEmitter<void>();
  /** Emits the picked value as local 'YYYY-MM-DDTHH:mm'. */
  @Output() dateChange = new EventEmitter<string>();
  @ViewChild('dateModal') dateModal!: IonModal;
  copied = false;
  private copiedTimer?: ReturnType<typeof setTimeout>;

  constructor(private toastController: ToastController) {
    addIcons({ calendarOutline, chevronDownOutline, copyOutline, checkmarkOutline, qrCodeOutline });
  }

  /** The app standard (src/app/shared/date-time.ts): DD/MM/YYYY hh:mm AM, date only when there is no time. */
  get formattedDate(): string {
    return this.datePresentation === 'date' ? formatAppDate(this.dateValue) : formatAppDateTime(this.dateValue);
  }

  /** The value handed to ion-datetime: local 'YYYY-MM-DDTHH:mm', no time zone. */
  get pickerValue(): string | undefined {
    const parsed = parseAppDate(this.dateValue);
    if (!parsed) return undefined;
    const d = parsed.date, pad = (n: number) => String(n).padStart(2, '0');
    const day = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
    return this.datePresentation === 'date' ? day : `${day}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
  }

  async openDatePicker(): Promise<void> {
    if (!this.dateEditable) return;
    await this.dateModal.present();
  }

  onDatePicked(event: Event): void {
    const value = (event as CustomEvent).detail?.value;
    const picked = Array.isArray(value) ? value[0] : value;
    if (!picked) return;
    // ion-datetime may add seconds or an offset; pages store 'YYYY-MM-DDTHH:mm',
    // the same shape RafaiOrmWrapper.formatInputDateTime produces.
    this.dateChange.emit(String(picked).slice(0, this.datePresentation === 'date' ? 10 : 16));
  }

  async copyNumber(): Promise<void> {
    const value = String(this.numberValue || '').trim();
    if (!value) return;
    try {
      if (navigator.clipboard?.writeText) await navigator.clipboard.writeText(value);
      else this.legacyCopy(value);
    } catch {
      this.legacyCopy(value);
    }
    this.copy.emit(value);
    this.copied = true;
    clearTimeout(this.copiedTimer);
    this.copiedTimer = setTimeout(() => this.copied = false, 1500);
    const toast = await this.toastController.create({ message: 'Copied', duration: 1500, position: 'bottom' });
    await toast.present();
  }

  private legacyCopy(value: string): void {
    const field = document.createElement('textarea');
    field.value = value;
    field.style.position = 'fixed';
    field.style.opacity = '0';
    document.body.appendChild(field);
    field.select();
    document.execCommand('copy');
    field.remove();
  }
}
