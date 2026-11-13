import { inject, Injectable, signal } from '@angular/core';
import { Camera, CameraResultType, CameraSource } from '@capacitor/camera';
import { Filesystem } from '@capacitor/filesystem';
import { DocumentScanner, ResponseType } from '@capgo/capacitor-document-scanner';
import { RestApiService } from 'src/services/api.service';
import { ScannerService } from 'src/framework/scannerServices/scanner.service';
import { CnScanResult, CnScanStage } from './cn-scan.model';

/**
 * AI Scan-to-Create CN - the phone half of the flow.
 *
 * Pipeline:
 *   1. capture a document photo (invoice / e-way bill),
 *   2. decode any 12-digit e-way bill number off the image ON-DEVICE,
 *   3. POST the image (+ decoded EWB) to the backend context `extractCnFromImage`,
 *      which calls the E-Way Bill API and Claude vision SERVER-SIDE (no AI key on
 *      the phone) and returns a confidence-tagged pre-filled CN.
 *
 * The result is stashed here and the home page routes to the CN entry page, which
 * overlays it onto a new CN for the operator to review and save. Nothing is ever
 * saved by this service.
 *
 * Capture uses the NATIVE document scanner (@capgo/capacitor-document-scanner -> iOS
 * VisionKit / Android ML Kit): autofocus, edge-detection and automatic capture with a
 * scanning frame, all handled by the OS. It falls back to @capacitor/camera (manual
 * shutter) when the native scanner is unavailable (older device / no Play Services).
 */
@Injectable({ providedIn: 'root' })
export class CnScanService {
  /** The LR dispatcher component (same id the CN entry page posts under). */
  private static readonly COMPONENT_ID = 'LGT_LR';
  private static readonly EXTRACT_CONTEXT = 'extractCnFromImage';

  private readonly scanner = inject(ScannerService);
  private readonly api = inject(RestApiService);

  /** The last extraction, handed from the home page to the CN entry page. */
  private pending: CnScanResult | null = null;

  /* AI processing screen state - a single global overlay (app.component) subscribes to
     these and renders the staged UI. Stages are set from real pipeline events only. */
  readonly stage = signal<CnScanStage | null>(null);
  readonly stageError = signal<string | null>(null);
  readonly stageImage = signal<string | null>(null);
  private retryFn: (() => void) | null = null;

  setStage(oStage: CnScanStage): void { this.stageError.set(null); this.stage.set(oStage); }
  setStageError(message: string): void { this.stageError.set(message || 'Something went wrong.'); }
  clearStage(): void { this.stage.set(null); this.stageError.set(null); this.stageImage.set(null); }
  /** Home registers how to re-run a scan so the overlay's Retry works after an error. */
  onRetry(fn: () => void): void { this.retryFn = fn; }
  retry(): void { const fn = this.retryFn; this.clearStage(); fn?.(); }

  /**
   * Capture a document and extract a pre-filled CN. Resolves null when the
   * operator cancels the camera; throws with a message on a read/extract failure.
   */
  async captureAndExtract(): Promise<CnScanResult | null> {
    const shot = await this.captureImage();
    if (!shot) { return null; }

    // Decode any e-way bill QR off the FULL-resolution file first (a downscaled image can
    // lose the QR), then shrink the photo for upload.
    const ewbNumber = await this.scanner.readEwayBillFromImage(shot.path);

    // The native scan is often several megapixels; a much smaller JPEG uploads and is read by
    // the vision model far faster, with no loss that matters for OCR. Falls back to the
    // original bytes if the resize can't run.
    const slimBase64 = await this.downscaleJpegBase64(shot.base64);
    this.stageImage.set(slimBase64 ? 'data:image/jpeg;base64,' + slimBase64 : null);
    this.setStage('captured');
    this.setStage('extracting');
    return this.extract(slimBase64, ewbNumber);
  }

  /**
   * Re-encodes a base64 JPEG down to at most `maxDim` on its longest side at the given
   * quality, using an offscreen canvas in the WebView. Cuts a multi-megapixel scan to a
   * few hundred KB so the upload + vision read are quick. Returns the original bytes if
   * anything goes wrong (never blocks the scan on a resize failure).
   */
  private downscaleJpegBase64(rawBase64: string, maxDim = 1600, quality = 0.7): Promise<string> {
    return new Promise<string>((resolve) => {
      if (!rawBase64) { resolve(rawBase64); return; }
      try {
        const img = new Image();
        img.onload = () => {
          try {
            const scale = Math.min(1, maxDim / Math.max(img.width || 1, img.height || 1));
            const w = Math.max(1, Math.round((img.width || 1) * scale));
            const h = Math.max(1, Math.round((img.height || 1) * scale));
            const canvas = document.createElement('canvas');
            canvas.width = w; canvas.height = h;
            const ctx = canvas.getContext('2d');
            if (!ctx) { resolve(rawBase64); return; }
            ctx.drawImage(img, 0, 0, w, h);
            const dataUrl = canvas.toDataURL('image/jpeg', quality);
            const slim = dataUrl.replace(/^data:[^,]*,/, '');
            resolve(slim && slim.length ? slim : rawBase64);
          } catch { resolve(rawBase64); }
        };
        img.onerror = () => resolve(rawBase64);
        img.src = 'data:image/jpeg;base64,' + rawBase64;
      } catch { resolve(rawBase64); }
    });
  }

