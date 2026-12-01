import { NgZone } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { larPackageRows } from './lar-package-rows';
import { PackageScanController, ScanPageAdapter } from './package-scan-controller';
import { scanCompletionIssues } from './package-scan';
import { ScannerService } from './scanner.service';

describe('scanCompletionIssues', () => {
  it('reports the pending quantity for every incomplete CN, including rows with no scans', () => {
    const issues = scanCompletionIssues([
      { DispatchedLr: { Text: 'LR001' }, LrQuantity: 10, ScannedQty: 10 },
      { DispatchedLr: { Text: 'LR002' }, LrQuantity: 5, ScannedQty: 3 },
      { DispatchedLr: { Text: 'LR003' }, LrQuantity: 8 },
      { DispatchedLr: { Text: 'LR004' }, LrQuantity: 4, ScannedQty: 6 },
      { DispatchedLr: { Text: 'LR005' }, LrQuantity: 2, ScannedQty: 1, DataState: { DBAction: 3 } }
    ]);

    expect(issues).toEqual([
      { cn: 'LR002', pending: 2 },
      { cn: 'LR003', pending: 8 }
    ]);
  });

  it('treats a zero required quantity and null scanned quantity safely', () => {
    expect(scanCompletionIssues([
      { LRNO: 'LR-ZERO', qty_disp: 0, ScannedQty: null },
      { LRNO: 'LR-NULL-SCAN', qty_disp: 2, ScannedQty: null }
    ])).toEqual([{ cn: 'LR-NULL-SCAN', pending: 2 }]);
  });

  it('reports missing or invalid required and scanned quantities instead of treating them as complete', () => {
    expect(scanCompletionIssues([
      { LRNO: 'LR-MISSING', qty_disp: null },
      { LRNO: 'LR-BAD-REQUIRED', LrQuantity: 'not-a-number' },
      { LRNO: 'LR-BAD-SCANNED', LrQuantity: 2, ScannedQty: 'not-a-number' }
    ])).toEqual([
      { cn: 'LR-MISSING', invalidQuantity: 'required' },
      { cn: 'LR-BAD-REQUIRED', invalidQuantity: 'required' },
      { cn: 'LR-BAD-SCANNED', invalidQuantity: 'scanned' }
    ]);
  });

  it('validates LAR quantities once per LR after aggregating its item rows', () => {
    const rows = larPackageRows({ lardetails: [
      { LRNO: 'LR-LAR', qty_disp: 3, ScannedQty: 2 },
      { LRNO: 'LR-LAR', qty_disp: 4, ScannedQty: 1 }
    ] });

    expect(scanCompletionIssues(rows)).toEqual([{ cn: 'LR-LAR', pending: 4 }]);
  });
});

describe('PackageScanController.canSave', () => {
  (['GDM', 'LAR', 'DRS', 'Settlement'] as const).forEach(module => {
    it(`blocks an incomplete ${module} before save processing`, () => {
      const details = module === 'GDM'
        ? [{ DispatchedLr: { Text: 'LR001' }, LrQuantity: 5, ScannedQty: 3 }]
        : module === 'LAR'
          ? [{ LRNO: 'LR001', qty_disp: 5, ScannedQty: 3 }]
          : [{ LRNO: 'LR001', LrQuantity: 5, ScannedQty: 3 }];
      const head = module === 'GDM' ? 'gdmHead' : module === 'LAR' ? 'larhead'
        : module === 'DRS' ? 'drsHead' : 'SettlementHead';
      const detailsName = module === 'GDM' ? 'gdmScreenDetail' : module === 'LAR' ? 'lardetails'
        : module === 'DRS' ? 'drsDetails' : 'SettlementDetail';
      const entity: any = { [head]: {}, [detailsName]: details };
      if (module === 'GDM') entity.gdmDetail = [];
      const adapter: ScanPageAdapter = {
        module,
        head,
        details: detailsName,
        scanRows: module === 'LAR' ? larPackageRows : undefined,
        entity: () => entity,
        setEntity: () => undefined,
        context: () => ({}),
        setContext: () => undefined,
        session: () => ({}),
        record: () => '-1',
        editable: () => true,
        mark: () => undefined,
        reload: () => undefined
      };
      const dialog = jasmine.createSpyObj<MatDialog>('MatDialog', ['open']);
      const controller = new PackageScanController(
        adapter,
        jasmine.createSpyObj<ScannerService>('ScannerService', ['scanContinuously']),
        dialog,
        jasmine.createSpyObj<NgZone>('NgZone', ['run'])
      );
      controller.ready = true;
      spyOn(controller, 'persist');

      expect(controller.canSave()).toBe(false);
      expect(controller.canSave()).toBe(false);
      expect(controller.message).toContain('LR001: Pending QTY 2.');
      expect(controller.persist).not.toHaveBeenCalled();
    });

    it(`allows an incomplete ${module} when app-variable validation is disabled`, () => {
      const details = module === 'GDM'
        ? [{ DispatchedLr: { Text: 'LR001' }, LrQuantity: 5, ScannedQty: 3 }]
        : module === 'LAR'
          ? [{ LRNO: 'LR001', qty_disp: 5, ScannedQty: 3 }]
          : [{ LRNO: 'LR001', LrQuantity: 5, ScannedQty: 3 }];
      const head = module === 'GDM' ? 'gdmHead' : module === 'LAR' ? 'larhead'
        : module === 'DRS' ? 'drsHead' : 'SettlementHead';
      const detailsName = module === 'GDM' ? 'gdmScreenDetail' : module === 'LAR' ? 'lardetails'
        : module === 'DRS' ? 'drsDetails' : 'SettlementDetail';
      const entity: any = { [head]: {}, [detailsName]: details };
      if (module === 'GDM') entity.gdmDetail = [];
      const adapter: ScanPageAdapter = {
        module,
        head,
        details: detailsName,
        scanRows: module === 'LAR' ? larPackageRows : undefined,
        quantityValidationEnabled: () => false,
        entity: () => entity,
        setEntity: () => undefined,
        context: () => ({}),
        setContext: () => undefined,
        session: () => ({}),
        record: () => '-1',
        editable: () => true,
        mark: () => undefined,
        reload: () => undefined
      };
      const controller = new PackageScanController(
        adapter,
        jasmine.createSpyObj<ScannerService>('ScannerService', ['scanContinuously']),
        jasmine.createSpyObj<MatDialog>('MatDialog', ['open']),
        jasmine.createSpyObj<NgZone>('NgZone', ['run'])
      );
      controller.ready = true;
      spyOn(controller, 'persist').and.returnValue(true);

      expect(controller.canSave()).toBe(true);
      expect(controller.persist).toHaveBeenCalled();
    });
  });
});
