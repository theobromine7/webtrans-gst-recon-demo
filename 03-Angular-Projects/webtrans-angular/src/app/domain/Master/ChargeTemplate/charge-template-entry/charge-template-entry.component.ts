import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType, ObjectReference } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

let sGbComponentId = 'LGT_CHARGE_TEMPLATE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-charge-template-entry',
  templateUrl: './charge-template-entry.component.html',
  styleUrls: ['./charge-template-entry.component.css']
})
export class ChargeTemplateEntryComponent implements OnInit {

  isEditMode: boolean = false;
  isEditModeDetails: boolean = false;
  editIndex: number | null = null;
  isSubmitting: boolean = false;

  constructor(
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oLocalStorageService: LocalStorageService,
    private oActivatedRoute: ActivatedRoute,
    private oRenderer: Renderer2,
    private oComboDialogService: ComboDialogService,
    private oUxMsgService: UxMsgService
  ) { }

  @ViewChildren('ChargeTemlToChargeHead', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  tempOperator: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgDetail: string = ''; // For detail-specific validation
  sUxMsgModeDetail: string = '';

  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  Currentdatetime: string = '';
  oDetailEmptyRecord: any = {};
  sDetailEmptyRecord: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');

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
  }

  // Helper function to ensure date is in yyyy-MM-dd format for HTML5 input
  formatDateForInput(sDate: any): string {
    if (!sDate) return '';
    return sDate.toString().split('T')[0].substring(0, 10);
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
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
      case 'SelectChargeHeadForChargeTemplate':
        oGbThis.oDetailEmptyRecord.ChargeTemlToChargeHead = oEmptyFk;
        sFieldName = 'ChargeTemlToChargeHead';
        break;
    }
    return oPageFkFieldsKeys;
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    let sLoadMsg = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity) ?
      "Please enter data to create new entry" : "Selected record is open, data can be modified and saved";
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    if (aSelectedRecords.length > 0 && sSearchDataConfigId === 'SelectChargeHeadForChargeTemplate') {
      oGbThis.oDetailEmptyRecord.ChargeTemlToChargeHead.Code = aSelectedRecords[0].Code;
      oGbThis.oDetailEmptyRecord.ChargeTemlToChargeHead.Text = aSelectedRecords[0].Text;
      oGbThis.oDetailEmptyRecord.ChargeCode.Text = aSelectedRecords[0].ChargeCode;
      oGbThis.sUxMsgDetail = ''; // Clear detail error on selection
    }
  }

  getEntryPageData(oEvent: any): void {
    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "ROUNDING_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_CHARGE_TEMPLATE', sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');

      // Fix: Format the Date for the HTML5 input
      if (oGbThis.oDataEntity.tmplHead && oGbThis.oDataEntity.tmplHead.CreateDate) {
        oGbThis.oDataEntity.tmplHead.CreateDate = oGbThis.formatDateForInput(oGbThis.oDataEntity.tmplHead.CreateDate);
      } else if (sGbEntityRowId === '-1') {
        // Default to today for new records
        oGbThis.oDataEntity.tmplHead.CreateDate = oGbThis.formatDateForInput(new Date().toISOString());
      }

      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oDetailEmptyRecord.EntryType = 'Manual';

      if (!oGbThis.oDataEntity.tmplDetails) oGbThis.oDataEntity.tmplDetails = [];

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      let msg = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.tmplHead) ?
        'Please enter data to create new entry' : 'Selected record is open, data can be modified and saved';
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);
    });
  }

  private normalizeRanks(): void {
    if (!this.oDataEntity?.tmplDetails) return;

    // Sort by Rank
    this.oDataEntity.tmplDetails.sort(
      (a: any, b: any) => (Number(a.Rank) || 0) - (Number(b.Rank) || 0)
    );

    // Reassign ranks sequentially
    this.oDataEntity.tmplDetails.forEach((item: any, index: number) => {
      item.Rank = index + 1;
    });
  }


  onAddDetails() {
    this.sUxMsgDetail = '';

    if (!this.oDetailEmptyRecord.ChargeTemlToChargeHead?.Text) {
      this.sUxMsg = 'Select Charge Head before adding.';
      this.sUxMsgMode = 'error';
      return;
    }

    if (!this.oDetailEmptyRecord.EntryType) {
      this.sUxMsg = 'Select Entry Type before adding.';
      this.sUxMsgMode = 'error';
      return;
    }

    if (!this.oDetailEmptyRecord.Rank) {
      this.sUxMsg = 'Select Rank before adding.';
      this.sUxMsgMode = 'error';
      return;
    }

    const newItem = JSON.parse(JSON.stringify(this.oDetailEmptyRecord));
    this.oDataEntity.tmplDetails.push(newItem);


    this.normalizeRanks();

    this.resetEntryForm();
  }


  onEditDetail(item: any, index: number) {
    this.sUxMsgDetail = '';
    this.oDetailEmptyRecord = JSON.parse(JSON.stringify(item));
    this.isEditModeDetails = true;
    this.editIndex = index;

    this.oComboDialogService.autoPopulateComboTexts(
      this.oDetailEmptyRecord,
      'ChargeTemlToChargeHead',
      'ChargeTemlToChargeHead'
    );
  }

  onUpdateDetails() {
    if (this.editIndex === null) return;

    this.sUxMsgDetail = '';

    if (!this.oDetailEmptyRecord.ChargeTemlToChargeHead?.Text) {
      this.sUxMsgDetail = 'Select Charge Head for update.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    this.oDataEntity.tmplDetails[this.editIndex] =
      JSON.parse(JSON.stringify(this.oDetailEmptyRecord));

    this.normalizeRanks();

    this.resetEntryForm();
  }


  resetEntryForm() {
    this.oDetailEmptyRecord = JSON.parse(this.sDetailEmptyRecord);
    this.oDetailEmptyRecord.EntryType = 'Manual';

    this.oComboDialogService.autoPopulateComboTexts(
      this.oDetailEmptyRecord,
      'ChargeTemlToChargeHead',
      'ChargeTemlToChargeHead'
    );

    this.isEditModeDetails = false;
    this.editIndex = null;
    this.sUxMsgDetail = '';
  }

  removeItem1(index: number) {
    this.oDataEntity.tmplDetails.splice(index, 1);


    this.normalizeRanks();

    this.resetEntryForm();
  }

  removeItem(index: number) {
    const item = this.oDataEntity.tmplDetails[index];
    // If existing record from DB
    if (item.RowId && item.RowId != 0) {
      item.DataState = item.DataState || {};
      item.DataState.DBAction = 3;   // Mark as Delete
    } else {

      // If newly added record (not saved yet)
      this.oDataEntity.tmplDetails.splice(index, 1);

    }

     this.normalizeRanks();

    this.resetEntryForm();
  }


  SaveEntity(oEvent: any): void {
    if (this.isSubmitting) return;
   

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
      this.isSubmitting = true;
      let oDataInPackets = { DataEntity: JSON.stringify(this.oDataEntity) };
      this.oRestApiService.getPostApiResponse(sGbComponentId, "saveEntityGraph", oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
        //  this.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, this);
        ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

        } else {
          const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];
          this.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              }
              else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }
            });
        }
        this.isSubmitting = false;
      });
    }
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(["ChargeTemplateEntry"], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }
      });
    });
  }

  onClickBackToViewList(oEvent: any) {
    this.oRouter.navigate(["ChargeTemplateList"], { queryParams: { LegacySessionId: sGbLegacySessionId } });
  }

  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }
  
    // Allowed: letters, numbers, _, &, %
    const allowedRegex = /^[a-zA-Z0-9_&%]+$/;
    const invalidRegex = /[^a-zA-Z0-9_&%]/;
  
    if (!allowedRegex.test(value)) {
      const invalidCharMatch = value.match(invalidRegex);
  
      if (invalidCharMatch) {
        const invalidChar = invalidCharMatch[0];
  
        //  Space-specific message
        if (invalidChar === ' ') {
          return `${fieldName} should not contain spaces.`;
        }
  
        //  Other special characters
        return `${fieldName} contains invalid character "${invalidChar}". Only (_ & %) this characters are allowed.`;
      }
    }
  
    return null;
  }
  



  validateForm(): { type: 'required' | 'invalid'; message: string } | null {

    const templateName = this.oDataEntity?.tmplHead?.TmlId;
    const roundTypeCode = this.oDataEntity?.tmplHead?.ChargeTemplateDefRoundType?.Code;
    const details = this.oDataEntity?.tmplDetails;

    // REQUIRED validations
    if (!templateName || templateName.trim() === '') {
      return { type: 'required', message: 'Template Name' };
    }

    if (!roundTypeCode || roundTypeCode === '-1') {
      return { type: 'required', message: 'Round Type' };
    }

    if (!details || details.length === 0) {
      return { type: 'required', message: 'at least one Charge Detail' };
    }


    const templateNameError = this.validateSpecialCharacters(
      templateName,
      'Template Name'
    );

    if (templateNameError) {
      return { type: 'invalid', message: templateNameError };
    }
    return null;
  }

}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string,  page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgModeAD = sMsgType;
      oGbThis.sUxMsgAD = sMsg;
     
    } else {
      oGbThis.sUxMsgMode = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }
  }
};