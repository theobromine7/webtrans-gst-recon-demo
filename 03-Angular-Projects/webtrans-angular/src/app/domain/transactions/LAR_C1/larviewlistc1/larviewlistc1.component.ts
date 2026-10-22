//import { Component, OnInit } from '@angular/core';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';

import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';



let sGbComponentId = 'LGT_TOOLS';   // LHS Entry and View list both
let oGbThis: any = null;
let ManageLhsType: any = {};

const DEFAULT_LHS_TYPE_REFTEXT: string = 'REGULAR_LHS';
const FLEET_LHS_TYPE_REFTEXT: string = 'FLEET_LHS';
@Component({
  selector: 'app-larviewlistc1',
  templateUrl: './larviewlistc1.component.html',
  styleUrls: ['./larviewlistc1.component.css']
})
export class Larviewlistc1Component implements OnInit {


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
  activeTab: string = 'inward';
  lIsShowOpenReceiptList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfReceiptEntriedLoaded: number = 0;
 nNoOfOpenLarLoaded : number = 0;
 oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

 nNoOfClosedLarLoaded : number = 0;
  oInwardList: any[] = [{}];  
  oOpenLarList: any[] = [{}]; 
  oClosedLarList: any[] = [{}]; 
  recSearchText: string = '';

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getPaymentReceiptListData();
    console.log("oGbThis.oLogisticSessionData.LoginUser",oGbThis.oLogisticSessionData);

  }
  setActiveTab(tab: string): void {
    this.activeTab = tab;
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
  onClickUpdateArrival(oEvent: any, sEntityRowIdLhs: any): void { const sLarEntityRowId='-1'
  let sRoutePath: string = "LarEntryC1";  

  oGbThis.oRouter.navigate([sRoutePath], { queryParams:
    { LegacySessionId: oGbThis.sGbLegacySessionId, LhsEntityRowId: sEntityRowIdLhs, LarEntityRowId: sLarEntityRowId },
    queryParamsHandling :null}
  );
  }
  onClickEntrypage(oEvent: any, sLarEntityRowId: any): void 
  {
    
     const sEntityRowIdLhs='-1'
    let sRoutePath: string = "LarEntryC1";  
  
    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, LhsEntityRowId: sEntityRowIdLhs, LarEntityRowId: sLarEntityRowId },
      queryParamsHandling :null}
    );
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
      oGbThis.oInwardList = [];
      oGbThis.getPaymentReceiptListData();
    }
  }

  onSearchReceiptEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getPaymentReceiptListData();
  }

  onClickGoToReceiptEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "PaymentReceiptEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }
  onSearchInputChange(){
    oGbThis.getPaymentReceiptListData();

  }
  getPaymentReceiptListData(): void {
    const sContext = 'executesp';
  
    const oInputParms: any = { 
      sUmbrellaSearchText: `%${this.recSearchText}%`,
      lIsShowOpenReceiptList: this.lIsShowOpenReceiptList.toString()
    };
  
    const oDataInPackets: any = {
      ProcedureName: "lgt_sp_getLHSWithoutLAR",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "true"
    };
  
    this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      // Inward LHS without LAR
      this.oInwardList = oApiResponse.oDataOutPackets.Result1 || [];
  
      // All LAR records
      const larData = oApiResponse.oDataOutPackets.Result2 || [];
  
      // Separate Open and Closed LARs
      // this.oOpenLarList = larData.filter((item: any) => item.LarStatus === 'Open');
      // this.oClosedLarList = larData.filter((item: any) => item.LarStatus === 'Closed');
      this.oOpenLarList = oApiResponse.oDataOutPackets.Result2 || [];
      //this.oClosedLarList = larData.filter((item: any) => item.LarStatus === '');
      this.oClosedLarList = oApiResponse.oDataOutPackets.Result3 || [];
      // Set counts
      this.nNoOfReceiptEntriedLoaded = this.oInwardList.length;
      this.nNoOfOpenLarLoaded = this.oOpenLarList.length;
      this.nNoOfClosedLarLoaded = this.oClosedLarList.length;
  
      this.lIsProcessEnterKey = true;
  
      console.log('Inward LHS:', this.oInwardList);
      console.log('Open LAR:', this.oOpenLarList);
      console.log('Closed LAR:', this.oClosedLarList);
    });
  }
  

addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}
}