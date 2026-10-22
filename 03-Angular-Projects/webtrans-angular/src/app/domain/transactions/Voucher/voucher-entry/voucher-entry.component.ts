import { ChangeDetectorRef, Component, ElementRef, HostListener, NgZone, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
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
import { event } from 'jquery';
import { HttpClient } from '@angular/common/http';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { catchError, debounceTime, distinctUntilChanged, map, Observable, of, startWith, switchMap } from 'rxjs';
import { FormControl } from '@angular/forms';
import { MatDialog } from '@angular/material/dialog';
import { VoucherPopupComponent } from 'src/app/Components/Print/VoucherPrint/voucher-popup/voucher-popup.component';
let sGbComponentId = 'LGT_VOUCHER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbGdmEnableDisableDataMatrix: any = {};
let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
@Component({
  selector: 'app-voucher-entry',
  templateUrl: './voucher-entry.component.html',
  styleUrls: ['./voucher-entry.component.css']
})
export class VoucherEntryComponent implements OnInit {

  constructor(
     private dialog: MatDialog,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
    , private cdr: ChangeDetectorRef, private zone: NgZone
  ) { }

  @ViewChildren('ToBranch,FromBranch,Ledger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();


    this.onAddVoucherDetail(event);

  }

  aReportingBranches: ObjectReference[] = [];


  lIsGcAddingWithScanner: boolean = false;
  sScannedGcNo: string = '';

  DetailEmptyRecord: any;
  sDetailEmpty: string;
  RsDetailEmpty: string;
  RDetailEmptyRecord: any;
  editRefIndex: number | null = null;
  isEditingReference: boolean = false;
  refEditIndex: number | null = null;
  refParentIndex: number | null = null; // voucher detail index

  sFilterGcBy: string = "";
  sSearchGcInGdmTable: string = "";
  oGdmDataEntity: any = {};
  oGdmDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oRouteDetail: any = {};
  oDataEntity: any = {};
  myControl = new FormControl('');
   filteredOptions!: Observable<any[]>;
   LedgerList: any[] = [];
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId']

      sGbLegacySessionId = params['LegacySessionId'];
    });
     // oGbThis.getVoucherEntryPageData();

 this.searchReference("").subscribe(data => {
       this.AgainstRefList = data;      // also store locally
     });
     oGbThis.getVoucherEntryPageData();
 
     this.searchReference("").subscribe(data => {
       this.AgainstRefList = data;
     });
   
     this.filteredOptions = this.myControl.valueChanges.pipe(
       startWith(""),
       debounceTime(300),
       switchMap(value => this.searchReference(value || "")),
     );
   }
    private _filter(value: string): any[] {
     const filterValue = value.toLowerCase();
     return this.LedgerList.filter(option =>
       option.referenceid.toLowerCase().includes(filterValue)
     );
   }

   openVoucherPrint(id: string): void {

    if (!id) return;

    this.dialog.open(VoucherPopupComponent, {
          width: '850px',
          maxHeight: '90vh',
      data: { ID: id },
      panelClass: 'custom-dialog-container'
    });

  }
  
   searchReference(searchText: string): Observable<any[]> {

    if (searchText !== "" && searchText.length < 2) return of([]);
  
    const oInputParms = {
      sVoucherType: 123,
      SearchText: searchText
    };
  
    const oDataInPackets = {
      ProcedureName: "lgt_sp_selectledgers",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "true"
    };
  
    return new Observable<any[]>(observer => {
      this.oRestApiService.getPostApiResponse(
        'LGT_TOOLS',
        'executesp',
        oDataInPackets,
        true,
        (oApiResponse: any) => {
  
          const rows = oApiResponse?.oDataOutPackets?.Result1 || [];
  
          // const finalData = rows.map((r: any) => ({
          //   code: r.Code,
          //   text: r.Text,
          //   groupName: r.GroupName,
          //   billWiseBalance: r.BillWiseBalance
          // }));
          const finalData = rows.map((r: any) => ({
            Code: r.Code,
            Text: r.Text,
            GroupName: r.GroupName,
            BillWiseBalance: r.BillWiseBalance
          }));
  
          this.LedgerList = finalData;
          observer.next(finalData);
          observer.complete();
        }
      );
    });
  }
  loadInitialLedger(rowIndex: number) {
    // If already loaded, do NOT load again
    if (this.oDataEntity.voucherDetail[rowIndex].filteredLedgerList?.length > 0) 
      return;
  
    // Load initial list with empty search
    this.searchReference("").subscribe(list => {
      this.oDataEntity.voucherDetail[rowIndex].filteredLedgerList = list;
    });
  }
  
  onLedgerSelected(event: any) {
    const selectedText = event.option.value;
    const selectedLedger = this.LedgerList.find(x => x.text === selectedText);
  
    if (selectedLedger) {
      this.DetailEmptyRecord.Ledger.Text = selectedLedger.text;
      this.DetailEmptyRecord.Ledger.Code = selectedLedger.code;
    }
  }
  addNextVoucherRow() {

    const newDetail = JSON.parse(this.sDetailEmpty);
    newDetail.RowId = UtilityService.getRandomRowId();
  
    // Default AmountType same as first row
    const first = this.oDataEntity.voucherDetail[0].AmountType;
    newDetail.AmountType.Code = first.Code;
    newDetail.AmountType.Text = first.Text;
  
    this.setDebitCreditUI(first.Text);
  
    // Add row
    this.oDataEntity.voucherDetail.push(newDetail);
  
    // Bind for form
    this.DetailEmptyRecord = newDetail;
  
    // Enable amount type from 2nd row
    this.isAmountTypeDisabled = false;
  
    // Reset Ledger input
    this.myControl.setValue('');
  }
  onReferenceTab(vd) {
    vd.showReferences = false;
    this.addNextVoucherRow();
  }
  setDebitCreditUI(typeText: string) {
    const t = typeText.toLowerCase();
  
    if (t === "credit") {
      this.isCredit = true;
      this.isDebit = false;
    } else {
      this.isCredit = false;
      this.isDebit = true;
    }
  }
    
  
  toggleReferences(detail: any, index: number) {
    detail.showReferences = !detail.showReferences;
  
    // prepare RDetailEmptyRecord no matter what
    this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    this.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  
    // ensure UniqueId attached to detail
    this.ensureDetailUniqueId(detail);
  
    if (detail.showReferences) {
      // set current context
      this.currentDetailUniqueId = detail.UniqueId;
      this.currentDetailIndex = index;
  
      // default amount type = detail's amount type
      this.RDetailEmptyRecord.AmtType2AppElm = {
        Code: detail.AmountType?.Code,
        Text: detail.AmountType?.Text
      };
      this.RDetailEmptyRecord.UniqueId = detail.UniqueId;
  
      // auto-fill remaining
      this.RDetailEmptyRecord.TotalReceivedAmount = this.remainingForDetail(detail);
  
      // if billwise -> call API to fetch AgainstRefList for this ledger and auto-create entries
      if (detail.Ledger?.IsBillWise == 1) {
        const ledgerCode = detail.Ledger?.Code || -1;
        this.getAgainstReferenceList(ledgerCode); // populates this.AgainstRefList
  
        // after the API returns (it's async) — autoCreate will be triggered there.
        // so attach a callback / small delay or better: call autoCreate in API callback.
        // I'll show the pattern: in getAgainstReferenceList callback we call autoCreateReferencesForDetail(detail).
        // (See getAgainstReferenceList below)
      } else {
        // not billwise: just prepare RDetailEmptyRecord (no auto-refs)
        detail.references = detail.references || [];
      }
    } else {
      // closed -> clean context
      this.currentDetailUniqueId = null;
      this.currentDetailIndex = null;
      this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    }
  }
  
  /* -------------------------
    autoCreateReferencesForDetail(detail)
    - uses this.AgainstRefList (populated from SP) and creates reference entries
    - it will push references into detail.references and into master voucherRefrence list
    - stops when detail remaining is 0 or list exhausted
     ------------------------- */
  autoCreateReferencesForDetail(detail: any) {
    if (!detail || !this.AgainstRefList || this.AgainstRefList.length === 0) return;
  
    detail.references = detail.references || [];
  
    let remaining = this.remainingForDetail(detail);
    if (remaining <= 0) return;
  
    for (const refRow of this.AgainstRefList) {
      if (remaining <= 0) break;
  
      // skip references already added (by referenceid)
      const exists = (detail.references || []).some((r: any) => r.ReferenceId === refRow.referenceid);
      if (exists) continue;
  
      const toTake = Math.min(remaining, Number(refRow.OUSTANDINGAMT || 0));
      if (toTake <= 0) continue;
  
      const newRef: any = {
        RowId: UtilityService.getRandomRowId(),
        UniqueId: detail.UniqueId,
        ReferenceId: refRow.referenceid,
        RefType2AppElm: { Code: refRow.ref_type2app_elm || "-1", Text: refRow.ref_type_text || "AgainstReference" },
        AmtType2AppElm: { Code: refRow.amt_type2app_elm || detail.AmountType?.Code, Text: refRow.amt_type_text || detail.AmountType?.Text },
        TotalReceivedAmount: toTake
      };
  
      detail.references.push(newRef);
  
      this.oDataEntity.voucherRefrence = this.oDataEntity.voucherRefrence || [];
      this.oDataEntity.voucherRefrence.push(JSON.parse(JSON.stringify(newRef)));
  
      remaining = Number(remaining) - Number(toTake);
    }
  
    // if fulfilled, mark completed
    if (this.remainingForDetail(detail) === 0) {
      detail.RefStatus = "Completed";
    }
  }
  

 
  private sumExceptEditing(detail: any): number {
    const refs = detail.references || [];
    return refs.reduce((sum: number, r: any, idx: number) => {
      if (idx === this.refEditIndex) return sum;  // skip editing ref  
      return sum + Number(r.TotalReceivedAmount || 0);
    }, 0);
  }
  
  // --------------- on input in reference amount (optional immediate check) -------------
  onRefAmountInput(detail: any) {
    const remaining = this.remainingForDetail(detail);
    // if user typed > remaining, trim it (optional UX) or just keep
    if (Number(this.RDetailEmptyRecord.TotalReceivedAmount) > remaining) {
      // clamp value to remaining
      this.RDetailEmptyRecord.TotalReceivedAmount = remaining;
    }
  }

  onAddReferenceForDetailwork(detail: any, detailIndex: number) {
    const ref = this.RDetailEmptyRecord;

    // validations
    if (!ref.RefType2AppElm?.Code || ref.RefType2AppElm.Code === "-1") {
      ManageMsgPanel.showScreenMessage("error", "Please select Reference Type.", this);
      return;
    }
    if (!ref.ReferenceId || String(ref.ReferenceId).trim() === "") {
      ManageMsgPanel.showScreenMessage("error", "Please enter Reference Name/No.", this);
      return;
    }
    if (!ref.TotalReceivedAmount || Number(ref.TotalReceivedAmount) <= 0) {
      ManageMsgPanel.showScreenMessage("error", "Please enter valid Amount.", this);
      return;
    }

    // compute existing and remaining
    const existing = (detail.references || []).reduce((s: number, x: any) => s + Number(x.TotalReceivedAmount || 0), 0);
    const pending = Number(detail.Amount || 0) - existing;

    if (Number(ref.TotalReceivedAmount) > pending) {
      ManageMsgPanel.showScreenMessage("error", `Reference amount exceeds remaining: ${pending}.`, this);
      return;
    }

    // set UniqueId and AmountType from detail
    ref.UniqueId = detail.UniqueId;
    ref.AmtType2AppElm = { Code: detail.AmountType?.Code, Text: detail.AmountType?.Text };

    // push into BOTH local detail.references and master voucherRefrence collection
    detail.references = detail.references || [];
    detail.references.push({ ...ref });

    this.oDataEntity.voucherRefrence = this.oDataEntity.voucherRefrence || [];
    this.oDataEntity.voucherRefrence.push({ ...ref });

    // reset RDetailEmptyRecord but keep UniqueId so next add defaults to remaining
    this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    this.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.RDetailEmptyRecord.UniqueId = detail.UniqueId;
    this.RDetailEmptyRecord.AmtType2AppElm = { Code: detail.AmountType?.Code, Text: detail.AmountType?.Text };
    this.RDetailEmptyRecord.TotalReceivedAmount = this.remainingForDetail(detail);
    this.isAmountTypeDisabled = false;

    ManageMsgPanel.showScreenMessage("success", "Reference added.", this);

    // If completed (no remaining) you may auto-collapse or keep open; we keep open but block adding next detail via checkIfReferenceRequired
    if (this.remainingForDetail(detail) === 0) {
      detail.RefStatus = "Completed";
    }
  }
  onAddReferenceForDetail(detail: any, detailIndex: number): void {

    // ------------------ EDIT MODE ------------------
    if (this.refEditIndex !== undefined && this.refEditIndex !== null) {
  
      const updated = JSON.parse(JSON.stringify(this.RDetailEmptyRecord));
  
      detail.references[this.refEditIndex] = updated;
  
      // update also main voucherRefrence list
      const masterIndex = this.oDataEntity.voucherRefrence.findIndex(
        (x: any) => x.RowId === updated.RowId
      );
      if (masterIndex >= 0) {
        this.oDataEntity.voucherRefrence[masterIndex] = updated;
      }
  
      ManageMsgPanel.showScreenMessage("success", "Reference updated successfully.", this);
  
      // clear edit mode
      this.refEditIndex = null;
     // this.isRefAmountTypeDisabled = false;
  
      // reset
      this.resetReference(detail);
      return;
    }
  
    // ------------------ ADD MODE ------------------
    const ref = this.RDetailEmptyRecord;
  
    // validations
    if (!ref.RefType2AppElm?.Code || ref.RefType2AppElm.Code === "-1") {
      ManageMsgPanel.showScreenMessage("error", "Please select Reference Type.", this);
      return;
    }
  
    if (!ref.ReferenceId || String(ref.ReferenceId).trim() === "") {
      ManageMsgPanel.showScreenMessage("error", "Please enter Reference Name/No.", this);
      return;
    }
  
    if (!ref.TotalReceivedAmount || Number(ref.TotalReceivedAmount) <= 0) {
      ManageMsgPanel.showScreenMessage("error", "Please enter valid Amount.", this);
      return;
    }
  
    // compute remaining
    const existing = (detail.references || [])
      .reduce((s: number, x: any) => s + Number(x.TotalReceivedAmount || 0), 0);
  
    const pending = Number(detail.Amount) - existing;
  
    if (Number(ref.TotalReceivedAmount) > pending) {
      ManageMsgPanel.showScreenMessage("error",
        `Reference amount exceeds remaining: ${pending}`, this);
      return;
    }
  
    // set UniqueId + Amount Type same as detail
    ref.UniqueId = detail.UniqueId;
    ref.AmtType2AppElm = {
      Code: detail.AmountType?.Code,
      Text: detail.AmountType?.Text
    };
  
    // ensure array
    detail.references = detail.references || [];
  
    // push in detail
    const newRef = JSON.parse(JSON.stringify(ref));
    detail.references.push(newRef);
  
    // push in master
    this.oDataEntity.voucherRefrence = this.oDataEntity.voucherRefrence || [];
    this.oDataEntity.voucherRefrence.push(JSON.parse(JSON.stringify(newRef)));
  
    ManageMsgPanel.showScreenMessage("success", "Reference added successfully.", this);
  
    // mark completed
    if (this.remainingForDetail(detail) === 0) {
      detail.RefStatus = "Completed";
    }
  
    // reset
    this.resetReference(detail);
  }
  
  onEditReference(detail: any, refIndex: number): void {

    const rec = detail.references[refIndex];
    if (!rec) return;
  
    // load record in editing model
    this.RDetailEmptyRecord = JSON.parse(JSON.stringify(rec));
  
    // disable Amount Type - user should not change it (same rule as voucher)
   // this.isRefAmountTypeDisabled = true;
  
    // for Against Ref → populate dropdown
    if (rec.RefType2AppElm?.Text?.toLowerCase() === "against reference") {
      this.isAgainstReference = true;
    } else {
      this.isAgainstReference = false;
    }
  
    this.refEditIndex = refIndex;
  
    ManageMsgPanel.showScreenMessage("info", "Reference loaded for editing.", this);
  }
  resetReference(detail: any) {
    this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    this.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  
    // keep same UniqueId so references link to same voucher detail
    this.RDetailEmptyRecord.UniqueId = detail.UniqueId;
  
    // amount type same as detail
    this.RDetailEmptyRecord.AmtType2AppElm = {
      Code: detail.AmountType?.Code,
      Text: detail.AmountType?.Text
    };
  
    // auto-fill remaining
    this.RDetailEmptyRecord.TotalReceivedAmount = this.remainingForDetail(detail);
  
    // reset flags
    this.isAgainstReference = false;
    //this.isRefAmountTypeDisabled = false;
  }
  
  cancelReferenceEdit(detail: any) {
    this.isEditingReference = false;
    this.editRefIndex = null;

    // Reset empty record
    this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    this.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.RDetailEmptyRecord.UniqueId = detail.UniqueId;
    this.RDetailEmptyRecord.AmtType2AppElm = {
      Code: detail.AmountType?.Code,
      Text: detail.AmountType?.Text
    };
    this.RDetailEmptyRecord.TotalReceivedAmount = this.remainingForDetail(detail);

    this.isAmountTypeDisabled = false;
  }

  editReference(detail: any, ref: any, refIndex: number) {
    this.editRefIndex = refIndex;

    // Copy selected ref into RDetailEmptyRecord
    this.RDetailEmptyRecord = { ...ref };

    // Disable amount type during editing
    this.isAmountTypeDisabled = true;

    // Mark editing mode
    this.isEditingReference = true;
  }

  rebindReferences() {
    if (!this.oDataEntity?.voucherDetail || !this.oDataEntity?.voucherRefrence) return;

    this.oDataEntity.voucherDetail.forEach(detail => {
      detail.references = this.oDataEntity.voucherRefrence
        .filter(r => r.UniqueId === detail.UniqueId);
    });
  }

  // --------------- remove reference ----------------
  removeReference(detail: any, refIndex: number) {
    const ref = detail.references[refIndex];
    if (!ref) return;

    // remove from detail.references
    detail.references.splice(refIndex, 1);

    // remove from master list (first match of UniqueId + RowId or ReferenceId)
    const masterIndex = this.oDataEntity.voucherRefrence.findIndex((r: any) =>
      r.UniqueId === ref.UniqueId && (r.RowId === ref.RowId || r.ReferenceId === ref.ReferenceId && Number(r.TotalReceivedAmount) === Number(ref.TotalReceivedAmount))
    );
    if (masterIndex >= 0) this.oDataEntity.voucherRefrence.splice(masterIndex, 1);

    ManageMsgPanel.showScreenMessage("success", "Reference removed.", this);
  }

  // --------------- remove voucher detail ----------------
  onRemoveVoucherDetail1(index: number) {
    const vd = this.oDataEntity.voucherDetail[index];
    if (!vd) return;

    // remove associated references from master list
    if (vd.UniqueId) {
      this.oDataEntity.voucherRefrence = (this.oDataEntity.voucherRefrence || []).filter((r: any) => r.UniqueId !== vd.UniqueId);
    }

    // remove from detail list
    this.oDataEntity.voucherDetail.splice(index, 1);
    ManageMsgPanel.showScreenMessage("success", "Voucher detail removed.", this);
  }

  // --------------- total getters (you provided earlier) -------------
  get totalDebit(): number {
    return this.oDataEntity.voucherDetail
      .filter((vd: any) => vd.DataState?.DBAction !== 3)
      .filter((vd: any) => vd.AmountType?.Text?.toLowerCase() === 'debit')
      .reduce((sum: number, vd: any) => sum + Number(vd.Amount || 0), 0);
  }

  get totalCredit(): number {
    return this.oDataEntity.voucherDetail
      .filter((vd: any) => vd.DataState?.DBAction !== 3)
      .filter((vd: any) => vd.AmountType?.Text?.toLowerCase() === 'credit')
      .reduce((sum: number, vd: any) => sum + Number(vd.Amount || 0), 0);
  }

  // --------------- check if reference required before adding next detail -------------
  checkIfReferenceRequired(): boolean {
    const detailList = this.oDataEntity.voucherDetail || [];
    const len = detailList.length;
    if (len === 0) return false;

    const lastIndex = len - 1;
    const lastDetail = detailList[lastIndex];

    // Index 0 is allowed without reference unless IsBillWise === "1" (you said index 0 can also have reference)
    // So we treat index 0 same as others: if IsBillWise == "1" it must have references sum equal amount.
    if (!lastDetail) return false;

    if (String(lastDetail.IsBillWise) !== "1") {
      // not billwise -> no block
      return false;
    }

    // fetch refs and total
    const refs = lastDetail.references || [];
    if (refs.length === 0) {
      return true; // block
    }

    const totalRefAmount = refs.reduce((s: number, r: any) => s + Number(r.TotalReceivedAmount || 0), 0);
    const detailAmount = Number(lastDetail.Amount || 0);

    if (totalRefAmount !== detailAmount) {
      return true; // block
    }

    return false; // allow next entry
  }

  // --------------- Add voucher detail (with blocking if last is billwise incomplete) -------------
  onAddVoucherDetailWo(event: any): void {
    // Block if last detail requires references
    if (this.checkIfReferenceRequired()) {
      ManageMsgPanel.showScreenMessage("error", "Reference(s) must be completed for the previous bill-wise entry before adding a new voucher detail.", this);
      return;
    }

    const record = this.DetailEmptyRecord;

    // Validations (same as your code)
    if (!record.AmountType || !record.AmountType.Code || record.AmountType.Code === "-1") {
      ManageMsgPanel.showScreenMessage("error", "Please select Amount Type.", this);
      return;
    }
    if (!record.Ledger || !record.Ledger.Text || record.Ledger.Text.trim() === "") {
      ManageMsgPanel.showScreenMessage("error", "Please select Ledger.", this);
      return;
    }
    if (!record.Amount || Number(record.Amount) <= 0) {
      ManageMsgPanel.showScreenMessage("error", "Please enter valid Amount.", this);
      return;
    }

    // ensure UniqueId for linking refs
    if (!record.UniqueId) record.UniqueId = UtilityService.getRandomRowId();

    // push new detail (clone)
    const newDetail = JSON.parse(JSON.stringify(record));
    newDetail.references = newDetail.references || [];
    newDetail.showReferences = false;
    this.oDataEntity.voucherDetail.push(newDetail);

    // reset entry
    // this.DetailEmptyRecord = JSON.parse(this.sDetailEmpty);
    // this.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.isAmountTypeDisabled = false;

    // ---------------------------
    // CALCULATE TOTALS
    // ---------------------------
    const totalCredit = oGbThis.oDataEntity.voucherDetail
      .filter(x => x.AmountType.Text.toLowerCase() === "credit")
      .reduce((sum, x) => sum + Number(x.Amount), 0);

    const totalDebit = oGbThis.oDataEntity.voucherDetail
      .filter(x => x.AmountType.Text.toLowerCase() === "debit")
      .reduce((sum, x) => sum + Number(x.Amount), 0);

    const pending = Math.abs(totalCredit - totalDebit);

    const nextShouldBeCredit = totalDebit > totalCredit;
    const nextShouldBeDebit = totalCredit > totalDebit;

    // --------------------------------------
    // RESET DETAIL ENTRY
    // --------------------------------------
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

    // -------------------------------
    // PART–3: DECIDE NEXT ENTRY LOGIC
    // -------------------------------

    if (pending === 0) {
      // ✔ Fully balanced → make blank entry
      this.isCredit = false;
      this.isDebit = false;

      oGbThis.DetailEmptyRecord.AmountType.Code = "-1";
      oGbThis.DetailEmptyRecord.AmountType.Text = "";
      oGbThis.DetailEmptyRecord.Amount = null;
    }
    else if (nextShouldBeDebit) {
      // ✔ Need Debit to balance
      const code = this.getCodeByText("debit");
      oGbThis.DetailEmptyRecord.AmountType.Code = code;
      oGbThis.DetailEmptyRecord.AmountType.Text = "Debit";
      oGbThis.DetailEmptyRecord.Amount = pending;

      this.isDebit = true;
      this.isCredit = false;
    }
    else if (nextShouldBeCredit) {
      // ✔ Need Credit to balance
      const code = this.getCodeByText("credit");
      oGbThis.DetailEmptyRecord.AmountType.Code = code;
      oGbThis.DetailEmptyRecord.AmountType.Text = "Credit";
      oGbThis.DetailEmptyRecord.Amount = pending;

      this.isCredit = true;
      this.isDebit = false;
    }
    $("input[name='Ledger_input']").val('');
    $("input[name='Ledger_input']").parent().find(".k-clear-value").addClass('k-hidden');

    ManageMsgPanel.showScreenMessage("success", "Voucher detail added successfully.", this);
  }

  editIndex: number | null = null;

  onAddVoucherDetail(event: any): void {

    // If editing existing record
    if (this.editIndex !== undefined && this.editIndex !== null) {

      const updated = JSON.parse(JSON.stringify(this.DetailEmptyRecord));

      // Update record in array
      oGbThis.oDataEntity.voucherDetail[this.editIndex] = updated;

      ManageMsgPanel.showScreenMessage("success", "Voucher detail updated successfully.", this);

      // Clear edit mode
      this.editIndex = null;
      this.isAmountTypeDisabled = false;

      // Reset fields
      this.DetailEmptyRecord = JSON.parse(this.sDetailEmpty);
      this.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      $("input[name='Ledger_input']").val('');
      $("input[name='Ledger_input']").parent().find(".k-clear-value").addClass('k-hidden');
      return;

    }

    // -------------- ADD MODE --------------
    // Block if last detail requires references
    if (this.checkIfReferenceRequired()) {
      ManageMsgPanel.showScreenMessage("error",
        "Reference(s) must be completed for the previous bill-wise entry before adding a new voucher detail.", this);
      return;
    }

    const record = this.DetailEmptyRecord;

    // Validations
    if (!record.AmountType || !record.AmountType.Code || record.AmountType.Code === "-1") {
      ManageMsgPanel.showScreenMessage("error", "Please select Amount Type.", this);
      return;
    }
    if (!record.Ledger || !record.Ledger.Text || record.Ledger.Text.trim() === "") {
      ManageMsgPanel.showScreenMessage("error", "Please select Ledger.", this);
      return;
    }
    if (!record.Amount || Number(record.Amount) <= 0) {
      ManageMsgPanel.showScreenMessage("error", "Please enter valid Amount.", this);
      return;
    }

    if (!record.UniqueId) record.UniqueId = UtilityService.getRandomRowId();

    const newDetail = JSON.parse(JSON.stringify(record));
    newDetail.references = newDetail.references || [];
    newDetail.showReferences = false;

    this.oDataEntity.voucherDetail.push(newDetail);
    this.isAmountTypeDisabled = false;

    // 🧮 Recalculate totals
    const totalCredit = this.oDataEntity.voucherDetail
      .filter(x => x.AmountType.Text.toLowerCase() === "credit")
      .reduce((sum, x) => sum + Number(x.Amount), 0);

    const totalDebit = this.oDataEntity.voucherDetail
      .filter(x => x.AmountType.Text.toLowerCase() === "debit")
      .reduce((sum, x) => sum + Number(x.Amount), 0);

    const pending = Math.abs(totalCredit - totalDebit);

    const nextShouldBeCredit = totalDebit > totalCredit;
    const nextShouldBeDebit = totalCredit > totalDebit;

    // Reset entry
    this.DetailEmptyRecord = JSON.parse(this.sDetailEmpty);
    this.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

    // Auto balance logic
    if (pending === 0) {
      this.isCredit = false;
      this.isDebit = false;
      this.DetailEmptyRecord.AmountType.Code = "-1";
      this.DetailEmptyRecord.AmountType.Text = "";
      this.DetailEmptyRecord.Amount = null;
    }
    else if (nextShouldBeDebit) {
      const code = this.getCodeByText("debit");
      this.DetailEmptyRecord.AmountType.Code = code;
      this.DetailEmptyRecord.AmountType.Text = "Debit";
      this.DetailEmptyRecord.Amount = pending;
      this.isDebit = true;
      this.isCredit = false;
    }
    else if (nextShouldBeCredit) {
      const code = this.getCodeByText("credit");
      this.DetailEmptyRecord.AmountType.Code = code;
      this.DetailEmptyRecord.AmountType.Text = "Credit";
      this.DetailEmptyRecord.Amount = pending;
      this.isCredit = true;
      this.isDebit = false;
    }

    $("input[name='Ledger_input']").val('');
    $("input[name='Ledger_input']").parent().find(".k-clear-value").addClass('k-hidden');

    ManageMsgPanel.showScreenMessage("success", "Voucher detail added successfully.", this);
  }

  onEditVoucherDetail(index: number): void {
    const recordToEdit = this.oDataEntity.voucherDetail[index];
    if (!recordToEdit) return;

    // Load record into edit object
    this.DetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));

    // If first record → disable amount type
    this.isAmountTypeDisabled = (index === 0);
    const amtType = this.DetailEmptyRecord.AmountType?.Text?.toLowerCase();

    if (amtType === 'credit') {
      this.isCredit = true;
      this.isDebit = false;
    }
    else if (amtType === 'debit') {
      this.isCredit = false;
      this.isDebit = true;
    }
    // Save index for update
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.DetailEmptyRecord, 'Ledger', 'Ledger');

    this.editIndex = index;

    ManageMsgPanel.showScreenMessage("info", "Record loaded for editing.", this);
  }

  // --------------- helper: get total reference amount for current detail -------------
  getTotalReferenceAmountForCurrentDetail(): number {
    return (this.oDataEntity.voucherRefrence || [])
      .filter((x: any) => x.UniqueId === this.currentDetailUniqueId)
      .reduce((s: number, x: any) => s + Number(x.TotalReceivedAmount || 0), 0);
  }

  // --------------- remove master reference by index ----------------
  onRemoveVoucherRefrence(index: number) {
    const r = this.oDataEntity.voucherRefrence[index];
    if (!r) return;
    // remove from master
    this.oDataEntity.voucherRefrence.splice(index, 1);
    // remove from linked detail.references as well
    const detail = this.oDataEntity.voucherDetail.find((d: any) => d.UniqueId === r.UniqueId);
    if (detail?.references) {
      const idx = detail.references.findIndex((rr: any) => rr.ReferenceId === r.ReferenceId && Number(rr.TotalReceivedAmount) === Number(r.TotalReceivedAmount));
      if (idx >= 0) detail.references.splice(idx, 1);
    }
    ManageMsgPanel.showScreenMessage("success", "Reference removed.", this);
  }

  //new implementation end
  onRemoveVoucherDetailwork(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.voucherDetail)


  }
  onRemoveVoucherDetail(index: number): void {

    // 1️⃣ get voucherDetail record
    const detail = oGbThis.oDataEntity.voucherDetail[index];
    if (!detail) return;
  
    const detailUniqueId = detail.UniqueId;  // or detail.RowId (use whichever is used in your mapping)
  
    // 2️⃣ find all references linked to this detail
    const allRefs = oGbThis.oDataEntity.voucherRefrence;
  
    // We must delete all references whose ParentUniqueId / UniqueId matches
    const refIndexesToDelete: number[] = [];
    allRefs.forEach((ref: any, idx: number) => {
      if (ref.UniqueId === detailUniqueId || ref.ParentUniqueId === detailUniqueId) {
        refIndexesToDelete.push(idx);
      }
    });
  
    // 3️⃣ delete references from bottom-to-top (to avoid index shift)
    for (let i = refIndexesToDelete.length - 1; i >= 0; i--) {
      const refIndex = refIndexesToDelete[i];
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(refIndex, oGbThis.oDataEntity.voucherRefrence);
    }
  
    // 4️⃣ delete the voucher detail
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.voucherDetail);
  }
  
  onRemoveVoucherRefrence1(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.voucherRefrence)


  }
 
  currentDetailUniqueId: number | null = null;   // which voucher detail row is selected
  currentDetailIndex: number | null = null;      // index of voucher detail row
  isReferencePanelOpen: boolean = false;

  openReferencePanel(detailRow: any, index: number) {

    if (!detailRow.UniqueId) {
      detailRow.UniqueId = UtilityService.getRandomRowId();
    }

    this.currentDetailUniqueId = detailRow.UniqueId;
    this.currentDetailIndex = index;

    // Load fresh empty reference
    this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    this.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.RDetailEmptyRecord.UniqueId = detailRow.UniqueId;

    // Set Reference Amount & Type Automatically
    this.RDetailEmptyRecord.TotalReceivedAmount = detailRow.Amount;
    this.RDetailEmptyRecord.AmtType2AppElm = {
      Code: detailRow.AmountType.Code,
      Text: detailRow.AmountType.Text
    };

    this.isReferencePanelOpen = true;
  }
  checkIfReferenceRequired1(): boolean {

    const detailList = this.oDataEntity.voucherDetail;

    if (detailList.length === 0) return false;

    const lastIndex = detailList.length - 1;
    const lastDetail = detailList[lastIndex];

    // 1️⃣ IGNORE INDEX 0 → never billwise reference
    if (lastIndex === 0) {
      return false;
    }

    // 2️⃣ If not billwise → no reference validation
    if (lastDetail.IsBillWise !== "1") {
      return false;
    }

    // 3️⃣ Fetch references for this detail row
    const refs = this.oDataEntity.voucherRefrence.filter(r => r.UniqueId === lastDetail.UniqueId);

    // 4️⃣ If billwise and NO references added → BLOCK
    if (refs.length === 0) {
      return true;  // ❌ BLOCK
    }

    // 5️⃣ Calculate total of reference amounts
    const totalRefAmount = refs.reduce((sum, r) => sum + Number(r.TotalReceivedAmount || 0), 0);

    const detailAmount = Number(lastDetail.Amount);

    // 6️⃣ Reference sum must match detail amount
    if (totalRefAmount !== detailAmount) {
      return true;  // ❌ BLOCK
    }

    // 7️⃣ Passed all billwise checks
    return false;  // ✔ Allow Next Entry
  }

  onAddReference() {

    const ref = this.RDetailEmptyRecord;

    // Basic validations (already done)
    if (!ref.RefType2AppElm?.Code || ref.RefType2AppElm.Code === "-1") {
      ManageMsgPanel.showScreenMessage("error", "Please select Reference Type.", this);
      return;
    }

    if (!ref.TotalReceivedAmount || ref.TotalReceivedAmount <= 0) {
      ManageMsgPanel.showScreenMessage("error", "Please enter valid Amount.", this);
      return;
    }

    if (!ref.ReferenceId) {
      ManageMsgPanel.showScreenMessage("error", "Please enter Name.", this);
      return;
    }

    // 🔥 Step 1: Get voucher total amount
    const voucherAmount = this.oDataEntity.voucherDetail[this.currentDetailIndex].Amount;

    // 🔥 Step 2: Get already added references total
    const existingTotal = this.getTotalReferenceAmountForCurrentDetail();

    // 🔥 Step 3: Validate new reference should NOT exceed remaining amount
    const remainingAmount = voucherAmount - existingTotal;

    if (ref.TotalReceivedAmount > remainingAmount) {
      ManageMsgPanel.showScreenMessage(
        "error",
        `Reference amount cannot exceed remaining amount: ${remainingAmount}.`,
        this
      );
      return;
    }

    // Attach reference to selected detail row
    ref.UniqueId = this.currentDetailUniqueId;

    this.oDataEntity.voucherRefrence.push({ ...ref });

    ManageMsgPanel.showScreenMessage("success", "Reference added.", this);

    // RESET
    this.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);
    this.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.RDetailEmptyRecord.UniqueId = this.currentDetailUniqueId;

    this.isReferencePanelOpen = false;
  }

  getTotalReferenceAmountForCurrentDetail1() {
    return this.oDataEntity.voucherRefrence
      .filter(x => x.UniqueId === this.currentDetailUniqueId)
      .reduce((sum, x) => sum + (Number(x.TotalReceivedAmount) || 0), 0);
  }


  onAddVoucherDetail1(event: any): void {

    // BLOCK NEXT ENTRY IF REFERENCE REQUIRED
    if (this.checkIfReferenceRequired()) {
      ManageMsgPanel.showScreenMessage(
        "error",
        "Reference is required for this bill-wise entry before adding next row.",
        this
      );
      return;
    }

    const record = this.DetailEmptyRecord;
    let msg = "";

    // VALIDATIONS
    if (!record.AmountType?.Code || record.AmountType.Code === "-1") {
      msg = "Please select Amount Type.";
      ManageMsgPanel.showScreenMessage("error", msg, this);
      return;
    }

    if (!record.Ledger?.Text) {
      msg = "Please select Ledger.";
      ManageMsgPanel.showScreenMessage("error", msg, this);
      return;
    }

    if (!record.Amount || record.Amount <= 0) {
      msg = "Please enter valid Amount.";
      ManageMsgPanel.showScreenMessage("error", msg, this);
      return;
    }

    // Assign Unique Id
    if (!record.UniqueId) record.UniqueId = UtilityService.getRandomRowId();

    // ADD ENTRY
    this.oDataEntity.voucherDetail.push({ ...record });
    this.isAmountTypeDisabled = false;

    // ---------------------------
    // CALCULATE TOTALS
    // ---------------------------
    const totalCredit = oGbThis.oDataEntity.voucherDetail
      .filter(x => x.AmountType.Text.toLowerCase() === "credit")
      .reduce((sum, x) => sum + Number(x.Amount), 0);

    const totalDebit = oGbThis.oDataEntity.voucherDetail
      .filter(x => x.AmountType.Text.toLowerCase() === "debit")
      .reduce((sum, x) => sum + Number(x.Amount), 0);

    const pending = Math.abs(totalCredit - totalDebit);

    const nextShouldBeCredit = totalDebit > totalCredit;
    const nextShouldBeDebit = totalCredit > totalDebit;

    // --------------------------------------
    // RESET DETAIL ENTRY
    // --------------------------------------
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

    // -------------------------------
    // PART–3: DECIDE NEXT ENTRY LOGIC
    // -------------------------------

    if (pending === 0) {
      // ✔ Fully balanced → make blank entry
      this.isCredit = false;
      this.isDebit = false;

      oGbThis.DetailEmptyRecord.AmountType.Code = "-1";
      oGbThis.DetailEmptyRecord.AmountType.Text = "";
      oGbThis.DetailEmptyRecord.Amount = null;
    }
    else if (nextShouldBeDebit) {
      // ✔ Need Debit to balance
      const code = this.getCodeByText("debit");
      oGbThis.DetailEmptyRecord.AmountType.Code = code;
      oGbThis.DetailEmptyRecord.AmountType.Text = "Debit";
      oGbThis.DetailEmptyRecord.Amount = pending;

      this.isDebit = true;
      this.isCredit = false;
    }
    else if (nextShouldBeCredit) {
      // ✔ Need Credit to balance
      const code = this.getCodeByText("credit");
      oGbThis.DetailEmptyRecord.AmountType.Code = code;
      oGbThis.DetailEmptyRecord.AmountType.Text = "Credit";
      oGbThis.DetailEmptyRecord.Amount = pending;

      this.isCredit = true;
      this.isDebit = false;
    }

    // Clear Ledger input
    $("input[name='Ledger_input']").val('');
    $("input[name='Ledger_input']").parent().find(".k-clear-value").addClass('k-hidden');

    msg = "Voucher detail added successfully.";
    ManageMsgPanel.showScreenMessage('success', msg, oGbThis);
  }
  isAmountTypeDisabled = false;
  onMainVoucherTypeChangewrk() {
    const vtCode = this.oDataEntity.voucherMaster.VoucherType.Code;
    oGbThis.oDataEntity.voucherDetail = [];
    if (!vtCode) return;

    // List of types that should set Debit
    const debitTypes = ["receipt", "debit note", "journal", "sales", "debit"];

    const vtText = this.oAppDataLists.VOUVHER_TYPE
      .find(x => x.Code === vtCode)?.Text?.toLowerCase();

    let setDebit = debitTypes.includes(vtText);

    if (this.oDataEntity.voucherDetail.length === 0) {
      // Disable AmountType when no detail record exists
      this.isAmountTypeDisabled = true;

      // Auto-set AmountType
      const autoType = setDebit ? "Debit" : "Credit";

      const option = this.oAppDataLists.VOUVHER_TYPE_Account
        .find(x => x.Text.toLowerCase() === autoType.toLowerCase());

      if (option) {
        oGbThis.DetailEmptyRecord.AmountType.Code = option.Code;
        oGbThis.DetailEmptyRecord.AmountType.Text = option.Text;
      }
    } else {
      // If details already exist, enable AmountType
      this.isAmountTypeDisabled = false;
    }
    let txt1 = this.DetailEmptyRecord.AmountType.Text?.toLowerCase() ?? "";
    if (txt1 === 'credit') {
      this.isCredit = true;
      this.isDebit = false;
      this.DetailEmptyRecord.Amount = 0;  // Set debit = 0 (single amount field logic)
    }
    else if (txt1 === 'debit') {
      this.isCredit = false;
      this.isDebit = true;
      this.DetailEmptyRecord.Amount = 0;  // Set credit = 0
    }
  }
  onMainVoucherTypeChange() {

    const vtCode = this.oDataEntity.voucherMaster.VoucherType.Code;
    if (!vtCode) return;
  
    // Clear old rows
    this.oDataEntity.voucherDetail = [];
  
    // Determine debit / credit default
    const debitTypes = ["receipt", "debit note", "journal", "sales", "debit"];
  
    const vtText = this.oAppDataLists.VOUVHER_TYPE
      .find(x => x.Code === vtCode)?.Text?.toLowerCase();
  
    const autoType = debitTypes.includes(vtText) ? "Debit" : "Credit";
  
    // Find amount type option
    const typeOption = this.oAppDataLists.VOUVHER_TYPE_Account
      .find(x => x.Text.toLowerCase() === autoType.toLowerCase());
  
    // Create FIRST RECORD automatically
    const newDetail = JSON.parse(this.sDetailEmpty);
  
    newDetail.AmountType.Code = typeOption.Code;
    newDetail.AmountType.Text = typeOption.Text;
    newDetail.RowId = UtilityService.getRandomRowId();
    newDetail.UniqueId = UtilityService.getRandomRowId();
  
    // Add one record
    this.oDataEntity.voucherDetail.push(newDetail);
  console.log("this.oDataEntity.voucherDetail",this.oDataEntity.voucherDetail);
    // Bind to form
    this.DetailEmptyRecord = newDetail;
  
    // Disable amount type for first record
    this.isAmountTypeDisabled = true;
  
    // Toggle credit/debit fields
    this.setDebitCreditUI(typeOption.Text);
  
  }
  // addBlankVoucherRow() {
  //   // const r = JSON.parse(this.sDetailEmpty);
  //   // r.filteredLedgerList = [];  // for autocomplete
  //   // this.oDataEntity.voucherDetail.push(r);
  //   const r = JSON.parse(this.sDetailEmpty);
  // r.CreditAmount = 0;
  // r.DebitAmount = 0;
  // r.filteredLedgerList = [];
  // this.oDataEntity.voucherDetail.push(r);
  // }
  private ensureDetailUniqueId(detail: any) {
    if (!detail.UniqueId || detail.UniqueId === '' || detail.UniqueId === null) {
      detail.UniqueId = UtilityService.getRandomRowId();
    }
  }
  addBlankVoucherRow() {
    const r = JSON.parse(this.sDetailEmpty);
    // ensure nested objects exist with defaults if needed
    r.AmountType = r.AmountType || { Code: "-1", Text: "" };
    r.Ledger = r.Ledger || { Code: "-1", Text: "", IsBillWise: 0 };
    r.references = r.references || [];
    r.filteredLedgerList = [];
    r.RowId = UtilityService.getRandomRowId();
    r.UniqueId = UtilityService.getRandomRowId();
    this.oDataEntity.voucherDetail = this.oDataEntity.voucherDetail || [];
    this.oDataEntity.voucherDetail.push(r);
  }
  searchLedgerList(text: string, rowIndex: number) {
    if (!text || text.length < 2) return;
  
    this.searchReference(text).subscribe(list => {
      this.oDataEntity.voucherDetail[rowIndex].filteredLedgerList = list;
    });
  }
  onLedgerSelectedGrid(event: any, i: number) {
    const selected = this.oDataEntity.voucherDetail[i]
      .filteredLedgerList
      .find(x => x.Text === event.option.value);
  
    if (selected) {
      this.oDataEntity.voucherDetail[i].Ledger = {
        Code: selected.Code,
        Text: selected.Text,
        IsBillWise: selected.BillWiseBalance ?? 0
      };
    }
  }
  onAmountTypeChanged(vd: any, i: number) {
    const selected = this.oAppDataLists.VOUVHER_TYPE_Account.find(
      x => x.Code === vd.AmountType.Code
    );
  
    vd.AmountType.Text = selected?.Text;
  
    const t = selected?.Text?.toLowerCase();
  
    vd.isCredit = t === "credit";
    vd.isDebit = t === "debit";
  }
  onAmountTab(vd: any, i: number) {
// Determine active amount based on AmountType
const type = vd.AmountType.Text?.toLowerCase();

  // Determine active amount
  const amount = type === "credit"
      ? vd.Amount   // credit → use Amount
      : type === "debit"
        ? vd.Amount // debit → use Amount
        : 0;

  // Validation
  if (!amount || amount <= 0) {
    alert("Please enter a valid amount greater than 0.");
    return;
  }
    // billwise
    if (vd.Ledger.IsBillWise == 1 || vd.IsBillWise == "1") {
      vd.showReferences = true;
      // auto initialize reference array
    if (!vd.references || vd.references.length === 0) {

      // create an empty reference record like voucher row
      const ref = {
        UniqueId: vd.UniqueId,
        RefType2AppElm: { Code: "-1", Text: "" },
        AmtType2AppElm: {
          Code: vd.AmountType.Code,
          Text: vd.AmountType.Text
        },
        ReferenceId: "",
        TotalReceivedAmount: amount,
        RowId: 0
      };

      if (!vd.references) vd.references = [];
      vd.references.push(ref);

      // also push in master list
      if (!this.oDataEntity.voucherRefrence)
        this.oDataEntity.voucherRefrence = [];

      this.oDataEntity.voucherRefrence.push(JSON.parse(JSON.stringify(ref)));
    }
      return;
    }
  
    // if last row → add new row
    if (i === this.oDataEntity.voucherDetail.length - 1) {
      this.addBlankVoucherRow();
    }
  }
  onRefTypeChangeInRowwork(r: any, vd: any) {
    const selected = this.oAppDataLists.REFERNCE_TYPE.find(x => x.Code == r.RefType2AppElm.Code);
    if (selected) {
      r.RefType2AppElm.Text = selected.Text;
    }
    if (selected?.Text === "AgainstReference") {
      this.isAgainstReference = true;
      const ledgerCode = vd?.Ledger?.Code;
      this.getAgainstReferenceList(ledgerCode, vd); // pass detail so autoCreate runs immediately
    }
    else {
      this.isAgainstReference = false;
      this.AgainstRefList = [];
    }
  }
  onRefTypeChangeInRow(r: any, vd: any) {

    const selected = this.oAppDataLists.REFERNCE_TYPE
      .find(x => x.Code == r.RefType2AppElm.Code);
  
    if (selected) {
      r.RefType2AppElm.Text = selected.Text;
    }
  
    if (selected?.Text === "AgainstReference") {
      r.isAgainstReference = true;
  
      const ledgerCode = vd?.Ledger?.Code;
      this.getAgainstReferenceList(ledgerCode, vd);  // loads dropdown list
    }
    else {
      r.isAgainstReference = false;
      r.ReferenceId = ""; 
    }
  }
  onSelectReferenceInRowById(referenceId: any, r: any, vd: any) {

    const selectedRef = this.AgainstRefList
      .find(x => x.referenceid == referenceId);
  
    if (!selectedRef) return;
  
    r.ReferenceId = selectedRef.referenceid;
  
    const amtType = this.oAppDataLists.VOUVHER_TYPE_Account
      .find(x => x.Code == selectedRef.amt_type2app_elm);
  
    if (amtType) {
      r.AmtType2AppElm = { Code: amtType.Code, Text: amtType.Text };
    }
  
    const outstanding = Number(selectedRef.OUSTANDINGAMT || 0);
    const vdAmount = Number(vd.Amount || 0);
  
    r.TotalReceivedAmount = Math.min(outstanding, vdAmount);
  }
 
  
  onRefTypeChangeInRowwrkk(r: any, vd: any) {

    const selected = this.oAppDataLists.REFERNCE_TYPE
      .find(x => x.Code == r.RefType2AppElm.Code);
  
    if (!selected) return;
  
    // ✅ FIX: always sync text
    r.RefType2AppElm = {
      Code: selected.Code,
      Text: selected.Text
    };
  
    if (selected.Text === "AgainstReference") {
      r.isAgainstReference = true;
  
      const ledgerCode = vd?.Ledger?.Code;
      this.getAgainstReferenceList(ledgerCode, vd);
    } else {
      r.isAgainstReference = false;
  
      // ✅ Only clear if NOT edit mode
      if (r.RowId === 0) {
        r.ReferenceId = "";
      }
    }
  }
  
  onSelectReferenceInRowwrk(event: any, r: any, vd: any) {
    const selectedRefId = event.target.value;
    const selectedRef = this.AgainstRefList.find(
      x => x.referenceid == selectedRefId
    );
  
    if (!selectedRef) return;
  
    // Set ID
    r.ReferenceId = selectedRef.referenceid;
  
    // Set Amount Type
    const amtType = this.oAppDataLists.VOUVHER_TYPE_Account
      .find(x => x.Code == selectedRef.amt_type2app_elm);
  
    if (amtType) {
      r.AmtType2AppElm = { Code: amtType.Code, Text: amtType.Text };
    }
  
    // ------------ 🚀 NEW LOGIC --------------
    const outstanding = Number(selectedRef.OUSTANDINGAMT || 0);
    const vdAmount = Number(vd.Amount || 0);
  
    // CASE 1: Outstanding < vd.Amount → use Outstanding
    // CASE 2: Outstanding >= vd.Amount → use vd.Amount
    r.TotalReceivedAmount = outstanding < vdAmount ? outstanding : vdAmount;
  }
  onSelectReferenceInRow(event: any, r: any, vd: any) {

    const selectedRefId = event.target.value;
    const selectedRef = this.AgainstRefList.find(
      x => x.referenceid == selectedRefId
    );
  
    if (!selectedRef) return;
  
    r.ReferenceId = selectedRef.referenceid;
  
    // Amount Type
    const amtType = this.oAppDataLists.VOUVHER_TYPE_Account
      .find(x => x.Code == selectedRef.amt_type2app_elm);
  
    if (amtType) {
      r.AmtType2AppElm = { Code: amtType.Code, Text: amtType.Text };
    }
  
    const outstanding = Number(selectedRef.OUSTANDINGAMT || 0);
  
    // 🔥 FIX: fallback chain
    const vdAmount =
      Number(vd?.Amount) ||
      Number(r?.TotalReceivedAmount) ||
      outstanding;
  
    r.TotalReceivedAmount =
      outstanding < vdAmount ? outstanding : vdAmount;
  }
  
  
  onRefAmtTypeChange(r: any) {
    const selected = this.oAppDataLists.VOUVHER_TYPE_Account.find(x => x.Code == r.AmtType2AppElm.Code);
    if (selected) {
      r.AmtType2AppElm.Text = selected.Text;
    }
  }
  onRefAmountInputRowwrk(r: any, vd: any) {
    let totalAssigned = vd.references
      .filter(x => x !== r)
      .reduce((sum, x) => sum + Number(x.TotalReceivedAmount || 0), 0);
  
    let remaining = Number(vd.Amount) - totalAssigned;
  
    if (Number(r.TotalReceivedAmount) > remaining) {
      r.TotalReceivedAmount = remaining;
    }
  }
  onRefAmountInputRow(r: any, vd: any, detailIndex: number) {

    const detailAmount = Number(vd.Amount || 0);
  
    if (detailAmount <= 0) return;
  
    // Total of all reference amounts
    const refTotal = (vd.references || [])
      .reduce((sum: number, x: any) => sum + Number(x.TotalReceivedAmount || 0), 0);
  
    // ❌ Reference total cannot exceed detail amount
    if (refTotal > detailAmount) {
      alert("Reference amount cannot be greater than Detail amount");
      r.TotalReceivedAmount = 0;
      return;
    }
  
    // ✅ If reference total < detail amount → add new reference
    if (refTotal < detailAmount) {
  
      const hasEmptyRef = vd.references.some(x =>
        !x.ReferenceId || !x.TotalReceivedAmount
      );
  
      if (!hasEmptyRef) {
        const newRef = {
          UniqueId: vd.UniqueId,
          RefType2AppElm: { Code: "-1", Text: "" },
          AmtType2AppElm: {
            Code: vd.AmountType.Code,
            Text: vd.AmountType.Text   // same credit/debit
          },
          ReferenceId: "",
          TotalReceivedAmount: detailAmount - refTotal,
          RowId: 0
        };
  
        vd.references.push(newRef);
  
        if (!this.oDataEntity.voucherRefrence)
          this.oDataEntity.voucherRefrence = [];
  
        this.oDataEntity.voucherRefrence.push(JSON.parse(JSON.stringify(newRef)));
      }
    }
  
    // ✅ If reference total == detail amount → add next voucher row
    if (refTotal === detailAmount) {
      vd.showReferences = false;
  
      if (detailIndex === this.oDataEntity.voucherDetail.length - 1) {
        this.addBlankVoucherRow();
      }
    }
  }
  
  onRefAmountCommit(r: any, vd: any, detailIndex: number) {

    const detailAmount = Number(vd.Amount || 0);
    if (detailAmount <= 0) return;
  
    const refTotal = (vd.references || [])
      .reduce((sum: number, x: any) => sum + Number(x.TotalReceivedAmount || 0), 0);
  
    // ❌ Over amount
    if (refTotal > detailAmount) {
      alert("Reference amount cannot be greater than Detail amount");
      r.TotalReceivedAmount = 0;
      return;
    }
  
    // ✅ If still balance → add next reference
    if (refTotal < detailAmount) {
  
      const hasEmptyRef = vd.references.some(x =>
        x !== r && (!x.ReferenceId || !x.TotalReceivedAmount)
      );
  console.log("vd.references",vd.references)
      if (!hasEmptyRef) {
        const newRef = {
          UniqueId: vd.UniqueId,
          RefType2AppElm: { Code: "-1", Text: "" },
          AmtType2AppElm: {
            Code: vd.AmountType.Code,
            Text: vd.AmountType.Text
          },
          ReferenceId: "",
          TotalReceivedAmount: detailAmount - refTotal,
          RowId: 0
        };
  
        vd.references.push(newRef);
  
        this.oDataEntity.voucherRefrence =
          this.oDataEntity.voucherRefrence || [];
  
        this.oDataEntity.voucherRefrence.push(
          JSON.parse(JSON.stringify(newRef))
        );
      }
    }
  
    // ✅ Exact match → close reference & add next voucher row
    if (refTotal === detailAmount) {
      vd.showReferences = false;
  
      if (detailIndex === this.oDataEntity.voucherDetail.length - 1) {
        this.addBlankVoucherRow();
      }
    }
  }
  
  onAmountEnter(vd: any, index: number) {

    // If bill wise open reference section
    if (vd.Ledger.IsBillWise == 1) {
      vd.showReferences = true;
      return;
    }
  
    // No billwise → auto add new detail row
    this.addNextVoucherRow();
  }
  
  isCredit = false;
  isDebit = false;
  getReferenceTotal(vd: any): number {
    if (!vd || !vd.references) return 0;

    return vd.references.reduce((sum: number, r: any) =>
      sum + Number(r.TotalReceivedAmount || 0), 0
    );
  }

  onVoucherTypeChange(event: any) {
    let selectedCode = event.target.value;

    let selectedItem = this.oAppDataLists.VOUVHER_TYPE_Account
      .find(x => x.Code === selectedCode);

    if (selectedItem) {

      this.DetailEmptyRecord.AmountType.Code = selectedItem.Code;
      this.DetailEmptyRecord.AmountType.Text = selectedItem.Text;

      console.log("AmountType:", this.DetailEmptyRecord.AmountType);

      // FIX: selectedItem.Text (capital T)
      let txt = selectedItem.Text?.toLowerCase() ?? "";

      if (txt === 'credit') {
        this.isCredit = true;
        this.isDebit = false;
        this.DetailEmptyRecord.Amount = 0;  // Set debit = 0 (single amount field logic)
      }
      else if (txt === 'debit') {
        this.isCredit = false;
        this.isDebit = true;
        this.DetailEmptyRecord.Amount = 0;  // Set credit = 0
      }
    }
  }
  getCodeByText(type: string) {
    let item = this.oAppDataLists.VOUVHER_TYPE_Account
      .find(x => x.Text.toLowerCase() === type.toLowerCase());

    return item ? item.Code : "-1";
  }
  onAddVoucherReference(detailIndex: number) {

    const vd = oGbThis.oDataEntity.voucherDetail[detailIndex];
    const ref = oGbThis.RDetailEmptyRecord;

    if (!ref.RefType2AppElm || ref.RefType2AppElm.Code == "-1") {
      return ManageMsgPanel.showScreenMessage("error", "Please select Reference Type.", oGbThis);
    }

    if (!ref.ReferenceId || ref.ReferenceId.trim() === "") {
      return ManageMsgPanel.showScreenMessage("error", "Please enter Reference Name/No.", oGbThis);
    }

    if (!ref.TotalReceivedAmount || ref.TotalReceivedAmount <= 0) {
      return ManageMsgPanel.showScreenMessage("error", "Please enter valid amount.", oGbThis);
    }

    // TOTAL ALREADY ENTERED
    const existing = vd.references?.reduce((s, x) => s + Number(x.TotalReceivedAmount), 0) || 0;

    const pending = vd.Amount - existing;

    if (ref.TotalReceivedAmount > pending) {
      return ManageMsgPanel.showScreenMessage("error",
        `Amount exceeds pending amount. Pending: ${pending}`, oGbThis);
    }

    // PUSH
    vd.references = vd.references || [];
    vd.references.push({ ...ref });

    // RESET
    oGbThis.RDetailEmptyRecord = JSON.parse(this.RsDetailEmpty);

    const newTotal = existing + Number(ref.TotalReceivedAmount);
    if (newTotal == vd.Amount) {
      vd.RefStatus = "Completed";
    }

    ManageMsgPanel.showScreenMessage("success", "Reference added.", oGbThis);
  }

  isAgainstReference: boolean = false;
  AgainstRefList: any[] = [];

  onRefrenceTypeChange(event: any, vd: any) {

    let selectedCode = event.target.value;

    let selectedItem = this.oAppDataLists.REFERNCE_TYPE
      .find(x => x.Code === selectedCode);

    if (selectedItem) {
      this.RDetailEmptyRecord.RefType2AppElm.Code = selectedItem.Code;
      this.RDetailEmptyRecord.RefType2AppElm.Text = selectedItem.Text;
    }

    // Check if selected type = AGAINSTREFERENCE
    // if (selectedItem?.Text === "AgainstReference") {

    //   this.isAgainstReference = true;
    //   const ledgerCode = vd?.Ledger?.Code;

    //   // Call API to get SP data
    //   this.getAgainstReferenceList(ledgerCode);
    // }
    if (selectedItem?.Text === "AgainstReference") {
      this.isAgainstReference = true;
      const ledgerCode = vd?.Ledger?.Code;
      this.getAgainstReferenceList(ledgerCode, vd); // pass detail so autoCreate runs immediately
    }
    else {
      this.isAgainstReference = false;
      this.AgainstRefList = [];
    }
  }

  getAgainstReferenceList(ledgerCode: number, detailContext?: any): void {

    let oInputParms: any = { VOUCHERDETAIL2LEDGERS: ledgerCode };
    let oDataInPackets: any = {
      ProcedureName: "LGT_SP_GetRefSettlement",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "true"
    };
  
    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      "executesp",
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        const result = oApiResponse.oDataOutPackets.Result1 || [];
        this.AgainstRefList = result;
  
        // If a detailContext was passed, auto-create refs immediately
        if (detailContext) {
          this.autoCreateReferencesForDetail(detailContext);
        } else if (this.currentDetailIndex !== null && this.currentDetailIndex !== undefined) {
          // if toggleReferences called getAgainstReferenceList without passing detail, use current index
          const d = this.oDataEntity.voucherDetail[this.currentDetailIndex];
          if (d && d.Ledger?.IsBillWise == 1) {
            this.autoCreateReferencesForDetail(d);
          }
        }
      }
    );
  }

  onSelectReference(event: any, vd: any) {
    const selectedRefId = event.target ? event.target.value : event.option?.value;
    const selectedRef = this.AgainstRefList.find(x => x.referenceid == selectedRefId);
    if (!selectedRef) return;
  
    // set RDetailEmptyRecord values (for the inline UI)
    this.RDetailEmptyRecord.ReferenceId = selectedRef.referenceid;
  
    const amtType = this.oAppDataLists.VOUVHER_TYPE_Account.find(x => x.Code == selectedRef.amt_type2app_elm);
    if (amtType) {
      this.RDetailEmptyRecord.AmtType2AppElm.Code = amtType.Code;
      this.RDetailEmptyRecord.AmtType2AppElm.Text = amtType.Text;
    }
  
    const outstanding = Number(selectedRef.OUSTANDINGAMT || 0);
    const remaining = this.remainingForDetail(vd);
    this.RDetailEmptyRecord.TotalReceivedAmount = Math.min(outstanding, remaining);
  }
  
  /* -------------------------
    remainingForDetail (keeps behavior)
     ------------------------- */
  remainingForDetail(detail: any): number {
    const refs = detail.references || [];
    const total = refs.reduce((s: number, r: any) => s + Number(r.TotalReceivedAmount || 0), 0);
    return Number((Number(detail.Amount || 0) - total).toFixed(2));
  }


  onRemoveRouteDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.routeDetail)


  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "VoucherEntry";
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
  onClickGoToRouteList(oEvent: any) {
    let sRoutePath: string = "VoucherList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }
  onClickBackToGdmViewList(oEvent: any) {
    let sRoutePath: string = "GdmViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  onEditRouteDetail(RowId: any): void {
    const filteredRoutes = oGbThis.oDataEntity.routeDetail.filter(r => r.RowId === RowId);

    if (filteredRoutes.length > 0) {
      oGbThis.DetailEmptyRecord = { ...filteredRoutes[0] };
    }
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.voucherMaster)) {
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
      case 'SelectFromBranchForRoute':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToBranchForRoute':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'selectLedger':
        oSearchDataSpec.CustomSearchParms['sVoucherType'] = oGbThis.oDataEntity.voucherMaster.VoucherType.Code;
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
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.voucherMaster.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.voucherMaster.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForRoute':
        oGbThis.oDataEntity.voucherMaster.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.voucherMaster.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'selectLedger':
        oGbThis.DetailEmptyRecord.Ledger.Code = aSelectedRecords[0].Code;
        oGbThis.DetailEmptyRecord.Ledger.Text = aSelectedRecords[0].Text;
        oGbThis.DetailEmptyRecord.IsBillWise = aSelectedRecords[0].BillWiseBalance;
        sComboTargetId = 'Ledger';
        break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  onFormChangeEvent(oEvent: any) {
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getVoucherEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "VOUVHER_TYPE,VOUVHER_TYPE_Account,REFERNCE_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.rebindReferences();

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.RsDetailEmpty = oApiResponse.DataOutPackets["VoucherDetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      oGbThis.RDetailEmptyRecord = JSON.parse(oGbThis.RsDetailEmpty);
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.RDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
      console.log("oDataEntity", oGbThis.oDataEntity);
      console.log("DetailEmptyRecord", oGbThis.DetailEmptyRecord);
      console.log("RDetailEmptyRecord", oGbThis.RDetailEmptyRecord);
      console.log("oAppDataLists", oGbThis.oAppDataLists);
      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.voucherMaster.Branch.Code = oSessionData.LoginBranch.Code
        oGbThis.oDataEntity.voucherMaster.Branch.Text = oSessionData.LoginBranch.Text
        oGbThis.oDataEntity.voucherMaster.BusinessDepartment.Code = oSessionData.LoginDept.Code
        oGbThis.oDataEntity.voucherMaster.BusinessDepartment.Text = oSessionData.LoginDept.Text
        oGbThis.oDataEntity.voucherMaster.BusinessAccount.Code = oSessionData.LoginAccount.Code
        oGbThis.oDataEntity.voucherMaster.BusinessAccount.Code = oSessionData.LoginAccount.Code
        oGbThis.oDataEntity.voucherMaster.CreatedByUser.Code = oSessionData.LoginUser.Code
        oGbThis.oDataEntity.voucherMaster.CreatedByUser.Text = oSessionData.LoginUser.Text
        oGbThis.oDataEntity.voucherMaster.FinancialYear.Code = oSessionData.FinancialYear
        //oGbThis.oDataEntity.voucherMaster.FinancialYear.Text=oSessionData.FinancialYearObj.
        const backendDate = new Date(oGbThis.oDataEntity.voucherMaster.CreatedDate);
        const local = new Date(backendDate.getTime() - backendDate.getTimezoneOffset() * 60000)
          .toISOString()
          .slice(0, 16);





        oGbThis.oDataEntity.voucherMaster.VoucherDate = local;
        oGbThis.oDataEntity.voucherMaster.ChequeDate = local;
        console.log("session", oSessionData);
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (oGbThis.oDataEntity.voucherMaster.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.voucherMaster);
        sLoadMsg = (lIsNewEntity) ? "Please enter Voucher data to create new Voucher entry" : "Existing Voucher data loaded on page";

      }
      else if (oGbThis.oDataEntity.voucherMaster.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.voucherMaster);
        sLoadMsg = (lIsNewEntity) ? "Please enter Voucher data to create new Voucher entry" : "Existing Voucher data loaded on page";

      }
      else {
        sLoadMsg = "Voucher data not found or incomplete.";
      }

      sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";
    });
  }


  private syncVoucherReferencesFromDetails1(): void {

    this.oDataEntity.voucherRefrence = [];
  
    (this.oDataEntity.voucherDetail || []).forEach((vd: any) => {
  
      if (!vd.references || vd.references.length === 0) return;
  
      vd.references.forEach((r: any) => {
  
        // skip invalid / empty rows
        if (!r.TotalReceivedAmount || r.TotalReceivedAmount <= 0) return;
  
        this.oDataEntity.voucherRefrence.push({
          UniqueId: vd.UniqueId,
          RefType2AppElm: {
            Code: r.RefType2AppElm?.Code || "-1",
            Text: r.RefType2AppElm?.Text || ""
          },
          AmtType2AppElm: {
            Code: r.AmtType2AppElm?.Code,
            Text: r.AmtType2AppElm?.Text
          },
          ReferenceId: r.ReferenceId || "",
          TotalReceivedAmount: r.TotalReceivedAmount,
          RowId: r.RowId || 0
        });
  
      });
    });
  }
  private syncVoucherReferencesFromDetails(): void {

    // Keep existing saved references (important for edit)
    const existingRefs = (this.oDataEntity.voucherRefrence || [])
      .filter((x: any) => x.RowId && x.RowId > 0);
  
    const newRefs: any[] = [];
  
    (this.oDataEntity.voucherDetail || []).forEach((vd: any) => {
  
      if (!vd.references || vd.references.length === 0) return;
  
      vd.references.forEach((r: any) => {
  
        // ✅ ONLY NEW ROWS
        if (r.RowId && r.RowId > 0) return;
  
        // skip invalid
        if (!r.TotalReceivedAmount || r.TotalReceivedAmount <= 0) return;
  
        newRefs.push({
          UniqueId: vd.UniqueId,
          RefType2AppElm: {
            Code: r.RefType2AppElm?.Code || "-1",
            Text: r.RefType2AppElm?.Text || ""
          },
          AmtType2AppElm: {
            Code: r.AmtType2AppElm?.Code,
            Text: r.AmtType2AppElm?.Text
          },
          ReferenceId: r.ReferenceId || "",
          TotalReceivedAmount: r.TotalReceivedAmount,
          RowId: 0     // 👈 force new
        });
      });
    });
  
    // ✅ merge old + new
    this.oDataEntity.voucherRefrence = [
      ...existingRefs,
      ...newRefs
    ];
  }
  
  
  isSubmitting: boolean = false;

  onSubmitVoucher(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    this.syncVoucherReferencesFromDetails();

    this.isSubmitting = true;
    const sUserEntryRouteEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryRouteEntityGraph };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.voucherMaster);


    const invalidField = oGbThis.ManagePreSaveValidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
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

            // confirm(statusMessage);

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

  ManagePreSaveValidation(): string {
    const voucherMaster = oGbThis.oDataEntity.voucherMaster;
    const voucherDetail = oGbThis.oDataEntity.voucherDetail;

    let missingFields: string[] = [];

    // Validate Voucher Type
    if (!voucherMaster.VoucherType || voucherMaster.VoucherType.Code === "-1") {
      missingFields.push("Voucher Type");
    }

    // Validate Voucher Date
    if (!voucherMaster.VoucherDate || voucherMaster.VoucherDate === "") {
      missingFields.push("Voucher Date");
    }

    // Validate Cheque Number (only if voucher type requires it)
    const chequeRequired = ["Receipt", "Payment", "Contra"]; // adjust if needed
    const selectedVoucherType = voucherMaster.VoucherType.Text?.toLowerCase() || "";

    if (chequeRequired.some(t => selectedVoucherType.includes(t.toLowerCase()))) {

      if (!voucherMaster.ChequeNumber || voucherMaster.ChequeNumber.trim() === "") {
        missingFields.push("Cheque Number");
      }
      if (!voucherMaster.ChequeDate || voucherMaster.ChequeDate === "") {
        missingFields.push("Cheque Date");
      }
    }

    // Validate In Favour
    if (!voucherMaster.InFavour || voucherMaster.InFavour.trim() === "") {
      missingFields.push("In Favour");
    }


    // Validate Voucher Details
    if (!voucherDetail || voucherDetail.length === 0) {
      missingFields.push("Voucher Details");
    } else {
      const activeDetailRows = voucherDetail.filter(
        (d: any) => d.DataState && d.DataState.DBAction !== 3
      );

      if (activeDetailRows.length === 0) {
        missingFields.push("Voucher Details");
      }
      // if (this.totalDebit !== this.totalCredit) {
      //   missingFields.push("Debit Credit values Not Match");
      // }

    }

    // Final message
    if (missingFields.length > 0) {
      return `Please enter data for (${missingFields.join(", ")}).`;
    }

    return "";
  }


  onSubmit() {
    const success = true;

    if (success) {
      this.oRouter.navigate(['routeList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.voucherMaster?.RowId || '-1',

        },
        queryParamsHandling: 'merge',
      });
    } else {
      this.oRouter.navigate(['routeList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.voucherMaster?.RowId || '-1',
          message: 'Route Not Added!',
        },
        queryParamsHandling: 'merge',
      });
    }
  }
}

