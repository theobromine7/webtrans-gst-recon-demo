// import { Component, OnInit } from '@angular/core';

// @Component({
//   selector: 'app-paymententryold',
//   templateUrl: './paymententryold.component.html',
//   styleUrls: ['./paymententryold.component.css']
// })
// export class PaymententryoldComponent implements OnInit {

//   constructor() { }

//   ngOnInit(): void {
//   }

// }
//import { Component, OnInit } from '@angular/core';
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
import { ChangeDetectorRef } from '@angular/core';

//import { UTIL } from 'path-to-utils';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, CoreSessionData, CoreSessionService, MsgType } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
let sGbComponentId = 'LGT_PAYMENTRECEIPT_OLD';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-paymententryold',
  templateUrl: './paymententryold.component.html',
  styleUrls: ['./paymententryold.component.css']
})
// export class PaymententryoldComponent
export class PaymententryoldComponent implements OnInit {
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private cdRef: ChangeDetectorRef) { }
  @ViewChildren('ChequeBankLedger,Transporter,Party,Location,btnSelectRecieptBtnAdd,Buisness,Vehicle,Customer,btnSelectPendingForInvoice,btnOnAccountSettledAmtforpayment', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsga: string = '';
  sUxMsgModea: string = '';
  //Currentdatetime: string = '';
  transformedDetails: any[] = []
  AccountRefDetails: any[] = []
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewPart: boolean = true;
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  isEditMode: boolean = false;

  // Totals (to match backend model fields)
  TAmount: number = 0;
  TTds: number = 0;
  TReceivedAmount: number = 0;
  TDeduction: number = 0;
  TGrossTotal: number = 0;
  TBalanceAmount: number = 0;
  ReceiptTypeObj = { Code: 'CASH', Text: 'Cash' }
  DetailEmptyRecord: any = {};
  DeductionMapingEmptyRecord: any = {};
  AccReferenceEmptyRecord: any = {};
  BillReceiptDate: Date;

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

      oGbThis.getEntryPageData();
      oGbThis.calculateTotals();
    });
  }
  get isOnAccountEditMode(): boolean {
    return this.isEditMode && this.oDataEntity?.paymentReceiptHead?.OnAccount === true;
    //oDataEntity.paymentReceiptHead.OnAccount
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_PAYMENT_PRINT_URL",
      "AppListRefNames": "BILL_RECEIPT_TYPES,DEDUCTION_REASON",
      "EntityRowId": sGbEntityRowId
    }
    oGbThis.oRestApiService.getPostApiResponse('LGT_PAYMENTRECEIPT_OLD', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("Data", oGbThis.oDataEntity);
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.billDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      console.log("DetailEmptyRecord", oGbThis.sDetailEmpty)
      oGbThis.sDeductionEmpty = oApiResponse.DataOutPackets["DeductionMapingEmptyRecord"];
      oGbThis.MDeductionMapingEmptyRecord = JSON.parse(oGbThis.sDeductionEmpty);
      console.log("DeductionMapingEmptyRecord", oGbThis.sDeductionEmpty)
      oGbThis.sOnAccountRefEmpty = oApiResponse.DataOutPackets["AccReferenceEmptyRecord"];
      oGbThis.AmtAccReferenceEmptyRecord = JSON.parse(oGbThis.sOnAccountRefEmpty);
      console.log("AccReferenceEmptyRecord", oGbThis.sOnAccountRefEmpty)
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.DeductionMapingEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.AccReferenceEmptyRecord.RowId = UtilityService.getRandomRowId();

      //SessionData
      oGbThis.oDataEntity.paymentReceiptHead.BillRecForBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      oGbThis.oDataEntity.paymentReceiptHead.BillRecForBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

      oGbThis.oDataEntity.paymentReceiptHead.BusAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
      oGbThis.oDataEntity.paymentReceiptHead.BusAccount.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;

      oGbThis.oDataEntity.paymentReceiptHead.BusDepartment.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
      oGbThis.oDataEntity.paymentReceiptHead.BusDepartment.Text = oGbThis.oLogisticSessionData.LoginDept.Text;

      oGbThis.oDataEntity.paymentReceiptHead.BillCreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.paymentReceiptHead.BillCreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      oGbThis.calculateTotals();
      if (sGbEntityRowId === '-1') {
        oGbThis.isEditMode = false; // NEW mode
      } else {
        oGbThis.isEditMode = true;  // EDIT mode
      }
      if (sGbEntityRowId === '-1') {
        const fullDateTimeBIll = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.paymentReceiptHead.BillDate);
        oGbThis.oDataEntity.paymentReceiptHead.BillDate = fullDateTimeBIll.split('T')[0];
        oGbThis.oDataEntity.paymentReceiptHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.paymentReceiptHead.EntryDate);
        ManageMsgPanel.showScreenMessage('info', 'Please Create new Payment receipt entry', oGbThis);
        const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(option => option.Text === 'Cash');
        if (defaultOptionnormal) {
          oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Text = defaultOptionnormal.Text;
        }
      }
      else {
         const fullDateTimeBIll = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.paymentReceiptHead.BillDate);
        oGbThis.oDataEntity.paymentReceiptHead.BillDate= fullDateTimeBIll.split('T')[0];
        oGbThis.oDataEntity.paymentReceiptHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.paymentReceiptHead.EntryDate);
        ManageMsgPanel.showScreenMessage('info', 'Existing data load on page', oGbThis);


      }
      oGbThis.processPaymentModeEnableDisableDataMatrix();
      // oGbThis.processIsFinalEnableDisableDataMatrix();

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  lIsOnAccount: boolean = false;
  // onToggleOnAccount(): void {
  //   if (this.lIsOnAccount) {
  //     // Clear PaymentReceiptDetails array
  //     oGbThis.oDataEntity.PaymentReceiptDetails = [];
  //     // Reset all totals to 0
  //     this.TAmount = 0;
  //     this.TReceivedAmount = 0;
  //     this.TTds = 0;
  //     this.TDeduction = 0;
  //   }
  // }
  onOnAccountToggle(isChecked: boolean) {
    if (isChecked) {
      // Clear the bill grid
      this.oDataEntity.PaymentReceiptDetails = [];
      // Reset total fields
      this.TAmount = 0;
      this.TReceivedAmount = 0;
      this.TTds = 0;
      this.TDeduction = 0;
      this.TGrossTotal = 0;
      this.TBalanceAmount = 0;

      this.oDataEntity.onAccountReferences = [];
    }

    else {
      // Clear On Account Amount when unchecked
      this.oDataEntity.paymentReceiptHead.OnAccountAmount = 0;
      // (Optional) Clear On Account Settled Amount too if needed
      // this.oDataEntity.billReceiptHead.OnAccountSettledAmt = 0;
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    
    let sRoutePath: string = "PaymentEntry_o";
    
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
  isCancelDisabled(): boolean {
    const data = this.oDataEntity.paymentReceiptHead;
  //oLhsDataEntity.lhsHead
  if (data.RowId < 1) {
    return true;
  }
    // if (data?.Status?.Text?.toLowerCase() === 'initiated') {
    //   return false;
    // }
     if (data?.Status?.Text?.toLowerCase() === 'cancel') {
      return true;
    }
     if (data?.Status?.Text?.toLowerCase() != 'approved') {
      return false;
    }
    //
    if (data?.Status?.Text?.toLowerCase() === 'approved' && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text.toLowerCase() != 'admin') {
      return true;
    }

     if (data?.Status?.Text?.toLowerCase() === 'approved' && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text.toLowerCase() === 'admin') {
      return false;
    }

  
    
  
    
    return true;
  }
    isSubmittingcancel: boolean = false;

  CancelPayment(oEvent: any): void {

    if (this.isSubmittingcancel) return;
  
    
    const confirmMsg = 'Are you sure you want to cancel this Payment Entry?';
  
    if (!confirm(confirmMsg)) {
      return; 
    }
  
    this.isSubmittingcancel = true;
  
    let sContext = 'executesp';
  
    const oInputParms: any = {
      
      nRowId: oGbThis.oDataEntity.paymentReceiptHead.RowId,
      case: 1,//0 for payment 
    };
  
    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_Cancel_Payment_Receipt',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'true'
    };
  
    console.log('oDataInPackets', oInputParms);
  
    
    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
  
        if (oApiResponse.Result < 0) {
          oGbThis.oUxMsgService.showUxMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            oGbThis
          );
          oGbThis.isSubmittingcancel = false;
          return;
        }
  
        const resultData = oApiResponse?.oDataOutPackets?.Result1 || [];
  
       
        let dialogTitle = 'Cancel Payment Entry';
        let dialogMessage = 'Payment Entry cancelled successfully!';
  
        oGbThis.oComboDialogService
          .openInfoDialog('Success', dialogTitle, dialogMessage, ['ok'])
          .afterClosed()
          .subscribe(() => {
  
            if (sGbEntityRowId === '-1') {
              oGbThis.onClickGoToNewEntry(oEvent,'-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent,oGbThis.oDataEntity.paymentReceiptHead.RowId);
            }
          });
  
        oGbThis.rowData = resultData;
        oGbThis.isSubmittingcancel = false;
      }
    );
  }
  Managepresavevalidation(): string {
    let msg = "";
    const paymentReceiptHead = oGbThis.oDataEntity.paymentReceiptHead;
    const PaymentReceiptDetails = oGbThis.oDataEntity.PaymentReceiptDetails || [];
    const activeRecords = PaymentReceiptDetails.filter(detail => detail.DataState?.DBAction !== 3);

    if (!paymentReceiptHead?.Customer?.Code || paymentReceiptHead.Customer.Code === '-1') {
      msg += "Please select Party, ";
    }

    if (!paymentReceiptHead?.ReceiptTypeObj?.Code || paymentReceiptHead.ReceiptTypeObj.Code === '-1') {
      msg += "Please select Receipt Mode, ";
    }

    
    const isOnAccountSelected = !!paymentReceiptHead?.OnAccount; // true if checkbox is checked
    if (!isOnAccountSelected && activeRecords.length === 0) {
      msg += "Please select at least one Bill in Receipt Details, ";
    }

    //  New validation: If OnAccount is ticked, OnAccountAmount is compulsory
    if (isOnAccountSelected) {
      const onAccountAmount = Number(paymentReceiptHead?.OnAccountAmount ?? 0);
      if (onAccountAmount <= 0) {
        msg += "Please enter On Account Amount, ";
      }
    }

    // Bill-wise validations (no repeated messages)
    let missingReceivedAmount = false;
    let receivedMoreThanBill = false;
    let tdsMoreThanReceived = false;
    let deductionMoreThanReceived = false;
    let missingDeductionReason = false;
    let missingDeduction = false;
    let negativeValues = false;
    let totalvaluespass = false;

    for (let i = 0; i < activeRecords.length; i++) {
      const rec = activeRecords[i];
      const receivedAmount = Number(rec.ReceivedAmount ?? 0);
      const billAmount = Number(rec.Amount ?? 0);
      const tds = Number(rec.Tds ?? 0);
      const deduction = Number(rec.Deduction ?? 0);


      // New validation: negative values not allowed
      if (receivedAmount < 0 || tds < 0 || deduction < 0) {
        negativeValues = true;
      }
      if (!receivedAmount || receivedAmount <= 0) {
        missingReceivedAmount = true;
      }
     if ( billAmount < (receivedAmount + tds + deduction ))
     {
       totalvaluespass= true;
     }
      if (receivedAmount > billAmount) {
        receivedMoreThanBill = true;
      }

      if (tds > receivedAmount) {
        tdsMoreThanReceived = true;
      }

      // if (deduction > receivedAmount) {
      //   deductionMoreThanReceived = true;
      // }
      if (negativeValues) {
        msg += `Received Amount, TDS, or Deduction cannot be negative, `;
      }
      //  Rule 1: If Deduction > 0 then DeductionReason is required
      if (deduction > 0 && (!rec.DeductionReason || rec.DeductionReason.Code === '-1')) {
        missingDeductionReason = true;
      }

      //  Rule 2: If DeductionReason is selected then Deduction must be > 0
      if (rec.DeductionReason && rec.DeductionReason.Code !== '-1' && deduction <= 0) {
        missingDeduction = true;
      }
    }

    // Append messages only once per error type
    if (missingReceivedAmount) {
      msg += `Please enter Received Amount, `;
    }
    if (receivedMoreThanBill) {
      msg += `Received Amount cannot be more than Amount, `;
    }
    if (tdsMoreThanReceived) {
      msg += `TDS cannot be more than Received Amount, `;
    }
    //

 if (totalvaluespass) {
    
      msg += `(Received Amt + Tds + deduction) should be less that Total Payable, `;
    }

    // if (deductionMoreThanReceived) {
    //   msg += `Deduction cannot be more than Received Amount, `;
    // }

    if (missingDeductionReason) {
      msg += `Please select Deduction Reason, `;
    }
    if (missingDeduction) {
      msg += `Please enter Deduction `;
    }


    
    if (paymentReceiptHead?.BillDate && paymentReceiptHead?.EntryDate) {

      const entryDate = this.parseDate(paymentReceiptHead.EntryDate);
      const billDate = this.parseDate(paymentReceiptHead.BillDate);
      const today = this.getTodayDateOnly();

      if (!entryDate || !billDate) {
        msg += `Invalid date format, `;

      }

      //  BillDate should not be greater than Receipt Date
      if (entryDate < billDate) {
        msg += `Bill Date cannot be greater than Receipt Date, `;
      }

      //  BillDate should not be in future
      if (billDate > today) {
        msg += `Bill Date cannot be a future date, `;
      }
    }

    //  New validation: SettledAmount cannot be greater than OnAccountAmount
    if (oGbThis.oDataEntity.onAccountReferences) {
      let settledMoreThanOnAcc = false;

      for (let i = 0; i < oGbThis.oDataEntity.onAccountReferences.length; i++) {
        const ref = oGbThis.oDataEntity.onAccountReferences[i];
        const onAccAmt = Number(ref.OnAccountAmount ?? 0);
        const settledAmt = Number(ref.settledAmount ?? 0);

        if (settledAmt > onAccAmt) {
          settledMoreThanOnAcc = true;
          break;
        }
      }

      if (settledMoreThanOnAcc) {
        msg += "Settled Amount cannot be greater than On Account Amount, ";
      }
    }





    //  New validation: if Receipt Mode is "Cheque" or "CARDSWAP"
    const receiptMode = paymentReceiptHead?.ReceiptTypeObj?.Text?.trim()?.toUpperCase();
    if (receiptMode === "CHEQUE" || receiptMode === "RTGS" || receiptMode === "NEFT" || receiptMode === "PHONE_PAY") {
      if (
        !paymentReceiptHead?.ChequeBankLedger?.Code ||
        paymentReceiptHead.ChequeBankLedger.Code === '-1' ||
        paymentReceiptHead.ChequeBankLedger.Code === ''
      ) {
        msg += "Please Select Bank Ledger, ";
      }

      if (!paymentReceiptHead?.ChequeDate) {
        msg += "Cheque Date, ";
      }
      if (!paymentReceiptHead?.TransactionNumber || paymentReceiptHead.TransactionNumber.trim() === '') {
        msg += "Transaction Number, ";
      }
      if (!paymentReceiptHead?.ChequeNumber || paymentReceiptHead.ChequeNumber.trim() === '') {
        msg += " Cheque Number, ";
      }


    }
    //  New validation: No negative Balance allowed
    const hasNegativeBalance = oGbThis.oDataEntity.PaymentReceiptDetails.some(
      detail => (Number(detail.Balance) || 0) < 0
    );

    if (hasNegativeBalance) {
      msg += "Balance amount cannot be negative ";
    }
    return msg.trim();
  }
  parseDate(dateStr: string): Date | null {
    if (!dateStr) return null;

    // detect separator
    const parts = dateStr.split(/[\/\-]/);

    if (parts.length !== 3) return null;

    let day: number, month: number, year: number;

    //  Handle both formats
    if (parts[0].length === 4) {
      // yyyy-MM-dd
      year = +parts[0];
      month = +parts[1] - 1;
      day = +parts[2];
    } else if (+parts[0] > 12) {
      // dd/MM/yyyy
      day = +parts[0];
      month = +parts[1] - 1;
      year = +parts[2];
    } else {
      // MM/dd/yyyy
      month = +parts[0] - 1;
      day = +parts[1];
      year = +parts[2];
    }

    return new Date(year, month, day);
  }
  getTodayDateOnly(): Date {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), now.getDate());
  }
  isSubmitting1: boolean = false;
  onSubmitForm1(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraphpayment",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.paymentReceiptHead);
    let operationMessage = lIsNewDataEntity
      ? "Record saved successfully"
      : "Record updated successfully";
    const invalidField = oGbThis.Managepresavevalidation();
    //sValidationsFailedMsg = oGbThis.ManagePresaveValidations();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    else if (confirm('Are you sure you want to Save Entry?')) {
      console.log("Post Data", oDataInPackets);
      console.log("Data", oGbThis.oDataEntity);
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        oGbThis.oComboDialogService.openInfoDialog(
          lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
          lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
          oApiResponse.DataOutPackets["StatusMsg"],
          ['ok']
        ).afterClosed().subscribe(() => {
          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
          } else {
            console.log("datapass", oApiResponse)
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
            if (sGbEntityRowId == '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            }
            else { oGbThis.onClickGoToNewEntry(oEvent, updatedrowid); }
            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
            if (lIsNewDataEntity) {
              ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
              // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);

            } else {
              ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            }
            //oGbThis.onClickGoToLhsList();
          }
        });
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }
  isSubmitting: boolean = false;

  onSubmitForm(oEvent: any, status?: string): void {
    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    //  APPROVE CONDITION
    if (status === 'Approved') {
      const approveConfirm = confirm('Are you sure you want to Approve This Entry?');
      if (!approveConfirm) {
        this.isSubmitting = false;
        return;
      }

      // 👉 Set Approved Status
      oGbThis.oDataEntity.paymentReceiptHead.Status.Code = 999539110;
      oGbThis.oDataEntity.paymentReceiptHead.Status.Text = 'Approved';
      oGbThis.oDataEntity.paymentReceiptHead.IsFinal = 1;
    }

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraphpayment",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.paymentReceiptHead
      );

    const invalidField = oGbThis.Managepresavevalidation();

    //  VALIDATION
    if (invalidField !== "") {
      // ManageMsgPanel.showScreenMessage(
      //   MsgType.Error,
      //   `Please select ${invalidField}`,
      //   'head'
      // );
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);

      this.isSubmitting = false;
      return;
    }

    //  SAVE CONFIRM (only if NOT approve)
    if (status !== 'Approved' && !confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = false;
      return;
    }

    console.log("Post Data", oDataInPackets);
    console.log("Data", oGbThis.oDataEntity);

   
    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const statusMessage = oApiResponse.DataOutPackets?.StatusMsg || 'Operation completed';

        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          // ManageMsgPanel.showScreenMessage(
          //   MsgType.Error,
          //   statusMessage,
          //   'head'
          // );
          ManageMsgPanel.showScreenMessage('error', statusMessage, oGbThis);
          oGbThis.oDataEntity.paymentReceiptHead.Status.Code = -1;
          oGbThis.oDataEntity.paymentReceiptHead.Status.Text = 'Initiated';
          oGbThis.oDataEntity.paymentReceiptHead.IsFinal = 0;
          this.isSubmitting = false;
          return;
        }

        
        oGbThis.oComboDialogService.openInfoDialog(
          lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
          lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
          statusMessage,
          ['ok']
        ).afterClosed().subscribe(() => {

          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          if (sGbEntityRowId == '-1') {
            oGbThis.onClickGoToNewEntry(oEvent, '-1');
          } else {
            oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
          }

          // ManageMsgPanel.showScreenMessage(
          //   MsgType.Info,
          //   statusMessage,
          //   'head'
          // );
          ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

          this.isSubmitting = false;
        });
      }
    );
  }
  validateMaxLength(event: KeyboardEvent, maxLength: number): boolean {
    let input = event.target as HTMLInputElement;
    if (input.value.length >= maxLength) {
      event.preventDefault(); // Prevent entering more characters
      return false;
    }
    return true;
  }


  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    //ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.paymentReceiptHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    //ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);


  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectBillRecieptPayment':
        oSearchDataSpec.CustomSearchParms['PartyRowId'] = oGbThis.oDataEntity.paymentReceiptHead.Customer.Code;
        oSearchDataSpec.CustomSearchParms['BranchRowId'] = oSessionData.LoginBranch.Code;

        const excludeCodes = (oGbThis.oDataEntity.PaymentReceiptDetails || []).map(detail => detail.ChallanId?.Code).filter(Code => Code).join(',');

        // Set into custom search params, fallback to '-1' if no codes found
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';
        console.log("ExcludeCode", excludeCodes)
        break;

      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
       oSearchDataSpec.CustomSearchParms['paymode'] = oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Code;

        break;

      case 'SelectOnAccountRefrenceForPayment':
        oSearchDataSpec.CustomSearchParms['nCustRowId'] = oGbThis.oDataEntity.paymentReceiptHead.Customer.Code;

        const excludeCodesforamt = (oGbThis.oDataEntity.onAccountReferences
          || []).map(detail => detail.OnaccountReceiptId?.Code).filter(Code => Code).join(',');

        // Set into custom search params, fallback to '-1' if no codes found
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodesforamt || '-1';
        console.log("ExcludeCode", excludeCodesforamt)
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
      case 'select_Party_Payment_vendor':
        oGbThis.oDataEntity.paymentReceiptHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.paymentReceiptHead.Customer.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'Party';
        break;
      case 'SelectBankForBill':
        oGbThis.oDataEntity.paymentReceiptHead.ChequeBankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.paymentReceiptHead.ChequeBankLedger.Text = aSelectedRecords[0].Text;
        //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
        sComboTargetId = 'ChequeBankLedger';
        break;
      case 'SelectBillRecieptPayment':
        oGbThis.transformedDetails = [];
        aSelectedRecords.forEach(oSelectedRecord => {

          let oPaymentDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.billDetailEmptyRecord));
          oPaymentDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oPaymentDetailEmptyRecord.ChallanId.Code = oSelectedRecord.Code;
          oPaymentDetailEmptyRecord.ChallanId.Text = oSelectedRecord.Text;
          oPaymentDetailEmptyRecord.PayType.Code = '1001';
          oPaymentDetailEmptyRecord.BillAmount = oSelectedRecord['amount'];

          oPaymentDetailEmptyRecord.Amount = oSelectedRecord['Amount'];
          oPaymentDetailEmptyRecord.Balance = oSelectedRecord['Balance'];
          oPaymentDetailEmptyRecord.ReceivedAmount = oSelectedRecord['Amount'];
          oPaymentDetailEmptyRecord.Branch = oSelectedRecord['Chal_createdby_branch_BRANCH_NAME'];
          oPaymentDetailEmptyRecord.Tds = oSelectedRecord['tds'];
          oPaymentDetailEmptyRecord.ExcessAmount = oSelectedRecord['excess_amt'];
          oPaymentDetailEmptyRecord.Deduction = oSelectedRecord['deduction'];
          oGbThis.oDataEntity.PaymentReceiptDetails.push(oPaymentDetailEmptyRecord);

          console.log("Updated Invoice Details:", oGbThis.oDataEntity.PaymentReceiptDetails);
        });
        setTimeout(() => {
          oGbThis.calculateTotals(); // Call your totals method
        }, 0);
        sComboTargetId = 'btnSelectRecieptBtnAdd';
        break;

      case 'SelectOnAccountRefrenceForPayment':
        oGbThis.AccountRefDetails = [];
        aSelectedRecords.forEach(oSelectedRecord => {
          let oAccRefDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.AmtAccReferenceEmptyRecord));
          oAccRefDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

          oAccRefDetailEmptyRecord.TotalOnAccAmount = oSelectedRecord['OnAccountAmt'];

          oAccRefDetailEmptyRecord.OnAccountAmount = oSelectedRecord['OnAccountAmount'];
          oAccRefDetailEmptyRecord.settledAmount = oSelectedRecord['OnAccountAmount'];

          oAccRefDetailEmptyRecord.OnaccountReceiptId.Code = oSelectedRecord.Code;
          oAccRefDetailEmptyRecord.OnaccountReceiptId.Text = oSelectedRecord.BillNumber;
          //oAccRefDetailEmptyRecord.OnaccountReceiptId = oSelectedRecord['OnaccountReceiptId'];
          oAccRefDetailEmptyRecord.BillReceiptDate = oSelectedRecord.BillReceiptDate;
          oAccRefDetailEmptyRecord.BalanceAmountOnAcc = oSelectedRecord['OnAccountAmt'];

          oGbThis.oDataEntity.onAccountReferences.push(oAccRefDetailEmptyRecord);

          console.log("OnAccountrefdetails:", oGbThis.oDataEntity.onAccountReferences);
        });


        sComboTargetId = 'btnOnAccountSettledAmtforpayment';
        break;
      default:
    }
  }


  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'select_Party_Payment_vendor':
        oGbThis.oDataEntity.paymentReceiptHead.Customer = oEmptyFk;
        sFieldName = 'Party';
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.paymentReceiptHead.ChequeBankLedger = oEmptyFk;
        sFieldName = 'ChequeBankLedger';
        break;

      default:
    }

    return oPageFkFieldsKeys;
  }

  get isPartyDisabled(): boolean {
    return oGbThis.oDataEntity?.PaymentReceiptDetails?.length > 0;
  }

  calculateOnAccountTotals(): void {
    this.oDataEntity.onAccountReferences.forEach(ref => {
      const amount = Number(ref.OnAccountAmount) || 0;
      const settled = Number(ref.settledAmount) || 0;

      // Store calculated balance
      ref.BalanceAmountOnAcc = amount - settled;

      // Store original amount
      ref.AmountOnAcc = amount;
    });
  }
  calculateTotals(): void {
    // Reset totals
    this.TAmount = 0;
    this.TTds = 0;
    this.TReceivedAmount = 0;
    this.TDeduction = 0;
    this.TGrossTotal = 0;
    this.TBalanceAmount = 0;

    oGbThis.oDataEntity.PaymentReceiptDetails.forEach(detail => {
      const amount = Number(detail.Amount) || 0;
      const received = Number(detail.ReceivedAmount) || 0;
      const tds = Number(detail.Tds) || 0;
      const deduction = Number(detail.Deduction) || 0;
      const excess = Number(detail.ExcessAmount) || 0;

      // Calculate and update balance for each record
      // detail.Balance = amount - (received + tds + deduction + excess);
      detail.Balance = amount - (received + tds + deduction);

      //detail.Balance = Math.max(0, amount - (received + tds + deduction + excess));

      // Sum totals
      this.TAmount += amount;
      this.TTds += tds;
      this.TReceivedAmount += (received + excess); // as per requirement
      this.TDeduction += deduction;
      this.TGrossTotal += (received + excess + tds + deduction); // as per requirement
      this.TBalanceAmount += detail.Balance;
    });
    // Assign totals to paymentReceiptHead if needed
    oGbThis.oDataEntity.paymentReceiptHead.TAmount = this.TAmount;
    oGbThis.oDataEntity.paymentReceiptHead.TTds = this.TTds;
    oGbThis.oDataEntity.paymentReceiptHead.TReceivedAmount = this.TReceivedAmount;
    oGbThis.oDataEntity.paymentReceiptHead.TDeduction = this.TDeduction;
    oGbThis.oDataEntity.paymentReceiptHead.TBalanceAmount = this.TBalanceAmount;
    oGbThis.oDataEntity.paymentReceiptHead.TGrossTotal = this.TGrossTotal;
  }
  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PaymentReceiptDetails);
    }
  }
  onRemoveRefDetails(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.onAccountReferences);
    }
  }
  onFormChangeEvent(oEvent: any) {
  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "PaymentViewList_o";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }


  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    //const isFinal = oGbThis.oDataEntity?.paymentReceiptHead?.IsFinal;

    const receiptTypeText = oGbThis.oDataEntity?.paymentReceiptHead?.ReceiptTypeObj?.Text;
    const isCashOrCredit = receiptTypeText === 'Cash' || receiptTypeText === 'Credit';

    //  if (isFinal) {
    // 	return true;
    //  }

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

     let aGdmDetailsRecords: any[] = [];

    oGbThis.oDataEntity.onAccountReferences.forEach(oGdmDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
        aGdmDetailsRecords.push(oGdmDetailRow);
      }
    });

   // return aGdmDetailsRecords;
    let aGdmDetailsRecords1: any[] = [];

    oGbThis.oDataEntity.PaymentReceiptDetails.forEach(oGdmDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
        aGdmDetailsRecords1.push(oGdmDetailRow);
      }
    });

    if(aGdmDetailsRecords1.length >0 || aGdmDetailsRecords.length > 0){
       switch (sControlId) {
        case 'Party':
       
          lRetValue = true;
          break;
        default:
          lRetValue = false;
          break;
      }
    }
 
    if (sControlId === 'ChequeBankLedger') {
      oGbThis.oComboDialogService.enableOrDisableComboInputs(
        'ChequeBankLedger',
        !lRetValue   // true = enable , false = disable
      );
    }
      if (sControlId === 'Party') {
      oGbThis.oComboDialogService.enableOrDisableComboInputs(
        'Party',
        !lRetValue   // true = enable , false = disable
      );
    }
    return lRetValue;
  }



  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.paymentReceiptHead?.IsDisable);
    console.log('Disable flag:', nIsDisable);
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
      this.oDataEntity.paymentReceiptHead.ChequeBankLedger = { Text: '' };
      this.oDataEntity.paymentReceiptHead.ChequeDate = null;
      this.oDataEntity.paymentReceiptHead.TransactionNumber = '';
      this.oDataEntity.paymentReceiptHead.ChequeNumber = '';
      this.oDataEntity.paymentReceiptHead.POSId = '';
    }
  }
  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Text = BILL_RECEIPT_TYPES.Text;
        }
        console.log('Mode', oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Code, oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Text);
        break;

      case 'DEDUCTION_REASON':
        const DEDUCTION_REASON = oGbThis.oAppDataLists.DEDUCTION_REASON.find(
          (option) => option.Code === oGbThis.Reciept.DeductionReason.Code
        );
        if (DEDUCTION_REASON) {
          oGbThis.oGbThis.Reciept.DeductionReason.Text = DEDUCTION_REASON.Text;
        }
        console.log('Deduction Reason', oGbThis.Reciept.DeductionReason.Code, oGbThis.Reciept.DeductionReason.Text);
        break;
    }
  }

  onPrintReceiptClick(oEntityInfo: any): void {
    console.log('onPrintReceiptClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.paymentReceiptHead.BillNumber : oEntityInfo.BillNumber;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_PAYMENT_PRINT_URL'],

      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    console.log('onPrintReceiptClick', sPrintUrl);

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginUser.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginBranch.Text);

    // oGbThis.addDebugInfo('PrintURL',sPrintUrl);
    window.open(sPrintUrl);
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