// import { Component, OnInit } from '@angular/core';

// @Component({
//   selector: 'app-paymentlistold',
//   templateUrl: './paymentlistold.component.html',
//   styleUrls: ['./paymentlistold.component.css']
// })
// export class PaymentlistoldComponent implements OnInit {

//   constructor() { }

//   ngOnInit(): void {
//   }

// }
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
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
  selector: 'app-paymentlistold',
  templateUrl: './paymentlistold.component.html',
  styleUrls: ['./paymentlistold.component.css']
})
// export class PaymentlistoldComponent
export class PaymentlistoldComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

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

  ) { }
  Fromdate: any = '';
  Todate: any = '';
  sGbLegacySessionId:string = '';
  sGbEntityRowId:string = '-1';
  lIsShowOpenReceiptList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfReceiptEntriedLoaded: number = 0;
  oReceiptList: any[] = [{}];  
  recSearchText: string = '';

   //agGrid
   columnDefs: ColDef[] = [];
   rowData: any[] = [];
   defaultColDef: ColDef = {
     floatingFilter: true,
     resizable: true,
     sortable: true,
     filter: true,
     minWidth: 300,
   };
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

    this.Todate = formatDate(today);
    this.Fromdate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
   
    oGbThis.getPaymentReceiptListData(true);
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenReceiptList) {
        $('#OpenReceiptViewList').removeClass('add-pointer');
        $('#ClosedReceiptViewList').addClass('add-pointer');
    } else {
        $('#OpenReceiptViewList').addClass('add-pointer');
        $('#ClosedReceiptViewList').removeClass('add-pointer');
    }        
  }

  onClickTab(oEvent: any) {
    let lReloadReceiptViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

    if ( (sClickedTabId === 'OpenReceiptViewList') && (!oGbThis.lIsShowOpenReceiptList) ) {
      lReloadReceiptViewList = true;
    } else if ( (oEvent.target.id !== 'OpenReceiptViewList') && (oGbThis.lIsShowOpenReceiptList) ) {
      lReloadReceiptViewList = true;
    }

    oGbThis.lIsShowOpenReceiptList = (oEvent.target.id === 'OpenReceiptViewList') ? true : false;    
    if (lReloadReceiptViewList) {
      oGbThis.oReceiptList = [];
      oGbThis.getPaymentReceiptListData();
    }
  }

  onSearchReceiptEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getPaymentReceiptListData();
  }
  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getPaymentReceiptListData();
  }
  onClickGoToReceiptEntry(sEntityRowId:any) {
    let sRoutePath: string = "PaymentEntry_o";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }
  onSearchInputChange(){
    oGbThis.getPaymentReceiptListData();

  }
  getPaymentReceiptListData(): void {        
    let lReadyToCallApi = false, sContext = 'executesp', 
      oInputParms: any = {
        FromDate: oGbThis.Fromdate,
        ToDate: oGbThis.Todate, 
       "sUmbrellaSearchText":`%${oGbThis.recSearchText}%`,
       // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
        "lIsShowOpenReceiptList": oGbThis.lIsShowOpenReceiptList.toString()
      },  
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getPaymentReceiptList",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
      console.log("oDataInPackets",oDataInPackets);

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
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
 
             valueFormatter: isDate
               ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
               : undefined,
           };
         });
       oGbThis.columnDefs = [
         {
           headerName: 'Action',
           field: 'edit',
           width: 20,
           minWidth: 20,
           pinned: 'left',
           cellRenderer: () => `
                             <span style="cursor: pointer;">
                               <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                             </span>`,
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
  oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'PaymentRecieptList');
}
}