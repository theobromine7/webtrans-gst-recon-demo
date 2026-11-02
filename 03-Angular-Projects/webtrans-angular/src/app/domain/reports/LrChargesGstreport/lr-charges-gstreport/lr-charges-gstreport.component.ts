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

// Combo dialog callbacks lose "this", so a module level reference is used
let oGbThis: any = null;

const sGbToolsComponentId = 'LGT_TOOLS';
const sGbProcedureName = 'LGT_SP_LrChargesGstReport';

// Combo config ids (must match data-xcombo in the html)
const sBranchCombo = 'SelectAllBranchesForReports';
const sConsignorCombo = 'selectparty_consignor_multi';
const sConsigneeCombo = 'selectparty_consignee_multi';

@Component({
  selector: 'app-lr-charges-gstreport',
  templateUrl: './lr-charges-gstreport.component.html',
  styleUrls: ['./lr-charges-gstreport.component.css']
})
export class LrChargesGstreportComponent implements OnInit, AfterViewChecked {

  @ViewChildren('iconSelectAllBranches,iconSelectConsignor,iconSelectConsignee', { read: ElementRef })
  aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oReportConfigMetaData: any = { Title: 'LR Charges GST Report' };

  // Filters
  sFromDate: string = '';
  sToDate: string = '';
  aSelectedBranches: ObjectReference[] = [];
  aSelectedConsignors: ObjectReference[] = [];
  aSelectedConsignees: ObjectReference[] = [];

