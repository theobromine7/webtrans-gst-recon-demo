import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList, HostListener } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';


let sGbComponentId = 'LGT_MAIN_GROUP_MASTER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-maingroupentry',
  templateUrl: './maingroupentry.component.html',
  styleUrls: ['./maingroupentry.component.css']
})
export class MaingroupentryComponent implements OnInit {

  isEditMode: boolean = false;

  NatureMapFullToCode: any = {
    "Asset": "A",
    "Liability": "L",
    "Income": "I",
    "Expenses": "E"
  };

  NatureMapCodeToFull: any = {
    "A": "Asset",
    "L": "Liability",
    "I": "Income",
    "E": "Expenses"
  };

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,

  ) { }

  @ViewChildren('MainGroup', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @HostListener('paste', ['$event'])

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  Currentdatetime: string = '';
  DetailEmptyRecord: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  RoundingAmount: any = {};
  displayDateString: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';


  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

    console.log('oLocalIP', oGbThis.oLocalIP)
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      console.log("SD", oGbThis.oLogisticSessionData);

      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');
      console.log("DataEntity", oGbThis.oDataEntity);


      if (oGbThis.oDataEntity.mainGroup && oGbThis.oDataEntity.mainGroup.Nature) {
        const loadedNature = ('' + oGbThis.oDataEntity.mainGroup.Nature).toUpperCase();
        if (oGbThis.NatureMapCodeToFull[loadedNature]) {
          oGbThis.oDataEntity.mainGroup.Nature = oGbThis.NatureMapCodeToFull[loadedNature];
        }
      }

      if (sGbEntityRowId === '-1') {
        oGbThis.oDataEntity.mainGroup.CompanyName.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.mainGroup.CompanyName.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;
        oGbThis.oDataEntity.mainGroup.Posted = 0;
      } else {

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.mainGroup)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      }
    });
  }


  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }

    // Allowed: letters, numbers, space, _ & %
    const allowedRegex = /^[a-zA-Z0-9 _&%]+$/;

    if (!allowedRegex.test(value)) {
      // Find the exact invalid character
      const invalidCharMatch = value.match(/[^a-zA-Z0-9 _&%]/);

      if (invalidCharMatch) {
        return `${fieldName} contains invalid character "${invalidCharMatch[0]}". 
  Only ( _ & % ) this characters are allowed.`;
      }
    }

    return null;
  }


  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.branchHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectMainGroup':
        break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

      case 'SelectMainGroup':
        oGbThis.oDataEntity.mainGroup.MainGroupToMainGroup.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.mainGroup.MainGroupToMainGroup.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'MainGroup';
        break;

      default:
    }
  }

  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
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


    oGbThis.oDataEntity.mainGroup.GroupReference = oGbThis.oDataEntity.mainGroup.GroupName;
    const originalNatureValue = oGbThis.oDataEntity.mainGroup.Nature;
    let sNatureCode: string = '';

    if (originalNatureValue) {
      if (oGbThis.NatureMapFullToCode[originalNatureValue]) {
        sNatureCode = oGbThis.NatureMapFullToCode[originalNatureValue];
      } else {
        sNatureCode = ('' + originalNatureValue).charAt(0).toUpperCase();
      }
      oGbThis.oDataEntity.mainGroup.Nature = sNatureCode;
    }

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    console.log('Sending Nature code to API:', sNatureCode);

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {

        oGbThis.oDataEntity.mainGroup.Nature = originalNatureValue;

        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);

          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
        } else {
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity'] || '{}');

          if (oGbThis.oDataEntity.mainGroup && oGbThis.oDataEntity.mainGroup.Nature) {
            const loadedNature = ('' + oGbThis.oDataEntity.mainGroup.Nature).toUpperCase();
            if (oGbThis.NatureMapCodeToFull[loadedNature]) {
              oGbThis.oDataEntity.mainGroup.Nature = oGbThis.NatureMapCodeToFull[loadedNature];
            } else {
              oGbThis.oDataEntity.mainGroup.Nature = originalNatureValue;
            }
          } else {
            oGbThis.oDataEntity.mainGroup.Nature = originalNatureValue;
          }

          const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];

          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              }
              else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
    }
    else {
      oGbThis.oDataEntity.mainGroup.Nature = originalNatureValue;
      oGbThis.isSubmitting = false;
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "maingroupmasterentry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    });
  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "maingroupmasterlist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case '':

        break;

      case '':

        break;
    }
  }


  onGroupTypeChange(): void {
    console.log('Nature property changed:', oGbThis.oDataEntity.mainGroup?.Nature);
  }

  validateForm(): { type: 'required' | 'invalid', message: string } | null {

    const groupName = oGbThis.oDataEntity?.mainGroup?.GroupName;
    const nature = oGbThis.oDataEntity?.mainGroup?.Nature;

    // REQUIRED validations (return field name only)
    if (!groupName || groupName.trim() === '') {
      return { type: 'required', message: 'Group Name' };
    }

    if (!nature || nature.trim() === '') {
      return { type: 'required', message: 'Nature' };
    }

    // SPECIAL CHARACTER validation (full message)
    const specialCharError = this.validateSpecialCharacters(groupName, 'Group Name');
    if (specialCharError) {
      return { type: 'invalid', message: specialCharError };
    }

    return null;
  }




  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgModeAD = sMsgType;
      oGbThis.sUxMsgAD = sMsg;

    } else {
      oGbThis.sUxMsgMode = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }
  }
};
