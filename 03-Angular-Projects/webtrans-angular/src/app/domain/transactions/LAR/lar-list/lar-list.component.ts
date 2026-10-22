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
  selector: 'app-lar-list',
  templateUrl: './lar-list.component.html',
  styleUrls: ['./lar-list.component.css']
})
export class LarListComponent implements OnInit {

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
  lIsShowOpenLARList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfLarEntriedLoaded: number = 0;
  oLarList: any[] = [{}]; 

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getLARListData()
  }

  ngAfterViewChecked() {
         
  }



  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getLARListData();
  }

  

  onClickGoToLAREntry(oEvent: any, sEntityRowId:any,GDMNo:any) {
    let sRoutePath: string = "LAREntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId,GDMID: GDMNo },
      queryParamsHandling :null}
    );
  }

  getLARListData(): void {        
    let lReadyToCallApi = false, sContext = 'GetLARList', 
      oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
        "lIsShowOpenLARList": oGbThis.lIsShowOpenLARList.toString()
      },  
      oDataInPackets: any = { "LARViewListSearchParms" : JSON.stringify(oInputParms)  };

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oLarList = JSON.parse(oApiResponse.DataOutPackets["LARList"]);       
    //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oLarList));
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfLarEntriedLoaded = oGbThis.oLarList.length;
  }); 

}

addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}


}
