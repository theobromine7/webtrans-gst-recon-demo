import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener, NgZone } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { MatDialog } from '@angular/material/dialog';
import { DomSanitizer, SafeUrl } from '@angular/platform-browser';



let sGbComponentId = 'LGT_CashMemo';   // Cash Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let ManageCashGcDataActions: any = {};
let ManageCashSummary: any = {};
let ManageMsgPanel: any = {};
let oGbCashEnableDisableDataMatrix: any = {};


@Component({
  selector: 'app-cash-memo',
  templateUrl: './cashmemoentry.component.html',
  styleUrls: ['./cashmemoentry.component.css']
})

export class CashMemoEntryComponent implements OnInit {
  IsDirectPrint: boolean = true;
  hardcodedBase64: string = '';
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private dialog: MatDialog,
    private sanitizer: DomSanitizer,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private ngZone: NgZone
  ) { }

  @ViewChildren('CustomerName,LRNo,Bank,GCModal,btnSelectGcListAvailableForCash', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
  @ViewChild('video', { static: false }) video!: ElementRef<HTMLVideoElement>;
  @ViewChild('canvas', { static: false }) canvas!: ElementRef<HTMLCanvasElement>;

  capturedPhoto: SafeUrl | null = null;
  stream: MediaStream | null = null;
  qrString: string = '';

  sticky: boolean = false;
  elementPosition: any;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  /* Each page will have these data sets by sure just change 'oCashDataEntity' to 'o<componentid>DataEntity' */
  oCashDataEntity: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oCashDetailEmptyRecord: any = {};
  oCashChargeDetailEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  ISShow: boolean = true;
  ISDisable: boolean = true;
  ISPartyDisable: boolean = false;
  oReceiver: string = "";
  oTDS: number = 0;
  oDeduction: number = 0;
  isMODdisable: boolean = false;
  IsSaveClick: boolean = false;
  IsSaveClicked: boolean = false;
  ISVarFinal: boolean = false;
  IsPostDone: number = 0;
  oLRData: any = {};
  oCancelNote: string = "";
  ISEDIT: boolean = false;
  oLRD: string = '';
  oLRwID: number = 0;
  sDisableFinalNClose: string = "0";
  nPendingDrsCount = 0;
  nUnparkedLhsCount = 0;
  nPendingSettlementCount = 0;
  nGbEntityRowId: any = -1;
  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = $("body")[0].scrollTop;
    if (this.menuElement.first.nativeElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  @HostListener('document:keydown.control.s', ['$event']) onKeydownHandler(event: KeyboardEvent) {
    event.preventDefault();
    let sUserEntryCashEntityGraph: string = JSON.stringify(oGbThis.oCashDataEntity);
    console.log(sUserEntryCashEntityGraph);
    if (oGbThis.IsPostDone != 1) {
      this.CalculateGST('1');
    }
    else {
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', "Challen Final and not allow to change from cash Invoice.", ['ok']);
    }
  }

  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    if (oGbThis.ISEDIT == true) {
      this.onClickEditClickGcNo();
    }
    else {
      this.addLrtoGrid(event);
    }
  }


  @HostListener('document:keydown.control.x', ['$event']) onKeydownHandler2(event: KeyboardEvent) {
    console.log('Ctrl x');
    event.preventDefault();
    oGbThis.onClickNewEntry(KeyboardEvent, '-1');
  }

  fieldsChange(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {
      oGbThis.oComboDialogService.enableOrDisableComboInputs('CustomerName', true);

      oGbThis.oCashDataEntity.cashchallenHead.Customer.Code = -1;
      oGbThis.oCashDataEntity.cashchallenHead.Customer.Text = '';
    }
    else {
      oGbThis.oComboDialogService.enableOrDisableComboInputs('CustomerName', false);
      oGbThis.oCashDataEntity.cashchallenHead.Customer.Code = -1;
      oGbThis.oCashDataEntity.cashchallenHead.Customer.Text = '';
    }
  }
  finalChange(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {


      oGbThis.oCashDataEntity.cashchallenHead.isFinal = 1;

    }
    else {
      oGbThis.oCashDataEntity.cashchallenHead.isFinal = 0;
    }
  }
  isApproveAccessfinalandclose: boolean = false;

  checkApproveAccessforfinalandclose(loginUserRowId: number): void {
    const rfqControl = oGbThis.oAppVariables?.LGT_IS_DISABLEFINALNONADMIN;

    if (rfqControl) {
      const controlIds = rfqControl.split(',').map(id => id.trim());
      this.isApproveAccessfinalandclose = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
    } else {
      this.isApproveAccessfinalandclose = false;
    }
    // if(rfqControl===undefined)
    //   {
    //     this.isApproveAccessfinalandclose = true; 

    //   }
    console.log("isApproveAccesstds", this.isApproveAccessfinalandclose)
  }
  shouldDisableFinalClose: boolean = false;
  onModeOfReceiptChange(selectedCode: string) {
    const Code = selectedCode;
    const selectedObj = this.oAppDataLists.BILL_RECEIPT_TYPES
      .find(x => x.Code === Code);

    if (selectedObj) {
      oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Text = selectedObj.Text;
    }
    const selectedOption = this.oAppDataLists.BILL_RECEIPT_TYPES
      .find(x => x.Code === selectedCode);

    if (selectedOption && (selectedOption.Text === "Cash")) {
      this.ISVarFinal = true;
      oGbThis.oCashDataEntity.cashchallenHead.isFinal = this.ISVarFinal ? 1 : 0;

    } else {
      //this.ISVarFinal = false;  
    }
    if (!oGbThis.isApproveAccessfinalandclose) {

      if (selectedOption.Text !== "Cash" && selectedOption.Text !== "Credit") {
        this.ISVarFinal = false;
        // this.shouldDisableFinalClose = true;   
      } else {
        this.shouldDisableFinalClose = false;
      }

      if (selectedOption.Text !== "Cash" && selectedOption.Text !== "Credit") {

        // this.ISVarFinal = false;
        this.shouldDisableFinalClose = true;
      }
      else if (selectedOption.Text === "Cash" || selectedOption.Text === "Credit") {
        this.ISVarFinal = true;

      }
      else {
        this.shouldDisableFinalClose = false;

      }
      oGbThis.oCashDataEntity.cashchallenHead.isFinal = this.ISVarFinal ? 1 : 0;
      console.log("oGbThis.oCashDataEntity.cashchallenHead.isFinal", oGbThis.oCashDataEntity.cashchallenHead.isFinal)
    }

  }


  showPOD(docNumber: string) {
    if (!docNumber) return;

    oGbThis.oRafaiMimetypeHandlar
      .Getimg(docNumber)
      .then((result) => {
        if (!result.success || !result.files?.length) return;

        const file = result.files[0];
        const cleanBase64 = file.Bytes?.replace(/\s/g, '') || '';

        const imageUrl = `data:image/${file.FileType.replace('.', '')};base64,${cleanBase64}`;

        // ✅ IMPORTANT FIX (this removes the warning)
        this.capturedPhoto = this.sanitizer.bypassSecurityTrustUrl(imageUrl);
      })
      .catch((error) => {
        console.error('Error fetching image:', error);
      });
  }

  startCamera() {
    this.capturedPhoto = null;
    if (this.stream) {
      this.stopCamera();
    }
    setTimeout(() => {
      if (!this.video || !this.video.nativeElement) {
        alert('Video element not ready.');
        return;
      }
      if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
        navigator.mediaDevices
          .getUserMedia({ video: true })
          .then((stream) => {
            this.stream = stream;
            this.video.nativeElement.srcObject = stream;
            this.video.nativeElement.play();
          })
          .catch((err) => {
            console.error('Error accessing webcam:', err);
            alert('Camera access denied or not available');
          });
      } else {
        alert('Camera API not supported in this browser.');
      }
    }, 0);
  }

  capturePhoto() {
    if (!oGbThis.stream) {
      alert('Start camera first');
      return;
    }

    const video = oGbThis.video.nativeElement;
    const canvas = oGbThis.canvas.nativeElement;

    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;

    const context = canvas.getContext('2d');
    if (!context) return;

    context.drawImage(video, 0, 0, canvas.width, canvas.height);

    oGbThis.capturedPhoto = canvas.toDataURL('image/png');

    canvas.toBlob((blob) => {
      if (!blob) return;

      const attachmentId = oGbThis.oCashDataEntity.cashchallenHead.AttachmentId;

      const file = new File([blob], `${attachmentId}.png`, {
        type: 'image/png',
      });

      oGbThis.uploadCapturedFile(file);
      oGbThis.stopCamera();
    }, 'image/png');
  }
  async uploadCapturedFile(file: File): Promise<void> {
    try {
      const docNo = 'BULK_UPLOAD';
      const attachmentId = oGbThis.oCashDataEntity.cashchallenHead.AttachmentId;
      oGbThis.oCashDataEntity.cashchallenHead.webimg = attachmentId;
      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Attachment ID not found.',
          'head',
        );
        return;
      }

      const extension = 'png';
      const fileNameWithoutExt = attachmentId;

      const renamedFile = new File(
        [file],
        `${fileNameWithoutExt}.${extension}`,
        {
          type: file.type,
          lastModified: file.lastModified,
        },
      );

      const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(
        [renamedFile],
        docNo,
      );

      if (!result.success) {
        // ManageMsgPanel.showScreenMessage(
        //   MsgType.Error,
        //   result.message,
        //   'head'
        // );
        alert('Upload failed: ' + result.message);
      } else {
        this.oComboDialogService
          .openInfoDialog(
            'Save',
            'Save Status',
            'Document Uploaded Succesfully',
            ['ok'],
          )
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              result.message,
              'head',
            );
          });
        oGbThis.oCashDataEntity.cashchallenHead.webimg = fileNameWithoutExt;
      }
    } catch (err) {
      console.error('Upload error:', err);
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Upload failed', 'head');
    }
  }
  async deletePhoto() {
    const imageName = oGbThis.oCashDataEntity.cashchallenHead.webimg;

    if (imageName) {
      await oGbThis.oRafaiMimetypeHandlar.deleteimg(
        'BULK_UPLOAD',
        `${this.oCashDataEntity.cashchallenHead.webimg}.png`,
      );
    }

    this.capturedPhoto = null;
    this.oCashDataEntity.cashchallenHead.webimg = null;

    this.stopCamera();
  }
  stopCamera() {
    if (this.stream) {
      this.stream.getTracks().forEach((track) => track.stop());
      this.stream = null;
    }
    if (this.video) {
      this.video.nativeElement.srcObject = null; // important reset
    }
  }



  decimalFilter(event: any) {
    const reg = /^\d*(\.\d{0,2})?$/;
    let input = event.target.value + String.fromCharCode(event.charCode);


    if (!reg.test(input)) {

      event.preventDefault();
      //event.target.value=0;
    }
  }

  defaultFilters(event: any, item: any) {
    if (event.target.value == '') {
      item.chrg_value = 0;
    }

  }
  defaultFilter(event: any, item: any) {

    if (item == 'TDS') {
      if (oGbThis.oTDS == '') {
        oGbThis.oTDS = 0;
      }
    }
    else if (item == 'DED') {
      if (oGbThis.oDeduction == '') {
        oGbThis.oDeduction = 0;
      }
    }

  }
  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {

      ManageCashSummary.refreshCashSummaryData();
    }
  }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.nGbEntityRowId = parseInt(sGbEntityRowId)
      console.log('nGbEntityRowId', oGbThis.nGbEntityRowId)
      oGbThis.CheckPreviousDayUnsettledDRS();
      oGbThis.CheckPreviousDayDaysUnparkedLhs();
      oGbThis.getCashEntryPageData();


    });


  }
  paymentStatus: string = ''; // can be 'pending', 'success', 'failed'

  //Example usage: update this after payment response
  updatePaymentStatus(status: string) {
    this.paymentStatus = status.toLowerCase();
  }
  isQRVisible = false;
  getPaymentStatusIcon(status: string): string {
    switch (status) {
      case 'done':
      case 'success':
      case 'COMPLETED':
        return 'https://cdn-icons-png.flaticon.com/512/845/845646.png';
      case 'failed':
      case 'cancelled':
      case 'FAILED':
        return 'https://cdn-icons-png.flaticon.com/512/1828/1828665.png';
      default:
        return 'https://cdn-icons-png.flaticon.com/512/189/189792.png';
    }
  }
  finalQRImage: string = "";
  isInvalidQR: boolean = false;

  getQRString(): void {
    const sContext = 'getQRStringData';

    const oInputParms: any = {
      transactionId: oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo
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

        const qrData = result[0];

        let rawQr = qrData.QR_string || "";
        let decodedQr = decodeURIComponent(rawQr);
        this.qrString = encodeURIComponent(decodedQr);

        this.paymentStatus = (qrData.payment_status || "PENDING").toUpperCase();
        this.isQRVisible = true;
        // this.paymentStatus = "COMPLETED";

        this.updateQRImage();
      }
    );
  }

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


  getQRString1(): void {
    const sContext = 'getQRStringData';
    const oInputParms: any = {
      "transactionId": oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo
      //"transactionId": "CS2200359885"
    };

    const oDataInPackets: any = { "SearchParms": JSON.stringify(oInputParms) };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,   // same as before
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        // ✅ Get the result returned from API
        if (oApiResponse?.DataOutPackets?.QRResult) {
          const result = JSON.parse(oApiResponse.DataOutPackets.QRResult);

          if (result.length > 0) {
            const qrData = result[0];
            let rawQr = qrData.QR_string;
            this.qrString = encodeURIComponent(rawQr);

            // this.qrString = qrData.QR_string;
            this.paymentStatus = qrData.payment_status || '';
            this.getPaymentStatusIcon(this.qrString);

          }
        } else {
          this.qrString = '';
          this.paymentStatus = 'FAILED';
          console.warn('No QRResult found in API response');
          this.getPaymentStatusIcon(this.qrString);
        }
      }
    );
  }
  getPaymentStatus2(): void {
    const sContext = 'checkStatus';
    const oInputParms: any = {
      //"transactionId": oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo
      "TransactionId": "CS2200359885"
    };

    const oDataInPackets: any = { "SearchParms": JSON.stringify(oInputParms) };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,   // same as before
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        // ✅ Get the result returned from API
        if (oApiResponse?.DataOutPackets?.QRResult) {
          const result = JSON.parse(oApiResponse.DataOutPackets.QRResult);

          if (result.length > 0) {
            const qrData = result[0];
            this.qrString = qrData.QR_string;
            this.paymentStatus = qrData.payment_status || '';
            this.getPaymentStatusIcon(this.qrString);

          }
        } else {
          this.qrString = '';
          this.paymentStatus = 'FAILED';
          console.warn('No QRResult found in API response');
          this.getPaymentStatusIcon(this.qrString);
        }
      }
    );
  }
  getPaymentStatus(): void {
    const sContext = 'checkStatus';
    const oInputParms: any = {
      TransactionId: oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo // use dynamic value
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
    }
    );
  }

  toggleQR(): void {
    this.isQRVisible = !this.isQRVisible;
    if (this.isQRVisible) {
      this.getQRString();
    }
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

  setDefaultValues(): void {

    if (this.IsNewDataEntity()) {
      //by default set final and close auto tick and disables
      let nISFINALTICKFORPAIDGC = oGbThis.oAppVariables["ISFINALTICKFORPAIDGC"] ? oGbThis.oAppVariables["ISFINALTICKFORPAIDGC"] : 0;

      oGbThis.ISVarFinal = nISFINALTICKFORPAIDGC == 0 ? false : true;

      oGbThis.oCashDataEntity.cashchallenHead.isFinal = oGbThis.ISVarFinal == true ? 1 : 0;
    }
  }

  getCashEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getCashEntryPageData';
    //LGT_CASH_PRINT_URL
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_COM_GODOWN,LGT_IS_COM_MODE_CRED,LGT_IS_COM_MODE_UPI,LGT_IS_COM_MODE_UPI_CRED,IsFinalTickForPaidGC,LGT_IS_PHONEPAY_INTEGRATION,JWF_GST_STATE_COMPARE,LGT_IS_DISABLEFINALNONADMIN,LGT_IS_WEBCAM_SHOW,LGT_IS_CS_EDIT_ADMIN,LGT_IS_APPLYVALIDATION_RECVPHN,Lgt_disableCSdrs_Deducton,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_CS_PRINT_URL,LGT_CS_DISABLE_FINAL_N_CLOSE",
      "AppListRefNames": "BILL_RECEIPT_TYPES,TEMPO_SHEET_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(" oGbThis.oAppDataLists", oGbThis.oAppDataLists);
      console.log(" oGbThis.oAppVariables", oGbThis.oAppVariables);
      console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)
      oGbThis.checkApproveAccess();
      oGbThis.checkApproveAccessforfinalandclose(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code);
      oGbThis.oCashDataEntity = JSON.parse(oApiResponse.DataOutPackets["CashDataEntity"]);
      console.log(" oGbThis.oAppDataLists", oGbThis.oAppDataLists);
      let sCompCredit: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_CRED']
      let sCompUpi: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_UPI']
      let sCompUpiCred: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_UPI_CRED']
      const cashobj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
        x => x.Text.toUpperCase() === "CASH"
      );
      if (sGbEntityRowId == '-1') {
        oGbThis.oCashDataEntity.cashchallenHead.AttachmentId = 'CS' + UtilityService.getRandomRowId();
        if (sCompCredit == "1") {
          const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            x => x.Text.toUpperCase() === "CREDIT"
          );

          if (cardswapObj) {
            oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment = cardswapObj;
          } else {
            oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment = cashobj;

          }
        }
        else if (sCompUpi == "1") {
          const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            x => x.Text.toUpperCase() === "UPI"
          );

          if (cardswapObj) {
            oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment = cardswapObj;
          } else {
            oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment = cashobj;

          }
        }
        else if (sCompUpiCred == "1") {
          const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            x => x.Text.toUpperCase() === "UPI CREDIT"
          );

          if (cardswapObj) {
            oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment = cardswapObj;
          } else {
            oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment = cashobj;

          }
        }


      }
      if (oGbThis.oCashDataEntity.cashchallenHead.webimg) {
        oGbThis.showPOD(oGbThis.oCashDataEntity.cashchallenHead.webimg); // fetch by AttachmentId
      } else {
        oGbThis.capturedPhoto = null;
      }
      oGbThis.oCashDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CashDetailEmptyRecord"]);
      oGbThis.oCashChargeDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CashChargeDetailEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);
      console.log("Cash Data Entity:", oGbThis.oCashDataEntity);
      if (sGbEntityRowId == '-1') {
        oGbThis.oCashDataEntity.cashchallenHead.GodownName.Code = oGbThis.oLogisticSessionData.LoginGodown.Code
        oGbThis.oCashDataEntity.cashchallenHead.GodownName.Text = oGbThis.oLogisticSessionData.LoginGodown.Text
      }
      ManageCashSummary.refreshCashSummaryData();
      oGbThis.addDebugInfo(JSON.stringify(oSessionData));
     // oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupCashPageFieldDataMatrix();
      //console.log("Is admin",  oGbThis.oLogisticSessionData.LoginUserAccessClass?.Text)
      //console.log(" oGbThis.oCashDataEntity",   oGbThis.oCashDataEntity)
      oGbThis.sDisableFinalNClose = oGbThis.oAppVariables['LGT_CS_DISABLE_FINAL_N_CLOSE'];
      oGbThis.setDefaultValues();
      // if(sGbEntityRowId!="-1")
      // { 
      //   if(oGbThis.oCashDataEntity.cashchallenHead.TransactionDate !=null)
      //     {
      //     var date = new Date(oGbThis.oCashDataEntity.cashchallenHead.TransactionDate.toString())
      //     oGbThis.oCashDataEntity.cashchallenHead.TransactionDate =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10);  
      //     }
      // }
      // else
      // {
      //   oGbThis.oCashDataEntity.cashchallenHead.TransactionDate =(new Date()).toISOString().substring(0,10);
      // }
      // oGbThis.IsPostDone=oGbThis.oCashDataEntity.cashchallenHead.isFinal;

      // if(oGbThis.IsPostDone==1)
      //   {
      //     oGbThis.ISVarFinal=true;
      //   }

      oGbThis.setupCashEnableDisableDataMatrix();
      ManageCashSummary.refreshCashSummaryData();
      console.log("value", oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Code)
      oGbThis.onModeOfReceiptChange(oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Code);

      // setTimeout(function() {  
      //   if(oGbThis.oCashDataEntity.cashchallenHead.Customer.Code > -1)
      //   {
      //     $('#exampleCheck1').prop('checked', true);

      //   }
      //   oGbThis.oComboDialogService.enableOrDisableComboInputs('CustomerName', false);
      // oGbThis.onFormChangeEvent({"target": { "id": "ModeofReceipt"}}) }, 500);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  isApproveAccessdeduction: boolean = false;

  checkApproveAccess(loginUserRowId: number): void {
    const rfqControl = oGbThis.oAppVariables?.LGT_DISABLECSDRS_DEDUCTON;

    if (rfqControl) {
      const controlIds = rfqControl.split(',').map(id => id.trim());
      this.isApproveAccessdeduction = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
    } else {
      this.isApproveAccessdeduction = false;
    }
    if (rfqControl === undefined) {
      this.isApproveAccessdeduction = true;

    }
    console.log("isApproveAccesstds", this.isApproveAccessdeduction)
  }

  /* 
    *** Section 2 - All combo and dialogs on page to be setup  ***     
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {

    oGbThis = this;
    if (oGbThis.menuElement.length > 0) {
      oGbThis.elementPosition = oGbThis.menuElement.first.nativeElement.offsetTop;
    }

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectCommonCustomer':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonBank':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
       oSearchDataSpec.CustomSearchParms['paymode'] = oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Code;

        break;

      case 'SelectGcListAvailableforCashInvoice':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageCashGcDataActions.getExistingCashGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = oGbThis.oCashDataEntity.cashchallenHead.Customer.Code <= 0 ? '' : oGbThis.oCashDataEntity.cashchallenHead.Customer.Code;
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;

      case 'SelectGcListforCashInvoiceModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%';
        oSearchDataSpec.ExcludeRowIds = ManageCashGcDataActions.getExistingCashGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = oGbThis.oCashDataEntity.cashchallenHead.Customer.Code <= 0 ? '' : oGbThis.oCashDataEntity.cashchallenHead.Customer.Code;
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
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

      case 'SelectCommonCustomer':
        oGbThis.oCashDataEntity.cashchallenHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oCashDataEntity.cashchallenHead.Customer.Text = aSelectedRecords[0].Text;
        sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Customer);

        break;
      case 'SelectCommonBank':
        oGbThis.oCashDataEntity.cashchallenHead.Bank.Code = aSelectedRecords[0].Code;
        oGbThis.oCashDataEntity.cashchallenHead.Bank.Text = aSelectedRecords[0].Text;
        sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);

        break;

      case 'SelectGcListAvailableforCashInvoice':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        //oGbThis.oAppLrDataLists =aSelectedRecords;
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListforCashInvoiceModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists.length = 0;
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Cash, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageCashGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedRecords[i].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
            break;
          }
        }
        if (!lIsGcNoAlreadyExists) {
          let lFeatureOnViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['ONELRONECASHBILL']) > 0 ? true : false)
          if (oGbThis.oCashDataEntity.cashchallenHead.Customer.Code < 0 ) {
            let aCashDetailsRecordsChk: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();
            if (aCashDetailsRecordsChk.length > 0) {


              if (lFeatureOnViaAppVar) {
                lIssSingleLr = true;
                oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
              }
            }
          }
          // if (lFeatureOnViaAppVar) {
          //       lIssSingleLr = true;
          //       oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
          //     }
          if (!lIssSingleLr) {
            if (lFeatureOnViaAppVar) {
              if (aSelectedRecords.length > 1) {
                lIssSingleLr = true;
                oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
              }

            }
            if (!lIssSingleLr) {
              for (var i = 0; i < aSelectedRecords.length; i++) {
                oGbThis.GetMultiLRData(aSelectedRecords[i].Code);


              }
            }

          }


        }


        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    oGbThis.addDebugInfo(sShowInDebug);
  }

  CheckPreviousDayUnsettledDRS() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oParams = {
      "nLoginBranch": oSessionData.LoginBranch.Code,
    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetUnSettledDRSCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending DRS Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        oGbThis.nPendingDrsCount = oApiResponse.oDataOutPackets.Result1[0].drs_count;
        oGbThis.nPendingSettlementCount = oApiResponse.oDataOutPackets.Result1[0].settlement_count;
        console.log("Pending DRS Count", oGbThis.nPendingDrsCount);
      }
      else { oGbThis.nPendingDrsCount = 0; oGbThis.nPendingSettlementCount = 0; }
    }
    );
  }
  //nUnparkedLhsCount

  CheckPreviousDayDaysUnparkedLhs() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    console.log("oSessionData.LoginBranch.Code", oSessionData.LoginBranch.Code);

    const oParams = {
      "BranchId": oSessionData.LoginBranch.Code,

    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetUnparkedLHSCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending Lhs Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        oGbThis.nUnparkedLhsCount = oApiResponse.oDataOutPackets.Result1[0].UnparkedLHSCount;
        console.log("")


      }
      else { oGbThis.nUnparkedLhsCount = 0; }
    }
    );
  }
  /* 
    *** Section 3 - All UI handlers  ***           
  */
  onCancelBtnClick(oEvent: any) {
    oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
    oGbThis.oComboDialogService.enableOrDisableComboInputs('CustomerName,LRNo,GCModal', ((oGbThis.nEnableCounter % 2) === 1 ? true : false));
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oCashDataEntity.cashchallenHead);

  }

  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageCashGcDataActions.removeSelectedGcFromCashEntity(sTargetId);
  }
  onLrConsigneeChange(oCashinvDetail: any) {
    // Mark the row as dirty/changed, so you can update later
    oCashinvDetail.isEdited = true;
    console.log("Updated LrConsignee:", oCashinvDetail.LrConsignee);
  }
  allowOnlyAlphabets(event: KeyboardEvent) {
    const pattern = /^[a-zA-Z\s]*$/;  // only letters & spaces
    const inputChar = String.fromCharCode(event.keyCode);

    if (!pattern.test(inputChar)) {
      event.preventDefault(); // block invalid input
    }
  }
  allowOnlyNumbers(event: KeyboardEvent): void {
    const charCode = event.which ? event.which : event.keyCode;

    // Allow only numbers (0–9)
    if (charCode < 48 || charCode > 57) {
      event.preventDefault();
    }
  }

  onClickEditClickGcNo() {
    //alert(oGbThis.oLRwID);
    let addval: number = 0;
    for (let i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oCashDataEntity.chargesDetails[i].title + " " + oGbThis.oCashDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oCashDataEntity.chargesDetails[i].chrg_value);
    }


    // alert(addval);
    let item: any;
    item = oGbThis.oCashDataEntity.cashchallendetails.find(x => x.RowId === oGbThis.oLRwID);
    if (item) {

      if (item.BookingAmount == null) {
        item.BookingAmount = 0;
      }
      if (item.BookingAmount == "") {
        item.BookingAmount = 0;
      }
      if (item.TDS == null) {
        item.TDS = 0;
      }

      if (item.Deduction == null) {
        item.Deduction = 0;
      }
      item.AdditionalCharges = addval;
      item.CSAmount = addval + parseFloat(item.BookingAmount);

      let ChkTdsDed: any = 0;
      ChkTdsDed = parseFloat(oGbThis.oTDS) + parseFloat(oGbThis.oDeduction);
      if (parseFloat(ChkTdsDed) > parseFloat(item.CSAmount)) {
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'TDS Val', "TDS and Deduction should be less than cs amount", ['Ok']);
      }
      else {

        item.Receiver = oGbThis.oReceiver;
        item.TDS = oGbThis.oTDS;
        item.Deduction = oGbThis.oDeduction;
        item.RecievedAmount = (parseFloat(item.CSAmount) - (parseFloat(item.TDS) + parseFloat(item.Deduction)));

        ///alert(item.CSAmount);

        let itemCharge: any[]
        itemCharge = oGbThis.oCashDataEntity.cashchallenCharges.filter(x => x.LrID === item.LrID);
        if (itemCharge) {
          let oCashSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(itemCharge)
          if (oCashSalesCharge.length > 0) {
            let arrID: any = [];

            for (var i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
              var Charge = oCashSalesCharge.find(x => x.ChargesType === oGbThis.oCashDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oCashDataEntity.chargesDetails[i].Charge_Type.Code));
              if (Charge) {
                arrID.push(parseInt(Charge.RowId));
                //oGbThis.oCashDataEntity.chargesDetails[i].chrg_value=Charge.ChargesAmount;
              }

            }


            arrID.forEach((element) => {

              let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oCashDataEntity.cashchallenCharges);
              oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oCashDataEntity.cashchallenCharges)

            });

          }
        }




        for (let i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCashChargeDetailEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oCashDataEntity.chargesDetails[i].RowId;
          if (oGbThis.sGbEntityRowId != "-1") {
            oNewCashChargDetailEmptyRecord.ParentRowId = sGbEntityRowId;
          }
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oCashDataEntity.chargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrChargeID = oGbThis.oCashDataEntity.chargesDetails[i].LrChargeRowId;
          oNewCashChargDetailEmptyRecord.LrID = item.LrID;

          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oCashDataEntity.chargesDetails[i].chrg_value;

          if (oGbThis.oCashDataEntity.chargesDetails[i].chrg_value !== null) {
            if (oGbThis.oCashDataEntity.chargesDetails[i].chrg_value !== 0) {
              oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
              oGbThis.oCashDataEntity.cashchallenCharges.push(oNewCashChargDetailEmptyRecord);
            }
          }
        }

        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
        let sSMsg: string = "Gc No '{0}' updated to CS";
        sSMsg = sSMsg.replace('{0}', oGbThis.oLRD);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', sSMsg, ['ok']);

        oGbThis.ISEDIT = false;
        oGbThis.oLRD = '';
        oGbThis.oLRwID = 0;
        oGbThis.oReceiver = '';
        oGbThis.oTDS = 0;
        oGbThis.oDeduction = 0;
        for (var i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
          oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
        }
      }

    }
    ManageCashSummary.refreshCashSummaryData();


  }
  onClickEditCancelGcNo() {
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;
    oGbThis.oReceiver = '';
    oGbThis.oTDS = 0;
    oGbThis.oDeduction = 0;
    for (var i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
      oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
    }
  }
  onClickEditGcNo(oDrsDtl: any) {
    // let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    // ManageDrsGcDataActions.removeSelectedGcFromDrsEntity(sTargetId);
    oGbThis.ISEDIT = true;
    oGbThis.oLRD = oDrsDtl.LrText;
    oGbThis.oLRwID = oDrsDtl.RowId;
    if (oGbThis.oTDS.toString() == "") {
      oGbThis.oTDS = 0;
    }
    if (oGbThis.oDeduction.toString() == "") {
      oGbThis.oDeduction = 0;
    }

    if (oDrsDtl.TDS == null) {
      oDrsDtl.TDS = 0;
    }
    if (oDrsDtl.TDS == "") {
      oDrsDtl.TDS = 0;
    }
    if (oDrsDtl.Deduction == null) {
      oDrsDtl.Deduction = 0;
    }
    if (oDrsDtl.Deduction == "") {
      oDrsDtl.Deduction = 0;
    }


    oGbThis.oTDS = oDrsDtl.TDS;
    oGbThis.oDeduction = oDrsDtl.Deduction;
    let item: any;
    item = oGbThis.oCashDataEntity.cashchallendetails.find(x => x.RowId === oDrsDtl.RowId);
    if (item) {


      oGbThis.oReceiver = item.Receiver;
      let itemCharge: any[];
      itemCharge = oGbThis.oCashDataEntity.cashchallenCharges.filter(x => x.LrID === item.LrID);
      if (itemCharge) {
        let oCashSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(itemCharge)
        if (oCashSalesCharge.length > 0) {


          for (var i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
            var Charge = oCashSalesCharge.find(x => x.ChargesType === oGbThis.oCashDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oCashDataEntity.chargesDetails[i].Charge_Type.Code));
            if (Charge) {
              oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = Charge.ChargesAmount;
            }
            else {
              oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
            }
          }
        }
        else {
          for (var i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
            oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
          }
        }
      }
      else {

        for (var i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
          oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
        }

      }

    }
  }



  onClickBackToCashViewList(oEvent: any) {
    let sRoutePath: string = "CashMemoList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  DeleteCs(Case: number): void {

// 1 for delete cs only ,2 for update delivery status


    let lReadyToCallApi = false, sContext = 'DeleteCashMemo',
      oInputParms: any = {
        docTypeTbl_id: 1001,
        docRowid: sGbEntityRowId,
      },
      oDataInPackets: any = {
        "ProcedureName": "usp_cancel_Doc",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      }

    if (confirm("Are you sure you want to delete this entry?")) {
      // User clicked OK, proceed with API call
      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          console.log("API Response:", oApiResponse);
          oGbThis.onClickNewEntry(null, '-1');
        }
      );
    } else {
      // User clicked Cancel
      console.log("Delete cancelled by user.");
    }

  }
  CancelCashInvoice(oEvent: any): void {

    let lReadyToCallApi = false, sContext = 'CancelCashInvoiceData';
    let oDataInPackets: any = {
      "EntityRowId": sGbEntityRowId.toString(),
      "InvoiceNo": oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo.toString(),
      "CancelNote": oGbThis.oCancelNote.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      if (oApiResponse.Result < 0) {
        ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
      }
      else {
        let sMsg: string = "Cash Invoice No '{0}' cancelled successfully.";
        sMsg = sMsg.replace('{0}', oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo.toString());
        alert(sMsg);

        let sRoutePath: string = "CashMemoList";

        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams:
            { LegacySessionId: sGbLegacySessionId },
          queryParamsHandling: null
        }
        );
      }





    });
  }

  addLrtoGrid(oEvent: any): void {

    console.log(this.oReceiver + " " + this.oTDS + " " + this.oDeduction);
    let addval: number = 0;
    let WsLRID: number = 0;
    for (let i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oCashDataEntity.chargesDetails[i].title + " " + oGbThis.oCashDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oCashDataEntity.chargesDetails[i].chrg_value);
    }
    if (this.oTDS.toString() == "") {
      this.oTDS = 0;
    }
    if (this.oDeduction.toString() == "") {
      this.oDeduction = 0;
    }
    oGbThis.oAppLrDataLists[0].TDS = this.oTDS;
    oGbThis.oAppLrDataLists[0].Deduction = this.oDeduction;
    oGbThis.oAppLrDataLists[0].Receiver = this.oReceiver;
    oGbThis.oAppLrDataLists[0].AdditionalCharges = addval.toFixed(2);
    oGbThis.oAppLrDataLists[0].CSAmount = addval + parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount);
    let ChkTdsDed: any = 0;
    ChkTdsDed = parseFloat(oGbThis.oAppLrDataLists[0].TDS) + parseFloat(oGbThis.oAppLrDataLists[0].Deduction);
    if (parseFloat(ChkTdsDed) > oGbThis.oAppLrDataLists[0].CSAmount) {
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'TDS Val', "TDS and Deduction should be less than cs amount", ['Ok']);
    }
    else {
      WsLRID = parseInt(oGbThis.oAppLrDataLists[0].Code)
      if (ManageCashGcDataActions.isAllowGcsToAddInNewMode()) {

        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Cash, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        if (oGbThis.oCashDataEntity.cashchallenHead.Customer.Code < 0) {
          let aCashDetailsRecordsChk: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();
          if (aCashDetailsRecordsChk.length > 0) {
            let lFeatureOnViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['ONELRONECASHBILL']) > 0 ? true : false)

            if (lFeatureOnViaAppVar) {
              lIssSingleLr = true;
              oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
            }
          }
        }
        if (!lIssSingleLr) {


          //getNonDeletedCashDetails
          lIsGcNoAlreadyExists = ManageCashGcDataActions.isGcNoAlreadyExists(oGbThis.oAppLrDataLists[0]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists[0].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
          }


          if (!lIsGcNoAlreadyExists) {
            ManageCashGcDataActions.addSelectedGcsToCashEntity();
            this.oTDS = 0;
            this.oDeduction = 0;
            this.oReceiver = "";
            // if(oGbThis.oAppLrDataLists.length > 0)
            // {
            //   //oGbThis.('PartyDisable');
            // }
            for (let i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {

              if (oGbThis.oCashDataEntity.cashchallenCharges.some(t => t.ChargesType === oGbThis.oCashDataEntity.chargesDetails[i].RowId && t.LrID === oGbThis.oAppLrDataLists[0].Code)) {
                oGbThis.oCashDataEntity.cashchallenCharges.forEach((person) => {
                  if (oGbThis.oCashDataEntity.chargesDetails[i].RowId == person.ChargesType)
                    person.chrg_value = oGbThis.oCashDataEntity.chargesDetails[i].chrg_value;

                });
                oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;

              }
              else {
                let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCashChargeDetailEmptyRecord));
                oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
                oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oCashDataEntity.chargesDetails[i].RowId;
                if (oGbThis.sGbEntityRowId != "-1") {
                  oNewCashChargDetailEmptyRecord.ParentRowId = sGbEntityRowId;
                }
                oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oCashDataEntity.chargesDetails[i].Charge_Type.Code;
               // oNewCashChargDetailEmptyRecord.LrChargeID = oGbThis.oCashDataEntity.chargesDetails[i].LrChargeRowId;
               

                oNewCashChargDetailEmptyRecord.LrID = oGbThis.oAppLrDataLists[0].Code;
                oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oCashDataEntity.chargesDetails[i].chrg_value;

                if (oGbThis.oCashDataEntity.chargesDetails[i].chrg_value !== null) {
                  if (oGbThis.oCashDataEntity.chargesDetails[i].chrg_value !== 0) {
                    oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
                    oGbThis.oCashDataEntity.cashchallenCharges.push(oNewCashChargDetailEmptyRecord);
                  }
                }

              }
            }

            let bkBookingAmount: number = parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount)
            if (bkBookingAmount > 0) {
              this.GetBookingChargesByLR(WsLRID)
            }

          }
          oGbThis.oAppLrDataLists.length = 0;
          ManageCashSummary.refreshCashSummaryData();
        }
        $("input[name='LRNo_input']").val('');
        $("input[name='LRNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='LRNo_input']").focus();
      }
    }
  }

  /* Pradeep 28-08-2024 Added Cash memo contract apply, API brings second result as applied charges */
  GetLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oCashMemoAppliedCharges: any = {};
      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oAppLrDataLists.length = 0;

      let oAppLrDataListsEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord));
      oAppLrDataListsEmptyRecord = oGbThis.oLRData[0];
      oGbThis.oReceiver = oGbThis.oLRData[0].LrConsignee.replace(/'/g, "");
      oGbThis.oAppLrDataLists.push(oAppLrDataListsEmptyRecord);

      oCashMemoAppliedCharges = JSON.parse(oApiResponse.DataOutPackets["CashMemoAppliedCharges"]);
      oGbThis.oCashDataEntity.chargesDetails.forEach(function (oChargesDetail: any) {
        let dAppliedAmount: number = parseFloat(oCashMemoAppliedCharges[oChargesDetail.chrg_code].AppliedAmount);
        $('#DY' + oChargesDetail.RowId).prop("disabled", false);
        if (dAppliedAmount > 0) {
          oChargesDetail.chrg_value = dAppliedAmount;
          $('#DY' + oChargesDetail.RowId).prop("disabled", true);
        }
      });

      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus(); 

    });
  }
  GetMultiLRData(LRID: number): void {

    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;;
    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      let addval: number = 0;

      for (let i = 0; i < oGbThis.oCashDataEntity.chargesDetails.length; i++) {
        oGbThis.oCashDataEntity.chargesDetails[i].chrg_value = 0;
      }

      oGbThis.oTDS = 0;

      oGbThis.oDeduction = 0;

      oGbThis.oLRData[0].TDS = oGbThis.oTDS;
      oGbThis.oLRData[0].Deduction = oGbThis.oDeduction;
      oGbThis.oLRData[0].Receiver = '';
      oGbThis.oLRData[0].AdditionalCharges = addval.toFixed(2);
      oGbThis.oLRData[0].CSAmount = addval + parseFloat(oGbThis.oLRData[0].BookingAmount);
      let oAppLrDataListsEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord));
      oAppLrDataListsEmptyRecord = oGbThis.oLRData[0];

      oGbThis.oAppLrDataLists.push(oAppLrDataListsEmptyRecord);

      ManageCashGcDataActions.addSelectedGcsToCashEntity();

      let WsLRID: number = 0;
      WsLRID = parseInt(oGbThis.oLRData[0].Code)
      let bkBookingAmount: number = parseFloat(oGbThis.oLRData[0].BookingAmount)
      if (bkBookingAmount > 0) {
        oGbThis.GetBookingChargesByLR(WsLRID)
      }
      oGbThis.oTDS = 0;
      oGbThis.oDeduction = 0;
      oGbThis.oReceiver = "";
      oGbThis.oAppLrDataLists.length = 0;
      ManageCashSummary.refreshCashSummaryData();
      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus(); 

    });
  }

  GetBookingChargesByLR(lr_row_id: number): void {
    let lReadyToCallApi = false, sContext = 'getBookingChargesByLR';
    let oDataInPackets: any = {
      "lr_row_id": lr_row_id.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oBookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["BookingChargesByLRDataEntity"]);

      if (oGbThis.oBookingDataEntity.oChargesDetails.length > 0) {
        for (let i = 0; i < oGbThis.oBookingDataEntity.oChargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCashChargeDetailEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oBookingDataEntity.oChargesDetails[i].RowId;
          if (oGbThis.sGbEntityRowId != "-1") {
            oNewCashChargDetailEmptyRecord.ParentRowId = sGbEntityRowId;
          }
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oBookingDataEntity.oChargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = lr_row_id;
          oNewCashChargDetailEmptyRecord.LrChargeID = oGbThis.oBookingDataEntity.oChargesDetails[i].LrChargeRowId;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value;

          if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== null) {
            if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== 0) {
              oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value = 0;
              oGbThis.oCashDataEntity.cashchallenCharges.push(oNewCashChargDetailEmptyRecord);
            }
          }

        }
      }



    });
  }

  setupCashPageFieldDataMatrix(): void {
    if (sGbEntityRowId != "-1") {
      if (oGbThis.oCashDataEntity.cashchallenHead.TransactionDate != null) {
        var date = new Date(oGbThis.oCashDataEntity.cashchallenHead.TransactionDate.toString())
        oGbThis.oCashDataEntity.cashchallenHead.TransactionDate = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
      }
    }
    else {
      oGbThis.oCashDataEntity.cashchallenHead.TransactionDate = (new Date()).toISOString().substring(0, 10);
    }
    oGbThis.IsPostDone = oGbThis.oCashDataEntity.cashchallenHead.isFinal;

    if (oGbThis.IsPostDone == 1) {
      oGbThis.ISVarFinal = true;
    }
  }

  setupCashEnableDisableDataMatrix(): void {
    let cashSaveExpr = "";

    if (oGbThis.oAppVariables['LGT_IS_CS_EDIT_ADMIN'] == '1') {
      //cashSaveExpr = "(oGbThis.IsPostDone==1 && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')   ? true : false";
    cashSaveExpr =
"((oGbThis.IsPostDone==1 && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') || " +
"(oGbThis.IsPostDone==0 && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin' && oGbThis.oCashDataEntity.cashchallenHead.ObjId != 1001)) ? true : false";
    } else {

      cashSaveExpr = "(oGbThis.IsPostDone==1 || oGbThis.oCashDataEntity.cashchallenHead.ObjId == 269  || oGbThis.oCashDataEntity.cashchallenHead.ObjId == 20 ) ? true : false";
    }

     let cashSaveExprMain = "";

    if (oGbThis.oAppVariables['LGT_IS_CS_EDIT_ADMIN'] == '1') {
      cashSaveExprMain = "(oGbThis.IsPostDone==1 && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')  ? true : false";
    } else {

      cashSaveExprMain = "(oGbThis.IsPostDone==1 || oGbThis.oCashDataEntity.cashchallenHead.ObjId == 269   ) ? true : false";
    }
    oGbCashEnableDisableDataMatrix = {
      "CustomerName": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE' ? true : false"),
      "ModeofReceipt": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1' && sPayModeRefText !== 'CASH' && oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Code!='-1') || (oGbThis.IsPostDone==1)  ? true : false"),
      "ChequeOrTransactionId": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT' || (oGbThis.IsPostDone==1)  ? true : false"),
      "ChequeOrTransactionDate": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT' || (oGbThis.IsPostDone==1) ? true : false"),
      "Bank": new EnableDisableEntry(ControlType.TelrikJqCombo, "sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT' || (oGbThis.IsPostDone==1) ? true : false"),
      "PartyCheckBox": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1') || sParty==='TRUE'  ? true : false"),
      // "CashSave": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone==1 && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')  ? true : false"),
      "CashSave": new EnableDisableEntry(ControlType.Html, cashSaveExpr),
      "CashSaveMain": new EnableDisableEntry(ControlType.Html, cashSaveExprMain),

      "CashCancel": new EnableDisableEntry(ControlType.Html, " (sGbEntityRowId=='-1')? true : false"),
      "finalclose": new EnableDisableEntry(ControlType.Html, " ( (oGbThis.IsPostDone==1) || oGbThis.sDisableFinalNClose=='1')? true : false")
    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processCashEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbCashEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sParty: string = '', sFinal: string = '', sPayModeRefText: string = '', scomboParty: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'Bank'];

    /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
    var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Code)

    sPayModeRefText = MOT.RefText;
    if ((aNonCashAdvanceFields.indexOf(sControlId) > -1)) {

    }
    if (sControlId == 'CustomerName') {
      if (sGbEntityRowId == '-1') {
        if (!$("#PartyCheckBox").prop('checked')) {
          scomboParty = 'TRUE';
        }
      }

      if (oGbThis.oCashDataEntity.cashchallenHead.Customer.Code > -1) {
        $('#PartyCheckBox').prop('checked', true);

      }
    }

    if (sControlId == 'finalclose') {

      if (oGbThis.IsPostDone == 1) {

        sFinal = 'TRUE'
      }
    }
    sParty = ''

    let aCashDetailsRecords: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();
    if (aCashDetailsRecords.length > 0) {
      sParty = 'TRUE';
    }

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        lTelrikEnableState = (lRetValue) ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
      }
      //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
    }
    return lRetValue;
  }

  IsNewDataEntity(): boolean {

    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oCashDataEntity.cashchallenHead);
    return lIsNewDataEntity;
  }

  CalculateGST(oEvent: any): void {

    let isval: boolean = true;
    if (oEvent == '1') {
      oGbThis.IsSaveClick = true;
      isval = this.cashError();
    }
    //this.CalculateGST();
    if (isval) {
      if (oGbThis.oAppVariables['JWF-APPLY-GST'].toString() == '1') {



        let LRstringComa: string = '';
        let LRstring: string = '';
        let aCashDetailsRecords: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();
        if (aCashDetailsRecords.length > 0) {
          for (let i = 0; i < aCashDetailsRecords.length; i++) {

            LRstringComa = LRstringComa + aCashDetailsRecords[i].LrID.toString() + ':' + aCashDetailsRecords[i].CSAmount.toString() + ',';

          }
        }

        var n = LRstringComa.lastIndexOf(",");
        LRstring = LRstringComa.substring(0, n)

        if (LRstring != '') {
          let lReadyToCallApi = false, sContext = 'CalulateGST';
          let oDataInPackets: any = {
            "JWF_GST_STATE_COMPARE": oGbThis.oAppVariables['JWF_GST_STATE_COMPARE'].toString(),
            "JWF_BUS_ACC_STATE": oGbThis.oAppVariables['JWF-BUS-ACC-STATE'].toString(),
            "LRSstr": LRstring.toString()
          };

          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

            oGbThis.oCalulateGST = JSON.parse(oApiResponse.DataOutPackets["CalulateGST"]);
            if (oGbThis.oCalulateGST.oGSTDATA.length > 0) {
              for (let i = 0; i < oGbThis.oCalulateGST.oGSTDATA.length; i++) {
                oGbThis.oCashDataEntity.cashchallendetails.forEach(oSelectedLr => {
                  if (oSelectedLr.LrID == oGbThis.oCalulateGST.oGSTDATA[i].lrID) {
                    oSelectedLr.CGST = oGbThis.oCalulateGST.oGSTDATA[i].CGST.toFixed(2);
                    oSelectedLr.SGST = oGbThis.oCalulateGST.oGSTDATA[i].SGST.toFixed(2);
                    oSelectedLr.IGST = oGbThis.oCalulateGST.oGSTDATA[i].IGST.toFixed(2);

                  }

                });
              }

              ManageCashSummary.refreshCashSummaryData();
            }
            //alert(oEvent);
            if (oEvent == '1') {

              oGbThis.CashInvEntrySave();
            }



          });
        }
      }
      else {
        if (oEvent == '1') {

          oGbThis.CashInvEntrySave();
        }
      }
    }
  }

  CashInvEntrySave(): void {
    if (oGbThis.IsSaveClicked === true) return;

    oGbThis.IsSaveClick = true;

    let sUserEntryCashEntityGraph: string = JSON.stringify(oGbThis.oCashDataEntity),
      oDataInPackets: any = { "saveCashEntityGraphMain": sUserEntryCashEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveCashEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oCashDataEntity.cashchallenHead)
    let isval: boolean = true;
    //isval=this.cashError(); 
    //this.CalculateGST();
    if (isval) {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);

      if (confirm("Are you sure you want to Save Cash Entry?")) {
        oGbThis.IsSaveClicked = true;
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          oGbThis.IsSaveClicked = false;
          if (oApiResponse.Result < 0) {
          //  ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
          const errorMsg = oApiResponse.ErrorMsg || '';

  if (errorMsg.toLowerCase().indexOf('duplicate key') !== -1) {

    const dialogMessage = 'This entry seems to have already been saved (possibly by another user or a previous click). ' +
                           'Please click OK and Save again to continue.'
                            + errorMsg;

    oGbThis.oComboDialogService
      .openInfoDialog('Resave', 'Duplicate Entry Found', dialogMessage, ['ok'])
      .afterClosed()
      .subscribe(() => {
      oGbThis.CashInvEntrySave();
      });

  } else {
    ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
  }
          }
          else if (lIsNewDataEntity) {
            // oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
            oGbThis.oCashDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            oGbThis.setupCashPageFieldDataMatrix();
            ManageCashGcDataActions.reloadAllComboData();
            oGbThis.IsSaveClick = false;

            //ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            alert(oApiResponse.DataOutPackets["StatusMsg"]);

            if (oGbThis.IsDirectPrint == true) { oGbThis.onPrintClick(oApiResponse.DataOutPackets["DocEntityId"]); }
            oGbThis.onClickNewEntry(null, '-1');
          }
          else {
            oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
            oGbThis.oCashDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            oGbThis.setupCashPageFieldDataMatrix();
            ManageCashGcDataActions.reloadAllComboData();
            //oGbThis.getCashEntryPageData();

            //ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            oGbThis.IsSaveClick = false;
            alert(oApiResponse.DataOutPackets["StatusMsg"]);

            if (oGbThis.IsDirectPrint == true) { oGbThis.onPrintClick(oApiResponse.DataOutPackets["DocEntityId"]); }
            oGbThis.onClickNewEntry(null, '-1');
          }

        });
      }
    }
  }

  cashError(): boolean {
    var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === oGbThis.oCashDataEntity.cashchallenHead.ModeOfPayment.Code)
    let strString: string = "";
    let isval: boolean = true;

    if (MOT.Code == -1) {
      isval = false;
      strString = "{Please select Mode Of Payment}";
      ManageMsgPanel.showScreenMessage('error', "Errors Found:  " + strString, oGbThis);
    }



    else if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {

      if (oGbThis.oCashDataEntity.cashchallenHead.Bank.Code < 0) {

        isval = false;
        strString = "{Please select Bank},";
      }

      else if (oGbThis.oCashDataEntity.cashchallenHead.TransactionDate == "") {
        isval = false;
        strString = "{Please Enter TransactionDate},";
      }
      else if (oGbThis.oCashDataEntity.cashchallenHead.TransactionID == null) {
        isval = false;
        strString = "{Please Enter Transaction No},";
      }
      else if (oGbThis.oCashDataEntity.cashchallenHead.TransactionID == 0) {
        isval = false;
        strString = "{Please Enter Transaction No},";
      }

    }
    if (sGbEntityRowId == '-1' && oGbThis.oAppVariables?.LGT_IS_COM_GODOWN == '1') {
      if (oGbThis.oCashDataEntity.cashchallenHead.GodownName.Code < 0) {
        isval = false;
        strString = "{Please select Godown From Login Page}";
      }
    }

    if (strString.length < 1) {
      if (oGbThis.oCashDataEntity.cashchallenHead.Customer.Code < 0) {
        if ($("#PartyCheckBox").prop('checked')) {
          isval = false;
          strString = "{Please select Customer}";
        }
      }
      if (strString.length < 1) {
        if (!ManageCashGcDataActions.isCashContainsAtLeastOneGC()) {
          isval = false;
          strString = "{Please select alteast one LR}";
        }
      }
    }

    //
    if (isval && oGbThis.oAppVariables['LGT_IS_APPLYVALIDATION_RECVPHN'] == '1') {
      let aCashGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
        oGbThis.oCashDataEntity.cashchallendetails
      );

      for (let record of aCashGCRecords) {
        if (!record.Receiver || record.Receiver.trim() === "") {
          isval = false;
          strString = `Please select Receiver in detail for LR No: ${record.LrText}`;
          break;
        }

        if (!record.PhoneNo || record.PhoneNo.toString().trim() === "") {
          isval = false;
          strString = `Please select Phone No in detail for LR No: ${record.LrText}`;
          break;
        }
      }
    }


    //
    if (!isval) {
      ManageMsgPanel.showScreenMessage('error', "Errors Found:  " + strString, oGbThis);
    }
    else {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);
    }
    return isval;
  }

  CashInvPrint(): void {
    let sCashPrintUrl: string = oGbThis.oAppVariables['LGT_CASH_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sCashPrintUrl = sCashPrintUrl.replace('{0}', oGbThis.oCashDataEntity.cashchallenHead.Invoice).replace('{1}', oSessionData.LoginUser.Code);
    sCashPrintUrl = sCashPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    oGbThis.addDebugInfo(sCashPrintUrl);
    window.open(sCashPrintUrl);
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onPrintClick(oEntityInfo: any): void {
    console.log('onPrintClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oCashDataEntity.cashchallenHead.InvoiceNo : oEntityInfo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_CS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    this.ngZone.run(() => {
      window.open(sPrintUrl, '_blank');
    });
  }
  // get shouldDisableFinalClose(): boolean {
  //   const modeText = oGbThis.oCashDataEntity?.cashchallenHead?.ModeOfPayment?.Text || '';
  //   const loginUser = oGbThis.oLogisticSessionData?.LoginUser?.Text || '';

  //   // if mode is Cash or Credit AND user is not Admin
  //   if ((modeText !== 'Cash' || modeText !== 'Credit') && loginUser !== 'Admin') {
  //     this.ISVarFinal = false;  // force uncheck
  //     return true;              // disable checkbox
  //   }
  //   return false;               // enabled otherwise
  // }


  // get shouldCheckFinalClose(): boolean {
  //   // only allow checking if not disabled
  //   if (this.shouldDisableFinalClose) {
  //     return false;
  //   }
  //   return this.ISVarFinal;
  // }



  onClickNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "CashMemoEntry";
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

}
/* 
  Manage all difference logical code blocks to process for GCs deletion/additions to Cash entity, summary totals 
  will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
*/
ManageCashGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oCashDataEntity.cashchallenHead, 'Bank,Customer', 'Bank,CustomerName');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oCashDataEntity.cashchallenHead)

    return true;
  },
  getNonDeletedCashDetails: function (): any[] {
    let aCashDetailsRecords: any[] = [];

    oGbThis.oCashDataEntity.cashchallendetails.forEach(oCashDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oCashDetailRow)) {
        aCashDetailsRecords.push(oCashDetailRow);
      }
    });

    return aCashDetailsRecords;
  },
  isCashContainsAtLeastOneGC: function (): boolean {
    let aCashGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oCashDataEntity.cashchallendetails),
      lRetValue: boolean = (aCashGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getExistingCashGcRowIds: function (): string {
    let aRetValue: string[] = [], aCashDetailsRecords: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Code,
      aCashDetailsRecords: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();

    lRetValue = aCashDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.LrID) === parseInt(sLrId)) ? true : false;
      //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
      return lFound;
    });

    return lRetValue;
  },
  addSelectedGcsToCashEntity: function (): void {
    let lIsGcNoAlreadyExists: boolean = false,
      lIssSingleLr: boolean = false,
      sDuplicateMsg: string = "Gc No '{0}' already added to Cash Invoice, cannot add again",
      sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";



    if (!lIsGcNoAlreadyExists) {
      oGbThis.oAppLrDataLists.forEach(oSelectedLr => {
        let oNewCashDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCashDetailEmptyRecord));

        oNewCashDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewCashDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewCashDetailEmptyRecord.LrID = oSelectedLr.Code;
        oNewCashDetailEmptyRecord.TDS = oSelectedLr.TDS;
        oNewCashDetailEmptyRecord.Deduction = oSelectedLr.Deduction;
        oNewCashDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewCashDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewCashDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
        oNewCashDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
        oNewCashDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewCashDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewCashDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewCashDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewCashDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewCashDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        oNewCashDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewCashDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewCashDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType.Code;
        oNewCashDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType.Text;
        oNewCashDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewCashDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewCashDetailEmptyRecord.DirectDelivery = false;
        oNewCashDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewCashDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewCashDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewCashDetailEmptyRecord.RecievedAmount = (parseFloat(oSelectedLr.CSAmount) - (parseFloat(oSelectedLr.TDS) + parseFloat(oSelectedLr.Deduction)));
        oNewCashDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewCashDetailEmptyRecord.PhoneNo = '';
        oNewCashDetailEmptyRecord.ToBranchStateID = oSelectedLr.ToBranchStateID;
        oNewCashDetailEmptyRecord.FromBranchStateID = oSelectedLr.FromBranchStateID;
        oNewCashDetailEmptyRecord.BillingPartyStateID = oSelectedLr.BillingPartyStateID;
        oNewCashDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;


        oGbThis.oCashDataEntity.cashchallendetails.push(oNewCashDetailEmptyRecord);


      });
      //ManageCashSummary.refreshCashSummaryData();          

    }

    return;
  },
  removeSelectedGcFromCashEntity: function (sTargetId: string): void {

    let nCashDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nCashDtlRowId, oGbThis.oCashDataEntity.cashchallendetails);
    let oDataRecord: any = oGbThis.oCashDataEntity.cashchallendetails[nRecordIndex];

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oCashDataEntity.cashchallendetails);
    let nCashDtlLrId: number = parseInt(sTargetId.split('-')[0], 10)


    //   oGbThis.oCashDataEntity.cashchallenCharges.forEach((element, index) => {
    //     if(element.LrID === nCashDtlLrId) {
    //      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oCashDataEntity.cashchallenCharges)
    //     }
    // });
    console.log("cashcharge Count : " + oGbThis.oCashDataEntity.cashchallenCharges.length);
    let aoCashCahregtDataEntity: any[] = oGbThis.oCashDataEntity.cashchallenCharges;
    let arrID: any = [];
    aoCashCahregtDataEntity.forEach((element, index) => {
      if (element.LrID == nCashDtlLrId) {
        arrID.push(parseInt(element.RowId));
      }
    });
    arrID.forEach((element) => {

      let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oCashDataEntity.cashchallenCharges);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oCashDataEntity.cashchallenCharges)

    });

    console.log("cashcharge Count : " + oGbThis.oCashDataEntity.cashchallenCharges.length);
    // if(oGbThis.oCashDataEntity.cashchallendetails.length > 0)
    // {
    //   oGbThis.ISPartyDisable=true;
    // }
    // else
    // {
    //   if(oGbThis.oCashDataEntity.cashchallenHead.RowId > 0)
    //   {
    //     oGbThis.ISPartyDisable=true;
    //   }
    //   else
    //   {
    //   oGbThis.ISPartyDisable=false;
    //   }
    // }
    //ManageCashSummary.refreshCashSummaryData();  
  }
}

