import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ApiMessageService } from 'src/app/framework/core/api-message.service';

let sGbComponentId = 'LGT_FTLLHS';           // Lhs Entry and View list both
let sGbCallApiContext = 'CALL-API';       // Call API context for small API call methods to manage in same function
let sGbProcessApiContext = 'PROCESS-API'; // Process API result context for small API call methods in same function

let ManageLhsEntityState: any = {};
let ManageDemandProcess: any = {};
let ManageLhsGdmDataActions: any = {};
let ManagePreSaveValidations: any = {};
let ManageLhsApplyContract: any = {};
let ManagePetrolPumpVendor: any = {};
let ManageAddManualRoutes: any = {};
let ManageGstCalc: any = {};

let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbLhsEnableDisableDataMatrix: any = {};

enum TypeOfLhsRoutes {
  AdhocOnActualParking = 0,
  MasterDataDriven = 1,
  ManualEntry = 2
}

// Mutually exclusive GST tax pairs
enum TypeOfGstTax {
  UnionGst = 0,
  CentralStateGst = 1,
  IntegratedGst = 2
}

@Component({
  selector: 'app-ftllhsentry',
  templateUrl: './ftllhsentry.component.html',
  styleUrls: ['./ftllhsentry.component.css']
})
export class FtllhsentryComponent implements OnInit {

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
    public oApiMessageService: ApiMessageService
  ) { }

  @ViewChildren('FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,Driver,PetrolPumpVendor,TouchingBranch,BalancePayableAtBranch,PayableAtBranch,btnSelectGdmListAvailableForLhs,btnSelectGcListAvailableForGdm,BankName', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  lPageDataLoadCompleted: boolean = false;
  sActiveDataTab: string = 'MainEntry';
  nComboSetupStage: number = 0;
  editingAddExpinIndex: number | null = null;

  //oLogisticSessionData: LogisticSessionData	= JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  /* Each page will have 'oLhsDataEntity' to 'o<componentid>DataEntity' */
  oLhsDataEntity: any = {};
  oLhsEmptyRecords: any = {};
  lDirectPrintNewLhs: boolean = true;
  sGdmDetailEmpty: any = {};
  GdmDetailEmptyRecord: any = {};
  /* All data model variables to manager LHS advances data binding to HTML controls/grid */
  nLhsAdvanceActiveRecord: number = 0;
  sExtendedAdvanceDivClass: string = 'lhs-advance-display-off';
  oAdvanceActiveFormData: any = {};
  AddExpEmptyRecord: any;
  sAddExpDetailEmpty: string;
  aSkipChargesInDisplay: string[] = ['ADV', 'BAL', 'TDS'];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lhsAdvanceChargeHeads: ObjectReference[] = [];
  lhsExpenseChargeHeads: ObjectReference[] = [];
  sApiCallContext: string = "";
  sApiOutput: string = 'API JSON output text';
  sEnableDisableTest: string = null;

  oTouchingBranch: ObjectReference = { "Code": "-1", "Text": "" };
  sLhsRouteFormContainerClass: string = '';

  /* Section 1 - Page load and initializations */
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.getLhsEntryPageData();


    });
  }
  isTrackingFieldsEnabled(): boolean {
    return false;
  }


  calculateFreight(): void {

    console.log('Weight:', oGbThis.oLhsDataEntity.lhsHead.Weight);
    console.log('Rate:', oGbThis.oLhsDataEntity.lhsHead.Lhsrate);

    const weight = Number(oGbThis.oLhsDataEntity.lhsHead.Weight || 0);
    const rate = Number(oGbThis.oLhsDataEntity.lhsHead.Lhsrate || 0);

    const freightAmount = weight * rate;

    const freightCharge = oGbThis.oLhsDataEntity.lhsCharges.find(
      x => x.ChargeHead?.Text?.toUpperCase() === 'FREIGHT'
    );

    if (freightCharge) {
      freightCharge.Amount = freightAmount;
    }
  }
  isFreightAutoCalculated(oLhsCharge: any): boolean {

    if (oLhsCharge.ChargeCode !== 'FRT') {
      return false;
    }

    return Number(this.oLhsDataEntity.lhsHead.Weight) > 0
      && Number(this.oLhsDataEntity.lhsHead.Lhsrate) > 0;
  }
  allowOnlyNumbers(event: KeyboardEvent) {
  const charCode = event.which ? event.which : event.keyCode;

  if (charCode < 48 || charCode > 57) {
    event.preventDefault();
  }
}
  getLhsEntryPageData(): void {
    let sContext = 'getLhsEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "CHECKGDM_EWAYBILL,IsRouteComp,vech_owner_mkt_min_frt,MaxWeight,PurchaseCntrOnPartyArea,Mkt_Fr_percent_ratio,vech_market_percentage,APPLY_CONTRACTLHS_LAR,LGT_LHS_PRINT_URL,CHARGESEDIT,LGT_IS_FRT_AND_OTH_CHR,LGT_ISAUTOSET_LRDATA_TOLHS",
        "AppListRefNames": "GEN_UNITS,GDM_TYPE,LHS_STATUS,LHS_ROUTE_STATUS,LHS_DEMAND_STATUS,VEHICLE_OWNER_TYPE,BILL_RECEIPT_TYPES,BANK_NAME,CHALLEN_TYPE,CHALLAN_DOC_TYPE",
        "EntityRowId": sGbEntityRowId
      };

    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets["LhsDataEntity"]);
      const oHead: any = oGbThis.oLhsDataEntity.lhsHead;
      oHead.Driver = oHead.Driver || { Code: '-1', Text: '' };
      if (!oHead.Driver.Text && oHead.DriverName) {
        oHead.Driver.Text = oHead.DriverName;
      }
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.lhsAdvanceChargeHeads = JSON.parse(oApiResponse.DataOutPackets["LhsAdvanceChargeHeads"]);
      oGbThis.lhsExpenseChargeHeads = JSON.parse(oApiResponse.DataOutPackets["LhsExpenseChargeHeads"]);
      console.log(" oGbThis.oAppVariables", oGbThis.oAppVariables);
      //   oGbThis.oAppDataLists.GEN_UNITS =
      // oGbThis.oAppDataLists.GEN_UNITS.filter(
      //     x => x.Text === 'Please Select' || x.Text.to === 'Tonnes'
      // );
      const tonnesObj = oGbThis.oAppDataLists.GEN_UNITS.find(
        x => x.Text?.toLowerCase() === 'tonnes'
      );
 const ftl = oGbThis.oAppDataLists.GDM_TYPE.find(
        x => x.Text?.toLowerCase() === 'ftl'
      );
       if (ftl  && oGbThis.oLhsDataEntity.lhsHead.RowId < 1) {
        oGbThis.oLhsDataEntity.lhsHead.LoadType.Code = ftl.Code;
        oGbThis.oLhsDataEntity.lhsHead.LoadType.Text = ftl.Text;
      }

      oGbThis.oAppDataLists.GEN_UNITS =
        oGbThis.oAppDataLists.GEN_UNITS.filter(
          x =>
            x.Text?.toLowerCase() === 'please select' ||
            x.Text?.toLowerCase() === 'tonnes'
        );

      if (tonnesObj && oGbThis.oLhsDataEntity.lhsHead.LhsUnit.Code < 0) {
        oGbThis.oLhsDataEntity.lhsHead.LhsUnit.Code = tonnesObj.Code;
        oGbThis.oLhsDataEntity.lhsHead.LhsUnit.Text = tonnesObj.Text;
      }
      console.log(" oGbThis.oAppDataLists", oGbThis.oAppDataLists);
      oGbThis.oLhsEmptyRecords["LhsAdvance"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets["LhsEmptyRecords"])["LhsAdvance"]);
      oGbThis.oLhsEmptyRecords["LhsDetail"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets["LhsEmptyRecords"])["LhsDetail"]);
      oGbThis.oLhsEmptyRecords["LhsRoute"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets["LhsEmptyRecords"])["LhsRoute"]);
      oGbThis.sGdmDetailEmpty = oApiResponse.DataOutPackets["GdmDetailEmptyRecord"];
      console.log(" oGbThis.oLhsDataEntity", oGbThis.oLhsDataEntity);
      // 
      const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oLhsDataEntity.lhsHead.CreateDate);
      oGbThis.oLhsDataEntity.lhsHead.CreateDate = fullDateTime.substring(0, 16);
      oGbThis.sAddExpDetailEmpty = oApiResponse.DataOutPackets["AddExpDetailEmptyRecord"];
      oGbThis.AddExpEmptyRecord = JSON.parse(oGbThis.sAddExpDetailEmpty);
      oGbThis.initializeLhsPaymentDefaults();
      (oGbThis.oLhsDataEntity.lhsAddExp || []).forEach((oExpense: any) => {
        oExpense.CreatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oExpense.CreatedDate || oExpense.TransactionDate);
        oExpense.PaymentMode = oExpense.PaymentMode || { Code: '-1', Text: '' };
        oExpense.BankName = oExpense.BankName || { Code: '-1', Text: '' };
        oExpense.TransactionId = oExpense.TransactionId || '';
        oExpense.TransactionDate = oExpense.TransactionDate
          ? oExpense.TransactionDate.toString().substring(0, 10)
          : '';
      });

      oGbThis.GdmDetailEmptyRecord = JSON.parse(oGbThis.sGdmDetailEmpty);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;
      if (oGbThis.oLhsDataEntity.lhsAdvances.length < 1) {
        oGbThis.oAdvanceActiveFormData = oGbThis.oLhsEmptyRecords["LhsAdvance"];
      } else {
        oGbThis.oAdvanceActiveFormData = oGbThis.oLhsDataEntity.lhsAdvances[0];
      }
      oGbThis.setupLhsEnableDisableDataMatrix();
      ManagePetrolPumpVendor.setup();
      ManageAddManualRoutes.setup();
      ManageGstCalc.setup();

      /* below is not functional is for debug */
      oGbThis.sApiOutput = JSON.stringify(oGbThis.oLhsEmptyRecords);
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + '\n' + JSON.stringify(oGbThis.oAppDataLists) + '\n\n' + JSON.stringify(oGbThis.oLhsEmptyRecords["LhsAdvance"]);
    });
  }

  private initializeLhsPaymentDefaults(): void {
    const lhsDate = new Date(this.oLhsDataEntity.lhsHead.CreateDate);
    if (isNaN(lhsDate.getTime())) {
      return;
    }

    const pad = (value: number) => String(value).padStart(2, '0');
    const advanceDate = `${pad(lhsDate.getDate())}/${pad(lhsDate.getMonth() + 1)}/${lhsDate.getFullYear()}`;
    const expenseDate = this.oRafaiOrmWrapper.formatInputDateTime(lhsDate);
    const defaultCharge = this.lhsAdvanceChargeHeads.find(head => (head.Text || '').toUpperCase() === 'ADVANCE')
      || this.lhsAdvanceChargeHeads[0];
    const applyAdvanceDefaults = (advance: any) => {
      if (!advance) return;
      advance.ChargeHead = advance.ChargeHead || { Code: '-1', Text: '' };
      if (Number(advance.ChargeHead.Code) < 1 && defaultCharge) {
        advance.ChargeHead = { Code: defaultCharge.Code, Text: defaultCharge.Text };
      }
      if (advance.PayDate && !advance.PayDate.EntryValue) {
        advance.PayDate.EntryValue = advanceDate;
        advance.PayDate.SqlValue = UtilityService.convertEntryDateToSqlString(advanceDate);
      }
    };

    applyAdvanceDefaults(this.oLhsEmptyRecords["LhsAdvance"]);
    (this.oLhsDataEntity.lhsAdvances || []).forEach(applyAdvanceDefaults);
    if (this.AddExpEmptyRecord && !this.AddExpEmptyRecord.CreatedDate) {
      this.AddExpEmptyRecord.CreatedDate = expenseDate;
      this.AddExpEmptyRecord.TransactionDate = expenseDate;
    }
    if (this.AddExpEmptyRecord) {
      this.AddExpEmptyRecord.PaymentMode = this.AddExpEmptyRecord.PaymentMode || { Code: '-1', Text: '' };
      this.AddExpEmptyRecord.BankName = this.AddExpEmptyRecord.BankName || { Code: '-1', Text: '' };
      this.AddExpEmptyRecord.TransactionId = this.AddExpEmptyRecord.TransactionId || '';
      this.AddExpEmptyRecord.TransactionDate = this.AddExpEmptyRecord.TransactionDate
        ? this.AddExpEmptyRecord.TransactionDate.toString().substring(0, 10)
        : '';
    }
  }

  onAdvanceChargeHeadChange(): void {
    const selected = this.lhsAdvanceChargeHeads.find(head => String(head.Code) === String(this.oAdvanceActiveFormData.ChargeHead.Code));
    if (selected) {
      this.oAdvanceActiveFormData.ChargeHead = { Code: selected.Code, Text: selected.Text };
    }
  }

  onExpenseChargeHeadChange(): void {
    const selected = this.lhsExpenseChargeHeads.find(head => String(head.Code) === String(this.AddExpEmptyRecord.ChargeHead.Code));
    if (selected) {
      this.AddExpEmptyRecord.ChargeHead = { Code: selected.Code, Text: selected.Text };
    }
  }

  getExpensePaymentModeText(record: any): string {
    const selected = (this.oAppDataLists.BILL_RECEIPT_TYPES || []).find(
      (option: any) => String(option.Code).trim() === String(record?.PaymentMode?.Code ?? '').trim()
    );
    return [selected?.Text, selected?.RefText, record?.PaymentMode?.Text]
      .filter((value: any) => value !== null && value !== undefined)
      .join(' ')
      .trim()
      .toUpperCase();
  }

  isExpenseBankPaymentMode(record: any): boolean {
    const tokens = this.getExpensePaymentModeText(record)
      .split(/[^A-Z0-9]+/)
      .filter((token: string) => token.length > 0);
    return tokens.some((token: string) => ['CHEQUE', 'CHECK', 'NEFT', 'RTGS'].includes(token));
  }

  onExpensePaymentModeChange(): void {
    const selected = (this.oAppDataLists.BILL_RECEIPT_TYPES || []).find(
      (option: any) => String(option.Code).trim() === String(this.AddExpEmptyRecord?.PaymentMode?.Code ?? '').trim()
    );
    this.AddExpEmptyRecord.PaymentMode = selected
      ? { Code: selected.Code, Text: selected.Text }
      : { Code: '-1', Text: '' };

    if (!this.isExpenseBankPaymentMode(this.AddExpEmptyRecord)) {
      this.AddExpEmptyRecord.BankName = { Code: '-1', Text: '' };
      this.AddExpEmptyRecord.TransactionId = '';
      this.AddExpEmptyRecord.TransactionDate = '';
    }
  }

  onExpenseBankChange(): void {
    const selected = (this.oAppDataLists.BANK_NAME || []).find(
      (option: any) => String(option.Code).trim() === String(this.AddExpEmptyRecord?.BankName?.Code ?? '').trim()
    );
    this.AddExpEmptyRecord.BankName = selected
      ? { Code: selected.Code, Text: selected.Text }
      : { Code: '-1', Text: '' };
  }

  onRemoveAdv(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oLhsDataEntity.lhsAdvances)


  }
  onAddExpDetail(oEvent: any): void {

    const record = this.AddExpEmptyRecord;
    let msg: string[] = [];



    if (!record.CreatedDate) {
      msg.push("Date");
    }

    if (!record.ChargeHead || !record.ChargeHead.Text || Number(record.ChargeHead.Code) < 1) {
      msg.push("Expence");
    }

    if (!record.Amount || record.Amount <= 0) {
      msg.push("Amount");
    }
    const paymentModeExists = (this.oAppDataLists.BILL_RECEIPT_TYPES || []).some(
      (option: any) => String(option.Code).trim() === String(record?.PaymentMode?.Code ?? '').trim()
    );
    if (!paymentModeExists) {
      msg.push("Payment Mode");
    }
    if (this.isExpenseBankPaymentMode(record)) {
      const bankExists = (this.oAppDataLists.BANK_NAME || []).some(
        (option: any) => String(option.Code).trim() === String(record?.BankName?.Code ?? '').trim()
      );
      if (!bankExists) msg.push("Bank / Ledger");
      if (!(record.TransactionId || '').trim()) msg.push("Transaction ID / Cheque");
      if (!record.TransactionDate) msg.push("Transaction Date");
    }
    // if (!record.Curency || record.Curency.Code === "-1") {
    //   msg.push("Currency");
    // }

    if (msg.length > 0) {
      // oGbThis.oUxMsgService.showUxMessage(
      //   "error",
      //   `Please enter  or Select valid ${msg.join(", ")}.`,
      //   oGbThis
      // );
      oGbThis.oApiMessageService.showText('Validation', `Please enter  or Select valid ${msg.join(", ")}.`, oGbThis);


      return;
    }

    if (!this.isExpenseBankPaymentMode(record)) {
      record.BankName = { Code: '-1', Text: '' };
      record.TransactionId = '';
      record.TransactionDate = record.CreatedDate;
    }
    record.Description = record.Description || '';

    // ---- ADD or UPDATE logic (same as document) ----
    if (this.editingAddExpinIndex !== null) {
      //  Update existing record
      this.oLhsDataEntity.lhsAddExp[this.editingAddExpinIndex] = {
        ...record
      };
      this.editingAddExpinIndex = null; // exit edit mode



    } else {

      this.oLhsDataEntity.lhsAddExp.push({
        ...record
      });
      if (sGbEntityRowId == '-1') {
        // 
        oGbThis.oUxMsgService.showUxMessage(
          MsgType.Info,
          'Please enter data to create new TRIP entry',
          oGbThis
        );

      }
      else {
        oGbThis.oUxMsgService.showUxMessage(
          MsgType.Info,
          'Selected TRIP entry loaded as open, data can be modified and saved',
          oGbThis
        );
      }
    }


    this.AddExpEmptyRecord = JSON.parse(this.sAddExpDetailEmpty);
    this.AddExpEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.initializeLhsPaymentDefaults();

    console.log("Fuel Expense List:", this.oLhsDataEntity.lhsAddExp);
  }
  onRemoveAddExpDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oLhsDataEntity.lhsAddExp)


  }
  onEditAddexp(index: number, fuel: any) {
    this.editingAddExpinIndex = index;

    this.AddExpEmptyRecord = JSON.parse(JSON.stringify(fuel));

  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)) {
      sLoadMsg = "Please enter data to create new LHS entry";
    } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
      sLoadMsg = "Selected LHS entry is loaded as closed, data can NOT be modified and saved";
    } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
      sLoadMsg = "Selected LHS entry loaded as open, data can be modified and saved";
    }
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }

  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }

  /* Section 2 - Combo call back events (filter and data selection) and central form change */
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectGdmToBranch': case 'SelectGenericNonLoginBranch':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectGenericNonLoginBranch2':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds = ManageAddManualRoutes.getExcludeRowIds();
        //console.log('Filter for route branch combo ' + JSON.stringify(oSearchDataSpec));
        break;

      case 'SelectGenericNonLoginBranch1':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = '-1';  //dummy value so actually all branches shown here    
        break;

      case 'SelectLhsVehicleWithVendorTds':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(" oSessionData.LoginBranch.Code", oSessionData.LoginBranch.Code,)
        break;

      case 'SelectCommonBankName':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'Select_Expence_Charge':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'selectDriverForFuel':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectGdmListAvailableForLhs':
       // oSearchDataSpec.CustomSearchParms['sLhsLoadType'] = 'REGULAR_GDM';
       
        oSearchDataSpec.CustomSearchParms['sCurrBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sVehicleRowId'] = oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code;
        oSearchDataSpec.CustomSearchParms['sVehicleVendor'] = oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code;
        oSearchDataSpec.ExcludeRowIds = ManageLhsGdmDataActions.getExistingGdmGcRowIds();
        break;

      case 'SelectGcListAvailableForFtlLhs':
          const loadTypeCode = oGbThis.oLhsDataEntity.lhsHead.LoadType.Code;

        const selectedLoadType = oGbThis.oAppDataLists.GDM_TYPE
          .find((x: any) => x.Code == loadTypeCode);

        // oSearchDataSpec.CustomSearchParms['sLhsLoadType'] = selectedLoadType
        //   ? selectedLoadType.RefText
        //   : '';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sGdmFromBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sGdmToBranchRowId'] = oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code;
        oSearchDataSpec.CustomSearchParms['sGdmTypeRefText'] = selectedLoadType ? selectedLoadType.RefText
           : '';;
        
        oSearchDataSpec.CustomSearchParms['sScannedGcNos'] = '';
        oSearchDataSpec.CustomSearchParms['sReportingBranchRowIds'] = "";
        oSearchDataSpec.ExcludeRowIds = ManageLhsGdmDataActions.getExistingLrGcRowIds();
        // if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectGcListAvailableForGdmCombo')) {
        //   oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        // }
        //oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;

      default:

    }
    return oSearchDataSpec;
  }

  private hasFtlHeaderDataForLrOverwrite(): boolean {
    const oHead: any = oGbThis.oLhsDataEntity.lhsHead || {};
    const lHasComboValue = function(oCombo: any): boolean {
      if (!oCombo) { return false; }
      const nCode: number = Number(oCombo.Code);
      return !!oCombo.Text || (!isNaN(nCode) && nCode > 0);
    };
    const oFreight: any = (oGbThis.oLhsDataEntity.lhsCharges || []).find(function(oCharge: any) {
      return oCharge.ChargeCode === 'FRT' ||
        (oCharge.ChargeHead && (oCharge.ChargeHead.Text || '').toUpperCase() === 'FREIGHT');
    });

    return lHasComboValue(oHead.VehicleRtoNo) ||
      lHasComboValue(oHead.VehicleType) ||
      lHasComboValue(oHead.VehicleVendor) ||
      lHasComboValue(oHead.Driver) ||
      lHasComboValue(oHead.DestinationCity) ||
      Number(oFreight && oFreight.Amount || 0) !== 0;
  }

  private setFtlDriver(oCode: any, sText: any, sMobile: any, lClearWhenMissing: boolean = false): boolean {
    const nCode: number = Number(oCode);
    if (isNaN(nCode) || nCode < 1) {
      if (lClearWhenMissing) {
        const oHead: any = oGbThis.oLhsDataEntity.lhsHead;
        oHead.Driver = { Code: '-1', Text: '' };
        oHead.DriverName = '';
        oHead.DriverCellNo = '';
      }
      return false;
    }

    const oHead: any = oGbThis.oLhsDataEntity.lhsHead;
    oHead.Driver = oHead.Driver || { Code: '-1', Text: '' };
    oHead.Driver.Code = oCode;
    oHead.Driver.Text = sText || '';
    oHead.DriverName = sText || '';
    if (sMobile !== undefined && sMobile !== null && String(sMobile).trim().length > 0) {
      oHead.DriverCellNo = String(sMobile).trim();
    }
    oGbThis.oComboDialogService.autoPopulateComboTexts(oHead, 'Driver', 'Driver');
    return true;
  }

  private setFtlHeaderFromFirstLr(oSelectedLr: any): void {
    const oHead: any = oGbThis.oLhsDataEntity.lhsHead;
    const aUpdatedComboProperties: string[] = [];
    const lHasValidCode = function(oCode: any): boolean {
      const nCode: number = Number(oCode);
      return !isNaN(nCode) && nCode > 0;
    };
    const lSetCombo = function(sProperty: string, oCode: any, sText: any): boolean {
      if (!oHead[sProperty] || !lHasValidCode(oCode)) { return false; }
      oHead[sProperty].Code = oCode;
      oHead[sProperty].Text = sText || '';
      aUpdatedComboProperties.push(sProperty);
      return true;
    };

    lSetCombo('VehicleRtoNo', oSelectedLr.VehicleRtoNo_Code, oSelectedLr.VehicleRtoNo_Text);
    lSetCombo('Driver', oSelectedLr.Driver_Code, oSelectedLr.Driver_Text);
    lSetCombo('VehicleType', oSelectedLr.VehicleType_Code, oSelectedLr.VehicleType_Text);
    const lVehicleVendorUpdated: boolean = lSetCombo(
      'VehicleVendor', oSelectedLr.VehicleVendor_Code, oSelectedLr.VehicleVendor_Text
    );
    lSetCombo('VehicleNature', oSelectedLr.VehicleNature_Code, oSelectedLr.VehicleNature_Text);
    lSetCombo('DestinationCity', oSelectedLr.DestinationCity_Code, oSelectedLr.DestinationCity_Text);
    oGbThis.setFtlDriver(oSelectedLr.Driver_Code, oSelectedLr.Driver_Text, oSelectedLr.DriverNumber, true);

    if (lHasValidCode(oSelectedLr.VehicleNature_Code)) {
      oHead.IsAttachedVehicle = ((oSelectedLr.VehicleNature_Text || '').toUpperCase() === 'ATTACHED');
    }
    if (lVehicleVendorUpdated && oSelectedLr.TdsPercentage !== undefined && oSelectedLr.TdsPercentage !== null) {
      oHead.TdsPercentage = Number(oSelectedLr.TdsPercentage) || 0;
    }

    const oFreight: any = (oGbThis.oLhsDataEntity.lhsCharges || []).find(function(oCharge: any) {
      return oCharge.ChargeCode === 'FRT' ||
        (oCharge.ChargeHead && (oCharge.ChargeHead.Text || '').toUpperCase() === 'FREIGHT');
    });
    const oLrGrandTotal: any = oSelectedLr.LrGrandTotal !== undefined
      ? oSelectedLr.LrGrandTotal : oSelectedLr.LrAmount;
    if (oFreight && oLrGrandTotal !== null && oLrGrandTotal !== undefined && oLrGrandTotal !== '') {
      oFreight.Amount = Number(oLrGrandTotal) || 0;
    }

    const aAutoPopulateProperties: string[] = aUpdatedComboProperties.filter(function(sProperty: string) {
      return ['VehicleRtoNo', 'VehicleVendor', 'VehicleType', 'DestinationCity'].indexOf(sProperty) >= 0;
    });
    if (aAutoPopulateProperties.length > 0) {
      const sAutoPopulateProperties: string = aAutoPopulateProperties.join(',');
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oHead, sAutoPopulateProperties, sAutoPopulateProperties
      );
    }
    if (lVehicleVendorUpdated) {
      ManageGstCalc.getGstCalculationData(1, Number(oSelectedLr.IsGstApplicable || 0) === 1);
    }
  }

  private applyFirstSelectedLrToFtlHeader(aSelectedRecords: any[]): void {
    if (!aSelectedRecords || aSelectedRecords.length < 1) { return; }
    if (Number(oGbThis.oAppVariables['LGT_ISAUTOSET_LRDATA_TOLHS'] || 0) !== 1) { return; }

    const oFirstLr: any = aSelectedRecords[0];
    if (!oGbThis.hasFtlHeaderDataForLrOverwrite()) {
      oGbThis.setFtlHeaderFromFirstLr(oFirstLr);
      return;
    }

    const aAvailableFields: string[] = [];
    if (Number(oFirstLr.VehicleRtoNo_Code) > 0) { aAvailableFields.push('Vehicle No'); }
    if (Number(oFirstLr.VehicleType_Code) > 0) { aAvailableFields.push('Vehicle Type'); }
    if (Number(oFirstLr.VehicleVendor_Code) > 0) { aAvailableFields.push('Vehicle Vendor'); }
    if (Number(oFirstLr.Driver_Code) > 0) { aAvailableFields.push('Driver Name'); }
    if (Number(oFirstLr.DestinationCity_Code) > 0) { aAvailableFields.push('Destination City'); }
    if (oFirstLr.LrGrandTotal !== null && oFirstLr.LrGrandTotal !== undefined && oFirstLr.LrGrandTotal !== '') {
      aAvailableFields.push('FREIGHT');
    }
    if (aAvailableFields.length < 1) { return; }

    const sMessage: string = "The header already contains data. First selected LR '" + oFirstLr.Text +
      "' contains: " + aAvailableFields.join(', ') + ". Replace only these available values?";
    oGbThis.oComboDialogService.openConfirmDialog(
      'UseFirstFtlLrHeader',
      'Use First LR Data',
      sMessage,
      ['Use LR Data', 'Keep Current Data'],
      function(sDialogId: string, sButtonText: string): void {
        if (sButtonText === 'Use LR Data') {
          oGbThis.setFtlHeaderFromFirstLr(oFirstLr);
        }
      }
    );
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false, lCallGstApi: boolean = false;

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;

      case 'SelectGdmListAvailableForLhs':
        ManageLhsGdmDataActions.addSelectedGdmsToLhsEntity(aSelectedRecords);
        break;
      case 'SelectGcListAvailableForFtlLhs':
        aSelectedRecords.forEach(oSelectedLr => {

          let oNewGdmDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.GdmDetailEmptyRecord));
          // oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

          oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewGdmDetailEmptyRecord.LrHeadRowId.Code = oSelectedLr.Code;
          oNewGdmDetailEmptyRecord.LrHeadRowId.Text = oSelectedLr.Text;
          oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
          oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
          oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
          oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
          oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
          oNewGdmDetailEmptyRecord.LrItemQty = oSelectedLr.LrOrginalQuantity;
          oNewGdmDetailEmptyRecord.LrDetailsRowId = oSelectedLr.LrDetail;

          oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
          oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
          oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
          oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
          oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
          oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
          oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
          oNewGdmDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
          oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
          oNewGdmDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
          oNewGdmDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
          oNewGdmDetailEmptyRecord.DirectDelivery = false;

          oGbThis.oLhsDataEntity.gdmDetails.push(oNewGdmDetailEmptyRecord);
          console.log("Details", oGbThis.oLhsDataEntity.gdmDetails);


        });

        oGbThis.applyFirstSelectedLrToFtlHeader(aSelectedRecords);


        break;

      case 'SelectGdmToBranch':
        oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Text = aSelectedRecords[0].Text;

        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Text = aSelectedRecords[0].Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 'BalancePayableAtBranch', 'BalancePayableAtBranch');

        oGbThis.manageLhsRoutesData();
        break;

      case 'SelectGenericNonLoginBranch2':
        oGbThis.oTouchingBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oTouchingBranch.Text = aSelectedRecords[0].Text;
        ManageAddManualRoutes.addNewTouchingBranchToRoutes();
        break;

      case 'SelectGenericNonLoginBranch1':
        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectGenericNonLoginBranch':
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectGdmToCity':
        oGbThis.oLhsDataEntity.lhsHead.DestinationCity.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.DestinationCity.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectLhsVehicleWithVendorTds':
        oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;

        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Code = aSelectedRecords[0].VehicleNature_Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Text = aSelectedRecords[0].VehicleNature_Text;

        oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle = (aSelectedRecords[0].VehicleNature_Text === 'ATTACHED') ? true : false;
        //console.log('Is attached vehicle ' + oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle);
        //console.log("Vendor Is Attached vehicle / TDS % = " + ((aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0));
        oGbThis.oLhsDataEntity.lhsHead.TdsPercentage = (aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0;
        oGbThis.setFtlDriver(aSelectedRecords[0].Driver_Code, aSelectedRecords[0].Driver_Text, aSelectedRecords[0].DriverNumber, true);
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');
        lCallGstApi = true;
        break;

      case 'selectDriverForFuel':
        oGbThis.setFtlDriver(aSelectedRecords[0].Code, aSelectedRecords[0].Text, aSelectedRecords[0].DriverNumber);
        break;

      case 'SelectCommonVehicleVendor':
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Text = aSelectedRecords[0].Text;
        oGbThis.oLhsDataEntity.lhsHead.TdsPercentage = (aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0;

        lCallGstApi = true;
        break;

      case 'SelectCommonVehicleType':
        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonOtherVendor':
        oGbThis.oLhsDataEntity.lhsHead.PetrolPumpVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.PetrolPumpVendor.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonBankName':
        oGbThis.oAdvanceActiveFormData.BankName.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.BankName.Text = aSelectedRecords[0].Text;
        break;
      default:
    }

    if (lCallGstApi) {
      ManageGstCalc.getGstCalculationData(1, (aSelectedRecords[0].IsGstApplicable === '1' ? true : false));
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    const oPageFkFieldsKeys: any = {};
    if (sSearchDataConfigId === 'selectDriverForFuel') {
      oGbThis.oLhsDataEntity.lhsHead.Driver = { Code: '-1', Text: '' };
      oGbThis.oLhsDataEntity.lhsHead.DriverName = '';
      oGbThis.oLhsDataEntity.lhsHead.DriverCellNo = '';
      sFieldName = 'Driver';
    }
    return oPageFkFieldsKeys;
  }

  /* Centralized form change event for all controls on screen */
  onFormChangeEvent(oEvent: any) {
    let sTargetId: string = oEvent.target.id, oTargetObject: HTMLElement = oEvent.target as HTMLElement,
      sFormId: string = undefined, lIsKendoJqCombobox: boolean = (oEvent.target.role === 'combobox') ? true : false;
    let oPayModeAppElment: any = {}, sPayModeAppElmentCode: string = '';

    /* Get form id of form control changed by user from div elegement attribute set in HTML page */
    if (typeof (sTargetId) === 'string') {
      sFormId = $(oTargetObject).closest("div[data-x-formid^='id']").attr('data-x-formid');
      if (sFormId) { sFormId = sFormId.split(':')[1]; }
      oGbThis.setupDbActionFlags(sTargetId, sFormId);
    }
    //console.log(`target id, form id, target name, targer role, Is Kendo Jq Combobox '${sTargetId}', ${sFormId}, ${oEvent.target.name}, ${lIsKendoJqCombobox}`);    

    /* Dropdown paymode element Angular two way data binding linked to code, so text has to be manually updated as it is diplayed in grid column */
    if (sTargetId === 'PayMode') {
      sPayModeAppElmentCode = oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord].PayMode.Code;
      oPayModeAppElment = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'BILL_RECEIPT_TYPES',
        sPayModeAppElmentCode
      );

      oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord].PayMode.Text = oPayModeAppElment.Text;
    }
  }

  setupDbActionFlags(sTargetId: string, sFormId: string): void {
    let oDataRecord: any = {}, nChargeIndexNo: number = 0, nDbAction: number = 0;
    if ((sFormId === undefined) || (sFormId === null)) { return; }

    switch (sFormId) {
      case 'lhsHead':
        oDataRecord = oGbThis.oLhsDataEntity.lhsHead;
        break;

      case 'lhsCharges':
        nChargeIndexNo = parseInt(sTargetId.split('-')[0]);
        oDataRecord = oGbThis.oLhsDataEntity.lhsCharges[nChargeIndexNo];
        break;

      case 'lhsAdvances':
        oDataRecord = oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord];
        break;
    }

    nDbAction = oDataRecord.DataState.DBAction;
    //console.log(`Current DB action flag for this data record is  ${sFormId} = ${nDbAction}`);
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oDataRecord);
    nDbAction = oDataRecord.DataState.DBAction;
    //console.log(`Post DB action flag for this data record is  ${sFormId} = ${nDbAction}`);
  }

  onAddTouchingBranch(oEvent: any) {
    oEvent.preventDefault();
    ManageAddManualRoutes.addNewTouchingBranchToRoutes();
  }

  onRemoveTouchingBranch(oEvent: any) {
    ManageAddManualRoutes.removeRouteBranch(oEvent.target.id)
  }

  isRouteActive(oLhsRoute: any): boolean {
    return ManageAddManualRoutes.isRouteActive(oLhsRoute);
  }

  onAdvanceRowClick(nAdvanceRowNo: number) {
    oGbThis.nLhsAdvanceActiveRecord = nAdvanceRowNo;
    oGbThis.oAdvanceActiveFormData = oGbThis.oLhsDataEntity.lhsAdvances[nAdvanceRowNo];

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  }

  onAdvanceNewClick(oEvent: any) {
    let oAdvanceRecord: any = JSON.parse(JSON.stringify(oGbThis.oLhsEmptyRecords["LhsAdvance"])),
      nNoOfAdvanceRecords: number = 0, nNewRecordIndex: number = 0;

    /* This display new record in advance grid controls via Angular two way binding */
    oGbThis.oLhsDataEntity.lhsAdvances.push(oAdvanceRecord);

    nNoOfAdvanceRecords = oGbThis.oLhsDataEntity.lhsAdvances.length;
    nNewRecordIndex = nNoOfAdvanceRecords - 1;
    oGbThis.nLhsAdvanceActiveRecord = nNewRecordIndex;
    oGbThis.oLhsDataEntity.lhsAdvances[nNewRecordIndex].AdvanceIndexNo = nNewRecordIndex;

    /* This display new data in advance form controls via Angular two way binding */
    oGbThis.oAdvanceActiveFormData = oGbThis.oLhsDataEntity.lhsAdvances[nNewRecordIndex];
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {
      oGbThis.sExtendedAdvanceDivClass = (oGbThis.oLhsDataEntity.lhsAdvances.length > 0) ? '' : 'lhs-advance-display-off';
      oGbThis.doRefreshOfLhsCascadingData();
    }
  }

  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
  setupLhsEnableDisableDataMatrix(): void {
    oGbLhsEnableDisableDataMatrix = {
      "LhsType": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      "BalancePayableAtBranch": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockSelectionFields()"),

      "FinalBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      // "VehicleRtoNo" : new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      //"VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "(oGbThis.oLhsDataEntity.lhsHead.IsDisableModify === true && !oGbThis.IsAdmin()) ? true : false"),
      //"VehicleRtoNo": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),

      "VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "!(oGbThis.oLhsDataEntity.lhsHead.RowId < 1 || (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment)) || oGbThis.oLhsDataEntity.lhsHead.IsDisableModify"),
      "DestinationCity": new EnableDisableEntry(ControlType.TelrikJqCombo, "sLhsType === 'FTL_GDM' ? false : true"),
      "DemandAmount": new EnableDisableEntry(ControlType.Html, "ManageDemandProcess.isDemandDisabled()"),
      "btnSelectGdmListAvailableForLhs": new EnableDisableEntry(ControlType.Html, "ManageLhsGdmDataActions.canGdmsAddedToLhs(0)"),
      // "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),
      "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html, "!(oGbThis.oLhsDataEntity.lhsHead.RowId < 1 || (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment)) || oGbThis.oLhsDataEntity.lhsHead.IsDisableModify"),

      "btnApplyPurchaseContract": new EnableDisableEntry(ControlType.Html, "ManageLhsApplyContract.isApplyButtonDisabled() "),
      "ChequeOrTransactionId": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
      "ChequeOrTransactionDate": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
      "BankName": new EnableDisableEntry(ControlType.TelrikJqCombo, "sPayModeRefText === 'CASH' ? true : false"),
      "DirectPrintNewLhs": new EnableDisableEntry(ControlType.Html, "!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)"),
      "PetrolPumpVendor": new EnableDisableEntry(ControlType.TelrikJqCombo, "!ManagePetrolPumpVendor.isInputDisabled()"),
      "TouchingBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageAddManualRoutes.isInputDisabled()"),
      "btnPrint": new EnableDisableEntry(ControlType.Html, "oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)")
    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLhsEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbLhsEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sLhsType: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
    if (sControlId === 'DestinationCity') {
      sLhsType = UtilityService.getAppDropdownListElementByCode(oGbThis.oAppDataLists,
        'GDM_TYPE',
        oGbThis.oLhsDataEntity.lhsHead.LoadType.Code
      ).RefText;
    }

    /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
    if ((oGbThis.oLhsDataEntity.lhsAdvances.length > 0) && (aNonCashAdvanceFields.indexOf(sControlId) > -1)) {
      sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'BILL_RECEIPT_TYPES',
        oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord].PayMode.Code
      ).RefText;
    }

    try {
      if (oSpecification) {
        lRetValue = eval(oSpecification.Condition);
        // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
        if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
          lTelrikEnableState = (lRetValue) ? false : true;
          oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
        }
        //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
      }
    } catch (oError) {
      console.log('sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oError.message);
    }
    return lRetValue;
  }

  /* 
    Pradeep : 17-07-2024
    a) This function and API managePreSaveValidations() work tightly, need sync up while changes
    b) Charge line never have delete DB action, only add or update. Zero amount line not inserted, later update can be zero amount
    c) DB action are managed in API for (ADV, BAL, TDS) managePreSaveValidations() by compare with POCO values
  */
  doRefreshOfLhsCascadingData(): void {
    let aLhsCharges: any[] = oGbThis.oLhsDataEntity.lhsCharges, aLhsAdvances: any[] = oGbThis.oLhsDataEntity.lhsAdvances,
      dBaseExpense: number = 0, dTotalExpense: number = 0, dTotalAdvance: number = 0, dBalanceLhsAmount: number = 0, dTdsAmount: number = 0,
      dLhsWeight: number = 0, dGstSumAmount: number = 0,
      aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsDetails);

    /* Get base LHS expense (A), exclude Adv, Bal, Tds and GST charges */
    // aLhsCharges.forEach(function (oLhsCharge: any, nIndex: number) {
    //   if ((oGbThis.aSkipChargesInDisplay.indexOf(oLhsCharge.ChargeCode) < 0) && (!ManageGstCalc.isGstChargeHead(oLhsCharge.ChargeCode))) {
    //     dBaseExpense = dBaseExpense + oLhsCharge.Amount;
    //   }
    // });
    let dMinusAmount = 0;

    aLhsCharges.forEach(function (oLhsCharge: any) {

      const chargeCode = oLhsCharge.ChargeCode?.toUpperCase();
      const amount = Number(oLhsCharge.Amount) || 0;

      if (
        (oGbThis.aSkipChargesInDisplay.indexOf(chargeCode) < 0) &&
        (!ManageGstCalc.isGstChargeHead(chargeCode))
      ) {
        dBaseExpense = dBaseExpense + amount;
      }

      if (chargeCode === 'MUN' || chargeCode === 'BILTY' || chargeCode === 'SEZ') {
        dMinusAmount = dMinusAmount + amount || 0;
      }
    });

    dBaseExpense = dBaseExpense - dMinusAmount - dMinusAmount;

    /* Get sum of advance charges and get TDS over base expense */
    aLhsAdvances.forEach(function (oLhsAdvance: any, nIndex: number) {
      dTotalAdvance = dTotalAdvance + oLhsAdvance.Amount;
    });
    // dTdsAmount = (dBaseExpense+dMinusAmount +dMinusAmount) * (oGbThis.oLhsDataEntity.lhsHead.TdsPercentage / 100);
    dTdsAmount = Number(
      ((dBaseExpense + dMinusAmount) *
        (oGbThis.oLhsDataEntity.lhsHead.TdsPercentage / 100)
      ).toFixed(2)
    );
    /* apply GST charges over (A), check get sum by return and update charges by reference */
    dGstSumAmount = ManageGstCalc.applyGstCharges(aLhsCharges, dBaseExpense);

    /* Get total expense B = A + GST charges and get balance */
    dTotalExpense = dBaseExpense + dGstSumAmount;
    dBalanceLhsAmount = dTotalExpense - dTotalAdvance - dTdsAmount;
    if (!this.oLhsDataEntity?.lhsAddExp) {
      oGbThis.oLhsDataEntity.lhsHead.AdditionalExp = 0;
    }

    const validRecords = this.oRafaiOrmWrapper.getNonDeletedDataRecords(
      this.oLhsDataEntity.lhsAddExp
    );

    const Addtnexp = validRecords.reduce((sum: number, r: any) => {
      return sum + (Number(r.Amount) || 0);
    }, 0);

    oGbThis.oLhsDataEntity.lhsHead.TdsAmount = dTdsAmount;
    oGbThis.oLhsDataEntity.lhsHead.TotalAdvance = dTotalAdvance;
    oGbThis.oLhsDataEntity.lhsHead.TotalExpense = dTotalExpense;
    oGbThis.oLhsDataEntity.lhsHead.AdditionalExp = Addtnexp || 0;

    oGbThis.oLhsDataEntity.lhsHead.BalanceAmount = dBalanceLhsAmount + Addtnexp;

    /* Refresh all LHS weight so user can see it in UI, though API has loop to sum it before save too */
    aLhsDetails.forEach(function (oLhsDetail: any, nIndex: number) {
      dLhsWeight = dLhsWeight + parseFloat(oLhsDetail.GdmWeight);
    });
    oGbThis.oLhsDataEntity.lhsHead.LhsWeight = dLhsWeight;

    //console.log('dTdsAmount, oGbThis.oLhsDataEntity.lhsHead.TdsPercentage ' + oGbThis.oLhsDataEntity.lhsHead.TdsPercentage + ' , ' + dTdsAmount);
  }

  isDemandDisabled(): boolean {
    return ManageDemandProcess.isDemandDisabled();
  }

  /* Section 4 - UI event handlers (other then form data entry like click etc) */
  onClickBackToLhsViewList(oEvent: any) {
    let sRoutePath: string = "ftllhsviewlist";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  lhsPrint(sLhsId: string): void {
    let sLhsPrintUrl: string = oGbThis.oAppVariables['LGT_LHS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let sLhsNo: string = sLhsId.length < 1 ? oGbThis.oLhsDataEntity.lhsHead.LhsNo.trim() : sLhsId.trim(),
      sUserCode: string = oSessionData.LoginUser.Code.trim(),
      sUserName: string = oSessionData.LoginUser.Text.trim(),
      sBranchCode: string = oSessionData.LoginBranch.Code.trim();

    sLhsPrintUrl = sLhsPrintUrl.replace('{0}', sLhsNo).replace('{1}', sUserCode);
    sLhsPrintUrl = sLhsPrintUrl.replace('{2}', sUserName).replace('{3}', sBranchCode);

    window.open(sLhsPrintUrl);
  }

  onClickRemovedGdmNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageLhsGdmDataActions.removeSelectedGdmFromLhsEntity(sTargetId);
  }

  /* Section 5 - API common dispatcher and processor */
  invokeLhsDataService(sApiContext: string, oDataInPackets: any): void {
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sApiContext, oDataInPackets, true, function (oApiResponse: any) {
      switch (sApiContext) {
        case 'saveLhsEntityGraph':
          oGbThis.lhsEntryProcessSaveApiResponse(oApiResponse);
          break;

        case 'applyLhsPurchaseContract':
          ManageLhsApplyContract.processApplyContractApiResponse(oApiResponse);
          break;

        default:
      }
    });
  }

  lhsEntryInvokeSaveApi(oEvent: any): void {
    oGbThis.oLhsDataEntity.lhsHead.Driver = oGbThis.oLhsDataEntity.lhsHead.Driver || { Code: '-1', Text: '' };
    oGbThis.oLhsDataEntity.lhsHead.DriverName = oGbThis.oLhsDataEntity.lhsHead.Driver.Text || '';
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oLhsDataEntity),
      oDataInPackets: any = { "saveLhsEntityGraph": sUserEntryLhsEntityGraph },
      sValidationsFailedMsg: string = ManagePreSaveValidations.isLhsEntryValidToSave();

    if (sValidationsFailedMsg.length > 0) {
      oGbThis.oApiMessageService.showText('Validation', `${sValidationsFailedMsg}.  Cannot save Lhs.`, oGbThis);

      /*  Pradeep 29-09-2024
        Apply Purchase contract context 3 - If app vairable set to '0' and LHS contract not applicable to customer then simply 
        call save without artificial call to apply contract
      */
    } else if (ManageLhsApplyContract.isApplyContractNotApplicable()) {
      if (confirm("Are you sure you want to Save Lhs Entry?")) {
        oGbThis.invokeLhsDataService('saveLhsEntityGraph', oDataInPackets);
      }
    } else if (oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount < 1) {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Warning, "Please apply purchase contract before save", oGbThis);
      /* 
        Pradeep 11-06-2024 quick fix to apply purchase contract before every save, calls apply contract and at API response  of
        it calls save API.   Strategic changes planned - Move all apply contract to API, so save API call it before initiating
        ORM save but it has it's own implication to UX will document points soon. 
        Apply Purchase contract context 2 - this call is artificial apply purchase contract user actually have clicked save btn       
      */
    } else {
      if (confirm("Are you sure you want to Save Lhs Entry?")) {
        ManageLhsApplyContract.invokeApplyContractApiService(true);
      }
    }
  }

  lhsEntryProcessSaveApiResponse(oApiResponse: any) {
    /* The reply says which of the three things happened - see ApiMessageService.
       A rule the user can fix no longer looks like the server falling over. */
    let oMessage = oGbThis.oApiMessageService.read(oApiResponse),
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead),
      sApplyContractMsg: string = (ManageLhsApplyContract.isApplyContractNotApplicable()) ? '' : ' Purchase contract applied again during save.';
    let oLhsInfoForPrint: any = {};
    let sStatusMsg = oMessage.text;

    /* Nothing was saved: say so and stop. Reading DataEntity here is what used
       to blow up, because a failed save does not return one. */
    if (oMessage.type !== 'Success') {
      oGbThis.oApiMessageService.present(oMessage, oGbThis);

    } else if (lIsNewDataEntity) {
      oGbThis.oLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      sStatusMsg = sStatusMsg + sApplyContractMsg;
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', sStatusMsg, ['ok']);
      oGbThis.oApiMessageService.showText('Success', sStatusMsg, oGbThis);
      ManageLhsEntityState.reloadAllComboData();

      if (oGbThis.lDirectPrintNewLhs) {
        oLhsInfoForPrint = { "LhsNo": oApiResponse.DataOutPackets["DocEntityId"], "LhsRowId": oApiResponse.DataOutPackets["DocRowId"] };
        oGbThis.lhsPrint(oApiResponse.DataOutPackets["DocEntityId"]);
      }

    } else {
      sStatusMsg = sStatusMsg + sApplyContractMsg;
      oGbThis.oLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oApiMessageService.showText('Success', sStatusMsg, oGbThis);
    }
  }

  /* Quick and dirty standalone no cetral dispatcher code pattern used */
  getNewLhsEntityGraph(oEvent: any): void {
    let sContext = "getNewLhsEntityGraph", oDataInPackets: any = {};

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const oMessage = oGbThis.oApiMessageService.read(oApiResponse);

      if (oMessage.type !== 'Success') {
        oGbThis.oApiMessageService.present(oMessage, oGbThis);

      } else {
        oGbThis.oLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        oGbThis.oApiMessageService.present(oMessage, oGbThis);
        ManageLhsEntityState.reloadAllComboData();
      }
    });
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "ftllhsentry";
    // let sRoutePath: string = "PreCntrEntry";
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
  manageLhsRoutesData() {
    let oInputParms: any = {
      "FromBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code,
      "FinalBranchRowId": oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code
    },
      nTypeOfRouteSetup: number = parseInt(oGbThis.oAppVariables['ISROUTECOMP']),
      aLhsRoutes: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes),
      oDataInPackets: any = { "NewLhsEntryRouteParms": JSON.stringify(oInputParms) };

    /* Define closure functions to handle LHS routes as per app variable value */
    let SetupLhsRoutes = {
      handleAdhocRoutes: function () {
        let sFinalBranchRowId: string = oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code,
          oNewRouteRecord: any = JSON.parse((JSON.stringify(oGbThis.oLhsEmptyRecords["LhsRoute"])));

        if (aLhsRoutes.length < 1) {
          oNewRouteRecord.RowId = UtilityService.getRandomRowId();
          oNewRouteRecord.RouteViaBranch.Code = "-1";
          oNewRouteRecord.RouteViaBranch.Text = "";
          oNewRouteRecord.RouteSequenceNo = ManageAddManualRoutes.getNextRouteSeqNo();
          oGbThis.oLhsDataEntity.lhsRoutes.push(oNewRouteRecord);

          oGbThis.oUxMsgService.showUxMessage(MsgType.Info, "Default route added to LHS", oGbThis);
        }
      },
      handleDataDrivenRoutes: function () {
        let lFinalBranchSelected: boolean = (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1') ? true : false,
          lNewLheEntry: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead),
          lCanCallApi: boolean = ((lFinalBranchSelected) && (lNewLheEntry)) ? true : false;

        if (lCanCallApi) {
          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getNewLhsEntryRouteData', oDataInPackets, true, function (oApiResponse: any) {
            let aFoundRoutes: any[] = [];

            const oMessage = oGbThis.oApiMessageService.read(oApiResponse);

            /* A failed call returns no route data, so the parse below used to
               throw and the user was shown a JSON error. */
            if (oMessage.type !== 'Success') {
              oGbThis.oApiMessageService.present(oMessage, oGbThis);
              return;
            }

            try {
              aFoundRoutes = JSON.parse(oApiResponse.DataOutPackets["NewLhsEntryRouteData"]);
              oGbThis.oLhsDataEntity.lhsRoutes = aFoundRoutes;
              oGbThis.oApiMessageService.present(oMessage, oGbThis);
            } catch (oError) {
              oGbThis.oApiMessageService.showText('Error', 'The routes could not be read from the server reply.', oGbThis);
            }
          });
        }
      },
      handleManualRoutes: function () {
        let aLhsRoutes: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes);
        if (aLhsRoutes.length < 1) {
          oGbThis.oUxMsgService.showUxMessage(MsgType.Info, "Enter at least one LHS route before saving", oGbThis);
        }
      }
    };

    if (nTypeOfRouteSetup === TypeOfLhsRoutes.AdhocOnActualParking) {
      SetupLhsRoutes.handleAdhocRoutes();

    } else if (nTypeOfRouteSetup === TypeOfLhsRoutes.MasterDataDriven) {
      SetupLhsRoutes.handleDataDrivenRoutes();

    } else if (nTypeOfRouteSetup === TypeOfLhsRoutes.ManualEntry) {
      SetupLhsRoutes.handleManualRoutes();
    }
  }

  /* Apply Purchase contract context 1 - this call is via human / user click of apply purchase contract buttom */
  invokeApplyContractApiService() {
    ManageLhsApplyContract.invokeApplyContractApiService(false);
  }

  /* ret value = true means disabled (charge not editable) and false means not disabled (charge editable) */
  isChargeInputDisabled(oLhsCharge: any): boolean {
    let lRetValue: boolean = true;       // start with charges as disabled state for new/initiated LHS also for normal users
    if (oGbThis.oLhsDataEntity.lhsHead.RowId < 1) {
      lRetValue = false;
    }
    else if (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment) {
      lRetValue = false; //If admin then do not disable charge head
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
      lRetValue = true;
    }
    else if (oLhsCharge.AppliedChargeScopeRowId > 0) {
      lRetValue = true;
    }
    else if (ManageGstCalc.isGstChargeHead(oLhsCharge.ChargeCode)) {
      lRetValue = true;

    }

    //console.log('Is charge disabled ' + oLhsCharge.ChargeCode + ',' + oGbThis.IsAdmin() + ',' + parseInt(oGbThis.oAppVariables['CHARGESEDIT']) + ',' + lRetValue);

    return lRetValue;
  }
  get nonDeletedGdmDetails() {
    return this.oLhsDataEntity?.gdmDetails?.filter(
      (d: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d)
    ) || [];
  }

  // --- Summary Getters ---
  get dktCount(): number {
    return this.nonDeletedGdmDetails.length;
  }

  get totalQuantity(): number {
    return this.nonDeletedGdmDetails.reduce((sum, d) => sum + (Number(d.LrQuantity) || 0), 0);
  }

  get totalWeight(): number {
    return this.nonDeletedGdmDetails.reduce((sum, d) => sum + (Number(d.LrChargedWeight) || 0), 0);
  }

  get totalAmount(): number {
    return this.nonDeletedGdmDetails.reduce((sum, d) => sum + (Number(d.LrAmount) || 0), 0);
  }
  editIndex: number | null = null;

  onRemoveGdmDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oLhsDataEntity.gdmDetails);
      if (this.editIndex === index) {
        this.editIndex = -1;
      } else if (this.editIndex > index) {
        this.editIndex--;
      }
    }
  }
  //   let sRowIdToDelete: number = parseInt(sRouteIconId.split('-')[1], 10),
  //   nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(sRowIdToDelete, oGbThis.oLhsDataEntity.lhsRoutes);
  // //console.log('Got rowid of LHS detail record ? ' + nRecordIndex + ' , ' + sRowIdToDelete + ' , ' 
  // //  + JSON.stringify(oGbThis.oLhsDataEntity.lhsRoutes[nRecordIndex]));

  // oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oLhsDataEntity.lhsRoutes);
  // onRemoveGdmDetail(rowId: number): void {
  //   const confirmation = window.confirm('Are you sure you want to delete this record?');
  //   if (confirmation) {
  //     const index = oGbThis.oLhsDataEntity.gdmDetails.findIndex(x => x.RowId === rowId);
  //     if (index !== -1) {
  //       oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oLhsDataEntity.gdmDetails);

  //       if (this.editIndex === index) {
  //         this.editIndex = -1;
  //       } else if (this.editIndex > index) {
  //         this.editIndex--;
  //       }
  //     }
  //   }
  // }

  IsAdmin(): boolean {
    let lChargeEditableViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['CHARGESEDIT']) > 0 ? true : false) && oGbThis.oLogisticSessionData?.LoginUserAccessClass?.Text?.toLowerCase() === 'admin',
      lIsAdmiUserByAccessClass: boolean = UtilityService.isAdminUser(oGbThis.oLogisticSessionData);

    let lRetValue: boolean = (lChargeEditableViaAppVar) ? true : false;
    //console.log('All flags ' + lIsAdmiUserByAccessClass + ',' + lChargeEditableViaAppVar + ',' + oGbThis.oAppVariables['CHARGESEDIT']);

    return lRetValue;
  }
}



