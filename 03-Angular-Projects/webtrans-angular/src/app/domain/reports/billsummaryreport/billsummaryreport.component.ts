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
import { RafaiMimetypeHandlar } from '../../../framework/core/rafaiMimeTypeHandlar-service';
//import { RafaiMimetypeHandlar } from '../../../framework/core/core-models';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_TOOLS';   // CN Entry and View list both
let oGbThis: any = null;
@Component({
  selector: 'app-billsummaryreport',
  templateUrl: './billsummaryreport.component.html',
  styleUrls: ['./billsummaryreport.component.css']
})
export class BillsummaryreportComponent implements OnInit {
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
  CreatedDate: string;
  selectedTransporter: string[] = []; // stores selected Codes
  transporterList: ObjectReference[] = [];
  LrOpStatus: ObjectReference = { "Code": "-1", "Text": "Please Select" };
  LrOpStatus1: ObjectReference = { "Code": "-1", "Text": "Please Select" };
  LrOpStatus2: ObjectReference = { "Code": "-1", "Text": "Please Select" };
  P_Consignee: ObjectReference = { "Code": "-1", "Text": "" };
  allRecords: any[] = [];
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  SearchText: string = '';
  party: ObjectReference = { "Code": "-1", "Text": "" };
  aSelectedParty: ObjectReference[] = [];   // parties picked in the multi-select Party combo (shown as removable items in the Party box)
  mode: ObjectReference = { "Code": "-1", "Text": "" };
  fromDate: string = '';
  toDate: string = '';
  lIsShowOpenCreditInvoiceList: boolean = true;

