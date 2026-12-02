import {ScanFeedbackService} from './scan-feedback.service';
import {App} from '@capacitor/app';
import {Capacitor} from '@capacitor/core';
// The ONLY import of the scanner plugin in the app. Screens call
// ScannerService.scan() (usually through the appScan directive) and never
// touch the plugin themselves.
import {BarcodeScanner,BarcodeFormat,GoogleBarcodeScannerModuleInstallState,LensFacing} from '@capacitor-mlkit/barcode-scanning';
import { inject, Injectable, InjectionToken } from '@angular/core';
import { LocalStorageService } from './../core/localstorage.service';
import { ScannerPromptService } from './scanner-prompt.service';
import { ScannerSheetAction, ScannerSheetState } from './scanner-sheet.component';
import { SCANNER_STRINGS as S } from './scanner.strings';

export { BarcodeFormat };

/**
 * Formats each kind of scan accepts. Our own stickers (CN box, LR copy, DWB)
 * are printed by tsc-printer.service as QR codes and Code128 barcodes; e-way
 * bills come from the government portal and other printers, so they accept more.
 */
export const SCAN_FORMATS = {
  lrSticker: [BarcodeFormat.QrCode, BarcodeFormat.Code128],
  ewayBill: [BarcodeFormat.QrCode, BarcodeFormat.Code128, BarcodeFormat.Code39, BarcodeFormat.Pdf417, BarcodeFormat.DataMatrix],
  drsSheet: [BarcodeFormat.QrCode, BarcodeFormat.Code128],
} as const satisfies Record<string, readonly BarcodeFormat[]>;

/** The plugin surface the service uses; a token so unit tests can mock it. */
export const SCANNER_PLUGIN = new InjectionToken<typeof BarcodeScanner>('SCANNER_PLUGIN', {
  providedIn: 'root', factory: () => BarcodeScanner,
});

export interface ScannerEnvironment {
  platform(): string;
  online(): boolean;
  app: typeof App;
}

export const SCANNER_ENVIRONMENT = new InjectionToken<ScannerEnvironment>('SCANNER_ENVIRONMENT', {
  providedIn: 'root',
  factory: () => ({ platform: () => Capacitor.getPlatform(), online: () => navigator.onLine !== false, app: App }),
});

/** How long to wait for the Google scanner module download before giving up. */
export const SCANNER_INSTALL_TIMEOUT_MS = 120000;

export type ScannerReadyStatus =
  | 'ready' | 'permission-denied' | 'permission-blocked' | 'install-failed' | 'unsupported' | 'cancelled';

export interface ScannerReadyResult {
  status: ScannerReadyStatus;
  /** Finer cause, e.g. offline / timeout / no-play-services / storage / user / web. */
  reason?: string;
  message?: string;
  /** The user chose "Enter manually" on the sheet. */
  manual?: boolean;
}

export interface ScanRequest {
  /** Restrict what the scanner looks for; omit to accept every format. */
  formats?: readonly BarcodeFormat[];
  /** Return every code read in one pass instead of only the first. */
  multiple?: boolean;
  /** Offer "Enter manually" on the sheet when scanning is not possible. */
  allowManualEntry?: boolean;
}

export interface ScannedCode { value: string; format: string; }

export type ScanOutcome =
  | { status: 'scanned'; value: string; format: string; codes: ScannedCode[] }
  | { status: 'cancelled'; reason?: string }
  | { status: 'manual' }
  | { status: 'unavailable'; ready: ScannerReadyResult }
  | { status: 'failed'; message: string };

const READY: ScannerReadyResult = { status: 'ready' };

/**
 * Result of interpreting a raw scanned value coming from either the mobile
 * camera scanner or a handheld/USB "handyscan" barcode gun (keyboard-wedge input).
 *
 * kind:
 *  - 'url'   : the scanned payload is a full report/print URL (e.g. an "Invoice Copy"
 *              DWB sticker whose barcode encodes the LR PDF print link). Callers should
 *              open/redirect to `url` rather than treat it as a filter value.
 *  - 'boxQr' : the scanned payload is a CN box QR of the form "LRNO-box/total".
 *  - 'lrNo'  : a plain LR/CN number (e.g. an "LR Copy" DWB sticker, which only encodes
 *              the LR number). Callers should use `lrNo` to filter a list.
 */