/* Section 5 - Small single tone business logic methods */

/* Section 6 - Complex and critical business logic methods in type script in closure pattern */
ManageLhsGdmDataActions = {
  getExistingGdmGcRowIds: function (): string {
    let aLhsGdmRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsDetails),
      aRetValue: string[] = [];
    aLhsGdmRecords.forEach(oLhsDetailRow => {
      aRetValue.push(oLhsDetailRow.LinkedGdmId.Code);
    });

    return aRetValue.join();
  },
  getExistingLrGcRowIds: function (): string {
    let aLhsGdmRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.gdmDetails),
      aRetValue: string[] = [];
    aLhsGdmRecords.forEach(oLhsDetailRow => {
      aRetValue.push(oLhsDetailRow.LrHeadRowId.Code);
    });

    return aRetValue.join();
  },
  canGdmsAddedToLhs: function (nContext: number): boolean {
    /* Get classical value can add = true else false */
    let lRetValue: boolean = (
      (oGbThis.oLhsDataEntity.lhsHead.LoadType.Code !== '-1') &&
      (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1')
      && (oGbThis.oLhsDataEntity.lhsHead.Status.Text !== 'Closed')
      //  &&(oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1')
    ) ? true : false;

    /* 
      nContext=0 means return value used for enable / disable button, null = enable. true = disable button
      ncontext=1 means can GDM added real logical value, false = do not allow add GDM. true = allow to add GDM 
    */
    if (nContext === 0) {
      lRetValue = (lRetValue) ? false : true;
    }  // else return use classical true/false value

    return lRetValue;
  },
  isLhsContainsAtLeastOneGdm: function (): boolean {
    let aLhsGdmRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.gdmDetails),
      lRetValue: boolean = (aLhsGdmRecords.length > 0) ? true : false;
    return lRetValue
  },
  addSelectedGdmsToLhsEntity: function (aSelectedGdmRecords: any[]): void {
    /* control will never come here as button gets disabled if Gdms cannot be added but included as safety */
    if (ManageLhsGdmDataActions.canGdmsAddedToLhs(1)) {
      aSelectedGdmRecords.forEach(oSelectedGdm => {
        let oNewLhsDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLhsEmptyRecords["LhsDetail"]));

        oNewLhsDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewLhsDetailEmptyRecord.LinkedGdmId.Code = oSelectedGdm.Code;
        oNewLhsDetailEmptyRecord.LinkedGdmId.Text = oSelectedGdm.Text;
        oNewLhsDetailEmptyRecord.LinkedDate = oSelectedGdm.linked_dt;

        oNewLhsDetailEmptyRecord.LinkingBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oNewLhsDetailEmptyRecord.LinkingUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;

        oNewLhsDetailEmptyRecord.GdmFromBranch.Code = oSelectedGdm.GdmFromBranch_Code;
        oNewLhsDetailEmptyRecord.GdmFromBranch.Text = oSelectedGdm.GdmFromBranch_Text;

        oNewLhsDetailEmptyRecord.GdmToBranch.Code = oSelectedGdm.GdmToBranch_Code;
        oNewLhsDetailEmptyRecord.GdmToBranch.Text = oSelectedGdm.GdmToBranch_Text;
        if (oGbThis.oLhsDataEntity.lhsHead.DriverName === "" || oGbThis.oLhsDataEntity.lhsHead.DriverName == null) {
          oGbThis.oLhsDataEntity.lhsHead.DriverName = oSelectedGdm.GdmDriverName;
        }
        if (oGbThis.oLhsDataEntity.lhsHead.DriverCellNo === "" || oGbThis.oLhsDataEntity.lhsHead.DriverCellNo == null) {
          oGbThis.oLhsDataEntity.lhsHead.DriverCellNo = oSelectedGdm.GdmVehicleCellNo;
        }
        if (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code === '-1') {
          oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code = oSelectedGdm.VehicleNoCode;
          oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Text = oSelectedGdm.VehicleNo;
        }
        oNewLhsDetailEmptyRecord.GdmWeight = parseFloat(oSelectedGdm.GdmWeight);
        oNewLhsDetailEmptyRecord.GdmQuantity = parseFloat(oSelectedGdm.GdmQuantity);
        oNewLhsDetailEmptyRecord.GdmEta = oSelectedGdm.GdmEta;
        oGbThis.oLhsDataEntity.lhsDetails.push(oNewLhsDetailEmptyRecord);
      });
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oLhsDataEntity.lhsHead,
        'VehicleRtoNo',
        'VehicleRtoNo'
      );
    } else {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Warning, "Cannot add GDMs unless LHS Type, Final Branch and Vehicle No is entered", oGbThis);
    }
    return;
  },
  removeSelectedGdmFromLhsEntity: function (sTargetId: string): void {
    let nLhsDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nLhsDtlRowId, oGbThis.oLhsDataEntity.lhsDetails);
    //console.log('Got rowid of LHS detail record ? ' + nLhsDtlRowId + ' , ' + oGbThis.oLhsDataEntity.lhsDetails.length + ' , ' + nRecordIndex);

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oLhsDataEntity.lhsDetails);
  }
};

