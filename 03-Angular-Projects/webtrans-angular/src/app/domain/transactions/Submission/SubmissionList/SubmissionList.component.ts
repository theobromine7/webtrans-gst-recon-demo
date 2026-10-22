import { Component, OnInit, Renderer2} from '@angular/core';
import { FormGroup } from '@angular/forms';
import { Router,ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

let sGbComponentId = 'LGT_SUBMISSION';
let oGbThis: any = null;
@Component({
  selector: 'app-submission-list',
  templateUrl: './SubmissionList.component.html',
  styleUrls: ['./SubmissionList.component.css']
})
export class SubmissionListComponent implements OnInit {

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
  lIsShowOpenSubmissionList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfSubmissionEntriedLoaded: number = 0;
  oSubmissionList: any[] = [{}]; 

  
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
     oGbThis.getSubmissionListData()
  
  }
  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenSubmissionList) 
    {
        $('#OpenSubmissionViewList').removeClass('add-pointer');
        $('#ClosedSubmissionViewList').addClass('add-pointer');
    } 
    else {
        $('#OpenSubmissionViewList').addClass('add-pointer');
        $('#ClosedSubmissionViewList').removeClass('add-pointer');
    }        
  }

  onClickTab(oEvent: any) {
    let lReloadSubmissionViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

    if ( (sClickedTabId === 'OpenSubmissionViewList') && (!oGbThis.lIsShowOpenSubmissionList) ) {
      lReloadSubmissionViewList = true;
    } else if ( (oEvent.target.id !== 'OpenSubmissionViewList') && (oGbThis.lIsShowOpenSubmissionList) ) {
      lReloadSubmissionViewList = true;
    }

    oGbThis.lIsShowOpenSubmissionList = (oEvent.target.id === 'OpenSubmissionViewList') ? true : false;    
    if (lReloadSubmissionViewList) {
      oGbThis.oSubmissionList = [];
      oGbThis.getSubmissionListData();
    }
  }

  onSearchSubmissionEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getSubmissionListData();
  }


  onClickGoToSumbissionEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "SubmissionEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }




  getSubmissionListData(): void {     
      let lReadyToCallApi = false, sContext = 'GetViewList', 
   oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
       "lIsShowOpenSubmissionList": oGbThis.lIsShowOpenSubmissionList.toString()
        
      },  
      oDataInPackets: any = { "SubmissionViewListSearchParms" : JSON.stringify(oInputParms)  };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oSubmissionList = JSON.parse(oApiResponse.DataOutPackets["SubmissionList"]);       
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfSubmissionEntriedLoaded = oGbThis.oSubmissionList.length;
  }); 

}


   addDebugInfo(sDebugText: string) {      
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
}


