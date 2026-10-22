import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType, ObjectReference } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

let sGbComponentId = 'LGT_COMPONENT_MASTER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-component-master-entry',
  templateUrl: './component-master-entry.component.html',
  styleUrls: ['./component-master-entry.component.css']
})
export class ComponentMasterEntryComponent implements OnInit {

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
  ) { }


  @ViewChildren('', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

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


  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData(null);

    console.log('oLocalIP', oGbThis.oLocalIP)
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


  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {


      default:
    }


    return oPageFkFieldsKeys;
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
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {


      default:
    }
  }

  getEntryPageData(oEvent: any): void {

    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "SIDEBAR_MENU_NAME",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_COMPONENT_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');

      // EDIT MODE CHECK
      if (sGbEntityRowId !== '-1') {

        const navMenuHead = oGbThis.oDataEntity?.componentmaster?.NavManuHead;

        // If NavManuHead is null/empty then
        // auto check IsNavManuHead checkbox
        if (
          !navMenuHead ||
          navMenuHead.Code === null ||
          navMenuHead.Code === undefined ||
          navMenuHead.Code === '' ||
          navMenuHead.Code === '-1'
        ) {

          oGbThis.oDataEntity.componentmaster.IsNavManuHead = true;

        }
        else {

          oGbThis.oDataEntity.componentmaster.IsNavManuHead = false;

        }

      }


      console.log("Currentdatetime", oGbThis.Currentdatetime);

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.componentmaster)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      }

    });
  }

  validateSpecialCharacters(
    value: string,
    fieldName: string,
    allowSpaces: boolean = false
  ): string | null {

    if (!value) {
      return null;
    }

    // Allow spaces only when allowSpaces = true
    const allowedRegex = allowSpaces
      ? /^[a-zA-Z0-9_&% ]+$/
      : /^[a-zA-Z0-9_&%]+$/;

    const invalidRegex = allowSpaces
      ? /[^a-zA-Z0-9_&% ]/
      : /[^a-zA-Z0-9_&%]/;

    if (!allowedRegex.test(value)) {

      const invalidCharMatch = value.match(invalidRegex);

      if (invalidCharMatch) {

        const invalidChar = invalidCharMatch[0];

        // Space validation only for fields where spaces are NOT allowed
        if (invalidChar === ' ') {
          return `${fieldName} should not contain spaces.`;
        }

        return `${fieldName} contains invalid character "${invalidChar}". Only (_ & %) these characters are allowed.`;
      }
    }

    return null;
  }

  onApplistDropchange(dp: string) {
    switch (dp) {

      case 'SIDEBAR_MENU_NAME':
        const SIDEBAR_MENU_NAME = oGbThis.oAppDataLists.SIDEBAR_MENU_NAME.find(
          (option) => option.Code === oGbThis.oDataEntity.componentmaster?.NavManuHead.Code
        );
        if (SIDEBAR_MENU_NAME) {
          oGbThis.oDataEntity.componentmaster.NavManuHead.Text = SIDEBAR_MENU_NAME.Text;
        }
        console.log('SIDE BAR MENU NAME', oGbThis.oDataEntity.componentmaster?.NavManuHead.Code,
          oGbThis.oDataEntity.componentmaster.NavManuHead.Text);
        break;

      default:
    }
  }

  onIsNavMenuHeadChange() {

    if (oGbThis.oDataEntity.componentmaster.IsNavManuHead) {

      oGbThis.oDataEntity.componentmaster.NavManuHead = {
        Code: '-1',
        Text: ''
      };

    }
  }



  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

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

          //    oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        } else {
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity'] || '{}');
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
      oGbThis.isSubmitting = false;
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "componentmasterentry";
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
    let sRoutePath: string = "componentmasterlist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  validateForm(): { type: 'required' | 'invalid'; message: string } | undefined {

    const requiredFields: any[] = [

      {
        textValue: oGbThis.oDataEntity?.componentmaster?.ComponentName,
        codeValue: oGbThis.oDataEntity?.componentmaster?.ComponentName,
        name: 'Component Name'
      },

      {
        textValue: oGbThis.oDataEntity?.componentmaster?.Description,
        codeValue: oGbThis.oDataEntity?.componentmaster?.Description,
        name: 'Description'
      },

      {
        textValue: oGbThis.oDataEntity?.componentmaster?.Position,
        codeValue: oGbThis.oDataEntity?.componentmaster?.Position,
        name: 'Position'
      }

    ];

    // Add Nav Menu Head validation ONLY when checkbox is unchecked
    if (!oGbThis.oDataEntity?.componentmaster?.IsNavManuHead) {

      requiredFields.push({

        textValue: oGbThis.oDataEntity?.componentmaster?.NavManuHead?.Text,
        codeValue: oGbThis.oDataEntity?.componentmaster?.NavManuHead?.Code,
        name: 'Nav Menu Head'

      });

    }

    // Required field validation
    for (const field of requiredFields) {

      const { textValue, codeValue, name } = field;

      if (
        textValue === null ||
        textValue === undefined ||
        textValue.toString().trim() === '' ||
        textValue.toString().trim() === 'Please select'
      ) {

        return {
          type: 'required',
          message: `${name}`
        };

      }

      if (
        codeValue !== null &&
        codeValue !== undefined &&
        (codeValue === -1 || codeValue === 0 || codeValue === '-1')
      ) {

        return {
          type: 'required',
          message: `${name}`
        };

      }
    }

    // Component Name → NO spaces allowed
    const componentSpecialCharError = this.validateSpecialCharacters(
      oGbThis.oDataEntity?.componentmaster?.ComponentName,
      'Component Name',
      false
    );

    if (componentSpecialCharError) {

      return {
        type: 'invalid',
        message: componentSpecialCharError
      };

    }

    // Description → spaces allowed
    const descriptionSpecialCharError = this.validateSpecialCharacters(
      oGbThis.oDataEntity?.componentmaster?.Description,
      'Description',
      true
    );

    if (descriptionSpecialCharError) {

      return {
        type: 'invalid',
        message: descriptionSpecialCharError
      };

    }

    return undefined;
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