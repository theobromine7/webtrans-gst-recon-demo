import { AfterViewChecked, Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataMode, SearchDataSpec } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';

interface RtoVehicleOption {
  Code: string;
  Text: string;
}

@Component({
  selector: 'app-rtochallencomponent',
  templateUrl: './rtochallencomponent.component.html',
  styleUrls: ['./rtochallencomponent.component.css']
})
export class RtochallencomponentComponent implements OnInit, AfterViewChecked {
  @ViewChildren('vehicleCombo', { read: ElementRef }) comboControls!: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  selectedVehicles: RtoVehicleOption[] = [];
  fromDate = '';
  toDate = '';
  selectedStatus = '';
  searchText = '';
  comboSetupStage = 0;
  isLoading = false;
  errorMessage = '';
  showMapModal = false;
  showDetailModal = false;
  selectedChallan: any = null;
  mapUrl: SafeResourceUrl | null = null;
  mapSearchUrl = '';

  summary = {
    totalChallans: 0,
    totalAmount: 0,
    paidAmount: 0,
    pendingAmount: 0,
    pendingCount: 0,
    paidCount: 0,
    vehicleCount: 0
  };

  defaultColDef: ColDef = {
    sortable: true,
    filter: true,
    floatingFilter: true,
    resizable: true,
    minWidth: 125
  };

  constructor(
    private restApiService: RestApiService,
    private comboDialogService: ComboDialogService,
    private renderer: Renderer2,
    private ormWrapper: RafaiOrmWrapper,
    public mimetypeHandler: RafaiMimetypeHandlar,
    private sanitizer: DomSanitizer
  ) { }

  ngOnInit(): void {
    const today = new Date();
    const monthStart = new Date(today.getFullYear(), today.getMonth(), 1);
    this.fromDate = this.toInputDate(monthStart);
    this.toDate = this.toInputDate(today);
    this.loadReport();
  }

  ngAfterViewChecked(): void {
    if (this.comboSetupStage === 0 && this.comboControls && this.comboControls.length > 0) {
      this.comboSetupStage = 1;
      this.comboDialogService.subscribeComboDialogs(
        this.comboControls,
        this.comboDialogFilterCallBack.bind(this),
        this.comboDialogCloseCallBack.bind(this),
        this.renderer,
        this.comboDialogSetupDoneCallBack.bind(this),
        null
      );
    }
  }

  comboDialogSetupDoneCallBack(): void {
    this.comboSetupStage = 2;
  }

  comboDialogFilterCallBack(searchSpec: SearchDataSpec): SearchDataSpec {
    return searchSpec;
  }

  comboDialogCloseCallBack(
    configId: string,
    button: string,
    selectedRecords: RtoVehicleOption[],
    searchMode: SearchDataMode
  ): void {
    if (configId === 'SelectOwnVehiclesForRtoChallan' && selectedRecords && selectedRecords.length > 0) {
      this.selectedVehicles = selectedRecords;
    }
  }

