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
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { GeneralStateService } from 'src/app/framework/core/general-state-service.service';

let sGbComponentId = 'LGT_ASSET_ALLOCATION';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-asset-allocation-entry',
  templateUrl: './asset-allocation-entry.component.html',
  styleUrls: ['./asset-allocation-entry.component.css']
})
export class AssetAllocationEntryComponent implements OnInit {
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
    private oUxMsgService: UxMsgService,
    private ogeneralStateService: GeneralStateService,
  ) { }
  @ViewChildren('CategoryName,IssueDetToItemMaster,CostCentersRowId,AssignTo', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  //oDataEntity: any = { assetAllocationDetails: [] };
  oDataEntity: any = { issueDeatils: [] };
  // oDataEntity: any = {};
  DetailEmptyRecord: any = {};
  sDetailEmptyRecord: string = '';
  oDetailEmptyRecord: any = {};
  // sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  // sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  sActiveDataTab: string = 'MainEntry';
  RoundingAmount: any = {};
  //AvlQuantity: any = {};
  addToList: any[] = [];
  selectedItems: any[] = [];
  fromManageAsset: boolean = false;
  ngOnInit(): void {

    oGbThis = this;
    // oGbThis.oActivatedRoute.queryParams.subscribe(params => {
    //   sGbEntityRowId = params['EntityRowId'];
    // });
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    // oGbThis.oDataEntity.issueDeatils = oGbThis.oDataEntity.issueDeatils || [];


    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.fromManageAsset = params['From'] === 'ManageAsset';

    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.issueHead)) {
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
      case 'SelectItemCategoryForAssetAllocation':
        console.log("oSearchDataSpec", oSearchDataSpec)
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;

        break;
     case 'SelectItemForAssetAllocation':

  const excludeRowIds = oGbThis.oDataEntity.issueDeatils
    .filter((x: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
    .map((x: any) => x.IssueDetToItemMaster?.Code)
    .filter((x: any) => x && x !== '-1')
    .join(',');

  oSearchDataSpec.CustomSearchParms['sSelectedCategoryId'] =
    oGbThis.oDetailEmptyRecord.CategoryName?.Code || '';

  oSearchDataSpec.CustomSearchParms['exclude'] = excludeRowIds;

  break;
      case 'SelectApplistForAssetAllocation':
        console.log("oSearchDataSpecApplist", oSearchDataSpec)
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sSelectedAppListElm'] = oGbThis.oDataEntity?.issueHead?.IssueDetToAppList?.Code || '';  // or appropriate value

        break;
      case 'SelectCostCenterForAssetAllocation':
        console.log("oSearchDataSpecCostCenter", oSearchDataSpec)
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;

        break;



      default:
    }

    return oSearchDataSpec;
  }
  // onAppListChange(sSelectedCode: string): void {
  //   const selectedObj = this.oAppDataLists.LIST_ITEM.find(item => item.Code === sSelectedCode);
  //   if (selectedObj) {
  //     oGbThis.oDetailEmptyRecord.IssueDetToAppList.Text = selectedObj.Text;
  //   } else {
  //     oGbThis.oDetailEmptyRecord.IssueDetToAppList.Text = null;
  //   }
  // }


  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

      case 'SelectItemCategoryForAssetAllocation':
        oGbThis.oDetailEmptyRecord.CategoryName.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.CategoryName.Text = aSelectedRecords[0].Text;

        oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Code = -1;
        oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Text = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'IssueDetToItemMaster', 'IssueDetToItemMaster');


        // oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CategoryName';
        break;

      case 'SelectItemForAssetAllocation':
        console.log(aSelectedRecords[0]);
        oGbThis.selectedItems = aSelectedRecords;
        oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Text = aSelectedRecords[0].Text;
        //oGbThis.AvlQuantity = aSelectedRecords[0].AvlQuantity
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'IssueDetToItemMaster', 'IssueDetToItemMaster');
        oGbThis.oDetailEmptyRecord.SerialNo = aSelectedRecords[0].SerialNo;

        sComboTargetId = 'IssueDetToItemMaster';


        // show selected item names in textbox
        // oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Text =
        //   aSelectedRecords.map((x: any) => x.Text).join(', ');

        // // set first item code (required for validation)
        // if (aSelectedRecords.length > 0) {
        //   oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Code = aSelectedRecords[0].Code;
        // }

        // oGbThis.oComboDialogService.autoPopulateComboTexts(
        //   oGbThis.oDetailEmptyRecord,
        //   'IssueDetToItemMaster',
        //   'IssueDetToItemMaster'
        // );

        // sComboTargetId = 'IssueDetToItemMaster';

        break;

      case 'SelectApplistForAssetAllocation':
        oGbThis.oDataEntity.issueHead.AssignTo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.issueHead.AssignTo.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'AssignTo';
        break;

      case 'SelectCostCenterForAssetAllocation':
        oGbThis.oDetailEmptyRecord.CostCentersRowId.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.CostCentersRowId.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'CostCentersRowId';
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectItemCategoryForAssetAllocation':
        oGbThis.oDetailEmptyRecord.CategoryName = oEmptyFk;
        //oGbThis.oDetailEmptyRecord.IssueDetToItemMaster = oEmptyFk;
        sFieldName = 'CategoryName';
        break;

      case 'SelectItemForAssetAllocation':
        oGbThis.oDetailEmptyRecord.IssueDetToItemMaster = oEmptyFk;
        sFieldName = 'IssueDetToItemMaster';
        break;

      case 'SelectCostCenterForAssetAllocation':
        oGbThis.oDetailEmptyRecord.CostCentersRowId = oEmptyFk;
        sFieldName = 'CostCentersRowId';
        break;
      case 'SelectApplistForAssetAllocation':
        oGbThis.oDataEntity.issueHead.AssignTo = oEmptyFk;
        sFieldName = 'AssignTo';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }


  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "assetAllocationViewlist";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  onClickGoToAssetAllocationEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "assetAllocationEntry";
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
  onClickAddItems() {
    if (!oGbThis.oDataEntity || !Array.isArray(oGbThis.oDataEntity.issueDeatils)) {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, "Data structure is not initialized properly.", oGbThis);
      return;
    }

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      return;
    }

    // const isDuplicate = oGbThis.oDataEntity.issueDeatils.some((record: any) =>
    //   record.IssueDetToItemMaster?.Code === oGbThis.oDetailEmptyRecord.IssueDetToItemMaster?.Code &&
    //   record.RowId !== oGbThis.oDetailEmptyRecord.RowId &&
    //   record.DataState?.DBAction !== 3
    // );

    // if (isDuplicate) {
    //   oGbThis.oUxMsgService.showUxMessage(
    //     MsgType.Error,
    //     "This Item is already added.",
    //     oGbThis
    //   );
    //   return;
    // }


    // const isDuplicate = oGbThis.oDataEntity.issueDeatils.some((record: any) => {

    //   const sameItem =
    //     (
    //       record.IssueDetToItemMaster?.Code &&
    //       record.IssueDetToItemMaster?.Code === oGbThis.oDetailEmptyRecord.IssueDetToItemMaster?.Code
    //     ) ||
    //     (
    //       record.SerialNo &&
    //       record.SerialNo === oGbThis.oDetailEmptyRecord.SerialNo
    //     );

    //   return (
    //     sameItem &&
    //     record.RowId !== oGbThis.oDetailEmptyRecord.RowId &&
    //     record.DataState?.DBAction !== 3
    //   );
    // });
