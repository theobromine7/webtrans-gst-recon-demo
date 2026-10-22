//import { Component, OnInit } from '@angular/core';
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

let sGbComponentId = 'LGT_LAR';   // Lar Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-larviewlistcaper',
  templateUrl: './larviewlistcaper.component.html',
  styleUrls: ['./larviewlistcaper.component.css']
})
export class LarviewlistcaperComponent implements OnInit {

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
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsShowOpenLARList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  lIsShowOpenReceiptList: boolean = true;

  nNoOfLarEntriedLoaded: number = 0;
  activeTab: string = 'inward';
  nNoOfClosedLarLoaded : number = 0;
  nNoOfReceiptEntriedLoaded: number = 0;
  nNoOfOpenLarLoaded : number = 0;
  oInwardList: any[] = [{}];  
  oOpenLarList: any[] = [{}]; 
  oClosedLarList: any[] = [{}]; 
  recSearchText: string = '';
  fromDate: string = '';
  toDate: string = '';
  isDeliveredFlag: boolean = false;

  oLarList: any[] = [{}]; 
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
    oGbThis.GetListData();

  }
    setActiveTab(tab: string): void {
      this.activeTab = tab;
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
        oGbThis.GetListData();
      }
    }
    onSearchReceiptEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.GetListData();
    }
    ngAfterViewChecked() {
           
    }
  
    onClickGoToLAREntry(oEvent: any, sEntityRowId:any,GDMNo:any) {
      let sRoutePath: string = "LAREntryCaper";   
  
      oGbThis.oRouter.navigate([sRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId,GDMID: GDMNo },
        queryParamsHandling :null}
      );
    }
  GetListData(): void {
    const sContext = 'executesp';
  
    const oInputParms: any = { 
      sUmbrellaSearchText: `%${this.sUmbrellaSearchText}%`,
      lIsShowOpenReceiptList: this.lIsShowOpenReceiptList.toString(),
      "fromDate": oGbThis.fromDate,  // make sure this is in yyyy-MM-dd format
      "toDate": oGbThis.toDate       // make sure this is in yyyy-MM-dd format
    };
  
    const oDataInPackets: any = {
      ProcedureName: "lgt_sp_getInwardVehicleList",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "true"
    };
  console.log("oInputParms",oInputParms)
    this.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, (oApiResponse: any) => {
      // Inward LHS without LAR
      this.oInwardList = oApiResponse.oDataOutPackets.Result1 || [];
      this.oOpenLarList=oApiResponse.oDataOutPackets.Result2 || [];
      this.oClosedLarList=oApiResponse.oDataOutPackets.Result3 || [];
      
      this.nNoOfReceiptEntriedLoaded = this.oInwardList.length;
      this.nNoOfOpenLarLoaded = this.oOpenLarList.length;
      this.nNoOfClosedLarLoaded = this.oClosedLarList.length;
  
      this.lIsProcessEnterKey = true;
  
     
    });
  }
  
  addDebugInfo(sDebugText: string) {      
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

}
