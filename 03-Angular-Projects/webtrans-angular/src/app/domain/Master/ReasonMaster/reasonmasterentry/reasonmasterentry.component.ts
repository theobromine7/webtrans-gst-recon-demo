import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';

//  let sGbComponentId = 'LGT_REASON_MASTER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-reasonmasterentry',
  templateUrl: './reasonmasterentry.component.html',
  styleUrls: ['./reasonmasterentry.component.css']
})
export class ReasonmasterentryComponent implements OnInit {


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

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  sDetailEmpty: string;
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
  editingDetailIndex: number = -1;

  isDetailEditMode: boolean = false;



  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
      oGbThis.isEditMode = sGbEntityRowId !== '-1';
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData(null);

    console.log('oLocalIP', oGbThis.oLocalIP)
  }



  onEditDetail(RowId: number): void {

    const index = this.oDataEntity.reasonDetails.findIndex(
      (r: any) => r.RowId === RowId
    );
  
    if (index === -1) {
      return;
    }
  
    this.DetailEmptyRecord = JSON.parse(
      JSON.stringify(this.oDataEntity.reasonDetails[index])
    );
  
    this.isDetailEditMode = true;
    this.editingDetailIndex = index;
  
    //  Show Info Message
    ManageMsgPanel.showScreenMessage(
      'info',
      'Selected detail record is open for editing, data can be modified and saved',
      oGbThis
    );
  }

  onRemoveDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.reasonDetails)
  }

  onAddDetail(oEvent: any): void {

    const record = oGbThis.DetailEmptyRecord;
  
    if (!record.Reason || record.Reason.trim() === "") {
  
      ManageMsgPanel.showScreenMessage(
        'error',
        "Please enter a Reason before adding Reason details.",
        oGbThis
      );
      return;
    }
  
    //  Clear old message before adding
    oGbThis.sUxMsg = '';
    oGbThis.sUxMsgMode = '';
  
    oGbThis.oDataEntity.reasonDetails.push(record);
  
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  
    //  Optional success message
    ManageMsgPanel.showScreenMessage(
      'info',
      'Reason Details added successfully.',
      oGbThis
    );
  }

  onUpdateDetails(): void {

    if (this.editingDetailIndex === -1) return;
  
    const record = this.DetailEmptyRecord;
  
    if (!this.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(record)) {
      record.DataState.DBAction = 2; // UPDATE
    }
  
    this.oDataEntity.reasonDetails[this.editingDetailIndex] = { ...record };
  
    this.onCancelDetailEdit();
  
    //  Show Success Message
    ManageMsgPanel.showScreenMessage(
      'info',
      'Detail record updated successfully.',
      oGbThis
    );
  }

  onCancelDetailEdit(): void {

    this.isDetailEditMode = false;
    this.editingDetailIndex = -1;
  
    this.DetailEmptyRecord = JSON.parse(this.sDetailEmpty);
    this.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  
    ManageMsgPanel.showScreenMessage(
      'info',
      'Edit cancelled.',
      oGbThis
    );
  }

  getEntryPageData(oEvent: any): void {

    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_REASON_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');


      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.reasonHead)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      }

    });
  }

  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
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
      this.isSubmitting = false;
      return;
    }

    console.log("Header IsActive:", this.oDataEntity.reasonHead.Status);

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_REASON_MASTER',
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          this.isSubmitting = false;


          if (oApiResponse.Result < 0 || oApiResponse.ErrorMsg) {
            const errorMsg =
              oApiResponse.ErrorMsg ||
              oApiResponse.DataOutPackets?.StatusMsg ||
              'Something went wrong while saving';

            ManageMsgPanel.showScreenMessage('error', errorMsg, oGbThis);
            return; // STOP further execution
          }


          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

          oGbThis.oComboDialogService
            .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
            .afterClosed()
            .subscribe(() => {

              oGbThis.oDataEntity = JSON.parse(
                oApiResponse.DataOutPackets['DataEntity']
              );

              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              } else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }

              ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            });
        }

      );
    }
    oGbThis.isSubmitting = false;
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "reason_master_entry";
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
  onClickGoToReasonList(oEvent: any) {
    let sRoutePath: string = "reason_master_list";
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


  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }

    const allowedRegex = /^[a-zA-Z0-9_&%]+$/;

    if (!allowedRegex.test(value)) {
      const invalidCharMatch = value.match(/[^a-zA-Z0-9_&%]/);
      if (invalidCharMatch) {
        return `${fieldName} contains invalid character "${invalidCharMatch[0]}". Only ( _ & % ) this characters are allowed.`;
      }
    }

    return null;
  }

  validateForm(): { type: 'required' | 'invalid', message: string } | null {

    const reasonHead = this.oDataEntity?.reasonHead;
    const title = reasonHead?.Title;
  
    //  Title Required
    if (!title || title.trim().length === 0) {
      return { type: 'required', message: 'Title' };
    }
  
    //  No Space Allowed
    if (title.includes(' ')) {
      return { type: 'invalid', message: 'Title should not contain space' };
    }
  
    //  Special Character Validation
    const allowedRegex = /^[a-zA-Z0-9_&%]+$/;
    if (!allowedRegex.test(title)) {
      return {
        type: 'invalid',
        message: 'Title contains invalid characters. Only ( _ & % ) are allowed.'
      };
    }
  
    // NEW VALIDATION — Details Required
    const details = this.oDataEntity?.reasonDetails || [];
  
    const activeDetails = details.filter(
      (d: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d)
    );
  
    if (activeDetails.length === 0) {
      return {
        type: 'invalid',
        message: 'Please add at least one Reason Detail before saving.'
      };
    }
  
    return null;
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