ManageCashSummary = {

  refreshCashSummaryData: function (): void {
    let oTaxableAmount: number = 0;
    let oMainTDS: number = 0;
    let oMainDeduction: number = 0;
    let oCGST: number = 0;
    let oSGST: number = 0;
    let oIGST: number = 0;
    let oTotalRecievableAmt: number = 0;
    let aCashDetailsRecords: any[] = ManageCashGcDataActions.getNonDeletedCashDetails();
    if (aCashDetailsRecords.length > 0) {
      for (let i = 0; i < aCashDetailsRecords.length; i++) {
        oTaxableAmount = parseFloat(oTaxableAmount.toString()) + parseFloat(aCashDetailsRecords[i].CSAmount);
        if (aCashDetailsRecords[i].TDS != null) {
          oMainTDS = parseFloat(oMainTDS.toString()) + parseFloat(aCashDetailsRecords[i].TDS);
        }
        if (aCashDetailsRecords[i].Deduction != null) {
          oMainDeduction = parseFloat(oMainDeduction.toString()) + parseFloat(aCashDetailsRecords[i].Deduction);
        }
        oCGST = parseFloat(oCGST.toString()) + parseFloat(aCashDetailsRecords[i].CGST);
        oSGST = parseFloat(oSGST.toString()) + parseFloat(aCashDetailsRecords[i].SGST);
        oIGST = parseFloat(oIGST.toString()) + parseFloat(aCashDetailsRecords[i].IGST);
      }
      oTotalRecievableAmt = parseFloat(oTaxableAmount.toString()) + parseFloat(oCGST.toString()) + parseFloat(oSGST.toString()) + parseFloat(oIGST.toString());
      oTotalRecievableAmt = parseFloat(oTotalRecievableAmt.toString()) - parseFloat(oMainTDS.toString());
      oTotalRecievableAmt = parseFloat(oTotalRecievableAmt.toString()) - parseFloat(oMainDeduction.toString());
      oGbThis.oCashDataEntity.cashchallenHead.TotalAmount = parseFloat(oTaxableAmount.toString()).toFixed(2);
      oGbThis.oCashDataEntity.cashchallenHead.CGST = parseFloat(oCGST.toString()).toFixed(2);
      oGbThis.oCashDataEntity.cashchallenHead.SGST = parseFloat(oSGST.toString()).toFixed(2);
      oGbThis.oCashDataEntity.cashchallenHead.IGST = parseFloat(oIGST.toString()).toFixed(2);
      oGbThis.oCashDataEntity.cashchallenHead.TDS = parseFloat(oMainTDS.toString()).toFixed(2);
      oGbThis.oCashDataEntity.cashchallenHead.Deduction = parseFloat(oMainDeduction.toString()).toFixed(2);
      oGbThis.oCashDataEntity.cashchallenHead.Total_Received_Amount = parseFloat(oTotalRecievableAmt.toString()).toFixed(2);
    }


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
