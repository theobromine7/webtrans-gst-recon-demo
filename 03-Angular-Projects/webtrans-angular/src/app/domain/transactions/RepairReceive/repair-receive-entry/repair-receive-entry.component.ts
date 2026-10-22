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
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';
// import { MimeViewerOtherComponent } from 'src/app/Components/mime-viewer-otherimg/mime-viewer-other/mime-viewer-other.component';
// import { GeneralStateService } from 'src/app/framework/core/general-state.service';
import { GeneralStateService } from 'src/app/framework/core/general-state-service.service';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';

let sGbComponentId = 'LGT_REPAIR_RECEIVE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let sAGbEntityRowId: string = '-1';
let sAGbIssueNo: string = '-1';

let ManageMsgPanel: any = {};
let ManageGstCalc: any = {};
let oGbSalesContractEnableDisableMatrix: any = {};

@Component({
  selector: 'app-repair-receive-entry',
  templateUrl: './repair-receive-entry.component.html',
  styleUrls: ['./repair-receive-entry.component.css']
})
export class RepairReceiveEntryComponent implements OnInit {
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;

  // isEditMode: boolean = false;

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



  @ViewChildren('AssetRepairNo,ChequeBankLedger,Party,TDSNature,ItemMasterRowId,State', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sUxMsgMode_bulk: string = '';
  sUxMsgbulk: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  sActiveDataTab: string = 'PoEntry';

  oDataEntity: any = { repairReceiveDetail: [] };
  // oDataEntity: any = {};
  DetailEmptyRecord: any = {};
  sDetailEmptyRecord: string = '';
  oDetailEmptyRecord: any = {};
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //citytext: string = '';
  sDebugInfo: string = '';
  // sUxMsg: string = '';
  // sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  // sActiveDataTab: string = 'MainEntry';
  fromManageAsset: boolean = false;

  isshowaccept: boolean = false;
  isReject: boolean = false;
  private previousIsFinal: number = 0;
  isEditMode = true;
  AttachmentDetailEmptyRecord: any;
  sAttachmentDetailEmpty: string;
  selectedFiles: File[] = [];

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sAGbEntityRowId = params['ARHeadRowId'];
      sAGbIssueNo = params['IssueNo'];
      sGbLegacySessionId = params['LegacySessionId'];
      console.log("sGbEntityRowId", sGbEntityRowId);
      console.log("sAGbEntityRowId", sAGbEntityRowId);
      oGbThis.fromManageAsset = params['From'] === 'ManageAsset';
      if (sGbEntityRowId === '-1') {
        oGbThis.isEditMode = false;
      }
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
    oGbThis.getTotalAmount();
    oGbThis.calculateTotalAmounts();
    console.log("oLogisticSessionData", oGbThis.oLogisticSessionData);
    console.log('oLocalIP', oGbThis.oLocalIP)

    // call the combo function here 
    // if it returns value more than 1 then do nothing if its only 1 then auto select that value and set the vaues in the page 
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
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.repairReceiveHead)) {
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
      case 'SelectVendorPartyForRepairReceive':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectItemForRepairReceive':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;       
        break;
      case 'SelectCostCenterAdditionalcharge':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectTDSNatureForRepairReceive':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectStateForRepairReceive':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        break;
      case 'SelectAssetRepairNo_Head_RR':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nARHeadRowId'] = (sAGbEntityRowId && sAGbEntityRowId !== '-1') ? sAGbEntityRowId : null;
        break;

      case 'SelectAssetRepairNo_Details_RR':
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
      case 'SelectVendorPartyForRepairReceive':
        oGbThis.oDataEntity.repairReceiveHead.Party.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairReceiveHead.Party.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.repairReceiveHead.PartyState.Code = aSelectedRecords[0].StateId;
        console.log("PartyStateId", oGbThis.oDataEntity.repairReceiveHead.PartyState.Code);
        sComboTargetId = 'Party';
        break;

      case 'SelectItemForRepairReceive':
        console.log("SelectItemForPurchaseOrder called");
        if (!oGbThis.oDataEntity.repairReceiveHead.Party || oGbThis.oDataEntity.repairReceiveHead.Party.Code == -1) {
          alert("Please select Supplier first.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');
          return;
        }
        // if (!oGbThis.oDataEntity.repairReceiveHead.State || oGbThis.oDataEntity.repairReceiveHead.State.Code == -1) {
        //   alert("Please select State first.");
        //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

        //   return;
        // }
        // Proceed with item selection
        console.log("Item selected:", aSelectedRecords[0].Code);

        oGbThis.oDetailEmptyRecord.ItemMasterRowId.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.ItemMasterRowId.Text = aSelectedRecords[0].Text;

        oGbThis.oDetailEmptyRecord.PerCGST = aSelectedRecords[0].cgst;
        oGbThis.oDetailEmptyRecord.PerSGST = aSelectedRecords[0].sgst;
        oGbThis.oDetailEmptyRecord.PerIGST = aSelectedRecords[0].igst;
        oGbThis.oDetailEmptyRecord.PerUGST = aSelectedRecords[0].ugst;
        oGbThis.oDetailEmptyRecord.HSN = aSelectedRecords[0].hsn_no;

        oGbThis.oDetailEmptyRecord.UnitId.Code = aSelectedRecords[0].UnitCode;
        oGbThis.oDetailEmptyRecord.UnitId.Text = aSelectedRecords[0].UnitText;

        oGbThis.calculateDetailAmounts();
        sComboTargetId = 'ItemMasterRowId';
        break;

      case 'SelectTDSNatureForRepairReceive':
        oGbThis.oDataEntity.repairReceiveHead.TDSNature.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairReceiveHead.TDSNature.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TDSNature';
        // 🔹 Trigger TDS calculation
        oGbThis.calculateTDSAmount();
        break;


      case 'SelectStateForRepairReceive':
        oGbThis.oDataEntity.repairReceiveHead.State.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairReceiveHead.State.Text = aSelectedRecords[0].Text;
        console.log("selected State", oGbThis.oDataEntity.repairReceiveHead.State.Code);
        sComboTargetId = 'State';
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.repairReceiveHead.ChequeBankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairReceiveHead.ChequeBankLedger.Text = aSelectedRecords[0].Text;
        //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
        sComboTargetId = 'ChequeBankLedger';
        break;

      case 'SelectAssetRepairNo_Head_RR':
        oGbThis.oDataEntity.repairReceiveHead.AssetRepairNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.repairReceiveHead.AssetRepairNo.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.repairReceiveHead.Party.Code = aSelectedRecords[0].Party_Code;
        oGbThis.oDataEntity.repairReceiveHead.Party.Text = aSelectedRecords[0].Party_Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.repairReceiveHead,
          'Party',
          'Party'
        );
        //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
        sComboTargetId = 'AssetRepairNo';
        if (aSelectedRecords[0].Code) {
          oGbThis.fetchARDetails(aSelectedRecords[0].Code);
        }
        break;

      case 'SelectAssetRepairNo_Details_RR':
        oGbThis.oDetailEmptyRecord.ItemMasterRowId.Code = aSelectedRecords[0].ItemId_Code;
        oGbThis.oDetailEmptyRecord.ItemMasterRowId.Text = aSelectedRecords[0].ItemId_Text;
        oGbThis.oDetailEmptyRecord.Quantity = aSelectedRecords[0].ARQty;
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDetailEmptyRecord,
          'ItemMasterRowId',
          'ItemMasterRowId'
        );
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
      case 'SelectVendorPartyForRepairReceive':
        oGbThis.oDataEntity.repairReceiveHead.Party = oEmptyFk;
        oGbThis.oDataEntity.repairReceiveHead.Party = oEmptyFk;
        sFieldName = 'Party';
        break;
      case 'SelectItemForRepairReceive':
        oGbThis.oDetailEmptyRecord.ItemMasterRowId = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerCGST = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerSGST = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerIGST = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PerUGST = oEmptyFk;
        sFieldName = 'ItemMasterRowId';
        break;
      case 'SelectTDSNatureForRepairReceive':
        oGbThis.oDataEntity.repairReceiveHead.TDSNature = oEmptyFk;
        sFieldName = 'TDSNature';
        oGbThis.getTotalAmount();
        break;
      case 'SelectStateForRepairReceive':
        oGbThis.oDataEntity.repairReceiveHead.State = oEmptyFk;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sFieldName = 'State';
        break;
      case 'SelectAssetRepairNo_Head_RR':
        oGbThis.oDataEntity.repairReceiveHead.AssetRepairNo = oEmptyFk;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sFieldName = 'AssetRepairNo';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }






  fetchARDetails(nARHeadRowId: number): void {

    const raDetailsInput = {
      nTopRows: 200,
      sUserSearchText: '',
      sExcludeRowIds: '',
      nARHeadRowId
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getRADetailsForRepairReceive',
      {
        sInputData: JSON.stringify(raDetailsInput),
        oCoreSessionData: oGbThis.oCoreSessionData
      },
      true,
      (oApiResponse: any) => {

        if (oApiResponse.Result < 0) {
          this.oUxMsgService.showUxMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            this
          );
          return;
        }

        const raDetailsJson = oApiResponse.DataOutPackets?.AssetRepairDetails;

        if (!raDetailsJson) {
          return;
        }

        const raDetails: any[] = JSON.parse(raDetailsJson);

        console.log("Repair Details", raDetails);

        // Clear previous records
        this.oDataEntity.repairReceiveDetail = [];

        let nextRowId = 1;

        raDetails.forEach(detail => {

          const row = JSON.parse(JSON.stringify(this.oDetailEmptyRecord));

          row.RowId = nextRowId++;
          row.ParentRowId = -1;

          row.ItemMasterRowId.Code = detail.ItemId_Code;
          row.ItemMasterRowId.Text = detail.ItemId_Text;

          row.Quantity = detail.ARQty;

          row.ARHeadRowId = detail.ARHeadRowId;
          row.ARDetailRowId = detail.ARDetailRowId;
          row.AR_det2RR_det = detail.AR_det2RR_det;

          row.UnitId = detail.UnitId;
          row.HSN = detail.HSN;

          row.Rate = detail.Rate;
          row.Amount = detail.Amount;
          row.Discount = detail.Discount;
          row.TaxableAmount = detail.TaxableAmount;

          row.PerCGST = detail.PerCGST;
          row.PerSGST = detail.PerSGST;
          row.PerIGST = detail.PerIGST;
          row.PerUGST = detail.PerUGST;

          row.CGST = detail.CGST;
          row.SGST = detail.SGST;
          row.IGST = detail.IGST;
          row.UGST = detail.UGST;

          row.GrandAmount = detail.GrandAmount;

          row.DataState.DBAction = 0;

          this.oDataEntity.repairReceiveDetail.push(row);
        });

        // Refresh Grid
        this.oDataEntity.repairReceiveDetail = [
          ...this.oDataEntity.repairReceiveDetail
        ];

        console.log("Grid Data", this.oDataEntity.repairReceiveDetail);
      }
    );
  }







  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

    switch (sControlId) {
      // case 'Gst':
      //   if (!oGbThis.oDataEntity.partyMaster.IsGstApplicable) {
      //     lRetValue = true;
      //   }
      //   break;

      default:
    }
    return lRetValue;
  }

  onFormChangeEvent(oEvent: any) {
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "repairReceiveViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }


  getEntryPageData(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_HOME_CURRENCY",
      "AppListRefNames": "ITEM_Unit,BILL_RECEIPT_TYPES,CURRENCY,PO_STATUS",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    console.log("EntityRowId", oGbThis.sGbEntityRowId);
    oGbThis.oRestApiService.getPostApiResponse('LGT_REPAIR_RECEIVE', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');

      if (sGbEntityRowId == '-1') {
        //oGbThis.oDataEntity.purchaseOrderHead.Attachmentid = UtilityService.getRandomRowId();
        oGbThis.oDataEntity.repairReceiveHead.Attachmentid = UtilityService.getRandomRowId();
        console.log(" oGbThis.oDataEntity.repairReceiveHead.Attachmentid", oGbThis.oDataEntity.repairReceiveHead.Attachmentid)

      }
      if ((!oGbThis.oDataEntity.repairReceiveAttachment ||
        oGbThis.oDataEntity.repairReceiveAttachment.length === 0) && sGbEntityRowId != '-1') {
        oGbThis.oDataEntity.repairReceiveHead.Attachmentid = oGbThis.oDataEntity.repairReceiveHead.RepairReceiveId;
        console.log(" oGbThis.oDataEntity.repairReceiveHead.Attachmentid", oGbThis.oDataEntity.repairReceiveHead.Attachmentid)
      }
      if (!oGbThis.oDataEntity.repairReceiveHead.RepairReceiveDate) {
        oGbThis.oDataEntity.repairReceiveHead.RepairReceiveDate = `${yyyy}-${mm}-${dd}`;
      } else {
        oGbThis.oDataEntity.repairReceiveHead.RepairReceiveDate = oGbThis.oDataEntity.repairReceiveHead.RepairReceiveDate.split('T')[0];
      }
      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
      oGbThis.sAttachmentDetailEmpty = oApiResponse.DataOutPackets["AttachmentDetailEmptyRecord"];
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      console.log(" oGbThis.AttachmentDetailEmptyRecord", oGbThis.AttachmentDetailEmptyRecord);
      console.log("oDataEntity", oGbThis.oDataEntity);
      console.log("oDetailEmptyRecord", oGbThis.oDetailEmptyRecord);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      const homeCurrencyCode = String(oGbThis.oAppVariables?.['LGT_HOME_CURRENCY'] ?? '');
      if (homeCurrencyCode && sGbEntityRowId === '-1') {
        const currency = oGbThis.oAppDataLists?.CURRENCY?.find(
          (option: any) => String(option.Code) === homeCurrencyCode
        );
        if (currency) {
          oGbThis.oDataEntity.repairReceiveHead.Currency = { Code: currency.Code, Text: currency.Text };
          setTimeout(() => {
            // oGbThis.oComboDialogService.setComboDisplayValue(oGbThis.aComboDlgControls, 'ToCurrencyId', currency.Text);
          }, 100);
        }
      }
      // if (sGbEntityRowId === '-1') {
      //   const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES
      //     .find(option => option.Text === 'Cash');
      //   if (defaultOptionnormal) {
      //     oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Code = defaultOptionnormal.Code;
      //     oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Text = defaultOptionnormal.Text;
      //   }
      // }

      if (sGbEntityRowId === '-1') {
        const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES
          .find(option => option.Text?.trim().toLowerCase() === 'cash');

        if (defaultOptionnormal) {
          oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Text = defaultOptionnormal.Text;
        }
      }
      if (sGbEntityRowId == '-1') {
        // oGbThis.oDataEntity.repairReceiveHead.CreatedByUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.repairReceiveHead.CreatedByUser = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.repairReceiveHead.CreatedByUser = {
          Code: oGbThis.oLogisticSessionData.LoginUser.Code,
          Text: oGbThis.oLogisticSessionData.LoginUser.Text
        };
        oGbThis.oDataEntity.repairReceiveHead.CreatedDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.repairReceiveHead.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oDataEntity.repairReceiveHead.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.repairReceiveHead.FinYr = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.repairReceiveHead.Account = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.repairReceiveHead.Department = oGbThis.oLogisticSessionData.LoginDept.Code;
        if (oGbThis.fromManageAsset) {
          oGbThis.getPartItemsFromManageAsset();
        }
      }
      if (sGbEntityRowId == '-1') {
        const defaultOption = oGbThis.oAppDataLists.PO_STATUS.find(option => option.Text === 'Initiated');
        if (defaultOption) {
          oGbThis.oDataEntity.repairReceiveHead.Status.Code = defaultOption.Code;
          oGbThis.oDataEntity.repairReceiveHead.Status.Text = defaultOption.Text;
        }
      }
      if (sGbEntityRowId != '-1') {
        if (oGbThis.oDataEntity.repairReceiveHead.Status.Text === 'Initiated' || oGbThis.oDataEntity.repairReceiveHead.Status.Text === 'Rejected') {
          oGbThis.isshowaccept = true;
          oGbThis.isReject = true;
        }
        else if (oGbThis.oDataEntity.repairReceiveHead.Status.Text === 'Cancelled' || oGbThis.oDataEntity.repairReceiveHead.Status.Text === 'Accepted') {
          oGbThis.isshowaccept = false;
          oGbThis.isReject = false;
        }
        oGbThis.oDataEntity.repairReceiveHead.UpdatedDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.repairReceiveHead.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oDataEntity.repairReceiveHead.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        // oGbThis.oDataEntity.repairReceiveHead.UpdatedByUser = {
        //   Code: oGbThis.oLogisticSessionData.LoginUser.Code,
        //   Text: oGbThis.oLogisticSessionData.LoginUser.Text
        // };
      }
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.repairReceiveHead, 'Party,State,TDSNature', 'Party,State,TDSNature');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

      // oGbThis.lPageDataLoaded = Promise.resolve(true);
      // ManageGstCalc.setup();
      oGbThis.processIsFinalEnableDisableDataMatrix();
      oGbThis.processPaymentModeEnableDisableDataMatrix();
      oGbThis.setupPoEnableDisableDataMatrix();   // <-- Add this
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      // if (sGbEntityRowId === '-1') {
      //   setTimeout(() => {
      //     oGbThis.autoSelectAssetRepairNo();
      //   }, 100);
      // }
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
        detail.RowId = (oGbThis.oDataEntity?.repairReceiveDetail?.length + 1);
        detail.ParentRowId = Number(sGbEntityRowId);
        detail.ItemMasterRowId.Text = item.Item_rowid;
        detail.ItemMasterRowId.Text = item['Item Name'];
        detail.ItemMasterRowId.Code = item.SrNo;
        detail.HSN = item.Hsn;
        detail.UnitId.Code = item.Unit2unit;
        detail.UnitId.Text = item.Unit;
        detail.DataState.DBAction = 0;
        // oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(detail);
        oGbThis.oDataEntity.repairReceiveDetail.push(detail);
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
    if (status === 'Approved') {
      this.oDataEntity.repairReceiveHead.Status.Code = 999539051;
      this.oDataEntity.repairReceiveHead.Status.Text = 'Approved';

      this.oDataEntity.repairReceiveHead.UpdatedByUser =
        this.oLogisticSessionData.LoginUser;
    }

    else if (status === 'Rejected') {
      this.oDataEntity.repairReceiveHead.Status.Code = 999539151;
      this.oDataEntity.repairReceiveHead.Status.Text = 'Rejected';
    }

    /* -------- CONFIRM MESSAGE -------- */
    let confirmMsg = 'Are you sure you want to Save Entry?';

    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    }
    else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }
    oGbThis.oDataEntity.repairReceiveHeadCreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.repairReceiveHeadUpdatedIP = oGbThis.oLocalIP;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntity";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}`);
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      return;
    }

    if (confirm(confirmMsg)) {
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
          let sRoutePath: string = "/repairReceiveEntry";
          // oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
          let successMsg = oApiResponse.DataOutPackets["StatusMsg"];

          if (status === 'Approved') {
            successMsg = 'Entry Approved Successfully.';
          }
          else if (status === 'Rejected') {
            successMsg = 'Entry Rejected Successfully.';
          }

          oGbThis.oComboDialogService.openInfoDialog(
            'Save',
            'Save Status',
            successMsg,
            ['ok']
          )
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
                  }
                  );
                });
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

  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.repairReceiveDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );
    console.log("oGbThis.oDataEntity.repairReceiveDetail", oGbThis.oDataEntity.repairReceiveDetail)

    if (recordToEdit) {
      // oGbThis.oDetailEmptyRecord = { ...recordToEdit };
      oGbThis.oDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      console.log("oGbThis.oDetailEmptyRecord", oGbThis.oDetailEmptyRecord)

      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord,'ItemMasterRowId','itemInput');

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

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'ITEM_Unit':
        const ITEM_Unit = oGbThis.oAppDataLists.ITEM_Unit.find(
          (option) => option.Code === oGbThis.oDetailEmptyRecord.UnitId.Code
        );
        if (ITEM_Unit) {
          oGbThis.oDetailEmptyRecord.UnitId.Text = ITEM_Unit.Text;
        }
        console.log('UnitId', oGbThis.oDetailEmptyRecord.UnitId.Code, oGbThis.oDetailEmptyRecord.UnitId.Text);
        break;

      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Text = BILL_RECEIPT_TYPES.Text;
        }
        console.log('Mode', oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Code, oGbThis.oDataEntity.repairReceiveHead.PaymentMode.Text);
        break;
      default:


    }
  }


  // ClearList() {
  //   let sLoadMsg: string = '';
  //   if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDetailEmptyRecord)) {
  //     sLoadMsg = "Please enter part details";
  //     //ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
  //     oGbThis.oUxMsgService.showUxMessage(MsgType.Error, sLoadMsg, oGbThis);

  //   }
  //   else {
  //     sLoadMsg = "Selected record is open, data can be modified";
  //    // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
  //    oGbThis.oUxMsgService.showUxMessage(MsgType.Error, sLoadMsg, oGbThis);

  //   }
  // //  oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);
  //  // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Part', 'Part');
  // }


  validateForm(): string {
    const requiredFields = [
      { value: oGbThis.oDataEntity.repairReceiveHead?.Party?.Code, name: 'Party' },
      { value: oGbThis.oDataEntity.repairReceiveHead?.State?.Code, name: 'State' },

    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');


    // Validate at least one item exists
    const details = oGbThis.oDataEntity.repairReceiveDetail;
    const activeDetails = Array.isArray(details) ? details.filter(d => d.DataState.DBAction !== 3) : [];

    if (!Array.isArray(activeDetails) || activeDetails.length === 0) {
      messages += 'At least one detail entry is required';
      //if (!details || details.length === 0) {
      //messages += `Item (at least one), `;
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

        const paymentModeCode = oGbThis.oDataEntity.repairReceiveHead?.PaymentMode?.Code;

        if (
          paymentModeCode === '268435633' ||
          paymentModeCode === '168435634' ||
          paymentModeCode === '168435635' ||
          paymentModeCode === '168436108' ||
          paymentModeCode === '168435636'
        ) {
          const bankLedgerCode = oGbThis.oDataEntity.repairReceiveHead?.ChequeBankLedger?.Code;
          const chequeDateStr = oGbThis.oDataEntity.repairReceiveHead?.ChequeDate;
          const transactionNumber = oGbThis.oDataEntity.repairReceiveHead?.TransactionNumber;
          if (!bankLedgerCode || bankLedgerCode === '-1') {
            messages += 'Bank Ledger, ';
          }
          if (!chequeDateStr) {
            messages += 'Transaction Date, ';
          }
          if (!transactionNumber || transactionNumber.trim() === '') {
            messages += 'Transaction Number, ';
          }
        }
      });


    }

    // Rounding Amount negative limit check
    const roundingAmount = parseFloat(oGbThis.oDataEntity.ExtraAmount || '0');
    const totalAmount = oGbThis.totalAmount || 0;
    if (roundingAmount < 0 && Math.abs(roundingAmount) > totalAmount) {
      messages += `Rounding Amount exceeds total, `;
    }

    // 🔹 Validate PO Date (past, but within financial year)
    const rrDateStr = oGbThis.oDataEntity.repairReceiveHead?.RepairReceiveDate;
    if (rrDateStr) {
      const rrDate = new Date(rrDateStr);
      const today = new Date();
      const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1); // April 1

      if (rrDate > today) {
        messages += ` Date is in the future, `;
      }
      if (rrDate < fyStart) {
        messages += ` Date not within current financial year, `;
      }
    } else {
      messages += `Date, `;
    }
    messages = messages.replace(/,\s*$/, '');
    return messages ? `valid or required fields(${messages})` : '';
  }


  validateDetailRecord(): string {
    const record = oGbThis.oDetailEmptyRecord;
    const requiredFields = [

      { value: oGbThis.oDataEntity.repairReceiveHead?.Party?.Code, name: 'Party' },
      // { value: oGbThis.oDataEntity.repairReceiveHead?.State?.Code, name: 'State' },
      { value: record?.ItemMasterRowId?.Text, name: 'Item' },
      // { value: record?.Quantity, name: 'Quantity' },
      // { value: record?.Rate, name: 'Rate' }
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

  GoToRepairReceiveEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "repairReceiveEntry";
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
  // GoToRepairReceiveEntry(oEvent: any, sEntityRowId: any) {
  //   let sRoutePath: string = "repairReceiveEntry";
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

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.repairReceiveDetail);
    // oGbThis.calculateTotalsAndInvoiceNos();
    oGbThis.calculateTDSAmount();
    oGbThis.getTotalAmount();

  }

  processEnableDisableDataMatrix(sControlId: string): boolean {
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

  totalAmount: number = 0;
  grandTotalAmount: number = 0;


  calculateDetailAmounts() {

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage('error', Please select ${invalidField});
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

      return;
    }
    const detail = oGbThis.oDetailEmptyRecord;

    const qty = parseFloat(detail.Quantity) || 0;
    const rate = parseFloat(detail.Rate) || 0;
    const discountAmount = parseFloat(detail.Discount) || 0;

    const baseAmount = qty * rate;
    detail.Amount = baseAmount;
    const taxableAmount = baseAmount - discountAmount;
    // detail.TaxableAmount = taxableAmount;

    // Net amount calculation for percentage taxes

    const cgstPercent = parseFloat(detail.PerCGST) || 0;
    const sgstPercent = parseFloat(detail.PerSGST) || 0;
    const igstPercent = parseFloat(detail.PerIGST) || 0;
    const ugstPercent = parseFloat(detail.PerUGST) || 0;


    if (oGbThis.oDataEntity.repairReceiveHead.PartyState.Code == oGbThis.oDataEntity.repairReceiveHead.State.Code) {
      // Apply CGST + SGST, set IGST = 0
      detail.CGST = +(taxableAmount * cgstPercent / 100);
      detail.SGST = +(taxableAmount * sgstPercent / 100);
      detail.IGST = 0;
      detail.UGST = 0; // optional, based on your use case
    } else {
      // Apply IGST only, set CGST and SGST = 0
      detail.CGST = 0;
      detail.SGST = 0;
      detail.IGST = +(taxableAmount * igstPercent / 100);
      detail.UGST = 0; // optional
    }


    // Update detail object
    // detail.Amount = baseAmount;
    detail.GrandAmount = +(taxableAmount + detail.CGST + detail.SGST + detail.IGST + detail.UGST).toFixed(2);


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
    const existingIndex = oGbThis.oDataEntity.repairReceiveDetail.findIndex(
      (record) => record.RowId === detail.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...detail };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.repairReceiveDetail.length + 1;
      oGbThis.oDataEntity.repairReceiveDetail.push(newRecord);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      oGbThis.oDataEntity.repairReceiveDetail[existingIndex] = { ...detail };
    }

    oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'ItemMasterRowId', 'ItemMasterRowId');

    oGbThis.getTotalAmount();
  }

  calculateTDSAmount(): void {
    const head = oGbThis.oDataEntity.repairReceiveHead;
    const details = oGbThis.oDataEntity.repairReceiveDetail || [];
    const tdsOptionText = head.TDSNature?.Text || '';

    let tdsPercentMatch = tdsOptionText.match(/(\d+(\.\d+)?)%/);
    let tdsPercent = tdsPercentMatch ? parseFloat(tdsPercentMatch[1]) : 0;

    let totalTaxableAmount = 0;

    details.forEach(detail => {

      // FIX: Skip deleted items
      if (detail.DataState?.DBAction === 3) return;

      const qty = parseFloat(detail.Quantity) || 0;
      const rate = parseFloat(detail.Rate) || 0;
      const discount = parseFloat(detail.Discount) || 0;
      const base = qty * rate;
      const taxable = base - discount;

      totalTaxableAmount += taxable;
    });

    const tdsAmount = (totalTaxableAmount * tdsPercent) / 100;
    head.TotalTDS = +tdsAmount.toFixed(2);

    // 🔁 Recalculate totals after applying TDS
    // oGbThis.getTotalAmount();
  }

  getTotalAmount(): number {
    const head = oGbThis.oDataEntity?.repairReceiveHead;
    const details = oGbThis.oDataEntity?.repairReceiveDetail || [];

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
        return; // Skip deleted records
      }

      const qty = parseFloat(detail.Quantity) || 0;
      const rate = parseFloat(detail.Rate) || 0;
      const discountAmt = parseFloat(detail.Discount) || 0;
      const sgstAmt = parseFloat(detail.SGST) || 0;
      const cgstAmt = parseFloat(detail.CGST) || 0;
      const igstAmt = parseFloat(detail.IGST) || 0;
      const ugstAmt = parseFloat(detail.UGST) || 0;

      const base = qty * rate;
      const taxableAmt = base - discountAmt;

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
    const roundingAmount = parseFloat(oGbThis.oDataEntity?.repairReceiveHead.ExtraAmount ?? '0') || 0;

    oGbThis.grandTotalAmount = totalAmount - totalDiscount + totalCGST + totalSGST + totalIGST + totalUGST - totalTDS + roundingAmount;
    //oGbThis.grandTotalAmount = +totalAmount.toFixed(2) - totalDiscount + totalCGST + totalSGST + totalIGST + totalUGST- totalTDS;

    if (typeof oGbThis.grandTotalAmount === 'number') {
      head.FinalGrandAmount = +oGbThis.grandTotalAmount.toFixed(2);
    } else {
      console.error("grandTotalAmount is not a number", oGbThis.grandTotalAmount);
      head.FinalGrandAmount = 0;
    }

    oGbThis.totalAmount = totalAmount;

    return oGbThis.grandTotalAmount;
  }



  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.repairReceiveHead?.IsDisable);
    //console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }



  onModeChange(selectedCode: string) {
    // keep your old logic
    this.onApplistDropchange('BILL_RECEIPT_TYPES');
    // check text of selected mode
    const selectedMode = this.oAppDataLists.BILL_RECEIPT_TYPES.find(
      (x: any) => x.Code === selectedCode
    )?.Text;
    if (selectedMode === 'Cash') {
      // Clear cheque-related fields
      //this.oDataEntity.billReceiptHead.ChequeBankLedger = { Text: '' };
      this.oDataEntity.repairReceiveHead.ChequeBankLedger.Text = '';
      this.oDataEntity.repairReceiveHead.ChequeDate = null;
      this.oDataEntity.repairReceiveHead.TransactionNumber = '';

    }
    if (selectedCode !== '268435633') {
      this.oDataEntity.repairReceiveHead.ChequeDate = null;
    }

  }

  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {

    let lRetValue: boolean = false;
    const receiptTypeText = oGbThis.oDataEntity?.repairReceiveHead?.PaymentMode?.Text;
    // const isCashOrCredit = receiptTypeText === 'Cash' || receiptTypeText === 'Credit';
    const isCashOrCredit = receiptTypeText?.trim().toLowerCase() === 'cash' || receiptTypeText?.trim().toLowerCase() === 'credit';
    if (isCashOrCredit) {
      switch (sControlId) {
        case 'ChequeBankLedger':
        case 'ChequeDate':
        case 'TransactionNumber':
        case 'ChequeNumber':
        case 'POSId':
          lRetValue = true;
          break;
        default:
          lRetValue = false;
          break;
      }
    }
    // ✅ Only for Bank Ledger Combo
    if (sControlId === 'ChequeBankLedger') {
      oGbThis.oComboDialogService.enableOrDisableComboInputs(
        'ChequeBankLedger',
        !lRetValue   // true = enable , false = disable
      );
    }
    return lRetValue;
  }

  onApproveReject(status: 'Approved' | 'Rejected'): void {
    // store previous value
    this.previousIsFinal = this.oDataEntity.repairReceiveHead.IsFinal ?? 0;

    // mark final ONLY on button click
    this.oDataEntity.repairReceiveHead.IsFinal = 1;

    // call save
    this.SaveEntity(null, status);
  }
  private revertIsFinal(): void {
    this.oDataEntity.repairReceiveHead.Status.Code = 999539150;
    this.oDataEntity.repairReceiveHead.Status.Text = 'Initiated';
    this.oDataEntity.repairReceiveHead.IsFinal = this.previousIsFinal;
  }

  setupPoEnableDisableDataMatrix(): void {
    oGbSalesContractEnableDisableMatrix = {
      /* Add Item Button */
      "AddItemButton": new EnableDisableEntry(
        ControlType.Html,
        "(!oGbThis.isEditMode && !!oGbThis.oDataEntity?.repairReceiveHead?.AssetRepairNo?.Text) ? true : false"
      ),
      /* PO Number */
      "AssetRepairNo": new EnableDisableEntry(
        ControlType.TelrikJqCombo,
        "(oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.repairReceiveDetail).length > 0) ? true : false"
      ),
      /* Delete icon */
      "delete": new EnableDisableEntry(
        ControlType.Html,
        "(!!oGbThis.oDataEntity?.repairReceiveHead?.AssetRepairNo?.Text) ? true : false"
      ),
      /* Header fields disabled when PO selected */
      "Party": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.repairReceiveHead?.AssetRepairNo?.Text) ? true : false"),
      /* Edit */
      "edit": new EnableDisableEntry(
        ControlType.Html,
        "(!!oGbThis.oDataEntity?.repairReceiveHead?.AssetRepairNo?.Text) ? true : false"
      )
    };
  }

  processPoEnableDisableDataMatrix1(sControlId: string): boolean {

    let lRetValue: boolean = false;
    let oSpecification: EnableDisableEntry =
      oGbThis.oGbSalesContractEnableDisableMatrix[sControlId];
    let lTelrikEnableState: boolean = null;

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);

      // Telerik controls need reverse enable/disable
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        lTelrikEnableState = lRetValue ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          sControlId,
          lTelrikEnableState
        );
      }
    }

    return lRetValue;
  }

  processPoEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    const oSpecification = oGbThis.oGbSalesContractEnableDisableMatrix[sControlId];
    const isPoSelected = !!oGbThis.oDataEntity?.repairReceiveHead?.AssetRepairNo?.Text;
    // const hasDetails = oGbThis.oDataEntity?.grnDetails?.length > 0; // check if details exist
    let oGrndetail: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.repairReceiveDetail)
    //  if(oGrndetail.length>0){
    //   const isnondeletedrec =true;

    //  }
    //  else{
    //   const isnondeletedrec =false;

    //  }
    const hasDetails = oGrndetail.length > 0;
    const isnondeletedrec = hasDetails;
    switch (sControlId) {
      // case 'AddItemButton':
      //   // Always enable button in edit mode, else disable if PO is selected
      //   lRetValue = !oGbThis.isEditMode && isPoSelected;
      //   break;

      case 'AddItemButton':
        // Always enable while editing a detail record
        if (oGbThis.oDetailEmptyRecord?.RowId > 0) {
          lRetValue = false;
        } else {
          lRetValue = !oGbThis.isEditMode && isPoSelected;
        }
        break;

      case 'AssetRepairNo':
        lRetValue = hasDetails;
        break;
      case 'delete':
        // Disable delete icon when PO is selected
        lRetValue = isPoSelected;
        break;
      case 'Party':
        lRetValue = isPoSelected;
        break;
      case 'Quantity':
        lRetValue = isPoSelected;
        break;

      case 'edit':
        lRetValue = isPoSelected;
        break;
      default:
        lRetValue = false; // Default to enabled
        break;
    }
    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        const enableState = lRetValue ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, enableState);
      }
    }
    return lRetValue;
  }

  oGbSalesContractEnableDisableMatrix = {
    //   "PoNumber": new EnableDisableEntry(
    //     ControlType.TelrikJqCombo,
    //     "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text"
    // ),

    // "PoNumber": new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oDataEntity.grnDetails?.length > 0)"
    // ),
    "AssetRepairNo": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.repairReceiveHead.AssetRepairNo?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.repairReceiveDetail).length) >0"
    ),

    "Party": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.repairReceiveHead.AssetRepairNo?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.repairReceiveDetail).length) >0"
    ),



    // "StockDetailsItem": new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oDataEntity.grnDetails?.length > 0)"
    // ),
    // "CostCenter": new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oDataEntity.grnDetails?.length > 0)"
    // ),
    "ItemMasterRowId": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.repairReceiveHead.AssetRepairNo?.Text  "
    ),


  };



  // calculateTotalAmounts(): void {

  //   let totalAmount = 0;
  //   let totalDiscount = 0;
  //   let grandAmount = 0;

  //   this.oDataEntity.repairReceiveDetail.forEach((detail: any) => {

  //     if (detail.DataState?.DBAction === 3) {
  //       return;
  //     }

  //     const qty = Number(detail.Quantity) || 0;
  //     const rate = Number(detail.Rate) || 0;
  //     const discount = Number(detail.Discount) || 0;

  //     // Recalculate row
  //     detail.Amount = qty * rate;
  //     detail.GrandAmount = detail.Amount - discount;

  //     // Totals
  //     totalAmount += detail.Amount;
  //     totalDiscount += discount;
  //     grandAmount += detail.GrandAmount;
  //   });

  //   // Update Expense Details
  //   this.oDataEntity.repairReceiveHead.TotalAmount = totalAmount;
  //   this.oDataEntity.repairReceiveHead.TotalDiscount = totalDiscount;
  //   this.oDataEntity.repairReceiveHead.GrandAmount = grandAmount;

  //   // Calculate Final Grand Amount
  //   this.getTotalAmount();
  // }

  calculateTotalAmounts(): void {

    let totalAmount = 0;
    let totalTaxable = 0;
    let totalDiscount = 0;
    let grandAmount = 0;

    this.oDataEntity.repairReceiveDetail.forEach((detail: any) => {

      if (detail.DataState?.DBAction === 3) {
        return;
      }

      const qty = Number(detail.Quantity) || 0;
      const rate = Number(detail.Rate) || 0;
      const discount = Number(detail.Discount) || 0;
      const taxable = Number(detail.TaxableAmount) || 0;

      detail.Amount = qty * rate;
      detail.GrandAmount = detail.Amount + taxable - discount;

      totalAmount += detail.Amount;
      totalTaxable += taxable;
      totalDiscount += discount;
      grandAmount += detail.GrandAmount;
    });

    this.oDataEntity.repairReceiveHead.TotalAmount = totalAmount;
    this.oDataEntity.repairReceiveHead.TotalTaxable = totalTaxable;
    this.oDataEntity.repairReceiveHead.TotalDiscount = totalDiscount;
    this.oDataEntity.repairReceiveHead.FinalGrandAmount = grandAmount;
  }
  calculateGridAmounts(detail: any): void {
    const qty = Number(detail.Quantity) || 0;
    const rate = Number(detail.Rate) || 0;
    const discount = Number(detail.Discount) || 0;
    const taxableAmount = Number(detail.TaxableAmount) || 0;

    detail.Amount = qty * rate;
    detail.GrandAmount = detail.Amount + taxableAmount - discount;

    this.calculateTotalAmounts();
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
      const attachmentId = oGbThis.oDataEntity?.repairReceiveHead?.Attachmentid;
      const UploadCount = oGbThis.oDataEntity?.repairReceiveHead?.UploadImgCount;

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
      oGbThis.oDataEntity.repairReceiveHead.UploadImgCount = oGbThis.oDataEntity.repairReceiveHead.UploadImgCount + 1;
      // ===============================
      // ✅ Attachment Detail Entry
      // ===============================
      // const attachmentRecord = JSON.parse(this.sAttachmentDetailEmpty);

      oGbThis.AttachmentDetailEmptyRecord.Attachmentid = oGbThis.oDataEntity?.repairReceiveHead.Attachmentid;
      oGbThis.AttachmentDetailEmptyRecord.ImageName = `${attachmentId}_${UploadCount}`;
      oGbThis.AttachmentDetailEmptyRecord.ImageExtension = lastExtension;
      // oGbThis.AttachmentDetailEmptyRecord.LinkedDate = new Date();
      oGbThis.AttachmentDetailEmptyRecord.ParentRowId = -1;
      oGbThis.AttachmentDetailEmptyRecord.DataState.DBAction = 0; // INSERT

      oGbThis.oDataEntity.repairReceiveAttachment.push(oGbThis.AttachmentDetailEmptyRecord);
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
          // .openInfoDialog('Save', 'Save Status', result.message, ['ok'])

          .openInfoDialog(
            'Save',
            'Save Status',
            'Document uploaded successfully.',
            ['ok']
          )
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
      index, oGbThis.oDataEntity.repairReceiveAttachment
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




