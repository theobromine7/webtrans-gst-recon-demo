import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChildren } from '@angular/core';
import { Router } from '@angular/router';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';


let sGbComponentId = 'LGT_TYRE_INVENTORY';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};


@Component({
  selector: 'app-tyre-inventory-entry',
  templateUrl: './tyre-inventory-entry.component.html',
  styleUrls: ['./tyre-inventory-entry.component.css']
})
export class TyreInventoryEntryComponent implements OnInit {


  constructor(private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  @ViewChildren('Vendor,WarehouseLocation,CostCenter,State,TyreLedger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  // oDataEntity: any = { purchaseOrderDetails: [] };

  sDebugInfo: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  lPageDataLoadCompleted: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  oDataEntity: any = { tyreInventoryDetail: [] };
  DetailEmptyRecord: any = {};
  oTyreDetailEmptyRecord: any = {};
  sTyreDetailEmptyRecord: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sApiCallContext: string = "";
  sApiOutput: string = 'API JSON output text';
  sEnableDisableTest: string = null;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  otyreInventoryDetailList: any[] = [];
  RoundingAmount: any = {};
  private previousIsFinal: number = 0;


  isEditMode = false;

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);

    this.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];

    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    oGbThis.getEntryPageData();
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.tyreInventoryHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    // oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectSupplierForGrn':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.tyreInventoryHead.Supplier.Code;
        break;
      // case 'SelectItemForTyreInventory':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oTyreDetailEmptyRecord.StockDetailsItem.Code;
      //   break;
      case 'SelectBranchForBattery':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oTyreDetailEmptyRecord.StockDetailsItem.Code;
        break;
      case 'SelectCostCenterAdditionalcharge':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oTyreDetailEmptyRecord.StockDetailsItem.Code;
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


      case 'SelectSupplierForGrn':
        oGbThis.oDataEntity.tyreInventoryHead.Vendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.tyreInventoryHead.Vendor.Text = aSelectedRecords[0].Text;
        // oGbThis.oDataEntity.tyreInventoryHead.SupplierState.Code = aSelectedRecords[0].StateId;  
        sComboTargetId = 'Vendor';
        break;

      // case 'SelectItemForTyreInventory':

      //   oGbThis.oTyreDetailEmptyRecord.TyreDetailsItem.Code = aSelectedRecords[0].Code;
      //   oGbThis.oTyreDetailEmptyRecord.TyreDetailsItem.Text = aSelectedRecords[0].Text;
      //   oGbThis.oTyreDetailEmptyRecord.Model = aSelectedRecords[0].model;
      //   oGbThis.oTyreDetailEmptyRecord.BrandName = aSelectedRecords[0].brand;

      //   sComboTargetId = 'TyreDetailsItem';
      //   break;

      case 'SelectBranchForBattery':
        oGbThis.oDataEntity.tyreInventoryHead.WarehouseLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.tyreInventoryHead.WarehouseLocation.Text = aSelectedRecords[0].Text;

        sComboTargetId = 'WarehouseLocation';
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.tyreInventoryHead.TyreLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.tyreInventoryHead.TyreLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TyreLedger';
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

      case 'SelectSupplierForGrn':
        oGbThis.oDataEntity.tyreInventoryHead.Vendor = oEmptyFk;
        //oGbThis.oDataEntity.tyreInventoryHead.SupplierState = oEmptyFk;
        sFieldName = 'Vendor';
        break;

      case 'SelectBranchForBattery':
        oGbThis.oDataEntity.tyreInventoryHead.WarehouseLocation = oEmptyFk;
        sFieldName = 'WarehouseLocation';
        break;
      case 'SelectBankForBill':
        oGbThis.oDataEntity.tyreInventoryHead.BusCustLedger = oEmptyFk;
        sFieldName = 'TyreLedger';
        break;
      // case 'SelectItemForTyreInventory':
      //   oGbThis.oTyreDetailEmptyRecord.TyreDetailsItem = oEmptyFk;
      //   oGbThis.oTyreDetailEmptyRecord.Model = null;
      //   oGbThis.oTyreDetailEmptyRecord.BrandName = null;

