import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';

let oTdsThis: any = null;
const sTdsComponentId = 'LGT_RECON_TDS';

@Component({
  selector: 'app-tds-reconciliation',
  templateUrl: './tds-reconciliation.component.html',
  styleUrls: ['./tds-reconciliation.component.css'],
})
export class TdsReconciliationComponent implements OnInit {
  @ViewChild('workbenchGrid') workbenchGrid!: AgGridAngular;
  @ViewChild('exceptionGrid') exceptionGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  lPageReady = false;
  sGbLegacySessionId = '';
  sActiveTab = 'overview';
  sNavSection = 'overview';
  sReconSource = '';
  sSchemaVariant = '';
  sCompanyName = '';
  sCompanyTan = '';

  // Filters (TDS is period-based, not monthly)
  sTaxYear = '';
  sQuarter = '';
  sFromDate = '';
  sToDate = '';
  sMatchScope = 'BOOK_VS_STATEMENT';
  sMatchStatus = '';
  sActionStatus = '';
  sPageNo = 1;
  sPageSize = 25;

  // Import
  sFileSource = 'TEMPLATE';
  sSelectedFileName = '';
  sFileContent = '';
  lImportBusy = false;

  // AI exception queue
  sExceptionTypeFilter = '';
  sQueueExceptionType = '';
  sQueueScope = '';
  sQueueActionStatus = 'OPEN';
  nQueuePageNo = 1;
  sQueuePageSize = 50;
  aExceptionRows: any[] = [];
  aQueueByType: any[] = [];
  nExceptionTotalCount = 0;
  aDashboardExceptions: any[] = [];
  lAgentBusy = false;
  sSelectedAiException = '';
  sSelectedAiAction = '';
  sSelectedAiDetail = '';
  sSelectedAiConfidence: any = null;
  oFreshness: any = {};
  lShowAllColumns = false;
  lShowAdvancedFilters = false;
  sContextText = '';
  sContextButton = '';
  sContextAction = '';
  oNextAction: any = { label: '', action: '' };
  lDrawerOpen = false;
  oDrawerRow: any = null;
  sDrawerContext = '';
  nDrawerIndex = -1;
  lDrawerBusy = false;
  sDrawerRemarks = '';
  aExceptionTypeOptions: Array<{ Code: string; Label: string }> = [
    { Code: 'TDS_CREDIT_MISSING', Label: 'TDS credit missing' },
    { Code: 'TDS_CREDIT_SHORT', Label: 'TDS short credited' },
    { Code: 'TDS_CREDIT_EXCESS', Label: 'TDS excess credited' },
    { Code: 'TDS_CREDIT_DUPLICATE', Label: 'Duplicate TDS credit' },
    { Code: 'TDS_PERIOD_MISMATCH', Label: 'Quarter / period mismatch' },
    { Code: 'TDS_PAN_TAN_MISMATCH', Label: 'Deductor PAN/TAN mismatch' },
    { Code: 'TDS_SECTION_MISMATCH', Label: 'TDS section mismatch' },
    { Code: 'TDS_GROSS_MISMATCH', Label: 'Gross amount mismatch' },
    { Code: 'TDS_CREDIT_NOT_IN_BOOKS', Label: 'Missing in books' },
    { Code: 'TDS_RECEIPT_LEDGER_GAP', Label: 'Receipt vs ledger gap' }
  ];

