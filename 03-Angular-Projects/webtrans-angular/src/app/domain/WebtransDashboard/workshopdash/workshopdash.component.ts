import { Chart, registerables } from 'chart.js';

import { Component, OnInit, Renderer2, ViewChild, ViewChildren, ElementRef, QueryList } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LogisticSessionData, ObjectReference } from 'src/app/framework/core/core-models';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from '../../../framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
@Component({
  selector: 'app-workshopdash',
  templateUrl: './workshopdash.component.html',
  styleUrls: ['./workshopdash.component.css']
})
export class WorkshopdashComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  searchText: string = '';
  barChart: any;
modalTitle: string = 'Records';
  // Job
  openJobCards = 0;
  jobsInProgress = 0;
  requisitionsPending = 0;
  partsLowStock = 0;

  // Vehicle
  insuranceExpiry = 0;
  fitnessExpiry = 0;
  serviceDue = 0;
  sGbLegacySessionId: string = '';
  vehicleExpiryCards: any[] = [];


  allCards = 0;
  mechanicAssigned = 0;
  underMaintenance = 0;
  pendingForInspection = 0;
  waitingForParts = 0;
  activeInProgress = 0;
  OpenRequisitions=0;
  PartsRequested=0;
  stockOfPart = 0;
  // Parts
  engineOil = 0;
  fuelFilter = 0;
  brakePads = 0;
  airFilter = 0;
showGridModal = false;
gridRowData: any[] = [];
gridColumnDefs: ColDef[] = [];
columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 200,
  };
  partsDefaultColDef: ColDef = {
  sortable: true,
  resizable: true,
  filter: false,
  floatingFilter: false,
  minWidth: 120
};
  partsGridRowData: any[] = [];
partsGridColumnDefs: ColDef[] = [];
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar) {
    Chart.register(...registerables); // Register Chart.js components
  }
  summaryCards = [
    { title: 'At Loading', number: 0, color: 'secondary' },
    { title: 'Running', number: 0, color: 'warning' },
    { title: 'Border Clearence', number: 0, color: 'info' },
    { title: 'Awaiting offload', number: 0, color: 'secondary' },
    { title: 'Under Maintenance', number: 0, color: 'warning' },
    { title: 'Breakdown', number: 0, color: 'info' },
    { title: 'Ready For Loading', number: 0, color: 'warning' },
    { title: 'Total Vehicles', number: 0, color: 'success' }
  ];

  ngOnInit(): void {
    // this.createPieCharts();
    oGbThis = this;
    // const today = new Date();
    // const past7Days = new Date();
    // past7Days.setDate(today.getDate() - 7);  // 👉 7 days back

    // oGbThis.FromDate = oGbThis.formatDate(past7Days);
    // oGbThis.ToDate = oGbThis.formatDate(today);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'] || oGbThis.getLegacySessionIdFromStorage();
    });
    oGbThis.getCustListData('Job');
    oGbThis.getCustListData('Vehicle');
    oGbThis.getCustListData('Parts');
    oGbThis.getCustListData('PartsCount');
    oGbThis.getFleetStatusCounts();
    this.loadPartsRequestedGrid();
    // this.createBarChart();
    //this.createLineChart();
    //  this.createDoughnutChart(); // ✅ ADD THIS


  }

  getLegacySessionIdFromStorage(): string {
    const sessionData: any = this.oLocalStorageService.getSessionData();
    return sessionData?.LegacySessionId || sessionData?.CoreSessionData?.LegacySessionId || '';
  }

  getFleetStatusCounts(): void {
    const oDataInPackets = {
      ProcedureName: 'lgt_sp_Get_Customer_DashboardData_Cust',
      Parms: JSON.stringify({
        opr: 'getlrstatutscount',
        lhsrowid: 0,
        lr_row_id: 0,
        refno: ''
      }),
      SendSessionData: 'False'
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        const result = oApiResponse?.oDataOutPackets?.Result1?.[0];

        this.underMaintenance = Number(result?.UnderMaintenance || 0);
        this.pendingForInspection = Number(result?.PendingForInspection || 0);
      }
    );
  }
  
  // getProgressWidth(value: number): string {
  //   const maxValue = 50;   // 🔥 change this if needed
  //   const percentage = (value / maxValue) * 100;
  //   return Math.min(percentage, 100) + '%';
  // }
  getProgressWidth(value: number): string {
    const percentage = (value / this.jobMaxValue) * 100;
    return percentage + '%';
  }
  loadPartsRequestedGrid() {

  const oDataInPackets = {
    ProcedureName: "lgt_sp_Get_PartsRequested_List",
    Parms: JSON.stringify({}),
    SendSessionData: "False"
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {

      const result = this.normalizeRows(res?.oDataOutPackets?.Result1 || []);

      this.partsGridRowData = result;

      if (result.length > 0) {
       const excludeFields = ['row_id', 'RequisitionRowId'];

this.partsGridColumnDefs = Object.keys(result[0])
  .filter(key => !excludeFields.includes(key))
  .map(key => {
    const colDef: ColDef = {
      headerName: this.formatHeader(key),
      field: key,
      sortable: true,
      filter: false,
      resizable: true
    };

    if (this.isRequisitionNumberColumn(key)) {
      colDef.cellRenderer = (params) => this.linkCellRenderer(params.value);
      colDef.onCellClicked = (params) => this.goToPartRequisitionEntry(this.getRequisitionEntityRowId(params.data));
    }

    return colDef;
  });
      }
    }
  );
}
  selectedCard: string = '';