ManageLhsEntityState = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead,
      'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch', 'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch');
  },
  isLockGdmSelectionFields() {
    let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsDetails),
      lRetValue: boolean = ((aLhsDetails.length > 0) || (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify)) ? true : false;
    return lRetValue;
  }
};

ManageDemandProcess = {
  LockedStatusList: ['APPROVED', 'REJECTED'],
  setup: function (): void {
  },
  isDemandDisabled: function (): boolean {
    let sCurrentDemandStatus: string = UtilityService.getAppDropdownListElementByCode(
      oGbThis.oAppDataLists,
      'LHS_DEMAND_STATUS',
      oGbThis.oLhsDataEntity.lhsHead.DemandStatus.Code
    ).RefText;
    let lRetValue: boolean = (ManageDemandProcess.LockedStatusList.indexOf(sCurrentDemandStatus) > -1) ? true : false;

    return lRetValue;
  }
}

ManageLhsApplyContract = {
  LhsPurchaseContract: {},
  CalledViaSaveClick: false,
  ApplyRatesWithValidParameters: false,
  isLhsDataStageReady: function (): boolean {
    return true;
  },
  isChargeDisabled: function (oLhsCharge: any): boolean {
    return true;
  },
  isApplyContractNotApplicable: function (): boolean {
    let lContractApplyCustomerFlagOff: boolean = (oGbThis.oAppVariables['APPLY_CONTRACTLHS_LAR'] === '0') ? true : false;
    return lContractApplyCustomerFlagOff;
  },
  isApplyButtonDisabled: function (): boolean {
    let lRetValue: boolean = false, lContractParmValuesSelected: boolean =
      // ((oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1') && (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1')) ? true : false;
      ((oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1')) ? true : false;

    if (ManageLhsApplyContract.isApplyContractNotApplicable()) {
      lRetValue = true;
    } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify && !oGbThis.IsAdmin()) {
      lRetValue = true;
    } else if (!lContractParmValuesSelected) {
      lRetValue = true;
    }
    return lRetValue;
  },
  invokeApplyContractApiService: function (isArtificialCall: boolean): void {
    let lNewLhsEntry: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead) ? true : false;
    let sFromBranchRowId: string = (lNewLhsEntry) ? oGbThis.oLogisticSessionData.LoginBranch.Code : oGbThis.oLhsDataEntity.lhsHead.OriginalBranch.Code,
      sToBranchRowId: string = oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code,
      sLhsDate = (new Date()).toISOString().split('T')[0];

    ManageLhsApplyContract.ApplyRatesWithValidParameters = (
      //(oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1') && (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1')
      (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1')
    ) ? true : false;

    let oInputParms: any = {
      "VehicleVendorRowId": oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code,
      "VehicleNoRowId": oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code,
      "FromBranchRowId": sFromBranchRowId,
      "ToBranchRowId": sToBranchRowId,
      "LhsDate": sLhsDate
    },
      oDataInPackets: any = { "applyContractParms": JSON.stringify(oInputParms) };

    //console.log('Check context of call ? ' + ((isArtificialCall) ? 'Called via save btn click' : 'called by apply btn click') )
    if (isArtificialCall) {
      ManageLhsApplyContract.CalledViaSaveClick = true;
    }

    oGbThis.invokeLhsDataService('applyLhsPurchaseContract', oDataInPackets);
  },
  processApplyContractApiResponse: function (oApiResponse: any): void {
    let oDataInPackets: any = { "saveLhsEntityGraph": "" };

    ManageLhsApplyContract.LhsPurchaseContract = JSON.parse(oApiResponse.DataOutPackets["applyLhsPurchaseContract"]);
    ManageLhsApplyContract.applyContractRates(ManageLhsApplyContract.LhsPurchaseContract);

    // If artifically called get latest apply rate modified lhs entity and pass it to save API as input data
    if (ManageLhsApplyContract.CalledViaSaveClick) {
      oDataInPackets = { "saveLhsEntityGraph": JSON.stringify(oGbThis.oLhsDataEntity) };
      ManageLhsApplyContract.CalledViaSaveClick = false;
      oGbThis.invokeLhsDataService('saveLhsEntityGraph', oDataInPackets);
    } else {
      oGbThis.oApiMessageService.show(oApiResponse, oGbThis);
    }
  },
  applyContractRates: function (oLhsApplyContractResult: any) {
    let aLhsCharges: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsCharges),
      aSkipCharges: string[] = oGbThis.aSkipChargesInDisplay.slice(),
      getLhsChargeIndex: (sChargeHead: string) => number = function (sChargeHead) {
        let nChargeIndex: number = -1;
        aLhsCharges.forEach(function (oLhsCharge: any, nIndex: number) {
          if (sChargeHead === oLhsCharge.ChargeCode) {
            nChargeIndex = nIndex;
          }
        });
        return nChargeIndex;
      };
    aSkipCharges.push('FRT');
    //console.log(JSON.stringify(oLhsApplyContractResult)); 

    oLhsApplyContractResult.lhsApplyContractCharges.forEach(function (oLhsApplyContractCharge: any, nIndex: number) {
      let nLhsChargeIndex: number = getLhsChargeIndex(oLhsApplyContractCharge.ChargeCode);

      //console.log('Contract Charge Code, nLhsChargeIndex ' +  oLhsApplyContractCharge.ChargeCode + ', ' + nLhsChargeIndex);

      if (nLhsChargeIndex > -1) {
        aLhsCharges[nLhsChargeIndex].Amount = oLhsApplyContractCharge.AmountRate;
        aLhsCharges[nLhsChargeIndex].AppliedChargeScopeRowId = oLhsApplyContractCharge.ChargeScopeRowId;
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(aLhsCharges[nLhsChargeIndex]);
      }
    });

    if (ManageLhsApplyContract.ApplyRatesWithValidParameters) {
      oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount = oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount + 1;
    }
    //console.log('No contract found still reached end point of apply rate process ' + oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount);
  }
}

