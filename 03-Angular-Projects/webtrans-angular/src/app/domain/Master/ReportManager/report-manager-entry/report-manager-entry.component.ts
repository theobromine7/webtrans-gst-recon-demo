import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType, ObjectReference } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { observable } from 'rxjs';

let sGbComponentId = 'LGT_REPORT_MANAGER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-report-manager-entry',
  templateUrl: './report-manager-entry.component.html',
  styleUrls: ['./report-manager-entry.component.css']
})
export class ReportManagerEntryComponent implements OnInit {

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


@ViewChildren('comboDlgControl', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  Currentdatetime: string = '';

  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  RoundingAmount: any = {};
  displayDateString: string = '';
  sLogicalSqlConfigDetailRecord: string = '';
  oLogicalSqlConfigDetailRecord: any = {}

  sUxMsgDetail: string = '';
  sUxMsgModeDetail: string = '';

  isEditModeDetails: boolean = false;
  editIndex: number | null = null;

  isEditModeColumn: boolean = false;
  editColumnIndex: number | null = null;

  sUxMsgColumn: string = '';
  sUxMsgModeColumn: string = '';

  sReportColumnConfigDetailRecord: string = '';
  oReportColumnConfigDetailRecord: any = {}


  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData(null);

    console.log('oLocalIP', oGbThis.oLocalIP)
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  validateColumnRecord(): boolean {

    if (!this.oReportColumnConfigDetailRecord.ReportUniqueColumn ||
      this.oReportColumnConfigDetailRecord.ReportUniqueColumn.trim() === '') {

      this.sUxMsgColumn = "Please enter Report Unique Column";
      this.sUxMsgModeColumn = "error";
      return false;
    }

    if (!this.oReportColumnConfigDetailRecord.ColumnDefinations ||
      this.oReportColumnConfigDetailRecord.ColumnDefinations.trim() === '') {

      this.sUxMsgColumn = "Please enter Column Definitions";
      this.sUxMsgModeColumn = "error";
      return false;
    }

    return true;
  }

  

  onAddColumnDetails() {

    this.sUxMsgColumn = '';

    if (!this.validateColumnRecord()) {
      return;
    }

    const newItem = JSON.parse(JSON.stringify(this.oReportColumnConfigDetailRecord));

    if (!this.oDataEntity.reportColumnConfigs) {
      this.oDataEntity.reportColumnConfigs = [];
    }

    this.oDataEntity.reportColumnConfigs.push(newItem);

    this.resetColumnForm();
  }

  onUpdateColumnDetails() {

    if (!this.validateColumnRecord()) return;

    if (this.editColumnIndex === null) return;

    this.oDataEntity.reportColumnConfigs[this.editColumnIndex] =
      JSON.parse(JSON.stringify(this.oReportColumnConfigDetailRecord));

    this.resetColumnForm();
  }
  removeLogicalSqlItem(index: number) {
    this.oDataEntity.logicalSqlConfigs.splice(index, 1);
  }

  removeColumnItem(index: number) {

    if (!this.oDataEntity.reportColumnConfigs) return;

    this.oDataEntity.reportColumnConfigs.splice(index, 1);

  }

  onEditColumnDetail(item: any, index: number) {

    this.sUxMsgColumn = '';

    this.oReportColumnConfigDetailRecord = JSON.parse(JSON.stringify(item));

    this.isEditModeColumn = true;
    this.editColumnIndex = index;
  }
  resetColumnForm() {

    this.oReportColumnConfigDetailRecord = JSON.parse(this.sReportColumnConfigDetailRecord);

    this.isEditModeColumn = false;
    this.editColumnIndex = null;
    this.sUxMsgColumn = '';
  }

  onAddDetails() {

    this.sUxMsgDetail = '';

    if (!this.validateDetailRecord()) {
      return;
    }

    this.oLogicalSqlConfigDetailRecord.SqlLogicalId =
      this.oDataEntity?.reportConfig?.LogicalSqlId || '';

    const newItem = {
      ...this.oLogicalSqlConfigDetailRecord,
      RowId: 0,
      ParentRowId: 0
    };

    if (!this.oDataEntity.logicalSqlConfigs) {
      this.oDataEntity.logicalSqlConfigs = [];
    }

    this.oDataEntity.logicalSqlConfigs.push(newItem);

    this.resetEntryForm();
  }

  validateReportConfig(): boolean {

    this.sUxMsg = '';
    this.sUxMsgMode = '';

    if (!this.oDataEntity.reportConfig.ReportId ||
      this.oDataEntity.reportConfig.ReportId.toString().trim() === '') {

      this.sUxMsg = "Please enter Report ID";
      this.sUxMsgMode = "error";
      return false;
    }

    if (!this.oDataEntity.reportConfig.Title ||
      this.oDataEntity.reportConfig.Title.trim() === '') {

      this.sUxMsg = "Please enter Title";
      this.sUxMsgMode = "error";
      return false;
    }

    if (!this.oDataEntity.reportConfig.ReportType &&
      this.oDataEntity.reportConfig.ReportType !== 0) {

      this.sUxMsg = "Please enter Report Type";
      this.sUxMsgMode = "error";
      return false;
    }

    if (!this.oDataEntity.reportConfig.LogicalSqlId ||
      this.oDataEntity.reportConfig.LogicalSqlId.toString().trim() === '') {

      this.sUxMsg = "Please enter Logical SQL ID";
      this.sUxMsgMode = "error";
      return false;
    }

    if (!this.oDataEntity.reportConfig.PageloadMethodName ||
      this.oDataEntity.reportConfig.PageloadMethodName.trim() === '') {

      this.sUxMsg = "Please enter Page Load Method Name";
      this.sUxMsgMode = "error";
      return false;
    }

    return true;
  }

  updateLogicalSqlIds() {

    if (!this.oDataEntity.logicalSqlConfigs) return;

    const newId = this.oDataEntity.reportConfig.LogicalSqlId;

    this.oDataEntity.logicalSqlConfigs.forEach(item => {
      item.SqlLogicalId = newId;
    });

  }
  resetEntryForm() {


    this.oLogicalSqlConfigDetailRecord = JSON.parse(this.sLogicalSqlConfigDetailRecord);
    this.oLogicalSqlConfigDetailRecord.EntryType = 'Manual';

    // this.oComboDialogService.autoPopulateComboTexts(
    //   this.oLogicalSqlConfigDetailRecord,
    //   'ChargeTemlToChargeHead',
    //   'ChargeTemlToChargeHead'
    // );

    this.isEditModeDetails = false;
    this.editIndex = null;
    this.sUxMsgDetail = '';
  }

  onEditDetail(item: any, index: number) {

    this.sUxMsgDetail = '';

    this.oLogicalSqlConfigDetailRecord = JSON.parse(JSON.stringify(item));

    this.isEditModeDetails = true;
    this.editIndex = index;
  }

  onUpdateDetails() {

    if (!this.validateDetailRecord()) return;

    if (this.editIndex === null) return;

    const existingItem = this.oDataEntity.logicalSqlConfigs[this.editIndex];

    const updatedItem = {
      ...existingItem,
      ...this.oLogicalSqlConfigDetailRecord
    };

    this.oDataEntity.logicalSqlConfigs[this.editIndex] = updatedItem;

    this.resetEntryForm();
  }

  removeItem(index: number) {

    this.oDataEntity.logicalSqlConfigs.splice(index, 1);

    this.resetEntryForm();
  }

  validateDetailRecord(): boolean {

    if (!this.oLogicalSqlConfigDetailRecord.SqlActualName ||
      this.oLogicalSqlConfigDetailRecord.SqlActualName.trim() === '') {

      this.sUxMsgDetail = "Please enter SQL Actual Name";
      this.sUxMsgModeDetail = "error";
      return false;
    }

    if (!this.oLogicalSqlConfigDetailRecord.SqlQuery ||
      this.oLogicalSqlConfigDetailRecord.SqlQuery.trim() === '') {

      this.sUxMsgDetail = "Please enter SQL Query";
      this.sUxMsgModeDetail = "error";
      return false;
    }

    return true;
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {


      default:
    }


    return oPageFkFieldsKeys;
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {


    }
  }

  getEntryPageData(oEvent: any): void {

    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_REPORT_MANAGER', sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');

      console.log("ReportDataEntity", oGbThis.oDataEntity);
      console.log("oAppDataLists", oGbThis.oAppDataLists);

      oGbThis.sLogicalSqlConfigDetailRecord = oApiResponse.DataOutPackets["LogicalSqlConfigDetailRecord"];
      oGbThis.oLogicalSqlConfigDetailRecord =
        JSON.parse(oGbThis.sLogicalSqlConfigDetailRecord || '{}');
      console.log("LogicalSqlConfigDetailRecord", oGbThis.oLogicalSqlConfigDetailRecord);

      if (!oGbThis.oLogicalSqlConfigDetailRecord) {
        oGbThis.oLogicalSqlConfigDetailRecord = {};
      }

      if (!oGbThis.oDataEntity.logicalSqlConfigs) {
        oGbThis.oDataEntity.logicalSqlConfigs = [];
      }

      oGbThis.sReportColumnConfigDetailRecord = oApiResponse.DataOutPackets["ReportColumnConfigDetailRecord"];
      //  oGbThis.oReportColumnConfigDetailRecord = JSON.parse(oGbThis.sReportColumnConfigDetailRecord);
      oGbThis.oReportColumnConfigDetailRecord =
        JSON.parse(oGbThis.sReportColumnConfigDetailRecord || '{}');
      console.log("ReportColumnConfigDetailRecord", oGbThis.oReportColumnConfigDetailRecord);

      if (!oGbThis.oReportColumnConfigDetailRecord) {
        oGbThis.oReportColumnConfigDetailRecord = {};
      }

      if (oGbThis.oDataEntity?.reportConfig?.LogicalSqlId) {
        oGbThis.oLogicalSqlConfigDetailRecord.SqlLogicalId = oGbThis.oDataEntity.reportConfig.LogicalSqlId;
      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.reportConfig)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      }

    });
  }

  // validateSpecialCharacters(value: string | undefined, fieldName: string): string | null {

  //   if (!value) {
  //     return null;
  //   }

  //   // Base allowed chars: letters, numbers, _ & %
  //   let allowedRegex = /^[a-zA-Z0-9_&% ]+$/;
  //   let invalidCharRegex = /[^a-zA-Z0-9_&% ]/g;

  //   // 🔹 Charge Code: allow @ but NO spaces
  //   if (fieldName === 'Charge Code') {
  //     if (/\s/.test(value)) {
  //       return 'Charge Code should not contain space';
  //     }

  //     allowedRegex = /^[a-zA-Z0-9_&%@]+$/;
  //     invalidCharRegex = /[^a-zA-Z0-9_&%@]/g;
  //   }

  //   // 🔹 Title: spaces allowed, @ NOT allowed (default regex applies)

  //   if (!allowedRegex.test(value)) {
  //     const invalidChars = value.match(invalidCharRegex) || [];
  //     const uniqueChars = [...new Set(invalidChars)].join(' ');
  //     return `${fieldName} contains invalid character(s): (${uniqueChars})`;
  //   }

  //   return null;
  // }



  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {

    if (oGbThis.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    // ensure arrays exist
    if (!oGbThis.oDataEntity.logicalSqlConfigs) {
      oGbThis.oDataEntity.logicalSqlConfigs = [];
    }

    if (!oGbThis.oDataEntity.reportColumnConfigs) {
      oGbThis.oDataEntity.reportColumnConfigs = [];
    }

    // DB columns version / sql_type are NOT NULL but optional in the form -> default to 0.
    const defaultZero = (v: any) => (v === null || v === undefined || v === '') ? 0 : v;
    oGbThis.oDataEntity.logicalSqlConfigs.forEach((r: any) => {
      r.Version = defaultZero(r.Version);
      r.SqlType = defaultZero(r.SqlType);
    });
    oGbThis.oDataEntity.reportColumnConfigs.forEach((r: any) => {
      r.Version = defaultZero(r.Version);
    });

    // 🔹 Run validation first
    const validationResult = oGbThis.validateForm();

    if (validationResult) {

      if (validationResult.type === 'required') {

        ManageMsgPanel.showScreenMessage(
          'error',
          `Please enter ${validationResult.message}.`,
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

    let sUserEntryEntityGraph = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          if (oApiResponse.Result < 0) {

            console.error(oApiResponse.ErrorMsg);

            ManageMsgPanel.showScreenMessage(
              'error',
              oApiResponse.ErrorMsg,
              oGbThis
            );

          } else {

            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets['DataEntity'] || '{}'
            );

            const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];

            oGbThis.oComboDialogService
              .openInfoDialog(
                'Save',
                'Save Status',
                oApiResponse.DataOutPackets["StatusMsg"],
                ['ok']
              )
              .afterClosed()
              .subscribe(() => {

                if (sGbEntityRowId === '-1') {
                  oGbThis.onClickGoToNewEntry(oEvent, '-1');
                }
                else {
                  oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
                }

              });

          }

          oGbThis.isSubmitting = false;

        });

    }
    else {
      oGbThis.isSubmitting = false;
    }

  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "reportmanagerentry";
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
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "reportmanagerlist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'Type':
        const Type = oGbThis.oAppDataLists.ReportDashboardList.find(
          (option) => option.Code === oGbThis.oDataEntity.reportConfig.Type.Code
        );
        if (Type) {
          oGbThis.oDataEntity.reportConfig.Type.Text = Type.Text;
        }
        console.log('service type', oGbThis.oDataEntity.reportConfig.Type.Code, oGbThis.oDataEntity.reportConfig.Type.Text);
        break;

     
    }
  }

  validateForm(): any {

    // Report Config validations

    if (!this.oDataEntity?.reportConfig?.ReportId ||
      this.oDataEntity.reportConfig.ReportId.toString().trim() === '') {
      return { type: 'required', message: 'Report ID' };
    }

    if (!this.oDataEntity?.reportConfig?.Title ||
      this.oDataEntity.reportConfig.Title.trim() === '') {
      return { type: 'required', message: 'Title' };
    }

    // Report Type is mandatory. Legacy records store report_type = 0, which the ORM
    // treats as "not selected" (Code '-1') and would save as NULL -> DB NOT NULL error.
    // So require a valid selection (1 = Report, 2 = Dashboard).
    const sTypeCode = this.oDataEntity?.reportConfig?.Type?.Code;
    if (sTypeCode === null || sTypeCode === undefined || sTypeCode === '' ||
      String(sTypeCode) === '-1' || String(sTypeCode) === '0') {
      return { type: 'required', message: 'Report Type' };
    }

    if (!this.oDataEntity?.reportConfig?.LogicalSqlId ||
      this.oDataEntity.reportConfig.LogicalSqlId.toString().trim() === '') {
      return { type: 'required', message: 'Logical SQL ID' };
    }

    if (!this.oDataEntity?.reportConfig?.PageloadMethodName ||
      this.oDataEntity.reportConfig.PageloadMethodName.trim() === '') {
      return { type: 'required', message: 'Page Load Method Name' };
    }

    // Logical SQL Config validation
    if (!this.oDataEntity.logicalSqlConfigs ||
      this.oDataEntity.logicalSqlConfigs.length === 0) {
      return {
        type: 'custom',
        message: 'Please add at least one Logical SQL Config entry.'
      };
    }

    // Report Column Config validation
    if (!this.oDataEntity.reportColumnConfigs ||
      this.oDataEntity.reportColumnConfigs.length === 0) {
      return {
        type: 'custom',
        message: 'Please add at least one Report Column Config entry.'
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