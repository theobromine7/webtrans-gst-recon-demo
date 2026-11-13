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
  selector: 'app-dockate-costing-report',
  templateUrl: './dockate-costing-report.component.html',
  styleUrls: ['./dockate-costing-report.component.css']
})
export class DockateCostingReportComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oCNList: any[] = [

  ];
// Component.ts
summary = {
  docketCount: 0,
  tripCount: 0,
  totalDocketAmount: 0,
  totalCost: 0,
  profitAmount: 0,
  profitPercent: 0
};
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  pparty: ObjectReference = { "Code": "-1", "Text": "" };
  VVendor: ObjectReference = { "Code": "-1", "Text": "" };
  ddept: ObjectReference = { "Code": "-1", "Text": "" };
  FFromBranch: ObjectReference = { "Code": "-1", "Text": "" };
  TToBranch: ObjectReference = { "Code": "-1", "Text": "" };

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
  FromDate: any = '';
  ToDate: any = '';
  CostingFilter: 'All' | 'Positive' | 'Negative' = 'All';
  totalRecordCount: number = 0;
  //agGrid
  columnDefs: ColDef[] = [
    { field: 'Docket No', headerName: 'Docket No' },
    { field: 'ReferenceNo', headerName: 'Reference No' },
    { field: 'TotalWeight', headerName: 'Total Weight' },
  
    { field: 'FirstTripNo', headerName: 'First Trip No' },
    { field: 'FromLocation1', headerName: 'From Location ' },
    { field: 'ToLocation1', headerName: 'To Location ' },
    { field: 'TripCost1', headerName: 'Trip Cost ' },
  
    { field: 'SecondTripNo', headerName: 'Second Trip No' },
    { field: 'FromLocation2', headerName: 'From Location ' },
    { field: 'ToLocation2', headerName: 'To Location ' },
    { field: 'TripCost2', headerName: 'Trip Cost ' },
  
    { field: 'ThirdTripNo', headerName: 'Third Trip No' },
    { field: 'FromLocation3', headerName: 'From Location ' },
    { field: 'ToLocation3', headerName: 'To Location ' },
    { field: 'TripCost3', headerName: 'Trip Cost ' },
  
    { field: 'TotalCost', headerName: 'Total' }
  ];
  //rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: false,
    resizable: true,
    sortable: true,
    filter: false,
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

 @ViewChildren('Transporter,Branch,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch,Vendor,party,dept', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 6); 

    oGbThis.FromDate = sevenDaysAgo.toISOString().slice(0, 10); // Format: YYYY-MM-DD
    oGbThis.ToDate = today.toISOString().slice(0, 10);

    oGbThis.getDocketCostingReportData();
    oGbThis.getEntryPageData();

  }
  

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
        "AppListRefNames": "DEPARTMENT,TRIP_STATUS,VEHICLE_OWNER_TYPE",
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

          case 'SelectGdmToBranch':
            oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
            
          break;
          case 'SelectGdmFromBranch':
            oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
            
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
          case 'SelectCommonVehicleVendor':
          oGbThis.VVendor.Code = aSelectedRecords[0].Code;
          oGbThis.VVendor.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'Vendor';
          break;
          case 'select_Billing_party':
            oGbThis.pparty.Code = aSelectedRecords[0].Code;
            oGbThis.pparty.Text = aSelectedRecords[0].Text;
            sComboTargetId = 'party';
            break;
            case 'SelectGdmToBranch':
              oGbThis.TToBranch.Code = aSelectedRecords[0].Code;
              oGbThis.TToBranch.Text = aSelectedRecords[0].Text;
              sComboTargetId = 'ToBranch';
              break;
              case 'SelectGdmFromBranch':
                oGbThis.FFromBranch.Code = aSelectedRecords[0].Code;
                oGbThis.FFromBranch.Text = aSelectedRecords[0].Text;
                sComboTargetId = 'FromBranch';
                break;
                case 'SelectDepartment':
                  oGbThis.ddept.Code = aSelectedRecords[0].Code;
                  oGbThis.ddept.Text = aSelectedRecords[0].Text;
                  sComboTargetId = 'dept';
                  break;
          //SelectGdmFromBranch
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
        case 'SelectLocationMulti':
          oGbThis.location = oEmptyFk,
            oGbThis.selectedLocations = [];
          oGbThis.locationList = [];
          sFieldName = 'Location';
          break;
          case 'SelectCommonVehicleVendor':
            oGbThis.VVendor =oEmptyFk,
            sFieldName = 'Vendor';
            break;
            case 'SelectDepartment':
              oGbThis.ddept =oEmptyFk,
              sFieldName = 'dept';
              break;
           
            case 'select_Billing_party':
              oGbThis.pparty = oEmptyFk;
              sFieldName = 'party';
              break;
              case 'SelectGdmToBranch':
                oGbThis.TToBranch = oEmptyFk;
                sFieldName = 'ToBranch';
                break;
                case 'SelectGdmFromBranch':
                  oGbThis.FFromBranch = oEmptyFk;
                  sFieldName = 'FromBranch';
                  break;
        default:
      }
      return oPageFkFieldsKeys;
    }
   
    onSearchEntries(oEvent: any) {
      oGbThis.getDocketCostingReportData();
    }
   
    rowData: any[] = [];