onOpenAllCardsClick() {
  this.selectedCard = 'AllCards';
  this.modalTitle = 'Open Job Cards';
  this.loadGridData('AllCards');
}

onMechanicAssignedClick() {
  this.selectedCard = 'MechanicAssigned';
  this.modalTitle = 'Mechanic Assigned Jobs';
  this.loadGridData('MechanicAssigned');
}

onWaitingPartsClick() {
  this.selectedCard = 'WaitingForParts';
  this.modalTitle = 'Waiting For Parts';
  this.loadGridData('WaitingForParts');
}

onActiveProgressClick() {
  this.selectedCard = 'ActiveInProgress';
  this.modalTitle = 'Active In Progress Jobs';
  this.loadGridData('ActiveInProgress');
}

onOpenRequisitionClick() {
  this.selectedCard = 'OpenRequisition';
  this.modalTitle = 'Open Requisitions';
  this.loadRequisitionGrid();
}

onPartsRequestedClick() {
  this.selectedCard = 'PartsRequested';
  this.modalTitle = 'Part Requested';
  this.loadPartsRequestedModalGrid();
}
onStockOfPartClick(): void {
  this.selectedCard = 'StockOfPart';
  this.modalTitle = 'Parts at or Below Minimum Stock';
  this.loadMinimumStockParts();
}
loadMinimumStockParts(): void {
  const oDataInPackets = {
    ProcedureName: 'lgt_sp_Get_MinimumStockParts',
    Parms: JSON.stringify({
      nLoginBranch: 0,
      nLoginUser: 0
    }),
    SendSessionData: 'False'
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {
      const result = this.normalizeRows(
        res?.oDataOutPackets?.Result1 || []
      );

      this.gridRowData = result;
      this.gridColumnDefs = [];

      if (result.length > 0) {
        this.generateDynamicColumnsWithExclude(
          result[0],
          'MinimumStock'
        );
      }

      this.showGridModal = true;
    }
  );
}
onFleetStatusClick(status: 'Under Maintenance' | 'Pending For Inspection') {
  const statusRef = status === 'Under Maintenance'
    ? 'UNDER_MAINTENANCE'
    : 'PendingForInspection';

  this.selectedCard = status;
  this.modalTitle = `${status} Vehicles`;
  this.loadFleetStatusGrid(statusRef);
}

