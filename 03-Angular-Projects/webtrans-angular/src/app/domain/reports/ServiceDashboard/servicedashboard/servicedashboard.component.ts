import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, inject, OnDestroy, ChangeDetectionStrategy } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_TOOLS';   // CN Entry and View list both
let oGbThis: any = null;
@Component({
  selector: 'app-servicedashboard',
  templateUrl: './servicedashboard.component.html',
  styleUrls: ['./servicedashboard.component.css']
})
export class ServicedashboardComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oCNList: any[] = [];
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfcNLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  lDirectPrintNewIndent: boolean = true;
  oAppDataLists: any = {};
  oDataEntity: any = {};
  TenderLoadRowId: number;
  LrId: string = '';
  lrOpsStatusFilter: string = '%';
  CreatedDate: string;
  selectedCustomer: string[] = []; // stores selected Codes
  customerList: ObjectReference[] = [];
  LrOpStatus: ObjectReference = { "Code": "-1", "Text": "Please Select" };
  LrOpStatus1: ObjectReference = { "Code": "-1", "Text": "Please Select" };
  LrOpStatus2: ObjectReference = { "Code": "-1", "Text": "Please Select" };
  P_Consignee: ObjectReference = { "Code": "-1", "Text": "" };
  totalRecordCount: number = 0;
  podPending: number = 0;
  allRecords: any[] = [];
  podPendingRecords: any[] = [];
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  SearchText: string = '';
  FromDate: any = '';
  ToDate: any = '';
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    // minWidth: 450,
  };
  //agGrid
  customer: ObjectReference = { "Code": "-1", "Text": "" };
  branch: ObjectReference = { "Code": "-1", "Text": "" };
  selectedBranch: string[] = []; // stores selected Codes
  branchList: ObjectReference[] = [];
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }
  @ViewChildren('CustomerMulti,Branch,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    // Set default date range
    // const today = new Date();
    // const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);

    // oGbThis.FromDate = firstDayOfMonth.toISOString().slice(0, 10); // Format: YYYY-MM-DD
    // oGbThis.ToDate = today.toISOString().slice(0, 10);
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 6); // Includes today, so go back 6 days

    oGbThis.FromDate = sevenDaysAgo.toISOString().slice(0, 10); // Format: YYYY-MM-DD
    oGbThis.ToDate = today.toISOString().slice(0, 10);

    oGbThis.getTripReportData();
    oGbThis.getEntryPageData();

  }
  card1 = { title: 'Docket Created ', number: 0 };
  card2 = { title: 'Intransit', number: 0 };
  card3 = { title: 'Unloaded', number: 0 };
  card4 = { title: 'Awaiting Last Mile', number: 0 };
  card5 = { title: 'Delivered', number: 0 };
  card6 = { title: 'Cancelled', number: 0 };
  card7 = { title: 'Transshipment', number: 0 };
  card8 = { title: 'Closed', number: 0 };
  card9 = { title: 'Pick-up Done', number: 0 };
  card10 = { title: 'Returned', number: 0 };
  card11 = { title: 'Atempt & Cancel', number: 0 };
  card12 = { title: 'BALANCELR', number: 0 };
  card13 = { title: 'Pick-Up Initiated', number: 0 };
  card14 = { title: 'Out For Delivery', number: 0 };

  fullscreenCard: any = null;
  fullscreenTable: boolean = false;

  showFullscreenCard(card: any) {
    this.fullscreenCard = card;
  }

  closeFullscreenCard() {
    this.fullscreenCard = null;
  }

  showFullscreenTable() {
    this.fullscreenTable = true;
  }

  closeFullscreenTable() {
    this.fullscreenTable = false;
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DEPARTMENT,LR_OPS_STATUS,VEHICLE_OWNER_TYPE",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.customerList = [{ Code: "-1", Text: "Please Select" }];
      oGbThis.selectedCustomer = ["-1"];
      oGbThis.branchList = [{ Code: "-1", Text: "Select All" }];
      oGbThis.selectedBranch = ["-1"];
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerMultiSelect':
        // oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        break;
      case 'SelectBranchMultiSelect':
        oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = '268436665';
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.branch.Code;
        break;
      default:
    }

    return oSearchDataSpec;
  }
  clearselectedCustomer() {

    oGbThis.customerList = [{ Code: "-1", Text: "Please Select" }];

    oGbThis.selectedCustomer = ["-1"];
    oGbThis.customer.Code = '';
    oGbThis.customer.Text = '';

  }
  clearselectedBranch() {
    oGbThis.selectedBranch = ["-1"];
    oGbThis.branchList = [{ Code: "-1", Text: "Select All" }];
    oGbThis.branch.Code = '';
    oGbThis.branch.Text = '';

  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectCustomerMultiSelect': {
        oGbThis.customer.Text = "";

        // Step 1: Remove "-1" from selected list if present and other codes are selected
        const existingCodesSet = new Set(oGbThis.selectedCustomer || []);
        existingCodesSet.delete("-1"); // Always remove it initially

        // Step 2: Add newly selected records to the set
        aSelectedRecords.forEach(record => {
          existingCodesSet.add(record.Code);
        });

        // Step 3: Rebuild customerList, ensuring no "-1" entry
        const existingList = (oGbThis.customerList || []).filter(item => item.Code !== "-1");

        aSelectedRecords.forEach(record => {
          if (!existingList.some(item => item.Code === record.Code)) {
            existingList.push(record);
          }
        });

        // Step 4: Update state
        oGbThis.selectedCustomer = Array.from(existingCodesSet);
        oGbThis.customerList = existingList;
        oGbThis.customer.Code = oGbThis.selectedCustomer.join(',');


        sComboTargetId = 'CustomerMulti';
        break;
      }
      case 'SelectBranchMultiSelect': {
        // Step 0: Clear display text
        oGbThis.branch.Text = "";

        // Step 1: Remove "-1" from selected list if present and other codes are selected
        const existingCodesSet = new Set(oGbThis.selectedBranch || []);
        existingCodesSet.delete("-1"); // Always remove it initially

        // Step 2: Add newly selected records to the set
        aSelectedRecords.forEach(record => {
          existingCodesSet.add(record.Code);
        });

        // Step 3: Rebuild branchList, ensuring no "-1" entry
        const existingList = (oGbThis.branchList || []).filter(item => item.Code !== "-1");

        aSelectedRecords.forEach(record => {
          if (!existingList.some(item => item.Code === record.Code)) {
            existingList.push(record);
          }
        });

        // Step 4: Update state
        oGbThis.selectedBranch = Array.from(existingCodesSet);
        oGbThis.branchList = existingList;
        oGbThis.branch.Code = oGbThis.selectedBranch.join(',');

        sComboTargetId = 'Branch';
        break;
      }

      case 'selectparty_consignee':
        oGbThis.P_Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.P_Consignee.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Consignee';
        break;
      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectBranchMultiSelect':

        //oGbThis.Customer_Code = '',
        oGbThis.customer = oEmptyFk,
          oGbThis.selectedBranch = [];
        oGbThis.branchList = [];
        sFieldName = 'Branch';
        break;
      case 'SelectLocationMulti':
        //oGbThis.location = '',
        oGbThis.location = oEmptyFk,
          oGbThis.selectedLocations = [];
        oGbThis.locationList = [];
        sFieldName = 'Location';
        break;
      case 'selectparty_consignor':
        oGbThis.P_Consignor = oEmptyFk;
        sFieldName = 'Consignor';
        break;
      case 'selectparty_consignee':
        oGbThis.P_Consignee = oEmptyFk;
        sFieldName = 'Consignee';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }
  onClickGoToCNEntry(sEntityRowId: any) {
    let sRoutePath: string = "/App/consignment-entry";
    //LegacySessionId: this.sGbLegacySessionId, 
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  onSearchEntries(oEvent: any) {
    oGbThis.getTripReportData();
  }
  onSearchInputChange() {
    oGbThis.getTripReportData();

  }
  showOnlyPodPendingOnNextCall: boolean = false;


  getTripReportData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp';

    const oInputParms: any = {
      dFromDate: oGbThis.FromDate, // Or use actual bound date
      dToDate: oGbThis.ToDate,
      sStatusRowId: oGbThis.LrOpStatus1.Code,
      sSegmentRowId: oGbThis.LrOpStatus.Code || null,
      BranchId: (oGbThis.selectedBranch.length > 0) ? oGbThis.branch.Code : '',
      CustId: (oGbThis.selectedCustomer.length > 0) ? oGbThis.customer.Code : '',
      sUmbrellaSearchText: `${this.SearchText}`,
      sLrId: '%',
      sBillingParty: null,
      dCreatedDate: '1970-01-01T00:00:00', // ISO format (or bind to actual filter)
      nLoginBranchRowId: oGbThis.oLogisticSessionData.LoginBranch.Code || null,
      sToCity: '%',
      sFromBranch: '%',
      sConsignor: '%',
      sLrOpsStatus: this.lrOpsStatusFilter || '%',
      dCreatedDateTo: null, // optional end date
      // sFromSiteId: '',      // or use actual site
      // sToSiteId: null,
      nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || null,
      sReferenceNumber: null,
      //nDisplayRecord: 1000,
      sDepartment: null,

    };
    console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)
    console.log('Input Parameters for getTripReportData:', oInputParms);
    const oDataInPackets = {
      ProcedureName: 'lgt_Usp_Service_Dashboard',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False',
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];

      oGbThis.totalRecordCount = result.length;
      oGbThis.allRecords = result;
      oGbThis.rowData = result;
      oGbThis.podPending = result.filter(r =>
        r.PodPending === 0 &&
        r.Status === 'Delivered' &&
        (r.Momenttype?.toLowerCase() === 'site-to-site' || r.Momenttype?.includes('Warehouse-to-Site'))
      ).length;

      console.log('Result:', result);
      console.log("Total Main Result Count:", result.length);

      oGbThis.card1.number = 0; // Initiated
      oGbThis.card2.number = 0; // L1 Approval Pending
      oGbThis.card3.number = 0; // L1 Approved
      oGbThis.card4.number = 0; // L2 Approved
      oGbThis.card5.number = 0; // L3 Approved
      oGbThis.card6.number = 0; // L2 Return
      oGbThis.card7.number = 0; // L3 Return
      oGbThis.card8.number = 0;
      oGbThis.card9.number = 0;
      oGbThis.card10.number = 0;
      oGbThis.card11.number = 0;
      oGbThis.card12.number = 0;
      oGbThis.card13.number = 0;
      oGbThis.card14.number = 0;
      if (!result.length) return;


      // Loop through results to count Trip Status
      result.forEach(item => {
        const status = item['Status']; // ✅ make sure this matches exactly

        switch (status) {
          case 'Requisition Updated':
            oGbThis.card1.number++;
            break;
          case 'Dispatched':
            oGbThis.card2.number++;
            break;
          case 'Unloaded':
            oGbThis.card3.number++;
            break;
          case 'Delivery Planned':
            oGbThis.card4.number++;
            break;
          case 'Delivered':
            oGbThis.card5.number++;
            break;
          case 'Cancelled':
            oGbThis.card6.number++;
            break;
          case 'Transshipment':
            oGbThis.card7.number++;
            break;
          case 'Closed':
            oGbThis.card8.number++;
            break;
          case 'Pick-up Done':
            oGbThis.card9.number++;
            break;
          case 'Returned':
            oGbThis.card10.number++;
            break;
          case 'Atempt & Cancel':
            oGbThis.card11.number++;
            break;
          case 'BALANCELR':
            oGbThis.card12.number++;
            break;
          case 'Pick-Up Initiated':
            oGbThis.card13.number++;
            break;
          case 'Out For Delivery':
            oGbThis.card14.number++;
            break;
        }
      });

      const excludeFields = ['RowId','Momenttype', 'url'];

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key)).map((key) => {
          const isDate = oGbThis.isDateColumn(key);
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,
            filter: 'agTextColumnFilter',
            filterParams: {
              textCustomComparator: (filter, value, filterText) => {
                if (!value || !filterText) return false;

                const valueStr = value.toString().toLowerCase();
                const terms = filterText.toLowerCase().split(',').map(s => s.trim());

                // Match if any term is contained in the value (LIKE behavior)
                return terms.some(term => valueStr.includes(term));
              },
            },

            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
          };
        });

      oGbThis.columnDefs = [
        // {
        //   headerName: 'Action',
        //   field: 'edit',
        //   width: 20,
        //   minWidth: 20,
        //   pinned: 'left',
        //   cellRenderer: () => `
        //     <span style="cursor: pointer;">
        //       <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
        //     </span>`,
        //   onCellClicked: (params) => oGbThis.onClickGoToCNEntry(params.data?.RowId),
        //   sortable: false,
        //   filter: false,
        // },
        ...dynamicCols,
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);
    });
  }

  onCardClick(statusText: string): void {
    if (statusText === 'All') {
      this.rowData = [...this.allRecords]; // Show all
      this.totalRecordCount = this.allRecords.length;
      this.fullscreenCard = 'All';
      return;
    }
    //this.showOnlyPodPendingOnNextCall = (statusText === 'PODpending%');
    if (statusText === 'POD Pending') {
      this.onPodPendingCardClick();
      return;
    }
    const filtered = this.allRecords.filter(r => r.Status === statusText);
    this.rowData = filtered;
    //this.totalRecordCount = filtered.length;
    this.fullscreenCard = statusText;
  }
  // onPodPendingCardClick(): void {

  //   this.lrOpsStatusFilter = 'PODpending%'; // ✅ tell API to fetch only POD Pending
  //   this.getTripReportData(); // ✅ no new function needed
  // }
  onPodPendingCardClick(): void {
    if (!this.allRecords || this.allRecords.length === 0) {
      console.warn("No data loaded yet.");
      return;
    }

    // Show only POD Pending records
    this.podPendingRecords = this.allRecords.filter(r =>
      r.PodPending === 0 &&
      r.Status === 'Delivered' &&
      (r.Momenttype?.toLowerCase() === 'site-to-site' || r.Momenttype?.includes('Warehouse-to-Site'))
    );
    this.showOnlyPodPendingOnNextCall = true;
    this.lrOpsStatusFilter = 'PODpending%';
    // Bind the filtered records to your grid
    this.rowData = this.podPendingRecords;
  }

  // onPodPendingCardClick(): void {
  //   if (!this.podPendingRecords || this.podPendingRecords.length === 0) {
  //     console.warn("No POD Pending records found.");
  //     return;
  //   }

  //   // Show only POD Pending (result3) records
  //   this.showOnlyPodPendingOnNextCall = true;
  //   this.rowData = [...this.podPendingRecords];
  //  // this.totalRecordCount = this.podPendingRecords.length;
  //   this.fullscreenCard = 'POD Pending';
  // }




  onSearchClick(): void {
    this.showOnlyPodPendingOnNextCall = false; // reset before loading fresh data
    this.fullscreenCard = 'All'; // so view mode is reset
    this.getTripReportData();
  }
  // onCardClick(statusText: string): void {
  //   if (statusText === 'All') {
  //     this.LrOpStatus1 = { Code: '-1', Text: 'Please Select' }; // Or '%' based on your SP
  //     this.getTripReportData();
  //     this.fullscreenCard = 'All';
  //     return;
  //   }

  //   const statusObj = this.oAppDataLists.LR_OPS_STATUS.find(x => x.Text === statusText);

  //   if (statusObj) {
  //     this.LrOpStatus1 = {
  //       Code: statusObj.Code,
  //       Text: statusObj.Text
  //     };

  //     console.log('Selected Status for filter:', this.LrOpStatus1);

  //     this.getTripReportData();
  //     this.fullscreenCard = statusText;
  //   } else {
  //     console.warn(`Status "${statusText}" not found in LR_OPS_STATUS`);
  //   }
  // }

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

  onClickFilterData() {

    oGbThis.getTripReportData();

  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'LR_OPS_STATUS':
        const LR_OPS_STATUS = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
          (option) => option.Code === oGbThis.LrOpStatus?.Code
        );
        if (LR_OPS_STATUS) {
          oGbThis.LrOpStatus.Text = LR_OPS_STATUS.Text;
        }
        console.log('LR STATUS', oGbThis.LrOpStatus.Code, oGbThis.LrOpStatus.Text);
        break;

      default:
    }
  }
  // handleExportIndentList(): void {
  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'Consignments');
  // }


  // handleExportIndentList(): void {
  //   const excludeFields = [
  //     'RowId', 'ExpectedDeliveryDate',  'GrandTotal', 'InvoiceValue',
  //     'BillingParty', 'ChargeLines', 'ItemLines', 'TarrifType', 'FromBranch',
  //     'FromSiteId', 'ToSiteId', 'elm_ref', 'url', 'GPSLocation', 'GPS_URL',
  //     'LarNo', 'LhsNo'
  //   ];

  //   const filteredData = oGbThis.rowData.map((row: any) => {
  //     const newRow: any = {};
  //     Object.keys(row).forEach((key) => {
  //       if (!excludeFields.includes(key)) {
  //         newRow[key] = row[key];
  //       }
  //     });
  //     return newRow;
  //   });

  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Consignments');
  // }
  handleExportIndentList(): void {
    const excludeFields = [
      'RowId', 'url'];

    // 🔥 Get filtered and sorted rows from the grid
    const filteredNodes = oGbThis.agGrid.api.getModel().rowsToDisplay;

    const filteredData = filteredNodes.map((node: any) => {
      const row = node.data;
      const newRow: any = {};
      Object.keys(row).forEach((key) => {
        if (!excludeFields.includes(key)) {
          newRow[key] = row[key];
        }
      });
      return newRow;
    });

    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Trip Report');
  }


  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
}