getDocketCostingReportData(): void {
  const sGbComponentId = 'LGT_TOOLS';
  const sContext = 'executesp';

  const oInputParms: any = {
    sUmbrellaSearchText: oGbThis.SearchText || '%%',
    LoginBranch:oGbThis.oLogisticSessionData.LoginBranch.Code,
    FromDate: oGbThis.FromDate,
    ToDate: oGbThis.ToDate,
    FromBranch: oGbThis.FFromBranch.Code,
    ToBranch: oGbThis.TToBranch.Code,
    Party: oGbThis.pparty.Code,
    Vendor: oGbThis.VVendor.Code,
    dept: oGbThis.ddept.Code,
    CostingFilter: oGbThis.CostingFilter,
  };

  const oDataInPackets = {
    ProcedureName: 'lgt_sp_getLr_costingData_v2',
    Parms: JSON.stringify(oInputParms),
    SendSessionData: 'False',
  };

  oGbThis.oRestApiService.getPostApiResponse(
    sGbComponentId,
    sContext,
    oDataInPackets,
    true,
    (oApiResponse: any) => {

      const result = oApiResponse.oDataOutPackets.Result1 || [];
      this.rowData = this.prepareGridData(result);
      this.setupColumns();

    }
  );
}

prepareGridData(data: any[]) {
  const groups: any = {};
  const finalRows: any[] = [];

  this.summary = {
    docketCount: 0,
    tripCount: 0,
    totalDocketAmount: 0,
    totalCost: 0,
    profitAmount: 0,
    profitPercent: 0
  };


  data.forEach(row => {
    if (!groups[row.DocketNo]) {
      groups[row.DocketNo] = { totalCost: 0, totalLrAmount: 0, rows: [] };
    }
  
    if (!row.IsProvisional) {
      groups[row.DocketNo].totalCost += Number(row.Costing || 0);
    }
  
    if (groups[row.DocketNo].rows.length === 0) {
      groups[row.DocketNo].totalLrAmount = Number(row.TotalAmount || 0);
    }
  
    groups[row.DocketNo].rows.push(row);
  });
  
  Object.keys(groups).forEach(docket => {
    const g = groups[docket];

    g.totalCost = Number(g.totalCost.toFixed(2));
    g.totalLrAmount = Number(g.totalLrAmount.toFixed(2));

    const profit = Number((g.totalLrAmount - g.totalCost).toFixed(2));
    const profitPercent = Number(
      (g.totalLrAmount ? (profit / g.totalLrAmount) * 100 : 0).toFixed(2)
    );

    if (!this.shouldShowCosting(profit)) {
      return;
    }

    g.rows.forEach(r => finalRows.push({ ...r, isTotalRow: false }));

    this.summary.docketCount++;
    this.summary.tripCount += g.rows.length;
    this.summary.totalDocketAmount += g.totalLrAmount;
    this.summary.totalCost += g.totalCost;

    finalRows.push({
      DocketNo: `${docket}`,
      ReferenceNo: g.rows[0]?.ReferenceNo || '',
      
      LrFromBranch: '',
      LrDepartment: '',
      LrStatus: '',
      CurrentLocation: '',
      TotalWeight: '',
      CostingLabel: 'Total',
      Costing: g.totalCost,
      LHSNo: '',
      VendorName: '',
      FromBranch: '',
      ToBranch: '',
      LrCustomer:'',
      LrAmount: g.totalLrAmount,
      Profit: profit,
      ProfitPercent: profitPercent,
      isTotalRow: true
    });

    this.summary.profitAmount += profit;
  });

  this.summary.totalDocketAmount = Number(this.summary.totalDocketAmount.toFixed(2));
  this.summary.totalCost = Number(this.summary.totalCost.toFixed(2));
  this.summary.profitAmount = Number(this.summary.profitAmount.toFixed(2));

  this.summary.profitPercent = Number(
    (this.summary.totalDocketAmount
      ? (this.summary.profitAmount / this.summary.totalDocketAmount) * 100
      : 0
    ).toFixed(2)
  );

  return finalRows;
}

