import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, Component, EventEmitter, Input, Output } from '@angular/core';
import { IonSearchbar } from '@ionic/angular';
import { ListDatePreset, ListDateRange, ListDateRangeComponent, LIST_DATE_PRESETS } from './list-date-range.component';
import { ListStatusTab, ListStatusTabsComponent } from './list-status-tabs.component';

/**
 * Filter block of a dated transaction list (CN List, Short GC List), top to bottom:
 *   1. search bar      - full width, 44px, 12px radius, icon left
 *   2. date range card - From / To halves + quick chips (app-list-date-range)
 *   3. status tabs     - full-width Open / Closed segmented control, count inside each tab
 * 12px between the three, 16px side padding. app-list-header renders it (inside the
 * fixed ion-header, so it stays put while the list scrolls) when the page passes a
 * date range; pages only bind labels, values and handlers:
 *
 *   <app-list-header title="CN List" [count]="rows.length"
 *     searchPlaceholder="Search CN ID, vehicle or party" [searchValue]="term" (search)="applySearch($event)"
 *     [dateFrom]="fromdate" [dateTo]="todate" (dateRangeChange)="onDateRange($event)"
 *     [tabs]="tabsWithCounts" [activeTab]="tab" (tabChange)="onTab($event)">
 *
 * Search, date and tab changes are only emitted; the page keeps the list SP call.
 */
@Component({
  selector: 'app-list-filter-bar',
  standalone: true,
  imports: [CommonModule, IonSearchbar, ListDateRangeComponent, ListStatusTabsComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="lfb">
      <!-- The inner input fires a native, bubbling "search" event on Enter; stop it so it
           never reaches a (search) binding as an Event. -->
      <ion-searchbar class="app-search list-filter__search" [placeholder]="searchPlaceholder"
        [value]="searchValue?.toString() ?? ''" inputmode="search" enterkeyhint="search" [debounce]="0"
        (keyup.enter)="search.emit($any($event.target).value ?? '')" (ionClear)="search.emit('')"
        (search)="$event.stopPropagation()">
      </ion-searchbar>
      <app-list-date-range [from]="dateFrom" [to]="dateTo" [presets]="datePresets" [allMode]="dateAll" [showAll]="dateShowAll"
        (rangeChange)="dateRangeChange.emit($event)"></app-list-date-range>
      <app-list-status-tabs *ngIf="tabs?.length" [fill]="true" [options]="tabs || []" [value]="activeTab"
        [ariaLabel]="ariaLabel" [activeCount]="activeCount" (valueChange)="tabChange.emit($event)"></app-list-status-tabs>
    </div>
  `,
  styles: [`
    :host { display:block; }
    .lfb { display:flex; flex-direction:column; gap:12px; padding:4px 16px 12px; }
  `],
})
export class ListFilterBarComponent {
  @Input() searchPlaceholder = 'Search';
  @Input() searchValue: string | String | null | undefined = '';
  @Input({ required: true }) dateFrom = '';
  @Input({ required: true }) dateTo = '';
  @Input() datePresets: readonly ListDatePreset[] = LIST_DATE_PRESETS;
  /** The list is not date filtered right now (date card reads "All dates"). */
  @Input() dateAll = false;
  /** Offer an "All" chip that clears the date range. */
  @Input() dateShowAll = false;
  @Input() tabs: readonly ListStatusTab[] | null = null;
  @Input() activeTab = '';
  /** Count for the active tab when the tab options carry none. */
  @Input() activeCount: number | null | undefined = null;
  @Input() ariaLabel = 'Status';
  @Output() search = new EventEmitter<string>();
  @Output() dateRangeChange = new EventEmitter<ListDateRange>();
  @Output() tabChange = new EventEmitter<string>();
}
