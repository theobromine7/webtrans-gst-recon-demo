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
let sGbComponentId = 'LGT_TASK_MASTER';
let ManageMsgPanel: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-taskmasterentry',
  templateUrl: './taskmasterentry.component.html',
  styleUrls: ['./taskmasterentry.component.css']
})
export class TaskmasterentryComponent implements OnInit {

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

  oTaskMasterDataEntity: any = {};
  oSubTaskEmptyRecord: any = {};
  sSubTaskEmptyRecord: string = '';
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

  isEditMode = true;
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];

    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getTaskMasterEntryPageData();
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

  onClickBackToTaskMasterViewList(oEvent: any) {
    let sRoutePath: string = "taskMasterList";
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTaskMasterDataEntity.taskMasterDataModel)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      // case 'SelectLedgerForTDSNature':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      //  case 'SelectLedgerForParty_Master':
      // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      // break;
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

    switch (sSearchDataConfigId) {
      // case 'SelectLedgerForTDSNature':
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Ledger.Code = aSelectedRecords[0].Code;
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Ledger.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'Ledger';
      //   break;
      // case 'SelectLedgerForParty_Master':
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Ledger.Code = aSelectedRecords[0].Code;
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Ledger.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'Ledger';
      //   break;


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
      // case 'SelectLedgerForTDSNature':
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Ledger = oEmptyFk;
      //   sFieldName = 'Ledger';
      //   break;

      // case 'SelectLedgerForParty_Master':
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Ledger = oEmptyFk;
      //   sFieldName = 'Ledger';
      //   break;

      default:
    }


    return oPageFkFieldsKeys;
  }


  getTaskMasterEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getTaskMasterEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);

      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oTaskMasterDataEntity = JSON.parse(oApiResponse.DataOutPackets["TaskMasterDataEntity"]);
      console.log('oTaskMasterDataEntity:', oGbThis.oTaskMasterDataEntity);
      console.log('EntityRowId:', sGbEntityRowId);
      oGbThis.oSubTaskEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SubTaskEmptyRecord"]);
      oGbThis.sSubTaskEmptyRecord = oApiResponse.DataOutPackets["SubTaskEmptyRecord"];
      console.log("oSubTaskEmptyRecord", oGbThis.oSubTaskEmptyRecord);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');
      const HH = String(now.getHours()).padStart(2, '0');
      const MM = String(now.getMinutes()).padStart(2, '0');

      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTaskMasterDataEntity.taskMasterDataModel)) {
        sLoadMsg = "Please enter data to create new entry";
      }
      else {
        sLoadMsg = "Selected record is open, data can be modified and saved";
      }
      // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {

        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.CreateUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.CreateUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

      }
      else {
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.ModifyUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.ModifyDate = oGbThis.Currentdatetime;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oTaskMasterDataEntity.taskMasterDataModel.UpdatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      }

    });
  }

  onFormChangeEvent(oEvent: any) {
  }

  GoToTaskMasterEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "taskMasterEntry";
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
      // case 'OBJECT_STATUS':
      //   const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
      //     (option) => option.Code === oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Status.Code
      //   );
      //   if (OBJECT_STATUS) {
      //     oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Status.Text = OBJECT_STATUS.Text;
      //   }
      //   console.log('Status', oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Status.Code, oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Status.Text);

      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Status.Code = -1;
      //   oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Status.Text = '';
      //   // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');

      //   break;


    }
  }

  isSubmitting: boolean = false;
  SaveTaskMasterEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    // oGbThis.oTaskMasterDataEntity.repairReceiveHeadCreatedIP = oGbThis.oLocalIP;
    // oGbThis.oTaskMasterDataEntity.repairReceiveHeadUpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oTaskMasterDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveTaskMasterEntityGraph";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}`);
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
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
          oGbThis.oTaskMasterDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/taskMasterEntry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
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


  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oTaskMasterDataEntity.subTask);
    oGbThis.recalculateHeaderTotals();

  }
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oTaskMasterDataEntity.subTask.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    console.log("oGbThis.oTaskMasterDataEntity.subTask", oGbThis.oTaskMasterDataEntity.subTask);

    if (recordToEdit) {
      // Make a deep copy to avoid directly editing the original object
      oGbThis.oSubTaskEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      //oGbThis.oSubTaskEmptyRecord = { ...recordToEdit };

      console.log("oGbThis.oSubTaskEmptyRecord", oGbThis.oSubTaskEmptyRecord);

      // Show appropriate user message
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSubTaskEmptyRecord)) {
        sLoadMsg = "Please Enter Details";
      } else {
        sLoadMsg = "Selected record is open, data can be modified";
      }
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);


    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onAddAndClearItem() {
    oGbThis.onClickAddItems();
    //oGbThis.ClearList();
  }

  //  onClickAddItems() {

  //     const invalidField = oGbThis.validateDetailRecord();
  //     if (invalidField) {
  //       oGbThis.isSubmitting = false;
  //       //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
  //       oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

  //       return;
  //     }
  //     const detail = oGbThis.oSubTaskEmptyRecord;

  //     const existingIndex = oGbThis.oTaskMasterDataEntity.subTask.findIndex(
  //       (record) => record.RowId === detail.RowId
  //     );

  //     if (existingIndex === -1) {
  //       const newRecord = { ...detail };
  //       newRecord.RowId = newRecord.RowId || oGbThis.oTaskMasterDataEntity.subTask.length + 1;
  //       oGbThis.oTaskMasterDataEntity.subTask.push(newRecord);
  //     } else {
  //       oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
  //       oGbThis.oTaskMasterDataEntity.subTask[existingIndex] = { ...detail };
  //     }  
  //         //  Reset to empty record
  //     oGbThis.oSubTaskEmptyRecord = JSON.parse(oGbThis.sSubTaskEmptyRecord);
  //     oGbThis.recalculateHeaderTotals();
  //   }


  onClickAddItems() {

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.oUxMsgService.showUxMessage(  MsgType.Error,  `${invalidField}. `,
        oGbThis
      );
      return;
    }
  
    // Clone form object
    const detail = { ...oGbThis.oSubTaskEmptyRecord };
  
    // UPDATE FLOW
    if (detail.RowId && detail.RowId > 0) {
  
      const index = oGbThis.oTaskMasterDataEntity.subTask.findIndex(
        r => r.RowId === detail.RowId
      );
  
      if (index !== -1) {
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
        oGbThis.oTaskMasterDataEntity.subTask[index] = detail;
      }  
    }
    //  ADD FLOW
    else {  
      detail.RowId = oGbThis.oTaskMasterDataEntity.subTask.length + 1;
      oGbThis.oTaskMasterDataEntity.subTask.push(detail);
  
    }  
    // Reset form
    oGbThis.oSubTaskEmptyRecord = JSON.parse(oGbThis.sSubTaskEmptyRecord);
  
    // Recalculate header totals
    oGbThis.recalculateHeaderTotals();
  }
  
  


