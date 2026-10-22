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
import { url } from 'inspector';
declare var google: any;
let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
@Component({
  selector: 'app-custdashboard',
  templateUrl: './custdashboard.component.html',
  styleUrls: ['./custdashboard.component.css']
})

export class CustdashboardComponent implements OnInit {
  markers: any[] = [];
  map: any;
  directionsService: any;
  directionsRenderer: any;
  oData: any[] = [{}];
  oFbcList: any[] = [{}];
  FromDate: any = '';
  ToDate: any = '';
  nNoOfIndentEntriedLoaded: number = 0;
  Location_Text: string = '';
  Location_Code: number = 0;
  location: ObjectReference = { "Code": "-1", "Text": "" };
  buisness: ObjectReference = { "Code": "-1", "Text": "" };
  selectedLocations: string[] = []; // stores selected Codes
  locationList: ObjectReference[] = [];
  selectedBuisness: string[] = []; // stores selected Codes
  buisnessList: ObjectReference[] = [];
  Customer_Text: string = '';
  customer: ObjectReference = { "Code": "-1", "Text": "" };
  selectedCustomer: string[] = []; // stores selected Codes
  customerList: ObjectReference[] = [];
  Customer_Code: number = 0;
  Buisness_Text: string = '';
  Buisness_Code: number = 0;
  Transporter_Text: string = '';
  Transporter_Code: number = 0;

  LhsNo: string = '';
  LrNo: string = '';
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  message: string | null = null;
  searchTerm: string = '';
  sGbLegacySessionId: string = '';
  sRouteSearchText: string = '';
  nNoOfRoutesLoaded: number = 0;
  oFbtList: any[] = [];
  searchText: string = '';
  sGbEntityRowId: string = '';
  sDebugInfo: string = '';
  nComboSetupStage = 0;
  olhsCards: any[] = [{}];
  originalLhsCards: any[] = []; // keep original result
  lastRefresh: Date | null = null;

  //summaryCards: any[] = [{}];

