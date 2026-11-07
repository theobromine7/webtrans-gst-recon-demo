import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, ChangeDetectorRef, Component, ElementRef, EventEmitter, HostListener, Input, Output } from '@angular/core';
import { IonBackButton, IonButtons, IonHeader, IonMenuButton, IonSearchbar, IonTitle, IonToolbar } from '@ionic/angular';
import { ListDateRange } from './list-date-range.component';
import { ListFilterBarComponent } from './list-filter-bar.component';
import { ListStatusTab, ListStatusTabsComponent } from './list-status-tabs.component';

/**
 * The top of every list page: top bar (back, menu, title, count, page actions),
 * a 40px search bar and, where the list has statuses, the compact status tabs
 * directly under it. Optional extra controls (e.g. app-list-date-range) go in
 * the [listTools] slot between the two.
 *
 *   <app-list-header title="CN List" [count]="rows.length"
 *     searchPlaceholder="Search CN ID, vehicle or party" [searchValue]="term" (search)="applySearch($event)"
 *     [tabs]="tabs" [activeTab]="tab" (tabChange)="onTab($event)">
 *     <ion-button listActions ...>...</ion-button>
 *   </app-list-header>
 *   <ion-content class="has-list-fab"> ... </ion-content>
 *
 * Dated lists (CN, Short GC) pass [dateFrom]/[dateTo]/(dateRangeChange): the tools area is
 * then app-list-filter-bar (44px search, From/To card, full-width Open/Closed with counts).
 * Give their ion-content [scrollEvents]="true" so the header gets its shadow when scrolled.
 *
 * The host is display:contents, so the ion-header still lays out as a direct
 * child of the Ionic page.
 */
