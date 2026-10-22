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
import { ChangeDetectorRef } from '@angular/core';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_BATTERY';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-battery-entry',
  templateUrl: './battery-entry.component.html',
  styleUrls: ['./battery-entry.component.css']
})
export class BatteryEntryComponent implements OnInit {
  @ViewChildren('Vendor,WarehouseLocation,BatteryDetailsItem,BatteryLedger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  // oDataEntity: any = { purchaseOrderDetails: [] };

  sDebugInfo: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  lPageDataLoadCompleted: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  oDataEntity: any = { batteryDetail: [] };
  DetailEmptyRecord: any = {};
  oBatteryDetailEmptyRecord: any = {};
  sBatteryDetailEmptyRecord: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sApiCallContext: string = "";
  sApiOutput: string = 'API JSON output text';
  sEnableDisableTest: string = null;
  sUxMsgMode_detail: string = '';
  sUxMsgMode_head: string = '';
  sUxMsgDetail: string = '';
  sUxMsgHead: string = '';
  obatteryDetailList: any[] = [];
  RoundingAmount: any = {};
  private previousIsFinal: number = 0;

  isEditMode = false;

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
    oGbThis.getTotalAmount();
  }

  ///combo//
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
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
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.batteryHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectSupplierForBattery':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.batteryHead.Supplier.Code;
        break;
      // case 'SelectItemForBattery':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oBatteryDetailEmptyRecord.StockDetailsItem.Code;
      //   break;
      case 'SelectBranchForBattery':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oBatteryDetailEmptyRecord.StockDetailsItem.Code;
        break;

      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        break;

    }
    return oSearchDataSpec;
  }
  onAddAndClearItem() {
    oGbThis.onClickAddItems();
    oGbThis.ClearList();
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {


      case 'SelectSupplierForBattery':
        oGbThis.oDataEntity.batteryHead.Vendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.batteryHead.Vendor.Text = aSelectedRecords[0].Text;
        // oGbThis.oDataEntity.batteryHead.SupplierState.Code = aSelectedRecords[0].StateId;  
        sComboTargetId = 'Vendor';
        break;

      // case 'SelectItemForBattery':

      //   oGbThis.oBatteryDetailEmptyRecord.BatteryDetailsItem.Code = aSelectedRecords[0].Code;
      //   oGbThis.oBatteryDetailEmptyRecord.BatteryDetailsItem.Text = aSelectedRecords[0].Text;
      //   oGbThis.oBatteryDetailEmptyRecord.Model = aSelectedRecords[0].model;
      //   oGbThis.oBatteryDetailEmptyRecord.BrandName = aSelectedRecords[0].brand;

      //   sComboTargetId = 'BatteryDetailsItem';
      //   break;

      case 'SelectBranchForBattery':
        oGbThis.oDataEntity.batteryHead.WarehouseLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.batteryHead.WarehouseLocation.Text = aSelectedRecords[0].Text;

        sComboTargetId = 'WarehouseLocation';
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.batteryHead.BatteryLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.batteryHead.BatteryLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BatteryLedger';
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

      case 'SelectSupplierForBattery':
        oGbThis.oDataEntity.batteryHead.Vendor = oEmptyFk;
        //oGbThis.oDataEntity.batteryHead.SupplierState = oEmptyFk;
        sFieldName = 'Vendor';
        break;

      case 'SelectBranchForBattery':
        oGbThis.oDataEntity.batteryHead.WarehouseLocation = oEmptyFk;
        sFieldName = 'WarehouseLocation';
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.batteryHead.BatteryLedger = oEmptyFk;
        sFieldName = 'BatteryLedger';
        break;

      // case 'SelectItemForBattery':
      //   oGbThis.oBatteryDetailEmptyRecord.BatteryDetailsItem = oEmptyFk;
      //   oGbThis.oBatteryDetailEmptyRecord.Model = null;
      //   oGbThis.oBatteryDetailEmptyRecord.BrandName = null;

      //   sFieldName = 'BatteryDetailsItem';
      //   break;


    }

    // Auto-clear combo display values
    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.batteryHead, 'PoNumber,Supplier,Suppliercontactperson,State,TDSNature', 'PoNumber,Supplier,Suppliercontactperson,State,TDSNature');
    // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oBatteryDetailEmptyRecord, 'BatteryDetailsItem,StockUnitDetails,CostCenter', 'BatteryDetailsItem,StockUnitDetails,CostCenter');

    return oPageFkFieldsKeys;
  }


  processIndentEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;

    //   const isPoSelected = !!oGbThis.oDataEntity?.batteryHead?.PoNumber?.Text;

    switch (sControlId) {

      //     case 'AddItemButton':
      //       // Disable AddItemButton if PO Number is selected
      //       lRetValue = isPoSelected;
      //       break;

      //     case 'Supplier':
      //       // Disable Supplier field if PO Number is selected
      //       lRetValue = isPoSelected;
      //       break;

      //     case 'ShipFromAddress':
      //       // Disable Supplier field if PO Number is selected
      //       lRetValue = isPoSelected;
      //       break;


      //     case 'delete':
      //       // Disable delete button if PO Number is selected
      //       lRetValue = isPoSelected;
      //       break;

      //     case 'edit':
      //       // Disable edit button if PO Number is selected
      //       lRetValue = isPoSelected;
      //       break;

      default:
        lRetValue = false; // Default to enabled
        break;
    }

    return lRetValue;
  }


  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.batteryHead);
  }

  onClickBackToBatteryViewList(oEvent: any) {
    let sRoutePath: string = "batterylist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  // onApplistDropchange(dp: string) {
  //   switch (dp) {
  //     case 'TYRE_STATUS':
  //     // const TYRE_STATUS = oGbThis.oAppDataLists.TYRE_STATUS.find(
  //     //   (option) => option.Code === oGbThis.oDataEntity.batteryHead.Status.Code
  //     // );
  //     // if (TYRE_STATUS) {
  //     //   oGbThis.oDataEntity.batteryHead.Status.Text = TYRE_STATUS.Text;
  //     // }
  //     // break;
  //     default:
  //   }
  // }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.batteryDetail);
    //oGbThis.calculateTDSAmount();
    oGbThis.updateTotalQuantity();
    oGbThis.getTotalAmount();

  }




  onClickGoToBatteryEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "batteryentry";
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    });
  }
  getEntryPageData(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "TYRE_STATUS,BILL_RECEIPT_TYPES,ITEM_Unit,CURRENCY",
      "EntityRowId": sGbEntityRowId
    };
    //oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_BATTERY', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["BatteryDataEntity"]);
      console.log("oDataEntity", oGbThis.oDataEntity);
      oGbThis.oBatteryDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["BatteryDetailEmptyRecord"]);
      oGbThis.sBatteryDetailEmptyRecord = oApiResponse.DataOutPackets["BatteryDetailEmptyRecord"];
      console.log("oDetailEmptyRecord", oGbThis.oBatteryDetailEmptyRecord);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');
      const HH = String(now.getHours()).padStart(2, '0');
      const MM = String(now.getMinutes()).padStart(2, '0');

      // If EffectiveDate is empty, set current date-time in proper datetime-local format
      if (!oGbThis.oDataEntity.batteryHead.TransactionDate) {
        oGbThis.oDataEntity.batteryHead.TransactionDate =
          `${yyyy}-${mm}-${dd}T${HH}:${MM}`;
      } else {
        // convert API format "2025-11-20T00:00:00" → "2025-11-20T00:00"
        const dt = oGbThis.oDataEntity.batteryHead.TransactionDate;
        oGbThis.oDataEntity.batteryHead.TransactionDate =
          dt.substring(0, 16); // yyyy-MM-ddTHH:mm
      }

      if (!oGbThis.oDataEntity.batteryHead.InvoiceDate) {
        oGbThis.oDataEntity.batteryHead.InvoiceDate =
          `${yyyy}-${mm}-${dd}T${HH}:${MM}`;
      } else {
        const dt = oGbThis.oDataEntity.batteryHead.InvoiceDate;
        oGbThis.oDataEntity.batteryHead.InvoiceDate =
          dt.substring(0, 16); // yyyy-MM-ddTHH:mm
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {

        // const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.batteryHead.CreateDate);
        // oGbThis.oDataEntity.batteryHead.CreateDate = fullDateTime.split('T')[0];

        const CreateDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.batteryHead.CreateDate);
        oGbThis.oDataEntity.batteryHead.CreateDate = CreateDateTime.substring(0, 16);

        // lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.batteryHead);

        // oGbThis.oDataEntity.batteryHead.CreateDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.batteryHead.CreatedDate);
        oGbThis.oDataEntity.batteryHead.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.batteryHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.batteryHead.CreatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.batteryHead.FinYr = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.batteryHead.Account = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.batteryHead.Department = oGbThis.oLogisticSessionData.LoginDept.Code;

        const defaultOption = oGbThis.oAppDataLists.TYRE_STATUS.find(option => option.Text === 'New');
        if (defaultOption) {
          //oGbThis.oDataEntity.batteryHead.Status.Code = defaultOption.Code;
          oGbThis.oBatteryDetailEmptyRecord.Status.Code = defaultOption.Code;
          //oGbThis.oBatteryDetailEmptyRecord.Status.Text = defaultOption.Text

          oGbThis.onApplistDropchange('TYRE_STATUS');
        }

        // Set default quantity = 1 if not already set
        if (!oGbThis.oBatteryDetailEmptyRecord.Quantity) {
          oGbThis.oBatteryDetailEmptyRecord.Quantity = 1;
        }
      }
      else {
        // const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.batteryHead.CreateDate);
        // oGbThis.oDataEntity.batteryHead.CreateDate = fullDateTime.split('T')[0];

        const CreateDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.batteryHead.CreateDate);
        oGbThis.oDataEntity.batteryHead.CreateDate = CreateDateTime.substring(0, 16);

        oGbThis.oDataEntity.batteryHead.ModifyDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.batteryHead.CreatedDate);
        oGbThis.oDataEntity.batteryHead.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.batteryHead.UpdatedIp = oGbThis.oLocalIP;
        oGbThis.oDataEntity.batteryHead.UpdatedByBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }
  get isCashMode(): boolean {
    return((oGbThis.oDataEntity.batteryHead?.PaymentMode?.Text || '').toLowerCase() === 'cash');
  }


  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'TYRE_STATUS':
        const TYRE_STATUS = oGbThis.oAppDataLists.TYRE_STATUS.find(
          (option) => option.Code === oGbThis.oBatteryDetailEmptyRecord.Status.Code
        );
        if (TYRE_STATUS) {
          oGbThis.oBatteryDetailEmptyRecord.Status.Text = TYRE_STATUS.Text;
        }
        break;

      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.batteryHead.PaymentMode.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.batteryHead.PaymentMode.Text = BILL_RECEIPT_TYPES.Text;
        }

        console.log(
          'BILL_RECEIPT_TYPES',
          oGbThis.oDataEntity.batteryHead.PaymentMode.Code,
          oGbThis.oDataEntity.batteryHead.PaymentMode.Text
        );
        break;

      // case 'CURRENCY':
      //   const currency = oGbThis.oAppDataLists.CURRENCY.find(
      //     option => option.Code === oGbThis.batteryHead.Currency.Code
      //   );
      //   if (currency) {
      //     oGbThis.batteryHead.Currency.Text = currency.Text;
      //   }
      //   console.log(
      //     'Currency',
      //     this.oDataEntity.batteryHead.Currency.Code,
      //     this.oDataEntity.batteryHead.Currency.Text
      //   );

      //   break;
      default:
    }
  }
  handleUploadExportBatteryList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'BatteryUploadList');
  }
  onApproveReject(status: 'Approved' | 'Rejected'): void {
    // store previous value
    this.previousIsFinal = this.oDataEntity.batteryHead.IsFinal ?? 0;

    // mark final ONLY on button click
    this.oDataEntity.batteryHead.IsFinal = 1;

    // call save
    this.SaveEntity(null, status);
  }
  private revertIsFinal(): void {
    this.oDataEntity.batteryHead.IsFinal = this.previousIsFinal;
  }
  isSubmitting: boolean = false;

  SaveEntity(oEvent: any, status?: string): void {

    if (this.isSubmitting) return;
    this.isSubmitting = true;

    let confirmMsg = 'Are you sure you want to Save Entry?';
    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    } else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }

    /* -------- VALIDATION -------- */
    const invalidField = this.validateForm();
    if (invalidField) {
      this.revertIsFinal();               // 🔥 REVERT
      this.isSubmitting = false;

      this.oUxMsgService.showUxMessage(
        MsgType.Error,
        `${invalidField}.`,
        this
      );
      return;
    }

    /* -------- CONFIRM -------- */
    if (!confirm(confirmMsg)) {
      this.revertIsFinal();               // 🔥 REVERT
      this.isSubmitting = false;
      return;
    }

    /* -------- API CALL -------- */
    const oDataInPackets = {
      DataEntity: JSON.stringify(this.oDataEntity)
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveEntityGraph',
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        if (oApiResponse.Result < 0) {
          this.revertIsFinal();           // 🔥 REVERT
          this.isSubmitting = false;

          this.oUxMsgService.showUxMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            this
          );
          return;
        }

        /* -------- SUCCESS -------- */
        const updatedRowId = oApiResponse.DataOutPackets?.DocRowId;
        const statusMsg = oApiResponse.DataOutPackets?.StatusMsg;

        this.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMsg, ['ok'])
          .afterClosed()
          .subscribe(() => {

            const sRoutePath = '/batteryentry';

            if (sGbEntityRowId === '-1') {
              this.oRouter.navigateByUrl('/poc', { skipLocationChange: true })
                .then(() => {
                  this.oRouter.navigate(
                    [sRoutePath],
                    {
                      queryParams: {
                      
                        LegacySessionId: sGbLegacySessionId,
                          EntityRowId: '-1'
                      }
                    }
                  );
                });
            } else {
              sGbEntityRowId = updatedRowId;
              this.oRouter.navigateByUrl('/poc', { skipLocationChange: true })
                .then(() => {
                  this.oRouter.navigate(
                    [sRoutePath],
                    {
                      queryParams: {
                       
                        LegacySessionId: sGbLegacySessionId,
                         EntityRowId: updatedRowId
                      }
                    }
                  );
                });
            }
          });

        this.isSubmitting = false;
      }
    );
  }

  isSubmitting2: boolean = false;
  SaveEntity2(oEvent: any, status: string): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    //oGbThis.isSubmitting = true;
    // oGbThis.oDataEntity.batteryHead.CreatedIp = oGbThis.oLocalIP;
    // oGbThis.oDataEntity.batteryHead.UpdatedIp = oGbThis.oLocalIP;
    let confirmMsg = 'Are you sure you want to Save Entry?';

    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    } else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}`);
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

      return;
    }

    if (confirm(confirmMsg)) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, 'head');
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);

          ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"]);
          //oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          let sRoutePath: string = "/batteryentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
              } else if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
                  }
                  );
                });
              } else {
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null });
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
      });
    } else {
      oGbThis.isSubmitting = false;
    }


  }


  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';

    oGbThis.isEditMode = true;
    const recordToEdit = oGbThis.oDataEntity.batteryDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    console.log("oGbThis.oDataEntity.batteryDetail", oGbThis.oDataEntity.batteryDetail);

    if (recordToEdit) {
      // Make a deep copy to avoid directly editing the original object
      oGbThis.oBatteryDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      //oGbThis.oBatteryDetailEmptyRecord = { ...recordToEdit };

      console.log("oGbThis.oBatteryDetailEmptyRecord", oGbThis.oBatteryDetailEmptyRecord);

      // Populate dropdowns or lookup texts
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oBatteryDetailEmptyRecord, 'BatteryDetailsItem', 'BatteryDetailsItem');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oBatteryDetailEmptyRecord, 'CostCenter', 'CostCenter');


      // Show appropriate user message
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oBatteryDetailEmptyRecord)) {
        sLoadMsg = "Please Enter Details";
      } else {
        sLoadMsg = "Selected record is open, data can be modified";
      }
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);


    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }


  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oBatteryDetailEmptyRecord)) {
      // sLoadMsg = "Please enter part details";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    else {
      //sLoadMsg = "Selected record is open, data can be modified";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oBatteryDetailEmptyRecord = JSON.parse(oGbThis.sBatteryDetailEmptyRecord);

    // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oBatteryDetailEmptyRecord, 'BatteryDetailsItem', 'BatteryDetailsItem');

  }


  onClickAddItems() {

    oGbThis.isEditMode = false;
    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage('error', 'Please select ${invalidField}');
      // oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);

      return;
    }
    const detail = oGbThis.oBatteryDetailEmptyRecord;

    const existingIndex = oGbThis.oDataEntity.batteryDetail.findIndex(
      (record) => record.RowId === detail.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...detail };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.batteryDetail.length + 1;
      oGbThis.oDataEntity.batteryDetail.push(newRecord);
    } else {
      this.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      this.oDataEntity.batteryDetail[existingIndex] = { ...detail };
    }

    //  Reset to empty record
    oGbThis.oBatteryDetailEmptyRecord = JSON.parse(this.sBatteryDetailEmptyRecord);
    oGbThis.oBatteryDetailEmptyRecord.Quantity = 1;
    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oBatteryDetailEmptyRecord, 'BatteryDetailsItem', 'BatteryDetailsItem');


    // Update total quantity after add   
    oGbThis.updateTotalQuantity();
    oGbThis.getTotalAmount();
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oDataEntity.batteryDetail, 'BatteryList');
  }
  processEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    // if (!oGbThis.oDataEntity.IndentHead.IsLrEntryEditable) {
    //   lRetValue = true;
    // } else {
    //   switch (sControlId) {
    //     case 'rfq':
    //       if (oGbThis.savedLrType != 'Adhoc') {
    //         lRetValue = true
    //       }
    //       if (!oGbThis.oDataEntity.IndentHead.LrId) {
    //         lRetValue = true
    //       }
    //       break;
    //     case 'CancelIndent':
    //       if (!oGbThis.oDataEntity.IndentHead.LrId) {
    //         lRetValue = true
    //       }
    //       break;
    //     default:
    //   }
    // }
    return lRetValue;
  }
  // totalAmount: number = 0;
  //grandTotalAmount: number = 0;  
  calculateDetailAmounts() {

  }

  totalAmount: number = 0;
  grandTotalAmount: number = 0;
  getTotalAmount(): number {
    const head = oGbThis.oDataEntity?.batteryHead;
    //const details = oGbThis.oDataEntity?.batteryDetail || [];

    if (!head) {
      return 0;
    }

    const qty = parseFloat(head.TotalQuantity) || 0;
    const rate = parseFloat(head.UnitCost) || 0;
    const discountAmt = parseFloat(head.Discount) || 0;
    const sgstAmt = parseFloat(head.SGST) || 0;
    const cgstAmt = parseFloat(head.CGST) || 0;
    const igstAmt = parseFloat(head.IGST) || 0;
    const ugstAmt = parseFloat(head.UGST) || 0;
    const taxableAmt = parseFloat(head.TaxableAmount) || 0;

    const base = qty * rate;
    //const taxableAmt = base - discountAmt;
    // head.TaxableAmount = taxableAmt;
    head.Amount = base;

    oGbThis.grandTotalAmount = base - discountAmt + taxableAmt + sgstAmt + cgstAmt + igstAmt + ugstAmt;

    if (typeof oGbThis.grandTotalAmount === 'number') {
      head.GrandTotal = +oGbThis.grandTotalAmount.toFixed(2);
    } else {
      console.error("grandTotalAmount is not a number", oGbThis.grandTotalAmount);
      head.GrandTotal = 0;
    }

    //head.totalAmount = base;
    //oGbThis.TaxableAmount = taxableAmt;
    return oGbThis.grandTotalAmount;
  }

  onFileSelected(event: any) {
    const file: File = event.target.files[0];
    if (file) {
      oGbThis.oRafaiMimetypeHandlar.readExcelFile(event)
        .then((result) => {
          oGbThis.Jsondata = result;// JSON.stringify(result, null, 2); // Properly format JSON for readability
          console.log("Parsed Data:", oGbThis.Jsondata);
        })
        .catch((error) => {
          console.error("Error reading file:", error);
        });
    }
  }


  uploadBattery(oEvent: any): void {

    if (oGbThis.isSubmitting) return;
    oGbThis.isSubmitting = true;

    try {

      if (!oGbThis.Jsondata) {
        alert("Please select a file before uploading.");
        return;
      }

      console.log("Jsondata before upload:", oGbThis.Jsondata);

      let batteryList: any[] = [];

      //  Parse if string
      if (typeof oGbThis.Jsondata === "string") {
        if (oGbThis.Jsondata.trim() === "") {
          alert("Please select a file before uploading.");
          return;
        }
        batteryList = JSON.parse(oGbThis.Jsondata);
      } else {
        batteryList = oGbThis.Jsondata;
      }

      //  Validate array
      if (!Array.isArray(batteryList) || batteryList.length === 0) {
        alert("Uploaded file contains no valid data.");
        return;
      }

      //  Process each row
      batteryList.forEach((item: any) => {

        // Default Quantity
        if (
          item.Quantity === undefined ||
          item.Quantity === null ||
          item.Quantity <= 0
        ) {
          item.Quantity = 1;
        }

        // Map Status from Excel → AppList
        if (typeof item.Status === 'string') {

          let statusObj = oGbThis.oAppDataLists.TYRE_STATUS
            ?.find((x: any) =>
              x.Text?.toLowerCase() == item.Status?.toLowerCase()
            );

          if (statusObj) {
            item.Status = {
              Code: statusObj.Code,
              Text: statusObj.Text
            };
          }
        }

        // Data state
        item.DataState = {
          DBAction: 0
        };

      });

      //  Assign to entity
      oGbThis.oDataEntity.batteryDetail = batteryList;

      // Update totals
      if (oGbThis.updateTotalQuantity) {
        oGbThis.updateTotalQuantity();
      }

      if (oGbThis.getTotalAmount) {
        oGbThis.getTotalAmount();
      }

      // Bind headers
      oGbThis.tableHeaders = Object.keys(batteryList[0]);
      oGbThis.nNoOfEntriesLoaded = batteryList.length;

      console.log("Battery upload successful:", batteryList);

    } catch (error) {
      console.error("Invalid JSON format:", error);
      alert("Invalid file format. Please upload valid JSON file.");
    } finally {

      // Always reset
      const fileInput = document.getElementById("daily-upload") as HTMLInputElement;
      if (fileInput) fileInput.value = "";

      oGbThis.Jsondata = [];
      oGbThis.isSubmitting = false;
    }
  }

  DownloadTemplatefile() {
    const filePath = 'assets/Templatefile/Battery_Import_Template.xlsx', FileName = 'Battery_Import_Template.xlsx';
    oGbThis.oRafaiMimetypeHandlar.DownloadTemplatefile(filePath, FileName);
  }
  updateTotalQuantity(): void {
    if (!oGbThis.oDataEntity || !oGbThis.oDataEntity.batteryDetail) {
      oGbThis.oDataEntity.batteryHead.TotalQuantity = 0;
      return;
    }

    // Sum of all valid (non-deleted) detail quantities  

    const totalQty = oGbThis.oDataEntity.batteryDetail
      .filter(d => !d.DataState || d.DataState.DBAction !== 3)
      .reduce((sum, d) => sum + (Number(d.Quantity) || 0), 0);

    oGbThis.oDataEntity.batteryHead = {
      ...oGbThis.oDataEntity.batteryHead,
      TotalQuantity: totalQty
    };

    console.log("Updated Total:", totalQty);
  }


  SelectItemForBatteryFilteredAndValidated(oEvent: any): void {
    let sContext = "ShowExistingData";

    if (oGbThis.isSubmitting) return;
    oGbThis.isSubmitting = true;

    // if (!oGbThis.uploadForDate || oGbThis.uploadForDate.trim() === "" || oGbThis.uploadForDate === "Please Select") {
    //   alert("Please select a valid Date before uploading.");
    //   oGbThis.isSubmitting = false;
    //   return;
    // }

    const oDataInPackets = {
      //UploadForDate: oGbThis.uploadForDate
    };

    // Removed confirmation dialog – directly calling the API
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      try {
        if (oApiResponse.DataOutPackets && oApiResponse.DataOutPackets["data"]) {
          oGbThis.uploadedResultData = JSON.parse(oApiResponse.DataOutPackets["data"]);

          if (oGbThis.uploadedResultData.length > 0) {
            oGbThis.tableHeaders = Object.keys(oGbThis.uploadedResultData[0]);
            oGbThis.oData = oGbThis.uploadedResultData;
          } else {
            alert("No data exists.");
          }
        } else {
          alert("No data exists.");
        }
      } catch (e) {
        console.error("Failed to parse uploaded result data:", e);
        alert("An error occurred while processing the data.");
      }

      //  Common cleanup
      oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;
      const fileInput = document.getElementById("daily-upload") as HTMLInputElement;
      if (fileInput) {
        fileInput.value = "";
      }

      oGbThis.Jsondata = "";
      oGbThis.isSubmitting = false;
    });
  }

  validateForm(): string {
    const requiredFields = [

      { value: oGbThis.oDataEntity.batteryHead?.WarehouseLocation?.Code, name: 'Branch' },
      { value: oGbThis.oDataEntity.batteryHead?.Vendor?.Code, name: 'Tyre Vendor' },
      { value: oGbThis.oDataEntity.batteryHead?.PaymentMode?.Code, name: 'Modes of Payment' },
      { value: oGbThis.oDataEntity.batteryHead?.TotalQuantity, name: 'Total Quantity' },
      { value: oGbThis.oDataEntity.batteryHead?.UnitCost, name: 'Rate' },
      //{ value: oGbThis.oDataEntity.batteryHead?.Currency?.Code, name: 'Currency' },
      // { value: oGbThis.oDataEntity.batteryHead?.BatteryLedger?.Code, name: 'Ledger' }
    ];

    // Ledger mandatory only when Payment Mode is not Cash
   if ((oGbThis.oDataEntity.batteryHead?.PaymentMode.Text || '').toLowerCase() !== 'cash') {
  requiredFields.push({
    value: oGbThis.oDataEntity.batteryHead?.BatteryLedger.Code,
    name: 'Ledger'
  });
}

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1' || field.value === 0) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    //  Validate uploaded details
    const details = oGbThis.oDataEntity.batteryDetail;
    if (!details || details.length === 0) {
      messages += 'At least one Tyre Detail record required, ';
    }
    const mfgDate = details?.MFGDate ? new Date(details.MFGDate) : null;
    const expDate = details?.EXPDate ? new Date(details.EXPDate) : null;

    if (mfgDate && expDate && expDate < mfgDate) {
      messages += `Expiry Date should not be earlier than MFG Date, `;
    }

    //  NEW VALIDATION (Discount < Amount)
    const qty = Number(oGbThis.oDataEntity.batteryHead?.TotalQuantity || 0);
    const rate = Number(oGbThis.oDataEntity.batteryHead?.UnitCost || 0);
    const discount = Number(oGbThis.oDataEntity.batteryHead?.Discount || 0);

    const amount = qty * rate;

    if (amount > 0 && discount > 0 && discount >= amount) {
      messages += 'Discount should not be greater than or equal to Amount, ';
    }


    // 🔹 Remove trailing comma
    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
  }


  validateDetailRecord(): string {
    const record = oGbThis.oBatteryDetailEmptyRecord;

    const requiredFields = [
      { value: record?.Model, name: 'Model' },
      { value: record?.BrandName, name: 'Brand Name' },
      { value: record?.Quantity, name: 'Quantity' },
      { value: record?.Status?.Code, name: 'Status of Battery' },

    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1' || field.value === 0) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');



    //  Date validation: Expiry Date should not be earlier than MFG Date
    const mfgDate = record?.MFGDate ? new Date(record.MFGDate) : null;
    const expDate = record?.EXPDate ? new Date(record.EXPDate) : null;

    if (mfgDate && expDate && expDate < mfgDate) {
      messages += `Expiry Date should not be earlier than MFG Date, `;
    }
    //  Clean up message
    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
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