  lIsProcessEnterKey: boolean = true;
  public tableHeaders: string[] = [];
  gpsPoints: any[] = [];
  points: any[] = [];
  allRecords: any[] = [];
  totalRecordCount: number = 0;
  selectedSummaryCard: string = '';

  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 120,
  };
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar

  ) {
    Chart.register(...registerables); // Register Chart.js components
  }

  ngOnInit(): void {
    oGbThis = this;
    const today = new Date();
    const past7Days = new Date();
    past7Days.setDate(today.getDate() - 7);  // 👉 7 days back

    oGbThis.FromDate = oGbThis.formatDate(past7Days);
    oGbThis.ToDate = oGbThis.formatDate(today);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getCustListData();
    oGbThis.getCustCountListData(); // also load count cards if needed
    this.updateRefreshTime();
  }
  selectedStatus: string = 'All';

  setStatus(status: string) {
    this.selectedStatus = status;

    // Call your filter API or grid refresh here
    console.log('Selected Status:', status);
  }

  updateRefreshTime() {
    this.lastRefresh = new Date();
  }

  formatDate(date: Date): string {
    const month = (date.getMonth() + 1).toString().padStart(2, '0'); // Ensure two digits
    const day = date.getDate().toString().padStart(2, '0');
    const year = date.getFullYear();
    return `${year}-${month}-${day}`; // This is YYYY-MM-DD format for <input type="date">
  }

  // summaryCards = [
  //   { title: 'Total', number: 0, color: 'secondary' },
  //   { title: 'Intransit', number: 0, color: 'warning' },
  //   { title: 'Delivered', number: 0, color: 'success' },
  //   { title: 'Total', number: 0, color: 'secondary' },
  //   { title: 'Intransit', number: 0, color: 'warning' },
  //   { title: 'Delivered', number: 0, color: 'success' },
  //   { title: 'Intransit', number: 0, color: 'warning' },
  //   { title: 'Delivered', number: 0, color: 'success' }
  // ];
  summaryCards: any[] = [];
  private readonly summaryCardColors: string[] = [
    'secondary',
    'warning',
    'success',
    'info',
    'danger',
    'primary',
    'dark'
  ];
  onCardClicknew(summaryCard: any): void {
    const statusTitle = summaryCard?.title || '';

    this.selectedSummaryCard = statusTitle;   // ✅ mark selected

    console.log("Card Clicked:", statusTitle);

    if (summaryCard?.isTotal) {
      this.olhsCards = [...this.originalLhsCards];
      console.log("Total Records:", this.olhsCards.length);
      return;
    }

    const selectedStatus = this.normalizeStatus(summaryCard?.filterValue || statusTitle);

    this.olhsCards = this.originalLhsCards.filter(card =>
      this.normalizeStatus(card.status) === selectedStatus
    );

    console.log(`${statusTitle} Count:`, this.olhsCards.length);
  }

  buildDynamicSummaryCards(result: any): any[] {
    if (!result) return [];

    const countRows = this.getStatusCountRows(result);
    const statusRows = countRows.filter(row => !this.isTotalVehiclesKey(row.key));
    const totalRows = countRows.filter(row => this.isTotalVehiclesKey(row.key));

    const entries = statusRows.map((row, index) => ({
      title: this.formatStatusTitle(row.label),
      filterValue: row.label,
      number: row.count,
      color: this.summaryCardColors[index % this.summaryCardColors.length],
      isTotal: false
    }));

    totalRows.forEach(row => {
      entries.push({
        title: this.formatStatusTitle(row.label),
        filterValue: row.label,
        number: row.count,
        color: 'dark',
        isTotal: true
      });
    });

    return entries;
  }

  getStatusCountRows(result: any): any[] {
    if (Array.isArray(result)) {
      if (result.length === 1 && !this.hasStatusCountColumns(result[0])) {
        return this.getStatusCountRowsFromObject(result[0]);
      }

      return result
        .map(row => this.getStatusCountRowFromRecord(row))
        .filter(row => row);
    }

    return this.getStatusCountRowsFromObject(result);
  }

  getStatusCountRowsFromObject(result: any): any[] {
    return Object.keys(result)
      .filter(key => this.isCountValue(result[key]))
      .map(key => ({
        key,
        label: key,
        count: Number(result[key]) || 0
      }));
  }

  getStatusCountRowFromRecord(row: any): any {
    if (!row) return null;

    const statusKey = Object.keys(row).find(key =>
      ['status', 'statusname', 'statustitle', 'title', 'name', 'elmref', 'elmname'].includes(this.normalizeStatus(key))
    );

    const countKey = Object.keys(row).find(key =>
      ['count', 'total', 'totalcount', 'vehiclecount', 'totalvehicles'].includes(this.normalizeStatus(key))
      && this.isCountValue(row[key])
    );

    if (!statusKey || !countKey) return null;

    return {
      key: row[statusKey],
      label: row[statusKey],
      count: Number(row[countKey]) || 0
    };
  }

  hasStatusCountColumns(row: any): boolean {
    if (!row) return false;

    const normalizedKeys = Object.keys(row).map(key => this.normalizeStatus(key));
    const hasStatusKey = normalizedKeys.some(key =>
      ['status', 'statusname', 'statustitle', 'title', 'name', 'elmref', 'elmname'].includes(key)
    );
    const hasCountKey = normalizedKeys.some(key =>
      ['count', 'total', 'totalcount', 'vehiclecount', 'totalvehicles'].includes(key)
    );

    return hasStatusKey && hasCountKey;
  }

  isCountValue(value: any): boolean {
    return value !== null && value !== undefined && value !== '' && !isNaN(Number(value));
  }

  isTotalVehiclesKey(key: string): boolean {
    return this.normalizeStatus(key) === 'totalvehicles';
  }

  formatStatusTitle(key: string): string {
    if (!key) return '';

    const withSpaces = key
      .replace(/_/g, ' ')
      .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
      .replace(/\s+/g, ' ')
      .trim();

    return withSpaces
      .toLowerCase()
      .replace(/\b\w/g, char => char.toUpperCase());
  }

  normalizeStatus(value: any): string {
    return (value || '')
      .toString()
      .toLowerCase()
      .replace(/[^a-z0-9]/g, '');
  }


  getCustCountListData(): void {

    const sGbComponentId = 'LGT_TOOLS';

    let sContext = 'executesp',
      oInputParms: any = {
        opr: 'getlrstatutscount',
        lhsrowid: 0,
        lr_row_id: 0,
        createdt: this.FromDate,
        createdtto: this.ToDate,
        refno: '',
        //nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',

      };

    let oDataInPackets: any = {
      ProcedureName: "lgt_sp_Get_Customer_DashboardData_Cust",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "False"
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const result = oApiResponse.oDataOutPackets?.Result1 || [];

        console.log("Status Count Result:", result);

        if (!result.length) {
          this.summaryCards = [];
          return;
        }

        // ✅ Map SP results into your UI summary cards
        this.summaryCards = this.buildDynamicSummaryCards(result);


      }
    );
  }


  getCustListData(): void {

    const sGbComponentId = 'LGT_TOOLS';

    let sContext = 'executesp',
      oInputParms: any = {
        opr: 'LHS',            // 'LHS' | 'LR' | 'LRGPS' | 'getlrstatutscount' | 'GPS'
        lhsrowid: 0,
        lr_row_id: 0,
        createdt: this.FromDate,
        createdtto: this.ToDate,
        refno: '',
        //nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        sUmbrellaSearchText: `${this.searchText}`,


      };

    // 🔍 Log input values
    console.log("📌 INPUT PARAMS (oInputParms):", oInputParms);

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_Get_Customer_DashboardData_Cust",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    // 🔍 Log full packet sent to API
    console.log("📦 DATA IN PACKETS (oDataInPackets):", oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log('Full API Response:', oApiResponse);

      oGbThis.olhsCards = oApiResponse.oDataOutPackets.Result1;
      oGbThis.originalLhsCards = [...oGbThis.olhsCards];

      console.log("Data", oApiResponse.oDataOutPackets.Result1);
      console.log('Result1:', oApiResponse.oDataOutPackets.Result1);

      //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oIndentList));
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.olhsCards = oApiResponse.oDataOutPackets.Result1;
    });
  }
  filterLhsCards() {
    const term = this.searchText.toLowerCase().trim();

    if (term === "") {
      this.olhsCards = [...this.originalLhsCards];
      return;
    }

    this.olhsCards = this.originalLhsCards.filter(card => {
      const lhs = (card.Title || "").toLowerCase();
      const vehicle = (card.lhsInfo || "").toLowerCase();

      return lhs.includes(term) || vehicle.includes(term);
    });
  }

  getLRCustListData(card: any): void {

    const sGbComponentId = 'LGT_TOOLS';

    let oInputParms: any = {
      opr: 'LR',
      lhsrowid: card.row_id,   // Pass selected LHS RowId 👈
      lr_row_id: 0,
      createdt: this.FromDate,
      createdtto: this.ToDate,
      refno: '',
      //nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
      sUmbrellaSearchText: `${this.searchText}`,


    };

    console.log("📌 LR INPUT PARAMS:", oInputParms);

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_Get_Customer_DashboardData_Cust",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      "executesp",
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        console.log("🔵 LR API Response:", oApiResponse);

        const result = oApiResponse.oDataOutPackets.Result1 || [];

        // Attach LR details to selected card
        card.lrDetails = result;

        console.log("🟢 LR Loaded For Card:", card.row_id, result);
      }
    );
  }
  getLrInfoLine1(info: string): string {
    if (!info) return '';
    return info.split('<br>')[0];     // First line
  }

  getLrInfoLine2(info: string): string {
    if (!info) return '';
    return info.split('<br>')[1] || '';   // Second line (badge)
  }

  // getStatusClass(status: string): string {
  //   if (!status) return '';

  //   status = status.toLowerCase();

  //   if (status.includes('initiated')) return 'status-initiated';
  //   if (status.includes('intransit')) return 'status-intransit';
  //   if (status.includes('parked')) return 'status-parked';
  //   if (status.includes('delivered')) return 'status-delivered';
  //   if (status.includes('empty return')) return 'status-empty-return';
  //   if (status.includes('cancelled')) return 'status-cancelled';
  //   if (status.includes('trip plan')) return 'status-trip-plan';

  //   return 'status-default';
  // }
  getStatusClass(status: string): string {
    if (!status) return 'status-default';

    const s = status.toLowerCase().trim();

    console.log("STATUS FROM DB =>", s); // 👈 keep once

    if (s.includes('at_loading') || s.includes('at loading'))
      return 'status-intransit';

    if (s.includes('running'))
      return 'status-intransit';

    if (s.includes('veh_in_transit') || s.includes('veh in transit'))
      return 'status-initiated';

    if (s.includes('border'))
      return 'status-parked';

    if (s.includes('awaiting'))
      return 'status-delivered';

    if (s.includes('maintenance'))
      return 'status-empty-return';

    if (s.includes('breakdown'))
      return 'status-cancelled';

    if (s.includes('ready'))
      return 'status-trip-plan';

    return 'status-default';
  }


  toggleExpand(card: any, event: any) {
    event.stopPropagation();

    card.expanded = !card.expanded;

    // If expanding and LR not loaded yet → load LR
    if (card.expanded && !card.lrDetails) {
      this.getLRCustListData(card);
    }
  }

  onClickFilterData() {
    //oGbThis.filterLhsCards();
    oGbThis.updateRefreshTime();
    oGbThis.getCustListData();
    oGbThis.getCustCountListData();
    // setTimeout(() => {
    //   this.filterLhsCards();     // filters Title / Vehicle No / LHS No
    // }, 200);
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  formatIfDate(value: any): string {
    if (!value) return value;
    return this.isDateTime(value) ? this.oRafaiOrmWrapper.formatDisplayDate(value) : value;
  }

  isDateTime(value: any): boolean {
    if (typeof value !== 'string') return false;
    const isoDateRegex = /^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}(:\d{2})?)?$/;
    const altDateRegex = /^\d{2}\/\d{2}\/\d{4}$/;
    return (isoDateRegex.test(value) || altDateRegex.test(value)) && !isNaN(Date.parse(value));
  }

  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  resetMap() {
    // Clear old route
    if (this.directionsRenderer) {
      this.directionsRenderer.setMap(null);
      this.directionsRenderer.set('directions', null);
    }

    // Re-attach renderer to map
    this.directionsRenderer.setMap(this.map);

    // Clear old markers
    if (this.markers) {
      this.markers.forEach(m => m.setMap(null));
    }
    this.markers = [];

    console.log("🧹 Map fully reset!");
  }
  selectedCard: any = null;

  getGPSData(card: any) {
    this.selectedCard = card;
    this.resetMap();
    const sGbComponentId = 'LGT_TOOLS';

    let oInputParms: any = {
      opr: 'GPS',
      lhsrowid: card.row_id,
      lr_row_id: 0,
      createdt: this.FromDate,
      createdtto: this.ToDate,
      refno: '',
      //nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',

    };

    let oDataInPackets: any = {
      ProcedureName: 'lgt_sp_Get_Customer_DashboardData_Cust',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'executesp',
      oDataInPackets,
      true,
      (res: any) => {

        console.log("GPS API RESPONSE:", res);
        const lhsNo = res?.oDataOutPackets?.Result1?.[0]?.lhs_no || '--';
        console.log("📌 LHS No Extracted:", lhsNo);

        // ⬅️ Save LHS No inside the card so plotRoute() can use it
        card.lhs_no = lhsNo;
        this.gpsPoints = res?.oDataOutPackets?.Result1 || [];

        if (!this.gpsPoints || this.gpsPoints.length === 0) {
          console.warn("⚠️ No GPS records received");
          return;
        }

        // Convert GPS rows into map friendly points
        this.points = this.gpsPoints.map((r: any) => ({
          lat: Number(r.lat),
          lng: Number(r.lng),
          label: r.location,
          status: r.status
        }));

        // Now plot on map
        // this.plotRoute({ points: this.points });
        card.points = this.points;           // add points into card object
        card.lhs_no = lhsNo;                 // ensure lhs_no is inside card

        this.plotRoute(card);
      }
    );
  }

  getStatusIcon(status: string) {
    status = status?.toUpperCase();

    switch (status) {
      case 'PICKUP':
        return "https://maps.google.com/mapfiles/ms/icons/blue-dot.png";

      case 'VEHICLE':

        // return "assets/images/icons/truck.png";  // Correct path
       // return "assets/icons/truck.png";
         return "assets/images/truck.png";
      // return "https://maps.google.com/mapfiles/ms/icons/red-dot.png";
      // src\assets\images\truck.png
      // return "https://maps.google.com/mapfiles/ms/icons/green-dot.png";

      case 'DELIVERY':
        return "https://maps.google.com/mapfiles/ms/icons/green-dot.png";

      case 'CANCELLED':
        return "https://maps.google.com/mapfiles/ms/icons/grey-dot.png";

      default:
        return "https://maps.google.com/mapfiles/ms/icons/red-dot.png";
    }
  }
  plotGPSPointsOnMap() {
    if (!this.points || this.points.length === 0) return;

    // Clear old markers
    if (this.markers) {
      this.markers.forEach(m => m.setMap(null));
    }
    this.markers = [];

    // Fit map bounds
    const bounds = new google.maps.LatLngBounds();

    this.points.forEach((p: any) => {
      bounds.extend({ lat: p.lat, lng: p.lng });

      new google.maps.Marker({
        position: { lat: p.lat, lng: p.lng },
        map: this.map,
        title: p.label,
        icon: this.getStatusIcon(p.location)
      });
    });

    this.map.fitBounds(bounds);

    // Draw green polyline
    const routePath = new google.maps.Polyline({
      path: this.points.map((x: any) => ({ lat: x.lat, lng: x.lng })),
      geodesic: true,
      strokeColor: "green",
      strokeOpacity: 1.0,
      strokeWeight: 5
    });

    routePath.setMap(this.map);
  }

  loadGPS(card: any) {
    this.getGPSData(card.lhsrowid);
  }


  ngAfterViewInit() {
    this.initMap();
  }

  initMap() {
    // this.map = new google.maps.Map(document.getElementById('map'), {
    //   zoom: 6,
    //   center: { lat: 18.9, lng: 73.1 },
    //   mapTypeId: 'roadmap'
    // });
    this.map = new google.maps.Map(document.getElementById('map')!, {
      center: { lat: 18.5, lng: 73.8 },
      zoom: 8,
      gestureHandling: "greedy",   // 👈 IMPORTANT
      zoomControl: true,
    });
    this.directionsService = new google.maps.DirectionsService();
    this.directionsRenderer = new google.maps.DirectionsRenderer({
      map: this.map,
      suppressMarkers: true,
      polylineOptions: { strokeColor: 'green', strokeWeight: 5 }
    });

    // Default plot first LR
    this.plotRoute(this.olhsCards[0]);
  }

  onCardClick(card: any) {
    this.plotRoute(card);
  }


  plotRoute(card: any) {
    console.log("📌 CARD CLICKED:", card);
    console.log("📌 CARD TITLE:", card?.Title);
    console.log("📌 CARD POINTS:", card?.points);
    const points = card.points;
    if (!points || points.length < 1) return;

    let pickupMarker: any = null;
    let pickupInfo: any = null;

    // CLEAR OLD
    if (this.directionsRenderer) {
      this.directionsRenderer.setMap(null);
      this.directionsRenderer.set('directions', null);
      this.directionsRenderer.setMap(this.map);
    }

    if (this.markers) {
      this.markers.forEach(m => m.setMap(null));
    }
    this.markers = [];

    // ADD MARKERS
    points.forEach((p: any) => {
      const marker = new google.maps.Marker({
        position: { lat: p.lat, lng: p.lng },
        map: this.map,
        icon: {
          url: this.getStatusIcon(p.label),
          scaledSize: new google.maps.Size(35, 35)
        },
        title: p.label
      });

      this.markers.push(marker);

      // Store pickup marker + InfoWindow reference
      if (p.label?.toUpperCase() === 'PICKUP') {

        pickupMarker = marker;

        pickupInfo = new google.maps.InfoWindow({
          content: `
            <div id="pickup-card" style="
                padding:12px;
                border-radius:15px;
                font-size:12px;
                width:160px;
                 font-weight:bold; ">
              <strong style="font-size:18px;"> ${card.lhs_no || '--'}</strong><br>
              <strong>Total Distance:</strong><br>
              <span id="distValue" style="font-size:28px;"><b>-- km</b></span><br><br>
              <strong>Total Duration:</strong><br>
              <span id="timeValue" style="font-size:28px;"><b>-- minutes</b></span>
            </div>
          `
        });

        pickupInfo.open(this.map, pickupMarker);
      }
    });
    // 🔴 ADD THIS BLOCK
    if (points.length > 0) {
      const firstPoint = { lat: points[0].lat, lng: points[0].lng };

      this.map.setCenter(firstPoint);
      this.map.setZoom(12);
    }
    // ROUTE CALCULATION (excluding vehicle marker)
    const routePoints = points.filter((p: any) => p.label !== 'VEHICLE');
    if (routePoints.length < 2) return;

    const waypoints = routePoints.slice(1, -1).map((p: any) => ({
      location: { lat: p.lat, lng: p.lng },
      stopover: true
    }));

    // CALCULATE ROUTE
    this.directionsService.route(
      {
        origin: routePoints[0],
        destination: routePoints[routePoints.length - 1],
        waypoints,
        travelMode: google.maps.TravelMode.DRIVING
      },
      (result: any, status: any) => {
        if (status === google.maps.DirectionsStatus.OK) {
          this.directionsRenderer.setDirections(result);

          // ============================
          // 🎯 GET DISTANCE & DURATION
          // ============================
          let totalMeters = 0;
          let totalSeconds = 0;

          const legs = result.routes[0].legs;
          legs.forEach((leg: any) => {
            totalMeters += leg.distance.value;     // meters
            totalSeconds += leg.duration.value;    // seconds
          });

          const km = (totalMeters / 1000).toFixed(2);
          const minutes = Math.round(totalSeconds / 60);

          // ============================
          // 📝 UPDATE PICKUP INFO WINDOW
          // ============================
          if (pickupInfo) {
            const updatedCard = `
              <div style="
                  padding:12px;
                  border-radius:12px;
                  font-size:12px;
                  width:160px;
                   font-weight:bold; ">
              <strong style="font-size:18px;"> ${card.lhs_no || '--'}</strong><br>
                <strong>Total Distance:</strong><br>
                <b style="font-size:28px;">${km} km</b><br><br>
                <strong>Total Duration:</strong><br>
                <b style="font-size:28px;">${minutes} minutes</b>
              </div> `;

            pickupInfo.setContent(updatedCard);
            pickupInfo.open(this.map, pickupMarker);
          }
        }
      }
    );
  }

}