ManagePreSaveValidations = {
  isLhsEntryValidToSave: function (): string {
    let sConsolidatedValidMsg: string = "";

    sConsolidatedValidMsg = ManagePreSaveValidations.isMainEntryDataValid();

    if (sConsolidatedValidMsg.length < 1) {
      sConsolidatedValidMsg = ManagePreSaveValidations.isAdvanceTabDataValid();
    }

    if (sConsolidatedValidMsg.length < 1) {
      sConsolidatedValidMsg = ManagePreSaveValidations.isExpenseChargesDataValid();
    }

    if (sConsolidatedValidMsg.length < 1) {
      sConsolidatedValidMsg = ManagePreSaveValidations.isRoutesDataValid();
    }

    if (ManagePreSaveValidations.isNothingChanged()) {
      sConsolidatedValidMsg = "No data is added or changed after LHS entry loaded last on screen.";
    }

    return sConsolidatedValidMsg;
  },
  isNothingChanged: function (): boolean {
    return false;
  },
  isMainEntryDataValid: function (): string {
    let sMainLhsEntryDataValidMsg: string = '',
      sLhsType: string = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'GDM_TYPE',
        oGbThis.oLhsDataEntity.lhsHead.DemandStatus.Code
      ).RefText;
    let lIsLhsFtlType: boolean = (sLhsType === 'FTL_GDM') ? true : false, sDriverAndVehicleCellNo: string = '';
    const lhsCharges = oGbThis.oLhsDataEntity.lhsCharges;
    const minFreight = parseFloat(oGbThis.oAppVariables.VECH_OWNER_MKT_MIN_FRT || '0');
    const freightCharge = lhsCharges?.find(
      charge => charge.ChargeHead?.Text.toLowerCase() === 'freight'
    );
    // sDriverAndVehicleCellNo = (oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo === null) ? '' : oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim();
    // sDriverAndVehicleCellNo = (oGbThis.oLhsDataEntity.lhsHead.DriverCellNo === null) ? sDriverAndVehicleCellNo : (sDriverAndVehicleCellNo + oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim());
    // sDriverAndVehicleCellNo =  sDriverAndVehicleCellNo.trim();
    if (oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo != null && oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.length > 0) {
      sDriverAndVehicleCellNo += oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim();
    }
    if (oGbThis.oLhsDataEntity.lhsHead.DriverCellNo != null && oGbThis.oLhsDataEntity.lhsHead.DriverCellNo.length > 0) {
      sDriverAndVehicleCellNo += oGbThis.oLhsDataEntity.lhsHead.DriverCellNo.trim();
    }

    sDriverAndVehicleCellNo = sDriverAndVehicleCellNo.trim();

    if (oGbThis.oLhsDataEntity.lhsHead.LoadType.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select LHS Type";
    }
    // else if (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code === '-1') {
    //   sMainLhsEntryDataValidMsg = "Please select Final Branch";
    // }
    else if ((lIsLhsFtlType) && (oGbThis.oLhsDataEntity.lhsHead.DestinationCity.Code === '-1')) {
      sMainLhsEntryDataValidMsg = "Please select Destination City for FTL Lhs Type it is mandatory";
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Vehicle No";
    }
    else if (Number(oGbThis.oLhsDataEntity.lhsHead.Weight) < 0) {
      sMainLhsEntryDataValidMsg = "Weight should be positive (>= 0)";
    }
    else if (Number(oGbThis.oLhsDataEntity.lhsHead.Lhsrate) < 0) {
      sMainLhsEntryDataValidMsg = "Rate should be positive (>= 0)";
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Vehicle Vendor";
    }
    // else if (sDriverAndVehicleCellNo.length < 1) {      
    //   sMainLhsEntryDataValidMsg = "Please enter at least one of the cell no either Vehicle or Drive both cannot be blank";
    // } 
    // else if (oGbThis.oLhsDataEntity.lhsHead.DriverName.trim().length < 1) {
    //   sMainLhsEntryDataValidMsg = "Please enter Driver Name";
    // } 
    else if (sDriverAndVehicleCellNo.length < 1) {
      sMainLhsEntryDataValidMsg = "Please enter at least one of the cell numbers: Vehicle or Driver. Both cannot be blank";
    }
    else if (
      !oGbThis.oLhsDataEntity.lhsHead.DriverName ||
      oGbThis.oLhsDataEntity.lhsHead.DriverName.trim().length < 1
    ) {
      sMainLhsEntryDataValidMsg = "Please enter Driver Name";
    }

    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Text === 'MARKET_HIRED' || oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Text === 'MARKET') {
      const lhsCharges = oGbThis.oLhsDataEntity.lhsCharges;

      const isFreightAmountZero = lhsCharges?.some(
        charge => charge.ChargeHead?.Text.toLowerCase() === 'freight' && charge.Amount <= 0
      );

      if (isFreightAmountZero) {
        sMainLhsEntryDataValidMsg = "Please enter freight amount";
      }
    }
    else if (freightCharge && freightCharge.Amount < minFreight) {
      sMainLhsEntryDataValidMsg = `Freight amount must be at least ₹${minFreight}`;
    }

    else if (oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Balance Payable at Branch";
    }

    if (sMainLhsEntryDataValidMsg.length < 1) {
      if (!ManageLhsGdmDataActions.isLhsContainsAtLeastOneGdm()) {
        sMainLhsEntryDataValidMsg = "Please add at least one GDM into LHS"
      }
    }
    return sMainLhsEntryDataValidMsg;
  },
  isRoutesDataValid: function (): string {
    let sRouteTabDataValidMsg: string = '', lRoutesMandatory: boolean = (oGbThis.oAppVariables['ISROUTECOMP'] === '1') ? true : false,
      aLhsRouteRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes);

    // if ((lRoutesMandatory) && (aLhsRouteRecords.length < 1)) {
    //   sRouteTabDataValidMsg = 'No routes found on LHS';
    // }
    return sRouteTabDataValidMsg;
  },
  isAdvanceTabDataValid: function (): string {
    let sAdvanceTabDataValidMsg: string = "", sPayModeRefText: string = '', sChequeTranRef: string = '', sChequeTranDate = '',
      aLhsAdvanceRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsAdvances);

    for (let nIndex = 0; nIndex < aLhsAdvanceRecords.length; nIndex++) {
      let oLhsAddvance: any = aLhsAdvanceRecords[nIndex],
        sLhsDateAsSqlStr: string = UtilityService.convertJsonDateToSqlDateString(oGbThis.oLhsDataEntity.lhsHead.CreateDate),
        oPayDateTime: ObjectDateTime = oLhsAddvance.PayDate, oChqTransDateTime: ObjectDateTime = oLhsAddvance.ChequeOrTransactionDate;

      oPayDateTime.SqlValue = UtilityService.convertEntryDateToSqlString(oPayDateTime.EntryValue);
      oChqTransDateTime.SqlValue = UtilityService.convertEntryDateToSqlString(oChqTransDateTime.EntryValue);

      //console.log("Advance validations pay, trans, today date " 
      //  + oPayDateTime.EntryValue + ' , ' + oGbThis.oLhsDataEntity.lhsHead.EntryDate + ' , ' + sLhsDateAsSqlStr);

      sAdvanceTabDataValidMsg = '';
      sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'BILL_RECEIPT_TYPES',
        oLhsAddvance.PayMode.Code
      ).RefText;

      if (oLhsAddvance.Amount <= 0) {
        sAdvanceTabDataValidMsg = "Please enter advance amount greate than zero";
      } else if (oLhsAddvance.PayMode.Code === '-1') {
        sAdvanceTabDataValidMsg = "Please select pay mode for advance";
      } else if ((oPayDateTime.EntryValue === null) || (oPayDateTime.EntryValue.trim().length < 1)) {
        sAdvanceTabDataValidMsg = "Please enter advance pay date";
      } else if (!UtilityService.isDateTimeStringValid(oPayDateTime)) {
        sAdvanceTabDataValidMsg = "Invalid advance pay date '{0}' please enter correct date".replace('{0}', oLhsAddvance.PayDate.EntryValue);
      } else if (oPayDateTime.SqlValue < sLhsDateAsSqlStr) {
        sAdvanceTabDataValidMsg = "Invalid advance pay date '{0}' cannot be less then LHS date".replace('{0}', oLhsAddvance.PayDate.EntryValue);
      } else if (oLhsAddvance.PayableAtBranch.Code === '-1') {
        sAdvanceTabDataValidMsg = "Please select advance payable at Branch";
      } else if (sPayModeRefText !== 'CASH') {
        sChequeTranRef = oLhsAddvance.ChequeOrTransactionId;

        if ((sChequeTranRef === null) || (sChequeTranRef.trim().length < 1)) {
          sAdvanceTabDataValidMsg = "Please enter Cheque or Reference for non-cash transaction";
        } else if ((oChqTransDateTime.EntryValue === null) || (oChqTransDateTime.EntryValue.trim().length < 1)) {
          sAdvanceTabDataValidMsg = "Please enter Cheque or Transaction Date for non-cash transaction";
        } else if (!UtilityService.isDateTimeStringValid(oChqTransDateTime)) {
          sAdvanceTabDataValidMsg = "Invalid Cheque or Transaction Date '{0}' please enter correct date".replace('{0}', oChqTransDateTime.EntryValue);
        } else if (oChqTransDateTime.SqlValue < sLhsDateAsSqlStr) {
          sAdvanceTabDataValidMsg = "InvalidCheque or Transaction Date '{0}' cannot be less then LHS date".replace('{0}', oChqTransDateTime.EntryValue);
        } else if (oLhsAddvance.BankName.Code === '-1') {
          sAdvanceTabDataValidMsg = "Please select Bank Name of for non-cash transaction";
        }
      }

      if (sPayModeRefText === 'CASH') {
        oLhsAddvance.ChequeOrTransactionId = null;
        oLhsAddvance.ChequeOrTransactionDate.EntryValue = null;
        oLhsAddvance.BankName = { "Code": "-1", "Text": "" };
      }

      if (sAdvanceTabDataValidMsg.length > 0) { break; }
    }
    return sAdvanceTabDataValidMsg;
  },
  isExpenseChargesDataValid: function (): string {
    let aLhsCharges: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsCharges),
      sExpenseChargesDataValidMsg: string = "", dFrtAmount: number = 0,  dCombineAmount: number = 0,dAddAmount: number = 0;

    // aLhsCharges.forEach(function (oLhsCharge: any, nIndex: number) {
    //   if (oLhsCharge.ChargeCode === 'FRT') {
    //     dFrtAmount = oLhsCharge.Amount;
    //   }
    // });
    // Define the list of ChargeCodes you want to exclude