loadFleetStatusGrid(statusRef: string) {
  const oDataInPackets = {
    ProcedureName: 'lgt_sp_Get_Customer_DashboardData_Cust',
    Parms: JSON.stringify({
      opr: 'getvehiclestatuslist',
      lhsrowid: 0,
      lr_row_id: 0,
      refno: statusRef,
      sUmbrellaSearchText: ''
    }),
    SendSessionData: 'False'
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {
      const result = this.normalizeRows(res?.oDataOutPackets?.Result1 || []);

      this.gridRowData = result;
      this.gridColumnDefs = [];

      if (result.length > 0) {
        this.generateDynamicColumnsWithExclude(result[0], 'FleetStatus');
      }

      this.showGridModal = true;
    }
  );
}

onInsuranceClick() {
  this.selectedCard = 'Insurance';
  this.modalTitle = 'Insurance Expired Vehicles';
  this.loadVehicleGrid('Insurance');
}

onFitnessClick() {
  this.selectedCard = 'Fitness';
  this.modalTitle = 'Fitness Expired Vehicles';
  this.loadVehicleGrid('Fitness');
}

onServiceClick() {
  this.selectedCard = 'Service';
  this.modalTitle = 'Service Due Vehicles';
  this.loadVehicleGrid('Service');
}
onVehicleExpiryCardClick(card: any) {
  const filterType = card.FilterType || card.DocumentTypeRef || card.elm_ref || card.DocumentType || card.title;
  this.selectedCard = filterType;
  this.modalTitle = `${card.title} Expired Vehicles`;
  this.loadVehicleGrid(filterType);
}

loadVehicleGrid(filterType: string) {

  const oInputParms = {
    FilterType: filterType
  };

  const oDataInPackets = {
    ProcedureName: "lgt_sp_getVehicleExpiryDetails",  // ✅ NEW SP
    Parms: JSON.stringify(oInputParms),
    SendSessionData: "False"
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {

      const result = this.normalizeRows(res?.oDataOutPackets?.Result1 || []);

      this.gridRowData = result;
      this.gridColumnDefs = [];

      if (result.length > 0) {
        this.generateDynamicColumnsWithExclude(result[0], 'Vehicle');
      }

      this.showGridModal = true; // ✅ OPEN MODAL
    }
  );
}

loadPartsRequestedModalGrid() {
  const oDataInPackets = {
    ProcedureName: "lgt_sp_Get_PartsRequested_List",
    Parms: JSON.stringify({}),
    SendSessionData: "False"
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {
      const result = this.normalizeRows(res?.oDataOutPackets?.Result1 || []);

      this.gridRowData = result;
      this.gridColumnDefs = [];

      if (result.length > 0) {
        this.generateDynamicColumnsWithExclude(result[0], 'Requisition');
      }

      this.showGridModal = true;
    }
  );
}

loadRequisitionGrid() {

  const oInputParms: any = {
    nLoginUser: null,
    sUmbrellaSearchText: null,
    dCreatedDate: null,
    dToDate: null,
    nBranchRowId: null,
    TabChoice: 'Open'   // 🔥 IMPORTANT
  };

  const oDataInPackets = {
    ProcedureName: "lgt_sp_getPartRequisitionList",
    Parms: JSON.stringify(oInputParms),
    SendSessionData: "False"
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {

      const result = this.normalizeRows(res?.oDataOutPackets?.Result1 || []);

      this.gridRowData = result;
      this.gridColumnDefs = [];

      if (result.length > 0) {
        // this.generateDynamicColumns(result[0]);
        this.generateDynamicColumnsWithExclude(result[0], 'Requisition');
      }

      this.showGridModal = true; // 🔥 OPEN MODAL
    }
  );
}
loadGridData(filterType: string) {

  const oInputParms = {
    FilterType: filterType
  };

  const oDataInPackets = {
    ProcedureName: "lgt_sp_Get_Workshop_JobCardDetails",
    Parms: JSON.stringify(oInputParms),
    SendSessionData: "False"
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp',
    oDataInPackets,
    true,
    (res: any) => {

      const result = this.normalizeRows(res?.oDataOutPackets?.Result1 || []);

      this.gridRowData = result;
      this.gridColumnDefs = [];

      if (result.length > 0) {
        // this.generateDynamicColumns(result[0]);
        this.generateDynamicColumnsWithExclude(result[0], 'JobCard');
      }

      this.showGridModal = true;
    }
  );
}

