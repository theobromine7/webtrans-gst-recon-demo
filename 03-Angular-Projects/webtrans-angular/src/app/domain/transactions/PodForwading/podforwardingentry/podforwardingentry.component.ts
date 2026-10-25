import { Component, ElementRef, Input, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { AfterViewInit } from '@angular/core';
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
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';

import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { MsgType } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';
import { MatDialog } from '@angular/material/dialog';

let sGbComponentId = 'LGT_PODFWD';
let oGbThis: any;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-podforwardingentry',
  templateUrl: './podforwardingentry.component.html',
  styleUrls: ['./podforwardingentry.component.css']
})
export class PodforwardingentryComponent implements OnInit {
  editingindex: number = null;
  @ViewChildren('LrNo,Sender,Receiver,PodToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  entityRowId: string = null;
  legacySessionId: any = null;
  sDetailEmptyRecord: any;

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

  lPageDataLoaded: Promise<boolean>;
  sUxMsg: any;
  sUxMsgMode: string = '';
  selectedLrRowIds: string = "";
  oDataEntity: any;
  nComboSetupStage: number = 0;
  podforwardeddetailemptyrecord: any;
  lIsEditMode: boolean = false;
  originalForwarded: boolean = false;
  oAppDataLists: any = {};


  ngOnInit(): void {
    oGbThis = this;

    console.log('sessiondata', oGbThis.oLogisticSessionData);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getEntryPageData();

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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PodForwardedHead)) {
      sLoadMsg = "Please enter data to create new entry ";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectLRNo':

        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';

        console.log("oGbThis.selectedLrRowIds", oGbThis.selectedLrRowIds);

        break;
      case 'SelectSender':
        break;
      case 'SelectReceiver':
        break;
      // case 'SelectPodFromBr':
      //   break;
      case 'SelectPodToBr':
        oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oSessionData.LoginUser.Code;
        break;

      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    // console.log(this.podforwardeddetailemptyrecord,"yo");
    switch (sSearchDataConfigId) {
      case 'SelectLRNo':

        const oSelectedLr = aSelectedRecords[0];

        oGbThis.podforwardeddetailemptyrecord.PodToLrHead.Code = oSelectedLr.Code;
        oGbThis.podforwardeddetailemptyrecord.PodToLrHead.Text = oSelectedLr.Text;

        /* Keep the POD creation date of the selected LR so that it can be shown on screen
           and used for the "Forwarded date >= POD creation date" validation.
           Dates are always re-written in ISO (yyyy-MM-dd) format because the combo dialog
           returns locale strings such as "20/04/2026 12:00:00 AM" which Newtonsoft.Json
           on the server cannot deserialize on every machine culture. */
        oGbThis.podforwardeddetailemptyrecord.LrDate = oGbThis.toIsoDate(oSelectedLr.LrDate);
        oGbThis.podforwardeddetailemptyrecord.PodCreationDate = oGbThis.toIsoDate(oSelectedLr.PODcreationDate);

        oGbThis.podforwardeddetailemptyrecord.BillingParty.Code = oSelectedLr.BillingParty_Code;
        oGbThis.podforwardeddetailemptyrecord.BillingParty.Text = oSelectedLr.BillingParty_Text;

        oGbThis.podforwardeddetailemptyrecord.Consignor.Code = oSelectedLr.Consignor_Code;
        oGbThis.podforwardeddetailemptyrecord.Consignor.Text = oSelectedLr.Consignor_Text;

        oGbThis.podforwardeddetailemptyrecord.Consignee.Code = oSelectedLr.Consignee_Code;
        oGbThis.podforwardeddetailemptyrecord.Consignee.Text = oSelectedLr.Consignee_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.podforwardeddetailemptyrecord, 'PodToLrHead', 'LrNo');
        // oGbThis.refreshSelectedLrRowIds();

        sComboTargetId = 'LrNo';
        break;

      case 'SelectSender':
        oGbThis.oDataEntity.PodForwardedHead.SenderContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.SenderContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDataEntity.PodForwardedHead.ReceiverContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.ReceiverContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;
      // case 'SelectPodFromBr':
      //   oGbThis.oDataEntity.PodForwardedHead.PodFromBranch.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.PodForwardedHead.PodFromBranch.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'PodFromBranch';
      //   break;
      case 'SelectPodToBr':
        oGbThis.oDataEntity.PodForwardedHead.PodToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.PodToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'PodToBranch';
        break;


      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.clearScreenMessage();
    oGbThis.addDebugInfo(sShowInDebug);

  }

