import { Injectable } from '@angular/core';
import { BleClient, BleDevice } from '@capacitor-community/bluetooth-le';

export interface ManualLrStickerData {
  lrNo: string;
  origin: string;
  destination: string;
  noOfBox: number | null;
}

export interface CnStickerData {
  cnNo: string;
  origin: string;
  destination: string;
  noOfBox: number | null;
  qrText: string;
  copyLabel?: 'Invoice Copy' | 'LR Copy';
}

export interface DwbStickerData {
  dwbNo: string;
  origin: string;
  destination: string;
  barcodeUrl: string;
  templateId?: string;
  direction?: 0 | 1;
  offsetXmm?: number;
  offsetYmm?: number;
  barcodeOffsetYmm?: number;
  fromToOffsetYmm?: number;
  packageOffsetYmm?: number;
  totalOffsetYmm?: number;
  gapMm?: number;
  /**
   * Set only for the two "cover" stickers printed ahead of the numbered package
   * stickers. When present, the sticker prints the DWB/LR number and this label
   * only — no From/To/Pkg No/Total.
   */
  copyLabel?: 'LR Copy' | 'Invoice Copy';
}

export const DEFAULT_DWB_STICKER_TEMPLATE = 'CTS_PREPRINTED_70X65';

@Injectable({ providedIn: 'root' })
export class TscPrinterService {
  isConnected = false;
  connectedDeviceName = '';

  private connectedDeviceId = '';
  private serviceUuid = '';
  private writeCharUuid = '';
  private writeWithoutResponse = true;
  private readonly logoPath = 'assets/icon/rightwaylogo.png';

  private readonly optionalServices = [
    '000018f0-0000-1000-8000-00805f9b34fb',
    '00001800-0000-1000-8000-00805f9b34fb',
    '00001801-0000-1000-8000-00805f9b34fb',
    'e7810a71-73ae-499d-8c15-faa9aef0c3f2',
    '49535343-fe7d-4ae5-8fa9-9fafd205e455',
    '0000ff00-0000-1000-8000-00805f9b34fb',
    '0000ffe0-0000-1000-8000-00805f9b34fb',
  ];

  async connect(): Promise<string> {
    await BleClient.initialize({ androidNeverForLocation: true });

    const device: BleDevice = await BleClient.requestDevice({
      optionalServices: this.optionalServices,
    });

    await BleClient.connect(device.deviceId, () => {
      this.resetConnectionState();
    });

    await this.discoverWritableCharacteristic(device.deviceId);

    if (!this.writeCharUuid) {
      await BleClient.disconnect(device.deviceId);
      this.resetConnectionState();
      throw new Error('No writable printer service found. Please reconnect the TSC printer.');
    }

    this.connectedDeviceId = device.deviceId;
    this.connectedDeviceName = device.name || device.deviceId;
    this.isConnected = true;

    return this.connectedDeviceName;
  }

  async disconnect(): Promise<void> {
    if (this.connectedDeviceId) {
      await BleClient.disconnect(this.connectedDeviceId);
    }
    this.resetConnectionState();
  }

  async printManualLabel(data: ManualLrStickerData, boxIndex?: number, totalBoxes?: number): Promise<void> {
    if (!this.connectedDeviceId || !this.isConnected) {
      throw new Error('Printer not connected');
    }

    if (!this.serviceUuid || !this.writeCharUuid) {
      throw new Error('Printer write channel not ready. Please reconnect the printer.');
    }

    const tspl = await this.buildManualLrTspl(data, boxIndex, totalBoxes);
    await this.writeTspl(tspl);
  }

  async testPrint(): Promise<void> {
    await this.printManualLabel({
      lrNo: 'LR-1234',
      origin: 'PUNE',
      destination: 'MUMBAI',
      noOfBox: 9,
    });
  }

  async printCnLabel(data: CnStickerData, boxIndex?: number, totalBoxes?: number): Promise<void> {
    if (!this.connectedDeviceId || !this.isConnected) {
      throw new Error('Printer not connected');
    }
    if (!this.serviceUuid || !this.writeCharUuid) {
      throw new Error('Printer write channel not ready. Please reconnect the printer.');
    }
    const tspl = await this.buildCnStickerTspl(data, boxIndex, totalBoxes);
    await this.writeTspl(tspl);
  }

  async printDwbLabel(data: DwbStickerData, packageNo: number, totalPackages: number): Promise<void> {
    if (!this.connectedDeviceId || !this.isConnected) {
      throw new Error('Printer not connected');
    }
    if (!this.serviceUuid || !this.writeCharUuid) {
      throw new Error('Printer write channel not ready. Please reconnect the printer.');
    }
    await this.writeTspl(await this.buildDwbStickerTspl(data, packageNo, totalPackages));
  }