generateDynamicColumnsWithExclude(data: any, type: string) {

  // 🔥 Different exclude list based on card
  let excludeFields: string[] = [];

  if (type === 'JobCard') {
    excludeFields = ['row_id','url','vehicle2vehicle','Driver_Code','assigned_to2user'];
  }

  if (type === 'Requisition') {
    excludeFields = ['row_id', 'RowId', 'Req_rowid', 'RequisitionRowId', 'vehicle2vehicle'];
  }
if (type === 'Vehicle') {
  excludeFields = ['row_id', 'VehicleRowId', 'JobCardRowId'];
}
  if (type === 'FleetStatus') {
    excludeFields = ['row_id', 'VehicleEntityRowId', 'vehicleEntityRowId', 'vehicle_row_id'];
  }
  this.gridColumnDefs = Object.keys(data)
    .filter(key => !excludeFields.includes(key))
    .map((key) => {

      const isDate = this.oRafaiOrmWrapper.isDateColumn(key);

      const colDef: ColDef = {
        headerName: this.formatHeader(key),
        field: key,
        filter: 'agTextColumnFilter',
        filterParams: {
          textCustomComparator: (filter, value, filterText) => {
            if (!value || !filterText) return false;

            const valueStr = value.toString().toLowerCase();
            const terms = filterText.toLowerCase().split(',').map(s => s.trim());

            return terms.some(term => valueStr.includes(term));
          },
        },
        valueFormatter: isDate
          ? (params) => this.oRafaiOrmWrapper.formatDisplayDate(params.value)
          : undefined,
      };

      if (type === 'Vehicle' && this.isVehicleNumberColumn(key)) {
        colDef.cellRenderer = (params) => this.linkCellRenderer(params.value);
        colDef.onCellClicked = (params) => this.goToVehicleEntry(this.getVehicleEntityRowId(params.data));
      }

      if (type === 'FleetStatus' && this.isVehicleNumberColumn(key)) {
        colDef.cellRenderer = (params) => this.linkCellRenderer(params.value);
        colDef.onCellClicked = (params) => this.goToVehicleEntry(this.getVehicleEntityRowId(params.data));
      }

      if (type === 'JobCard' && this.isVehicleNumberColumn(key)) {
        colDef.cellRenderer = (params) => this.linkCellRenderer(params.value);
        colDef.onCellClicked = (params) => this.goToVehicleEntry(this.getVehicleEntityRowId(params.data));
      }

      if (type === 'JobCard' && this.isJobCardNumberColumn(key)) {
        colDef.cellRenderer = (params) => this.linkCellRenderer(params.value);
        colDef.onCellClicked = (params) => this.goToJobCardEntry(this.getJobCardEntityRowId(params.data));
      }

      if (type === 'Requisition' && this.isRequisitionNumberColumn(key)) {
        colDef.cellRenderer = (params) => this.linkCellRenderer(params.value);
        colDef.onCellClicked = (params) => this.goToPartRequisitionEntry(this.getRequisitionEntityRowId(params.data));
      }

      return colDef;
    });

  // 🔥 Optional Action column (only for JobCard)
  

  // 🔥 Auto size
  setTimeout(() => {
    const allCols = oGbThis.agGrid?.columnApi?.getAllColumns()?.map(col => col.getColId()) || [];
    oGbThis.agGrid?.columnApi?.autoSizeColumns(allCols, false);
  }, 200);
}
generateDynamicColumns(data: any) {

  this.gridColumnDefs = Object.keys(data).map(key => ({
    headerName: this.formatHeader(key),
    field: key,
    sortable: true,
    filter: true,
    resizable: true
  }));

}
formatHeader(key: string): string {
  return key.replace(/([A-Z])/g, ' $1').trim();
}
normalizeRows(rows: any[]): any[] {
  return (rows || []).map((row: any) => {
    const normalized: any = {};
    Object.keys(row || {}).forEach((key) => {
      normalized[key] = row[key] === null || row[key] === undefined ? '' : row[key];
    });
    return normalized;
  });
}

