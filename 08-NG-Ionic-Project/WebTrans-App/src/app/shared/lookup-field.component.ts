import { AfterViewInit, Component, ElementRef, Input, ViewChild, computed, inject, input, output, signal } from '@angular/core';
import {
  IonButton, IonButtons, IonContent, IonHeader, IonIcon, IonItem, IonLabel, IonList, IonSearchbar, IonSpinner, IonToolbar,
} from '@ionic/angular';
import { ModalController } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { checkmarkCircle, chevronDown, closeCircle, searchOutline } from 'ionicons/icons';

/** Same {Code, Text} shape the WebTrans API returns for every dropdown/combo. */
export interface LookupItem {
  Code: string | null;
  Text: string | null;
  [key: string]: any;
}

export type LookupSearch = (q: string) => Promise<LookupItem[]>;

function errorMessage(err: any): string {
  if (!err) return 'Something went wrong.';
  if (typeof err === 'string') return err;
  return err.ErrorMsg || err.message || 'Something went wrong.';
}

@Component({
  selector: 'app-lookup-modal',
  standalone: true,
  imports: [IonHeader, IonToolbar, IonButtons, IonButton, IonSearchbar, IonContent, IonList, IonItem, IonLabel, IonSpinner, IonIcon],
  template: `
    <ion-header class="ion-no-border">
      <ion-toolbar class="sheet-toolbar">
        <div class="sheet-title">{{ title }}</div>
        <ion-buttons slot="end">
          <ion-button (click)="close()">Cancel</ion-button>
        </ion-buttons>
      </ion-toolbar>
      <ion-toolbar class="sheet-toolbar">
        <ion-searchbar
          #bar
          [value]="initial"
          [placeholder]="placeholder"
          [debounce]="350"
          (ionInput)="onInput($any($event).detail.value ?? '')"
          show-clear-button="focus"
        ></ion-searchbar>
      </ion-toolbar>
    </ion-header>
    <ion-content class="sheet-content">
      @if (loading()) {
        <div class="state"><ion-spinner name="crescent"></ion-spinner><span>Searching…</span></div>
      } @else if (error()) {
        <div class="state error">{{ error() }}</div>
      } @else if (query().length < minChars) {
        <div class="state">
          <ion-icon name="search-outline"></ion-icon>
          <span>Type at least {{ minChars }} characters to search</span>
        </div>
      } @else if (!results().length) {
        <div class="state"><span>{{ query() ? 'No matches for “' + query() + '”' : 'No options available' }}</span></div>
      } @else {
        <ion-list lines="full" class="results">
          @for (item of results(); track $index) {
            <ion-item button detail="false" (click)="pick(item)" [class.current]="currentCode != null && item.Code === currentCode">
              <ion-label class="ion-text-wrap">
                <h3>{{ item.Text }}</h3>
                @if (subtitle && subtitle(item)) {
                  <p>{{ subtitle(item) }}</p>
                }
              </ion-label>
              @if (currentCode != null && item.Code === currentCode) {
                <ion-icon slot="end" name="checkmark-circle" color="primary"></ion-icon>
              }
            </ion-item>
          }
        </ion-list>
      }
    </ion-content>
  `,
  styles: [`
    .sheet-toolbar { --background: var(--app-surface); padding: 0 6px; }
    .sheet-title { font-weight: 700; font-size: 17px; padding-left: 12px; }
    ion-searchbar { --border-radius: 14px; --box-shadow: none; --background: var(--app-muted-bg); padding-top: 0; }
    .sheet-content { --background: var(--app-surface); }
    .results ion-item { --padding-start: 20px; --inner-padding-end: 20px; --min-height: 56px; }
    .results h3 { font-size: 15px; font-weight: 600; margin: 0; }
    .results ion-item.current { --background: rgba(var(--ion-color-primary-rgb), .07); }
    .results ion-item.current h3 { color: var(--ion-color-primary); }
    .results p { font-size: 12.5px; margin-top: 3px; }
    .state { display: flex; flex-direction: column; align-items: center; gap: 10px; padding: 48px 24px;
      color: var(--ion-color-medium); text-align: center; font-size: 14px; }
    .state ion-icon { font-size: 34px; opacity: .6; }
    .state.error { color: var(--ion-color-danger); }
  `],
})
export class LookupModalComponent implements AfterViewInit {
  @Input() title = 'Search';
  @Input() placeholder = 'Search';
  @Input() minChars = 3;
  @Input() initial = '';
  @Input() search!: LookupSearch;
  @Input() subtitle?: (item: LookupItem) => string | null | undefined;
  /** Code of the currently selected option – ticked in the list. */
  @Input() currentCode?: string | null;
  /** Focus the search box on open (off for short fixed lists so the keyboard stays down). */
  @Input() autofocus = true;
  @ViewChild('bar', { static: true }) bar!: IonSearchbar;

  private sheet = inject(ModalController);
  readonly query = signal('');
  readonly results = signal<LookupItem[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);
  private seq = 0;