export interface ScanInterpretation {
  kind: 'url' | 'boxQr' | 'lrNo';
  lrNo: string;
  url?: string;
}

@Injectable({
  providedIn: 'root',
})
export class ScannerService {
  protected feedback=inject(ScanFeedbackService);
  protected camera=inject(SCANNER_PLUGIN);
  private env=inject(SCANNER_ENVIRONMENT);
  protected app=this.env.app;
  private prompt=inject(ScannerPromptService);
  private finishContinuous?:()=>void;
  /** Google scanner module known to be installed - remembered for the session. */
  private moduleReady=false;
  /** The one install in flight; every caller that needs the module awaits it. */
  private installing?:Promise<ScannerReadyResult>;
  private supported?:boolean;
  private scanning=false;

  async stopContinuous(){this.finishContinuous?.();}

  /**
   * Gets the scanner ready, showing the shared sheet only when something is
   * actually happening:
   * - web: unsupported (the scanner is a mobile-app feature);
   * - Android single scan: ensures the Google Barcode Scanner module, which Play
   *   services delivers on demand, downloading it with progress if missing;
   * - continuous scan (in-app camera) or iOS: ensures camera permission. Android's
   *   single scan runs in Google's own scanner screen and needs no permission.
   */
  async ensureReady(options:{continuous?:boolean;allowManualEntry?:boolean}={}):Promise<ScannerReadyResult> {
    const platform=this.env.platform();
    if(platform==='web')return this.unsupported(S.unsupportedWeb,'web',options.allowManualEntry);
    if(!await this.isSupported())return this.unsupported(S.unsupportedDevice,'no-camera',options.allowManualEntry);
    if(platform==='android'&&!options.continuous){
      const module=await this.ensureModule(options.allowManualEntry);
      if(module.status!=='ready')return module;
    }
    if(options.continuous||platform==='ios'){
      const permission=await this.ensurePermission();
      if(permission.status!=='ready')return permission;
    }
    return READY;
  }

  /**
   * One scan: ensureReady(), then the scanner. Cancelling (back on the scanner
   * screen) is a normal 'cancelled' outcome, never an error. Every problem the
   * user needs to know about is already shown on the shared sheet, so callers
   * only act on 'scanned' (and 'manual' if they offer manual entry).
   *
   * Only one scan runs at a time. A second tap (another button) while one is
   * preparing shares the same module install, but does not open a second
   * scanner afterwards - it resolves 'cancelled' (reason 'busy').
   */
  async scan(request:ScanRequest={}):Promise<ScanOutcome> {
    const joined=this.scanning;
    this.scanning=true;
    try{
      const ready=await this.ensureReady({allowManualEntry:request.allowManualEntry});
      if(ready.status!=='ready'){
        if(ready.manual)return {status:'manual'};
        return ready.status==='cancelled'?{status:'cancelled',reason:ready.reason}:{status:'unavailable',ready};
      }
      if(joined)return {status:'cancelled',reason:'busy'};
      return await this.readCode(request);
    }finally{
      if(!joined)this.scanning=false;
    }
  }

  private async readCode(request:ScanRequest):Promise<ScanOutcome> {
    try{
      const result=await this.camera.scan(request.formats?.length?{formats:[...request.formats]}:{});
      const codes=(result?.barcodes||[])
        .map(code=>({value:String(code.rawValue||code.displayValue||'').trim(),format:String(code.format||'')}))
        .filter(code=>!!code.value);
      if(!codes.length)return {status:'cancelled',reason:'empty'};
      // Something was read: confirm it, whatever the page then does with the value.
      this.feedback.beep();
      return {status:'scanned',value:codes[0].value,format:codes[0].format,codes:request.multiple?codes:[codes[0]]};
    }catch(error:any){
      const message=String(error?.message||error||'');
      if(/cancel/i.test(message))return {status:'cancelled',reason:'user'};
      // The module can be removed by the system; check again next time.
      if(/not available/i.test(message))this.moduleReady=false;
      const choice=await this.prompt.ask({kind:'scan-failed',title:S.scanFailedTitle,message:S.scanFailed,
        actions:[{id:'retry',label:S.retry,primary:true},{id:'close',label:S.close}]});
      await this.prompt.close();
      if(choice!=='retry')return {status:'failed',message:message||S.scanFailed};
      // Retry re-checks the module too (it may be the reason the scan failed).
      const ready=await this.ensureReady({allowManualEntry:request.allowManualEntry});
      if(ready.status!=='ready')return ready.manual?{status:'manual'}:{status:'unavailable',ready};
      return this.readCode(request);
    }
  }