normalizeDashboardStatus(status: any): string {
  return (status || '')
    .toString()
    .toLowerCase()
    .replace(/[_\s-]+/g, '');
}

linkCellRenderer(value: any): string {
  const displayValue = value === null || value === undefined || value === '' ? '-' : value;
  return `<span class="dashboard-link-cell" title="Open">${displayValue}</span>`;
}

isVehicleNumberColumn(key: string): boolean {
  const normalizedKey = key.toLowerCase().replace(/[^a-z0-9]/g, '');
  return ['vehicleno', 'vehiclehorsenumbertrailer', 'rtono', 'vehiclenumber', 'horsenumber', 'trailer'].includes(normalizedKey);
}

isJobCardNumberColumn(key: string): boolean {
  const normalizedKey = key.toLowerCase().replace(/[^a-z0-9]/g, '');
  return ['jobnumber', 'jobcardnumber', 'jobcardno'].includes(normalizedKey);
}

isRequisitionNumberColumn(key: string): boolean {
  const normalizedKey = key.toLowerCase().replace(/[^a-z0-9]/g, '');
  return ['reqnumber', 'requisitionnumber', 'requisitionno', 'reqno'].includes(normalizedKey);
}

goToVehicleEntry(entityRowId: any) {
  if (!entityRowId) return;
  this.openRouteInNewWindow('VehicleEntry', entityRowId);
}

goToJobCardEntry(entityRowId: any) {
  if (!entityRowId) return;
  this.openRouteInNewWindow('jobcardentry', entityRowId);
}

goToPartRequisitionEntry(entityRowId: any) {
  if (!entityRowId) return;
  this.openRouteInNewWindow('partrequisitionentry', entityRowId);
}

getVehicleEntityRowId(row: any): any {
  if (!row) return null;
  return row.VehicleEntityRowId || row.vehicleEntityRowId || row.vehicle_row_id ||
    row.row_id || row.RowId || row.VehicleRowId || row.VehicleId || row.vehicle2vehicle || row.VehicleCode;
}

getJobCardEntityRowId(row: any): any {
  if (!row) return null;
  return row.row_id || row.RowId || row.JobCardRowId || row.JobCardId;
}

getRequisitionEntityRowId(row: any): any {
  if (!row) return null;
  return row.RequisitionRowId || row.Req_rowid || row.ReqRowId || row.req_head_row_id || row.RequisitionId || row.RowId || row.row_id;
}

openRouteInNewWindow(routePath: string, entityRowId: any) {
  const url = this.oRouter.serializeUrl(
    this.oRouter.createUrlTree([routePath], {
      queryParams: {
        LegacySessionId: this.sGbLegacySessionId,
        EntityRowId: entityRowId
      },
      queryParamsHandling: null
    })
  );

  window.open(this.toHostedAppUrl(url), '_blank', 'noopener,noreferrer');
}

toHostedAppUrl(serializedUrl: string): string {
  const normalizedUrl = serializedUrl.startsWith('/') ? serializedUrl : `/${serializedUrl}`;
  const appBaseMatch = window.location.pathname.match(/^(.*)\/App(?:\/|$)/i);
  const deploymentBase = appBaseMatch ? appBaseMatch[1] : '';

  if (deploymentBase && !normalizedUrl.toLowerCase().startsWith(`${deploymentBase.toLowerCase()}/`)) {
    return `${window.location.origin}${deploymentBase}${normalizedUrl}`;
  }

  return `${window.location.origin}${normalizedUrl}`;
}

exportModalData() {
  if (!this.gridRowData || this.gridRowData.length === 0) return;

  this.exportRowsToCsv(this.gridRowData, this.gridColumnDefs, this.modalTitle || this.selectedCard || 'Dashboard_Data');
}

exportPartsRequestedData() {
  if (!this.partsGridRowData || this.partsGridRowData.length === 0) return;

  this.exportRowsToCsv(this.partsGridRowData, this.partsGridColumnDefs, 'Parts Requested');
}

