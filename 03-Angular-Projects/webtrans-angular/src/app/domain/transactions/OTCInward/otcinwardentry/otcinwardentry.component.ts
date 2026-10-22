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
import { ChangeDetectorRef } from '@angular/core';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry, CoreSessionData, CoreSessionService } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
let sGbComponentId = 'LGT_OTCINWARD';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let oGbLhsEnableDisableDataMatrix: any = {};
let ManageGdmSummary: any = {};
@Component({
  selector: 'app-otcinwardentry',
  templateUrl: './otcinwardentry.component.html',
  styleUrls: ['./otcinwardentry.component.css']
})
export class OTCinwardentryComponent implements OnInit {
  @ViewChildren('Agency,DeliveryArea,CollectionArea,FromBranch,ToBranch,ItemType,VehiclertoNo,VehicleType,VehicleVendor,btnSelectLrListAvailableForSTockTransfer', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private cdRef: ChangeDetectorRef,
    private oUxMsgService: UxMsgService
  ) { }
  aSkipChargesInDisplay: string[] = [];
  oSummary: any = {
    TOTAL: {
      GCCount: 0,
      Quantity: 0,
      Weight: 0,
      Amount: 0
    }
  };
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsga: string = '';
  sUxMsgModea: string = '';
  transformedDetails: any[] = []
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewPart: boolean = true;
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLRHeadEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  // oLRChargesEmptyRecord: any = {};
  oLRChargesEmptyRecord: any[] = [];
  totalAmount: number = 0;
  advanceAmount: number = 0;
  balanceAmount: number = 0;
  //sPageSource: string = 'TRANSFER';
  lPageSource: boolean = false;
  lHideSaveAndAddNew: boolean = false;
  lHideReceiveButton: boolean = false;
  oLRDetails: any[] = [];
  oLRGridList: any[] = [];
  oLRCharges = [];
  isEditMode: boolean = false;
  isLREditMode: boolean = false;
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.isEditMode = !!sGbEntityRowId && sGbEntityRowId !== '-1';

      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData();
    });
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "AppVar_CN_IS_CHARGES_ViSIBLE",
      "AppListRefNames": "BILL_RECEIPT_TYPES,PACKAGING_TYPES,GEN_UNITS,LR_PAYMENT_TYPES",
      "EntityRowId": sGbEntityRowId
    }
    oGbThis.oRestApiService.getPostApiResponse('LGT_OTCINWARD', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '', sLoadMsgDetail: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("Data", oGbThis.oDataEntity);
      oGbThis.sLRHeadEmpty = oApiResponse.DataOutPackets["HeadEmptyRecord"];
      oGbThis.oLRHeadEmptyRecord = JSON.parse(oGbThis.sLRHeadEmpty);
      console.log("HeadEmptyRecord", oGbThis.sLRHeadEmpty)
      oGbThis.sLRDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmpty);
      console.log("DetailEmptyRecord", oGbThis.sLRDetailEmpty)
      oGbThis.sLRCharges = oApiResponse.DataOutPackets["ChargesEmptyRecord"];
      oGbThis.oLRChargesEmptyRecord = JSON.parse(oGbThis.sLRCharges);
      const emptyChargeObj = JSON.parse(oGbThis.sLRCharges);
      oGbThis.oLRChargesEmptyRecord = (oGbThis.oDataEntity.lrCharges || []).map((charge: any) => {
        return {
          ...JSON.parse(JSON.stringify(emptyChargeObj)),
          ChargeHead: charge.ChargeHead,
          ChargeCode: charge.ChargeCode,
          ChargeIndexNo: charge.ChargeIndexNo,
          Amount: 0,
          RowId: 0,
          ParentRowId: charge.ParentRowId || 0
        };
      });

      console.log("ChargesEmptyRecord", oGbThis.oLRChargesEmptyRecord);
      // console.log("ChargesEmptyRecord", oGbThis.sLRCharges)
      oGbThis.oLRHeadEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.oLRDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.oLRChargesEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)
      oGbThis.oLRHeadEmptyRecord.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      if (sGbEntityRowId === '-1') {
        oGbThis.oDataEntity.OtcinwardHead.InwardDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.OtcinwardHead.InwardDate);
        oGbThis.oDataEntity.OtcinwardHead.AgencyDocDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.OtcinwardHead.AgencyDocDate);
        oGbThis.oLRHeadEmptyRecord.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oLRHeadEmptyRecord.EntryDate);
        oGbThis.oLRHeadEmptyRecord.CreationDate = new Date();
        oGbThis.oDataEntity.OtcinwardHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.OtcinwardHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.OtcinwardHead.Department.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.OtcinwardHead.Department.Text = oGbThis.oLogisticSessionData.LoginDept.Text;
        oGbThis.oDataEntity.OtcinwardHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.OtcinwardHead.CreatedBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.OtcinwardHead.busAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.OtcinwardHead.busAccount.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;
        oGbThis.oDataEntity.OtcinwardHead.FinancialYear.Code = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.OtcinwardHead.FinancialYear.Text = oGbThis.oLogisticSessionData.FinancialYearObj.Text;
        oGbThis.oLRHeadEmptyRecord.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oLRHeadEmptyRecord.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oLRHeadEmptyRecord.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oLRHeadEmptyRecord.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oLRHeadEmptyRecord.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oLRHeadEmptyRecord.CreatedForBusDept.Text = oGbThis.oLogisticSessionData.LoginDept.Text;
        oGbThis.oLRHeadEmptyRecord.FromBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oLRHeadEmptyRecord.FromBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oLRHeadEmptyRecord.CurrentBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oLRHeadEmptyRecord.CurrentBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oLRHeadEmptyRecord.UserCreated.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oLRHeadEmptyRecord.UserCreated.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please enter data to create new Docket entry', 'detail');
      }

      else {
        oGbThis.oDataEntity.OtcinwardHead.InwardDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.OtcinwardHead.InwardDate);
        oGbThis.oDataEntity.OtcinwardHead.AgencyDocDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.OtcinwardHead.AgencyDocDate);
        oGbThis.oLRHeadEmptyRecord.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oLRHeadEmptyRecord.EntryDate);
        oGbThis.oLRHeadEmptyRecord.CreationDate = new Date();
        oGbThis.oDataEntity.OtcinwardHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.OtcinwardHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.OtcinwardHead.Department.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.OtcinwardHead.Department.Text = oGbThis.oLogisticSessionData.LoginDept.Text;
        oGbThis.oDataEntity.OtcinwardHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.OtcinwardHead.CreatedBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.OtcinwardHead.busAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.OtcinwardHead.busAccount.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;
        oGbThis.oDataEntity.OtcinwardHead.FinancialYear.Code = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.OtcinwardHead.FinancialYear.Text = oGbThis.oLogisticSessionData.FinancialYearObj.Text;
        oGbThis.oLRHeadEmptyRecord.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oLRHeadEmptyRecord.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oLRHeadEmptyRecord.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oLRHeadEmptyRecord.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oLRHeadEmptyRecord.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oLRHeadEmptyRecord.CreatedForBusDept.Text = oGbThis.oLogisticSessionData.LoginDept.Text;
        oGbThis.oLRHeadEmptyRecord.FromBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oLRHeadEmptyRecord.FromBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oLRHeadEmptyRecord.CurrentBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oLRHeadEmptyRecord.CurrentBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oLRHeadEmptyRecord.UserCreated.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oLRHeadEmptyRecord.UserCreated.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      }
      oGbThis.calculateTotalAmount();
      // oGbThis.loadLRGridData(sGbEntityRowId);
      if (sGbEntityRowId !== '-1') {
        oGbThis.loadLRGridData(sGbEntityRowId);
      } else {
        oGbThis.oLRGridList = [];
      }
      oGbThis.processIsFinalEnableDisableDataMatrix();
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }



  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  ngAfterViewInit(): void {
    //oGbThis.calculateTotalAmount();
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.OtcinwardHead)) {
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
      case 'SelectAgencyForOtcInward':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromLocation':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToLocation':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToBranchForVehicleTat':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'selectItem':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      default:
    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectAgencyForOtcInward':
        oGbThis.oDataEntity.OtcinwardHead.Agency.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.OtcinwardHead.Agency.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Agency';
        break;
      case 'SelectFromLocation':
        oGbThis.oLRHeadEmptyRecord.CollectionArea.Code = aSelectedRecords[0].Code;
        oGbThis.oLRHeadEmptyRecord.CollectionArea.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CollectionArea';
        break;
      case 'SelectToLocation':
        oGbThis.oLRHeadEmptyRecord.DeliveryArea.Code = aSelectedRecords[0].Code;
        oGbThis.oLRHeadEmptyRecord.DeliveryArea.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'DeliveryArea';
        break;
      case 'SelectToBranchForVehicleTat':
        oGbThis.oLRHeadEmptyRecord.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLRHeadEmptyRecord.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'selectItem':
        oGbThis.oLRDetailEmptyRecord.ItemType.Code = aSelectedRecords[0].Code;
        oGbThis.oLRDetailEmptyRecord.ItemType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ItemType';
        break;
      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectAgencyForOtcInward':
        oGbThis.oDataEntity.OtcinwardHead.Agency = oEmptyFk;
        sFieldName = 'Agency';
        break;
      case 'SelectFromLocation':
        oGbThis.oLRHeadEmptyRecord.CollectionArea = oEmptyFk;
        sFieldName = 'CollectionArea';
        break;
      case 'SelectToLocation':
        oGbThis.oLRHeadEmptyRecord.DeliveryArea = oEmptyFk;
        sFieldName = 'DeliveryArea';
        break;
      case 'SelectToBranchForVehicleTat':
        oGbThis.oLRHeadEmptyRecord.ToBranch = oEmptyFk;
        sFieldName = 'ToBranch';
        break;
      case 'selectItem':
        oGbThis.oLRDetailEmptyRecord.ItemType = oEmptyFk;
        sFieldName = 'ItemType';
        break;
      default:
    }


    return oPageFkFieldsKeys;
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "otcinwardentry";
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
    let sRoutePath: string = "otcinwardviewlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  onFormChangeEvent(oEvent: any) {
  }
  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
      sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean =
        oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
          oGbThis.oDataEntity.OtcinwardHead
        );
    const invalidField = oGbThis.Managepresavevalidation(); if (invalidField) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'head'
      );
      return;
    }

    // ✅ NEW VALIDATION (VERY IMPORTANT)
    const hasInwardId = oGbThis.oDataEntity?.OtcinwardHead?.InwardId
      && oGbThis.oDataEntity?.OtcinwardHead?.InwardId !== '-1';

    const lrCount = oGbThis.oLRGridList?.length || 0;

    if (hasInwardId && lrCount === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Please add at least one Docket Detail before saving the entry.',
        'head'
      );
      return;
    }

    const isFinalChecked = oGbThis.oDataEntity?.OtcinwardHead?.IsFinal;
    const pendingCount = Number(oGbThis.oDataEntity?.OtcinwardHead?.PendingDockectCount || 0);

    if (isFinalChecked && pendingCount > 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Cannot Final & Close. ${pendingCount} docket(s) are still pending.`,
        'head'
      );
      return;
    }

    if (!confirm('Are you sure you want to Save Entry?')) {
      return;
    }
    oGbThis.oRestApiService.getPostApiResponse('LGT_OTCINWARD', sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            'head'
          );
          return;
        }
        const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
          .afterClosed().subscribe(() => {
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            sGbEntityRowId = updatedrowid;
            oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              statusMessage,
              oGbThis
            );
          });
      }
    );
  }

  Managepresavevalidation(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.OtcinwardHead?.Agency?.Text, codeValue: oGbThis.oDataEntity?.OtcinwardHead?.Agency?.Code, name: 'Agency Name' },
      { textValue: oGbThis.oDataEntity?.OtcinwardHead?.AgencyDocDate, codeValue: null, name: 'Agency Doc Date' },
      { textValue: oGbThis.oDataEntity?.OtcinwardHead?.AgencyDocNo, codeValue: null, name: 'Agency Doc No' },
      { textValue: oGbThis.oDataEntity?.OtcinwardHead?.TotalDocketCnt, codeValue: null, name: 'Total Docket Cnt' }

    ];
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;
      if (textValue === null || textValue === undefined) {
        return name;
      }
      if (typeof textValue === 'string' && textValue.trim() === '') {
        return name;
      }
      if (typeof textValue === 'number' && textValue <= 0) {
        return name;
      }
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name;
      }
    }

    // ✅ NEW VALIDATION: Advance <= Total Commission
    const totalCommission = Number(oGbThis.oDataEntity?.OtcinwardHead?.TotalCommision || 0);
    const advance = Number(oGbThis.oDataEntity?.OtcinwardHead?.Advance || 0);

    if (advance > totalCommission) {
      return 'Advance cannot be greater than Total Commission';
    }
    if (oGbThis.oDataEntity?.OtcinwardHead?.AgencyDocNo && oGbThis.oDataEntity.OtcinwardHead.AgencyDocNo.length > 500) {
      return 'Agency Doc No';
    }

    const inwardDate = oGbThis.oDataEntity?.OtcinwardHead?.InwardDate;

    if (inwardDate) {
      const selectedDate = new Date(inwardDate);
      const currentDate = new Date();

      if (selectedDate > currentDate) {
        return 'Inward Date cannot be a future date';
      }
    }

    const agencyDocDate = oGbThis.oDataEntity?.OtcinwardHead?.AgencyDocDate;

    if (agencyDocDate) {
      const selectedDate = new Date(agencyDocDate);
      const currentDate = new Date();

      if (selectedDate > currentDate) {
        return 'Agency Doc Date cannot be a future date';
      }
    }
    return null;
  }
  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.OtcinwardHead?.IsDisable);
    // console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }
  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'PACKAGING_TYPES':
        const PACKAGING_TYPES = oGbThis.oAppDataLists.PACKAGING_TYPES.find(
          (option) =>
            option.Code === oGbThis.oLRDetailEmptyRecord.PackingType.Code,
        );
        if (PACKAGING_TYPES) {
          oGbThis.oLRDetailEmptyRecord.PackingType.Text = PACKAGING_TYPES.Text;
        }
        console.log(
          'package type',
          oGbThis.oLRDetailEmptyRecord.PackingType.Code,
          oGbThis.oLRDetailEmptyRecord.PackingType.Text,
        );
        break;
      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option) =>
            option.Code === oGbThis.oLRDetailEmptyRecord.GeneralUnits.Code,
        );
        if (GEN_UNITS) {
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text = GEN_UNITS.Text;
        }
        console.log(
          'GenUnits type ',
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Code,
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text,
        );
        const CnText = oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text;
        if (CnText === 'Volume CFT') {
          oGbThis.showVolumeCFTDetails = true;
        } else {
          oGbThis.showVolumeCFTDetails = false;
        }
        break;
      case 'LR_PAYMENT_TYPES':
        const LR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
          (option) =>
            option.Code === oGbThis.oLRHeadEmptyRecord?.PaymentType.Code,
        );
        if (LR_PAYMENT_TYPES) {
          oGbThis.oLRHeadEmptyRecord.Text = LR_PAYMENT_TYPES.Text;
        }
        console.log(
          'billing type ',
          oGbThis.oLRHeadEmptyRecord?.PaymentType.Code,
          oGbThis.oLRHeadEmptyRecord.PaymentType.Text,
        );
        break;
      default:
    }
  }
  //Details Part
  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    const lrHead = oGbThis.oLRHeadEmptyRecord;
    if (!lrHead) return false;
    // Global lock
    if (!lrHead.IsLrEntryEditable) {
      return true;
    }
    switch (sControlId) {
      case 'lrid':
        return !lrHead.IsManualCN;
      case 'IsManualCN':
        return false;
    }
    return false;
  }

  //
  isSubmittinglr: boolean = false;
  onSubmitLrForm(oEvent: any): void {
    // ✅ NEW VALIDATION (VERY IMPORTANT)
    // const totalDocket = Number(oGbThis.oDataEntity?.OtcinwardHead?.TotalDocketCnt || 0);
    // const enteredCount = oGbThis.oLRGridList?.length || 0;
    // if (!oGbThis.isEditMode && totalDocket > 0 && enteredCount >= totalDocket) {
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     'Cant add Docket Total no of Docket in franchise are Completed.',
    //     'detail'
    //   );
    //   return;
    // }
    // const totalDocket = parseInt(oGbThis.oDataEntity?.OtcinwardHead?.TotalDocketCnt ?? '0', 10);
    // const enteredCount = Number(oGbThis.oLRGridList?.length ?? 0);
    // console.log("TotalDocket:", totalDocket, "Entered:", enteredCount);
    // if (totalDocket > 0 && enteredCount >= totalDocket) {
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     'Cannot add more Docket. Franchise limit completed.',
    //     'detail'
    //   );
    //   return;
    // }

    const totalDocket = Number(
      oGbThis.oDataEntity?.OtcinwardHead?.TotalDocketCnt || 0
    );

    const enteredCount = oGbThis.oLRGridList?.length || 0;

    // ✅ New LR Add Validation
    if (
      !oGbThis.isLREditMode &&
      totalDocket > 0 &&
      enteredCount >= totalDocket
    ) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        // `Cannot add more Docket. Maximum ${totalDocket} docket(s) allowed.`,
        'Cannot add more Docket. Total Docket Count in Franchise is already completed.',
        'detail'
      );
      return;
    }
    if (oGbThis.isSubmittinglr) return;
    oGbThis.oLRHeadEmptyRecord.InwardId = sGbEntityRowId;
    oGbThis.oLRHeadEmptyRecord.Consignor.Code = 1879177151;
    oGbThis.oLRHeadEmptyRecord.Consignee.Code = 1879177151;
    oGbThis.oLRHeadEmptyRecord.CollectionType.Code = 268435456;
    oGbThis.oLRHeadEmptyRecord.BillingParty.Code = 268925861;
    oGbThis.oLRHeadEmptyRecord.VehicleType.Code = 12;
    oGbThis.oLRHeadEmptyRecord.DeliveryType.Code = 268435460;
    oGbThis.oLRHeadEmptyRecord.LrType.Code = 268435540;
    oGbThis.oLRHeadEmptyRecord.VehicleNo.Code = 268463066;
    oGbThis.oLRHeadEmptyRecord.PayableBy.Code = 268435789;
    oGbThis.oLRHeadEmptyRecord.CCType.Code = 268435789;
    oGbThis.oLRHeadEmptyRecord.OperationalStatus.Code = 268435629;
    oGbThis.oLRHeadEmptyRecord.TransportMode.Code = 268436534;
    oGbThis.oLRHeadEmptyRecord.ModeOfPayment.Code = 268435632;
    // oGbThis.oLRChargesEmptyRecord.ChargeBusinessProcess.Code = 268435565;

    oGbThis.oLRDetails = [oGbThis.oLRDetailEmptyRecord];
    // oGbThis.oLRCharges = oGbThis.oDataEntity.lrCharges || [];
    // oGbThis.oLRCharges = oGbThis.oLRChargesEmptyRecord || [];
    oGbThis.oLRDetails = [oGbThis.oLRDetailEmptyRecord];

    oGbThis.oLRCharges = (oGbThis.oLRChargesEmptyRecord || []).map((charge: any) => {
      return {
        ...charge,

        ChargeBusinessProcess: {
          Code: 268435565,
          Text: 'Booking'
        }
      };
    });
    let sUserEntryLhsEntityGraph = JSON.stringify({
      lrHead: oGbThis.oLRHeadEmptyRecord,
      lrDetails: oGbThis.oLRDetails,
      lrCharges: oGbThis.oLRCharges
    });
    let oDataInPackets = { DataEntity: sUserEntryLhsEntityGraph };
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'detail'
      );
      return;
    }

    if (!confirm('Are you sure you want to Save Entry?')) return;
    oGbThis.isSubmittinglr = true;
    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveEntityGraph_forLR',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          oGbThis.isSubmittinglr = false;
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            'detail'
          );
          return;
        }
        const statusMessage = oApiResponse.DataOutPackets['StatusMsg'];
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
          .afterClosed()
          .subscribe(() => {
            const inwardId = oGbThis.oDataEntity?.OtcinwardHead?.RowId;
            console.log("Correct InwardId:", inwardId);
            oGbThis.loadLRGridData(inwardId);
            oGbThis.oLRHeadEmptyRecord = JSON.parse(oGbThis.sLRHeadEmpty);
            oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmpty);
            // oGbThis.oLRChargesEmptyRecord = JSON.parse(oGbThis.sLRCharges);
              oGbThis.isLREditMode = false;

            const emptyChargeObj = JSON.parse(oGbThis.sLRCharges);

            oGbThis.oLRChargesEmptyRecord =
              (oGbThis.oDataEntity.lrCharges || []).map((charge: any) => {
                return {
                  ...JSON.parse(JSON.stringify(emptyChargeObj)),
                  ChargeHead: charge.ChargeHead,
                  ChargeCode: charge.ChargeCode,
                  ChargeIndexNo: charge.ChargeIndexNo,
                  Amount: 0,
                  RowId: 0,
                  ParentRowId: 0
                };
              });
            oGbThis.oLRDetails = [];
            oGbThis.oLRCharges = [];
            oGbThis.oComboDialogService.autoPopulateComboTexts(
              oGbThis.oLRHeadEmptyRecord,
              'CollectionArea,DeliveryArea,ToBranch',
              'CollectionArea,DeliveryArea,ToBranch'
            );

            oGbThis.oComboDialogService.autoPopulateComboTexts(
              oGbThis.oLRDetailEmptyRecord,
              'ItemType',
              'ItemType'
            );
            oGbThis.cdRef.detectChanges();
            oGbThis.onSubmitForm(null, true); // skipConfirm = true
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              statusMessage,
              oGbThis
            );
            oGbThis.isSubmittinglr = false;
          });
      }
    );
  }

  validateForm(): string | null {
    const requiredFields = [
      { value: oGbThis.oLRHeadEmptyRecord?.ManualCnId, name: 'Reference No' },
      { value: oGbThis.oLRHeadEmptyRecord?.CreationDate, name: 'Date' },
      { value: oGbThis.oLRHeadEmptyRecord?.CollectionArea?.Text, name: 'From Location' },
      { value: oGbThis.oLRHeadEmptyRecord?.DeliveryArea?.Text, name: 'To Location' },
      { value: oGbThis.oLRHeadEmptyRecord?.ToBranch?.Text, name: 'To Branch' },
      { value: oGbThis.oLRHeadEmptyRecord?.ConsignorName, name: 'Consignor' },
      { value: oGbThis.oLRHeadEmptyRecord?.ConsigneeName, name: 'Consignee' },
      // { value: oGbThis.oLRHeadEmptyRecord?.DeliveryAddress?.Text, name: 'Delivery Address' },
      { value: oGbThis.oLRHeadEmptyRecord?.PaymentType?.Code, name: 'PaymentType' },
      { value: oGbThis.oLRDetailEmptyRecord?.ItemType?.Text, name: 'Items' },
      { value: oGbThis.oLRDetailEmptyRecord?.PackingType?.Code, name: 'Package Type' },
      { value: oGbThis.oLRDetailEmptyRecord?.ItemQty, name: 'Quantity' },
      { value: oGbThis.oLRDetailEmptyRecord?.ItemActualWeight, name: 'Weight' },
      { value: oGbThis.oLRDetailEmptyRecord?.ItemChargedWeight, name: 'Charged Weight' },
      { value: oGbThis.oLRDetailEmptyRecord?.GeneralUnits?.Code, name: 'Unit' }
    ];

    for (const field of requiredFields) {
      if (
        field.value === null ||
        field.value === undefined ||
        field.value === '' ||
        field.value === 0
      ) {
        return field.name;
      }
    }
    const entryDate = oGbThis.oLRHeadEmptyRecord?.EntryDate;

    if (entryDate) {
      const selectedDate = new Date(entryDate);
      const currentDate = new Date();

      if (selectedDate > currentDate) {
        return 'Entry Date cannot be a future date';
      }
    }
    return null;
  }
  isAppVarTrue(key: string): boolean {
    return oGbThis.oAppVariables?.[key] === '1';
  }
  formColumnClass(key: string): string {
    var res = this.isAppVarTrue(key);
    return res ? 'col-lg-9' : 'col-lg-12';
  }
  onChangeCharges(olrCharge: any) {
    console.log('charges', olrCharge);
    if (olrCharge.RowId > 0) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(olrCharge);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(olrCharge);
    }
  }
  calculateTotalAmount(): void {
    // const charges = oGbThis.oDataEntity?.lrCharges || [];
    const charges = oGbThis.oLRChargesEmptyRecord || [];
    const total = charges.reduce(
      (sum: number, charge: any) => sum + (Number(charge?.Amount) || 0),
      0
    );
    oGbThis.oLRHeadEmptyRecord.GrandTotal = total; // OK if LR save uses this
    this.calculateSummaryFromGrid();
  }

  loadLRGridData(inwardId: number) {
    console.log("Calling API with InwardId:", inwardId);

    if (!inwardId || inwardId === -1 || oGbThis.inwardId === '-1') {
      this.oLRGridList = [];
      this.calculateSummaryFromGrid();
      this.calculateDocketCounts();
      return;
    }
    let sInputData = JSON.stringify({
      nTopRows: 100,
      sUserSearchText: '',
      sExcludeRowIds: '',
      nLRRowId: null,
      nInwardId: inwardId
    });
    let oDataInPackets = { sInputData };
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getOTCLRList',
      oDataInPackets,
      true,
      (response: any) => {
        if (response.Result < 0) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            response.ErrorMsg,
            'detail'
          );
          return;
        }
        const rawData = response.DataOutPackets['LRList'];
        console.log("RAW LR LIST:", rawData);
        oGbThis.oLRGridList = rawData ? JSON.parse(rawData) : [];
        console.log("PARSED GRID:", oGbThis.oLRGridList);
        // oGbThis.cdRef.detectChanges();
        // setTimeout(() => {
        //   this.oLRGridList = rawData ? JSON.parse(rawData) : [];
        //   console.log("Grid Data:", this.oLRGridList);
        //   this.calculateSummaryFromGrid();
        //   this.calculateDocketCounts();
        //   this.cdRef.detectChanges();
        // });

        setTimeout(() => {
          this.oLRGridList = rawData ? JSON.parse(rawData) : [];

          console.log("Grid Data:", this.oLRGridList);
          console.log("First Row:", this.oLRGridList[0]);

          this.calculateSummaryFromGrid();
          this.calculateDocketCounts();

          this.cdRef.detectChanges();
        }, 100);
      }
    );
  }

  openEditLRRecord(RowId: number) {
    if (!RowId) return;
    let oDataInPackets = {
      EntityRowId: RowId.toString()
    };
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getEntityGraph_lr',
      oDataInPackets,
      true,
      (response: any) => {
        if (response.Result < 0) return;
        const oData = JSON.parse(
          response.DataOutPackets['DataEntity'],
        );
        console.log("FULL API:", oData);
        this.oLRHeadEmptyRecord = JSON.parse(JSON.stringify(oData.lrHead));
        this.oLRDetailEmptyRecord = JSON.parse(JSON.stringify(oData.lrDetails[0]));
        // oGbThis.lrCharges = JSON.parse(JSON.stringify(oData.lrCharges));
        console.log("CT:", oData.lrCharges);
        oGbThis.oLRChargesEmptyRecord = JSON.parse(JSON.stringify(oData.lrCharges || []));


        oGbThis.isEditMode = true;
        // ✅ ADD THIS HERE
        oGbThis.isLREditMode = true;


        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oLRHeadEmptyRecord,
          'CollectionArea,DeliveryArea,ToBranch',
          'CollectionArea,DeliveryArea,ToBranch'
        );

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oLRDetailEmptyRecord,
          'ItemType',
          'ItemType'
        );
        ManageMsgPanel.showScreenMessage(
          MsgType.Info,
          'Selected record is open for editing. You can modify and save the data.',
          'detail'
        );
        setTimeout(() => {
          this.cdRef.detectChanges();
        }, 50);
      }
    );
  }

  // calculateSummaryFromGrid(): void {
  //   const grid = this.oLRGridList || [];
  //   let totalQty = 0;
  //   let totalWeight = 0;
  //   let totalTBB = 0;
  //   let totalPaid = 0;
  //   let totalToPay = 0;
  //   grid.forEach((row: any) => {
  //     // Quantity
  //     totalQty += Number(row?.Qty || 0);
  //     // Weight
  //     totalWeight += Number(row?.Weight || 0);
  //     // Payment Type Count
  //     const payType = (row?.PayType || '').toUpperCase();
  //     if (payType === 'TBB') totalTBB++;
  //     else if (payType === 'PAID') totalPaid++;
  //     else if (payType === 'TO PAY') totalToPay++;
  //   });
  //   this.oSummary = {
  //     TOTAL: {
  //       TotalQty: totalQty,
  //       TotalActualWeight: totalWeight,
  //       TotalChargeWeight: totalWeight,
  //       TotalTBBAmt: totalTBB,
  //       TotalPaidAmt: totalPaid,
  //       TotalToPayAmt: totalToPay,
  //       TotalAmount: this.oLRHeadEmptyRecord?.GrandTotal || 0
  //     }
  //   };
  //   console.log("✅ Summary Calculated:", this.oSummary);
  // }


  calculateSummaryFromGrid(): void {
    const grid = this.oLRGridList || [];

    let totalQty = 0;
    let totalWeight = 0;
    let totalAmount = 0;
    let totalPaid = 0;
    let totalTBB = 0;
    let totalToPay = 0;

    grid.forEach((row: any) => {

      totalQty += Number(row?.Qty || 0);
      totalWeight += Number(row?.Weight || 0);

      const grandTotal = Number(row?.GrandTotal || 0);
      totalAmount += grandTotal;

      const payType = (row?.PayType || '').toUpperCase();

      if (payType === 'PAID') {
        totalPaid += grandTotal;
      }
      else if (payType === 'TBB') {
        totalTBB += grandTotal;
      }
      else if (payType === 'TO PAY' || payType === 'TOPAY') {
        totalToPay += grandTotal;
      }
    });

    this.oSummary = {
      TOTAL: {
        TotalQty: totalQty,
        TotalActualWeight: totalWeight,
        TotalChargeWeight: totalWeight,
        TotalPaidAmt: totalPaid,
        TotalTBBAmt: totalTBB,
        TotalToPayAmt: totalToPay,
        TotalAmount: totalAmount
      }
    };

    console.log('SUMMARY =>', this.oSummary);
  }

  calculateDocketCounts(): void {
    const totalDocket = Number(this.oDataEntity?.OtcinwardHead?.TotalDocketCnt || 0);
    if (!totalDocket || totalDocket <= 0) {
      this.oDataEntity.OtcinwardHead.EnteredDockectCount = 0;
      this.oDataEntity.OtcinwardHead.PendingDockectCount = 0;
      return;
    }
    // ✅ Prevent wrong UI (Entered should not exceed Total)
    const actualEntered = this.oLRGridList?.length || 0;
    const enteredCount = Math.min(actualEntered, totalDocket);
    this.oDataEntity.OtcinwardHead.EnteredDockectCount = enteredCount;
    const pending = totalDocket - enteredCount;
    this.oDataEntity.OtcinwardHead.PendingDockectCount = pending >= 0 ? pending : 0;
  }





  deleteLRRecord(index: number): void {
    if (!confirm('Are you sure you want to delete this LR?')) {
      return;
    }
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oLRGridList
    );
    oGbThis.calculateSummaryFromGrid();
    oGbThis.calculateDocketCounts();
    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      'LR deleted successfully.',
      'detail'
    );
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
