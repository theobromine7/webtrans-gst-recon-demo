import { Component, ElementRef, Input, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
//import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ChangeDetectorRef, SimpleChanges } from '@angular/core';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';
let ManageMsgPanel: any = {};
let oGbThis: any;
let sGbComponentId = 'LGT_AUXILIARYBILL';
let sGbEntityRowId: string = '';
let cloned: boolean;
let sGbLegacySessionId: string = '';
let ManageAuxiliaryBillSummary: any = {};
let ManageAuxiliaryBillGcDataActions: any = {};
@Component({
  selector: 'app-auxiliary-bill-entry',
  templateUrl: './auxiliary-bill-entry.component.html',
  styleUrls: ['./auxiliary-bill-entry.component.css']
})
export class AuxiliaryBillEntryComponent implements OnInit {
  @ViewChildren('Customer,BillingState,GST', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private cd: ChangeDetectorRef
  ) { }
  //@ViewChild('jobSubTypeEntryContainer', { read: ViewContainerRef, static: true })
  sUxMsgMode_detail: string = ''; sUxMsgMode_partdetail: string = ''; sUxMsgMode_parthead: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgPartDetail: string = ''; sUxMsgPartHead: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oDataEntity: any;
  isshowaccept: boolean = false;
  isReject: boolean = false;
  oAuxiliaryBillDetailsEmptyRecord: any = {};
  sAuxiliaryBillDetailsEmptyRecord: any = {};
  lPageDataLoaded: Promise<boolean>;
  oAppDataLists: any;
  nComboSetupStage: number = 0;
  aSkipChargesInDisplay: any;
  selectedTemplate: any = null;
  auxcharge: any;
  editIndex: number = null;
  LoginState: ObjectReference = { "Code": "-1", "Text": "" };

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'],
        sGbLegacySessionId = params['LegacySessionId']

    });
    oGbThis.isAdmin = oGbThis.oLogisticSessionData?.LoginUserAccessClass?.Text === 'Admin';
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    if (sGbEntityRowId) {
      // Case where EntityRowId is present

    }
    oGbThis.getEntryPageData();

  }

  onSelectCharge(template: any) {
    if (!template) return;

    // assign selected charge to current row
    // this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId = template.ChargeHead;
    //  this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId = template.row_id;
    this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Text = template?.ChargeHead;
    this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Code = template?.ChargeCode;
    console.log(template, "selected charge");
  }
  // getTotalReceivedAmount(): any {
  //   if (!this.oDataEntity?.auxiliaryBillDetails) return 0;

  //   oGbThis.oDataEntity.auxiliaryBillHead.TotalAmount = this.oDataEntity.auxiliaryBillDetails
  //     .reduce((sum: number, item: any) => {
  //       return sum + (Number(item.RecievedAmount) || 0);
  //     }, 0);
  //   oGbThis.oDataEntity.auxiliaryBillHead.Total_Received_Amount = this.oDataEntity.auxiliaryBillDetails
  //     .reduce((sum: number, item: any) => {
  //       return sum + (Number(item.RecievedAmount) || 0);
  //     }, 0);
  // }

  getTotalReceivedAmount() {

    const details = this.oRafaiOrmWrapper.getNonDeletedDataRecords(
      this.oDataEntity.auxiliaryBillDetails
    );

    const total = details.reduce((sum: number, item: any) => {
      return sum + (Number(item.RecievedAmount) || 0);
    }, 0);

    this.oDataEntity.auxiliaryBillHead.TotalAmount = total;
    this.oDataEntity.auxiliaryBillHead.Total_Received_Amount = total;
  }
  // onClickAddAuxItems() {

  //   // 🔹 Validation
  //   const invalidField = this.validateAuxDetails();
  //   if (invalidField) {

  //     ManageMsgPanel.showScreenMessage(
  //       MsgType.Error,
  //       `${invalidField}.`,
  //       oGbThis
  //     );
  //     return;
  //   }

  //   // 🔹 Calculate Amount
  //   let qty = Number(this.oAuxiliaryBillDetailsEmptyRecord.Quantity || 0);
  //   let rate = Number(this.oAuxiliaryBillDetailsEmptyRecord.Rate || 0);

  //   // this.oAuxiliaryBillDetailsEmptyRecord.RecievedAmount = qty * rate;
  //   const unitText = this.oAuxiliaryBillDetailsEmptyRecord.UnitId?.Text
  //     ?.trim()
  //     .toLowerCase();

  //   if (unitText === 'flat') {
  //     this.oAuxiliaryBillDetailsEmptyRecord.RecievedAmount = rate;
  //   } else {
  //     this.oAuxiliaryBillDetailsEmptyRecord.RecievedAmount = qty * rate;
  //   }

  //   // 🔹 Map Charge
  //   this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Text = this.selectedTemplate?.ChargeHead;
  //   this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Code = this.selectedTemplate?.ChargeCode;

  //   // 🔹 Prepare Record
  //   const existingIndex = this.oDataEntity.auxiliaryBillDetails.findIndex(
  //     record => record.RowId === this.oAuxiliaryBillDetailsEmptyRecord.RowId
  //   );

  //   if (existingIndex === -1) {

  //     // 🟢 ADD MODE
  //     const newRecord = {
  //       ...this.oAuxiliaryBillDetailsEmptyRecord,
  //       RowId:
  //         this.oAuxiliaryBillDetailsEmptyRecord.RowId ||
  //         UtilityService.getRandomRowId(),
  //       DataState: { DBAction: 0 },
  //       Aux: 1
  //     };

  //     // ✅ New reference (IMPORTANT)
  //     this.oDataEntity.auxiliaryBillDetails = [
  //       ...(this.oDataEntity.auxiliaryBillDetails || []),
  //       newRecord
  //     ];

  //   } else {

  //     // 🟡 UPDATE MODE
  //     this.oRafaiOrmWrapper.markDataRecordAsUpdated(
  //       this.oAuxiliaryBillDetailsEmptyRecord
  //     );

  //     this.oDataEntity.auxiliaryBillDetails[existingIndex] = {
  //       ...this.oAuxiliaryBillDetailsEmptyRecord
  //     };
  //   }

  //   // 🔹 Refresh Summary

  //   oGbThis.getTotalReceivedAmount();
  //   oGbThis.calculateGSTAmount();

  //   // 🔹 Reset detail object
  //   oGbThis.oAuxiliaryBillDetailsEmptyRecord = JSON.parse(
  //     JSON.stringify(oGbThis.sAuxiliaryBillDetailsEmptyRecord)
  //   );

  //   oGbThis.selectedTemplate = null;

  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAuxiliaryBillDetailsEmptyRecord, 'LrChargeHeadId', 'LrChargeHeadId');
  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAuxiliaryBillDetailsEmptyRecord, 'UnitId', 'UnitId');

  //   // 🔹 Success Message
  //   ManageMsgPanel.showScreenMessage(
  //     MsgType.Info,
  //     'Item added successfully',
  //     'detail'
  //   );
  // }


  onClickAddAuxItems() {
    // Validation
    const invalidField = this.validateAuxDetails();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        invalidField,
        oGbThis
      );
      return;
    }
    // Calculate Amount
    let qty = Number(this.oAuxiliaryBillDetailsEmptyRecord.Quantity || 0);
    let rate = Number(this.oAuxiliaryBillDetailsEmptyRecord.Rate || 0);
    const unitText = this.oAuxiliaryBillDetailsEmptyRecord.UnitId?.Text
      ?.trim()
      ?.toLowerCase();
    this.oAuxiliaryBillDetailsEmptyRecord.RecievedAmount =
      unitText === 'flat' ? rate : qty * rate;

    // Set Charge
    this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Text =
      this.selectedTemplate?.ChargeHead;

    this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Code =
      this.selectedTemplate?.ChargeCode;

    // ==========================
    // ADD MODE
    // ==========================
    if (!this.isEditMode) {

      const newRecord = {
        ...this.oAuxiliaryBillDetailsEmptyRecord,
        RowId: UtilityService.getRandomRowId(),
        DataState: { DBAction: 0 },
        Aux: 1
      };

      this.oDataEntity.auxiliaryBillDetails.push(newRecord);

    }

    // ==========================
    // EDIT MODE
    // ==========================
    else {

      const existingIndex = this.oDataEntity.auxiliaryBillDetails.findIndex(
        x => x.RowId === this.oAuxiliaryBillDetailsEmptyRecord.RowId
      );

      if (existingIndex > -1) {

        this.oRafaiOrmWrapper.markDataRecordAsUpdated(
          this.oAuxiliaryBillDetailsEmptyRecord
        );

        this.oDataEntity.auxiliaryBillDetails[existingIndex] = {
          ...this.oAuxiliaryBillDetailsEmptyRecord
        };
      }

      this.isEditMode = false;
    }

    // Refresh Summary
    this.getTotalReceivedAmount();
    this.calculateGSTAmount();

    // Reset Form
    this.oAuxiliaryBillDetailsEmptyRecord = JSON.parse(
      JSON.stringify(this.sAuxiliaryBillDetailsEmptyRecord)
    );

    this.oAuxiliaryBillDetailsEmptyRecord.RowId = -1;

    this.selectedTemplate = null;

    this.oComboDialogService.autoPopulateComboTexts(
      this.oAuxiliaryBillDetailsEmptyRecord,
      'LrChargeHeadId',
      'LrChargeHeadId'
    );

    this.oComboDialogService.autoPopulateComboTexts(
      this.oAuxiliaryBillDetailsEmptyRecord,
      'UnitId',
      'UnitId'
    );

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      this.isEditMode ? 'Item updated successfully' : 'Item added successfully',
      'detail'
    );
  }
  calculateGSTAmount() {

    const head = oGbThis.oDataEntity?.auxiliaryBillHead;
    if (!head) return;

    const amount = Number(head.TotalAmount || 0);

    // if (amount <= 0) return;

    // // ✅ Reset
    // head.CGST = 0;
    // head.SGST = 0;
    // head.IGST = 0;
    // head.UGST = 0;



    // Reset first
    head.CGST = 0;
    head.SGST = 0;
    head.IGST = 0;
    head.UGST = 0;

    if (amount <= 0) {
      head.Total_Received_Amount = 0;
      return;
    }
    // ✅ Safe percent values
    const cgstPer = Number(head.CGST_Percent || 0);
    const sgstPer = Number(head.SGST_Percent || 0);
    const igstPer = Number(head.IGST_Percent || 0);
    const ugstPer = Number(head.UGST_Percent || 0);

    // ✅ State comparison (same type)
    const fromState = String(oGbThis.LoginState?.Code || '');
    const toState = String(head.BillingState?.Code || '');

    const isUnionTerritory = head.IsUnionTerritory;

    // 🔹 Same State
    if (fromState === toState) {

      if (isUnionTerritory) {
        // CGST + UGST
        head.CGST = (amount * cgstPer) / 100;
        head.UGST = (amount * ugstPer) / 100;

      } else {
        // CGST + SGST
        head.CGST = (amount * cgstPer) / 100;
        head.SGST = (amount * sgstPer) / 100;
      }

    } else {
      // IGST
      head.IGST = (amount * igstPer) / 100;
    }

    // ✅ Round off
    head.CGST = Number(head.CGST.toFixed(2));
    head.SGST = Number(head.SGST.toFixed(2));
    head.IGST = Number(head.IGST.toFixed(2));
    head.UGST = Number(head.UGST.toFixed(2));

    // ✅ Total
    head.Total_Received_Amount =
      amount +
      head.CGST +
      head.SGST +
      head.IGST +
      head.UGST;
  }
  validateAuxDetails(): string | null {

    if (!this.oAuxiliaryBillDetailsEmptyRecord.LrChargeHeadId.Text)
      return "Please select charge";

    if (!this.oAuxiliaryBillDetailsEmptyRecord.UnitId.Text)
      return "Please select Unit";

    // if (!this.oAuxiliaryBillDetailsEmptyRecord.Lr_Id)
    //   return "Please enter LR No";

    if (!this.oAuxiliaryBillDetailsEmptyRecord.Quantity)
      return "Please enter quantity";

    if (!this.oAuxiliaryBillDetailsEmptyRecord.Rate)
      return "Please enter rate";

    return null;
  }

  calculateAmount() {
    const d = this.oAuxiliaryBillDetailsEmptyRecord;
    d.RecievedAmount = (d.Quantity || 0) * (d.Rate || 0);
  }



  ngAfterViewChecked() {
    oGbThis = this;

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.auxiliaryBillHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerForAuxillarybill':
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(oSessionData.LoginBranch.Code);
        break;
      case 'SelectBillingStateForAuxillarybill':
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log('logingbranch:' + oSearchDataSpec.CustomSearchParms['sLoginBranchRowId']);
        break;
      case 'SelectGSTForAuxillarybill':
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log('logingbranch:' + oSearchDataSpec.CustomSearchParms['sLoginBranchRowId']);
        break;
    }
    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    // console.log(this.podforwardeddetailemptyrecord,"yo");
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForAuxillarybill':
        console.log('aSelectedRecords[0].Code;' + aSelectedRecords[0].Code);
        oGbThis.oDataEntity.auxiliaryBillHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.auxiliaryBillHead.Customer.Text = aSelectedRecords[0].Text;
        console.log(JSON.stringify(aSelectedRecords[0].Text))
        break;
      case 'SelectBillingStateForAuxillarybill':
        oGbThis.oDataEntity.auxiliaryBillHead.BillingState.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.auxiliaryBillHead.BillingState.Text = aSelectedRecords[0].Text;
        oGbThis.LoginState.Code = aSelectedRecords[0].LoginState_Code;
        oGbThis.LoginState.Text = aSelectedRecords[0].LoginState_Text;
        console.log(JSON.stringify(aSelectedRecords[0].Text))
        break;
      case 'SelectGSTForAuxillarybill':
        oGbThis.oDataEntity.auxiliaryBillHead.GST.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.auxiliaryBillHead.CGST_Percent = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.auxiliaryBillHead.SGST_Percent = aSelectedRecords[0].SGST_Text;
        oGbThis.oDataEntity.auxiliaryBillHead.IGST_Percent = aSelectedRecords[0].IGST_Text;
        oGbThis.oDataEntity.auxiliaryBillHead.UGST_Percent = aSelectedRecords[0].UGST_Text;

        console.log(JSON.stringify(aSelectedRecords[0].Text))
        break;
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForAuxillarybill':
        oGbThis.oDataEntity.auxiliaryBillHead.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'SelectBillingStateForAuxillarybill':
        oGbThis.oDataEntity.auxiliaryBillHead.BillingState = oEmptyFk;
        sFieldName = 'BillingState';
        break;
      case 'SelectGSTForAuxillarybill':
        // oGbThis.oDataEntity.auxiliaryBillHead.BillingState = oEmptyFk;
        sFieldName = 'GST';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }
  getEntryPageData() {
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_CR_CHARGE_WISE,JWF_GST_STATE_COMPARE,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST",
      "AppListRefNames": "LR_BILLING_STATUS,TRANSPORT_MODE,ITEM_Unit",
      "EntityRowId": sGbEntityRowId,
      "Type": '1'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_AUXILIARYBILL', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["AuxiliaryBillDataEntity"]);
      oGbThis.oAuxiliaryBillDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["AuxiliaryBillDetailsEmptyRecord"]);
      oGbThis.sAuxiliaryBillDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["AuxiliaryBillDetailsEmptyRecord"]);
      oGbThis.oDataEntity.AuxCharges = JSON.parse(oApiResponse?.DataOutPackets["ChargeHeadKeys"]);
      // oGbThis.auxcharge = JSON.parse(JSON.stringify(oGbThis.oDataEntity?.AuxCharges[0]));
      //oGbThis.oDataEntity.AuxCharges = JSON.parse(oApiResponse?.DataOutPackets["AuxCharges"]);
      // oGbThis.auxcharge = JSON.parse(JSON.stringify(oGbThis.oDataEntity?.AuxCharges[0]));
      // oGbThis.oDataEntity.AuxiliaryBillchallenHead.Aux=1;
      console.log(oGbThis.oDataEntity, "fetching");

      console.log(oGbThis.oAuxiliaryBillDetailsEmptyRecord, "AuxiliaryBillDetailsEmptyRecord");
      if (sGbEntityRowId === '-1') {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.auxiliaryBillHead.EntryDate);
        oGbThis.oDataEntity.auxiliaryBillHead.EntryDate = fullDateTime.substring(0, 16);

        oGbThis.oDataEntity.auxiliaryBillHead.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.auxiliaryBillHead.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.auxiliaryBillHead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.auxiliaryBillHead.CreatedByDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.auxiliaryBillHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        if (oGbThis.oDataEntity.auxiliaryBillHead.ChalStatus.Text === 'Initiated' || oGbThis.oDataEntity.auxiliaryBillHead.ChalStatus.Text === 'Rejected') {
          oGbThis.isshowaccept = true;
          oGbThis.isReject = true;
        }
        else if (oGbThis.oDataEntity.auxiliaryBillHead.ChalStatus.Text === 'Cancelled' || oGbThis.oDataEntity.auxiliaryBillHead.ChalStatus.Text === 'Accepted') {
          oGbThis.isshowaccept = false;
          oGbThis.isReject = false;
        }
      }
      else {

        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.auxiliaryBillHead.EntryDate);
        oGbThis.oDataEntity.auxiliaryBillHead.EntryDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.auxiliaryBillHead?.EntryDate))?.substring(0, 16);
        oGbThis.oDataEntity.auxiliaryBillHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.auxiliaryBillHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.auxiliaryBillHead.UpdatedDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.auxiliaryBillHead?.UpdatedDate))?.split('T')[0];

      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;




    });

  }
  isAddDetailAllowed(): boolean {

    // ✅ Condition 1: GST % entered
    let gstValue = Number(oGbThis.oDataEntity?.auxiliaryBillHead?.GST) || 0;

    if (gstValue > 0) {
      return true;
    }

    // ✅ Condition 2: Any row has GST Applicable = Yes
    let hasGstApplicable = oGbThis.oDataEntity?.auxiliaryBillDetails
      ?.some(x => x.IsGstApplicable === true);

    if (hasGstApplicable) {
      return true;
    }

    return false;
  }
  getStatusClass(status: string | undefined): string {
    switch (status) {
      case 'Active-Inprogress':
        return 'status-inprogress';

      case 'Paused-Inprogress':
        return 'status-inprogress';

      case 'Waiting For Part':
        return 'status-waiting';

      case 'Complete':
        return 'status-complete';

      case 'Initiated':
      default:
        return 'status-initiated';
    }
  }
  finalcloseChange(event: any): void {
    const isChecked = event.target.checked;
    this.oDataEntity.auxiliaryBillHead.isFinal =
      event.target.checked ? 1 : 0;
    if (isChecked) {
      // Waiting For Part
      // const defaultJobCard_OPSSTATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(option => option.Text === 'Waiting For Part');
      // if (defaultJobCard_OPSSTATUS) {
      //   oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code = defaultJobCard_OPSSTATUS.Code;
      //   oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text = defaultJobCard_OPSSTATUS.Text;
      // }
      // oGbThis.oDataEntity.JobCardHead.IsWaitingForPart = 1;
      // // Optional: capture datetime
      // oGbThis.oDataEntity.JobCardHead.WaitingForPartDateTime = new Date();

    }
    else {
      // Back to Initiated
      // const defaultJobCard_OPSSTATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(option => option.Text === 'Initiated');
      // if (defaultJobCard_OPSSTATUS) {
      //   oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code = defaultJobCard_OPSSTATUS.Code;
      //   oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text = defaultJobCard_OPSSTATUS.Text;
      // }
      // oGbThis.oDataEntity.JobCardHead.IsWaitingForPart = 0;
      // oGbThis.oDataEntity.JobCardHead.WaitingForPartDateTime = null;
    }
  }
  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null;
    const serviceHead = oGbThis.oDataEntity?.auxiliaryBillHead;

    const isEditMode = serviceHead?.RowId > -1;
    const isNewMode = serviceHead?.RowId === -1;

    return lRetValue;
  }
  CalculateGST(oEvent: any): void {

    let isval: boolean = true;

    if (oEvent === '0') {
      oGbThis.IsSaveClick = true;

      const gstValidation = this.validateGSTPreConditions();
      if (!gstValidation.isValid) {
        ManageMsgPanel.showScreenMessage(
          'error',
          "Errors Found: " + gstValidation.message,
          oGbThis
        );
        return;
      }
    }

    isval = this.creditInvoiceError(); // (keep if reused validation)
    if (!isval) return;

    if (oGbThis.oAppVariables['JWF-APPLY-GST'].toString() == '1') {

      let LRstringComa: string = '';
      let LRstring: string = '';

      // ✅ SEZ Case
      if (oGbThis.oDataEntity.auxiliaryBillHead.IsSez === 1) {

        LRstring = '';

        if (oEvent == '1') {   // ✅ FIXED (== instead of =)
          // oGbThis.AuxiliaryBillEntrySave();
        }

      } else {

        // ✅ Get Auxiliary Charges
        let aCharges: any[] =
          oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
            oGbThis.oDataEntity.auxiliaryBillDetails
          );

        if (aCharges.length > 0) {

          aCharges.forEach(x => {
            if (x.IsAllow === 1) {
              LRstringComa +=
                x.Lr_Id.toString() + ':' +
                x.ChargesAmount.toString() + ',';
            }
          });

          LRstring = LRstringComa.slice(0, -1); // remove last comma
        }
      }

      // ✅ Call API
      if (LRstring != '') {

        let oDataInPackets: any = {
          "JWF_GST_STATE_COMPARE": oGbThis.oAppVariables['JWF_GST_STATE_COMPARE'].toString(),
          "JWF_BUS_ACC_STATE": oGbThis.oAppVariables['JWF-BUS-ACC-STATE'].toString(),
          "transportmode": "",
          "LRSstr": LRstring
        };

        oGbThis.oRestApiService.getPostApiResponse(
          sGbComponentId,
          'CalulateGST',
          oDataInPackets,
          true,
          function (oApiResponse: any) {

            oGbThis.oCalulateGST =
              JSON.parse(oApiResponse.DataOutPackets["CalulateGST"]);

            if (oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA.length > 0) {

              // ✅ Apply GST to Auxiliary Bill Details
              oGbThis.oDataEntity.auxiliaryBillDetails.forEach(oRow => {

                const gstData =
                  oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA
                    .find(x => x.lrID == oRow.LrID);

                if (gstData) {
                  oRow.CGST = Number(gstData.CGST).toFixed(2);
                  oRow.SGST = Number(gstData.SGST).toFixed(2);
                  oRow.IGST = Number(gstData.IGST).toFixed(2);
                } else {
                  oRow.CGST = "0.00";
                  oRow.SGST = "0.00";
                  oRow.IGST = "0.00";
                }

              });

              // 🔥 Refresh Auxiliary Summary
              ManageAuxiliaryBillSummary.refreshAuxiliaryBillSummaryData();
            }

            // ✅ Save if required
            if (oEvent == '1') {
              oGbThis.AuxiliaryBillEntrySave();
            }

          }
        );
      }

    } else {

      if (oEvent == '1') {
        oGbThis.AuxiliaryBillEntrySave();
      }
    }
  }
  creditInvoiceError(): boolean {
    let strString: string = "";
    let isval: boolean = true;
    let aAuxiliaryBillGCRecordsCheck: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.auxiliaryBillDetails);


    if (strString.length < 1) {
      if (oGbThis.oDataEntity.auxiliaryBillHead.Customer.Code < 0) {
        isval = false;
        strString = "{Please select Party}";
      }
    }
    if (strString.length < 1) {
      if (oGbThis.oDataEntity.auxiliaryBillHead.BillingState.Code < 1) {
        isval = false;
        strString = "{Please select Billing State}";
      }

      if (aAuxiliaryBillGCRecordsCheck.length <= 0) {
        isval = false;
        strString = "{Please select at least one LR";
      }
      if (aAuxiliaryBillGCRecordsCheck.length > 0 && (oGbThis.oDataEntity.auxiliaryBillHead.TotalAmount < 1 || oGbThis.oDataEntity.auxiliaryBillHead.TotalAmount == null)) {
        isval = false;
        strString = "{Not Allow To Create 0 Amount Entry}";

      }
    }




    if (!isval) {
      ManageMsgPanel.showScreenMessage('error', "Errors Found:  " + strString, oGbThis);
    }
    else {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);
    }
    return isval;
  }

  validateGSTPreConditions(): { isValid: boolean, message: string } {
    let messageParts: string[] = [];
    let isValid: boolean = true;


    if (oGbThis.oDataEntity.auxiliaryBillHead.IsSez === 1) {
      isValid = false;
      messageParts.push("IsSez is checked, GST cannot be calculated");
    }

    if (!ManageAuxiliaryBillGcDataActions.isAuxiliaryBillContainsAtLeastOneGC()) {
      isValid = false;
      messageParts.push("Please select at least one LR");
    }

    return {
      isValid: isValid,
      message: messageParts.join(", ")
    };
  }

  onIsSezChange(value: boolean): void {
    oGbThis.oDataEntity.auxiliaryBillHead.IsSez = value;
    console.log("IsSez updated:", value);
    console.log("IsSez updated:", oGbThis.oDataEntity.auxiliaryBillHead.IsSez);

  }

  onFormChangeEvent($event: Event) {
    //throw new Error('Method not implemented.');
  }
  // processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
  //   const nIsDisable = Number(oGbThis.oDataEntity?.auxiliaryBillHead?.isFinal);
  //   // console.log('Disable flag:', nIsDisable);
  //   return nIsDisable === 1;
  // }

  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const isFinal = Number(
      oGbThis.oDataEntity?.auxiliaryBillHead?.isFinal
    );

    return isFinal === 1;
  }

  onSubmitForm(oEvent: any, status?: string): void {
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `${invalidField}.`,
        oGbThis
      );
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

      oDataInPackets: any = { saveAuxiliaryBillEntityGraphMain: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.auxiliaryBillHead);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_AUXILIARYBILL', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          console.log(statusMessage, "let's see");
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              }
              else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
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
  validateForm(): string {
    const requiredFields = [
      { value: oGbThis.oDataEntity.auxiliaryBillHead?.Customer?.Code, name: 'Customer' },
      { value: oGbThis.oDataEntity.auxiliaryBillHead?.BillingState?.Code, name: 'Transaction State' },

    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');



    // Validate at least one item exists
    const details = oGbThis.oDataEntity.auxiliaryBillDetails;
    const activeDetails = Array.isArray(details) ? details.filter(d => d.DataState.DBAction !== 3) : [];

    // if (!details || details.length === 0) {
    if (!Array.isArray(activeDetails) || activeDetails.length === 0) {
      messages += 'At least one detail entry is required';
    } else {
      // Validate each item's Quantity, Rate, and Discount
      activeDetails.forEach((item, index) => {
        const qty = parseFloat(item.Quantity);
        const rate = parseFloat(item.Rate);

        if (!qty || qty <= 0) {
          messages += `Quantity (Item ${index + 1}), `;
        }
        if (!rate || rate <= 0) {
          messages += `Rate (Item ${index + 1}), `;
        }

      });
    }




    return messages ? `valid or required fields(${messages})` : '';
  }

  Print(arg0: string) {
    //throw new Error('Method not implemented.');
  }
  isEditMode: boolean = false;
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.auxiliaryBillDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );
    // 🔹 Enable edit mode
    this.isEditMode = true;

    if (recordToEdit) {
      //oGbThis.oAuxiliaryBillDetailsEmptyRecord = { ...recordToEdit };
      oGbThis.oAuxiliaryBillDetailsEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      this.selectedTemplate =
        this.oDataEntity.AuxCharges.find(
          x => x.ChargeCode === recordToEdit.LrChargeHeadId.Code
        );
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oAuxiliaryBillDetailsEmptyRecord)) {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAuxiliaryBillDetailsEmptyRecord, 'LrChargeHeadId', 'LrChargeHeadId');
        sLoadMsg = "Please enter details";
        ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      }
      else {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAuxiliaryBillDetailsEmptyRecord, 'LrChargeHeadId', 'LrChargeHeadId');
      }



      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oAuxiliaryBillDetailsEmptyRecord)) {
        // sLoadMsg = "Please enter Service SubJobType details";
        //  ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
      }
      else {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAuxiliaryBillDetailsEmptyRecord, 'LrChargeHeadId', 'LrChargeHeadId');
        sLoadMsg = "Selected record is open, data can be modified ";
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }

  }
  // deletedetailrecord(index: number) {
  //   oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.auxiliaryBillDetails);

  // }


