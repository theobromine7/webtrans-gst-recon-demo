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
let sGbComponentId = 'LGT_TRIP_CATEGORY';
let ManageMsgPanel: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-trip-category-entry',
  templateUrl: './trip-category-entry.component.html',
  styleUrls: ['./trip-category-entry.component.css']
})
export class TripCategoryEntryComponent implements OnInit {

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

  @ViewChildren('', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oTripCategoryDataEntity: any = {};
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
    oGbThis.getTripCategoryEntryPageData();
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

  onClickBackToTripCategoryViewList(oEvent: any) {
    let sRoutePath: string = "tripCategorylist";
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTripCategoryDataEntity.tripCategoryDataModel)) {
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

    switch (sSearchDataConfigId) {

      // case 'SelectTDSNatureForTDS':
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.TdsNature.Code = aSelectedRecords[0].Code;
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.TdsNature.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'TdsNature';
      //   break;
      // case 'SelectItemCategoryForTDS':
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CategoryId.Code = aSelectedRecords[0].Code;
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CategoryId.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'CategoryId';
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

      // case 'SelectTDSNatureForTDS':
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.TdsNature = oEmptyFk;
      //   sFieldName = 'TdsNature';
      //   break;
      // case 'SelectItemCategoryForTDS':
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CategoryId = oEmptyFk;
      //   sFieldName = 'CategoryId';
      //   break;
      default:
    }

    return oPageFkFieldsKeys;
  }


  getTripCategoryEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getTripCategoryEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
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
      oGbThis.oTripCategoryDataEntity = JSON.parse(oApiResponse.DataOutPackets["TripCategoryDataEntity"]);
      console.log('oTripCategoryDataEntity:', oGbThis.oTripCategoryDataEntity);
      console.log('EntityRowId:', sGbEntityRowId);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');
      const HH = String(now.getHours()).padStart(2, '0');
      const MM = String(now.getMinutes()).padStart(2, '0');
      
   
      
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {

        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.repairReceiveHead);
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.ModifyDate = oGbThis.Currentdatetime;
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.repairReceiveHead, 'Party,State,TDSNature', 'Party,State,TDSNature');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

    });
  }

  onFormChangeEvent(oEvent: any) {
  }
  GoToTripCategoryEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "tripCategoryentry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  //Edit Code on EntryPage End

  onApplistDropchange(dp: string) {
    switch (dp) {
      // case 'OBJECT_STATUS':
      //   const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
      //     (option) => option.Code === oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Status.Code
      //   );
      //   if (OBJECT_STATUS) {
      //     oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Status.Text = OBJECT_STATUS.Text;
      //   }
      //   console.log('Status', oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Status.Code, oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Status.Text);

      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Status.Code = -1;
      //   oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Status.Text = '';
      //   // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');

       // break;


    }
  }

  isSubmitting: boolean = false;
  SaveTripCategoryEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    // oGbThis.oDataEntity.repairReceiveHeadCreatedIP = oGbThis.oLocalIP;
    // oGbThis.oDataEntity.repairReceiveHeadUpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oTripCategoryDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveTripCategoryEntityGraph";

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
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/tripCategoryentry";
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

  validateForm(): string {
    const requiredFields = [
      { value: oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Prefix, name: 'Prefix' },
      { value: oGbThis.oTripCategoryDataEntity.tripCategoryDataModel.Category, name: 'Category' }
    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1' || field.value === 0) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
  }


}



