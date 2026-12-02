import { AppDateTimePipe } from 'src/app/shared/date-time';
import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';
import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import {
  AlertController, IonBackButton, IonButton, IonButtons, IonCheckbox, IonContent, IonFooter, IonHeader,
  IonIcon, IonInput, IonMenuButton, IonNote, IonRefresher, IonRefresherContent, IonSpinner, IonTextarea,
  IonTitle, IonToolbar,
} from '@ionic/angular';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { ApiMessageService } from 'src/framework/core/api-message.service';
import { LookupService } from 'src/framework/core/lookup.service';
import { UtilityService } from 'src/framework/core/utility.service';
import { RestApiService } from 'src/services/api.service';
import { LookupFieldComponent, LookupItem } from 'src/app/shared/lookup-field.component';
import { addIcons } from 'ionicons';
import {
  calculatorOutline, checkmarkCircleOutline, closeCircleOutline, documentTextOutline, personOutline,
  saveOutline, walletOutline,
} from 'ionicons/icons';

/** Charge heads the web screen hides from its grid; the approval total follows the same rule. */
const SKIP_CHARGES_IN_DISPLAY = ['ADV', 'BAL', 'TDS'];
/** Heads the web balance formula treats as a deduction rather than an expense. */
const DEDUCTION_CHARGES = ['MUN', 'BILTY', 'SEZ'];
/** GST heads the web excludes from base expense before applying GST over it. */
const GST_CHARGES = ['CGS', 'SGS', 'IGS', 'UGS'];
/** Freight is rated off the LR; the other heads are rated by the contract or the rate master. */
const FREIGHT_CHARGE_CODE = 'FRT';
/** RafaiOrm DataState.DBAction values (see RafaiOrmWrapper). */
const DB_CREATE = 0, DB_READ = 1, DB_UPDATE = 2, DB_DELETE = 3;

type EntryMode = 'new' | 'view' | 'approve';

@Component({
  selector: 'app-lhs-approval-entry',
  templateUrl: './lhs-approval-entry.page.html',
  styleUrls: ['./lhs-approval-entry.page.scss'],
  standalone: true,
  imports: [AppDateTimePipe, EntryHeaderCardComponent, EntryActionBarComponent, CommonModule, FormsModule, RouterModule, LookupFieldComponent, IonBackButton, IonButton,
    IonButtons, IonCheckbox, IonContent, IonFooter, IonHeader, IonIcon, IonInput, IonMenuButton, IonNote,
    IonRefresher, IonRefresherContent, IonSpinner, IonTextarea, IonTitle, IonToolbar],
})
export class LhsApprovalEntryPage implements OnInit {
  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;
  readonly componentId = 'LGT_FTLLHS';

  session: any;
  entity: any;
  appVariables: any = {};
  appDataLists: any = {};
  gdmDetailEmptyRecord: any = null;
  lhsAdvanceEmptyRecord: any = null;

  /* Advances (TBL_LHS_ADVANCE) are shown read-only - see the advances section below. */

  /** Set when the page was opened from the list for an existing request. */
  approvalRowId = -1;
  approvalRecord: any = null;
  mode: EntryMode = 'new';
  isApprover = false;

  gcNo = '';
  toCity = '';
  billingParty = '';
  consignor = '';
  payOnAccountOnly = false;
  rejectionReason = '';

  /** Per-head contract amount captured when Apply Contract ran, keyed by charge code. */
  contractByCode: Record<string, number> = {};
  contractApplied = false;

  loading = true;
  saving = false;

  constructor(
    private api: RestApiService,
    private storage: LocalStorageService,
    private lookup: LookupService,
    private alerts: AlertController,
    private apiMessages: ApiMessageService,
    private route: ActivatedRoute,
    private router: Router,
  ) {
    addIcons({
      calculatorOutline, checkmarkCircleOutline, closeCircleOutline, documentTextOutline, personOutline,
      saveOutline, walletOutline,
    });
  }

  readonly searchGc = this.lookup.fromComboConfig('SelectGcForLhsApproval', () => ({
    sLoginBranchRowId: this.session?.LoginBranch?.Code || 0,
  }));
  readonly searchVehicle = this.lookup.fromComboConfig('SelectOwnedVehicleForLhs', () => ({
    sLoginBranchRowId: this.session?.LoginBranch?.Code || 0,
  }));
  /* lgt_sp_SelectDriverMasterNameForLhs takes only the four standard combo parameters - it has no
     @sLoginBranchRowId. Passing one appends a fifth argument and the call fails with
     "Procedure or function ... has too many arguments specified". */
  readonly searchDriver = this.lookup.fromComboConfig('SelectDriverMasterNameForLhs');

  ngOnInit(): void {
    this.session = this.storage.getSessionData();
    this.route.queryParams.subscribe(params => {
      this.approvalRowId = Number(params['ApprovalRowId'] ?? -1);
      this.loadPage();
    });
  }

