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
const sGbEntryProcedureName = 'lgt_usp_gcpendingforpod_report';              // Pending for POD Entry (no upload parameter)
const sGbUploadProcedureName = 'Lgt_sp_UploadpodReport_report';              // POD Uploaded / Not Uploaded

const sGbEntryExportName = 'GcPendingForPodEntry';
const sGbUploadExportName = 'GcPendingForPodUpload';

@Component({
  selector: 'app-gcpendingforpodupload',
  templateUrl: './gcpendingforpodupload.component.html',
  styleUrls: ['./gcpendingforpodupload.component.css']
})
export class GcpendingforpoduploadComponent implements OnInit {
  @ViewChildren('iconSelectAllBranches', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oReportConfigMetaData: any = { Title: 'GC Pending for POD Report' };

  // Filters
  // ENTRY = Pending for POD Entry, UPLOAD = POD Uploaded, NOTUPLOAD = POD Not Uploaded
  sPodMode: string = 'ENTRY';
  sFromDate: string = '';
  sToDate: string = '';
  aSelectedBranches: ObjectReference[] = [];

  aPodModes: { Code: string, Text: string }[] = [
    { Code: 'ENTRY', Text: 'Pending for POD Entry' },
    { Code: 'UPLOAD', Text: 'POD Uploaded' },
    { Code: 'NOTUPLOAD', Text: 'POD Not Uploaded' }
  ];

  // AG Grid (columns differ between the two procedures, so they are built from the result)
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

    // Pre-select the login branch (the upload procedure returns nothing for an empty branch list)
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
  removeClickedBranches(sBranchRowId: string): void {
    this.aSelectedBranches = this.aSelectedBranches.filter((oBranch: ObjectReference) => oBranch.Code !== sBranchRowId);
  }

  onModeChange(): void {
    // Different SP and different columns, so clear the old result
    this.aReportDataResult = [];
    this.aColumnDefs = [];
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
  isUploadMode(): boolean {
    return this.sPodMode === 'UPLOAD' || this.sPodMode === 'NOTUPLOAD';
  }

  getBranchIds(): string {
    return (this.aSelectedBranches || [])
      .map((oBranch: ObjectReference) => String(oBranch.Code).trim())
      .filter((sCode: string) => sCode !== '')
      .join(',');
  }

  // Parameter names must be exactly the same as the SP parameters
  getReportSqlParameters(): any {
    if (!this.isUploadMode()) {
      // usp_gcpendingforpod @CreatedBranchName, @FromDate, @ToDate
      return {
        CreatedBranchName: this.getBranchIds(),
        FromDate: this.sFromDate,
        ToDate: this.sToDate
      };
    }

    // sp_UploadpodReport @FromDate, @ToDate, @branch, @uploadSatus
    // This SP compares creation_dt <= @ToDate, so the To Date is sent as end of day
    // (otherwise LRs created during the To Date itself would be missed).
    return {
      FromDate: this.sFromDate,
      ToDate: this.sToDate + 'T23:59:59',
      branch: this.getBranchIds(),
      uploadSatus: this.sPodMode === 'UPLOAD' ? 'UPLOAD' : 'NOT UPLOAD'
    };
  }

  // Returns an error text, or '' when the filters are fine
  validateFilters(): string {
    if (!this.sFromDate || !this.sToDate) { return 'Please select From Date and To Date'; }
    if (this.sFromDate > this.sToDate) { return 'From Date cannot be after To Date'; }
    if (this.isUploadMode() && !this.getBranchIds()) { return 'Please select at least one Branch'; }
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
      ProcedureName: this.isUploadMode() ? sGbUploadProcedureName : sGbEntryProcedureName,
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
            ? (params: any) => this.dateOrBlank(params.value)
            : undefined
        };
      });
  }

  // CSV name depends on which SP was used
  handleCsvExport(): void {
    const sExportName: string = this.isUploadMode() ? sGbUploadExportName : sGbEntryExportName;
    this.oRafaiMimetypeHandlar.exportToCSV(this.aReportDataResult, sExportName);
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

  dateOrBlank(vValue: any): string {
    return (vValue === null || vValue === undefined || vValue === '') ? '' : this.formatDisplayDate(vValue);
  }

  toLocalDateString(dDate: Date): string {
    const sYear: string = dDate.getFullYear().toString();
    const sMonth: string = (dDate.getMonth() + 1).toString().padStart(2, '0');
    const sDay: string = dDate.getDate().toString().padStart(2, '0');
    return `${sYear}-${sMonth}-${sDay}`;
  }
}