  onFormChangeEvent(oEvent: any) {
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  /* ------------------------------------------------------------------
     Date helpers
     The combo dialogs and the API can return dates either as ISO strings
     ("2026-04-20T00:00:00") or as culture specific strings
     ("20/04/2026 12:00:00 AM"). The server uses Newtonsoft.Json, which
     cannot parse the culture specific format on every machine culture,
     so every date is converted to ISO before it is posted back.
     ------------------------------------------------------------------ */

  private pad2(n: number): string {
    return n < 10 ? '0' + n : String(n);
  }

  parseDateLoose(value: any): Date | null {
    if (value === null || value === undefined || value === '') {
      return null;
    }

    if (value instanceof Date) {
      return isNaN(value.getTime()) ? null : value;
    }

    if (typeof value === 'number') {
      const d = new Date(value);
      return isNaN(d.getTime()) ? null : d;
    }

    const sValue = String(value).trim();
    if (!sValue) {
      return null;
    }

    /* ISO / SQL date, optionally with time and time zone */
    let aMatch = sValue.match(
      /^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T ](\d{1,2}):(\d{2})(?::(\d{2})(?:\.(\d+))?)?)?(Z|[+-]\d{2}:?\d{2})?$/
    );
    if (aMatch) {
      if (aMatch[8]) {
        const dUtc = new Date(sValue);
        return isNaN(dUtc.getTime()) ? null : dUtc;
      }
      const d = new Date(
        Number(aMatch[1]), Number(aMatch[2]) - 1, Number(aMatch[3]),
        Number(aMatch[4] || 0), Number(aMatch[5] || 0), Number(aMatch[6] || 0)
      );
      return isNaN(d.getTime()) ? null : d;
    }

    /* dd/MM/yyyy, dd-MM-yyyy (Indian format) with optional time and AM/PM */
    aMatch = sValue.match(
      /^(\d{1,2})[\/\-.](\d{1,2})[\/\-.](\d{2,4})(?:[ ,]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(am|pm)?)?$/i
    );
    if (aMatch) {
      let nDay = Number(aMatch[1]);
      let nMonth = Number(aMatch[2]);
      let nYear = Number(aMatch[3]);

      if (nYear < 100) {
        nYear += 2000;
      }

      /* Tolerate MM/dd/yyyy when the first part cannot be a day */
      if (nMonth > 12 && nDay <= 12) {
        const nTemp = nDay;
        nDay = nMonth;
        nMonth = nTemp;
      }

      let nHours = aMatch[4] ? Number(aMatch[4]) : 0;
      const nMinutes = aMatch[5] ? Number(aMatch[5]) : 0;
      const nSeconds = aMatch[6] ? Number(aMatch[6]) : 0;
      const sMeridiem = (aMatch[7] || '').toLowerCase();

      if (sMeridiem === 'pm' && nHours < 12) { nHours += 12; }
      if (sMeridiem === 'am' && nHours === 12) { nHours = 0; }

      const d = new Date(nYear, nMonth - 1, nDay, nHours, nMinutes, nSeconds);
      return isNaN(d.getTime()) ? null : d;
    }