  /* ------------------------------------------------------------------ mode helpers */

  get isReadOnly(): boolean { return this.mode !== 'new'; }
  /** Only an approver looking at a pending request may change amounts. */
  get canEditAmounts(): boolean { return this.mode === 'new' || this.mode === 'approve'; }
  get showContractColumn(): boolean { return this.mode === 'approve' || this.contractApplied; }
  /**
   * Freight is rated off the LR and the balance is derived from it, so both are figures only an
   * approver is meant to see; the requester works in the advance heads alone.
   */
  get showFreightAndBalance(): boolean { return this.isApprover; }

  get title(): string {
    if (this.mode === 'approve') return 'LHS Approval';
    if (this.mode === 'view') return 'LHS Request';
    return 'LHS Entry';
  }

  /**
   * Who signed this record off, shown once it has been decided. An AUTO row passed the contract
   * check and was created straight away, so it reads as system approved rather than naming a user.
   */
  get approverName(): string {
    const status = this.approvalRecord?.ApprovalStatus;
    if (status === 'AUTO') return 'System approved';
    if (status === 'APPROVED') return String(this.approvalRecord?.DecidedByUser || '').trim() || 'approver';
    return '';
  }

  /** "System approved" already reads as a sentence, so it does not take the "Approved by" prefix. */
  get approvedByLabel(): string {
    if (!this.approverName) return '';
    return this.approvalRecord?.ApprovalStatus === 'AUTO' ? this.approverName : `Approved by ${this.approverName}`;
  }

  get statusLabel(): string {
    if (this.approvalRecord?.ApprovalStatus) {
      return this.approvalRecord.ApprovalStatus === 'AUTO' ? 'SAVED' : this.approvalRecord.ApprovalStatus;
    }
    return this.exceedsContract ? 'Needs approval' : 'New';
  }

  /* ------------------------------------------------------------------ page load */

  private loadPage(): void {
    this.loading = true;
    if (this.approvalRowId > 0) {
      this.loadExistingRequest();
    } else {
      this.loadNewEntity();
    }
  }

  private loadNewEntity(): void {
    const input = {
      AppVariableNames: 'APPLY_CONTRACTLHS_LAR,CHARGESEDIT,LGT_VIEWLIST_ADDLHS_OPTIONS,LHS_APPROVER,CHECKGDM_EWAYBILL',
      AppListRefNames: 'GDM_TYPE,LHS_STATUS,LHS_ROUTE_STATUS,LHS_DEMAND_STATUS,VEHICLE_OWNER_TYPE,BILL_RECEIPT_TYPES',
      EntityRowId: '-1',
    };

    this.api.getPostApiResponse(this.componentId, 'getLhsEntryPageData', input, true, (response: any) => {
      this.entity = JSON.parse(response.DataOutPackets.LhsDataEntity);
      this.appVariables = JSON.parse(response.DataOutPackets.AppVariables || '{}');
      this.appDataLists = JSON.parse(response.DataOutPackets.DropdownList || '{}');
      this.gdmDetailEmptyRecord = JSON.parse(response.DataOutPackets.GdmDetailEmptyRecord || 'null');

      const emptyRecords = JSON.parse(response.DataOutPackets.LhsEmptyRecords || '{}');
      this.lhsAdvanceEmptyRecord = emptyRecords.LhsAdvance ? JSON.parse(emptyRecords.LhsAdvance) : null;
      this.setAdvanceChargeHeads(response.DataOutPackets.LhsAdvanceChargeHeads);
      this.prepareAdvances();

      this.isApprover = this.resolveIsApprover();
      this.mode = 'new';
      this.loading = false;
    });
  }

  private loadExistingRequest(): void {
    this.api.getPostApiResponse(this.componentId, 'getLhsApproval', {
      ApprovalRowId: String(this.approvalRowId),
    }, true, (response: any) => {
      if (response.Result !== 1) {
        this.loading = false;
        this.apiMessages.show(response, 'LHS Approval', 'The request could not be loaded.');
        return;
      }

      this.entity = JSON.parse(response.DataOutPackets.LhsDataEntity);
      this.approvalRecord = JSON.parse(response.DataOutPackets.ApprovalRecord || '{}');
      this.isApprover = response.DataOutPackets.IsApprover === 'true';

      this.setAdvanceChargeHeads(response.DataOutPackets.LhsAdvanceChargeHeads);
      this.prepareAdvances();

      this.contractByCode = {};
      for (const row of JSON.parse(response.DataOutPackets.ContractJson || '[]')) {
        this.contractByCode[String(row.ChargeCode || '').toUpperCase()] = Number(row.ContractualAmount || 0);
      }
      this.contractApplied = Object.keys(this.contractByCode).length > 0;

      this.gcNo = this.approvalRecord.GcNo || '';
      this.toCity = this.approvalRecord.ToCity || '';
      this.billingParty = this.approvalRecord.BillingParty || '';
      this.consignor = this.approvalRecord.Consignor || '';
      this.payOnAccountOnly = !!this.approvalRecord.PayOnAccountOnly;

      /* An approver on a pending request may edit and decide; everyone else is read-only. */
      this.mode = (this.isApprover && this.approvalRecord.ApprovalStatus === 'PENDING') ? 'approve' : 'view';
      this.loading = false;
    });
  }