  loadReport(): void {
    if (this.fromDate && this.toDate && this.fromDate > this.toDate) {
      this.errorMessage = 'From date cannot be later than To date.';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    const inputParms = {
      sFromDate: this.fromDate || null,
      sToDate: this.toDate || null,
      sVehicleRowIds: this.selectedVehicles.length
        ? this.selectedVehicles.map(vehicle => vehicle.Code).join(',')
        : '-1',
      sStatus: this.selectedStatus || null,
      sSearchText: this.searchText ? this.searchText.trim() : null
    };

    const dataInPackets = {
      ProcedureName: 'lgt_sp_rto_challan_report',
      Parms: JSON.stringify(inputParms),
      SendSessionData: 'false'
    };

    this.restApiService.getPostApiResponse('LGT_TOOLS', 'executesp', dataInPackets, true, (response: any) => {
      this.isLoading = false;

      if (!response || response.Result < 0) {
        this.rowData = [];
        this.columnDefs = [];
        this.updateSummary();
        this.errorMessage = response && response.ErrorMsg
          ? response.ErrorMsg
          : 'Unable to load the RTO challan report.';
        return;
      }

      this.rowData = (response.oDataOutPackets && response.oDataOutPackets.Result1) || [];
      this.buildColumns();
      this.updateSummary();

      setTimeout(() => {
        if (!this.agGrid || !this.agGrid.columnApi) { return; }
        const columnIds = (this.agGrid.columnApi.getAllColumns() || []).map(column => column.getColId());
        this.agGrid.columnApi.autoSizeColumns(columnIds, false);
      }, 100);
    });
  }

  clearFilters(): void {
    const today = new Date();
    this.fromDate = this.toInputDate(new Date(today.getFullYear(), today.getMonth(), 1));
    this.toDate = this.toInputDate(today);
    this.selectedVehicles = [];
    this.selectedStatus = '';
    this.searchText = '';
    this.loadReport();
  }

  removeVehicle(code: string): void {
    this.selectedVehicles = this.selectedVehicles.filter(vehicle => String(vehicle.Code) !== String(code));
  }

  exportReport(): void {
    if (this.rowData.length > 0) {
      this.mimetypeHandler.exportToCSV(this.rowData, 'RTOChallanReport');
    }
  }

  private buildColumns(): void {
    if (this.rowData.length === 0) {
      this.columnDefs = [];
      return;
    }

    const dateFields = ['ChallanDate', 'PaymentDate', 'CreatedOn', 'UpdatedOn'];
    const moneyFields = ['ChallanAmount'];

    const hiddenFields = ['RowId', 'MapCoordinates'];
    const dataColumns = Object.keys(this.rowData[0])
      .filter(field => hiddenFields.indexOf(field) < 0)
      .map(field => {
      const definition: ColDef = {
        headerName: this.formatHeader(field),
        field,
        valueFormatter: params => this.formatCellValue(params.value)
      };

      if (dateFields.indexOf(field) >= 0) {
        definition.valueFormatter = params => params.value
          ? this.ormWrapper.formatDisplayDate(params.value)
          : '';
      }

      if (moneyFields.indexOf(field) >= 0) {
        definition.type = 'numericColumn';
        definition.valueFormatter = params => this.formatAmount(params.value);
        definition.cellClass = 'rto-amount-cell';
      }

      if (field === 'Status') {
        definition.cellClassRules = {
          'rto-status-paid': params => this.isPaidStatus(params.value),
          'rto-status-pending': params => !this.isPaidStatus(params.value)
        };
      }

      if (field === 'ChallanLocation' || field === 'ViolationDetails' || field === 'Remark') {
        definition.minWidth = 240;
        definition.tooltipField = field;
      }

      return definition;
    });

    this.columnDefs = [
      {
        headerName: 'Actions',
        colId: 'Actions',
        pinned: 'left',
        lockPosition: true,
        sortable: false,
        filter: false,
        floatingFilter: false,
        width: 92,
        minWidth: 92,
        maxWidth: 92,
        suppressSizeToFit: true,
        cellRenderer: (params: any) => {
          const hasMap = !!(this.formatCellValue(params.data.MapCoordinates) || this.formatCellValue(params.data.ChallanLocation));
          return `<div class="rto-row-actions">
            <button type="button" data-action="map" class="rto-grid-action map-action" title="Open challan location" ${hasMap ? '' : 'disabled'}>
              <i class="fa fa-map-marker"></i>
            </button>
            <button type="button" data-action="details" class="rto-grid-action detail-action" title="View challan details">
              <i class="fa fa-eye"></i>
            </button>
          </div>`;
        },
        onCellClicked: event => this.handleActionClick(event)
      },
      ...dataColumns
    ];
  }

  private handleActionClick(event: any): void {
    const target = event.event && event.event.target as HTMLElement;
    const button = target && target.closest ? target.closest('button[data-action]') as HTMLElement : null;
    if (!button || button.hasAttribute('disabled')) { return; }

    if (button.getAttribute('data-action') === 'map') {
      this.openMap(event.data);
    } else if (button.getAttribute('data-action') === 'details') {
      this.openDetails(event.data);
    }
  }

  openMap(row: any): void {
    const coordinates = this.formatCellValue(row.MapCoordinates).trim();
    const location = this.formatCellValue(row.ChallanLocation).trim();
    const query = coordinates || location;
    if (!query) { return; }

    this.selectedChallan = row;
    this.mapSearchUrl = 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent(query);
    this.mapUrl = this.sanitizer.bypassSecurityTrustResourceUrl(
      'https://www.google.com/maps?q=' + encodeURIComponent(query) + '&output=embed'
    );
    this.showMapModal = true;
  }

  openDetails(row: any): void {
    this.selectedChallan = row;
    this.showDetailModal = true;
  }

  closeMapModal(): void {
    this.showMapModal = false;
    this.mapUrl = null;
  }

  closeDetailModal(): void {
    this.showDetailModal = false;
  }

  getDetailFields(): { label: string; value: string }[] {
    if (!this.selectedChallan) { return []; }
    const excluded = ['RowId', 'MapCoordinates', 'RawResponseJson', 'RawChallanJson'];
    return Object.keys(this.selectedChallan)
      .filter(key => excluded.indexOf(key) < 0)
      .map(key => ({ label: this.formatHeader(key), value: this.formatCellValue(this.selectedChallan[key]) || '-' }));
  }

  private isPaidStatus(value: any): boolean {
    const status = String(value || '').toLowerCase();
    return status.indexOf('paid') >= 0 && status.indexOf('not paid') < 0 && status.indexOf('unpaid') < 0
      || status.indexOf('disposed') >= 0;
  }

  private updateSummary(): void {
    const vehicleNumbers: { [key: string]: boolean } = {};
    let totalAmount = 0;
    let paidAmount = 0;
    let pendingAmount = 0;
    let pendingCount = 0;
    let paidCount = 0;

    this.rowData.forEach(row => {
      const status = String(row.Status || '').toLowerCase();
      const amount = Number(row.ChallanAmount || 0);
      totalAmount += amount;
      if (row.VehicleNo) { vehicleNumbers[row.VehicleNo] = true; }
      if (status.indexOf('not paid') >= 0 || status.indexOf('unpaid') >= 0 || status.indexOf('pending') >= 0) {
        pendingCount++;
        pendingAmount += amount;
      } else if (status.indexOf('paid') >= 0 || status.indexOf('disposed') >= 0) {
        paidCount++;
        paidAmount += amount;
      } else {
        pendingCount++;
        pendingAmount += amount;
      }
    });

    this.summary = {
      totalChallans: this.rowData.length,
      totalAmount,
      paidAmount,
      pendingAmount,
      pendingCount,
      paidCount,
      vehicleCount: Object.keys(vehicleNumbers).length
    };
  }

  private formatHeader(field: string): string {
    return field.replace(/([a-z0-9])([A-Z])/g, '$1 $2');
  }

  formatAmount(value: any): string {
    return Number(value || 0).toLocaleString('en-IN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  private formatCellValue(value: any): string {
    if (value === null || value === undefined) { return ''; }
    if (typeof value !== 'object') { return String(value); }

    const preferredKeys = ['Text', 'text', 'Name', 'name', 'Value', 'value', 'Description', 'description', 'offence'];
    for (const key of preferredKeys) {
      if (value[key] !== null && value[key] !== undefined && typeof value[key] !== 'object') {
        return String(value[key]);
      }
    }

    if (Array.isArray(value)) {
      return value.map(item => this.formatCellValue(item)).filter(item => item).join(', ');
    }

    return Object.keys(value)
      .map(key => this.formatCellValue(value[key]))
      .filter(item => item)
      .join(' - ');
  }

  private toInputDate(value: Date): string {
    const year = value.getFullYear();
    const month = String(value.getMonth() + 1).padStart(2, '0');
    const day = String(value.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }
}
