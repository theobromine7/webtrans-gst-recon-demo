import { Directive, EventEmitter, HostBinding, HostListener, Input, NgZone, Output, inject } from '@angular/core';
import { BarcodeFormat, ScannerService, ScanOutcome } from './scanner.service';

/**
 * Turns any existing scan button (toolbar ion-button, field action button,
 * home search button) into a shared-scanner button without changing its look:
 *
 *   <ion-button appScan [scanFormats]="formats" (scanned)="onScanned($event)">
 *
 * Tapping runs ScannerService.scan() - module download, permission, errors and
 * cancel are all handled there - and emits only a successful read. While the
 * scanner is preparing or open the button is disabled and aria-busy, so a
 * second tap cannot start a second scan.
 */
@Directive({
  selector: '[appScan]',
  standalone: true,
  exportAs: 'appScan',
})
export class ScanButtonDirective {
  private readonly scanner = inject(ScannerService);
  private readonly zone = inject(NgZone);

  @Input() scanFormats?: readonly BarcodeFormat[];
  @Input() scanMultiple = false;
  /** Show "Enter manually" when scanning is not possible; emits (manualEntry). */
  @Input() scanAllowManual = false;
  /** Lets the page keep its own disabled rules on the same button. */
  @Input() scanDisabled = false;

  @Output() scanned = new EventEmitter<Extract<ScanOutcome, { status: 'scanned' }>>();
  @Output() manualEntry = new EventEmitter<void>();
  /** True while the scanner prepares or is open, for pages that show a hint. */
  @Output() busyChange = new EventEmitter<boolean>();

  private _busy = false;
  get busy(): boolean { return this._busy; }
  set busy(value: boolean) {
    if (value === this._busy) { return; }
    this._busy = value;
    this.busyChange.emit(value);
  }

  @HostBinding('attr.aria-busy') get ariaBusy(): string | null { return this.busy ? 'true' : null; }
  @HostBinding('disabled') get isDisabled(): boolean { return this.busy || this.scanDisabled; }

  @HostListener('click', ['$event'])
  async onClick(event: Event): Promise<void> {
    event.preventDefault();
    if (this.busy || this.scanDisabled) { return; }
    this.busy = true;
    try {
      const outcome = await this.scanner.scan({
        formats: this.scanFormats, multiple: this.scanMultiple, allowManualEntry: this.scanAllowManual,
      });
      // Plugin callbacks resolve outside Angular; page handlers update bindings.
      this.zone.run(() => {
        if (outcome.status === 'scanned') { this.scanned.emit(outcome); }
        else if (outcome.status === 'manual') { this.manualEntry.emit(); }
      });
    } finally {
      this.zone.run(() => this.busy = false);
    }
  }
}