  /** The app variable is the source of truth; the API re-checks it before acting on any decision. */
  private resolveIsApprover(): boolean {
    const approvers = String(this.appVariables?.['LHS_APPROVER'] ?? '')
      .split(',').map((x: string) => x.trim()).filter((x: string) => x.length > 0);
    const loginUser = String(this.session?.LoginUser?.Code ?? '').trim();
    return loginUser.length > 0 && approvers.indexOf(loginUser) > -1;
  }

  refreshData(event: any): void {
    this.loadPage();
    setTimeout(() => event?.target?.complete(), 500);
  }

  /* ------------------------------------------------------------------ charges and balance */

  get charges(): any[] {
    return (this.entity?.lhsCharges || []).filter((x: any) =>
      SKIP_CHARGES_IN_DISPLAY.indexOf(String(x.ChargeCode || '').toUpperCase()) < 0);
  }

  /** Freight comes off the LR, not the purchase contract, so it is shown on its own. */
  get freightCharge(): any {
    return this.charges.find(x => String(x.ChargeCode || '').toUpperCase() === FREIGHT_CHARGE_CODE) ?? null;
  }

  /** Every charge-template head except freight, advance heads among them. */
  get nonFreightCharges(): any[] {
    return this.charges.filter(x => String(x.ChargeCode || '').toUpperCase() !== FREIGHT_CHARGE_CODE);
  }

  /** Every editable money line except freight: what the approval decision is made on. */
  get requestLines(): any[] {
    return this.nonFreightCharges.concat(this.advanceEntryRows);
  }

  contractAmountOf(charge: any): number {
    return Number(this.contractByCode[String(charge.ChargeCode || '').toUpperCase()] ?? 0);
  }

  isOverContract(charge: any): boolean {
    const code = String(charge.ChargeCode || '').toUpperCase();
    return (code in this.contractByCode) && Number(charge.Amount || 0) > this.contractAmountOf(charge);
  }

  get freightAmount(): number {
    return Number(this.freightCharge?.Amount || 0);
  }

  /** What is being asked for: every line but freight, charges and advances alike. */
  get requestedAmount(): number {
    return this.requestLines.reduce((sum, x) => sum + Number(x.Amount || 0), 0);
  }

  get contractAmount(): number {
    return this.requestLines.reduce((sum, x) => sum + this.contractAmountOf(x), 0);
  }

  get exceedsContract(): boolean {
    return this.contractApplied && this.requestedAmount > this.contractAmount;
  }

  /* ------------------------------------------------------------------ advances

     The LHS entry screen is fed by TWO charge templates, and the phone follows the same split:

       LHS          -> the charge heads, saved to TBL_LHS_CHARGES
       LHSADVANCE   -> the advance heads, saved to TBL_LHS_ADVANCE

     The API resolves both by template id and hands the advance set over as
     DataOutPackets["LhsAdvanceChargeHeads"] (getChargeHeadsForTemplate("LHSADVANCE")), so which
     heads count as an advance is master data, not something this page decides. On the web those
     heads are the charge-head dropdown of the Advance tab; here they are lines in the same grid,
     marked as advances, and on save they become TBL_LHS_ADVANCE rows.

     A head that sits on both templates still saves once, as an advance: the charge row it also
     owns is zeroed in the copy that goes to the server. A head on LHSADVANCE alone, which is how
     live NCC is set up, gets a line of its own from advanceEntryRows.

     Applying the LHS rate master fills these lines in; a purchase contract rates the charge heads.
     Either way the user has the last word, because the amount stays editable until save.
  */

  /** The LHSADVANCE template, as the API resolved it: [{ Code: head row_id, Text: title }]. */
  advanceChargeHeads: any[] = [];

  /** Head row_ids from that template - the test for "is this line an advance". */
  private advanceHeadIds = new Set<string>();

  /** A line per advance head the LHS charge template does not already carry. */
  advanceEntryRows: any[] = [];

  private setAdvanceChargeHeads(json: string | undefined): void {
    this.advanceChargeHeads = JSON.parse(json || '[]');
    this.advanceHeadIds = new Set<string>(
      this.advanceChargeHeads.map((head: any) => String(head?.Code ?? '')).filter(code => code !== ''));
  }

  /** True when this charge row's head is on the LHSADVANCE template. */
  isAdvanceCharge(charge: any): boolean {
    return this.advanceHeadIds.has(String(charge?.ChargeHead?.Code ?? ''));
  }

