import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, ChangeDetectorRef, Component, EventEmitter, Input, Output } from '@angular/core';
import { IonDatetime, IonIcon, IonModal } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { arrowForwardOutline, calendarOutline } from 'ionicons/icons';
import { AppDatePipe } from './date-time';

export interface ListDateRange {
  /** yyyy-MM-dd, the shape the list SPs take for @dFromDate / @dToDate. */
  from: string;
  to: string;
}

export interface ListDatePreset {
  label: string;
  /** From = today minus this many days, To = today. */
  days: number;
}

/** Quick ranges under the date card. 7 Days is the list default. */
export const LIST_DATE_PRESETS: readonly ListDatePreset[] = [
  { label: 'Today', days: 0 },
  { label: '7 Days', days: 7 },
  { label: '30 Days', days: 30 },
];

const pad = (n: number) => String(n).padStart(2, '0');
export function toIsoDate(date: Date): string {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}
export function daysAgo(days: number): string {
  const date = new Date();
  date.setDate(date.getDate() - days);
  return toIsoDate(date);
}

/**
 * Date range card for list pages: one full-width card with a calendar icon and
 * two equal halves, From and To (muted label above a dd/MM/yyyy value, 44px+
 * tap targets), an arrow between them, and optional quick chips (Today /
 * 7 Days / 30 Days) below. Tapping a half opens the date picker.
 *
 * The page owns the dates (it sends them to the list SP); this only edits them
 * and emits rangeChange. Used by app-list-filter-bar.
 *
 * allMode: the list is not date filtered (e.g. CN List Open tab until the user picks
 * a range): both halves read "All dates" and the optional All chip is selected.
 * Picking a date or a chip emits the range; the All chip emits { from: '', to: '' }.
 */
