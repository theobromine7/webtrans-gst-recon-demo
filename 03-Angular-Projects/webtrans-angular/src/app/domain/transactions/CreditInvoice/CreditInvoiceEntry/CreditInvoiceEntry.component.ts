import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener } from '@angular/core';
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
import { MatDialog } from '@angular/material/dialog';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';

let sGbComponentId = 'LGT_CREDIT';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sPartyID: string = '';
let sGUID: string = '';
let ManageRemmoveLrRecord: any = {};

let ManageCreditInvoiceGcDataActions: any = {};
let ManageCreditnvoiceSummary: any = {};
let oGbCreditInvoiceEnableDisableDataMatrix: any = {};
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let chargeDetailsArray: any[] = [];
@Component({
  selector: 'app-credit-invoice-entry',
  templateUrl: './CreditInvoiceEntry.component.html',
  styleUrls: ['./CreditInvoiceEntry.component.css']
})
export class CreditInvoiceEntryComponent implements OnInit {

  constructor(
    private dialog: MatDialog,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  @ViewChildren('CustomerName,PartyState,PartyAdress,AssignePerson,LRNo,BillingState,GCModal,btnSelectGcListAvailableForCreditInvoice,PartyWise', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;
  sticky: boolean = false;
  elementPosition: any;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgbulk: string = '';
  sUxMsgMode_bulk: string = '';
  sActiveDataTab: string = 'CreditInvoiceEntry';
  IRNNO: string = '';
  PrintPath: string;
  BillReportPath: string;
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  oCreditInvoiceList: any = {};
  // oCreditInvoiceList: any=[{"LrId" :"123","Consignor":"ASG PVT LTD","Consignee":"AVINASH CARGO PVT LTD SATARA HUB", "BillingParty":"saee", "FromBranch":"HDFC", "ToBranch":"SBI", "Qty":"4", "Weight":"50","Rate ":"700","Cargeheads":"CARGE"},{"LrId" :"124","Consignor":"ASP PVT LTD","Consignee":"AVINASH CARGO PVT LTD SATARA HUB", "BillingParty":"saee", "FromBranch":"ICI", "ToBranch":"SBI", "Qty":"5", "Weight":"60","Rate ":"600","Cargeheads":"CARGE"}]; 
  /* Each page will have these data sets by sure just change 'oCreditInvoiceDataEntity' to 'o<componentid>DataEntity' */
  oCreditInvoiceDataEntity: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};

  oCreditInvoiceDetailEmptyRecord: any = {};
  oCreditInvoiceChargeDetailEmptyRecord: any = {};
  oCreditInvoiceDeductionEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  AttachmentDetailEmptyRecord: any = {};
  sAttachmentDetailEmpty: string = '';
  selectedFiles: File[] = [];
  isuploadSubmitting: boolean = false;
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  ISShow: boolean = true;
  ISDisable: boolean = true;
  ISPartyDisable: boolean = false;
  oDiscount: number = 0;
  IsSaveClick: boolean = false;
  ISVarFinal: boolean = false;
  ISVarSez: boolean = false;
  isIRNNoPresent: boolean = false;
  ISCHARGEWISEENTRY: boolean = false;
  IsPostDone: number = 0;
  oLRData: any = {};
  oBillingStateData: any = {};
  oCancelNote: string = "";
  ISEDIT: boolean = false;
  oLRD: string = '';
  oLRwID: number = 0;
  oDESC: number = 0;
  oisAdmin: number = 1;
  deductionChargeHeads: any[] = [];
  deductionDrafts: any[] = [];
  deductionPreservedRows: any[] = [];
  deductionContextLrId: number | null = null;
  deductionContextLrText: string = '';
  isDeductionPopupOpen: boolean = false;
  deductionValidationMessage: string = '';
  legacyBillDeductionCarryForward: number = 0;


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
    let sUserEntryCreditInvoiceEntityGraph: string = JSON.stringify(oGbThis.oCreditInvoiceDataEntity);
    console.log(sUserEntryCreditInvoiceEntityGraph);
    if (oGbThis.IsPostDone != 1) {
      this.CalculateGST('1');
    }
    else {
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', "Challen Final and not allow to change from credit Invoice.", ['ok']);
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

  fieldsChange(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {
      oGbThis.oComboDialogService.enableOrDisableComboInputs('CustomerName', true);

      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code = -1;
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Text = '';
    }
    else {
      oGbThis.oComboDialogService.enableOrDisableComboInputs('CustomerName', false);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code = -1;
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Text = '';
    }
  }

  finalChange(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isFinal = 1;
    }
    else {
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isFinal = 0;


    }


  }
  finalChangeForSez(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {


      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IsSez = 1;




      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IGST = 0.0;
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CGST = 0.0;
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.SGST = 0.0;
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.UGST = 0.0;
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.RoundUp = 0.0;
      const head = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead;
      head.Total_Received_Amount =
        parseFloat(((+head.TotalAmount || 0) + (+head.Discount || 0)).toFixed(2));
      //ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
    }
    else {
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IsSez = 0;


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
      item.ChrgValue = 0;
    }
  }

  defaultFilter(event: any, item: any) {

    if (item == 'DESC') {
      if (oGbThis.oDESC == '') {
        oGbThis.oDESC = 0;
      }
    }


  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {

      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
    }
  }
  transformedDetails: any[] = []
  chargeHeadKeys: any = [];
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      if (params['PartyID'] != null) {
        sPartyID = params['PartyID'];
        if (sPartyID == "-1") {
          sPartyID = '';
        }
        if (params['GUID'] != null) {
          sGUID = params['GUID'];
        }
      }
      else {
        sPartyID = '';
      }
      oGbThis.getCreditEntryPageData();

    });
  }

  onChargeHeaderClick1(charge: any, event: any) {

    const isChecked = event.target.checked;

    let rows = this.oCreditInvoiceDataEntity.creditinvoicechallendetailSales;

    rows.forEach((row: any) => {

      if (!row.ChargesDetails) return;

      // 👉 normalize header value
      const headerCharge = charge.ChargeHead?.trim().toUpperCase();

      let chargesArr = row.ChargesDetails.split(',');

      chargesArr.forEach((c: string) => {

        let parts = c.split('|');

        if (parts.length === 3) {

          // 👉 normalize data value
          let chargeName = parts[1]?.trim().toUpperCase();

          // ✅ PERFECT MATCH
          if (chargeName === headerCharge) {

            if (isChecked) {
              row.CSAmount = 0;
            }
          }
        }
      });

    });

    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
  }
  onChargeHeaderClick(charge: any, event: any) {

    const isChecked = event.target.checked;

    let rows = this.oCreditInvoiceDataEntity.creditinvoicechallendetailSales;

    rows.forEach((row: any) => {

      if (!row.ChargesDetails) return;

      const headerCharge = charge.ChargeHead?.trim().toUpperCase();

      let chargesArr = row.ChargesDetails.split(',');

      chargesArr.forEach((c: string) => {

        let parts = c.split('|');

        if (parts.length === 3) {

          let chargeName = parts[1]?.trim().toUpperCase();

          if (chargeName === headerCharge) {

            // ✅ Store original ONLY once
            if (row._originalCSAmount === undefined) {
              row._originalCSAmount = row.CSAmount;
            }

            if (isChecked) {
              // 👉 Set to 0
              row.CSAmount = 0;
            } else {
              // 👉 Restore original
              row.CSAmount = row._originalCSAmount;
            }
          }
        }
      });

    });

    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
  }

  updateRowCharges(row: any) {

    let mainArr = this.oCreditInvoiceDataEntity.creditinvoicechallenCharges;

    row.rowCharges.forEach((ch: any) => {

      let existing = mainArr.find((x: any) =>
        Number(x.LrID) === Number(row.LrRowId) &&
        x.ChargesType == ch.ChargeCode
      );

      const isAllowInt = ch.IsAllow ? 1 : 0;

      // ✅ fallback logic
      const amount = ch.ChargesAmount ?? existing?.ChargesAmount ?? 0;

      if (existing) {
        existing.IsAllow = isAllowInt;
        existing.ChargesAmount = amount;
      }
      else if (ch.IsAllow) {
        mainArr.push({
          LrID: row.LrRowId,
          ChargesType: ch.ChargeCode,
          ChargesAmount: amount,
          IsAllow: isAllowInt,
          ParentRowId: '-1'
        });
      }

    });

    row.isChargeOpen = false;
    oGbThis.CalculateGST('0');

    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
  }
  toggleCharges1(row: any) {

    row.isChargeOpen = !row.isChargeOpen;

    if (row.isChargeOpen && !row.rowCharges) {

      row.rowCharges = this.chargeHeadKeys.map((ch: any) => {

        let existing = this.oCreditInvoiceDataEntity.creditinvoicechallenCharges
          .find((x: any) =>
            x.LrID == row.LrID &&
            x.ChargesType == ch.ChargeCode
          );

        return {
          ChargeHead: ch.ChargeHead,
          ChargeCode: ch.ChargeCode,
          ChargesAmount: existing ? existing.ChargesAmount : 0,
          IsAllow: existing ? existing.IsAllow : 0
        };

      });

    }
  }
  toggleCharges(row: any) {

    row.isChargeOpen = !row.isChargeOpen;

    if (row.isChargeOpen) {

      row.rowCharges = this.chargeHeadKeys.map((ch: any) => {

        let existing = this.oCreditInvoiceDataEntity.creditinvoicechallenCharges
          .find((x: any) =>
            x.LrID == row.LrRowId &&
            x.ChargesType == ch.ChargeCode
          );

        return {
          ChargeHead: ch.ChargeHead,
          ChargeCode: ch.ChargeCode,
          IsAllow: existing ? (existing.IsAllow == 1 ? true : false) : false
        };

      });

    }
  }
  selectedCharges: any[] = [];
  isChargesPopupOpen: boolean = false;

  openAllChargesPopup() {

    const charges = this.oCreditInvoiceDataEntity.creditinvoicechallenCharges
      .filter((x: any) => x.IsAllow == 1);

    const grouped: any = {};

    charges.forEach((c: any) => {

      if (!grouped[c.ChargesType]) {
        grouped[c.ChargesType] = {
          ChargeHead: this.getChargeHeadName(c.ChargesType),
          Amount: 0
        };
      }

      grouped[c.ChargesType].Amount += c.ChargesAmount;
    });

    this.selectedCharges = Object.values(grouped);

    this.isChargesPopupOpen = true;
  }
  getChargeHeadName(chargeCode: any): string {
    const ch = this.chargeHeadKeys.find((x: any) => x.ChargeCode == chargeCode);
    return ch ? ch.ChargeHead : '';
  }

  get activeInvoiceLrs(): any[] {
    return (this.oCreditInvoiceDataEntity?.creditinvoicechallendetailSales || [])
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
  }

  isChargeHeadWiseDeductionMode(): boolean {
    // The client setting is authoritative in both directions.
    return String(this.oAppVariables?.['LGT_CI_DEDUCTION_CHARGE_WISE'] || '0') === '1';
  }

  private prepareLegacyDeductionMode(): void {
    const deductions = this.oCreditInvoiceDataEntity?.creditinvoicechallenDeductions || [];
    const active = deductions.filter((row: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(row));
    const existingLrTotal = this.activeInvoiceLrs.reduce(
      (sum: number, lr: any) => sum + Number(lr.Discount || 0), 0);
    if (active.length === 0) {
      const headerDiscount = Number(this.oCreditInvoiceDataEntity?.creditinvoicechallenHead?.Discount || 0);
      this.legacyBillDeductionCarryForward = Math.max(0, headerDiscount - existingLrTotal);
      return;
    }

    // Copy the detailed totals into the legacy fields before marking the detail
    // rows for deletion. This keeps the displayed/saved amounts intact while
    // allowing the user to edit each LR with the original manual input.
    this.activeInvoiceLrs.forEach((lr: any) => {
      const lrDeduction = active
        .filter((row: any) => row.DeductionScope === 'LR' && Number(row.LrRowId) === Number(lr.LrID))
        .reduce((sum: number, row: any) => sum + Number(row.DeductionAmount || 0), 0);
      lr.Discount = Number(lrDeduction.toFixed(2));
      lr.RecievedAmount = Number((Number(lr.CSAmount || 0) - lrDeduction).toFixed(2));
    });
    this.oCreditInvoiceDataEntity.creditinvoicechallenHead.Discount = Number(
      active.reduce((sum: number, row: any) => sum + Number(row.DeductionAmount || 0), 0).toFixed(2)
    );
    this.legacyBillDeductionCarryForward = Number(active
      .filter((row: any) => row.DeductionScope === 'BILL')
      .reduce((sum: number, row: any) => sum + Number(row.DeductionAmount || 0), 0)
      .toFixed(2));

    this.activeInvoiceLrs.forEach((lr: any) => this.oRafaiOrmWrapper.markDataRecordAsUpdated(lr));
    this.oRafaiOrmWrapper.markDataRecordAsUpdated(this.oCreditInvoiceDataEntity.creditinvoicechallenHead);
    for (let index = deductions.length - 1; index >= 0; index--) {
      if (!this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(deductions[index])) {
        this.oRafaiOrmWrapper.markOrDeleteDataRecord(index, deductions);
      }
    }

    for (let index = deductions.length - 1; index >= 0; index--) {
      if (!this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(deductions[index])) {
        this.oRafaiOrmWrapper.markOrDeleteDataRecord(index, deductions);
      }
    }
  }

  openDeductionPopup(lrContext?: any): void {
    this.deductionValidationMessage = '';
    this.deductionContextLrId = lrContext ? Number(lrContext.LrID || lrContext.LrRowId) : null;
    this.deductionContextLrText = lrContext?.LrText || '';
    const saved = (this.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [])
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
    const savedCopies = JSON.parse(JSON.stringify(saved));
    if (this.deductionContextLrId) {
      this.deductionDrafts = savedCopies.filter((x: any) =>
        x.DeductionScope === 'LR' && Number(x.LrRowId) === this.deductionContextLrId);
      this.deductionPreservedRows = savedCopies.filter((x: any) =>
        !(x.DeductionScope === 'LR' && Number(x.LrRowId) === this.deductionContextLrId));
    }
    else {
      this.deductionDrafts = savedCopies;
      this.deductionPreservedRows = [];
    }

    // Migration from the original manual deduction workflow. Preserve each
    // legacy LR amount and any bill-only balance, but deliberately leave the
    // charge head unselected so the user must classify it correctly.
    if (this.deductionDrafts.length === 0) {
      const legacyRows: any[] = [];
      const legacyLrs = this.deductionContextLrId
        ? this.activeInvoiceLrs.filter((lr: any) => Number(lr.LrID) === this.deductionContextLrId)
        : this.activeInvoiceLrs;

      legacyLrs.forEach((lr: any) => {
        const amount = Number(lr.Discount || 0);
        if (amount > 0) {
          const row = this.createDeductionDraft('LR', lr.LrID, amount);
          row.ChargeHeadRowId = 0;
          row.ChargeHeadText = '';
          legacyRows.push(row);
        }
      });

      if (!this.deductionContextLrId) {
        const legacyLrTotal = this.activeInvoiceLrs.reduce(
          (sum: number, lr: any) => sum + Number(lr.Discount || 0), 0);
        const legacyHeaderTotal = Number(this.oCreditInvoiceDataEntity.creditinvoicechallenHead.Discount || 0);
        const billOnlyAmount = Math.max(0, legacyHeaderTotal - legacyLrTotal);
        if (billOnlyAmount > 0) {
          const row = this.createDeductionDraft('BILL', null, billOnlyAmount);
          row.ChargeHeadRowId = 0;
          row.ChargeHeadText = '';
          legacyRows.push(row);
        }
      }

      this.deductionDrafts.push(...legacyRows);
    }

    if (this.deductionDrafts.length === 0) {
      this.addDeductionRow();
    }
    this.isDeductionPopupOpen = true;
  }

  private createDeductionDraft(scope: string, lrRowId: any, amount: number, chargeHead?: any): any {
    const row = JSON.parse(JSON.stringify(this.oCreditInvoiceDeductionEmptyRecord || {}));
    row.RowId = UtilityService.getRandomRowId();
    row.ParentRowId = -1;
    row.DeductionScope = scope;
    row.LrRowId = scope === 'LR' ? Number(lrRowId) : null;
    row.ChargeHeadRowId = Number(chargeHead?.Code || this.deductionChargeHeads[0]?.Code || 0);
    row.ChargeHeadText = chargeHead?.Text || this.deductionChargeHeads[0]?.Text || '';
    row.DeductionAmount = amount || 0;
    row.Remark = '';
    return row;
  }

  addDeductionRow(): void {
    if (this.deductionChargeHeads.length === 0) {
      this.deductionValidationMessage = 'No charge heads are configured in the DEDUCTIONCS charge template.';
      return;
    }
    const firstLr = this.deductionContextLrId
      ? this.activeInvoiceLrs.find((x: any) => Number(x.LrID) === this.deductionContextLrId)
      : this.activeInvoiceLrs[0];
    this.deductionDrafts.push(this.createDeductionDraft(firstLr ? 'LR' : 'BILL', firstLr?.LrID || null, 0));
  }

  removeDeductionRow(index: number): void {
    this.deductionDrafts.splice(index, 1);
    this.deductionValidationMessage = '';
  }

  closeDeductionPopup(): void {
    this.isDeductionPopupOpen = false;
    this.deductionContextLrId = null;
    this.deductionContextLrText = '';
    this.deductionPreservedRows = [];
    this.deductionDrafts = [];
    this.deductionValidationMessage = '';
  }

  openCurrentLrDeductionPopup(): void {
    const lr = this.activeInvoiceLrs.find((x: any) =>
      Number(x.LrID || x.LrRowId) === Number(this.oLRwID));
    if (lr) {
      this.openDeductionPopup(lr);
    }
  }

  onDeductionScopeChanged(row: any): void {
    if (this.deductionContextLrId) {
      row.DeductionScope = 'LR';
      row.LrRowId = this.deductionContextLrId;
      return;
    }
    row.LrRowId = row.DeductionScope === 'LR' ? (this.activeInvoiceLrs[0]?.LrID || null) : null;
    this.deductionValidationMessage = '';
  }

  getLrDisplay(lrRowId: any): string {
    const lr = this.activeInvoiceLrs.find((x: any) => Number(x.LrID) === Number(lrRowId));
    return lr?.LrText || String(lrRowId || '');
  }

  getDeductionTotal(): number {
    return [...this.deductionPreservedRows, ...this.deductionDrafts]
      .reduce((sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0);
  }

  getActiveDeductions(): any[] {
    return (this.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [])
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
  }

  saveDeductions(): void {
    const rowsToSave = [...this.deductionPreservedRows, ...this.deductionDrafts];
    const validationError = this.validateDeductionRows(rowsToSave);
    if (validationError) {
      this.deductionValidationMessage = validationError;
      return;
    }

    const original = this.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [];
    const retainedDeleted = original.filter((x: any) => this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
    const draftRowIds = new Set(rowsToSave.map((x: any) => Number(x.RowId)));
    const removedExisting = original
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x) && !draftRowIds.has(Number(x.RowId)))
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(x))
      .map((x: any) => {
        const deleted = JSON.parse(JSON.stringify(x));
        deleted.DataState.DBAction = 3;
        return deleted;
      });

    rowsToSave.forEach((row: any) => {
      row.DeductionAmount = Number(Number(row.DeductionAmount).toFixed(2));
      row.LrRowId = row.DeductionScope === 'LR' ? Number(row.LrRowId) : null;
      const chargeHead = this.deductionChargeHeads.find((x: any) => Number(x.Code) === Number(row.ChargeHeadRowId));
      row.ChargeHeadText = chargeHead?.Text || '';
      row.LrText = row.DeductionScope === 'LR' ? this.getLrDisplay(row.LrRowId) : 'Entire Bill';
      row.Remark = String(row.Remark || '').trim();
      this.oRafaiOrmWrapper.markDataRecordAsUpdated(row);
    });

    this.oCreditInvoiceDataEntity.creditinvoicechallenDeductions = [
      ...retainedDeleted,
      ...removedExisting,
      ...rowsToSave
    ];
    this.applyDetailedDeductionsToInvoice();
    this.oRafaiOrmWrapper.markDataRecordAsUpdated(this.oCreditInvoiceDataEntity.creditinvoicechallenHead);
    this.isDeductionPopupOpen = false;
    this.deductionContextLrId = null;
    this.deductionContextLrText = '';
    this.deductionPreservedRows = [];
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
  }

  private validateDeductionRows(rows: any[]): string {
    const usedKeys = new Set<string>();
    for (const row of rows) {
      if (!row.ChargeHeadRowId) return 'Select a charge head for every deduction.';
      if (!Number.isFinite(Number(row.DeductionAmount)) || Number(row.DeductionAmount) <= 0) {
        return 'Every deduction amount must be greater than zero.';
      }
      if (row.DeductionScope === 'LR' && !row.LrRowId) return 'Select an LR for every LR-wise deduction.';
      const rowKey = `${row.DeductionScope}|${row.DeductionScope === 'LR' ? Number(row.LrRowId) : 0}|${Number(row.ChargeHeadRowId)}`;
      if (usedKeys.has(rowKey)) return 'The same charge head cannot be entered twice for the same LR or bill.';
      usedKeys.add(rowKey);
    }

    for (const lr of this.activeInvoiceLrs) {
      const lrDeduction = rows
        .filter((x: any) => x.DeductionScope === 'LR' && Number(x.LrRowId) === Number(lr.LrID))
        .reduce((sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0);
      const lrTaxable = Number(lr.CSAmount || 0);
      if (lrDeduction > lrTaxable) {
        return `LR-wise deduction for ${lr.LrText} cannot exceed its taxable amount ₹ ${lrTaxable.toFixed(2)}.`;
      }
    }

    const billTaxable = Number(this.oCreditInvoiceDataEntity.creditinvoicechallenHead.TotalAmount || 0);
    const totalDeduction = rows.reduce((sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0);
    if (totalDeduction > billTaxable) {
      return `Total deduction ₹ ${totalDeduction.toFixed(2)} cannot exceed the bill taxable amount ₹ ${billTaxable.toFixed(2)}.`;
    }
    return '';
  }

  private applyDetailedDeductionsToInvoice(): void {
    const active = (this.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [])
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
    this.activeInvoiceLrs.forEach((lr: any) => {
      const lrDeduction = active
        .filter((x: any) => x.DeductionScope === 'LR' && Number(x.LrRowId) === Number(lr.LrID))
        .reduce((sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0);
      lr.Discount = Number(lrDeduction.toFixed(2));
      lr.RecievedAmount = Number((Number(lr.CSAmount || 0) - lrDeduction).toFixed(2));
    });
    this.oCreditInvoiceDataEntity.creditinvoicechallenHead.Discount = Number(
      active.reduce((sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0).toFixed(2)
    );
  }
  onChargeCheckboxChange(row: any, charge: any) {

    let mainArr = this.oCreditInvoiceDataEntity.creditinvoicechallenCharges;

    let existing = mainArr.find((x: any) =>
      x.LrID == row.LrRowId &&
      x.ChargesType == charge.ChargeCode
    );

    if (existing) {
      existing.IsAllow = charge.IsAllow ? 1 : 0;
    }
    else {
      mainArr.push({
        LrID: row.LrRowId,
        ChargesType: charge.ChargeCode,
        IsAllow: charge.IsAllow ? 1 : 0,
        ChargesAmount: 0,
        ParentRowId: '-1'
      });
    }
    oGbThis.CalculateGST('0');
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

  }
  onChargeCheckboxChange1(row: any, charge: any) {

    if (!charge.IsAllow) {
      charge.ChargesAmount = 0;
    }

  }
  getVisibleCharges(row: any) {
    return row.rowCharges?.filter((c: any) => c.IsAllow === 0 || c.IsAllow === 1);
  }
  getLrCharges(row: any) {

    const mainArr = this.oCreditInvoiceDataEntity.creditinvoicechallenCharges;

    return row.rowCharges.filter((charge: any) => {

      return mainArr.some((x: any) =>
        x.LrID == row.LrRowId &&   // ✅ FIXED HERE
        x.ChargesType == charge.ChargeCode
      );

    });

  }
  getTotalAmountForChargeHead(chargeHead: any, charges: any[]): number {
    if (charges) {
      const filteredCharges = charges.filter(charge => charge.ChargeHead.Code === chargeHead);

      const totalAmount = filteredCharges.reduce((total, charge) => total + charge.ChargesAmount, 0);

      return totalAmount;
    }
    else { return null }
  }
  getCreditEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    //LGT_CASH_PRINT_URL
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_SHOW_INVOICE_FEILD,LGT_IS_ASSIGNEE_COMP,LGT_IS_CR_CHARGE_WISE,LGT_CI_DEDUCTION_CHARGE_WISE,JWF_GST_STATE_COMPARE,ONELRONECASHBILL,LGT_DISABLEFORALL_CI_FINILIZE,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_INVOICE_PRINT_URL,LGT_LR_PAGE_URL",
      "AppListRefNames": "LR_BILLING_STATUS,TRANSPORT_MODE,INVOICE_TYPE_CREDITINVOICE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oCreditInvoiceDataEntity = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDataEntity"]);
      oGbThis.oCreditInvoiceDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDetailsEmptyRecord"]);
      oGbThis.oCreditInvoiceChargeDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceChargeDetailEmptyRecord"]);
      oGbThis.oCreditInvoiceDeductionEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDeductionEmptyRecord"]);
      oGbThis.deductionChargeHeads = JSON.parse(oApiResponse.DataOutPackets["DeductionChargeHeads"] || '[]')
        .map((head: any) => ({ ...head, Code: Number(head.Code) }));
      if (!oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions) {
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions = [];
      }
      else {
        // Keep every persisted row separate. Normalising identifiers avoids a
        // string/number mismatch that leaves saved charge heads blank in edit mode.
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions =
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions.map((row: any) => ({
            ...row,
            LrRowId: row.LrRowId === null || row.LrRowId === undefined ? null : Number(row.LrRowId),
            ChargeHeadRowId: Number(row.ChargeHeadRowId),
            DeductionAmount: Number(row.DeductionAmount || 0),
            DeductionScope: String(row.DeductionScope || '').trim().toUpperCase()
          }));
      }
      oGbThis.sAttachmentDetailEmpty = oApiResponse.DataOutPackets["AttachmentDetailEmptyRecord"];
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);
      oGbThis.chargeHeadKeys = JSON.parse(oApiResponse.DataOutPackets["ChargeHeadKeys"]);
      if (!oGbThis.oCreditInvoiceDataEntity.creditInvoiceAttachment) {
        oGbThis.oCreditInvoiceDataEntity.creditInvoiceAttachment = [];
      }
      if (!oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Attachmentid) {
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Attachmentid = UtilityService.getRandomRowId();
      }
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.UploadImgCount = oGbThis.getNextAttachmentUploadIndex();
      console.log("  LGT_DISABLEFORALL_CI_FINILIZE:", oGbThis.oAppVariables['LGT_DISABLEFORALL_CI_FINILIZE'])
      const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CEntryDate);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CEntryDate = fullDateTime.substring(0, 16);
      // const rawDate = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.EntryDate;

      // if (rawDate) {
      //   const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(rawDate);

      //   oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.EntryDate =
      //     fullDateTime ? fullDateTime.substring(0, 16) : '';
      // }
      console.log("  oGbThis.oCreditInvoiceDataEntity:", oGbThis.oCreditInvoiceDataEntity)
      console.log(" oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.EntryDate:", oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CEntryDate)

      if (oGbThis.isChargeHeadWiseDeductionMode() && oGbThis.getActiveDeductions().length > 0) {
        oGbThis.applyDetailedDeductionsToInvoice();
      }
      else if (!oGbThis.isChargeHeadWiseDeductionMode()) {
        oGbThis.prepareLegacyDeductionMode();
      }
      oGbThis.transformedDetails = oGbThis.TransformChallenDetails(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales);
      //LGT_IS_CR_CHARGE_WISE
      if (oGbThis.oAppVariables['LGT_IS_CR_CHARGE_WISE'] === '1') {
        oGbThis.ISCHARGEWISEENTRY = true;
      }
      else {
        oGbThis.ISCHARGEWISEENTRY = false;

      }
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isAdmin = 1;
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
     // oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      //oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.EntryDate);
      oGbThis.setupCreditInvoicePageFieldDataMatrix();
      // if (oApiResponse.DataOutPackets["ChargeHeadKeys"]) {
      //   oGbThis.chargeHeadKeys = JSON.parse(oApiResponse.DataOutPackets["ChargeHeadKeys"]);
      // }
      if (sGbEntityRowId == '-1') {
        const transportModes = oGbThis.oAppDataLists?.TRANSPORT_MODE || [];

        const surfaceMode = transportModes.find(
          (x: any) => x.RefText?.toLowerCase() === 'surface'
        );

        if (surfaceMode) {
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TransportMode.Code = surfaceMode.Code;
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TransportMode.Text = surfaceMode.Text;
        }
        ManageMsgPanel.showScreenMessage('info', "Please enter data to create new entry", oGbThis);

      }
      else {
        ManageMsgPanel.showScreenMessage('info', "Selected record is open, data can be modified and saved", oGbThis);


      }
      //sLoadMsg = (lIsNewEntity) ? "Please enter Lhs data to create new Lhs entry" : "Existing Lhs data loaded on page";

      console.log("  chargeHeadKeys:", oGbThis.chargeHeadKeys)
      console.log("   oGbThis.oAppDataLists:", oGbThis.oAppDataLists)
      if (sGUID != '' && sPartyID != '') {
        let sPartyName = localStorage.getItem(sGUID + "party");
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code = sPartyID;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Text = sPartyName;
        let sLRSIDS = localStorage.getItem(sGUID);

        if (sLRSIDS != '') {
          for (var i = 0; i < sLRSIDS.split(',').length; i++) {
            oGbThis.GetMultiLRData(sLRSIDS.split(',')[i]);


          }
        }
        //oGbThis.GetLRData(aSelectedRecords[0].Code);
      }
      oGbThis.setupCreditInvoiceEnableDisableDataMatrix();
      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();


    });

  }

  NavigatetoLrPage(LrCode: string): void {
    let sCreditInvoicePrintUrl: string = oGbThis.oAppVariables['LGT_LR_PAGE_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sCreditInvoicePrintUrl = sCreditInvoicePrintUrl.replace('{0}',
      LrCode);




    oGbThis.addDebugInfo(sCreditInvoicePrintUrl);
    window.open(sCreditInvoicePrintUrl);
  }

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

      case 'SelectCreditInvoicePartyList':
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(oSessionData.LoginBranch.Code);
        break;
      case 'selectAssignToPerson':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;

        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds(); 
        break;
      case 'SelectAdressToParty':
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code;
       break;
   case 'SelectStateToParty':
        oSearchDataSpec.CustomSearchParms['AdressRowId'] = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyAdress.Code;
        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds(); 
        break;
      case 'SelectCreditInvoiceBillingStateList':
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log('logingbranch:' + oSearchDataSpec.CustomSearchParms['sLoginBranchRowId']);

        break;
      //

      case 'SelectGcListAvailableforCreditInvoice':
        console.log('oSessionData.LoginBranch.Code:' + oSessionData.LoginBranch.Code);
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageCreditInvoiceGcDataActions.getExistingCreditInvoiceGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code <= 0 ? '' : oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code;
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;

      case 'SelectGcListforCreditInvoiceModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%';
        oSearchDataSpec.ExcludeRowIds = ManageCreditInvoiceGcDataActions.getExistingCreditInvoiceGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code <= 0 ? '' : oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code;;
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

      case 'SelectCreditInvoicePartyList':
        const oSelectedParty = aSelectedRecords[0];
        console.log('aSelectedRecords[0].Code;' + oSelectedParty.Code);
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code = oSelectedParty.Code;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Text = oSelectedParty.Text;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PrintPath = oSelectedParty.PrintPath;
        oGbThis.BillReportPath = oSelectedParty.BillReportPath;

        // Default the party's primary/first address and its linked state.
        // Both combos remain enabled so the user can select another address if required.
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyAdress.Code = oSelectedParty.AddressCode || -1;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyAdress.Text = oSelectedParty.AddressText || '';
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Code = oSelectedParty.SCode || -1;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Text = oSelectedParty.SText || '';
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartGstNo = oSelectedParty.GSTNO || '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead,
          'PartyAdress,PartyState',
          'PartyAdress,PartyState'
        );
        sShowInDebug = JSON.stringify(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer);
        console.log(JSON.stringify(oSelectedParty.Text))
        break;
      case 'SelectCreditInvoiceBillingStateList':
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Code = aSelectedRecords[0].Code;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Text = aSelectedRecords[0].Text;
        sShowInDebug = JSON.stringify(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Code);
        console.log(JSON.stringify(aSelectedRecords[0].Text))


        break;
      case 'selectAssignToPerson':
        console.log('aSelectedRecords[0].Code;' + aSelectedRecords[0].Code);
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.AssignePerson.Code = aSelectedRecords[0].Code;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.AssignePerson.Text = aSelectedRecords[0].Text;
        oGbThis.BillReportPath = aSelectedRecords[0].BillReportPath;
        sShowInDebug = JSON.stringify(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer);
        console.log(JSON.stringify(aSelectedRecords[0].Text))
        break;
      //
      case 'SelectAdressToParty':
        console.log('aSelectedRecords[0].Code;' + aSelectedRecords[0].Code);
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyAdress.Code = aSelectedRecords[0].Code;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyAdress.Text = aSelectedRecords[0].Text;

 oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Code = aSelectedRecords[0].SCode;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Text = aSelectedRecords[0].SText;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead, 'PartyState', 'PartyState');
//oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Text
        break;
        //
          case 'SelectStateToParty':
        console.log('aSelectedRecords[0].Code;' + aSelectedRecords[0].Code);
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Code = aSelectedRecords[0].Code;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Text = aSelectedRecords[0].Text;
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartGstNo = aSelectedRecords[0].GSTNO;


        break;
      case 'SelectGcListAvailableforCreditInvoice':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists = aSelectedRecords;
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;
      case 'SelectGcListforCreditInvoiceModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists.length = 0;
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Credit Invoice, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageCreditInvoiceGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedRecords[i].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
            break;
          }
        }
        if (!lIsGcNoAlreadyExists) {
          for (var i = 0; i < aSelectedRecords.length; i++) {
            oGbThis.GetMultiLRData(aSelectedRecords[i].Code);

          }
        }

        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

    oGbThis.addDebugInfo(sShowInDebug);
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
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead);
  }

  isCreditInvoiceSaved(): boolean {
    return Number(this.oCreditInvoiceDataEntity?.creditinvoicechallenHead?.RowId) > 0;
  }

  // onClickRemovedGcNo(oEvent: any) {
  //   let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
  //   ManageCreditInvoiceGcDataActions.removeSelectedGcFromCreditInvoiceEntity(sTargetId);      

  // }
  editIndex: number | null = null;
  onClickRemovedGcNo1(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.transformedDetails);
      if (this.editIndex === index) {
        this.editIndex = -1;
      } else if (this.editIndex > index) {
        this.editIndex--;
      }
    }
  }

  onClickRemovedGcNo(index: number): void {

    const confirmation = window.confirm('Are you sure you want to delete this record?');

    if (confirmation) {
      const deletedRecord = oGbThis.transformedDetails[index];

      const row = oGbThis.transformedDetails[index];

      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.transformedDetails);

      // 🔹 Now update in creditinvoicechallendetailSales
      const salesArray = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales;

      const matchIndex = salesArray.findIndex(
        x => x.LrRowId === deletedRecord.LrRowId
        // OR use: x.LrText === deletedRecord.LrText
      );

      if (matchIndex !== -1) {
        salesArray[matchIndex].DataState.DBAction = 3;  // 3 = Delete
      }

      // Edit index handling
      if (this.editIndex === index) {
        this.editIndex = -1;
      } else if (this.editIndex! > index) {
        this.editIndex!--;
      }

      console.log("Updated sales", salesArray);
      const mainArr = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges;

      mainArr.forEach((ch: any) => {

        if (Number(ch.LrID) === Number(row.LrRowId)) {
          ch.DataState = ch.DataState || {};
          ch.DataState.DBAction = 3;
        }

      });

      if (this.editIndex === index) {
        this.editIndex = -1;
      } else if (this.editIndex > index) {
        this.editIndex--;
      }
      oGbThis.CalculateGST('0');
      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

    }
  }
  onClickGoToCreditInvoiceEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "CreditInvoiceEntry";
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
  onClickEditClickGcNo() {
    //alert(oGbThis.oLRwID);
    let addval: number = 0;
    for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
      console.log(oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].title + " " + oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue);
      addval = addval + parseFloat(oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue);
    }


    // alert(addval);
    let item: any;
    item = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.find(x => x.LrRowId === oGbThis.oLRwID);
    if (item) {

      if (item.BookingAmount == null) {
        item.BookingAmount = 0;
      }
      if (item.BookingAmount == "") {
        item.BookingAmount = 0;
      }

      if (item.oDESC == null) {
        item.oDESC = 0;
      }
      item.AdditionalCharges = addval;
      item.CSAmount = addval + parseFloat(item.BookingAmount);
      const detailedDeductions = oGbThis.getActiveDeductions();
      if (oGbThis.isChargeHeadWiseDeductionMode() && detailedDeductions.length > 0) {
        oGbThis.oDESC = detailedDeductions
          .filter((x: any) => x.DeductionScope === 'LR' && Number(x.LrRowId) === Number(item.LrID))
          .reduce((sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0);
      }
      let ChkTdsDed: any = 0;
      ChkTdsDed = parseFloat(oGbThis.oDESC);
      if (parseFloat(ChkTdsDed) > parseFloat(item.CSAmount)) {
        oGbThis.oComboDialogService.openConfirmDialog('dummy', "Discount should be less than cs amount", ['Ok']);
      }
      else {

        item.Discount = oGbThis.oDESC;
        item.RecievedAmount = (parseFloat(item.CSAmount) - parseFloat(item.Discount));
        console.log('item.RecievedAmount' + item.RecievedAmount);

        ///alert(item.CSAmount);

        let itemCharge: any[]
        itemCharge = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.filter(x => x.LrID === item.LrID);
        if (itemCharge) {
          let oCreditSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(itemCharge)
          if (oCreditSalesCharge.length > 0) {
            let arrID: any = [];

            for (var i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
              var Charge = oCreditSalesCharge.find(x => x.ChargesType === oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChargeType.Code));
              if (Charge) {
                arrID.push(parseInt(Charge.RowId));
                //oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue=Charge.ChargesAmount;
              }

            }

            arrID.forEach((element) => {
              let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges);
              oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges)
            });
          }
        }
        for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
          let oNewCreditInvoiceChargeDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCreditInvoiceChargeDetailEmptyRecord));
          oNewCreditInvoiceChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCreditInvoiceChargeDetailEmptyRecord.ChargesType = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].RowId;
          if (oGbThis.sGbEntityRowId != "-1") {
            oNewCreditInvoiceChargeDetailEmptyRecord.ParentRowId = sGbEntityRowId;
          }
          oNewCreditInvoiceChargeDetailEmptyRecord.ChargesHeadID = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChargeType.Code;
          oNewCreditInvoiceChargeDetailEmptyRecord.LrChargeID = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].LrChargeRowId;

          oNewCreditInvoiceChargeDetailEmptyRecord.LrID = item.LrID;
          oNewCreditInvoiceChargeDetailEmptyRecord.ChargesAmount = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue;

          if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue !== null) {
            if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue !== 0) {
              oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
              oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.push(oNewCreditInvoiceChargeDetailEmptyRecord);
            }
          }
        }

        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
        let sSMsg: string = "Gc No '{0}' Modified.";
        sSMsg = sSMsg.replace('{0}', oGbThis.oLRD);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', sSMsg, ['ok']);

        oGbThis.ISEDIT = false;
        oGbThis.oLRD = '';
        oGbThis.oLRwID = 0;
        oGbThis.oDESC = 0;
        for (var i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
        }
      }

    }
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();


  }

  onClickEditCancelGcNo() {
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;

    oGbThis.oDESC = 0;
    for (var i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
    }
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
  }

  onClickEditGcNo(oDrsDtl: any) {
    // let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    // ManageDrsGcDataActions.removeSelectedGcFromDrsEntity(sTargetId);
    oGbThis.ISEDIT = true;
    oGbThis.oLRD = oDrsDtl.LrText;
    oGbThis.oLRwID = oDrsDtl.LrRowId;


    if (oGbThis.oDESC.toString() == "") {
      oGbThis.oDiscount = 0;
    }

    if (oDrsDtl.Discount == null) {
      oDrsDtl.Discount = 0;
    }
    if (oDrsDtl.Discount == "") {
      oDrsDtl.Discount = 0;
    }

    oGbThis.oDESC = oDrsDtl.Discount;
    console.log('oDrsDtl.Discount:' + oDrsDtl.Discount)
    let item: any;
    item = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.find(x => x.LrRowId === oDrsDtl.LrRowId);
    if (item) {
      let itemCharge: any[];
      itemCharge = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.filter(x => x.LrID === item.LrID);

      if (itemCharge) {
        let oCreditInvoiceSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(itemCharge)

        if (oCreditInvoiceSalesCharge.length > 0) {
          for (var i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
            var Charge = oCreditInvoiceSalesCharge.find(x => x.ChargesType === oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChargeType.Code));

            if (Charge) {
              oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = Charge.ChargesAmount;
            }
            else {
              oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
            }
          }
        }
        else {
          for (var i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
            oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
          }
        }
      }
      else {

        for (var i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
        }

      }

    }
  }

  onClickBackToCreditInvoiceViewList(oEvent: any) {
    let sRoutePath: string = "CreditInvoiceList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );


  }

  cancelCreditInvoice(oEvent: any): void {


    if (!oGbThis.CheckRevertCancel()) {
      let lReadyToCallApi = false, sContext = 'CancelCreditInvoiceData';
      let oDataInPackets: any = {
        "EntityRowId": sGbEntityRowId.toString(),
        "InvoiceNo": oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.InvoiceNo.toString(),
        "CancelNote": oGbThis.oCancelNote.toString()
      };
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
        }
        else {
          let sMsg: string = "Credit Invoice No '{0}' cancelled successfully.";
          sMsg = sMsg.replace('{0}', oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.InvoiceNo.toString());
          alert(sMsg);

          let sRoutePath: string = "CreditInvoiceList";
          oGbThis.oRouter.navigate([sRoutePath], {
            queryParams: { LegacySessionId: sGbLegacySessionId },
            queryParamsHandling: null
          }
          );
        }

      });
    }
    else {
      alert("You cannot Revert/Cancel Credit Invoice Entry as it is already Reverted/Cancelled");
    }


  }

  revertCreditInvoice(oEvent: any): void {

    if (parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isSubmitted) != 1) {

      if (!oGbThis.CheckRevertCancel()) {
        if (confirm("Are you sure you want to Revert Credit Invoice Entry?")) {
          if (confirm("Are you sure you want to SRevert Credit Invoice Entry?")) {
            let lReadyToCallApi = false, sContext = 'RevertCreditInvoiceData';
            let oDataInPackets: any = {
              "ChHDID": sGbEntityRowId.toString()
            };
            oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

              if (oApiResponse.Result < 0) {
                ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
              }
              else {
                let sMsg: string = "Credit Invoice No '{0}' Reverted successfully.";
                sMsg = sMsg.replace('{0}', oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.InvoiceNo.toString());
                alert(sMsg);

                let sRoutePath: string = "CreditInvoiceList";
                oGbThis.oRouter.navigate([sRoutePath], {
                  queryParams: { LegacySessionId: sGbLegacySessionId },
                  queryParamsHandling: null
                }
                );
              }

            });
          }
        }
      }
      else {
        alert("You cannot Revert/Cancel Credit Invoice Entry as it is already Reverted/Cancelled");
      }
    }
    else {
      alert("You cannot Revert/Cancel Credit Invoice Entry as it is already addded in submission.");
    }
  }

  CheckRevertCancel(): boolean {

    let sCancelRevert: boolean = false;
    var REVERT: any;
    let RevertId: number = 0;
    REVERT = oGbThis.oAppDataLists.LR_BILLING_STATUS.find(x => x.RefText == 'REVERT')
    if (REVERT) {
      RevertId = parseInt(REVERT.Code);
    }
    var Cancel: any;
    let CancelId: number = 0;
    Cancel = oGbThis.oAppDataLists.LR_BILLING_STATUS.find(x => x.RefText == 'CANCEL_BILL')
    if (Cancel) {
      CancelId = parseInt(Cancel.Code);
    }
    if (parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.ChalStatus) == RevertId || parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.ChalStatus) == CancelId) {
      sCancelRevert = true;
    }

    return sCancelRevert;
  }

  addLrtoGrid(oEvent: any): void {
    console.log(this.oDiscount);
    let addval: number = 0;
    let WsLRID: number = 0;
    console.log('lenght:' + oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length)
    for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
      console.log(oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].title + " " + oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue);
      addval = addval + parseFloat(oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue);
    }
    if (this.oDESC.toString() == "") {
      this.oDESC = 0;
    }

    oGbThis.oAppLrDataLists[0].Discount = this.oDESC;

    oGbThis.oAppLrDataLists[0].AdditionalCharges = addval.toFixed(2);
    oGbThis.oAppLrDataLists[0].CSAmount = addval + parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount);
    let ChkTdsDed: any = 0;
    ChkTdsDed = parseFloat(oGbThis.oAppLrDataLists[0].Discount);
    if (parseFloat(ChkTdsDed) > oGbThis.oAppLrDataLists[0].CSAmount) {
      oGbThis.oComboDialogService.openConfirmDialog('dummy', " Discount should be less than cs amount", ['Ok']);
    }
    else {
      WsLRID = parseInt(oGbThis.oAppLrDataLists[0].Code)
      if (ManageCreditInvoiceGcDataActions.isAllowGcsToAddInNewMode()) {

        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Credit Invoice, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code < 0) {
          let aCreditInvoiceDetailsRecordsChk: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();
          if (aCreditInvoiceDetailsRecordsChk.length > 0) {
            let lFeatureOnViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['ONELRONECASHBILL']) > 0 ? true : false)

            if (lFeatureOnViaAppVar) {
              lIssSingleLr = true;
              oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
            }
          }
        }
        if (!lIssSingleLr) {
          //getNonDeletedCreditInvoiceDetails
          lIsGcNoAlreadyExists = ManageCreditInvoiceGcDataActions.isGcNoAlreadyExists(oGbThis.oAppLrDataLists[0]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists[0].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
          }


          if (!lIsGcNoAlreadyExists) {
            ManageCreditInvoiceGcDataActions.addSelectedGcsToCreditInvoiceEntity();
            this.oDESC = 0;

            //  if(oGbThis.oAppLrDataLists.length > 0)
            //  {
            //   //oGbThis.('PartyDisable');
            // }
            for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {

              if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.some(t => t.ChargesType === oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].RowId && t.LrID === oGbThis.oAppLrDataLists[0].Code)) {
                oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.forEach((person) => {
                  if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].RowId == person.ChargesType)
                    person.ChrgValue = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue;

                });
                oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;

              }
              else {
                let oNewCreditInvoiceChargeDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCreditInvoiceChargeDetailEmptyRecord));
                oNewCreditInvoiceChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
                oNewCreditInvoiceChargeDetailEmptyRecord.ChargesType = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].RowId;
                if (oGbThis.sGbEntityRowId != "-1") {
                  oNewCreditInvoiceChargeDetailEmptyRecord.ParentRowId = sGbEntityRowId;
                }
                oNewCreditInvoiceChargeDetailEmptyRecord.ChargesHeadID = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChargeType.Code;
                oNewCreditInvoiceChargeDetailEmptyRecord.LrChargeID = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].LrChargeRowId;


                oNewCreditInvoiceChargeDetailEmptyRecord.LrID = oGbThis.oAppLrDataLists[0].Code;
                oNewCreditInvoiceChargeDetailEmptyRecord.ChargesAmount = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue;

                if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue !== null) {
                  if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue !== 0) {
                    oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
                    oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.push(oNewCreditInvoiceChargeDetailEmptyRecord);
                  }
                  ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

                }

              }
            }

            let bkBookingAmount: number = parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount)
            if (bkBookingAmount > 0) {
              oGbThis.GetBookingChargesByLR(WsLRID)
            }

          }
          oGbThis.oAppLrDataLists.length = 0;
          ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
        }
        $("input[name='LRNo_input']").val('');
        $("input[name='LRNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='LRNo_input']").focus();
      }
    }
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

  }


  GetLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData';
    let oDataInPackets: any = {
      "LRID": LRID.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oAppLrDataLists.length = 0;

      let oAppLrDataListsEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord));
      oAppLrDataListsEmptyRecord = oGbThis.oLRData[0];

      oGbThis.oAppLrDataLists.push(oAppLrDataListsEmptyRecord);


    });
  }



  getChargeValue(lrDetail: any, chargeHead: string): number {
    const charges = parseChargeDetails(lrDetail?.ChargesDetails);
    const charge = charges.find((c: any) => c.ChargeHead === chargeHead);
    return charge ? charge.ChrgValue : 0;
  }

  GetMultiLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData';
    let oDataInPackets: any = {
      "LRID": LRID.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      // Reset charge values
      for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
      }

      // Reset charge values
      for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
      }

      // ✅ Helper function: parse single/multiple charges string
      function parseChargeDetails(chargesDetailsStr: string): any[] {
        if (!chargesDetailsStr) return [];

        return chargesDetailsStr.split(',').map(chargeStr => {
          const parts = chargeStr.split('|');
          return {
            ChargeId: parts[0],
            ChargeHead: parts[1],
            ChrgValue: parseFloat(parts[2]) || 0
          };
        });
      }

      // ✅ Parse and apply ChargesDetails oCreditInvoiceDataEntity.creditinvoicechallendetailSales
      const parsedCharges = parseChargeDetails(oGbThis.oLRData[0]?.ChargesDetails);
      for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
        const chargeHead = oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChargeHead;
        const matchedCharge = parsedCharges.find(c => c.ChargeHead === chargeHead);
        if (matchedCharge) {
          oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = matchedCharge.ChrgValue;
        }
      }


      let addval: number = 0;
      for (let i = 0; i < oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails.length; i++) {
        oGbThis.oCreditInvoiceDataEntity.creditinvoicechargesDetails[i].ChrgValue = 0;
      }

      oGbThis.oDiscount = 0;
      oGbThis.oLRData[0].Discount = oGbThis.oDiscount;
      oGbThis.oLRData[0].AdditionalCharges = addval.toFixed(2);
      oGbThis.oLRData[0].CSAmount = addval + parseFloat(oGbThis.oLRData[0].BookingAmount);
      let oAppLrDataListsEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord));
      oAppLrDataListsEmptyRecord = oGbThis.oLRData[0];

      oGbThis.oAppLrDataLists.push(oAppLrDataListsEmptyRecord);

      ManageCreditInvoiceGcDataActions.addSelectedGcsToCreditInvoiceEntity();

      let WsLRID: number = 0;
      WsLRID = parseInt(oGbThis.oLRData[0].Code)
      let bkBookingAmount: number = parseFloat(oGbThis.oLRData[0].BookingAmount)
      if (bkBookingAmount > 0) {
        oGbThis.GetBookingChargesByLR(WsLRID)
      }
      oGbThis.oDiscount = 0;
      oGbThis.oAppLrDataLists.length = 0;
      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

    });
  }

  GetBookingChargesByLR(lr_row_id: number): void {
    let lReadyToCallApi = false, sContext = 'getBookingChargesByLR';
    let oDataInPackets: any = {
      "lr_row_id": lr_row_id.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oBookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["BookingChargesByLRDataEntity"]);

      if (oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails.length > 0) {
        for (let i = 0; i < oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails.length; i++) {
          let oNewCreditInvoiceChargeDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCreditInvoiceChargeDetailEmptyRecord));
          oNewCreditInvoiceChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCreditInvoiceChargeDetailEmptyRecord.ChargesType = oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].RowId;
          if (oGbThis.sGbEntityRowId != "-1") {
            oNewCreditInvoiceChargeDetailEmptyRecord.ParentRowId = sGbEntityRowId;
          }
          oNewCreditInvoiceChargeDetailEmptyRecord.ChargesHeadID = oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].ChargeType.Code;
          oNewCreditInvoiceChargeDetailEmptyRecord.LrChargeID = oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].LrChargeRowId;
          oNewCreditInvoiceChargeDetailEmptyRecord.LrID = lr_row_id;
          oNewCreditInvoiceChargeDetailEmptyRecord.ChargesAmount = oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].ChrgValue;

          if (oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].ChrgValue !== null) {
            if (oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].ChrgValue !== 0) {
              oGbThis.oBookingDataEntity.oCreditInvoiceChargesDetails[i].ChrgValue = 0;
              oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.push(oNewCreditInvoiceChargeDetailEmptyRecord);
              ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

            }
          }
          ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

        }
      }

    });
  }

  setupCreditInvoicePageFieldDataMatrix(): void {
    oGbThis.IsPostDone = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isFinal;

    if (oGbThis.IsPostDone == 1) {
      oGbThis.ISVarFinal = true;
    }
    if (oGbThis.oCreditInvoiceDataEntity?.creditinvoicechallenHead.IsSez == 1) {
      oGbThis.ISVarSez = true;
    }

  }

  setupCreditInvoiceEnableDisableDataMatrix(): void {
    //   let deletedRecords = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted( oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales) || [];
    //   console.log("PArty count",deletedRecords)
    // let hasDeletedRecords = deletedRecords.length > 0;
    oGbCreditInvoiceEnableDisableDataMatrix = {
      // "CustomerName": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE'   ? true : false"),
      "CustomerName": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE' ||   ManageRemmoveLrRecord.getNonDeletedGdmDetails() >0 ? true : false"),

      //   "CustomerName": new EnableDisableEntry(
      //   ControlType.Html,
      //   "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE' || " + hasDeletedRecords
      // ),
      "CreditSave": new EnableDisableEntry(ControlType.Html, "sFinal==='TRUE'  ? true : false"),
      "BillingState": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId=='-1') && oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Code > 0|| (sGbEntityRowId!='-1')  ? true : false"),
      "CreditRevert": new EnableDisableEntry(ControlType.Html, "sRevert==='TRUE' ? true : false"),
      "CreditCancel": new EnableDisableEntry(ControlType.Html, " sCancel==='TRUE'  ? true : false"),
      "CreditCancelRevert": new EnableDisableEntry(ControlType.Html, " sCancelRevert==='TRUE'  ? true : false"),

      //oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(transformedDetails)
    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processCreditInvoiceEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbCreditInvoiceEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sParty: string = '', sRevert: string = 'TRUE', sCancelRevert: string = 'False', sCancel: string = 'TRUE', sFinal: string = '', sPayModeRefText: string = '', scomboParty: string = '';


    if (sControlId == 'CreditCancelRevert') {
      var REVERT: any;
      let RevertId: number = 0;
      REVERT = oGbThis.oAppDataLists.LR_BILLING_STATUS.find(x => x.RefText == 'REVERT')
      if (REVERT) {
        RevertId = parseInt(REVERT.Code);
      }
      var Cancel: any;
      let CancelId: number = 0;
      Cancel = oGbThis.oAppDataLists.LR_BILLING_STATUS.find(x => x.RefText == 'CANCEL_BILL')
      if (Cancel) {
        CancelId = parseInt(Cancel.Code);
      }
      if (parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.ChalStatus) == RevertId || parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.ChalStatus) == CancelId) {
        sCancelRevert = 'TRUE';
      }

    }

    if (sControlId == 'CreditSave') {
      if (oGbThis.oAppVariables['LGT_DISABLEFORALL_CI_FINILIZE'] == 1) {
        if (oGbThis.IsPostDone == 1) {
          sFinal = 'TRUE'

        }
      }
      else {
        if (oGbThis.IsPostDone == 1) {
          if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isAdmin != 1) {
            sFinal = 'TRUE'
          }
          else {
            if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IRNNo != '') {
              sFinal = 'TRUE';
            }
          }
        }
      }

      if (sFinal != 'TRUE') {
        var Cancel: any;
        let CancelId: number = 0;
        Cancel = oGbThis.oAppDataLists.LR_BILLING_STATUS.find(x => x.RefText == 'CANCEL_BILL')
        if (Cancel) {
          CancelId = parseInt(Cancel.Code);
        }
        if (parseInt(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.ChalStatus) == CancelId) {
          sFinal = 'TRUE';
        }
      }
    }

    if (sControlId == 'CreditRevert') {

      if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IRNNo != '') {
        if (oGbThis.IsPostDone == 1) {
          if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isAdmin == 1) {
            sRevert = 'FALSE'
          }
        }
      }
    }

    if (sControlId == 'CreditCancel') {
      //console.log('IsAdmin', oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isAdmin);
      if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isAdmin == 1) {
        sCancel = 'FALSE'
      }
      else if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IRNNo == '') {
        if (oGbThis.IsPostDone == 1) {
          if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.isAdmin == 1) {
            sCancel = 'FALSE'
          }
        }
        else {
          sCancel = 'FALSE';
        }
      }
    }

    sParty = ''

    let aCreditInvoiceDetailsRecords: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();
    if (aCreditInvoiceDetailsRecords.length > 0) {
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

  CalculateGST(oEvent: any): void {

    let isval: boolean = true;
    if (oEvent === '0') {
      oGbThis.IsSaveClick = true;

      const gstValidation = this.validateGSTPreConditions();
      if (!gstValidation.isValid) {
        ManageMsgPanel.showScreenMessage('error', "Errors Found: " + gstValidation.message, oGbThis);
        return;
      }

    }
    isval = this.creditInvoiceError();
    if (!isval) {
      return;
    }
    //this.CalculateGST();
    if (isval) {
      if (oGbThis.oAppVariables['JWF-APPLY-GST'].toString() == '1') {

        let LRstringComa: string = '';
        let LRstring: string = '';
        if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IsSez === 1) {
          LRstring = '';
          if (oEvent = 1) {
            oGbThis.CreditInvoiceEntrySave();
          }


        }
        else {
          //getNonDeletedCreditInvoiceCharges getNonDeletedCreditInvoiceDetails
          let aCreditInvoiceDetailsRecords: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceCharges();

          if (aCreditInvoiceDetailsRecords.length > 0) {

            for (let i = 0; i < aCreditInvoiceDetailsRecords.length; i++) {
              // ChargesAmount  CSAmount
              if (aCreditInvoiceDetailsRecords[i].IsAllow === 1) {
                LRstringComa = LRstringComa + aCreditInvoiceDetailsRecords[i].LrID.toString() + ':' + aCreditInvoiceDetailsRecords[i].ChargesAmount.toString() + ',';

              }
            }
          }


          var n = LRstringComa.lastIndexOf(",");
          LRstring = LRstringComa.substring(0, n)
        }
        if (LRstring != '') {
          let lReadyToCallApi = false, sContext = 'CalulateGST';

          let oDataInPackets: any = {
            "JWF_GST_STATE_COMPARE": oGbThis.oAppVariables['JWF_GST_STATE_COMPARE'].toString(),
           // "JWF_BUS_ACC_STATE": oGbThis.oAppVariables['JWF-BUS-ACC-STATE'].toString(),
            "JWF_BUS_ACC_STATE": oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Code.toString(),
            //PartyState
            "transportmode": (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TransportMode.Code).toString(),
            "partystate": (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Code).toString(),

            "LRSstr": LRstring.toString()
          };

          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

            oGbThis.oCalulateGST = JSON.parse(oApiResponse.DataOutPackets["CalulateGST"]);
            let aCreditInvoiceDetailsRecordsValidation: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceCharges();

            if (oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA.length > 0) {
              // for (let i = 0; i < oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA.length; i++) {
              //   oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.forEach(oSelectedLr => {
              //     if (oSelectedLr.LrID == oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA[i].lrID) {
              //       oSelectedLr.CGST = oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA[i].CGST.toFixed(2);
              //       oSelectedLr.SGST = oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA[i].SGST.toFixed(2);
              //       oSelectedLr.IGST = oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA[i].IGST.toFixed(2);

              //     }
              //   else if(oSelectedLr.LrID != oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA[i].lrID){
              //      oSelectedLr.CGST = 0;
              //       oSelectedLr.SGST = 0;
              //       oSelectedLr.IGST = 0;
              //   }

              //   });
              //  }
              oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.forEach(oSelectedLr => {

                const gstData = oGbThis.oCalulateGST.oCREDITINVOICEGSTDATA
                  .find(x => x.lrID == oSelectedLr.LrID);

                if (gstData) {
                  oSelectedLr.CGST = Number(gstData.CGST).toFixed(2);
                  oSelectedLr.SGST = Number(gstData.SGST).toFixed(2);
                  oSelectedLr.IGST = Number(gstData.IGST).toFixed(2);
                } else {
                  oSelectedLr.CGST = "0.00";
                  oSelectedLr.SGST = "0.00";
                  oSelectedLr.IGST = "0.00";
                }

              });


              ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
            }
            //alert(oEvent);
            if (oEvent == '1') {

              oGbThis.CreditInvoiceEntrySave();
            }

          });
        }
      }
      else {
        if (oEvent == '1') {

          oGbThis.CreditInvoiceEntrySave();
        }
      }
    }

  }

  CreditInvoiceEntrySave(): void {
    oGbThis.IsSaveClick = true;

    const activeDeductions = (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [])
      .filter((x: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
    if (activeDeductions.length > 0) {
      const deductionError = oGbThis.validateDeductionRows(activeDeductions);
      if (deductionError) {
        ManageMsgPanel.showScreenMessage('error', deductionError, oGbThis);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Invalid Discount/Deduction', deductionError, ['Ok']);
        oGbThis.IsSaveClick = false;
        return;
      }
      oGbThis.applyDetailedDeductionsToInvoice();
      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
    }

    let sUserEntryCreditInvoiceEntityGraph: string = JSON.stringify(oGbThis.oCreditInvoiceDataEntity),
      oDataInPackets: any = { "saveCreditInvoiceEntityGraphMain": sUserEntryCreditInvoiceEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead)
    let isval: boolean = true;
    console.log("   @ save time oGbThis.oCreditInvoiceDataEntity:", oGbThis.oCreditInvoiceDataEntity)
    //isval=this.creditInvoiceError(); 
    //this.CalculateGST();
    if (isval) {

      ManageMsgPanel.showScreenMessage('error', "", oGbThis);

      if (confirm("Are you sure you want to Save Credit Invoice Entry?")) {
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          console.log('oApiResponse.Result:' + oApiResponse.Result)
          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
          }
          else if (lIsNewDataEntity) {


            let isredirectList = false;
            if (sGUID != null) {
              if (sGUID != '') {
                isredirectList = true;

              }
            }
            if (isredirectList) {
              alert(oApiResponse.DataOutPackets["StatusMsg"]);
              localStorage.removeItem(sGUID + "party");
              localStorage.removeItem(sGUID);
              let sRoutePath: string = "CreditInvoiceList";

              oGbThis.oRouter.navigate([sRoutePath], {
                queryParams:
                  { LegacySessionId: sGbLegacySessionId },
                queryParamsHandling: null
              }
              );
            }
            else {
              //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
              oGbThis.oCreditInvoiceDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
              oGbThis.setupCreditInvoicePageFieldDataMatrix();
              ManageCreditInvoiceGcDataActions.reloadAllComboData();
              oGbThis.IsSaveClick = false;
              ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              oGbThis.oComboDialogService
                .openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
                .afterClosed()
                .subscribe(() => {
                  const updatedrowid = '-1';
                  oGbThis.onClickGoToNewEntry(updatedrowid);
                });
            }

          }
          else {
            oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
            oGbThis.oCreditInvoiceDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            oGbThis.setupCreditInvoicePageFieldDataMatrix();
            ManageCreditInvoiceGcDataActions.reloadAllComboData();
            //oGbThis.getCreditEntryPageData();
            ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            oGbThis.IsSaveClick = false;
            oGbThis.oComboDialogService
              .openInfoDialog('Save', 'Update Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed()
              .subscribe(() => {
                const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
                oGbThis.onClickGoToNewEntry(updatedrowid);
              });


          }

        });
      }
    }
  }

  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "CreditInvoiceEntry";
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
  creditInvoiceError(): boolean {
    let strString: string = "";
    let isval: boolean = true;
    let aCreditInvoiceGCRecordsCheck: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales);

    const invoiceHead = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead;
    if (invoiceHead.IsManualInvoiceNo &&
      (!String(invoiceHead.InvoiceNo || '').trim() || String(invoiceHead.InvoiceNo).trim().length > 50)) {
      ManageMsgPanel.showScreenMessage('error', 'Enter a manual invoice number (maximum 50 characters).', oGbThis);
      return false;
    }

    if (strString.length < 1) {
      if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Customer.Code < 0) {
        isval = false;
        strString = "{Please select Party}";
      }
    }
    if (strString.length < 1) {
      

      //
 if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyAdress.Code < 1) {
        isval = false;
        strString = "{Please select Party Adress}";

      }
      if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.PartyState.Code < 1) {
        isval = false;
        strString = "{Please select Party State}";

      }
      if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.BillingState.Code < 1) {
        isval = false;
        strString = "{Please select Billing State}";

      }

      // Convert to a number safely. If it's undefined, null, or empty string, default to 0.
      let roundUpAmount = Number(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.RoundUp) || 0;

      if (roundUpAmount > 10) {
        isval = false;
        strString = "Round up Amount cannot be greater than 10.";
      }
      if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TransportMode.Code < 1) {
        isval = false;
        strString = "{Please select Transport Mode}";

      }
      if (oGbThis.oAppVariables['LGT_IS_ASSIGNEE_COMP'] === '1' && oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.AssignePerson.Code < 1) {
        isval = false;
        strString = "{Please select Recovery Person}";

      }
       if (oGbThis.oAppVariables['LGT_IS_SHOW_INVOICE_FEILD'] === '1' && oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Invoicetype.Code < 1) {
        isval = false;
        strString = "{Please select Invoice Type}";

      }
      //

      const entryDate = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CEntryDate;

      if (!entryDate) {
        isval = false;
        strString = "{Please select Entry Date}";
      }
      else {
        const selectedDate = new Date(entryDate);
        const today = new Date();


        selectedDate.setHours(0, 0, 0, 0);
        today.setHours(0, 0, 0, 0);

        if (selectedDate > today) {
          isval = false;
          strString = "{Entry Date should not be future date}";
        }

        const entry = new Date(entryDate);
        entry.setHours(0, 0, 0, 0);

        const details = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales;

        for (let i = 0; i < details.length; i++) {

          const lrDateStr = details[i].LrDate;
          const lrtext = details[i].LrText;

          if (lrDateStr) {
            const lrDate = new Date(lrDateStr);
            lrDate.setHours(0, 0, 0, 0);


            if (entry < lrDate) {
              isval = false;
              strString = `Entry Date cannot be earlier than LR Date (${lrDateStr}) for LR No: ${lrtext}`; break;
            }
          }
        }
      }
      //oCreditInvoiceDataEntity.creditinvoicechallenHead.EntryDate

      if (aCreditInvoiceGCRecordsCheck.length <= 0) {
        isval = false;
        strString = "{Please select at least one LR";

      }
      if (aCreditInvoiceGCRecordsCheck.length > 0 && (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TotalAmount < 1 || oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TotalAmount == null)) {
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


    if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IsSez === 1) {
      isValid = false;
      messageParts.push("IsSez is checked, GST cannot be calculated");
    }
    if (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TransportMode?.Code < 1) {
      isValid = false;
      messageParts.push("Please select Transport Mode");
    }

    if (!ManageCreditInvoiceGcDataActions.isCreditInvoiceContainsAtLeastOneGC()) {
      isValid = false;
      messageParts.push("Please select at least one LR");
    }

    return {
      isValid: isValid,
      message: messageParts.join(", ")
    };
  }

  onIsSezChange(value: boolean): void {
    oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IsSez = value;
    console.log("IsSez updated:", value);
    console.log("IsSez updated:", oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IsSez);

  }


  TransformChallenDetails(challanDetail: any[]): any[] {
    const transformedArray = [];

    challanDetail.forEach(current => {
      // Parse ChargesDetails string to array of charge objects
      const charges = current.ChargesDetails.split(', ').map(charge => {
        const [code, head, amount] = charge.split('|');
        return {
          ChargeHead: { Code: code, Text: head },
          ChargesAmount: parseFloat(amount),
          DataState: current.DataState || null
        };
      });

      // Check if the same LR already exists in transformedArray
      const existingDoc = transformedArray.find(item => item.LrText === current.LrText);

      if (existingDoc) {
        charges.forEach(charge => {
          const existingCharge = existingDoc.Charges.find(c => c.ChargeHead.Code === charge.ChargeHead.Code);
          if (existingCharge) {
            existingCharge.ChargesAmount += charge.ChargesAmount;
          } else {
            existingDoc.Charges.push(charge);
          }
        });

        // Optionally merge DataState at LR level
        existingDoc.DataState = this.mergeDataStates?.(existingDoc.DataState, current.DataState);
      } else {
        transformedArray.push({
          LrText: current.LrText,
          LrConsignor: current.LrConsignor,
          LrConsignee: current.LrConsignee,
          LrFromBranch: current.LrFromBranch,
          LrToBranch: current.LrToBranch,
          LrQuantity: current.LrQuantity,
          LrWeight: current.LrWeight,
          BookingAmount: current.BookingAmount,
          AdditionalCharges: current.AdditionalCharges,
          CSAmount: current.CSAmount,
          LrRowId: current.LrRowId,
          RecievedAmount: current.RecievedAmount,
          Discount: current.Discount,
          Charges: charges,
          DataState: current.DataState || null
        });
      }
    });

    console.log('TransformedDetails', transformedArray);
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

    return transformedArray;
  }


  mergeDataStates(existingState: any | null, newState: any | null): any | null {
    if (!existingState) return newState;
    if (!newState) return existingState;

    return {
      DBAction: Math.max(existingState.DBAction ?? 0, newState.DBAction ?? 0), // Keep highest DBAction
      Valid: existingState.Valid && newState.Valid, // Keep Valid = true only if all are true
      Filtered: existingState.Filtered || newState.Filtered // Keep Filtered = true if any is true
    };
  }

  CreditInvAnnexture(): void {
    let sCreditInvoiceAnnnextureUrl: string = oGbThis.oAppVariables['LGT_INVOICE_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    if (oGbThis.BillReportPath == null || oGbThis.BillReportPath == '') {
      oGbThis.BillReportPath = 'Credit_DOC_SJS_Summery';
    }

    sCreditInvoiceAnnnextureUrl = sCreditInvoiceAnnnextureUrl.replace('{0}', oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.InvoiceNo)
      .replace('{1}', oGbThis.BillReportPath);

    // sCreditInvoicePrintUrl = sCreditInvoicePrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    oGbThis.addDebugInfo(sCreditInvoiceAnnnextureUrl);
    window.open(sCreditInvoiceAnnnextureUrl);
  }

  CreditInvPrint(): void {
    const oHead = oGbThis.oCreditInvoiceDataEntity?.creditinvoicechallenHead || {};
    const nInvoiceRowId = [Number(oHead.RowId), Number(sGbEntityRowId)]
      .find(nRowId => Number.isSafeInteger(nRowId) && nRowId > 0);
    if (nInvoiceRowId == null) {
      ManageMsgPanel.showScreenMessage('error', 'Save the Credit Invoice before printing.', oGbThis);
      return;
    }

    const oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const sPrintUrl = oGbThis.oRouter.serializeUrl(oGbThis.oRouter.createUrlTree(['/App/DynamicPrint'], {
      queryParams: {
        componentId: 'LGT_CREDIT_INVOICE_PRINT',
        branchRowId: oSessionData.LoginBranch.Code,
        clientName: 'STANDARD',
        parameters: JSON.stringify({ InvoiceRowId: nInvoiceRowId }),
        LegacySessionId: sGbLegacySessionId
      }
    }));
    oGbThis.addDebugInfo('CreditInvoicePrintURL: ' + sPrintUrl);
    const oPrintWindow = window.open(sPrintUrl, '_blank');
    if (!oPrintWindow) {
      ManageMsgPanel.showScreenMessage('error', 'The browser blocked the print window. Allow pop-ups for this site and try again.', oGbThis);
      return;
    }
    oPrintWindow.focus();
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  onRoundUpChanged(): void {
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
    // const items = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();
    // if (items && items.length > 0) {
    //   // Only refresh totals if at least one LR item exists
    //   ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
    //   }
  }

  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }

  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = [input.files[0]];
    }
  }

  async onUploadBulkPOD(): Promise<void> {
    if (!oGbThis.selectedFiles.length) {
      oGbThis.showAttachmentMessage('Warning', 'Please select files to upload.');
      return;
    }

    await oGbThis.handleFileUpload(oGbThis.selectedFiles);
  }

  async handleFileUpload(files: File[]): Promise<void> {
    if (!files || !files.length) return;

    let lastExtension = '';
    oGbThis.isuploadSubmitting = true;

    try {
      const docNo = 'BULK_UPLOAD';
      const head = oGbThis.oCreditInvoiceDataEntity?.creditinvoicechallenHead;
      const attachmentId = head?.Attachmentid;
      const uploadCount = oGbThis.getNextAttachmentUploadIndex();

      if (!attachmentId) {
        oGbThis.showAttachmentMessage('Warning', 'Attachment ID not found.');
        return;
      }

      const renamedFiles: File[] = files.map((file) => {
        const extension = file.name.split('.').pop() || '';
        lastExtension = extension;
        const newName = `${attachmentId}_${uploadCount}.${extension}`;
        return new File([file], newName, {
          type: file.type,
          lastModified: file.lastModified
        });
      });

      const attachmentRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      attachmentRecord.Attachmentid = attachmentId;
      attachmentRecord.ImageName = `${attachmentId}_${uploadCount}`;
      attachmentRecord.ImageExtension = lastExtension;
      attachmentRecord.LinkedDate = new Date();
      attachmentRecord.ParentRowId = -1;
      attachmentRecord.DataState.DBAction = 0;

      if (!oGbThis.oCreditInvoiceDataEntity.creditInvoiceAttachment) {
        oGbThis.oCreditInvoiceDataEntity.creditInvoiceAttachment = [];
      }
      oGbThis.oCreditInvoiceDataEntity.creditInvoiceAttachment.push(attachmentRecord);
      head.UploadImgCount = uploadCount + 1;

      const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(renamedFiles, docNo);

      if (!result.success) {
        oGbThis.showAttachmentMessage('Error', result.message);
      } else {
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', 'Document Uploaded Succesfully', ['ok'])
          .afterClosed()
          .subscribe(() => {
            oGbThis.showAttachmentMessage('Info', result.message);
            oGbThis.selectedFiles = [];
            if (oGbThis.fileInputBulk) {
              oGbThis.fileInputBulk.nativeElement.value = '';
            }
          });
      }
    } catch (err) {
      console.error('Unexpected upload error:', err);
      oGbThis.showAttachmentMessage('Error', 'Unexpected upload error');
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
          oGbThis.showAttachmentMessage('Error', result.errorMsg || "Unknown error");
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        oGbThis.dialog.open(MimeViewerComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });
      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        oGbThis.showAttachmentMessage('Error', 'Failed to fetch POD files');
      });
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {
    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }

    oGbThis.deleteimg('BULK_UPLOAD', imgname);
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index, oGbThis.oCreditInvoiceDataEntity.creditInvoiceAttachment
    );
  }

  deleteimg(docNumber: string, fileName: string): void {
    if (!docNumber || !fileName) {
      oGbThis.showAttachmentMessage('Warning', 'Invalid document or file name');
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result) => {
      if (!result.success) {
        oGbThis.showAttachmentMessage('Error', result.message);
        return;
      }

      oGbThis.showAttachmentMessage('Info', result.message);
    })
      .catch((error) => {
        console.error('Unexpected error in deleteimg:', error);
        oGbThis.showAttachmentMessage('Error', 'Failed to delete file');
      });
  }

  getNextAttachmentUploadIndex(): number {
    const attachmentId = oGbThis.oCreditInvoiceDataEntity?.creditinvoicechallenHead?.Attachmentid;
    const attachments = oGbThis.oCreditInvoiceDataEntity?.creditInvoiceAttachment || [];
    let maxIndex = 0;

    attachments.forEach((attachment: any) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(attachment)) return;
      const imageName = attachment?.ImageName || '';
      if (!attachmentId || !imageName.startsWith(`${attachmentId}_`)) return;

      const suffix = parseInt(imageName.substring(`${attachmentId}_`.length), 10);
      if (!isNaN(suffix) && suffix > maxIndex) {
        maxIndex = suffix;
      }
    });

    return maxIndex + 1;
  }

  showAttachmentMessage(sMsgType: string, sMsg: string): void {
    oGbThis.sUxMsgMode_bulk = sMsgType;
    oGbThis.sUxMsgbulk = sMsg;
  }

}