  /** Charge-template lines that are NOT advances: plain charges. */
  get chargeOnlyRows(): any[] {
    return this.nonFreightCharges.filter(x => !this.isAdvanceCharge(x));
  }

  /** Advance lines, from whichever template carries the head. Both are editable money fields. */
  get advanceRows(): any[] {
    return this.nonFreightCharges.filter(x => this.isAdvanceCharge(x)).concat(this.advanceEntryRows);
  }

  /** Advance rows already saved against this LHS (an existing request being viewed). */
  get savedAdvances(): any[] {
    return (this.entity?.lhsAdvances || []).filter(
      (x: any) => x?.DataState?.DBAction !== DB_DELETE && x?.DataState?.DBAction !== DB_CREATE);
  }

  /** The web's "Less ADVANCE": every advance line plus whatever the LHS already had. */
  get totalAdvance(): number {
    const onScreen = this.advanceRows.reduce((sum: number, x: any) => sum + (Number(x.Amount) || 0), 0);
    return onScreen + this.savedAdvances.reduce((sum: number, x: any) => sum + (Number(x.Amount) || 0), 0);
  }

  get hasAdvanceRows(): boolean {
    return this.advanceRows.length > 0 || this.savedAdvances.length > 0;
  }

  /**
   * The entity to send. A copy, so moving money from the charge rows to the advance rows does not
   * rewrite the screen the user is looking at - a failed save leaves their figures intact.
   */
  private buildEntityForSave(): any {
    const payload = JSON.parse(JSON.stringify(this.entity));

    if (!Array.isArray(payload.lhsAdvances)) { payload.lhsAdvances = []; }
    /* Keep the rows the database already has; rebuild the ones this screen contributes. */
    payload.lhsAdvances = payload.lhsAdvances.filter((x: any) => x?.DataState?.DBAction !== DB_CREATE);

    for (const row of this.advanceRows) {
      const amount = Number(row.Amount) || 0;
      if (amount <= 0) { continue; }
      payload.lhsAdvances.push(this.newAdvanceRecord(row.ChargeHead, amount));
    }

    /* A head on both templates would otherwise be paid twice: once as a charge, once as an
       advance. The advance is the one the web keeps, so the charge side goes to zero. */
    for (const charge of payload.lhsCharges || []) {
      if (this.isAdvanceCharge(charge)) { charge.Amount = 0; }
    }

    payload.lhsAdvances.forEach((row: any, index: number) => { row.AdvanceIndexNo = index; });
    return payload;
  }

  /** One TBL_LHS_ADVANCE row, off the empty record the API handed us so no field is missed. */
  private newAdvanceRecord(chargeHead: any, amount: number): any {
    const advance = this.lhsAdvanceEmptyRecord
      ? JSON.parse(JSON.stringify(this.lhsAdvanceEmptyRecord))
      : { PayableAtBranch: { Code: '-1', Text: '' }, BankName: { Code: '-1', Text: '' } };

    advance.DataState = { DBAction: DB_CREATE };
    advance.RowId = -1;
    advance.Amount = amount;
    advance.ChargeHead = {
      Code: String(chargeHead?.Code ?? '-1'),
      Text: String(chargeHead?.Text ?? ''),
    };
    advance.PayMode = this.defaultPayMode(advance.PayMode);
    advance.BankName = advance.BankName || { Code: '-1', Text: '' };
    advance.ChequeOrTransactionId = advance.ChequeOrTransactionId || '';
    advance.PayDate = advance.PayDate || { EntryValue: '', SqlValue: '', EntryFormat: 'dd/MM/yyyy' };
    advance.ChequeOrTransactionDate = advance.ChequeOrTransactionDate
      || { EntryValue: '', SqlValue: '', EntryFormat: 'dd/MM/yyyy' };

    /* The API parses this with ParseExact on save, so it has to be filled and in format. */
    this.setAdvanceDateFromIso(advance.PayDate, this.lhsDateIso());
    return advance;
  }

  /**
   * tbl_lhs_advance.pay_mode2app_list_elm is NOT NULL, and this screen deliberately asks for an
   * amount and nothing else, so every advance needs a mode of pay without the user picking one.
   * It comes from BILL_RECEIPT_TYPES, the list behind the web's Mode of Pay dropdown: the element
   * flagged IsDefault, which is Cash - so no cheque or transaction detail is wanted either.
   */
  private defaultPayMode(current?: any): any {
    if (Number(current?.Code ?? -1) > 0) { return current; }

    const modes: any[] = this.appDataLists?.['BILL_RECEIPT_TYPES'] || [];
    const chosen = modes.find((x: any) => x?.IsDefault === true && Number(x?.Code ?? -1) > 0)
      ?? modes.find((x: any) => String(x?.RefText ?? '').toUpperCase() === 'CASH')
      ?? modes.find((x: any) => Number(x?.Code ?? -1) > 0);

    return chosen
      ? { Code: String(chosen.Code), Text: String(chosen.Text ?? '') }
      : (current || { Code: '-1', Text: '' });
  }