shouldShowCosting(profit: number): boolean {
  if (this.CostingFilter === 'Positive') {
    return profit >= 0;
  }

  if (this.CostingFilter === 'Negative') {
    return profit < 0;
  }

  return true;
}

setupColumns() {
  this.columnDefs = [
    // {
    //   field: 'LrDepartment',
    //   headerName: 'Department',
    //   width:125,

    //   cellRenderer: p => p.data?.isTotalRow ? '' : p.value
    // },
    // {
    //   field: 'LrFromBranch',
    //   headerName: 'From Branch',
    //   width:125,

    //   cellRenderer: p => p.data?.isTotalRow ? '' : p.value
    // },
    {
      headerName: 'OU',
      width: 170,
      //cellStyle: { paddingLeft: '50px', textAlign: 'center' },
      valueGetter: p => {
        if (p.data?.isTotalRow) return '';
        return `${p.data.LrDepartment} | ${p.data.LrFromBranch}`;
      }
  //     // Center the cell text
  // ,cellStyle: { textAlign: 'center' },
  // headerClass: 'ag-header-cell-label-center'
    },
    
    
    {
      field: 'DocketNo',
      headerName: 'Docket No',
      width:105,

      //cellRenderer: p => p.data?.isTotalRow  ? p.value : p.value
      cellRenderer: p => p.data?.isTotalRow
      ? `<b style="color:#000;">${p.value}</b>`
      : p.value
    },
    {
      field: 'ReferenceNo',
      headerName: 'Reference No',
      width: 130,
      cellRenderer: p => p.data?.isTotalRow
        ? `<b style="color:#000;">${p.value || ''}</b>`
        : (p.value || '')
    },
    
     {
      headerName: 'Docket Route',
      width: 175,
      valueGetter: p => {
        if (p.data?.isTotalRow) return '';
        return `${p.data.LrFromCity}-${p.data.LrToCity}`;
      }
    },
     {
      headerName: ' Manual Docket No',
      width: 175,
      valueGetter: p => {
        if (p.data?.isTotalRow) return '';
        return p.data.manualDocketNo || '';
      }
    },
    
    //  {
    //   field: 'manualDocketNo',
    //   headerName: 'Manual Docket No',
    //   width:115,
    //   cellRenderer: p => p.data?.isTotalRow ? '' : p.value
    // },
    {
      field: 'DocketDate',
      headerName: 'Docket Date',
      width:115,
      cellRenderer: p => p.data?.isTotalRow ? '' : p.value
    },
   
    {
      field: 'CostingLabel',
      headerName: '',
      width: 80,
      cellRenderer: p => p.data?.isTotalRow
        ? `<b style="font-size:14px; color:#000;">${p.value}</b>`
        : ''
    },
    
{
  field: 'LrAmount',
  //headerName: 'Amount',
  headerName: 'Revenue Amount',
  //
  width:150,

  cellRenderer: p => p.data?.isTotalRow
    ? `<b style="color:#000;">${p.value}</b>`
    : ''
},
    // {
    //   field: 'CostingLabel',
    //   headerName: '',
    //   width: 80,
    //   cellRenderer: p => p.data?.isTotalRow
    //     ? `<b style="font-size:14px; color:#000;">${p.value}</b>`
    //     : ''
    // },

    {
      field: 'Costing',
      //headerName: 'Costing',
      headerName: 'Cost to Caper',
      width: 125,

      cellRenderer: p => p.data?.isTotalRow
        ? `<b style="font-size:14px; color:#000;">${p.value}</b>`
        : p.value
    },

// {
//   field: 'Profit',
//   headerName: 'Profit',
//   width: 105,

//   cellRenderer: p => {
//     if (!p.data?.isTotalRow) return '';

//     const color = p.value < 0 ? 'red' : 'green';
//     return `<b style="color:${color};">${p.value}</b>`;
//   }
// },

// {
//   field: 'ProfitPercent',
//   headerName: 'Profit %',
//   width: 105,
//   cellRenderer: p => {
//     if (!p.data?.isTotalRow) return '';

//     const profit = p.data?.Profit ?? 0;
//     const color = profit < 0 ? 'red' : 'blue';

//     return `<b style="color:${color};">${p.value}%</b>`;
//   }
// }
{
  field: 'Profit',
  headerName: 'Profit',
  width: 155,
  cellRenderer: p => {
    if (!p.data?.isTotalRow) return '';

    const profit = p.value ?? 0;
    const percent = p.data?.ProfitPercent ?? 0;
    const color = profit < 0 ? 'red' : 'green';

    return `<b style="color:${color};">
      ${profit} (${percent}%)
    </b>`;
  }
}

,
    {
      field: 'LHSNo',
      headerName: 'Trip No',
      width: 150,
      cellRenderer: p => p.value === 'Provisional'
        ? `<b style="color:#8a5b00;">${p.value}</b>`
        : (p.value || '')
    },
    { field: 'TripDate', headerName: 'Trip Date',  width: 120,},
    { field: 'VendorName', headerName: 'Vendor Name' ,width: 130,},
    { field: 'FromBranch', headerName: 'Trip OU' ,  width: 130,},
    { field: 'ToBranch', headerName: 'Trip To Branch' ,  width: 140,},
   // { field: 'LrFromCity', headerName: 'Dkt FromCity' , width: 115,},
    // { field: 'LrToCity', headerName: 'Dkt ToCity',width: 115,},
     { field: 'LrCustomer', headerName: 'customer',width: 150,},

    {
      field: 'LrStatus',
      headerName: 'Docket Status',
      width: 125,
      cellRenderer: p => p.data?.isTotalRow ? '' : (p.value || '')
    },
    {
      field: 'CurrentLocation',
      headerName: 'Current Location',
      width: 145,
      cellRenderer: p => p.data?.isTotalRow ? '' : (p.value || '')
    },
  ];
}