////tsd
    // if (isDuplicate) {
    //   oGbThis.oUxMsgService.showUxMessage(
    //     MsgType.Error,
    //     "This Item is already added.",
    //     oGbThis
    //   );
    //   return;
    // }

    const existingIndex = oGbThis.oDataEntity.issueDeatils.findIndex(
      (record) => record.RowId === oGbThis.oDetailEmptyRecord.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...oGbThis.oDetailEmptyRecord };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.issueDeatils.length + 1;

      // Set ParentRowId explicitly on new insert
      newRecord.ParentRowId = oGbThis.oDataEntity.issueHead.RowId;

      console.log('newRecord', newRecord);
      oGbThis.oDataEntity.issueDeatils.push(newRecord);
      console.log('Pushed detail Data', oGbThis.oDataEntity.issueDeatils);
    } else {
      const existingRecord = oGbThis.oDataEntity.issueDeatils[existingIndex];
      // const updatedRecord = {
      //   ...existingRecord,
      //   ...oGbThis.oDetailEmptyRecord,

      //   //  Preserve ParentRowId if not manually changed
      //   ParentRowId: oGbThis.oDetailEmptyRecord.ParentRowId || existingRecord.ParentRowId || oGbThis.oDataEntity.issueHead.RowId,
      // };

      const updatedRecord = {
        ...existingRecord,
        ...oGbThis.oDetailEmptyRecord,
        DataState: {
          ...existingRecord.DataState
        }
      };

      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(updatedRecord);
      oGbThis.oDataEntity.issueDeatils[existingIndex] = updatedRecord;
      console.log('Record updated', oGbThis.oDataEntity.issueDeatils[existingIndex]);
    }

    oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
    // oGbThis.AvlQuantity = 0;
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CategoryName', 'CategoryName');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'IssueDetToItemMaster', 'IssueDetToItemMaster');
    // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CostCentersRowId', 'CostCentersRowId');

  }

  // onClickSelectMultiItems() {

  //   if (!oGbThis.selectedItems || oGbThis.selectedItems.length === 0) {
  //     oGbThis.oUxMsgService.showUxMessage(MsgType.Error, "Please select items.", oGbThis);
  //     return;
  //   }

  //   // group items by category
  //   const groupedItems: any = {};

  //   oGbThis.selectedItems.forEach((item: any) => {

  //     const category = item.Category_Text || 'Unknown';

  //     if (!groupedItems[category]) {
  //       groupedItems[category] = [];
  //     }

  //     groupedItems[category].push(item);

  //   });

  //   // loop category wise
  //   Object.keys(groupedItems).forEach(category => {

  //     groupedItems[category].forEach((item: any) => {

  //       oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Code = item.Code;
  //       oGbThis.oDetailEmptyRecord.IssueDetToItemMaster.Text = item.Text;

  //       oGbThis.oDetailEmptyRecord.CategoryName.Code = item.CategoryName_Code;
  //       oGbThis.oDetailEmptyRecord.CategoryName.Text = item.Category_Text;

  //       oGbThis.oDetailEmptyRecord.SerialNo = item.SerialNo;

  //       // existing function call
  //       oGbThis.onClickAddItems();

  //     });

  //   });

  //   oGbThis.selectedItems = [];

  // }


  onClickSelectMultiItems() {

    if (!oGbThis.selectedItems || oGbThis.selectedItems.length === 0) {
      oGbThis.oUxMsgService.showUxMessage(
        MsgType.Error,
        "Please select items.",
        oGbThis
      );
      return;
    }

    oGbThis.selectedItems.forEach((item: any) => {

      // Skip duplicate item
      const exists = oGbThis.oDataEntity.issueDeatils.some((d: any) =>
        d.IssueDetToItemMaster?.Code == item.Code &&
        d.DataState?.DBAction !== 3
      );

      if (exists) {
        return;
      }

      // Create fresh detail record
      const detail = JSON.parse(oGbThis.sDetailEmptyRecord);

      detail.CategoryName.Code = item.CategoryName_Code;
      detail.CategoryName.Text = item.Category_Text;

      detail.IssueDetToItemMaster.Code = item.Code;
      detail.IssueDetToItemMaster.Text = item.Text;

      detail.SerialNo = item.SerialNo;

      oGbThis.oDetailEmptyRecord = detail;

      oGbThis.onClickAddItems();

    });

    // Clear selection
    oGbThis.selectedItems = [];
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }


  getEntryPageData(oEvent: any): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LIST_ITEM",
      "EntityRowId": sGbEntityRowId
    };
    // oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    console.log("EntityRowId", oGbThis.sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_ASSET_ALLOCATION', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      // oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');

      if (!oGbThis.oDataEntity.issueHead.IssueDate) {
        oGbThis.oDataEntity.issueHead.IssueDate = `${yyyy}-${mm}-${dd}`;
      } else {
        oGbThis.oDataEntity.issueHead.IssueDate = oGbThis.oDataEntity.issueHead.IssueDate.split('T')[0];
      }

      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);

      console.log("oDataEntity", oGbThis.oDataEntity);
      console.log("oDetailEmptyRecord", oGbThis.oDetailEmptyRecord);

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.issueHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.issueHead.CreatedDate = oGbThis.Currentdatetime;
        // oGbThis.oDataEntity.issueHead.CreatedIP = oGbThis.oLocalIp;;
        //oGbThis.oDataEntity.issueHead.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.issueHead.IssueCreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.issueHead.IssueCreatedBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

        if (oGbThis.fromManageAsset) {
          oGbThis.getPartItemsFromManageAsset();
        }

      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.purchaseOrderHead);
        //oGbThis.oDataEntity.issueHead.UpdatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.issueHead.UpdatedDate = oGbThis.Currentdatetime;
        // oGbThis.oDataEntity.issueHead.UpdatedIP = oGbThis.oLocalIp;
        // oGbThis.oDataEntity.issueHead.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);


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

      // ✅ Set default from first item
      const firstItem = oGbThis.addToList[0];

      oGbThis.oDataEntity.issueHead.AssignTo.Text = firstItem.Assignee || '';
      oGbThis.oDataEntity.issueHead.AssignTo.Code = firstItem.Assignee_Code || '';
      oGbThis.oDataEntity.issueHead.IssueDetToAppList.Code = firstItem.assigneeType_Code || '';
      oGbThis.oDataEntity.issueHead.IssueDetToAppList.Text = firstItem.AssigneeType || '';

      oGbThis.addToList.forEach(item => {
        const detail = JSON.parse(JSON.stringify(oGbThis.oDetailEmptyRecord));
        detail.RowId = (oGbThis.oDataEntity?.issueDeatils?.length + 1);
        detail.ParentRowId = Number(sGbEntityRowId);

        detail.IssueDetToItemMaster.Text = item['Item Name'];
        detail.IssueDetToItemMaster.Code = item.Item_Code;
        // detail.IssueDetToItemMaster.Code = item.SrNo;
        detail.CategoryName.Text = item.Category;
        detail.CategoryName.Code = item.CategoryName_Code;

        detail.SerialNo = item.SrNo;
        detail.Quantity = item.StockQty;

        detail.DataState.DBAction = 0;
        // oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(detail);
        oGbThis.oDataEntity.issueDeatils.push(detail);
      });


      console.log(oGbThis.oDataEntity.issueDeatils)

    }
  }
  isSubmitting: boolean = false;


  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) return;

    console.log("inside save", oGbThis.oDataEntity);

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {

      // ✅ ADD THIS HERE (IMPORTANT FIX)
      // oGbThis.oDataEntity.issueDeatils.forEach(d => {
      //   if (d.DataState?.DBAction !== 0) {
      //     d.DataState.DBAction = 1; // UPDATE
      //   }
      // });

      oGbThis.oDataEntity.issueDeatils.forEach(d => {

        if (!d.DataState) {
          d.DataState = { DBAction: 0 };
        }

        if (d.DataState.DBAction === 3) {
          // DELETE → keep as delete
          d.DataState.DBAction = 3;
        }
        else if (d.DataState.DBAction === 0) {
          // NEW → keep as new
          d.DataState.DBAction = 0;
        }
        else {
          // EXISTING → UPDATE
          d.DataState.DBAction = 1;
        }

      });

      // 🔽 NOW stringify AFTER fixing DBAction
      let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);

      let oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
        sContext = "saveEntityGraph";

      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          oGbThis.isSubmitting = false;

          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
            return;
          }

          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

          oGbThis.oComboDialogService.openInfoDialog(
            'Save',
            'Save Status',
            oApiResponse.DataOutPackets["StatusMsg"],
            ['ok']
          ).afterClosed().subscribe(() => {
            console.log("Saved successfully");
          });
        }
      );

    } else {
      oGbThis.isSubmitting = false;
    }
  }
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';

    const recordToEdit = oGbThis.oDataEntity.issueDeatils.find(
      record => record.RowId === RowId
    );
    if (recordToEdit) {
      // oGbThis.oDetailEmptyRecord = { ...recordToEdit };
      oGbThis.oDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CategoryName', 'CategoryName');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'IssueDetToItemMaster', 'IssueDetToItemMaster');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CostCentersRowId', 'CostCentersRowId');

      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDetailEmptyRecord)) {
        sLoadMsg = "Please enter  details";
        // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
        //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      }
      else {
        sLoadMsg = "Selected record is open, data can be modified ";
        //ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
        //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  // onClickAddItems() {
  //   if (!oGbThis.oDataEntity || !Array.isArray(oGbThis.oDataEntity.issueDeatils)) {
  //     oGbThis.oUxMsgService.showUxMessage(MsgType.Error, "Data structure is not initialized properly.", oGbThis);
  //     return;
  //   }

  //   const invalidField = oGbThis.validateDetailRecord();
  //   if (invalidField) {
  //     oGbThis.isSubmitting = false;
  //     //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
  //     // oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

  //     return;
  //   }

  //   const existingIndex = oGbThis.oDataEntity.issueDeatils.findIndex(
  //     (record) => record.RowId === oGbThis.oDetailEmptyRecord.RowId
  //   );

  //   if (existingIndex === -1) {
  //     const newRecord = { ...oGbThis.oDetailEmptyRecord };
  //     newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.issueDeatils.length + 1;

  //     //  Set ParentRowId explicitly on new insert
  //     newRecord.ParentRowId = oGbThis.oDataEntity.issueHead.RowId;

  //     console.log('newRecord', newRecord);
  //     oGbThis.oDataEntity.issueDeatils.push(newRecord);
  //     console.log('Pushed detail Data', oGbThis.oDataEntity.issueDeatils);
  //   } else {
  //     const existingRecord = oGbThis.oDataEntity.issueDeatils[existingIndex];
  //     const updatedRecord = {
  //       ...existingRecord,
  //       ...oGbThis.oDetailEmptyRecord,

  //       //  Preserve ParentRowId if not manually changed
  //       ParentRowId: oGbThis.oDetailEmptyRecord.ParentRowId || existingRecord.ParentRowId || oGbThis.oDataEntity.issueHead.RowId,
  //     };

  //     oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(updatedRecord);
  //     oGbThis.oDataEntity.issueDeatils[existingIndex] = updatedRecord;
  //     console.log('Record updated', oGbThis.oDataEntity.issueDeatils[existingIndex]);
  //   }

  //   oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
  //   // oGbThis.AvlQuantity = 0;
  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CategoryName', 'CategoryName');
  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'IssueDetToItemMaster', 'IssueDetToItemMaster');
  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');
  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CostCentersRowId', 'CostCentersRowId');

  // }

  validateForm(): string {

    const requiredFields = [
      { textValue: 'Assignee Type', codeValue: oGbThis.oDataEntity.issueHead?.IssueDetToAppList?.Code, name: 'Assignee Type' },
      { textValue: oGbThis.oDataEntity.issueHead?.AssignTo?.Text, codeValue: oGbThis.oDataEntity.issueHead?.AssignTo?.Code, name: 'Assign To' },

    ];

    // 🔹 Common required field validation
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      if (!textValue || textValue.trim() === '' || textValue === 'Please select') {
        return name;
      }

      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === '-1')) {
        return name;
      }
    }

    const messages: string[] = [];
    const poDateStr = oGbThis.oDataEntity.issueHead?.IssueDate;

    if (!poDateStr) {
      messages.push('Date');
    } else {
      const poDate = new Date(poDateStr);
      const today = new Date();
      const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1);

      if (poDate > today) messages.push('Issued Date is in the future');
      if (poDate < fyStart) messages.push('Date is not within current financial year');
    }

    const details = oGbThis.oDataEntity.issueDeatils;

    const activeDetails = Array.isArray(details) ? details.filter(d => d.DataState.DBAction !== 3) : [];

    if (!Array.isArray(activeDetails) || activeDetails.length === 0) {
      messages.push('At least one detail entry is required');
    } else {
      activeDetails.forEach((record, idx) => {
        const rowLabel = `(row ${idx + 1})`;
        const fields = [
          // { value: record?.CategoryName?.Text, name: `Category ${rowLabel}` },
          { value: record?.IssueDetToItemMaster?.Text, name: `Item ${rowLabel}` },
          // { value: record?.IssueDetToAppList?.Code, name: `Assignee Type ${rowLabel}` },
          // { value: record?.AssignTo?.Text, name: `Assign To ${rowLabel}` }
        ];

        fields.forEach(field => {
          if (!field.value || field.value === '-1') {
            messages.push(field.name);
          }
        });

        // const qty = record?.Quantity;
        // if (qty === null || qty === undefined || qty === '' || isNaN(qty) || qty <= 0) {
        //   messages.push(`Quantity ${rowLabel}`);
        // }
      });
    }

    return messages.length ? `Valid or required fields (${messages.join(', ')})` : '';
  }

  validateDetailRecord(): string {
    const record = oGbThis.oDetailEmptyRecord;
    const requiredFields = [
      // { value: record?.CategoryName?.Text, name: 'Category' },
      { value: record?.IssueDetToItemMaster?.Text, name: 'Item' },
      //{ value: oGbThis.AvlQuantity, name: 'Available Qty' },
      //  { value: record?.Quantity, name: 'Quantity' },
      // { value: record?.IssueDetToAppList?.Code, name: 'Assignee Type' },
      // { value: record?.AssignTo?.Text, name: 'Assign To' }
    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // if (record?.Quantity === 0 || record?.Quantity <= 0) {
    //   messages += `Quantity must be greater than 0, `;
    // }

    // if (record?.Quantity > oGbThis.AvlQuantity) {
    //   messages += `Quantity cannot be more than available quantity, `;
    // }

    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'LIST_ITEM':
        const LIST_ITEM = oGbThis.oAppDataLists.LIST_ITEM.find(
          (option) => option.Code === oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code
        );
        if (LIST_ITEM) {
          oGbThis.oDetailEmptyRecord.IssueDetToAppList.Text = LIST_ITEM.Text;
        }
        console.log('Assignee Type', oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code, oGbThis.oDetailEmptyRecord.IssueDetToAppList.Text);

        oGbThis.oDetailEmptyRecord.AssignTo.Code = -1;
        oGbThis.oDetailEmptyRecord.AssignTo.Text = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'AssignTo', 'AssignTo');

        break;


    }
  }

  // deletedetailrecord(index: number) {
  //   const confirmation = window.confirm('Are you sure you want to delete this record?');
  //   if (confirmation) {
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.issueDeatils);
  //   }
  // }



  deletedetailrecord(index: number) {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (!confirmation) return;

    const record = oGbThis.oDataEntity.issueDeatils[index];

    if (!record.DataState) {
      record.DataState = {};
    }

    // 🔥 mark as DELETE
    record.DataState.DBAction = 3;

    // optional: hide in UI
    record.IsDeleted = true;
  }



  //   deletedetailrecord(rowId: number) {
  //   const confirmation = window.confirm('Are you sure you want to delete this record?');
  //   if (confirmation) {
  //     const record = this.oDataEntity.issueDeatils.find(x => x.RowId === rowId);
  //     if (record) {
  //       this.oRafaiOrmWrapper.markOrDeleteDataRecord(record.RowId, this.oDataEntity.issueDeatils);
  //     }
  //   }
  // }

  processIndentEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    // if (!oGbThis.oDataEntity.IndentHead.IsLrEntryEditable) {
    //   lRetValue = true;
    // } else {
    //   switch (sControlId) {
    //     case 'rfq':
    //       if (oGbThis.savedLrType != 'Adhoc') {
    //         lRetValue = true
    //       }
    //       if (!oGbThis.oDataEntity.IndentHead.LrId) {
    //         lRetValue = true
    //       }
    //       break;
    //     case 'CancelIndent':
    //       if (!oGbThis.oDataEntity.IndentHead.LrId) {
    //         lRetValue = true
    //       }
    //       break;
    //     default:
    //   }
    // }
    return lRetValue;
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