deletedetailrecord(index: number) {

  oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
    index,
    oGbThis.oDataEntity.auxiliaryBillDetails
  );

  oGbThis.getTotalReceivedAmount();

  oGbThis.calculateGSTAmount();

  ManageAuxiliaryBillSummary.refreshAuxiliaryBillSummaryData();
}


  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "Auxiliarybillentry";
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
  onClickBackToViewList($event: any) {
    let sRoutePath: string = "AuxiliaryBillList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }


  onApplistDropchange(dp: string) {
    switch (dp) {
      // case 'ITEM_Unit':
      //   const ITEM_Unit = oGbThis.oAppDataLists.ITEM_Unit.find(
      //     (option) => option.Code === oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Code
      //   );
      //   if (ITEM_Unit) {
      //     oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Text = ITEM_Unit.Text;
      //   }
      //   console.log(
      //     'UnitId',
      //     oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Code,
      //     oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Text
      //   );
      //   break;

      case 'ITEM_Unit': {
        const ITEM_Unit = oGbThis.oAppDataLists.ITEM_Unit.find(
          (option: any) =>
            option.Code === oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Code
        );

        if (ITEM_Unit) {
          const detail = oGbThis.oAuxiliaryBillDetailsEmptyRecord;

          // Set selected unit name
          detail.UnitId.Text = ITEM_Unit.Text;

          const unitText = ITEM_Unit.Text?.trim().toLowerCase();
          const qty = Number(detail.Quantity) || 0;
          const rate = Number(detail.Rate) || 0;

          // Flat => Rate only
          // Other Unit => Quantity × Rate
          if (unitText === 'flat') {
            detail.RecievedAmount = rate;
          } else {
            detail.RecievedAmount = qty * rate;
          }
        }

        console.log(
          'UnitId',
          oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Code,
          oGbThis.oAuxiliaryBillDetailsEmptyRecord.UnitId.Text,
          'Received Amount',
          oGbThis.oAuxiliaryBillDetailsEmptyRecord.RecievedAmount
        );

        break;
      }
    }
  }

  getFilteredItem() {
    return oGbThis.oAppDataLists.ITEM_Unit.filter(option => option.Text !== 'Kg' && option.Text !== 'Pound' && option.Text !== 'Tonnes' && option.Text !== 'Km' && option.Text !== 'Miles' && option.Text !== 'Liters' && option.Text !== 'Volume CFT');
  }



}