  /**
   * Reads any barcode/QR off an already-captured image file (not the live
   * camera) and returns the first 12-digit e-way bill number found, or '' if
   * none. Used by the AI Scan-to-Create CN flow: the document photo is decoded
   * on-device so the EWB number can be sent to the backend alongside the image,
   * no AI key on the phone. Best-effort - on web, or when the image carries no
   * readable code, it returns '' and the backend simply reads the whole document.
   */
  async readEwayBillFromImage(path:string):Promise<string> {
    if(!path||this.env.platform()==='web')return '';
    try{
      const result=await this.camera.readBarcodesFromImage({path,formats:[...SCAN_FORMATS.ewayBill]});
      for(const code of result?.barcodes||[]){
        const match=String(code.rawValue||code.displayValue||'').match(/\d{12}/);
        if(match)return match[0];
      }
    }catch{
      // No Google scanner module, unreadable image, etc. - the backend full-reads.
    }
    return '';
  }

  async isSupported():Promise<boolean> {
    if(this.env.platform()==='web')return false;
    if(this.supported===undefined){
      try{this.supported=!!(await this.camera.isSupported()).supported;}catch{this.supported=false;}
    }
    return this.supported;
  }

  async openCameraSettings(): Promise<void> { await this.camera.openSettings(); }

  private async unsupported(message:string,reason:string,allowManualEntry?:boolean):Promise<ScannerReadyResult> {
    const actions:ScannerSheetAction[]=[{id:'close',label:S.close,primary:!allowManualEntry}];
    if(allowManualEntry)actions.unshift({id:'manual',label:S.manualEntry,primary:true});
    const choice=await this.prompt.ask({kind:'unsupported',title:S.unsupportedTitle,message,actions});
    await this.prompt.close();
    return {status:'unsupported',reason,message,manual:choice==='manual'};
  }

  private async ensureModule(allowManualEntry?:boolean):Promise<ScannerReadyResult> {
    if(this.moduleReady)return READY;
    // Join an install that is already running instead of starting a second one.
    if(this.installing)return this.installing;
    try{
      if((await this.camera.isGoogleBarcodeScannerModuleAvailable()).available){this.moduleReady=true;return READY;}
    }catch(error){
      // The availability check itself fails without Google Play services; the
      // install attempt below reports the precise cause on the sheet.
    }
    if(this.installing)return this.installing;
    this.installing=this.installWithSheet(allowManualEntry).finally(()=>this.installing=undefined);
    return this.installing;
  }

  /** Install attempts with Retry until it works or the user gives up. */
  private async installWithSheet(allowManualEntry?:boolean):Promise<ScannerReadyResult> {
    for(;;){
      const attempt=await this.installOnce();
      if(attempt.status==='ready'){this.moduleReady=true;await this.prompt.close();return READY;}
      if(attempt.status==='cancelled'){await this.prompt.close();return attempt;}
      const actions:ScannerSheetAction[]=[{id:'retry',label:S.retry,primary:true}];
      if(allowManualEntry)actions.push({id:'manual',label:S.manualEntry});
      actions.push({id:'cancel',label:S.cancel});
      const choice=await this.prompt.ask({kind:'failed',title:S.installFailedTitle,message:attempt.message||S.installError,actions});
      if(choice==='retry')continue;
      await this.prompt.close();
      return {...attempt,manual:choice==='manual'};
    }
  }