@Component({
  selector: 'app-list-header',
  standalone: true,
  imports: [CommonModule, IonHeader, IonToolbar, IonButtons, IonBackButton, IonMenuButton, IonTitle, IonSearchbar, ListStatusTabsComponent, ListFilterBarComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <ion-header class="ion-no-border list-header" [class.list-header--scrolled]="scrolled">
      <ion-toolbar class="app-toolbar list-header__bar">
        <ion-buttons slot="start">
          <ion-back-button [defaultHref]="backHref"></ion-back-button>
          <ion-menu-button></ion-menu-button>
        </ion-buttons>
        <ion-title class="list-header__title">{{ title }}</ion-title>
        <ion-buttons slot="end" class="list-header__actions">
          <span class="count-badge" *ngIf="count !== null && count !== undefined && count > 0"
            [attr.aria-label]="count + ' records'">{{ count }}</span>
          <ng-content select="[listActions]"></ng-content>
        </ion-buttons>
      </ion-toolbar>
      <app-list-filter-bar *ngIf="dateFrom; else compactTools" [searchPlaceholder]="searchPlaceholder"
        [searchValue]="searchValue" [dateFrom]="dateFrom" [dateTo]="dateTo || ''" [dateAll]="dateAll" [dateShowAll]="dateShowAll" [tabs]="tabs" [activeTab]="activeTab"
        [activeCount]="count" [ariaLabel]="title + ' status'" (search)="search.emit($event)"
        (dateRangeChange)="dateRangeChange.emit($event)" (tabChange)="tabChange.emit($event)"></app-list-filter-bar>
      <ng-template #compactTools>
      <!-- ion-toolbar wrapper (not a bare div) so the iOS page transition animates this row with the
           top toolbar; a plain div inside ion-header drifts out of step and the header looks laggy. -->
      <ion-toolbar class="list-header__tools-bar">
      <div class="list-header__tools">
        <!-- The inner input fires a native, bubbling "search" event on Enter; it would reach the
             host's (search) binding as an Event and call applySearch(Event). Stop it here. -->
        <ion-searchbar class="app-search list-header__search" [placeholder]="searchPlaceholder"
          [value]="searchValue?.toString() ?? ''" inputmode="search" enterkeyhint="search" [debounce]="0"
          (keyup.enter)="search.emit($any($event.target).value ?? '')" (ionClear)="search.emit('')"
          (search)="$event.stopPropagation()">
        </ion-searchbar>
        <ng-content select="[listTools]"></ng-content>
        <app-list-status-tabs *ngIf="tabs?.length" class="list-header__tabs" [options]="tabs || []" [value]="activeTab"
          [ariaLabel]="title + ' status'" [activeCount]="count" (valueChange)="tabChange.emit($event)"></app-list-status-tabs>
      </div>
      </ion-toolbar>
      </ng-template>
    </ion-header>
  `,
  styles: [`
    :host { display:contents; }
    .list-header { background:var(--ion-background-color); transition:box-shadow 200ms ease; }
    .list-header--scrolled { box-shadow:0 6px 12px -8px rgba(0, 0, 0, .35); }
    /* Title takes the free space and never pushes the count or icons off;
       the icons are a fixed 40px. */
    .list-header__bar { --min-height:56px; }
    .list-header__title { flex:1 1 auto; min-width:0; padding-inline:4px; }
    .list-header__actions { flex:0 0 auto; }
    .list-header__actions .count-badge { margin-right:4px; }
    .list-header__bar ion-buttons ::ng-deep ion-button,
    .list-header__bar ion-buttons ion-back-button,
    .list-header__bar ion-buttons ion-menu-button {
      --padding-start:8px; --padding-end:8px; width:40px; height:40px; min-height:40px; margin:0;
    }
    /* Transparent, content-sized wrapper: the toolbar is only here so the iOS transition animates
       these tools with the header; .list-header__tools keeps its own padding/layout. */
    .list-header__tools-bar { --background:transparent; --min-height:0; --padding-top:0; --padding-bottom:0; --padding-start:0; --padding-end:0; --border-width:0; }
    .list-header__tools { display:flex; flex-direction:column; align-items:stretch; gap:8px; padding:0 16px 8px; }
    .list-header__search { padding:0 !important; }
    .list-header__tabs { align-self:flex-start; max-width:100%; }
    /* Same side padding as the card list (.list-wrap in global.scss). */
    @media (max-width:430px) { .list-header__tools { padding-inline:10px; } }
  `],
})
export class ListHeaderComponent {
  @Input({ required: true }) title = '';
  @Input() backHref = '/domain/home';
  @Input() count: number | null | undefined = null;
  @Input() searchPlaceholder = 'Search';
  // Some pages keep the term in a String object (e.g. CN List's LrId).
  @Input() searchValue: string | String | null | undefined = '';
  @Input() tabs: readonly ListStatusTab[] | null = null;
  @Input() activeTab = '';
  @Output() search = new EventEmitter<string>();
  @Output() tabChange = new EventEmitter<string>();
  /** yyyy-MM-dd. Setting it switches the tools area to app-list-filter-bar. */
  @Input() dateFrom: string | null = null;
  @Input() dateTo: string | null = null;
  /** See app-list-filter-bar: list not date filtered / offer an All chip. */
  @Input() dateAll = false;
  @Input() dateShowAll = false;
  @Output() dateRangeChange = new EventEmitter<ListDateRange>();

  scrolled = false;

  constructor(private el: ElementRef<HTMLElement>, private cdr: ChangeDetectorRef) {}

  /** ion-content [scrollEvents]="true" fires a bubbling ionScroll; Ionic keeps earlier
   *  pages in the DOM, so only react to the content of this header's own page. */
  @HostListener('document:ionScroll', ['$event'])
  onContentScroll(event: Event): void {
    const page = this.el.nativeElement.closest('.ion-page');
    if (!page || !(event.target instanceof HTMLElement) || event.target.closest('.ion-page') !== page) { return; }
    const scrolled = ((event as CustomEvent).detail?.scrollTop ?? 0) > 4;
    if (scrolled !== this.scrolled) { this.scrolled = scrolled; this.cdr.markForCheck(); }
  }
}
