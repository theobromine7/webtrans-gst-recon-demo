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

import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
enum  DBActionState {
  Create = 0,
  Read = 1,
  Update = 2,
  Delete = 3
 }
let sGbComponentId = 'LGT_RFQ_TRANS';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
  let sGbEntityRowId: string = '-1';
  let sGbTransRowId: string = '-1';
  let ManageMsgPanel: any = {};

@Component({
  selector: 'app-rfq-trans-entry',
  templateUrl: './rfq-trans-entry.component.html',
  styleUrls: ['./rfq-trans-entry.component.css']
})
export class RFQTransEntryComponent implements OnInit {

  orders: any[] = [];
  fullscreenTable = false;
  public tableHeaders: string[] = [];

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

  @ViewChildren('BranchId,', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  
  /* Each page will have these data sets by sure just change 'oGdmDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {}; 
 
  oAppVariables: any = {};
  oAppDataLists: any = {};
  

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
 
  
  ngOnInit(): void {

    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['RowId']?params['RowId']:"-1";
     // sGbTransRowId = params['TransRowId']?params['TransRowId']:"-1";

      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getEntryPageData();
     // oGbThis.IsDisable();
    });
    

    
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

formattedCreateDate(dDate:any): string {
  return oGbThis.oRafaiOrmWrapper.formattedCreateDate(dDate)
}

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_TRANS_RFQ_EMAIL_URL",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
      //"TransRowId": sGbTransRowId,

    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData; 
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]); 
      if (oGbThis.oDataEntity.rfqTrans.RfqStatus.Code == 2) {
 
        ManageMsgPanel.showScreenMessage('warning', "Rate already approved for this entry.", oGbThis);
       
      }
     if (oGbThis.oDataEntity.rfqEntry[0].SubmitStatus.Code==1){

      ManageMsgPanel.showScreenMessage('info', "Record Alerdy Submitted.", oGbThis);
      }
      console.log("oDataEntity.rfqTrans",oGbThis.oDataEntity)
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.rfqTrans);
       //sLoadMsg = (oGbThis.IsDisable()) ? "Please enter data to create new entry" : "Existing  data record loaded on page";
       
      //oGbThis.setupEnableDisableDataMatrix();
    });
  }

  getHeaders(rfqEntry: any[]): string[] {  
    if (rfqEntry && rfqEntry.length > 0) { 
      return this.flattenObject(rfqEntry[0]).map(header => {
        const parts = header.split('.'); 
        if (parts[0] !== 'DataState') {
          return parts[0]; 
        } 
        return null;
      }).filter(header => header !== null);  
    }     
    return [];
    
}

flattenObject(obj: any, parentKey: string = '', result: string[] = []): string[] {
  for (let key in obj) {
      const newKey = parentKey ? `${parentKey}.${key}` : key;
      if (typeof obj[key] === 'object' && obj[key] !== null) {
          this.flattenObject(obj[key], newKey, result);
      } else {
          result.push(newKey);
      }
  }
  return result;
}
getNestedValue(row: any, path: string): any {  
  const fullPath = `${JSON.parse(JSON.stringify(path))}`;  
  let result = JSON.parse(JSON.stringify(row)) ;  
      if (result && result[fullPath] != null && result[fullPath] != undefined && result[fullPath].Text == undefined) {
          result = result[fullPath];
      } else if (result && result[fullPath] != null && result[fullPath] != undefined && result[fullPath].Text != undefined)
      {
        result = result[fullPath].Text;
      }
      else {
          return '';  
      } 
  return result;
}

processcnEnableDisableData(sControlId: string): boolean {
  let lRetValue: boolean = false,
    lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';
   
    if(  oGbThis.oDataEntity.rfqEntry[0].SubmitStatus.Code==1 || oGbThis.oDataEntity.rfqTrans.RfqStatus.Code == 2  ){
      lRetValue = true;
    }
    switch (sControlId) {
    
      case 'apply':
     
   
      break;
      
      
    default:
     
  }
  return lRetValue;
}

IsDisable():boolean{
if(sGbEntityRowId > '-1'){
  return  (oGbThis.oDataEntity.rfqEntry[0].SubmitStatus.Code==1?true:false)
}
if (oGbThis.oDataEntity.rfqTrans.RfqStatus.Code == 2) {
 
  ManageMsgPanel.showScreenMessage('error', "Rate already approved for this entry.", oGbThis);
  return true;
}
return false;
}
 
SaveAndSubmitEntity(oEvent: any): void {
  oGbThis.oDataEntity.rfqEntry[0].SubmitStatus.Code=1
  oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.rfqEntry[0]);
  oGbThis.SaveEntity(oEvent);
}


onClickGoToEntry(oEvent: any, sEntityRowId: any) {
  let sRoutePath: string = "App/rfq-transentry";
  const currentRoute = this.oRouter.url;
  // Navigate to a temporary route, then back to the original route
  oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
    oGbThis.oRouter.navigate(
      [sRoutePath], {
      queryParams: { RowId: sEntityRowId }, queryParamsHandling: null
    }

    );
  });
}
  SaveEntity(oEvent: any): void {
    
    const hasValidAmount = oGbThis.oDataEntity.rfqCharges.some((item: any) => item.amount > 0);

    if (!hasValidAmount) {
      alert("Please enter amount in at least one charge.");
      return  oGbThis.onClickGoToEntry(oEvent,sGbEntityRowId);
    }
    
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
     oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.rfqEntry[0]),
      sValidationsFailedMsg: string = oGbThis.isEntryReadyToSave();
    

    if (sValidationsFailedMsg.length > 0) {
      ManageMsgPanel.showScreenMessage('error', sValidationsFailedMsg, oGbThis);
    } else {
      if (confirm("Are you sure you want to Save Entry?")) {
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

          } else if (lIsNewDataEntity) {
             oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
            // oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            // ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);

          } else {
            oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
            
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
          }
          
        });
      }
    }
  }

  isEntryReadyToSave(): string {
    let sValidationResult: string='';
      
      // if (oGbThis.oDataEntity.rfqHead.Name.length < 1) {
      //   sValidationResult = 'Please enter Name';
      // } 
    
    ManageMsgPanel.showScreenMessage('info', 'RFQ data valid to save', oGbThis);
    return sValidationResult;
  }

  onFormChangeEvent(oEvent: any,Index :any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.rfqEntry[0]);
    oGbThis.markDataRecordAsUpdated1(oGbThis.oDataEntity.rfqCharges[Index]);

    // oGbThis.markDataRecordAsUpdated1(oGbThis.oDataEntity.rfqEntry[0]);
    // oGbThis.markDataRecordAsUpdated1(oGbThis.oDataEntity.rfqCharges[Index]); 

  }

   markDataRecordAsUpdated1(oDataRecord: any): void {
		if (oDataRecord.RowId >0) {
			oDataRecord.DataState.DBAction = DBActionState.Update; 
		}
    else{
      oDataRecord.DataState.DBAction = DBActionState.Create; 
    }
	}

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

 //-----------------Combo Code Start-------------------------------------------------------------------------
 ngAfterViewChecked() {
  oGbThis = this;

  if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
    console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
    oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
      oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
       }
}


// comboDialogSetupDoneCallBack(): void {
//   let sLoadMsg: string = '';

//   oGbThis.nComboSetupStage = 2;
 
//   $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
//   $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

//   if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.rfqHead)) {
//     sLoadMsg = "Please enter data to create new entry";
  
//   }
// else {
//     sLoadMsg = "Selected record is open, data can be modified and saved";
//   }
//   ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
// }

// comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
//   let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

//   switch (oSearchDataSpec.ConfigId) {
//     case 'SelectBranch':
//      // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
//       break;
      
//     default:
//   }

//   return oSearchDataSpec;
// }

// comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
//   let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
//   let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

//   if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

//   switch (sSearchDataConfigId) {
//     case 'SelectFormCityForRFQ':
//       oGbThis.oDataEntity.rfqHead.FromCity.Code = aSelectedRecords[0].Code;
//         oGbThis.oDataEntity.rfqHead.FromCity.Text = aSelectedRecords[0].Text;
//         sComboTargetId = 'FromCity';
//       break;
//       case 'SelectToCityForRFQ':
//       oGbThis.oDataEntity.rfqHead.ToCity.Code = aSelectedRecords[0].Code;
//         oGbThis.oDataEntity.rfqHead.ToCity.Text = aSelectedRecords[0].Text;
//         sComboTargetId = 'ToCity';
//       break;

//       case 'SelectCommonVehicleType':
//       oGbThis.oDataEntity.rfqHead.VehicleType.Code = aSelectedRecords[0].Code;
//         oGbThis.oDataEntity.rfqHead.VehicleType.Text = aSelectedRecords[0].Text;
//         sComboTargetId = 'VehicleType';
//       break;

//       case 'SelectServiceTypeForRFQ':
//       oGbThis.oDataEntity.rfqHead.ServiceType.Code = aSelectedRecords[0].Code;
//         oGbThis.oDataEntity.rfqHead.ServiceType.Text = aSelectedRecords[0].Text;
//         sComboTargetId = 'ServiceType';
//       break;

//       case 'SelectIndentForRFQ':
//       oGbThis.oDataEntity.rfqHead.IndentHead.Code = aSelectedRecords[0].Code;
//         oGbThis.oDataEntity.rfqHead.IndentHead.Text = aSelectedRecords[0].Text;
//         sComboTargetId = 'IndentHead';
//       break;

      
     
//     default:
//   }

//   /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
//   // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
//   if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
//   oGbThis.addDebugInfo(sShowInDebug);
  
// }
 //-----------------Combo Code END-------------------------------------------------------------------------

}



ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass("fa fa-times-circle");

    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass("fa fa-info-circle");
    }
  }
}