  /**
   * One download attempt. Settles exactly once: completed, failed, cancelled by
   * Play services, timed out, the plugin threw, or the user left the sheet
   * (Cancel / back / tap outside). Leaving only stops waiting - Play services
   * keeps downloading, and the next scan re-checks availability.
   */
  private installOnce():Promise<ScannerReadyResult> {
    if(!this.env.online())return Promise.resolve(this.installFailure('offline'));
    const installing=(progress:number|null):ScannerSheetState=>({kind:'installing',title:S.preparingTitle,message:S.preparingBody,progress,actions:[{id:'cancel',label:S.cancel}]});
    return new Promise<ScannerReadyResult>(resolve=>{
      let settled=false;
      let listener:{remove:()=>Promise<void>}|undefined;
      const finish=(result:ScannerReadyResult)=>{
        if(settled)return;
        settled=true;
        clearTimeout(timer);
        void listener?.remove();
        listener=undefined;
        resolve(result);
      };
      const timer=setTimeout(()=>finish(this.installFailure('timeout')),SCANNER_INSTALL_TIMEOUT_MS);
      void this.prompt.ask(installing(null)).then(()=>finish({status:'cancelled',reason:'user'}));
      const confirmInstalled=async()=>{
        try{
          const {available}=await this.camera.isGoogleBarcodeScannerModuleAvailable();
          finish(available?READY:this.installFailure('error'));
        }catch(error){finish(this.mapInstallError(error));}
      };
      void (async()=>{
        try{
          const handle=await this.camera.addListener('googleBarcodeScannerModuleInstallProgress',event=>{
            if(settled)return;
            switch(event.state){
              case GoogleBarcodeScannerModuleInstallState.COMPLETED:void confirmInstalled();break;
              case GoogleBarcodeScannerModuleInstallState.FAILED:finish(this.installFailure('error'));break;
              case GoogleBarcodeScannerModuleInstallState.CANCELED:finish(this.installFailure('cancelled'));break;
              case GoogleBarcodeScannerModuleInstallState.DOWNLOAD_PAUSED:
                this.prompt.update({kind:'paused',title:S.pausedTitle,message:S.pausedBody,progress:event.progress??null,actions:[{id:'cancel',label:S.cancel}]});break;
              default:
                this.prompt.update(installing(typeof event.progress==='number'?Math.round(event.progress):null));
            }
          });
          if(settled){void handle.remove();return;}
          listener=handle;
          await this.camera.installGoogleBarcodeScannerModule();
        }catch(error:any){
          // Installed between the check and the request: nothing to wait for.
          if(/already installed/i.test(String(error?.message||error)))finish(READY);
          else finish(this.mapInstallError(error));
        }
      })();
    });
  }

  private mapInstallError(error:any):ScannerReadyResult {
    const text=String(error?.message||error||'');
    if(/network|offline|unreachable|timed? ?out|\b7:/i.test(text))return this.installFailure('offline');
    if(/storage|space|disk/i.test(text))return this.installFailure('storage');
    if(/play services|API_UNAVAILABLE|not available on this device|SERVICE_(MISSING|INVALID|DISABLED|VERSION_UPDATE_REQUIRED)|\b(1|2|3|9|16|17):/i.test(text))return this.installFailure('no-play-services');
    return this.installFailure('error');
  }

  private installFailure(reason:'offline'|'timeout'|'no-play-services'|'storage'|'cancelled'|'error'):ScannerReadyResult {
    const message={offline:S.installOffline,timeout:S.installTimeout,'no-play-services':S.installNoPlayServices,storage:S.installStorage,cancelled:S.installCancelled,error:S.installError}[reason];
    return {status:'install-failed',reason,message};
  }

  /**
   * Camera permission with a short explanation first. Android reports a
   * one-time denial as 'prompt-with-rationale' (ask again: Try again) and a
   * permanent one as 'denied' (only Settings can fix it: Open settings).
   */
  private async ensurePermission():Promise<ScannerReadyResult> {
    const allowed=(state:string)=>state==='granted'||state==='limited';
    let state:string=(await this.camera.checkPermissions()).camera;
    if(allowed(state))return READY;
    for(;;){
      if(state==='denied')return this.permissionBlocked();
      const deniedBefore=state==='prompt-with-rationale';
      const choice=await this.prompt.ask(deniedBefore
        ?{kind:'permission-denied',title:S.permissionDeniedTitle,message:S.permissionDenied,actions:[{id:'retry',label:S.retry,primary:true},{id:'cancel',label:S.cancel}]}
        :{kind:'permission-explain',title:S.permissionTitle,message:S.permissionExplain,actions:[{id:'continue',label:S.continue,primary:true},{id:'cancel',label:S.cancel}]});
      // The system permission dialog must not open under the sheet.
      await this.prompt.close();
      if(choice!=='continue'&&choice!=='retry')return deniedBefore?{status:'permission-denied',message:S.permissionDenied}:{status:'cancelled',reason:'user'};
      state=(await this.camera.requestPermissions()).camera;
      if(allowed(state))return READY;
    }
  }

