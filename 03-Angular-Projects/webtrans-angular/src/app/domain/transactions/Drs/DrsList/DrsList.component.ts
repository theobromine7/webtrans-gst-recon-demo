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

let sGbComponentId = 'LGT_DRS';   // DRS Entry and View list both
let oGbThis: any = null;


@Component({
  selector: 'app-drslist',
  templateUrl: './drslist.component.html',
  styleUrls: ['./drslist.component.css']
})
export class DRSListComponent implements OnInit {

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
  lIsShowOpenDRSList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfDRSEntriedLoaded: number = 0;
  lIsCommonMigratedDrsVersion: boolean = false;
  oDRSList: any[] = [{}]; 

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getDRSListData()
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenDRSList) {
        $('#OpenDRSViewList').removeClass('add-pointer');
        $('#ClosedDRSViewList').addClass('add-pointer');
    } else {
        $('#OpenDRSViewList').addClass('add-pointer');
        $('#ClosedDRSViewList').removeClass('add-pointer');
    }        
  }

  onClickTab(oEvent: any) {
    let lReloadDRSViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

    if ( (sClickedTabId === 'OpenDRSViewList') && (!oGbThis.lIsShowOpenDRSList) ) {
      lReloadDRSViewList = true;
    } else if ( (oEvent.target.id !== 'OpenDRSViewList') && (oGbThis.lIsShowOpenDRSList) ) {
      lReloadDRSViewList = true;
    }

    oGbThis.lIsShowOpenDRSList = (oEvent.target.id === 'OpenDRSViewList') ? true : false;    
    if (lReloadDRSViewList) {
      oGbThis.oDRSList = [];
      oGbThis.getDRSListData();
    }
  }

  onSearchDRSEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getDRSListData();
  }

  onClickGoToDRSEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = (oGbThis.lIsCommonMigratedDrsVersion) ? "DrsEntryCommon": "DRSEntry";  

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }

  getDRSListData(): void {        
    let lReadyToCallApi = false, sContext = 'GetDRSList', 
      oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
        "lIsShowOpenDRSList": oGbThis.lIsShowOpenDRSList.toString()
      },  
      oDataInPackets: any = { "DRSViewListSearchParms" : JSON.stringify(oInputParms)  };

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oDRSList = JSON.parse(oApiResponse.DataOutPackets["DRSList"]);
    
    oGbThis.lIsCommonMigratedDrsVersion = (oApiResponse.DataOutPackets["IsCommonMigratedVersion"] === 'True') ? true : false;
    //console.log("IsCommonMigratedVersion flag = " + oGbThis.lIsCommonMigratedDrsVersion);

    //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oDRSList));
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfDRSEntriedLoaded = oGbThis.oDRSList.length;
  }); 

}


addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}

}