  /**
   * Prints one of the two DWB "cover" stickers (LR Copy / Invoice Copy) that go
   * ahead of the numbered package stickers. These carry only the DWB/LR number,
   * a barcode/QR, and the copy label — no From/To/Pkg No/Total.
   */
  async printDwbCoverLabel(data: DwbStickerData): Promise<void> {
    if (!this.connectedDeviceId || !this.isConnected) {
      throw new Error('Printer not connected');
    }
    if (!this.serviceUuid || !this.writeCharUuid) {
      throw new Error('Printer write channel not ready. Please reconnect the printer.');
    }
    await this.writeTspl(await this.buildDwbCoverTspl(data));
  }

  private async buildCnStickerTspl(data: CnStickerData, boxIndex?: number, totalBoxes?: number): Promise<Uint8Array> {
    const cnNo    = this.cleanText(data.cnNo, 24);
    const dest    = this.cleanText(data.destination, 22);
    const qrText  = (data.qrText || data.cnNo).replace(/"/g, '');
    const qtyText = totalBoxes ? `${boxIndex} / ${totalBoxes}` : String(data.noOfBox || '');
    const qty     = this.cleanText(qtyText, 12);
    const copyLabel = this.cleanText(data.copyLabel || '', 18);

    // Label: 70mm × 50mm at 203 DPI → 559 × 406 dots. BOX inner area: x 12–548, y 18–386.
    // Font "2" = 16 dots/char wide, 24 dots tall.
    // QR generated as bitmap (same library as preview) so scan result is identical.
    // scale=6: each QR module = 6 dots ≈ 0.74 mm. v2 (25 mod) canvas = 33×6 = 198 dots.
    // Bitmap includes 4-module quiet zone on all sides — text positions adapt to actual height.
    const cw = 16;
    const cx = 280;
    const cnTitleX = cx - Math.floor('CN'.length * cw / 2);
    const cnNoX    = Math.max(16, cx - Math.floor(cnNo.length * cw / 2));
    const destStr  = `Dest : ${dest}`;
    const destX    = Math.max(16, cx - Math.floor(destStr.length * cw / 2));
    const qtyStr   = `QTY  : ${qty}`;
    const qtyX     = Math.max(16, cx - Math.floor(qtyStr.length * cw / 2));

    const qrY      = 88;
    const qrResult = await this.buildQrBitmapCommand(qrText, cx, qrY, 6);

    // Text is placed 8 dots after the QR bitmap bottom (quiet zone is already inside the bitmap)
    const destY = qrResult ? qrY + qrResult.height + 8 : 314;
    const qtyY  = destY + 32;
    const copyY = qtyY + 28;
    const copyX = Math.max(16, cx - Math.floor(copyLabel.length * cw / 2));

    const headerLines = [
      'SIZE 70 mm,50 mm',
      'GAP 3 mm,0 mm',
      'DIRECTION 0',
      'REFERENCE 0,0',
      'SPEED 2',
      'DENSITY 10',
      'CLS',
      'BOX 12,18,548,386,3',
      `TEXT ${cnTitleX},22,"2",0,1,1,"CN"`,
      `TEXT ${cnNoX},52,"2",0,1,1,"${cnNo}"`,
    ];

    const footerLines = [
      `TEXT ${destX},${destY},"2",0,1,1,"${destStr}"`,
      `TEXT ${qtyX},${qtyY},"2",0,1,1,"${qtyStr}"`,
      ...(copyLabel ? [`TEXT ${copyX},${copyY},"2",0,1,1,"${copyLabel}"`] : []),
      'PRINT 1,1',
      '',
    ];

    if (qrResult) {
      return this.joinTsplSegments([
        `${headerLines.join('\r\n')}\r\n`,
        qrResult.bytes,
        `\r\n${footerLines.join('\r\n')}`,
      ]);
    }

    // Fallback if bitmap generation fails: use printer QRCODE command
    const allLines = [
      ...headerLines,
      `QRCODE 205,${qrY},M,6,A,0,"${qrText}"`,
      ...footerLines,
    ];
    return new TextEncoder().encode(allLines.join('\r\n'));
  }

  private async buildDwbStickerTspl(data: DwbStickerData, packageNo: number, totalPackages: number): Promise<Uint8Array> {
    const templateId = (data.templateId || DEFAULT_DWB_STICKER_TEMPLATE).toUpperCase();
    const templateBuilders: Record<string, () => Promise<Uint8Array>> = {
      CTS_PREPRINTED_70X65: () => this.buildCtsPreprintedDwbTspl(data, packageNo, totalPackages),
      GENERIC_70X65: () => this.buildGenericDwbTspl(data, packageNo, totalPackages),
    };
    if (!templateBuilders[templateId]) throw new Error(`Unsupported DWB sticker template: ${templateId}`);
    return this.configureDwbPrint(await templateBuilders[templateId](), data);
  }

  /**
   * "LR Copy" / "Invoice Copy" cover sticker. Prints the barcode in the exact
   * same box the numbered package stickers use on this template, with the copy
   * label beside the DWB/LR number on the right, and leaves From/To/Pkg No/Total
   * blank (unlike the numbered package stickers). For "LR Copy" the barcode
   * encodes just the LR number; for "Invoice Copy" the caller passes the full
   * LR-PDF report URL as `barcodeUrl` so scanning it opens the print page
   * directly. Dispatches by template the same way the numbered stickers do, so
   * a preprinted stock's fixed logo/box/labels are never redrawn by us.
   */
  private async buildDwbCoverTspl(data: DwbStickerData): Promise<Uint8Array> {
    const templateId = (data.templateId || DEFAULT_DWB_STICKER_TEMPLATE).toUpperCase();
    const templateBuilders: Record<string, () => Promise<Uint8Array>> = {
      CTS_PREPRINTED_70X65: () => this.buildCtsPreprintedDwbCoverTspl(data),
      GENERIC_70X65: () => this.buildGenericDwbCoverTspl(data),
    };
    if (!templateBuilders[templateId]) throw new Error(`Unsupported DWB sticker template: ${templateId}`);
    return this.configureDwbPrint(await templateBuilders[templateId](), data);
  }

  private configureDwbPrint(bytes: Uint8Array, data: DwbStickerData): Uint8Array {
    const bounded = (value: number | undefined, fallback: number, min: number, max: number) =>
      Number.isFinite(Number(value)) && value != null ? Math.min(max, Math.max(min, Number(value))) : fallback;
    const x = Math.round(bounded(data.offsetXmm, 6, -10, 10) * 8);
    const y = Math.round(bounded(data.offsetYmm, 0, -10, 10) * 8);
    const gap = bounded(data.gapMm, 3, 0, 10);
    const commands = new TextDecoder().decode(bytes)
      .replace(/GAP [^\r\n]+/, `GAP ${gap} mm,0 mm`)
      .replace(/DIRECTION [^\r\n]+/, `DIRECTION ${data.direction === 1 ? 1 : 0},0`)
      .replace('REFERENCE 0,0', 'REFERENCE 0,0\r\nSHIFT 0\r\nOFFSET 0 mm')
      .replace(/^(TEXT|BARCODE) (\d+),(\d+)/gm, (_, command, oldX, oldY) =>
        `${command} ${Math.max(0, Number(oldX) + x)},${Math.max(0, Number(oldY) + y)}`);
    return new TextEncoder().encode(commands);
  }

  /** Prints variable DWB fields on CTS preprinted stock without drawing over its fixed artwork. */
  private async buildCtsPreprintedDwbCoverTspl(data: DwbStickerData): Promise<Uint8Array> {
    const dwbNo = this.cleanText(data.dwbNo, 22);
    const copyLabel = this.cleanText(data.copyLabel || '', 20);
    const barcodeValue = (data.barcodeUrl || data.dwbNo || '').replace(/"/g, '');

    // Narrow-bar width auto-scales down for a long Invoice Copy URL, using as
    // much of the label's width as is safely printable (1 dot minimum).
    const barcodeModules = (barcodeValue.length + 2) * 11 + 13;
    const narrowWidth = Math.max(1, Math.min(2, Math.floor(500 / barcodeModules)));
    const barcodeWidth = barcodeModules * narrowWidth;
    const barcodeX = Math.max(14, 280 - Math.floor(barcodeWidth / 2));
    const barcodeOffsetY = Number.isFinite(Number(data.barcodeOffsetYmm))
      ? Math.min(10, Math.max(-10, Number(data.barcodeOffsetYmm)))
      : 0;
    const barcodeY = 286 + Math.round(barcodeOffsetY * 8);

    const dwbNoFont = dwbNo.length > 10 ? '1' : '2';
    const dwbNoCharWidth = dwbNoFont === '2' ? 16 : 8;
    const barcodeCenter = barcodeX + Math.floor(barcodeWidth / 2);
    const dwbNoX = Math.max(16, barcodeCenter - Math.floor(dwbNo.length * dwbNoCharWidth / 2));
    const dwbNoY = 230;
    const copyLabelFont = copyLabel.length > 10 ? '1' : '2';
    const copyLabelCharWidth = copyLabelFont === '2' ? 16 : 8;
    const copyLabelX = Math.max(16, barcodeCenter - Math.floor(copyLabel.length * copyLabelCharWidth / 2));
    const copyLabelY = 258;

    const lines = [
      'SIZE 70 mm,65 mm',
      'GAP 3 mm,0 mm',
      'DIRECTION 0',
      'REFERENCE 0,0',
      'SPEED 2',
      'DENSITY 10',
      'CLS',
      `TEXT ${dwbNoX},${dwbNoY},"${dwbNoFont}",0,1,1,"${dwbNo}"`,
      ...(copyLabel ? [
        `TEXT ${copyLabelX},${copyLabelY},"${copyLabelFont}",0,1,1,"${copyLabel}"`,
        `TEXT ${copyLabelX + 1},${copyLabelY},"${copyLabelFont}",0,1,1,"${copyLabel}"`,
      ] : []),
      `BARCODE ${barcodeX},${barcodeY},"128",36,0,0,${narrowWidth},1,"${barcodeValue}"`,
      'PRINT 1,1',
      '',
    ];
    return new TextEncoder().encode(lines.join('\r\n'));
  }

  /** Generic (non-preprinted) blank stock: draws its own box/DWB No./barcode, skipping From/To/Pkg No/Total. */
  private async buildGenericDwbCoverTspl(data: DwbStickerData): Promise<Uint8Array> {
    const dwbNo = this.cleanText(data.dwbNo, 22);
    const copyLabel = this.cleanText(data.copyLabel || '', 20);
    const barcodeValue = (data.barcodeUrl || data.dwbNo || '').replace(/"/g, '');

    const barcodeModules = (barcodeValue.length + 2) * 11 + 13;
    const narrowWidth = Math.max(1, Math.min(2, Math.floor(500 / barcodeModules)));

    const lines = [
      'SIZE 70 mm,65 mm', 'GAP 3 mm,0 mm', 'DIRECTION 0', 'REFERENCE 0,0', 'CLS',
      'BOX 12,12,548,510,3',
      'TEXT 24,28,"2",0,1,1,"DWB.NO."',
      `TEXT 150,28,"2",0,1,1,"${dwbNo}"`,
      // Copy label: taller font + double-strike (1 dot offset) to fake bold/dark.
      ...(copyLabel ? [
        `TEXT 380,20,"2",0,1,2,"${copyLabel}"`,
        `TEXT 381,20,"2",0,1,2,"${copyLabel}"`,
      ] : []),
      `BARCODE 150,68,"128",60,0,0,${narrowWidth},${narrowWidth},"${barcodeValue}"`,
      'PRINT 1,1', '',
    ];
    return new TextEncoder().encode(lines.join('\r\n'));
  }

  private async buildCtsPreprintedDwbTspl(data: DwbStickerData, packageNo: number, totalPackages: number): Promise<Uint8Array> {
    const dwbNo = this.cleanText(data.dwbNo, 22);
    const origin = this.cleanText(data.origin, 28);
    const destination = this.cleanText(data.destination, 28);
    const barcodeUrl = (data.barcodeUrl || '').replace(/"/g, '');
    const packageText = this.cleanText(`${packageNo}/${totalPackages}`, 8);
    const totalText = this.cleanText(String(totalPackages), 8);

    const [originLine1, originLine2] = this.wrapText(origin, 18);
    const [destLine1, destLine2] = this.wrapText(destination, 18);
    const centerText = (value: string, center: number, minX: number) => Math.max(minX, center - Math.floor(value.length * 16 / 2));
    const fontForText = (value: string) => value.length <= 9 ? '2' : '1';
    const dotsForMm = (value: number | undefined) =>
      Math.round((Number.isFinite(Number(value)) && value != null ? Math.min(10, Math.max(-10, Number(value))) : 0) * 8);
    const barcodeOffsetY = dotsForMm(data.barcodeOffsetYmm);
    const fromToOffsetY = dotsForMm(data.fromToOffsetYmm);
    const packageOffsetY = dotsForMm(data.packageOffsetYmm);
    const totalOffsetY = dotsForMm(data.totalOffsetYmm);
    const barcodeModules = (barcodeUrl.length + 2) * 11 + 13;
    const barcodeNarrowWidth = Math.max(1, Math.min(2, Math.floor(500 / barcodeModules)));
    const barcodeWidth = barcodeModules * barcodeNarrowWidth;
    const barcodeX = Math.max(28, 280 - Math.floor(barcodeWidth / 2));
    const barcodeCenter = barcodeX + Math.floor(barcodeWidth / 2);
    const dwbNoFont = fontForText(dwbNo);
    const dwbNoCharWidth = dwbNoFont === '2' ? 16 : 8;
    const dwbNoX = Math.max(28, barcodeCenter - Math.floor(dwbNo.length * dwbNoCharWidth / 2));

    // Keep variable fields clear of the preprinted artwork; offsets are independently adjustable in millimeters.
    const lines = [
      'SIZE 70 mm,65 mm',
      'GAP 3 mm,0 mm',
      'DIRECTION 0',
      'REFERENCE 0,0',
      'SPEED 2',
      'DENSITY 10',
      'CLS',
      `TEXT ${dwbNoX},234,"${dwbNoFont}",0,1,1,"${dwbNo}"`,
      `BARCODE ${barcodeX},${270 + barcodeOffsetY},"128",52,0,0,${barcodeNarrowWidth},1,"${barcodeUrl}"`,
      `TEXT 138,${350 + fromToOffsetY},"${fontForText(originLine1)}",0,1,1,"${originLine1}"`,
      ...(originLine2 ? [`TEXT 138,${370 + fromToOffsetY},"${fontForText(originLine2)}",0,1,1,"${originLine2}"`] : []),
      `TEXT 360,${350 + fromToOffsetY},"${fontForText(destLine1)}",0,1,1,"${destLine1}"`,
      ...(destLine2 ? [`TEXT 360,${370 + fromToOffsetY},"${fontForText(destLine2)}",0,1,1,"${destLine2}"`] : []),
      `TEXT ${centerText(packageText, 220, 150)},${458 + packageOffsetY},"${fontForText(packageText)}",0,1,1,"${packageText}"`,
      `TEXT ${centerText(totalText, 445, 370)},${458 + totalOffsetY},"${fontForText(totalText)}",0,1,1,"${totalText}"`,
      'PRINT 1,1',
      '',
    ];
    return new TextEncoder().encode(lines.join('\r\n'));
  }

  private async buildGenericDwbTspl(data: DwbStickerData, packageNo: number, totalPackages: number): Promise<Uint8Array> {
    const dwbNo = this.cleanText(data.dwbNo, 22);
    const origin = this.cleanText(data.origin, 24);
    const destination = this.cleanText(data.destination, 24);
    const barcode = this.cleanText(data.barcodeUrl, 28);
    const lines = [
      'SIZE 70 mm,65 mm', 'GAP 3 mm,0 mm', 'DIRECTION 0', 'REFERENCE 0,0', 'CLS',
      'BOX 12,12,548,510,3', 'TEXT 24,28,"2",0,1,1,"DWB.NO."',
      `TEXT 170,28,"2",0,1,1,"${dwbNo}"`,
      `BARCODE 150,68,"128",60,0,0,1,1,"${barcode}"`,
      'BAR 12,160,536,2', 'BAR 280,160,2,350', 'BAR 12,330,536,2',
      'TEXT 24,180,"2",0,1,1,"FROM"', `TEXT 24,230,"2",0,1,1,"${origin}"`,
      'TEXT 294,180,"2",0,1,1,"TO"', `TEXT 294,230,"2",0,1,1,"${destination}"`,
      'TEXT 24,350,"2",0,1,1,"PKG NO"', `TEXT 180,410,"2",0,1,1,"${packageNo}/${totalPackages}"`,
      'TEXT 294,350,"2",0,1,1,"TOTAL"', `TEXT 430,410,"2",0,1,1,"${totalPackages}"`,
      'PRINT 1,1', '',
    ];
    return new TextEncoder().encode(lines.join('\r\n'));
  }

  private async buildQrBitmapCommand(
    qrText: string,
    centerX: number,
    y: number,
    scale = 6,
  ): Promise<{ bytes: Uint8Array; height: number } | null> {
    try {
      const QRCode = await import('qrcode');
      const margin = 4;  // quiet-zone modules (spec minimum)

      // Read raw QR module matrix — no canvas, no colour conversion
      const qr          = QRCode.create(qrText, { errorCorrectionLevel: 'M' });
      const size        = qr.modules.size;
      const moduleData  = qr.modules.data;   // Uint8ClampedArray: non-zero = dark module

      const totalModules = size + 2 * margin;
      const totalDots    = totalModules * scale;
      const x            = Math.max(12, centerX - Math.floor(totalDots / 2));
      const bytesPerRow  = Math.ceil(totalDots / 8);
      const pixelBytes: number[] = [];

      for (let dotRow = 0; dotRow < totalDots; dotRow++) {
        const modRow = Math.floor(dotRow / scale) - margin;
        for (let byteCol = 0; byteCol < bytesPerRow; byteCol++) {
          // This TSC model: bit=1 → no ink (white), bit=0 → ink (black)
          // Start every byte as 0xFF (all white), then clear bits for dark modules
          let byte = 0xFF;
          for (let bit = 0; bit < 8; bit++) {
            const dotCol = byteCol * 8 + bit;
            if (dotCol >= totalDots) break;  // padding bits stay 1 = white ✓
            const modCol = Math.floor(dotCol / scale) - margin;
            // Clear bit (→ 0 = print black) only for dark QR modules
            if (modRow >= 0 && modRow < size && modCol >= 0 && modCol < size) {
              if (moduleData[modRow * size + modCol] !== 0) {
                byte &= ~(0x80 >> bit);
              }
            }
            // Light modules and quiet zone: bit stays 1 → white ✓
          }
          pixelBytes.push(byte);
        }
      }

      const header = new TextEncoder().encode(`BITMAP ${x},${y},${bytesPerRow},${totalDots},0,`);
      return {
        bytes: this.concatBytes([header, new Uint8Array(pixelBytes)]),
        height: totalDots,
      };
    } catch (err) {
      console.error('[QR] bitmap generation failed:', err);
      return null;
    }
  }

  private async discoverWritableCharacteristic(deviceId: string): Promise<void> {
    this.serviceUuid = '';
    this.writeCharUuid = '';
    this.writeWithoutResponse = true;

    const services = await BleClient.getServices(deviceId);

    for (const service of services) {
      for (const characteristic of service.characteristics) {
        const props = characteristic.properties;

        if (props.writeWithoutResponse) {
          this.serviceUuid = service.uuid;
          this.writeCharUuid = characteristic.uuid;
          this.writeWithoutResponse = true;
          return;
        }

        if (!this.writeCharUuid && props.write) {
          this.serviceUuid = service.uuid;
          this.writeCharUuid = characteristic.uuid;
          this.writeWithoutResponse = false;
        }
      }
    }
  }

  private async writeTspl(bytes: Uint8Array): Promise<void> {
    const chunkSize = 100;

    for (let i = 0; i < bytes.length; i += chunkSize) {
      const chunk = bytes.slice(i, i + chunkSize);
      const payload = new DataView(chunk.buffer, chunk.byteOffset, chunk.byteLength);

      try {
        if (this.writeWithoutResponse) {
          await BleClient.writeWithoutResponse(
            this.connectedDeviceId,
            this.serviceUuid,
            this.writeCharUuid,
            payload,
          );
        } else {
          await BleClient.write(
            this.connectedDeviceId,
            this.serviceUuid,
            this.writeCharUuid,
            payload,
          );
        }
      } catch {
        await BleClient.write(
          this.connectedDeviceId,
          this.serviceUuid,
          this.writeCharUuid,
          payload,
        );
      }

      await new Promise((resolve) => setTimeout(resolve, 50));
    }
  }

  private async buildManualLrTspl1(data: ManualLrStickerData, boxIndex?: number, totalBoxes?: number): Promise<Uint8Array> {
    const lrNo = this.cleanText(data.lrNo, 22);
    const barcode = this.cleanText(data.lrNo, 28);
    const origin = this.cleanText(data.origin, 24);
    const destination = this.cleanText(data.destination, 24);
    const noOfBoxText = totalBoxes ? `${boxIndex} / ${totalBoxes}` : String(data.noOfBox || '');
    const noOfBox = this.cleanText(noOfBoxText, 12);
    const logoBitmap = await this.buildLogoBitmapCommand();

    const headerLines = [
      'SIZE 70 mm,50 mm',
      'GAP 3 mm,0 mm',
      'DIRECTION 0',
      'REFERENCE 0,0',
      'CLS',
      'BOX 12,18,548,386,3',
      'BAR 12,188,536,2',
      'BAR 292,18,2,170',
    ];
    const logoFallback = `TEXT 38,72,"3",0,1,1,"RIGHTWAYS"`;
    const detailLines = [
      'TEXT 385,30,"2",0,1,1,"LR No."',
      `TEXT 335,56,"3",0,1,1,"${lrNo}"`,
      `BARCODE 315,92,"128",64,0,0,2,2,"${barcode}"`,
      'BAR 12,286,536,2',
      'BAR 12,336,536,2',
      'BAR 280,188,2,98',
      'TEXT 108,206,"2",0,1,1,"Origin:"',
      `TEXT 82,234,"2",0,1,1,"${origin}"`,
      'TEXT 360,206,"2",0,1,1,"Destination:"',
      `TEXT 350,234,"2",0,1,1,"${destination}"`,
      'TEXT 22,300,"2",0,1,1,"Dest :"',
      `TEXT 160,300,"2",0,1,1,"${destination}"`,
      'TEXT 22,350,"2",0,1,1,"QTY  :"',
      `TEXT 160,350,"2",0,1,1,"${noOfBox}"`,
      'PRINT 1,1',
      '',
    ];

    return this.joinTsplSegments([
      `${headerLines.join('\r\n')}\r\n`,
      logoBitmap || logoFallback,
      `\r\n${detailLines.join('\r\n')}`,
    ]);
  }
 private async buildManualLrTspl(data: ManualLrStickerData, boxIndex?: number, totalBoxes?: number): Promise<Uint8Array> {
    // Font "2" = 16 dots wide, 24 dots tall at scale 1×1 (matches CN sticker cw=16)
    // Font "3" = 24 dots wide, 32 dots tall at scale 1×1
    const F2_CW = 16;
    const F3_CW = 24;

    // Both vertical dividers at x=292 (top and bottom sections aligned)
    // Left panel:  x=12–292  center=152  inner≈270 dots
    // Right panel: x=292–548 center=420  inner≈244 dots
    const LEFT_CENTER  = 152;
    const RIGHT_CENTER = 420;
    const LEFT_MIN_X   = 16;
    const RIGHT_MIN_X  = 296;
    const leftMaxChars  = 16;  // floor(270/16)
    const rightMaxChars = 15;  // floor(244/16)
    const lrMaxChars    = 10;  // floor(244/24)

    const lrNo    = this.cleanText(data.lrNo, lrMaxChars);
    const barcode = this.cleanText(data.lrNo, 18);
    const noOfBoxText = totalBoxes ? `${boxIndex} / ${totalBoxes}` : String(data.noOfBox || '');
    const noOfBox = this.cleanText(noOfBoxText, 12);
    const logoBitmap = await this.buildLogoBitmapCommand();

    // Wrap origin/destination: fit in one line, or split to two
    const [originL1, originL2] = this.wrapText(data.origin,      leftMaxChars);
    const [destL1,   destL2]   = this.wrapText(data.destination, rightMaxChars);
    const hasTwoLines = Boolean(originL2) || Boolean(destL2);

    // Dynamic X centering for every text element
    const lrNoX  = Math.max(RIGHT_MIN_X, RIGHT_CENTER - Math.floor(lrNo.length      * F3_CW / 2));
    const origX1 = Math.max(LEFT_MIN_X,  LEFT_CENTER  - Math.floor(originL1.length  * F2_CW / 2));
    const origX2 = originL2 ? Math.max(LEFT_MIN_X,  LEFT_CENTER  - Math.floor(originL2.length * F2_CW / 2)) : 0;
    const destX1 = Math.max(RIGHT_MIN_X, RIGHT_CENTER - Math.floor(destL1.length    * F2_CW / 2));
    const destX2 = destL2   ? Math.max(RIGHT_MIN_X, RIGHT_CENTER - Math.floor(destL2.length   * F2_CW / 2)) : 0;

    // Static label X — centered in their panels
    const lrLabelX   = RIGHT_CENTER - Math.floor('LR No.'.length      * F2_CW / 2);  // 420-48=372
    const origLabelX = Math.max(LEFT_MIN_X,  LEFT_CENTER  - Math.floor('Origin:'.length      * F2_CW / 2));  // 152-56=96
    const destLabelX = Math.max(RIGHT_MIN_X, RIGHT_CENTER - Math.floor('Destination:'.length * F2_CW / 2));  // 420-96=324

    // Barcode: scale narrow width so barcode fills ~220 dots regardless of data length
    // Short LR → wide bars (better scan), long LR → narrow bars (still fits)
    const barcodeModules = (barcode.length + 2) * 11 + 13;
    const narrowWidth    = Math.max(1, Math.min(4, Math.floor(220 / barcodeModules)));
    const barcodeWidth   = barcodeModules * narrowWidth;
    const barcodeX       = Math.max(RIGHT_MIN_X, RIGHT_CENTER - Math.floor(barcodeWidth / 2));

    // Y positions in origin/dest section (y=188–286, 98 dots tall, font "2" is 24 dots tall)
    // Two-line: label=190, line1=218, line2=246   Single-line: label=198, line1=230
    const labelY  = hasTwoLines ? 190 : 198;
    const value1Y = hasTwoLines ? 218 : 230;
    const value2Y = 246;

    const headerLines = [
      'SIZE 70 mm,50 mm',
      'GAP 3 mm,0 mm',
      'DIRECTION 0',
      'REFERENCE 0,0',
      'CLS',
      'BOX 12,18,548,386,3',
      'BAR 12,188,536,2',
      'BAR 292,18,2,170',
    ];
    const logoFallback = `TEXT 38,72,"3",0,1,1,"RIGHTWAYS"`;

    const detailLines: string[] = [
      `TEXT ${lrLabelX},30,"2",0,1,1,"LR No."`,
      `TEXT ${lrNoX},56,"3",0,1,1,"${lrNo}"`,
      `BARCODE ${barcodeX},92,"128",64,0,0,${narrowWidth},${narrowWidth},"${barcode}"`,
      'BAR 12,286,536,2',
      'BAR 292,188,2,98',
      `TEXT ${origLabelX},${labelY},"2",0,1,1,"Origin:"`,
      `TEXT ${origX1},${value1Y},"2",0,1,1,"${originL1}"`,
      ...(originL2 ? [`TEXT ${origX2},${value2Y},"2",0,1,1,"${originL2}"`] : []),
      `TEXT ${destLabelX},${labelY},"2",0,1,1,"Destination:"`,
      `TEXT ${destX1},${value1Y},"2",0,1,1,"${destL1}"`,
      ...(destL2   ? [`TEXT ${destX2},${value2Y},"2",0,1,1,"${destL2}"`]   : []),
      'TEXT 22,330,"2",0,1,1,"No Of Box:"',
      `TEXT 180,330,"2",0,1,1,"${noOfBox}"`,
      'PRINT 1,1',
      '',
    ];

    return this.joinTsplSegments([
      `${headerLines.join('\r\n')}\r\n`,
      logoBitmap || logoFallback,
      `\r\n${detailLines.join('\r\n')}`,
    ]);
  }

  private wrapText(text: string, maxCharsPerLine: number): [string, string | null] {
    const safe = (text || '').toString().trim()
      .replace(/"/g, '')
      .replace(/[^\x20-\x7E]/g, '');

    if (safe.length <= maxCharsPerLine) {
      return [safe, null];
    }

    // Prefer breaking at the last space or comma at or before maxCharsPerLine
    let breakAt = -1;
    for (let i = maxCharsPerLine; i > Math.floor(maxCharsPerLine / 2); i--) {
      if (i < safe.length && (safe[i] === ' ' || safe[i] === ',')) {
        breakAt = safe[i] === ',' ? i + 1 : i;
        break;
      }
    }
    // If break point would push line1 past the limit, fall back to hard break
    if (breakAt <= 0 || breakAt > maxCharsPerLine) {
      breakAt = maxCharsPerLine;
    }

    const line1 = safe.slice(0, breakAt).trim();
    const rest  = safe.slice(breakAt).replace(/^[,\s]+/, '').trim();
    const line2 = rest.length > maxCharsPerLine
      ? rest.slice(0, maxCharsPerLine - 3) + '...'
      : rest;

    return [line1, line2 || null];
  }

  private async buildLogoBitmapCommand(): Promise<Uint8Array | null> {
    const width = 250;
    const height = 86;

    try {
      const imageBitmap = await this.loadLogoBitmap();
      const canvas = document.createElement('canvas');
      canvas.width = width;
      canvas.height = height;

      const context = canvas.getContext('2d');
      if (!context) {
        return null;
      }

      context.fillStyle = '#ffffff';
      context.fillRect(0, 0, width, height);
      const imageWidth = imageBitmap.width;
      const imageHeight = imageBitmap.height;
      const scale = Math.min(width / imageWidth, height / imageHeight);
      const drawWidth = imageWidth * scale;
      const drawHeight = imageHeight * scale;
      const drawX = (width - drawWidth) / 2;
      const drawY = (height - drawHeight) / 2;
      context.drawImage(imageBitmap, drawX, drawY, drawWidth, drawHeight);

      const { data } = context.getImageData(0, 0, width, height);
      const bytesPerRow = Math.ceil(width / 8);
      const bytes: number[] = [];

      for (let y = 0; y < height; y++) {
        for (let byteIndex = 0; byteIndex < bytesPerRow; byteIndex++) {
          let byte = 0;

          for (let bit = 0; bit < 8; bit++) {
            const x = byteIndex * 8 + bit;
            if (x >= width) {
              continue;
            }

            const offset = (y * width + x) * 4;
            const red = data[offset];
            const green = data[offset + 1];
            const blue = data[offset + 2];
            const alpha = data[offset + 3];
            const luminance = (red * 0.299) + (green * 0.587) + (blue * 0.114);

            if (alpha > 32 && luminance < 235) {
              byte |= 0x80 >> bit;
            }
          }

          bytes.push(byte);
        }
      }

      const header = new TextEncoder().encode(`BITMAP 28,58,${bytesPerRow},${height},0,`);
      return this.concatBytes([header, new Uint8Array(bytes)]);
    } catch {
      return null;
    }
  }

  private async loadLogoBitmap(): Promise<ImageBitmap | HTMLImageElement> {
    if ('createImageBitmap' in window) {
      const response = await fetch(this.logoPath);
      const blob = await response.blob();
      return createImageBitmap(blob);
    }

    return new Promise((resolve, reject) => {
      const image = new Image();
      image.onload = () => resolve(image);
      image.onerror = () => reject(new Error('Could not load sticker logo.'));
      image.src = this.logoPath;
    });
  }

  private joinTsplSegments(segments: Array<string | Uint8Array>): Uint8Array {
    const encoder = new TextEncoder();
    const encodedSegments = segments.map((segment) => typeof segment === 'string' ? encoder.encode(segment) : segment);
    return this.concatBytes(encodedSegments);
  }

  private concatBytes(segments: Uint8Array[]): Uint8Array {
    const length = segments.reduce((total, segment) => total + segment.length, 0);
    const bytes = new Uint8Array(length);
    let offset = 0;

    for (const segment of segments) {
      bytes.set(segment, offset);
      offset += segment.length;
    }

    return bytes;
  }

  private cleanText(value: string, maxLength: number): string {
    const safeValue = (value || '')
      .toString()
      .trim()
      .replace(/"/g, '')
      .replace(/[^\x20-\x7E]/g, '');

    return safeValue.length > maxLength
      ? `${safeValue.slice(0, maxLength - 3)}...`
      : safeValue;
  }

  private resetConnectionState(): void {
    this.isConnected = false;
    this.connectedDeviceId = '';
    this.connectedDeviceName = '';
    this.serviceUuid = '';
    this.writeCharUuid = '';
    this.writeWithoutResponse = true;
  }
}
