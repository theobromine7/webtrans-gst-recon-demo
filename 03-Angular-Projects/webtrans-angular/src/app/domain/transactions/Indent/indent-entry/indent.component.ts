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
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType, ObjectDateTime } from 'src/app/framework/core/core-models';


let sGbComponentId = 'LGT_INDENT';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbIndentEnableDisableDataMatrix: any = {};
let ManageIndentEntityState: any = {};
let ManageIndentTypeState: any = {};
let ManageIndentGcDataActions: any = {};
let ManageIndentSummary: any = {};
let ManageIndentClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-indent',
  templateUrl: './indent.component.html',
  styleUrls: ['./indent.component.css']
})
export class IndentComponent implements OnInit {
  @ViewChildren('Consignor,Consignee,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch,Part,VehicleNo,VehicleType,Bparty,BStation,PODStation,FromLoc,ToLoc', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sDebugInfo: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;

  lDirectPrintNewIndent: boolean = true;
  oDataEntity: any = { IndentDetails: [] };
  isshowaccept: boolean = false;
  isReject: boolean = false;
  DetailEmptyRecord: any = {};
  oIndentDetailEmptyRecord: any = {};
  sIndentDetailEmptyRecord: string = '';
  oLRChargesEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsIndentTypeDisabled: boolean = false;
  oIndentDetailsList: any[] = [{}];
  itemDetailsForm: any = {};
  TotalWeight: number = 0;
  TotalQty: number = 0;
  TotalPlannedCBM: number = 0;
  TenderLoadRowId: String;
  TenderShipmentNumber: String;
  LrId: String;
  GcId: String;
  OperationalStatus: String;
  isSubmitting: boolean = false;
  totalInvoiceAmount: number = 0;
  invoiceNos = [];
  isEditMode = true;
  Currentdatetime: string = '';
  totalChargesAmount: number = 0;
  disableBillingParty = false;
  _selectedType: 'consignor' | 'consignee' | '' = '';
  selectedConsignorCustType: any = '';
  selectedConsigneeCustType: any = '';

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService

  ) { }
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    console.log('locsess', oGbThis.oLogisticSessionData);
    if (sGbEntityRowId === '-1') {
      oGbThis.isEditMode = false;
    }
    oGbThis.getEntryPageData();
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "AllConrForGodownBranchwise,ADDRESS_COMPARE,ActWt_cond_chk,Arco_STAX_cond,AutoWeight,BII_RECEIPTDATELOCK,CFT_BASE_FT_OR_INCH,COD_Amount,Chargedwt_cond_chk,Chk_Party_CreditPeriod,Clear_lr_Party_flds,Cntr_toBranch,ContractRateCompare,DelAtDisabled,FOV_Branch,FOV_value,GCPayableCond,GC_payable_by_Cond,GcPayableByEnable,IS_DATA_ACCESS_APPL,InvValue_cond_chk,Inv_No_cmp,Inv_Value_cmp,IsRouteComp,Jumping_Lr,LRChargesAmount,LR_INVNO_LENGTH,LR_INVNo_Duplicate,LR_InvNo_Val,LR_SP,LrUpdate,MAX_ITEM_IN_LR,MAX_SEARCH_PAGE_ROWS,MENUXML,Manually_Del_At,ODASALESCONTRACTKMWISE,ODC_BRANCH,PAIDLRSERTAXFORBATCO,PARTYWISE,PartyContractUnit,PreventDoublePrint,ReverseCollDel,SERIES_LENGTH,SaleCntrODA,ScheduledDateLog,Service_tax,TBBHide_cond_chk,Tolerance,Tolerance_Enable,UPDATE_LR_SP,consgmt_contract_unitwise,default_contract_chrge,hideTBBrateFromLR,lr_CFT_default_value,lr_cc_attach,lr_fov_Self_value,lr_fov_Transporter_value,lr_self,removepostback,sale_freight_0_applicable,shedule_date_masterwise,JWF-LR-SAVE-QUEUE,JWF-LR-PAGE-TYPE,JWF-LRDTLS-CUSTOM-ITEMDESC,JWF-LRDTLS-CUSTOM-ONKAR,JWF-LRDTLS-CUSTOM-CHIRAG,JWF-MANUAL-PINCODE,GST_EFFECTIVE_DATE,E_WAY_BILL_SAME_STATE,E_WAY_BILL,JWF-SHOW-PARKED-VEHICLES,JWF-CANCEL-GC-ENTRY-ENABLED,MALL,MODERN TRADE,CHECKEWAYBINNNO,JWF_COMPARE_EWAYBILL_GST,JWF_LR_GENERATE_EWAYBILLNO",
      "AppListRefNames": "INDENT_TYPE,MOVEMENT_TYPE,TARRIF_TYPE,DELIVERY_TYPE,TRANSPORT_MODE,BILL_RECEIPT_TYPES,GC_PAYABLE_BY,PACKAGING_TYPES,LR_TYPES,LR_PAYMENT_TYPES,LR_STATE,COLLECTION_TYPE,INDENT_MODE,ETA_REASON,REASON_TYPE,VEHICLE_TYPES,LR_OPS_STATUS,TAX_PAYING_PARTY",
      "EntityRowId": sGbEntityRowId
    }
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      if (sGbEntityRowId != '-1') {
        if (oGbThis.oDataEntity.indentHead.OperationalStatus.Text === 'Initiated' || oGbThis.oDataEntity.indentHead.OperationalStatus.Text === 'Rejected') {
          oGbThis.isshowaccept = true;
          oGbThis.isReject = true;
        }
        else if (oGbThis.oDataEntity.indentHead.OperationalStatus.Text === 'Cancelled' || oGbThis.oDataEntity.indentHead.OperationalStatus.Text === 'Accepted') {
          oGbThis.isshowaccept = false;
          oGbThis.isReject = false;
        }
      }

      oGbThis.oIndentDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sIndentDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oLRChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ChargesEmptyRecord"]);

      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log("DetailEmptyRecord", oGbThis.oIndentDetailEmptyRecord);
      console.log('oLRChargesEmptyRecord', oGbThis.oLRChargesEmptyRecord);


      if (sGbEntityRowId == '-1') {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.indentHead);
        oGbThis.oDataEntity.indentHead.CreationDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.CreationDate);
        oGbThis.oDataEntity.indentHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.EntryDate);
        oGbThis.oDataEntity.indentHead.CargoReadyDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.CargoReadyDate);
        oGbThis.oDataEntity.indentHead.ExpectedCollectionDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.ExpectedCollectionDate);
        oGbThis.oDataEntity.indentHead.ReportingDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.ReportingDate);
        oGbThis.oDataEntity.indentHead.CrtuserIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.indentHead.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.indentHead.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.indentHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.indentHead.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.indentHead.FromBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.indentHead.FromBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.indentHead.CurrentBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.indentHead.CurrentBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.indentHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;

        const defaultOptionnormal = oGbThis.oAppDataLists.LR_TYPES.find(option => option.Text === 'FTL');
        if (defaultOptionnormal) {
          oGbThis.oDataEntity.indentHead.LrType.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.indentHead.LrType.Text = defaultOptionnormal.Text;
        }
        // const defaultOption = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(option => option.Text === 'TBB');
        // if (defaultOption) {
        //   oGbThis.oDataEntity.indentHead.PaymentType.Code = defaultOption.Code;
        //   oGbThis.oDataEntity.indentHead.PaymentType.Text = defaultOption.Text;
        // }
        const defaultOptionstatus = oGbThis.oAppDataLists.LR_OPS_STATUS.find(option => option.Text === 'Indent Initiated');
        if (defaultOptionstatus) {
          oGbThis.oDataEntity.indentHead.OperationalStatus.Code = defaultOptionstatus.Code;
          oGbThis.oDataEntity.indentHead.OperationalStatus.Text = defaultOptionstatus.Text;
        }
        const defaultOptiontarrifType = oGbThis.oAppDataLists.TARRIF_TYPE.find(option => option.Text === 'Standard');
        if (defaultOptiontarrifType) {
          oGbThis.oDataEntity.indentHead.TarrifType.Code = defaultOptiontarrifType.Code;
          oGbThis.oDataEntity.indentHead.TarrifType.Text = defaultOptiontarrifType.Text;
        }
        const defaultOptionserviceType = oGbThis.oAppDataLists.LR_TYPES.find(option => option.Text === 'NORMAL');
        if (defaultOptionserviceType) {
          oGbThis.oDataEntity.indentHead.LrType.Code = defaultOptionserviceType.Code;
          oGbThis.oDataEntity.indentHead.LrType.Text = defaultOptionserviceType.Text;
        }
        const defaultDeliveryType = oGbThis.oAppDataLists.DELIVERY_TYPE.find(option => option.Text === 'Godown Delivery');
        if (defaultDeliveryType) {
          oGbThis.oDataEntity.indentHead.DeliveryType.Code = defaultDeliveryType.Code;
          oGbThis.oDataEntity.indentHead.DeliveryType.Text = defaultDeliveryType.Text;
        }
        const defaultCollectionType = oGbThis.oAppDataLists.COLLECTION_TYPE.find(option => option.Text === 'Local Collection');
        if (defaultCollectionType) {
          oGbThis.oDataEntity.indentHead.CollectionType.Code = defaultCollectionType.Code;
          oGbThis.oDataEntity.indentHead.CollectionType.Text = defaultCollectionType.Text;
        }
        const defaultTransportType = oGbThis.oAppDataLists.TRANSPORT_MODE.find(option => option.Text === 'Surface');
        if (defaultTransportType) {
          oGbThis.oDataEntity.indentHead.TransportMode.Code = defaultTransportType.Code;
          oGbThis.oDataEntity.indentHead.TransportMode.Text = defaultTransportType.Text;
        }

      }
      else {
        oGbThis.oDataEntity.indentHead.UpduserIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.indentHead.updatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.indentHead.updatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.indentHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.UpdatedDate);
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.indentHead)
      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);



    });

    oGbThis.calculateTotalsAndInvoiceNos();

  }
  getStatusText(code: string): string {
    const status = oGbThis.oAppDataLists.LR_OPS_STATUS.find(option => option.Code === code);
    return status ? status.Text : 'Unknown Status';
  }
  /* 
     *** Section 2 - All combo and dialogs on page to be setup  ***     
   */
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
  onOpencancleModel() {
    const display = `Are you sure you want to Cancel Indent Id: ${oGbThis.oDataEntity.indentHead.LrId} ?.`
    ManageMsgPanel.showScreenMessage(MsgType.Warning, display, 'CancelIndent');
  }

  onClickAddItems(): void {
    // 1. Validate the detail fields first.
    const invalidField = oGbThis.ValidationsForDetails();

    if (invalidField) {
      oGbThis.isSubmitting = false;

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'detail'
      );

      return;
    }

    // 2. Safely verify the entity and initialize IndentDetails.
    if (!oGbThis.oDataEntity) {
      console.error('Cannot add indent detail: oDataEntity is null.');

      oGbThis.isSubmitting = false;

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unable to add the detail because the indent record is not initialized. Please reopen the record and try again.',
        'detail'
      );

      return;
    }

    if (!Array.isArray(oGbThis.oDataEntity.IndentDetails)) {
      console.warn(
        'IndentDetails was null or was not an array. Initializing it.',
        oGbThis.oDataEntity.IndentDetails
      );

      oGbThis.oDataEntity.IndentDetails = [];
    }

    // 3. Verify the detail template before using it.
    if (
      !oGbThis.oIndentDetailEmptyRecord ||
      typeof oGbThis.oIndentDetailEmptyRecord !== 'object'
    ) {
      console.error('Indent detail template is not initialized.');

      oGbThis.isSubmitting = false;

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unable to add the detail because the detail form is not initialized. Please reopen the detail form and try again.',
        'detail'
      );

      return;
    }

    const details = oGbThis.oDataEntity.IndentDetails;
    const template = oGbThis.oIndentDetailEmptyRecord;

    // 4. Find the existing detail, if any.
    const existingIndex = details.findIndex(
      (record: any) =>
        record &&
        record.RowId === template.RowId
    );

    if (existingIndex === -1) {
      // Add a new detail.
      const newRecord = { ...template };

      // Assign a RowId only when the template does not already have one.
      if (
        newRecord.RowId === null ||
        newRecord.RowId === undefined ||
        newRecord.RowId === ''
      ) {
        const numericRowIds = details
          .map((record: any) => Number(record?.RowId))
          .filter((rowId: number) =>
            Number.isFinite(rowId) && rowId > 0
          );

        newRecord.RowId =
          numericRowIds.length > 0
            ? Math.max(...numericRowIds) + 1
            : 1;
      }

      console.log('New indent detail:', newRecord);

      details.push(newRecord);

      console.log('Updated IndentDetails:', details);
    } else {
      // Update the existing detail.
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(template);

      details[existingIndex] = { ...template };

      console.log(
        'Updated indent detail:',
        details[existingIndex]
      );
    }

    // 5. Recalculate totals using the updated detail list.
    oGbThis.calculateTotalsAndInvoiceNos();

    // 6. Reset the detail form for the next entry.
    try {
      oGbThis.oIndentDetailEmptyRecord = JSON.parse(
        oGbThis.sIndentDetailEmptyRecord
      );
    } catch (error) {
      console.error('Failed to reset the indent detail form:', error);

      oGbThis.isSubmitting = false;

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'The detail was processed, but the detail form could not be reset. Please refresh the form before adding another detail.',
        'detail'
      );

      return;
    }

    // 7. Close the modal if its dismiss button exists.
    const modalCloseButton = document.querySelector(
      '[data-bs-dismiss="modal"]'
    ) as HTMLButtonElement | null;

    if (modalCloseButton) {
      modalCloseButton.click();
    }
  }

  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.IndentDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oIndentDetailEmptyRecord = { ...recordToEdit };
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oIndentDetailEmptyRecord, 'Part', 'Part');
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oIndentDetailEmptyRecord)) {
        sLoadMsg = "Please enter part details";
        //ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);

      }
      else {
        sLoadMsg = "Selected record is open, data can be modified ";
        // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);

      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }
  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oIndentDetailEmptyRecord)) {
      sLoadMsg = "Please enter part details";
      //ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);

    }
    oGbThis.oIndentDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oIndentDetailEmptyRecord, 'Part', 'Part');
  }
  calculateTotalsAndInvoiceNos() {

    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oDataEntity.indentHead = oGbThis.oDataEntity.indentHead || {};
    oGbThis.oDataEntity.IndentDetails = oGbThis.oDataEntity.IndentDetails || [];
    // Initialize totals to 0
    oGbThis.TotalPlannedCBM = 0;
    oGbThis.TotalQty = 0;
    oGbThis.TotalWeight = 0;
    oGbThis.totalInvoiceAmount = 0;

    // Initialize InvoiceNo tracking
    oGbThis.invoiceNosSet = new Set();


    if (Array.isArray(oGbThis.oDataEntity.IndentDetails)) {
      oGbThis.oDataEntity.IndentDetails.forEach((record) => {
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
          console.log('Skipping deleted record:', record);
          return;
        }
        console.log('Processing record:', record);
        oGbThis.TotalPlannedCBM += parseFloat(record.PlannedCBM || 0);
        oGbThis.TotalQty += parseFloat(record.ItemQty || 0);
        oGbThis.TotalWeight += parseFloat(record.ItemActualWeight || 0);
        oGbThis.totalInvoiceAmount += parseFloat(record.InvoiceAmount || 0);

        if (record.InvoiceNo) {
          oGbThis.invoiceNosSet.add(record.InvoiceNo);
        }
      });
    } else {
      console.error('oGbThis.oDataEntity.IndentDetails is not an array:', oGbThis.oDataEntity.IndentDetails);
    }

    // Convert Set to Array and create comma-separated InvoiceNos
    oGbThis.invoiceNos = Array.from(oGbThis.invoiceNosSet);
    const commaSeparatedInvoiceNos = oGbThis.invoiceNos.join(', ');


    oGbThis.oDataEntity.indentHead.TotalPlannedCBM = oGbThis.TotalPlannedCBM;
    oGbThis.oDataEntity.indentHead.TotalQty = oGbThis.TotalQty;
    oGbThis.oDataEntity.indentHead.TotalWeight = oGbThis.TotalWeight;
    oGbThis.oDataEntity.indentHead.InvoiceValue = oGbThis.totalInvoiceAmount;
    oGbThis.oDataEntity.indentHead.InvoiceNumber = commaSeparatedInvoiceNos;

    // Log results for debugging
    console.log('Calculated Totals:', {
      TotalPlannedCBM: oGbThis.oDataEntity.indentHead.TotalPlannedCBM,
      TotalQty: oGbThis.oDataEntity.indentHead.TotalQty,
      TotalWeight: oGbThis.oDataEntity.indentHead.TotalWeight,
      InvoiceValue: oGbThis.oDataEntity.indentHead.InvoiceValue,
      InvoiceNumber: oGbThis.oDataEntity.indentHead.InvoiceNumber,
    });
  }
  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.IndentDetails);
    oGbThis.calculateTotalsAndInvoiceNos();
  }
  calculateTotalAmount(): void {
    if (oGbThis.oDataEntity?.lrCharges?.length) {
      oGbThis.oDataEntity.indentHead.GrandTotal = oGbThis.oDataEntity.lrCharges
        .reduce((sum, charge) => sum + (charge.Amount || 0), 0);
    }
    // oGbThis.calculateBalanceAmount();
  }

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';
    const isEditMode = oGbThis.oDataEntity.indentHead.RowId > -1;
    const isNewMode = oGbThis.oDataEntity.indentHead.RowId == -1;
    if (!oGbThis.oDataEntity.indentHead.IsLrEntryEditable) {
      //if (oGbThis.isAdmin){
      lRetValue = true;
      // }
      // else{
      //   lRetValue=false;
      // }
    } else {
      switch (sControlId) {
        case 'ExpectedCollectionDate':
          lRetValue = sGbEntityRowId != '-1'
          break;
        case 'charges':
          lRetValue = !oGbThis.isAdmin;  // Disable if not Admin
          break;
        case 'CancelCN':
          if (!oGbThis.oDataEntity.indentHead.LrId) {
            lRetValue = true
          }
          break;
        case 'lrid':
          if ((sGbEntityRowId != '-1' && !sGbEntityRowId) || !oGbThis.oDataEntity.indentHead.IsManualCN) {
            lRetValue = true;
          }
          break;
        case 'IsManualCN':
          if ((sGbEntityRowId != '-1' && !sGbEntityRowId)) {
            lRetValue = true
          }
          break;
        default:
      }
    }
    return lRetValue;
  }

  onChangeCharges(oIndentCharge: any) {
    console.log('charges', oIndentCharge)
    if (oIndentCharge.RowId > 0) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oIndentCharge);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(oIndentCharge);
    }
  }
  /* 
     *** Section 2 - All combo and dialogs on page to be setup  ***     
   */
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.indentHead)) {
      sLoadMsg = "Please enter data to create new entry";
    } else if (oGbThis.oDataEntity.indentHead.IsDisableModify) {
      sLoadMsg = "Selected Indent entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Indent entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerBusinessUnit':
        oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.indentHead.Location.Code;
        break;
      case 'SelectCustomerLocation':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.indentHead.Customer.Code;
        console.log("Customer")
        break;
      case 'selectparty_consignee':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.indentHead.Customer.Code;
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nLoggedInBusAccRowId'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        break;
      case 'selectparty_consignor':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.indentHead.Customer.Code;
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nLoggedInBusAccRowId'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        break;
      case 'SelectBranchForIndent':
        break;
      case 'SelectToBranchForIndent':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
      case 'select_Billing_station':
        break;
      case 'select_POD_station':
        break;
    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'selectparty_customer':
        oGbThis.oDataEntity.indentHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.Customer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.indentHead.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.Consignor.Text = aSelectedRecords[0].Text;
        const consignor = aSelectedRecords[0];
        oGbThis.handleConsignorSelection(consignor);
        //oGbThis.setBillingTypeByConsignor(aSelectedRecords);
        //oGbThis.syncBillingPartyOnSelection(aSelectedRecords, 'consignor');
        oGbThis.oDataEntity.indentHead.CollectionAddress.Text = aSelectedRecords[0].AddressText;
        oGbThis.oDataEntity.indentHead.CollectionAddress.Code = aSelectedRecords[0].AddressCode;

        oGbThis.oDataEntity.indentHead.CollectionArea.Code = aSelectedRecords[0].AreaCode;
        oGbThis.oDataEntity.indentHead.CollectionArea.Text = aSelectedRecords[0].AreaText;

        oGbThis.oDataEntity.indentHead.ConsignorGstNo = aSelectedRecords[0].BillingPartyGstNo;
        oGbThis.oDataEntity.indentHead.ConsignorMobile = aSelectedRecords[0].PhoneNo;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead,
          'CollectionArea',
          'FromLoc',
        );

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.indentHead.FromBranch);
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'FromBranch', 'FromBranch');
        sComboTargetId = 'Consignor';
        break;




      case 'selectparty_consignee':
        oGbThis.oDataEntity.indentHead.Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.Consignee.Text = aSelectedRecords[0].Text;
        const consignee = aSelectedRecords[0];
        oGbThis.handleConsigneeSelection(consignee);
        // // oGbThis.setBillingTypeByConsignee(aSelectedRecords);
        // // oGbThis.syncBillingPartyOnSelection(aSelectedRecords, 'consignee');
        // oGbThis.oDataEntity.indentHead.DeliveryAddress.Text = aSelectedRecords[0].AddressText;
        // oGbThis.oDataEntity.indentHead.DeliveryAddress.Code = aSelectedRecords[0].AddressCode;
        // //oGbThis.oDataEntity.indentHead.DeliveryArea.Text = aSelectedRecords[0].AreaText;
        // //oGbThis.oDataEntity.indentHead.DeliveryArea.Code = aSelectedRecords[0].AreaCode;
        // oGbThis.oDataEntity.indentHead.ToBranch.Code = aSelectedRecords[0].Branch_code;
        // oGbThis.oDataEntity.indentHead.ToBranch.Text = aSelectedRecords[0].Branch_Text;
        // sShowInDebug = JSON.stringify(oGbThis.oDataEntity.indentHead.ToBranch);
        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'ToBranch', 'ToBranch');

        oGbThis.oDataEntity.indentHead.ToBranch.Code = aSelectedRecords[0].Branch_code;
        oGbThis.oDataEntity.indentHead.ToBranch.Text = aSelectedRecords[0].Branch_Text;

        oGbThis.oDataEntity.indentHead.DeliveryAddress.Code = aSelectedRecords[0].AddressCode;
        oGbThis.oDataEntity.indentHead.DeliveryAddress.Text = aSelectedRecords[0].AddressText;

        oGbThis.oDataEntity.indentHead.DeliveryArea.Code = aSelectedRecords[0].AreaCode;
        oGbThis.oDataEntity.indentHead.DeliveryArea.Text = aSelectedRecords[0].AreaText;

        oGbThis.oDataEntity.indentHead.ConsigneeGstNo = aSelectedRecords[0].BillingPartyGstNo;
        oGbThis.oDataEntity.indentHead.ConsigneeMobile = aSelectedRecords[0].PhoneNo;

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.indentHead, 'DeliveryArea', 'ToLoc',
        );


        sComboTargetId = 'Consignee';
        break;
      case 'SelectBranchForIndent':
        oGbThis.oDataEntity.indentHead.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForIndent':
        oGbThis.oDataEntity.indentHead.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectSupplierParts':
        oGbThis.oIndentDetailEmptyRecord.Part.Code = aSelectedRecords[0].Code;
        oGbThis.oIndentDetailEmptyRecord.Part.Text = aSelectedRecords[0].Text;
        oGbThis.oIndentDetailEmptyRecord.PartNo = aSelectedRecords[0].Text;
        oGbThis.oIndentDetailEmptyRecord.ItemDescription = aSelectedRecords[0].part_discription;
        sComboTargetId = 'Part';
        break;
      case 'SelectVehicleRtoNumberForIndent':
        oGbThis.oDataEntity.indentHead.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.VehicleNo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleNo';
        break;
      case 'SelectVehicleType':
        oGbThis.oDataEntity.indentHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.indentHead.VehicleType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleType';
        break;
      case 'select_Billing_party':
        oGbThis.oDataEntity.indentHead.BillingParty = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'Bparty';
        break;
      case 'select_Billing_station':
        oGbThis.oDataEntity.indentHead.BillingStationBranch = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'BStation';
        break;
      case 'select_POD_station':
        oGbThis.oDataEntity.indentHead.pod_station = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'PODStation';
        break;
      case 'SelectFromLocation':
        oGbThis.oDataEntity.indentHead.CollectionArea = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'FromLoc';
        break;
      case 'SelectToLocation':
        oGbThis.oDataEntity.indentHead.DeliveryArea = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'ToLoc';
        break;
      default:

    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'selectparty_customer':
        oGbThis.oDataEntity.indentHead.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.indentHead.Consignor = oEmptyFk;
        oGbThis.oDataEntity.indentHead.FromBranch = oEmptyFk;
        oGbThis.oDataEntity.indentHead.CollectionAddress = oEmptyFk;
        oGbThis.oDataEntity.indentHead.CollectionArea = oEmptyFk;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'FromBranch', 'FromBranch');
        sFieldName = 'Consignor';
        break;
      case 'selectparty_consignee':
        oGbThis.oDataEntity.indentHead.Consignee = oEmptyFk;
        oGbThis.oDataEntity.indentHead.ToBranch = oEmptyFk;
        oGbThis.oDataEntity.indentHead.DeliveryAddress = '';
        oGbThis.oDataEntity.indentHead.DeliveryArea = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'ToBranch', 'ToBranch');
        sFieldName = 'Consignee';
        break;
      case 'SelectSupplierParts':
        oGbThis.oIndentDetailEmptyRecord.Part = oEmptyFk;
        oGbThis.oIndentDetailEmptyRecord.PartNo = '';
        oGbThis.oIndentDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'Part';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }
  processIndentEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false
    if (!oGbThis.oDataEntity.indentHead.IsLrEntryEditable) {
      lRetValue = true;
    } else {
      switch (sControlId) {
        case 'Bparty': {
          const payable = (oGbThis.oDataEntity.indentHead.PayableBy?.Text || '').trim();
          const billingPartyCode = (oGbThis.oDataEntity.indentHead.BillingParty?.Code || '').trim();
          if (payable === 'Consignor' && billingPartyCode !== '') {
            lRetValue = true;
          } else {
            lRetValue = false;
          }
          break;
        }
        case 'rfq':
          if (oGbThis.oDataEntity.indentHead.LrType.Text != 'Adhoc') {
            lRetValue = true
          }
          if (!oGbThis.oDataEntity.indentHead.LrId) {
            lRetValue = true
          }
          break;
        case 'CancelIndent':
          if (!oGbThis.oDataEntity.indentHead.LrId) {
            lRetValue = true
          }
          break;
        case 'MultiAddrs':
          if (!oGbThis.oDataEntity.indentHead.MultipointPickupDelivery) {
            lRetValue = true
          }
          break;
        default:
      }
    }
    return lRetValue;
  }
  setupLhsEnableDisableDataMatrix(): void {
    oGbIndentEnableDisableDataMatrix = {
      "Bparty": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageIndentEntityState.isBillingPartyDisabled()")
    }
  }
  handlePayableByChange() {
    const selected = oGbThis.oAppDataLists.GC_PAYABLE_BY
      .find(x => x.Code === oGbThis.oDataEntity.indentHead.PayableBy.Code);

    if (!selected) return;
    oGbThis.oDataEntity.indentHead.PayableBy.Text = selected.Text;
    oGbThis.updateBillingAndDisableLogic();
  }
  updateBillingAndDisableLogic() {
    const payable = oGbThis.oDataEntity.indentHead.PayableBy?.Text || '';

    const consignorType = oGbThis.selectedConsignorCustType || '';
    const consigneeType = oGbThis.selectedConsigneeCustType || '';

    if (payable === 'Consignor') {

      if (consignorType === 'Corporate Customer') {
        const tbb = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(x => x.Text === 'TBB');
        if (tbb) {
          oGbThis.oDataEntity.indentHead.PaymentType.Code = tbb.Code;
          oGbThis.oDataEntity.indentHead.PaymentType.Text = tbb.Text;
        }

        return;
      }
      oGbThis.isPaymentModeDisabled = false;

      const paid = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(x => x.Text === 'Paid');
      if (paid) {
        oGbThis.oDataEntity.indentHead.PaymentType.Code = paid.Code;
        oGbThis.oDataEntity.indentHead.PaymentType.Text = paid.Text;
      }

      return;
    }
    if (payable === 'Consignee') {

      if (consigneeType === 'Corporate') {
        // Billing Type = TBB
        const tbb = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(x => x.Text === 'TBB');
        if (tbb) {
          oGbThis.oDataEntity.indentHead.PaymentType.Code = tbb.Code;
          oGbThis.oDataEntity.indentHead.PaymentType.Text = tbb.Text;
        }

        return;
      }

      // Non-corporate consignee
      const paid = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(x => x.Text === 'To Pay');
      if (paid) {
        oGbThis.oDataEntity.indentHead.PaymentType.Code = paid.Code;
        oGbThis.oDataEntity.indentHead.PaymentType.Text = paid.Text;
      }

      return;
    }
  }
  handleConsignorSelection(consignorRecord) {
    oGbThis.oDataEntity.indentHead.Consignor.Code = consignorRecord.Code;
    oGbThis.oDataEntity.indentHead.Consignor.Text = consignorRecord.Text;
    const consignorType = consignorRecord.CustType || '';
    oGbThis.selectedConsignorCustType = consignorRecord.CustType || '';
    oGbThis.updateBillingAndDisableLogic(consignorType);
  }

  handleConsigneeSelection(consigneeRecord) {

    oGbThis.oDataEntity.indentHead.Consignee.Code = consigneeRecord.Code;
    oGbThis.oDataEntity.indentHead.Consignee.Text = consigneeRecord.Text;

    const consigneeType = consigneeRecord.CustType || '';
    oGbThis.selectedConsigneeCustType = consigneeType;

    oGbThis.updateBillingAndDisableLogic();
  }

  ManageIndentEntityState = {
    reloadAllComboData: function () {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead,
        'Bparty');
    },
    isBillingPartyDisabled() {
      const payable = (oGbThis.oDataEntity.indentHead.PayableBy?.Text || '').trim();
      const billingPartyCode = (oGbThis.oDataEntity.indentHead.BillingParty?.Code || '').trim();
      if (payable === 'Consignor' && billingPartyCode !== '') {
        return true;
      }
      return false;
    }
  };
  /* 
    *** Section 3 - All UI handlers  ***      
  */
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  onSubmitIndentForm(status: string): void {
    if (status == 'Accept') {
      oGbThis.oDataEntity.indentHead.OperationalStatus.Code = 999539275;
      oGbThis.oDataEntity.indentHead.OperationalStatus.Text = 'Indent Approved';
    }
    else if (status == 'Reject') {
      oGbThis.oDataEntity.indentHead.OperationalStatus.Code = 898435923;
      oGbThis.oDataEntity.indentHead.OperationalStatus.Text = 'Rejected';
    }
    let sUserEntryIndentEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryIndentEntityGraph },
      sContext = 'saveEntityGraph';
    console.log('save Indent', oGbThis.oDataEntity.indentHead);
    console.log('save detail', oGbThis.oDataEntity.IndentDetails);
    console.log('save lr', oGbThis.oDataEntity);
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
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          let sRoutePath: string = "/indent";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                  }
                  );
                });
              }
              else {
                oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                  let updatedQueryParams = { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId };
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null });
                });
                oGbThis.oDataEntity.indentHead.UpduserIP = oGbThis.oLocalIP;
                oGbThis.oDataEntity.indentHead.updatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.indentHead.updatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.indentHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.indentHead.UpdatedDate);
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;

      });
    } else {
      oGbThis.isSubmitting = false;
    }
  }
  CancelIndent(Operation: string): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sOpr: Operation,
        sDoc: oGbThis.oDataEntity.indentHead.RowId,
        sLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
        sRemark: ''
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_CRUD_OPERATION_CANCEL_DELETE",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };

    console.log('datainpackets:', oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse.Result != 1) {
          console.log('DataOutPackets:', oApiResponse.ErrorMsg);
        } else {
          const modal = document.getElementById('CancelIndent');
          if (modal) {
            const modalCloseButton = modal.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
            if (modalCloseButton) {
              modalCloseButton.click();
            }
          }
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', `Indent ID: ${oGbThis.oDataEntity.indentHead.LrId} Canceled Succesfully`, ['ok'])
            .afterClosed().subscribe(() => {
              oGbThis.getEntryPageData();
            });

        }
      }
    );
  }
  validateForm(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.indentHead?.Consignor?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.Consignor?.Code, name: 'Consignor' },
      { textValue: oGbThis.oDataEntity?.indentHead?.CollectionArea?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.CollectionArea?.Code, name: 'From Location' },
      { textValue: oGbThis.oDataEntity?.indentHead?.Consignee?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.Consignee?.Code, name: 'Consignee' },
      { textValue: oGbThis.oDataEntity?.indentHead?.DeliveryArea.Text, codeValue: oGbThis.oDataEntity?.indentHead?.DeliveryArea.Code, name: 'To Location' },
      { textValue: oGbThis.oDataEntity?.indentHead?.DeliveryType.Text, codeValue: oGbThis.oDataEntity?.indentHead?.DeliveryType.Code, name: 'Delivery Type' },
      { textValue: oGbThis.oDataEntity?.indentHead?.ToBranch?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.ToBranch?.Code, name: 'To Branch' },
      { textValue: oGbThis.oDataEntity?.indentHead?.BillingParty.Text, codeValue: oGbThis.oDataEntity?.indentHead?.BillingParty.Code, name: 'Billing Party' },
      { textValue: oGbThis.oDataEntity?.indentHead?.CollectionType.Text, codeValue: oGbThis.oDataEntity?.indentHead?.CollectionType.Code, name: 'Collection Type' },
      // { textValue: oGbThis.oDataEntity?.indentHead?.CCType.Text, codeValue: oGbThis.oDataEntity?.indentHead?.CCType.Code, name: 'CC Type' },
      { textValue: oGbThis.oDataEntity?.indentHead?.CreationDate, codeValue: null, name: 'Indent Receive Date' },
      //{ textValue: oGbThis.oDataEntity?.indentHead?.BillingStationBranch.Text, codeValue: oGbThis.oDataEntity?.indentHead?.BillingStationBranch.Code, name: 'Billing Station' },
      //{ textValue: oGbThis.oDataEntity?.indentHead?.pod_station.Text, codeValue: oGbThis.oDataEntity?.indentHead?.pod_station.Code, name: 'POD Station' },
      { textValue: oGbThis.oDataEntity?.indentHead?.LrType?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.LrType?.Code, name: 'Service Type' },
      { textValue: oGbThis.oDataEntity?.indentHead?.TarrifType?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.TarrifType?.Code, name: 'Tariff Type' },
      //{ textValue: oGbThis.oDataEntity?.indentHead?.PaymentType?.Text, codeValue: oGbThis.oDataEntity?.indentHead?.PaymentType?.Code, name: 'Billing Type' },
      { textValue: oGbThis.oDataEntity?.indentHead?.ExpectedCollectionDate, codeValue: null, name: 'Expected Collection Date ' },
    ];


    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;
      if (textValue === null || textValue.trim() === '') {
        return name;
      }
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name;
      }
    }
    if (oGbThis.oDataEntity?.indentHead?.Remarks && oGbThis.oDataEntity.indentHead.Remarks.length > 500) {
      return 'Special Remarks';
    }

    const hasValidRecord = Array.isArray(oGbThis.oDataEntity.IndentDetails) &&
      oGbThis.oDataEntity.IndentDetails.some(record => record.DataState.DBAction !== 3);

    if (!hasValidRecord) {
      return 'At least one valid record is required in the details list.';
    }
    return null;
  }
  ValidationsForDetails(): string | null {
    const requiredFields = [
      { value: oGbThis.oIndentDetailEmptyRecord?.ItemDescription, name: 'Part Description' },
      { value: oGbThis.oIndentDetailEmptyRecord?.Pieces, name: 'Part Qty', isNumeric: true, minValue: 1 },
      { value: oGbThis.oIndentDetailEmptyRecord?.PackingType?.Code, name: 'Packaging Type', isNumeric: true, minValue: 1 },
      { value: oGbThis.oIndentDetailEmptyRecord?.ItemQty, name: 'Package Qty', isNumeric: true, minValue: 1 },
      { value: oGbThis.oIndentDetailEmptyRecord?.ItemActualWeight, name: 'Weight', isNumeric: true, minValue: 1 },
      // { value: oGbThis.oIndentDetailEmptyRecord?.ItemChargedWeight, name: 'Charged Weight', isNumeric: true, minValue: 1 },
      { value: oGbThis.oIndentDetailEmptyRecord?.InvoiceNo, name: 'InvoiceNo', isNumeric: true, minValue: 1 },
      { value: oGbThis.oIndentDetailEmptyRecord?.InvoiceAmount, name: 'Invoice Amount', isNumeric: true, minValue: 1 },
    ];

    let consolidatedMessage = '';


    for (const field of requiredFields) {
      const { value, name, isNumeric, minValue } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0))) {
        consolidatedMessage += `${name}, `;
      }
    }
    // Additional condition: ItemChargedWeight should be greater than ItemActualWeight
    const itemActualWeight = oGbThis.oIndentDetailEmptyRecord?.ItemActualWeight;
    //const itemChargedWeight = oGbThis.oIndentDetailEmptyRecord?.ItemChargedWeight;

    oGbThis.oIndentDetailEmptyRecord.ItemChargedWeight = itemActualWeight;
    // if (itemActualWeight !== undefined && itemChargedWeight !== undefined) {
    //   if (itemChargedWeight < itemActualWeight) {
    //     consolidatedMessage += 'Charged Weight should be greater than or equal to Actual Weight, ';
    //   }
    // }
    if (consolidatedMessage) {
      consolidatedMessage = `enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
  }
  onClickGoToIndentEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "/indent";
    const currentRoute = this.oRouter.url;
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'PACKAGING_TYPES':
        const PACKAGING_TYPES = oGbThis.oAppDataLists.PACKAGING_TYPES.find(
          (option) => option.Code === oGbThis.oIndentDetailEmptyRecord.PackingType.Code
        );
        if (PACKAGING_TYPES) {
          oGbThis.oIndentDetailEmptyRecord.PackingType.Text = PACKAGING_TYPES.Text;
        }
        break;
      case 'LR_TYPES':
        const LR_TYPES = oGbThis.oAppDataLists.LR_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead?.LrType.Code
        );
        if (LR_TYPES) {
          oGbThis.oDataEntity.indentHead.LrType.Text = LR_TYPES.Text;
        }
        console.log('service type', oGbThis.oDataEntity.indentHead?.LrType.Code, oGbThis.oDataEntity.indentHead.LrType.Text);
        break;
      case 'TARRIF_TYPE':
        const TARRIF_TYPE = oGbThis.oAppDataLists.TARRIF_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead?.TarrifType.Code
        );
        if (TARRIF_TYPE) {
          oGbThis.oDataEntity.indentHead.TarrifType.Text = TARRIF_TYPE.Text;
        }
        console.log('tarrif type', oGbThis.oDataEntity.indentHead?.TarrifType.Code, oGbThis.oDataEntity.indentHead.TarrifType.Text);
        break;
      case 'TRANSPORT_MODE':
        const TRANSPORT_MODE = oGbThis.oAppDataLists.TRANSPORT_MODE.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead?.TransportMode.Code
        );
        if (TRANSPORT_MODE) {
          oGbThis.oDataEntity.indentHead.TransportMode.Text = TRANSPORT_MODE.Text;
        }
        console.log('transporter mode ', oGbThis.oDataEntity.indentHead?.TransportMode.Code, oGbThis.oDataEntity.indentHead.TransportMode.Text);
        break;
      case 'LR_PAYMENT_TYPES':
        const LR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead?.PaymentType.Code
        );
        if (LR_PAYMENT_TYPES) {
          oGbThis.oDataEntity.indentHead.PaymentType.Text = LR_PAYMENT_TYPES.Text;
        }
        console.log('Billing Type ', oGbThis.oDataEntity.indentHead?.PaymentType.Code, oGbThis.oDataEntity.indentHead.PaymentType.Text);
        break;
      case 'GC_PAYABLE_BY':
        const GC_PAYABLE_BY = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead.CCType.Code
        );
        if (GC_PAYABLE_BY) {
          oGbThis.oDataEntity.indentHead.CCType.Text = GC_PAYABLE_BY.Text;
        }
        console.log('CC type ', oGbThis.oDataEntity.indentHead?.CCType.Code, oGbThis.oDataEntity.indentHead.CCType.Text);
        break;
      case 'TAX_PAYING_PARTY':
        const TAX_PAYING_PARTY = oGbThis.oAppDataLists.TAX_PAYING_PARTY.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead.ServiceTaxPayableBy.Code
        );
        if (TAX_PAYING_PARTY) {
          oGbThis.oDataEntity.indentHead.ServiceTaxPayableBy.Text = TAX_PAYING_PARTY.Text;
        }
        console.log('Service Tax Payable By type ', oGbThis.oDataEntity.indentHead?.ServiceTaxPayableBy.Code, oGbThis.oDataEntity.indentHead.ServiceTaxPayableBy.Text);
        break;
      case 'GC_PAYABLE_BY_PAY':
        const GC_PAYABLE_BY_PAY = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead.PayableBy.Code
        );
        if (GC_PAYABLE_BY_PAY) {
          oGbThis.oDataEntity.indentHead.PayableBy.Text = GC_PAYABLE_BY_PAY.Text;
        }
        console.log('Payable By', oGbThis.oDataEntity.indentHead.PayableBy.Code, oGbThis.oDataEntity.indentHead.PayableBy.Text);
        break;
      case 'DELIVERY_TYPE':
        const DELIVERY_TYPE = oGbThis.oAppDataLists.DELIVERY_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead.DeliveryType.Code
        );
        if (DELIVERY_TYPE) {
          oGbThis.oDataEntity.indentHead.DeliveryType.Text = DELIVERY_TYPE.Text;
        }
        break;
      case 'COLLECTION_TYPE':
        const COLLECTION_TYPE = oGbThis.oAppDataLists.COLLECTION_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.indentHead.CollectionType.Code
        );
        if (COLLECTION_TYPE) {
          oGbThis.oDataEntity.indentHead.CollectionType.Text = COLLECTION_TYPE.Text;
        }
        break;
      default:
    }
  }
  ondatechangeValidation(df: string) {

  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  onClickGoToIndentList(oEvent: any) {
    let sRoutePath: string = "/indentlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }

  setBillingTypeByConsignor(aSelectedRecords: any[]) {
    const consignorType = (aSelectedRecords[0].CustType || '').trim();
    const payableBy = (oGbThis.oDataEntity.indentHead.PayableBy.Text || '').trim();

    if (payableBy === 'Consignor') {

      if (consignorType === 'Corporate') {
        const tbb = oGbThis.oAppDataLists.LR_PAYMENT_TYPES
          .find(x => x.Text.trim() === 'TBB');

        if (tbb) {
          oGbThis.oDataEntity.indentHead.PaymentType = { ...tbb };
        }
      } else {
        const paid = oGbThis.oAppDataLists.LR_PAYMENT_TYPES
          .find(x => x.Text.trim() === 'Paid');

        if (paid) {
          oGbThis.oDataEntity.indentHead.PaymentType = { ...paid };
        }
      }
    }
  }

  setBillingTypeByConsignee(aSelectedRecords: any[]) {
    const consigneeType = (aSelectedRecords[0].CustType || '').trim();
    const payableBy = (oGbThis.oDataEntity.indentHead.PayableBy.Text || '').trim();

    if (payableBy === 'Consignee') {

      if (consigneeType === 'Corporate') {
        const tbb = oGbThis.oAppDataLists.LR_PAYMENT_TYPES
          .find(x => x.Text.trim().toUpperCase() === 'TBB');

        if (tbb) {
          oGbThis.oDataEntity.indentHead.PaymentType = { ...tbb };
        }
      } else {
        const toPay = oGbThis.oAppDataLists.LR_PAYMENT_TYPES
          .find(x => x.Text.trim() === 'To Pay');

        if (toPay) {
          oGbThis.oDataEntity.indentHead.PaymentType = { ...toPay };
        }
      }
    }
  }

  syncBillingPartyOnSelection(aSelectedRecords: any[], selectedType: 'consignor' | 'consignee') {

    oGbThis._selectedType = selectedType;
    const payableBy = (oGbThis.oDataEntity.indentHead.PayableBy.Text || '').trim();
    const selectedCode = aSelectedRecords[0].Code || '';
    const selectedText = aSelectedRecords[0].Text || '';

    if (payableBy === 'Billing Party') {

      oGbThis.oDataEntity.indentHead.BillingParty.Code = selectedCode;
      oGbThis.oDataEntity.indentHead.BillingParty.Text = selectedText;
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'BillingParty', 'Bparty');
    }

    if (payableBy === 'Consignor' && selectedType === 'consignor') {
      oGbThis.oDataEntity.indentHead.BillingParty.Code = selectedCode;
      oGbThis.oDataEntity.indentHead.BillingParty.Text = selectedText;

      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'BillingParty', 'Bparty');
    }

    if (payableBy === 'Consignee' && selectedType === 'consignee') {
      oGbThis.oDataEntity.indentHead.BillingParty.Code = selectedCode;
      oGbThis.oDataEntity.indentHead.BillingParty.Text = selectedText;

      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.indentHead, 'BillingParty', 'Bparty');
    }
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelIndent') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
