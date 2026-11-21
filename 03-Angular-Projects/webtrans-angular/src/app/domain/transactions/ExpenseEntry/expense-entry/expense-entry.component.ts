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
  @Output() close = new EventEmitter<boolean>();
  @Output() expensesSaved = new EventEmitter<any[]>();
  @Output() expenseRowsLoaded = new EventEmitter<any[]>();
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

  @ViewChildren('Vehicle,LhsHead,DocNo,TripHead', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;   // # in label
 

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  entryLoadError: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  expenseChargeRows: any[] = [];
  savedExpenseRows: any[] = [];
  expenseDocumentType: string = 'LHS';
  activeBankExpenseRow: any = null;
  
 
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
onChargeBankChange(row: any, sSelectedCode: string | number = row?.BankName?.Code): void {
  const aBankList = oGbThis.oAppDataLists.BANK_NAME || [];

  const oSelectedBank = aBankList.find(
    (bank: any) =>
      String(bank.Code).trim() === String(sSelectedCode ?? '').trim()
  );

  row.BankName = oSelectedBank
    ? {
        Code: oSelectedBank.Code,
        Text: oSelectedBank.Text
      }
    : {
        Code: String(sSelectedCode ?? '-1'),
        Text: row.BankName?.Text || ''
      };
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
      "AppListRefNames": "PAYMENT_MODE,BILL_RECEIPT_TYPES,BANK_NAME,DOCUMENT_TYPE",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", oGbThis.sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_Expense', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      if (oApiResponse?.Result < 0 || !oApiResponse?.DataOutPackets?.DataEntity) {
        oGbThis.entryLoadError = oApiResponse?.ErrorMsg || 'Unable to load expense entry data.';
        oGbThis.lPageDataLoaded = Promise.resolve(false);
        return;
      }

      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.expenseChargeRows = (
  oGbThis.oDataEntity.ExpenseBatchRows || []
).map((row: any) => {

  const paymentMode = row.PaymentMode || { Code: '-1', Text: '' };
  const bankName = row.BankName || { Code: '-1', Text: '' };

  return {
    ...row,

    PaymentMode: {
      Code: paymentMode.Code ?? '-1',
      Text: paymentMode.Text ?? ''
    },

    BankName: {
      Code: bankName.Code ?? '-1',
      Text: bankName.Text ?? ''
    },

    TransactionId: row.TransactionId || '',

    TransactionDate: row.TransactionDate
      ? row.TransactionDate.split('T')[0]
      : '',

    Description: row.Description || '',
    Remark: row.Remark || ''
  };
});
      if (oGbThis.isModal) {
        const aPersistedExpenseRows = oGbThis.expenseChargeRows.filter(
          (row: any) => Number(row?.RowId) > 0,
        );
        if (aPersistedExpenseRows.length) {
          oGbThis.expenseRowsLoaded.emit(aPersistedExpenseRows);
        }
      }
      oGbThis.applyModalDefaults();
      oGbThis.initializeExpenseDocumentSelection();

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
      if (!oGbThis.isModal) {
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
      }
    });
  }

  private ensureExpenseHeadObjects(): void {
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oDataEntity.expenseHead = oGbThis.oDataEntity.expenseHead || {};

    [
      'Vehicle',
      'LhsHead',
      'DocType',
      'DocNo',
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

  private normalizeExpenseDocumentType(value: any): string {
    const documentType = String(value?.Text ?? value ?? '').trim().toUpperCase();
    return documentType === 'TS' || documentType === 'DRS' ? 'TS' : 'LHS';
  }

  private findExpenseDocumentTypeReference(documentType: string): any {
    const normalizedType = oGbThis.normalizeExpenseDocumentType(documentType);
    return (oGbThis.oAppDataLists.DOCUMENT_TYPE || []).find((option: any) =>
      oGbThis.normalizeExpenseDocumentType(option) === normalizedType
    ) || { Code: '-1', Text: normalizedType === 'TS' ? 'DRS' : 'LHS' };
  }

  private initializeExpenseDocumentSelection(): void {
    oGbThis.ensureExpenseHeadObjects();
    const head = oGbThis.oDataEntity.expenseHead;
    const hasGenericDocument = Number(head.DocNo?.Code || -1) > 0;
    oGbThis.expenseDocumentType = hasGenericDocument
      ? oGbThis.normalizeExpenseDocumentType(head.DocType)
      : 'LHS';

    if (!hasGenericDocument && Number(head.LhsHead?.Code || -1) > 0) {
      head.DocNo = { Code: head.LhsHead.Code, Text: head.LhsHead.Text };
      head.DocType = oGbThis.findExpenseDocumentTypeReference('LHS');
    }
  }

  onExpenseDocumentTypeChange(): void {
    oGbThis.ensureExpenseHeadObjects();
    oGbThis.oDataEntity.expenseHead.DocType = oGbThis.findExpenseDocumentTypeReference(oGbThis.expenseDocumentType);
    oGbThis.oDataEntity.expenseHead.DocNo = { Code: '-1', Text: '' };
    oGbThis.oDataEntity.expenseHead.LhsHead = { Code: '-1', Text: '' };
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

    const invaliddate = oGbThis.validateDate();
    if (invaliddate) {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invaliddate}. `, oGbThis);
      return;
    }

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }

    const aRowsToSave = oGbThis.expenseChargeRows
      .filter((oRow: any) => Number(oRow.Amount || 0) > 0)
      .map((oRow: any) => oGbThis.buildExpenseEntityForSave(oRow));

    oGbThis.savedExpenseRows = [];
    oGbThis.isSubmitting = true;
    oGbThis.saveExpenseRowsSequentially(aRowsToSave, 0, []);
  }
private buildExpenseEntityForSave(oChargeRow: any): any {

  const oCommon = oGbThis.oDataEntity.expenseHead;

  // Preserve existing RowId and DataState from the original row.
  const oHead = JSON.parse(JSON.stringify(oChargeRow));

  const aCommonFields = [
    'Vehicle',
    'LhsHead',
    'DocType',
    'DocNo',
    'TripHead',
    'CreatedDate',
    'ApprovalStatus',
    'OpsStatus',
    'CreateBranch',
    'Dept',
    'BusAccount',
    'FinancialYear'
  ];

  aCommonFields.forEach((field: string) => {
    oHead[field] = JSON.parse(
      JSON.stringify(oCommon[field] ?? null)
    );
  });

  oHead.ChargeHead = {
    Code: oChargeRow.ChargeHead?.Code ?? '-1',
    Text: oChargeRow.ChargeHead?.Text ?? ''
  };
  oHead.Amount = Number(oChargeRow.Amount);

  // Save the selected Payment Mode for this row.
  const sPaymentModeCode = String(oChargeRow.PaymentMode?.Code ?? '').trim();
  const selectedPayment = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || [])
    .find((x: any) =>
      String(x.Code).trim() === sPaymentModeCode
    );

  oHead.PaymentMode = selectedPayment
    ? { Code: selectedPayment.Code, Text: selectedPayment.Text }
    : {
        Code: sPaymentModeCode || '-1',
        Text: oChargeRow.PaymentMode?.Text || ''
      };

  // Save the selected Bank Name for this row.
  const sBankLedgerCode = String(oChargeRow.BankName?.Code ?? '').trim();
  const selectedBank = (oGbThis.oAppDataLists.BANK_NAME || [])
    .find((x: any) =>
      String(x.Code).trim() === sBankLedgerCode
    );

  oHead.BankName = selectedBank
    ? { Code: selectedBank.Code, Text: selectedBank.Text }
    : {
        Code: sBankLedgerCode || '-1',
        Text: oChargeRow.BankName?.Text || ''
      };

  oHead.TransactionId = oChargeRow.TransactionId || '';
  oHead.TransactionDate = oChargeRow.TransactionDate || null;

  const lIsCreate = Number(oHead.RowId || -1) <= 0;

  if (lIsCreate) {

    oHead.CreatedIP = oGbThis.oLocalIP;

    oHead.OpsStatus = { Code: 999539028, Text: 'Open' };
    oHead.ApprovalStatus = { Code: 999539024, Text: 'Initiated' };

    oHead.CreatedBy = JSON.parse(
      JSON.stringify(oGbThis.oLogisticSessionData.LoginUser)
    );

    oHead.CreateBranch = JSON.parse(
      JSON.stringify(oGbThis.oLogisticSessionData.LoginBranch)
    );

    oHead.Dept = JSON.parse(
      JSON.stringify(oGbThis.oLogisticSessionData.LoginDept)
    );

  } else {

    oHead.UpdatedIP = oGbThis.oLocalIP;

    oHead.ModifiedBy = JSON.parse(
      JSON.stringify(oGbThis.oLogisticSessionData.LoginUser)
    );
  }

  console.log('Expense row save payload:', oHead);

  return {
    expenseHead: oHead,
    PostTripExpenseOnSave: !oGbThis.isModal
  };
}
  private buildExpenseEntityForSave1(oChargeRow: any): any {
    const oCommon = oGbThis.oDataEntity.expenseHead;
    const oHead = JSON.parse(JSON.stringify(oChargeRow));
    const aCommonFields = [
      'Vehicle', 'LhsHead', 'DocType', 'DocNo', 'TripHead', 'CreatedDate', 'ApprovalStatus',
      'OpsStatus', 'CreateBranch', 'Dept', 'BusAccount', 'FinancialYear'
    ];

    aCommonFields.forEach((sField: string) => {
      oHead[sField] = JSON.parse(JSON.stringify(oCommon[sField] ?? null));
    });

    // These fields are specific to this charge-head row; never copy them from the document header.
    oHead.PaymentMode = JSON.parse(JSON.stringify(oChargeRow.PaymentMode || { Code: '-1', Text: '' }));
    oHead.BankName = JSON.parse(JSON.stringify(oChargeRow.BankName || { Code: '-1', Text: '' }));
    oHead.TransactionId = oChargeRow.TransactionId || '';
    oHead.TransactionDate = oChargeRow.TransactionDate || null;

    const lIsCreate = Number(oHead.RowId || -1) <= 0;
    if (lIsCreate) {
      oHead.CreatedIP = oGbThis.oLocalIP;
      oHead.OpsStatus = { Code: 999539028, Text: 'Open' };
      oHead.ApprovalStatus = { Code: 999539024, Text: 'Initiated' };
      oHead.CreatedBy = JSON.parse(JSON.stringify(oGbThis.oLogisticSessionData.LoginUser));
      oHead.CreateBranch = JSON.parse(JSON.stringify(oGbThis.oLogisticSessionData.LoginBranch));
      oHead.Dept = JSON.parse(JSON.stringify(oGbThis.oLogisticSessionData.LoginDept));
    } else {
      oHead.UpdatedIP = oGbThis.oLocalIP;
      oHead.ModifiedBy = JSON.parse(JSON.stringify(oGbThis.oLogisticSessionData.LoginUser));
    }

    return {
      expenseHead: oHead,
      PostTripExpenseOnSave: !oGbThis.isModal
    };
  }

  private saveExpenseRowsSequentially(aEntities: any[], nIndex: number, aSavedIds: string[]): void {
    if (nIndex >= aEntities.length) {
      oGbThis.isSubmitting = false;
      const sMessage = `${aSavedIds.length} expense charge${aSavedIds.length === 1 ? '' : 's'} saved successfully.`;
      oGbThis.expensesSaved.emit(oGbThis.savedExpenseRows);
      oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', sMessage, ['ok'])
        .afterClosed().subscribe(() => {
          if (oGbThis.isModal) {
            oGbThis.close.emit(true);
          } else {
            oGbThis.oRouter.navigate(['/expenselist'], {
              queryParams: { LegacySessionId: sGbLegacySessionId },
              queryParamsHandling: null
            });
          }
        });
      return;
    }

    const oDataInPackets = { DataEntity: JSON.stringify(aEntities[nIndex]) };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'saveEntityGraph', oDataInPackets, true, (oApiResponse: any) => {
      if (!oApiResponse || oApiResponse.Result < 0) {
        oGbThis.isSubmitting = false;
        if (oGbThis.savedExpenseRows.length) {
          oGbThis.expensesSaved.emit(oGbThis.savedExpenseRows);
        }
        const sPrefix = aSavedIds.length ? `${aSavedIds.length} charge(s) saved before the error. ` : '';
        oGbThis.oUxMsgService.showUxMessage(
          MsgType.Error,
          sPrefix + (oApiResponse?.ErrorMsg || 'Unable to save the expense charge.'),
          oGbThis
        );
        return;
      }

      const sSavedEntity = oApiResponse.DataOutPackets?.['DataEntity'];
      let oSavedEntity: any;
      try {
        oSavedEntity = sSavedEntity ? JSON.parse(sSavedEntity) : null;
      } catch {
        oGbThis.isSubmitting = false;
        if (oGbThis.savedExpenseRows.length) {
          oGbThis.expensesSaved.emit(oGbThis.savedExpenseRows);
        }
        oGbThis.oUxMsgService.showUxMessage(
          MsgType.Error,
          'The expense was saved, but the updated row could not be read back. Refresh the Trip Closing page before continuing.',
          oGbThis
        );
        return;
      }

      if (!oSavedEntity?.expenseHead) {
        oGbThis.isSubmitting = false;
        if (oGbThis.savedExpenseRows.length) {
          oGbThis.expensesSaved.emit(oGbThis.savedExpenseRows);
        }
        oGbThis.oUxMsgService.showUxMessage(
          MsgType.Error,
          'The expense was saved, but the server did not return the updated row. Refresh the Trip Closing page before continuing.',
          oGbThis
        );
        return;
      }

      oGbThis.savedExpenseRows.push(oSavedEntity.expenseHead);
      aSavedIds.push(oApiResponse.DataOutPackets?.['DocRowId'] || '');
      oGbThis.saveExpenseRowsSequentially(aEntities, nIndex + 1, aSavedIds);
    });
  }

  getEnteredChargeCount(): number {
    return (oGbThis.expenseChargeRows || []).filter(
      (oRow: any) => Number(oRow.Amount || 0) > 0
    ).length;
  }

  getBatchTotal(): number {
    return (oGbThis.expenseChargeRows || []).reduce(
      (nTotal: number, oRow: any) => nTotal + Number(oRow.Amount || 0), 0
    );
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
      case 'SelectDocumentTypeAdvance':
        oSearchDataSpec.CustomSearchParms['DocType'] =
          oGbThis.expenseDocumentType === 'TS' ? 'DRS' : 'LHS';
        oSearchDataSpec.CustomSearchParms['VehicleId'] = String(oGbThis.vehicleId || oGbThis.oDataEntity.expenseHead.Vehicle.Code || '-1');
        oSearchDataSpec.CustomSearchParms['TripId'] = String(oGbThis.tripid ?? oGbThis.oDataEntity.expenseHead.TripHead.Code ?? '-1');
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
              oGbThis.oDataEntity.expenseHead.DocNo = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
              oGbThis.oDataEntity.expenseHead.DocType = oGbThis.findExpenseDocumentTypeReference('LHS');
              sComboTargetId = 'LhsHead';
              break;//SelectCommonBankName
            case 'SelectDocumentTypeAdvance':
              const selectedDocument = aSelectedRecords[0];
              const selectedType = oGbThis.normalizeExpenseDocumentType(selectedDocument.DocType || oGbThis.expenseDocumentType);
              const selectedNumber = selectedDocument.DocNo || selectedDocument.Text || '';
              oGbThis.expenseDocumentType = selectedType;
              oGbThis.oDataEntity.expenseHead.DocType = oGbThis.findExpenseDocumentTypeReference(selectedType);
              oGbThis.oDataEntity.expenseHead.DocNo = { Code: selectedDocument.Code, Text: selectedNumber };
              oGbThis.oDataEntity.expenseHead.LhsHead = selectedType === 'LHS'
                ? { Code: selectedDocument.Code, Text: selectedNumber }
                : { Code: '-1', Text: '' };
              sComboTargetId = 'DocNo';
              break;

      case 'SelectCommonBankName':
        if (oGbThis.activeBankExpenseRow && aSelectedRecords[0]) {
          oGbThis.activeBankExpenseRow.BankName = {
            Code: aSelectedRecords[0].Code,
            Text: aSelectedRecords[0].Text
          };
        }
        sComboTargetId = oGbThis.activeBankExpenseRow?.BankNameControlId || 'BankName';
        break;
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
        oGbThis.oDataEntity.expenseHead.DocNo = oEmptyFk;
        sFieldName = 'LhsHead';
        break;
      case 'SelectDocumentTypeAdvance':
        oGbThis.oDataEntity.expenseHead.DocNo = oEmptyFk;
        oGbThis.oDataEntity.expenseHead.LhsHead = oEmptyFk;
        sFieldName = 'DocNo';
        break;
      case 'SelectCommonBankName':
        if (oGbThis.activeBankExpenseRow) {
          oGbThis.activeBankExpenseRow.BankName = { Code: '-1', Text: '' };
        }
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

  // The selected bank combo always belongs to the charge row that opened it.
  setActiveBankExpenseRow(row: any): void {
    oGbThis.activeBankExpenseRow = row;
  }

  getChargePaymentModeText(row: any): string {
    const selected = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).find(
      (option: any) => String(option.Code).trim() === String(row?.PaymentMode?.Code).trim()
    );
    return [selected?.Text, selected?.RefText, row?.PaymentMode?.Text]
      .filter((value: any) => value !== null && value !== undefined)
      .join(' ')
      .trim()
      .toUpperCase();
  }

  isChargeBankPaymentMode(row: any): boolean {
    const aModeTokens = oGbThis.getChargePaymentModeText(row)
      .split(/[^A-Z0-9]+/)
      .filter((token: string) => token.length > 0);

    return aModeTokens.some((token: string) =>
      ['CHEQUE', 'CHECK', 'NEFT', 'RTGS'].includes(token)
    );
  }

  onChargePaymentModeChange(row: any): void {
    const selected = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).find(
      (option: any) =>
        String(option.Code).trim() === String(row?.PaymentMode?.Code).trim()
    );
    row.PaymentMode = selected
      ? { Code: selected.Code, Text: selected.Text }
      : { Code: '-1', Text: '' };

    if (!oGbThis.isChargeBankPaymentMode(row)) {
      row.BankName = { Code: '-1', Text: '' };
      row.TransactionId = '';
      row.TransactionDate = '';
    }
  }

validateForm(): string | null {
    const expenseHead = oGbThis.oDataEntity?.expenseHead;
    if (!expenseHead) return 'Vehicle';

    const requiredFields = [
      { textValue: expenseHead?.Vehicle?.Text, codeValue: expenseHead?.Vehicle?.Code, name: 'Vehicle' },
      {
        textValue: oGbThis.isModal ? expenseHead?.DocNo?.Text : expenseHead?.LhsHead?.Text,
        codeValue: oGbThis.isModal ? expenseHead?.DocNo?.Code : expenseHead?.LhsHead?.Code,
        name: 'DOC'
      },
      { textValue: expenseHead?.TripHead?.Text, codeValue: expenseHead?.TripHead?.Code, name: 'Trip' }
    ];

    for (const field of requiredFields) {
      if (!field.textValue || field.textValue.trim() === '' || field.textValue.trim() === 'Please select' ||
          field.codeValue === null || field.codeValue === undefined || Number(field.codeValue) <= 0) {
        return field.name;
      }
    }

    const aPositiveRows = (oGbThis.expenseChargeRows || []).filter(
      (row: any) => Number(row.Amount || 0) > 0
    );
    if (!aPositiveRows.length) return 'at least one charge amount greater than zero';

  for (const row of aPositiveRows) {

  const chargeName = row.ChargeHead?.Text || 'Charge Head';

  const sPaymentModeCode = String(row.PaymentMode?.Code ?? '').trim();
  const lPaymentModeExists = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || [])
    .some((option: any) => String(option.Code).trim() === sPaymentModeCode);
  if (!sPaymentModeCode || Number(sPaymentModeCode) <= 0 || !lPaymentModeExists) {
    return `Payment Mode for ${chargeName}`;
  }

  if (oGbThis.isChargeBankPaymentMode(row)) {
    const sBankLedgerCode = String(row.BankName?.Code ?? '').trim();
    const lBankLedgerExists = (oGbThis.oAppDataLists.BANK_NAME || [])
      .some((bank: any) => String(bank.Code).trim() === sBankLedgerCode);
    if (!sBankLedgerCode || Number(sBankLedgerCode) <= 0 || !lBankLedgerExists) {
      return `Bank / Ledger for ${chargeName}`;
    }

    if (!row.TransactionId?.trim()) {
      return `Transaction ID/Cheque for ${chargeName}`;
    }

    if (!row.TransactionDate) {
      return `Transaction Date for ${chargeName}`;
    }
  }
}
    return null;
  }

  validateDate(): string {
    const messages: string[] = [];
    const createdDateStr = oGbThis.oDataEntity.expenseHead?.CreatedDate;
    const today = oGbThis.getDateOnly(new Date());
    const fyStart = new Date(
      today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1
    );

    if (!createdDateStr) {
      messages.push('Created Date is required');
    } else {
      const createdDate = oGbThis.getDateOnly(createdDateStr);
      if (createdDate > today) messages.push('Created Date is in the future');
      if (createdDate < fyStart) messages.push('Created Date is not within current financial year');
    }

    const aPositiveRows = (oGbThis.expenseChargeRows || []).filter(
      (row: any) => Number(row.Amount || 0) > 0 && oGbThis.isChargeBankPaymentMode(row)
    );
    for (const row of aPositiveRows) {
      const chargeName = row.ChargeHead?.Text || 'Charge Head';
      if (!row.TransactionDate) continue; // Required-field validation is handled in validateForm().
      const transactionDate = oGbThis.getDateOnly(row.TransactionDate);
      if (transactionDate > today) messages.push(`Transaction Date for ${chargeName} is in the future`);
      if (transactionDate < fyStart) messages.push(`Transaction Date for ${chargeName} is not within current financial year`);
    }

    return messages.length ? messages.join(', ') : '';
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
