import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from '../../framework/core/restapi.service';
import { ComboDialogService } from '../../framework/dialogs/combo-dialog.service';
import { SearchDataSpec } from '../../framework/dialogs/combo-dialog-model';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';

/* Global variables */
let sComponentId = 'POC_COMPONENT';
let oThis: any = null;
let oThisComponent: any = null;

interface SelectData {  
  OptionText: String;  
  OptionValue: String;  
}  

@Component({
  selector: 'app-poc',
  templateUrl: './poc.component.html',
  styleUrls: ['./poc.component.css','../../../assets/fontawesome611/css/all.css']
})
export class PocComponent implements OnInit, AfterViewInit {
  constructor(
    private route: ActivatedRoute, 
    public oRestApiService: RestApiService, 
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2) { }
    
    @ViewChildren('ComboPoc,btnSelectGcListAvailableForGdm', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;

    lComboSetupDone: boolean = false;	
    sSelectData:string = `[
      { "OptionText": "please select", "OptionValue": "-1" },
      { "OptionText": "Date only and date time values E2E Handling", "OptionValue": "POC_COMPONENT,checkDateTimeHandling" },
      { "OptionText": "Mumbai Head Office (testing for selected value of dropdown)", "OptionValue": "89787897" },
      { "OptionText": "Example 1 Session Behavior of Dot.Net Core", "OptionValue": "POC_COMPONENT,checkSessionBehavior" },
      { "OptionText": "Example 2 Read 'tbl_branch' record into Poco by row id", "OptionValue": "POC_COMPONENT,checkCrudReadPoc" },
      { "OptionText": "Example 3 Insert 6 records into 'tbl_app_list' with row id by seqeunce", "OptionValue": "POC_COMPONENT,checkCrudInsertPoc" },
      { "OptionText": "Example 4 CRUD actions on LR Entity", "OptionValue": "POC_COMPONENT,checkCrudInsertPoc" },
      { "OptionText": "Example 5 Get dropdown list utility function testing", "OptionValue": "LGT_GDM,getGdmEntryPageData" },
      { "OptionText": "Example 6 Get Gdm getEntityGraph data by nEntityRowId", "OptionValue": "LGT_GDM,getGdmEntityGraph" },       
      { "OptionText": "Example 7 Preview Getting New Object JSON", "OptionValue": "POC_COMPONENT,checkNewObjectPoc" },                             
      { "OptionText": "Example 8 Preview Raw Combo Config (Page Load) Subscribe to Combo Controls Data", "OptionValue": "SYS_COMBO_DIALOGS,Get_SearchDataConfigurations" },
      { "OptionText": "Example 9 Preview Raw Combo Config and Search Data", "OptionValue": "SYS_COMBO_DIALOGS,Get_SearchDataList" }
    ]`;   
    aSelectData: SelectData[] = JSON.parse(this.sSelectData);
    oDataRecord: any = { "FromBranch": {"Code":"89787897", "Text": "Pune"} };
    sDebugText: string = "Selected option value is = " + this.oDataRecord.FromBranch.Code;
    sInputValue: string = "";
    oComboPocData:any = {"Code": "0", "Text": "" };
    sInputShow: string = "";
    sOutputShow: string = "";
    oLhsDates: any = {  
      "RowId": 0, 
      "CreatedDate": {"EntryFormat": "dd/mm/yyyy", "EntryValue": "", "SqlValue": ""}, 
      "EntryDateTime" : {"EntryFormat": "dd/mm/yyyy hh:mm", "EntryValue": "", "SqlValue": ""} 
    };


  onUxOptionSelection(oEvent: any) {    
		let oTarget = oEvent.target, sTargetId = oTarget.id;
    let  sSelectedValue:string = this.oDataRecord.FromBranch.Code, aSelectedParts: string[] = sSelectedValue.split(',');

    if (sTargetId === 'selectUxOption') {
      this.sInputValue = "";
      this.sInputShow = "";
      this.sOutputShow = "";
    } else if ( (sTargetId === 'CreateDate') || (sTargetId === 'EntryDateTime')) {
      this.sInputValue = JSON.stringify(this.oLhsDates);
    }
    this.sDebugText = "UX POC selection is UX Context with [{0}] [{1}]".replace('{0}',aSelectedParts[0]).replace('{1}',aSelectedParts[1]);    
  }

  handleUiEventsOrDispatchToApi(oEvent: any) {
    let sInputValue = $('#inputValue').val(), lCallApi: boolean = false;
    let sComponent: string, sFlowContext: string, oDataInPackets:any = {};
    let  sSelectedValue:string = this.oDataRecord.FromBranch.Code, aSelectedParts: string[] = sSelectedValue.split(',');

    sComponent = aSelectedParts[0];
    sFlowContext = aSelectedParts[1];

    switch (sFlowContext) {
        
      case 'checkDateTimeHandling':
        let oCreateDate: ObjectDateTime = this.oLhsDates.CreatedDate, oEntryDateTime: ObjectDateTime = this.oLhsDates.EntryDateTime; 
        if ( UtilityService.isDateTimeStringValid(oCreateDate) && UtilityService.isDateTimeStringValid(oEntryDateTime) ) {       
          oDataInPackets = { "checkDateTimeHandling": JSON.stringify(this.oLhsDates) };
          lCallApi = true;
        } else {
          alert("Invalid value entered for either or both dates '{0}' '{1}'".replace('{0}', oCreateDate.EntryValue).replace('{1}',oEntryDateTime.EntryValue));
        }          
        break;

        case 'checkSessionBehavior':
            oDataInPackets = { "Dummy": "Dummy Data" };
            break;
        case 'checkCrudReadPoc':
            oDataInPackets = { "RowId": sInputValue };
            break;
        case 'checkNewObjectPoc':
            oDataInPackets = {};
            break;

        case 'getGdmEntityGraph':
          oDataInPackets = { "nEntityRowId": sInputValue };
          break;
  
        case 'checkCrudInsertPoc':
            oDataInPackets = {};
            break;
        case 'checkCrudEntitySavePoc':
            oDataInPackets = { "EntityRowId": sInputValue };
            break;

        case 'getGdmEntryPageData':
          oDataInPackets = { "AppListRefNames": sInputValue };
          break;          
            
         case 'Get_SearchDataConfigurations':
            oDataInPackets = { "ConfigIdList": "ComboPoc" };
            break;
         case 'Get_SearchDataList':
            oDataInPackets = { "SearchSpec": '{"ConfigId":"ComboPoc","ComboDialogMode": 1, "SearchParms":{"sUserSearchText":"x%"}}' };
            break;
        default:
    }

    this.sDebugText = "Invoking API for [Component={0}] [FlowContext={1}]".replace('{0}', sComponent).replace('{1}', sFlowContext);
    this.sInputShow = JSON.stringify({ "FlowContext": sFlowContext, "DataInPackets": oDataInPackets});

    if ( (aSelectedParts.length > 1) && (lCallApi) ) {
      this.oRestApiService.getPostApiResponse(sComponent, sFlowContext, oDataInPackets, true, function(oApiResponse: any) {
        oThis.sOutputShow = JSON.stringify(oApiResponse);
      });
    }
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    console.log('comboDialogFilterCallBack() ' + oSearchDataSpec.ConfigId);
    oSearchDataSpec.UserSearchText = '%'+ oSearchDataSpec.UserSearchText + '%';
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[]): void {
    console.log('comboDialogCloseCallBack() 01 ' + sSearchDataConfigId + ',' + JSON.stringify(aSelectedRecords));
    
    if (aSelectedRecords.length > 0) {
      oThis.oComboPocData.Code = aSelectedRecords[0].Code;
      oThis.oComboPocData.Text = aSelectedRecords[0].Text;
    }
    oThis.sDebugText = "Selected lookup data: " + aSelectedRecords.length + ',' + JSON.stringify( oThis.oComboPocData);    
  }

  ngOnInit(): void {
    oThis = this;
  }

	ngAfterViewInit() {
    console.log('ngAfterViewInit() 01 ' + 'ok');
	}
  
	ngAfterViewChecked() {
    oThis = this;
    
		if ((!oThis.lComboSetupDone) && (oThis.aComboDlgControls.length > 0)) {
			oThis.lComboSetupDone = true;
			oThis.oComboDialogService.subscribeComboDialogs(oThis.aComboDlgControls, 
        oThis.comboDialogFilterCallBack, oThis.comboDialogCloseCallBack, oThis.oRenderer);
		}
	}  
}