  /** dd/MM/yyyy plus the SQL twin the entity carries, from an ISO date. */
  private setAdvanceDateFromIso(date: any, iso: string): void {
    const parts = String(iso ?? '').substring(0, 10).split('-');
    if (parts.length !== 3) { return; }
    date.EntryValue = `${parts[2]}/${parts[1]}/${parts[0]}`;
    date.SqlValue = UtilityService.convertEntryDateToSqlString(date.EntryValue);
    date.EntryFormat = date.EntryFormat || 'dd/MM/yyyy';
  }

  private lhsDateIso(): string {
    const raw = this.entity?.lhsHead?.CreateDate || this.entity?.lhsHead?.EntryDate;
    const parsed = raw ? new Date(raw) : new Date();
    const date = isNaN(parsed.getTime()) ? new Date() : parsed;
    const pad = (value: number) => String(value).padStart(2, '0');
    return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
  }

  /**
   * Saved rows can be missing a field the entity expects, so fill the gaps rather than guard every
   * read; then give every advance head that has no charge row a line of its own.
   */
  private prepareAdvances(): void {
    if (!this.entity) { return; }
    if (!Array.isArray(this.entity.lhsAdvances)) { this.entity.lhsAdvances = []; }

    this.entity.lhsAdvances.forEach((advance: any, index: number) => {
      advance.DataState = advance.DataState || { DBAction: DB_READ };
      advance.ChargeHead = advance.ChargeHead || { Code: '-1', Text: '' };
      advance.PayMode = this.defaultPayMode(advance.PayMode);
      advance.PayableAtBranch = advance.PayableAtBranch || { Code: '-1', Text: '' };
      advance.BankName = advance.BankName || { Code: '-1', Text: '' };
      advance.PayDate = advance.PayDate || { EntryValue: '', SqlValue: '' };
      advance.ChequeOrTransactionDate = advance.ChequeOrTransactionDate || { EntryValue: '', SqlValue: '' };
      advance.Amount = Number(advance.Amount) || 0;
      advance.AdvanceIndexNo = index;
    });

    this.buildAdvanceEntryRows();
  }

  /**
   * One editable line per LHSADVANCE head the LHS charge template does not carry. That is how live
   * NCC is set up: the advance heads live on their own template, so without these lines there
   * would be nothing on screen to enter an advance into.
   */
  private buildAdvanceEntryRows(): void {
    /* Only the lines actually on screen count as "already there". @ADV is on the LHS charge
       template too, but the grid hides it exactly as the web does, so it needs a line here. */
    const onChargeTemplate = new Set<string>(
      this.nonFreightCharges.map((x: any) => String(x?.ChargeHead?.Code ?? '')));

    const existing = new Map<string, any>(
      this.advanceEntryRows.map((row: any) => [String(row.ChargeHead?.Code ?? ''), row]));

    this.advanceEntryRows = this.advanceChargeHeads
      .filter((head: any) => !onChargeTemplate.has(String(head?.Code ?? '')))
      .map((head: any) => existing.get(String(head?.Code ?? '')) ?? {
        ChargeCode: '',
        ChargeHead: { Code: String(head?.Code ?? '-1'), Text: String(head?.Text ?? '') },
        Amount: 0,
      });
  }

  /**
   * The web's BALANCE, which is also what gets saved: total expense, less the advance total,
   * less TDS, plus additional expense. recalculate() below writes it onto the head as the user
   * edits the charges, so the screen and the saved LHS always agree - the phone used to show a
   * different figure (freight minus the charge heads) and that is what made the same LHS read
   * 106 on the web and -46 here.
   */
  get balanceAmount(): number {
    return Number(this.entity?.lhsHead?.BalanceAmount ?? 0);
  }

