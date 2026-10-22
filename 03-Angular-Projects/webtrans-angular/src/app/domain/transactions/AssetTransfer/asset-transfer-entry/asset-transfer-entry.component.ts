
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';
// import { GeneralStateService } from 'src/app/framework/core/general-state.service';

import { GeneralStateService } from 'src/app/framework/core/general-state-service.service';



let sGbComponentId = 'LGT_ASSET_TRANSFER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-asset-transfer-entry',
  templateUrl: './asset-transfer-entry.component.html',
  styleUrls: ['./asset-transfer-entry.component.css']
})
export class AssetTransferEntryComponent implements OnInit {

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
    private oUxMsgService: UxMsgService, private ogeneralStateService: GeneralStateService,
  ) { }

  @ViewChildren('ExchangeHead,NewAss', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;   // # in label


  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  AssigneeType: any = { "Code": "-1", "Text": "" };
  Assignee: any = { "Code": "-1", "Text": "" };

  DetailEmptyRecord: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  sActiveDataTab: string = 'MainEntry';
  RoundingAmount: any = {};
  fromManageAsset: boolean = false;

  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.fromManageAsset = params['From'] === 'ManageAsset';

    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

    console.log('oLocalIP', oGbThis.oLocalIP)
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "assettransferentry";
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

  getEntryPageData(oEvent: any): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LIST_ITEM",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", oGbThis.sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_ASSET_TRANSFER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      // CRITICAL FIX: Similar to the Asset Allocation component, we must format the date.
      // The database returns a full timestamp, but the HTML date input only accepts YYYY-MM-DD.
      if (oGbThis.oDataEntity.exchangeHead?.CreatedDate) {
        oGbThis.oDataEntity.exchangeHead.CreatedDate = oGbThis.oDataEntity.exchangeHead.CreatedDate.split('T')[0];
      }
      if (oGbThis.fromManageAsset) {
        oGbThis.getPartItemsFromManageAsset();
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.exchangeHead)) {
        sLoadMsg = "Please enter data to create new entry";
      }
      else {
        sLoadMsg = "Selected record is open, data can be modified and saved";
      }

      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
    });
  }
  getPartItemsFromManageAsset() {
    const stateSvc = oGbThis.ogeneralStateService as GeneralStateService;
    const partItems = stateSvc.getOnce<any[] | number>('PART_ITEMS');
    // stop if -1 or empty
    if (!Array.isArray(partItems) || partItems.length === 0 || partItems[0] === -1) {
      return;
    }
    oGbThis.addToList = partItems as any[];
    console.log('Part Items:', oGbThis.addToList);
    if (oGbThis.addToList.length) {
      const firstItem = oGbThis.addToList[0];
      // oGbThis.oDataEntity.exchangeHead.ExchangeHeadToItemMaster.Code = firstItem.SrNo;
      oGbThis.oDataEntity.exchangeHead.ExchangeHeadToItemMaster.Text = firstItem['Item Name'];
      oGbThis.oDataEntity.exchangeHead.ExchangeHeadToItemMaster.Code = firstItem.Item_rowid;
      oGbThis.oDataEntity.exchangeHead.InventoryRowId = firstItem.Item_Code || '';
      oGbThis.oDataEntity.exchangeHead.InventoryAssigneeType.Code = firstItem.assigneeType_Code || '';
      oGbThis.oDataEntity.exchangeHead.InventoryAssigneeType.Text = firstItem.AssigneeType || '';
      oGbThis.oDataEntity.exchangeHead.InventoryAssignee.Code = firstItem.Assignee_Code || '';
      oGbThis.oDataEntity.exchangeHead.InventoryAssignee.Text = firstItem.Assignee || '';
      oGbThis.oDataEntity.exchangeHead.InventorySerialNo = firstItem.SrNo || '';;
    }
  }
  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    this.isSubmitting = true;
    if (sGbEntityRowId === '-1') {
      oGbThis.oDataEntity.exchangeHead.CreatedIP = oGbThis.oLocalIP;

    }
    if (sGbEntityRowId !== '-1') {
      oGbThis.oDataEntity.exchangeHead.UpdatedIP = oGbThis.oLocalIP;

      console.log('IP Adress', oGbThis.oDataEntity.exchangeHead.UpdatedIP)
    }

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const invaliddate = oGbThis.validateDate();
    if (invaliddate) {
      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invaliddate}. `, oGbThis);
      return;
    }

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }


    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        
          let sRoutePath: string = "/assettransferentry";

          oGbThis.oComboDialogService.openInfoDialog(
            'Save',
            'Save Status',
            oApiResponse.DataOutPackets["StatusMsg"],
            ['ok']
          ).afterClosed().subscribe(() => {

            if (sGbEntityRowId === '-1') {

              // Add Mode -> Open blank form
              oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                oGbThis.oRouter.navigate([sRoutePath], {
                  queryParams: {
                    EntityRowId: '-1',
                    LegacySessionId: sGbLegacySessionId
                  }
                });
              });

            } else {

              // Edit Mode -> Stay on same page
              sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];

            }

          });

          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }
  }

  ///combo//
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.exchangeHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectItemForAssetTransfer':
        //  console.log("oSearchDataSpec", oSearchDataSpec)
        break;
      case 'SelectApplistForAssetTransfer':
        console.log("oSearchDataSpecApplist", oSearchDataSpec)
        oSearchDataSpec.CustomSearchParms['sSelectedAppListElm'] = oGbThis.oDataEntity.exchangeHead.AssigneeType.Code || '';  // or appropriate value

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

      case 'SelectItemForAssetTransfer':
        oGbThis.oDataEntity.exchangeHead.ExchangeHeadToItemMaster.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.exchangeHead.ExchangeHeadToItemMaster.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.exchangeHead.InventoryRowId = aSelectedRecords[0].InventoryRowId;
        oGbThis.oDataEntity.exchangeHead.InventoryAssigneeType.Code = aSelectedRecords[0].Inventory_AssigneeType_RowId;
        oGbThis.oDataEntity.exchangeHead.InventoryAssigneeType.Text = aSelectedRecords[0].Inventory_AssigneeType;
        oGbThis.oDataEntity.exchangeHead.InventoryAssignee.Code = aSelectedRecords[0].Inventory_Assignee_RowId;
        oGbThis.oDataEntity.exchangeHead.InventoryAssignee.Text = aSelectedRecords[0].Inventory_Assignee;
        oGbThis.oDataEntity.exchangeHead.InventorySerialNo = aSelectedRecords[0].Inventory_SerialNo;

        sComboTargetId = 'ExchangeHead';
        break;

      case 'SelectApplistForAssetTransfer':
        oGbThis.oDataEntity.exchangeHead.AssignTo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.exchangeHead.AssignTo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'NewAss';
        break;

      default:
    }

    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectItemForAssetTransfer':
        oGbThis.oDataEntity.exchangeHead.ExchangeHeadToItemMaster = oEmptyFk;
        sFieldName = 'ExchangeHead';
        break;

      case 'SelectApplistForAssetTransfer':
        oGbThis.oDataEntity.exchangeHead.AssignTo = oEmptyFk;
        sFieldName = 'NewAss';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "assettransferviewlist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'LIST_ITEM':
        const LIST_ITEM = oGbThis.oAppDataLists.LIST_ITEM.find(
          (option) => option.Code === oGbThis.oDataEntity.exchangeHead.AssigneeType.Code);

        if (LIST_ITEM) {
          oGbThis.oDataEntity.exchangeHead.AssigneeType.Text = LIST_ITEM.Text;
        }
        console.log('Assignee Type', oGbThis.oDataEntity.exchangeHead.AssigneeType.Code,
          oGbThis.oDataEntity.exchangeHead.AssigneeType.Text);
        break;
    }
  }

  validateForm(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.exchangeHead?.ExchangeHeadToItemMaster?.Text, codeValue: oGbThis.oDataEntity?.exchangeHead?.ExchangeHeadToItemMaster?.Code, name: 'Item' },
      { textValue: oGbThis.oDataEntity?.exchangeHead?.AssigneeType?.Text, codeValue: oGbThis.oDataEntity?.exchangeHead?.AssigneeType?.Code, name: 'Assignee Type' },
      { textValue: oGbThis.oDataEntity?.exchangeHead?.AssignTo?.Text, codeValue: oGbThis.oDataEntity?.exchangeHead?.AssignTo?.Code, name: 'Assignee' },
    ];

    // Check required fields
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      // Check for empty or invalid text fields
      if (textValue === null || textValue.trim() === '' || textValue.trim() === 'Please select') {
        return name; // Return the first invalid text field name
      }

      // Check for invalid code fields (e.g., -1 or 0)
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name; // Return the first invalid code field name
      }
    }

    return null;
  }

  validateDate(): string {
    const messages: string[] = [];
    const poDateStr = oGbThis.oDataEntity.exchangeHead?.CreatedDate;

    if (!poDateStr) {
      messages.push('Date');
    } else {
      const poDate = new Date(poDateStr);
      const today = new Date();
      const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1);

      if (poDate > today) messages.push('Created Date is in the future');
      if (poDate < fyStart) messages.push('Date is not within current financial year');
    }

    return messages.length ? `Valid or required fields (${messages.join(', ')})` : '';
  }
}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {

    if (page === 'head') {
      oGbThis.sUxMsg = sMsgType;
      oGbThis.sUxMsg = sMsg;
    } else {
      oGbThis.sUxMsg = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }

  }
};