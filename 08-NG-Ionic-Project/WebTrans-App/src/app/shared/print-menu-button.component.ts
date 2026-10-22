import { CommonModule } from '@angular/common';
import { Component, ElementRef, Input, OnDestroy, QueryList, ViewChild, ViewChildren } from '@angular/core';
import { NavigationStart, Router } from '@angular/router';
import { IonIcon, IonPopover, ToastController } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { documentTextOutline, printOutline, qrCodeOutline, pricetagOutline } from 'ionicons/icons';
import { filter, Subscription } from 'rxjs';

export type PrintMenuTone = 'blue' | 'green' | 'purple';

export interface PrintMenuOption {
  label: string;
  icon: string;
  tone: PrintMenuTone;
  action: () => void | Promise<void>;
  enabled?: boolean;
  disabledHint?: string;
}

let nextPrintMenuId = 0;

@Component({
  selector: 'app-print-menu-button',
  standalone: true,
  imports: [CommonModule, IonIcon, IonPopover],
  template: `
    <button #triggerButton type="button" class="print-menu-trigger" [id]="triggerId"
      [attr.aria-label]="options.length === 1 ? options[0].label : 'Print'" [attr.aria-haspopup]="options.length === 1 ? null : 'menu'" [attr.aria-expanded]="options.length === 1 ? null : open"
      [disabled]="disabled" (click)="openMenu($event)">
      <ion-icon name="print-outline" aria-hidden="true"></ion-icon>
    </button>
    <ion-popover #popover side="bottom" alignment="end"
      [showBackdrop]="true" [backdropDismiss]="true" [dismissOnSelect]="false"
      cssClass="app-print-menu-popover"
      (didPresent)="onDidPresent()" (didDismiss)="onDidDismiss()">
      <ng-template>
        <div class="print-menu-list" role="menu" aria-label="Print types">
          <!-- trackBy matters: a page that hands over a freshly built options array on
               every change-detection pass would otherwise have its rows destroyed and
               recreated each pass. Destroying the focused row blurs it, the popover's
               focus trap moves focus back in, which runs another pass - an endless
               loop that froze Short GC as soon as the menu opened. -->
          <button #menuRow type="button" class="print-menu-row" role="menuitem"
            *ngFor="let option of options; let index = index; trackBy: trackOption"
            [attr.aria-disabled]="option.enabled === false"
            (click)="choose(option)" (keydown)="onRowKeydown($event, index)">
            <span class="print-menu-text">
              <span class="print-menu-label">{{ option.label }}</span>
              <span class="print-menu-hint" *ngIf="option.enabled === false && option.disabledHint">{{ option.disabledHint }}</span>
            </span>
            <span class="print-menu-icon" [attr.data-tone]="option.tone">
              <ion-icon [name]="option.icon" aria-hidden="true"></ion-icon>
            </span>
          </button>
        </div>
      </ng-template>
    </ion-popover>
  `,
  styles: [`
    :host { display:inline-flex; }
    .print-menu-trigger {
      width:44px; height:44px; padding:0; border:0; border-radius:50%; display:grid;
      place-items:center; color:var(--ion-toolbar-color, var(--app-text)); background:transparent;
    }
    .print-menu-trigger ion-icon { font-size:22px; }
    .print-menu-trigger:active { background:var(--app-muted-bg); }
    .print-menu-trigger:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:1px; }
    .print-menu-trigger:disabled { opacity:.45; }
    ion-popover.app-print-menu-popover {
      --width:min(292px, calc(100vw - 20px)); --max-width:292px; --offset-x:-10px; --offset-y:4px;
      --backdrop-opacity:.22;
    }
    /* The content box is wider than the right-aligned pills, so a large part of
       it is transparent. Without pointer-events:none those transparent pixels
       swallowed taps that the user intended as "outside the menu", and the menu
       stayed open. Letting them fall through to the backdrop is what makes
       outside-tap dismissal work; the rows take pointer events back. */
    ion-popover.app-print-menu-popover::part(content) {
      border:0; border-radius:0; overflow:visible;
      background:transparent; box-shadow:none;
      transform-origin:top right;
      pointer-events:none;
    }
    .print-menu-list { display:grid; justify-items:end; gap:8px; padding:2px; background:transparent; pointer-events:none; }
    .print-menu-row {
      min-height:48px; width:max-content; max-width:100%; padding:5px 6px 5px 14px; border:1px solid var(--app-border);
      border-radius:999px; display:flex; align-items:center; justify-content:space-between; gap:12px;
      background:var(--app-surface); color:var(--ion-text-color); text-align:left; cursor:pointer;
      box-shadow:var(--app-shadow-sm, 0 5px 14px rgba(15,23,42,.14));
      pointer-events:auto;
    }
    .print-menu-row:active { filter:brightness(.94); }
    .print-menu-row:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:1px; }
    /* Dim the content, not the row: a translucent row let the header text show
       through the pill and pulled the "Save to print" hint below AA contrast. */
    .print-menu-row[aria-disabled=true] { cursor:default; box-shadow:none; }
    .print-menu-row[aria-disabled=true] .print-menu-label { color:var(--app-placeholder, var(--ion-color-medium)); }
    .print-menu-row[aria-disabled=true] .print-menu-icon { opacity:.5; }
    .print-menu-text { display:flex; flex-direction:column; align-items:flex-end; min-width:0; }
    .print-menu-label { min-width:0; font-size:14px; font-weight:750; white-space:nowrap; text-align:right; }
    /* Disabled rows stay visible and say why, rather than only explaining on tap. */
    .print-menu-hint { font-size:11px; font-weight:600; color:var(--app-placeholder, var(--ion-color-medium)); white-space:nowrap; }
    .print-menu-icon { width:38px; height:38px; flex:0 0 38px; border-radius:12px; display:grid; place-items:center; }
    .print-menu-icon ion-icon { font-size:20px; }
    .print-menu-icon[data-tone=blue] { color:var(--ion-color-primary); background:rgba(var(--ion-color-primary-rgb),.14); }
    .print-menu-icon[data-tone=green] { color:var(--ion-color-success); background:rgba(var(--ion-color-success-rgb),.14); }
    .print-menu-icon[data-tone=purple] { color:var(--ion-color-tertiary); background:rgba(var(--ion-color-tertiary-rgb),.14); }
    @media (prefers-reduced-motion:no-preference) {
      ion-popover.app-print-menu-popover::part(content) { animation:printMenuIn 170ms ease-out; }
      @keyframes printMenuIn { from { opacity:0; transform:scale(.96); } to { opacity:1; transform:scale(1); } }
    }
  `],
})
export class PrintMenuButtonComponent implements OnDestroy {
  @Input() options: PrintMenuOption[] = [];
  @Input() disabled = false;
  @ViewChild('popover', { static: true }) popover!: IonPopover;
  @ViewChild('triggerButton', { read: ElementRef }) triggerButton!: ElementRef<HTMLButtonElement>;
  @ViewChildren('menuRow', { read: ElementRef }) rows!: QueryList<ElementRef<HTMLButtonElement>>;
  readonly triggerId = `app-print-menu-${++nextPrintMenuId}`;
  open = false;
  presentingEvent?: Event;
  private readonly routeSubscription: Subscription;

