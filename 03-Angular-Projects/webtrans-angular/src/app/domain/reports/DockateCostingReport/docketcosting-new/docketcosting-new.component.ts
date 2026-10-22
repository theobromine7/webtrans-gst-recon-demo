import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataMode, SearchDataSpec } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData, ObjectReference } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let oGbThis: any = null;

interface VendorCostingSummary {
  vendorCount: number;
  tripCount: number;
  docketCount: number;
  totalVendorCost: number;
  totalRevenueAmount: number;
  profitMargin: number;
  profitPercent: number;
}

@Component({
  selector: 'app-docketcosting-new',
  templateUrl: './docketcosting-new.component.html',
  styleUrls: ['./docketcosting-new.component.css']
})
export class DocketcostingNewComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('Vendor', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  nComboSetupStage: number = 0;

  FromDate: string = '';
  ToDate: string = '';
  VVendor: ObjectReference = { Code: '-1', Text: '' };

  rowData: any[] = [];
  summary: VendorCostingSummary = this.getEmptySummary();

  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    menuTabs: ['filterMenuTab', 'generalMenuTab']
  };

  columnDefs: ColDef[] = [];
  rowClassRules = {
    'vendor-start-row': (params: any) => !!params.data?.IsVendorStart,
    'vendor-continuation-row': (params: any) => !params.data?.IsVendorStart
  };

  constructor(
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService
  ) { }

  ngOnInit(): void {
    oGbThis = this;

    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 6);

    this.FromDate = sevenDaysAgo.toISOString().slice(0, 10);
    this.ToDate = today.toISOString().slice(0, 10);
    this.setupColumns();
    this.getVendorCostingReportData();
  }

  ngAfterViewChecked(): void {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack
      );
    }
  }

  comboDialogSetupDoneCallBack(): void {
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sComboTargetId: string = 'Dummy';
    if (aSelectedRecords.length === 0) {
      sSearchDataConfigId = 'ignore processing';
    }

    switch (sSearchDataConfigId) {
      case 'SelectCommonVehicleVendor':
        oGbThis.VVendor.Code = aSelectedRecords[0].Code;
        oGbThis.VVendor.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Vendor';
        break;
      default:
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    const oPageFkFieldsKeys: any = {};
    const oEmptyFk: ObjectReference = { Code: '-1', Text: '' };

    switch (sSearchDataConfigId) {
      case 'SelectCommonVehicleVendor':
        oGbThis.VVendor = oEmptyFk;
        sFieldName = 'Vendor';
        break;
      default:
    }

    return oPageFkFieldsKeys;
  }

  onSearchEntries(oEvent: any): void {
    this.getVendorCostingReportData();
  }

  clearFilters(): void {
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 6);

    this.FromDate = sevenDaysAgo.toISOString().slice(0, 10);
    this.ToDate = today.toISOString().slice(0, 10);
    this.VVendor = { Code: '-1', Text: '' };
    this.getVendorCostingReportData();
  }

  get reportPeriodLabel(): string {
    if (this.FromDate && this.ToDate) {
      return `${this.FromDate} to ${this.ToDate}`;
    }

    if (this.FromDate) {
      return `From ${this.FromDate}`;
    }

    if (this.ToDate) {
      return `Up to ${this.ToDate}`;
    }

    return 'All dates';
  }

  getVendorCostingReportData(): void {
    const oInputParms: any = {
      LoginBranch: this.oLogisticSessionData.LoginBranch.Code,
      FromDate: this.FromDate,
      ToDate: this.ToDate,
      Vendor: this.VVendor.Code || '-1'
    };

    const oDataInPackets = {
      ProcedureName: 'lgt_sp_getVendor_costingData',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        const result = oApiResponse.oDataOutPackets.Result1 || [];
        this.rowData = this.prepareGridData(result);
      }
    );
  }

  prepareGridData(data: any[]): any[] {
    const groups = new Map<string, any[]>();
    const finalRows: any[] = [];
    const docketNos = new Set<string>();

    this.summary = this.getEmptySummary();

    data.forEach(row => {
      const vendorKey = String(row.VendorId || row.Vendor || '');
      if (!groups.has(vendorKey)) {
        groups.set(vendorKey, []);
      }
      groups.get(vendorKey).push(row);

      this.summary.tripCount++;
      this.summary.totalVendorCost += this.toNumber(row.TripCost);
      this.summary.totalRevenueAmount += this.toNumber(row.RevenueAmount);

      String(row.Dockets || '').split(',').forEach((docketNo: string) => {
        const trimmedDocketNo = docketNo.trim();
        if (trimmedDocketNo) {
          docketNos.add(trimmedDocketNo);
        }
      });
    });

    this.summary.vendorCount = groups.size;
    this.summary.docketCount = docketNos.size;
    this.summary.totalVendorCost = this.roundAmount(this.summary.totalVendorCost);
    this.summary.totalRevenueAmount = this.roundAmount(this.summary.totalRevenueAmount);
    this.summary.profitMargin = this.roundAmount(this.summary.totalRevenueAmount - this.summary.totalVendorCost);
    this.summary.profitPercent = this.getProfitPercent(this.summary.profitMargin, this.summary.totalRevenueAmount, this.summary.totalVendorCost);

    groups.forEach(vendorRows => {
      const vendorTotalCost = this.roundAmount(vendorRows.reduce((sum, row) => sum + this.toNumber(row.TripCost), 0));
      const vendorTotalRevenue = this.roundAmount(vendorRows.reduce((sum, row) => sum + this.toNumber(row.RevenueAmount), 0));
      const vendorProfitMargin = this.roundAmount(vendorTotalRevenue - vendorTotalCost);
      const vendorProfitPercent = this.getProfitPercent(vendorProfitMargin, vendorTotalRevenue, vendorTotalCost);

      vendorRows.forEach((row, index) => {
        const isFirstVendorRow = index === 0;
        finalRows.push({
          IsVendorStart: isFirstVendorRow,
          Vendor: isFirstVendorRow ? row.Vendor : '',
          Trip: row.Trip,
          TripDate: row.TripDate,
          TripCost: this.roundAmount(row.TripCost),
          Dockets: row.Dockets,
          RevenueAmount: this.roundAmount(row.RevenueAmount),
          TotalVendorCost: isFirstVendorRow ? vendorTotalCost : '',
          TotalRevenueAmount: isFirstVendorRow ? vendorTotalRevenue : '',
          ProfitMargin: isFirstVendorRow ? vendorProfitMargin : '',
          ProfitPercent: isFirstVendorRow ? vendorProfitPercent : ''
        });
      });
    });

    return finalRows;
  }

  setupColumns(): void {
    this.columnDefs = [
      {
        field: 'Vendor',
        headerName: 'Vendor',
        width: 260,
        minWidth: 230,
        pinned: 'left',
        cellClass: 'vendor-name-cell',
        tooltipField: 'Vendor'
      },
      { field: 'Trip', headerName: 'Trip', width: 145, minWidth: 130, cellClass: 'trip-number-cell' },
      { field: 'TripDate', headerName: 'Trip Date', width: 125, minWidth: 115 },
      {
        field: 'TripCost',
        headerName: 'Trip Cost',
        width: 135,
        minWidth: 125,
        type: 'rightAligned',
        cellClass: 'amount-cell',
        valueFormatter: this.amountFormatter
      },
      {
        field: 'Dockets',
        headerName: 'Dockets',
        width: 320,
        minWidth: 260,
        tooltipField: 'Dockets',
        cellClass: 'dockets-cell'
      },
      {
        field: 'RevenueAmount',
        headerName: 'Revenue Amount',
        width: 160,
        minWidth: 145,
        type: 'rightAligned',
        cellClass: 'amount-cell',
        valueFormatter: this.amountFormatter
      },
      {
        field: 'TotalVendorCost',
        headerName: 'Total Vendor Cost',
        width: 175,
        minWidth: 160,
        type: 'rightAligned',
        headerClass: 'vendor-total-header',
        cellClass: params => params.value === '' ? 'vendor-total-cell empty-total-cell' : 'vendor-total-cell active-total-cell',
        valueFormatter: this.amountFormatter
      },
      {
        field: 'TotalRevenueAmount',
        headerName: 'Total Revenue Amount',
        width: 190,
        minWidth: 175,
        type: 'rightAligned',
        headerClass: 'vendor-total-header',
        cellClass: params => params.value === '' ? 'vendor-total-cell empty-total-cell' : 'vendor-total-cell active-total-cell',
        valueFormatter: this.amountFormatter
      },
      {
        field: 'ProfitMargin',
        headerName: 'Profit Margin',
        width: 155,
        minWidth: 145,
        type: 'rightAligned',
        headerClass: 'profit-margin-header',
        cellClass: params => params.value === '' ? 'profit-margin-cell empty-total-cell' : 'profit-margin-cell active-total-cell',
        valueFormatter: this.amountFormatter,
        cellStyle: params => {
          if (params.value === '' || params.value === null || params.value === undefined) {
            return null;
          }
          return { color: this.toNumber(params.value) >= 0 ? 'green' : 'red', fontWeight: '600' };
        }
      },
      {
        field: 'ProfitPercent',
        headerName: 'Profit (%)',
        width: 130,
        minWidth: 120,
        type: 'rightAligned',
        headerClass: 'profit-margin-header',
        cellClass: params => params.value === '' ? 'profit-margin-cell empty-total-cell' : 'profit-margin-cell active-total-cell',
        valueFormatter: this.percentFormatter,
        cellStyle: params => {
          if (params.value === '' || params.value === null || params.value === undefined) {
            return null;
          }

          const value = this.toNumber(params.value);
          if (value < 0) {
            return { color: 'red', fontWeight: '600' };
          }
          if (value > 0) {
            return { color: 'green', fontWeight: '600' };
          }
          return { color: 'white', fontWeight: '600' };
        }
      }
    ];
  }

  handleExportList(): void {
    this.agGrid.api.exportDataAsCsv({
      fileName: 'Vendor_Costing_Report.csv',
      allColumns: true,
      onlySelected: false
    });
  }

  private amountFormatter(params: any): string {
    if (params.value === '' || params.value === null || params.value === undefined) {
      return '';
    }
    return Number(params.value).toFixed(2);
  }

  private percentFormatter(params: any): string {
    if (params.value === '' || params.value === null || params.value === undefined) {
      return '';
    }
    return Number(params.value).toFixed(2) + '%';
  }

  private getEmptySummary(): VendorCostingSummary {
    return {
      vendorCount: 0,
      tripCount: 0,
      docketCount: 0,
      totalVendorCost: 0,
      totalRevenueAmount: 0,
      profitMargin: 0,
      profitPercent: 0
    };
  }

  private toNumber(value: any): number {
    const amount = Number(value || 0);
    return isNaN(amount) ? 0 : amount;
  }

  private roundAmount(value: any): number {
    return Number(this.toNumber(value).toFixed(2));
  }

  private getProfitPercent(profitMargin: number, revenueAmount: number, vendorCost: number): number {
    const baseAmount = revenueAmount || vendorCost;
    if (!baseAmount) {
      return 0;
    }

    return Number(((profitMargin / baseAmount) * 100).toFixed(2));
  }
}