ManageAuxiliaryBillGcDataActions = {

  // 🔹 Reload combo data
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oDataEntity.auxiliaryBillHead,
      'Customer',
      'CustomerName'
    );
  },

  // 🔹 Allow GC add
  isAllowGcsToAddInNewMode: function (): boolean {
    return true;
  },

  // 🔹 Get non-deleted records
  getNonDeletedAuxiliaryBillDetails: function (): any[] {
    let aDetailsRecords: any[] = [];

    oGbThis.oDataEntity?.auxiliaryBillDetails.forEach(oDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oDetailRow)) {
        aDetailsRecords.push(oDetailRow);
      }
    });

    return aDetailsRecords;
  },

  // 🔹 Check at least one GC exists
  isAuxiliaryBillContainsAtLeastOneGC: function (): boolean {
    let aRecords: any[] =
      oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
        oGbThis.oDataEntity?.auxiliaryBillDetails
      );

    return aRecords.length > 0;
  },

  // 🔹 Get existing LR IDs
  getExistingAuxiliaryBillGcRowIds: function (): string {
    let aRetValue: string[] = [];

    let aDetailsRecords: any[] =
      ManageAuxiliaryBillGcDataActions.getNonDeletedAuxiliaryBillDetails();

    aDetailsRecords.forEach(oRecord => {
      if (oRecord.LrNo?.Code) {
        aRetValue.push(oRecord.LrNo.Code.toString()); // ✅ correct
      }
    });

    return aRetValue.join();
  },

  // 🔹 Check duplicate GC
  isGcNoAlreadyExists: function (oSelectedGcRecord: any): boolean {

    let sLrId: number = parseInt(oSelectedGcRecord.Code);

    let aDetailsRecords: any[] =
      ManageAuxiliaryBillGcDataActions.getNonDeletedAuxiliaryBillDetails();

    return aDetailsRecords.some(oDataRecord =>
      parseInt(oDataRecord.LrNo?.Code) === sLrId
    );
  },

  // 🔹 Add selected GCs
  addSelectedGcsToAuxiliaryBillEntity: function (): void {

    oGbThis.oAppLrDataLists.forEach(oSelectedLr => {

      // ❌ Prevent duplicate
      if (ManageAuxiliaryBillGcDataActions.isGcNoAlreadyExists(oSelectedLr)) {
        return;
      }

      let oNewRecord: any = JSON.parse(
        JSON.stringify(oGbThis.oAuxiliaryBillDetailEmptyRecord)
      );

      oNewRecord.RowId = UtilityService.getRandomRowId();

      // ✅ Correct LR object binding
      oNewRecord.LrNo = oNewRecord.LrNo || {};
      oNewRecord.LrNo.Code = oSelectedLr.Code;
      oNewRecord.Lr_Id = oSelectedLr.Text;

      // Optional (keep if backend needs)
      oNewRecord.LrID = oSelectedLr.Code;
      oNewRecord.LrText = oSelectedLr.Text;

      oNewRecord.LrDate = oSelectedLr.LrCreatedDate;

      oNewRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
      oNewRecord.LrAmount = oSelectedLr.LrAmount;
      oNewRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
      oNewRecord.Quantity = oSelectedLr.Quantity;

      oNewRecord.LrWeight = oSelectedLr.LrTotalWeight;
      oNewRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
      oNewRecord.LrActualWeight = oSelectedLr.LrActualWeight;

      oNewRecord.LrConsignor = oSelectedLr.LrConsinor;
      oNewRecord.LrConsignee = oSelectedLr.LrConsignee;

      oNewRecord.LrFromBranch = oSelectedLr.LrFromBranch;
      oNewRecord.LrToBranch = oSelectedLr.LrToBranch;

      oNewRecord.Discount = oSelectedLr.Discount || 0;
      oNewRecord.CSAmount = oSelectedLr.CSAmount || 0;

      // 🔥 Main calculation
      oNewRecord.RecievedAmount =
        (parseFloat(oSelectedLr.CSAmount) || 0) -
        (parseFloat(oSelectedLr.Discount) || 0);

      oNewRecord.BookingAmount = oSelectedLr.BookingAmount;

      oGbThis.oDataEntity.auxiliaryBillDetails.push(oNewRecord);
    });

    // 🔥 Refresh totals
    ManageAuxiliaryBillSummary.refreshAuxiliaryBillSummaryData();
  },

  // 🔹 Remove GC
  removeSelectedGcFromAuxiliaryBillEntity: function (sTargetId: string): void {

    let nDtlRowId: number = parseInt(sTargetId.split('-')[1], 10);

    let nIndex: number = UtilityService.getDataRecordIndexByRowId(
      nDtlRowId,
      oGbThis.oDataEntity.auxiliaryBillDetails
    );

    if (nIndex === -1) return;

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      nIndex,
      oGbThis.oDataEntity.auxiliaryBillDetails
    );

    // 🔥 Refresh totals
    ManageAuxiliaryBillSummary.refreshAuxiliaryBillSummaryData();
  }

};
ManageAuxiliaryBillSummary = {

  refreshAuxiliaryBillSummaryData: function (): void {

    let oTaxableAmount: number = 0;
    let oMainDiscount: number = 0;
    let oCGST: number = 0;
    let oSGST: number = 0;
    let oIGST: number = 0;
    let oTotalRecievableAmt: number = 0;

    // ✅ Get non-deleted detail records
    let aDetails: any[] =
      ManageAuxiliaryBillGcDataActions.getNonDeletedAuxiliaryBillDetails();

    // 🔥 1. Calculate Charges-based Taxable Amount
    // oTaxableAmount =
    //   oGbThis.oDataEntity?.auxiliaryBillDetails
    //     ?.reduce((sum: number, x: any) => {
    //       return (x.IsAllow == 1 && x.DataState?.DBAction != 3)
    //         ? sum + Number(x.RecievedAmount || 0)
    //         : sum;
    //     }, 0) || 0;
    oTaxableAmount =
      aDetails.reduce((sum: number, x: any) => {
        return sum + Number(x.RecievedAmount || 0);
      }, 0);
    // 🔥 2. Loop for Discount + GST
    aDetails.forEach(item => {
      oMainDiscount += Number(item.Discount) || 0;
      oCGST += Number(item.CGST) || 0;
      oSGST += Number(item.SGST) || 0;
      oIGST += Number(item.IGST) || 0;
    });

    // 🔥 3. Total Calculation
    oTotalRecievableAmt =
      oTaxableAmount + oCGST + oSGST + oIGST - oMainDiscount;

    // 🔥 4. Round Off
    let oRoundUp = Number(oGbThis.oDataEntity.auxiliaryBillHead.RoundUp) || 0;
    oTotalRecievableAmt += oRoundUp;

    // ✅ Assign values
    oGbThis.oDataEntity.auxiliaryBillHead.TotalAmount =
      oTaxableAmount.toFixed(2);

    oGbThis.oDataEntity.auxiliaryBillHead.CGST =
      oCGST.toFixed(2);

    oGbThis.oDataEntity.auxiliaryBillHead.SGST =
      oSGST.toFixed(2);

    oGbThis.oDataEntity.auxiliaryBillHead.IGST =
      oIGST.toFixed(2);

    oGbThis.oDataEntity.auxiliaryBillHead.Discount =
      oMainDiscount.toFixed(2);

    oGbThis.oDataEntity.auxiliaryBillHead.Total_Received_Amount =
      oTotalRecievableAmt.toFixed(2);

  }


};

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
