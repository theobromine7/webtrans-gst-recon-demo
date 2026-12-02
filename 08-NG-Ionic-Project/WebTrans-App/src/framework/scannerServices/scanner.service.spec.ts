import { fakeAsync, flushMicrotasks, TestBed, tick } from '@angular/core/testing';
import { GoogleBarcodeScannerModuleInstallState as State } from '@capacitor-mlkit/barcode-scanning';
import { ScannerPromptService } from './scanner-prompt.service';
import { SCANNER_ENVIRONMENT, SCANNER_INSTALL_TIMEOUT_MS, SCANNER_PLUGIN, ScannerService } from './scanner.service';
import { ScannerSheetActionId, ScannerSheetState } from './scanner-sheet.component';
import { ScanFeedbackService } from './scan-feedback.service';
import { LocalStorageService } from '../core/localstorage.service';

/** Scripted stand-in for the ML Kit plugin. */
class FakePlugin {
  supported = true;
  available: boolean[] = [true];
  progressHandler?: (event: { state: State; progress?: number }) => void;
  listenerRemove = jasmine.createSpy('listener.remove').and.resolveTo(undefined);
  installError?: Error;
  scanResult: any = { barcodes: [{ rawValue: 'LR123', format: 'QR_CODE' }] };
  scanError?: Error;
  permission = { check: 'granted', request: 'granted' };

  isSupported = jasmine.createSpy('isSupported').and.callFake(async () => ({ supported: this.supported }));
  isGoogleBarcodeScannerModuleAvailable = jasmine.createSpy('isAvailable')
    .and.callFake(async () => ({ available: this.available.length > 1 ? this.available.shift()! : this.available[0] }));
  installGoogleBarcodeScannerModule = jasmine.createSpy('install').and.callFake(async () => {
    if (this.installError) { throw this.installError; }
  });
  addListener = jasmine.createSpy('addListener').and.callFake(async (_name: string, handler: any) => {
    this.progressHandler = handler;
    return { remove: this.listenerRemove };
  });
  scan = jasmine.createSpy('scan').and.callFake(async () => {
    if (this.scanError) { throw this.scanError; }
    return this.scanResult;
  });
  checkPermissions = jasmine.createSpy('checkPermissions').and.callFake(async () => ({ camera: this.permission.check }));
  requestPermissions = jasmine.createSpy('requestPermissions').and.callFake(async () => ({ camera: this.permission.request }));
  openSettings = jasmine.createSpy('openSettings').and.resolveTo(undefined);

  emit(state: State, progress?: number): void { this.progressHandler?.({ state, progress }); }
}

/** Records what the sheet would show and answers questions from a script. */
class FakePrompt {
  shown: ScannerSheetState[] = [];
  updates: ScannerSheetState[] = [];
  answers: Partial<Record<ScannerSheetState['kind'], ScannerSheetActionId[]>> = {};
  private pending?: (action: ScannerSheetActionId) => void;
  close = jasmine.createSpy('close').and.callFake(async () => this.settle('cancel'));

  ask(state: ScannerSheetState): Promise<ScannerSheetActionId> {
    this.settle('cancel');
    this.shown.push(state);
    const scripted = this.answers[state.kind]?.shift();
    // The installing sheet waits until the test (or the service) settles it.
    if (scripted) { return Promise.resolve(scripted); }
    return new Promise(resolve => this.pending = resolve);
  }
  update(state: ScannerSheetState): void { this.updates.push(state); }
  /** Simulates Cancel / back / tap outside on the open sheet. */
  userCancels(): void { this.settle('cancel'); }
  kinds(): string[] { return this.shown.map(state => state.kind); }
  private settle(action: ScannerSheetActionId): void { const p = this.pending; this.pending = undefined; p?.(action); }
}

const settle = () => new Promise(resolve => setTimeout(resolve, 0));
async function until(check: () => boolean): Promise<void> {
  for (let i = 0; i < 50 && !check(); i++) { await settle(); }
  expect(check()).withContext('condition reached').toBeTrue();
}