@Component({
  selector: 'app-list-date-range',
  standalone: true,
  imports: [CommonModule, IonIcon, IonModal, IonDatetime, AppDatePipe],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="ldr">
      <ion-icon class="ldr__icon" name="calendar-outline" aria-hidden="true"></ion-icon>
      <button type="button" class="ldr__half" (click)="editing = 'from'" [attr.aria-label]="'From date ' + (from | appDate)">
        <span class="ldr__label">From</span>
        <span class="ldr__value">{{ allMode ? 'All dates' : (from | appDate) }}</span>
      </button>
      <ion-icon class="ldr__arrow" name="arrow-forward-outline" aria-hidden="true"></ion-icon>
      <button type="button" class="ldr__half" (click)="editing = 'to'" [attr.aria-label]="'To date ' + (to | appDate)">
        <span class="ldr__label">To</span>
        <span class="ldr__value">{{ allMode ? 'All dates' : (to | appDate) }}</span>
      </button>
    </div>
    <div class="ldr__presets" *ngIf="presets.length" role="group" aria-label="Quick date range">
      <button type="button" class="ldr__chip" *ngIf="showAll" [class.is-active]="allMode" [attr.aria-pressed]="allMode"
        (click)="selectAll()">All</button>
      <button type="button" class="ldr__chip" *ngFor="let preset of presets"
        [class.is-active]="isPreset(preset)" [attr.aria-pressed]="isPreset(preset)"
        (click)="applyPreset(preset)">{{ preset.label }}</button>
    </div>
    <ion-modal [isOpen]="editing !== null" (didDismiss)="editing = null">
      <ng-template>
        <ion-datetime presentation="date"
          [value]="editing === 'from' ? from : to"
          [min]="editing === 'to' ? from : null"
          [max]="editing === 'from' ? to : today"
          (ionChange)="onPicked($event)"></ion-datetime>
      </ng-template>
    </ion-modal>
  `,
  styles: [`
    :host { display:block; min-width:0; }
    /* Same surface, border and radius family as the list cards. */
    .ldr {
      display:flex; align-items:center; gap:4px; min-height:52px; padding:0 4px 0 12px; box-sizing:border-box;
      background:var(--app-surface); border:1px solid var(--app-border); border-radius:12px;
    }
    .ldr__icon { flex:0 0 auto; font-size:20px; color:var(--ion-color-primary); margin-right:4px; }
    .ldr__half {
      flex:1 1 0; min-width:0; min-height:48px; display:flex; flex-direction:column; justify-content:center;
      align-items:flex-start; gap:2px; padding:4px 8px; border:0; border-radius:8px; background:transparent;
      color:var(--ion-text-color); font:inherit; text-align:left; cursor:pointer;
    }
    .ldr__half:active { background:var(--app-muted-bg); }
    .ldr__half:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:-2px; }
    .ldr__label { font-size:11px; font-weight:600; line-height:1; color:var(--ion-color-medium); text-transform:uppercase; letter-spacing:.04em; }
    .ldr__value { font-size:14px; font-weight:700; line-height:1.2; white-space:nowrap; font-variant-numeric:tabular-nums; }
    .ldr__arrow { flex:0 0 auto; font-size:16px; color:var(--ion-color-medium); }
    .ldr__presets { display:flex; gap:8px; margin-top:8px; }
    .ldr__chip {
      position:relative; flex:0 0 auto; height:28px; padding:0 12px; border-radius:999px; box-sizing:border-box;
      border:1px solid var(--app-border); background:var(--app-surface); color:var(--ion-color-medium);
      font:inherit; font-size:12px; font-weight:650; line-height:1; cursor:pointer;
      transition:background-color 200ms ease, color 200ms ease, border-color 200ms ease;
    }
    /* 28px visible, 44px to the finger. */
    .ldr__chip::after { content:''; position:absolute; inset:-8px 0; }
    .ldr__chip.is-active { background:var(--ion-color-primary); border-color:var(--ion-color-primary); color:var(--ion-color-primary-contrast); }
    .ldr__chip:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:1px; }
    @media (max-width:360px) { .ldr { padding-left:10px; } .ldr__value { font-size:13px; } .ldr__half { padding-inline:6px; } }
    @media (prefers-reduced-motion: reduce) { .ldr__chip { transition:none; } }
  `],
})
export class ListDateRangeComponent {
  @Input() from = daysAgo(7);
  @Input() to = toIsoDate(new Date());
  /** Quick chips under the card; pass [] to hide them. */
  @Input() presets: readonly ListDatePreset[] = LIST_DATE_PRESETS;
  /** List is not date filtered: show "All dates", no preset selected. */
  @Input() allMode = false;
  /** Show an "All" chip that clears the range (emits empty from / to). */
  @Input() showAll = false;
  @Output() rangeChange = new EventEmitter<ListDateRange>();

  readonly today = toIsoDate(new Date());
  editing: 'from' | 'to' | null = null;

  constructor(private cdr: ChangeDetectorRef) {
    addIcons({ calendarOutline, arrowForwardOutline });
  }

  isPreset(preset: ListDatePreset): boolean {
    return !this.allMode && this.to === this.today && this.from === daysAgo(preset.days);
  }

  selectAll(): void {
    if (this.allMode) { return; }
    this.cdr.markForCheck();
    this.rangeChange.emit({ from: '', to: '' });
  }

  applyPreset(preset: ListDatePreset): void {
    if (this.isPreset(preset)) { return; }   // in allMode a preset always applies
    this.from = daysAgo(preset.days);
    this.to = this.today;
    this.emit();
  }

  onPicked(event: Event): void {
    const value = (event as CustomEvent).detail?.value;
    const picked = String(Array.isArray(value) ? value[0] : value || '').slice(0, 10);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(picked) || !this.editing) { return; }
    if (this.editing === 'from') { this.from = picked; } else { this.to = picked; }
    if (this.from > this.to) { [this.from, this.to] = [this.to, this.from]; }
    this.editing = null;
    this.emit();
  }

  private emit(): void {
    this.cdr.markForCheck();
    this.rangeChange.emit({ from: this.from, to: this.to });
  }
}
