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

let sGbComponentId = 'LGT_SET';   // Settlement Entry and View list both
let oGbThis: any = null;
@Component({
  selector: 'app-sngt-settlement-list',
  templateUrl: './sngt-settlement-list.component.html',
  styleUrls: ['./sngt-settlement-list.component.css']
})
export class SngtSettlementListComponent implements OnInit {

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
    lIsShowOpenSettlementList: boolean = true;
    sUmbrellaSearchText: string = '';
    lIsProcessEnterKey: boolean = true;
    nNoOfSettlementEntriedLoaded: number = 0;
    oSettlementList: any[] = [{}]; 
  
    ngOnInit(): void {
      oGbThis = this;
  
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      });
  
      oGbThis.getSettlementListData()
    }
  
    ngAfterViewChecked() {
           
    }
  
  
  
    onSearchEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.getSettlementListData();
    }
  
    onClickGoToSettlementEntry(oEvent: any, sEntityRowId:any) {
      let sRoutePath: string = "SettlementEntrysngt";   
  
      oGbThis.oRouter.navigate([sRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling :null}
      );
    }
  
  getSettlementListData(): void {        
    let lReadyToCallApi = false, sContext = 'GetSettlementList', 
      oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
        "lIsShowOpenSetList": oGbThis.lIsShowOpenSettlementList.toString() 
      },  
      oDataInPackets: any = { "SettlementViewListSearchParms" : JSON.stringify(oInputParms) };
  
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
      oGbThis.oSettlementList = JSON.parse(oApiResponse.DataOutPackets["SettlementList"]);       
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oSettlementList.length;
    });
  }
  
  
  onClickTab(oEvent: any) {
    let lReloadViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     
  
    if ( (sClickedTabId === 'OpenViewList') && (!oGbThis.lIsShowOpenSettlementList) ) {
      lReloadViewList = true;
    } else if ( (sClickedTabId !== 'OpenViewList') && (oGbThis.lIsShowOpenSettlementList) ) {
      lReloadViewList = true;
    }
  
    oGbThis.lIsShowOpenSettlementList = (oEvent.target.id === 'OpenViewList') ? true : false;    
    if (lReloadViewList) {
      oGbThis.oSettlementList = [];
      oGbThis.getSettlementListData();
    }
  }
  
  addDebugInfo(sDebugText: string) {      
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  }
  