  constructor(private toastController: ToastController, router: Router) {
    addIcons({ printOutline, pricetagOutline, documentTextOutline, qrCodeOutline });
    this.routeSubscription = router.events.pipe(filter(event => event instanceof NavigationStart)).subscribe(() => {
      if (this.open) { void this.popover.dismiss(); }
    });
  }

  ngOnDestroy(): void {
    this.routeSubscription.unsubscribe();
    if (this.open) { void this.popover.dismiss(); }
  }

  /**
   * Presented imperatively rather than through [isOpen] + [event].
   *
   * With those two bindings the popover could be left with isOpen = true while
   * never actually presenting - it stayed `overlay-hidden` with zero-sized rows,
   * which is why Short GC appeared to have no print options at all. Calling
   * present() directly removes that race, and makes the trigger a real toggle.
   */
  async openMenu(event: Event): Promise<void> {
    if (this.disabled) { return; }
    // One print type: print straight from the icon, no menu.
    if (this.options.length === 1) { await this.choose(this.options[0]); return; }
    if (this.open) { await this.popover.dismiss(); return; }
    this.presentingEvent = event;
    await this.popover.present(event as CustomEvent);
    this.open = true;
  }

  onDidPresent(): void {
    this.open = true;
    queueMicrotask(() => this.rows.first?.nativeElement.focus());
  }

  onDidDismiss(): void {
    this.open = false;
    this.presentingEvent = undefined;
    this.triggerButton.nativeElement.focus();
  }

  async choose(option: PrintMenuOption): Promise<void> {
    if (option.enabled === false) {
      const toast = await this.toastController.create({
        message: option.disabledHint || 'Save the CN to print.', duration: 1800, position: 'bottom',
      });
      await toast.present();
      return;
    }
    await this.popover.dismiss();
    await option.action();
  }

  trackOption = (index: number, option: PrintMenuOption): string => option.label || String(index);

  onRowKeydown(event: KeyboardEvent, index: number): void {
    const count = this.rows.length;
    if (!count) { return; }
    let target = index;
    if (event.key === 'ArrowDown') { target = (index + 1) % count; }
    else if (event.key === 'ArrowUp') { target = (index - 1 + count) % count; }
    else if (event.key === 'Home') { target = 0; }
    else if (event.key === 'End') { target = count - 1; }
    else { return; }
    event.preventDefault();
    this.rows.get(target)?.nativeElement.focus();
  }
}
