import { Component, ElementRef, HostListener, OnInit, QueryList, Renderer2, ViewChildren } from '@angular/core';
import { Router } from '@angular/router';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';


let sGbComponentId = 'LGT_CITY_MASTER';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-city-entry',
  templateUrl: './city-entry.component.html',
  styleUrls: ['./city-entry.component.css']
})
export class CityEntryComponent implements OnInit {

  isEditMode: boolean = false;
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
  ) { 
    
  }
  @ViewChildren('State', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @HostListener('paste', ['$event'])
  onPaste(event: ClipboardEvent) {
    const input = event.target as HTMLInputElement;
    const clipboardData = event.clipboardData?.getData('text');
    if (!input || !clipboardData) return;

    const isDateInput = input.type === 'date';
    const isDatetimeInput = input.type === 'datetime-local';
    if (!isDateInput && !isDatetimeInput) return;

    const rawText = clipboardData.trim();
    const parsedDate = this.oRafaiOrmWrapper.parseDateString(rawText);
    if (!parsedDate) return;

    // Use shared formatter
    let formattedValue = '';
    if (isDateInput) {
      formattedValue = parsedDate.toISOString().slice(0, 10); // YYYY-MM-DD 
    } else if (isDatetimeInput) {
      formattedValue = this.oRafaiOrmWrapper.formatDateForDatetimeLocal(parsedDate); // ✅ USE IT HERE
    }

    event.preventDefault();
    input.value = formattedValue;
    input.dispatchEvent(new Event('input', { bubbles: true }));
  }
  AddressEmptyRecord: any = {};
  oDataEntity: any = {};
  DeptDetailRecord: any = {};
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //citytext: string = '';
  sDebugInfo: string = '';
   sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
      
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
  }
  ngAfterViewChecked() {
      oGbThis = this;
      if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
        console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
        oGbThis.nComboSetupStage = 1;
        oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
          oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, 
          oGbThis.comboDialogSetupDoneCallBack);
      }
    }
    ngAfterViewInit() {
      console.log('from ngAfterViewInit()');
    }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
     ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
      }
    comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
  
      switch (oSearchDataSpec.ConfigId) {
      
        // case 'SelectTDSNatureForTDS':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectItemCategoryForTDS':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;

        default:
      }
      return oSearchDataSpec;
    }
    comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
      let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
      let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
  
      if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
  
      console.log("API Response for Combo-Box:", aSelectedRecords);
  
      if (!aSelectedRecords || aSelectedRecords.length === 0) {
        console.warn("No records selected.");
        return;
      }
  switch (sSearchDataConfigId) {

          case 'SelectState_City_Master':
          oGbThis.oDataEntity.State.Code = aSelectedRecords[0].Code;
          oGbThis.oDataEntity.State.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'State';
          break;
     
          default:
      }
      if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
      oGbThis.addDebugInfo(sShowInDebug);
  
    }
    onFormChangeEvent(oEvent: any) {
    }

    onClickGoTocityList(oEvent: any) {
      let sRoutePath: string = "city-list";
      oGbThis.oRouter.navigate([sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
      }
      );
    }
addDebugInfo(sDebugText: string) {
      oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
    }
getEntryPageData(): void {
let lReadyToCallApi = false, sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "",
        "EntityRowId": sGbEntityRowId
      };
      oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
  
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        console.log("API Response:", oApiResponse);
        
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';
  
        let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
        oGbThis.oLogisticSessionData = oRefinedSessionData;
  
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
  
        // lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CityDataMaster);
       
        oGbThis.lPageDataLoaded = Promise.resolve(true);
      });
  
    }
    isSubmitting: boolean = false;


   SaveEntity(oEvent: any): void {
        if (oGbThis.isSubmitting) {
          return;
        }
        oGbThis.isSubmitting = true;
        let sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
          oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph },
          sContext = "saveEntityGraphForCity";

          const validationResult = oGbThis.validateForm();

          if (validationResult) {
            if (validationResult.type === 'required') {
              ManageMsgPanel.showScreenMessage(
                'error',
                `Please select ${validationResult.message}.`,
                oGbThis
              );
            } else {
              ManageMsgPanel.showScreenMessage(
                'error',
                validationResult.message,
                oGbThis
              );
            }
            oGbThis.isSubmitting = false;
            return;
          }

      if (confirm('Are you sure you want to Save Entry?')) {
      
            oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
              if (oApiResponse.Result < 0) {
                console.error(oApiResponse.ErrorMsg);
                ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
                // oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
                                  
              } else {
                console.log("datapass", oApiResponse);
                oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
                const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
                const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
                //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
                console.log('Data saved successfully:', oApiResponse.DataOutPackets);
                //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
                 let sRoutePath: string = "/city-entry";
                oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
                  }
                  );
                });
              }
            });
                console.log('Data saved successfully:', oApiResponse.DataOutPackets);
              }
              oGbThis.isSubmitting = false;
            });
          } else {
            oGbThis.isSubmitting = false;
          }
    }

    validateSpecialCharacters(value: string, fieldName: string): string | null {
      if (!value) {
        return null;
      }
  
      const allowedRegex = /^[a-zA-Z0-9 _&%]+$/;
  
      if (!allowedRegex.test(value)) {
        const invalidCharMatch = value.match(/[^a-zA-Z0-9 _&%]/);
        if (invalidCharMatch) {
          return `${fieldName} contains invalid character "${invalidCharMatch[0]}". Only ( _ & % ) this characters are allowed.`;
        }
      }
  
      return null;
    }

    validateForm(): { type: 'required' | 'invalid', message: string } | null {

      const data = oGbThis.oDataEntity;    
 
    
      // City (text)
      if (!data?.City || data.City.trim() === '') {
        return { type: 'required', message: 'City' };
      }
    
      // State (ObjectReference)
      if (!data?.State || data.State.Code === '-1' || !data.State.Text) {
        return { type: 'required', message: 'State' };
      }

      const cityNameCharError = this.validateSpecialCharacters( data.City, 'City');
  
      if (cityNameCharError) {
        return { type: 'invalid', message: cityNameCharError };
      }

    
   
      return null;
    }
    

    onClickGoTocityEntry(oEvent: any, sEntityRowId: any) {
      let sRoutePath: string = "city-entry";
      const currentRoute = this.oRouter.url;
      // Navigate to a temporary route, then back to the original route
 oGbThis.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams: {
            LegacySessionId: sGbLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        });
      });
    }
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
