import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';   // Receipt Entry and View list both
let oGbThis: any = null;
@Component({
  selector: 'app-loading-sheet-view-list',
  templateUrl: './loading-sheet-view-list.component.html',
  styleUrls: ['./loading-sheet-view-list.component.css']
})
export class LoadingSheetViewListComponent implements OnInit {

//   @ViewChild('agGrid') agGrid!: AgGridAngular;
//    constructor(
//      private oActivatedRoute: ActivatedRoute,
//      private oRouter: Router,
//      public oRestApiService: RestApiService,
//      public oRafaiOrmWrapper: RafaiOrmWrapper,
//      private oComboDialogService: ComboDialogService,
//      private oRenderer: Renderer2,
//      private oManageClientData: ManageClientData,
//      private oLocalStorageService: LocalStorageService,
//      public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
 
//    ) { }
//    Fromdate: any = '';
//    Todate: any = '';
//    sGbLegacySessionId: string = '';
//    sGbEntityRowId: string = '-1';
//    lIsShowOpenReceiptList: boolean = true;
//    sUmbrellaSearchText: string = '';
//    lIsProcessEnterKey: boolean = true;
//    nNoOfReceiptEntriedLoaded: number = 0;
//    oReceiptList: any[] = [{}];
//    recSearchText: string = '';
//    columnDefs: ColDef[] = [];
//    rowData: any[] = [];
//    defaultColDef: ColDef = {
//      floatingFilter: true,
//      resizable: true,
//      sortable: true,
//      filter: true,
//      minWidth: 300,
//    };
//    ngOnInit(): void {
//      oGbThis = this;
 
//      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
//        oGbThis.sGbLegacySessionId = params['LegacySessionId'];
//      });
 
//      oGbThis.getListData()
//    }
 
//    ngAfterViewChecked() {
//      if (oGbThis.lIsShowOpenReceiptList) {
//        $('#OpenReceiptViewList').removeClass('add-pointer');
//        $('#ClosedReceiptViewList').addClass('add-pointer');
//      } else {
//        $('#OpenReceiptViewList').addClass('add-pointer');
//        $('#ClosedReceiptViewList').removeClass('add-pointer');
//      }
//    }
 
//    onClickTab(oEvent: any) {
//      let lReloadReceiptViewList: boolean = false, sClickedTabId: string = oEvent.target.id;
 
//      if ((sClickedTabId === 'OpenReceiptViewList') && (!oGbThis.lIsShowOpenReceiptList)) {
//        lReloadReceiptViewList = true;
//      } else if ((oEvent.target.id !== 'OpenReceiptViewList') && (oGbThis.lIsShowOpenReceiptList)) {
//        lReloadReceiptViewList = true;
//      }
 
//      oGbThis.lIsShowOpenReceiptList = (oEvent.target.id === 'OpenReceiptViewList') ? true : false;
//      if (lReloadReceiptViewList) {
//        oGbThis.oReceiptList = [];
//        oGbThis.getListData();
//      }
//    }
 
//    onSearchReceiptEntries(oEvent: any) {
//      oGbThis.lIsProcessEnterKey = false;
//      oGbThis.getListData();
//    }
//    onSearchClick(): void {
//      console.log("Search button clicked. Filtering data...");
//      oGbThis.getListData();
//    }
//    onClickGoToEntry(sEntityRowId: any) {
//      let sRoutePath: string = "LoadingSheetEntry";
 
//      oGbThis.oRouter.navigate([sRoutePath], {
//        queryParams:
//          { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
//        queryParamsHandling: null
//      }
//      );
//    }
//    onSearchInputChange() {
//      oGbThis.getListData();
 
//    }
//    getListData(): void {
//      let lReadyToCallApi = false, sContext = 'executesp',
//        oInputParms: any = {
//          FromDate: oGbThis.Fromdate ,
//          ToDate: oGbThis.Todate,
//          "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
//          // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
//          "lIsShowOpenReceiptList": oGbThis.lIsShowOpenReceiptList.toString()
//        },
//        oDataInPackets: any = {
//          "ProcedureName": "lgt_sp_getLoadingSheetList",
//          "Parms": JSON.stringify(oInputParms),
//          "SendSessionData": "true"
//        };
//      console.log("oDataInPackets", oDataInPackets)
//      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
//        const result = oApiResponse.oDataOutPackets.Result1 || [];
//        oGbThis.rowData = result;
//        console.log("result", result)
//        if (!result.length) return;
//        const excludeFields = ['RowId'];
//        const dynamicCols: ColDef[] = Object.keys(result[0])
//          .filter(key => !excludeFields.includes(key)).map((key) => {
 
//            const isDate = oGbThis.isDateColumn(key);
//            return {
//              headerName: oGbThis.formatHeaderName(key),
//              field: key,
 
//              valueFormatter: isDate
//                ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
//                : undefined,
//            };
//          });
//        oGbThis.columnDefs = [
//          {
//            headerName: 'Action',
//            field: 'edit',
//            width: 20,
//            minWidth: 20,
//            pinned: 'left',
//            cellRenderer: () => `
//                              <span style="cursor: pointer;">
//                                <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
//                              </span>`,
//            onCellClicked: (params) => oGbThis.onClickGoToEntry(params.data?.RowId),
//            sortable: false,
//            filter: false,
//          },
//          ...dynamicCols,
//        ];
 
//        // Auto-size columns
//        setTimeout(() => {
//          const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
//          oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
//        }, 200);
 
//        oGbThis.lPageDataLoaded = Promise.resolve(true);
//      });
 
 
 
//    }
//    formatHeaderName(key: string): string {
//      return key.replace(/([a-z])([A-Z])/g, '$1 $2');
//    }
 
//    isDateColumn(header: string): boolean {
//      return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
//    }
//    formatDisplayDate(dDate: any): string {
//      return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
//    }
//    addDebugInfo(sDebugText: string) {
//      oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
//    }
//    handleExportList(): void {
//      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'RouteList');
//    }
//  }
selectedApprovalType:boolean;