const aExcludedCodes = ['ADV', 'BILTY', 'MUN', 'TDS', 'BAL', 'SEZ'];
const aIncludeCodes = [ 'BILTY', 'MUN', 'SEZ'];

// Check the condition from your app variables
if (oGbThis.oAppVariables['LGT_IS_FRT_AND_OTH_CHR'] == 1) {
  dFrtAmount = 0; 
  dAddAmount = 0; 
  
  // aLhsCharges.forEach(function (oLhsCharge: any) {
   
  //   if (!aExcludedCodes.includes(oLhsCharge.ChargeCode)) {
  //     dFrtAmount += Number(oLhsCharge.Amount) || 0; 
  //   }
  // });
  // aLhsCharges.forEach(function (oLhsCharge: any) {
   
  //   if (aIncludeCodes.includes(oLhsCharge.ChargeCode)) {
  //     dAddAmount += Number(oLhsCharge.Amount) || 0; 
  //   }
  // });
  

dFrtAmount= oGbThis.oLhsDataEntity.lhsHead.TotalExpense;

} else {
    dAddAmount = 0; 

  aLhsCharges.forEach(function (oLhsCharge: any) {
    if (oLhsCharge.ChargeCode === 'FRT') {
      dFrtAmount = Number(oLhsCharge.Amount) || 0;
    }


  });
  aLhsCharges.forEach(function (oLhsCharge: any) {
   
    if (aIncludeCodes.includes(oLhsCharge.ChargeCode)) {
      dAddAmount += Number(oLhsCharge.Amount) || 0; 
    }
  });
  dFrtAmount=dFrtAmount-dAddAmount;
 
}
    dCombineAmount = dFrtAmount + oGbThis.oLhsDataEntity.lhsHead.TotalAdvance;

    if (dCombineAmount === 0) {
      sExpenseChargesDataValidMsg = '';
    } else if (oGbThis.oLhsDataEntity.lhsHead.TotalAdvance < dFrtAmount) {
      sExpenseChargesDataValidMsg = '';
    } else if ((oGbThis.oLhsDataEntity.lhsHead.TotalAdvance > dFrtAmount) && (oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle)) {
      sExpenseChargesDataValidMsg = '';
    } else if (dFrtAmount < oGbThis.oLhsDataEntity.lhsHead.TotalAdvance) {
      sExpenseChargesDataValidMsg = 'LHS cannot have Fright less than advance amount';
    }

    return sExpenseChargesDataValidMsg;
  }
}

