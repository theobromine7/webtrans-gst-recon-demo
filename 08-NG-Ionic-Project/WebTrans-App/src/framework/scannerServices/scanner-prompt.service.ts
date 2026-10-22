import { Injectable, inject } from '@angular/core';
import { ModalController } from '@ionic/angular';
import { BehaviorSubject, filter, Observable } from 'rxjs';
import { ScannerSheetActionId, ScannerSheetComponent, ScannerSheetState } from './scanner-sheet.component';

/**
 * Owns the one scanner sheet. ScannerService talks to the user only through
 * this class, which keeps the scan logic free of UI code and lets the unit
 * tests swap it for a scripted fake.
 *
 * - ask(state)    shows (or updates) the sheet and resolves with the action the
 *                 user taps; closing the sheet any other way (back button,
 *                 backdrop) resolves 'cancel'.
 * - update(state) changes what an open sheet shows (download progress) without
 *                 settling the pending ask.
 * - close()       removes the sheet.
 */
@Injectable({ providedIn: 'root' })
export class ScannerPromptService {
  private readonly modalController = inject(ModalController);
  private readonly state = new BehaviorSubject<ScannerSheetState | null>(null);
  private readonly visibleState: Observable<ScannerSheetState> =
    this.state.pipe(filter((state): state is ScannerSheetState => !!state));
  private modal?: HTMLIonModalElement;
  private opening?: Promise<void>;
  private pending?: (action: ScannerSheetActionId) => void;

  get isOpen(): boolean { return !!this.modal || !!this.opening; }

  ask(state: ScannerSheetState): Promise<ScannerSheetActionId> {
    this.settle('cancel');
    const answer = new Promise<ScannerSheetActionId>(resolve => this.pending = resolve);
    this.state.next(state);
    void this.open();
    return answer;
  }

  update(state: ScannerSheetState): void {
    this.state.next(state);
  }

  async close(): Promise<void> {
    this.settle('cancel');
    await this.opening;
    const modal = this.modal;
    this.modal = undefined;
    if (modal) { await modal.dismiss(undefined, 'internal').catch(() => undefined); }
    this.state.next(null);
  }

  private settle(action: ScannerSheetActionId): void {
    const pending = this.pending;
    this.pending = undefined;
    pending?.(action);
  }

  private open(): Promise<void> {
    if (this.modal) { return Promise.resolve(); }
    if (this.opening) { return this.opening; }
    this.opening = (async () => {
      const modal = await this.modalController.create({
        component: ScannerSheetComponent,
        componentProps: {
          state$: this.visibleState,
          onAction: (action: ScannerSheetActionId) => this.settle(action),
        },
        cssClass: 'app-scanner-sheet',
        backdropDismiss: true,
      });
      // Back button / backdrop: treated exactly like Cancel.
      void modal.onDidDismiss().then(() => {
        if (this.modal === modal) { this.modal = undefined; }
        this.settle('cancel');
      });
      this.modal = modal;
      await modal.present();
    })().finally(() => this.opening = undefined);
    return this.opening;
  }
}