    oLhsList: any[] = [{}];
    originalLhsList:any[] = [{}];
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
  @ViewChildren('CustomerName', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenCreditInvoiceList: boolean = true;
  sUmbrellaSearchText: string = '';
  oCreditInvoiceList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  lIsProcessEnterKey: boolean = true;
  nComboSetupStage: number = 0;
  nNoOfLhsEntriedLoaded: number = 0;
  nNoOfCreditInvoiceEntriedLoaded: number = 0;
  party: ObjectReference = { "Code": "-1", "Text": "" };
  mode: ObjectReference = { "Code": "-1", "Text": "" };
  fromDate: string = '';
  toDate: string = '';
  ngOnInit(): void {
    oGbThis = this;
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
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getCreditEntryPageData();
    oGbThis.getCreditInvoiceListData();
    oGbThis.showGridContent(true);
    oGbThis.getListData(true);
  }
  showGridContent(selectedValue: boolean): void {
    oGbThis.getListData(selectedValue);
    
    const gridContents = document.querySelectorAll('.grid-content') as NodeListOf<HTMLElement>;
    gridContents.forEach((div: HTMLElement) => {
      div.style.display = 'none';
    });
    this.selectedApprovalType = selectedValue;

   
    if (selectedValue) {
      const selectedElement = document.getElementById(selectedValue ? 'true' : 'false');
      if (selectedElement) {
        selectedElement.style.display = 'block';
      }
    }
  }
  handleExportLhsList(): void {
    if( this.selectedApprovalType==true){
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(this.oLhsList, 'CreditInvoice_Open');
    }
    else
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(this.oLhsList, 'CreditInvoice_Closed');
  }
  // ngAfterViewChecked() {
  //   if (oGbThis.lIsShowOpenCreditInvoiceList) 
  //   {
  //       $('#OpenCreditInvoiceViewList').removeClass('add-pointer');
  //       $('#ClosedCreditInvoiceViewList').addClass('add-pointer');
  //   } 
  //   else {
  //       $('#OpenCreditInvoiceViewList').addClass('add-pointer');
  //       $('#ClosedCreditInvoiceViewList').removeClass('add-pointer');
  //   }        
  // }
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


  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    console.log("oSessionData", oSessionData)

    switch (oSearchDataSpec.ConfigId) {


      case 'SelectGdmVehicle':
        //oSearchDataSpec.UserSearchText =  oSearchDataSpec.UserSearchText + '%';      
       // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(oSessionData.LoginBranch.Code);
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

      case 'SelectGdmVehicle':

        oGbThis.party.Code = aSelectedRecords[0].Code;
        oGbThis.party.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustomerName';
        break;
      case 'CustomerName':


        break;
      case 'SelectGcListAvailableforCreditInvoice':

        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    oGbThis.addDebugInfo(sShowInDebug);
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectGdmVehicle':
        oGbThis.party = oEmptyFk;
        sFieldName = 'CustomerName';
        break

      default:
    }
    return oPageFkFieldsKeys;
  }
  onClickTab1(oEvent: any) {
    let lReloadCreditInvoiceViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenCreditInvoiceViewList') && (!oGbThis.lIsShowOpenCreditInvoiceList)) {
      lReloadCreditInvoiceViewList = true;
    } else if ((oEvent.target.id !== 'OpenCreditInvoiceViewList') && (oGbThis.lIsShowOpenCreditInvoiceList)) {
      lReloadCreditInvoiceViewList = true;
    }

