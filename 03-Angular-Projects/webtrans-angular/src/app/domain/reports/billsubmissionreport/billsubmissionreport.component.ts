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
const sGbProcedureName = 'lgt_usp_pendingbillsubmi_report';

@Component({
  selector: 'app-billsubmissionreport',
  templateUrl: './billsubmissionreport.component.html',
  styleUrls: ['./billsubmissionreport.component.css']
})
export class BillsubmissionreportComponent implements OnInit, AfterViewChecked {

  @ViewChildren('iconSelectAllBranches', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oReportConfigMetaData: any = { Title: 'Pending Bill Submission Report' };

  // Filters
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

  onClickSearch(): void {
    this.getReportResultDataList();
  }

  onClickExport(): void {
    this.handleCsvExport();
  }

  // ------------------------------------------------------------------
  // Report
  // ------------------------------------------------------------------

  // Parameter name must be exactly the same as the SP parameter (@ToBranch).
  // Value = row_id (Code) of the branch(es) selected in the combo.
  // Nothing selected = '0' (in this SP '0' means ALL branches).
  getReportSqlParameters(): any {
    const sSelectedBranchIds: string = (this.aSelectedBranches || [])
      .map((oBranch: ObjectReference) => String(oBranch.Code).trim())
      .filter((sCode: string) => sCode !== '')
      .join(',');

    return {
      ToBranch: sSelectedBranchIds || '0'
    };
  }

  getReportResultDataList(): void {
    const oInputParms: any = this.getReportSqlParameters();

    const oDataInPackets: any = {
      ProcedureName: sGbProcedureName,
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
            ? (params: any) => this.formatDisplayDate(params.value)
            : undefined
        };
      });
  }

  handleCsvExport(): void {
    this.oRafaiMimetypeHandlar.exportToCSV(this.aReportDataResult, 'PendingBillSubmissionReport');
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
}