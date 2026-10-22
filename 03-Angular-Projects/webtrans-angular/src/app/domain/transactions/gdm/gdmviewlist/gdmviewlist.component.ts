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

let sGbComponentId = 'LGT_GDM';   // Gdm Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-gdmviewlist',
  templateUrl: './gdmviewlist.component.html',
  styleUrls: ['./gdmviewlist.component.css']
})

export class GdmviewlistComponent implements OnInit {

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
  lIsShowOpenGdmList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfGdmEntriedLoaded: number = 0;
  oGdmList: any[] = [{}];  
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

    oGbThis.getGdmListData()
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenGdmList) {
        $('#OpenGdmViewList').removeClass('add-pointer');
        $('#ClosedGdmViewList').addClass('add-pointer');
    } else {
        $('#OpenGdmViewList').addClass('add-pointer');
        $('#ClosedGdmViewList').removeClass('add-pointer');
    }        
  }

  onClickTab(oEvent: any) {
    let lReloadGdmViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

    if ( (sClickedTabId === 'OpenGdmViewList') && (!oGbThis.lIsShowOpenGdmList) ) {
      lReloadGdmViewList = true;
    } else if ( (oEvent.target.id !== 'OpenGdmViewList') && (oGbThis.lIsShowOpenGdmList) ) {
      lReloadGdmViewList = true;
    }

    oGbThis.lIsShowOpenGdmList = (oEvent.target.id === 'OpenGdmViewList') ? true : false;    
    if (lReloadGdmViewList) {
      oGbThis.oGdmList = [];
      oGbThis.getGdmListData();
    }
  }

  onSearchGdmEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getGdmListData();
  }

  onClickGoToGdmEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "GdmEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }

  getGdmListData(): void {        
    let lReadyToCallApi = false, sContext = 'GetGDMList', 
      oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
        "lIsShowOpenGdmList": oGbThis.lIsShowOpenGdmList.toString(),
        "fromDate": oGbThis.fromDate,  
        "toDate": oGbThis.toDate       
      },  
      oDataInPackets: any = { "GdmViewListSearchParms" : JSON.stringify(oInputParms)  };

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oGdmList = JSON.parse(oApiResponse.DataOutPackets["GdmList"]);       
    //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oGdmList));
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfGdmEntriedLoaded = oGbThis.oGdmList.length;
  }); 

}

addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}
}