  private async permissionBlocked():Promise<ScannerReadyResult> {
    const choice=await this.prompt.ask({kind:'permission-blocked',title:S.permissionBlockedTitle,message:S.permissionBlocked,
      actions:[{id:'settings',label:S.openSettings,primary:true},{id:'cancel',label:S.cancel}]});
    await this.prompt.close();
    if(choice==='settings')await this.camera.openSettings().catch(()=>undefined);
    return {status:'permission-blocked',message:S.permissionBlocked};
  }

  async scanContinuously(onScan:(barcode:string)=>Promise<{ok:boolean;message:string;counted?:boolean}>,getPackages:()=>string[]=()=>[]):Promise<void> {
    if(this.finishContinuous)throw new Error('Scanner is already active.');
    // Platform + permission go through the shared flow, which has already told
    // the user what is wrong (and offered Try again / Open settings).
    const ready=await this.ensureReady({continuous:true});
    if(ready.status!=='ready')return;
    const overlay=document.createElement('section');overlay.className='fm-continuous-scanner';
    const help=document.createElement('p');help.textContent='Scan one package at a time. Keep the whole barcode inside the frame.';
    const frame=document.createElement('div');frame.className='fm-scan-frame';frame.setAttribute('aria-hidden','true');
    const panel=document.createElement('div');panel.className='fm-scan-panel';
    const status=document.createElement('p');status.setAttribute('role','status');status.textContent='Ready to scan';
    const packages=document.createElement('div');packages.className='fm-scan-packages';packages.setAttribute('aria-label','Scanned packages');
    const pending=document.createElement('div');pending.className='fm-scan-pending';
    const controls=document.createElement('div');controls.className='fm-scan-controls';
    const torch=document.createElement('button');torch.type='button';torch.textContent='Torch';
    const zoom=document.createElement('button');zoom.type='button';zoom.textContent='Zoom 1×';
    const stop=document.createElement('button');stop.textContent='Done scanning';stop.type='button';
    controls.append(torch,zoom,stop);panel.append(status,packages,pending,controls);overlay.append(help,frame,panel);
    let resolve!:()=>void;const done=new Promise<void>(r=>resolve=r);let stopped=false;
    this.finishContinuous=()=>{stopped=true;resolve();};stop.onclick=()=>this.finishContinuous?.();
    const active=new Map<string,Promise<void>>(),seen=new Set<string>(),lastRead=new Map<string,number>();
    let validationOpen=false;
    let listener:any,scanError:any,back:any,appState:any,ratio=1,maxZoom=1,torchOn=false,failure='';
    const validation=document.createElement('div');validation.className='fm-scan-validation';validation.hidden=true;validation.setAttribute('role','alertdialog');validation.setAttribute('aria-modal','true');validation.setAttribute('aria-label','Scan validation');
    const validationCard=document.createElement('section');const validationTitle=document.createElement('h2');validationTitle.textContent='Scan validation';const validationText=document.createElement('p');const validationOk=document.createElement('button');validationOk.type='button';validationOk.textContent='OK — Continue scanning';validationOk.onclick=()=>{validationOpen=false;validation.hidden=true;};validationCard.append(validationTitle,validationText,validationOk);validation.append(validationCard);overlay.append(validation);
    const showValidation=(message:string)=>{if(stopped)return;validationOpen=true;validationText.textContent=message;validation.hidden=false;validationOk.focus();};
    const render=()=>{
      packages.replaceChildren();
      for(const value of getPackages()){const row=document.createElement('div');row.textContent=value;packages.append(row);}
      if(!packages.childElementCount)packages.textContent='Scanned packages will appear here.';
      pending.textContent=active.size?'Checking '+active.size+' package(s): '+[...active.keys()].join(', '):'';
    };
    torch.onclick=async()=>{try{await this.camera.toggleTorch();torchOn=!torchOn;torch.textContent=torchOn?'Torch on':'Torch';}catch{status.textContent='Torch is unavailable on this device.';}};
    zoom.onclick=async()=>{try{ratio=ratio>=Math.min(2,maxZoom)?1:Math.min(maxZoom,ratio+.5);await this.camera.setZoomRatio({zoomRatio:ratio});zoom.textContent='Zoom '+ratio+'×';}catch{status.textContent='Zoom is unavailable on this device.';}};
    try {
      // mlkit 7 renamed this event to 'barcodesScanned' and now delivers an array of
      // barcodes per event (was a single 'barcodeScanned' / event.barcode in mlkit 6).
      listener=await this.camera.addListener('barcodesScanned',event=>{
        if(stopped||validationOpen||document.querySelector('.package-history-overlay'))return;
        for(const barcode of event.barcodes||[]){
          const value=(barcode.rawValue || barcode.displayValue || '').trim();if(!value){this.feedback.error();continue;}
          if(active.has(value))continue;
          const now=Date.now();if(now-(lastRead.get(value)||0)<1800)continue;lastRead.set(value,now);
          if(seen.has(value)){this.feedback.error('Already scanned');status.textContent=value+' — already scanned. Duplicate ignored.';showValidation(status.textContent);continue;}
          // Never block camera callbacks on network lookup. The page journals each read
          // immediately and shares one lookup across the packages of the same LR.
          const work=Promise.resolve().then(()=>onScan(value)).then(result=>{
            if(result.ok)seen.add(value);
            if(!stopped){if(result.ok&&result.counted!==false)this.feedback.success();else if(!result.ok){this.feedback.error(result.message);showValidation(result.message);}}
            status.textContent=value+' — '+result.message;if(this.feedback.voiceError)status.textContent+=' '+this.feedback.voiceError;
          }).catch(()=>{if(!stopped)this.feedback.error();status.textContent=value+' — could not finish. Check pending scans in the draft.';showValidation(status.textContent);}).finally(()=>{active.delete(value);render();});
          active.set(value,work);render();
        }
      });
      scanError=await this.camera.addListener('scanError',event=>{failure=event.message||'Camera scanning stopped.';this.feedback.error();this.finishContinuous?.();});
      back=await this.app.addListener('backButton',()=>this.finishContinuous?.());
      appState=await this.app.addListener('appStateChange',state=>{if(!state.isActive)this.finishContinuous?.();});
      document.body.append(overlay);document.body.classList.add('fm-camera-active');render();this.feedback.prepare();
      await this.camera.startScan({formats:[BarcodeFormat.QrCode,BarcodeFormat.Code128,BarcodeFormat.Code39,BarcodeFormat.Ean13,BarcodeFormat.DataMatrix],lensFacing:LensFacing.Back});
      void this.camera.getMaxZoomRatio().then(result=>{maxZoom=result.zoomRatio;zoom.disabled=maxZoom<=1;}).catch(()=>{zoom.disabled=true;});
      await done;
    } finally {
      stopped=true;this.feedback.stop();
      await this.camera.stopScan().catch(()=>{});await listener?.remove();await scanError?.remove();await back?.remove();await appState?.remove();
      document.body.classList.remove('fm-camera-active');overlay.remove();this.finishContinuous=undefined;
      await Promise.allSettled([...active.values()]);
    }
    if(failure)throw new Error(failure);
  }



