// import { Component, OnInit } from '@angular/core';

// @Component({
//   selector: 'app-billsubmissionregisterreport',
//   templateUrl: './billsubmissionregisterreport.component.html',
//   styleUrls: ['./billsubmissionregisterreport.component.css']
// })
// export class BillsubmissionregisterreportComponent implements OnInit {

//   constructor() { }

//   ngOnInit(): void {
//   }

// }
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
const sGbProcedureName = 'lgt_sp_BillSubmissionReport';

// Combo config ids (must match data-xcombo in the html)
const sBranchCombo = 'SelectAllBranchesForReports';
const sPartyCombo = 'select_Billing_party_For_Report';

@Component({
  selector: 'app-billsubmissionregisterreport',
  templateUrl: './billsubmissionregisterreport.component.html',
  styleUrls: ['./billsubmissionregisterreport.component.css']
})
export class BillsubmissionregisterreportComponent implements OnInit, AfterViewChecked {

  @ViewChildren('iconSelectAllBranches,iconSelectParty', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oReportConfigMetaData: any = { Title: 'Bill Submission Register' };

  // Filters
  sFromDate: string = '';
  sToDate: string = '';
  aSelectedBranches: ObjectReference[] = [];
  aSelectedParties: ObjectReference[] = [];

  // Summary cards
  nSubmissionCount: number = 0;
  nBillCount: number = 0;
  nTotalAmount: number = 0;

  // Grid (register layout: submission header row followed by its bill rows)
  oDefaultColDef: ColDef = {
    resizable: true,
    sortable: false,
    filter: false,
    minWidth: 110
  };
  aColumnDefs: ColDef[] = [];
  aReportDataResult: any[] = [];      // rows shown in the grid
  aPinnedBottomRows: any[] = [];      // grand total

  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  get sTotalAmount(): string {
    return this.formatAmount(this.nTotalAmount);
  }

  // ------------------------------------------------------------------
  // Lifecycle
  // ------------------------------------------------------------------
  ngOnInit(): void {
    oGbThis = this;

    this.oActivatedRoute.queryParams.subscribe(params => {
      this.sGbLegacySessionId = params['LegacySessionId'];
    });

    this.setDefaultDates();
    this.aColumnDefs = this.buildColumnDefs();
    this.getReportResultDataList();      // load data on page open
  }

  ngAfterViewChecked(): void {
    oGbThis = this;

    if (this.nComboSetupStage >= 1) { return; }
    if (!this.aComboDlgControls || this.aComboDlgControls.length < 2) { return; }   // wait for both combos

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
      case sBranchCombo: oGbThis.aSelectedBranches = []; break;
      case sPartyCombo:  oGbThis.aSelectedParties = [];  break;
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
      case sPartyCombo:
        oGbThis.aSelectedParties = oGbThis.mergeRecords(oGbThis.aSelectedParties, aSelectedRecords);
        break;
      default:
        break;
    }
  }

  // ------------------------------------------------------------------
  // UI events
  // ------------------------------------------------------------------
  /** sWhich: 'Branch' | 'Party' */
  removeSelected(sWhich: string, sCode: string): void {
    const fnKeep = (oRecord: ObjectReference) => oRecord.Code !== sCode;
    if (sWhich === 'Branch') {
      this.aSelectedBranches = this.aSelectedBranches.filter(fnKeep);
    } else if (sWhich === 'Party') {
      this.aSelectedParties = this.aSelectedParties.filter(fnKeep);
    }
  }

  onSearchClick(): void {
    this.getReportResultDataList();
  }

  onRefreshClick(): void {
    this.aSelectedBranches = [];
    this.aSelectedParties = [];
    this.setDefaultDates();
    this.getReportResultDataList();
  }

  onExportClick(): void {
    // Export the same register layout that is shown on screen
    const aExportRows: any[] = this.aReportDataResult.map((oRow: any) => ({
      'Bill Sub No': oRow.SubNo,
      'Submission Date': oRow.SubDate,
      'Branch Name': oRow.BranchName,
      'Party Name': oRow.PartyName,
      'Bill No': oRow.BillNo,
      'Bill Date': oRow.BillDate,
      'Amount': oRow.Amount,
      'Sender': oRow.Sender,
      'Receiver': oRow.Receiver,
      'Remark': oRow.Remark
    }));

    if (this.aReportDataResult.length) {
      aExportRows.push({
        'Bill Sub No': 'Grand Total',
        'Submission Date': '',
        'Branch Name': '',
        'Party Name': '',
        'Bill No': '',
        'Bill Date': '',
        'Amount': this.nTotalAmount,
        'Sender': '',
        'Receiver': '',
        'Remark': ''
      });
    }

    this.oRafaiMimetypeHandlar.exportToCSV(aExportRows, 'BillSubmissionRegister');
  }