  /**
   * Port of the web screen's doRefreshOfLhsCascadingData (ftllhsentry.component.ts). These are the
   * values that get saved, so they follow the web exactly: deduction heads come off twice (once to
   * cancel their inclusion in base expense, once as the deduction), TDS is taken over base expense
   * plus those deductions, and the balance is expense less advance less TDS plus additional expense.
   *
   * The screen still shows freight-minus-advances via balanceAmount; only the stored figure is the
   * web's. Without this the same LHS read 106 on the web and -46 on the phone.
   */
  recalculate(): void {
    if (!this.entity?.lhsHead) return;

    let baseExpense = 0, deductions = 0;

    for (const charge of this.entity.lhsCharges || []) {
      const code = String(charge.ChargeCode || '').toUpperCase();
      const amount = Number(charge.Amount) || 0;

      /* An advance head is money paid out, not an expense of the trip. totalAdvance below takes
         it off in full, so it is left out of base expense AND out of the deduction handling -
         the deduction rule exists to pull a head back out of base expense, and a head that was
         never added would otherwise come off twice. MUNSHIYANA is both, which is how a 45,000
         expense with 8,500 of advance read 33,500 instead of 36,500. */
      if (this.isAdvanceCharge(charge)) { continue; }

      if (SKIP_CHARGES_IN_DISPLAY.indexOf(code) < 0 && GST_CHARGES.indexOf(code) < 0) {
        baseExpense = baseExpense + amount;
      }
      if (DEDUCTION_CHARGES.indexOf(code) > -1) {
        deductions = deductions + amount;
      }
    }

    baseExpense = baseExpense - deductions - deductions;

    /* The same "Less ADVANCE" the grid shows: every LHSADVANCE head plus the rows the LHS
       already had. It comes off the expense rather than adding to it. */
    const totalAdvance = this.totalAdvance;

    const tdsPercentage = Number(this.entity.lhsHead.TdsPercentage || 0);
    const tdsAmount = Number(((baseExpense + deductions) * (tdsPercentage / 100)).toFixed(2));
    const additionalExp = (this.entity.lhsAddExp || [])
      .filter((x: any) => x?.DataState?.DBAction !== 3)
      .reduce((sum: number, x: any) => sum + (Number(x.Amount) || 0), 0);

    this.entity.lhsHead.TdsAmount = tdsAmount;
    this.entity.lhsHead.TotalAdvance = totalAdvance;
    this.entity.lhsHead.TotalExpense = baseExpense;
    this.entity.lhsHead.AdditionalExp = additionalExp;
    this.entity.lhsHead.BalanceAmount = baseExpense - totalAdvance - tdsAmount + additionalExp;
  }

  /* ------------------------------------------------------------------ selections */

  /**
   * Picking a GC fills the fields the Excel marks "auto from LR" and builds the gdmDetails row the
   * existing save pipeline turns into a GDM + GDM detail, exactly as the web screen's
   * 'SelectGcListAvailableForGdm' close handler does.
   */
  selectGc(item: LookupItem): void {
    const head = this.entity.lhsHead;

    this.gcNo = item.Text || '';
    this.toCity = item['LrToCity'] || '';
    this.billingParty = item['LrBillingParty'] || '';
    this.consignor = item['LrConsignor'] || '';

    if (Number(item['LrToCity_Code'] ?? -1) > 0) {
      head.DestinationCity = { Code: String(item['LrToCity_Code']), Text: this.toCity };
    }
    if (Number(item['LrToBranch_Code'] ?? -1) > 0) {
      head.FinalBranch = { Code: String(item['LrToBranch_Code']), Text: item['LrToBranch'] || '' };
    }
    /* The LR may already carry a vehicle; it stays selectable afterwards. */
    if (Number(item['Lrvehicle_Code'] ?? -1) > 0) {
      this.applyVehicle({
        Code: String(item['Lrvehicle_Code']), Text: item['Lrvehicle'] || '',
        VehicleVendor_Code: item['LrVehicleVendor_Code'], VehicleVendor_Text: item['LrVehicleVendor_Text'],
        VehicleType_Code: item['LrVehicleType_Code'], VehicleType_Text: item['LrVehicleType_Text'],
        VehicleNature_Code: item['LrVehicleNature_Code'], VehicleNature_Text: item['LrVehicleNature_Text'],
        TdsPercentage: item['LrTdsPercentage'],
      });
    }

    this.setFreight(Number(item['LrAmount'] || 0));
    this.pushGdmDetail(item);
    this.recalculate();
  }

  private pushGdmDetail(item: LookupItem): void {
    if (!this.gdmDetailEmptyRecord) return;

    const record: any = JSON.parse(JSON.stringify(this.gdmDetailEmptyRecord));

    record.RowId = UtilityService.getRandomRowId();
    record.LrHeadRowId.Code = item.Code;
    record.LrHeadRowId.Text = item.Text;
    record.LrDate = item['LrCreatedDate'];
    record.LrInvoiceValue = item['LrInvoiceValue'];
    record.LrAmount = item['LrAmount'];
    record.LrQuantity = item['LrOrginalQuantity'];
    record.LrItemQty = item['LrOrginalQuantity'];
    record.LrOrginalQuantity = item['LrOrginalQuantity'];
    record.LrDetailsRowId = item['LrDetail'];
    record.LrWeight = item['LrTotalWeight'];
    record.LrChargedWeight = item['LrChargedWeight'];
    record.LrActualWeight = item['LrActualWeight'];
    record.LrConsignor = item['LrConsignor'];
    record.LrConsignee = item['LrConsignee'];
    record.LrDeliveryArea = item['LrDeliveryArea'];
    record.LrToBranch = item['LrToBranch'];
    record.LrPaymentType.Code = item['LrPaymentType_Code'];
    record.LrPaymentType.Text = item['LrPaymentType_Text'];
    record.LrDeliveryType = item['LrDeliveryType'];
    record.DirectDelivery = false;

    this.entity.gdmDetails = [record];
  }