  // Grid
  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 110
  };
  aColumnDefs: ColDef[] = [];
  aReportDataResult: any[] = [];
  aPinnedBottomRows: any[] = [];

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

    const dToday = new Date();
    const dFrom = new Date();
    dFrom.setDate(dToday.getDate() - 7);
    this.sToDate = this.toLocalDateString(dToday);
    this.sFromDate = this.toLocalDateString(dFrom);

    this.aColumnDefs = this.buildColumnDefs();
    this.getReportResultDataList();
  }

  ngAfterViewChecked(): void {
    oGbThis = this;

    if (this.nComboSetupStage >= 1) { return; }
    if (!this.aComboDlgControls || this.aComboDlgControls.length < 3) { return; }   // wait for all 3 combos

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
      this.nComboSetupStage = 0;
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
    switch (sSearchDataConfigId) {
      case sBranchCombo:    oGbThis.aSelectedBranches = [];    break;
      case sConsignorCombo: oGbThis.aSelectedConsignors = [];  break;
      case sConsigneeCombo: oGbThis.aSelectedConsignees = [];  break;
      default: break;
    }
    return {};
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode, sCoreElementId: string): void {

    if (!aSelectedRecords || aSelectedRecords.length < 1) { return; }

    switch (sSearchDataConfigId) {
      case sBranchCombo:
        oGbThis.aSelectedBranches = oGbThis.mergeRecords(oGbThis.aSelectedBranches, aSelectedRecords);
        break;
      case sConsignorCombo:
        oGbThis.aSelectedConsignors = oGbThis.mergeRecords(oGbThis.aSelectedConsignors, aSelectedRecords);
        break;
      case sConsigneeCombo:
        oGbThis.aSelectedConsignees = oGbThis.mergeRecords(oGbThis.aSelectedConsignees, aSelectedRecords);
        break;
      default:
        break;
    }
  }

  // ------------------------------------------------------------------
  // UI events
  // ------------------------------------------------------------------
  /** sWhich: 'Branch' | 'Consignor' | 'Consignee' */
  removeSelected(sWhich: string, sCode: string): void {
    const fnKeep = (oRecord: ObjectReference) => oRecord.Code !== sCode;

    if (sWhich === 'Branch') {
      this.aSelectedBranches = this.aSelectedBranches.filter(fnKeep);
    } else if (sWhich === 'Consignor') {
      this.aSelectedConsignors = this.aSelectedConsignors.filter(fnKeep);
    } else if (sWhich === 'Consignee') {
      this.aSelectedConsignees = this.aSelectedConsignees.filter(fnKeep);
    }
  }

  // Separate handlers: search must never trigger the export
  onSearchClick(): void {
    this.getReportResultDataList();
  }

  onExportClick(): void {
    this.handleCsvExport();
  }

  onClearClick(): void {
    this.aSelectedBranches = [];
    this.aSelectedConsignors = [];
    this.aSelectedConsignees = [];
  }

  // ------------------------------------------------------------------
  // Report
  // ------------------------------------------------------------------
  getReportSqlParameters(): any {
    // Empty string = no filter on that field (all records)
    return {
      frombranchId: this.getCodes(this.aSelectedBranches),
      consignorId: this.getCodes(this.aSelectedConsignors),
      consigneeId: this.getCodes(this.aSelectedConsignees),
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

    const oDataInPackets: any = {
      ProcedureName: sGbProcedureName,
      Parms: JSON.stringify(this.getReportSqlParameters()),
      SendSessionData: 'true'
    };

    this.oRestApiService.getPostApiResponse(sGbToolsComponentId, 'executesp', oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result < 0) {
        const sStatusMsg: string = 'Error occured during run report {0} '.replace('{0}', oApiResponse.ErrorMsg);
        this.oComboDialogService.openConfirmDialog(
          'Error', 'Report Run Status', sStatusMsg, ['ok'], () => { });
        return;
      }

      const aLocalResult: any[] = oApiResponse.oDataOutPackets?.Result1 || [];
      this.aReportDataResult = aLocalResult;
      this.aPinnedBottomRows = aLocalResult.length ? [this.buildTotalRow(aLocalResult)] : [];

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

  // ------------------------------------------------------------------
  // Grid
  // ------------------------------------------------------------------
  buildColumnDefs(): ColDef[] {
    const oNumber = (sHeader: string, sField: string, nDecimals: number): ColDef => ({
      headerName: sHeader,
      field: sField,
      type: 'numericColumn',
      filter: 'agNumberColumnFilter',
      valueFormatter: (params: any) => this.formatNumber(params.value, nDecimals)
    });

    return [
      { headerName: 'LR No', field: 'LR_No', pinned: 'left', minWidth: 130 },
      { headerName: 'LR Date', field: 'LR_Date', valueFormatter: (params: any) => this.formatDate(params.value) },
      { headerName: 'From Branch', field: 'From_Branch' },
      { headerName: 'To City', field: 'To_City' },
      { headerName: 'Consignor', field: 'Consignor', minWidth: 200 },
      { headerName: 'Consignee', field: 'Consignee', minWidth: 200 },
      oNumber('Qty', 'Qty', 0),
      oNumber('Weight', 'Weight', 2),
      oNumber('Freight', 'Freight', 2),
      oNumber('CGST', 'CGST', 2),
      oNumber('SGST', 'SGST', 2),
      oNumber('IGST', 'IGST', 2),
      oNumber('UGST', 'UGST', 2),
      oNumber('Grand Total', 'Grand_Total', 2)
    ];
  }

  buildTotalRow(aRows: any[]): any {
    const aSumFields: string[] = ['Qty', 'Weight', 'Freight', 'CGST', 'SGST', 'IGST', 'UGST', 'Grand_Total'];
    const oTotal: any = { LR_No: 'Total' };
    aSumFields.forEach((sField: string) => {
      oTotal[sField] = aRows.reduce((nSum: number, oRow: any) => nSum + this.toNumber(oRow[sField]), 0);
    });
    return oTotal;
  }

  handleCsvExport(): void {
    this.oRafaiMimetypeHandlar.exportToCSV(this.aReportDataResult, 'LrChargesGstReport');
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  mergeRecords(aExisting: ObjectReference[], aNew: ObjectReference[]): ObjectReference[] {
    const aMerged: ObjectReference[] = [...(aExisting || [])];
    aNew.forEach((oRecord: ObjectReference) => {
      if (!aMerged.some((oItem: ObjectReference) => oItem.Code === oRecord.Code)) {
        aMerged.push(oRecord);
      }
    });
    return aMerged;
  }

  getCodes(aRecords: ObjectReference[]): string {
    return (aRecords || []).map((oRecord: ObjectReference) => oRecord.Code).join(',');
  }

  toNumber(value: any): number {
    if (value === null || value === undefined || value === '') { return 0; }
    if (typeof value === 'object') {
      return Number(value.value ?? value.Value ?? value.Code ?? 0) || 0;
    }
    return Number(value) || 0;
  }

  formatNumber(value: any, nDecimals: number): string {
    return this.toNumber(value).toLocaleString('en-IN', {
      minimumFractionDigits: nDecimals,
      maximumFractionDigits: nDecimals
    });
  }

  formatDate(dDate: any): string {
    if (!dDate) { return ''; }
    return this.oRafaiOrmWrapper.formatDisplayDate(dDate);
  }

  toLocalDateString(dDate: Date): string {
    const sYear: string = dDate.getFullYear().toString();
    const sMonth: string = (dDate.getMonth() + 1).toString().padStart(2, '0');
    const sDay: string = dDate.getDate().toString().padStart(2, '0');
    return `${sYear}-${sMonth}-${sDay}`;
  }
}