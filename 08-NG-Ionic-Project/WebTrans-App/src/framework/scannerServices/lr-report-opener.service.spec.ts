import { Capacitor, CapacitorHttp } from '@capacitor/core';
import { Directory, Filesystem } from '@capacitor/filesystem';
import { ToastController } from '@ionic/angular';
import { LrReportOpenerService } from './lr-report-opener.service';

describe('LrReportOpenerService', () => {
  let service: LrReportOpenerService;
  let toast: jasmine.SpyObj<ToastController>;

  beforeEach(() => {
    toast = jasmine.createSpyObj<ToastController>('ToastController', ['create']);
    toast.create.and.resolveTo({ present: async () => undefined } as any);
    service = new LrReportOpenerService(toast);
  });

  it('opens print-view responses instead of downloading HTML', async () => {
    spyOn(Capacitor, 'isNativePlatform').and.returnValue(true);
    spyOn(CapacitorHttp, 'request').and.resolveTo({
      url: 'https://reports.example/lr',
      status: 200,
      headers: { 'Content-Type': 'text/html; charset=utf-8' },
      data: '',
    });
    const download = spyOn(Filesystem, 'downloadFile');
    const open = spyOn(window, 'open');

    await service.open('https://reports.example/lr', 'LR123');

    expect(download).not.toHaveBeenCalled();
    expect(open).toHaveBeenCalledWith('https://reports.example/lr', '_blank');
  });

  it('downloads PDF responses to Documents', async () => {
    spyOn(Capacitor, 'isNativePlatform').and.returnValue(true);
    spyOn(CapacitorHttp, 'request').and.resolveTo({
      url: 'https://reports.example/lr',
      status: 200,
      headers: { 'content-type': 'application/pdf' },
      data: '',
    });
    const download = spyOn(Filesystem, 'downloadFile').and.resolveTo({ path: 'report.pdf' });
    const open = spyOn(window, 'open');

    const result = await service.open('https://reports.example/lr', 'LR123');

    expect(result).toBe('downloaded');
    expect(download).toHaveBeenCalledWith(jasmine.objectContaining({
      url: 'https://reports.example/lr',
      directory: Directory.Documents,
      path: jasmine.stringMatching(/^LR_LR123_\d+\.pdf$/),
    }));
    expect(open).not.toHaveBeenCalled();
    expect(toast.create).toHaveBeenCalled();
  });

  it('keeps web behavior as a direct URL open', async () => {
    spyOn(Capacitor, 'isNativePlatform').and.returnValue(false);
    const request = spyOn(CapacitorHttp, 'request');
    const open = spyOn(window, 'open');

    await service.open('https://reports.example/lr', 'LR123');

    expect(request).not.toHaveBeenCalled();
    expect(open).toHaveBeenCalledWith('https://reports.example/lr', '_blank');
  });
});