  private setFreight(amount: number): void {
    const freight = (this.entity.lhsCharges || [])
      .find((x: any) => String(x.ChargeCode || '').toUpperCase() === 'FRT');
    if (freight) { freight.Amount = amount; }
  }

  selectVehicle(item: LookupItem): void {
    this.applyVehicle(item);
    this.recalculate();
  }

  private applyVehicle(item: LookupItem): void {
    const head = this.entity.lhsHead;

    head.VehicleRtoNo = { Code: String(item.Code), Text: item.Text || '' };
    head.VehicleVendor = { Code: String(item['VehicleVendor_Code'] ?? '-1'), Text: item['VehicleVendor_Text'] || '' };
    head.VehicleType = { Code: String(item['VehicleType_Code'] ?? '-1'), Text: item['VehicleType_Text'] || '' };
    head.VehicleNature = { Code: String(item['VehicleNature_Code'] ?? '-1'), Text: item['VehicleNature_Text'] || '' };
    head.IsAttachedVehicle = String(item['VehicleNature_Text'] || '').toUpperCase() === 'ATTACHED';
    head.TdsPercentage = Number(item['TdsPercentage'] || 0);
  }

  /* The FTL LhsHead carries the driver as plain text (DriverName), not as an ObjectReference.
     Mobile No stays a manual field, so the driver's number only fills it when it is still blank. */
  selectDriver(item: LookupItem): void {
    const head = this.entity.lhsHead;

    head.DriverName = item.Text || '';

    const driverMobile = String(item['DriverCellNo'] || '').trim();
    if (driverMobile && !String(head.DriverCellNo || '').trim()) {
      head.DriverCellNo = driverMobile;
    }
  }

  /* ------------------------------------------------------------------ apply contract */

  applyContract(): void {
    const head = this.entity?.lhsHead;

    if (!head?.VehicleRtoNo?.Code || head.VehicleRtoNo.Code === '-1') {
      this.message('Select the vehicle before applying the contract.');
      return;
    }

    /* A new LHS carries OriginalBranch.Code = '-1' (the server fills it at save time), and '-1' is
       a truthy string, so a plain || fallback would send -1 as the from-branch and no contract geo
       scope could ever match. Fall back to the login branch unless a real row id is present. */
    const rowIdOr = (code: any, fallback: any) => (Number(code ?? -1) > 0 ? String(code) : String(fallback ?? '-1'));

    const input = {
      VehicleVendorRowId: rowIdOr(head?.VehicleVendor?.Code, '-1'),
      VehicleNoRowId: rowIdOr(head?.VehicleRtoNo?.Code, '-1'),
      FromBranchRowId: rowIdOr(head?.OriginalBranch?.Code, this.session?.LoginBranch?.Code),
      ToBranchRowId: rowIdOr(head?.FinalBranch?.Code, '-1'),
      /* The LHS rate master is keyed on the destination CITY and the vehicle type, neither of
         which the purchase contract lookup ever used. */
      ToCityRowId: rowIdOr(head?.DestinationCity?.Code, '-1'),
      VehicleTypeRowId: rowIdOr(head?.VehicleType?.Code, '-1'),
      LhsDate: new Date().toISOString().split('T')[0],
    };

    this.api.getPostApiResponse(this.componentId, 'applyLhsPurchaseContract', {
      applyContractParms: JSON.stringify(input),
    }, true, async (response: any) => {
      const result = JSON.parse(response.DataOutPackets.applyLhsPurchaseContract || '{}');
      const applied = result.lhsApplyContractCharges || [];

      /* Two sources come back through this one call: the LHS RATE MASTER (tbl_route_master /
         LHS_RATE, keyed on from branch + to city + vehicle type), which applyLhsRateSheet()
         labels "LHS Rate Master", and otherwise a PURCHASE CONTRACT from
         lgt_sp_ApplyLhsPurchaseContract. Both rate charge heads, so both land the same way: on
         the line that owns the head. Which table that line ends up in is decided by the charge
         templates, not by where the rate came from - see the advances section above.

         TBL_LHS_CHARGES.contractual_amount is not written by the save path, so contractByCode is
         the snapshot the approval screen reads back later. */
      const fromRateMaster =
        String(result.lhsAppliedContractInfo?.WhichGeoScope || '').trim().toUpperCase() === 'LHS RATE MASTER';

      this.contractByCode = {};

      for (const contractCharge of applied) {
        const code = String(contractCharge.ChargeCode || '').toUpperCase();
        const headId = String(contractCharge.ChargeHead?.Code ?? '');
        const rate = Number(contractCharge.AmountRate || 0);
        this.contractByCode[code] = rate;

        const charge = (this.entity.lhsCharges || [])
          .find((x: any) => String(x.ChargeCode || '').toUpperCase() === code);
        if (charge) {
          charge.Amount = rate;
          charge.ContractualAmount = rate;
          charge.AppliedChargeScopeRowId = contractCharge.ChargeScopeRowId;
          continue;
        }

        /* No charge row owns this head, so it is an advance-only head: fill its own line. */
        const advanceRow = this.advanceEntryRows
          .find((x: any) => String(x.ChargeHead?.Code ?? '') === headId);
        if (advanceRow) {
          advanceRow.Amount = rate;
          advanceRow.ChargeCode = code;
        }
      }

      this.contractApplied = true;
      head.AppliedContractCount = Number(head.AppliedContractCount || 0) + 1;
      this.recalculate();

      await this.apiMessages.show(response, 'LHS Approval', fromRateMaster
        ? `LHS rate applied to ${applied.length} charge head(s); they save as advance.`
        : `Contract applied to ${applied.length} charge head(s).`);
    });
  }