ManagePetrolPumpVendor = {
  RelevantVehicleNatures: [],
  setup: function (): void {
    let aVehicleNatures: string[] = ["ATTACHED", "OWNED"], sVehicleNatureCode: string = '', aRelevantVehicleNatures: string[] = [];

    aVehicleNatures.forEach(function (sVehicleNatureRefText: string, nIndex: number) {
      sVehicleNatureCode = UtilityService.getAppDropdownListElementByRefText(
        oGbThis.oAppDataLists,
        'VEHICLE_OWNER_TYPE',
        sVehicleNatureRefText
      ).Code;
      aRelevantVehicleNatures.push(sVehicleNatureCode);
    });
    ManagePetrolPumpVendor.RelevantVehicleNatures = aRelevantVehicleNatures;
  },
  isInputDisabled: function (): boolean {
    return (ManagePetrolPumpVendor.RelevantVehicleNatures.indexOf(oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Code) < 0 ? false : true);
  },
  isvehicleInputDisabled(): boolean {
    let lRetValue: boolean = true;       // start with charges as disabled state for new/initiated LHS also for normal users
    if (oGbThis.oLhsDataEntity.lhsHead.RowId < 1) {
      lRetValue = false;
    }
    else if (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment) {
      lRetValue = false; //If admin then do not disable charge head
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
      lRetValue = true;
    }
    return lRetValue;
  }
}

