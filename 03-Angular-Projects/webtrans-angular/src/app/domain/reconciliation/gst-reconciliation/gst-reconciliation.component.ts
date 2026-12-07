import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';

let oGbThis: any = null;
const sGbComponentId = 'LGT_RECON_GST';

@Component({
  selector: 'app-gst-reconciliation',
  templateUrl: './gst-reconciliation.component.html',
  styleUrls: ['./gst-reconciliation.component.css'],
})
export class GstReconciliationComponent implements OnInit {
  @ViewChild('workbenchGrid') workbenchGrid!: AgGridAngular;
  @ViewChild('purchaseGrid') purchaseGrid!: AgGridAngular;
  @ViewChild('gstr3bGrid') gstr3bGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  sGbLegacySessionId = '';
  sActiveTab = 'workbench';
  sReconSource = '';
  sSchemaVariant = '';
  sCompanyName = '';
  sCompanyGstin = '';

  // Filters
  sReturnPeriod = '';
  sFromDate = '';
  sToDate = '';
  sOurGstin = '';
  sMatchStatus = '';
  sActionStatus = '';
  sPageNo = 1;
  sPageSize = 100;

  // GSTR-2B purchase workbench
  sPurchaseMatchStatus = '';
  sPurchaseActionStatus = '';
  sPurchasePageNo = 1;
  sPurchasePageSize = 100;
  aPurchaseRows: any[] = [];
  nPurchaseTotalCount = 0;

  // Import
  sFileSource = 'GSTR1';
  sSelectedFileName = '';
  sFileContent = '';
  lImportBusy = false;