  totalRecordCount: number = 0;
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: false,
    resizable: true,
    sortable: true,
    filter: false,
    // minWidth: 450,
  };
  //agGrid
  transporter: ObjectReference = { "Code": "-1", "Text": "" };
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
  @ViewChildren('iconSelectAllarea,CustomerName,Transporter,Branch,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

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
    sevenDaysAgo.setDate(today.getDate() - 7);

    // Format as 'yyyy-MM-dd'
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0'); // months are 0-indexed
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };

    this.toDate = formatDate(today);
    this.fromDate = formatDate(sevenDaysAgo);

    oGbThis.getTripReportData();
    oGbThis.getEntryPageData();

  }
  card1 = { title: 'Initiated', number: 0 };
  card2 = { title: 'L1 Approval Pending', number: 0 };
  card3 = { title: 'L1 Approved', number: 0 };
  card4 = { title: 'L2 Approved', number: 0 };
  card5 = { title: 'L3 Approved', number: 0 };
  card6 = { title: 'L2 Return', number: 0 };
  card7 = { title: 'L3 Return', number: 0 };
  // card8 = { title: 'Pending POD', number: 0 };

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
      "AppListRefNames": "DEPARTMENT,TRIP_STATUS,VEHICLE_OWNER_TYPE,TRANSPORT_MODE",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.transporterList = [{ Code: "-1", Text: "Please Select" }];
      oGbThis.selectedTransporter = ["-1"];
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
      case 'SelectCreditInvoicePartyList':
        //oSearchDataSpec.UserSearchText =  oSearchDataSpec.UserSearchText + '%';    
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(oSessionData.LoginBranch.Code);
        break;
      case 'SelectTransporterMultiSelect':
        //  oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.transporter.Code;
        console.log("ExcludeCode transport", oGbThis.transporter.Code)
        break;
      case 'SelectBranchMultiSelect':
        oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = '268436665';
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.branch.Code;
        console.log("ExcludeCode branch", oGbThis.branch.Code)

        break;
      default:
    }

    return oSearchDataSpec;
  }
  clearselectedTransporter() {

    oGbThis.transporterList = [{ Code: "-1", Text: "Please Select" }];

    oGbThis.selectedTransporter = ["-1"];
    oGbThis.transporter.Code = '';
    oGbThis.transporter.Text = '';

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
      case 'SelectTransporterMultiSelect': {
        oGbThis.transporter.Text = "";

        // Step 1: Remove "-1" from selected list if present and other codes are selected
        const existingCodesSet = new Set(oGbThis.selectedTransporter || []);
        existingCodesSet.delete("-1"); // Always remove it initially

        // Step 2: Add newly selected records to the set
        aSelectedRecords.forEach(record => {
          existingCodesSet.add(record.Code);
        });

        // Step 3: Rebuild transporterList, ensuring no "-1" entry
        const existingList = (oGbThis.transporterList || []).filter(item => item.Code !== "-1");

        aSelectedRecords.forEach(record => {
          if (!existingList.some(item => item.Code === record.Code)) {
            existingList.push(record);
          }
        });

        // Step 4: Update state
        oGbThis.selectedTransporter = Array.from(existingCodesSet);
        oGbThis.transporterList = existingList;
        oGbThis.transporter.Code = oGbThis.selectedTransporter.join(',');


        sComboTargetId = 'Transporter';
        break;
      }
       case 'SelectCreditInvoicePartyList':

        oGbThis.party.Code = aSelectedRecords[0].Code;
        oGbThis.party.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustomerName';
        break;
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

      case 'select_Billing_party_For_Report':
        // multi-select party list (same combo as the Pending GC for Billing report): keep every selected party
        oGbThis.aSelectedParty = aSelectedRecords;
        sComboTargetId = 'iconSelectAllarea';
        break;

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
      case 'SelectTransporterMultiSelect':

        //oGbThis.Customer_Code = '',
        oGbThis.customer = oEmptyFk,
          oGbThis.selectedTransporter = [];
        oGbThis.transporterList = [];
        sFieldName = 'Transporter';
        break;
        case 'SelectCreditInvoicePartyList':
        oGbThis.party = oEmptyFk;
        sFieldName = 'CustomerName';
        break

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
  removeClickedParty(sPartyCode: string): void {
    const nIndex: number = oGbThis.aSelectedParty.findIndex((oParty: any) => oParty.Code === sPartyCode);
    if (nIndex > -1) {
      oGbThis.aSelectedParty.splice(nIndex, 1);
    }
  }
  getSelectedPartyCodes(): string {
    // comma separated party row ids, '-1' = all parties (nothing selected)
    return (oGbThis.aSelectedParty.length > 0) ? oGbThis.aSelectedParty.map((oParty: any) => oParty.Code).join(',') : '-1';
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
  onSearchCreditInvoiceEntries(oEvent: any) {
    // oGbThis.lIsProcessEnterKey = false;
    oGbThis.getTripReportData();
  }
  getTripReportData(): void {

    //console.log("Fromdate",oGbThis.Fromdate)
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        TransportMode: oGbThis.mode.Code,
        party: oGbThis.getSelectedPartyCodes(),
        fromDate: oGbThis.fromDate,  // make sure this is in yyyy-MM-dd format
        toDate: oGbThis.toDate,      // make sure this is in yyyy-MM-dd format
       // sUmbrellaSearchText: `${this.SearchText}`,
       // sUmbrellaSearchText: this.SearchText || '%',
sUmbrellaSearchText: this.sUmbrellaSearchText  || ''
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getBillSummaryReport",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "false"
      };
    console.log('datainpackets:', oDataInPackets);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      if (!oApiResponse || oApiResponse.Result <= 0) return console.error('No API response received');

      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.oStockList = result;
      oGbThis.rowData = result;

      if (!result.length) return;

      const excludeFields = ['row_id']; // Add more if needed

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key))
        .map(key => {
          const isDate = oGbThis.isDateColumn(key); // Reuse your util
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,
            filter: 'agTextColumnFilter',
            floatingFilter: true,
            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
            filterParams: {
              textCustomComparator: (filter, value, filterText) => {
                if (!value || !filterText) return false;
                const terms = filterText.split(',').map(s => s.trim().toLowerCase());
                return terms.includes(value.toString().toLowerCase());
              },
            }
          };
        });

      oGbThis.columnDefs = [

        ...dynamicCols
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      // Emit or trigger any other UI updates
      const count = result.length;
      oGbThis.nNoOfGdmEntriedLoaded = count;
      oGbThis.gdmEntryCount.emit(count);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  // getTripReportData(): void {
  //   const sGbComponentId = 'LGT_TOOLS';
  //   let sContext = 'executesp';

  //   const oInputParms: any = {
  //     TransportMode: oGbThis.mode.Code,
  //     party: oGbThis.party.Code,
  //     fromDate: oGbThis.fromDate,  // make sure this is in yyyy-MM-dd format
  //     toDate: oGbThis.toDate,      // make sure this is in yyyy-MM-dd format
  //     sUmbrellaSearchText: `${this.SearchText}`,
  //     // lIsShowOpenCreditInvoiceList: oGbThis.lIsShowOpenCreditInvoiceList.toString(),
  //   };
  //   console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)
  //   console.log('Input Parameters for getTripReportData:', oInputParms);
  //   const oDataInPackets = {
  //     ProcedureName: 'lgt_sp_getBillSummaryReport',
  //     Parms: JSON.stringify(oInputParms),
  //     SendSessionData: 'False',
  //   };

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
  //     const result = oApiResponse.oDataOutPackets.Result1 || [];
  //     oGbThis.totalRecordCount = result.length;
  //     oGbThis.allRecords = result; // store the full fetched data
  //     oGbThis.rowData = result;
  //     console.log('Result:', result);
  //     // Reset all card counts
  //     oGbThis.card1.number = 0; // Initiated
  //     oGbThis.card2.number = 0; // L1 Approval Pending
  //     oGbThis.card3.number = 0; // L1 Approved
  //     oGbThis.card4.number = 0; // L2 Approved
  //     oGbThis.card5.number = 0; // L3 Approved
  //     oGbThis.card6.number = 0; // L2 Return
  //     oGbThis.card7.number = 0; // L3 Return
  //     if (!result.length) return;


  //     // Loop through results to count Trip Status
  //     result.forEach(item => {
  //       const status = item['Trip Status']; // ✅ make sure this matches exactly

  //       switch (status) {
  //         case 'Initiated':
  //           oGbThis.card1.number++;
  //           break;
  //         case 'L1 Approval Pending':
  //           oGbThis.card2.number++;
  //           break;
  //         case 'L1 Approved':
  //           oGbThis.card3.number++;
  //           break;
  //         case 'L2 Approved':
  //           oGbThis.card4.number++;
  //           break;
  //         case 'L3 Approved':
  //           oGbThis.card5.number++;
  //           break;
  //         case 'L2 Return':
  //           oGbThis.card6.number++;
  //           break;
  //         case 'L3 Return':
  //           oGbThis.card7.number++;
  //           break;
  //       }
  //     });

  //     const excludeFields = ['RowId', 'url'];

  //     const dynamicCols: ColDef[] = Object.keys(result[0])
  //       .filter(key => !excludeFields.includes(key)).map((key) => {
  //         const isDate = oGbThis.isDateColumn(key);
  //         return {
  //           headerName: oGbThis.formatHeaderName(key),
  //           field: key,
  //           filter: 'agTextColumnFilter',
  //           filterParams: {
  //             textCustomComparator: (filter, value, filterText) => {
  //               if (!value || !filterText) return false;

  //               const valueStr = value.toString().toLowerCase();
  //               const terms = filterText.toLowerCase().split(',').map(s => s.trim());

  //               // Match if any term is contained in the value (LIKE behavior)
  //               return terms.some(term => valueStr.includes(term));
  //             },
  //           },

  //           valueFormatter: isDate
  //             ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
  //             : undefined,
  //         };
  //       });

  //     oGbThis.columnDefs = [
  //       // {
  //       //   headerName: 'Action',
  //       //   field: 'edit',
  //       //   width: 20,
  //       //   minWidth: 20,
  //       //   pinned: 'left',
  //       //   cellRenderer: () => `
  //       //     <span style="cursor: pointer;">
  //       //       <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
  //       //     </span>`,
  //       //   onCellClicked: (params) => oGbThis.onClickGoToCNEntry(params.data?.RowId),
  //       //   sortable: false,
  //       //   filter: false,
  //       // },
  //       ...dynamicCols,
  //     ];

  //     // Auto-size columns
  //     setTimeout(() => {
  //       const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
  //       oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
  //     }, 200);
  //   });
  // }
  onCardClick(statusText: string): void {
    if (statusText === 'All') {
      this.rowData = [...this.allRecords]; // Show all
      this.totalRecordCount = this.allRecords.length;
      this.fullscreenCard = 'All';
      return;
    }

    const filtered = this.allRecords.filter(r => r['Trip Status'] === statusText);
    this.rowData = filtered;
    //this.totalRecordCount = filtered.length;
    this.fullscreenCard = statusText;
  }

  // onCardClick(statusText: string): void {
  //   if (statusText === 'All') {
  //     this.LrOpStatus1 = { Code: '-1', Text: 'Please Select' }; // Or '%' based on your SP
  //     this.getTripReportData();
  //     this.fullscreenCard = 'All';
  //     return;
  //   }

  //   const statusObj = this.oAppDataLists.TRIP_STATUS.find(x => x.Text === statusText);

  //   if (statusObj) {
  //     this.LrOpStatus1 = {
  //       Code: statusObj.Code,
  //       Text: statusObj.Text
  //     };

  //     console.log('Selected Status for filter:', this.LrOpStatus1);

  //     this.getTripReportData();
  //     this.fullscreenCard = statusText;
  //   } else {
  //     console.warn(`Status "${statusText}" not found in TRIP_STATUS`);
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


