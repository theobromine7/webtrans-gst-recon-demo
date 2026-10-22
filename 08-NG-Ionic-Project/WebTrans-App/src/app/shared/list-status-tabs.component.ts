import { CommonModule } from '@angular/common';
import {
  AfterViewChecked, ChangeDetectionStrategy, Component, ElementRef, EventEmitter, Input, Output, QueryList, ViewChildren,
} from '@angular/core';

export interface ListStatusTab {
  value: string;
  label: string;
  /** Shown beside the label, e.g. "Open 12". Omit when the count is not known. */
  count?: number | null;
  /** Shown instead of count when set, e.g. "200+" for a capped list. */
  countLabel?: string;
}

/**
 * Compact status filter for list pages (Open / Closed, All / Pending / ...).
 *
 * Two options render as a content-sized segmented control; three or more as a
 * horizontally scrolling row of chips that never truncates its labels and
 * keeps the active chip in view. Both are 32px high, a proper tablist (arrow
 * keys, Home/End, aria-selected) with the tap area padded to 44px.
 */
@Component({
  selector: 'app-list-status-tabs',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="status-tabs" [class.status-tabs--chips]="!fill && options.length > 2" [class.status-tabs--fill]="fill"
      role="tablist" [attr.aria-label]="ariaLabel">
      <span class="status-tabs__thumb" *ngIf="fill && activeIndex >= 0" aria-hidden="true"
        [style.width]="'calc((100% - 4px) / ' + options.length + ')'"
        [style.transform]="'translateX(' + activeIndex * 100 + '%)'"></span>
      <button #tab type="button" class="status-tab" role="tab" *ngFor="let option of options; let i = index; trackBy: trackOption"
        [class.is-active]="option.value === value" [attr.aria-selected]="option.value === value"
        [attr.tabindex]="option.value === value ? 0 : -1"
        (click)="select(option.value)" (keydown)="onKeydown($event, i)">
        <span class="status-tab__label">{{ option.label }}</span>
        <span class="status-tab__count" *ngIf="countFor(option) !== null">{{ option.countLabel ?? countFor(option) }}</span>
      </button>
    </div>
  `,
  styles: [`
    :host { display:block; min-width:0; }
    .status-tabs {
      display:inline-flex; max-width:100%; padding:2px; gap:2px; box-sizing:border-box;
      border:1px solid var(--app-border); border-radius:10px; background:var(--app-muted-bg);
      overflow-x:auto; scrollbar-width:none; -webkit-overflow-scrolling:touch; vertical-align:top;
    }
    .status-tabs::-webkit-scrollbar { display:none; }
    .status-tab {
      position:relative; flex:0 0 auto; display:inline-flex; align-items:center; gap:6px;
      height:28px; padding:0 12px; border:0; border-radius:8px; background:transparent;
      color:var(--ion-color-medium); font:inherit; font-size:13px; font-weight:650; line-height:1;
      white-space:nowrap; cursor:pointer; transition:background-color 150ms ease, color 150ms ease;
    }
    /* 28px visible, 44px to the finger. */
    .status-tab::after { content:''; position:absolute; inset:-8px 0; }
    .status-tab.is-active { background:rgba(var(--ion-color-primary-rgb), .14); color:var(--ion-color-primary); }
    .status-tab:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:1px; }
    .status-tab__count {
      min-width:18px; padding:2px 5px; border-radius:999px; box-sizing:border-box; text-align:center;
      background:rgba(var(--ion-text-color-rgb), .07); font-size:11px; font-weight:750;
    }
    .status-tab.is-active .status-tab__count { background:rgba(var(--ion-color-primary-rgb), .16); }
    /* Three or more statuses: separate chips in one scrolling row. */
    .status-tabs--chips { display:flex; padding:0; gap:6px; border:0; border-radius:0; background:transparent; }
    .status-tabs--chips .status-tab { height:32px; border:1px solid var(--app-border); border-radius:999px; background:var(--app-surface); }
    .status-tabs--chips .status-tab.is-active { border-color:rgba(var(--ion-color-primary-rgb), .35); background:rgba(var(--ion-color-primary-rgb), .14); }
    /* fill: full-width segmented control, equal halves, 40px; the active half is
       a filled accent thumb that slides between options (200ms). */
    .status-tabs--fill {
      position:relative; display:flex; width:100%; height:40px; padding:2px; gap:0; overflow:hidden;
      border-radius:12px; background:var(--app-surface);
    }
    .status-tabs__thumb {
      position:absolute; top:2px; bottom:2px; left:2px; border-radius:10px;
      background:var(--ion-color-primary); box-shadow:0 2px 8px rgba(var(--ion-color-primary-rgb), .3);
      transition:transform 200ms ease;
    }
    .status-tabs--fill .status-tab {
      z-index:1; flex:1 1 0; min-width:0; height:100%; justify-content:center; border-radius:10px;
      font-size:14px; transition:color 200ms ease;
    }
    .status-tabs--fill .status-tab::after { inset:-2px 0; }
    .status-tabs--fill .status-tab.is-active { background:transparent; color:var(--ion-color-primary-contrast); }
    .status-tabs--fill .status-tab__count { background:rgba(var(--ion-text-color-rgb), .08); transition:background-color 200ms ease; }
    .status-tabs--fill .status-tab.is-active .status-tab__count { background:rgba(255, 255, 255, .22); color:inherit; }
    .status-tabs--fill .status-tab:focus-visible { outline-offset:-3px; }
    @media (prefers-reduced-motion: reduce) { .status-tab, .status-tabs__thumb, .status-tabs--fill .status-tab__count { transition:none; } }
  `],
})
export class ListStatusTabsComponent implements AfterViewChecked {
  @Input() options: readonly ListStatusTab[] = [];
  @Input() value = '';
  @Input() ariaLabel = 'Status';
  /** Rows loaded for the active status. Lists only fetch the active status, so
   *  the others show no count unless their option carries one. */
  @Input() activeCount: number | null | undefined = null;
  /** Full-width segmented control with a sliding filled thumb (list filter bar). */
  @Input() fill = false;
  @Output() valueChange = new EventEmitter<string>();
  @ViewChildren('tab') private tabs!: QueryList<ElementRef<HTMLButtonElement>>;
  private scrolledTo = '';

  get activeIndex(): number {
    return this.options.findIndex(o => o.value === this.value);
  }

  countFor(option: ListStatusTab): number | null {
    if (option.count !== null && option.count !== undefined) { return option.count; }
    return option.value === this.value && this.activeCount !== null && this.activeCount !== undefined ? this.activeCount : null;
  }

  select(value: string): void {
    if (value === this.value) { return; }
    this.value = value;
    this.valueChange.emit(value);
  }

  /** Keep the active chip visible when the row scrolls (only when it changes). */
  ngAfterViewChecked(): void {
    if (this.scrolledTo === this.value) { return; }
    this.scrolledTo = this.value;
    const index = this.options.findIndex(o => o.value === this.value);
    this.tabs?.get(index)?.nativeElement.scrollIntoView?.({ block: 'nearest', inline: 'nearest' });
  }

  onKeydown(event: KeyboardEvent, index: number): void {
    const count = this.options.length;
    let target = index;
    if (event.key === 'ArrowRight') { target = (index + 1) % count; }
    else if (event.key === 'ArrowLeft') { target = (index - 1 + count) % count; }
    else if (event.key === 'Home') { target = 0; }
    else if (event.key === 'End') { target = count - 1; }
    else { return; }
    event.preventDefault();
    this.select(this.options[target].value);
    this.tabs.get(target)?.nativeElement.focus();
  }

  trackOption = (_: number, option: ListStatusTab): string => option.value;
}

/** The Open / Closed pair used by most transaction lists. */
export const OPEN_CLOSED_TABS: readonly ListStatusTab[] = [
  { value: 'open', label: 'Open' },
  { value: 'closed', label: 'Closed' },
];

/**
 * Copy of tabs with per-tab counts (e.g. Open 28, Closed 0); a missing count shows none.
 * rowCap: the list SP returns at most this many rows, so a count that reaches it shows "200+".
 */
export function tabsWithCounts(tabs: readonly ListStatusTab[], counts: Readonly<Record<string, number | null | undefined>>,
  rowCap?: number): ListStatusTab[] {
  return tabs.map(tab => {
    const count = counts[tab.value] ?? null;
    return { ...tab, count, countLabel: rowCap && count !== null && count >= rowCap ? rowCap + '+' : undefined };
  });
}