  // Data
  oDashboard: any = {};
  aDashboardStatus: any[] = [];
  aWorkbenchRows: any[] = [];
  aImportRows: any[] = [];
  nTotalCount = 0;
  sStatusMsg = '';
  sErrorMsg = '';

  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 110,
  };

  private readonly aTdsSecondaryFields = ['MatchType', 'DeductorPan', 'BookGross', 'StatementGross', 'DifferenceGross', 'Remarks'];
  private readonly aTdsExceptionSecondaryFields = ['ExceptionDetail', 'ReasonCode', 'Remarks'];

  aWorkbenchColumnDefs: ColDef[] = [
    { headerName: 'Status', field: 'MatchStatus', minWidth: 180, pinned: 'left',
      valueFormatter: (p: any) => this.formatMatchStatus(p.value),
      cellClassRules: {
        'recon-cell-good': (p: any) => ['MATCHED'].includes(p.value),
        'recon-cell-warn': (p: any) => ['TDS_SHORT_CREDITED', 'TDS_EXCESS_CREDITED'].includes(p.value),
        'recon-cell-bad': (p: any) => ['MISSING_IN_STATEMENT', 'MISSING_IN_BOOKS', 'RECEIPT_LEDGER_GAP'].includes(p.value)
      } },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 120,
      valueFormatter: (p: any) => this.formatActionStatus(p.value),
      cellClassRules: {
        'recon-cell-good': (p: any) => ['ACCEPTED', 'RESOLVED'].includes(p.value),
        'recon-cell-warn': (p: any) => ['OPEN', 'IN_REVIEW', 'WAITING_ON_CLIENT', 'REOPENED'].includes(p.value),
        'recon-cell-bad': (p: any) => ['IGNORED'].includes(p.value)
      } },
    { headerName: 'AI Exception', field: 'ExceptionType', minWidth: 190,
      valueFormatter: (p: any) => this.formatExceptionType(p.value),
      cellClassRules: {
        'recon-cell-bad': (p: any) => String(p.value || '').includes('MISSING') || ['TDS_CREDIT_DUPLICATE', 'TDS_PAN_TAN_MISMATCH', 'TDS_RECEIPT_LEDGER_GAP'].includes(p.value),
        'recon-cell-warn': (p: any) => !!p.value && !['TDS_CREDIT_DUPLICATE', 'TDS_PAN_TAN_MISMATCH', 'TDS_RECEIPT_LEDGER_GAP'].includes(p.value) && !String(p.value).includes('MISSING')
      } },
    { headerName: 'AI Recommended Action', field: 'RecommendedAction', minWidth: 230 },
    { headerName: 'Match Type', field: 'MatchType', minWidth: 130, hide: true,
      valueFormatter: (p: any) => this.formatMatchType(p.value) },
    { headerName: 'Quarter', field: 'Quarter', minWidth: 100 },
    { headerName: 'Deductor TAN', field: 'DeductorTan', minWidth: 130 },
    { headerName: 'Deductor PAN', field: 'DeductorPan', minWidth: 130, hide: true },
    { headerName: 'Deductor', field: 'CounterpartyName', minWidth: 240 },
    { headerName: 'Book Docs', field: 'BookDocs', minWidth: 100, type: 'numericColumn' },
    { headerName: 'Book Gross', field: 'BookGross', minWidth: 130, type: 'numericColumn', hide: true },
    { headerName: 'Book TDS', field: 'BookTds', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Statement Docs', field: 'StatementDocs', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Statement Gross', field: 'StatementGross', minWidth: 140, type: 'numericColumn', hide: true },
    { headerName: 'Statement TDS', field: 'StatementTds', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Diff Gross', field: 'DifferenceGross', minWidth: 120, type: 'numericColumn', hide: true },
    { headerName: 'Diff TDS', field: 'DifferenceTds', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 170 },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200, hide: true },
  ];

  aExceptionColumnDefs: ColDef[] = [
    { headerName: 'Exception', field: 'ExceptionType', minWidth: 190, pinned: 'left',
      valueFormatter: (p: any) => this.formatExceptionType(p.value),
      cellClassRules: {
        'recon-cell-bad': (p: any) => String(p.value || '').includes('MISSING') || ['TDS_CREDIT_DUPLICATE', 'TDS_PAN_TAN_MISMATCH', 'TDS_RECEIPT_LEDGER_GAP'].includes(p.value),
        'recon-cell-warn': (p: any) => !!p.value && !['TDS_CREDIT_DUPLICATE', 'TDS_PAN_TAN_MISMATCH', 'TDS_RECEIPT_LEDGER_GAP'].includes(p.value) && !String(p.value).includes('MISSING')
      } },
    { headerName: 'Recommended Action', field: 'RecommendedAction', minWidth: 240 },
    { headerName: 'Scope', field: 'MatchScope', minWidth: 150,
      valueFormatter: (p: any) => this.formatScope(p.value) },
    { headerName: 'Status', field: 'MatchStatus', minWidth: 180,
      valueFormatter: (p: any) => this.formatMatchStatus(p.value) },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 110,
      valueFormatter: (p: any) => this.formatActionStatus(p.value) },
    { headerName: 'Quarter', field: 'Quarter', minWidth: 100 },
    { headerName: 'Deductor TAN', field: 'DeductorTan', minWidth: 130 },
    { headerName: 'Deductor', field: 'CounterpartyName', minWidth: 230 },
    { headerName: 'Book TDS', field: 'BookTds', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Statement TDS', field: 'StatementTds', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Diff TDS', field: 'DifferenceTds', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Confidence', field: 'ExceptionConfidence', minWidth: 100, type: 'numericColumn' },
    { headerName: 'AI Detail', field: 'ExceptionDetail', minWidth: 520, wrapText: true, autoHeight: true, hide: true },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 170, hide: true },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200, hide: true },
  ];

  aImportColumnDefs: ColDef[] = [
    { headerName: 'Import ID', field: 'ImportRowId', minWidth: 100 },
    { headerName: 'Source', field: 'SourceType', minWidth: 100 },
    { headerName: 'Quarter', field: 'Quarter', minWidth: 100 },
    { headerName: 'File', field: 'FileName', minWidth: 260 },
    { headerName: 'Status', field: 'Status', minWidth: 110 },
    { headerName: 'Total', field: 'TotalRows', minWidth: 90 },
    { headerName: 'Success', field: 'SuccessRows', minWidth: 90 },
    { headerName: 'Errors', field: 'ErrorRows', minWidth: 90 },
    { headerName: 'Imported On', field: 'ImportedOn', minWidth: 170 },
  ];

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
  ) {}

  ngOnInit(): void {
    oTdsThis = this;
    this.oActivatedRoute.queryParams.subscribe((params) => {
      this.sGbLegacySessionId = params['LegacySessionId'];
      if (params['matchStatus'] !== undefined) this.sMatchStatus = params['matchStatus'] || '';
      if (params['exceptionType'] !== undefined) this.sQueueExceptionType = params['exceptionType'] || '';
      if (params['scope'] !== undefined) this.sQueueScope = params['scope'] || '';
      if (params['actionStatus'] !== undefined) {
        this.sQueueActionStatus = params['actionStatus'] || '';
        this.sActionStatus = params['actionStatus'] || '';
      }
    });
    this.oActivatedRoute.paramMap.subscribe((params) => {
      this.applySection(params.get('section') || 'overview');
    });

    const oPeriod = this.defaultPeriod();
    this.sTaxYear = oPeriod.TaxYear;
    this.sQuarter = oPeriod.Quarter;
    this.sFromDate = oPeriod.FromDate;
    this.sToDate = oPeriod.ToDate;
    this.loadPageData();
  }

  applySection(sSection: string): void {
    const sKey = (sSection || 'overview').toLowerCase();
    const oMap: any = {
      overview: 'overview',
      imports: 'import',
      receivable: 'workbench',
      'receipt-ledger': 'workbench',
      exceptions: 'exceptions',
      history: 'history',
    };
    this.sNavSection = sKey;
    this.sActiveTab = oMap[sKey] || 'overview';
    if (sKey === 'receivable') this.sMatchScope = 'BOOK_VS_STATEMENT';
    if (sKey === 'receipt-ledger') this.sMatchScope = 'RECEIPT_VS_LEDGER';
    if (!this.lPageReady) return;
    if (this.sActiveTab === 'exceptions') this.loadExceptionQueue();
    if (this.sActiveTab === 'history' || this.sActiveTab === 'import') this.loadImports();
    if (this.sActiveTab === 'workbench') { this.sPageNo = 1; this.loadWorkbench(); }
  }

  private resetListFilters(): void {
    this.sMatchStatus = '';
    this.sActionStatus = '';
    this.sExceptionTypeFilter = '';
    this.sQueueExceptionType = '';
    this.sQueueScope = '';
    this.sQueueActionStatus = 'OPEN';
    this.sPageNo = 1;
    this.nQueuePageNo = 1;
  }

  goToSection(sSection: string, oQuery?: any): void {
    if (!oQuery) this.resetListFilters();
    const oTargetMap: any = {
      overview: 'overview', imports: 'import', receivable: 'workbench', 'receipt-ledger': 'workbench',
      exceptions: 'exceptions', history: 'history',
    };
    const sKey = Object.keys(oTargetMap).find(k => oTargetMap[k] === this.sActiveTab) || this.sNavSection;
    if (sKey === sSection) {
      this.applySection(sSection);
      return;
    }
    this.oRouter.navigate(['/App/TdsReconciliation', sSection], {
      queryParams: { LegacySessionId: this.sGbLegacySessionId, ...(oQuery || {}) }
    });
  }

  openScopeStatus(sSection: string, sStatus: string): void {
    this.resetListFilters();
    this.sMatchStatus = sStatus || '';
    this.goToSection(sSection, sStatus ? { matchStatus: sStatus } : undefined);
  }

  openExceptionType(sType: string): void {
    this.resetListFilters();
    this.sQueueExceptionType = sType || '';
    this.nQueuePageNo = 1;
    if (this.sActiveTab === 'exceptions') { this.loadExceptionQueue(); return; }
    this.goToSection('exceptions', sType ? { exceptionType: sType } : undefined);
  }

  setTab(sTab: string): void {
    const oMap: any = {
      overview: 'overview',
      import: 'imports',
      workbench: 'receivable',
      exceptions: 'exceptions',
      history: 'history',
    };
    this.goToSection(oMap[sTab] || 'overview');
  }

  // ------------------------------------------------------------------
  // Page data / filters
  // ------------------------------------------------------------------
  loadPageData(): void {
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'getTdsReconPageData',
      { CompanyRowId: this.getCompanyRowId() },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Unable to load TDS reconciliation data.');
          oTdsThis.loadPageDataDone();
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oTdsThis.aImportRows = oTdsThis.parseJson(oPackets['Imports'], []);
        oTdsThis.sReconSource = oPackets['ReconSource'] || '';
        oTdsThis.sSchemaVariant = oPackets['SchemaVariant'] || '';
        oTdsThis.sCompanyName = oPackets['CompanyName'] || '';
        oTdsThis.sCompanyTan = oPackets['CompanyTan'] || '';
        const sLatestTaxYear = oPackets['LatestTaxYear'] || '';
        const sLatestQuarter = oPackets['LatestQuarter'] || '';
        if (sLatestTaxYear) oTdsThis.sTaxYear = sLatestTaxYear;
        if (sLatestQuarter) oTdsThis.sQuarter = sLatestQuarter;
        oTdsThis.syncDatesToQuarter();
        oTdsThis.lPageReady = true;
        oTdsThis.loadPageDataDone();
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
        if (oTdsThis.sActiveTab === 'exceptions') oTdsThis.loadExceptionQueue();
      },
    );
  }

  loadPageDataDone(): void {
    this.lPageDataLoaded = Promise.resolve(true);
  }

  onPeriodChanged(): void {
    this.syncDatesToQuarter();
    this.sPageNo = 1;
    this.nQueuePageNo = 1;
    this.loadWorkbench();
    this.loadDashboard();
    if (this.sActiveTab === 'exceptions') this.loadExceptionQueue();
  }

  onScopeChanged(): void {
    this.sMatchStatus = '';
    this.sPageNo = 1;
    this.loadWorkbench();
  }

  // Quarter string is 'yyyy-Qn'. Q1 Apr-Jun, Q2 Jul-Sep, Q3 Oct-Dec, Q4 Jan-Mar.
  syncDatesToQuarter(): void {
    if (!this.sQuarter || this.sQuarter.length !== 7) return;
    const nStartYear = parseInt(this.sQuarter.substring(0, 4), 10);
    const nQuarter = parseInt(this.sQuarter.substring(6, 7), 10);
    const aMonths: { [key: number]: [number, number] } = {
      1: [4, 6],
      2: [7, 9],
      3: [10, 12],
      4: [1, 3],
    };
    const aMonthRange = aMonths[nQuarter] || [4, 6];
    const nFromYear = nQuarter === 4 ? nStartYear + 1 : nStartYear;
    const nToYear = nFromYear;
    this.sFromDate = this.toLocalDateString(new Date(nFromYear, aMonthRange[0] - 1, 1));
    this.sToDate = this.toLocalDateString(new Date(nToYear, aMonthRange[1], 0));
  }

  // ------------------------------------------------------------------
  // Book extract / match
  // ------------------------------------------------------------------
  refreshBook(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'refreshTdsReconBook',
      {
        CompanyRowId: this.getCompanyRowId(),
        FromDate: this.sFromDate,
        ToDate: this.sToDate,
        BookSource: 'ALL',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'TDS book extract failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'TDS book extract refreshed.';
        oTdsThis.setContextAction('Book extract refreshed.', 'Run Book vs Statement', 'RUN_RECEIVABLE');
        oTdsThis.loadDashboard();
        oTdsThis.loadWorkbench();
      },
    );
  }

  runMatch(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'runTdsReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
        MatchScope: 'BOOK_VS_STATEMENT',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'TDS match run failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'TDS match completed.';
        oTdsThis.setContextAction('Book vs statement completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oTdsThis.sPageNo = 1;
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
      },
    );
  }

  runReceiptLedgerControl(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'runTdsReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
        MatchScope: 'RECEIPT_VS_LEDGER',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Receipt vs ledger control failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Receipt vs ledger control completed.';
        oTdsThis.setContextAction('Receipt vs ledger control completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oTdsThis.sMatchScope = 'RECEIPT_VS_LEDGER';
        oTdsThis.sPageNo = 1;
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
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
      oTdsThis.sFileContent = String(oReader.result || '');
      oTdsThis.sStatusMsg = `Loaded ${oFile.name} (${Math.round(oFile.size / 1024)} KB).`;
    };
    oReader.onerror = () => oTdsThis.showError('Unable to read the selected file.');
    oReader.readAsText(oFile);
  }

  importFile(): void {
    this.clearMessages();
    if (!this.sFileContent) {
      this.showError('Choose a TDS statement CSV file first.');
      return;
    }
    this.lImportBusy = true;
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'importTdsReconFile',
      {
        CompanyRowId: this.getCompanyRowId(),
        SourceType: this.sFileSource,
        FileName: this.sSelectedFileName,
        FileContent: this.sFileContent,
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
      },
      true,
      (oApiResponse: any) => {
        oTdsThis.lImportBusy = false;
        if (oApiResponse?.Result !== 1) {
          const aErrors = oTdsThis.parseJson(oApiResponse?.DataOutPackets?.ErrorReport, []);
          oTdsThis.showError((oApiResponse?.ErrorMsg || 'Import failed.') + (aErrors.length ? ' ' + aErrors.join('; ') : ''));
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oTdsThis.sStatusMsg = oPackets['StatusMsg'] || 'Import completed.';
        oTdsThis.setContextAction('TDS statement imported.', 'Run Book vs Statement', 'RUN_RECEIVABLE');
        oTdsThis.loadImports();
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
      },
    );
  }

  loadImports(): void {
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'getTdsReconImportList',
      { CompanyRowId: this.getCompanyRowId() },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result === 1) {
          oTdsThis.aImportRows = oTdsThis.parseJson(oApiResponse.DataOutPackets?.['Imports'], []);
        }
      },
    );
  }

  // ------------------------------------------------------------------
  // Workbench / dashboard
  // ------------------------------------------------------------------
  loadWorkbench(): void {
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'getTdsReconWorkbench',
      {
        CompanyRowId: this.getCompanyRowId(),
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
        MatchScope: this.sMatchScope,
        MatchStatus: this.sMatchStatus,
        ActionStatus: this.sActionStatus,
        ExceptionType: this.sExceptionTypeFilter,
        PageNo: String(this.sPageNo),
        PageSize: String(this.sPageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Unable to load the TDS workbench.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oTdsThis.aWorkbenchRows = oTdsThis.parseJson(oPackets['Rows'], []);
        oTdsThis.nTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  loadDashboard(): void {
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'getTdsReconDashboard',
      {
        CompanyRowId: this.getCompanyRowId(),
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) return;
        const oPackets = oApiResponse.DataOutPackets || {};
        oTdsThis.oDashboard = oTdsThis.parseJson(oPackets['Summary'], {});
        oTdsThis.aDashboardStatus = oTdsThis.parseJson(oPackets['ByStatus'], []);
        oTdsThis.aDashboardExceptions = oTdsThis.parseJson(oPackets['Exceptions'], []);
        oTdsThis.oFreshness = oTdsThis.parseJson(oPackets['Freshness'], {});
        oTdsThis.refreshNextAction();
      },
    );
  }

  formatMatchStatus(sValue: string): string {
    const oMap: any = {
      MATCHED: 'Matched',
      MISSING_IN_STATEMENT: 'Missing in statement',
      MISSING_IN_BOOKS: 'Missing in books',
      TDS_SHORT_CREDITED: 'TDS short credited',
      TDS_EXCESS_CREDITED: 'TDS excess credited',
      RECEIPT_LEDGER_GAP: 'Receipt vs ledger gap',
    };
    return oMap[sValue] || sValue || '';
  }

  formatActionStatus(sValue: string): string {
    const oMap: any = { OPEN: 'Open', ACCEPTED: 'Accepted', IGNORED: 'Ignored', RESOLVED: 'Resolved', IN_REVIEW: 'In review', WAITING_ON_CLIENT: 'Waiting on client', REOPENED: 'Reopened' };
    return oMap[sValue] || sValue || '';
  }

  formatMatchType(sValue: string): string {
    const oMap: any = { AUTO_EXACT: 'Exact match', AUTO_AGGREGATE: 'Aggregate match', AUTO_NONE: 'Unmatched', MANUAL: 'Manual' };
    return oMap[sValue] || sValue || '';
  }

  formatScope(sValue: string): string {
    const oMap: any = { BOOK_VS_STATEMENT: 'Book vs Statement', RECEIPT_VS_LEDGER: 'Receipt vs Ledger' };
    return oMap[sValue] || sValue || '';
  }

  isTdsStale(): boolean {
    const oF: any = this.oFreshness || {};
    const sBook = oF.LastBookExtract || '';
    const sMatch = oF.LastBookVsStatement || '';
    if (!sBook) return false;
    return !sMatch || sBook > sMatch;
  }

  totalOpenExceptions(): number {
    return (this.aDashboardExceptions || []).reduce((n: number, o: any) => n + Number(o.ExceptionCount || 0), 0);
  }

  refreshNextAction(): void {
    const oDash: any = this.oDashboard || {};
    if (Number(oDash.StatementRows || 0) === 0) {
      this.oNextAction = { label: 'Upload TDS statement', action: 'UPLOAD' };
    } else if (Number(oDash.ReceiptRows || 0) === 0 && !this.oFreshness?.LastBookExtract) {
      this.oNextAction = { label: 'Refresh book extract', action: 'REFRESH_BOOK' };
    } else if (!this.oFreshness?.LastBookVsStatement) {
      this.oNextAction = { label: 'Run Book vs Statement', action: 'RUN_RECEIVABLE' };
    } else if (this.isTdsStale()) {
      this.oNextAction = { label: 'Re-run Book vs Statement', action: 'RUN_RECEIVABLE' };
    } else if (!this.oFreshness?.LastReceiptVsLedger) {
      this.oNextAction = { label: 'Run Receipt vs Ledger', action: 'RUN_RECEIPT_LEDGER' };
    } else if (this.totalOpenExceptions() > 0) {
      this.oNextAction = { label: `Review ${this.totalOpenExceptions()} open item(s)`, action: 'OPEN_EXCEPTIONS' };
    } else {
      this.oNextAction = { label: 'All caught up — view import history', action: 'OPEN_HISTORY' };
    }
  }

  doNextAction(): void {
    const s = this.oNextAction?.action;
    if (s === 'UPLOAD') this.goToSection('imports');
    else if (s === 'REFRESH_BOOK') this.refreshBook();
    else if (s === 'RUN_RECEIVABLE') { this.sMatchScope = 'BOOK_VS_STATEMENT'; this.runMatch(); }
    else if (s === 'RUN_RECEIPT_LEDGER') { this.sMatchScope = 'RECEIPT_VS_LEDGER'; this.runReceiptLedgerControl(); }
    else if (s === 'OPEN_EXCEPTIONS') this.goToSection('exceptions');
    else if (s === 'OPEN_HISTORY') this.goToSection('history');
  }

  setContextAction(sText: string, sButton: string, sAction: string): void {
    this.sContextText = sText; this.sContextButton = sButton; this.sContextAction = sAction;
  }

  clearContextAction(): void {
    this.sContextText = ''; this.sContextButton = ''; this.sContextAction = '';
  }

  doContextAction(): void {
    if (this.sContextAction === 'RUN_RECEIVABLE') { this.sMatchScope = 'BOOK_VS_STATEMENT'; this.runMatch(); }
    else if (this.sContextAction === 'RUN_RECEIPT_LEDGER') { this.sMatchScope = 'RECEIPT_VS_LEDGER'; this.runReceiptLedgerControl(); }
    else if (this.sContextAction === 'OPEN_EXCEPTIONS') this.goToSection('exceptions');
    else if (this.sContextAction === 'OPEN_IMPORTS') this.goToSection('imports');
  }

  toggleAllColumns(): void {
    this.lShowAllColumns = !this.lShowAllColumns;
    this.applyColumnVisibility(this.workbenchGrid, this.aTdsSecondaryFields, this.lShowAllColumns);
    this.applyColumnVisibility(this.exceptionGrid, this.aTdsExceptionSecondaryFields, this.lShowAllColumns);
  }

  private applyColumnVisibility(oTargetGrid: AgGridAngular | undefined, aFields: string[], lVisible: boolean): void {
    if (!oTargetGrid?.columnApi) return;
    aFields.forEach((sField: string) => {
      const oCol = oTargetGrid.columnApi.getColumn(sField);
      if (oCol) oCol.setVisible(lVisible);
    });
  }

  setQueueType(sType: string): void {
    this.sQueueExceptionType = sType || '';
    this.nQueuePageNo = 1;
    this.loadExceptionQueue();
  }

  loadExceptionQueue(): void {
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'getTdsReconExceptionQueue',
      {
        CompanyRowId: this.getCompanyRowId(),
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
        MatchScope: this.sQueueScope,
        ExceptionType: this.sQueueExceptionType,
        ActionStatus: this.sQueueActionStatus,
        PageNo: String(this.nQueuePageNo),
        PageSize: String(this.sQueuePageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Unable to load the TDS AI exception queue.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oTdsThis.aExceptionRows = oTdsThis.parseJson(oPackets['Rows'], []);
        oTdsThis.aQueueByType = oTdsThis.parseJson(oPackets['ByType'], []);
        oTdsThis.nExceptionTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  runExceptionAgent(): void {
    this.clearMessages();
    this.lAgentBusy = true;
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'runTdsReconExceptionAgent',
      {
        CompanyRowId: this.getCompanyRowId(),
        TaxYear: this.sTaxYear,
        Quarter: this.sQuarter,
      },
      true,
      (oApiResponse: any) => {
        oTdsThis.lAgentBusy = false;
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'TDS AI exception review failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'TDS AI exception review completed.';
        oTdsThis.setContextAction('TDS AI review completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oTdsThis.nQueuePageNo = 1;
        oTdsThis.loadExceptionQueue();
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
      },
    );
  }

  onExceptionSelectionChanged(): void {
    const aSelected = this.exceptionGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    this.sSelectedAiException = oRow?.ExceptionType || '';
    this.sSelectedAiAction = oRow?.RecommendedAction || '';
    this.sSelectedAiDetail = oRow?.ExceptionDetail || '';
    this.sSelectedAiConfidence = oRow?.ExceptionConfidence ?? null;
  }

  saveExceptionDecision(sActionStatus: string): void {
    const aSelected = this.exceptionGrid?.api?.getSelectedRows() || [];
    if (aSelected.length === 0) {
      this.showError('Select at least one exception row.');
      return;
    }
    const sRowIds = aSelected.map((oRow: any) => oRow.MatchRowId).join(',');
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'saveTdsReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowIds: sRowIds,
        ActionStatus: sActionStatus,
        Remarks: `Marked ${sActionStatus} from TDS AI exception queue.`,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oTdsThis.exceptionGrid?.api?.deselectAll();
        oTdsThis.loadExceptionQueue();
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
      },
    );
  }

  formatExceptionType(sCode: string): string {
    if (!sCode) return '';
    const oFound = this.aExceptionTypeOptions.find(o => o.Code === sCode);
    return oFound ? oFound.Label : sCode;
  }

  onQueueFilterChanged(): void {
    this.nQueuePageNo = 1;
    this.loadExceptionQueue();
  }

  nQueuePagePrev(): void {
    if (this.nQueuePageNo > 1) {
      this.nQueuePageNo--;
      this.loadExceptionQueue();
    }
  }

  nQueuePageNext(): void {
    if (this.nQueuePageNo * this.sQueuePageSize < this.nExceptionTotalCount) {
      this.nQueuePageNo++;
      this.loadExceptionQueue();
    }
  }

  // ------------------------------------------------------------------
  // Decisions / export
  // ------------------------------------------------------------------
  onWorkbenchRowClicked(oEvent: any): void {
    this.openDrawerForRow(oEvent?.data, 'workbench', -1);
  }

  onExceptionRowClicked(oEvent: any): void {
    this.openDrawerForRow(oEvent?.data, 'exceptions', Number(oEvent?.rowIndex ?? -1));
  }

  openDrawerForRow(oRow: any, sContext: string, nIndex: number): void {
    if (!oRow) return;
    this.oDrawerRow = oRow;
    this.sDrawerContext = sContext;
    this.nDrawerIndex = nIndex;
    this.sDrawerRemarks = oRow.Remarks || '';
    this.lDrawerOpen = true;
  }

  closeDrawer(): void {
    this.lDrawerOpen = false;
    this.oDrawerRow = null;
    this.sDrawerContext = '';
    this.nDrawerIndex = -1;
  }

  drawerPrev(): void {
    if (this.sDrawerContext !== 'exceptions' || this.nDrawerIndex <= 0) return;
    const nIndex = this.nDrawerIndex - 1;
    this.openDrawerForRow(this.aExceptionRows[nIndex], 'exceptions', nIndex);
  }

  drawerNext(): void {
    if (this.sDrawerContext !== 'exceptions') return;
    if (this.nDrawerIndex < 0 || this.nDrawerIndex >= this.aExceptionRows.length - 1) return;
    const nIndex = this.nDrawerIndex + 1;
    this.openDrawerForRow(this.aExceptionRows[nIndex], 'exceptions', nIndex);
  }

  saveDrawerDecision(sActionStatus: string): void {
    if (!this.oDrawerRow) return;
    this.clearMessages();
    this.lDrawerBusy = true;
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'saveTdsReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowIds: String(this.oDrawerRow.MatchRowId),
        ActionStatus: sActionStatus,
        Remarks: this.sDrawerRemarks || `Marked ${sActionStatus} from detail panel.`,
      },
      true,
      (oApiResponse: any) => {
        oTdsThis.lDrawerBusy = false;
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oTdsThis.closeDrawer();
        oTdsThis.workbenchGrid?.api?.deselectAll();
        oTdsThis.exceptionGrid?.api?.deselectAll();
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
        if (oTdsThis.sActiveTab === 'exceptions') oTdsThis.loadExceptionQueue();
      },
    );
  }

  onWorkbenchSelectionChanged(): void {
    const aSelected = this.workbenchGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    this.sSelectedAiException = oRow?.ExceptionType || '';
    this.sSelectedAiAction = oRow?.RecommendedAction || '';
    this.sSelectedAiDetail = oRow?.ExceptionDetail || '';
    this.sSelectedAiConfidence = oRow?.ExceptionConfidence ?? null;
  }

  saveDecision(sActionStatus: string): void {
    const aSelected = this.workbenchGrid?.api?.getSelectedRows() || [];
    if (aSelected.length === 0) {
      this.showError('Select at least one row.');
      return;
    }
    const sRowIds = aSelected.map((oRow: any) => oRow.MatchRowId).join(',');
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sTdsComponentId,
      'saveTdsReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowIds: sRowIds,
        ActionStatus: sActionStatus,
        Remarks: `Marked ${sActionStatus} from TDS reconciliation workbench.`,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oTdsThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oTdsThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oTdsThis.workbenchGrid?.api?.deselectAll();
        oTdsThis.exceptionGrid?.api?.deselectAll();
        oTdsThis.loadWorkbench();
        oTdsThis.loadDashboard();
        if (oTdsThis.sActiveTab === 'exceptions') oTdsThis.loadExceptionQueue();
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
    oLink.download = `tds-reconciliation-${this.sTaxYear}-${this.sMatchScope}.csv`;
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

  defaultPeriod(): { TaxYear: string; Quarter: string; FromDate: string; ToDate: string } {
    const dToday = new Date();
    let nStartYear = dToday.getFullYear();
    let nQuarter = 1;
    const nMonth = dToday.getMonth() + 1;
    if (nMonth >= 4 && nMonth <= 6) { nQuarter = 1; }
    else if (nMonth >= 7 && nMonth <= 9) { nQuarter = 2; }
    else if (nMonth >= 10 && nMonth <= 12) { nQuarter = 3; }
    else { nQuarter = 4; nStartYear = nStartYear - 1; }
    const sStartYear = String(nStartYear);
    const sTaxYear = `${sStartYear}-${String((nStartYear + 1) % 100).padStart(2, '0')}`;
    const sQuarter = `${sStartYear}-Q${nQuarter}`;
    const aMonths: { [key: number]: [number, number] } = { 1: [4, 6], 2: [7, 9], 3: [10, 12], 4: [1, 3] };
    const aRange = aMonths[nQuarter];
    const nFromYear = nQuarter === 4 ? nStartYear + 1 : nStartYear;
    return {
      TaxYear: sTaxYear,
      Quarter: sQuarter,
      FromDate: this.toLocalDateString(new Date(nFromYear, aRange[0] - 1, 1)),
      ToDate: this.toLocalDateString(new Date(nFromYear, aRange[1], 0)),
    };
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

  showError(sMessage: string): void {
    this.sErrorMsg = sMessage;
    this.sStatusMsg = '';
  }

  clearMessages(): void {
    this.sErrorMsg = '';
    this.sStatusMsg = '';
    this.clearContextAction();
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
}