handleExportList(): void {
  const originalData = [];
  const exportRows: any[] = [];

  // Save original grid data
  oGbThis.agGrid.api.forEachNode(node => {
    if (node.data) originalData.push(node.data);
  });

  // Prepare export-only rows
  oGbThis.agGrid.api.forEachNodeAfterFilterAndSort((node) => {
    if (!node.data) return;

    const row = { ...node.data };

    delete row.OU;

    row['Department'] = row.LrDepartment || '';
    row['Dkt From Branch'] = row.LrFromBranch || '';

    if (row.isTotalRow) {
      row.Profit = `${row.Profit ?? 0}(${row.ProfitPercent ?? 0}%)`;
    } else {
      row.Profit = '';
    }

    exportRows.push(row);
  });

  oGbThis.agGrid.api.setRowData(exportRows);

  oGbThis.agGrid.api.exportDataAsCsv({
    fileName: 'Docket_Costing.csv'
  });

  //  Restore original grid
  oGbThis.agGrid.api.setRowData(originalData);
}

handleExportList3012(): void {
  oGbThis.agGrid.api.exportDataAsCsv({
    fileName: 'Docket_Costing.csv',
    allColumns: true,            
    columnKeys: this.columnDefs.map(col => col.field), 
    processCellCallback: (params) => {
      
      if (params.node.data?.isTotalRow) {
        return params.value; 
      }
      return params.value;
    }
  });
}
exportToExcel() {
  if (this.agGrid && this.agGrid.api) {
    this.agGrid.api.exportDataAsExcel({
      fileName: 'DocketCostingReport.xlsx',
      sheetName: 'Report',
      allColumns: true, 
    });
  }
}
handleExportCsv(): void {
  this.agGrid.api.exportDataAsCsv({
    fileName: 'DocketCostingReport.csv',
    allColumns: true,     // export all columns, including hidden ones if needed
    onlySelected: false,  // export all rows
  });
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
  
   
  
    formatHeaderName(key: string): string {
      return key.replace(/([a-z])([A-Z])/g, '$1 $2');
    }
  
    isDateColumn(header: string): boolean {
      return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
    }

    formatDisplayDate(dDate: any): string {
      return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
    }


}
