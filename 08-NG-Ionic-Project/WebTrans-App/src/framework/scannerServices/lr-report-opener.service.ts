import { Injectable } from '@angular/core';
import { Capacitor, CapacitorHttp } from '@capacitor/core';
import { Directory, Filesystem } from '@capacitor/filesystem';
import { ToastController } from '@ionic/angular';

export type LrReportOpenResult = 'opened' | 'downloaded';

@Injectable({ providedIn: 'root' })
export class LrReportOpenerService {
  constructor(private toastController: ToastController) {}

  async open(url: string, lrNo: string): Promise<LrReportOpenResult> {
    if (!Capacitor.isNativePlatform()) {
      window.open(url, '_blank');
      return 'opened';
    }

    let response;
    try {
      response = await CapacitorHttp.request({
        url,
        method: 'HEAD',
        connectTimeout: 10000,
        readTimeout: 20000,
      });
    } catch (error) {
      console.warn('Could not inspect LR report response; opening the report URL.', error);
      window.open(url, '_blank');
      return 'opened';
    }

    if (response.status < 200 || response.status >= 300 || !this.isPdfResponse(response.headers)) {
      window.open(url, '_blank');
      return 'opened';
    }

    const safeLrNo = lrNo.replace(/[^A-Za-z0-9_-]/g, '') || 'report';
    const fileName = `LR_${safeLrNo}_${Date.now()}.pdf`;
    await Filesystem.downloadFile({
      url,
      path: fileName,
      directory: Directory.Documents,
      recursive: true,
    });

    const toast = await this.toastController.create({
      message: `${fileName} downloaded to Documents.`,
      duration: 3500,
      position: 'bottom',
    });
    await toast.present();
    return 'downloaded';
  }

  private isPdfResponse(headers: Record<string, string>): boolean {
    const header = (name: string) =>
      Object.entries(headers).find(([key]) => key.toLowerCase() === name)?.[1] || '';
    const contentType = header('content-type').split(';', 1)[0].trim().toLowerCase();
    const disposition = header('content-disposition').toLowerCase();
    return contentType === 'application/pdf' || /filename\*?=[^;]*\.pdf(?:["';]|$)/i.test(disposition);
  }
}
