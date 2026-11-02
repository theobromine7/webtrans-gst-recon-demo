import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

type DeductionReportMode = 'BILL' | 'RECEIPT';

const sGbComponentId = 'LGT_TOOLS';
const sGbProcedureName = 'lgt_sp_DeductionReport';

@Component({
  selector: 'app-deduction-report',
  templateUrl: './deduction-report.component.html',
  styleUrls: ['./deduction-report.component.css']
})
export class DeductionReportComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  sGbLegacySessionId = '';
  sFromDate = '';
  sToDate = '';
  sReportMode: DeductionReportMode = 'BILL';
  lReportRunOnce = false;
  lReportLoading = false;
  sNoRecordsMsg = '';

  nSummaryCount = 0;
  sSummaryBaseAmount = '0.00';
  sSummaryDeductionAmount = '0.00';

  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 130
  };
  aColumnDefs: ColDef[] = [];
  aReportDataResult: any[] = [];
  oLogisticSessionData: LogisticSessionData;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oLocalStorageService: LocalStorageService
  ) {
    this.oLogisticSessionData = this.oLocalStorageService.getSessionData();
  }

  ngOnInit(): void {
    this.oActivatedRoute.queryParams.subscribe((oParams: any) => {
      this.sGbLegacySessionId = oParams['LegacySessionId'] || '';
    });
    this.setDefaultDates();
    this.buildColumns();
    this.onClickRunReport();
  }

  get sModeDescription(): string {
    return this.sReportMode === 'BILL'
      // ? 'One row per credit invoice, including LR-wise and bill-wise deductions.'
      // : 'One row per receipt and selected bill reference.';
      ?'' : '';
  }

  get sSummaryBaseLabel(): string {
    return this.sReportMode === 'BILL' ? 'Total Bill Amount' : 'Total Received Amount';
  }

  setReportMode(sMode: DeductionReportMode): void {
    if (this.sReportMode === sMode) { return; }
    this.sReportMode = sMode;
    this.aReportDataResult = [];
    this.lReportRunOnce = false;
    this.sNoRecordsMsg = '';
    this.resetSummary();
    this.buildColumns();
    this.onClickRunReport();
  }

  onClickRunReport(): void {
    this.getReportResultDataList();
  }

  onClickExport(): void {
    if (!this.aReportDataResult.length || !this.agGrid || !this.agGrid.api) { return; }
    this.agGrid.api.exportDataAsCsv({
      fileName: 'DeductionReport_' + this.sReportMode + '_' + this.sFromDate + '_' + this.sToDate + '.csv'
    });
  }

  private setDefaultDates(): void {
    const oToday = new Date();
    const oFirstDay = new Date(oToday.getFullYear(), oToday.getMonth(), 1);
    const format = (oDate: Date): string =>
      oDate.getFullYear() + '-' + String(oDate.getMonth() + 1).padStart(2, '0') + '-' +
      String(oDate.getDate()).padStart(2, '0');
    this.sFromDate = format(oFirstDay);
    this.sToDate = format(oToday);
  }

  private buildColumns(): void {
    const aBillColumns: any[] = [
      { headerName: 'Bill No', field: 'BillNo', minWidth: 155 },
      { headerName: 'Bill Date', field: 'BillDate', minWidth: 125, dataType: 'date' },
      { headerName: 'Voucher No', field: 'VoucherNo', minWidth: 145 },
      { headerName: 'Voucher Date', field: 'VoucherDate', minWidth: 125, dataType: 'date' },
      { headerName: 'Billing Party', field: 'BillingParty', minWidth: 250, flex: 1.6 },
      { headerName: 'Total Amount', field: 'TotalAmount', minWidth: 145, dataType: 'amount' },
      { headerName: 'Deduction Amount', field: 'DeductionAmount', minWidth: 155, dataType: 'amount' },
      { headerName: 'Charge Head Breakdown', field: 'ChargeHeadBreakup', minWidth: 270, flex: 1.8 },
      { headerName: 'Remarks', field: 'Remarks', minWidth: 220, flex: 1.3 }
    ];
    const aReceiptColumns: any[] = [
      { headerName: 'Receipt No', field: 'ReceiptNo', minWidth: 155 },
      { headerName: 'Receipt Date', field: 'ReceiptDate', minWidth: 125, dataType: 'date' },
      { headerName: 'Bill No', field: 'BillNo', minWidth: 155 },
      { headerName: 'Voucher No', field: 'VoucherNo', minWidth: 145 },
      { headerName: 'Voucher Date', field: 'VoucherDate', minWidth: 125, dataType: 'date' },
      { headerName: 'Billing Party', field: 'BillingParty', minWidth: 250, flex: 1.5 },
      { headerName: 'Bill Amount', field: 'BillAmount', minWidth: 140, dataType: 'amount' },
      { headerName: 'Total Received Amount', field: 'TotalReceivedAmount', minWidth: 180, dataType: 'amount' },
      { headerName: 'Deduction Amount', field: 'DeductionAmount', minWidth: 155, dataType: 'amount' },
      { headerName: 'Charge Head Breakdown', field: 'ChargeHeadBreakup', minWidth: 270, flex: 1.8 },
      { headerName: 'Remarks', field: 'Remarks', minWidth: 220, flex: 1.3 }
    ];

    this.aColumnDefs = (this.sReportMode === 'BILL' ? aBillColumns : aReceiptColumns)
      .map((oColumn: any) => this.decorateColumn(oColumn));
  }

  private decorateColumn(oColumn: any): ColDef {
    const oResult: any = Object.assign({}, oColumn);
    delete oResult.dataType;
    if (oColumn.dataType === 'date') {
      oResult.valueFormatter = (oParams: any) => this.formatDate(oParams.value);
    }
    if (oColumn.dataType === 'amount') {
      oResult.valueFormatter = (oParams: any) => this.formatAmount(Number(oParams.value));
      oResult.type = 'rightAligned';
      oResult.cellClass = 'deduction-amount-cell';
    }
    return oResult;
  }

  private getReportResultDataList(): void {
    if (!this.validateDateRange()) { return; }

    const sBranchRowId = this.oLogisticSessionData && this.oLogisticSessionData.LoginBranch
      ? this.oLogisticSessionData.LoginBranch.Code : '-1';
    const oDataInPackets: any = {
      ProcedureName: sGbProcedureName,
      Parms: JSON.stringify({
        FromDate: this.sFromDate.trim(),
        ToDate: this.sToDate.trim(),
        ReportMode: this.sReportMode,
        BranchRowId: Number(sBranchRowId) || -1
      }),
      SendSessionData: 'False'
    };

    this.lReportLoading = true;
    this.oRestApiService.getPostApiResponse(sGbComponentId, 'executesp', oDataInPackets, true,
      (oApiResponse: any) => {
        this.lReportLoading = false;
        if (!oApiResponse || Number(oApiResponse.Result) < 0) {
          this.showError('Report Run Status', oApiResponse ? oApiResponse.ErrorMsg : 'No response received.');
          return;
        }

        const oPackets: any = oApiResponse.oDataOutPackets || oApiResponse.ODataOutPackets || {};
        const aRows: any[] = Array.isArray(oPackets.Result1) ? oPackets.Result1 : [];
        this.aReportDataResult = aRows;
        this.lReportRunOnce = true;
        this.sNoRecordsMsg = aRows.length === 0 ? 'No deductions found for the selected filters.' : '';
        this.nSummaryCount = aRows.length;
        const sBaseField = this.sReportMode === 'BILL' ? 'TotalAmount' : 'TotalReceivedAmount';
        this.sSummaryBaseAmount = this.formatAmount(
          aRows.reduce((nTotal: number, oRow: any) => nTotal + (Number(oRow[sBaseField]) || 0), 0));
        this.sSummaryDeductionAmount = this.formatAmount(
          aRows.reduce((nTotal: number, oRow: any) => nTotal + (Number(oRow.DeductionAmount) || 0), 0));
      });
  }

  private validateDateRange(): boolean {
    let sMessage = '';
    if (!this.sFromDate || !this.sToDate) {
      sMessage = 'Please select both From Date and To Date.';
    } else if (this.sFromDate > this.sToDate) {
      sMessage = 'From Date cannot be later than To Date.';
    }
    if (!sMessage) { return true; }
    this.oComboDialogService.openConfirmDialog('Error', 'Report Parameters', sMessage, ['ok'], () => { });
    return false;
  }

  private resetSummary(): void {
    this.nSummaryCount = 0;
    this.sSummaryBaseAmount = '0.00';
    this.sSummaryDeductionAmount = '0.00';
  }

  private formatDate(oValue: any): string {
    const sValue = oValue === null || oValue === undefined ? '' : String(oValue);
    const aMatch = sValue.match(/^(\d{4})-(\d{2})-(\d{2})/);
    return aMatch ? aMatch[3] + '-' + aMatch[2] + '-' + aMatch[1] : sValue;
  }

  private formatAmount(nValue: number): string {
    return isNaN(nValue) ? '' : nValue.toLocaleString('en-IN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  private showError(sTitle: string, sMessage: string): void {
    this.oComboDialogService.openConfirmDialog('Error', sTitle, sMessage || 'Unknown error', ['ok'], () => { });
  }
}
