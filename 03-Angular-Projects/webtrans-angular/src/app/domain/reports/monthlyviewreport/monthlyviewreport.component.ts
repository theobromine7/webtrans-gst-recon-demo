import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList, AfterViewChecked } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData, ObjectReference } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

// Combo dialog callbacks lose "this", so a module level reference is used (same pattern as other reports)
let oGbThis: any = null;

const sGbToolsComponentId = 'LGT_TOOLS';                          // direct SP execution
const sGbMonthProcedureName = 'Lgt_sp_monthlygrid_report';                      // Month Wise
const sGbDateProcedureName = 'lgt_SP_MonthLedgerReport_Datewise_report';     // Date Wise

@Component({
  selector: 'app-monthlyviewreport',
  templateUrl: './monthlyviewreport.component.html',
  styleUrls: ['./monthlyviewreport.component.css']
})
export class MonthlyviewreportComponent implements OnInit, AfterViewChecked {

  // Both combo icons (ledger + branch) are picked up by one query
  @ViewChildren('iconSelectAllLedgers, iconSelectAllBranches', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oReportConfigMetaData: any = { Title: 'Monthly General Ledger' };

  // Filters
  sReportMode: string = 'MONTH';                 // 'MONTH' = Month Wise, 'DATE' = Date Wise
  aSelectedLedgers: ObjectReference[] = [];      // single selection (SP takes one ledger)
  aSelectedBranches: ObjectReference[] = [];
  sFinYearId: string = '268435479';              // default 2026-2027
  sFromDate: string = '';
  sToDate: string = '';

  // Rows of TBL_FIN_YEAR (row_id -> label)
  aFinYears: { Code: string, Text: string }[] = [
    { Code: '268435479', Text: '2026-2027' },
    { Code: '268435478', Text: '2025-2026' },
    { Code: '268435480', Text: '2024-2025' }
  ];

  // Totals shown under the grid
  nTotalDebit: number = 0;
  nTotalCredit: number = 0;
  sClosingBalance: string = '';
  sPeriodLabel: string = '';

  // AG Grid
  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 130,
    flex: 1
  };

  aColumnDefs: ColDef[] = [
    {
      headerName: 'Month Name',
      valueGetter: (p: any) => (p.data && p.data.mothfincyear) ? p.data.mothfincyear : this.sPeriodLabel
    },
    { headerName: 'Opening Bal', field: 'openingwithtype', type: 'numericColumn' },
    { headerName: 'Debit', field: 'Debit', type: 'numericColumn', valueFormatter: (p: any) => this.formatAmount(p.value) },
    { headerName: 'Credit', field: 'Credit', type: 'numericColumn', valueFormatter: (p: any) => this.formatAmount(p.value) },
    { headerName: 'Closing Balance', field: 'Closingwithtype', type: 'numericColumn' }
  ];

  aReportDataResult: any[] = [];
  lReportLoaded: boolean = false;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  // ------------------------------------------------------------------
  // Lifecycle
  // ------------------------------------------------------------------
  ngOnInit(): void {
    oGbThis = this;

    this.oActivatedRoute.queryParams.subscribe(params => {
      this.sGbLegacySessionId = params['LegacySessionId'];
    });

    // Default date range: 1st of current month to today (local date, not UTC)
    const dToday = new Date();
    const dFrom = new Date(dToday.getFullYear(), dToday.getMonth(), 1);
    this.sToDate = this.toLocalDateString(dToday);
    this.sFromDate = this.toLocalDateString(dFrom);

    // Pre-select the login branch (the SPs need at least one branch id)
    const oLoginBranch: any = (this.oLocalStorageService.getSessionData() as any)?.LoginBranch;
    if (oLoginBranch && oLoginBranch.Code) {
      this.aSelectedBranches = [{ Code: String(oLoginBranch.Code), Text: oLoginBranch.Text } as any];
    }
  }

  ngAfterViewChecked(): void {
    oGbThis = this;

    if (this.nComboSetupStage >= 1) { return; }
    if (!this.aComboDlgControls || this.aComboDlgControls.length === 0) { return; }

    // Mark first so change detection cannot initialise the dialogs twice
    this.nComboSetupStage = 1;

    try {
      this.oComboDialogService.subscribeComboDialogs(
        this.aComboDlgControls,
        this.comboDialogFilterCallBack,
        this.comboDialogCloseCallBack,
        this.oRenderer,
        this.comboDialogSetupDoneCallBack,
        this.comboDialogResetValueCallBack
      );
    } catch (error) {
      console.error('ComboDialogService initialization failed:', error);
      this.nComboSetupStage = 0;   // allow retry
    }
  }