  ngAfterViewInit() {
    // wait for the sheet animation, otherwise the keyboard fights the transition
    if (this.autofocus) setTimeout(() => this.bar.setFocus(), 400);
    // minChars 0 = fixed list: show every option straight away
    if (this.initial || this.minChars === 0) this.onInput(this.initial);
  }

  async onInput(value: string) {
    const q = value.trim();
    this.query.set(q);
    this.error.set(null);
    const id = ++this.seq;
    if (q.length < this.minChars) {
      this.results.set([]);
      this.loading.set(false);
      return;
    }
    this.loading.set(true);
    try {
      const list = await this.search(q);
      if (id === this.seq) this.results.set(list ?? []);
    } catch (err) {
      if (id === this.seq) this.error.set(errorMessage(err));
    } finally {
      if (id === this.seq) this.loading.set(false);
    }
  }

  pick(item: LookupItem) {
    this.sheet.dismiss(item, 'select');
  }

  close() {
    this.sheet.dismiss(null, 'cancel');
  }
}

/**
 * Field that looks like an .app-input box and opens a search sheet.
 * Use `[options]` for a fixed list (filtered locally) or `[search]` for a
 * server lookup — see LookupService.fromComboConfig() for the
 * SYS_COMBO_DIALOGS / Get_SearchDataList wiring.
 */
@Component({
  selector: 'app-lookup-field',
  standalone: true,
  imports: [IonIcon],
  template: `
    <button
      type="button"
      class="lookup-field"
      [class.has-value]="!!value()"
      [class.disabled]="disabled()"
      [class.invalid]="invalid()"
      [disabled]="disabled()"
      (click)="open()"
    >
      <span class="lf-label">{{ label() }}@if (required()) {<b>*</b>}</span>
      <span class="lf-value">{{ displayValue() }}</span>
      @if (value() && clearable() && !disabled()) {
        <ion-icon class="lf-clear" name="close-circle" (click)="clear($event)"></ion-icon>
      } @else {
        <ion-icon class="lf-chevron" name="chevron-down"></ion-icon>
      }
    </button>
  `,
  styleUrls: ['./lookup-field.component.scss'],
})
export class LookupFieldComponent {
  readonly label = input('');
  readonly placeholder = input('Tap to search');
  readonly value = input<string | null | undefined>('');
  /** Server/async search. Either this or `options`. */
  readonly search = input<LookupSearch | null>(null);
  /** Fixed list (e.g. the lists the login response returns): opens showing all options, filters locally. */
  readonly options = input<LookupItem[] | null>(null);
  /** Code of the current selection – ticked in the sheet. */
  readonly currentCode = input<string | null | undefined>(null);
  readonly minChars = input(3);
  readonly disabled = input(false);
  readonly required = input(false);
  readonly invalid = input(false);
  readonly clearable = input(false);
  readonly subtitle = input<((item: LookupItem) => string | null | undefined) | undefined>(undefined);
  /** Placeholder of the search box in the sheet; defaults to "Search <label>". */
  readonly searchPlaceholder = input<string | null>(null);
  readonly selected = output<LookupItem>();
  readonly cleared = output<void>();

  private modalCtrl = inject(ModalController);
  private host = inject(ElementRef);
  readonly title = computed(() => this.label() || 'Search');
  readonly displayValue = computed(() => this.options()?.find(option => String(option.Code) === String(this.currentCode()))?.Text || this.value() || this.placeholder());

  /** Short fixed lists get a sheet sized to their rows (header ≈ 160px, row ≈ 57px); searches get a tall sheet. */
  private sheetHeight(): number {
    const n = this.options()?.length;
    if (!n) return 0.92;
    const h = window.innerHeight || 800;
    return Math.min(0.92, Math.max(0.35, Math.round(((160 + n * 57) / h) * 100) / 100));
  }

  private effectiveSearch(): LookupSearch {
    const opts = this.options();
    if (!opts) return this.search() ?? (async () => []);
    return async (q: string) => {
      const term = q.trim().toLowerCase();
      return term ? opts.filter((o) => (o.Text ?? '').toLowerCase().includes(term)) : opts;
    };
  }

  async open() {
    if (this.disabled()) return;
    const modal = await this.modalCtrl.create({
      component: LookupModalComponent,
      componentProps: {
        title: this.title(),
        placeholder: this.searchPlaceholder() || `Search ${this.label()}`,
        minChars: this.options() ? 0 : this.minChars(),
        search: this.effectiveSearch(),
        subtitle: this.subtitle(),
        currentCode: this.currentCode() ?? null,
        autofocus: !this.options() || (this.options()?.length ?? 0) > 8,
      },
      initialBreakpoint: this.sheetHeight(),
      breakpoints: [0, this.sheetHeight(), 0.92].filter((v, i, a) => a.indexOf(v) === i),
      handle: true,
      cssClass: 'lookup-sheet',
    });
    await modal.present();
    const { data, role } = await modal.onWillDismiss<LookupItem>();
    if (role === 'select' && data) this.selected.emit(data);
    (this.host.nativeElement as HTMLElement).querySelector('button')?.blur();
  }

  clear(ev: Event) {
    ev.stopPropagation();
    this.cleared.emit();
  }
}

addIcons({ checkmarkCircle, chevronDown, closeCircle, searchOutline });