/* 
  Manage all difference logical code blocks to process for GCs deletion/additions to Credit Invoice entity, summary totals 
  will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
*/

ManageCreditInvoiceGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead, 'Customer', 'CustomerName');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    // let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead)

    return true;
  },
  getNonDeletedCreditInvoiceDetails: function (): any[] {
    let aCreditInvoiceDetailsRecords: any[] = [];

    oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.forEach(oCreditInvoiceDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oCreditInvoiceDetailRow)) {
        aCreditInvoiceDetailsRecords.push(oCreditInvoiceDetailRow);
      }
    });

    return aCreditInvoiceDetailsRecords;
  },
  getNonDeletedCreditInvoiceCharges: function (): any[] {
    let aCreditInvoiceChargesRecords: any[] = [];
    //oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges
    oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.forEach(oCreditInvoiceDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oCreditInvoiceDetailRow)) {
        aCreditInvoiceChargesRecords.push(oCreditInvoiceDetailRow);
      }
    });

    return aCreditInvoiceChargesRecords;
  },
  isCreditInvoiceContainsAtLeastOneGC: function (): boolean {
    let aCreditInvoiceGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales),
      lRetValue: boolean = (aCreditInvoiceGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getExistingCreditInvoiceGcRowIds: function (): string {
    let aRetValue: string[] = [], aCreditInvoiceDetailsRecords: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {

    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Code,
      aCreditInvoiceDetailsRecords: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();
    lRetValue = aCreditInvoiceDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.LrID) === parseInt(sLrId)) ? true : false;
      //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
      return lFound;
    });

    return lRetValue;
  },
  addSelectedGcsToCreditInvoiceEntity: function (): void {
    let lIsGcNoAlreadyExists: boolean = false,
      lIssSingleLr: boolean = false,
      sDuplicateMsg: string = "Gc No '{0}' already added to Credit Invoice, cannot add again",
      sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";

    if (!lIsGcNoAlreadyExists) {

      // oGbThis.oAppLrDataLists.forEach(oSelectedLr => {
      //   let oNewCreditInvoiceDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCreditInvoiceDetailEmptyRecord));
      //     oGbThis.transformedDetails = [];
      //     oGbThis.oAppLrDataLists.forEach(oSelectedLr => {
      //       oSelectedLr.ChargesDetails.split(', ').forEach(charge => {
      //         let [chargeCode, chargeHead, chargeAmount] = charge.split('|');
      //         let oNewCreditInvoiceDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCreditInvoiceDetailEmptyRecord));
      //       oNewCreditInvoiceDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      //       oNewCreditInvoiceDetailEmptyRecord.LrText = oSelectedLr.Text;
      //       oNewCreditInvoiceDetailEmptyRecord.LrID=oSelectedLr.Code;
      //        oNewCreditInvoiceDetailEmptyRecord.Discount=oSelectedLr.Discount;
      //       oNewCreditInvoiceDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate; 
      //       oNewCreditInvoiceDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate; 
      //       oNewCreditInvoiceDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;   
      //       oNewCreditInvoiceDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;   
      //       oNewCreditInvoiceDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
      //       oNewCreditInvoiceDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;    	
      //       oNewCreditInvoiceDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;  
      //       oNewCreditInvoiceDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;  
      //       oNewCreditInvoiceDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
      //       oNewCreditInvoiceDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
      //       oNewCreditInvoiceDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea; 
      //       oNewCreditInvoiceDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch; 
      //       oNewCreditInvoiceDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
      //       oNewCreditInvoiceDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType.Code;
      //       oNewCreditInvoiceDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType.Text;        	
      //       oNewCreditInvoiceDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
      //       oNewCreditInvoiceDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;	
      //       oNewCreditInvoiceDetailEmptyRecord.DirectDelivery = false;
      //       oNewCreditInvoiceDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
      //       oNewCreditInvoiceDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
      //       oNewCreditInvoiceDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
      //       oNewCreditInvoiceDetailEmptyRecord.RecievedAmount = (parseFloat(oSelectedLr.CSAmount) - (parseFloat(oSelectedLr.Discount)));
      //       oNewCreditInvoiceDetailEmptyRecord.ToBranchStateID = oSelectedLr.ToBranchStateID;
      //       oNewCreditInvoiceDetailEmptyRecord.FromBranchStateID = oSelectedLr.FromBranchStateID;
      //       oNewCreditInvoiceDetailEmptyRecord.BillingPartyStateID = oSelectedLr.BillingPartyStateID;
      //       oNewCreditInvoiceDetailEmptyRecord.LastLrOpsStatus2AppElm = oSelectedLr.LrStatusID;
      //       oNewCreditInvoiceDetailEmptyRecord.ChargesDetails = oSelectedLr.ChargesDetails;

      //       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.push(oNewCreditInvoiceDetailEmptyRecord);  

      //     });
      //   });
      //   let ltransformedDetails = oGbThis.TransformChallenDetails( oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales);

      //  oGbThis.transformedDetails.push(...ltransformedDetails) ;
      oGbThis.transformedDetails = [];

      oGbThis.oAppLrDataLists.forEach(oSelectedLr => {
        let oNewCreditInvoiceDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCreditInvoiceDetailEmptyRecord));

        oNewCreditInvoiceDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewCreditInvoiceDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewCreditInvoiceDetailEmptyRecord.LrID = oSelectedLr.Code;

        oNewCreditInvoiceDetailEmptyRecord.LrRowId = oSelectedLr.Code;
        oNewCreditInvoiceDetailEmptyRecord.Discount = oSelectedLr.Discount;
        oNewCreditInvoiceDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewCreditInvoiceDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
        oNewCreditInvoiceDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
        oNewCreditInvoiceDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewCreditInvoiceDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewCreditInvoiceDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewCreditInvoiceDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewCreditInvoiceDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewCreditInvoiceDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        oNewCreditInvoiceDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewCreditInvoiceDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewCreditInvoiceDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewCreditInvoiceDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType.Code;
        oNewCreditInvoiceDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType.Text;
        oNewCreditInvoiceDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewCreditInvoiceDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewCreditInvoiceDetailEmptyRecord.DirectDelivery = false;
        oNewCreditInvoiceDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewCreditInvoiceDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewCreditInvoiceDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewCreditInvoiceDetailEmptyRecord.RecievedAmount = (parseFloat(oSelectedLr.CSAmount) - parseFloat(oSelectedLr.Discount));
        oNewCreditInvoiceDetailEmptyRecord.ToBranchStateID = oSelectedLr.ToBranchStateID;
        oNewCreditInvoiceDetailEmptyRecord.FromBranchStateID = oSelectedLr.FromBranchStateID;
        oNewCreditInvoiceDetailEmptyRecord.BillingPartyStateID = oSelectedLr.BillingPartyStateID;
        oNewCreditInvoiceDetailEmptyRecord.LastLrOpsStatus2AppElm = oSelectedLr.LrStatusID;
        oNewCreditInvoiceDetailEmptyRecord.ChargesDetails = oSelectedLr.ChargesDetails;


        oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.push(oNewCreditInvoiceDetailEmptyRecord);
      });


      let ltransformedDetails = oGbThis.TransformChallenDetails(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales);
      oGbThis.transformedDetails.push(...ltransformedDetails);
      console.log(" oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales", oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales)
      ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();

    }

    return;
  },
  removeSelectedGcFromCreditInvoiceEntity: function (sTargetId: string): void {

    let nCreditInvoiceDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nCreditInvoiceDtlRowId, oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales);
    let oDataRecord: any = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales[nRecordIndex];

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales);
    let nCreditInvoiceDtlLrId: number = parseInt(sTargetId.split('-')[0], 10)


    //   oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.forEach((element, index) => {
    //     if(element.LrID === nCreditInvoiceDtlLrId) {
    //      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges)
    //     }
    // });
    console.log("creditcharge Count : " + oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.length);
    let aoCreditInvoiceCahregtDataEntity: any[] = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges;
    let arrID: any = [];
    aoCreditInvoiceCahregtDataEntity.forEach((element, index) => {
      if (element.LrID == nCreditInvoiceDtlLrId) {
        arrID.push(parseInt(element.RowId));
      }
    });
    arrID.forEach((element) => {
      let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges)

    });

    const deductions = oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [];
    for (let i = deductions.length - 1; i >= 0; i--) {
      if (deductions[i].DeductionScope === 'LR' && Number(deductions[i].LrRowId) === nCreditInvoiceDtlLrId) {
        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, deductions);
      }
    }
    if (oGbThis.isChargeHeadWiseDeductionMode()) {
      oGbThis.applyDetailedDeductionsToInvoice();
    }

    console.log("creditcharge Count : " + oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges.length);
    // if(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.length > 0)
    // {
    //   oGbThis.ISPartyDisable=true;
    // }
    // else
    // {
    //   if(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.RowId > 0)
    //   {
    //     oGbThis.ISPartyDisable=true;
    //   }
    //   else
    //   {
    //   oGbThis.ISPartyDisable=false;
    //   }
    // }
    ManageCreditnvoiceSummary.refreshCreditInvoiceSummaryData();
  }

}
//
ManageRemmoveLrRecord = {

  getNonDeletedGdmDetails: function (): any[] {
    let aGdmDetailsRecords: any[] = [];
    //   let deletedRecords = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted( oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales) || [];
    //   console.log("PArty count",deletedRecords)
    // let hasDeletedRecords = deletedRecords.length > 0;
    oGbThis.oCreditInvoiceDataEntity.creditinvoicechallendetailSales.forEach(oGdmDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
        aGdmDetailsRecords.push(oGdmDetailRow);
      }
    });

    return aGdmDetailsRecords;
  },

}
ManageCreditnvoiceSummary = {

  refreshCreditInvoiceSummaryData: function (): void {
    let oTaxableAmount: number = 0;
    let oMainDiscount: number = 0;
    let oCGST: number = 0;
    let oSGST: number = 0;
    let oIGST: number = 0;
    let oTotalRecievableAmt: number = 0;
    let aCreditInvoiceDetailsRecords: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();

    if (aCreditInvoiceDetailsRecords.length >= 0) {
      for (let i = 0; i < aCreditInvoiceDetailsRecords.length; i++) {
        oTaxableAmount = parseFloat(oTaxableAmount.toString()) + parseFloat(aCreditInvoiceDetailsRecords[i].CSAmount);
        // oTaxableAmount=
        //         parseFloat(
        //           oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges
        //             .reduce((sum: number, x: any) => {
        //               return x.IsAllow == 1 ? sum + Number(x.ChargesAmount || 0) : sum;
        //             }, 0)
        //             .toFixed(2)
        //         );
        oTaxableAmount =
          parseFloat(
            oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges
              .reduce((sum: number, x: any) => {
                return (x.IsAllow == 1 && x.DataState?.DBAction != 3)
                  ? sum + Number(x.ChargesAmount || 0)
                  : sum;
              }, 0)
              .toFixed(2)
          );
        if (aCreditInvoiceDetailsRecords[i].Discount != null) {
          oMainDiscount = parseFloat(oMainDiscount.toString()) + parseFloat(aCreditInvoiceDetailsRecords[i].Discount);
        }
        oCGST = parseFloat(oCGST.toString()) + parseFloat(aCreditInvoiceDetailsRecords[i].CGST);
        oSGST = parseFloat(oSGST.toString()) + parseFloat(aCreditInvoiceDetailsRecords[i].SGST);
        oIGST = parseFloat(oIGST.toString()) + parseFloat(aCreditInvoiceDetailsRecords[i].IGST);
      }
      const detailedDeductions = (oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenDeductions || [])
        .filter((x: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
      if (oGbThis.isChargeHeadWiseDeductionMode() && detailedDeductions.length > 0) {
        oMainDiscount = detailedDeductions.reduce(
          (sum: number, x: any) => sum + Number(x.DeductionAmount || 0), 0
        );
      }
      else if (!oGbThis.isChargeHeadWiseDeductionMode()) {
        oMainDiscount += Number(oGbThis.legacyBillDeductionCarryForward || 0);
      }
      oTotalRecievableAmt = parseFloat(oTaxableAmount.toString()) + parseFloat(oCGST.toString()) + parseFloat(oSGST.toString()) + parseFloat(oIGST.toString());
      oTotalRecievableAmt = parseFloat(oTotalRecievableAmt.toString()) - parseFloat(oMainDiscount.toString());
      let oRoundUp = parseFloat(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.RoundUp || 0);
      oTotalRecievableAmt = parseFloat(oTotalRecievableAmt.toString()) + oRoundUp;
      console.log("Charges Values:", oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TotalAmount = parseFloat(oTaxableAmount.toString()).toFixed(2);
      // oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TotalAmount =
      //   parseFloat(
      //     oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenCharges
      //       .reduce((sum: number, x: any) => {
      //         return x.IsAllow == 1 ? sum + Number(x.ChargesAmount || 0) : sum;
      //       }, 0)
      //       .toFixed(2)
      //   );
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CGST = parseFloat(oCGST.toString()).toFixed(2);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.SGST = parseFloat(oSGST.toString()).toFixed(2);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IGST = parseFloat(oIGST.toString()).toFixed(2);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Discount = parseFloat(oMainDiscount.toString()).toFixed(2);
      oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Total_Received_Amount = parseFloat(oTotalRecievableAmt.toString()).toFixed(2);
    }

  }
};

// ManageCreditnvoiceSummary = {
//   refreshCreditInvoiceSummaryData: function (): void {
//     let oTaxableAmount: number = 0;
//     let oMainDiscount: number = 0;
//     let oCGST: number = 0;
//     let oSGST: number = 0;
//     let oIGST: number = 0;
//     let oTotalRecievableAmt: number = 0;
//     let aCreditInvoiceDetailsRecords: any[] = ManageCreditInvoiceGcDataActions.getNonDeletedCreditInvoiceDetails();

//     if (aCreditInvoiceDetailsRecords.length > 0) {
//       for (let i = 0; i < aCreditInvoiceDetailsRecords.length; i++) {
//         oTaxableAmount += parseFloat(aCreditInvoiceDetailsRecords[i].CSAmount);

//         if (aCreditInvoiceDetailsRecords[i].Discount != null) {
//           oMainDiscount += parseFloat(aCreditInvoiceDetailsRecords[i].Discount);
//         }

//         oCGST += parseFloat(aCreditInvoiceDetailsRecords[i].CGST);
//         oSGST += parseFloat(aCreditInvoiceDetailsRecords[i].SGST);
//         oIGST += parseFloat(aCreditInvoiceDetailsRecords[i].IGST);
//       }

//       // Add all components
//       oTotalRecievableAmt = oTaxableAmount + oCGST + oSGST + oIGST;

//       // Subtract Discount
//       oTotalRecievableAmt -= oMainDiscount;

//       //Add RoundUp if provided
//       let oRoundUp = parseFloat(oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.RoundUp || 0);
//       oTotalRecievableAmt += oRoundUp;

//       // Save all values to entity with rounding
//       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.TotalAmount = oTaxableAmount.toFixed(2);
//       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.CGST = oCGST.toFixed(2);
//       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.SGST = oSGST.toFixed(2);
//       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.IGST = oIGST.toFixed(2);
//       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Discount = oMainDiscount.toFixed(2);
//       oGbThis.oCreditInvoiceDataEntity.creditinvoicechallenHead.Total_Received_Amount = oTotalRecievableAmt.toFixed(2);
//     }
//   }
// };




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

function parseChargeDetails(chargesDetailsStr: string): any[] {
  if (!chargesDetailsStr) return [];

  return chargesDetailsStr.split(',').map(chargeStr => {
    const parts = chargeStr.split('|');
    return {
      ChargeId: parts[0],
      ChargeHead: parts[1],
      ChrgValue: parseFloat(parts[2]) || 0
    };
  });
}