recalculateHeaderTotals(): void {

  const task = oGbThis.oTaskMasterDataEntity.subTask || [];

  if(task.length === 0) {
  // No details → allow manual entry
  return;
}

let totalHours = 0;
let totalCost = 0;

task.forEach(item => {
  totalHours += Number(item.Hours || 0);
  totalCost += Number(item.Cost || 0);
});

oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Hours = totalHours;
oGbThis.oTaskMasterDataEntity.taskMasterDataModel.Cost = totalCost;
    }


processEnableDisableDataMatrix(sControlId: string): boolean {

  let lRetValue: boolean = false;

  switch (sControlId) {

    case 'TaskHours':
    case 'TaskCost':
      // Disable header Hours & Cost if at least one detail row exists
      if (
        oGbThis.oTaskMasterDataEntity?.subTask &&
        oGbThis.oTaskMasterDataEntity.subTask.length > 0
      ) {
        lRetValue = true;
      }
      break;

    default:
      lRetValue = false;
      break;
  }

  return lRetValue;
}


validateForm(): string {

  const model = oGbThis.oTaskMasterDataEntity.taskMasterDataModel;
  const textRegex = /^[a-zA-Z0-9\s&_,.\-]+$/;

  const requiredFields = [
    { value: model?.Title, name: 'Title', checkRegex: true },
    { value: model?.Hours, name: 'Hours', isNumber: true },
    { value: model?.Cost, name: 'Cost', isNumber: true }
  ];

  let messages = '';
  let specialCharErrors = '';
  let negativeNumberErrors = '';

  for (const field of requiredFields) {

    // Required validation
    if (field.value == null || field.value === '' || field.value === '-1' || field.value === 0) {
      messages += `${field.name}, `;
      continue;
    }

    // Negative number validation
    if (field.isNumber && typeof field.value === 'number') {
      if (field.value < 0) {
        negativeNumberErrors += `${field.name}, `;
        continue;
      }
    }

    // Special character validation (Title only)
    if (field.checkRegex && typeof field.value === 'string') {
      if (!textRegex.test(field.value.trim())) {
        specialCharErrors += `${field.name}, `;
      }
    }
  }

  messages = messages.replace(/,\s*$/, '');
  specialCharErrors = specialCharErrors.replace(/,\s*$/, '');
  negativeNumberErrors = negativeNumberErrors.replace(/,\s*$/, '');

  if (messages) {
    return `Valid or required fields (${messages})`;
  }

  if (negativeNumberErrors) {
    return `Negative values are not allowed for (${negativeNumberErrors})`;
  }

  if (specialCharErrors) {
    return `Invalid special characters in (${specialCharErrors})`;
  }

  return '';
}




validateDetailRecord(): string {

  const record = oGbThis.oSubTaskEmptyRecord;
  const textRegex = /^[a-zA-Z0-9\s&_,.\-]+$/;

  let messages = '';
  let specialCharErrors = '';
  let negativeNumberErrors = '';

  // Description Required
  if (!record?.Description || record.Description === '-1') {
    messages += 'Description, ';
  }
  else if (!textRegex.test(record.Description.trim())) {
    specialCharErrors += 'Description, ';
  }

  // Hours Required
  if (record?.Hours == null || record.Hours === 0) {
    messages += 'Hours, ';
  }
  else if (record.Hours < 0) {
    negativeNumberErrors += 'Hours, ';
  }

  // Cost Required
  if (record?.Cost == null || record.Cost === 0) {
    messages += 'Cost, ';
  }
  else if (record.Cost < 0) {
    negativeNumberErrors += 'Cost, ';
  }

  messages = messages.replace(/,\s*$/, '');
  specialCharErrors = specialCharErrors.replace(/,\s*$/, '');
  negativeNumberErrors = negativeNumberErrors.replace(/,\s*$/, '');

  if (messages) {
    return `Valid or required fields (${messages})`;
  }

  if (negativeNumberErrors) {
    return `Negative values are not allowed for (${negativeNumberErrors})`;
  }

  if (specialCharErrors) {
    return `Invalid special characters in (${specialCharErrors})`;
  }

  return '';
}


}


