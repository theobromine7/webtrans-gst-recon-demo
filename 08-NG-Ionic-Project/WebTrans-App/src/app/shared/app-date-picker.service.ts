import { Injectable, NgZone } from '@angular/core';
import { Animation, createAnimation } from '@ionic/angular';

const ENTER_DURATION = 180;
const SHADOW_STYLE_ID = 'app-global-date-picker-layout';
const SHADOW_LAYOUT = `
  :host {
    display: flex !important;
    flex-direction: column !important;
    width: 100% !important;
    height: auto !important;
    min-height: 0 !important;
    max-height: 100% !important;
    overflow: hidden !important;
    background: var(--app-surface) !important;
  }
  .datetime-header {
    flex: 0 0 auto !important;
    min-height: 0 !important;
    padding: 12px 16px !important;
  }
  .datetime-header .datetime-selected-date {
    margin-top: 6px !important;
    font-size: clamp(1.25rem, 5vw, 1.55rem) !important;
    line-height: 1.15 !important;
  }
  .datetime-calendar {
    flex: 1 1 auto !important;
    min-height: 0 !important;
    overflow-x: hidden !important;
    overflow-y: auto !important;
    overscroll-behavior: contain !important;
    touch-action: pan-y !important;
    pointer-events: auto !important;
    -webkit-overflow-scrolling: touch;
  }
  .datetime-calendar .calendar-body {
    flex: 0 0 auto !important;
    min-height: 316px !important;
    overflow-x: auto !important;
    overflow-y: visible !important;
  }
  .datetime-year {
    min-height: 0 !important;
    overflow-y: auto !important;
    overscroll-behavior: contain !important;
    touch-action: pan-y !important;
    pointer-events: auto !important;
  }
  .datetime-time {
    flex: 0 0 auto !important;
    position: relative !important;
    z-index: 1;
    background: var(--app-surface) !important;
  }
  .datetime-footer {
    flex: 0 0 auto !important;
    position: relative !important;
    z-index: 2;
    background: var(--app-surface) !important;
  }
  .datetime-buttons {
    padding: 6px 10px calc(6px + env(safe-area-inset-bottom, 0px)) !important;
  }
  .datetime-action-buttons ion-button {
    min-width: 64px !important;
    min-height: 44px !important;
    font-weight: 700 !important;
    --color: var(--ion-color-primary) !important;
  }
  @media (max-height: 599px), (orientation: landscape) {
    .datetime-header { display: none !important; }
    .datetime-calendar .calendar-body { min-height: 292px !important; }
    .datetime-time { padding-block: 4px !important; }
  }
`;

function modalPart(baseEl: HTMLElement, selector: string): Element {
  return baseEl.shadowRoot?.querySelector(selector) ?? baseEl;
}

export const appDatePickerEnter = (baseEl: HTMLElement): Animation => {
  const backdrop = createAnimation()
    .addElement(modalPart(baseEl, 'ion-backdrop'))
    .fromTo('opacity', '0.01', 'var(--backdrop-opacity)');
  const dialog = createAnimation()
    .addElement(modalPart(baseEl, '.modal-wrapper'))
    .fromTo('opacity', '0.01', '1')
    .fromTo('transform', 'scale(0.96)', 'scale(1)');

  return createAnimation()
    .addElement(baseEl)
    .duration(ENTER_DURATION)
    .easing('cubic-bezier(.2,.7,.2,1)')
    .addAnimation([backdrop, dialog]);
};

export const appDatePickerLeave = (baseEl: HTMLElement): Animation => {
  const backdrop = createAnimation()
    .addElement(modalPart(baseEl, 'ion-backdrop'))
    .fromTo('opacity', 'var(--backdrop-opacity)', '0.01');
  const dialog = createAnimation()
    .addElement(modalPart(baseEl, '.modal-wrapper'))
    .fromTo('opacity', '1', '0.01')
    .fromTo('transform', 'scale(1)', 'scale(0.96)');

  return createAnimation()
    .addElement(baseEl)
    .duration(160)
    .easing('ease-in')
    .addAnimation([backdrop, dialog]);
};

/**
 * Single UI adapter for every Ionic date/date-time picker in the application.
 * It deliberately leaves value, presentation, min/max and all page
 * bindings untouched; it supplies the common dialog behaviour, skin and the
 * day-first locale (unless a page sets its own).
 */
@Injectable({ providedIn: 'root' })
export class AppDatePickerService {
  private observer?: MutationObserver;

  constructor(private zone: NgZone) {}

  start(): void {
    if (this.observer || typeof document === 'undefined') return;

    this.normalize(document);
    this.zone.runOutsideAngular(() => {
      this.observer = new MutationObserver(records => {
        for (const record of records) {
          for (const node of Array.from(record.addedNodes)) {
            if (node instanceof Element) this.normalize(node);
          }
        }
      });
      this.observer.observe(document.documentElement, { childList: true, subtree: true });
    });
  }

  stop(): void {
    this.observer?.disconnect();
    this.observer = undefined;
  }

  private normalize(root: ParentNode): void {
    const pickers: HTMLIonDatetimeElement[] = [];
    if (root instanceof Element && root.tagName === 'ION-DATETIME') {
      pickers.push(root as HTMLIonDatetimeElement);
    }
    root.querySelectorAll?.('ion-datetime').forEach(element => pickers.push(element as HTMLIonDatetimeElement));

    for (const picker of pickers) {
      picker.showDefaultTitle = true;
      picker.showDefaultButtons = true;
      picker.cancelText = 'Cancel';
      picker.doneText = 'OK';
      picker.size = 'fixed';
      // Day-first everywhere (the app standard DD/MM/YYYY). Ionic otherwise uses
      // the browser locale, which showed 4 Oct 2026 as 10/04/2026.
      if (!picker.locale || picker.locale === 'default') picker.locale = 'en-GB';
      this.installSharedLayout(picker);

      const modal = picker.closest('ion-modal') as HTMLIonModalElement | null;
      if (!modal) continue;
      modal.classList.add('app-date-modal');
      modal.backdropDismiss = true;
      modal.showBackdrop = true;
      modal.animated = true;
      modal.enterAnimation = appDatePickerEnter;
      modal.leaveAnimation = appDatePickerLeave;
    }
  }

  private installSharedLayout(picker: HTMLIonDatetimeElement): void {
    const ready = (picker as any).componentOnReady?.();
    Promise.resolve(ready).then(() => {
      const root = picker.shadowRoot;
      if (!root || root.getElementById(SHADOW_STYLE_ID)) return;
      const style = document.createElement('style');
      style.id = SHADOW_STYLE_ID;
      style.textContent = SHADOW_LAYOUT;
      root.appendChild(style);
    });
  }
}
