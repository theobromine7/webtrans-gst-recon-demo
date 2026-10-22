import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType, ObjectReference } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

let sGbComponentId = 'LGT_WALLET_RECHARGE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-walletrecharge',
  templateUrl: './walletrecharge.component.html',
  styleUrls: ['./walletrecharge.component.css']
})
export class WalletrechargeComponent implements OnInit {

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
    private oUxMsgService: UxMsgService
  ) { }


  @ViewChildren('ChargeIncomeLedger,ChargeExpensesLedger,Party', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  Currentdatetime: string = '';
  DetailEmptyRecord: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  RoundingAmount: any = {};
  displayDateString: string = '';

  // QR Code & Payment
  isQRVisible: boolean = false;
  qrString: string = '';
  finalQRImage: string = '';
  paymentStatus: string = 'pending';
  isInvalidQR: boolean = false;
  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData(null);

    console.log('oLocalIP', oGbThis.oLocalIP)
  }
  showLoader() {
    oGbThis.isProcessing = true;
  }

  hideLoader() {
    oGbThis.isProcessing = false;
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }


  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'select_Party_Wallet_Recharge':
        oGbThis.oDataEntity.walletRechargeHead.Agentparty = oEmptyFk;
        sFieldName = 'Party';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'select_Party_Wallet_Recharge':
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;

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
      case 'select_Party_Wallet_Recharge':
        oGbThis.oDataEntity.walletRechargeHead.Agentparty.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.walletRechargeHead.Agentparty.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'Party';
        break;

      default:
    }
  }

  getEntryPageData(oEvent: any): void {

    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_WALLET_RECHARGE', sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');

      const defaultStatusType = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(option => option.Text === 'UPI');
      if (defaultStatusType) {
        oGbThis.oDataEntity.walletRechargeHead.PaymentMode.Code = defaultStatusType.Code;
        oGbThis.oDataEntity.walletRechargeHead.PaymentMode.Text = defaultStatusType.Text;
      }
      if (sGbEntityRowId != '-1' && oGbThis.oDataEntity.walletRechargeHead?.TransactionId) {
        console.log("Edit mode detected → Loading QR");
        oGbThis.getQRString();
          

      }

      oGbThis.hideLoader();
      // Fix: Format the Date for the HTML5 input
      if (oGbThis.oDataEntity.walletRechargeHead && oGbThis.oDataEntity.walletRechargeHead.CreateOn) {
        oGbThis.oDataEntity.walletRechargeHead.CreateOn = oGbThis.formatDateForInput(oGbThis.oDataEntity.walletRechargeHead.CreateOn);
      } else if (sGbEntityRowId === '-1') {
        // Default to today for new records
        oGbThis.oDataEntity.walletRechargeHead.CreateOn = oGbThis.formatDateForInput(new Date().toISOString());
      }
      console.log("Currentdatetime", oGbThis.Currentdatetime);

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.walletRechargeHead)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      }

    });
  }
  // Helper function to ensure date is in yyyy-MM-dd format for HTML5 input
  formatDateForInput(sDate: any): string {
    if (!sDate) return '';
    return sDate.toString().split('T')[0].substring(0, 10);
  }

  validateSpecialCharacters(value: string | undefined, fieldName: string): string | null {

    if (!value) {
      return null;
    }

    // Base allowed chars: letters, numbers, _ & %
    let allowedRegex = /^[a-zA-Z0-9_&% ]+$/;
    let invalidCharRegex = /[^a-zA-Z0-9_&% ]/g;

    // 🔹 Charge Code: allow @ but NO spaces
    if (fieldName === 'Charge Code') {
      if (/\s/.test(value)) {
        return 'Charge Code should not contain space';
      }

      allowedRegex = /^[a-zA-Z0-9_&%@]+$/;
      invalidCharRegex = /[^a-zA-Z0-9_&%@]/g;
    }

    // 🔹 Title: spaces allowed, @ NOT allowed (default regex applies)

    if (!allowedRegex.test(value)) {
      const invalidChars = value.match(invalidCharRegex) || [];
      const uniqueChars = [...new Set(invalidChars)].join(' ');
      return `${fieldName} contains invalid character(s): (${uniqueChars})`;
    }

    return null;
  }
  //     toggleQR(): void {

  //   this.isQRVisible = !this.isQRVisible;

  //   if (this.isQRVisible) {
  //     this.generateUPIQR();
  //   }

  // }

  //   generateUPIQR(): void {

  //   let amount = this.oDataEntity?.walletRechargeHead?.Amount || 0;
  //   let transactionId = this.oDataEntity?.walletRechargeHead?.RowId || '';

  //   if (!amount || amount <= 0) {
  //     this.isInvalidQR = true;
  //     return;
  //   }

  //   this.qrString =
  //     `upi://pay?pa=adeebs850-1@okicici&pn=WalletRecharge&am=${amount}&tr=${transactionId}&cu=INR`;

  //   this.finalQRImage =
  //     "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" +
  //     encodeURIComponent(this.qrString);

  // }
  // getPaymentStatus(): void {

  //   let transactionId = this.oDataEntity?.walletRechargeHead?.RowId;

  //   if (!transactionId) {
  //     return;
  //   }

  //   this.oRestApiService.getPostApiResponse(
  //     'LGT_WALLET_RECHARGE',
  //     'checkPaymentStatus',
  //     { TransactionId: transactionId },
  //     true,
  //     (response: any) => {

  //       if (response?.DataOutPackets?.Status) {
  //         this.paymentStatus = response.DataOutPackets.Status;
  //       }

  //     });

  // }
  // getPaymentStatusIcon(status: string): string {

  //   if (!status) return 'fa-clock text-warning';

  //   status = status.toLowerCase();

  //   if (status === 'approved' || status === 'success')
  //     return 'fa-check-circle text-success';

  //   if (status === 'failed')
  //     return 'fa-times-circle text-danger';

  //   return 'fa-clock text-warning';

  // }

  //isQRVisible = false;
  getPaymentStatusIcon(status: string): string {
    switch (status) {
      case 'done':
      case 'success':
      case 'COMPLETED':
        return 'assets/images/icons/pygpt.png';
      case 'failed':
      case 'cancelled':
      case 'FAILED':
        return 'https://cdn-icons-png.flaticon.com/512/1828/1828665.png';
      default:
        return 'https://cdn-icons-png.flaticon.com/512/189/189792.png';
    }
  }
  //finalQRImage: string = "";
  // isInvalidQR: boolean = false;

  // getQRString(): void {

  //   const sContext = 'getQRStringData';

  //   const oInputParms: any = {
  //     transactionId: this.oDataEntity.walletRechargeHead.TransactionId
  //   };

  //   const oDataInPackets: any = {
  //     SearchParms: JSON.stringify(oInputParms)
  //   };

  //   this.oRestApiService.getPostApiResponse(
  //     sGbComponentId,
  //     sContext,
  //     oDataInPackets,
  //     true,
  //     (oApiResponse: any) => {

  //       const qrResult = oApiResponse?.DataOutPackets?.QRResult;

  //       if (!qrResult) {
  //         this.setFailedQR();
  //         return;
  //       }

  //       const result = JSON.parse(qrResult);

  //       if (!result || result.length === 0) {
  //         this.setFailedQR();
  //         return;
  //       }

  //       this.qrString = result[0].QR_string;

  //       this.finalQRImage =
  //         "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" +
  //         encodeURIComponent(this.qrString);

  //       this.isQRVisible = true;

  //     });

  // }

  getQRString(): void {

  const sContext = 'getQRStringData';

  const oInputParms: any = {
    transactionId: this.oDataEntity.walletRechargeHead.TransactionId
  };

  const oDataInPackets: any = {
    SearchParms: JSON.stringify(oInputParms)
  };

  this.oRestApiService.getPostApiResponse(
    sGbComponentId,
    sContext,
    oDataInPackets,
    true,
    (oApiResponse: any) => {

      const qrResult = oApiResponse?.DataOutPackets?.QRResult;

      if (!qrResult) {
        this.setFailedQR();
        return;
      }

      const result = JSON.parse(qrResult);

      if (!result || result.length === 0) {
        this.setFailedQR();
        return;
      }

      const data = result[0];

      this.qrString = data.QR_string;

      // ✅ IMPORTANT
      this.paymentStatus = (data.payment_status || 'pending').toUpperCase();

      if (this.paymentStatus === 'COMPLETED') {

        // show success icon
        this.finalQRImage = this.getPaymentStatusIcon(this.paymentStatus);

      } else {

        // show QR
        this.finalQRImage =
          "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" +
          encodeURIComponent(this.qrString);
      }

      this.isQRVisible = true;

    });

}
  // getQRString(): void {
  //   let amount = this.oDataEntity.walletRechargeHead.Amount;

  // let transactionId = this.generateTransactionId();

  // this.oDataEntity.walletRechargeHead.TransactionId = transactionId;
  // oGbThis.SaveEntity();

  // // Show QR
  // this.isQRVisible = true;
  //   const sContext = 'getQRStringData';

  //   const oInputParms: any = {
  //     transactionId: oGbThis.oDataEntity.walletRechargeHead.TransactionId
  //   };

  //   const oDataInPackets: any = {
  //     SearchParms: JSON.stringify(oInputParms)
  //   };

  //   this.oRestApiService.getPostApiResponse(
  //     sGbComponentId,
  //     sContext,
  //     oDataInPackets,
  //     true,
  //     (oApiResponse: any) => {

  //       const qrResult = oApiResponse?.DataOutPackets?.QRResult;

  //       if (!qrResult) {
  //         this.setFailedQR();
  //         return;
  //       }

  //       const result = JSON.parse(qrResult);

  //       if (!result || result.length === 0) {
  //         this.setFailedQR();
  //         return;
  //       }

  //       const qrData = result[0];

  //       let rawQr = qrData.QR_string || "";
  //       let decodedQr = decodeURIComponent(rawQr);
  //       this.qrString = encodeURIComponent(decodedQr);

  //       this.paymentStatus = (qrData.payment_status || "PENDING").toUpperCase();
  //       this.isQRVisible = true;
  //       // this.paymentStatus = "COMPLETED";

  //       this.updateQRImage();
  //     }
  //   );
  // }

  updateQRImage() {
    if (this.paymentStatus === "PENDING") {
      this.finalQRImage =
        "https://api.qrserver.com/v1/create-qr-code/?size=120x120&data=" + this.qrString;
      console.log("finalQRImage", this.finalQRImage);

      this.isInvalidQR = false;
      this.isQRVisible = true;

    }
    else if (this.paymentStatus === "COMPLETED") {
      //this.finalQRImage = "https://uxwing.com/wp-content/themes/uxwing/download/checkmark-cross/success-green-check-mark-icon.svg";
      // this.finalQRImage = "https://cdn-icons-png.flaticon.com/512/5290/5290058.png";
      this.finalQRImage = "assets/images/icons/pygpt.png";
      //this.finalQRImage = "assets/images/icons/downloadimg1.png";


      this.isInvalidQR = false;
      this.isQRVisible = true;

    }
    else {
      this.setFailedQR();
    }
  }

  setFailedQR() {
    this.finalQRImage = "";
    this.isInvalidQR = true;
    this.paymentStatus = "FAILED";
  }
  getPaymentStatus(): void {
    const sContext = 'checkStatus';
    const oInputParms: any = {
      TransactionId: oGbThis.oDataEntity.walletRechargeHead.TransactionId// use dynamic value
      // or "TransactionId": "CS2200359885" // for testing
    };

    const oDataInPackets: any = { SearchParms: JSON.stringify(oInputParms) };

    this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      console.log('API Response:', oApiResponse);

      // ✅ Check if we got a valid response
      if (oApiResponse?.DataOutPackets?.StatusMsg) {
        this.paymentStatus = oApiResponse.DataOutPackets.StatusMsg;
        console.log('Payment Status:', this.paymentStatus);
      } else {
        this.paymentStatus = 'UNKNOWN';
        console.warn('No StatusMsg found in API response');
      }

      // Update icon or visibility as per status
      this.getPaymentStatusIcon(this.paymentStatus);
      this.isQRVisible = this.paymentStatus.toUpperCase() !== 'COMPLETED';
      console.log("Checking payment status for:", this.oDataEntity.walletRechargeHead.TransactionId);
 oGbThis.updatePaymentStatus();
    }
    );
  }