exportRowsToCsv(rows: any[], columns: ColDef[], fileName: string) {
  const excludedFields = new Set(['row_id', 'RowId', 'Req_rowid', 'RequisitionRowId', 'VehicleRowId', 'vehicle2vehicle', 'Driver_Code', 'assigned_to2user']);
  const fields = columns?.length
    ? columns.map((col: any) => col.field).filter((field: string) => !!field && !excludedFields.has(field))
    : Object.keys(rows[0] || {}).filter(field => !excludedFields.has(field));

  const headers = fields.map(field => this.formatHeader(field));
  const csvRows = [
    headers,
    ...rows.map(row => fields.map(field => this.escapeCsvValue(row[field])))
  ];

  const csvContent = csvRows.map(row => row.join(',')).join('\r\n');
  const blob = new Blob(['\ufeff' + csvContent], { type: 'text/csv;charset=utf-8;' });
  const url = window.URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = `${this.getSafeFileName(fileName)}.csv`;
  link.click();
  window.URL.revokeObjectURL(url);
}

escapeCsvValue(value: any): string {
  const displayValue = value === null || value === undefined ? '' : value.toString();
  return `"${displayValue.replace(/"/g, '""')}"`;
}

getSafeFileName(value: string): string {
  return value.replace(/[^a-z0-9]+/gi, '_').replace(/^_+|_+$/g, '') || 'Dashboard_Data';
}