  /**
   * Capture a document image: base64 (for the backend) plus a local path (for the
   * on-device EWB decode). Prefers the native document scanner (autofocus, edge
   * detection, automatic capture); falls back to the plain camera if it is unavailable.
   */
  private async captureImage(): Promise<{ base64: string; path: string } | null> {
    try {
      const result = await DocumentScanner.scanDocument({
        responseType: ResponseType.ImageFilePath,
        maxNumDocuments: 1,
        letUserAdjustCrop: false,
        croppedImageQuality: 70,
      });
      const path = result?.scannedImages?.[0] || '';
      if (!path) { return null; } // operator cancelled the scanner
      return { base64: await this.readFileBase64(path), path };
    } catch (error: any) {
      if (/cancel|dismiss/i.test(String(error?.message || error))) { return null; }
      // Native scanner unavailable or failed - fall back to the plain camera.
      return this.captureWithCamera();
    }
  }

  /** Fallback capture via @capacitor/camera (manual shutter) for devices without the native scanner. */
  private async captureWithCamera(): Promise<{ base64: string; path: string } | null> {
    try {
      const photo = await Camera.getPhoto({
        resultType: CameraResultType.Uri,
        source: CameraSource.Camera,
        quality: 85,
        correctOrientation: true,
        allowEditing: false,
      });
      const path = photo.path || photo.webPath || '';
      let base64 = '';
      if (photo.path) {
        base64 = await this.readFileBase64(photo.path);
      } else if (photo.webPath) {
        base64 = await this.webPathToBase64(photo.webPath);
      }
      return { base64, path };
    } catch (error: any) {
      // The user backing out of the camera is a normal cancel, not an error.
      if (/cancel|denied|no image/i.test(String(error?.message || error))) { return null; }
      throw error;
    }
  }

  /** Reads a local image file to raw base64 (no data: prefix). */
  private async readFileBase64(path: string): Promise<string> {
    const file = await Filesystem.readFile({ path });
    return typeof file.data === 'string' ? file.data : '';
  }

  /** Web fallback: a camera result is a blob URL, not a file path. */
  private async webPathToBase64(webPath: string): Promise<string> {
    const blob = await (await fetch(webPath)).blob();
    const dataUrl = await new Promise<string>((resolve, reject) => {
      const reader = new FileReader();
      reader.onloadend = () => resolve(String(reader.result || ''));
      reader.onerror = () => reject(reader.error);
      reader.readAsDataURL(blob);
    });
    return dataUrl.replace(/^data:[^,]*,/, '');
  }

  /** POST to the backend and parse the CnScan packet. */
  private extract(imageBase64: string, ewbNumber: string): Promise<CnScanResult> {
    const packets = { ImageBase64: imageBase64, EwbNumber: ewbNumber || '' };
    return new Promise<CnScanResult>((resolve, reject) => {
      // lShowWaitDlg = false: the AI processing overlay (cn-scan-processing) is already
      // on screen with its own staged UI; the framework's global "Loading…" dialog would
      // just stack a second spinner on top of it.
      this.api.getPostApiResponse(
        CnScanService.COMPONENT_ID, CnScanService.EXTRACT_CONTEXT, packets, false,
        (response: any) => {
          try {
            if (response?.Result != null && Number(response.Result) < 0) {
              reject(new Error(response.ErrorMsg || response?.DataOutPackets?.StatusMsg
                || 'The document could not be read.'));
              return;
            }
            const raw = response?.DataOutPackets?.CnScan;
            if (!raw) {
              reject(new Error(response?.DataOutPackets?.StatusMsg
                || 'The server did not return a scan result.'));
              return;
            }
            resolve(JSON.parse(raw) as CnScanResult);
          } catch (error: any) {
            reject(new Error(error?.message || 'Could not read the scan result.'));
          }
        },
        { onError: (error: any) => reject(new Error(typeof error === 'string' ? error : 'Could not reach the server. Please retry.')) },
      );
    });
  }

  /** Home -> CN entry handoff. */
  setPending(result: CnScanResult): void { this.pending = result; }
  hasPending(): boolean { return this.pending !== null; }
  /** Returns the stashed result once and clears it. */
  consumePending(): CnScanResult | null {
    const result = this.pending;
    this.pending = null;
    return result;
  }
}