  // ------------------------------------------------------------------
  // Combo dialog callbacks (called by the service, so they use oGbThis)
  // ------------------------------------------------------------------
  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    return oSearchDataSpec;
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    if (sSearchDataConfigId === 'SelectAllBranchesForReports') {
      oGbThis.aSelectedBranches = [];
    } else if (sSearchDataConfigId === 'SelectAllLedgerForGL') {
      oGbThis.aSelectedLedgers = [];
    }
    return {};
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode, sCoreElementId: string): void {

    if (!aSelectedRecords || aSelectedRecords.length < 1) { return; }

    switch (sSearchDataConfigId) {
      case 'SelectAllBranchesForReports':
        // Add to the existing list, ignore duplicates
        aSelectedRecords.forEach((oRecord: ObjectReference) => {
          const lExists: boolean = oGbThis.aSelectedBranches.some((oBranch: ObjectReference) => oBranch.Code === oRecord.Code);
          if (!lExists) {
            oGbThis.aSelectedBranches.push(oRecord);
          }
        });
        break;

      case 'SelectAllLedgerForGL':
        // The SPs accept one ledger only, so the new selection replaces the old one
        oGbThis.aSelectedLedgers = [aSelectedRecords[0]];
        break;

      default:
        break;
    }
  }

  // ------------------------------------------------------------------
  // UI events
  // ------------------------------------------------------------------
  removeClickedBranches(sBranchRowId: string): void {
    this.aSelectedBranches = this.aSelectedBranches.filter((oBranch: ObjectReference) => oBranch.Code !== sBranchRowId);
  }

  removeClickedLedger(): void {
    this.aSelectedLedgers = [];
  }

  onModeChange(): void {
    // Different SP and different columns, so clear the old result
    this.aReportDataResult = [];
    this.resetTotals();
  }

  onClickSearch(): void {
    this.getReportResultDataList();
  }

  onClickExport(): void {
    this.handleCsvExport();
  }

  // ------------------------------------------------------------------
  // Report
  // ------------------------------------------------------------------
  getLedgerId(): string {
    return (this.aSelectedLedgers && this.aSelectedLedgers.length) ? String(this.aSelectedLedgers[0].Code).trim() : '';
  }

  getBranchIds(): string {
    return (this.aSelectedBranches || [])
      .map((oBranch: ObjectReference) => String(oBranch.Code).trim())
      .filter((sCode: string) => sCode !== '')
      .join(',');
  }

  // Parameter names must be exactly the same as the SP parameters
  getReportSqlParameters(): any {
    if (this.sReportMode === 'MONTH') {
      // monthlygrid @ledgerrow_id, @Finyead_year, @branchrow_id
      return {
        ledgerrow_id: this.getLedgerId(),
        Finyead_year: this.sFinYearId,
        branchrow_id: this.getBranchIds()
      };
    }

    // SP_MonthLedgerReport_Datewise @ledgerrow_id, @From_date, @To_date, @branchrow_id
    return {
      ledgerrow_id: this.getLedgerId(),
      From_date: this.sFromDate,
      To_date: this.sToDate,
      branchrow_id: this.getBranchIds()
    };
  }

  // Returns an error text, or '' when the filters are fine
  validateFilters(): string {
    if (!this.getLedgerId()) { return 'Please select a Ledger'; }
    if (!this.getBranchIds()) { return 'Please select at least one Branch'; }

    if (this.sReportMode === 'MONTH') {
      if (!this.sFinYearId) { return 'Please select a Finance Year'; }
    } else {
      if (!this.sFromDate || !this.sToDate) { return 'Please select From Date and To Date'; }
      if (this.sFromDate > this.sToDate) { return 'From Date cannot be after To Date'; }
    }
    return '';
  }

  getReportResultDataList(): void {
    const sValidationMsg: string = this.validateFilters();
    if (sValidationMsg) {
      this.oComboDialogService.openConfirmDialog(
        'Error', 'Report Run Status', sValidationMsg, ['ok'], () => { });
      return;
    }

    const oInputParms: any = this.getReportSqlParameters();
    const oDataInPackets: any = {
      ProcedureName: this.sReportMode === 'MONTH' ? sGbMonthProcedureName : sGbDateProcedureName,
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'false'
    };

    this.lReportLoaded = false;

    this.oRestApiService.getPostApiResponse(sGbToolsComponentId, 'executesp', oDataInPackets, true, (oApiResponse: any) => {
      const nStatusCode: number = oApiResponse.Result;

      if (nStatusCode < 0) {
        this.lReportLoaded = true;
        const sStatusMsg: string = 'Error occured during run report {0} '.replace('{0}', oApiResponse.ErrorMsg);
        this.oComboDialogService.openConfirmDialog(
          'Error', 'Report Run Status', sStatusMsg, ['ok'], () => { });
        return;
      }

      // Label used in the Month Name column for Date Wise (that SP returns it blank)
      this.sPeriodLabel = this.sReportMode === 'DATE'
        ? this.toDisplayDate(this.sFromDate) + ' to ' + this.toDisplayDate(this.sToDate)
        : '';

      this.aReportDataResult = this.pickResultRows(oApiResponse.oDataOutPackets);
      this.lReportLoaded = true;
      this.calculateTotals();
    });
  }

  // Finds the result set that holds the report rows (the one with a Closingwithtype column)
  pickResultRows(oPackets: any): any[] {
    const aResultKeys: string[] = Object.keys(oPackets || {}).filter((sKey: string) => /^Result\d+$/i.test(sKey));

    for (const sKey of aResultKeys) {
      const aRows: any = oPackets[sKey];
      if (Array.isArray(aRows) && aRows.length && aRows[0] &&
        Object.keys(aRows[0]).some((sCol: string) => sCol.toLowerCase() === 'closingwithtype')) {
        return aRows;
      }
    }
    return [];
  }

  calculateTotals(): void {
    this.nTotalDebit = this.aReportDataResult.reduce((nSum: number, oRow: any) => nSum + (Number(oRow.Debit) || 0), 0);
    this.nTotalCredit = this.aReportDataResult.reduce((nSum: number, oRow: any) => nSum + (Number(oRow.Credit) || 0), 0);

    const oLastRow: any = this.aReportDataResult.length ? this.aReportDataResult[this.aReportDataResult.length - 1] : null;
    this.sClosingBalance = oLastRow ? this.textOrBlank(oLastRow.Closingwithtype) : '';
  }

  resetTotals(): void {
    this.nTotalDebit = 0;
    this.nTotalCredit = 0;
    this.sClosingBalance = '';
    this.sPeriodLabel = '';
  }

  handleCsvExport(): void {
    const aExportData: any[] = (this.aReportDataResult || []).map((oRow: any) => ({
      'Month Name': this.textOrBlank(oRow.mothfincyear) || this.sPeriodLabel,
      'Opening Bal': this.textOrBlank(oRow.openingwithtype),
      'Debit': this.formatAmount(oRow.Debit),
      'Credit': this.formatAmount(oRow.Credit),
      'Closing Balance': this.textOrBlank(oRow.Closingwithtype)
    }));

    this.oRafaiMimetypeHandlar.exportToCSV(aExportData, 'MonthlyGeneralLedger');
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  textOrBlank(vValue: any): string {
    return (vValue === null || vValue === undefined) ? '' : String(vValue);
  }

  formatAmount(vValue: any): string {
    const nValue: number = Number(vValue);
    return isNaN(nValue) ? '0.00' : nValue.toFixed(2);
  }

  toDisplayDate(sIsoDate: string): string {
    // yyyy-MM-dd -> dd-MM-yyyy
    const aParts: string[] = (sIsoDate || '').split('-');
    return aParts.length === 3 ? `${aParts[2]}-${aParts[1]}-${aParts[0]}` : (sIsoDate || '');
  }

  toLocalDateString(dDate: Date): string {
    const sYear: string = dDate.getFullYear().toString();
    const sMonth: string = (dDate.getMonth() + 1).toString().padStart(2, '0');
    const sDay: string = dDate.getDate().toString().padStart(2, '0');
    return `${sYear}-${sMonth}-${sDay}`;
  }
}