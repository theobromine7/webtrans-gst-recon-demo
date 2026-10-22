import { Component, Input, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, EventEmitter, Output } from '@angular/core';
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
// import { GeneralStateService } from 'src/app/framework/core/general-state.service';
import { GeneralStateService } from 'src/app/framework/core/general-state-service.service';

let sGbComponentId = 'LGT_ASSET_REPAIR';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-asset-repair-entry',
  templateUrl: './asset-repair-entry.component.html',
  styleUrls: ['./asset-repair-entry.component.css']
})
export class AssetRepairEntryComponent implements OnInit {

  @Output() recordAdded = new EventEmitter<any>();
  @Output() close = new EventEmitter<void>();
  @Input() entityRowId: string = null;
  @Input() legacySessionId: string = null;
  // @Input() tripid: number = -1;
  @Input() jobNumber: number = -1;
  @Input() jobCardRowId: number = -1;

  @Input() triptext: string = null;
  @Input() vehicleNo: string = null;
  @Input() vehicleId: string = null;
  @Input() isModal: boolean = false;

  isEditMode: boolean = false;
  isshowaccept: boolean = false;
  isReject: boolean = false;
  private previousIsFinal: number = 0;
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

  @ViewChildren('Category,RepairIss2ItemMaster,RepairIssVendor2BusCust,JobCardNo', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  //oDataEntity: any = { assetAllocationDetails: [] };
  oDataEntity: any = { repairIssueDeatils: [] };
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
  AvlQuantity: any = {};
  addToList: any[] = [];
  fromManageAsset: boolean = false;
  // ngOnInit(): void {

  //   oGbThis = this;


  //   console.log('sessiondata', oGbThis.oLogisticSessionData);
  //   oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
  //     sGbEntityRowId = oParams['EntityRowId'];
  //     sGbLegacySessionId = oParams['LegacySessionId'];
  //     oGbThis.fromManageAsset = oParams
  //     ['From'] === 'ManageAsset';
  //     if (sGbEntityRowId === '-1') {
  //       oGbThis.isEditMode = false;

  //     }
  //   });

  //   oGbThis.oDataEntity = oGbThis.oDataEntity || {};
  //   oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());


  //   oGbThis.getEntryPageData();

  // }

  ///combo//
  ngOnInit(): void {

    oGbThis = this;

    console.log('Asset Repair isModal:', this.isModal);
    console.log('Asset Repair entityRowId:', this.entityRowId);
    console.log('Asset Repair jobNumber:', this.jobNumber);
    console.log('Asset Repair legacySessionId:', this.legacySessionId);

    if (this.isModal) {

      sGbEntityRowId = this.entityRowId || '-1';
      sGbLegacySessionId = this.legacySessionId || '';

      oGbThis.fromManageAsset = false;

    } else {

      oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {

        sGbEntityRowId = oParams['EntityRowId'] || '-1';
        sGbLegacySessionId = oParams['LegacySessionId'] || '';

        oGbThis.fromManageAsset =
          oParams['From'] === 'ManageAsset';

      });

    }

    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.Currentdatetime =
      oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    oGbThis.getEntryPageData();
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

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.repairIssueHead)) {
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
      case 'SelectItemCategoryForAssetRepair':
        console.log("oSearchDataSpec", oSearchDataSpec)
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        // oSearchDataSpec.CustomSearchParms['sSelectedItemId'] = oGbThis.oDetailEmptyRecord.RepairIss2ItemMaster?.Code || '';  // or appropriate value

        break;
      case 'SelectItemForAssetRepair':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;       
        oSearchDataSpec.CustomSearchParms['sSelectedCategoryId'] = oGbThis.oDetailEmptyRecord.Category?.Code || '';  // or appropriate value

        break;
      case 'SelectVendorForAssetRepair':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        // oSearchDataSpec.CustomSearchParms['sSelectedAppListElm'] = oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code || '';  // or appropriate value

        break;

      case 'SelectJobCardForAssetRepair':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        // oSearchDataSpec.CustomSearchParms['sSelectedAppListElm'] = oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code || '';  // or appropriate value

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

      case 'SelectItemCategoryForAssetRepair':
        oGbThis.oDetailEmptyRecord.Category.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Category.Text = aSelectedRecords[0].Text;

        oGbThis.oDetailEmptyRecord.RepairIss2ItemMaster.Code = -1;
        oGbThis.oDetailEmptyRecord.RepairIss2ItemMaster.Text = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIss2ItemMaster', 'RepairIss2ItemMaster');
        sComboTargetId = 'Category';
        break;

      case 'SelectItemForAssetRepair':
        oGbThis.oDetailEmptyRecord.RepairIss2ItemMaster.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.RepairIss2ItemMaster.Text = aSelectedRecords[0].Text;
        oGbThis.oDetailEmptyRecord.Quantity = aSelectedRecords[0].AvlQuantity;
        // oGbThis.oDetailEmptyRecord.Category.Code = -1;
        // oGbThis.oDetailEmptyRecord.Category.Text = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIss2ItemMaster', 'RepairIss2ItemMaster');
        sComboTargetId = 'RepairIss2ItemMaster';
        break;

      case 'SelectVendorForAssetRepair':
        oGbThis.oDataEntity.repairIssueHead.RepairIssVendor2BusCust.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairIssueHead.RepairIssVendor2BusCust.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'RepairIssVendor2BusCust';
        break;

      case 'SelectJobCardForAssetRepair':
        oGbThis.oDataEntity.repairIssueHead.JobCardNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairIssueHead.JobCardNo.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'JobCardNo';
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

      case 'SelectItemCategoryForAssetRepair':
        oGbThis.oDetailEmptyRecord.Category = oEmptyFk;
        sFieldName = 'Category';
        break;

      case 'SelectItemForAssetRepair':
        oGbThis.oDetailEmptyRecord.RepairIss2ItemMaster = oEmptyFk;
        sFieldName = 'RepairIss2ItemMaster';
        break;

      case 'SelectVendorForAssetRepair':
        oGbThis.oDataEntity.repairIssueHead.RepairIssVendor2BusCust = oEmptyFk;
        sFieldName = 'RepairIssVendor2BusCust';
        break;

      default:
    }

    return oPageFkFieldsKeys;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "AssetRepairViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  GoToAssetEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "AssetRepairEntry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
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
  // GoToAssetEntry(oEvent: any, sEntityRowId: any) {
  //   let sRoutePath: string = "AssetRepairEntry";
  //   const currentRoute = this.oRouter.url;
  //   // Navigate to a temporary route, then back to the original route
  //   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //     oGbThis.oRouter.navigate(
  //       [sRoutePath], {
  //       queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
  //     }

  //     );
  //   });
  // }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getEntryPageData(oEvent: any): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "PO_STATUS",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    console.log("EntityRowId", oGbThis.sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_ASSET_REPAIR', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      // Default Job Card when Asset Repair is opened from Job Card
      if (
        sGbEntityRowId === '-1' &&
        oGbThis.jobCardRowId &&
        Number(oGbThis.jobCardRowId) > 0 &&
        oGbThis.jobNumber
      ) {
        oGbThis.oDataEntity.repairIssueHead.JobCardNo = {
          Code: String(oGbThis.jobCardRowId),
          Text: String(oGbThis.jobNumber)
        };

        console.log(
          'Default Asset Repair Job Card Code:',
          oGbThis.oDataEntity.repairIssueHead.JobCardNo.Code
        );

        console.log(
          'Default Asset Repair Job Card Text:',
          oGbThis.oDataEntity.repairIssueHead.JobCardNo.Text
        );
      }

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');

      if (!oGbThis.oDataEntity.repairIssueHead.RepairIssueDate) {
        oGbThis.oDataEntity.repairIssueHead.RepairIssueDate = `${yyyy}-${mm}-${dd}`;
      } else {
        oGbThis.oDataEntity.repairIssueHead.RepairIssueDate = oGbThis.oDataEntity.repairIssueHead.RepairIssueDate.split('T')[0];
      }


      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);

      console.log("oDataEntity", oGbThis.oDataEntity);
      console.log("oDetailEmptyRecord", oGbThis.oDetailEmptyRecord);

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {
        const defaultOption = oGbThis.oAppDataLists.PO_STATUS.find(option => option.Text === 'Initiated');
        if (defaultOption) {
          oGbThis.oDataEntity.repairIssueHead.Status.Code = defaultOption.Code;
          oGbThis.oDataEntity.repairIssueHead.Status.Text = defaultOption.Text;
        }
      }


      if (sGbEntityRowId != '-1') {
        if (oGbThis.oDataEntity.repairIssueHead.Status.Text === 'Initiated' || oGbThis.oDataEntity.repairIssueHead.Status.Text === 'Rejected') {
          oGbThis.isshowaccept = true;
          oGbThis.isReject = true;
        }
        else if (oGbThis.oDataEntity.repairIssueHead.Status.Text === 'Cancelled' || oGbThis.oDataEntity.repairIssueHead.Status.Text === 'Accepted') {
          oGbThis.isshowaccept = false;
          oGbThis.isReject = false;
        }
      }
      // if (sGbEntityRowId == '-1') {
      //   // oGbThis.oDataEntity.repairIssueHead.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
      //   // oGbThis.oDataEntity.repairIssueHead.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Text;
      //   oGbThis.oDataEntity.repairIssueHead.CreatedBy = {
      //     Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      //     Text: oGbThis.oLogisticSessionData.LoginUser.Text
      //   };
      //   oGbThis.oDataEntity.repairIssueHead.CreateDate = oGbThis.Currentdatetime;
      //   oGbThis.oDataEntity.repairIssueHead.CreatedIP = oGbThis.oLocalIp;;
      //   oGbThis.oDataEntity.repairIssueHead.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
      //   if (oGbThis.fromManageAsset) {
      //     oGbThis.getPartItemsFromManageAsset();
      //   }
      // }
      // else {
      //   oGbThis.oDataEntity.repairIssueHead.CreatedBy = {
      //     Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      //     Text: oGbThis.oLogisticSessionData.LoginUser.Text
      //   };
      //   // oGbThis.oDataEntity.repairIssueHead.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Text;
      //   oGbThis.oDataEntity.repairIssueHead.UpdateDate = oGbThis.Currentdatetime;
      //   oGbThis.oDataEntity.repairIssueHead.UpdatedIP = oGbThis.oLocalIp;
      //   oGbThis.oDataEntity.repairIssueHead.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      // }

      if (sGbEntityRowId == '-1') {
        // NEW RECORD
        oGbThis.oDataEntity.repairIssueHead.CreatedBy = {
          Code: oGbThis.oLogisticSessionData.LoginUser.Code,
          Text: oGbThis.oLogisticSessionData.LoginUser.Text
        };
        oGbThis.oDataEntity.repairIssueHead.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.repairIssueHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.repairIssueHead.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        if (oGbThis.fromManageAsset) {
          oGbThis.getPartItemsFromManageAsset();
        }
      }
      else {
        // EXISTING RECORD
        // Keep original CreatedBy / CreatedByBranch / CreateDate
        oGbThis.oDataEntity.repairIssueHead.UpdateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.repairIssueHead.UpdatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.repairIssueHead.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
      }

      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIss2ItemMaster', 'RepairIss2ItemMaster');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIssVendor2BusCust', 'RepairIssVendor2BusCust');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Category', 'Category');

      //oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.processIsFinalEnableDisableDataMatrix();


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

      oGbThis.addToList.forEach(item => {
        const detail = JSON.parse(JSON.stringify(oGbThis.oDetailEmptyRecord));
        detail.RowId = (oGbThis.oDataEntity?.repairIssueDeatils?.length + 1);
        detail.ParentRowId = Number(sGbEntityRowId);
        detail.RepairIss2ItemMaster.Text = item['Item Name'];
        detail.RepairIss2ItemMaster.Code = item.Item_rowid;
        // detail.RepairIss2ItemMaster.Code = item.SrNo;
        detail.Category.Text = item.Category;
        detail.Category.Code = item.CategoryName_Code;
        detail.Quantity = item.StockQty;
        detail.DataState.DBAction = 0;
        // oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(detail);
        oGbThis.oDataEntity.repairIssueDeatils.push(detail);
      });

    }
  }
  isSubmitting: boolean = false;

  SaveEntity(oEvent: any, status?: string): void {
    // if (oGbThis.isSubmitting) {
    //   return;
    // }

    if (this.isSubmitting) return;

    /* -------- STATUS SET -------- */
    // if (status === 'Approved') {
    //   this.oDataEntity.repairIssueHead.Status.Code = 999539047;
    //   this.oDataEntity.repairIssueHead.Status.Text = 'Approved';

    //   this.oDataEntity.repairIssueHead.UpdatedBy =
    //     this.oLogisticSessionData.LoginUser;
    // }

    // else if (status === 'Rejected') {
    //   this.oDataEntity.repairIssueHead.Status.Code = 999539049;
    //   this.oDataEntity.repairIssueHead.Status.Text = 'Rejected';
    // }
/* -------- STATUS SET -------- */
if (status === 'Approved') {

  const approvedStatus = this.oAppDataLists?.PO_STATUS?.find(
    (option: any) =>
      option.Text?.toLowerCase() === 'approved'
  );

  if (!approvedStatus) {
    console.error('Approved status not found in PO_STATUS');

    this.oUxMsgService.showUxMessage(
      MsgType.Error,
      'Approved status not found.',
      this
    );

    this.isSubmitting = false;
    return;
  }

  // Dynamic Approved status from PO_STATUS
  this.oDataEntity.repairIssueHead.Status.Code = approvedStatus.Code;
  this.oDataEntity.repairIssueHead.Status.Text = approvedStatus.Text;

  this.oDataEntity.repairIssueHead.UpdatedBy =
    this.oLogisticSessionData.LoginUser;

  console.log('Approved Status:', approvedStatus);
  console.log('Approved Status Code:', approvedStatus.Code);
}

else if (status === 'Rejected') {

  const rejectedStatus = this.oAppDataLists?.PO_STATUS?.find(
    (option: any) =>
      option.Text?.toLowerCase() === 'rejected'
  );

  if (!rejectedStatus) {
    console.error('Rejected status not found in PO_STATUS');

    this.oUxMsgService.showUxMessage(
      MsgType.Error,
      'Rejected status not found.',
      this
    );

    this.isSubmitting = false;
    return;
  }

  // Dynamic Rejected status from PO_STATUS
  this.oDataEntity.repairIssueHead.Status.Code = rejectedStatus.Code;
  this.oDataEntity.repairIssueHead.Status.Text = rejectedStatus.Text;
}
    /* -------- CONFIRM MESSAGE -------- */
    let confirmMsg = 'Are you sure you want to Save Entry?';

    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    }
    else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }

    oGbThis.oDataEntity.repairIssueHead.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.repairIssueHead.UpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          //   const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          //   ManageMsgPanel.showScreenMessage(MsgType.Error, statusMessage, oGbThis);
          //   ManageMsgPanel.showScreenMessage('error', 'Vehicle Type Already Exit ', oGbThis);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);


        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          // let sRoutePath: string = "/AssetRepairEntry";
          // oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
          //   .afterClosed().subscribe(() => {
          //     if (sGbEntityRowId > '0') {
          //       sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          //     } else if (sGbEntityRowId === '-1') {
          //       oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
          //         oGbThis.oRouter.navigate(
          //           [sRoutePath], {
          //           queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
          //         }
          //         );
          //       });
          //     } else {
          //       oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null });
          //     }
          //   });


          oGbThis.oComboDialogService.openInfoDialog(
            'Save',
            'Save Status',
            statusMessage,
            ['ok']
          )
            .afterClosed()
            .subscribe(() => {

              // ============================================
              // MODAL MODE - opened from Job Card
              // ============================================
              if (oGbThis.isModal) {

                console.log('Asset Repair saved from Job Card modal');

                console.log('Saved Asset Repair RowId:', updatedrowid);
                console.log('Job Card RowId:', oGbThis.jobNumber);

                // Tell Job Card that Asset Repair was saved
                oGbThis.recordAdded.emit({
                  entityRowId: updatedrowid,
                  jobNumber: oGbThis.jobNumber
                });

                // Close Asset Repair modal
                oGbThis.close.emit();

                oGbThis.isSubmitting = false;

                return;
              }

              // ============================================
              // NORMAL ASSET REPAIR PAGE
              // ============================================

              const sRoutePath = '/AssetRepairEntry';

              sGbEntityRowId = updatedrowid;

              oGbThis.oRouter.navigateByUrl(
                '/poc',
                { skipLocationChange: true }
              ).then(() => {

                oGbThis.oRouter.navigate(
                  [sRoutePath],
                  {
                    queryParams: {
                      // EntityRowId: updatedrowid,
                      LegacySessionId: sGbLegacySessionId
                    }
                  }
                );

              });

              oGbThis.isSubmitting = false;
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
      });
    }
    else {
      oGbThis.isSubmitting = false;
    }
  }


  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    // const recordToEdit = oGbThis.oDataEntity.repairIssueDeatils.find(
    //   (record, index) => record.RowId === RowId || index === RowId
    // );

    const recordToEdit = oGbThis.oDataEntity.repairIssueDeatils.find(
      (record) => record.RowId === RowId
    );


    if (recordToEdit) {
      // oGbThis.oDetailEmptyRecord = { ...recordToEdit };
      oGbThis.oDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Category', 'Category');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIss2ItemMaster', 'RepairIss2ItemMaster');

      console.log("openEditRecord.oDetailEmptyRecord", oGbThis.oDetailEmptyRecord)
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDetailEmptyRecord)) {
        sLoadMsg = "Please enter  details";
        // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      }
      else {
        sLoadMsg = "Selected record is open, data can be modified ";
        //ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }


  onClickAddItems() {
    // if (!oGbThis.oDataEntity || !Array.isArray(oGbThis.oDataEntity.repairIssueDeatils)) {
    //   oGbThis.oUxMsgService.showUxMessage(MsgType.Error, "Data structure is not initialized properly.", oGbThis);
    //   return;
    // }

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      return;
    }

    const existingIndex = oGbThis.oDataEntity.repairIssueDeatils.findIndex(
      (record) => record.RowId === oGbThis.oDetailEmptyRecord.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...oGbThis.oDetailEmptyRecord };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.repairIssueDeatils.length + 1;

      // Set ParentRowId explicitly on new insert
      newRecord.ParentRowId = oGbThis.oDataEntity.repairIssueHead.RowId;

      console.log('newRecord', newRecord);
      oGbThis.oDataEntity.repairIssueDeatils.push(newRecord);
      console.log('Pushed detail Data', oGbThis.oDataEntity.repairIssueDeatils);
    }

    else {
      // Update the existing record
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDetailEmptyRecord)
      oGbThis.oDataEntity.repairIssueDeatils[existingIndex] = { ...oGbThis.oDetailEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.repairIssueDeatils[existingIndex]);
    }

    oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
    // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLRDetailEmptyRecord, 'Part', 'Part');  
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIss2ItemMaster', 'RepairIss2ItemMaster');
    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'RepairIssVendor2BusCust', 'RepairIssVendor2BusCust');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Category', 'Category');


  }

  validateForm(): string {
    console.log("Selected date", oGbThis.oDataEntity.repairIssueHead?.RepairIssueDate)
    const requiredFields = [
      { value: oGbThis.oDataEntity.repairIssueHead?.RepairIssVendor2BusCust?.Code, name: 'Vendor' },
    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1' || field.value === '') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // 🔹 Validate  Date (past, but within financial year)
    const arDateStr = oGbThis.oDataEntity.repairIssueHead?.RepairIssueDate;
    if (arDateStr) {
      const arDate = new Date(arDateStr);
      const today = new Date();
      const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1); // April 1

      if (arDate > today) {
        messages += ` Date is in the future, `;
      }
      if (arDate < fyStart) {
        messages += ` Date not within current financial year, `;
      }
    } else {
      messages += `Date, `;
    }

    // ✅ Detail row validations
    const details = oGbThis.oDataEntity.repairIssueDeatils;
    const activeDetails = Array.isArray(details) ? details.filter(d => d.DataState.DBAction !== 3) : [];

    if (!Array.isArray(activeDetails) || activeDetails.length === 0) {
      messages += `At least one detail entry is required, `;
    } else {
      activeDetails.forEach((item, index) => {
        const rowLabel = `(row ${index + 1})`;
        const detailFields = [
          // { value: item?.Category?.Text, name: `Category ${rowLabel}` },
          { value: item?.RepairIss2ItemMaster?.Text, name: `Items ${rowLabel}` },
          // { value: item?.Quantity, name: `Quantity ${rowLabel}` }
        ];

        detailFields.forEach(field => {
          if (!field.value || field.value === '-1' || field.value === '' || field.value <= 0) {
            messages += `${field.name}, `;
          }
        });
      });
    }

    // ✅ Trim trailing comma
    messages = messages.replace(/,\s*$/, '');

    return messages ? `valid or required fields (${messages})` : '';
  }


  validateDetailRecord(): string {
    const record = oGbThis.oDetailEmptyRecord;
    const requiredFields = [
      //{ value: record?.Category?.Text, name: 'Category' },
      { value: record?.RepairIss2ItemMaster?.Text, name: 'Items' },
      //{ value: record?.Quantity, name: 'Quantity' }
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

    //  if (record?.Quantity > oGbThis.AvlQuantity) {
    //    messages += `Quantity cannot be more than available quantity, `;
    //  }

    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
  }


  onApplistDropchange(dp: string) {
    switch (dp) {
      //  case 'LIST_ITEM':
      //    const LIST_ITEM = oGbThis.oAppDataLists.LIST_ITEM.find(
      //      (option) => option.Code === oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code
      //    );
      //    if (LIST_ITEM) {
      //      oGbThis.oDetailEmptyRecord.IssueDetToAppList.Text = LIST_ITEM.Text;
      //    }
      //    console.log('Assignee Type', oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code, oGbThis.oDetailEmptyRecord.IssueDetToAppList.Text);
      //    break;


    }
  }



  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.repairIssueDeatils);
    // oGbThis.calculateTotalsAndInvoiceNos();
  }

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


  onApproveReject(status: 'Approved' | 'Rejected'): void {
    // store previous value
    this.previousIsFinal = this.oDataEntity.repairIssueHead.IsFinal ?? 0;

    // mark final ONLY on button click
    this.oDataEntity.repairIssueHead.IsFinal = 1;

    // call save
    this.SaveEntity(null, status);
  }
  private revertIsFinal(): void {
    this.oDataEntity.repairIssueHead.Status.Code = 999539048;
    this.oDataEntity.repairIssueHead.Status.Text = 'Initiated';
    this.oDataEntity.repairIssueHead.IsFinal = this.previousIsFinal;
  }


  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.repairIssueHead?.IsDisable);
    //console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }


  GotoCalledPage(rowid: any) {
    oGbThis.oRouter.navigate(['/App/jobcardentry'], {
      queryParams: {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: rowid
      }
    }).then(() => {
      window.location.reload();
    });
  }

}
