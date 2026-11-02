import { Component, OnInit, ViewChild } from '@angular/core';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef, GridApi, GridReadyEvent } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';

interface DieselReportRow {
  VehicleNo: string;
  FuelDate: unknown;
  ReceiptNo: string | number;
  DocumentNo: string | number;
  DocumentType: string;
  DieselFilled: string | number;
  Rate: string | number;
  TotalAmount: string | number;
  VendorName: string;
  PetrolPumpName: string;
}

interface DieselReportOption {
  rowId: string;
  name: string;
}

@Component({
  selector: 'app-diesel-report',
  templateUrl: './diesel-report.component.html',
  styleUrls: ['./diesel-report.component.css']
})
export class DieselReportComponent implements OnInit {

  constructor(
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService
  ) { }

  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  gridApi: GridApi | null = null;
  nPageSize = 200;
  sFromDate = '';
  sToDate = '';
  sVehicleRowId = '';
  lReportRunOnce = false;
  lIsLoading = false;
  sNoRecordsMsg = '';
  aVehicleOptions: DieselReportOption[] = [];
  aReportDataResult: DieselReportRow[] = [];

  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 130
  };

  aColumnDefs: ColDef[] = [
    { headerName: 'Vehicle No', field: 'VehicleNo', minWidth: 150 },
    {
      headerName: 'Date',
      field: 'FuelDate',
      minWidth: 125,
      valueFormatter: params => this.formatDate(params.value)
    },
    { headerName: 'Receipt No', field: 'ReceiptNo', minWidth: 130 },
    { headerName: 'Document No', field: 'DocumentNo', minWidth: 140 },
    { headerName: 'Document Type', field: 'DocumentType', minWidth: 145 },
    { headerName: 'Diesel Filled', field: 'DieselFilled', type: 'numericColumn', minWidth: 140 },
    { headerName: 'Rate', field: 'Rate', type: 'numericColumn', minWidth: 110 },
    { headerName: 'Total Amount', field: 'TotalAmount', type: 'numericColumn', minWidth: 145 },
    { headerName: 'Vendor Name', field: 'VendorName', minWidth: 180 },
    { headerName: 'Petrol Pump Name', field: 'PetrolPumpName', minWidth: 200 }
  ];

  ngOnInit(): void {
    this.setDefaultDates();
    this.getDieselReportPageData();
  }

  onGridReady(params: GridReadyEvent): void {
    this.gridApi = params.api;
  }

  getDieselReportPageData(): void {
    this.aReportDataResult = [];
    this.lReportRunOnce = false;
    this.sNoRecordsMsg = '';
    if (!this.validateDateRange()) {
      return;
    }

    this.lIsLoading = true;
    const oDataInPackets = {
      ProcedureName: 'lgt_sp_DieselReport',
      Parms: JSON.stringify({
        sFromDate: this.sFromDate.trim(),
        sToDate: this.sToDate.trim(),
        sVehicleRowId: this.sVehicleRowId
      }),
      SendSessionData: 'False'
    };

    this.oRestApiService.getPostApiResponse2(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      this.oRestApiService
    ).subscribe({
      next: (oApiResponse: any) => this.handleReportResponse(oApiResponse),
      error: (oError: unknown) => {
        this.lIsLoading = false;
        this.aVehicleOptions = [];
        this.lReportRunOnce = true;
        this.sNoRecordsMsg = 'Unable to load the Diesel Report. Please try again.';
        console.error('Diesel report request failed.', oError);
      }
    });
  }

  resetFilters(): void {
    this.setDefaultDates();
    this.sVehicleRowId = '';
    this.getDieselReportPageData();
  }

  handleExportList(): void {
    if (!this.lReportRunOnce || this.aReportDataResult.length === 0) {
      this.showError('CSV Export Status', 'Run the report and load data before exporting.');
      return;
    }
    this.gridApi?.exportDataAsCsv({ fileName: 'DieselReport.csv' });
  }

  private handleReportResponse(oApiResponse: any): void {
    this.lIsLoading = false;
    if (!oApiResponse || oApiResponse.Result !== 1) {
      this.aVehicleOptions = [];
      this.lReportRunOnce = true;
      this.sNoRecordsMsg = oApiResponse?.ErrorMsg || 'The report API did not return a successful response.';
      this.showError('Report Run Status', this.sNoRecordsMsg);
      return;
    }

    const oOutPackets = oApiResponse.oDataOutPackets
      || oApiResponse.OdataOutPackets
      || oApiResponse.ODataOutPackets
      || {};
    if (!Array.isArray(oOutPackets.Result1)
      || !Array.isArray(oOutPackets.Result2)) {
      this.aVehicleOptions = [];
      this.lReportRunOnce = true;
      this.sNoRecordsMsg = 'The report API response did not contain the expected report and filter data.';
      this.showError('Report Run Status', this.sNoRecordsMsg);
      console.error('Diesel report response must contain Result1 and Result2 arrays.');
      return;
    }

    this.aReportDataResult = oOutPackets.Result1.map((oRow: any) => ({
      VehicleNo: this.toTextValue(oRow?.VehicleNo),
      FuelDate: oRow?.FuelDate ?? '',
      ReceiptNo: this.toDisplayValue(oRow?.ReceiptNo),
      DocumentNo: this.toDisplayValue(oRow?.DocumentNo),
      DocumentType: this.toTextValue(oRow?.DocumentType),
      DieselFilled: this.toDisplayValue(oRow?.DieselFilled),
      Rate: this.toDisplayValue(oRow?.Rate),
      TotalAmount: this.toDisplayValue(oRow?.TotalAmount),
      VendorName: this.toTextValue(oRow?.VendorName),
      PetrolPumpName: this.toTextValue(oRow?.PetrolPumpName)
    }));
    this.aVehicleOptions = this.mapOptions(oOutPackets.Result2, 'VehicleRowId', 'VehicleNo');
    this.lReportRunOnce = true;
    this.sNoRecordsMsg = this.aReportDataResult.length === 0
      ? 'No records found for the selected parameters.'
      : '';
    this.gridApi?.paginationGoToFirstPage();
  }

  private mapOptions(aRows: any[], sIdField: string, sNameField: string): DieselReportOption[] {
    return aRows
      .filter(oRow => oRow?.[sIdField] !== null && oRow?.[sIdField] !== undefined && oRow?.[sNameField])
      .map(oRow => ({
        rowId: String(oRow[sIdField]),
        name: String(oRow[sNameField])
      }));
  }

  private setDefaultDates(): void {
    const dToday = new Date();
    const dMonthBack = new Date(dToday);
    const nDay = dToday.getDate();
    dMonthBack.setDate(1);
    dMonthBack.setMonth(dToday.getMonth() - 1);
    dMonthBack.setDate(Math.min(nDay, new Date(dMonthBack.getFullYear(), dMonthBack.getMonth() + 1, 0).getDate()));
    this.sToDate = this.toDateInputValue(dToday);
    this.sFromDate = this.toDateInputValue(dMonthBack);
  }

  private toDateInputValue(dDate: Date): string {
    const sMonth = String(dDate.getMonth() + 1).padStart(2, '0');
    const sDay = String(dDate.getDate()).padStart(2, '0');
    return `${dDate.getFullYear()}-${sMonth}-${sDay}`;
  }

  private validateDateRange(): boolean {
    let sMessage = '';
    if (!this.sFromDate || !this.sToDate) {
      sMessage = 'Please select both From Date and To Date.';
    } else if (this.sFromDate > this.sToDate) {
      sMessage = 'From Date cannot be later than To Date.';
    }

    if (sMessage) {
      this.lReportRunOnce = true;
      this.sNoRecordsMsg = sMessage;
      this.showError('Report Parameters', sMessage);
      return false;
    }
    return true;
  }

  private toDisplayValue(oValue: unknown): string | number {
    return typeof oValue === 'string' || typeof oValue === 'number' ? oValue : '';
  }

  private toTextValue(oValue: unknown): string {
    return typeof oValue === 'string' || typeof oValue === 'number' ? String(oValue) : '';
  }

  private formatDate(oValue: unknown): string {
    if (!oValue) {
      return '';
    }
    const dDate = oValue instanceof Date ? oValue : new Date(String(oValue));
    if (Number.isNaN(dDate.getTime())) {
      return String(oValue);
    }
    const sDay = String(dDate.getUTCDate()).padStart(2, '0');
    const sMonth = String(dDate.getUTCMonth() + 1).padStart(2, '0');
    return `${sDay}-${sMonth}-${dDate.getUTCFullYear()}`;
  }

  private showError(sTitle: string, sMessage: string): void {
    this.oComboDialogService.openConfirmDialog(
      'Error',
      sTitle,
      sMessage || 'An unexpected error occurred.',
      ['ok'],
      () => {}
    );
  }
}
