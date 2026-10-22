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
let sGbComponentId = 'LGT_TDS';
let ManageMsgPanel: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-tds-entry',
  templateUrl: './tds-entry.component.html',
  styleUrls: ['./tds-entry.component.css']
})

export class TdsEntryComponent implements OnInit {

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

  @ViewChildren('TdsNature,CategoryId', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oTDSMasterDataEntity: any = {};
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
    oGbThis.getTDSEntryPageData();
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }


  onClickBackToTDSViewList(oEvent: any) {
    let sRoutePath: string = "tdslist";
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTDSMasterDataEntity.tdsDataModel)) {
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

      case 'SelectTDSNatureForTDS':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectItemCategoryForTDS':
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

      case 'SelectTDSNatureForTDS':
        oGbThis.oTDSMasterDataEntity.tdsDataModel.TdsNature.Code = aSelectedRecords[0].Code;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.TdsNature.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TdsNature';
        break;
      case 'SelectItemCategoryForTDS':
        oGbThis.oTDSMasterDataEntity.tdsDataModel.CategoryId.Code = aSelectedRecords[0].Code;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.CategoryId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CategoryId';
        break;

      default:
    }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectTDSNatureForTDS':
        oGbThis.oTDSMasterDataEntity.tdsDataModel.TdsNature = oEmptyFk;
        sFieldName = 'TdsNature';
        break;
      case 'SelectItemCategoryForTDS':
        oGbThis.oTDSMasterDataEntity.tdsDataModel.CategoryId = oEmptyFk;
        sFieldName = 'CategoryId';
        break;
      default:
    }

    return oPageFkFieldsKeys;
  }


  getTDSEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getTDSEntryPageData';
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
      oGbThis.oTDSMasterDataEntity = JSON.parse(oApiResponse.DataOutPackets["TDSMasterDataEntity"]);
      console.log('oTDSMasterDataEntity:', oGbThis.oTDSMasterDataEntity);
      console.log('EntityRowId:', sGbEntityRowId);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');
      const HH = String(now.getHours()).padStart(2, '0');
      const MM = String(now.getMinutes()).padStart(2, '0');
      
      // If EffectiveDate is empty, set current date-time in proper datetime-local format
      if (!oGbThis.oTDSMasterDataEntity.tdsDataModel.EffectiveDate) {
        oGbThis.oTDSMasterDataEntity.tdsDataModel.EffectiveDate =
          `${yyyy}-${mm}-${dd}T${HH}:${MM}`;
      } else {
        // convert API format "2025-11-20T00:00:00" → "2025-11-20T00:00"
        const dt = oGbThis.oTDSMasterDataEntity.tdsDataModel.EffectiveDate;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.EffectiveDate =
          dt.substring(0, 16); // yyyy-MM-ddTHH:mm
      }
      
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {

        oGbThis.oTDSMasterDataEntity.tdsDataModel.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.repairReceiveHead);
        oGbThis.oTDSMasterDataEntity.tdsDataModel.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.ModifyDate = oGbThis.Currentdatetime;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.repairReceiveHead, 'Party,State,TDSNature', 'Party,State,TDSNature');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

    if (sGbEntityRowId === '-1') {
        const defaultOptionnormal = oGbThis.oAppDataLists.OBJECT_STATUS
          .find(option => option.Text === 'Active');
        if (defaultOptionnormal) {
          oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Code = defaultOptionnormal.Code;
          oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Text = defaultOptionnormal.Text;
        }
      }

    });
  }

  onFormChangeEvent(oEvent: any) {
  }
  GoToTDSEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "tdsentry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId ,LegacySessionId: sGbLegacySessionId}, queryParamsHandling: null
      }

      );
    });
  }
  //Edit Code on EntryPage End

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'OBJECT_STATUS':
        const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option) => option.Code === oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Code
        );
        if (OBJECT_STATUS) {
          oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Text = OBJECT_STATUS.Text;
        }
        console.log('Status', oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Code, oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Text);

        oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Code = -1;
        oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Text = '';
        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');

        break;


    }
  }

  isSubmitting: boolean = false;
  SaveTDSEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    // oGbThis.oDataEntity.repairReceiveHeadCreatedIP = oGbThis.oLocalIP;
    // oGbThis.oDataEntity.repairReceiveHeadUpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oTDSMasterDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveTDSEntityGraph";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error,`Please select ${invalidField}.`,'head');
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
          let sRoutePath: string = "/tdsentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
              } else if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId,LegacySessionId: sGbLegacySessionId },
                  }
                  );
                });
              } else {
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId ,LegacySessionId: sGbLegacySessionId}, queryParamsHandling: null });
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
    //  else {
    //   if (consolidatedMessage !== "") {
    //     consolidatedMessage = "Please select (" + consolidatedMessage.trimEnd().replace(/,\s*$/, ")");
    //   }
    // }

    // if (msg.trim() === "") {
    //   return consolidatedMessage;
    // }
    return consolidatedMessage;
  }

  // validateForm(): string {
  //   const requiredFields = [
  //     { value :oGbThis.oTDSMasterDataEntity.tdsDataModel.Title, name:'Title'},
  //     { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.EffectiveDate, name: 'Effective Date' },
  //     { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.TaxRate, name: 'Tax Rate' },
  //     { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Code, name: 'Status' },
  //     { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.CategoryId.Text, name: 'Category' }
  //   ];

  //   let messages = requiredFields.reduce((msg, field) => {
  //     if (!field.value || field.value === '-1' || field.value === 0) {
  //       msg += `${field.name}, `;
  //     }
  //     return msg;
  //   }, '');

  //   messages = messages.replace(/,\s*$/, '');
  //   return messages ? `Valid or required fields (${messages})` : '';
  // }
validateForm(): string {

  const requiredFields = [
    { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.Title, name: 'Title' },
    { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.EffectiveDate, name: 'Effective Date' },
    { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.TaxRate, name: 'Tax Rate' },
    { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.Status.Code, name: 'Status' },
    { value: oGbThis.oTDSMasterDataEntity.tdsDataModel.CategoryId.Text, name: 'Category' }
  ];

  let messages = requiredFields.reduce((msg, field) => {
    if (!field.value || field.value === '-1' || field.value === 0) {
      msg += `${field.name}, `;
    }
    return msg;
  }, '');

  messages = messages.replace(/,\s*$/, '');

  if (messages) {
    return `Missing required fields (${messages})`;
  }

  // 🔹 Title Validation
  const titleName = oGbThis.oTDSMasterDataEntity.tdsDataModel.Title;

  const regex = /^[a-zA-Z0-9 &_~']+$/;

  if (titleName && !regex.test(titleName)) {
    return "Title can only contain letters, numbers and special characters (_ & ~ ').";
  }

  return "";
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