updatePaymentStatus(): void {

  const sGbComponentId = 'LGT_TOOLS';
  let sContext = 'executesp',

  oInputParms: any = {
    "TransactionId": oGbThis.oDataEntity.walletRechargeHead.TransactionId,
    "PaymentStatus": oGbThis.paymentStatus
  },

  oDataInPackets: any = {
    "ProcedureName": "lgt_sp_update_wallet_payment_status",
    "Parms": JSON.stringify(oInputParms),
    "SendSessionData": "False"
  };

  oGbThis.oRestApiService.getPostApiResponse(
    sGbComponentId,
    sContext,
    oDataInPackets,
    true,
    (oApiResponse: any) => {

      const result = oApiResponse?.oDataOutPackets?.Result1 || [];

      if (result.length > 0) {

        oGbThis.paymentStatus = result[0].UpdatedStatus;

        // oGbThis.oUxMsgService.showUxMessage(
        //   'Payment status updated successfully',
        //   MsgType.Success
        // );

      } else {

        oGbThis.oUxMsgService.showUxMessage(
          'Failed to update payment status',
          MsgType.Error
        );

      }

    }
  );

}
  // toggleQR(): void {
  //   this.isQRVisible = !this.isQRVisible;
  //   if (this.isQRVisible) {
  //     this.getQRString();
  //   }
  // }
  toggleQR(): void {
  // ✅ Validate Agent Party
  if (!this.oDataEntity.walletRechargeHead.Agentparty ||
      !this.oDataEntity.walletRechargeHead.Agentparty.Code ||
      this.oDataEntity.walletRechargeHead.Agentparty.Code === '-1') {

    ManageMsgPanel.showScreenMessage('error', 'Please select Agent Party', this);
    return;
  }
    if (!this.oDataEntity.walletRechargeHead.Amount) {
      ManageMsgPanel.showScreenMessage('error', 'Please enter amount', this);
      return;
    }

    let transactionId = this.generateTransactionId();

    this.oDataEntity.walletRechargeHead.TransactionId = transactionId;

    oGbThis.SaveEntity();   // Backend generates QR string here
    oGbThis.getPaymentStatus();

  }
  afterSaveEntity(): void {

    if (this.oDataEntity.walletRechargeHead.TransactionId) {
      this.getQRString();
    }

  }
  generateTransactionId(): string {
    const random = Math.floor(1000000 + Math.random() * 9000000);
    return random.toString();
  }
  // generateQRString(amount: number, transactionId: string): string {

  //   let upiId = "BHAVNAROADWAYSGUJARAT@ybl";
  //   let name = "Bhavna roadways gujarat";

  //   let qr =
  //     `upi://pay?pa=${upiId}` +
  //     `&pn=${encodeURIComponent(name)}` +
  //     `&am=${amount}` +
  //     `&mam=${amount}` +
  //     `&tr=${transactionId}` +
  //     `&tn=Payment for ${transactionId}` +
  //     `&mc=4214&mode=04&purpose=00`;

  //   return qr;
  // }
  generateQRString(amount: any, transactionId: string): string {

    let upiId = "RKTPL1291VSP@ybl";
    let name = "RKTPL ANAKAPALLI";

    // Ensure amount is a number and always 2 decimal places
    let numericAmount = Number(amount) || 0;
    let formattedAmount = numericAmount.toFixed(2);

    let qr =
      `upi://pay?pa=${upiId}` +
      `&pn=${encodeURIComponent(name)}` +
      `&am=${formattedAmount}` +
      `&mam=${formattedAmount}` +
      `&tr=${transactionId}` +
      `&tn=${encodeURIComponent("Payment for " + transactionId)}` +
      `&mc=4789&mode=15&purpose=00`;

    return qr;
  }
  // generateQR() {

  //   let amount = this.oDataEntity.walletRechargeHead.Amount;

  //   console.log("Entered Amount:", amount);

  //   let transactionId = this.generateTransactionId();

  //   console.log("Generated Transaction ID:", transactionId);

  //   this.oDataEntity.walletRechargeHead.TransactionId = transactionId;

  //   let qr = this.generateQRString(amount, transactionId);

  //   console.log("Generated QR String:", qr);

  //   this.oDataEntity.walletRechargeHead.QR_string = qr;

  //   this.paymentStatus = "PENDING";

  //   console.log("Payment Status Set:", this.paymentStatus);

  //   this.qrString = encodeURIComponent(qr);

  //   this.finalQRImage =
  //   "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" + this.qrString;

  //   console.log("QR Image URL:", this.finalQRImage);
  //     console.log("Generating QR...");

  //   oGbThis.oDataEntity.walletRechargeHead.QRString = this.qrString;
  //   //oGbThis.oDataEntity.walletRechargeHead.Status = "COMPLETED";

  //   console.log("QR Assigned:", oGbThis.oDataEntity.walletRechargeHead.QRString);
  //   oGbThis.SaveEntity();
  //   this.isQRVisible = true;

  // }
  generateQR() {

    oGbThis.showLoader();

    let amount = this.oDataEntity.walletRechargeHead.Amount;

    let transactionId = this.generateTransactionId();

    this.oDataEntity.walletRechargeHead.TransactionId = transactionId;

    let qr = this.generateQRString(amount, transactionId);

    // ✅ Save RAW QR string to DB
    this.oDataEntity.walletRechargeHead.QR_string = qr;

    this.oDataEntity.walletRechargeHead.Status = "PENDING";

    this.paymentStatus = "PENDING";

    // Store raw string
    this.qrString = qr;

    // Encode only for image generation
    this.finalQRImage =
      "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" +
      encodeURIComponent(qr);

    oGbThis.oDataEntity.walletRechargeHead.QRString = qr;

    // Save entry
    //oGbThis.SaveEntity();

    // Show QR
    this.isQRVisible = true;

  }
  saveWalletRecharge(): void {

    let sContext = "saveEntry";

    let oDataInPackets: any = {
      DataEntity: JSON.stringify(this.oDataEntity)
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (response: any) => {

        console.log("Saved Successfully");

        // After save get QR data from DB
        this.getQRString();

      }
    );
  }
  // toggleQR() {
  //   this.isQRVisible = !this.isQRVisible;
  // }

  showQR(Challen_id: string, Challen_row_id: string, f_obj_id: number): void {
    try {
      // Build the URL just like your VB.NET function
      const url = `http://178.63.40.241:7887/NewPages/Phonepay_Payment.aspx?TransactionId=${Challen_id}&Transaction_rowId=${Challen_row_id}&f_obj_id=${f_obj_id}`;

      // Open popup window
      window.open(
        url,
        '_blank',
        'menubar=0,width=600,height=500'
      );
    } catch (error) {
      console.error('Error opening QR page:', error);
    }
  }

  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    if (!oGbThis.oDataEntity.walletRechargeHead.QRString) {
      oGbThis.oDataEntity.walletRechargeHead.QRString = oGbThis.qrString;
    }
    this.isSubmitting = true;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const validationResult = oGbThis.validateForm();

    if (validationResult) {
      if (validationResult.type === 'required') {
        ManageMsgPanel.showScreenMessage(
          'error',
          `Please select ${validationResult.message}.`,
          oGbThis
        );
      } else {
        ManageMsgPanel.showScreenMessage(
          'error',
          validationResult.message,
          oGbThis
        );
      }

      oGbThis.isSubmitting = false;
      return;
    }
    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

          //    oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        }
        else {
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity'] || '{}');
          const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];
          // ✅ Set Payment Status from DB
          if (oGbThis.oDataEntity.walletRechargeHead?.PaymentStatus) {
            oGbThis.paymentStatus = oGbThis.oDataEntity.walletRechargeHead.PaymentStatus;
          }

          // ✅ Show QR in edit mode if already generated
          if (oGbThis.oDataEntity.walletRechargeHead?.QRString) {

            oGbThis.isQRVisible = true;

            oGbThis.qrString = oGbThis.oDataEntity.walletRechargeHead.QRString;

            oGbThis.finalQRImage = "data:image/png;base64," + oGbThis.qrString;

            // Load saved payment status
            oGbThis.paymentStatus =
              oGbThis.oDataEntity.walletRechargeHead.PaymentStatus || 'pending';

          }
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }
              else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }
            });
        }
        //           else {

        //   oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity'] || '{}');
        //    // ✅ Set Payment Status from DB
        //     if (oGbThis.oDataEntity.walletRechargeHead?.PaymentStatus) {
        //         oGbThis.paymentStatus = oGbThis.oDataEntity.walletRechargeHead.PaymentStatus;
        //     }

        //   // ✅ Show QR in edit mode if already generated
        // if (oGbThis.oDataEntity.walletRechargeHead?.QRString) {

        //   oGbThis.isQRVisible = true;

        //   oGbThis.qrString = oGbThis.oDataEntity.walletRechargeHead.QRString;

        //   oGbThis.finalQRImage = "data:image/png;base64," + oGbThis.qrString;

        //   // Load saved payment status
        //   oGbThis.paymentStatus =
        //       oGbThis.oDataEntity.walletRechargeHead.PaymentStatus || 'pending';

        // }
        //   const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];

        //   oGbThis.oDataEntity.walletRechargeHead.RowId = updatedrowid;

        //   oGbThis.oComboDialogService
        //     .openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
        //     .afterClosed()
        //     .subscribe(() => {

        //       this.oRouter.navigate([], {
        //         queryParams: { row_id: updatedrowid },
        //         queryParamsHandling: 'merge'
        //       });

        //     });

        // }
        oGbThis.isSubmitting = false;
      });
    }
    else {
      oGbThis.isSubmitting = false;
    }
  }
  onClickGoToNewEntry1(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "walletrecharge";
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
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "walletrecharge";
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
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "walletrechargelist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case '':

        break;

      case '':

        break;
    }
  }

  // validateForm(): { type: 'required' | 'invalid'; message: string } | undefined {

  //   const requiredFields = [
  //     // { textValue: oGbThis.oDataEntity?.walletRechargeHead?.Title, codeValue: oGbThis.oDataEntity?.walletRechargeHead?.Title, name: 'Title' },
  //     // { textValue: oGbThis.oDataEntity?.walletRechargeHead?.ChargeCode, codeValue: oGbThis.oDataEntity?.walletRechargeHead?.ChargeCode, name: 'Charge Code' },
  //     // { textValue: oGbThis.oDataEntity?.walletRechargeHead?.ChargeIncomeLedger?.Text, codeValue: oGbThis.oDataEntity?.walletRechargeHead?.IncomeLedger?.Code, name: 'Charge Income Ledger' },
  //     // { textValue: oGbThis.oDataEntity?.walletRechargeHead?.ChargeExpensesLedger?.Text, codeValue: oGbThis.oDataEntity?.walletRechargeHead?.ExpensesLedger?.Code, name: 'Charge Expenses Ledger' },
  //   ];

  //   for (const field of requiredFields) {
  //     const { textValue, codeValue, name } = field;

  //     if (textValue === null || textValue.trim() === '' || textValue.trim() === 'Please select') {
  //       return { type: 'required', message: `${name}` };
  //     }

  //     if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === '-1')) {
  //       return { type: 'invalid', message: `${name}` };
  //     }
  //   }


  //   // const titleSpecialCharError = this.validateSpecialCharacters(
  //   //   oGbThis.oDataEntity?.walletRechargeHead?.Title,
  //   //   'Title'
  //   // );

  //   // if (titleSpecialCharError) {
  //   //   return { type: 'invalid', message: titleSpecialCharError };
  //   // }

  //   // const chargeCodeSpecialCharError = this.validateSpecialCharacters(
  //   //   oGbThis.oDataEntity?.walletRechargeHead?.ChargeCode,
  //   //   'Charge Code'
  //   // );

  //   // if (chargeCodeSpecialCharError) {
  //   //   return { type: 'invalid', message: chargeCodeSpecialCharError };
  //   // }


  //   return undefined;
  // }

  validateForm(): { type: 'required' | 'invalid'; message: string } | undefined {

    // Party Validation
    const partyText = oGbThis.oDataEntity?.walletRechargeHead?.Agentparty?.Text;
    const partyCode = oGbThis.oDataEntity?.walletRechargeHead?.Agentparty?.Code;

    if (!partyText || partyText.trim() === '' || partyText.trim() === 'Please select') {
      return { type: 'required', message: 'Party' };
    }

    if (!partyCode || partyCode === -1 || partyCode === 0 || partyCode === '-1') {
      return { type: 'invalid', message: 'Party' };
    }


    // Amount Validation
    const amount = oGbThis.oDataEntity?.walletRechargeHead?.Amount;

    if (amount === null || amount === undefined || amount === '') {
      return { type: 'required', message: 'Amount' };
    }

    if (Number(amount) <= 0) {
      return { type: 'invalid', message: 'Amount should be greater than 0' };
    }

    return undefined;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgModeAD = sMsgType;
      oGbThis.sUxMsgAD = sMsg;

    } else {
      oGbThis.sUxMsgMode = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }
  }
};