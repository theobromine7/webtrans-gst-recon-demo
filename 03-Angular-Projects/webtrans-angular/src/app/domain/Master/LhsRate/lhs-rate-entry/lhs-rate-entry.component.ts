import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChildren } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_LHSRATE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let ManageMsgPanel: any = {};

const EMPTY_OBJECTREF_DATA: ObjectReference = { 'Code': '-1', 'Text': '' };

/*
   LHS rate sheet entry. Modelled on Route Master, which shares its tables, with the route detail
   section dropped and To City + Vehicle Type added to the head. The charge grid carries a single
   Amount (amount_1); the route Two Way amount is not part of a rate sheet.
*/
@Component({
  selector: 'app-lhs-rate-entry',
  templateUrl: './lhs-rate-entry.component.html',
  styleUrls: ['./lhs-rate-entry.component.css']
})
export class LhsRateEntryComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService
  ) { }

  @ViewChildren('FromBranch,ToCity,VehicleType,ChargeHead', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  oAppVariables: any = {};
  oAppDataLists: any = {};
  oDataEntity: any = null;

  sChargeDetailEmpty: string = '';
  ChargeDetailEmptyRecord: any = null;

  isChargeEditMode: boolean = false;
  editingChargeIndex: number = -1;
  isSubmitting: boolean = false;

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] ?? '-1';
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getRateEntryPageData();
    });
  }

  ngAfterViewChecked(): void {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromBranchForRoute':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { 'Code': '-1', 'Text': null };

    switch (sSearchDataConfigId) {
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.lhsRateMaster.FromBranch = oEmptyFk;
        break;
      case 'SelectToCity':
        oGbThis.oDataEntity.lhsRateMaster.ToCity = oEmptyFk;
        break;
      case 'SelectVehicleTypeForLhs':
        oGbThis.oDataEntity.lhsRateMaster.VehicleType = oEmptyFk;
        break;
      case 'SelectChargesForRouteMaster':
        oGbThis.ChargeDetailEmptyRecord.RouteChargToChargHead = oEmptyFk;
        break;
      default:
    }

    return oPageFkFieldsKeys;
  }

  /* The combo service calls this with four arguments - config id, which button closed the dialog,
     the selected rows, then the search mode. Taking fewer silently shifts them. */
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode): void {
    if (!aSelectedRecords || aSelectedRecords.length < 1) return;

    switch (sSearchDataConfigId) {
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.lhsRateMaster.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lhsRateMaster.FromBranch.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectToCity':
        oGbThis.oDataEntity.lhsRateMaster.ToCity.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lhsRateMaster.ToCity.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectVehicleTypeForLhs':
        oGbThis.oDataEntity.lhsRateMaster.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lhsRateMaster.VehicleType.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectChargesForRouteMaster':
        oGbThis.ChargeDetailEmptyRecord.RouteChargToChargHead.Code = aSelectedRecords[0].Code;
        oGbThis.ChargeDetailEmptyRecord.RouteChargToChargHead.Text = aSelectedRecords[0].Text;
        break;
      default:
    }
  }

  /* ------------------------------------------------------------------ charges grid */

  getLiveCharges(): any[] {
    if (!oGbThis?.oDataEntity?.lhsRateCharges) return [];
    return oGbThis.oDataEntity.lhsRateCharges
      .filter((x: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x));
  }

  get totalRateAmount(): number {
    return oGbThis.getLiveCharges().reduce((sum: number, x: any) => sum + (Number(x.Amount1) || 0), 0);
  }

  onAddRateCharge(oEvent: any): void {
    const record = oGbThis.ChargeDetailEmptyRecord;

    const sValidationMsg = oGbThis.validateChargeRow(record, -1);
    if (sValidationMsg.length > 0) {
      ManageMsgPanel.showScreenMessage('error', sValidationMsg, oGbThis);
      return;
    }

    oGbThis.oDataEntity.lhsRateCharges.push(record);
    oGbThis.resetChargeEntryRow();
    ManageMsgPanel.showScreenMessage('info', 'Charge added. Save the sheet to store it.', oGbThis);
  }

  onEditRateCharge(nRowId: number): void {
    const index = oGbThis.oDataEntity.lhsRateCharges.findIndex((r: any) => r.RowId === nRowId);
    if (index === -1) return;

    $("input[name='ChargeHead_input']").val('');

    oGbThis.ChargeDetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oDataEntity.lhsRateCharges[index]));
    oGbThis.isChargeEditMode = true;
    oGbThis.editingChargeIndex = index;

    setTimeout(() => {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.ChargeDetailEmptyRecord, 'RouteChargToChargHead', 'ChargeHead');
    }, 0);
  }

  onUpdateRateCharge(): void {
    if (oGbThis.editingChargeIndex === -1) return;

    const record = oGbThis.ChargeDetailEmptyRecord;

    const sValidationMsg = oGbThis.validateChargeRow(record, oGbThis.editingChargeIndex);
    if (sValidationMsg.length > 0) {
      ManageMsgPanel.showScreenMessage('error', sValidationMsg, oGbThis);
      return;
    }

    /* A row read from the database has to be flagged as an update; a row added in this session
       stays a create until it is saved. */
    if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(record)) {
      record.DataState.DBAction = 2;
    }

    oGbThis.oDataEntity.lhsRateCharges[oGbThis.editingChargeIndex] = { ...record };
    oGbThis.resetChargeEntryRow();
  }

  onCancelChargeEdit(): void {
    oGbThis.resetChargeEntryRow();
  }

  onDeleteRateCharge(nRowId: number): void {
    const index = oGbThis.oDataEntity.lhsRateCharges.findIndex((r: any) => r.RowId === nRowId);
    if (index === -1) return;

    const record = oGbThis.oDataEntity.lhsRateCharges[index];

    /* An unsaved row can simply go; a stored row has to be marked deleted so the ORM removes it. */
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(record)) {
      oGbThis.oDataEntity.lhsRateCharges.splice(index, 1);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsDeleted(record);
    }

    if (oGbThis.editingChargeIndex === index) oGbThis.resetChargeEntryRow();
  }

  private validateChargeRow(record: any, nIgnoreIndex: number): string {
    if (!record.RouteChargToChargHead || record.RouteChargToChargHead.Code === '-1') {
      return 'Select the charge head.';
    }
    if (!record.Amount1 || Number(record.Amount1) <= 0) {
      return 'Enter an amount greater than zero.';
    }

    /* One row per charge head - two rows for the same head would make the rate ambiguous. */
    const sCode = String(record.RouteChargToChargHead.Code);
    const lIsDuplicate = oGbThis.oDataEntity.lhsRateCharges
      .some((x: any, i: number) => i !== nIgnoreIndex
        && !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
        && String(x.RouteChargToChargHead?.Code) === sCode);

    if (lIsDuplicate) return 'That charge head is already on this sheet.';

    return '';
  }

  private resetChargeEntryRow(): void {
    oGbThis.isChargeEditMode = false;
    oGbThis.editingChargeIndex = -1;

    if (oGbThis.sChargeDetailEmpty) {
      oGbThis.ChargeDetailEmptyRecord = JSON.parse(oGbThis.sChargeDetailEmpty);
      oGbThis.ChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    }

    $("input[name='ChargeHead_input']").val('');
    $("input[name='ChargeHead_input']").parent().find('.k-clear-value').addClass('k-hidden');
  }

  /* ------------------------------------------------------------------ page data */

  getRateEntryPageData(): void {
    let oDataInPackets: any = {
      'AppVariableNames': '',
      'AppListRefNames': 'CURRENCY',
      'EntityRowId': sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oLogisticSessionData = oGbThis.oLocalStorageService.getSessionData();

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets['AppVariables']);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets['DropdownList']);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

      oGbThis.sChargeDetailEmpty = oApiResponse.DataOutPackets['ChargesEmptyRecord'];
      oGbThis.ChargeDetailEmptyRecord = JSON.parse(oGbThis.sChargeDetailEmpty);
      oGbThis.ChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.lhsRateMaster)) {
        ManageMsgPanel.showScreenMessage('info', 'Enter the route and its charges to create a rate sheet.', oGbThis);
      } else {
        ManageMsgPanel.showScreenMessage('info', 'Rate sheet open, data can be modified and saved.', oGbThis);
      }
    });
  }

  onClickGoToRateList(): void {
    oGbThis.oRouter.navigate(['LhsRateList'], {
      queryParams: { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    });
  }

  /* ------------------------------------------------------------------ save */

  private managePreSaveValidation(): string {
    const oHead = oGbThis.oDataEntity.lhsRateMaster;

    if (!oHead.FromBranch || oHead.FromBranch.Code === '-1') return 'Please select the From Branch.';
    if (!oHead.ToCity || oHead.ToCity.Code === '-1') return 'Please select the To City.';
    if (oGbThis.getLiveCharges().length < 1) return 'Please add at least one charge head.';
    if (oGbThis.isChargeEditMode) return 'Finish editing the charge row before saving.';

    return '';
  }

  onSubmitRateForm(oEvent: any): void {
    if (oGbThis.isSubmitting) return;

    const sValidationMsg = oGbThis.managePreSaveValidation();
    if (sValidationMsg.length > 0) {
      ManageMsgPanel.showScreenMessage('error', sValidationMsg, oGbThis);
      return;
    }

    if (!confirm('Are you sure you want to save this rate sheet?')) return;

    oGbThis.isSubmitting = true;

    const oDataInPackets: any = { DataEntity: JSON.stringify(oGbThis.oDataEntity) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'saveEntityGraph', oDataInPackets, true, (oApiResponse: any) => {
      oGbThis.isSubmitting = false;

      if (oApiResponse.Result < 0 || oApiResponse.ErrorMsg) {
        const sErrorMsg = oApiResponse.ErrorMsg
          || oApiResponse.DataOutPackets?.StatusMsg
          || 'Something went wrong while saving.';
        ManageMsgPanel.showScreenMessage('error', sErrorMsg, oGbThis);
        return;
      }

      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
      oGbThis.resetChargeEntryRow();

      ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets.StatusMsg, oGbThis);
    });
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ':' + oGbThis.sDebugInfo + '\n' + sDebugText;
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass('fa fa-times-circle');
    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass('fa fa-info-circle');
    }
  }
};
