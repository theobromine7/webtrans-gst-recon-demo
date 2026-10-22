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


let sGbComponentId = 'LGT_PART';  
let oGbThis: any = null;

@Component({
  selector: 'app-inventory-report',
  templateUrl: './inventory-report.component.html',
  styleUrls: ['./inventory-report.component.css']
})
export class InventoryReportComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('Category,Customer,partnumber', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,


  ) { }
  category: ObjectReference = { "Code": "-1", "Text": "" };
  partnumber: ObjectReference = { "Code": "-1", "Text": "" };
  // Dropdown values defined in TS ONLY
stockStatusList = [
  { value: "IN_STOCK", text: "In Stock" },
  { value: "LOW_STOCK", text: "Low Stock" },
  { value: "OUT_OF_STOCK", text: "Out of Stock" }
];

// Selected value
selectedStockStatus: string = "";
categorySearchText: string = ""; 
partnumbaersearchtext: string = "";

  selectedCustomer: string[] = [];
  customerList: ObjectReference[] = [];
  Customer_Text: string = '';
  Customer_Code: number = 0;
  Fromdate: any = '';
  Todate: any = '';
  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenReceiptList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfReceiptEntriedLoaded: number = 0;
  oReceiptList: any[] = [{}];
  recSearchText: string = '';
itemSearchText: string = '';
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: false,
    resizable: true,
    sortable: true,
    filter: false,
    minWidth: 350,
  };
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getInventoryListData()
    console.log("Logistics Session Date:-",oGbThis.oLogisticSessionData);
  }
  ngAfterViewChecked() {
    oGbThis = this;
  
      if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
        console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
        oGbThis.nComboSetupStage = 1;
          oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
          oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack,oGbThis.comboDialogResetValueCallBack);
           }
    if (oGbThis.lIsShowOpenReceiptList) {
      $('#OpenReceiptViewList').removeClass('add-pointer');
      $('#ClosedReceiptViewList').addClass('add-pointer');
    } else {
      $('#OpenReceiptViewList').addClass('add-pointer');
      $('#ClosedReceiptViewList').removeClass('add-pointer');
    }
  }


  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelecCategoryForItemMaster':
        //oGbThis.Category_name = '',
        oGbThis.category = oEmptyFk,
          sFieldName = 'Category_name';
        break;
        case 'SelectPart_numberforinventory':
          //oGbThis.Category_name = '',
          oGbThis.partnumber = oEmptyFk,
            sFieldName = 'part_number';
          break;
        

      default:
    }


    return oPageFkFieldsKeys;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {

              case 'SelecCategoryForItemMaster':
        //oSearchDataSpec.CustomSearchParms['nCategory_name'] =  oGbThis.category.Code;
        break;
        case 'SelectPart_numberforinventory':
          //oSearchDataSpec.CustomSearchParms['nCategory_name'] =  oGbThis.category.Code;
          break;


      
    }
    return oSearchDataSpec;
  }
 

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

        
        
      case 'SelecCategoryForItemMaster':{
        oGbThis.category.Code = aSelectedRecords[0].Code;
        oGbThis.category.Text = aSelectedRecords[0].Text;
        console.log("Selected Category", oGbThis.category);
        sComboTargetId = 'Category';
        break;

        
      }
      case 'SelectPart_numberforinventory':{
        oGbThis.partnumber.Code = aSelectedRecords[0].Code;
        oGbThis.partnumber.Text = aSelectedRecords[0].Text;
        console.log("Selected partnumber", oGbThis.partnumber);
        sComboTargetId = 'part_number';
        break;

        
      }
    }
  }
  onStockStatusChange() {
    console.log("Selected Stock Status:", this.selectedStockStatus);
    this.getInventoryListData(); 
  }
  
  onClickTab(oEvent: any) {
    let lReloadReceiptViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenReceiptViewList') && (!oGbThis.lIsShowOpenReceiptList)) {
      lReloadReceiptViewList = true;
    } else if ((oEvent.target.id !== 'OpenReceiptViewList') && (oGbThis.lIsShowOpenReceiptList)) {
      lReloadReceiptViewList = true;
    }

    oGbThis.lIsShowOpenReceiptList = (oEvent.target.id === 'OpenReceiptViewList') ? true : false;
    if (lReloadReceiptViewList) {
      oGbThis.oReceiptList = [];
      oGbThis.getInventoryListData();
    }
  }
  onSearchReceiptEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getInventoryListData();
  }
  onSearchClick(): void {
    
    console.log("Search button clicked. Filtering data...");
    oGbThis.getInventoryListData();
  }
  onClickGoToReceiptEntry(sEntityRowId: any) {
    let sRoutePath: string = "PartEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  onSearchInputChange() {
    oGbThis.getInventoryListData();

  }

    getInventoryListData(): void {
       let lReadyToCallApi = false, sContext = 'executesp',
         oInputParms: any = {
          //nCategory_name : oGbThis.category.Code,
          nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,
          nLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
          sItemSearch: oGbThis.itemSearchText || null,
          // sCategorySearch: oGbThis.category.Text || null, 
          sCategorySearch: oGbThis.category.Text ? oGbThis.category.Text.trim() : null,
          sPartnumberSearch: oGbThis.partnumber.Text ? oGbThis.partnumber.Text.trim() : null,
         
          sUmbrellaSearchText: `%${oGbThis.recSearchText}%`,
          lIsShowOpenReceiptList: '',
          sStockStatus: this.selectedStockStatus || null 
         },
         oDataInPackets: any = {
           "ProcedureName": "lgt_sp_inventory_report_list",
           "Parms": JSON.stringify(oInputParms),
           "SendSessionData": "false"
         };
       console.log("oDataInPackets", oDataInPackets)
       oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
         const result = oApiResponse.oDataOutPackets.Result1 || [];
         oGbThis.rowData = result;
         console.log("result", result)
         if (!result.length) return;
         const excludeFields = ['RowId'];
         const dynamicCols: ColDef[] = Object.keys(result[0])
           .filter(key => !excludeFields.includes(key)).map((key) => {
   
             const isDate = oGbThis.isDateColumn(key);
             return {
               headerName: oGbThis.formatHeaderName(key),
               field: key,
   

             };
           });
        //  oGbThis.columnDefs = [
        //    {
        //     //  headerName: 'Action',
        //     //  field: 'edit',
        //      width: 20,
        //      minWidth: 20,
        //      pinned: 'left',
           
        //      onCellClicked: (params) => oGbThis.onClickGoToReceiptEntry(params.data?.RowId),
        //      sortable: false,
        //      filter: false,
        //    },
        //    ...dynamicCols,
        //  ];
        oGbThis.columnDefs = [...dynamicCols];
   
         // Auto-size columns
         setTimeout(() => {
           const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
           oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
         }, 200);
   
         oGbThis.lPageDataLoaded = Promise.resolve(true);
       });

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
    addDebugInfo(sDebugText: string) {
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
    }
    handleExportList(): void {
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'InventoryReport');
    } 


}