    oGbThis.lIsShowOpenCreditInvoiceList = (oEvent.target.id === 'OpenCreditInvoiceViewList') ? true : false;
    if (lReloadCreditInvoiceViewList) {
      oGbThis.oCreditInvoiceList = [];
      oGbThis.getCreditInvoiceListData();
    }
  }

  onSearchCreditInvoiceEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getCreditInvoiceListData();
  }

  onClickGoToEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "LoadingSheetEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  getCreditEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    //LGT_CASH_PRINT_URL
    let oDataInPackets: any = {
      "AppVariableNames": "JWF_GST_STATE_COMPARE,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_INVOICE_PRINT_URL,LGT_LR_PAGE_URL",
      "AppListRefNames": "LR_BILLING_STATUS,TRANSPORT_MODE",
      "EntityRowId": '-1'
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      console.log("PrintPath", oGbThis.oAppVariables);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oCreditInvoiceDataEntity = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDataEntity"]);
      oGbThis.oCreditInvoiceDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDetailsEmptyRecord"]);
      oGbThis.oCreditInvoiceChargeDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceChargeDetailEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);


      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  onClickTab(oEvent: any) {
    let lReloadLhsViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenLhsViewList') && (!oGbThis.lIsShowOpenLhsList)) {
      lReloadLhsViewList = true;
    } else if ((oEvent.target.id !== 'OpenLhsViewList') && (oGbThis.lIsShowOpenLhsList)) {
      lReloadLhsViewList = true;
    }

    oGbThis.lIsShowOpenLhsList = (oEvent.target.id === 'OpenLhsViewList') ? true : false;
    if (lReloadLhsViewList) {
      oGbThis.oLhsList = [];
      oGbThis.getListData();
    }
  }
  onSearchChange() {
    oGbThis.getListData(this.selectedApprovalType);
  }

  onSearchLhsEntries(oEvent: any) {
    this.getListData();
  }
 
  onClickPrintCreditInvoice(challanNo: string, docType: string): void {
    let sCreditInvoicePrintUrl: string = oGbThis.oAppVariables['LGT_INVOICE_PRINT_URL'];

    if (!docType) {
      docType = 'Credit_DOC'; // Default fallback
    }

    sCreditInvoicePrintUrl = sCreditInvoicePrintUrl
      .replace('{0}', challanNo)
      .replace('{1}', docType);

    oGbThis.addDebugInfo(sCreditInvoicePrintUrl);
    window.open(sCreditInvoicePrintUrl);
  }

  handleExportIndentList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oCreditInvoiceList, 'Creditinvoince List');
  }
  getCreditInvoiceListData(): void {
    let lReadyToCallApi = false, sContext = 'GetViewList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "TransportMode": oGbThis.mode.Code,
        "party": oGbThis.party.Code,
        "lIsShowOpenCreditInvoiceList": oGbThis.lIsShowOpenCreditInvoiceList.toString(),
        "fromDate": oGbThis.fromDate,  
        "toDate": oGbThis.toDate       
      },
      oDataInPackets: any = { "CreditInvoiceViewListSearchParms": JSON.stringify(oInputParms) };
    console.log("oInputParms", oInputParms)

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oCreditInvoiceList = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceList"]);
      console.log('oGbThis.oCreditInvoiceList:' + oGbThis.oCreditInvoiceList);
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfCreditInvoiceEntriedLoaded = oGbThis.oCreditInvoiceList.length;
      console.log('oGbThis.nNoOfCreditInvoiceEntriedLoaded:' + oGbThis.nNoOfCreditInvoiceEntriedLoaded);
    });

  }
 
  getListData(lIsShowOpenList: boolean = true): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sContext = 'executesp';
  
    const oInputParms: any = {
      sUmbrellaSearchText: oGbThis.sUmbrellaSearchText || '%', 
      TransportMode: oGbThis.mode?.Code ?? -1,
      Vehicle: oGbThis.party?.Code ?? -1,
      fromDate: oGbThis.fromDate || null,
      toDate: oGbThis.toDate || null,
      lIsShowOpenList: lIsShowOpenList,
      nLoginUser: 1,
      nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code
    };
  
    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_getLoadingSheetList',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };
  
    console.log('SP Params:', oInputParms);
  
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
  
        const result = oApiResponse?.oDataOutPackets?.Result1 || [];
        oGbThis.rowData = result;
  
        if (!result.length) {
          oGbThis.columnDefs = [];
          return;
        }
  
        // ❌ Fields we never want to show
        const excludeFields = ['PrintPath', 'StatusRef','RowId'];
  
        const dynamicCols: ColDef[] = Object.keys(result[0])
          .filter(key => !excludeFields.includes(key))
          .map(key => {
            const isDate = key === 'CreateDate';
  
            return {
              headerName: oGbThis.formatHeaderName(key),
              field: key,
              filter: 'agTextColumnFilter',
              valueFormatter: isDate
                ? (params) =>
                    params.value
                      ? oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                      : ''
                : undefined
            };
          });
  
        // ✅ Action column (ONLY edit)
        oGbThis.columnDefs = [
          {
            headerName: 'Action',
            width: 80,
            pinned: 'left',
            sortable: false,
            filter: false,
            cellRenderer: () =>
              `<i class="mdi mdi-pencil text-primary"
                  title="View / Edit"
                  style="font-size:18px;cursor:pointer;"></i>`,
            onCellClicked: (params: any) => {
              oGbThis.onClickGoToEntry(null, params.data?.RowId); 
            }
          },
          ...dynamicCols
        ];
  
        setTimeout(() => {
          const allCols =
            oGbThis.agGrid.columnApi
              ?.getAllColumns()
              ?.map(col => col.getColId()) || [];
          oGbThis.agGrid.columnApi.autoSizeColumns(allCols);
        }, 200);
      }
    );
  }
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }



}