  // ------------------------------------------------------------------
  // Report
  // ------------------------------------------------------------------
  getReportSqlParameters(): any {
    return {
      sBranchRowIds: this.getCodes(this.aSelectedBranches),
      sPartyRowIds: this.getCodes(this.aSelectedParties),
      FromDate: this.sFromDate,
      ToDate: this.sToDate
    };
  }

  getReportResultDataList(): void {
    if (!this.sFromDate || !this.sToDate) {
      this.oComboDialogService.openConfirmDialog(
        'Error', 'Report Run Status', 'Please select both From Date and To Date', ['ok'], () => { });
      return;
    }
    if (this.sFromDate > this.sToDate) {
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
      if (!oApiResponse || oApiResponse.Result < 0) {
        const sStatusMsg: string = 'Error occured during run report {0} '.replace('{0}', oApiResponse ? oApiResponse.ErrorMsg : '');
        this.oComboDialogService.openConfirmDialog(
          'Error', 'Report Run Status', sStatusMsg, ['ok'], () => { });
        return;
      }

      const aFlatRows: any[] = oApiResponse.oDataOutPackets?.Result1 || [];
      if (aFlatRows.length) {
        console.log('BillSubmission first row from SP:', aFlatRows[0]);   // check Bill_No here if a column looks empty
      }
      this.buildRegisterRows(aFlatRows);
    });
  }

  // ------------------------------------------------------------------
  // Register layout
  // ------------------------------------------------------------------
  /**
   * Flat SP rows (one per bill) -> grid rows:
   *   H = submission header (sub no, date, branch, party, total amount, sender, receiver)
   *   D = bill row (bill no, bill date, amount, remark)
   * A new header starts whenever the submission or the party changes.
   */
  buildRegisterRows(aFlatRows: any[]): void {
    const aGridRows: any[] = [];
    let oHeader: any = null;
    let sCurrentKey: string = '';
    let nGrandTotal: number = 0;
    let nSubmissions: number = 0;
    let nBills: number = 0;

    aFlatRows.forEach((oRow: any) => {
      const sKey: string = String(oRow.Submission_Row_Id) + '|' + String(oRow.Party_Row_Id);

      if (sKey !== sCurrentKey) {
        sCurrentKey = sKey;
        nSubmissions++;
        oHeader = {
          RowType: 'H',
          SubNo: this.getText(oRow.Submission_No),
          SubDate: this.formatDate(oRow.Submission_Date, true),
          BranchName: this.getText(oRow.Branch_Name),
          PartyName: this.getText(oRow.Party_Name),
          BillNo: '',
          BillDate: '',
          Amount: 0,
          Sender: this.getText(oRow.Sender),
          Receiver: this.getText(oRow.Receiver),
          Remark: ''
        };
        aGridRows.push(oHeader);
      }

      // A submission with no bill attached still shows its header
      const sBillNo: string = this.getText(oRow.Bill_No);
      if (sBillNo || oRow.Bill_Date) {
        const nAmount: number = this.toNumber(oRow.Bill_Amount);
        aGridRows.push({
          RowType: 'D',
          SubNo: '',
          SubDate: '',
          BranchName: '',
          PartyName: '',
          BillNo: sBillNo || '-',
          BillDate: this.formatDate(oRow.Bill_Date, false),
          Amount: nAmount,
          Sender: '',
          Receiver: '',
          Remark: this.getText(oRow.Bill_Remark)
        });
        oHeader.Amount += nAmount;
        nGrandTotal += nAmount;
        nBills++;
      }
    });

    this.aReportDataResult = aGridRows;
    this.nSubmissionCount = nSubmissions;
    this.nBillCount = nBills;
    this.nTotalAmount = nGrandTotal;
    this.aPinnedBottomRows = aGridRows.length
      ? [{ RowType: 'T', SubNo: 'Grand Total', SubDate: '', BranchName: '', PartyName: '', BillNo: '',
           BillDate: '', Amount: nGrandTotal, Sender: '', Receiver: '', Remark: '' }]
      : [];
  }

  buildColumnDefs(): ColDef[] {
    return [
      {
        headerName: 'Bill Sub No', field: 'SubNo', minWidth: 130,
        cellClassRules: { 'bsr-sub-cell': (p: any) => p.data && p.data.RowType === 'H' }
      },
      { headerName: 'Submission Date', field: 'SubDate', minWidth: 165 },
      { headerName: 'Branch', field: 'BranchName', minWidth: 100 },
      { headerName: 'Party Name', field: 'PartyName', minWidth: 220, flex: 2, tooltipField: 'PartyName' },
      {
        headerName: 'Bill No', field: 'BillNo', minWidth: 170, tooltipField: 'BillNo',
        valueFormatter: (params: any) => {
          const sValue: string = params.value ? String(params.value) : '';
          return (params.data && params.data.RowType === 'D' && sValue) ? '\u2022  ' + sValue : sValue;
        },
        cellClassRules: { 'bsr-bill-cell': (p: any) => p.data && p.data.RowType === 'D' }
      },
      { headerName: 'Bill Date', field: 'BillDate', minWidth: 110 },
      {
        headerName: 'Amount', field: 'Amount', type: 'numericColumn', minWidth: 120,
        valueFormatter: (params: any) => this.formatAmount(params.value)
      },
      { headerName: 'Sender', field: 'Sender', minWidth: 120 },
      { headerName: 'Receiver', field: 'Receiver', minWidth: 120 },
      { headerName: 'Remark', field: 'Remark', minWidth: 200, flex: 2, tooltipField: 'Remark' }
    ];
  }

  /** Row styling: submission header rows highlighted, grand total row bold */
  getRowClass = (params: any): string => {
    if (!params.data) { return ''; }
    if (params.data.RowType === 'H') { return 'bsr-header-row'; }
    if (params.data.RowType === 'T') { return 'bsr-total-row'; }
    return 'bsr-detail-row';
  };

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  /** Default range: first day of this month -> today */
  setDefaultDates(): void {
    const dToday = new Date();
    const dFirst = new Date(dToday.getFullYear(), dToday.getMonth(), 1);
    this.sFromDate = this.toLocalDateString(dFirst);
    this.sToDate = this.toLocalDateString(dToday);
  }

  /** dd-MM-yyyy, optionally followed by hh:mm AM/PM */
  formatDate(value: any, lWithTime: boolean): string {
    if (!value) { return ''; }

    // Treat the value as local time (a trailing Z would shift it by the time zone)
    const dDate = new Date(String(value).replace(/Z$/, ''));
    if (isNaN(dDate.getTime())) {
      return this.oRafaiOrmWrapper.formatDisplayDate(value);
    }

    const sDay: string = dDate.getDate().toString().padStart(2, '0');
    const sMonth: string = (dDate.getMonth() + 1).toString().padStart(2, '0');
    let sResult: string = `${sDay}-${sMonth}-${dDate.getFullYear()}`;

    if (lWithTime) {
      const nHours: number = dDate.getHours();
      const sHours: string = (nHours % 12 || 12).toString().padStart(2, '0');
      const sMinutes: string = dDate.getMinutes().toString().padStart(2, '0');
      sResult += ` ${sHours}:${sMinutes} ${nHours >= 12 ? 'PM' : 'AM'}`;
    }
    return sResult;
  }

  /** Safe text for any SP value (string, number, null or {Text/Code} object) */
  getText(value: any): string {
    if (value === null || value === undefined) { return ''; }
    if (typeof value === 'object') {
      return String(value.Text ?? value.text ?? value.Value ?? value.value ?? value.Code ?? '').trim();
    }
    return String(value).trim();
  }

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

  formatAmount(value: any): string {
    return this.toNumber(value).toLocaleString('en-IN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  toLocalDateString(dDate: Date): string {
    const sYear: string = dDate.getFullYear().toString();
    const sMonth: string = (dDate.getMonth() + 1).toString().padStart(2, '0');
    const sDay: string = dDate.getDate().toString().padStart(2, '0');
    return `${sYear}-${sMonth}-${sDay}`;
  }
}