import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

let sGbComponentId = 'LGT_TRANSHIPMENT_ROUTE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-transhipment-route-entry',
  templateUrl: './transhipment-route-entry.component.html',
  styleUrls: ['./transhipment-route-entry.component.css']
})
export class TranshipmentRouteEntryComponent implements OnInit {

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

  @ViewChildren('GdmFromBranch,GdmToBranch,ToAllowedStationBranchId', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgDetail: string = '';
  sUxMsgModeDetail: string = '';

  oDataEntity: any = {
    GdmFromBranch: { Code: "-1", Text: "" },
    GdmToBranch: { Code: "-1", Text: "" },
    head: []
  };
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oDetailEmptyRecord: any = {};
  sDetailEmptyRecord: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || { head: [] };

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
      oGbThis.isEditMode = sGbEntityRowId !== '-1';
    });

    oGbThis.getEntryPageData(null);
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
    let oEmptyFk = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'Select_TranshipmentRoute_GdmFromBranch':
        oGbThis.oDataEntity.head.GdmFromBranch = oEmptyFk;
        break;
      case 'Select_TranshipmentRoute_GdmToBranch':
        oGbThis.oDataEntity.head.GdmToBranch = oEmptyFk;
        break;
      case 'Select_ToAllowedStationBranchId':
        oGbThis.oDetailEmptyRecord.ToAllowedStationBranchId = oEmptyFk;
        break;
    }
    return {};
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    let sLoadMsg = oGbThis.isEditMode ?
      "Selected record is open, data can be modified and saved" : "Please enter data to create new entry";
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    if (aSelectedRecords.length === 0) return;

    switch (sSearchDataConfigId) {
      case 'Select_TranshipmentRoute_GdmFromBranch':
        oGbThis.oDataEntity.head.GdmFromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.head.GdmFromBranch.Text = aSelectedRecords[0].Text;
        break;
      case 'Select_TranshipmentRoute_GdmToBranch':
        oGbThis.oDataEntity.head.GdmToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.head.GdmToBranch.Text = aSelectedRecords[0].Text;
        break;
      case 'Select_ToAllowedStationBranchId':

        if (aSelectedRecords.length === 0) return;

        aSelectedRecords.forEach((rec: any) => {

          let newItem = JSON.parse(oGbThis.sDetailEmptyRecord);

          newItem.ToAllowedStationBranchId.Code = rec.Code;
          newItem.ToAllowedStationBranchId.Text = rec.Text;

          const exists = oGbThis.oDataEntity.details.some(
            (x: any) => x.ToAllowedStationBranchId.Code === rec.Code
          );

          if (!exists) {
            oGbThis.oDataEntity.details.push(newItem);
          }

        });

        // reset form after bulk add
        oGbThis.resetEntryForm();

        break;
    }
  }

  getEntryPageData(oEvent: any): void {
    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_TRANSHIPMENT_ROUTE', sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');


      console.log('DataEntity', oGbThis.oDataEntity);

      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];

      console.log('oDetailEmptyRecord:', oGbThis.oDetailEmptyRecord);

      if (!oGbThis.oDataEntity.head.GdmFromBranch) {
        oGbThis.oDataEntity.head.GdmFromBranch = { Code: "-1", Text: "" };
      }

      if (!oGbThis.oDataEntity.head.GdmToBranch) {
        oGbThis.oDataEntity.head.GdmToBranch = { Code: "-1", Text: "" };
      }

      if (!oGbThis.oDetailEmptyRecord.ToAllowedStationBranchId) {
        oGbThis.oDetailEmptyRecord.ToAllowedStationBranchId = { Code: "-1", Text: "" };
      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      let msg = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.head) ?
        'Please enter data to create new entry' : 'Selected record is open, data can be modified and saved';
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);
    });
  }

  onAddDetails() {

    this.sUxMsgDetail = '';

    if (!this.oDetailEmptyRecord?.ToAllowedStationBranchId?.Text) {
      this.sUxMsgDetail = 'Select Allowed Station Branch before adding.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    const newItem = JSON.parse(JSON.stringify(this.oDetailEmptyRecord));

    this.oDataEntity.details.push(newItem);

    this.resetEntryForm();
  }

  // onEditDetail(item: any, index: number) {

  //   this.sUxMsgDetail = '';

  //   this.oDetailEmptyRecord = JSON.parse(JSON.stringify(item));

  //   this.isEditModeDetails = true;
  //   this.editIndex = index;

  //   this.oComboDialogService.autoPopulateComboTexts(
  //     this.oDetailEmptyRecord,
  //     'ToAllowedStationBranchId',
  //     'ToAllowedStationBranchId'
  //   );
  // }

  onUpdateDetails() {

    if (this.editIndex === null) return;

    this.sUxMsgDetail = '';

    if (!this.oDetailEmptyRecord?.ToAllowedStationBranchId?.Text) {
      this.sUxMsgDetail = 'Select Allowed Station Branch for update.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    this.oDataEntity.details[this.editIndex] =
      JSON.parse(JSON.stringify(this.oDetailEmptyRecord));

    this.resetEntryForm();
  }

  resetEntryForm() {

    this.oDetailEmptyRecord = JSON.parse(this.sDetailEmptyRecord);

    this.oComboDialogService.autoPopulateComboTexts(
      this.oDetailEmptyRecord,
      'ToAllowedStationBranchId',
      'ToAllowedStationBranchId'
    );

    this.isEditModeDetails = false;
    this.editIndex = null;

    this.sUxMsgDetail = '';
  }

  removeItem(index: number) {

    const item = this.oDataEntity.details[index];

    // If existing record from DB
    if (item.RowId && item.RowId != 0) {

      item.DataState = item.DataState || {};
      item.DataState.DBAction = 3;   // Mark as Delete

    } else {

      // If newly added record (not saved yet)
      this.oDataEntity.details.splice(index, 1);

    }

    this.resetEntryForm();
  }

  SaveEntity(oEvent: any): void {
    if (this.isSubmitting) return;

    const validationResult = this.validateForm();
    if (validationResult) {
      ManageMsgPanel.showScreenMessage('error', validationResult.message, oGbThis);
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = true;
      let oDataInPackets = { DataEntity: JSON.stringify(this.oDataEntity) };
      this.oRestApiService.getPostApiResponse(sGbComponentId, "saveEntityGraph", oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
        } else {
          const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];
          this.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              oGbThis.onClickGoToNewEntry(oEvent, (sGbEntityRowId === '-1') ? '-1' : updatedrowid);
            });
        }
        this.isSubmitting = false;
      });
    }
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(["transhipmentRouteEntry"], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }
      });
    });
  }

  onClickBackToViewList(oEvent: any) {
    this.oRouter.navigate(["transhipmentRouteList"], { queryParams: { LegacySessionId: sGbLegacySessionId } });
  }

  validateForm(): { type: string; message: string } | null {

    if (!this.oDataEntity.head.GdmFromBranch?.Text) {
      return { type: 'required', message: 'Please select Gdm From Branch.' };
    }

    if (!this.oDataEntity.head.GdmToBranch?.Text) {
      return { type: 'required', message: 'Please select Gdm To Branch.' };
    }

    // Validate detail records
    if (!this.oDataEntity?.details || this.oDataEntity.details.length === 0) {
      return { type: 'required', message: 'Please add at least one detail record.' };
    }

    return null;
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: any): void {
    oGbThis.sUxMsgMode = sMsgType;
    oGbThis.sUxMsg = sMsg;
  }
};