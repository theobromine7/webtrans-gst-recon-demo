import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChildren } from '@angular/core';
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

let oGbThis: any = null;
//let sGbComponentId = 'LGT_TDS';
let sGbComponentId = 'LGT_TDS_NATURE';
let ManageMsgPanel: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-tdsnature-entry',
  templateUrl: './tdsnature-entry.component.html',
  styleUrls: ['./tdsnature-entry.component.css']
})
export class TDSNatureEntryComponent implements OnInit {

  constructor(private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
  ) { }

  @ViewChildren('Ledger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oTDSNatureDataEntity: any = {};
  oAppDataLists: any = {};
  oAppVariables: any = {};
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lPageDataLoaded: Promise<boolean>;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  selectedType: string = '';
  DktFlag: string = '';
  isEditing: boolean = false;
  isAddNew: boolean = false;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  Currentdatetime: string = '';

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];

    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getTDSNatureEntryPageData();
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    oGbThis = this;

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }
  }

  onClickBackToTDSNatureViewList(oEvent: any) {
    let sRoutePath: string = "tdsNatureList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }


  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTDSNatureDataEntity.tdsNatureDataModel)) {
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

      case 'SelectLedgerForParty_Master':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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
       case 'SelectLedgerForParty_Master':
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Ledger.Code = aSelectedRecords[0].Code;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Ledger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Ledger';
        break;
     
      default:
    }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  comboDialogResetValueCallBack1(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
     
      case 'SelectLedgerForParty_Master':
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Ledger = oEmptyFk;
        sFieldName = 'Ledger';
        break;
     
      default:
    }


    return oPageFkFieldsKeys;
  }


  getTDSNatureEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getTDSNatureEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "OBJECT_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);

      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oTDSNatureDataEntity = JSON.parse(oApiResponse.DataOutPackets["TDSNatureDataEntity"]);
      console.log('oTDSNatureDataEntity:', oGbThis.oTDSNatureDataEntity);
      console.log('EntityRowId:', sGbEntityRowId);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');
      const HH = String(now.getHours()).padStart(2, '0');
      const MM = String(now.getMinutes()).padStart(2, '0');

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {

        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.CreateUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.CreateUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

        const defaultOption = oGbThis.oAppDataLists.OBJECT_STATUS.find(option => option.Text === 'Active');
        if (defaultOption) {
          oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Code = defaultOption.Code;
        }

      }
      else {

        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.ModifyUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.ModifyDate = oGbThis.Currentdatetime;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.UpdatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }

    });
  }

  onFormChangeEvent(oEvent: any) {
  }

  GoToTDSNatureEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "tdsNatureEntry";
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
  //Edit Code on EntryPage End

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'OBJECT_STATUS':
        const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option) => option.Code === oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Code
        );
        if (OBJECT_STATUS) {
          oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Text = OBJECT_STATUS.Text;
        }
        console.log('Status', oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Code, oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Text);

        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Code = -1;
        oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Text = '';
        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');

        break;


    }
  }

  isSubmitting: boolean = false;
  SaveTDSNatureEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    // oGbThis.oDataEntity.repairReceiveHeadCreatedIP = oGbThis.oLocalIP;
    // oGbThis.oDataEntity.repairReceiveHeadUpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oTDSNatureDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveTDSNatureEntityGraph";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error,`Please select ${invalidField.message}.`,'head');
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/tdsNatureEntry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
              } else if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
                  }
                  );
                });
              } else {
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null });
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }
    else {
      oGbThis.isSubmitting = false;
    }
  }

  ManagePresaveValidations(): string {

    let msg = "";
    let consolidatedMessage = "";


    return consolidatedMessage;
  }

  validateForm(): string {

    const textRegex = /^[a-zA-Z0-9 %]+$/;
  
    const requiredFields = [
      { value: oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.TDSNature, name: 'TDS Nature', isTdsNature: true },
      { value: oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Status.Code, name: 'Status' },
      { value: oGbThis.oTDSNatureDataEntity.tdsNatureDataModel.Ledger.Text, name: 'Ledger' }
    ];
  
    let messages = requiredFields.reduce((msg, field) => {
  
      // Required field check
      if (!field.value || field.value === '-1' || field.value === 0) {
        msg += `${field.name}, `;
        return msg;
      }
  
      // Special character validation ONLY for TDS Nature (allow %)
      if (field.isTdsNature && typeof field.value === 'string') {
        if (!textRegex.test(field.value)) {
          msg += `${field.name} (invalid characters), `;
        }
      }
  
      return msg;
    }, '');
  
    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelCN') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};