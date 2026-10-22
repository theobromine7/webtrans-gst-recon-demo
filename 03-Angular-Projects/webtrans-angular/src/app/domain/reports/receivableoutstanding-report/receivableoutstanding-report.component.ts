import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';




let sGbComponentId = 'LGT_PART';  
let oGbThis: any = null;
@Component({
  selector: 'app-receivableoutstanding-report',
  templateUrl: './receivableoutstanding-report.component.html',
  styleUrls: ['./receivableoutstanding-report.component.css']
})
export class ReceivableoutstandingReportComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('Category', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  constructor(
    private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
   public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oLocalStorageService: LocalStorageService,

  ) { }
  selectedStockStatus: string = "";
  category: ObjectReference = { "Code": "-1", "Text": "" };
categorySearchText: string = ""; 
partnumbaersearchtext: string = "";

  selectedCustomer: string[] = [];
  customerList: ObjectReference[] = [];
  Customer_Text: string = '';
  Customer_Code: number = 0;
  Fromdate: any = '';
  Todate: any = '';
  To_date: any = '';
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
    minWidth: 300,
  };
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  private formatDateForSP(value: any): string | null {
    if (!value) return null;
  
    // value already comes as yyyy-MM-dd from input[type=date]
    const [yyyy, mm, dd] = value.split('-');
    return `${mm}/${dd}/${yyyy}`; // EXACT SP FORMAT
  }
  
 ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    this.Fromdate = '2021-01-01';   // yyyy-MM-dd (input[type=date] format)

    // Current date
    const today = new Date().toISOString().substring(0, 10);
    this.Todate = today;
    this.To_date = today;
  
    this.getReceivableListListData();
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
      case 'SelectLedgerFoPayableReport':
        //oGbThis.Category_name = '',
        oGbThis.category = oEmptyFk,
          sFieldName = 'Category_name';
        break;


      default:
    }


    return oPageFkFieldsKeys;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {

              case 'SelectLedgerFoPayableReport':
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


      case 'SelectLedgerFoPayableReport':{
        oGbThis.category.Code = aSelectedRecords[0].Code;
        oGbThis.category.Text = aSelectedRecords[0].Text;
        console.log("Selected Category", oGbThis.category);
        sComboTargetId = 'Category';
        break;

        
      }

    }
  }
  onStockStatusChange() {
    console.log("Selected Stock Status:", this.selectedStockStatus);
    this.getReceivableListListData(); 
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
      oGbThis.getReceivableListListData();
    }
  }
  onSearchReceiptEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getReceivableListListData();
  }
  onSearchClick(): void {
    
    console.log("Search button clicked. Filtering data...");
    oGbThis.getReceivableListListData();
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
    oGbThis.getReceivableListListData();

  }

    getReceivableListListData(): void {

      const fromDate = this.formatDateForSP(this.Fromdate);
      const toDate   = this.formatDateForSP(this.Todate);
      const toDateFinal = this.formatDateForSP(this.To_date);
       let lReadyToCallApi = false, sContext = 'executesp',
         oInputParms: any = {

          FromDate: fromDate,
          ToDate: toDate,
          To_Date: toDateFinal,
          LedgerRowId: oGbThis.category?.Code !== '-1' ? +oGbThis.category.Code : null,
         },
         oDataInPackets: any = {
           "ProcedureName": "lgt_sp_ReceivableOutestandingReport",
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
         oGbThis.columnDefs = [
           {
            //  headerName: 'Action',
            //  field: 'edit',
             width: 20,
             minWidth: 20,
             pinned: 'left',
           
             onCellClicked: (params) => oGbThis.onClickGoToReceiptEntry(params.data?.RowId),
             sortable: false,
             filter: false,
           },
           ...dynamicCols,
         ];
   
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
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'ReceivableOutstanding');
    }


}
