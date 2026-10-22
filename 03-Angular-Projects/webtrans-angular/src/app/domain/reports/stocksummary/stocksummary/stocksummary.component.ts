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
  selector: 'app-stocksummary',
  templateUrl: './stocksummary.component.html',
  styleUrls: ['./stocksummary.component.css']
})
export class StocksummaryComponent implements OnInit {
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
  LrOpStatus: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignor: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignee: ObjectReference = { "Code": "-1", "Text": "" };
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
    minWidth: 200,
  };
  //agGrid
  branch: ObjectReference = { "Code": "-1", "Text": "" };
  customer:ObjectReference = { "Code": "-1", "Text": "" };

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
  @ViewChildren('Consignor,Branch,Consignee,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    // Set default date range
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 6); // Includes today, so go back 6 days

    oGbThis.FromDate = sevenDaysAgo.toISOString().slice(0, 10); // Format: YYYY-MM-DD
    oGbThis.ToDate = today.toISOString().slice(0, 10);
    // const today = new Date();
    // const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);

    // oGbThis.FromDate = firstDayOfMonth.toISOString().slice(0, 10); // Format: YYYY-MM-DD
    // oGbThis.ToDate = today.toISOString().slice(0, 10);

    oGbThis.getEntryPageData();
    oGbThis.getTripReportData();
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.rowData = [];
    oGbThis.getTripReportData();
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS,DEPARTMENT",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.branchList = [{ Code: "-1", Text: "All Select " }];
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
  clearselectedBranch() {
    oGbThis.selectedBranch = ["-1"];
    oGbThis.branchList = [{ Code: "-1", Text: "Select All" }];
    oGbThis.branch.Code = '';
    oGbThis.branch.Text = '';

  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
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
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'selectparty_customer':
        
        oGbThis.customer.Code = aSelectedRecords[0].Code;
        oGbThis.customer.Text = aSelectedRecords[0].Text;
        console.log("Selected Customer",oGbThis.customer )
        sComboTargetId = 'Customer';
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
      case 'selectparty_customer':
        //oGbThis.transporter = '',
        oGbThis.customer= oEmptyFk,
        sFieldName = 'Customer';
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
  onSearchEntries() {
    oGbThis.getTripReportData();
    if (!oGbThis.customer || !oGbThis.customer.Code || oGbThis.customer.Code === "-1" || oGbThis.customer.Code === 0) {
      alert("Please select Customer");   // or use toast/snackbar
      return; // stop here
    }
  }
  onSearchInputChange(){
    oGbThis.getTripReportData();

  }
  getTripReportData(): void {
    
  
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp';

    const oInputParms: any = {
      dFromDate: oGbThis.FromDate || null, // Or use actual bound date
      dToDate: oGbThis.ToDate || null,
      // sOpr: 'report',
      //sTransporterRowId: oGbThis.selectedTransporterRowId || '', // optional
      //iLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser.Code,
      ///iLoginBranchRowId: oGbThis.oLogisticSessionData.LoginBranch.Code,
      //sSegmentRowId: oGbThis.LrOpStatus.Code ||null,
      BranchId: (oGbThis.selectedBranch.length > 0) ? oGbThis.branch.Code : '',
      nCustomerRowId: oGbThis.customer.Code,
     // sUmbrellaSearchText: `${this.SearchText}`,
     //Transporter:oGbThis.transporter.Code,


    };
    console.log('Input Parameters for getTripReportData:', oInputParms);
    const oDataInPackets = {
      ProcedureName: 'lgt_Usp_Stock_Summary',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False',
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      if (!result.length) return;

      const excludeFields = ['RowId', 'url'];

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

    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Stock Summary Report');
  }


  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
}