  // Data
  oDashboard: any = {};
  aDashboardStatus: any[] = [];
  aWorkbenchRows: any[] = [];
  aGstr3BControlRows: any[] = [];
  aGstr3BSummaryRows: any[] = [];
  aImportRows: any[] = [];
  nTotalCount = 0;
  sStatusMsg = '';
  sErrorMsg = '';

  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 120,
  };

  aWorkbenchColumnDefs: ColDef[] = [
    { headerName: 'Status', field: 'MatchStatus', minWidth: 190, pinned: 'left' },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 110 },
    { headerName: 'Type', field: 'MatchType', minWidth: 130 },
    { headerName: 'Section', field: 'Section', minWidth: 90 },
    { headerName: 'Book Doc No', field: 'BookDocNo', minWidth: 160 },
    { headerName: 'Book Date', field: 'BookDocDate', minWidth: 115 },
    { headerName: 'Book Party', field: 'BookParty', minWidth: 220 },
    { headerName: 'Book GSTIN', field: 'BookGstin', minWidth: 160 },
    { headerName: 'Book Taxable', field: 'BookTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Book Tax', field: 'BookTax', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Portal Doc No', field: 'PortalDocNo', minWidth: 160 },
    { headerName: 'Portal Date', field: 'PortalDocDate', minWidth: 115 },
    { headerName: 'Portal Party', field: 'PortalParty', minWidth: 220 },
    { headerName: 'Portal GSTIN', field: 'PortalGstin', minWidth: 160 },
    { headerName: 'Portal Taxable', field: 'PortalTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Portal Tax', field: 'PortalTax', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 150 },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200 },
  ];

  aPurchaseColumnDefs: ColDef[] = [
    { headerName: 'Status', field: 'MatchStatus', minWidth: 190, pinned: 'left' },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 110 },
    { headerName: 'Type', field: 'MatchType', minWidth: 140 },
    { headerName: 'Supplier GSTIN', field: 'MatchGstin', minWidth: 160 },
    { headerName: 'Supplier', field: 'MatchParty', minWidth: 220 },
    { headerName: 'Book Docs', field: 'BookDocCount', minWidth: 100, type: 'numericColumn' },
    { headerName: 'Book Doc No', field: 'BookDocNo', minWidth: 160 },
    { headerName: 'Book Date', field: 'BookDocDate', minWidth: 115 },
    { headerName: 'Book Taxable', field: 'BookTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Book Tax', field: 'BookTax', minWidth: 120, type: 'numericColumn' },
    { headerName: '2B Docs', field: 'ReturnDocCount', minWidth: 100, type: 'numericColumn' },
    { headerName: '2B Doc No', field: 'PortalDocNo', minWidth: 160 },
    { headerName: '2B Date', field: 'PortalDocDate', minWidth: 115 },
    { headerName: '2B Taxable', field: 'PortalTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: '2B Tax', field: 'PortalTax', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 190 },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200 },
  ];

  aGstr3BColumnDefs: ColDef[] = [
    { headerName: '3B Table', field: 'TableNo', minWidth: 100, pinned: 'left' },
    { headerName: 'GSTR-1 Value', field: 'Gstr1Value', minWidth: 130, type: 'numericColumn' },
    { headerName: '3B Value', field: 'Gstr3BValue', minWidth: 130, type: 'numericColumn' },
    { headerName: 'GSTR-1 Tax', field: 'Gstr1Tax', minWidth: 125, type: 'numericColumn' },
    { headerName: '3B Tax', field: 'Gstr3BTax', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Status', field: 'MatchStatus', minWidth: 190 },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 160 },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 100 },
  ];

  aGstr3BSummaryColDefs: ColDef[] = [
    { headerName: 'Table', field: 'TableNo', minWidth: 90 },
    { headerName: 'Description', field: 'Description', minWidth: 260 },
    { headerName: 'Taxable', field: 'TaxableValue', minWidth: 130, type: 'numericColumn' },
    { headerName: 'IGST', field: 'Igst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'CGST', field: 'Cgst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'SGST', field: 'Sgst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Cess', field: 'Cess', minWidth: 100, type: 'numericColumn' },
    { headerName: 'ITC Available', field: 'ItcAvailable', minWidth: 125, type: 'numericColumn' },
    { headerName: 'ITC Reversed', field: 'ItcReversed', minWidth: 125, type: 'numericColumn' },
    { headerName: 'ITC Net', field: 'ItcNet', minWidth: 110, type: 'numericColumn' },
  ];

  aImportColumnDefs: ColDef[] = [
    { headerName: 'Import ID', field: 'ImportRowId', minWidth: 100 },
    { headerName: 'Source', field: 'SourceType', minWidth: 100 },
    { headerName: 'Period', field: 'ReturnPeriod', minWidth: 100 },
    { headerName: 'File', field: 'FileName', minWidth: 260 },
    { headerName: 'Status', field: 'Status', minWidth: 110 },
    { headerName: 'Total', field: 'TotalRows', minWidth: 90 },
    { headerName: 'Success', field: 'SuccessRows', minWidth: 90 },
    { headerName: 'Errors', field: 'ErrorRows', minWidth: 90 },
    { headerName: 'Imported On', field: 'ImportedOn', minWidth: 170 },
  ];

  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
  ) {}

  ngOnInit(): void {
    oGbThis = this;
    this.oActivatedRoute.queryParams.subscribe((params) => {
      this.sGbLegacySessionId = params['LegacySessionId'];
    });

    const dToday = new Date();
    const dPreviousMonth = new Date(dToday.getFullYear(), dToday.getMonth() - 1, 1);
    this.sReturnPeriod = this.toPeriod(dPreviousMonth);
    this.setPeriodDates(this.sReturnPeriod);
    this.loadPageData();
  }

  // ------------------------------------------------------------------
  // Page data / filters
  // ------------------------------------------------------------------
  loadPageData(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconPageData',
      { CompanyRowId: this.getCompanyRowId() },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load GST reconciliation data.');
          oGbThis.loadPageDataDone();
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        const aSettings = oGbThis.parseJson(oPackets['Settings'], []);
        if (aSettings.length > 0) {
          oGbThis.oDashboard = { ...oGbThis.oDashboard, Settings: aSettings[0] };
        }
        oGbThis.aImportRows = oGbThis.parseJson(oPackets['Imports'], []);
        oGbThis.sReconSource = oPackets['ReconSource'] || '';
        oGbThis.sSchemaVariant = oPackets['SchemaVariant'] || '';
        oGbThis.sCompanyName = oPackets['CompanyName'] || '';
        oGbThis.sCompanyGstin = oPackets['CompanyGstin'] || '';
        if (!oGbThis.sOurGstin && oGbThis.sCompanyGstin) {
          oGbThis.sOurGstin = oGbThis.sCompanyGstin;
        }
        const sLatestPeriod = oPackets['LatestPeriod'] || '';
        if (sLatestPeriod && sLatestPeriod.length === 7) {
          oGbThis.sReturnPeriod = sLatestPeriod;
          oGbThis.setPeriodDates(sLatestPeriod);
        }
        oGbThis.loadPageDataDone();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
      },
    );
  }

  loadPageDataDone(): void {
    this.lPageDataLoaded = Promise.resolve(true);
  }

  onPeriodChanged(): void {
    this.setPeriodDates(this.sReturnPeriod);
    this.sPageNo = 1;
    this.sPurchasePageNo = 1;
    this.loadWorkbench();
    this.loadPurchaseWorkbench();
    this.loadGstr3BSummary();
    this.loadDashboard();
  }

  setPeriodDates(sPeriod: string): void {
    if (!sPeriod || sPeriod.length !== 7) return;
    const aParts = sPeriod.split('-');
    const nYear = parseInt(aParts[0], 10);
    const nMonth = parseInt(aParts[1], 10);
    const dFrom = new Date(nYear, nMonth - 1, 1);
    const dTo = new Date(nYear, nMonth, 0);
    this.sFromDate = this.toLocalDateString(dFrom);
    this.sToDate = this.toLocalDateString(dTo);
  }

  // ------------------------------------------------------------------
  // Book extract / match
  // ------------------------------------------------------------------
  refreshBook(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'refreshGstReconBook',
      {
        CompanyRowId: this.getCompanyRowId(),
        FromDate: this.sFromDate,
        ToDate: this.sToDate,
        OurGstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Book extract failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Book extract refreshed.';
        oGbThis.loadDashboard();
        oGbThis.loadWorkbench();
      },
    );
  }

  runMatch(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: 'BOOK_VS_GSTR1',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Match run failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Match run completed.';
        oGbThis.sPageNo = 1;
        oGbThis.loadWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  run3BControl(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: 'GSTR1_VS_3B',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || '3B control run failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || '3B control completed.';
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
      },
    );
  }

  refreshPurchase(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'refreshGstReconPurchase',
      {
        CompanyRowId: this.getCompanyRowId(),
        FromDate: this.sFromDate,
        ToDate: this.sToDate,
        OurGstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Purchase extract failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Purchase extract refreshed.';
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  run2BMatch(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: 'BOOK_VS_GSTR2B',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'GSTR-2B match failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'GSTR-2B match completed.';
        oGbThis.sPurchasePageNo = 1;
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  // ------------------------------------------------------------------
  // Import
  // ------------------------------------------------------------------
  onFileSelected(oEvent: any): void {
    const oFile = oEvent?.target?.files?.[0];
    if (!oFile) {
      this.sSelectedFileName = '';
      this.sFileContent = '';
      return;
    }
    this.sSelectedFileName = oFile.name;
    const oReader = new FileReader();
    oReader.onload = () => {
      oGbThis.sFileContent = String(oReader.result || '');
      oGbThis.sStatusMsg = `Loaded ${oFile.name} (${Math.round(oFile.size / 1024)} KB).`;
    };
    oReader.onerror = () => oGbThis.showError('Unable to read the selected file.');
    oReader.readAsText(oFile);
  }

  importFile(): void {
    this.clearMessages();
    if (!this.sFileContent) {
      this.showError('Choose a GSTR-1, GSTR-2B or GSTR-3B JSON file first.');
      return;
    }
    this.lImportBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'importGstReconFile',
      {
        CompanyRowId: this.getCompanyRowId(),
        SourceType: this.sFileSource,
        FileName: this.sSelectedFileName,
        FileContent: this.sFileContent,
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lImportBusy = false;
        if (oApiResponse?.Result !== 1) {
          const aErrors = oGbThis.parseJson(oApiResponse?.DataOutPackets?.ErrorReport, []);
          oGbThis.showError((oApiResponse?.ErrorMsg || 'Import failed.') + (aErrors.length ? ' ' + aErrors.join('; ') : ''));
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'Import completed.';
        oGbThis.loadImports();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
      },
    );
  }

  loadImports(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconImportList',
      { CompanyRowId: this.getCompanyRowId() },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result === 1) {
          oGbThis.aImportRows = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Imports'], []);
        }
      },
    );
  }

  // ------------------------------------------------------------------
  // Workbench / summary / dashboard
  // ------------------------------------------------------------------
  loadWorkbench(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconWorkbench',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        MatchStatus: this.sMatchStatus,
        ActionStatus: this.sActionStatus,
        PageNo: String(this.sPageNo),
        PageSize: String(this.sPageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load workbench.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aWorkbenchRows = oGbThis.parseJson(oPackets['Rows'], []);
        oGbThis.nTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  loadPurchaseWorkbench(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconGstr2BWorkbench',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: 'BOOK_VS_GSTR2B',
        MatchStatus: this.sPurchaseMatchStatus,
        ActionStatus: this.sPurchaseActionStatus,
        PageNo: String(this.sPurchasePageNo),
        PageSize: String(this.sPurchasePageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load the GSTR-2B workbench.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aPurchaseRows = oGbThis.parseJson(oPackets['Rows'], []);
        oGbThis.nPurchaseTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  loadGstr3BSummary(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconGstr3BSummary',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) return;
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aGstr3BControlRows = oGbThis.parseJson(oPackets['ControlRows'], []);
        oGbThis.aGstr3BSummaryRows = oGbThis.parseJson(oPackets['SummaryRows'], []);
      },
    );
  }

  loadDashboard(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconDashboard',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) return;
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.oDashboard = oGbThis.parseJson(oPackets['Summary'], {});
        oGbThis.aDashboardStatus = oGbThis.parseJson(oPackets['ByStatus'], []);
      },
    );
  }

  // ------------------------------------------------------------------
  // Decisions / export
  // ------------------------------------------------------------------
  saveDecision(sActionStatus: string): void {
    const aSelected = this.workbenchGrid?.api?.getSelectedRows() || [];
    if (aSelected.length === 0) {
      this.showError('Select at least one workbench row.');
      return;
    }
    const sRowIds = aSelected.map((oRow: any) => oRow.MatchRowId).join(',');
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowIds: sRowIds,
        ActionStatus: sActionStatus,
        Remarks: `Marked ${sActionStatus} from GST reconciliation workbench.`,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oGbThis.workbenchGrid?.api?.deselectAll();
        oGbThis.loadWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  exportCsv(): void {
    if (!this.aWorkbenchRows || this.aWorkbenchRows.length === 0) {
      this.showError('There is nothing to export.');
      return;
    }
    const aColumns = this.aWorkbenchColumnDefs.map((c: any) => c.field);
    const aHeader = this.aWorkbenchColumnDefs.map((c: any) => c.headerName);
    const aLines = [aHeader.join(',')];
    this.aWorkbenchRows.forEach((oRow: any) => {
      aLines.push(aColumns.map((sField: string) => this.csvValue(oRow[sField])).join(','));
    });
    const oBlob = new Blob([aLines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
    const sUrl = URL.createObjectURL(oBlob);
    const oLink = document.createElement('a');
    oLink.href = sUrl;
    oLink.download = `gst-reconciliation-${this.sReturnPeriod}.csv`;
    oLink.click();
    URL.revokeObjectURL(sUrl);
  }

  savePurchaseDecision(sActionStatus: string): void {
    const aSelected = this.purchaseGrid?.api?.getSelectedRows() || [];
    if (aSelected.length === 0) {
      this.showError('Select at least one GSTR-2B row.');
      return;
    }
    const sRowIds = aSelected.map((oRow: any) => oRow.MatchRowId).join(',');
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowIds: sRowIds,
        ActionStatus: sActionStatus,
        Remarks: `Marked ${sActionStatus} from GSTR-2B workbench.`,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oGbThis.purchaseGrid?.api?.deselectAll();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  exportPurchaseCsv(): void {
    if (!this.aPurchaseRows || this.aPurchaseRows.length === 0) {
      this.showError('There is nothing to export.');
      return;
    }
    const aColumns = this.aPurchaseColumnDefs.map((c: any) => c.field);
    const aHeader = this.aPurchaseColumnDefs.map((c: any) => c.headerName);
    const aLines = [aHeader.join(',')];
    this.aPurchaseRows.forEach((oRow: any) => {
      aLines.push(aColumns.map((sField: string) => this.csvValue(oRow[sField])).join(','));
    });
    const oBlob = new Blob([aLines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
    const sUrl = URL.createObjectURL(oBlob);
    const oLink = document.createElement('a');
    oLink.href = sUrl;
    oLink.download = `gstr2b-reconciliation-${this.sReturnPeriod}.csv`;
    oLink.click();
    URL.revokeObjectURL(sUrl);
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  getCompanyRowId(): string {
    try {
      const oSession: any = JSON.parse(localStorage.getItem('LegacySessionData') || '{}');
      return oSession?.LoginAccount?.Code || '';
    } catch {
      return '';
    }
  }

  parseJson(sValue: any, oDefault: any): any {
    if (sValue === null || sValue === undefined || sValue === '') return oDefault;
    if (typeof sValue !== 'string') return sValue;
    try {
      return JSON.parse(sValue);
    } catch {
      return oDefault;
    }
  }

  csvValue(oValue: any): string {
    if (oValue === null || oValue === undefined) return '';
    const sValue = String(oValue);
    return '"' + sValue.replace(/"/g, '""') + '"';
  }

  toLocalDateString(dDate: Date): string {
    const nYear = dDate.getFullYear();
    const nMonth = ('0' + (dDate.getMonth() + 1)).slice(-2);
    const nDay = ('0' + dDate.getDate()).slice(-2);
    return `${nYear}-${nMonth}-${nDay}`;
  }

  toPeriod(dDate: Date): string {
    const nYear = dDate.getFullYear();
    const nMonth = ('0' + (dDate.getMonth() + 1)).slice(-2);
    return `${nYear}-${nMonth}`;
  }

  showError(sMessage: string): void {
    this.sErrorMsg = sMessage;
    this.sStatusMsg = '';
  }

  clearMessages(): void {
    this.sErrorMsg = '';
    this.sStatusMsg = '';
  }

  formatAmount(oValue: any): string {
    if (oValue === null || oValue === undefined || oValue === '') return '0.00';
    const nValue = Number(oValue);
    return isNaN(nValue) ? String(oValue) : nValue.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  previousPage(): void {
    if (this.sPageNo > 1) {
      this.sPageNo--;
      this.loadWorkbench();
    }
  }

  nextPage(): void {
    if (this.sPageNo * this.sPageSize < this.nTotalCount) {
      this.sPageNo++;
      this.loadWorkbench();
    }
  }

  previousPurchasePage(): void {
    if (this.sPurchasePageNo > 1) {
      this.sPurchasePageNo--;
      this.loadPurchaseWorkbench();
    }
  }

  nextPurchasePage(): void {
    if (this.sPurchasePageNo * this.sPurchasePageSize < this.nPurchaseTotalCount) {
      this.sPurchasePageNo++;
      this.loadPurchaseWorkbench();
    }
  }
}
