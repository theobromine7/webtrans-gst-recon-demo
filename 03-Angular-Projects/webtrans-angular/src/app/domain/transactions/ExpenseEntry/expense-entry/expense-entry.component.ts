import { Component, EventEmitter, Input, OnInit, Output, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, MsgType,EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';


let sGbComponentId = 'LGT_Expense';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let ManageEntityState: any = {};
let oGbEnableDisableDataMatrix: any = {};
@Component({
  selector: 'app-expense-entry',
  templateUrl: './expense-entry.component.html',
  styleUrls: ['./expense-entry.component.css']
})

export class ExpenseEntryComponent implements OnInit {

  isEditMode: boolean = false;
  @Output() close = new EventEmitter<void>();
  @Input() entityRowId: string = null;
  @Input() legacySessionId: string = null;
  @Input() tripid: number = null;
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
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
  ) { }

  @ViewChildren('ChargeHead,Vehicle,LhsHead,TripHead,BankName', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;   // # in label
 

  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  
 
  DetailEmptyRecord: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  sActiveDataTab: string = 'MainEntry';
  RoundingAmount: any = {};


  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    if (oGbThis.isModal) {
      sGbEntityRowId = oGbThis.entityRowId || '-1';
      sGbLegacySessionId = oGbThis.legacySessionId || '';
    } else {
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        sGbEntityRowId = params['EntityRowId'];
        sGbLegacySessionId = params['LegacySessionId'];
      });
    }
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

    console.log('oLocalIP', oGbThis.oLocalIP)
  }

  GoToExpenseEntry(sEntityRowId: string) {
    let sCommonRoutePath: string = "expenseentry"

    oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  } 
  

  getEntryPageData(oEvent?: any): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "PAYMENT_MODE,BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", oGbThis.sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_Expense', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.applyModalDefaults();

      // CRITICAL FIX: Similar to the Asset Allocation component, we must format the date.
      // The database returns a full timestamp, but the HTML date input only accepts YYYY-MM-DD.
      if (oGbThis.oDataEntity.expenseHead?.CreatedDate) {
        oGbThis.oDataEntity.expenseHead.CreatedDate = oGbThis.oDataEntity.expenseHead.CreatedDate.split('T')[0];
      }
      if (oGbThis.oDataEntity.expenseHead?.TransactionDate) {
        oGbThis.oDataEntity.expenseHead.TransactionDate = oGbThis.oDataEntity.expenseHead.TransactionDate.split('T')[0];
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.expenseHead)) {
        sLoadMsg = "Please enter data to create new entry";
      }
      else {
        sLoadMsg = "Selected record is open, data can be modified and saved";
      }
      oGbThis.setupEnableDisableDataMatrix();
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
    });
  }

  private ensureExpenseHeadObjects(): void {
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oDataEntity.expenseHead = oGbThis.oDataEntity.expenseHead || {};

    [
      'Vehicle',
      'LhsHead',
      'TripHead',
      'ChargeHead',
      'BankName',
      'PaymentMode',
      'ApprovalStatus',
      'OpsStatus',
      'CreatedBy',
      'ModifiedBy',
      'CreateBranch',
      'Dept',
    ].forEach((sFieldName: string) => {
      if (!oGbThis.oDataEntity.expenseHead[sFieldName]) {
        oGbThis.oDataEntity.expenseHead[sFieldName] = { Code: '-1', Text: '' };
      }
    });
  }

  private applyModalDefaults(): void {
    oGbThis.ensureExpenseHeadObjects();

    if (!oGbThis.isModal) {
      return;
    }

    if (oGbThis.tripid) {
      oGbThis.oDataEntity.expenseHead.TripHead.Code = oGbThis.tripid;
      oGbThis.oDataEntity.expenseHead.TripHead.Text = oGbThis.triptext || '';
    }

    if (oGbThis.vehicleId) {
      oGbThis.oDataEntity.expenseHead.Vehicle.Code = oGbThis.vehicleId;
      oGbThis.oDataEntity.expenseHead.Vehicle.Text = oGbThis.vehicleNo || '';
    }
  }


   /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
    setupEnableDisableDataMatrix(): void {
      oGbEnableDisableDataMatrix = {
        "Vehicle": new EnableDisableEntry(ControlType.Html, "ManageEntityState.isLockSelectionFields()"),
        "LhsHead": new EnableDisableEntry(ControlType.Html, "ManageEntityState.isLockSelectionFields()")
  
        // "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),
       
      };
    }
  
  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
 
    
  
    this.isSubmitting = true;
    if (sGbEntityRowId === '-1') {
      oGbThis.oDataEntity.expenseHead.CreatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.expenseHead.OpsStatus.Code = 999539028;
    oGbThis.oDataEntity.expenseHead.OpsStatus.Text = 'Open';
    oGbThis.oDataEntity.expenseHead.ApprovalStatus.Code = 999539024;
    oGbThis.oDataEntity.expenseHead.ApprovalStatus.Text = 'Initiated';
    oGbThis.oDataEntity.expenseHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.expenseHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      oGbThis.oDataEntity.expenseHead.CreateBranch = oGbThis.oLogisticSessionData.LoginBranch;
      oGbThis.oDataEntity.expenseHead.CreateBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      oGbThis.oDataEntity.expenseHead.Dept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;

    }
    if (sGbEntityRowId !== '-1') {
      oGbThis.oDataEntity.expenseHead.UpdatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.expenseHead.ModifiedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.expenseHead.ModifiedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

      console.log('IP Adress', oGbThis.oDataEntity.expenseHead.UpdatedIP)
    }  
    
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const invaliddate = oGbThis.validateDate();
          if (invaliddate) {
            oGbThis.isSubmitting = false;      
            oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invaliddate}. `, oGbThis);      
            return;
          }

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }   


    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
         // ManageEntityState.reloadAllComboData();

          if (oGbThis.isModal) {
            oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
                oGbThis.close.emit();
              });
            return;
          }

          let sRoutePath: string = "/expenselist";

          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
          .afterClosed().subscribe(() => {
            if (sGbEntityRowId === '-1') {
              oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                oGbThis.oRouter.navigate(
                  [sRoutePath], {
                  queryParams: {
                    EntityRowId: sGbEntityRowId,
                    LegacySessionId: sGbLegacySessionId
                  }, queryParamsHandling: null
                }
                );
              });
            }
            else {
              oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                // ✅overriding / update the parameter correctly
                //let updatedQueryParams = {...params, EntityRowId: sGbEntityRowId };// Update the EntityRowId dynamically               
                let updatedQueryParams = { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }; // Overwrite with new EntityRowId
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
              });
              oGbThis.oDataEntity.UpdatedIP = oGbThis.oLocalIP;
              oGbThis.oDataEntity.ModifiedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
              oGbThis.oDataEntity.ModifiedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
              oGbThis.oDataEntity.ModifiedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.ModifiedDate);
            }
          });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }else {
      oGbThis.isSubmitting = false;
    }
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
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.expenseHead)) {
      sLoadMsg = "Please enter data to create new Trip Expense entry";
    }  else {
      sLoadMsg = "Selected Trip Expense entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
 
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectTripExpenseVehicle':
        //  console.log("oSearchDataSpec", oSearchDataSpec)
        break;
        case 'SelectTrip':
          //  console.log("oSearchDataSpec", oSearchDataSpec)
          break;
      case 'SelectLhsForTripExpense':
       oSearchDataSpec.CustomSearchParms['rtoNo'] = oGbThis.oDataEntity.expenseHead.Vehicle.Text || '';
       // Expense uses an LHS-only document field.  Limit it to the LHS rows
       // already shown for this trip in the DOC tab.
       oSearchDataSpec.CustomSearchParms['TripId'] = String(oGbThis.tripid ?? '-1');
                   //console.log("oSearchDataSpecApplist", oSearchDataSpec)
       // oSearchDataSpec.CustomSearchParms['sSelectedAppListElm'] = oGbThis.oDataEntity.expenseHead.AssigneeType.Code || '';  // or appropriate value
        break;
        case 'SelectChargehead':
          //  console.log("oSearchDataSpec", oSearchDataSpec)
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

      case 'SelectTripExpenseVehicle':
        oGbThis.oDataEntity.expenseHead.Vehicle.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.expenseHead.Vehicle.Text = aSelectedRecords[0].Text;
       
        oGbThis.oDataEntity.expenseHead.TripHead.Code = aSelectedRecords[0].Trip_Code;
        oGbThis.oDataEntity.expenseHead.TripHead.Text = aSelectedRecords[0].Trip_Text;
        sComboTargetId = 'Vehicle';
        break;
        case 'SelectChargehead':
          oGbThis.oDataEntity.expenseHead.ChargeHead.Code = aSelectedRecords[0].Code;
          oGbThis.oDataEntity.expenseHead.ChargeHead.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'ChargeHead';
          break;
          case 'SelectTrip':
            oGbThis.oDataEntity.expenseHead.TripHead.Code = aSelectedRecords[0].Code;
            oGbThis.oDataEntity.expenseHead.TripHead.Text = aSelectedRecords[0].Text;
            sComboTargetId = 'TripHead';
            break;
            case 'SelectLhsForTripExpense':
              oGbThis.oDataEntity.expenseHead.LhsHead.Code = aSelectedRecords[0].Code;
              oGbThis.oDataEntity.expenseHead.LhsHead.Text = aSelectedRecords[0].Text;
              sComboTargetId = 'LhsHead';
              break;//SelectCommonBankName

                 case 'SelectCommonBankName':
              oGbThis.oDataEntity.expenseHead.BankName.Code = aSelectedRecords[0].Code;
              oGbThis.oDataEntity.expenseHead.BankName.Text = aSelectedRecords[0].Text;
              sComboTargetId = 'BankName';
              break;//
      default:
    }

    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectTripExpenseVehicle':
        oGbThis.oDataEntity.expenseHead.Vehicle = oEmptyFk;
        oGbThis.oDataEntity.expenseHead.TripHead = oEmptyFk;
        sFieldName = 'Vehicle';
        break;

      case 'SelectLhsForTripExpense':
        oGbThis.oDataEntity.expenseHead.LhsHead = oEmptyFk;
        sFieldName = 'LhsHead';
        break;
         case 'SelectCommonBankName':
        oGbThis.oDataEntity.expenseHead.BankName = oEmptyFk;
        sFieldName = 'BankName';
        break;
        //
        case 'SelectTrip':
        oGbThis.oDataEntity.expenseHead.TripHead = oEmptyFk;
        sFieldName = 'TripHead';
        break;
        case 'SelectChargehead':
          oGbThis.oDataEntity.expenseHead.ChargeHead = oEmptyFk;
          sFieldName = 'ChargeHead';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "expenselist";
    oGbThis.oRouter.navigate([sRoutePath], {queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }  

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      
        case 'BILL_RECEIPT_TYPES':
        case 'PAYMENT_MODE':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code?.toString() === oGbThis.oDataEntity.expenseHead?.PaymentMode?.Code?.toString()
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.expenseHead.PaymentMode.Text = BILL_RECEIPT_TYPES.Text;
        }
        else {
          oGbThis.oDataEntity.expenseHead.PaymentMode.Text = '';
        }

        if (!oGbThis.isBankPaymentMode()) {
          oGbThis.oDataEntity.expenseHead.BankName = { Code: '-1', Text: '' };
          oGbThis.oDataEntity.expenseHead.TransactionId = '';
          oGbThis.oDataEntity.expenseHead.TransactionDate = '';
        }
        console.log('payment mode', oGbThis.oDataEntity.expenseHead?.PaymentMode.Code, oGbThis.oDataEntity.expenseHead.PaymentMode.Text);
        break;
    }
  }

  getPaymentModeText(): string {
    oGbThis.ensureExpenseHeadObjects();
    const sPaymentModeCode = oGbThis.oDataEntity.expenseHead?.PaymentMode?.Code;
    const oSelectedPaymentMode = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).find(
      (option) => option.Code?.toString() === sPaymentModeCode?.toString()
    );

    return (oSelectedPaymentMode?.Text || oGbThis.oDataEntity.expenseHead?.PaymentMode?.Text || '').toString().trim().toUpperCase();
  }

  isCashPaymentMode(): boolean {
    return oGbThis.getPaymentModeText() === 'CASH';
  }

  isCreditPaymentMode(): boolean {
    return oGbThis.getPaymentModeText() === 'CREDIT';
  }

  isBankPaymentMode(): boolean {
    const sPaymentModeText = oGbThis.getPaymentModeText();
    return !!sPaymentModeText && !oGbThis.isCashPaymentMode() && !oGbThis.isCreditPaymentMode();
  }



validateForm(): string | null {
  const expenseHead = oGbThis.oDataEntity?.expenseHead;

  if (!expenseHead) {
      return 'Vehicle'; // or the first required field
  }

  const requiredFields = [
      { textValue: expenseHead?.Vehicle?.Text, codeValue: expenseHead?.Vehicle?.Code, name: 'Vehicle' },
      { textValue: expenseHead?.LhsHead?.Text, codeValue: expenseHead?.LhsHead?.Code, name: 'DOC' },
      { textValue: expenseHead?.TripHead?.Text, codeValue: expenseHead?.TripHead?.Code, name: 'Trip' },
      { textValue: expenseHead?.ChargeHead?.Text, codeValue: expenseHead?.ChargeHead?.Code, name: 'ChargeHead' },
  ];

  // Check required fields
  for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      // Check for empty or invalid text fields
      if (!textValue || textValue.trim() === '' || textValue.trim() === 'Please select') {
          return name; // First invalid text field
      }

      // Check for invalid code fields
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
          return name; // First invalid code field
      }
  }

  // ✅ Validate Amount
  const amount = expenseHead?.Amount;
  if (amount === null || amount === undefined || isNaN(amount) || Number(amount) <= 0) {
      return 'Amount'; // First invalid numeric field
  }

  // ✅ Validate PaymentMode
  const paymentMode = expenseHead?.PaymentMode;
  if (!paymentMode?.Text || paymentMode?.Text.trim() === '' || paymentMode?.Text === 'Please select' ||
      paymentMode?.Code === null || paymentMode?.Code === undefined || paymentMode?.Code === -1 || paymentMode?.Code === 0) {
      return 'PaymentMode'; // First invalid PaymentMode field
  }

  if (oGbThis.isBankPaymentMode()) {
    const bankName = expenseHead?.BankName;
    if (!bankName?.Text || bankName.Text.trim() === '' || bankName.Text.trim() === 'Please select' ||
        bankName?.Code === null || bankName?.Code === undefined || bankName?.Code === -1 || bankName?.Code === 0 || bankName?.Code === '-1') {
        return 'Bank Name';
    }

    if (!expenseHead?.TransactionId || expenseHead.TransactionId.toString().trim() === '') {
        return 'Transaction Id/Cheque';
    }

    if (!expenseHead?.TransactionDate) {
        return 'Transaction Date';
    }
  }

  return null; // All fields are valid
}

  validateDate(): string {
    const messages: string[] = [];
    const createdDateStr = oGbThis.oDataEntity.expenseHead?.CreatedDate;
    const transactionDateStr = oGbThis.oDataEntity.expenseHead?.TransactionDate;
    const lValidateTransactionDate = oGbThis.isBankPaymentMode();
  
    const today = oGbThis.getDateOnly(new Date());
    const fyStart = new Date(
      today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1,
      3,
      1
    );
  
    // ✅ Validate Created Date
    if (!createdDateStr) {
      messages.push('Created Date is required');
    } else {
      const createdDate = oGbThis.getDateOnly(createdDateStr);
      if (createdDate > today) messages.push('Created Date is in the future');
      if (createdDate < fyStart) messages.push('Created Date is not within current financial year');
    }
  
    // ✅ Validate Transaction Date
    if (lValidateTransactionDate) {
      if (!transactionDateStr) {
        messages.push('Transaction Date is required');
      } else {
        const transactionDate = oGbThis.getDateOnly(transactionDateStr);
        if (transactionDate > today) messages.push('Transaction Date is in the future');
        if (transactionDate < fyStart) messages.push('Transaction Date is not within current financial year');
      }
    }
  
    return messages.length ? `Valid or required fields (${messages.join(', ')})` : '';
  }

  getDateOnly(oDateValue: any): Date {
    const oDate = new Date(oDateValue);
    return new Date(oDate.getFullYear(), oDate.getMonth(), oDate.getDate());
  }
  
}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {

    if (page === 'head') {
      oGbThis.sUxMsg = sMsgType;
      oGbThis.sUxMsg = sMsg;
    } else {
      oGbThis.sUxMsg = sMsgType;
      oGbThis.sUxMsg = sMsg;
    } 
   
  }
};
