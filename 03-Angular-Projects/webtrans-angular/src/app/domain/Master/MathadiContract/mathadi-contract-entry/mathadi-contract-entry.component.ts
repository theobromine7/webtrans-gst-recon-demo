import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

let sGbComponentId = 'LGT_MATHADI_CONTRACT';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-mathadi-contract-entry',
  templateUrl: './mathadi-contract-entry.component.html',
  styleUrls: ['./mathadi-contract-entry.component.css']
})
export class MathadiContractEntryComponent implements OnInit {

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

  @ViewChildren('Branch,ChargeHead,Unit', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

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
      case 'Select_Branch_MathadiContract':
        oGbThis.oDataEntity.mathadiContractHead.Branch = oEmptyFk;
        break;
      case 'Select_ChargeHead_MathadiContract':
        oGbThis.oDetailEmptyRecord.ChargeHead = oEmptyFk;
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
      case 'Select_Branch_MathadiContract':
        oGbThis.oDataEntity.mathadiContractHead.Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.mathadiContractHead.Branch.Text = aSelectedRecords[0].Text;
        break;
      case 'Select_ChargeHead_MathadiContract':
        oGbThis.oDetailEmptyRecord.ChargeHead.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.ChargeHead.Text = aSelectedRecords[0].Text;
        break;

    }
  }

  getEntryPageData(oEvent: any): void {
    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "GEN_UNITS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_MATHADI_CONTRACT', sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');


      console.log('DataEntity', oGbThis.oDataEntity);
      console.log('oAppDataLists', oGbThis.oAppDataLists);

      if (oGbThis.oDataEntity?.mathadiContractHead?.CreatedDate) {

        oGbThis.oDataEntity.mathadiContractHead.CreatedDate =
          oGbThis.oDataEntity.mathadiContractHead.CreatedDate.split('T')[0];

      }

      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["MathadiContractDetails"]);
      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["MathadiContractDetails"];

      console.log('oDetailEmptyRecord:', oGbThis.oDetailEmptyRecord);

      if (!oGbThis.oDataEntity.mathadiContractHead.Branch) {
        oGbThis.oDataEntity.mathadiContractHead.Branch = { Code: "-1", Text: "" };
      }
      if (!oGbThis.oDataEntity.mathadiContractDetails) {
        oGbThis.oDataEntity.mathadiContractDetails = [];
      }

      if (!oGbThis.oDetailEmptyRecord.ChargeHead) {
        oGbThis.oDetailEmptyRecord.ChargeHead = { Code: "-1", Text: "" };
      }

      if (!oGbThis.oDetailEmptyRecord.Unit) {
        oGbThis.oDetailEmptyRecord.Unit = { Code: "-1", Text: "" };
      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      let msg = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.head) ?
        'Please enter data to create new entry' : 'Selected record is open, data can be modified and saved';
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);
    });
  }

  editItem(index: number) {

    const item = this.oDataEntity.mathadiContractDetails[index];

    if (item?.DataState?.DBAction === 3) return;

    this.editIndex = index;
    this.isEditModeDetails = true;

    this.oDetailEmptyRecord = JSON.parse(JSON.stringify(item));

    this.oComboDialogService.autoPopulateComboTexts(
      this.oDetailEmptyRecord,
      'ChargeHead',
      'ChargeHead'
    );

    this.oComboDialogService.autoPopulateComboTexts(
      this.oDetailEmptyRecord,
      'Unit',
      'Unit'
    );
  }

  onAddDetails() {

    this.sUxMsgDetail = '';

    if (!this.oDetailEmptyRecord?.ChargeHead?.Text) {
      this.sUxMsgDetail = 'Select Charge Head before adding.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    if (!this.oDetailEmptyRecord?.Unit?.Text) {
      this.sUxMsgDetail = 'Select Unit before adding.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    const newItem = JSON.parse(JSON.stringify(this.oDetailEmptyRecord));

    this.oDataEntity.mathadiContractDetails.push(newItem);

    this.resetEntryForm();
  }

  onApplistDropchange(dp: string) {
    switch (dp) {

      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option) => option.Code === oGbThis.oDetailEmptyRecord.Unit.Code
        );
        if (GEN_UNITS) {
          oGbThis.oDetailEmptyRecord.Unit.Text = GEN_UNITS.Text;
        }
        console.log('Unit', oGbThis.oDetailEmptyRecord.Unit.Code, oGbThis.oDetailEmptyRecord.Unit.Text);
        break;

      default:
    }
  }

  onUpdateDetails() {

    if (this.editIndex === null) return;

    this.sUxMsgDetail = '';

    if (!this.oDetailEmptyRecord?.ChargeHead?.Text) {
      this.sUxMsgDetail = 'Select Charge Head for update.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    if (!this.oDetailEmptyRecord?.Unit?.Text) {
      this.sUxMsgDetail = 'Select Unit for update.';
      this.sUxMsgModeDetail = 'error';
      return;
    }

    let existingRecord = this.oDataEntity.mathadiContractDetails[this.editIndex];

    existingRecord.ChargeHead = JSON.parse(JSON.stringify(this.oDetailEmptyRecord.ChargeHead));
    existingRecord.Unit = JSON.parse(JSON.stringify(this.oDetailEmptyRecord.Unit));
    existingRecord.Amount = this.oDetailEmptyRecord.Amount;


    // Mark record as update if already saved in DB
    if (existingRecord.RowId && existingRecord.RowId != 0) {
      existingRecord.DataState = existingRecord.DataState || {};
      existingRecord.DataState.DBAction = 2;
    }

    this.resetEntryForm();
  }

  resetEntryForm() {

    this.oDetailEmptyRecord = JSON.parse(this.sDetailEmptyRecord);

    this.isEditModeDetails = false;
    this.editIndex = null;
    this.sUxMsgDetail = '';

    this.oComboDialogService.autoPopulateComboTexts(this.oDetailEmptyRecord, 'ChargeHead', 'ChargeHead');
    this.oComboDialogService.autoPopulateComboTexts(this.oDetailEmptyRecord, 'Unit', 'Unit');

    console.log("Form Reset. isEditModeDetails is now:", this.isEditModeDetails);
  }

  removeItem(index: number) {

    const item = this.oDataEntity.mathadiContractDetails[index];

    // If existing record from DB
    if (item.RowId && item.RowId != 0) {

      item.DataState = item.DataState || {};
      item.DataState.DBAction = 3;   // Mark as Delete

    } else {

      // If newly added record (not saved yet)
      this.oDataEntity.mathadiContractDetails.splice(index, 1);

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
      this.oRouter.navigate(["mathadicontractentry"], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }
      });
    });
  }

  onClickBackToViewList(oEvent: any) {
    this.oRouter.navigate(["mathadicontractlist"], { queryParams: { LegacySessionId: sGbLegacySessionId } });
  }

  validateForm() {

    if (!this.oDataEntity?.mathadiContractHead?.Branch?.Text) {
      return { message: 'Please select Branch.' };
    }

    // CHECK DETAILS EXIST
    const validDetails = this.oDataEntity.mathadiContractDetails
      ?.filter(x => x?.DataState?.DBAction !== 3);

    if (!validDetails || validDetails.length === 0) {
      return { message: 'Please add at least one details record.' };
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