/* 
  Pradeep 2024-07-09 
  This whole class/closure construct with many methods fully handle manual routes entry by user (app var = 2) but couple of 
  methods are called to help over all code to bypass itself i.e. in app var = 0 and 1 mode, it's methods are called to make 
  sure this code do not interfer with operation of screen in "Non manual routes mode"
 */
ManageAddManualRoutes = {
  ParkedAppElemRowId: "",
  TypeOfRouteSetup: 0,
  setup: function (): void {
    let nTypeOfRouteSetup: number = parseInt(oGbThis.oAppVariables['ISROUTECOMP']),
      sParkedAppElemRowId: string = UtilityService.getAppDropdownListElementByRefText(
        oGbThis.oAppDataLists,
        'LHS_ROUTE_STATUS',
        'PARKED'
      ).Code;
    ManageAddManualRoutes.ParkedAppElemRowId = sParkedAppElemRowId;
    ManageAddManualRoutes.TypeOfRouteSetup = nTypeOfRouteSetup;
    if (nTypeOfRouteSetup === TypeOfLhsRoutes.ManualEntry) {
      oGbThis.sLhsRouteFormContainerClass = "lhs-route-form-container-on";
    } else {
      oGbThis.sLhsRouteFormContainerClass = "lhs-route-form-container-off";
    }
  },
  addNewTouchingBranchToRoutes(): void {
    let sSelectedBranchRowId: string = oGbThis.oTouchingBranch.Code,
      oNewRouteRecord: any = JSON.parse((JSON.stringify(oGbThis.oLhsEmptyRecords["LhsRoute"]))),
      lSelectedBranchAlreadyPresent: boolean = ManageAddManualRoutes.isRouteBranchAlreadyAdded(oGbThis.oTouchingBranch);

    if ((sSelectedBranchRowId !== "-1") && (!lSelectedBranchAlreadyPresent)) {
      oNewRouteRecord.RowId = UtilityService.getRandomRowId();
      oNewRouteRecord.RouteViaBranch = JSON.parse(JSON.stringify(oGbThis.oTouchingBranch));
      oNewRouteRecord.RouteSequenceNo = ManageAddManualRoutes.getNextRouteSeqNo();
      oGbThis.oLhsDataEntity.lhsRoutes.push(oNewRouteRecord);
    }
    oGbThis.oTouchingBranch = JSON.parse('{ "Code": "-1", "Text": "" }');
    oGbThis.oComboDialogService.clearComboTexts("TouchingBranch");
  },
  isRouteBranchAlreadyAdded(oSelectedTouchingBranch: any): boolean {
    let lRetValue: boolean = false, aLhsRoutes: any = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes),
      sBranchCode: string = oSelectedTouchingBranch.Code;

    if (aLhsRoutes.length > 0) {
      lRetValue = aLhsRoutes.some(function (oRoute, nIndex, aArray) {
        return (oRoute.RouteViaBranch.Code === sBranchCode) ? true : false;
      });
    }

    if (lRetValue) {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Warning, "Touching branch '{0}' already added to routes".replace('{0}', oSelectedTouchingBranch.Text), oGbThis);
    }
    return lRetValue;
  },
  getExcludeRowIds(): string {
    let aLhsRoutes: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes),
      aLhsRowIds: string[] = [], sLhsRowIds: string = "";
    aLhsRoutes.forEach(function (oLhsRoute: any, nIndex: number) {
      aLhsRowIds.push(oLhsRoute.RouteViaBranch.Code);
    });
    sLhsRowIds = aLhsRowIds.join();
    return sLhsRowIds;
  },
  getNextRouteSeqNo(): number {
    let nRetSeqNo: number = 0, aCurrentSeqNos: number[] = [],
      aAllLhsRoutes: any = oGbThis.oLhsDataEntity.lhsRoutes;

    if (aAllLhsRoutes.length > 0) {
      aAllLhsRoutes.forEach(function (oLhsRoute: any, nIndex: number) {
        aCurrentSeqNos.push(parseInt(oLhsRoute.RouteSequenceNo));
      });
      nRetSeqNo = Math.max(...aCurrentSeqNos) + 1;
    } else {
      nRetSeqNo = 1;
    }

    return nRetSeqNo;
  },
  removeRouteBranch: function (sRouteIconId: string): void {
    let sRowIdToDelete: number = parseInt(sRouteIconId.split('-')[1], 10),
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(sRowIdToDelete, oGbThis.oLhsDataEntity.lhsRoutes);
    //console.log('Got rowid of LHS detail record ? ' + nRecordIndex + ' , ' + sRowIdToDelete + ' , ' 
    //  + JSON.stringify(oGbThis.oLhsDataEntity.lhsRoutes[nRecordIndex]));

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oLhsDataEntity.lhsRoutes);
  },
  isRouteActive: function (oLhsRoute: any): boolean {
    let lRetValue: boolean = false,
      lIsManualApplicable: boolean = (ManageAddManualRoutes.TypeOfRouteSetup === TypeOfLhsRoutes.ManualEntry) ? true : false,
      lIsRouteInParkStatus: boolean = false;

    if ((lIsManualApplicable) && (Object.keys(oLhsRoute).length > 0)) {
      lIsRouteInParkStatus = (oLhsRoute.RouteStatus.Code === ManageAddManualRoutes.ParkedAppElemRowId) ? true : false;
    }

    lRetValue = ((lIsManualApplicable) && (!lIsRouteInParkStatus)) ? true : false;
    return lRetValue;
  },
  isInputDisabled: function (): boolean {
    let lRetValue: boolean = ((oGbThis.oLhsDataEntity.lhsHead.IsDisableModify ? true : false) || (ManageAddManualRoutes.TypeOfRouteSetup !== TypeOfLhsRoutes.ManualEntry));
    return lRetValue;
  }
}

