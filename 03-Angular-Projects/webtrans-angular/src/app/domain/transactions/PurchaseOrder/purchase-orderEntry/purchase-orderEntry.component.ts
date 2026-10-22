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
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { MatDialog } from '@angular/material/dialog';
import { GeneralStateService } from 'src/app/framework/core/general-state-service.service';

let sGbComponentId = 'LGT_PURCHASE_ORDER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let ManageGstCalc: any = {};

// Mutually exclusive GST tax pairs
enum TypeOfGstTax {
  UnionGst = 0,
  CentralStateGst = 1,
  IntegratedGst = 2
}

@Component({
  selector: 'app-purchase-orderEntry',
  templateUrl: './purchase-orderEntry.component.html',
  styleUrls: ['./purchase-orderEntry.component.css']
})
export class PurchaseOrderComponent implements OnInit {
  @ViewChildren('POSupplier,TDSNature,ItemMasterRowId,CostCenter,SupplierContactPerson,State', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;



  constructor(
    private oActivatedRoute: ActivatedRoute,
    private dialog: MatDialog,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private ogeneralStateService: GeneralStateService,

  ) { }

  selectedFiles: File[] = [];

  sUxMsgMode_head: string = ''; sUxMsgMode_bulk: string = '';
  sUxMsgHead: string = ''; sUxMsgbulk: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  oDataEntity: any = { purchaseOrderDetails: [] };
  DetailEmptyRecord: any = {};
  sDetailEmptyRecord: string = '';
  oDetailEmptyRecord: any = {};
  sUxMsgMode_detail: string = '';
  sUxMsgDetail: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sDebugInfo: string = '';
  //sUxMsg: string = '';
  // sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sActiveDataTab: string = 'PoEntry';
  //isEditMode: boolean = false;
  private previousIsFinal: number = 0;

  isEditMode = true;
  isshowaccept: boolean = false;
  isReject: boolean = false;
  AttachmentDetailEmptyRecord: any;
  sAttachmentDetailEmpty: string;
  reqRowId: string = '-1';
  fromRequisition: boolean = false;
  addToPOList: any[] = [];

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      if (sGbEntityRowId === '-1') {
        oGbThis.isEditMode = false;
      }
    });

    // 1. Get query parameters
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {

      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
      oGbThis.reqNo = params['ReqNo'];
      oGbThis.fromRequisition = params['From'] === 'Requisition';
      console.log('Query Parameters:', {
        EntityRowId: sGbEntityRowId,
        LegacySessionId: sGbLegacySessionId,
        ReqNo: oGbThis.reqNo,
        From: oGbThis.fromRequisition
      });
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
    oGbThis.getTotalAmount();
    console.log("oLogisticSessionData", oGbThis.oLogisticSessionData);
    console.log('oLocalIP', oGbThis.oLocalIP);
  }


  getEntryPageData(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_PODATE_EDIT",
      "AppListRefNames": "PO_STATUS,ITEM_Unit,GST_TYPE,ITEM_NATURE",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    console.log("EntityRowId", oGbThis.sGbEntityRowId);
    oGbThis.oRestApiService.getPostApiResponse('LGT_PURCHASE_ORDER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
      oGbThis.sAttachmentDetailEmpty = oApiResponse.DataOutPackets["AttachmentDetailEmptyRecord"];
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      console.log(" oGbThis.AttachmentDetailEmptyRecord", oGbThis.AttachmentDetailEmptyRecord);
      console.log("oDataEntity", oGbThis.oDataEntity);
      console.log("oDetailEmptyRecord", oGbThis.oDetailEmptyRecord);
      if (sGbEntityRowId == '-1') {
        //oGbThis.oDataEntity.purchaseOrderHead.Attachmentid = UtilityService.getRandomRowId();
        oGbThis.oDataEntity.purchaseOrderHead.Attachmentid = UtilityService.getRandomRowId();
        console.log(" oGbThis.oDataEntity.purchaseOrderHead.Attachmentid", oGbThis.oDataEntity.purchaseOrderHead.Attachmentid)
      }
      if ((!oGbThis.oDataEntity.purchaseOrderAttachment ||
        oGbThis.oDataEntity.purchaseOrderAttachment.length === 0) && sGbEntityRowId != '-1') {
        oGbThis.oDataEntity.purchaseOrderHead.Attachmentid = oGbThis.oDataEntity.purchaseOrderHead.PoNumber;
        console.log(" oGbThis.oDataEntity.purchaseOrderHead.Attachmentid", oGbThis.oDataEntity.purchaseOrderHead.Attachmentid)
      }
      if (sGbEntityRowId != '-1') {
        if (oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text === 'Initiated' || oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text === 'Rejected') {
          oGbThis.isshowaccept = true;
          oGbThis.isReject = true;
        }
        else if (oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text === 'Cancelled' || oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text === 'Accepted') {
          oGbThis.isshowaccept = false;
          oGbThis.isReject = false;
        }
      }
      if (oGbThis.fromRequisition) {
        oGbThis.oDataEntity.purchaseOrderHead.RequisitionNo = oGbThis.reqNo;
        oGbThis.getPoItemsFromRequisition();
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      if (sGbEntityRowId == '-1') {
        //oGbThis.oDataEntity.purchaseOrderHead.PODate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.PODate);
        //oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.PODate);
        oGbThis.oDataEntity.purchaseOrderHead.PODate = fullDateTime.split('T')[0];
        const fullDateTime1 = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate);
        oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate = fullDateTime1.split('T')[0];
        oGbThis.oDataEntity.purchaseOrderHead.CreatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.CreatedDate);
        oGbThis.oDataEntity.purchaseOrderHead.CreatedByUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.purchaseOrderHead.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oDataEntity.purchaseOrderHead.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        const defaultOption = oGbThis.oAppDataLists.PO_STATUS.find(option => option.Text === 'Initiated');
        if (defaultOption) {
          oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code = defaultOption.Code;
          oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text = defaultOption.Text;
        }
      }
      else {
        // oGbThis.oDataEntity.purchaseOrderHead.PODate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.PODate);
        // oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.PODate);
        oGbThis.oDataEntity.purchaseOrderHead.PODate = fullDateTime.split('T')[0];
        const fullDateTime1 = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate);
        oGbThis.oDataEntity.purchaseOrderHead.SuppLierBillDate = fullDateTime1.split('T')[0];
        oGbThis.oDataEntity.purchaseOrderHead.CreatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.purchaseOrderHead.CreatedDate);
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.purchaseOrderHead);
        oGbThis.oDataEntity.purchaseOrderHead.UpdatedByUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.purchaseOrderHead.UpdatedDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.purchaseOrderHead.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oDataEntity.purchaseOrderHead.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
      }
      //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.purchaseOrderHead, 'POSupplier,SupplierContactPerson,State,TDSNature', 'POSupplier,SupplierContactPerson,State,TDSNature');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CostCenter,ItemMasterRowId', 'CostCenter,ItemMasterRowId');

      oGbThis.processIsFinalEnableDisableDataMatrix();



    });
  }

  // getPoItemsFromRequisition() {


  //     const stateSvc = oGbThis.ogeneralStateService as GeneralStateService;
  //     oGbThis.addToPOList = stateSvc.getOnce<any[]>('PO_ITEMS') || [];

  //     // console.log('PO Items:', oGbThis.addToPOList);
  //     if (oGbThis.addToPOList.length) {


  //       oGbThis.addToPOList.forEach(item => {
  //         const detail = JSON.parse(JSON.stringify(oGbThis.oDetailEmptyRecord));
  //         detail.RowId = (oGbThis.oDataEntity?.purchaseOrderDetails?.length + 1);
  //         detail.ParentRowId = Number(sGbEntityRowId);
  //         detail.ItemMasterRowId = item.PartNo;
  //         detail.Quantity = item.Quantity;
  //         detail.Rate = item.Rate;
  //         detail.Amount = item.Amount;
  //         detail.UnitId.Code = item.UnitId.Code;
  //         detail.UnitId.Text = item.UnitId.Text;
  //         detail.RequisitionDetailRowId = item.RowId
  //         detail.DataState.DBAction = 0;

  //         // oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(detail);

  //         oGbThis.oDataEntity.purchaseOrderDetails.push(detail);
  //       });
  //       console.log(oGbThis.oDataEntity.purchaseOrderDetails)
  //       // ✅ Take ItemNature from FIRST item
  //       const item_nature = oGbThis.addToPOList[0]?.ItemNature?.Code;

  //       if (item_nature) {
  //         const defaultOption = oGbThis.oAppDataLists.ITEM_NATURE
  //           .find(option => option.Code === item_nature);

  //         if (defaultOption) {
  //           oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Code = defaultOption.Code;
  //           oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Text = defaultOption.Text;
  //         }
  //       }

  //     }
  //   }
  ///combo//

  getPoItemsFromRequisition() {

    const stateSvc = oGbThis.ogeneralStateService as GeneralStateService;
    oGbThis.addToPOList = stateSvc.getOnce<any[]>('PO_ITEMS') || [];

    if (!oGbThis.addToPOList.length) return;
    const supplier = oGbThis.addToPOList[0]?.SupplierId;

    oGbThis.oDataEntity.purchaseOrderHead.SupplierId = {
      Code: supplier?.Code,
      Text: supplier?.Text
    };
    // reset details
    oGbThis.oDataEntity.purchaseOrderDetails = [];

    // 👉 ONLY build details (NO grouping, NO multiple PO)
    oGbThis.addToPOList.forEach((item: any, index: number) => {

      const detail = JSON.parse(
        JSON.stringify(oGbThis.oDetailEmptyRecord)
      );

      detail.RowId = index + 1;
      detail.ParentRowId = Number(sGbEntityRowId);

      detail.ItemMasterRowId = item.PartNo;

      detail.Quantity = item.PendingQty ?? item.Quantity;
      detail.Rate = item.Rate ?? 0;
      detail.Amount = (detail.Quantity * detail.Rate);

      detail.UnitId = {
        Code: item.UnitId?.Code,
        Text: item.UnitId?.Text
      };

      detail.SupplierId = {
        Code: item.SupplierId?.Code,
        Text: item.SupplierId?.Text
      };

      detail.RequisitionDetailRowId = item.RowId;
      detail.DataState.DBAction = 0;

      oGbThis.oDataEntity.purchaseOrderDetails.push(detail);
    });

    console.log("PO Details Ready:", oGbThis.oDataEntity.purchaseOrderDetails);

    // 👉 Item Nature (safe)
    const firstItem = oGbThis.addToPOList[0];

    const item_nature = firstItem?.ItemNature?.Code;

    if (item_nature) {

      const defaultOption = oGbThis.oAppDataLists.ITEM_NATURE
        .find(x => x.Code === item_nature);

      if (defaultOption) {
        oGbThis.oDataEntity.purchaseOrderHead.ItemNature = {
          Code: defaultOption.Code,
          Text: defaultOption.Text
        };
      }
    }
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
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.purchaseOrderHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
    //ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);

  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectSupplierForPurchaseOrder':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      // case 'SelectItemForPurchaseOrder':
      //   //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;       
      //   break;
      case 'SelectItemForPurchaseOrder':
        console.log(
          'ItemNatureCode:',
          oGbThis.oDataEntity.purchaseOrderHead.ItemNature?.Code
        );
        oSearchDataSpec.CustomSearchParms['sItemNatureCode'] =
          oGbThis.oDataEntity.purchaseOrderHead.ItemNature?.Code ?? null;
        break;

      case 'SelectCostCenterAdditionalcharge':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectTDSNature':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectContactPersonForPurchaseOrder':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectStateForPurchaseOrder':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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


      case 'SelectSupplierForPurchaseOrder':
        oGbThis.oDataEntity.purchaseOrderHead.SupplierId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.purchaseOrderHead.SupplierId.Text = aSelectedRecords[0].Text;

        // oGbThis.oDataEntity.purchaseOrderHead.State.Code = aSelectedRecords[0].State_Code;
        // oGbThis.oDataEntity.purchaseOrderHead.State.Text = aSelectedRecords[0].State_Text;

        oGbThis.oDataEntity.purchaseOrderHead.SupplierState.Code = aSelectedRecords[0].StateId;

        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.purchaseOrderHead, 'State', 'State');

        console.log("State", oGbThis.oDataEntity.purchaseOrderHead.State.Code);

        oGbThis.oDataEntity.purchaseOrderHead.TDSNature.Code = aSelectedRecords[0].TDSNature_Code;
        oGbThis.oDataEntity.purchaseOrderHead.TDSNature.Text = aSelectedRecords[0].TDSNature_Text;
        oGbThis.oDataEntity.purchaseOrderHead.TdsPercentage = aSelectedRecords[0].TdsPercentage;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.purchaseOrderHead, 'TDSNature', 'TDSNature');

        sComboTargetId = 'POSupplier';
        break;

      case 'SelectItemForPurchaseOrder':
        console.log("SelectItemForPurchaseOrder called");

        if (!oGbThis.oDataEntity.purchaseOrderHead.SupplierId || oGbThis.oDataEntity.purchaseOrderHead.SupplierId.Code == -1) {
          alert("Please select Supplier first.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

          return;
        }
        if (!oGbThis.oDataEntity.purchaseOrderHead.State || oGbThis.oDataEntity.purchaseOrderHead.State.Code == -1) {
          alert("Please select State first.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

          return;
        }
        if (!oGbThis.oDataEntity.purchaseOrderHead.GSTType || oGbThis.oDataEntity.purchaseOrderHead.GSTType.Code == -1) {
          alert("Please select Gst Type.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

          return;
        }

        if (!oGbThis.oDataEntity.purchaseOrderHead.ItemNature || oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Code == -1) {
          alert("Please select PO Type.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

          return;
        }
        // Proceed with item selection
        console.log("Item selected:", aSelectedRecords[0].Code);

        oGbThis.oDetailEmptyRecord.ItemMasterRowId.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.ItemMasterRowId.Text = aSelectedRecords[0].Text;

        // oGbThis.oDetailEmptyRecord.PerCGST = aSelectedRecords[0].cgst;
        // oGbThis.oDetailEmptyRecord.PerSGST = aSelectedRecords[0].sgst;
        // oGbThis.oDetailEmptyRecord.PerIGST = aSelectedRecords[0].igst;
        // oGbThis.oDetailEmptyRecord.PerUGST = aSelectedRecords[0].ugst;
        const gstTypeText = oGbThis.oDataEntity.purchaseOrderHead?.GSTType?.Text;

        if (gstTypeText === '0% GST') {
          // 🔴 No GST applicable
          oGbThis.oDetailEmptyRecord.PerCGST = 0;
          oGbThis.oDetailEmptyRecord.PerSGST = 0;
          oGbThis.oDetailEmptyRecord.PerIGST = 0;
          oGbThis.oDetailEmptyRecord.PerUGST = 0;
        } else {
          // 🟢 Normal GST from Item Master
          oGbThis.oDetailEmptyRecord.PerCGST = aSelectedRecords[0].cgst;
          oGbThis.oDetailEmptyRecord.PerSGST = aSelectedRecords[0].sgst;
          oGbThis.oDetailEmptyRecord.PerIGST = aSelectedRecords[0].igst;
          oGbThis.oDetailEmptyRecord.PerUGST = aSelectedRecords[0].ugst;
        }

        oGbThis.oDetailEmptyRecord.HSN = aSelectedRecords[0].hsn_no;


        oGbThis.calculateDetailAmounts();

        sComboTargetId = 'ItemMasterRowId';
        break;

      case 'SelectCostCenterAdditionalcharge':
        oGbThis.oDetailEmptyRecord.CostCenter.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.CostCenter.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'CostCenter';
        break;

      case 'SelectTDSNature':
        // if (!oGbThis.oDetailEmptyRecord.ItemMasterRowId || oGbThis.oDetailEmptyRecord.ItemMasterRowId.Code == -1) {
        //   alert("Please add Item first.");
        //  // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'TDSNature', 'TDSNature');

        //   return;
        // }
        oGbThis.oDataEntity.purchaseOrderHead.TDSNature.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.purchaseOrderHead.TDSNature.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.purchaseOrderHead.TdsPercentage = aSelectedRecords[0].TdsPercentage;

        sComboTargetId = 'TDSNature';
        // 🔹 Trigger TDS calculation
        // oGbThis.calculateTDSAmount();
        oGbThis.getTotalAmount();
        break;

      case 'SelectContactPersonForPurchaseOrder':
        oGbThis.oDataEntity.purchaseOrderHead.SupplierContactPerson.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.purchaseOrderHead.SupplierContactPerson.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'SupplierContactPerson';
        break;

      case 'SelectStateForPurchaseOrder':
        oGbThis.oDataEntity.purchaseOrderHead.State.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.purchaseOrderHead.State.Text = aSelectedRecords[0].Text;
        console.log("selected State", oGbThis.oDataEntity.purchaseOrderHead.State.Code);
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'State';
        // 🔁 Recalculate ALL items when State changes
        oGbThis.recalculateAllDetailAmounts();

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

      case 'SelectCostCenterAdditionalcharge':
        oGbThis.oDetailEmptyRecord.CostCenter = oEmptyFk;
        sFieldName = 'CostCenter';
        break;

      case 'SelectSupplierForPurchaseOrder':
        oGbThis.oDataEntity.purchaseOrderHead.SupplierId = oEmptyFk;
        oGbThis.oGbThis.oDataEntity.purchaseOrderHead.State = oEmptyFk;
        sFieldName = 'POSupplier';
        break;
      case 'SelectItemForPurchaseOrder':

        oGbThis.oDetailEmptyRecord.ItemMasterRowId = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerCGST = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerSGST = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerIGST = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerUGST = oEmptyFk;

        sFieldName = 'ItemMasterRowId';
        break;
      case 'SelectTDSNature':
        oGbThis.oDataEntity.purchaseOrderHead.TDSNature = oEmptyFk;
        sFieldName = 'TDSNature';
        break;
      case 'SelectContactPersonForPurchaseOrder':
        oGbThis.oDataEntity.purchaseOrderHead.SupplierContactPerson = oEmptyFk;
        sFieldName = 'SupplierContactPerson';
        break;
      case 'SelectStateForPurchaseOrder':
        oGbThis.oDataEntity.purchaseOrderHead.State = oEmptyFk;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sFieldName = 'State';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }





  onFormChangeEvent(oEvent: any) {
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "purchase-orderViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }



  onApproveClick(event: any): void {
    this.handleFinalAction(event, 'Approved');
  }

  onRejectClick(event: any): void {
    this.handleFinalAction(event, 'Rejected');
  }

  handleFinalAction(event: any, status: 'Approved' | 'Rejected'): void {
    // store previous value
    this.previousIsFinal = this.oDataEntity.purchaseOrderHead.IsFinal ?? 0;

    // temporarily set IsFinal = 1
    this.oDataEntity.purchaseOrderHead.IsFinal = 1;

    this.SaveEntity(event, status);
  }


  isSubmitting: boolean = false;
  SaveEntity1(oEvent: any, status?: string): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.oDataEntity.purchaseOrderHead.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.purchaseOrderHead.UpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntity";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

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
          let sRoutePath: string = "/purchase-orderEntry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry('-1');
              }
              else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry(updatedrowid);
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
  SaveEntity(oEvent: any, status?: string): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    if (status === 'Approved') {
      const approvedStatus = oGbThis.oAppDataLists.PO_STATUS.find(
        (x: any) => x.Text === 'Approved'
      );

      if (approvedStatus) {
        oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code = approvedStatus.Code;
        oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text = approvedStatus.Text;
      }
    }
    else if (status === 'Rejected') {
      const rejectedStatus = oGbThis.oAppDataLists.PO_STATUS.find(
        (x: any) => x.Text === 'Rejected'
      );

      if (rejectedStatus) {
        oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code = rejectedStatus.Code;
        oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text = rejectedStatus.Text;
      }
    }

    let confirmMsg = 'Are you sure you want to Save Entry?';

    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    } else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }
    oGbThis.oDataEntity.purchaseOrderHead.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.purchaseOrderHead.UpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntity";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.oDataEntity.purchaseOrderHead.IsFinal = this.previousIsFinal;

      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      // ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}. `, 'head');


      return;
    }

    if (confirm(confirmMsg)) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          oGbThis.oDataEntity.purchaseOrderHead.IsFinal = this.previousIsFinal;

          console.error(oApiResponse.ErrorMsg);
          // oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          let sRoutePath: string = "/purchase-orderEntry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                //   ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, 'head');


                oGbThis.onClickGoToNewEntry('-1');
              }
              else {
                //  ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, 'head');


                oGbThis.onClickGoToNewEntry(updatedrowid);
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }
    else {
      //oGbThis.isSubmitting = false;
      oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code = 999539048;
      oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text = 'Initiated';
      oGbThis.oDataEntity.purchaseOrderHead.IsFinal = this.previousIsFinal;
      oGbThis.isSubmitting = false;
    }
  }








  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "purchase-orderEntry";
    // let sRoutePath: string = "PreCntrEntry";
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

  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';

    const recordToEdit = oGbThis.oDataEntity.purchaseOrderDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {

      // ✅ Deep copy
      oGbThis.oDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));

      // ✅ Preserve RowId (IMPORTANT)
      oGbThis.oDetailEmptyRecord.RowId = recordToEdit.RowId;

      // ✅ Mark edit mode
      oGbThis.isEditMode = true;

      // Populate combo texts
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'CostCenter',
        'CostCenter'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'ItemMasterRowId',
        'ItemMasterRowId'
      );

      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDetailEmptyRecord)) {
        sLoadMsg = 'Please enter details';
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      } else {
        sLoadMsg = 'Selected record is open, data can be modified';
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      }

      // Optional
      this.getTotalAmount();
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'ITEM_Unit':
        const ITEM_Unit = oGbThis.oAppDataLists.ITEM_Unit.find(
          (option) => option.Code === oGbThis.oDetailEmptyRecord.UnitId.Code
        );

        if (ITEM_Unit) {
          const detail = oGbThis.oDetailEmptyRecord;
          detail.UnitId.Text = ITEM_Unit.Text;

          const unitText = ITEM_Unit.Text?.trim().toLowerCase();
          const qty = parseFloat(detail.Quantity) || 0;
          const rate = parseFloat(detail.Rate) || 0;

          // 👉 Business Logic
          if (unitText === 'flat') {
            // Flat: Amount = Rate (do not modify Quantity)
            detail.Amount = rate;
          } else {
            // Other units: Amount = Quantity * Rate
            detail.Amount = qty * rate;
          }

          // Recalculate taxable and net amounts if function exists
          if (typeof oGbThis.calculateDetailAmounts === 'function') {
            oGbThis.calculateDetailAmounts();
          }
          console.log('UnitId', detail.UnitId.Code, detail.UnitId.Text, 'Amount', detail.Amount);
          oGbThis.getTotalAmount();

        }
        break;

      case 'PO_STATUS':
        const PO_STATUS = oGbThis.oAppDataLists.PO_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code
        );
        if (PO_STATUS) {
          oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text = PO_STATUS.Text;
        }
        console.log(
          'POStatusId',
          oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code,
          oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text
        );
        break;

      case 'GST_TYPE':
        const GST_TYPE = oGbThis.oAppDataLists.GST_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.purchaseOrderHead.GSTType.Code
        );
        if (GST_TYPE) {
          oGbThis.oDataEntity.purchaseOrderHead.GSTType.Text = GST_TYPE.Text;
        }
        // const emptyFk: ObjectReference = { Code: '-1', Text: null };
        // oGbThis.oDetailEmptyRecord.ItemMasterRowId = emptyFk;

        // oGbThis.oComboDialogService.autoPopulateComboTexts(
        //   oGbThis.oDetailEmptyRecord,
        //   'ItemMasterRowId',
        //   'ItemMasterRowId'
        // );
        // 🔁 Recalculate ALL items when GST Type changes
        oGbThis.recalculateAllDetailAmounts();
        break;

      case 'ITEM_NATURE':
        const ITEM_NATURE = oGbThis.oAppDataLists.ITEM_NATURE.find(
          (option) => option.Code === oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Code
        );
        if (ITEM_NATURE) {
          oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Text = ITEM_NATURE.Text;
        }
        console.log(
          'POStatusId',
          oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Code,
          oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Text
        );
        break;
      default:
        break;
    }
  }







  getFilteredItem() {
    return oGbThis.oAppDataLists.ITEM_Unit.filter(option => option.Text !== 'Kg' && option.Text !== 'Pound' && option.Text !== 'Tonnes' && option.Text !== 'Km' && option.Text !== 'Miles' && option.Text !== 'Liters' && option.Text !== 'Volume CFT');
  }
  onAddAndClearItem() {
    oGbThis.onClickAddItems();
    oGbThis.ClearList();

  }
  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDetailEmptyRecord)) {
      // sLoadMsg = "Please enter part details";
      //ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      // oGbThis.oUxMsgService.showUxMessage(MsgType.Error, sLoadMsg, oGbThis);

    }
    else {
      // sLoadMsg = "Selected record is open, data can be modified";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, sLoadMsg, oGbThis);

    }
    //oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'CostCenter', 'CostCenter');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');


  }


  validateForm(): string {
    const requiredFields = [
      { value: oGbThis.oDataEntity.purchaseOrderHead?.SupplierId?.Code, name: 'PO Supplier' },
      { value: oGbThis.oDataEntity.purchaseOrderHead?.TDSNature?.Code, name: 'TDS Nature' },
      //{ value: oGbThis.oDataEntity.purchaseOrderHead?.SupplierBillNo, name: 'Supplier Bill No' },
      { value: oGbThis.oDataEntity.purchaseOrderHead?.ItemNature?.Code, name: 'PO Nature' },

      //{ value: oGbThis.oDataEntity.purchaseOrderHead?.SupplierBillDate, name: 'Supplier Bill Date' }
      //{ value: oGbThis.oDataEntity.purchaseOrderDetails?.UnitId?.Text, name: 'Unit' } 
    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');



    // Validate at least one item exists
    const details = oGbThis.oDataEntity.purchaseOrderDetails;
    const activeDetails = Array.isArray(details) ? details.filter(d => d.DataState.DBAction !== 3) : [];

    // if (!details || details.length === 0) {
    if (!Array.isArray(activeDetails) || activeDetails.length === 0) {
      messages += 'At least one detail entry is required';
    } else {
      // Validate each item's Quantity, Rate, and Discount
      activeDetails.forEach((item, index) => {
        const qty = parseFloat(item.Quantity);
        const rate = parseFloat(item.Rate);
        const discount = parseFloat(item.Discount) || 0;
        const baseAmount = (qty || 0) * (rate || 0);

        if (!qty || qty <= 0) {
          messages += `Quantity (Item ${index + 1}), `;
        }
        if (!rate || rate <= 0) {
          messages += `Rate (Item ${index + 1}), `;
        }
        if (discount > baseAmount) {
          messages += `Discount is greater than Amount (Item ${index + 1}), `;
        }
      });
    }

    // Rounding Amount negative limit check
    const roundingAmount = parseFloat(oGbThis.oDataEntity.RoundingAmount || '0');
    const totalAmount = oGbThis.totalAmount || 0;
    if (roundingAmount < 0 && Math.abs(roundingAmount) > totalAmount) {
      messages += `Rounding Amount exceeds total, `;
    }

    // 🔹 Validate PO Date (past, but within financial year)
    const poDateStr = oGbThis.oDataEntity.purchaseOrderHead?.PODate;
    if (poDateStr) {
      const poDate = new Date(poDateStr);
      const today = new Date();
      const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1); // April 1

      if (poDate > today) {
        messages += `PO Date is in the future, `;
      }
      if (poDate < fyStart) {
        messages += `PO Date not within current financial year, `;
      }
    } else {
      messages += `PO Date, `;
    }
    messages = messages.replace(/,\s*$/, '');
    return messages ? `valid or required fields(${messages})` : '';
  }


  validateDetailRecord(): string {
    const record = oGbThis.oDetailEmptyRecord;
    const requiredFields = [

      { value: oGbThis.oDataEntity.purchaseOrderHead?.SupplierId?.Code, name: 'PO Supplier' },
      { value: oGbThis.oDataEntity.purchaseOrderHead?.State?.Code, name: 'State' },
      { value: oGbThis.oDataEntity.purchaseOrderHead?.GSTType?.Code, name: 'GstType' },

      { value: record?.ItemMasterRowId?.Text, name: 'Item' },
      { value: record.UnitId?.Code, name: 'Unit' },


    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }


      return msg;
    }, '');

    //Discount validation
    const details = oGbThis.oDetailEmptyRecord;

    const qty = parseFloat(details.Quantity);
    const rate = parseFloat(details.Rate);
    const discount = parseFloat(details.Discount) || 0;
    const baseAmount = (qty || 0) * (rate || 0);

    if (!qty || qty <= 0) {
      messages += `Quantity , `;
    }
    if (!rate || rate <= 0) {
      messages += `Rate , `;
    }
    if (discount > baseAmount) {
      messages += `Discount is greater than Amount , `;
    }

    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
  }


  onClickGoToPurchaseOrderEntry(oEvent: any, sEntityRowId: string) {
    let sCommonRoutePath: string = "purchase-orderEntry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.purchaseOrderDetails);
    // oGbThis.calculateTotalsAndInvoiceNos();
    oGbThis.calculateTDSAmount();
    oGbThis.getTotalAmount();

  }

  processEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;

    return lRetValue;
  }


  // processPoEnableDisableFields(sControlId: string): boolean {
  //   const hasDetails =
  //     oGbThis.oDataEntity?.purchaseOrderDetails?.length > 0;

  //   let lRetValue = false;

  //   if (hasDetails && (sControlId === 'GSTType' || sControlId === 'State')) {
  //     lRetValue = true;
  //   }

  //   // ✅ IMPORTANT: disable entire combo (not just input)
  //   oGbThis.oComboDialogService.enableOrDisableComboInputs(
  //     sControlId,
  //     !lRetValue
  //   );

  //   return lRetValue;
  // }

  processPoEnableDisableFields(sControlId: string): boolean {
    let lRetValue = false;
    const details = oGbThis.oDataEntity?.purchaseOrderDetails || [];
    // ✅ enable everything if PO is from requisition
    if (oGbThis.fromRequisition) {
      if (sControlId === 'RequisitionNo') {
        lRetValue = true;
      }
      oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, !lRetValue);
      return lRetValue;
    }
    // ✅ consider ONLY active (not deleted) records
    const hasActiveDetails = details.some(
      d => d.DataState?.DBAction !== 3
    );

    // let lRetValue = false;

    // Disable GSTType & State ONLY when active details exist
    if (hasActiveDetails && (sControlId === 'GSTType' || sControlId === 'State' || sControlId === 'ItemNature')) {
      lRetValue = true;
    }

    // ✅ enable/disable entire combo
    oGbThis.oComboDialogService.enableOrDisableComboInputs(
      sControlId,
      !lRetValue
    );

    return lRetValue;
  }




  totalAmount: number = 0;
  grandTotalAmount: number = 0;



  calculateDetailAmounts() {

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      return;
    }

    const detail = oGbThis.oDetailEmptyRecord;

    const qty = parseFloat(detail.Quantity) || 0;
    const rate = parseFloat(detail.Rate) || 0;
    const discountAmount = parseFloat(detail.Discount) || 0;

    // --- Determine selected unit text reliably (look up by Code if possible) ---
    let unitText = '';
    if (oGbThis.oAppDataLists && Array.isArray(oGbThis.oAppDataLists.ITEM_Unit)) {
      const unitOption = oGbThis.oAppDataLists.ITEM_Unit.find(
        (u: any) => u.Code === detail.UnitId?.Code
      );
      unitText = (unitOption?.Text || detail.UnitId?.Text || '').toString().trim().toLowerCase();
    } else {
      unitText = (detail.UnitId?.Text || '').toString().trim().toLowerCase();
    }

    // --- Base amount logic: Flat => amount = rate (do NOT change qty),
    //     otherwise amount = qty * rate ---
    let baseAmount = 0;
    if (unitText === 'flat') {
      baseAmount = rate; // amount equals rate, keep quantity unchanged
    } else {
      baseAmount = qty * rate;
    }

    // Taxable amount
    const taxableAmount = baseAmount - discountAmount;
    detail.TaxableAmount = +(taxableAmount.toFixed(2));

    // Percentage taxes
    const cgstPercent = parseFloat(detail.PerCGST) || 0;
    const sgstPercent = parseFloat(detail.PerSGST) || 0;
    const igstPercent = parseFloat(detail.PerIGST) || 0;
    const ugstPercent = parseFloat(detail.PerUGST) || 0;

    // Intra / Inter state tax
    if (oGbThis.oDataEntity.purchaseOrderHead.SupplierState.Code == oGbThis.oDataEntity.purchaseOrderHead.State.Code) {
      detail.CGST = +(taxableAmount * cgstPercent / 100);
      detail.SGST = +(taxableAmount * sgstPercent / 100);
      detail.IGST = 0;
      detail.UGST = 0;
    } else {
      detail.CGST = 0;
      detail.SGST = 0;
      detail.IGST = +(taxableAmount * igstPercent / 100);
      detail.UGST = 0;
    }

    // Final amounts
    detail.Amount = +(baseAmount.toFixed(2));
    detail.NetAmount = +((taxableAmount + detail.CGST + detail.SGST + detail.IGST + detail.UGST).toFixed(2));
  }

  onClickAddItems() {

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

      return;
    }
    const detail = oGbThis.oDetailEmptyRecord;

    // Add or update record in detail list
    const existingIndex = oGbThis.oDataEntity.purchaseOrderDetails.findIndex(
      (record) => record.RowId === detail.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...detail };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.purchaseOrderDetails.length + 1;
      oGbThis.oDataEntity.purchaseOrderDetails.push(newRecord);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      oGbThis.oDataEntity.purchaseOrderDetails[existingIndex] = { ...detail };
    }

    oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
    console.log("onClickAddItems-sDetailEmptyRecord", oGbThis.sDetailEmptyRecord);
    console.log("onClickAddItems-oDetailEmptyRecord", oGbThis.oDetailEmptyRecord);
    oGbThis.getTotalAmount();
    // ✅ RESET EDIT MODE AFTER SAVE
    this.isEditMode = false;
  }

  // calculateTDSAmount(): void {
  //   const head = oGbThis.oDataEntity.purchaseOrderHead;
  //   const details = oGbThis.oDataEntity.purchaseOrderDetails || [];
  //   const tdsOptionText = head.TDSNature?.Text || '';

  //   let tdsPercentMatch = tdsOptionText.match(/(\d+(\.\d+)?)%/);
  //   let tdsPercent = tdsPercentMatch ? parseFloat(tdsPercentMatch[1]) : 0;

  //   let totalTaxableAmount = 0;

  //   details.forEach(detail => {
  //     if (detail.DataState?.DBAction === 3) {
  //       return; // ✅ Skip deleted records
  //     }
  //     const qty = parseFloat(detail.Quantity) || 0;
  //     const rate = parseFloat(detail.Rate) || 0;
  //     const discount = parseFloat(detail.Discount) || 0;
  //     const base = qty * rate;
  //     const taxable = base - discount;

  //     totalTaxableAmount += taxable;
  //   });

  //   const tdsAmount = (totalTaxableAmount * tdsPercent) / 100;
  //   head.TotalTDS = +tdsAmount.toFixed(2);

  //   // 🔁 Recalculate totals after applying TDS
  //   //oGbThis.getTotalAmount();
  // }


  calculateTDSAmount(): void {
    const head = oGbThis.oDataEntity.purchaseOrderHead;
    const details = oGbThis.oDataEntity.purchaseOrderDetails || [];
    const tdsPercentage = Number(head.TdsPercentage) || 0;
    let taxableAmount = 0;
    details.forEach(detail => {
      if (detail.DataState?.DBAction === 3) {
        return;
      }
      taxableAmount += Number(detail.TaxableAmount) || 0;
    });
    const tdsAmount = (taxableAmount * tdsPercentage) / 100;
    head.TotalTDS = parseFloat(tdsAmount.toFixed(2));
  }
  getTotalAmount(): number {
    const head = oGbThis.oDataEntity?.purchaseOrderHead;
    const details = oGbThis.oDataEntity?.purchaseOrderDetails || [];

    if (!head) {
      return 0;
    }

    let totalAmount = 0;
    let totalDiscount = 0;
    let totalCGST = 0;
    let totalSGST = 0;
    let totalIGST = 0;
    let totalUGST = 0;

    details.forEach(detail => {
      if (detail.DataState.DBAction === 3) {
        return;
      }

      const base = parseFloat(detail.Amount) || 0; // 🔥 ONLY CHANGE
      const discountAmt = parseFloat(detail.Discount) || 0;
      const sgstAmt = parseFloat(detail.SGST) || 0;
      const cgstAmt = parseFloat(detail.CGST) || 0;
      const igstAmt = parseFloat(detail.IGST) || 0;
      const ugstAmt = parseFloat(detail.UGST) || 0;

      totalAmount += base;
      totalDiscount += discountAmt;
      totalCGST += cgstAmt;
      totalSGST += sgstAmt;
      totalIGST += igstAmt;
      totalUGST += ugstAmt;
    });


    head.TotalDiscount = +totalDiscount.toFixed(2);
    head.TotalCGST = +totalCGST.toFixed(2);
    head.TotalSGST = +totalSGST.toFixed(2);
    head.TotalIGST = +totalIGST.toFixed(2);
    head.TotalUGST = +totalUGST.toFixed(2);
    head.TotalAmount = +totalAmount.toFixed(2);

    oGbThis.calculateTDSAmount();
    const totalTDS = parseFloat(head.TotalTDS ?? '0') || 0;
    const roundingAmount = parseFloat(oGbThis.oDataEntity?.purchaseOrderHead.RoundingAmount ?? '0') || 0;

    oGbThis.grandTotalAmount = totalAmount - totalDiscount + totalCGST + totalSGST + totalIGST + totalUGST - totalTDS + roundingAmount;


    // ✅ ONLY CHANGE: skip GST addition when GST Type is RCM OR 0% GST
    const gstCode = head.GSTType?.Code;
    const isSkipGST = gstCode === '999539040' || gstCode === '999539042';

    oGbThis.grandTotalAmount =
      totalAmount - totalDiscount
      + (isSkipGST ? 0 : (totalCGST + totalSGST + totalIGST + totalUGST))
      - totalTDS
      + roundingAmount;



    if (typeof oGbThis.grandTotalAmount === 'number') {
      head.GrandAmount = +oGbThis.grandTotalAmount.toFixed(2);
    } else {
      console.error("grandTotalAmount is not a number", oGbThis.grandTotalAmount);
      head.GrandAmount = 0;
    }

    oGbThis.totalAmount = totalAmount;

    return oGbThis.grandTotalAmount;
  }


  GoToPurchaseEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "purchase-orderEntry";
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

  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.purchaseOrderHead?.IsDisable);
    //console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }





  recalculateAllDetailAmounts(): void {
    const details = oGbThis.oDataEntity?.purchaseOrderDetails || [];

    details.forEach(detail => {
      if (detail.DataState?.DBAction === 3) {
        return; // skip deleted
      }

      // 🔁 reuse existing logic
      oGbThis.calculateDetailAmounts();
    });

    // recalc header totals
    oGbThis.getTotalAmount();
  }


  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }



  onFilesSelectedmulti(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = Array.from(input.files);
    }
  }
  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;

    if (input.files && input.files.length > 0) {
      // ✅ keep only first selected file
      oGbThis.selectedFiles = [input.files[0]];
    }
  }

  async onUploadBulkPOD(): Promise<void> {
    if (!oGbThis.selectedFiles.length) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
      return;
    }

    oGbThis.handleFileUpload(oGbThis.selectedFiles, '');
  }
  isuploadSubmitting: boolean = false;


  async handleFileUpload(files: File[], rowData: any): Promise<void> {
    if (!files || !files.length) return;
    let lastExtension = '';   // ✅ declare outside

    oGbThis.isuploadSubmitting = true;

    try {
      const docNo = 'BULK_UPLOAD';
      const attachmentId = oGbThis.oDataEntity?.purchaseOrderHead?.Attachmentid;
      const UploadCount = oGbThis.oDataEntity?.purchaseOrderHead?.UploadImgCount;

      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Attachment ID not found.',
          'head'
        );
        return;
      }

      // ✅ Rename files
      const renamedFiles: File[] = files.map((file, index) => {
        // const extension = file.name.split('.').pop();
        const extension = file.name.split('.').pop() || '';
        lastExtension = extension
        const newName = `${attachmentId}_${UploadCount}.${extension}`;
        return new File([file], newName, {
          type: file.type,
          lastModified: file.lastModified
        });
      });
      oGbThis.oDataEntity.purchaseOrderHead.UploadImgCount = oGbThis.oDataEntity.purchaseOrderHead.UploadImgCount + 1;
      // ===============================
      // ✅ Attachment Detail Entry
      // ===============================
      // const attachmentRecord = JSON.parse(this.sAttachmentDetailEmpty);

      oGbThis.AttachmentDetailEmptyRecord.Attachmentid = oGbThis.oDataEntity?.purchaseOrderHead.Attachmentid;
      oGbThis.AttachmentDetailEmptyRecord.ImageName = `${attachmentId}_${UploadCount}`;
      oGbThis.AttachmentDetailEmptyRecord.ImageExtension = lastExtension;
      // oGbThis.AttachmentDetailEmptyRecord.LinkedDate = new Date();
      oGbThis.AttachmentDetailEmptyRecord.ParentRowId = -1;
      oGbThis.AttachmentDetailEmptyRecord.DataState.DBAction = 0; // INSERT

      oGbThis.oDataEntity.purchaseOrderAttachment.push(oGbThis.AttachmentDetailEmptyRecord);
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      // ✅ Upload RENAMED files
      const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(
        renamedFiles,
        docNo
      );

      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
      } else {
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', result.message, ['ok'])
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              result.message,
              'head'
            );

            // reset
            oGbThis.selectedFiles = [];
            if (oGbThis.fileInputBulk) {
              oGbThis.fileInputBulk.nativeElement.value = '';
            }
          });
      }
    } catch (err) {
      console.error('Unexpected upload error:', err);
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unexpected upload error',
        'head'
      );
    } finally {
      oGbThis.isuploadSubmitting = false;
    }
  }


  showPOD(rowData: string) {
    const docNumber = rowData;
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
      .then((result) => {
        if (!result.success) {
          // Show error from service
          ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewOtherimgComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          oGbThis.getList();
        });
      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
      });
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {
    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }
    oGbThis.deleteimg('', imgname);
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index, oGbThis.oDataEntity.purchaseOrderAttachment
    );
  }

  deleteimg(docNumber: string, fileName: string): void {
    docNumber = 'BULK_UPLOAD'
    if (!docNumber || !fileName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Invalid document or file name',
        'head'
      );
      return;
    }

    // Optional confirm
    if (!confirm(`Are you sure you want to delete ${fileName}?`)) {
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result) => {
      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
        return;
      }

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        result.message,
        'head'
      );

      // 🔁 Refresh POD list after delete
      // this.showPOD(docNumber);
    })
      .catch((error) => {
        console.error('Unexpected error in deleteimg:', error);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to delete file',
          'head'
        );
      });
  }
}



// ManageMsgPanel = {
//   showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
//     oComponentRefObj.sUxMsgMode = sMsgType;
//     oComponentRefObj.sUxMsg = sMsg;

//     $('p.msg-panel').attr('data-xtype', sMsgType);

//     if (sMsgType === 'error') {
//       $('p.msg-panel i').addClass("fa fa-times-circle");

//     } else if (sMsgType === 'info') {
//       $('p.msg-panel i').addClass("fa fa-info-circle");
//     }
//   }
// }



ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'head') {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    } else
      if (page === 'bulk') {
        oGbThis.sUxMsgMode_bulk = sMsgType;
        oGbThis.sUxMsgbulk = sMsg;
      }

  }
};