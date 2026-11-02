import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
//import { RafaiMimetypeHandlar } from '@RwfFramework/';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

import { MatDialog } from '@angular/material/dialog';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';
import { ChangeDetectorRef } from '@angular/core';

let oGbCreditInvoiceEnableDisableDataMatrix: any = {};

let sGbComponentId = 'LGT_RECEIPT';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let oGbLhsEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-receiptentry',
  templateUrl: './receiptentry.component.html',
  styleUrls: ['./receiptentry.component.css']
})
export class ReceiptentryComponent implements OnInit {
  constructor(private dialog: MatDialog,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private cd: ChangeDetectorRef
  ) { }
  @ViewChildren('ChequeBankLedger,AssigneePerson,Transporter,Party,Location,btnSelectRecieptBtnAdd,Buisness,Vehicle,Customer,btnSelectPendingForInvoice,btnOnAccountSettledAmt', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;

  selectedFiles: File[] = [];
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = ''; sUxMsgMode_bulk: string = '';
  sUxMsg: string = ''; sUxMsgbulk: string = '';
  sUxMsgMode: string = '';
  transformedDetails: any[] = []
  AccountRefDetails: any[] = []
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewPart: boolean = true;
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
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
  RateDate: Date;
  ISVarFinal: boolean = false;
  sActiveDataTab: string = 'ReceiptEntry';
  //isEditMode = true;
  isEditMode: boolean = false;
  isshowaccept: boolean = false;
  AttachmentDetailEmptyRecord: any;
  sAttachmentDetailEmpty: string;
  ReceiptDeductionEmptyRecord: any = {};
  deductionChargeHeads: any[] = [];
  deductionDialogOpen: boolean = false;
  deductionDialogBill: any = null;
  deductionDraftRows: any[] = [];
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      if (sGbEntityRowId === '-1') {
        this.isEditMode = false; // NEW mode
      } else {
        this.isEditMode = true;  // EDIT mode
      }
      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData();
      oGbThis.calculateTotals();
     // oGbThis.calculateOnAccountTotals();

    });
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_HOME_CURRENCY,LGT_RECEIPT_PRINT_URL,LGT_IS_DEDUCTION_CHARGEWISE_RECEIPT",
      "AppListRefNames": "BILL_RECEIPT_TYPES,DEDUCTION_REASON,LGT_RECEIPT_PRINT_URL,CURRENCY,RECEIPT_STATUS",
      "EntityRowId": sGbEntityRowId
    }
    //oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    oGbThis.oRestApiService.getPostApiResponse('LGT_RECEIPT', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("Data", oGbThis.oDataEntity);
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.billDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      console.log("DetailEmptyRecord", oGbThis.sDetailEmpty)
      console.log(" oGbThis.oAppDataLists",  oGbThis.oAppDataLists)

      oGbThis.sDeductionEmpty = oApiResponse.DataOutPackets["DeductionMapingEmptyRecord"];
      oGbThis.MDeductionMapingEmptyRecord = JSON.parse(oGbThis.sDeductionEmpty);
      console.log("DeductionMapingEmptyRecord", oGbThis.sDeductionEmpty)
      oGbThis.sOnAccountRefEmpty = oApiResponse.DataOutPackets["AccReferenceEmptyRecord"];
      oGbThis.AmtAccReferenceEmptyRecord = JSON.parse(oGbThis.sOnAccountRefEmpty);
      console.log("AccReferenceEmptyRecord", oGbThis.sOnAccountRefEmpty)
      oGbThis.sAttachmentDetailEmpty = oApiResponse.DataOutPackets["AttachmentDetailEmptyRecord"];
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      oGbThis.ReceiptDeductionEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ReceiptDeductionEmptyRecord"] || '{}');
      oGbThis.deductionChargeHeads = JSON.parse(oApiResponse.DataOutPackets["DeductionChargeHeads"] || '[]');
      oGbThis.oDataEntity.receiptDeductions = oGbThis.oDataEntity.receiptDeductions || [];
      oGbThis.oDataEntity.IsChargeWiseDeductionEnabled = oGbThis.isReceiptChargeWiseDeductionEnabled();
      console.log(" oGbThis.AttachmentDetailEmptyRecord", oGbThis.AttachmentDetailEmptyRecord);

      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.DeductionMapingEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.AccReferenceEmptyRecord.RowId = UtilityService.getRandomRowId();

      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.billReceiptHead.Attachmentid = UtilityService.getRandomRowId();
        console.log(" oGbThis.oDataEntity.billReceiptHead.Attachmentid", oGbThis.oDataEntity.billReceiptHead.Attachmentid)
      }
      if ((!oGbThis.oDataEntity.receiptAttachment ||
        oGbThis.oDataEntity.receiptAttachment.length === 0) && sGbEntityRowId != '-1') {
        oGbThis.oDataEntity.billReceiptHead.Attachmentid = oGbThis.oDataEntity.billReceiptHead.BillNumber;
        console.log(" oGbThis.oDataEntity.billReceiptHead.Attachmentid", oGbThis.oDataEntity.billReceiptHead.Attachmentid)
      }
      //SessionData
      oGbThis.oDataEntity.billReceiptHead.BillRecForBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      oGbThis.oDataEntity.billReceiptHead.BillRecForBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

      oGbThis.oDataEntity.billReceiptHead.BusAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
      oGbThis.oDataEntity.billReceiptHead.BusAccount.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;

      oGbThis.oDataEntity.billReceiptHead.BusDepartment.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
      oGbThis.oDataEntity.billReceiptHead.BusDepartment.Text = oGbThis.oLogisticSessionData.LoginDept.Text;

      oGbThis.oDataEntity.billReceiptHead.BillCreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.billReceiptHead.BillCreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

      console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)

      oGbThis.calculateTotals();
      if (sGbEntityRowId === '-1') {
        //oGbThis.oDataEntity.billReceiptHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.billReceiptHead.EntryDate);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.billReceiptHead.EntryDate);
        oGbThis.oDataEntity.billReceiptHead.EntryDate = fullDateTime.split('T')[0];
        const fullDateTimeBIll = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.billReceiptHead.BillDate);
        oGbThis.oDataEntity.billReceiptHead.BillDate = fullDateTimeBIll.split('T')[0];
        ManageMsgPanel.showScreenMessage('info', ' Please enter data to create new entry', oGbThis);
        const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(option => option.Text === 'Cash');
        if (defaultOptionnormal) {
          oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Text = defaultOptionnormal.Text;
        }

       
        
        
 
        const defaultOption = oGbThis.oAppDataLists.RECEIPT_STATUS.find(option => option.Text === 'Initiated');
        if (defaultOption) {
          oGbThis.oDataEntity.billReceiptHead.Status.Code = defaultOption.Code;
          oGbThis.oDataEntity.billReceiptHead.Status.Text = defaultOption.Text;
        }
      }
      else {
        //oGbThis.oDataEntity.billReceiptHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.billReceiptHead.EntryDate);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.billReceiptHead.EntryDate);
        oGbThis.oDataEntity.billReceiptHead.EntryDate = fullDateTime.split('T')[0];
        const fullDateTimeBIll = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.billReceiptHead.BillDate);
        oGbThis.oDataEntity.billReceiptHead.BillDate = fullDateTimeBIll.split('T')[0];
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);
      }

      oGbThis.processPaymentModeEnableDisableDataMatrix();
      oGbThis.processIsFinalEnableDisableDataMatrix();
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  onManualChange() {
    // just trigger change detection
   
    if(oGbThis.oDataEntity.billReceiptHead.IsSuperBillingParty){
      oGbThis.oDataEntity.billReceiptHead.IsSuperBillingParty=1;

    }
    else{
      oGbThis.oDataEntity.billReceiptHead.IsSuperBillingParty=0;
    }
        console.log("IsSuperBillingParty value:", oGbThis.oDataEntity.billReceiptHead.IsSuperBillingParty)

  }
  get isOnAccountEditMode(): boolean {
    return this.isEditMode && this.oDataEntity?.billReceiptHead?.OnAccount === true;
  }
  lIsOnAccount: boolean = false;
  onOnAccountToggle(isChecked: boolean) {
    if (isChecked) {
      // Clear the bill grid
      this.oDataEntity.billReceiptDetails = [];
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
      this.oDataEntity.billReceiptHead.OnAccountAmount = 0;
      // (Optional) Clear On Account Settled Amount too if needed
      // this.oDataEntity.billReceiptHead.OnAccountSettledAmt = 0;
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "ReceiptEntry";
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

  Managepresavevalidation(): string {
    let msg = "";
    const billReceiptHead = oGbThis.oDataEntity.billReceiptHead;
    const billReceiptDetails = oGbThis.oDataEntity.billReceiptDetails || [];
    const activeRecords = billReceiptDetails.filter(detail => detail.DataState?.DBAction !== 3);
    if (!billReceiptHead?.Customer?.Code || billReceiptHead.Customer.Code === '-1') {
      msg += "Party, ";
    }
    if (!billReceiptHead?.ReceiptTypeObj?.Code || billReceiptHead.ReceiptTypeObj.Code === '-1') {
      msg += " Receipt Mode, ";
    }
   
    const isOnAccountSelected = !!billReceiptHead?.OnAccount; // true if checkbox is checked
    if (!isOnAccountSelected && activeRecords.length === 0) {
      msg += "at least one Bill in Receipt Details, ";
    }
    
    if (isOnAccountSelected) {
      const onAccountAmount = Number(billReceiptHead?.OnAccountAmount ?? 0);
      if (onAccountAmount <= 0) {
        msg += "Please enter On Account Amount, ";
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
      if (receivedAmount < 0 || tds < 0 || deduction < 0) {
        negativeValues = true;
      }
      if (!receivedAmount || receivedAmount <= 0) {
        missingReceivedAmount = true;
      }
      if (receivedAmount > billAmount) {
        receivedMoreThanBill = true;
      }
      if (tds > receivedAmount) {
        tdsMoreThanReceived = true;
      }
       if ( billAmount < (receivedAmount + tds + deduction ))
     {
       totalvaluespass= true;
     }
      // if (deduction > receivedAmount) {
      //   deductionMoreThanReceived = true;
      // }
      // Append messages
      if (negativeValues) {
        msg += `Received Amount, TDS, or Deduction cannot be negative, `;
      }
      //  Rule 1: If Deduction > 0 then DeductionReason is required
      if (!oGbThis.isReceiptChargeWiseDeductionEnabled() && deduction > 0 && (!rec.DeductionReason || rec.DeductionReason.Code === '-1')) {
        missingDeductionReason = true;
      }
      //  Rule 2: If DeductionReason is selected then Deduction must be > 0
      if (!oGbThis.isReceiptChargeWiseDeductionEnabled() && rec.DeductionReason && rec.DeductionReason.Code !== '-1' && deduction <= 0) {
        missingDeduction = true;
      }
    }
    if (oGbThis.isReceiptChargeWiseDeductionEnabled()) {
      const detailed = (oGbThis.oDataEntity.receiptDeductions || []).filter((x: any) => x.DataState?.DBAction !== 3);
      if (detailed.some((x: any) => Number(x.ChargeHeadRowId || 0) <= 0 || Number(x.Amount || 0) <= 0)) {
        msg += 'valid charge head and deduction amount, ';
      }
      const keys = detailed.map((x: any) => `${Number(x.BillRowId)}:${Number(x.ChargeHeadRowId)}`);
      if (new Set(keys).size !== keys.length) {
        msg += 'unique charge head for each bill/reference, ';
      }
      activeRecords.forEach((rec: any) => {
        const detailTotal = detailed
          .filter((x: any) => Number(x.BillRowId) === Number(rec.ChallanId?.Code))
          .reduce((sum: number, x: any) => sum + Number(x.Amount || 0), 0);
        if (Number(rec.Deduction || 0) > 0 && detailTotal <= 0) {
          msg += `charge-head breakup for existing deduction on ${rec.ChallanId?.Text || 'reference'}, `;
        } else {
          rec.Deduction = detailTotal;
        }
      });
      if (activeRecords.some((rec: any) => Number(rec.Amount || 0) <
        Number(rec.ReceivedAmount || 0) + Number(rec.Tds || 0) + Number(rec.Deduction || 0))) {
        totalvaluespass = true;
      }
      oGbThis.calculateTotals();
    }
    // Append messages only once per error type
    if (missingReceivedAmount) {
      msg += `Received Amount, `;
    }
    if (receivedMoreThanBill) {
      msg += `Received Amount cannot be more than Amount, `;
    }
    if (tdsMoreThanReceived) {
      msg += `TDS cannot be more than Received Amount, `;
    }
     if (totalvaluespass) {
    
      msg += `(Received Amt + Tds + deduction) should be less that Total Receivable, `;
    }
    // if (deductionMoreThanReceived) {
    //   msg += `Deduction cannot be more than Received Amount, `;
    // }

    if (missingDeductionReason) {
      msg += `Deduction Reason, `;
    }
    if (missingDeduction) {
      msg += `Deduction `;
    }

    // if (billReceiptHead?.BillDate && billReceiptHead?.EntryDate) {
    //   const entryDate = new Date(billReceiptHead.EntryDate);
    //   const billDate = new Date(billReceiptHead.BillDate);
    //   const currentDateTime = new Date(); // exact current date & time
    //   const chequeDate = new Date(billReceiptHead.ChequeDate);

    //   // // 2️⃣ BillDate should not be in the future (compared to current date & time)
    //   if (billDate > currentDateTime) {
    //     msg += `Receipt Date cannot be a future date, `;
    //   }
    //   // Run this validation ONLY when Mode = Cheque
    //   if (
    //     billReceiptHead?.ReceiptTypeObj?.Code === '268435633' && // Cheque
    //     billReceiptHead?.ChequeDate &&
    //     billReceiptHead?.BillDate
    //   ) {
    //     const chequeDate = new Date(billReceiptHead.ChequeDate);
    //     const billDate = new Date(billReceiptHead.BillDate);

    //     if (chequeDate <= billDate) {
    //       msg += `Cheque Date must be greater than Receipt Date, `;
    //     }
    //   }

    // }
if (billReceiptHead?.BillDate && billReceiptHead?.EntryDate) {

  const entryDate = this.parseDate(billReceiptHead.EntryDate);
  const billDate = this.parseDate(billReceiptHead.BillDate);
  const today = this.getTodayDateOnly();

  if (!entryDate || !billDate) {
    msg += `Invalid date format, `;
  }

  // 1️⃣ Receipt Date should not be future
  if (billDate > today) {
    msg += `Receipt Date cannot be a future date, `;
  }

  // 2️⃣ Cheque validation (ONLY for cheque mode)
  if (
    billReceiptHead?.ReceiptTypeObj?.Code === '268435633' &&
    billReceiptHead?.ChequeDate
  ) {
    const chequeDate = this.parseDate(billReceiptHead.ChequeDate);

    if (!chequeDate) {
      msg += `Invalid cheque date, `;
    }

    //  Cheque date must be greater than receipt date
    if (chequeDate <= billDate) {
      msg += `Cheque Date must be greater than Receipt Date, `;
    }
  }
}
    //New validation: if Receipt Mode is "Cheque" or "CARDSWAP"
    const receiptMode = billReceiptHead?.ReceiptTypeObj?.Text?.trim()?.toUpperCase();
  //  if (receiptMode === "CHEQUE" || receiptMode === "CARDSWAP" || receiptMode === "NEFT" || receiptMode === "RTGS" || receiptMode === "PHONE_PAY")
     if (receiptMode === "CHEQUE" || receiptMode === "RTGS" || receiptMode === "NEFT" || receiptMode === "PHONE_PAY") 
 {

      if (
        !billReceiptHead?.ChequeBankLedger?.Code ||
        billReceiptHead.ChequeBankLedger.Code === '-1' ||
        billReceiptHead.ChequeBankLedger.Code === ''
      ) {
        msg += "Bank Ledger,";
      }
      if (!billReceiptHead?.ChequeDate) {
        msg += "Transaction Date,";
      }
      if (!billReceiptHead?.TransactionNumber || billReceiptHead.TransactionNumber.trim() === '') {
        msg += "Transaction ID ";
      }
      // if (!billReceiptHead?.ChequeNumber || billReceiptHead.ChequeNumber.trim() === '') {
      //   msg += " Cheque Number ";
      // }


    }
    //New validation: No negative Balance allowed
    const hasNegativeBalance = oGbThis.oDataEntity.billReceiptDetails.some(
      detail => (Number(detail.Balance) || 0) < 0
    );

    if (hasNegativeBalance) {
      msg += "Balance amount cannot be negative, ";
    }

    return msg.trim();
  }

  parseDate(dateStr: string): Date | null {
  if (!dateStr) return null;

  const parts = dateStr.split(/[\/\-]/);
  if (parts.length !== 3) return null;

  let day: number, month: number, year: number;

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
 

  isCancelDisabled(): boolean {
    const data = this.oDataEntity.billReceiptHead;
 
  if (data.RowId < 1) {
    return true;
  }
  
     if (data?.Status?.Text?.toLowerCase() === 'cancel') {
      return true;
    }
     if (data?.Status?.Text?.toLowerCase() != 'approved') {
      return false;
    }
    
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
  
    
    const confirmMsg = 'Are you sure you want to cancel this Receipt Entry?';
  
    if (!confirm(confirmMsg)) {
      return; 
    }
  
    this.isSubmittingcancel = true;
  
    let sContext = 'executesp';
  
    const oInputParms: any = {
      
      nRowId: oGbThis.oDataEntity.billReceiptHead.RowId,
      case: 0,//0 for payment 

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
  
       
        let dialogTitle = 'Cancel Receipt Entry';
        let dialogMessage = 'Receipt Entry cancelled successfully!';
  
        oGbThis.oComboDialogService
          .openInfoDialog('Success', dialogTitle, dialogMessage, ['ok'])
          .afterClosed()
          .subscribe(() => {
  
            if (sGbEntityRowId === '-1') {
              oGbThis.onClickGoToNewEntry(oEvent,'-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent,oGbThis.oDataEntity.billReceiptHead.RowId);
            }
          });
  
        oGbThis.rowData = resultData;
        oGbThis.isSubmittingcancel = false;
      }
    );
  }

  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any, status?: string): void {
    if (this.isSubmitting) {
      return;
    }
  
    this.isSubmitting = true;
  
    //  Approval confirmation for Approved status
    if (status === 'Approved') {
      const approveConfirm = confirm('Are you sure you want to Approve This Entry?');
      if (!approveConfirm) {
        this.isSubmitting = false;
        return; // stop if user clicks Cancel
      }
  
      // Set Approved status
      oGbThis.oDataEntity.billReceiptHead.Status.Code = 999539110;
      oGbThis.oDataEntity.billReceiptHead.Status.Text = 'Approved';
      oGbThis.oDataEntity.billReceiptHead.IsFinal = 1; // AUTO FINAL SAVE
    }
  
    // Pre-save validation
    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}`, 'head');
      this.isSubmitting = false;
      return;
    }

    const sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryEntityGraph };
    const sContext = "saveEntityGraph";
    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.billReceiptHead);
  
    // Confirm Save if not Approved
    if (status !== 'Approved' && !confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = false;
      return;
    }
  
    console.log("Post Data", oDataInPackets);
    console.log("Data", oGbThis.oDataEntity);
  
    //  API call
    oGbThis.oRestApiService.getPostApiResponse('LGT_RECEIPT', sContext, oDataInPackets, true, (oApiResponse: any) => {
      const statusMessage = oApiResponse.DataOutPackets?.StatusMsg || 'Operation completed';
  
      if (oApiResponse.Result < 0) {
        //  Error: show inline message only, NO modal
        console.error(oApiResponse.ErrorMsg);
        ManageMsgPanel.showScreenMessage(MsgType.Error, statusMessage, oGbThis);
        this.isSubmitting = false;
        return;
      }
  
      //  Success: show modal as before
      oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
        .afterClosed().subscribe(() => {
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
  
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  
          // Navigate to new or updated entry
          if (sGbEntityRowId == '-1') {
            oGbThis.onClickGoToNewEntry(oEvent, '-1');
          } else {
            oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
          }
  
          // Optional inline info message
          ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, oGbThis);
  
          this.isSubmitting = false;
        });
    });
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
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.billReceiptHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }

    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');


  }

  ManageLhsEntityState = {
    reloadAllComboData: function () {
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 
      //   'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch', 'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch');
    },
    isLockGdmSelectionFields() {
      let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.billReceiptDetails),
        lRetValue: boolean = ((aLhsDetails.length > 0)
          //||(oGbThis.oLhsDataEntity.lhsHead.IsDisableModify)
        ) ? true : false;
      return lRetValue;
    }
  };
  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectBillReciept':
        oSearchDataSpec.CustomSearchParms['PartyRowId'] = oGbThis.oDataEntity.billReceiptHead.Customer.Code;
const isSuperBillingVal = oGbThis.oDataEntity.billReceiptHead.IsSuperBillingParty ? 1 : 0;
    oSearchDataSpec.CustomSearchParms['isSuperBilling'] = String(isSuperBillingVal);        //
        //oSearchDataSpec.CustomSearchParms['BranchRowId'] = oGbThis.oDataEntity.billReceiptHead.Customer.Code;
        oSearchDataSpec.CustomSearchParms['BranchRowId'] = oSessionData.LoginBranch.Code;
        const excludeCodes = (oGbThis.oDataEntity.billReceiptDetails || []).map(detail => detail.ChallanId?.Code).filter(Code => Code).join(',');
        
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';
        
        console.log("ExcludeCode", excludeCodes)
       

        break;
      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oSearchDataSpec.CustomSearchParms['paymode'] = oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Code;

        break;

        case 'select_Party':
       const isSuperBillingValparty = oGbThis.oDataEntity.billReceiptHead.IsSuperBillingParty ? 1 : 0;
    oSearchDataSpec.CustomSearchParms['isSuperBilling'] = String(isSuperBillingValparty); 
        break;

        case 'selectAssignToPerson':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
        
      case 'SelectOnAccountRefrence':
        oSearchDataSpec.CustomSearchParms['nCustRowId'] = oGbThis.oDataEntity.billReceiptHead.Customer.Code;

      
        const excludeCodesoar = (oGbThis.oDataEntity.onAccountReferences || []).map(detail => detail.OnaccountReceiptId?.Code).filter(Code => Code).join(',');

        
        if (!oGbThis.isEditMode) {
          const excludeCodesforamt = (oGbThis.oDataEntity.onAccountReferences || [])
            .map(detail => detail.OnaccountReceiptId?.Code)
            .filter(code => code)
            .join(',');
          oSearchDataSpec.CustomSearchParms['ExcludeCode'] =
          excludeCodesoar || '-1';
          console.log('ExcludeCode (New Mode - OnAccount):', excludeCodesforamt);
        } else {
          // Edit mode → allow showing existing references
          oSearchDataSpec.CustomSearchParms['ExcludeCode'] = '-1';
          console.log('ExcludeCode (Edit Mode - OnAccount): -1');
        }
        break;

      
      default:
    }
    return oSearchDataSpec;
  }
  getNetPay(): number {

    const receiptDetails = this.oDataEntity?.billReceiptDetails || [];
    const onAccountRefs = this.oDataEntity?.onAccountReferences || [];
  
    const totalReceived = receiptDetails
      .filter(d => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d))
      .reduce((sum, d) => {
        const received = Number(d?.ReceivedAmount) || 0;
        const deduction = Number(d?.Deduction) || 0;
        const tds = Number(d?.Tds) || 0;
        // /
        return sum + received + deduction + tds;
      }, 0);
  
    const totalOnAccount = onAccountRefs
      .filter(d => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d))
      .reduce((sum, d) => {
        return sum + (Number(d?.BalanceAmountOnAcc) || 0);
      }, 0);
  
    const result = totalReceived - totalOnAccount;
  
    return result < 0 ? 0 : result;
  }
  
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'select_Party':
        oGbThis.oDataEntity.billReceiptHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.billReceiptHead.Customer.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'Party';
        break;
      case 'SelectBankForBill':
        oGbThis.oDataEntity.billReceiptHead.ChequeBankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.billReceiptHead.ChequeBankLedger.Text = aSelectedRecords[0].Text;
        //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
        sComboTargetId = 'ChequeBankLedger';
        break;
        //selectAssignToPerson
         case 'selectAssignToPerson':
        oGbThis.oDataEntity.billReceiptHead.AssigneePerson.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.billReceiptHead.AssigneePerson.Text = aSelectedRecords[0].Text;
        //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
        sComboTargetId = 'AssigneePerson';
        break;
      // case 'Select_Exh_Rate':
      //   oGbThis.oDataEntity.billReceiptHead.ExhRate.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.billReceiptHead.ExhRate.Text = aSelectedRecords[0].Text;
      //   //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
      //   sComboTargetId = 'ExhRate';
      //   break;
      case 'SelectBillReciept':
        oGbThis.transformedDetails = [];
        aSelectedRecords.forEach(oSelectedRecord => {
          let oBillDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.billDetailEmptyRecord));
          oBillDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oBillDetailEmptyRecord.ChallanId.Code = oSelectedRecord.Code;
          oBillDetailEmptyRecord.ChallanId.Text = oSelectedRecord.Text;
          oBillDetailEmptyRecord.PayType.Code = '1001';
          oBillDetailEmptyRecord.BillAmount = oSelectedRecord['total_amount'];
          oBillDetailEmptyRecord.Amount = oSelectedRecord['Total_amount'];
          oBillDetailEmptyRecord.Balance = oSelectedRecord['Balance'];
          oBillDetailEmptyRecord.ReceivedAmount = oSelectedRecord['Total_amount'];
          oBillDetailEmptyRecord.Branch = oSelectedRecord['Chal_createdby_branch_BRANCH_NAME'];
          oBillDetailEmptyRecord.Tds = oSelectedRecord['tds'];
          oBillDetailEmptyRecord.ExcessAmount = oSelectedRecord['excess_amt'];
          oBillDetailEmptyRecord.Deduction = oSelectedRecord['deduction'];
          oGbThis.oDataEntity.billReceiptDetails.push(oBillDetailEmptyRecord);
          oGbThis.ManageLhsEntityState.isLockGdmSelectionFields()
          console.log("Updated Invoice Details:", oGbThis.oDataEntity.billReceiptDetails);
        });
        setTimeout(() => {
          oGbThis.calculateTotals(); // Call your totals method
        }, 0);
        sComboTargetId = 'btnSelectRecieptBtnAdd';
        break;
      case 'SelectOnAccountRefrence':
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
          oGbThis.ManageLhsEntityState.isLockGdmSelectionFields()
          console.log("OnAccountrefdetails:", oGbThis.oDataEntity.onAccountReferences);
        });
        sComboTargetId = 'btnOnAccountSettledAmt';
        break;
      default:
    }
  }


  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'select_Party':
        oGbThis.oDataEntity.billReceiptHead.Customer = oEmptyFk;
        sFieldName = 'Party';
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.billReceiptHead.ChequeBankLedger = oEmptyFk;
        sFieldName = 'ChequeBankLedger';
        break;
          case 'selectAssignToPerson':
        oGbThis.oDataEntity.billReceiptHead.AssigneePerson=oEmptyFk;
        sFieldName = 'AssigneePerson';
        break;

     
      // case 'Select_Exh_Rate':
      //   oGbThis.oDataEntity.billReceiptHead.ExhRate = oEmptyFk;
      //   sFieldName = 'ExhRate';
      //   break;

      default:
    }

    return oPageFkFieldsKeys;
  }

  get isPartyDisabled(): boolean {
    return oGbThis.oDataEntity?.billReceiptDetails?.length > 0;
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
    oGbThis.oDataEntity.billReceiptDetails.forEach(detail => {
      const amount = Number(detail.Amount) || 0;
      const received = Number(detail.ReceivedAmount) || 0;
      const tds = Number(detail.Tds) || 0;
      const deduction = Number(detail.Deduction) || 0;
      const excess = Number(detail.ExcessAmount) || 0;
      // Calculate and update balance for each record
      //detail.Balance = amount - (received + tds + deduction + excess);
      detail.Balance = amount - (received + tds + deduction);//working
      //detail.Balance = Math.max(0, amount - (received + tds + deduction + excess));
      // Sum totals
      this.TAmount += amount;
      this.TTds += tds;
      this.TReceivedAmount += (received + excess); // as per requirement
      this.TDeduction += deduction;
      this.TGrossTotal += (received + excess + tds + deduction); // as per requirement
      this.TBalanceAmount += detail.Balance;
    });
    // Assign totals to billReceiptHead if needed
    oGbThis.oDataEntity.billReceiptHead.TAmount = this.TAmount;
    oGbThis.oDataEntity.billReceiptHead.TTds = this.TTds;
    oGbThis.oDataEntity.billReceiptHead.TReceivedAmount = this.TReceivedAmount;
    oGbThis.oDataEntity.billReceiptHead.TDeduction = this.TDeduction;
    oGbThis.oDataEntity.billReceiptHead.TBalanceAmount = this.TBalanceAmount;
    oGbThis.oDataEntity.billReceiptHead.TGrossTotal = this.TGrossTotal;
  }
  onRemoveBillDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      const billRowId = Number(oGbThis.oDataEntity.billReceiptDetails[index]?.ChallanId?.Code);
      (oGbThis.oDataEntity.receiptDeductions || []).forEach((row: any) => {
        if (Number(row.BillRowId) === billRowId) {
          row.DataState = row.DataState || {};
          row.DataState.DBAction = 3;
        }
      });
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.billReceiptDetails);
      oGbThis.calculateTotals();
    }
  }

  isReceiptChargeWiseDeductionEnabled(): boolean {
    return String(this.oAppVariables?.['LGT_IS_DEDUCTION_CHARGEWISE_RECEIPT'] ?? '0') === '1';
  }

  getReceiptDeductionCount(bill: any): number {
    const billRowId = Number(bill?.ChallanId?.Code);
    return (this.oDataEntity?.receiptDeductions || []).filter((x: any) =>
      Number(x.BillRowId) === billRowId && x.DataState?.DBAction !== 3).length;
  }

  openReceiptDeductionDialog(bill: any): void {
    this.deductionDialogBill = bill;
    const billRowId = Number(bill?.ChallanId?.Code);
    this.deductionDraftRows = (this.oDataEntity.receiptDeductions || [])
      .filter((x: any) => Number(x.BillRowId) === billRowId && x.DataState?.DBAction !== 3)
      .map((x: any) => JSON.parse(JSON.stringify(x)));

    if (this.deductionDraftRows.length === 0 && Number(bill?.Deduction || 0) > 0) {
      const legacy = JSON.parse(JSON.stringify(this.ReceiptDeductionEmptyRecord || {}));
      legacy.RowId = UtilityService.getRandomRowId();
      legacy.BillRowId = billRowId;
      legacy.ChargeHeadRowId = 0;
      legacy.Amount = Number(bill.Deduction || 0);
      legacy.Remarks = '';
      this.deductionDraftRows.push(legacy);
    }
    this.deductionDialogOpen = true;
  }

  addReceiptDeductionRow(): void {
    const row = JSON.parse(JSON.stringify(this.ReceiptDeductionEmptyRecord || {}));
    row.RowId = UtilityService.getRandomRowId();
    row.BillRowId = Number(this.deductionDialogBill?.ChallanId?.Code);
    row.ChargeHeadRowId = 0;
    row.Amount = 0;
    row.Remarks = '';
    row.DataState = row.DataState || { DBAction: 1 };
    this.deductionDraftRows.push(row);
  }

  removeReceiptDeductionDraft(index: number): void {
    this.deductionDraftRows.splice(index, 1);
  }

  getDraftReceiptDeductionTotal(): number {
    return (this.deductionDraftRows || []).reduce((sum: number, x: any) => sum + Number(x.Amount || 0), 0);
  }

  closeReceiptDeductionDialog(): void {
    this.deductionDialogOpen = false;
    this.deductionDialogBill = null;
    this.deductionDraftRows = [];
  }

  applyReceiptDeductions(): void {
    const active = this.deductionDraftRows.filter((x: any) => Number(x.Amount || 0) > 0 || Number(x.ChargeHeadRowId || 0) > 0);
    if (active.some((x: any) => Number(x.ChargeHeadRowId || 0) <= 0 || Number(x.Amount || 0) <= 0)) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Select a charge head and enter an amount greater than zero.', oGbThis);
      return;
    }
    const duplicate = active.some((x: any, i: number) => active.findIndex((y: any) => Number(y.ChargeHeadRowId) === Number(x.ChargeHeadRowId)) !== i);
    if (duplicate) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'The same charge head cannot be added twice for one bill/reference.', oGbThis);
      return;
    }
    if (active.some((x: any) => String(x.Remarks || '').length > 500)) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Deduction remarks cannot exceed 500 characters.', oGbThis);
      return;
    }
    const total = active.reduce((sum: number, x: any) => sum + Number(x.Amount || 0), 0);
    const availableForDeduction = Number(this.deductionDialogBill.Amount || 0)
      - Number(this.deductionDialogBill.ReceivedAmount || 0)
      - Number(this.deductionDialogBill.Tds || 0);
    if (total > availableForDeduction + 0.001) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Deduction cannot exceed the remaining amount for this bill/reference.', oGbThis);
      return;
    }

    const billRowId = Number(this.deductionDialogBill.ChallanId.Code);
    const allRows = this.oDataEntity.receiptDeductions || [];
    const retained = allRows.filter((x: any) => Number(x.BillRowId) !== billRowId);
    const oldRows = allRows.filter((x: any) => Number(x.BillRowId) === billRowId);
    const activeIds = new Set(active.map((x: any) => Number(x.RowId)));
    oldRows.filter((x: any) => Number(x.RowId) > 0 && !activeIds.has(Number(x.RowId))).forEach((x: any) => {
      x.DataState = x.DataState || {};
      x.DataState.DBAction = 3;
      retained.push(x);
    });
    active.forEach((x: any) => {
      x.BillRowId = billRowId;
      x.ChargeHeadText = this.deductionChargeHeads.find((h: any) => Number(h.Code) === Number(x.ChargeHeadRowId))?.Text || '';
      retained.push(x);
    });
    this.oDataEntity.receiptDeductions = retained;
    this.deductionDialogBill.Deduction = total;
    this.deductionDialogBill.DeductionReason = this.deductionDialogBill.DeductionReason || { Code: '-1', Text: null };
    this.calculateTotals();
    this.closeReceiptDeductionDialog();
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
    let sRoutePath: string = "ReceiptViewList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }


  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {

    let lRetValue: boolean = false;
    const receiptTypeText = oGbThis.oDataEntity?.billReceiptHead?.ReceiptTypeObj?.Text;
    const isCashOrCredit = receiptTypeText === 'Cash' || receiptTypeText === 'Credit';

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

    oGbThis.oDataEntity.billReceiptDetails.forEach(oGdmDetailRow => {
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
 
    processPaymentModeEnableDisableDataMatrixCheckbox(sControlId: string): boolean {

    let lRetValue: boolean = false;
    const receiptTypeText = oGbThis.oDataEntity?.billReceiptHead?.ReceiptTypeObj?.Text;
    const isCashOrCredit = receiptTypeText === 'Cash' || receiptTypeText === 'Credit';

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

    oGbThis.oDataEntity.billReceiptDetails.forEach(oGdmDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
        aGdmDetailsRecords1.push(oGdmDetailRow);
      }
    });

    if(aGdmDetailsRecords1.length >0 || aGdmDetailsRecords.length > 0 || oGbThis.oDataEntity.billReceiptHead.Customer.Code >0 ){
       switch (sControlId) {
        case 'IsSuperBillingParty':
       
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
     if (sControlId === 'IsSuperBillingParty') {
      oGbThis.oComboDialogService.enableOrDisableComboInputs(
        'IsSuperBillingParty',
        !lRetValue   // true = enable , false = disable
      );
    }
    return lRetValue;
  }


  // processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = null;
  //   if (oGbThis.oDataEntity.billReceiptHead.IsDisable === 1) {
  //     lRetValue = true; 
  //   } else {
  //     lRetValue = true;  
  //   }

  //   return lRetValue;
  // }

  // setupCreditInvoiceEnableDisableDataMatrix(): void {
  
  //   oGbCreditInvoiceEnableDisableDataMatrix = {
  //    // "CustomerName": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE'   ? true : false"),
  //     "Party": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1')  ? true : false"),

      
  //     // "CreditSave": new EnableDisableEntry(ControlType.Html, "sFinal==='TRUE'  ? true : false"),
  //     // "BillingState": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId=='-1') && oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Code > 0|| (sGbEntityRowId!='-1')  ? true : false"),
  //     // "CreditRevert": new EnableDisableEntry(ControlType.Html, "sRevert==='TRUE' ? true : false"),
  //     // "CreditCancel": new EnableDisableEntry(ControlType.Html, " sCancel==='TRUE'  ? true : false"),
  //     // "CreditCancelRevert": new EnableDisableEntry(ControlType.Html, " sCancelRevert==='TRUE'  ? true : false"),
      
  //     //oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(transformedDetails)
  //   };
  // }

  // /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  // processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbCreditInvoiceEnableDisableDataMatrix[sControlId],
  //         lTelrikEnableState: boolean = null, sParty: string = '', sRevert: string = 'TRUE', sCancelRevert: string = 'False', sCancel: string = 'TRUE', sFinal: string = '', sPayModeRefText: string = '', scomboParty: string = '';
  //   if (sControlId == 'savebtn') {
  //     const nIsDisable = Number(oGbThis.oDataEntity?.billReceiptHead?.IsDisable)
  //      if (oGbThis.nIsDisable == 1) {
  //         sFinal = 'TRUE'

  //       }

  //     }
  //         if (oSpecification) {
  //         lRetValue = eval(oSpecification.Condition);
  //         // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
  //         if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
  //           lTelrikEnableState = (lRetValue) ? false : true;
  //           oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
  //         }
  //       }
    
  //   //return nIsDisable === 1;
  //  return lRetValue;
  // }
  
  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.billReceiptHead?.IsDisable);
    // console.log('Disable flag:', nIsDisable);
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
      this.oDataEntity.billReceiptHead.ChequeBankLedger.Text = '';

      this.oDataEntity.billReceiptHead.ChequeDate = null;
      this.oDataEntity.billReceiptHead.TransactionNumber = '';
      this.oDataEntity.billReceiptHead.ChequeNumber = '';
      this.oDataEntity.billReceiptHead.POSId = '';
    }
    if (selectedCode !== '268435633') {
      this.oDataEntity.billReceiptHead.ChequeDate = null;
    }

  }





  

  // fetchExhRate(): void {
  //   const currencyCode = oGbThis.oDataEntity.billReceiptHead.Currency?.Code;
  //   const rateDate = oGbThis.oDataEntity.billReceiptHead.BillDate || new Date().toISOString().split('T')[0];

  //   if (!currencyCode || currencyCode === '-1') {
  //     oGbThis.oDataEntity.billReceiptHead.ExhRate = 0;
  //     return;
  //   }

  //   const sEntityGraph = JSON.stringify(oGbThis.oDataEntity);
  //   const oDataInPackets = {
  //     nTopRows: "500",
  //     RateDate: rateDate,
  //     Currency: currencyCode,
  //     DataEntity: sEntityGraph
  //   };

  //   const sContext = "getExhRate";
  //   console.log("ExhRate request:", oDataInPackets);

  //   oGbThis.oRestApiService.getPostApiResponse(
  //     'LGT_RECEIPT',
  //     sContext,
  //     oDataInPackets,
  //     true,
  //     (response: any) => {
  //       if (response.Result < 0) {
  //         oGbThis.oDataEntity.billReceiptHead.ExhRate = 0;
  //       } else {
  //         const exhRate = response.DataOutPackets?.ExchangeRate ?? "0";
  //         oGbThis.oDataEntity.billReceiptHead.ExhRate = Number(exhRate);
  //       }
  //     }
  //   );
  // }

  onEntryDateChange(): void {
    // Reset ExhRate immediately
   // oGbThis.oDataEntity.billReceiptHead.ExhRate = 0;

    // Fetch exchange rate for current currency + new date
   // oGbThis.fetchExhRate();

    console.log('EntryDate changed → fetching ExhRate', oGbThis.oDataEntity.billReceiptHead.EntryDate);
  }


  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Text = BILL_RECEIPT_TYPES.Text;
        }
        console.log('Mode', oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Code, oGbThis.oDataEntity.billReceiptHead.ReceiptTypeObj.Text);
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



      



      case 'CURRENCY':

  

 


  break;


      case 'RECEIPT_STATUS':
        const RECEIPT_STATUS = oGbThis.oAppDataLists.RECEIPT_STATUS.find(
          (option) => option.Code === oGbThis.billReceiptHead.Status.Code
        );
        if (RECEIPT_STATUS) {
          oGbThis.oGbThis.billReceiptHead.Status.Text = RECEIPT_STATUS.Text;
        }
        console.log('Deduction Reason', oGbThis.billReceiptHead.Status.Code, oGbThis.billReceiptHead.Status.Text);
        break;
    }
  }



  onPrintReceiptClick(oEntityInfo: any): void {
    console.log('onPrintReceiptClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.billReceiptHead.BillNumber : oEntityInfo.BillNumber;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_RECEIPT_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Code);

    //oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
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
    let lastExtension = '';   

    oGbThis.isuploadSubmitting = true;

    try {
      const docNo = 'BULK_UPLOAD';
      const attachmentId = oGbThis.oDataEntity?.billReceiptHead?.Attachmentid;
      const UploadCount = oGbThis.oDataEntity?.billReceiptHead?.UploadImgCount;

      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Attachment ID not found.',
          'head'
        );
        return;
      }

      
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
      oGbThis.oDataEntity.billReceiptHead.UploadImgCount = oGbThis.oDataEntity.billReceiptHead.UploadImgCount + 1;
     
      // const attachmentRecord = JSON.parse(this.sAttachmentDetailEmpty);

      oGbThis.AttachmentDetailEmptyRecord.Attachmentid = oGbThis.oDataEntity?.billReceiptHead.Attachmentid;
      oGbThis.AttachmentDetailEmptyRecord.ImageName = `${attachmentId}_${UploadCount}`;
      oGbThis.AttachmentDetailEmptyRecord.ImageExtension = lastExtension;
      oGbThis.AttachmentDetailEmptyRecord.LinkedDate = new Date();
      oGbThis.AttachmentDetailEmptyRecord.ParentRowId = -1;
      oGbThis.AttachmentDetailEmptyRecord.DataState.DBAction = 0; // INSERT

      oGbThis.oDataEntity.receiptAttachment.push(oGbThis.AttachmentDetailEmptyRecord);
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      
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
          .openInfoDialog('Save', 'Save Status', 'Document Uploaded Succesfully', ['ok'])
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

        const dialogRef = oGbThis.dialog.open(MimeViewerComponent, {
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
      index, oGbThis.oDataEntity.receiptAttachment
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
//   showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
//     if (page === 'head') {
//       oGbThis.sUxMsgMode_head = sMsgType;
//       oGbThis.sUxMsgHead = sMsg;
//     } else
//       if (page === 'bulk') {
//         oGbThis.sUxMsgMode_bulk = sMsgType;
//         oGbThis.sUxMsgbulk = sMsg;
//       }

//   }
// };

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelCN') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