  private buildContractJson(): string {
    return JSON.stringify(Object.keys(this.contractByCode).map(code => ({
      ChargeCode: code,
      ContractualAmount: this.contractByCode[code],
    })));
  }

  /* ------------------------------------------------------------------ submit */

  private validate(): string {
    const head = this.entity?.lhsHead;

    if (!head?.VehicleRtoNo?.Text) return 'Vehicle number is required.';

    if (this.payOnAccountOnly) return '';

    if (!this.gcNo.trim()) return 'GC number is required.';
    /* The destination comes straight off the LR, so a GC saved without one would otherwise
       produce an LHS with no destination at all. */
    if (!this.toCity.trim()) return 'This GC has no destination city. Set it on the LR before raising the LHS.';
    if (!String(head.DriverCellNo || '').match(/^\d{10}$/)) return 'Enter a valid 10 digit mobile number.';
    if (Number(head.AppliedContractCount || 0) < 1) return 'Apply the purchase contract before saving.';

    return '';
  }

  async submit(): Promise<void> {
    const validationMsg = this.validate();
    if (validationMsg) { await this.message(validationMsg); return; }

    this.recalculate();
    this.saving = true;

    const head = this.entity.lhsHead;
    /* The advance heads leave as TBL_LHS_ADVANCE rows, carrying whatever is in the grid. */
    const request = {
      EntityJson: JSON.stringify(this.buildEntityForSave()),
      ContractJson: this.buildContractJson(),
      PayOnAccountOnly: this.payOnAccountOnly,
      GcNo: this.gcNo.trim(),
      GcLrHeadRowId: Number(this.entity?.gdmDetails?.[0]?.LrHeadRowId?.Code ?? -1),
      VehicleNo: head?.VehicleRtoNo?.Text || '',
      VehicleRowId: Number(head?.VehicleRtoNo?.Code ?? -1),
      ToCity: this.toCity.trim(),
      ToCityRowId: Number(head?.DestinationCity?.Code ?? -1),
      MobileNo: String(head?.DriverCellNo || '').trim(),
      BillingParty: this.billingParty.trim(),
      Consignor: this.consignor.trim(),
      DriverName: String(head?.DriverName || '').trim(),
      DriverRowId: Number(head?.Driver?.Code ?? -1),
    };

    this.api.getPostApiResponse(this.componentId, 'submitLhsApproval', {
      LhsApprovalRequest: JSON.stringify(request),
    }, true, async (response: any) => {
      this.saving = false;
      const shown = await this.apiMessages.show(response, 'LHS Approval', 'Request saved.');
      if (shown.type === 'Success') { this.goToList(); }
    });
  }

  /* ------------------------------------------------------------------ decide */

  async approve(): Promise<void> {
    this.recalculate();
    await this.decide('APPROVED');
  }

  async reject(): Promise<void> {
    if (!this.rejectionReason.trim()) {
      await this.message('Enter a rejection reason.');
      return;
    }
    await this.decide('REJECTED');
  }

  private async decide(decision: 'APPROVED' | 'REJECTED'): Promise<void> {
    this.saving = true;

    const payload = {
      ApprovalRowId: this.approvalRowId,
      Decision: decision,
      Reason: this.rejectionReason.trim(),
      EntityJson: JSON.stringify(this.buildEntityForSave()),
    };

    this.api.getPostApiResponse(this.componentId, 'decideLhsApproval', {
      LhsApprovalDecision: JSON.stringify(payload),
    }, true, async (response: any) => {
      this.saving = false;
      const shown = await this.apiMessages.show(response, 'LHS Approval', 'Decision saved.');
      if (shown.type === 'Success') { this.goToList(); }
    });
  }

  private goToList(): void {
    this.router.navigate(['/domain/lhs-approval-list']);
  }

  /* Checks this screen makes itself are validations too - same presenter, so
     they look exactly like the ones the server sends back. */
  private async message(text: string): Promise<void> {
    await this.apiMessages.showText('Validation', text, 'LHS Approval');
  }
}
