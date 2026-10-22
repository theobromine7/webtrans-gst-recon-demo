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
  selectedLrRowIds: string = "";
  oDataEntity: any;
  nComboSetupStage: number = 0;
  podforwardeddetailemptyrecord: any;
  lIsEditMode: boolean = false;
  originalForwarded: boolean = false;
  LRCreationDateValidation: any;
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

        oGbThis.podforwardeddetailemptyrecord.PodToLrHead.Code = aSelectedRecords[0].Code;
        oGbThis.podforwardeddetailemptyrecord.PodToLrHead.Text = aSelectedRecords[0].Text;
        oGbThis.LRCreationDateValidation = aSelectedRecords[0].PODcreationDate;
        oGbThis.podforwardeddetailemptyrecord.LrDate = aSelectedRecords[0].LrDate;

        oGbThis.podforwardeddetailemptyrecord.BillingParty.Code = aSelectedRecords[0].BillingParty_Code;
        oGbThis.podforwardeddetailemptyrecord.BillingParty.Text = aSelectedRecords[0].BillingParty_Text;

        oGbThis.podforwardeddetailemptyrecord.Consignor.Code = aSelectedRecords[0].Consignor_Code;
        oGbThis.podforwardeddetailemptyrecord.Consignor.Text = aSelectedRecords[0].Consignor_Text;

        oGbThis.podforwardeddetailemptyrecord.Consignee.Code = aSelectedRecords[0].Consignee_Code;
        oGbThis.podforwardeddetailemptyrecord.Consignee.Text = aSelectedRecords[0].Consignee_Text;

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
    oGbThis.addDebugInfo(sShowInDebug);

  }

  onFormChangeEvent(oEvent: any) {
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  refreshSelectedLrRowIds1(): void {
    const ids: string[] = [];
    for (let i = 0; i < oGbThis.oDataEntity.PodForwardedDetails.length; i++) {
      const row = oGbThis.oDataEntity.PodForwardedDetails[i];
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
    if (!oGbThis.oDataEntity || !oGbThis.oDataEntity.PodForwardedDetails) {
      oGbThis.selectedLrRowIds = '';
      return;
    }

    for (let i = 0; i < oGbThis.oDataEntity.PodForwardedDetails.length; i++) {
      const row = oGbThis.oDataEntity.PodForwardedDetails[i];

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
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }
    oGbThis.isSubmitting = true;

    console.log("Inside Save", oGbThis.oDataEntity);
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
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
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          let sRoutePath: string = "/PodForwardingentry";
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
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }

    if (oGbThis.editingindex == null) {
      // New record
      oGbThis.oDataEntity.PodForwardedDetails.push({
        ...oGbThis.podforwardeddetailemptyrecord,
      });
    } else {
      // Editing existing record
      oGbThis.oDataEntity.PodForwardedDetails[oGbThis.editingindex] = {
        ...oGbThis.podforwardeddetailemptyrecord,
      };
    }
    oGbThis.RefreshSelectedLrRowIds();

    // Reset after add/edit
    oGbThis.podforwardeddetailemptyrecord =
      JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

    oGbThis.oComboDialogService.clearComboTexts('LrNo');
    oGbThis.editingindex = null;
  }

  ManagePreSaveDetailValidation(): string {

    let msg = "";

    const detail = oGbThis.podforwardeddetailemptyrecord;

    if (!detail || !detail.PodToLrHead || !detail.PodToLrHead.Text) {
      msg += "\n● Please select LR No.";
    }

    return msg.trim();
  }



  editDetail(rec: any, index: number) {
    this.editingindex = index;
    oGbThis.podforwardeddetailemptyrecord = { ...rec };
    oGbThis.RefreshSelectedLrRowIds();
    console.log("podforwardeddetailemptyrecord", oGbThis.podforwardeddetailemptyrecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.podforwardeddetailemptyrecord, 'PodToLrHead', 'LrNo');

  }
  removeDetail(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodForwardedDetails)
    oGbThis.RefreshSelectedLrRowIds();
  }
  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodForwardedDetails);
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

      //  VALIDATION LOGIC


      activeList.forEach((detail: any, index: number) => {

        if (oGbThis.LRCreationDateValidation && head?.ForwardedDate) {
          const creationDate = new Date(oGbThis.LRCreationDateValidation);
          const forwardedDate = new Date(head.ForwardedDate);

          if (forwardedDate < creationDate) {
            msg += `POD Forwarded Date should not be less than POD Creation Date `;
          }
        }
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

      // after data fetch
      oGbThis.originalForwarded = !!oGbThis.oDataEntity?.PodForwardedHead?.Forwarded;


      if (oGbThis.oDataEntity.PodForwardedHead?.ForwardedDate) {
        oGbThis.oDataEntity.PodForwardedHead.ForwardedDate =
          oGbThis.oDataEntity.PodForwardedHead.ForwardedDate.split('T')[0];
      }
      if (oGbThis.oDataEntity.PodForwardedHead?.ReceivedDate) {
        oGbThis.oDataEntity.PodForwardedHead.ReceivedDate =
          oGbThis.oDataEntity.PodForwardedHead.ReceivedDate.split('T')[0];
      }
      if (sGbEntityRowId == '-1') {
        const today = new Date();
        const formattedDate = today.toISOString().split('T')[0]; // yyyy-MM-dd format for input[type="date"]
        oGbThis.oDataEntity.PodForwardedHead.ForwardedDate = formattedDate;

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

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass("fa fa-times-circle");

    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass("fa fa-info-circle");
    }
  }
}
