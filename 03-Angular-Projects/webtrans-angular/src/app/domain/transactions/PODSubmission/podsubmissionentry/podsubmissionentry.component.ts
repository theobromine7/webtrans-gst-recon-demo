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

let sGbComponentId = 'LGT_PODSUB';
let oGbThis: any;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-podsubmissionentry',
  templateUrl: './podsubmissionentry.component.html',
  styleUrls: ['./podsubmissionentry.component.css']
})
export class PodsubmissionentryComponent implements OnInit {

  @ViewChildren('LrNo,PodParty,Sender,Receiver', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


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

  podsubmissiondetailemptyrecord: any;
  lPageDataLoaded: Promise<boolean>;
  sUxMsg: any;
  oDataEntity: any;
  nComboSetupStage: number = 0;
  podforwardeddetailemptyrecord: any;
  editingindex: number = null;
  entityRowId: string = null;
  legacySessionId: any = null;
  sDetailEmptyRecord: any;
  originalSubmitted: boolean = false;
  selectedLrRowIds: string = "";
  LRFWDDateValidation: any;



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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PodSubmissionHead)) {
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
      case 'SelectLRNoPodSub':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';
        break;
      case 'SelectSender':
        break;
      case 'SelectReceiver':
        break;
      case 'SelectPodFromBr':
        break;
      case 'SelectPodParty':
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
      case 'SelectLRNoPodSub':

        oGbThis.podsubmissiondetailemptyrecord.PodToLrHead.Code = aSelectedRecords[0].Code;
        oGbThis.podsubmissiondetailemptyrecord.PodToLrHead.Text = aSelectedRecords[0].Text;
        oGbThis.LRFWDDateValidation = aSelectedRecords[0].ForwardedDate;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.podsubmissiondetailemptyrecord, 'PodToLrHead', 'LrNo');

        // oGbThis.refreshSelectedLrRowIds();

        sComboTargetId = 'LrNo';
        break;
      case 'SelectSender':
        oGbThis.oDataEntity.PodSubmissionHead.SubmittedSender.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodSubmissionHead.SubmittedSender.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDataEntity.PodSubmissionHead.SubmittedReceiver.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodSubmissionHead.SubmittedReceiver.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;


      case 'SelectPodParty':
        oGbThis.oDataEntity.PodSubmissionHead.Party.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodSubmissionHead.Party.Text = aSelectedRecords[0].Text;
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



  editDetail(rec: any, index: number) {
    this.editingindex = index;
    oGbThis.podsubmissiondetailemptyrecord = { ...rec };

    oGbThis.RefreshSelectedLrRowIds();
    console.log(oGbThis.podsubmissiondetailemptyrecord, "yo inside edit");
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.podsubmissiondetailemptyrecord, 'PodToLrHead,SenderContact,ReceiverContact', 'LrNo,Sender,Receiver');

  }
  removeDetail(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodSubmissionDetails)

  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodSubmissionDetails);
    //oGbThis.calculateTDSAmount();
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

  // onCheckboxChange(event: Event): void {
  //   const isChecked = (event.target as HTMLInputElement).checked;
  //   this.oDataEntity.PodSubmissionHead.IsSubmitted = isChecked ? 1 : 0;
  // }

  get isSubmissionDisabled(): boolean {
    const head = oGbThis.oDataEntity?.PodSubmissionHead;

    return head?.RowId !== -1 && oGbThis.originalSubmitted;
  }

  get isSaveDisabled(): boolean {
    const head = oGbThis.oDataEntity?.PodSubmissionHead;

    // Disable ONLY if it was already forwarded earlier
    return head?.RowId !== -1 && oGbThis.originalSubmitted;
  }

  //   get isSaveDisabled(): boolean {
  //   const head = oGbThis.oDataEntity?.PodSubmissionHead;

  //   const isSubmitted = head?.IsSubmitted == 1 || head?.IsSubmitted === true;

  //   return head?.RowId > -1 && isSubmitted;
  // }




  refreshSelectedLrRowIds1(): void {
    const ids: string[] = [];

    for (let i = 0; i < oGbThis.oDataEntity.PodSubmissionDetails.length; i++) {
      const row = oGbThis.oDataEntity.PodSubmissionDetails[i];

      if (
        row &&
        row.PodToLrHead &&
        row.PodToLrHead.Code
      ) {
        ids.push(row.PodToLrHead.Code.toString());
      }
    }

    oGbThis.selectedLrRowIds = ids.join(',');
    console.log('selectedLrRowIds updated:', oGbThis.selectedLrRowIds);
  }

  RefreshSelectedLrRowIds(): void {
    const ids: string[] = [];
    if (!oGbThis.oDataEntity || !oGbThis.oDataEntity.PodSubmissionDetails) {
      oGbThis.selectedLrRowIds = '';
      return;
    }

    for (let i = 0; i < oGbThis.oDataEntity.PodSubmissionDetails.length; i++) {
      const row = oGbThis.oDataEntity.PodSubmissionDetails[i];

      // Ignore deleted rows (DBAction === 3)
      if (
        row &&
        (!row.DataState || row.DataState.DBAction !== 3) &&
        row.PodToLrHead &&
        row.PodToLrHead.Code
      ) {
        ids.push(row.PodToLrHead.Code.toString());
      }
    }

    oGbThis.selectedLrRowIds = ids.join(',');

    console.log('selectedLrRowIds updated:', oGbThis.selectedLrRowIds);
  }


  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    const invalidField = oGbThis.ManagePreSaveValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);


    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          let sRoutePath: string = "/PodSubmissionentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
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
    let sRoutePath: string = "PodSubmissionentry";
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
  onClickBackToPodSubmissionList($event: any) {
    let sRoutePath: string = "PodSubmissionlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );
  }

  addDetail() {

    const invalidField = oGbThis.ManagePreSaveDetailValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }

    if (oGbThis.editingindex == null) {

      oGbThis.oDataEntity.PodSubmissionDetails.push({ ...oGbThis.podsubmissiondetailemptyrecord });

    } else {
      oGbThis.oDataEntity.PodSubmissionDetails[oGbThis.editingindex] = {
        ...oGbThis.podsubmissiondetailemptyrecord
      };
    }

    oGbThis.RefreshSelectedLrRowIds();

    oGbThis.podsubmissiondetailemptyrecord =
      JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

    oGbThis.oComboDialogService.clearComboTexts('LrNo');
    this.editingindex = null;

  }

  ManagePreSaveDetailValidation(): string {

    let msg = "";

    const detail = oGbThis.podsubmissiondetailemptyrecord;

    if (!detail || !detail.PodToLrHead || !detail.PodToLrHead.Text) {
      msg += "\n● Please select LR No.";
    }

    return msg.trim();
  }


  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    console.log('getTollTaxDetailEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching oApiResponse", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oDataEntity", oGbThis.oDataEntity);

      oGbThis.sDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PodSubmissionDetailEmptyRecord"]);
      oGbThis.podsubmissiondetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

      console.log(oGbThis.podsubmissiondetailemptyrecord);

      // after data fetch
      oGbThis.originalSubmitted = !!oGbThis.oDataEntity?.PodSubmissionHead?.IsSubmitted;
      console.log("oGbThis.originalSubmitted", oGbThis.originalSubmitted);
      if (oGbThis.oDataEntity.PodSubmissionHead.PodSubmissionDate) {
        oGbThis.oDataEntity.PodSubmissionHead.PodSubmissionDate =
          oGbThis.oDataEntity.PodSubmissionHead.PodSubmissionDate.split('T')[0];
      }

      if (oGbThis.oDataEntity.PodSubmissionHead?.ForwardedDate) {
        oGbThis.oDataEntity.PodSubmissionHead.ForwardedDate =
          oGbThis.oDataEntity.PodSubmissionHead.ForwardedDate.split('T')[0];
      }
      if (oGbThis.oDataEntity.PodSubmissionHead?.ReceivedDate) {
        oGbThis.oDataEntity.PodSubmissionHead.ReceivedDate =
          oGbThis.oDataEntity.PodSubmissionHead.ReceivedDate.split('T')[0];
      }


      if (sGbEntityRowId == '-1') {
        const today = new Date();
        const formattedDate = today.toISOString().split('T')[0];

        oGbThis.oDataEntity.PodSubmissionHead.PodSubmissionDate = formattedDate;
        // oGbThis.oDataEntity.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.CreateDate= oGbThis.Currentdatetime;

      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
        // oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }

  ManagePreSaveValidation(): string {

    let msg = "";

    const head = oGbThis.oDataEntity.PodSubmissionHead;

    // --- Required Checks ---

    if (!head.PodSubmissionDate) {
      msg += "\n● Submission Date is required.";
    }

    // --- Validate LR child entries ---

    const lrList = oGbThis.oDataEntity.PodSubmissionDetails;

    if (!lrList || lrList.length === 0) {
      msg += "\n● At least one LR entry is required.";
    }
    else {

      // Count only active (non-deleted) records
      const activeList = lrList.filter(detail =>
        detail?.DataState?.DBAction != 3
      );

      if (activeList.length === 0) {
        msg += "\n● At least one active LR entry is required.";
      }

      // --- NEW VALIDATION: Submission Date >= LRcreateDate ---


      activeList.forEach((detail: any, index: number) => {

        if (oGbThis.LRFWDDateValidation && head?.PodSubmissionDate) {
          const LrForwardedDate = new Date(oGbThis.LRFWDDateValidation);
          const SubmissiondDate = new Date(head.PodSubmissionDate);

          if (SubmissiondDate < LrForwardedDate) {
            msg += `POD Submission Date should not be less than POD Forwarded Date `;
          }
        }
      });



    }

    return msg.trim();
  }

  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
}

let ManageMsgPanel: any = {};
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