describe('ScannerService', () => {
  let service: ScannerService;
  let plugin: FakePlugin;
  let prompt: FakePrompt;
  let env: { platform: string; online: boolean };
  let feedback: { beep: jasmine.Spy };

  beforeEach(() => {
    plugin = new FakePlugin();
    prompt = new FakePrompt();
    env = { platform: 'android', online: true };
    feedback = { beep: jasmine.createSpy('beep') };
    TestBed.configureTestingModule({
      providers: [
        { provide: SCANNER_PLUGIN, useValue: plugin },
        { provide: SCANNER_ENVIRONMENT, useValue: { platform: () => env.platform, online: () => env.online, app: {} } },
        { provide: ScannerPromptService, useValue: prompt },
        { provide: ScanFeedbackService, useValue: feedback },
        { provide: LocalStorageService, useValue: {} },
      ],
    });
    service = TestBed.inject(ScannerService);
  });

  it('builds LR report URLs from DWB_BARCODE_URL and does not fall back to a hard-coded URL', () => {
    expect(service.buildLrReportUrl('AND000003843', 'https://reports.example/PrintView.aspx?report=LR_PRINT&param='))
      .toBe('https://reports.example/PrintView.aspx?report=LR_PRINT&param=LR_NO-AND000003843');
    expect(service.buildLrReportUrl('AND000003843', 'https://reports.example/PrintView.aspx?param=LR_NO-{LR_NO}'))
      .toBe('https://reports.example/PrintView.aspx?param=LR_NO-AND000003843');
    expect(service.buildLrReportUrl('AND000003843')).toBe('');
  });

  it('extracts the LR number from a direct-print URL using DOCNO', () => {
    expect(service.interpretScan('http://reports.example/LRPRINT/VIEW_DIRECTPRINT.aspx?PAGE=LR&DOCNO=BWD000117923'))
      .toEqual(jasmine.objectContaining({ kind: 'url', lrNo: 'BWD000117923' }));
  });

  it('scans straight away when the module is already installed (no sheet, no install)', async () => {
    const outcome = await service.scan();
    expect(outcome).toEqual(jasmine.objectContaining({ status: 'scanned', value: 'LR123', format: 'QR_CODE' }));
    expect(plugin.installGoogleBarcodeScannerModule).not.toHaveBeenCalled();
    expect(prompt.shown).toEqual([]);
  });

  it('beeps once when something is read', async () => {
    await service.scan();
    expect(feedback.beep).toHaveBeenCalledTimes(1);
  });

  it('does not beep on cancel, an empty read or a scanner error', async () => {
    plugin.scanError = new Error('scan canceled.');
    await service.scan();
    plugin.scanError = undefined;
    plugin.scanResult = { barcodes: [] };
    await service.scan();
    plugin.scanError = new Error('camera exploded');
    prompt.answers['scan-failed'] = ['close'];
    await service.scan();
    expect(feedback.beep).not.toHaveBeenCalled();
  });

  it('passes the caller formats to the scanner', async () => {
    await service.scan({ formats: ['QR_CODE' as any, 'CODE_128' as any] });
    expect(plugin.scan).toHaveBeenCalledWith({ formats: ['QR_CODE', 'CODE_128'] });
  });

  it('installs a missing module with progress, then continues to the scan automatically', async () => {
    plugin.available = [false, true];
    const pending = service.scan();
    await until(() => !!plugin.progressHandler && plugin.installGoogleBarcodeScannerModule.calls.count() === 1);
    expect(prompt.kinds()).toEqual(['installing']);
    plugin.emit(State.DOWNLOADING, 40);
    expect(prompt.updates.at(-1)).toEqual(jasmine.objectContaining({ kind: 'installing', progress: 40 }));
    plugin.emit(State.COMPLETED, 100);
    const outcome = await pending;
    expect(outcome.status).toBe('scanned');
    expect(plugin.scan).toHaveBeenCalledTimes(1);
    expect(plugin.listenerRemove).toHaveBeenCalled();
    expect(prompt.close).toHaveBeenCalled();
  });

  it('reports a failed install with Retry, and stops when the user cancels', async () => {
    plugin.available = [false];
    prompt.answers.failed = ['cancel'];
    const pending = service.scan();
    await until(() => !!plugin.progressHandler);
    plugin.emit(State.FAILED);
    const outcome = await pending;
    expect(outcome).toEqual(jasmine.objectContaining({ status: 'unavailable' }));
    expect((outcome as any).ready).toEqual(jasmine.objectContaining({ status: 'install-failed', reason: 'error' }));
    expect(prompt.shown.at(-1)!.actions.map(a => a.id)).toEqual(['retry', 'cancel']);
    expect(plugin.scan).not.toHaveBeenCalled();
    expect(plugin.listenerRemove).toHaveBeenCalled();
  });

  it('retries the install when the user taps Try again', async () => {
    plugin.available = [false, true];
    prompt.answers.failed = ['retry'];
    const pending = service.scan();
    await until(() => plugin.installGoogleBarcodeScannerModule.calls.count() === 1 && !!plugin.progressHandler);
    plugin.emit(State.FAILED);
    await until(() => plugin.installGoogleBarcodeScannerModule.calls.count() === 2);
    plugin.emit(State.COMPLETED);
    expect((await pending).status).toBe('scanned');
  });

  it('does not attempt a download while offline and says so', async () => {
    plugin.available = [false];
    env.online = false;
    prompt.answers.failed = ['cancel'];
    const outcome: any = await service.scan();
    expect(plugin.installGoogleBarcodeScannerModule).not.toHaveBeenCalled();
    expect(outcome.ready).toEqual(jasmine.objectContaining({ status: 'install-failed', reason: 'offline' }));
    expect(prompt.shown[0].message).toContain('offline');
  });

  it('maps a missing Google Play services error and a storage error to clear messages', async () => {
    plugin.available = [false];
    plugin.installError = new Error('17: API: ModuleInstall.API is not available on this device.');
    prompt.answers.failed = ['cancel', 'cancel'];
    let outcome: any = await service.scan();
    expect(outcome.ready.reason).toBe('no-play-services');
    plugin.installError = new Error('Insufficient storage space');
    outcome = await service.scan();
    expect(outcome.ready.reason).toBe('storage');
  });

  it('treats "already installed" from the install call as ready', async () => {
    plugin.available = [false, true];
    plugin.installError = new Error('The Google Barcode Scanner Module is already installed.');
    expect((await service.scan()).status).toBe('scanned');
  });

  it('times out a stuck download and removes the listener', fakeAsync(() => {
    plugin.available = [false];
    prompt.answers.failed = ['cancel'];
    let outcome: any;
    service.ensureReady().then(result => outcome = result);
    flushMicrotasks();
    expect(plugin.installGoogleBarcodeScannerModule).toHaveBeenCalled();
    tick(SCANNER_INSTALL_TIMEOUT_MS);
    flushMicrotasks();
    expect(outcome).toEqual(jasmine.objectContaining({ status: 'install-failed', reason: 'timeout' }));
    expect(plugin.listenerRemove).toHaveBeenCalled();
  }));

  it('lets the user leave the download (Cancel / back) as a normal cancel', async () => {
    plugin.available = [false];
    const pending = service.scan();
    await until(() => !!plugin.progressHandler);
    prompt.userCancels();
    expect(await pending).toEqual(jasmine.objectContaining({ status: 'cancelled' }));
    expect(plugin.listenerRemove).toHaveBeenCalled();
    expect(plugin.scan).not.toHaveBeenCalled();
  });

  it('runs one install for two taps, and remembers the module for the session', async () => {
    plugin.available = [false, true];
    const first = service.scan();
    const second = service.scan();
    await until(() => !!plugin.progressHandler);
    plugin.emit(State.COMPLETED);
    const results = await Promise.all([first, second]);
    expect(plugin.installGoogleBarcodeScannerModule).toHaveBeenCalledTimes(1);
    expect(results.map(r => r.status).sort()).toEqual(['cancelled', 'scanned']);
    const checks = plugin.isGoogleBarcodeScannerModuleAvailable.calls.count();
    await service.scan();
    expect(plugin.isGoogleBarcodeScannerModuleAvailable.calls.count()).toBe(checks);
  });

  it('treats the user closing the scanner as cancelled, not an error', async () => {
    plugin.scanError = new Error('scan canceled.');
    expect(await service.scan()).toEqual(jasmine.objectContaining({ status: 'cancelled' }));
    expect(prompt.shown).toEqual([]);
  });

  it('shows a scanner error with Try again when the scan itself fails', async () => {
    plugin.scanError = new Error('camera exploded');
    prompt.answers['scan-failed'] = ['close'];
    expect((await service.scan()).status).toBe('failed');
    expect(prompt.kinds()).toEqual(['scan-failed']);
  });

  it('on the web shows "use the mobile app" instead of crashing, and offers manual entry', async () => {
    env.platform = 'web';
    prompt.answers.unsupported = ['manual'];
    const outcome = await service.scan({ allowManualEntry: true });
    expect(outcome.status).toBe('manual');
    expect(prompt.kinds()).toEqual(['unsupported']);
    expect(plugin.scan).not.toHaveBeenCalled();
    expect(plugin.isSupported).not.toHaveBeenCalled();
  });

  it('does not ask for camera permission for the Android single scan', async () => {
    plugin.permission = { check: 'prompt', request: 'denied' };
    await service.scan();
    expect(plugin.checkPermissions).not.toHaveBeenCalled();
  });

  describe('camera permission (continuous scan)', () => {
    it('explains first, then asks; granted means ready', async () => {
      plugin.permission = { check: 'prompt', request: 'granted' };
      prompt.answers['permission-explain'] = ['continue'];
      expect((await service.ensureReady({ continuous: true })).status).toBe('ready');
      expect(prompt.kinds()).toEqual(['permission-explain']);
      expect(plugin.requestPermissions).toHaveBeenCalledTimes(1);
      expect(plugin.isGoogleBarcodeScannerModuleAvailable).not.toHaveBeenCalled();
    });

    it('denied once: offers Try again, and reports permission-denied if the user gives up', async () => {
      plugin.permission = { check: 'prompt', request: 'prompt-with-rationale' };
      prompt.answers['permission-explain'] = ['continue'];
      prompt.answers['permission-denied'] = ['cancel'];
      const result = await service.ensureReady({ continuous: true });
      expect(result.status).toBe('permission-denied');
      expect(prompt.kinds()).toEqual(['permission-explain', 'permission-denied']);
      expect(prompt.shown[1].actions[0].id).toBe('retry');
    });

    it('permanently denied: offers Open settings', async () => {
      plugin.permission = { check: 'denied', request: 'denied' };
      prompt.answers['permission-blocked'] = ['settings'];
      const result = await service.ensureReady({ continuous: true });
      expect(result.status).toBe('permission-blocked');
      expect(plugin.openSettings).toHaveBeenCalled();
      expect(plugin.requestPermissions).not.toHaveBeenCalled();
    });

    it('cancelling the explanation is a cancel, not a denial', async () => {
      plugin.permission = { check: 'prompt', request: 'granted' };
      prompt.answers['permission-explain'] = ['cancel'];
      expect((await service.ensureReady({ continuous: true })).status).toBe('cancelled');
      expect(plugin.requestPermissions).not.toHaveBeenCalled();
    });
  });

  it('continuous scan cleans up: camera stopped, every listener removed, page background restored', async () => {
    const removes: jasmine.Spy[] = [];
    const handle = () => { const remove = jasmine.createSpy('remove').and.resolveTo(undefined); removes.push(remove); return { remove }; };
    (plugin as any).addListener = jasmine.createSpy('addListener').and.callFake(async () => handle());
    (plugin as any).startScan = jasmine.createSpy('startScan').and.resolveTo(undefined);
    (plugin as any).stopScan = jasmine.createSpy('stopScan').and.resolveTo(undefined);
    (plugin as any).getMaxZoomRatio = jasmine.createSpy('getMaxZoomRatio').and.resolveTo({ zoomRatio: 1 });
    const app = { addListener: jasmine.createSpy('app.addListener').and.callFake(async () => handle()) };
    const feedback = { prepare: jasmine.createSpy(), stop: jasmine.createSpy(), success: jasmine.createSpy(), error: jasmine.createSpy() };
    TestBed.resetTestingModule();
    TestBed.configureTestingModule({
      providers: [
        { provide: SCANNER_PLUGIN, useValue: plugin },
        { provide: SCANNER_ENVIRONMENT, useValue: { platform: () => 'android', online: () => true, app } },
        { provide: ScannerPromptService, useValue: prompt },
        { provide: ScanFeedbackService, useValue: feedback },
        { provide: LocalStorageService, useValue: {} },
      ],
    });
    const continuous = TestBed.inject(ScannerService);
    const running = continuous.scanContinuously(async () => ({ ok: true, message: 'ok' }));
    await until(() => (plugin as any).startScan.calls.count() === 1);
    expect(document.body.classList).toContain('fm-camera-active');
    await continuous.stopContinuous();
    await running;
    expect((plugin as any).stopScan).toHaveBeenCalled();
    expect(removes.length).toBe(4);
    removes.forEach(remove => expect(remove).toHaveBeenCalled());
    expect(document.body.classList).not.toContain('fm-camera-active');
    expect(document.querySelector('.fm-continuous-scanner')).toBeNull();
    expect(feedback.stop).toHaveBeenCalled();
  });

  it('continuous scan with camera permission refused does not open the camera', async () => {
    (plugin as any).startScan = jasmine.createSpy('startScan');
    plugin.permission = { check: 'denied', request: 'denied' };
    prompt.answers['permission-blocked'] = ['cancel'];
    await service.scanContinuously(async () => ({ ok: true, message: 'ok' }));
    expect((plugin as any).startScan).not.toHaveBeenCalled();
    expect(prompt.kinds()).toEqual(['permission-blocked']);
  });

  it('reports a device without a camera as unsupported', async () => {
    plugin.supported = false;
    prompt.answers.unsupported = ['close'];
    const outcome: any = await service.scan();
    expect(outcome.ready.status).toBe('unsupported');
  });
});