    const dFallback = new Date(sValue);
    return isNaN(dFallback.getTime()) ? null : dFallback;
  }

  /** Returns yyyy-MM-dd (or null) - safe for the API / date inputs. */
  toIsoDate(value: any): string | null {
    const oDate = oGbThis.parseDateLoose(value);
    if (!oDate) {
      return null;
    }
    return `${oDate.getFullYear()}-${oGbThis.pad2(oDate.getMonth() + 1)}-${oGbThis.pad2(oDate.getDate())}`;
  }

  /** Returns yyyy-MM-ddTHH:mm:ss (or null) - safe for the API. */
  toIsoDateTime(value: any): string | null {
    const oDate = oGbThis.parseDateLoose(value);
    if (!oDate) {
      return null;
    }
    return `${oGbThis.toIsoDate(oDate)}T${oGbThis.pad2(oDate.getHours())}:${oGbThis.pad2(oDate.getMinutes())}:${oGbThis.pad2(oDate.getSeconds())}`;
  }

  /** Numeric value of the date portion only - used to compare dates without time. */
  dateOnlyValue(value: any): number | null {
    const oDate = oGbThis.parseDateLoose(value);
    if (!oDate) {
      return null;
    }
    return new Date(oDate.getFullYear(), oDate.getMonth(), oDate.getDate()).getTime();
  }

  formatDisplayDate(value: any): string {
    const sFormatted = oGbThis.oRafaiOrmWrapper.formatDisplayDate(value);
    return sFormatted ? sFormatted : '—';
  }

  /** Rewrites every date of the loaded entity in ISO format. */
  normalizeLoadedEntity(): void {
    const oEntity = oGbThis.oDataEntity;
    if (!oEntity) {
      return;
    }

    const oHead = oEntity.PodForwardedHead;
    if (oHead) {
      oHead.ForwardedDate = oGbThis.toIsoDate(oHead.ForwardedDate);
      oHead.ReceivedDate = oGbThis.toIsoDate(oHead.ReceivedDate);
    }

    (oEntity.PodForwardedDetails || []).forEach((oDetail: any) => {
      oDetail.LrDate = oGbThis.toIsoDate(oDetail.LrDate);
      oDetail.ReceivedDate = oGbThis.toIsoDate(oDetail.ReceivedDate);
      oDetail.PodCreationDate = oGbThis.toIsoDate(oDetail.PodCreationDate);
    });
  }

  /** Returns a copy of the entity with all dates in ISO format, ready for the API. */
  prepareEntityForSave(): any {
    const oEntity = JSON.parse(JSON.stringify(oGbThis.oDataEntity));

    if (oEntity.PodForwardedHead) {
      oEntity.PodForwardedHead.ForwardedDate = oGbThis.toIsoDate(oEntity.PodForwardedHead.ForwardedDate);
      oEntity.PodForwardedHead.ReceivedDate = oGbThis.toIsoDate(oEntity.PodForwardedHead.ReceivedDate);
    }

    (oEntity.PodForwardedDetails || []).forEach((oDetail: any) => {
      oDetail.LrDate = oGbThis.toIsoDate(oDetail.LrDate);
      oDetail.ReceivedDate = oGbThis.toIsoDate(oDetail.ReceivedDate);
      oDetail.PodCreationDate = oGbThis.toIsoDate(oDetail.PodCreationDate);
    });

    return oEntity;
  }

  clearScreenMessage(): void {
    if (oGbThis.sUxMsg) {
      ManageMsgPanel.showScreenMessage('clear', '', oGbThis);
    }
  }

  get activeDetailCount(): number {
    const aDetails = oGbThis.oDataEntity?.PodForwardedDetails || [];
    return aDetails.filter((oDetail: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oDetail)).length;
  }

  get hasSelectedLrForEntry(): boolean {
    return !!(oGbThis.podforwardeddetailemptyrecord?.PodToLrHead?.Text);
  }

  /**
   * Earliest Forwarded Date that is valid for the LRs on the page.
   * It is the latest POD creation date of the active details (and of the LR
   * currently selected in the entry row). Bound to the date input as [min].
   */
  get minimumForwardedDate(): string | null {
    let nMaximum: number | null = null;

    const aDetails = oGbThis.oDataEntity?.PodForwardedDetails || [];
    aDetails.forEach((oDetail: any) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oDetail)) {
        return;
      }
      const nPodCreated = oGbThis.dateOnlyValue(oDetail.PodCreationDate);
      if (nPodCreated !== null && (nMaximum === null || nPodCreated > nMaximum)) {
        nMaximum = nPodCreated;
      }
    });

    const nSelected = oGbThis.dateOnlyValue(oGbThis.podforwardeddetailemptyrecord?.PodCreationDate);
    if (nSelected !== null && (nMaximum === null || nSelected > nMaximum)) {
      nMaximum = nSelected;
    }

    if (nMaximum === null) {
      return null;
    }

    const oDate = new Date(nMaximum);
    return `${oDate.getFullYear()}-${oGbThis.pad2(oDate.getMonth() + 1)}-${oGbThis.pad2(oDate.getDate())}`;
  }

  /**
   * Rebuilds the comma separated list of LRs that must be hidden in the LR combo
   * (because they are already added to the document).
   * @param nSkipIndex index of the row currently being edited - it is kept selectable.
   */
  RefreshSelectedLrRowIds(nSkipIndex: number = -1): void {
    const ids: string[] = [];
    const aDetails = oGbThis.oDataEntity?.PodForwardedDetails || [];

    aDetails.forEach((row: any, nIndex: number) => {
      // Ignore the row being edited and deleted rows (DBAction === 3)
      if (nIndex === nSkipIndex) {
        return;
      }
      if (
        row &&
        (!row.DataState || row.DataState.DBAction !== 3) &&
        row.PodToLrHead &&
        row.PodToLrHead.Code
      ) {
        ids.push(row.PodToLrHead.Code.toString());
      }
    });

    oGbThis.selectedLrRowIds = ids.join(',');
  }


  get isSaveDisabled(): boolean {
    const head = oGbThis.oDataEntity?.PodForwardedHead;

    // Disable ONLY if it was already forwarded earlier
    return head?.RowId > 0 && oGbThis.originalForwarded;
  }

  get isForwardedDisabled(): boolean {
    const head = oGbThis.oDataEntity?.PodForwardedHead;

    return head?.RowId !== -1 && oGbThis.originalForwarded;
  }


  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    const invalidField = oGbThis.ManagePreSaveValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage('error', invalidField, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }
    oGbThis.isSubmitting = true;

    console.log("Inside Save", oGbThis.oDataEntity);
    /* Never post locale formatted dates to the API - always send ISO. */
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.prepareEntityForSave()),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log("Srtingified_sUserEntryEntityGraph", sUserEntryEntityGraph);

    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PodForwardedHead);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          // ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.DataOutPackets["StatusMsg"] + '' + oApiResponse.ErrorMsg, 'head');
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          oGbThis.normalizeLoadedEntity();
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          let sRoutePath: string = "/PodForwardingentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                /* Reload the newly created entry so the saved LR details are visible. */
                const sReloadRowId = (updatedrowid && updatedrowid !== '-1') ? updatedrowid : sGbEntityRowId;
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sReloadRowId, LegacySessionId: sGbLegacySessionId },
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


  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "PodForwardingentry";
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    });
  }

  onClickBackToPodForwardingList(oEvent: any) {
    let sRoutePath: string = "PodForwardinglist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  addDetail() {

    const invalidField = oGbThis.ManagePreSaveDetailValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage('error', invalidField, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }

    const oDetailToSave = oGbThis.podforwardeddetailemptyrecord;

    /* Normalise the dates once more so a record edited/loaded earlier is also safe. */
    oDetailToSave.LrDate = oGbThis.toIsoDate(oDetailToSave.LrDate);
    oDetailToSave.PodCreationDate = oGbThis.toIsoDate(oDetailToSave.PodCreationDate);
    if (typeof oDetailToSave.Remarks === 'string') {
      oDetailToSave.Remarks = oDetailToSave.Remarks.trim();
    }

    if (oGbThis.editingindex == null) {
      // New record
      oGbThis.oDataEntity.PodForwardedDetails.push({
        ...oDetailToSave,
      });
    } else {
      // Editing existing record - keep RowId / DataState of the original record
      const oExistingDetail = oGbThis.oDataEntity.PodForwardedDetails[oGbThis.editingindex];
      oGbThis.oDataEntity.PodForwardedDetails[oGbThis.editingindex] = {
        ...oExistingDetail,
        ...oDetailToSave,
        RowId: oExistingDetail.RowId,
        ParentRowId: oExistingDetail.ParentRowId,
        DataState: oExistingDetail.DataState,
      };
    }
    oGbThis.RefreshSelectedLrRowIds();

    // Reset after add/edit
    oGbThis.podforwardeddetailemptyrecord =
      JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

    oGbThis.oComboDialogService.clearComboTexts('LrNo');
    oGbThis.editingindex = null;
    oGbThis.clearScreenMessage();
  }

  cancelDetailEdit(): void {
    oGbThis.editingindex = null;
    oGbThis.podforwardeddetailemptyrecord =
      JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
    oGbThis.oComboDialogService.clearComboTexts('LrNo');
    oGbThis.RefreshSelectedLrRowIds();
    oGbThis.clearScreenMessage();
  }

  /** True when the header Forwarded Date is earlier than this row's POD creation date. */
  isForwardedBeforePodCreation(oDetail: any): boolean {
    const nForwarded = oGbThis.dateOnlyValue(oGbThis.oDataEntity?.PodForwardedHead?.ForwardedDate);
    const nPodCreated = oGbThis.dateOnlyValue(oDetail?.PodCreationDate);

    return nForwarded !== null && nPodCreated !== null && nForwarded < nPodCreated;
  }

  /** Returns the validation message when Forwarded Date is before the LR's POD creation date. */
  getForwardedDateValidationMessage(sLrNo: string, forwardedDate: any, podCreationDate: any): string {
    const nForwarded = oGbThis.dateOnlyValue(forwardedDate);
    const nPodCreated = oGbThis.dateOnlyValue(podCreationDate);

    /* Compare the date parts only - time is ignored on purpose. */
    if (nForwarded === null || nPodCreated === null) {
      return '';
    }

    if (nForwarded < nPodCreated) {
      return `POD Forwarded Date (${oGbThis.formatDisplayDate(forwardedDate)}) cannot be earlier than the POD Creation Date (${oGbThis.formatDisplayDate(podCreationDate)}) for LR ${sLrNo}`;
    }

    return '';
  }

  ManagePreSaveDetailValidation(): string {

    let msg = "";

    const detail = oGbThis.podforwardeddetailemptyrecord;
    const head = oGbThis.oDataEntity?.PodForwardedHead;

    if (!detail || !detail.PodToLrHead || !detail.PodToLrHead.Text) {
      msg += "\n● Please select LR No.";
      return msg.trim();
    }

    if (!head?.ForwardedDate) {
      msg += "\n● Please select Forwarded Date before adding the LR detail.";
      return msg.trim();
    }

    const sDateError = oGbThis.getForwardedDateValidationMessage(
      detail.PodToLrHead.Text, head.ForwardedDate, detail.PodCreationDate
    );

    if (sDateError) {
      msg += `\n● ${sDateError}.`;
    }

    return msg.trim();
  }



  editDetail(rec: any, index: number) {
    this.editingindex = index;
    /* Deep copy so that a cancelled edit does not modify the row in the grid. */
    oGbThis.podforwardeddetailemptyrecord = JSON.parse(JSON.stringify(rec));
    oGbThis.podforwardeddetailemptyrecord.LrDate = oGbThis.toIsoDate(oGbThis.podforwardeddetailemptyrecord.LrDate);
    oGbThis.podforwardeddetailemptyrecord.PodCreationDate = oGbThis.toIsoDate(oGbThis.podforwardeddetailemptyrecord.PodCreationDate);
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.podforwardeddetailemptyrecord, 'PodToLrHead', 'LrNo');
    /* Keep the LR of the edited row selectable in the combo dialog. */
    oGbThis.RefreshSelectedLrRowIds(index);
    oGbThis.clearScreenMessage();
  }
  removeDetail(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodForwardedDetails)
    oGbThis.RefreshSelectedLrRowIds();
  }
  deletedetailrecord(index: number) {
    const aDetails = oGbThis.oDataEntity.PodForwardedDetails;
    const bWasEditing = oGbThis.editingindex != null;
    const nCountBefore = aDetails.length;

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, aDetails);

    if (bWasEditing) {
      if (oGbThis.editingindex === index) {
        oGbThis.cancelDetailEdit();
        return;
      }
      /* A not-yet-saved row is physically removed, so later indexes shift by one. */
      if (aDetails.length < nCountBefore && oGbThis.editingindex > index) {
        oGbThis.editingindex--;
      }
    }

    oGbThis.RefreshSelectedLrRowIds();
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


  ManagePreSaveValidation(): string {

    let msg = "";

    const head = oGbThis.oDataEntity.PodForwardedHead;

    if (!head.ForwardedDate) {
      msg += "\n● Forwarded Date is required.";
    }

    if (!head.PodToBranch.Text) {
      msg += "\n● To Branch is required.";
    }
    if (head.PodToBranch.Code == oGbThis.oLogisticSessionData.LoginBranch.Code) {
      msg += "\n● To Branch and Login branch should not be same.";
    }
    const lrList = oGbThis.oDataEntity.PodForwardedDetails;

    if (!lrList || lrList.length === 0) {
      msg += "\n● At least one LR entry is required.";
    }
    else {

      const activeList = lrList.filter(detail =>
        detail?.DataState?.DBAction != 3
      );

      if (activeList.length === 0) {
        msg += "\n● At least one active LR entry is required.";
      }

      /* Compare only the date part (time is ignored). The POD creation date of every
         individual LR is used instead of the last selected LR. */
      const aDateErrors: string[] = [];
      activeList.forEach((detail: any) => {
        const sError = oGbThis.getForwardedDateValidationMessage(
          detail?.PodToLrHead?.Text || '', head?.ForwardedDate, detail?.PodCreationDate
        );
        if (sError && aDateErrors.indexOf(sError) === -1) {
          aDateErrors.push(sError);
        }
      });

      aDateErrors.forEach(sError => {
        msg += `\n● ${sError}.`;
      });
    }

    return msg.trim();
  }




  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DOCUMENT_SENT':
        const DOCUMENT_SENT = oGbThis.oAppDataLists.DOCUMENT_SENT.find(
          (option) => option.Code === oGbThis.oDataEntity.PodForwardedHead?.TransportMode.Code
        );
        if (DOCUMENT_SENT) {
          oGbThis.oDataEntity.PodForwardedHead.TransportMode.Text = DOCUMENT_SENT.Text;
        }
        console.log('Transport Mode', oGbThis.oDataEntity.PodForwardedHead?.TransportMode.Code, oGbThis.oDataEntity.PodForwardedHead.TransportMode.Text);
        break;

      default:
    }
  }






  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    console.log('getTollTaxDetailEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DOCUMENT_SENT",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_PODFWD', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log(oGbThis.oDataEntity, "yo");


      oGbThis.sDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PodForwardedDetailEmptyRecord"]);
      oGbThis.podforwardeddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

      console.log(oGbThis.podforwardeddetailemptyrecord)

      /* Make every date returned by the API/JSON ISO based, so the date inputs and
         the validation always get a predictable value (whatever the server culture). */
      oGbThis.normalizeLoadedEntity();

      // after data fetch
      oGbThis.originalForwarded = !!oGbThis.oDataEntity?.PodForwardedHead?.Forwarded;

      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.PodForwardedHead.ForwardedDate = oGbThis.toIsoDate(new Date());

        oGbThis.oDataEntity.PodForwardedHead.PodByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.PodForwardedHead.PodByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.PodForwardedHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.PodForwardedHead.CreatedBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

        oGbThis.oDataEntity.PodForwardedHead.PodFromBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.PodForwardedHead.PodFromBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

        oGbThis.lIsEditMode = false;


      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
        // oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.PodForwardedHead.UpdatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.PodForwardedHead.UpdatedBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

        oGbThis.lIsEditMode = true;

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      // sLoadMsg = (lIsNewEntity) ? "Please enter Pod data to create new Route entry" : "Existing Pod data loaded on page";
    });
  }


}

let ManageMsgPanel: any = {};
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    /* The icon and colours are rendered by the template (ngClass + data-xtype). */
    $('p.msg-panel').attr('data-xtype', sMsgType);
  }
}
