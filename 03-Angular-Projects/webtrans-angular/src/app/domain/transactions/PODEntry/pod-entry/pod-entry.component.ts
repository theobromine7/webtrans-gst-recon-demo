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
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';
import { MatDialog } from '@angular/material/dialog';

let sGbComponentId = 'LGT_POD_ENTRY';
let oGbThis: any;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-pod-entry',
  templateUrl: './pod-entry.component.html',
  styleUrls: ['./pod-entry.component.css'],
})
export class PodEntryComponent implements OnInit {
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public dialog: MatDialog,
  ) { }

  editingindex: number = null;
  @ViewChildren('pod2lrh,Sender,Receiver,DsHeadTobranch,User,Reason', { read: ElementRef, }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef;
  entityRowId: string = null;
  //legacySessionId: any = null;
  sDetailEmptyRecord: any;
  oDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //sUxMsg: any;
  selectedLrRowIds: string = '';
  oDataEntity: any;
  podEntrydetailemptyrecord: any;
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';

  selectedFiles: File[] = [];
  // Files chosen per LR, held in memory and only uploaded when the user clicks Save.
  // Keyed by LR number (CN ID) which is what uploadPods() uploads against.
  pendingUploads: { [lrNo: string]: File[] } = {};
  LRCreationDateValidation: any;

  // isPODUpload: boolean = false;



  ngOnInit(): void {
    oGbThis = this;

    console.log('sessiondata', oGbThis.oLogisticSessionData);

    oGbThis.oActivatedRoute.queryParams.subscribe((params) => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getEntryPageData();
  }

  formatDateTimeLocal(date: any): string {
    if (!date) return '';

    const d = new Date(date);

    const year = d.getFullYear();
    const month = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    const hours = String(d.getHours()).padStart(2, '0');
    const minutes = String(d.getMinutes()).padStart(2, '0');

    return `${year}-${month}-${day}T${hours}:${minutes}`;
  }

  ///combo//
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.PodEntryHead,
      )
    ) {
      sLoadMsg = 'Please enter data to create new entry ';
    } else {
      sLoadMsg = 'Selected record is open, data can be modified and saved';
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectLRNoPodEntry':
        // if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectLRNoPodEntry')) {
        //   oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        // }   

        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';
        break;
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }


    switch (sSearchDataConfigId) {
      case 'SelectLRNoPodEntry':
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Text = aSelectedRecords[0].Text;
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Code = aSelectedRecords[0].Code;
        oGbThis.LRCreationDateValidation = aSelectedRecords[0].CreationDate;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'PODlrTolrHead', 'pod2lrh', // input id
        );
        //oGbThis.RefreshSelectedLrRowIds();

        sComboTargetId = 'pod2lrh';
        break;

      case 'SelectSender':
        oGbThis.oDetailEmptyRecord.Sender.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Sender.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDetailEmptyRecord.Receiver.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Receiver.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;

      case 'SelectUserForPODEntry':
        oGbThis.oDetailEmptyRecord.User.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.User.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'User';
        break;

      case 'SelectReasonForPODEntry':
        oGbThis.oDetailEmptyRecord.Reason.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Reason.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Reason';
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

  // refreshSelectedLrRowIds(): void {
  //   const ids: string[] = [];

  //   for (let i = 0; i < oGbThis.oDataEntity.PodEntryDetail.length; i++) {
  //     const row = oGbThis.oDataEntity.PodEntryDetail[i];

  //     if (row && row.PODlrTolrHead && row.PODlrTolrHead.Code) {
  //       ids.push(row.PODlrTolrHead.Code.toString());
  //     }
  //   }

  //   oGbThis.selectedLrRowIds = ids.join(',');
  //   console.log('selectedLrRowIds updated:', oGbThis.selectedLrRowIds);
  // }

  RefreshSelectedLrRowIds(): void {
    const ids: string[] = [];

    if (!oGbThis.oDataEntity || !oGbThis.oDataEntity.PodEntryDetail) {
      oGbThis.selectedLrRowIds = '';
      return;
    }

    for (let i = 0; i < oGbThis.oDataEntity.PodEntryDetail.length; i++) {
      const row = oGbThis.oDataEntity.PodEntryDetail[i];

      // Ignore deleted rows (DBAction === 3)
      if (
        row &&
        (!row.DataState || row.DataState.DBAction !== 3) &&
        row.PODlrTolrHead &&
        row.PODlrTolrHead.Code
      ) {
        ids.push(row.PODlrTolrHead.Code.toString());
      }
    }

    oGbThis.selectedLrRowIds = ids.join(',');

    console.log('selectedLrRowIds updated:', oGbThis.selectedLrRowIds);
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {



      case 'SelectLRNoPodEntry':
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Text = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Code = oEmptyFk;

        sFieldName = 'pod2lrh';
        break;

      case 'SelectSender':
        oGbThis.oDetailEmptyRecord.Sender.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.Sender.Text = oEmptyFk;
        sFieldName = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDetailEmptyRecord.Receiver.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.Receiver.Text = oEmptyFk;
        sFieldName = 'Receiver';
        break;


      case 'SelectUserForPODEntry':
        oGbThis.oDetailEmptyRecord.User.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.User.Text = oEmptyFk;
        sFieldName = 'User';
        break;

      case 'SelectReasonForPODEntry':
        oGbThis.oDetailEmptyRecord.Reason.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.Reason.Text = oEmptyFk;
        sFieldName = 'Reason';
        break;
      default:
    }

    return oPageFkFieldsKeys;
  }

  getEntryPageData(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        let lIsNewEntity: boolean = false,
          sLoadMsg: string = '';

        // let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
        let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
        oGbThis.oLogisticSessionData = oRefinedSessionData;

        console.log('fetching', oApiResponse);
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        console.log('oAppDataLists', oGbThis.oAppDataLists);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["PODEntryDataEntity"]);

        oGbThis.sDetailEmptyRecord =
          oApiResponse.DataOutPackets['PODEntryDetailEmptyRecord'];
        oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);

        console.log('oDataEntity', oGbThis.oDataEntity);
        console.log('oDetailEmptyRecord', oGbThis.oDetailEmptyRecord);


        // if (oGbThis.oDataEntity.PodEntryHead?.DsDate) {
        //   oGbThis.oDataEntity.PodEntryHead.DsDate =
        //     oGbThis.formatDateTimeLocal(oGbThis.oDataEntity.PodEntryHead.DsDate);
        // }


        if (sGbEntityRowId == '-1') {
          const today = new Date();
          const formatDate = (date: Date): string => {
            return date.toISOString().slice(0, 16); // yyyy-MM-ddTHH:mm
          };
          if (!oGbThis.oDataEntity.PodEntryHead)
            oGbThis.oDataEntity.PodEntryHead = {};

          if (!oGbThis.oDataEntity.PodEntryHead.DsDate) {
            oGbThis.oDataEntity.PodEntryHead.DsDate = formatDate(today);
          }

          if (!oGbThis.oDetailEmptyRecord)
            oGbThis.oDetailEmptyRecord = {};

          if (!oGbThis.oDetailEmptyRecord.DelDate) {
            oGbThis.oDetailEmptyRecord.DelDate = formatDate(today);
          }

           if (!oGbThis.oDetailEmptyRecord.ArrivalDate) {
            oGbThis.oDetailEmptyRecord.ArrivalDate = formatDate(today);
          }


          lIsNewEntity = true;

          const defaultOption = oGbThis.oAppDataLists.LR_OPS_STATUS.find(option => option.Text === 'Delivered');
          if (defaultOption) {
            oGbThis.oDetailEmptyRecord.PODStatus.Code = defaultOption.Code;
            //  oGbThis.oDetailEmptyRecord.PODStatus = defaultOption.Text;
            oGbThis.onApplistDropchange('LR_OPS_STATUS');

          }


          // oGbThis.setDefaultPODStatus();

          oGbThis.oDataEntity.PodEntryHead.DsHeadTobranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
          // oGbThis.oDataEntity.CreateDate= oGbThis.Currentdatetime;
        } else {
          //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
          // oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
          // oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;
          oGbThis.setDefaultPODStatus();
        }

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      },
    );
  }
  setDefaultPODStatus() {
    const defaultOption = oGbThis.oAppDataLists.LR_OPS_STATUS.find(option => option.Text === 'Delivered');
    if (defaultOption) {
      oGbThis.oDetailEmptyRecord.PODStatus.Code = defaultOption.Code;
      //oGbThis.oDetailEmptyRecord.PODStatus = defaultOption.Text;
      oGbThis.onApplistDropchange('LR_OPS_STATUS');

    }
    console.log('Default POD Status:', oGbThis.oDetailEmptyRecord.PODStatus);
  }


  isSubmitting: boolean = false;
  async onSubmitForm(oEvent: any): Promise<void> {
    if (oGbThis.isSubmitting) {
      return;
    }

    const invalidField = oGbThis.ManagePreSaveValidation();
    if (invalidField !== '') {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }

    if (!confirm('Are you sure you want to Save Entry?')) {
      return;
    }

    oGbThis.isSubmitting = true;

    // Upload the files stashed against each LR now (deferred from file selection).
    const lUploadOk = await oGbThis.uploadPendingFiles();
    if (!lUploadOk) {
      oGbThis.isSubmitting = false;
      return;
    }

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);

    // Check if at least one record is not marked as delete (DBAction !== 3)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
          // oGbThis.oUxMsgService.showUxMessage('error', oApiResponse.ErrorMsg, oGbThis);

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          let sRoutePath: string = "/podEntry";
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

  /**
   * Uploads all files stashed in pendingUploads (one entry per LR).
   * Returns false and shows an error if any upload fails, so Save can abort.
   */
  async uploadPendingFiles(): Promise<boolean> {
    const aLrNos = Object.keys(oGbThis.pendingUploads);

    for (const sLrNo of aLrNos) {
      const aFiles = oGbThis.pendingUploads[sLrNo];
      if (!aFiles || !aFiles.length) {
        continue;
      }

      const oResult = await oGbThis.oRafaiMimetypeHandlar.uploadPods(aFiles, sLrNo);

      if (!oResult.success) {
        ManageMsgPanel.showScreenMessage('error', `POD upload failed for LR ${sLrNo}: ${oResult.message}`, oGbThis);
        return false;
      }

      // Flag the matching detail row so IsPODUpload is persisted with the entity.
      const oMatchedRow = (oGbThis.oDataEntity?.PodEntryDetail || []).find(
        (row: any) => row?.PODlrTolrHead?.Text === sLrNo
      );
      if (oMatchedRow) {
        oMatchedRow.IsPODUpload = true;
      }
    }

    // All uploads succeeded - clear the queue so a re-Save doesn't re-upload.
    oGbThis.pendingUploads = {};
    return true;
  }


  addDetail() {
    const invalidField = oGbThis.ManagePreSaveDetailValidation();

    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      return;
    }

    const detail = oGbThis.oDetailEmptyRecord;

    const existingIndex = oGbThis.oDataEntity.PodEntryDetail.findIndex(
      (record) => record.RowId === detail.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...detail };
      newRecord.RowId =
        newRecord.RowId || oGbThis.oDataEntity.PodEntryDetail.length + 1;

      oGbThis.oDataEntity.PodEntryDetail.push(newRecord);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      oGbThis.oDataEntity.PodEntryDetail[existingIndex] = { ...detail };

      // IMPORTANT (fix for update validation/UI refresh)
      oGbThis.oDataEntity.PodEntryDetail = [
        ...oGbThis.oDataEntity.PodEntryDetail,
      ];
    }

    // Stash the chosen files against this LR so they can be uploaded on Save.
    const sLrNo = detail?.PODlrTolrHead?.Text;
    if (sLrNo && oGbThis.selectedFiles.length > 0) {
      oGbThis.pendingUploads[sLrNo] = oGbThis.selectedFiles;
    }

    oGbThis.RefreshSelectedLrRowIds();
    // Reset form
    oGbThis.oDetailEmptyRecord = JSON.parse(this.sDetailEmptyRecord);


    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'PODlrTolrHead', 'pod2lrh');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'User', 'User');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Reason', 'Reason');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Sender', 'Sender');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Receiver', 'Receiver');

    oGbThis.setDefaultPODStatus();

    // Clear file input after adding LR
    if (oGbThis.fileInputBulk) {
      oGbThis.fileInputBulk.nativeElement.value = '';
    }

    oGbThis.selectedFiles = [];
  }

  ManagePreSaveDetailValidation(): string {
    const detail = oGbThis.oDetailEmptyRecord;

    // --- Required Fields ---
    const requiredFields = [
      { value: detail?.PODlrTolrHead?.Text, name: 'LR No' },
      { value: detail?.DelDate, name: 'Delivery Date' },
      { value: detail?.PODStatus?.Text, name: 'Status' }
    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // --- File Upload Mandatory Validation ---
    // if (!detail?.IsPODUpload) {
    //   messages += `POD File Upload, `;
    // }
    // --- Date Validations ---
    // --- LR Creation Date Validation ---
    if (oGbThis.LRCreationDateValidation && detail?.ArrivalDate) {
      const creationDate = new Date(oGbThis.LRCreationDateValidation);
      const arrivalDate = new Date(detail.ArrivalDate);

      if (arrivalDate < creationDate) {
        messages += `Arrival Date should not be less than LR Creation Date, `;
      }
    }
    if (detail?.ArrivalDate && detail?.DelDate) {
      const arrivalDate = new Date(detail.ArrivalDate);
      const deliveryDate = new Date(detail.DelDate);

      // Arrival Date must be less than or equal to Delivery Date
      if (arrivalDate > deliveryDate) {
        messages += `Delivery Date should be less than to Arrival Date(Also Please check time for same Date), `;
      }
    }

    // --- Acknowledgement Validation ---
    if (detail?.IsAcknoldged) {
      if (!detail?.AcknoldgedDate) {
        messages += `Acknowledgement Date, `;
      } else if (detail?.DelDate) {
        const ackDate = new Date(detail.AcknoldgedDate);
        const deliveryDate = new Date(detail.DelDate);

        if (ackDate < deliveryDate) {
          messages += `Acknowledgement Date should not be less than Delivery Date, `;
        }
      }
    }

    // Clean trailing comma
    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
  }

  ManagePreSaveValidation(): string {
    let messages = '';

    const head = oGbThis.oDataEntity.PodEntryHead;

    // --- Header Required Fields ---
    const requiredFields = [
      { value: head?.DsDate, name: 'DS Date' }
    ];

    messages += requiredFields.reduce((msg, field) => {
      if (!field.value) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // --- Detail List Validation ---
    const lrList = oGbThis.oDataEntity.PodEntryDetail;

    if (
      !Array.isArray(lrList) ||
      !lrList.some((detail: any) => detail?.DataState?.DBAction != 3)
    ) {
      messages += 'At least one active LR entry is required, ';
    }

    // --- Row-wise Validation ---
    lrList.forEach((detail: any, index: number) => {
      const rowNo = index + 1;

      // POD Upload Validation
      // if (!detail?.IsPODUpload) {
      //   messages += `POD not uploaded (Row ${rowNo}), `;
      // }

      // Date Validation
      if (detail?.ArrivalDate && detail?.DelDate) {
        const arrivalDate = new Date(detail.ArrivalDate);
        const deliveryDate = new Date(detail.DelDate);

        if (arrivalDate > deliveryDate) {
          messages += `Arrival should not be greater than Delivery (Row ${rowNo}), `;
        }
      }

      // Acknowledgement Validation
      if (detail?.IsAcknoldged) {
        if (!detail?.AcknoldgedDate) {
          messages += `Acknowledgement Date (Row ${rowNo}), `;
        } else if (detail?.DelDate) {
          const ackDate = new Date(detail.AcknoldgedDate);
          const deliveryDate = new Date(detail.DelDate);

          if (ackDate < deliveryDate) {
            messages += `Acknowledgement Date should not be less Delivery (Row ${rowNo}), `;
          }
        }
      }
    });

    // Clean trailing comma AFTER loop
    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
  }



  getFilteredDeviceTypes() {
    return oGbThis.oAppDataLists.LR_OPS_STATUS.filter(option => option.Text !== 'Booking'
      && option.Text !== 'Dispatched' && option.Text !== 'Unloaded' && option.Text !== 'Cancelled'
      && option.Text !== 'Crossing' && option.Text !== 'Closed' && option.Text !== 'Link to GDM'
      && option.Text !== 'LINK TO TRANSFER' && option.Text !== 'Indent Initiated' && option.Text !== 'Accepted'
      && option.Text !== 'Rejected' && option.Text !== 'Delivery Planned' && option.Text !== 'Returned'

    );
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = 'podEntry';
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams: {
            LegacySessionId: sGbLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        });
      });
  }

  onClickBackToPodList(oEvent: any) {
    let sRoutePath: string = 'podList';
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams: { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null,
    });
  }






  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.PodEntryDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );
    console.log("oGbThis.oDataEntity.PodEntryDetail", oGbThis.oDataEntity.PodEntryDetail)

    if (recordToEdit) {
      oGbThis.oDetailEmptyRecord = { ...recordToEdit };

      oGbThis.RefreshSelectedLrRowIds(); // ADD THIS
      console.log("oGbThis.oDetailEmptyRecord", oGbThis.oDetailEmptyRecord)
      // const statusObj = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
      //   (opt: any) => opt.Code === oGbThis.oDetailEmptyRecord.PODStatus?.Code
      // );

      // if (statusObj) {
      //   oGbThis.oDetailEmptyRecord.PODStatus = statusObj;
      // }
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'PODlrTolrHead', 'pod2lrh');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'User', 'User');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Reason', 'Reason');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Sender', 'Sender');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Receiver', 'Receiver');


    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  deletedetailrecord(index: number) {
    // Drop any pending (not-yet-uploaded) files stashed for this LR.
    const sLrNo = oGbThis.oDataEntity.PodEntryDetail[index]?.PODlrTolrHead?.Text;
    if (sLrNo && oGbThis.pendingUploads[sLrNo]) {
      delete oGbThis.pendingUploads[sLrNo];
    }

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodEntryDetail);
    //oGbThis.calculateTDSAmount();
    oGbThis.RefreshSelectedLrRowIds();
  }

  // removeDetail(index: number) {
  //   oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
  //     index,
  //     oGbThis.oDataEntity.PodEntryDetail,
  //   );
  //   oGbThis.RefreshSelectedLrRowIds();
  // }
  // onCheckboxChange(event: Event): void {
  //   const isChecked = (event.target as HTMLInputElement).checked;
  //   this.oDataEntity.PodEntryHead.Forwarded = isChecked ? 1 : 0;
  // }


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

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'LR_OPS_STATUS':
        const LR_OPS_STATUS = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
          (option) => option.Code === oGbThis.oDetailEmptyRecord.PODStatus.Code,
        );
        if (LR_OPS_STATUS) {
          oGbThis.oDetailEmptyRecord.PODStatus.Text = LR_OPS_STATUS.Text;
        }

        console.log("oGbThis.oDetailEmptyRecord.PODStatus.Text", oGbThis.oDetailEmptyRecord.PODStatus.Text);
        break;



      default:
    }
  }

  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;

    if (input.files && input.files.length > 0) {
      const cnId = oGbThis.oDetailEmptyRecord?.PODlrTolrHead?.Text;

      // LR must be selected first so we know which LR to stash the files against.
      if (!cnId) {
        ManageMsgPanel.showScreenMessage('error', 'Please select LR before choosing files.', oGbThis);
        input.value = '';
        oGbThis.selectedFiles = [];
        return;
      }

      // Do NOT upload here. Just hold the files; they get uploaded on Save.
      oGbThis.selectedFiles = Array.from(input.files);
      console.log('Selected files (pending upload on Save):', oGbThis.selectedFiles);
    }
  }

  async handleFileUpload(files: File[], rowData: any): Promise<void> {
    if (!files || !files.length) return;

    this.isSubmitting = true;

    try {
      const cnId = rowData?.['CN ID'];

      if (!cnId) {
        ManageMsgPanel.showScreenMessage('error', 'Please select LR before uploading file.', this);
        return;
      }

      // ✅ Call new service method
      const result = await this.oRafaiMimetypeHandlar.uploadPods(files, cnId);

      if (!result.success) {
        console.error("Upload error:", result.message);
        ManageMsgPanel.showScreenMessage('error', result.message, this);
      } else {

        // ✅ IMPORTANT: Set flag PER LR (same as your old logic)
        const lrList = this.oDataEntity?.PodEntryDetail || [];

        const matchedRow = lrList.find((row: any) =>
          row?.PODlrTolrHead?.Text === cnId
        );

        if (matchedRow) {
          matchedRow.IsPODUpload = true;
        }

        // ✅ Also set for current entry
        this.oDetailEmptyRecord.IsPODUpload = true;

        console.log("POD uploaded for LR:", cnId);

        // ✅ Dialog
        this.oComboDialogService.openInfoDialog('Save', 'Save Status', result.message, ['ok'])
          .afterClosed().subscribe(() => {

            console.log("✅ Files uploaded:", result.message);

            ManageMsgPanel.showScreenMessage('info', result.message, this);

            // ✅ Clear file input
            this.selectedFiles = [];

            if (this.fileInputBulk) {
              this.fileInputBulk.nativeElement.value = '';
            }

          });
      }

    } catch (err) {
      console.error("Unexpected upload error:", err);
      ManageMsgPanel.showScreenMessage('error', "Unexpected upload error", this);
    } finally {
      this.isSubmitting = false;
    }
  }



  showPOD(detail: any) {

    const docNumber = detail?.PODlrTolrHead?.Text;

    if (!docNumber) {
      ManageMsgPanel.showScreenMessage('error', "Please select LR first", oGbThis);
      return;
    }

    this.oRafaiMimetypeHandlar.GetPods(docNumber)
      .then((result) => {

        if (!result.success) {
          ManageMsgPanel.showScreenMessage('error', result.errorMsg || "No POD found", oGbThis);
          return;
        }

        if (!result.files || result.files.length === 0) {
          ManageMsgPanel.showScreenMessage('error', "No files uploaded for this LR", oGbThis);
          return;
        }

        const formattedFiles = result.files.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes?.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewerComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
        });

      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage('error', "Failed to fetch POD files", this);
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
