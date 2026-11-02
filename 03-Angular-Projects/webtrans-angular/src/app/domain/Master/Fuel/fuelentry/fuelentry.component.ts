import { ChangeDetectorRef, Component, ElementRef, Input, HostListener, NgZone, OnInit, QueryList, Renderer2, ViewChild, ViewChildren, EventEmitter, Output } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
let sGbComponentId = 'LGT_FUEL';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
declare var kendo: any;

let oGbGdmEnableDisableDataMatrix: any = {};

let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};


@Component({
  selector: 'app-fuelentry',
  templateUrl: './fuelentry.component.html',
  styleUrls: ['./fuelentry.component.css']
})
export class FuelentryComponent implements OnInit {
  @Output() recordAdded = new EventEmitter<any>();
  @Output() close = new EventEmitter<void>();
  @Input() entityRowId: string = null;
  @Input() legacySessionId: string = null;
  @Input() tripid: number = -1;
  @Input() triptext: string = null;
  @Input() vehicleNo: string = null;
  @Input() vehicleId: string = null;
  @Input() isModal: boolean = false;


  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
    , private cdr: ChangeDetectorRef, private zone: NgZone
  ) { }

  @ViewChildren('DocumentNumber,Vendor,Vehicle,Driver,Ledger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oAppDataLists: any = {};

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;

  oDataEntity: any = {};

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.ensureFuelRecordObjects();
    console.log("check");
    if (oGbThis.entityRowId != null && oGbThis.legacySessionId != null) {
      sGbEntityRowId = oGbThis.entityRowId;
      oGbThis.sGbLegacySessionId = oGbThis.legacySessionId;
      

      console.log('next target', sGbEntityRowId);
      oGbThis.getEntryPageData();
    }
    else {
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        console.log('Received query params:', params);
        sGbEntityRowId = params['EntityRowId']

        sGbLegacySessionId = params['LegacySessionId'];
        oGbThis.getEntryPageData();

      });

    }
  }
  onDocTypeChange(event?: any) {
    oGbThis.ensureFuelRecordObjects();
    const selectedCode = event?.target?.value ?? oGbThis.oDataEntity.fuelDataModel.DocType.Code;

    const selected = (oGbThis.oAppDataLists.DOCUMENT_TYPE || []).find(
      x => String(x.Code) === String(selectedCode)
    );

    if (selected) {
      oGbThis.oDataEntity.fuelDataModel.DocType.Text = selected.Text;   // store text
    } else {
      oGbThis.oDataEntity.fuelDataModel.DocType.Text = '';
    }
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {

    let sRoutePath: string = "FuelEntry";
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
  onClickGoToList(oEvent: any) {
    let sRoutePath: string = "FuelList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }


  ngAfterViewChecked() {
    oGbThis = this;
    oGbThis.setupComboDialogs();
  }

  private setupComboDialogs(lForceSetup: boolean = false): void {
    if (!oGbThis.aComboDlgControls || oGbThis.aComboDlgControls.length === 0) {
      return;
    }

    if (!lForceSetup && oGbThis.nComboSetupStage >= 1) {
      return;
    }

    console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
    oGbThis.nComboSetupStage = 1;
    oGbThis.oComboDialogService.subscribeComboDialogs(
      oGbThis.aComboDlgControls,
      oGbThis.comboDialogFilterCallBack,
      oGbThis.comboDialogCloseCallBack,
      oGbThis.oRenderer,
      oGbThis.comboDialogSetupDoneCallBack
    );
  }

  private getEmptyCombo(): ObjectReference {
    return { Code: "-1", Text: null };
  }

  private ensureFuelRecordObjects(): void {
    if (!oGbThis.oDataEntity) {
      oGbThis.oDataEntity = {};
    }

    if (!oGbThis.oDataEntity.fuelDataModel) {
      oGbThis.oDataEntity.fuelDataModel = {};
    }

    if (!oGbThis.oDataEntity.fuelDataModel.DataState) {
      const nRowId = Number(oGbThis.oDataEntity.fuelDataModel.RowId || sGbEntityRowId || -1);
      oGbThis.oDataEntity.fuelDataModel.DataState = {
        DBAction: nRowId > 0 ? 1 : 0
      };
    }

    [
      'Vehicle',
      'Vendor',
      'FuelType',
      'PaymentMethod',
      'BankLedger',
      'Driver',
      'DocType',
      'DocNo',
      'CreateBranch2Branch',
      'Dept2Dept',
      'BusAcc2Acc',
      'CreateUser',
      'ModifyUser'
    ].forEach((sFieldName: string) => {
      if (!oGbThis.oDataEntity.fuelDataModel[sFieldName]) {
        oGbThis.oDataEntity.fuelDataModel[sFieldName] = oGbThis.getEmptyCombo();
      }
    });
  }

  isFuelEditMode(): boolean {
    const nRowId = Number(oGbThis.oDataEntity?.fuelDataModel?.RowId || sGbEntityRowId || -1);
    return nRowId > 0;
  }

  private normalizeComboObject(oValue: any, sCode?: any, sText?: any): ObjectReference {
    if (oValue && typeof oValue === 'object') {
      return {
        Code: (oValue.Code ?? sCode ?? '-1').toString(),
        Text: oValue.Text ?? sText ?? ''
      };
    }

    return {
      Code: (sCode ?? '-1').toString(),
      Text: sText ?? oValue ?? ''
    };
  }

  private normalizeDateForDateTimeInput(sValue: any): any {
    if (!sValue || typeof sValue !== 'string') {
      return sValue;
    }

    const sCleanValue = sValue.trim();
    if (sCleanValue.includes('T')) {
      return sCleanValue.substring(0, 16);
    }

    if (sCleanValue.includes(' ')) {
      return sCleanValue.replace(' ', 'T').substring(0, 16);
    }

    return sCleanValue;
  }

  private syncDocTypeCodeFromDropdown(): void {
    const oFuel = oGbThis.oDataEntity?.fuelDataModel;
    const aDocTypes: any[] = oGbThis.oAppDataLists?.DOCUMENT_TYPE || [];
    if (!oFuel?.DocType || !aDocTypes.length) {
      return;
    }

    const sCurrentCode = oFuel.DocType.Code?.toString() || '';
    const sCurrentText = oFuel.DocType.Text?.toString().trim().toUpperCase() || '';
    const oMatchedDocType = aDocTypes.find((oOption: any) => {
      const sOptionCode = oOption.Code?.toString() || '';
      const sOptionText = oOption.Text?.toString().trim().toUpperCase() || '';
      return (
        (sCurrentCode && sOptionCode === sCurrentCode) ||
        (sCurrentText && sOptionText === sCurrentText)
      );
    });

    if (oMatchedDocType) {
      oFuel.DocType.Code = oMatchedDocType.Code;
      oFuel.DocType.Text = oMatchedDocType.Text;
    }
  }

  private normalizeFuelReferenceFields(): void {
    oGbThis.ensureFuelRecordObjects();

    const oFuel = oGbThis.oDataEntity.fuelDataModel;

    oFuel.Vehicle = oGbThis.normalizeComboObject(
      oFuel.Vehicle,
      oFuel.Vehicle_Code ?? oFuel.vehicle2vehicle ?? '-1',
      oFuel.Vehicle_Text ?? oFuel.Vehicle?.Text ?? ''
    );
    oFuel.Vendor = oGbThis.normalizeComboObject(
      oFuel.Vendor,
      oFuel.Vendor_Code ?? oFuel.vendor2bus_cust ?? '-1',
      oFuel.Vendor_Text ?? oFuel.Vendor?.Text ?? ''
    );
    oFuel.Driver = oGbThis.normalizeComboObject(
      oFuel.Driver,
      oFuel.Driver_Code ?? oFuel.driver2driver ?? '-1',
      oFuel.Driver_Text ?? oFuel.Driver?.Text ?? ''
    );
    oFuel.DocType = oGbThis.normalizeComboObject(
      oFuel.DocType,
      oFuel.DocType_Code ??
        oFuel.Doc_Type2app_list ??
        oFuel.doc_type2app_elm ??
        '-1',
      oFuel.DocType_Text ?? oFuel.DocType?.Text ?? ''
    );
    oFuel.DocNo = oGbThis.normalizeComboObject(
      oFuel.DocNo,
      oFuel.DocNo_Code ?? oFuel.Doc_Id ?? oFuel.doc_no ?? '-1',
      oFuel.DocNo_Text ?? oFuel.DocNo?.Text ?? ''
    );
    oFuel.BankLedger = oGbThis.normalizeComboObject(
      oFuel.BankLedger,
      oFuel.BankLedger_Code ?? oFuel.ledger ?? '-1',
      oFuel.BankLedger_Text ?? oFuel.BankLedger?.Text ?? ''
    );

    oFuel.FuelDate = oGbThis.normalizeDateForDateTimeInput(oFuel.FuelDate);
    oFuel.TransactionDate = oGbThis.normalizeDateForDateTimeInput(oFuel.TransactionDate);
    oGbThis.syncDocTypeCodeFromDropdown();
  }

  private isComboWidgetReady(sControlId: string): boolean {
    try {
      return !!kendo.widgetInstance($('#' + sControlId));
    } catch {
      return false;
    }
  }

  private setupFuelComboTexts(): void {
    setTimeout(() => {
      const lEditMode = oGbThis.isFuelEditMode();
      const aModelFields: string[] = ['Vendor'];
      const aControlIds: string[] = ['Vendor'];
      const aRequiredComboIds: string[] = ['Vendor'];

      if (!lEditMode) {
        aModelFields.push('Driver', 'DocNo');
        aControlIds.push('Driver', 'DocumentNumber');
        aRequiredComboIds.push('Driver', 'DocumentNumber');
      }

      if (oGbThis.isBankPaymentMode()) {
        aModelFields.push('BankLedger');
        aControlIds.push('Ledger');
        aRequiredComboIds.push('Ledger');
      }

      if (aRequiredComboIds.some((sControlId: string) => !oGbThis.isComboWidgetReady(sControlId))) {
        oGbThis.setupComboDialogs(true);
      }

      setTimeout(() => {
        try {
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.oDataEntity.fuelDataModel,
            aModelFields.join(','),
            aControlIds.join(',')
          );
        } catch (oError) {
          console.log('Fuel combo setup skipped: ', oError);
        }
      }, 300);
    }, 0);
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    oGbThis.ensureFuelRecordObjects();

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.fuelDataModel)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    oGbThis.setupFuelComboTexts();
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    oGbThis.ensureFuelRecordObjects();

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVehicleFuel':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonVehicleVendor':
        //   oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'selectDriverForFuel':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectDocumentTypeForFuel':
        console.log(oGbThis.oDataEntity.fuelDataModel.DocType.Text, "check");
        oSearchDataSpec.CustomSearchParms['DocType'] = oGbThis.oDataEntity.fuelDataModel.DocType.Text || '';
        oSearchDataSpec.CustomSearchParms['rtoNo'] = oGbThis.oDataEntity.fuelDataModel.Vehicle.Text || '';
        // The Fuel entry is opened from Trip Closing.  Restrict the document
        // picker to the documents shown in that trip's DOC tab.
        oSearchDataSpec.CustomSearchParms['TripId'] = String(oGbThis.tripid ?? '-1');
        
        break;
      case 'SelectLedgerForFuel':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    oGbThis.ensureFuelRecordObjects();

    switch (sSearchDataConfigId) {
      case 'SelectVehicleFuel':
        oGbThis.oDataEntity.fuelDataModel.Vehicle.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.fuelDataModel.Vehicle.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.fuelDataModel.OdoMeterOpening = aSelectedRecords[0].OLDOdometerClosing;
        sComboTargetId = 'Vehicle';
        break;
      case 'SelectCommonVehicleVendor':
        oGbThis.oDataEntity.fuelDataModel.Vendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.fuelDataModel.Vendor.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Vendor';
        break;
      case 'selectDriverForFuel':
        oGbThis.oDataEntity.fuelDataModel.Driver.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.fuelDataModel.Driver.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Driver';
        break;

      case 'SelectLedgerForFuel':
        oGbThis.oDataEntity.fuelDataModel.BankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.fuelDataModel.BankLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Ledger';
        break;
      case 'SelectDocumentTypeForFuel':

        oGbThis.oDataEntity.fuelDataModel.DocNo.Code = aSelectedRecords[0].Code;

        oGbThis.oDataEntity.fuelDataModel.DocNo.Text = aSelectedRecords[0].DocNo;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.fuelDataModel, 'DocNo', 'DocumentNumber');
        console.log(oGbThis.oDataEntity.fuelDataModel.DocNo.Text, 'check')
        sComboTargetId = 'DocumentNumber';
        break;


      default:
    }


    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  comboDialogResetValueCallBack1(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectLedgerForFuel':
        oGbThis.oDataEntity.fuelDataModel.BankLedger = oEmptyFk;
        sFieldName = 'Ledger';
        break;

      case 'SelectVehicleFuel':
        oGbThis.oDataEntity.fuelDataModel.Vehicle = oEmptyFk;
        sFieldName = 'Vehicle';
        break;
      case 'SelectCommonVehicleVendor':
        oGbThis.oDataEntity.fuelDataModel.Vendor = oEmptyFk
        sFieldName = 'Vendor';
        break;
      case 'selectDriverForFuel':
        oGbThis.oDataEntity.fuelDataModel.Driver = oEmptyFk
        sFieldName = 'Driver';
        break;

      case 'SelectDocumentTypeForFuel':
        oGbThis.oDataEntity.fuelDataModel.DocNo = oEmptyFk;
        sFieldName = 'DocumentNumber';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }
  onFormChangeEvent(oEvent: any) {
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  calculateTotal() {
    const liter = this.oDataEntity.fuelDataModel.Liter || 0;
    const rate = this.oDataEntity.fuelDataModel.Rate || 0;
    this.oDataEntity.fuelDataModel.TotalAmount = liter * rate;
  }
  getEntryPageData(): void {

   
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "NATURE,BILL_RECEIPT_TYPES,VEHICLE_FUEL_TYPE,DOCUMENT_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_FUEL', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.ensureFuelRecordObjects();
      oGbThis.normalizeFuelReferenceFields();
      console.log("Data:_", oGbThis.oDataEntity)
      // oGbThis.sDetailEmpty =oApiResponse.DataOutPackets["DetailEmptyRecord"];
      // oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      //   oGbThis.DetailEmptyRecord.RowId =  UtilityService.getRandomRowId();

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {
        console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData);
        console.log(oGbThis.oAppDataLists.BILL_RECEIPT_TYPES);
        oGbThis.oDataEntity.fuelDataModel.CreateBranch2Branch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.fuelDataModel.CreateBranch2Branch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.fuelDataModel.Dept2Dept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.fuelDataModel.Dept2Dept.Text = oGbThis.oLogisticSessionData.LoginDept.Text;
        oGbThis.oDataEntity.fuelDataModel.BusAcc2Acc.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.fuelDataModel.BusAcc2Acc.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;
        oGbThis.oDataEntity.fuelDataModel.CreateUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.fuelDataModel.CreateUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.fuelDataModel.FinYear2FinYear = oGbThis.oLogisticSessionData.FinancialYear;
        oGbThis.oDataEntity.fuelDataModel.Vehicle.Code = oGbThis.vehicleId;
        oGbThis.oDataEntity.fuelDataModel.Vehicle.Text = oGbThis.vehicleNo;
        oGbThis.oDataEntity.fuelDataModel.ParentRowId = oGbThis.tripid;
      }
      else {
        oGbThis.oDataEntity.fuelDataModel.ModifyUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.fuelDataModel.ModifyUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

      }

      sLoadMsg = (lIsNewEntity) ? "Please enter Fuel data to create new Fuel entry" : "Existing Fuel data loaded on page";
      setTimeout(() => {
        oGbThis.setupComboDialogs(true);
        oGbThis.setupFuelComboTexts();
      }, 0);
    });
  }

  onApplistDropchange(dp: string) {
    oGbThis.onPaymentMethodChange();
  }

  onFuelTypeChange(): void {
    oGbThis.ensureFuelRecordObjects();

    const selected = (oGbThis.oAppDataLists.VEHICLE_FUEL_TYPE || []).find(
      (option) => String(option.Code) === String(oGbThis.oDataEntity.fuelDataModel.FuelType.Code)
    );

    oGbThis.oDataEntity.fuelDataModel.FuelType.Text = selected ? selected.Text : '';
  }

  onPaymentMethodChange(): void {
    oGbThis.ensureFuelRecordObjects();

    const selected = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).find(
      (option) => String(option.Code) === String(oGbThis.oDataEntity.fuelDataModel.PaymentMethod.Code)
    );

    oGbThis.oDataEntity.fuelDataModel.PaymentMethod.Text = selected ? selected.Text : '';
    console.log('PaymentMethod', oGbThis.oDataEntity.fuelDataModel.PaymentMethod.Code, oGbThis.oDataEntity.fuelDataModel.PaymentMethod.Text);

    if (!oGbThis.isBankPaymentMode()) {
      oGbThis.oDataEntity.fuelDataModel.BankLedger = oGbThis.getEmptyCombo();
      oGbThis.oDataEntity.fuelDataModel.CashTransactionNo = '';
      oGbThis.oDataEntity.fuelDataModel.TransactionDate = '';
    } else {
      setTimeout(() => {
        oGbThis.setupComboDialogs(true);
      }, 0);
    }
  }

  getPaymentMethodText(): string {
    oGbThis.ensureFuelRecordObjects();
    return (oGbThis.oDataEntity?.fuelDataModel?.PaymentMethod?.Text || '').toString().trim().toUpperCase();
  }

  isCashPaymentMode(): boolean {
    return oGbThis.getPaymentMethodText() === 'CASH';
  }

  isCreditPaymentMode(): boolean {
    return oGbThis.getPaymentMethodText() === 'CREDIT';
  }

  isBankPaymentMode(): boolean {
    const sPaymentMethodText = oGbThis.getPaymentMethodText();
    return !!sPaymentMethodText && sPaymentMethodText !== 'CASH' && sPaymentMethodText !== 'CREDIT';
  }

  isSubmitting: boolean = false;

  onSubmitRouteForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;


    const sUserEntryRouteEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryRouteEntityGraph };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.fuelDataModel);


    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    // if (oGbThis.isModal === true) {
    //   console.log("Modal mode → returning record to parent instead of saving to DB");

    //   // Just send the record to the parent page
    //   oGbThis.recordAdded.emit(oGbThis.oDataEntity.fuelDataModel);

    //   // Close modal
    //   oGbThis.close.emit();

    //   return;   // 🔥 important: STOP HERE, DO NOT SAVE
    // }
    if (sGbEntityRowId == '-1') {
      ManageMsgPanel.showScreenMessage('info', 'Ready To Save', oGbThis);

    } else {
      ManageMsgPanel.showScreenMessage('info', 'Ready To Update', oGbThis);
    }

    console.log("sUserEntryRouteEntityGraph", sUserEntryRouteEntityGraph)
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_FUEL', sContext, oDataInPackets, true, (oApiResponse: any) => {
        const oDataOutPackets: any = oApiResponse?.DataOutPackets || {};
        const lSaveFailed: boolean = (oApiResponse?.Result < 0);
        const sStatusMessage: string = oDataOutPackets["StatusMsg"] || oApiResponse?.ErrorMsg || 'Fuel save failed.';
        const sDialogTitle: string = lSaveFailed ? 'Save Failed' : (lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully');

        if (lSaveFailed) {
          console.error(oApiResponse?.ErrorMsg || sStatusMessage);
          ManageMsgPanel.showScreenMessage('error', sStatusMessage, oGbThis);
        }

        oGbThis.oComboDialogService.openInfoDialog(
          lSaveFailed ? 'Save Error' : (lIsNewDataEntity ? 'Save Entry' : 'Update Entry'),
          sDialogTitle,
          sStatusMessage,
          ['ok']
        ).afterClosed().subscribe(() => {
          if (!lSaveFailed) {
            console.log("datapass", oApiResponse)

            if (oDataOutPackets['DataEntity']) {
              oGbThis.oDataEntity = JSON.parse(oDataOutPackets['DataEntity']);
              oGbThis.ensureFuelRecordObjects();
              oGbThis.normalizeFuelReferenceFields();
              oGbThis.setupFuelComboTexts();
            }

            const updatedrowid = oDataOutPackets.DocRowId || sGbEntityRowId;

            console.log('Data saved successfully:', oDataOutPackets);

            if (sGbEntityRowId == '-1') {
              if (oGbThis.isModal != true)
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              else
                oGbThis.GotoCalledPage(oGbThis.tripid)
            }
            else {
              if (oGbThis.isModal != true)
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              else
                oGbThis.GotoCalledPage(oGbThis.tripid);
            }

            ManageMsgPanel.showScreenMessage('info', sStatusMessage, oGbThis);
            //oGbThis.onClickGoToLhsList();
          }
        });
        oGbThis.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }

  Managepresavevalidation(): string {
    let msg = "";

    oGbThis.ensureFuelRecordObjects();
    const fuel = oGbThis.oDataEntity.fuelDataModel;

    // Vehicle
    if (!fuel.Vehicle?.Text || fuel.Vehicle.Code === "-1") {
      msg += "Please select Vehicle. ";
    }

    // Vendor
    if (!fuel.Vendor?.Text || fuel.Vendor.Code === "-1") {
      msg += "Please select Vendor. ";
    }

    // Fuel Date
    if (!fuel.FuelDate) {
      msg += "Please select Fuel Date. ";
    }

    // Fuel Type
    if (!fuel.FuelType?.Code || fuel.FuelType.Code === "-1") {
      msg += "Please select Fuel Type. ";
    }

    // Old Odometer
    if (fuel.OdoMeterOpening == null || fuel.OdoMeterOpening <= 0) {
      msg += "Please enter Opening Odometer value. ";
    }

    // New Odometer
    if (fuel.OdoMeterClosing == null || fuel.OdoMeterClosing <= 0) {
      msg += "Please enter Odometer Closed value. ";
    }

    // Validation: Old Odometer < New Odometer
    if (fuel.OdoMeterOpening != null && fuel.OdoMeterClosing != null) {
      if (fuel.OdoMeterClosing <= fuel.OdoMeterOpening) {
        msg += "Odometer Closed must be greater than Opening Odometer. ";
      }
    }

    // Liter
    if (fuel.Liter == null || fuel.Liter <= 0) {
      msg += "Please enter fuel quantity (Liters). ";
    }

    // Rate
    if (fuel.Rate == null || fuel.Rate <= 0) {
      msg += "Please enter Price per Liter. ";
    }

    // Total Amount
    if (fuel.TotalAmount == null || fuel.TotalAmount <= 0) {
      msg += "Total Amount is missing. Please check Liter and Rate. ";
    }

    // Payment Method
    if (!fuel.PaymentMethod?.Code || fuel.PaymentMethod.Code === "-1") {
      msg += "Please select Payment Method. ";
    }

    if (oGbThis.isBankPaymentMode()) {
      if (!fuel.BankLedger?.Text || fuel.BankLedger.Code === "-1") {
        msg += "Please select Ledger. ";
      }

      if (!fuel.TransactionDate) {
        msg += "Please select Transaction Date. ";
      }
    }

    if (oGbThis.oDataEntity?.fuelDataModel?.TransactionDate
      && oGbThis.oDataEntity?.fuelDataModel?.FuelDate) {

      // const transDate = new Date(this.oDataEntity.fuelDataModel.TransactionDate);
      // const fuelDate = new Date(this.oDataEntity.fuelDataModel.FuelDate);
      // const today = new Date();

      // // Remove seconds/milliseconds for accurate comparison
      // today.setSeconds(0, 0);

      // if (fuelDate.getTime() > today.getTime()) {
      //   msg += "Fuel Date cannot be a future date.";
      // }
      // if (transDate > fuelDate) {
      //   msg += "Transaction Date should be less than or equal to Fuel Date.\n";

      // }
      const transDate = new Date(this.oDataEntity.fuelDataModel.TransactionDate);
const fuelDate = new Date(this.oDataEntity.fuelDataModel.FuelDate);
const today = new Date();

// Strip time component from all three — compare dates only
transDate.setHours(0, 0, 0, 0);
fuelDate.setHours(0, 0, 0, 0);
today.setHours(0, 0, 0, 0);

if (fuelDate.getTime() > today.getTime()) {
  msg += "Fuel Date cannot be a future date. ";
}

if (transDate.getTime() > fuelDate.getTime()) {
  msg += "Transaction Date should be less than or equal to Fuel Date. ";
}
    }

    return msg.trim();
  }
  GotoCalledPage(rowid: any) {
    oGbThis.oRouter.navigate(['/App/Tripclosingentry'], {
      queryParams: {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: rowid
      }
    }).then(() => {
      window.location.reload();
    });
  }


}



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