// ManageGstCalc.IsGstApplicable
ManageGstCalc = {
  GstChrgList: ['CGS', 'SGS', 'IGS', 'UGS'],
  TypeOfGstTax: TypeOfGstTax.CentralStateGst,
  IsGstApplicable: true,              // Default is calculate GST
  GstCalculationData: {},
  setup: function (): void {
    let lNewLhsEntry: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead),
      nGstCallContext: number = (lNewLhsEntry) ? 0 : 1;
    ManageGstCalc.getGstCalculationData(nGstCallContext, true);
  },
  isGstChargeHead(sChrgHead: string): boolean {
    let lRetValue: boolean = ManageGstCalc.GstChrgList.some(function (sChrgCode: string) {
      return (sChrgHead === sChrgCode) ? true : false;
    });
    return lRetValue;
  },
  getGstCalculationData(nContext: number, lIsGstApplicable: boolean): void {
    let oInputParms: any = {
      "VendorRowId": (nContext < 1) ? "-1" : oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code,
      "FromBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code,
      "ToBranchRowId": (nContext < 1) ? "-1" : oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code
    },
      oDataInPackets: any = { "getGstCalculationData": JSON.stringify(oInputParms) };

    ManageGstCalc.IsGstApplicable = lIsGstApplicable;   // from page load get default value as 1 and from combo actual value 1 or 0
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getGstCalculationData', oDataInPackets, true, function (oApiResponse: any) {
      ManageGstCalc.GstCalculationData = JSON.parse(oApiResponse.DataOutPackets["GstCalculationData"]);
      ManageGstCalc.TypeOfGstTax = ManageGstCalc.GstCalculationData["TypeOfGstTax"];

      //console.log("GST context, enum type, JSON data " + nContext + ' , ' + ManageGstCalc.TypeOfGstTax + ' , '  + JSON.stringify(ManageGstCalc.GstCalculationData));
    });
  },
  applyGstCharges(aLhsCharges: any[], dBaseExpenseAmount: number): number {
    let dGstTaxSum: number = 0, lIsGstCharge: boolean = false;

    aLhsCharges.forEach(function (oLhscharge: any) {
      lIsGstCharge = ManageGstCalc.isGstChargeHead(oLhscharge.ChargeCode);

      if (lIsGstCharge) {
        oLhscharge.Amount = 0.0;

        if (ManageGstCalc.IsGstApplicable) {
          if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.CentralStateGst) && (oLhscharge.ChargeCode === 'CGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["CgstReg"]) / 100);

          } else if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.CentralStateGst) && (oLhscharge.ChargeCode === 'SGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["SgstReg"]) / 100);

          } else if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.IntegratedGst) && (oLhscharge.ChargeCode === 'IGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["IgstReg"]) / 100);

          } else if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.UnionGst) && (oLhscharge.ChargeCode === 'UGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["UgstReg"]) / 100);
          }
        }
        dGstTaxSum = dGstTaxSum + oLhscharge.Amount;
      }
    });

    return dGstTaxSum;
  }
}