// const ManageRouteValidations = {
//   isRouteEntryValidToSave: function (): string {
//     let sValidationResult: string = ManageRouteValidations.checkRouteHeaderData(),
//       nMaxDetailsAllowed: number = 5, // Example max limit for RouteDetails
//       aNonDeletedRouteDetails: any[] = [],
//       nNoOfRouteDetails: number = 0;

//     // Validate Route Header
//     if (sValidationResult.length < 1) {
//       aNonDeletedRouteDetails = ManageRouteDetailsActions.getNonDeletedRouteDetails(); // Get valid RouteDetails
//       nNoOfRouteDetails = aNonDeletedRouteDetails.length;

//       // Check if there are no details added
//       if (nNoOfRouteDetails < 1) {
//         sValidationResult = 'Please add at least one Route Detail.';
//       } else if (nNoOfRouteDetails > nMaxDetailsAllowed) {
//         // Check if details exceed max limit
//         sValidationResult = `Number of Route Details added are '${nNoOfRouteDetails}'. It exceeded max limit, only '${nMaxDetailsAllowed}' Route Details can be added.`;
//       }
//     }

//     // If everything is valid
//     if (!sValidationResult) {
//       console.log('Route data valid to save');
//     }
//     return sValidationResult;
//   },

//   checkRouteHeaderData: function (): string {
//     let sHeaderDataMsg: string = '',
//       aInvalidFields: string[] = [],
//       aHeaderMandatoryFields: any[] = [
//         { Field: 'RouteName', Label: 'Route Name' },
//         { Field: 'ToBranch', Label: 'To Branch' },
//         { Field: 'FromBranch', Label: 'From Branch' }
//       ];

//     // Loop through mandatory fields and validate
//     aHeaderMandatoryFields.forEach(oElement => {
//       if (!oGbThis.oRouteDataEntity.voucherMaster[oElement.Field] || oGbThis.oRouteDataEntity.voucherMaster[oElement.Field].trim() === '') {
//         aInvalidFields.push(oElement.Label);
//       }
//     });

//     if (aInvalidFields.length > 0) {
//       sHeaderDataMsg = `Please enter data for (${aInvalidFields.join(', ')}).`;
//     }
//     return sHeaderDataMsg;
//   }
// };

// const ManageRouteDetailsActions = {
//   getNonDeletedRouteDetails: function (): any[] {
//     // Filter RouteDetails that are not marked as deleted
//     return oGbThis.oRouteDataEntity.routeDetails.filter(detail => !detail.isDeleted);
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