  constructor(private LocalStorageService: LocalStorageService) { }

  generateQrLabels(
    lrNo: string,
    totalBoxes: number,
    lrDetails: any[]
  ) {

    const qrList: any[] = [];

    let runningBoxNo = 1;

    for (const detail of lrDetails) {

      const qty = Number(detail.ItemQty || 0);

      for (let i = 0; i < qty; i++) {

        qrList.push({
          lrNo: lrNo,
          boxNo: runningBoxNo,
          totalBoxes: totalBoxes,
          qrText: `${lrNo}-${runningBoxNo}/${totalBoxes}`
        });

        runningBoxNo++;
      }
    }

    return qrList;
  }

  /**
   * Builds the LR-PDF print URL for a given LR number, using the same
   * `{LR_NO}` / `{0}` template substitution as the DWB print screen. The
   * `DWB_BARCODE_URL` app variable must be supplied; no URL is hard-coded.
   */
  buildLrReportUrl(lrNo: string, template?: string): string {
    const configuredTemplate = String(template || '').trim();
    if (!configuredTemplate) { return ''; }
    const encodedLrNo = encodeURIComponent(lrNo);
    if (/[?&]param=$/i.test(configuredTemplate)) {
      return `${configuredTemplate}LR_NO-${encodedLrNo}`;
    }
    return configuredTemplate
      .replace(/\{LR_NO\}/gi, encodedLrNo)
      .replace(/\{0\}/g, encodedLrNo);
  }