      //   sFieldName = 'TyreDetailsItem';
      //   break;


    }


    return oPageFkFieldsKeys;
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oDataEntity.tyreInventoryDetail, 'TyreList');
  }
  processIndentEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;

    switch (sControlId) {

      //     case 'delete':
      //       // Disable delete button if PO Number is selected
      //       lRetValue = isPoSelected;
      //       break;


      default:
        lRetValue = false; // Default to enabled
        break;
    }

    return lRetValue;
  }


  onFormChangeEvent(oEvent: any) {
  }

  onClickBackToTyreViewList(oEvent: any) {
    let sRoutePath: string = "tyreInventorylist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  handleUploadExportTyreList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'TyreUploadList');
  }
  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'TYRE_STATUS':
        const TYRE_STATUS = oGbThis.oAppDataLists.TYRE_STATUS.find(
          (option) => option.Code === oGbThis.oTyreDetailEmptyRecord.Status.Code
        );
        if (TYRE_STATUS) {
          oGbThis.oTyreDetailEmptyRecord.Status.Text = TYRE_STATUS.Text;
        }
        break;

      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.tyreInventoryHead.PaymentMode.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.tyreInventoryHead.PaymentMode.Text = BILL_RECEIPT_TYPES.Text;
        }
        console.log(
          'BILL_RECEIPT_TYPES',
          oGbThis.oDataEntity.tyreInventoryHead.PaymentMode.Code,
          oGbThis.oDataEntity.tyreInventoryHead.PaymentMode.Text
        );
        break;

      case 'CURRENCY':
        const currency = oGbThis.oAppDataLists.CURRENCY.find(
          option => option.Code === oGbThis.tyreInventoryHead.Currency.Code
        );
        if (currency) {
          oGbThis.tyreInventoryHead.Currency.Text = currency.Text;
        }
        console.log(
          'Currency',
          this.oDataEntity.tyreInventoryHead.Currency.Code,
          this.oDataEntity.tyreInventoryHead.Currency.Text
        );

        break;
      default:
    }
  }

  get isCashMode(): boolean {
    return (oGbThis.oDataEntity?.tyreInventoryHead?.PaymentMode?.Text || '').toLowerCase() === 'cash';
  }
  // onApplistDropchange(dp: string) {
  //   switch (dp) {
  //     case 'ITEM_Unit':
  //       const ITEM_Unit = oGbThis.oAppDataLists.ITEM_Unit.find(
  //         (option) => option.Code === oGbThis.oDetailEmptyRecord.UnitId.Code
  //       );

  //       if (ITEM_Unit) {
  //         const detail = oGbThis.oDetailEmptyRecord;
  //         detail.UnitId.Text = ITEM_Unit.Text;

  //         const unitText = ITEM_Unit.Text?.trim().toLowerCase();
  //         const qty = parseFloat(detail.Quantity) || 0;
  //         const rate = parseFloat(detail.Rate) || 0;

  //         // 👉 Business Logic
  //         if (unitText === 'flat') {
  //           // Flat: Amount = Rate (do not modify Quantity)
  //           detail.Amount = rate;
  //         } else {
  //           // Other units: Amount = Quantity * Rate
  //           detail.Amount = qty * rate;
  //         }

  //         // Recalculate taxable and net amounts if function exists
  //         if (typeof oGbThis.calculateDetailAmounts === 'function') {
  //           oGbThis.calculateDetailAmounts();
  //         }

  //         console.log('UnitId', detail.UnitId.Code, detail.UnitId.Text, 'Amount', detail.Amount);
  //       }
  //       break;

  //     case 'PO_STATUS':
  //       const PO_STATUS = oGbThis.oAppDataLists.PO_STATUS.find(
  //         (option) => option.Code === oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code
  //       );
  //       if (PO_STATUS) {
  //         oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text = PO_STATUS.Text;
  //       }
  //       console.log(
  //         'POStatusId',
  //         oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Code,
  //         oGbThis.oDataEntity.purchaseOrderHead.POStatusId.Text
  //       );
  //       break;

  //     case 'GST_TYPE':
  //       const GST_TYPE = oGbThis.oAppDataLists.GST_TYPE.find(
  //         (option) => option.Code === oGbThis.oDataEntity.purchaseOrderHead.GSTType.Code
  //       );
  //       if (GST_TYPE) {
  //         oGbThis.oDataEntity.purchaseOrderHead.GSTType.Text = GST_TYPE.Text;
  //       }
  //       console.log(
  //         'POStatusId',
  //         oGbThis.oDataEntity.purchaseOrderHead.GSTType.Code,
  //         oGbThis.oDataEntity.purchaseOrderHead.GSTType.Text
  //       );
  //       break;

  //     case 'ITEM_NATURE':
  //       const ITEM_NATURE = oGbThis.oAppDataLists.ITEM_NATURE.find(
  //         (option) => option.Code === oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Code
  //       );
  //       if (ITEM_NATURE) {
  //         oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Text = ITEM_NATURE.Text;
  //       }
  //       console.log(
  //         'POStatusId',
  //         oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Code,
  //         oGbThis.oDataEntity.purchaseOrderHead.ItemNature.Text
  //       );
  //       break;
  //     default:
  //       break;
  //   }
  // }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.tyreInventoryDetail);
    //oGbThis.calculateTDSAmount();
    oGbThis.updateTotalQuantity();
    oGbThis.getTotalAmount();

  }

  onClickGoToTyreEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "tyreInventoryentry";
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
    // oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_TYRE_INVENTORY', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oDataEntity", oGbThis.oDataEntity);
      oGbThis.oTyreDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sTyreDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      console.log("oDetailEmptyRecord", oGbThis.oTyreDetailEmptyRecord);


      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (sGbEntityRowId == '-1') {

        // Now set default dates because object exists
        const today = new Date();
        const formatDate = (date: Date): string => {
          return date.toISOString().slice(0, 16); // yyyy-MM-ddTHH:mm
        };

        if (!oGbThis.oDataEntity.tyreInventoryHead)
          oGbThis.oDataEntity.tyreInventoryHead = {};

        if (!oGbThis.oDataEntity.tyreInventoryHead.TransactionDate) {
          oGbThis.oDataEntity.tyreInventoryHead.TransactionDate = formatDate(today);
        }

        if (!oGbThis.oDataEntity.tyreInventoryHead.InvoiceDate) {
          oGbThis.oDataEntity.tyreInventoryHead.InvoiceDate = formatDate(today);
        }

        oGbThis.getTotalAmount();
        //oGbThis.oDataEntity.tyreInventoryHead.CreateDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.tyreInventoryHead.CreatedDate);

        // const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.tyreInventoryHead.CreateDate);
        // oGbThis.oDataEntity.tyreInventoryHead.CreateDate = fullDateTime.split('T')[0];


        const CreateDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.tyreInventoryHead.CreateDate);
        oGbThis.oDataEntity.tyreInventoryHead.CreateDate = CreateDateTime.substring(0, 16);

        oGbThis.oDataEntity.tyreInventoryHead.CreateUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.tyreInventoryHead.CreateUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

        oGbThis.oDataEntity.tyreInventoryHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.tyreInventoryHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.tyreInventoryHead.FinYr = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.tyreInventoryHead.Account = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.tyreInventoryHead.Department = oGbThis.oLogisticSessionData.LoginDept.Code;

        const defaultOption = oGbThis.oAppDataLists.TYRE_STATUS.find(option => option.Text === 'New');
        if (defaultOption) {
          oGbThis.oTyreDetailEmptyRecord.Status.Code = defaultOption.Code;
          //oGbThis.oTyreDetailEmptyRecord.Status.Text = defaultOption.Text;
          oGbThis.onApplistDropchange('TYRE_STATUS');

        }


        // Set default quantity = 1 if not already set
        if (!oGbThis.oTyreDetailEmptyRecord.Quantity) {
          oGbThis.oTyreDetailEmptyRecord.Quantity = 1;
        }
      }
      else {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.tyreInventoryHead.CreateDate);
        oGbThis.oDataEntity.tyreInventoryHead.CreateDate = fullDateTime.substring(0, 16);

        oGbThis.oDataEntity.tyreInventoryHead.ModifyDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.tyreInventoryHead.CreatedDate);
        oGbThis.oDataEntity.tyreInventoryHead.ModifyUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.tyreInventoryHead.ModifyUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.tyreInventoryHead.UpdatedIp = oGbThis.oLocalIP;
        oGbThis.oDataEntity.tyreInventoryHead.UpdatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.tyreInventoryHead.UpdatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

      }
      // oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;

    });
  }


  onApproveReject(status: 'Approved' | 'Rejected'): void {
    // store previous value
    this.previousIsFinal = this.oDataEntity.tyreInventoryHead.IsFinal ?? 0;

    // mark final ONLY on button click
    this.oDataEntity.tyreInventoryHead.IsFinal = 1;

    // call save
    this.SaveEntity(null, status);
  }
  private revertIsFinal(): void {
    this.oDataEntity.tyreInventoryHead.IsFinal = this.previousIsFinal;
  }

  isSubmitting: boolean = false;
  //isSubmitting: boolean = false;

  SaveEntity(oEvent: any, status?: string): void {

    if (this.isSubmitting) return;
    this.isSubmitting = true;

    let confirmMsg = 'Are you sure you want to Save Entry?';
    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    } else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }

    const oDataInPackets = {
      DataEntity: JSON.stringify(this.oDataEntity)
    };

    /* -------- VALIDATION -------- */
    const invalidField = this.validateForm();
    if (invalidField) {
      this.revertIsFinal();           // 🔥 REVERT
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
      this.revertIsFinal();           // 🔥 REVERT
      this.isSubmitting = false;
      return;
    }

    /* -------- API CALL -------- */
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveEntityGraph',
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        if (oApiResponse.Result < 0) {
          this.revertIsFinal();       // 🔥 REVERT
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

        const sRoutePath = '/tyreInventoryentry';

        this.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMsg, ['ok'])
          .afterClosed()
          .subscribe(() => {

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

  SaveEntity1(oEvent: any, status: string): void {
    if (oGbThis.isSubmitting) {
      return;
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

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, 'head');
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"]);
          //oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);

          let sRoutePath: string = "/tyreInventoryentry";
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
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }

  }

  openEditRecord(RowId: number) {

    oGbThis.isEditMode = true;
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.tyreInventoryDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    console.log("oGbThis.oDataEntity.tyreInventoryDetail", oGbThis.oDataEntity.tyreInventoryDetail);

    if (recordToEdit) {

      oGbThis.oTyreDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      //oGbThis.oTyreDetailEmptyRecord = { ...recordToEdit };

      console.log("oGbThis.oTyreDetailEmptyRecord", oGbThis.oTyreDetailEmptyRecord);

      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oTyreDetailEmptyRecord, 'TyreDetailsItem', 'TyreDetailsItem');
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oTyreDetailEmptyRecord, 'CostCenter', 'CostCenter');

      // Show appropriate user message
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTyreDetailEmptyRecord)) {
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
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oTyreDetailEmptyRecord)) {
      // sLoadMsg = "Please enter part details";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    else {
      //sLoadMsg = "Selected record is open, data can be modified";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oTyreDetailEmptyRecord = JSON.parse(oGbThis.sTyreDetailEmptyRecord);

    // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oTyreDetailEmptyRecord, 'TyreDetailsItem', 'TyreDetailsItem');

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
    const detail = oGbThis.oTyreDetailEmptyRecord;

    const existingIndex = oGbThis.oDataEntity.tyreInventoryDetail.findIndex(
      (record) => record.RowId === detail.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...detail };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.tyreInventoryDetail.length + 1;
      oGbThis.oDataEntity.tyreInventoryDetail.push(newRecord);
    } else {
      this.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      this.oDataEntity.tyreInventoryDetail[existingIndex] = { ...detail };
    }

    //  Reset to empty record
    oGbThis.oTyreDetailEmptyRecord = JSON.parse(this.sTyreDetailEmptyRecord);
    oGbThis.oTyreDetailEmptyRecord.Quantity = 1;
    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oTyreDetailEmptyRecord, 'TyreDetailsItem', 'TyreDetailsItem');

    // Update total quantity after add

    oGbThis.updateTotalQuantity();
    oGbThis.getTotalAmount();
  }


  processEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    // if (!oGbThis.oDataEntity.IndentHead.IsLrEntryEditable) {
    //   lRetValue = true;
    // } else {
    //   switch (sControlId) {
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
    const head = oGbThis.oDataEntity?.tyreInventoryHead;
    //const details = oGbThis.oDataEntity?.tyreInventoryDetail || [];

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
    //head.TaxableAmount = taxableAmt;
    head.Amount = base;


    // oGbThis.grandTotalAmount = totalAmount - totalDiscount + totalCGST + totalSGST + totalIGST + totalUGST - totalTDS + roundingAmount;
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

  uploadTyre(oEvent: any): void {

    if (oGbThis.isSubmitting) return;
    oGbThis.isSubmitting = true;


    if (!oGbThis.Jsondata || oGbThis.Jsondata.trim() === "") {
      alert("Please select a file before uploading.");
      oGbThis.isSubmitting = false;
      return;
    }

    try {

      console.log("Jsondata before upload:", oGbThis.Jsondata);

      // const tyres = oGbThis.Jsondata;

      let tyres: any[] = [];

      if (typeof oGbThis.Jsondata === "string") {
        tyres = JSON.parse(oGbThis.Jsondata);
      } else {
        tyres = oGbThis.Jsondata;
      }

      if (!Array.isArray(tyres) || tyres.length === 0) {
        alert("Uploaded file contains no valid data.");
        oGbThis.isSubmitting = false;
        return;
      }

      tyres.forEach((tyre: any) => {

        if (!tyre.Quantity || tyre.Quantity <= 0) {
          tyre.Quantity = 1;
        }

        if (typeof tyre.Status === 'string') {

          let statusObj = oGbThis.oAppDataLists.TYRE_STATUS
            ?.find((x: any) =>
              x.Text?.toLowerCase() == tyre.Status?.toLowerCase()
            );

          if (statusObj) {
            tyre.Status = {
              Code: statusObj.Code,
              Text: statusObj.Text
            };
          }
        }

        tyre.DataState = { DBAction: 0 };

      });

      oGbThis.oDataEntity.tyreInventoryDetail = tyres;

      oGbThis.updateTotalQuantity();

      if (oGbThis.getTotalAmount) {
        oGbThis.getTotalAmount();
      }

      oGbThis.tableHeaders = Object.keys(tyres[0]);
      oGbThis.nNoOfEntriesLoaded = tyres.length;

      console.log("Tyre upload successful:", tyres);

    } catch (error) {
      console.error("Invalid JSON format:", error);
      alert("Invalid file format. Please upload valid JSON file.");
    }

    // Cleanup
    const fileInput = document.getElementById("daily-upload") as HTMLInputElement;
    if (fileInput) fileInput.value = "";

    oGbThis.Jsondata = [];

    oGbThis.isSubmitting = false;
  }

  DownloadTemplatefile() {
    const filePath = 'assets/Templatefile/Tyre_Import_Template.xlsx', FileName = 'Tyre_Import_Template.xlsx';
    oGbThis.oRafaiMimetypeHandlar.DownloadTemplatefile(filePath, FileName);
  }
  updateTotalQuantity(): void {

    if (!oGbThis.oDataEntity?.tyreInventoryDetail?.length) {
      oGbThis.oDataEntity.tyreInventoryHead.TotalQuantity = 0;
      return;
    }

    const totalQty = oGbThis.oDataEntity.tyreInventoryDetail
      .filter(d => !d.DataState || d.DataState.DBAction !== 3)
      .reduce((sum, d) => sum + (Number(d.Quantity) || 0), 0);

    oGbThis.oDataEntity.tyreInventoryHead = {
      ...oGbThis.oDataEntity.tyreInventoryHead,
      TotalQuantity: totalQty
    };

    console.log("Updated Total:", totalQty);
  }


  validateForm(): string {
    const requiredFields = [

      { value: oGbThis.oDataEntity.tyreInventoryHead?.WarehouseLocation?.Code, name: 'Branch' },
      { value: oGbThis.oDataEntity.tyreInventoryHead?.Vendor?.Code, name: 'Tyre Vendor' },
      //{ value: oGbThis.oDataEntity.tyreInventoryHead?.PaymentMode?.Code, name: 'Modes of Payment' },
      { value: oGbThis.oDataEntity.tyreInventoryHead?.TotalQuantity, name: 'Total Quantity' },
      { value: oGbThis.oDataEntity.tyreInventoryHead?.UnitCost, name: 'Rate' },
      // { value: oGbThis.oDataEntity.tyreInventoryHead?.Currency?.Code, name: 'Currency' },
      // { value: oGbThis.oDataEntity.tyreInventoryHead?.TyreLedger?.Code, name: 'Ledger' }
    ];

    // Ledger mandatory only when Payment Mode is not Cash
    if ((oGbThis.oDataEntity.tyreInventoryHead?.PaymentMode.Text || '').toLowerCase() !== 'cash') {
      requiredFields.push({
        value: oGbThis.oDataEntity.tyreInventoryHead?.TyreLedger?.Code,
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
    const details = oGbThis.oDataEntity.tyreInventoryDetail;
    if (!details || details.length === 0) {
      messages += 'At least one Tyre Detail record required, ';
    }

    //  NEW VALIDATION (Discount < Amount)
    const qty = Number(oGbThis.oDataEntity.tyreInventoryHead?.TotalQuantity || 0);
    const rate = Number(oGbThis.oDataEntity.tyreInventoryHead?.UnitCost || 0);
    const discount = Number(oGbThis.oDataEntity.tyreInventoryHead?.Discount || 0);

    const amount = qty * rate;

    if (amount > 0 && discount > 0 && discount >= amount) {
      messages += 'Discount should not be greater than or equal to Amount, ';
    }

    //  Remove trailing comma
    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
  }


  validateDetailRecord(): string {
    const record = oGbThis.oTyreDetailEmptyRecord;

    const requiredFields = [
      { value: record?.Model, name: 'Model' },
      { value: record?.BrandName, name: 'Brand Name' },
      { value: record?.Quantity, name: 'Quantity' },
      { value: record?.Status?.Code, name: 'Status of Tyre' },
    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1' || field.value === 0) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // 🔹 Clean up message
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