closeModal() {
  this.showGridModal = false;
}

  createPieCharts() {
    // First Pie Chart
    const ctx1 = document.getElementById('pieChart1') as HTMLCanvasElement;
    new Chart(ctx1.getContext('2d'), {
      type: 'pie',
      data: {
        labels: [' A', ' B', ' C'],
        datasets: [{
          label: 'Riders',
          data: [300, 50, 100],
          backgroundColor: ['#FF6384', '#36A2EB', '#FFCE56']
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false
      }
    });

    // Second Pie Chart
    const ctx2 = document.getElementById('pieChart2') as HTMLCanvasElement;
    new Chart(ctx2.getContext('2d'), {
      type: 'pie',
      data: {
        labels: [' D', ' E', ' F'],
        datasets: [{
          label: 'Riders',
          data: [120, 150, 90],
          backgroundColor: ['#FF6384', '#36A2EB', '#FFCE56']
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false
      }
    });
  }
  createDoughnutChart() {
    const ctx = document.getElementById('doughnutChart') as HTMLCanvasElement;

    const data = {
      labels: ['In Stock', 'In Transit', 'Delivered'],
      datasets: [
        {
          label: 'Godown Stock',
          data: [300, 120, 80],
          backgroundColor: ['#00E396', '#FEB019', '#FF4560'],
          hoverOffset: 4
        }
      ]
    };

    const config: any = {
      type: 'doughnut',
      data: data,
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            position: 'bottom'
          },
          title: {
            display: false
          }
        }
      }
    };

    new Chart(ctx.getContext('2d'), config);
  }
  jobMaxValue = 1;
  getCustListData(oprType: string): void {

    const sGbComponentId = 'LGT_TOOLS';

    let sContext = 'executesp',
      oInputParms: any = {
        opr: oprType
      };

    console.log("🚀 Calling SP with opr:", oprType);
    console.log("📌 Input Params:", oInputParms);

    let oDataInPackets: any = {
      ProcedureName: "lgt_sp_Get_Workshop_DashboardData",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "False"
    };

    console.log("📦 Packet Sent:", oDataInPackets);

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        console.log("✅ FULL API RESPONSE:", oApiResponse);

        // 🔍 Check all packets
        console.log("📊 oDataOutPackets:", oApiResponse?.oDataOutPackets);
        console.log("📊 Result1:", oApiResponse?.oDataOutPackets?.Result1);
        console.log("📊 Result2:", oApiResponse?.oDataOutPackets?.Result2);

        const result = this.normalizeRows(oApiResponse?.oDataOutPackets?.Result1 || []);

        if (!result || result.length === 0) {
          console.error("❌ No data returned from SP for:", oprType);
          return;
        }

        const data = result[0];

        console.log("🎯 Extracted Data Object:", data);

        // 🔹 JOB DATA
        if (oprType === 'Job') {
          console.log("🟢 Job Counts:");
          console.log("OpenJobCards:", data.OpenJobCards);
          console.log("JobsInProgress:", data.JobsInProgress);
          console.log("RequisitionsPending:", data.RequisitionsPending);
          console.log("PartsLowStock:", data.PartsLowStock);

          this.openJobCards = data.OpenJobCards || 0;
          this.jobsInProgress = data.JobsInProgress || 0;
          this.requisitionsPending = data.RequisitionsPending || 0;
          this.partsLowStock = data.PartsLowStock || 0;

          this.jobMaxValue = Math.max(
            this.openJobCards,
            this.jobsInProgress,
            this.requisitionsPending,
            this.partsLowStock,
            1   // prevents division by zero
          );

        }

        // 🔹 VEHICLE DATA
        if (oprType === 'Vehicle') {
          console.log("🟡 Vehicle Counts:");
          console.log("InsuranceExpiry:", data.InsuranceExpiry);
          console.log("FitnessExpiry:", data.FitnessExpiry);
          console.log("ServiceDue:", data.ServiceDue);

          this.insuranceExpiry = data.InsuranceExpiry || 0;
          this.fitnessExpiry = data.FitnessExpiry || 0;
          this.serviceDue = data.ServiceDue || 0;
          this.vehicleExpiryCards = this.buildVehicleExpiryCards(result);
        }
        if (oprType === 'PartsCount') {
          console.log("🟡 Parts Counts:");
          console.log("AllCards:", data.AllCards);
          console.log("MechanicAssigned:", data.MechanicAssigned);
          console.log("WaitingForParts:", data.WaitingForParts);
          console.log("ActiveInProgress:", data.ActiveInProgress);
          console.log("OpenRequisitions:", data.OpenRequisitions);
          console.log("PartsRequested:", data.PartsRequested);
          console.log("stockOfPart:", data.StockOfPart);


          this.allCards = data.AllCards || 0;
          this.mechanicAssigned = data.MechanicAssigned || 0;
          this.waitingForParts = data.WaitingForParts || 0;
          this.activeInProgress = data.ActiveInProgress || 0;
          this.OpenRequisitions = data.OpenRequisitions || 0;
          this.PartsRequested = data.PartsRequested || 0;
          this.stockOfPart = Number(data.StockOfPart || 0);

          
        }
        // 🔹 PARTS DATA

        // if (oprType === 'Parts') {

        //   this.engineOil = data.EngineOil || 0;
        //   this.fuelFilter = data.FuelFilter || 0;
        //   this.brakePads = data.BrakePads || 0;
        //   this.airFilter = data.AirFilter || 0;

        //   console.log("🔥 Parts Data Loaded:",
        //     this.engineOil,
        //     this.fuelFilter,
        //     this.brakePads,
        //     this.airFilter
        //   );

        //   // ✅ NOW CREATE CHART
        //   setTimeout(() => {
        //     this.createBarChart();
        //   }, 0);
        // }
        if (oprType === 'Parts') {

          const labels = result.map((x: any) => x.ItemName);
          const values = result.map((x: any) => x.TotalQuantity);

          console.log("🔥 Labels:", labels);
          console.log("🔥 Values:", values);

          setTimeout(() => {
            this.createBarChart(labels, values);
          }, 0);
        }

        // if (oprType === 'Parts') {

        //   const labels = Object.keys(data);     // Column names
        //   const values = Object.values(data);   // Column values

        //   console.log("🔥 Dynamic Labels:", labels);
        //   console.log("🔥 Dynamic Values:", values);

        //   setTimeout(() => {
        //     this.createBarChart(labels, values);
        //   }, 0);
        // }

      }
    );
  }

  buildVehicleExpiryCards(result: any[]): any[] {
    const newShapeCards = (result || [])
      .filter((item: any) => item.DocumentType || item.DocumentTypeName || item.DocumentTypeRef || item.elm_ref || item.FilterType)
      .map((item: any) => ({
        title: item.DocumentType || item.DocumentTypeName || item.name || item.FilterType || 'Document',
        count: Number(item.ExpiredCount || item.VehicleCount || item.Count || 0),
        FilterType: item.FilterType || item.DocumentTypeRef || item.elm_ref || item.DocumentType
      }))
      .filter((item: any) => item.count > 0);

    if (newShapeCards.length > 0) {
      return newShapeCards;
    }

    const oldShapeCards = [
      { title: 'Insurance Expiry', count: Number(this.insuranceExpiry || 0), FilterType: 'Insurance' },
      { title: 'Fitness Expiry', count: Number(this.fitnessExpiry || 0), FilterType: 'Fitness' }
    ];

    if (Number(this.serviceDue || 0) > 0) {
      oldShapeCards.push({ title: 'Service Due', count: Number(this.serviceDue || 0), FilterType: 'Service' });
    }

    return oldShapeCards.filter((item: any) => item.count > 0);
  }

  // createBarChart() {

  //   const ctxBar = document.getElementById('barChart') as HTMLCanvasElement;

  //   // 🔥 Destroy old chart if exists (important)
  //   if (this.barChart) {
  //     this.barChart.destroy();
  //   }

  //   this.barChart = new Chart(ctxBar.getContext('2d'), {
  //     type: 'bar',
  //     data: {
  //       labels: ['Engine Oil', 'Fuel Filter', 'Brake Pads', 'Air Filter'],
  //       datasets: [{
  //         label: 'Parts Issued Today',
  //         data: [
  //           this.engineOil,
  //           this.fuelFilter,
  //           this.brakePads,
  //           this.airFilter
  //         ],
  //         backgroundColor: 'rgba(75, 192, 192, 0.6)',
  //         borderColor: 'rgba(75, 192, 192, 1)',
  //         borderWidth: 1
  //       }]
  //     },
  //     // options: {
  //     //   responsive: true,
  //     //   maintainAspectRatio: false,
  //     //   plugins: {
  //     //     legend: {
  //     //       display: false
  //     //     }
  //     //   },
  //     //   scales: {
  //     //     y: {
  //     //       beginAtZero: true
  //     //     }
  //     //   }
  //     // }
  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false,
  //       plugins: {
  //         legend: { display: false }
  //       },
  //       scales: {
  //         y: {
  //           min: 0,
  //           max: 30,
  //           ticks: {
  //             stepSize: 2,
  //             autoSkip: false   // 🔥 THIS IS THE FIX
  //           }
  //         }
  //       }

  //     }


  //   });

  //   console.log("📊 Bar Chart Updated With:",
  //     this.engineOil,
  //     this.fuelFilter,
  //     this.brakePads,
  //     this.airFilter
  //   );
  // }
  createBarChart(labels: string[], values: any[]) {

    const ctxBar = document.getElementById('barChart') as HTMLCanvasElement;

    if (this.barChart) {
      this.barChart.destroy();
    }

    this.barChart = new Chart(ctxBar.getContext('2d'), {
      type: 'bar',
      data: {
        labels: labels,
        datasets: [{
          label: 'Parts Data',
          data: values,
          backgroundColor: 'rgba(75, 192, 192, 0.6)',
          borderColor: 'rgba(75, 192, 192, 1)',
          borderWidth: 1
        }]
      },
      // options: {
      //   responsive: true,
      //   maintainAspectRatio: false,
      //   plugins: {
      //     legend: { display: false }
      //   },
      //   scales: {
      //     y: {
      //       beginAtZero: true
      //     }
      //   }
      // }
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false }
        },
        scales: {
          y: {
            beginAtZero: true,   // 🔥 automatically sets max based on highest value
            ticks: {
              autoSkip: true
            }
          }
        }
      }
    });
    console.log("📊 Dynamic Chart Created");
  }
}