  /**
   * Interpret a raw value coming off a barcode/QR scan (mobile camera or a
   * handheld "handyscan" gun) and decide what it means:
   *  - "INV-<lrNo>" (an "Invoice Copy" DWB sticker's short barcode payload, kept
   *    short so it prints as a compact Code128 barcode) -> kind 'url', `url` built
   *    from the LR number via `buildLrReportUrl`.
   *  - a full URL (older Invoice Copy stickers that encoded the whole link) -> kind
   *    'url', with `lrNo` extracted from the LR_NO or DOCNO parameter.
   *  - a CN box QR "LRNO-box/total" -> kind 'boxQr', with `lrNo` extracted.
   *  - anything else (an "LR Copy" DWB sticker, or a bare LR/CN number) -> kind 'lrNo'.
   */
  interpretScan(raw: string, urlTemplate?: string): ScanInterpretation {
    const value = (raw || '').trim();

    const shortInvoiceMatch = value.match(/^INV[-:]([A-Za-z0-9]+)$/i);
    if (shortInvoiceMatch) {
      const lrNo = shortInvoiceMatch[1];
      return { kind: 'url', lrNo, url: this.buildLrReportUrl(lrNo, urlTemplate) };
    }

    if (/^https?:\/\//i.test(value) || /PrintView\.aspx/i.test(value)) {
      const lrMatch = value.match(/LR_NO-([A-Za-z0-9]+)/i) || value.match(/[?&]DOCNO=([A-Za-z0-9]+)/i);
      return { kind: 'url', lrNo: lrMatch ? lrMatch[1] : '', url: value };
    }

    const boxQrMatch = value.match(/^(.+)-(\d+)\/(\d+)$/);
    if (boxQrMatch) {
      return { kind: 'boxQr', lrNo: boxQrMatch[1] };
    }

    return { kind: 'lrNo', lrNo: value };
  }

  /**
   * Creates a keydown handler that buffers fast, scanner-speed keystrokes coming
   * from a handheld/USB "handyscan" barcode gun (keyboard-wedge input) and calls
   * `onScan` with the assembled value once Enter is pressed. Wire it up on a page
   * with:
   *
   *   private handyScan = this.scannerService.createHandyScanListener(value => this.applyScan(value));
   *   @HostListener('document:keydown', ['$event'])
   *   onKeydown(event: KeyboardEvent) { this.handyScan(event); }
   *
   * A minimum burst length + inter-key speed guard keeps normal typing (followed by
   * an Enter press) from being misread as a scan.
   */
  createHandyScanListener(
    onScan: (value: string) => void,
    options?: { minLength?: number; maxKeyGapMs?: number }
  ): (event: KeyboardEvent) => void {
    const minLength = options?.minLength ?? 4;
    const maxKeyGapMs = options?.maxKeyGapMs ?? 120;
    let buffer = '';
    let lastKeyAt = 0;

    return (event: KeyboardEvent): void => {
      const now = Date.now();
      if (now - lastKeyAt > maxKeyGapMs) buffer = '';
      lastKeyAt = now;

      if (event.key === 'Enter') {
        const scanned = buffer.trim();
        buffer = '';
        if (scanned.length >= minLength) {
          onScan(scanned);
        }
        return;
      }

      if (event.key.length === 1 && !event.ctrlKey && !event.altKey && !event.metaKey) {
        buffer += event.key;
      }
    };
  }

  clear() {
    // this.storageService.removeStorage(this.cartStoreName);
    // this.model = null;
    // this.cart$.next(null);
  }

  save(data: any) {
    const model = JSON.stringify(data);
    //this.storageService.setStorage(this.cartStoreName, model);
  }

  async get() {
    // let data: any = this.cart$.value;

    // if (!data) {
    //   data = await this.storageService.getStorage(this.cartStoreName);
    //   console.log(data);

    //   if (data?.value) {
    //     this.model = JSON.parse(data.value);
    //     console.log(this.model);
    //     this.cart$.next(this.model);
    //   }
    // }
  }
}
