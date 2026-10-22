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
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_CashMemo';   // CashInv Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-cash-invoice-list',
  templateUrl: './cashmemolist.component.html',
  styleUrls: ['./cashmemolist.component.css']
})
export class CashMemoListComponent implements OnInit {

  LR_IrrespectiveOfDelType : any= '';
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router, 
    public oRestApiService: RestApiService, 
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  sGbLegacySessionId:string = '';
  sGbEntityRowId:string = '-1';
  lIsShowOpenCashInvList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfCashInvEntriedLoaded: number = 0;
  oCashInvoiceList: any[] = [{}]; 

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getCashEntryPageData();
  
    // oGbThis.getCashInvListData();
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenCashInvList) 
    {
        $('#OpenCashInvViewList').removeClass('add-pointer');
        $('#ClosedCashInvViewList').addClass('add-pointer');
    } 
    else {
        $('#OpenCashInvViewList').addClass('add-pointer');
        $('#ClosedCashInvViewList').removeClass('add-pointer');
    }        
  }
getCashEntryPageData(): void {        
  let lReadyToCallApi = false, sContext = 'getCashEntryPageData';
  //LGT_CASH_PRINT_URL
  let oDataInPackets:any = { 
          "AppVariableNames":"LR_IrrespectiveOfDelType",
          "AppListRefNames": "",
          "EntityRowId": '-1'
        };

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

    oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
    oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
    //  oGbThis.LR_IrrespectiveOfDelType = oGbThis.oAppVariables['LR_IrrespectiveOfDelType'];
    //  console.log(" oGbThis.LR_IrrespectiveOfDelType ", oGbThis.LR_IrrespectiveOfDelType )
    console.log("oAppVariables:", oGbThis.oAppVariables);
oGbThis.LR_IrrespectiveOfDelType = oGbThis.oAppVariables['LR_IRRESPECTIVEOFDELTYPE'];
console.log("oGbThis.LR_IrrespectiveOfDelType:", oGbThis.LR_IrrespectiveOfDelType);
oGbThis.getCashInvListData();
     
  });
}
  onClickTab(oEvent: any) {
    let lReloadCashInvViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

    if ( (sClickedTabId === 'OpenCashInvViewList') && (!oGbThis.lIsShowOpenCashInvList) ) {
      lReloadCashInvViewList = true;
    } else if ( (oEvent.target.id !== 'OpenCashInvViewList') && (oGbThis.lIsShowOpenCashInvList) ) {
      lReloadCashInvViewList = true;
    }

    oGbThis.lIsShowOpenCashInvList = (oEvent.target.id === 'OpenCashInvViewList') ? true : false;    
    if (lReloadCashInvViewList) {
      oGbThis.oCashInvoiceList = [];
      oGbThis.getCashInvListData();
    }
  }

  onSearchCashInvEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getCashInvListData();
  }

  onClickGoToCashInvEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "CashMemoEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }

  getCashInvListData(): void {        
    let lReadyToCallApi = false, sContext = 'GetCashMemoList', 
      oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
        "lIsShowOpenCashMemoList": oGbThis.lIsShowOpenCashInvList.toString()
      },  
      oDataInPackets: any = { "CashMemoViewListSearchParms" : JSON.stringify(oInputParms)  };
console.log("oDataInPackets",oDataInPackets)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oCashInvoiceList = JSON.parse(oApiResponse.DataOutPackets["CashMemoList"]);       
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfCashInvEntriedLoaded = oGbThis.oCashInvoiceList.length;
  }); 

}

addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}

}
