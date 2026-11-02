import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList, AfterViewChecked } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { GridReportApiContext, LogisticSessionData, ObjectReference } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

// Combo dialog callbacks lose "this", so a module level reference is used (same pattern as other reports)
let oGbThis: any = null;

const sGbToolsComponentId = 'LGT_TOOLS';                 // direct SP execution
const sGbGstrProcedureName = 'LGT_SP_GSRReport_NewGrid';

@Component({
  selector: 'app-gstrreport',
  templateUrl: './gstrreport.component.html',
  styleUrls: ['./gstrreport.component.css']
})
export class GstrreportComponent implements OnInit, AfterViewChecked {

  @ViewChildren('iconSelectAllBranches', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oReportConfigMetaData: any = { Title: 'GSTR Report' };

  // Filters
  sFromDate: string = '';
  sToDate: string = '';
  aSelectedBranches: ObjectReference[] = [];

  // AG Grid
  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 130,
    flex: 0
  };
  aColumnDefs: ColDef[] = [];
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

    // Default range: last 7 days (local date, not UTC, to avoid off by one day)
    const dToday = new Date();
    const dFrom = new Date();
    dFrom.setDate(dToday.getDate() - 7);
    this.sToDate = this.toLocalDateString(dToday);
    this.sFromDate = this.toLocalDateString(dFrom);

    this.getReportResultDataList();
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

      default:
        break;
    }
  }

  // ------------------------------------------------------------------
  // UI events
  // ------------------------------------------------------------------
  removeClickedBranches(sBranchRowId: string, sWhichBranchList: string): void {
    this.aSelectedBranches = this.aSelectedBranches.filter((oBranch: ObjectReference) => oBranch.Code !== sBranchRowId);
  }

  // onClickRunReport(nRunContext: number): void {
  //   if (nRunContext === GridReportApiContext.RunReportOnly) {
  //     this.getReportResultDataList();
  //   } else {
  //     this.handleCsvExport();
  //   }
  // }
  
onClickRunReport(nRunContext: number): void {
  if (nRunContext === 1) {
    // Search: execute the stored procedure and refresh the grid.
    this.getReportResultDataList();
  } else if (nRunContext === 2) {
    // Export: export the report data to CSV.
    this.handleCsvExport();
  }
}


  // ------------------------------------------------------------------
  // Report
  // ------------------------------------------------------------------
  getReportSqlParameters(): any {
    // Empty string = all branches (the SP returns everything)
    return {
      frombranchId: (this.aSelectedBranches || []).map((oBranch: ObjectReference) => oBranch.Code).join(','),
      FromDate: this.sFromDate,
      ToDate: this.sToDate
    };
  }

  getReportResultDataList(): void {
    if (this.sFromDate && this.sToDate && this.sFromDate > this.sToDate) {
      this.oComboDialogService.openConfirmDialog(
        'Error', 'Report Run Status', 'From Date cannot be after To Date', ['ok'], () => { });
      return;
    }

    const oInputParms: any = this.getReportSqlParameters();
    const oDataInPackets: any = {
      ProcedureName: sGbGstrProcedureName,
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'true'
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

      const aLocalResult: any[] = oApiResponse.oDataOutPackets?.Result1 || [];
      this.aReportDataResult = aLocalResult;
      this.lReportLoaded = true;

      if (!aLocalResult.length) {
        this.aColumnDefs = [];
        return;
      }

      this.aColumnDefs = this.getDynamicColumnDefs(aLocalResult[0]);

      // Auto size columns once the grid has the new columns
      setTimeout(() => {
        if (this.agGrid && this.agGrid.columnApi) {
          const aAllCols: string[] = this.agGrid.columnApi.getAllColumns()?.map((c: any) => c.getColId()) || [];
          if (aAllCols.length) {
            this.agGrid.columnApi.autoSizeColumns(aAllCols, false);
          }
        }
      }, 200);
    });
  }

  getDynamicColumnDefs(oFirstRecord: any): ColDef[] {
    // row_id is not for display; index columns (SrNo / Sr_No / SNo ...) are hidden.
    const aExcludeFields: string[] = ['row_id'],
      aIndexFieldNames: string[] = ['srno', 'sno', 'serialno', 'rowno', 'rownum'];

    return Object.keys(oFirstRecord || {})
      .filter((sKey: string) => {
        const sNormalizedKey: string = sKey.toLowerCase().replace(/[^a-z0-9]/g, '');

        return !aExcludeFields.includes(sKey) && !aIndexFieldNames.includes(sNormalizedKey);
      })
      .map((sKey: string): ColDef => {
        const lIsDate: boolean = this.isDateColumn(sKey),
          lIsNumber: boolean = typeof oFirstRecord[sKey] === 'number';

        return {
          headerName: this.formatHeaderName(sKey),
          field: sKey,
          maxWidth: 320,
          type: lIsNumber ? 'numericColumn' : undefined,
          valueFormatter: lIsDate
            ? (params: any) => this.formatDisplayDate(params.value)
            : undefined
        };
      });
  }

  handleCsvExport(): void {
    this.oRafaiMimetypeHandlar.exportToCSV(this.aReportDataResult, 'GSTRReport');
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  formatHeaderName(sKey: string): string {
    return sKey
      .replace(/[_-]+/g, ' ')
      .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
      .replace(/\b[a-z]/g, (sChar: string) => sChar.toUpperCase());
  }

  isDateColumn(sKey: string): boolean {
    return this.oRafaiOrmWrapper.isDateColumn(sKey);
  }

  formatDisplayDate(dDate: any): string {
    return this.oRafaiOrmWrapper.formatDisplayDate(dDate);
  }

  toLocalDateString(dDate: Date): string {
    const sYear: string = dDate.getFullYear().toString();
    const sMonth: string = (dDate.getMonth() + 1).toString().padStart(2, '0');
    const sDay: string = dDate.getDate().toString().padStart(2, '0');
    return `${sYear}-${sMonth}-${sDay}`;
  }
}