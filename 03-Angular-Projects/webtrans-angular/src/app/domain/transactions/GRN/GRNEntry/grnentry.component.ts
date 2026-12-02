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
import * as Papa from 'papaparse';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_GRN';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let oGbSalesContractEnableDisableMatrix: any = {};

@Component({
  selector: 'app-grnentry',
  templateUrl: './grnentry.component.html',
  styleUrls: ['./grnentry.component.css']
})
export class GRNentryComponent implements OnInit {
  @ViewChildren('Supplier,TDSNature,StockDetailsItem,CostCenter,PoNumber,Suppliercontactperson,State,ChequeBankLedger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar


  ) { }
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  // oDataEntity: any = { purchaseOrderDetails: [] };

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoadCompleted: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  oDataEntity: any = { grnDetails: [] };
  GRNDetail: any = {};

  DetailEmptyRecord: any = {};
  oGrnDetailEmptyRecord: any = {};
  sGrnDetailEmptyRecord: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sApiCallContext: string = "";
  sApiOutput: string = 'API JSON output text';
  sEnableDisableTest: string = null;
  sUxMsgMode_detail: string = '';
  sUxMsgMode_head: string = '';
  sUxMsgDetail: string = '';
  sUxMsgHead: string = '';
  oGrndetailsList: any[] = [];
  RoundingAmount: any = {};
  //PONumber: string = '';
  isshowaccept: boolean = false;
  isReject: boolean = false;
  isEditMode = true;
  rowData: any[] = [];
  showAssetModal = false;
  private previousIsFinal: number = 0;

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      if (sGbEntityRowId === '-1') {
        oGbThis.isEditMode = false;
      }
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
    oGbThis.getTotalAmount();
    console.log("oLogisticSessionData", oGbThis.oLogisticSessionData);
    console.log('oLocalIP', oGbThis.oLocalIP);
  }
  getListData1(grndet: number): void {
    let lReadyToCallApi = false, sContext = 'executesp',
      oInputParms: any = {


        GrnDetrowid: grndet
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getinventoryforasset",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    console.log("oDataInPackets", oDataInPackets)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)

    });



  }
  getListData(grndet: number): void {

    const oInputParms = {
      GrnDetrowid: grndet
    };

    const oDataInPackets = {
      ProcedureName: 'lgt_sp_getinventoryforasset',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'true'
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        this.rowData = oApiResponse.oDataOutPackets.Result1 || [];
        console.log("rowData", this.rowData)
        this.showAssetModal = true;
      }
    );
  }
  saveSerialNumbers1(): void {

    const payload = this.rowData.map(x => ({
      row_id: x.row_id,
      serial_no: x.serial_no
    }));

    const oDataInPackets = {
      ProcedureName: 'lgt_sp_updateInventorySerialNo',
      Parms: JSON.stringify({ AssetList: payload }),
      SendSessionData: 'true'
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      true,
      () => {
        alert('Serial numbers saved successfully');
        this.closeModal();
      }
    );
  }
  saveSerialNumbers(): void {

    const payload = this.rowData.map(x => ({
      row_id: x.row_id,
      serial_no: x.serial_no
    }));

    const oDataInPackets = {
      ProcedureName: 'lgt_sp_updateInventorySerialNo',
      Parms: JSON.stringify({
        AssetList: JSON.stringify(payload)   // 🔥 IMPORTANT FIX
      }),
      SendSessionData: 'true'
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      true,
      () => {
        alert('Serial numbers saved successfully');
        this.closeModal();
      }
    );
  }
  handleExportGRNList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'GRNSerialNoGrnExportList');
  }
  handleImportSerialExcel(event: any): void {
    const file = event.target.files[0];
    if (!file) {
      return;
    }

    Papa.parse(file, {
      header: true,
      skipEmptyLines: true,
      complete: (result: any) => {
        const importedData = result.data;

        importedData.forEach((importedRow: any) => {
          const match = this.rowData.find(
            r => String(r.row_id) === String(importedRow.row_id)
          );

          if (match && importedRow.serial_no) {
            match.serial_no = importedRow.serial_no;
          }
        });

        event.target.value = '';
      }
    });
  }

  getEnteredSerialCount(): number {
    if (!this.rowData) {
      return 0;
    }
    return this.rowData.filter(r => r.serial_no && r.serial_no.trim() !== '').length;
  }

  closeModal(): void {
    this.showAssetModal = false;
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_HOME_CURRENCY",
      "AppListRefNames": "PO_STATUS,ITEM_Unit,ITEM_NATURE,GST_TYPE,CURRENCY,BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId
    }
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
    oGbThis.oRestApiService.getPostApiResponse('LGT_GRN', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("Data", oGbThis.oDataEntity);
      oGbThis.oGrnDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sGrnDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      console.log("DetailEmptyRecord", oGbThis.oGrnDetailEmptyRecord);
      oGbThis.setDefaultGSTType();
      if (sGbEntityRowId === '-1') {
        oGbThis.oDataEntity.grnHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        console.log(" oGbThis.oDataEntity.grnHead.CreatedBranch.Code", oGbThis.oDataEntity.grnHead.CreatedBranch.Code)
      }

      // if (sGbEntityRowId === '-1') {
      //   const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES
      //     .find(option => option.Text === 'Cash');
      //   if (defaultOptionnormal) {
      //     oGbThis.oDataEntity.grnHead.PaymentMode.Code = defaultOptionnormal.Code;
      //     oGbThis.oDataEntity.grnHead.PaymentMode.Text = defaultOptionnormal.Text;
      //   }
      // }

      if (sGbEntityRowId === '-1') {
        const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES
          .find(option => option.Text?.trim().toLowerCase() === 'cash');

        if (defaultOptionnormal) {
          oGbThis.oDataEntity.grnHead.PaymentMode.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.grnHead.PaymentMode.Text = defaultOptionnormal.Text;
        }
      }
      const homeCurrencyCode = String(oGbThis.oAppVariables?.['LGT_HOME_CURRENCY'] ?? '');
      if (homeCurrencyCode && sGbEntityRowId === '-1') {
        const currency = oGbThis.oAppDataLists?.CURRENCY?.find(
          (option: any) => String(option.Code) === homeCurrencyCode
        );
        if (currency) {

          oGbThis.oDataEntity.grnHead.Currency = { Code: currency.Code, Text: currency.Text };


          setTimeout(() => {
            oGbThis.oComboDialogService.setComboDisplayValue(oGbThis.aComboDlgControls, 'ToCurrencyId', currency.Text);
          }, 100);
        }
      }
      if (sGbEntityRowId != '-1') {
        if ( oGbThis.oDataEntity.grnHead.Stockstatus.Text === '' ||  oGbThis.oDataEntity.grnHead.Stockstatus.Text === 'Initiated' || oGbThis.oDataEntity.grnHead.Stockstatus.Text === 'Rejected') {
          oGbThis.isshowaccept = true;
          oGbThis.isReject = true;
        }
        else if (oGbThis.oDataEntity.grnHead.Stockstatus.Text === 'Cancelled' || oGbThis.oDataEntity.grnHead.Stockstatus.Text === 'Accepted') {
          oGbThis.isshowaccept = false;
          oGbThis.isReject = false;

        }
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      if (sGbEntityRowId == '-1') {
        // lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.grnHead);
        // oGbThis.oDataEntity.grnHead.GRNDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.GRNDate);
        // oGbThis.oDataEntity.grnHead.BillDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.BillDate);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.GRNDate);
        oGbThis.oDataEntity.grnHead.GRNDate = fullDateTime.split('T')[0];
        const fullDateTime1 = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.BillDate);
        oGbThis.oDataEntity.grnHead.BillDate = fullDateTime1.split('T')[0];
        oGbThis.oDataEntity.grnHead.CreatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.CreatedDate);
        oGbThis.oDataEntity.grnHead.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.grnHead.FinYr = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.grnHead.Account = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.grnHead.Department = oGbThis.oLogisticSessionData.LoginDept.Code;

        oGbThis.oDataEntity.grnHead.CreatedIp = oGbThis.oLocalIP;
        //oGbThis.oDataEntity.grnHead.StockBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;

        oGbThis.oDataEntity.grnHead.StockBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.grnHead.StockBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

        const defaultOption = oGbThis.oAppDataLists.PO_STATUS.find(option => option.Text === 'Initiated');
        if (defaultOption) {
          oGbThis.oDataEntity.grnHead.Stockstatus.Code = defaultOption.Code;
          oGbThis.oDataEntity.grnHead.Stockstatus.Text = defaultOption.Text;
        }
      }
      else {

        // oGbThis.oDataEntity.grnHead.GRNDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.GRNDate);
        // oGbThis.oDataEntity.grnHead.BillDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.BillDate);

        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.GRNDate);
        oGbThis.oDataEntity.grnHead.GRNDate = fullDateTime.split('T')[0];
        const fullDateTime1 = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.BillDate);
        oGbThis.oDataEntity.grnHead.BillDate = fullDateTime1.split('T')[0];
        oGbThis.oDataEntity.grnHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.grnHead.CreatedDate);
        oGbThis.oDataEntity.grnHead.updatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.grnHead.UpdatedIp = oGbThis.oLocalIP;
        //oGbThis.oDataEntity.grnHead.StockBranch = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.grnHead.StockBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.grnHead.StockBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        console.log("Data edit", oGbThis.oDataEntity);

      }
      oGbThis.processIsFinalEnableDisableDataMatrix();
      oGbThis.processPaymentModeEnableDisableDataMatrix();
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.setupPoEnableDisableDataMatrix();
    });
  }
  setDefaultGSTType() {
    const defaultGST = this.oAppDataLists.GST_TYPE?.find(
      x => x.Text?.trim().toUpperCase() === 'FCM'
    );

    if (defaultGST) {
      this.oDataEntity.grnHead.GSTType.Code = defaultGST.Code;
      this.oDataEntity.grnHead.GSTType.Text = defaultGST.Text;

      this.onApplistDropchange('GST_TYPE');
    }
  }

  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue = false;
    const paymentModeCode = this.oDataEntity?.grnHead?.PaymentMode?.Code;
    const selectedMode = this.oAppDataLists.BILL_RECEIPT_TYPES.find(
      (x: any) => String(x.Code) === String(paymentModeCode)
    );
    const isCashOrCredit =
      selectedMode?.Text?.toLowerCase() === 'cash' ||
      selectedMode?.Text?.toLowerCase() === 'credit';

    if (isCashOrCredit) {
      switch (sControlId) {
        case 'ChequeBankLedger':
        case 'ChequeDate':
        case 'TransactionNumber':
        case 'ChequeNumber':
        case 'POSId':
          lRetValue = true;
          break;
      }
    }

    if (sControlId === 'ChequeBankLedger') {
      this.oComboDialogService.enableOrDisableComboInputs(
        'ChequeBankLedger',
        !lRetValue
      );
    }

    return lRetValue;
  }



  onModeChange(selectedCode: any) {
    const selectedMode = this.oAppDataLists.BILL_RECEIPT_TYPES.find(
      (x: any) => String(x.Code) === String(selectedCode)
    );

    if (selectedMode) {
      this.oDataEntity.grnHead.PaymentMode.Text = selectedMode.Text;
    }
    if (
      selectedMode?.Text?.toLowerCase() === 'cash' ||
      selectedMode?.Text?.toLowerCase() === 'credit'
    ) {
      this.oDataEntity.grnHead.ChequeBankLedger.Text = '';
      this.oDataEntity.grnHead.ChequeDate = null;
      this.oDataEntity.grnHead.TransactionNumber = '';
    }
  }


  fetchPoDetails(nPoHeadRowId: number): void {
    const poDetailsInput = {
      nTopRows: 200,
      sUserSearchText: '',
      sExcludeRowIds: '',
      nPoHeadRowId
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getPoDetailsForGrn',
      {
        sInputData: JSON.stringify(poDetailsInput),
        oCoreSessionData: oGbThis.oCoreSessionData
      },
      true,
      (oApiResponse: any) => {

        if (oApiResponse.Result < 0) {
          this.oUxMsgService.showUxMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            this
          );
          return;
        }

        const poDetailsJson = oApiResponse.DataOutPackets?.PoDetails;
        if (!poDetailsJson) return;

        const poDetails: any[] = JSON.parse(poDetailsJson);
        let nextRowId = this.oDataEntity.grnDetails.length + 1;

        poDetails.forEach(detail => {

          oGbThis.oDataEntity.grnDetails.push({

            // ✅ SINGLE SOURCE OF TRUTH
            StockDetailsItem: {
              Code: detail.ItemId_Code ?? detail.ItemIdCode,
              Text: detail.ItemId_Text ?? detail.ItemIdText
            },

            StockUnitDetails: {
              Code: detail.UnitId_Code ?? detail.UnitIdCode,
              Text: detail.UnitId_Text ?? detail.UnitIdText
            },

            CostCenter: {
              Code: detail.CostCenterId_Code ?? detail.CostCenterIdCode,
              Text: detail.CostCenterId_Text ?? detail.CostCenterIdText
            },

            Poqty: detail.Poqty,
            Quantity: detail.RecQuantity,
            BalancePoqty: detail.BalancePoqty,
            // Po_det2Grn_det:detail.Po_det2Grn_det,
            Po_det2Grn_det: detail.Po_det2Grn_det ?? null,



            Rate: detail.PORate,
            Amount: detail.POAmount,
            Discount: detail.PODiscount,
            TaxableAmount: detail.POTaxableAmount,

            SGST: detail.POSGST,
            CGST: detail.POCGST,
            IGST: detail.POIGST,
            UGST: detail.POUGST,

            PerSGST: detail.POPerSGST,
            PerCGST: detail.POPerCGST,
            PerIGST: detail.POPerIGST,
            PerUGST: detail.POPerUGST,

            NetAmount: detail.PONetAmount,
            HSN: detail.POHSN,

            DataState: { DBAction: 0 },
            RowId: nextRowId++
          });
        });

        // 🔁 UI refresh (MANDATORY)
        this.oDataEntity.grnDetails = [...this.oDataEntity.grnDetails];

        this.getTotalAmount();
      }
    );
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
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.grnHead)) {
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
      case 'SelectSupplierForGrn':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.grnHead.Supplier.Code;
        break;
      case 'SelectItemForGrn':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oGrnDetailEmptyRecord.StockDetailsItem.Code;
        break;
      case 'SelectTDSNature':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oGrnDetailEmptyRecord.StockDetailsItem.Code;
        break;
      case 'SelectCostCenterAdditionalcharge':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oGrnDetailEmptyRecord.StockDetailsItem.Code;
        break;

      case 'SelectStateForGrn':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oGrnDetailEmptyRecord.StockDetailsItem.Code;
        break;
      case 'SelectContactPersonForGrn':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.oGrnDetailEmptyRecord.StockDetailsItem.Code;
        break;

      case 'SelectPoNumber':
        // Directly pass selected PO code if exists
        const poCode = oGbThis.oDataEntity.grnHead?.PoNumber?.Code;
        oSearchDataSpec.CustomSearchParms['nPoHeadRowId'] = (poCode && poCode !== '-1') ? poCode : null;
        break;

      case 'SelectPONumberForGrn':
        break;

      case 'SelectSupplierForGrn':
      case 'SelectItemForGrn':
      case 'SelectTDSNature':
      case 'SelectCostCenterAdditionalcharge':
      case 'SelectStateForGrn':
      case 'SelectContactPersonForGrn':


      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        break;

        break;

    }
    return oSearchDataSpec;
  }



  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {

      case 'SelectPoNumber':
        oGbThis.oDataEntity.grnHead.PoNumber ??= {};
        oGbThis.oDataEntity.grnHead.Supplier ??= {};
        oGbThis.oDataEntity.grnHead.Suppliercontactperson ??= {};
        oGbThis.oDataEntity.grnHead.State ??= {};
        oGbThis.oDataEntity.grnHead.TDSNature ??= {};
        oGbThis.oDataEntity.grnHead.GSTType ??= {};

        oGbThis.oDataEntity.grnHead.PoNumber.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.grnHead.PoNumber.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.grnHead.Supplier.Code = aSelectedRecords[0].SupplierId_Code;
        oGbThis.oDataEntity.grnHead.Supplier.Text = aSelectedRecords[0].SupplierId_Text;

        oGbThis.oDataEntity.grnHead.Suppliercontactperson.Code = aSelectedRecords[0].SupplierContactPersonId_Code;
        oGbThis.oDataEntity.grnHead.Suppliercontactperson.Text = aSelectedRecords[0].SupplierContactPersonId_Text;

        oGbThis.oDataEntity.grnHead.State.Code = aSelectedRecords[0].State_Code;
        oGbThis.oDataEntity.grnHead.State.Text = aSelectedRecords[0].State_Text;

        oGbThis.oDataEntity.grnHead.TDSNature.Code = aSelectedRecords[0].TDSNature_Code;
        oGbThis.oDataEntity.grnHead.TDSNature.Text = aSelectedRecords[0].TDSNature_Text;

        oGbThis.oDataEntity.grnHead.GSTType.Code = aSelectedRecords[0].GSTType_Code;
        oGbThis.oDataEntity.grnHead.GSTType.Text = aSelectedRecords[0].GSTType_Text;

        oGbThis.oDataEntity.grnHead.ShipFromAddress = aSelectedRecords[0].ShipFromAddress;
        oGbThis.oDataEntity.grnHead.BillNo = aSelectedRecords[0].BillNo;
        oGbThis.oDataEntity.grnHead.TdsPercentage = aSelectedRecords[0].TdsPercentage;


        if (aSelectedRecords[0]?.BillDate) {
          const d = new Date(aSelectedRecords[0].BillDate);
          oGbThis.oDataEntity.grnHead.BillDate =
            `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
        }

        oGbThis.oDataEntity.grnHead.Remark = aSelectedRecords[0].Remark;
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.grnHead,
          'State,Supplier,Suppliercontactperson,TDSNature',
          'State,Supplier,Suppliercontactperson,TDSNature'
        );

        sComboTargetId = 'PoNumber';
        if (aSelectedRecords[0].Code) {
          oGbThis.fetchPoDetails(aSelectedRecords[0].Code);
        }
        sComboTargetId = 'PoNumber';
        break;


      case 'SelectPONumberForGrn':
        oGbThis.oGrnDetailEmptyRecord.StockDetailsItem.Code = aSelectedRecords[0].ItemId_Code;
        oGbThis.oGrnDetailEmptyRecord.StockDetailsItem.Text = aSelectedRecords[0].ItemId_Text;

        oGbThis.oGrnDetailEmptyRecord.StockUnitDetails.Code = aSelectedRecords[0].UnitId_Code;
        oGbThis.oGrnDetailEmptyRecord.StockUnitDetails.Text = aSelectedRecords[0].UnitId_Text;

        oGbThis.oGrnDetailEmptyRecord.CostCenter.Code = aSelectedRecords[0].CostCenterId_Code;
        oGbThis.oGrnDetailEmptyRecord.CostCenter.Text = aSelectedRecords[0].CostCenterId_Text;

        oGbThis.oGrnDetailEmptyRecord.Poqty = aSelectedRecords[0].Poqty;
        oGbThis.oGrnDetailEmptyRecord.Quantity = aSelectedRecords[0].RecQuantity;
        oGbThis.oGrnDetailEmptyRecord.BalancePoqty = aSelectedRecords[0].BalancePoqty;





        oGbThis.oGrnDetailEmptyRecord.Rate = aSelectedRecords[0].PORate;
        oGbThis.oGrnDetailEmptyRecord.Amount = aSelectedRecords[0].POAmount;
        oGbThis.oGrnDetailEmptyRecord.Discount = aSelectedRecords[0].PODiscount;
        oGbThis.oGrnDetailEmptyRecord.TaxableAmount = aSelectedRecords[0].POTaxableAmount;

        oGbThis.oGrnDetailEmptyRecord.SGST = aSelectedRecords[0].POSGST;
        oGbThis.oGrnDetailEmptyRecord.CGST = aSelectedRecords[0].POCGST;
        oGbThis.oGrnDetailEmptyRecord.IGST = aSelectedRecords[0].POIGST;
        oGbThis.oGrnDetailEmptyRecord.UGST = aSelectedRecords[0].POUGST;

        oGbThis.oGrnDetailEmptyRecord.PerCGST = aSelectedRecords[0].POPerCGST;
        oGbThis.oGrnDetailEmptyRecord.PerSGST = aSelectedRecords[0].POPerSGST;
        oGbThis.oGrnDetailEmptyRecord.PerIGST = aSelectedRecords[0].POPerIGST;
        oGbThis.oGrnDetailEmptyRecord.PerUGST = aSelectedRecords[0].POPerUGST;

        oGbThis.oGrnDetailEmptyRecord.NetAmount = aSelectedRecords[0].PONetAmount;
        oGbThis.oGrnDetailEmptyRecord.HSN = aSelectedRecords[0].POHSN;

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oGrnDetailEmptyRecord,
          'StockDetailsItem,CostCenter',
          'StockDetailsItem,CostCenter'
        );

        break;




      case 'SelectSupplierForGrn':
        oGbThis.oDataEntity.grnHead.Supplier.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.grnHead.Supplier.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.grnHead.SupplierState.Code = aSelectedRecords[0].StateId;

        oGbThis.oDataEntity.grnHead.TDSNature.Code = aSelectedRecords[0].TDSNature_Code;
        oGbThis.oDataEntity.grnHead.TDSNature.Text = aSelectedRecords[0].TDSNature_Text;
        oGbThis.oDataEntity.grnHead.TdsPercentage = aSelectedRecords[0].TdsPercentage;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.grnHead, 'TDSNature', 'TDSNature');

        sComboTargetId = 'Supplier';
        break;
      case 'SelectStateForGrn':
        oGbThis.oDataEntity.grnHead.State.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.grnHead.State.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'State';
        oGbThis.recalculateAllDetailAmounts();

        break;
      case 'SelectTDSNature':
        oGbThis.oDataEntity.grnHead.TDSNature.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.grnHead.TDSNature.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TDSNature';
        //  oGbThis.calculateTDSAmount();
        oGbThis.getTotalAmount();
        break;
      case 'SelectItemForGrn':
        console.log("SelectItemForGrn called");
        if (!oGbThis.oDataEntity.grnHead.Supplier || oGbThis.oDataEntity.grnHead.Supplier.Code == -1) {
          alert("Please select Supplier first.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'StockDetailsItem', 'StockDetailsItem');
          return;
        }
        if (!oGbThis.oDataEntity.grnHead.State || oGbThis.oDataEntity.grnHead.State.Code == -1) {
          alert("Please select State first.");
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'StockDetailsItem', 'StockDetailsItem');
          return;
        }
        // if (!oGbThis.oDataEntity.grnHead.GSTType.Code || oGbThis.oDataEntity.grnHead.GSTType.Code == -1) {
        //   alert("Please select Gst Type.");
        //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'StockDetailsItem', 'StockDetailsItem');

        //   return;
        // }
        // Proceed with item selection
        console.log("Item selected:", aSelectedRecords[0].Code);
        oGbThis.oGrnDetailEmptyRecord.StockDetailsItem.Code = aSelectedRecords[0].Code;
        oGbThis.oGrnDetailEmptyRecord.StockDetailsItem.Text = aSelectedRecords[0].Text;
        // oGbThis.oGrnDetailEmptyRecord.PerCGST = aSelectedRecords[0].cgst;
        // oGbThis.oGrnDetailEmptyRecord.PerSGST = aSelectedRecords[0].sgst;
        // oGbThis.oGrnDetailEmptyRecord.PerIGST = aSelectedRecords[0].igst;
        // oGbThis.oGrnDetailEmptyRecord.PerUGST = aSelectedRecords[0].ugst;

        const gstTypeText = oGbThis.oDataEntity.grnHead?.GSTType?.Text;

        if (gstTypeText === '0% GST') {
          // 🔴 No GST applicable
          oGbThis.oGrnDetailEmptyRecord.PerCGST = 0;
          oGbThis.oGrnDetailEmptyRecord.PerSGST = 0;
          oGbThis.oGrnDetailEmptyRecord.PerIGST = 0;
          oGbThis.oGrnDetailEmptyRecord.PerUGST = 0;
        } else {
          // 🟢 Normal GST from Item Master
          oGbThis.oGrnDetailEmptyRecord.PerCGST = aSelectedRecords[0].cgst;
          oGbThis.oGrnDetailEmptyRecord.PerSGST = aSelectedRecords[0].sgst;
          oGbThis.oGrnDetailEmptyRecord.PerIGST = aSelectedRecords[0].igst;
          oGbThis.oGrnDetailEmptyRecord.PerUGST = aSelectedRecords[0].ugst;
        }

        oGbThis.oGrnDetailEmptyRecord.HSN = aSelectedRecords[0].HSN;
        oGbThis.calculateDetailAmounts();

        sComboTargetId = 'StockDetailsItem';
        break;
      case 'SelectCostCenterAdditionalcharge':
        oGbThis.oGrnDetailEmptyRecord.CostCenter.Code = aSelectedRecords[0].Code;
        oGbThis.oGrnDetailEmptyRecord.CostCenter.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CostCenter';
        break;
      //supplier contact person
      case 'SelectContactPersonForGrn':
        oGbThis.oDataEntity.grnHead.Suppliercontactperson.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.grnHead.Suppliercontactperson.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Suppliercontactperson';
        break;


      case 'SelectBankForBill':
        oGbThis.oDataEntity.grnHead.ChequeBankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.grnHead.ChequeBankLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ChequeBankLedger';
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
      case 'SelectPONumberForGrn':
        // GRN Head
        oGbThis.oDataEntity.grnHead.PoNumber = oEmptyFk;
        oGbThis.oDataEntity.grnHead.Supplier = oEmptyFk;
        oGbThis.oDataEntity.grnHead.Suppliercontactperson = oEmptyFk;
        oGbThis.oDataEntity.grnHead.State = oEmptyFk;
        oGbThis.oDataEntity.grnHead.TDSNature = oEmptyFk;

        oGbThis.oDataEntity.grnHead.ShipFromAddress = '';

        // GRN Detail form
        oGbThis.oGrnDetailEmptyRecord.StockDetailsItem = oEmptyFk;
        oGbThis.oGrnDetailEmptyRecord.StockUnitDetails = oEmptyFk;
        oGbThis.oGrnDetailEmptyRecord.CostCenter = oEmptyFk;

        oGbThis.oGrnDetailEmptyRecord.Quantity = null;
        oGbThis.oGrnDetailEmptyRecord.Rate = null;
        oGbThis.oGrnDetailEmptyRecord.Amount = null;
        oGbThis.oGrnDetailEmptyRecord.Discount = null;
        oGbThis.oGrnDetailEmptyRecord.TaxableAmount = null;
        oGbThis.oGrnDetailEmptyRecord.SGST = null;
        oGbThis.oGrnDetailEmptyRecord.CGST = null;
        oGbThis.oGrnDetailEmptyRecord.IGST = null;
        oGbThis.oGrnDetailEmptyRecord.UGST = null;
        oGbThis.oGrnDetailEmptyRecord.NetAmount = null;
        oGbThis.oGrnDetailEmptyRecord.PerCGST = null;
        oGbThis.oGrnDetailEmptyRecord.PerSGST = null;
        oGbThis.oGrnDetailEmptyRecord.PerIGST = null;
        oGbThis.oGrnDetailEmptyRecord.PerUGST = null;
        oGbThis.oGrnDetailEmptyRecord.HSN = null;

        // ✅ Clear GRN Detail List (the grid)
        oGbThis.oDataEntity.grnDetails = [];

        // ✅ Reset detail form from the original template if needed
        if (oGbThis.sGrnDetailEmptyRecord) {
          oGbThis.oGrnDetailEmptyRecord = JSON.parse(oGbThis.sGrnDetailEmptyRecord);
        }

        // ✅ Recalculate totals if applicable
        if (oGbThis.getTotalAmount) {
          oGbThis.getTotalAmount();
        }

        sFieldName = 'PoNumber';
        break;

      case 'SelectSupplierForGrn':
        oGbThis.oDataEntity.grnHead.Supplier = oEmptyFk;
        oGbThis.oDataEntity.grnHead.SupplierState = oEmptyFk;
        sFieldName = 'Supplier';
        break;

      case 'SelectStateForGrn':
        oGbThis.oDataEntity.grnHead.State = oEmptyFk;
        sFieldName = 'State';
        break;

      case 'SelectTDSNature':
        oGbThis.oDataEntity.grnHead.TDSNature = oEmptyFk;
        sFieldName = 'TDSNature';
        break;

      case 'SelectItemForGrn':
        oGbThis.oGrnDetailEmptyRecord.StockDetailsItem = oEmptyFk;
        oGbThis.oGrnDetailEmptyRecord.PerCGST = 0;
        oGbThis.oGrnDetailEmptyRecord.PerSGST = 0;
        oGbThis.oGrnDetailEmptyRecord.PerIGST = 0;
        oGbThis.oGrnDetailEmptyRecord.PerUGST = 0;
        oGbThis.oGrnDetailEmptyRecord.HSN = '';
        sFieldName = 'StockDetailsItem';
        break;

      case 'SelectCostCenterAdditionalcharge':
        oGbThis.oGrnDetailEmptyRecord.CostCenter = oEmptyFk;
        sFieldName = 'CostCenter';
        break;

      case 'SelectContactPersonForGrn':
        oGbThis.oDataEntity.grnHead.Suppliercontactperson = oEmptyFk;
        sFieldName = 'Suppliercontactperson';
        break;
    }

    // ✅ Auto-clear combo display values
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.grnHead, 'PoNumber,Supplier,Suppliercontactperson,State,TDSNature', 'PoNumber,Supplier,Suppliercontactperson,State,TDSNature');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'StockDetailsItem,StockUnitDetails,CostCenter', 'StockDetailsItem,StockUnitDetails,CostCenter');

    return oPageFkFieldsKeys;
  }

  onAddAndClearItem() {
    this.onClickAddItems();
    this.ClearList();
  }

  setupPoEnableDisableDataMatrix(): void {

    oGbSalesContractEnableDisableMatrix = {

      /* Add Item Button */
      "AddItemButton": new EnableDisableEntry(
        ControlType.Html,
        "(!oGbThis.isEditMode && !!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"
      ),

      /* PO Number */
      "PoNumber": new EnableDisableEntry(
        ControlType.TelrikJqCombo,
        "(oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length > 0) ? true : false"
      ),

      /* Delete icon */
      "delete": new EnableDisableEntry(
        ControlType.Html,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"
      ),

      /* Header fields disabled when PO selected */
      "Supplier": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "ShipFromAddress": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "BillNo": new EnableDisableEntry(ControlType.Html,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "BillDate": new EnableDisableEntry(ControlType.Html,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "Remark": new EnableDisableEntry(ControlType.Html,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "Suppliercontactperson": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "State": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "TDSNature": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "StockDetailsItem": new EnableDisableEntry(ControlType.Html,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      "CostCenter": new EnableDisableEntry(ControlType.TelrikJqCombo,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"),

      /* GST Type disabled when PO selected OR details exist */
      "GSTType": new EnableDisableEntry(
        ControlType.TelrikJqCombo,
        "((!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length > 0)) ? true : false"
      ),

      /* Edit */
      "edit": new EnableDisableEntry(
        ControlType.Html,
        "(!!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text) ? true : false"
      )
    };
  }

  processPoEnableDisableDataMatrix1(sControlId: string): boolean {

    let lRetValue: boolean = false;
    let oSpecification: EnableDisableEntry =
      oGbThis.oGbSalesContractEnableDisableMatrix[sControlId];
    let lTelrikEnableState: boolean = null;

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);

      // Telerik controls need reverse enable/disable
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        lTelrikEnableState = lRetValue ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          sControlId,
          lTelrikEnableState
        );
      }
    }

    return lRetValue;
  }

  processPoEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    const oSpecification = oGbThis.oGbSalesContractEnableDisableMatrix[sControlId];
    const isPoSelected = !!oGbThis.oDataEntity?.grnHead?.PoNumber?.Text;
    // const hasDetails = oGbThis.oDataEntity?.grnDetails?.length > 0; // check if details exist
    let oGrndetail: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails)
    //  if(oGrndetail.length>0){
    //   const isnondeletedrec =true;

    //  }
    //  else{
    //   const isnondeletedrec =false;

    //  }
    const hasDetails = oGrndetail.length > 0;
    const isnondeletedrec = hasDetails;
    switch (sControlId) {
      case 'AddItemButton':
        // Always enable button in edit mode, else disable if PO is selected
        lRetValue = !oGbThis.isEditMode && isPoSelected;
        break;
      // case 'PoNumber':
      //   // Disable PoNumber if details exist or PO selected
      //   lRetValue = isPoSelected || hasDetails;
      //   break;
      case 'PoNumber':
        lRetValue = hasDetails;
        break;
      case 'delete':
        // Disable delete icon when PO is selected
        lRetValue = isPoSelected;
        break;
      case 'Supplier':
      case 'ShipFromAddress':
      case 'BillNo':
      case 'BillDate':
      case 'Remark':
      case 'Suppliercontactperson':
      case 'State':
      case 'TDSNature':
      case 'StockDetailsItem':
        lRetValue = isPoSelected;
        break;
      case 'CostCenter':
        lRetValue = isPoSelected;
        break;
      case 'GSTType':

        // Disable header fields if PO selected OR details exist
        lRetValue = isPoSelected || hasDetails;
        break;
      case 'edit':
        lRetValue = isPoSelected;
        break;
      default:
        lRetValue = false; // Default to enabled
        break;
    }
    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        const enableState = lRetValue ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          sControlId,
          enableState
        );
      }
    }

    return lRetValue;
  }

  oGbSalesContractEnableDisableMatrix = {
    //   "PoNumber": new EnableDisableEntry(
    //     ControlType.TelrikJqCombo,
    //     "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text"
    // ),

    // "PoNumber": new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oDataEntity.grnDetails?.length > 0)"
    // ),
    "PoNumber": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length) >0"
    ),

    "Supplier": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length) >0"
    ),

    "TDSNature": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length) >0"
    ),

    "Suppliercontactperson": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length) >0"
    ),

    "State": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length) >0"
    ),

    // "StockDetailsItem": new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oDataEntity.grnDetails?.length > 0)"
    // ),
    // "CostCenter": new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oDataEntity.grnDetails?.length > 0)"
    // ),
    "StockDetailsItem": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text  ||  oGbThis.oDataEntity.grnHead.GSTType.Code == -1 "
    ),

    "CostCenter": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text"
    ),

    "GSTType": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "!!oGbThis.oDataEntity.grnHead.PoNumber?.Text || (oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.grnDetails).length) >0"
    ),



  };

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.grnHead);
  }

  onClickBackToGrnViewList(oEvent: any) {
    let sRoutePath: string = "GRNViewlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }




  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'ITEM_Unit':
        const ITEM_Unit = oGbThis.oAppDataLists.ITEM_Unit.find(
          (option) => option.Code === oGbThis.oGrnDetailEmptyRecord.StockUnitDetails.Code
        );

        if (ITEM_Unit) {
          const detail = oGbThis.oGrnDetailEmptyRecord;
          detail.StockUnitDetails.Text = ITEM_Unit.Text;

          const unitText = ITEM_Unit.Text?.trim().toLowerCase();
          const qty = parseFloat(detail.Quantity) || 0;
          const rate = parseFloat(detail.Rate) || 0;

          // 👉 Business Logic
          if (unitText === 'flat') {
            // Flat: Amount = Rate (do not modify Quantity)
            detail.Amount = rate;
          } else {
            // Other units: Amount = Quantity * Rate
            detail.Amount = qty * rate;
          }

          // Recalculate taxable and net amounts if function exists
          if (typeof oGbThis.calculateDetailAmounts === 'function') {
            oGbThis.calculateDetailAmounts();
          }
        }
        break;

      case 'ITEM_NATURE':
        const ITEM_NATURE = oGbThis.oAppDataLists.ITEM_NATURE.find(
          (option) => option.Code === oGbThis.oDataEntity.grnHead.ItemNature.Code
        );
        if (ITEM_NATURE) {
          oGbThis.oDataEntity.grnHead.ItemNature.Text = ITEM_NATURE.Text;
        }
        console.log(
          'POStatusId',
          oGbThis.oDataEntity.grnHead.ItemNature.Code,
          oGbThis.oDataEntity.grnHead.ItemNature.Text
        );
        break;

      case 'GST_TYPE':
        const GST_TYPE = oGbThis.oAppDataLists.GST_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.grnHead.GSTType.Code
        );
        if (GST_TYPE) {
          oGbThis.oDataEntity.grnHead.GSTType.Text = GST_TYPE.Text;
        }
        // const emptyFk: ObjectReference = { Code: '-1', Text: null };
        // oGbThis.oDetailEmptyRecord.ItemMasterRowId = emptyFk;

        // oGbThis.oComboDialogService.autoPopulateComboTexts(
        //   oGbThis.oDetailEmptyRecord,
        //   'ItemMasterRowId',
        //   'ItemMasterRowId'
        // );
        // 🔁 Recalculate ALL items when GST Type changes
        oGbThis.recalculateAllDetailAmounts();
        break;
      default:
        break;
    }
  }





  getFilteredItem() {
    return oGbThis.oAppDataLists.ITEM_Unit.filter(option => option.Text !== 'Kg' && option.Text !== 'Pound' && option.Text !== 'Tonnes' && option.Text !== 'Km' && option.Text !== 'Miles' && option.Text !== 'Liters' && option.Text !== 'Volume CFT');
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.grnDetails);
    oGbThis.calculateTDSAmount();
    oGbThis.getTotalAmount();
    const hasNonDeletedDetails =
      "oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(" +
      "oGbThis.oDataEntity.grnDetails).length > 0";

    console.log(
      'deleted length',
      oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
        oGbThis.oDataEntity.grnDetails
      ).length
    );
  }



  onClickGoToGrnEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "GRNEntry";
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



  onApproveReject(status: 'Approved' | 'Rejected'): void {
    // store previous value
    this.previousIsFinal = this.oDataEntity.grnHead.IsFinal ?? 0;

    // mark final ONLY on button click
    this.oDataEntity.grnHead.IsFinal = 1;

    // call save
    this.SaveEntity(null, status);
  }
  private revertIsFinal(): void {
    this.oDataEntity.grnHead.Stockstatus.Code = 999539048;
    this.oDataEntity.grnHead.Stockstatus.Text = 'Initiated';
    this.oDataEntity.grnHead.IsFinal = this.previousIsFinal;
  }


  isSubmitting: boolean = false;


  SaveEntity(oEvent: any, status?: string): void {

    if (this.isSubmitting) return;

    /* -------- STATUS SET -------- */
    // if (status === 'Approved') {
    //   this.oDataEntity.grnHead.Stockstatus.Code = 999539051;
    //   this.oDataEntity.grnHead.Stockstatus.Text = 'Approved';
    // }
    // else if (status === 'Rejected') {
    //   this.oDataEntity.grnHead.Stockstatus.Code = 999539049;
    //   this.oDataEntity.grnHead.Stockstatus.Text = 'Rejected';
    // }


    if (status === 'Approved') {
      const approvedStatus = oGbThis.oAppDataLists.PO_STATUS.find(
        (x: any) => x.Text === 'Approved'
      );

      if (approvedStatus) {
        oGbThis.oDataEntity.grnHead.Stockstatus.Code = approvedStatus.Code;
        oGbThis.oDataEntity.grnHead.Stockstatus.Text = approvedStatus.Text;
      }
    }
    else if (status === 'Rejected') {
      const rejectedStatus = oGbThis.oAppDataLists.PO_STATUS.find(
        (x: any) => x.Text === 'Rejected'
      );

      if (rejectedStatus) {
        oGbThis.oDataEntity.grnHead.Stockstatus.Code = rejectedStatus.Code;
        oGbThis.oDataEntity.grnHead.Stockstatus.Text = rejectedStatus.Text;
      }
    }
    /* -------- CONFIRM MESSAGE -------- */
    let confirmMsg = 'Are you sure you want to Save Entry?';

    if (status === 'Approved') {
      confirmMsg = 'Are you sure you want to Approve Entry?';
    }
    else if (status === 'Rejected') {
      confirmMsg = 'Are you sure you want to Reject Entry?';
    }

    /* -------- VALIDATION -------- */
    const invalidField = this.validateForm();
    if (invalidField) {
      this.revertIsFinal();
      this.oUxMsgService.showUxMessage(
        MsgType.Error,
        `${invalidField}.`,
        this
      );
      return;
    }

    if (!confirm(confirmMsg)) {
      this.revertIsFinal();
      return;
    }

    this.isSubmitting = true;

    /* -------- API CALL -------- */
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveEntityGraph',
      { DataEntity: JSON.stringify(this.oDataEntity) },
      true,
      (oApiResponse: any) => {

        if (oApiResponse.Result < 0) {
          this.revertIsFinal();
          this.oUxMsgService.showUxMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            this
          );
          this.isSubmitting = false;
          return;
        }

        const updatedRowId = oApiResponse.DataOutPackets?.DocRowId;
        const statusMsg = oApiResponse.DataOutPackets?.StatusMsg;

        /* -------- SUCCESS MESSAGE LOGIC -------- */
        let dialogTitle = 'Save Status';
        let dialogMessage = statusMsg || 'Saved Successfully!';

        if (status === 'Approved') {
          dialogTitle = 'Approval';
          dialogMessage = 'Entry Approved Successfully!';
        }
        else if (status === 'Rejected') {
          dialogTitle = 'Rejection';
          dialogMessage = 'Entry Rejected Successfully!';
        }

        oGbThis.oComboDialogService
          .openInfoDialog('Success', dialogTitle, dialogMessage, ['ok'])
          .afterClosed()
          .subscribe(() => {

            const isNewMode = (sGbEntityRowId === '-1');

            if (isNewMode) {

              sGbEntityRowId = '-1';
              oGbThis.oRouter
                .navigateByUrl('/poc', { skipLocationChange: true })
                .then(() => {
                  oGbThis.oRouter.navigate(
                    ['/GRNEntry'],
                    {
                      queryParams: {
                        EntityRowId: '-1',
                        LegacySessionId: sGbLegacySessionId
                      }
                    }
                  );
                });

            } else {

              sGbEntityRowId = updatedRowId;
              oGbThis.oRouter
                .navigateByUrl('/poc', { skipLocationChange: true })
                .then(() => {
                  oGbThis.oRouter.navigate(
                    ['/GRNEntry'],
                    {
                      queryParams: {
                        EntityRowId: updatedRowId,
                        LegacySessionId: sGbLegacySessionId
                      }
                    }
                  );
                });
            }
          });

        oGbThis.isSubmitting = false;
      }
    );
  }
  isSubmitting1: boolean = false;
  SaveEntity1(oEvent: any, status?: string): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    /* ---------------- STATUS SET ---------------- */
    // if (status === 'Approved') {
    //   oGbThis.oDataEntity.grnHead.Stockstatus.Code = 999539051;
    //   oGbThis.oDataEntity.grnHead.Stockstatus.Text = 'Approved';
    // }
    // else if (status === 'Rejected') {
    //   oGbThis.oDataEntity.grnHead.Stockstatus.Code = 999539049;
    //   oGbThis.oDataEntity.grnHead.Stockstatus.Text = 'Rejected';
    // }
    oGbThis.isSubmitting = true;
    oGbThis.oDataEntity.grnHead.CreatedIp = oGbThis.oLocalIP;
    oGbThis.oDataEntity.grnHead.UpdatedIp = oGbThis.oLocalIP;
    const sUserEntryEntityGraph = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets = { DataEntity: sUserEntryEntityGraph };
    const sContext = 'saveEntityGraph';
    /* ---------------- VALIDATION ---------------- */
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false; oGbThis.oUxMsgService.showUxMessage(
        MsgType.Error, `${invalidField}.`, oGbThis);
      return;
    }
    if (!confirm('Are you sure you want to Save Entry?')) {
      oGbThis.isSubmitting = false;
      return;
    }
    /* ---------------- API CALL ---------------- */
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          oGbThis.oUxMsgService.showUxMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,
            oGbThis
          );
          oGbThis.isSubmitting = false;
          return;
        }
        const updatedRowId = oApiResponse.DataOutPackets?.DocRowId;
        const statusMsg = oApiResponse.DataOutPackets?.StatusMsg;
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMsg, ['ok'])
          .afterClosed()
          .subscribe(() => {
            const isNewMode = (sGbEntityRowId === '-1');
            if (isNewMode) {
              // ✅ Reset to NEW MODE
              sGbEntityRowId = '-1';
              oGbThis.oRouter
                .navigateByUrl('/poc', { skipLocationChange: true })
                .then(() => {
                  oGbThis.oRouter.navigate(
                    ['/GRNEntry'], {
                    queryParams: {
                      EntityRowId: '-1',
                      LegacySessionId: sGbLegacySessionId
                    }
                  }
                  );
                });

            } else {
              // ✅ EDIT MODE
              sGbEntityRowId = updatedRowId;
              oGbThis.oRouter
                .navigateByUrl('/poc', { skipLocationChange: true })
                .then(() => {
                  oGbThis.oRouter.navigate(
                    ['/GRNEntry'],
                    {
                      queryParams: {
                        EntityRowId: updatedRowId,
                        LegacySessionId: sGbLegacySessionId
                      }
                    }
                  );
                });
            }
          });
        oGbThis.isSubmitting = false;
      }
    );
  }








  //new
  openEditRecord(RowId: number) {
    const recordToEdit = oGbThis.oDataEntity.grnDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      // Deep copy to avoid reference issues
      oGbThis.oGrnDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));

      // ✅ Ensure RowId is preserved for update logic
      oGbThis.oGrnDetailEmptyRecord.RowId = recordToEdit.RowId;

      // Populate combo / lookup texts
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oGrnDetailEmptyRecord,
        'StockDetailsItem',
        'StockDetailsItem'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oGrnDetailEmptyRecord,
        'CostCenter',
        'CostCenter'
      );

      // Mark edit mode
      oGbThis.isEditMode = true;

      ManageMsgPanel.showScreenMessage(
        'success',
        'Selected record is open, data can be modified',
        oGbThis
      );
    } else {
      console.error('Record not found with RowId:', RowId);
    }
    // 🔹 Recalculate totals
    this.getTotalAmount();
  }



  validateForm(): string {
    const requiredFields = [
      // { value: oGbThis.oDataEntity.grnHead?.PoNumber?.Code, name: 'PO Number' },
      { value: oGbThis.oDataEntity.grnHead?.Supplier?.Code, name: 'Supplier' },
      { value: oGbThis.oDataEntity.grnHead?.TDSNature?.Code, name: 'TdsNature' },
      //{ value: oGbThis.oDataEntity.grnHead?.BillNo, name: 'Supplier Bill No' },
      { value: oGbThis.oDataEntity.grnHead?.State?.Code, name: 'State' },
      { value: oGbThis.oDataEntity.grnHead?.PaymentMode?.Code, name: 'Payment Mode' }

    ];

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');
    // ✅ CONDITIONAL VALIDATION
    const billNo = oGbThis.oDataEntity.grnHead?.BillNo;
    const poNumber = oGbThis.oDataEntity.grnHead?.PoNumber?.Code;
    if (!poNumber || poNumber === '-1') {
      if (!billNo) {
        messages += `Supplier Bill No, `;
      }
    }
    // 🔹 Item list validation (always compulsory)
    const details = oGbThis.oDataEntity.grnDetails;
    // ✅ Added active record filtering (DBAction !== 3)
    const activeDetails = Array.isArray(details) ? details.filter(d => d.DataState?.DBAction !== 3) : [];

    if (!Array.isArray(activeDetails) || activeDetails.length === 0) {
      messages += 'Please select At least one valid record is required in the details list, ';
    } else {
      // Validate each item's Quantity, Rate, and Discount
      activeDetails.forEach((item, index) => {
        const qty = parseFloat(item.Quantity);
        const rate = parseFloat(item.Rate);
        const discount = parseFloat(item.Discount) || 0;
        const baseAmount = (qty || 0) * (rate || 0);


        if (!qty || qty <= 0) {
          messages += `Quantity (Item ${index + 1}), `;
        }
        if (!rate || rate <= 0) {
          messages += `Rate (Item ${index + 1}), `;
        }
        if (discount > baseAmount) {
          messages += `Discount is greater than Amount (Item ${index + 1}), `;
        }
      });
    }

    // Rounding Amount negative limit check
    const roundingAmount = parseFloat(oGbThis.oDataEntity.RoundingAmount || '0');
    const totalAmount = oGbThis.totalAmount || 0;
    if (roundingAmount < 0 && Math.abs(roundingAmount) > totalAmount) {
      messages += `Rounding Amount exceeds total, `;
    }

    // 🔹 Validate GRN Date (past, but within financial year)
    const grnDateStr = oGbThis.oDataEntity.grnHead?.GRNDate;
    if (grnDateStr) {
      const grnDate = new Date(grnDateStr);
      const today = new Date();
      const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1); // April 1

      if (grnDate > today) {
        messages += `GRN Date is in the future, `;
      }
      if (grnDate < fyStart) {
        messages += `GRN Date not within current financial year, `;
      }
    } else {
      messages += `GRN Date, `;
    }



    // 🔹 Clean up trailing comma
    messages = messages.replace(/,\s*$/, '');

    return messages ? `valid or required fields(${messages})` : '';
  }


  validateDetailRecord(): string {
    const record = oGbThis.oGrnDetailEmptyRecord;
    const requiredFields = [
      { value: oGbThis.oDataEntity.grnHead?.Supplier?.Code, name: 'Supplier' },
      { value: oGbThis.oDataEntity.grnHead?.State?.Code, name: 'State' },
      { value: oGbThis.oDataEntity.grnHead?.GSTType?.Code, name: 'GstType' },
      { value: record?.StockDetailsItem?.Text, name: 'Item' },
      { value: record?.StockUnitDetails?.Code, name: 'Unit' },
    ];
    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1') {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    messages = messages.replace(/,\s*$/, '');
    return messages ? `Valid or required fields (${messages})` : '';
  }

  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGrnDetailEmptyRecord)) {
      // sLoadMsg = "Please enter part details";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    else {
      //sLoadMsg = "Selected record is open, data can be modified";
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oGrnDetailEmptyRecord = JSON.parse(oGbThis.sGrnDetailEmptyRecord);

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'StockDetailsItem', 'StockDetailsItem');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'CostCenter', 'CostCenter');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'CostCenter', 'CostCenter');

    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGrnDetailEmptyRecord, 'CostCenter', 'CostCenter');



  }

  onClickAddItems() {
    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(
        MsgType.Error,
        `${invalidField}. `,
        oGbThis
      );
      return;
    }

    const detail = oGbThis.oGrnDetailEmptyRecord;

    // 🔁 ADD / UPDATE LOGIC (UNCHANGED)
    const existingIndex = this.oDataEntity.grnDetails.findIndex(
      (record) => record.RowId === detail.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...detail };
      newRecord.RowId =
        newRecord.RowId || this.oDataEntity.grnDetails.length + 1;
      this.oDataEntity.grnDetails.push(newRecord);
    } else {
      const qty =
        detail.Quantity === null ||
          detail.Quantity === undefined ||
          detail.Quantity === ''
          ? NaN
          : Number(detail.Quantity);

      const baseBalance = detail._baseBalance;
      const enteredQty = isNaN(qty) ? 0 : qty;

      //  DO NOT AUTO-RESET Quantity
      if (oGbThis.oDataEntity.grnHead.PoNumber.Code != '-1') {
        if (enteredQty > baseBalance) {
          oGbThis.oUxMsgService.showUxMessage(
            MsgType.Error,
            'Quantity exceeds PO balance',
            oGbThis
          );
          return;
        }
      }
      if (oGbThis.oDataEntity.grnHead.PoNumber.Code != '-1') {
        detail.BalancePoqty = +(baseBalance - enteredQty).toFixed(2);
      }
      this.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      this.oDataEntity.grnDetails[existingIndex] = { ...detail };
    }

    // Clear form
    this.oGrnDetailEmptyRecord = JSON.parse(this.sGrnDetailEmptyRecord);
    this.getTotalAmount();

    // ✅ RESET EDIT MODE AFTER SAVE
    this.isEditMode = false;
  }

  totalAmount: number = 0;
  grandTotalAmount: number = 0;


  calculateDetailAmounts1() {
    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      return;
    }
    const detail = oGbThis.oGrnDetailEmptyRecord;
    // const qty = parseFloat(detail.Quantity) || 0;
    // const rate = parseFloat(detail.Rate) || 0;
    // const detail = oGbThis.oGrnDetailEmptyRecord;

    const qty =
      detail.Quantity !== null &&
        detail.Quantity !== undefined &&
        detail.Quantity !== ''
        ? Number(detail.Quantity)
        : 0;

    const rate =
      detail.Rate !== null &&
        detail.Rate !== undefined &&
        detail.Rate !== ''
        ? Number(detail.Rate)
        : 0;

    const discountAmount = parseFloat(detail.Discount) || 0;

    const tcsAmount = parseFloat(detail.Tcs) || 0;
    // --- Determine selected unit text reliably (look up by Code if possible) ---
    let unitText = '';
    if (oGbThis.oAppDataLists && Array.isArray(oGbThis.oAppDataLists.ITEM_Unit)) {
      const unitOption = oGbThis.oAppDataLists.ITEM_Unit.find(
        (u: any) => u.Code === detail.StockUnitDetails?.Code
      );
      unitText = (unitOption?.Text || detail.StockUnitDetails?.Text || '').toString().trim().toLowerCase();
    } else {
      unitText = (detail.StockUnitDetails?.Text || '').toString().trim().toLowerCase();
    }

    // --- Base amount logic: Flat => amount = rate (do NOT change qty),
    //     otherwise amount = qty * rate ---
    let baseAmount = 0;
    if (unitText === 'flat') {
      baseAmount = rate; // amount equals rate, keep quantity unchanged
    } else {
      baseAmount = qty * rate || 0;
    }
    if (oGbThis.oDataEntity.grnHead.PoNumber.Code == '-1') {
      oGbThis.oGrnDetailEmptyRecord.Amount = baseAmount;
      oGbThis.oGrnDetailEmptyRecord.Quantity = qty;
      oGbThis.oGrnDetailEmptyRecord.Rate = rate;
    }
    // taxable & taxes
    const taxableAmount = baseAmount - discountAmount;
    detail.TaxableAmount = +(taxableAmount.toFixed(2));
    const cgstPercent = parseFloat(detail.PerCGST) || 0;
    const sgstPercent = parseFloat(detail.PerSGST) || 0;
    const igstPercent = parseFloat(detail.PerIGST) || 0;
    const ugstPercent = parseFloat(detail.PerUGST) || 0;

    if (oGbThis.oDataEntity.grnHead.SupplierState.Code == oGbThis.oDataEntity.grnHead.State.Code) {
      detail.CGST = +(taxableAmount * cgstPercent / 100);
      detail.SGST = +(taxableAmount * sgstPercent / 100);
      detail.IGST = 0;
      detail.UGST = 0;
    } else {
      detail.CGST = 0;
      detail.SGST = 0;
      detail.IGST = +(taxableAmount * igstPercent / 100);
      detail.UGST = 0;
    }

    // final amounts
    detail.Amount = +(baseAmount.toFixed(2));
    // detail.NetAmount = +((taxableAmount + detail.CGST + detail.SGST + detail.IGST + detail.UGST+detail.tcsAmount).toFixed(2));

    detail.NetAmount = +(
      taxableAmount +
      detail.CGST +
      detail.SGST +
      detail.IGST +
      detail.UGST +
      tcsAmount
    ).toFixed(2);


    const poQty = parseFloat(detail.Poqty) || 0;

    // 🔒 freeze base balance once
    if (detail._baseBalance === undefined) {
      detail._baseBalance =
        parseFloat(detail.BalancePoqty ?? detail.Quantity) || poQty;
    }

    const baseBalance = detail._baseBalance;

    let enteredQty = parseFloat(detail.Quantity) || 0;

    // validation
    if (enteredQty > baseBalance) {
      enteredQty = baseBalance;
      detail.Quantity = baseBalance;
    }

    // ✅ always calculate from base
    detail.BalancePoqty = +(baseBalance - enteredQty).toFixed(2);


  }

  calculateDetailAmounts() {
    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      oGbThis.oUxMsgService.showUxMessage(
        MsgType.Error,
        `${invalidField}.`,
        oGbThis
      );
      return;
    }

    const detail = oGbThis.oGrnDetailEmptyRecord;

    // 🔒 SAFE READ (never force-write back to ngModel fields)
    const qty =
      detail.Quantity === null ||
        detail.Quantity === undefined ||
        detail.Quantity === ''
        ? NaN
        : Number(detail.Quantity);

    const rate =
      detail.Rate === null ||
        detail.Rate === undefined ||
        detail.Rate === ''
        ? NaN
        : Number(detail.Rate);

    const safeQty = isNaN(qty) ? 0 : qty;
    const safeRate = isNaN(rate) ? 0 : rate;

    const discountAmount = parseFloat(detail.Discount) || 0;
    const tcsAmount = parseFloat(detail.Tcs) || 0;

    // --- Determine selected unit text safely ---
    let unitText = '';
    if (oGbThis.oAppDataLists && Array.isArray(oGbThis.oAppDataLists.ITEM_Unit)) {
      const unitOption = oGbThis.oAppDataLists.ITEM_Unit.find(
        (u: any) => u.Code === detail.StockUnitDetails?.Code
      );
      unitText = (
        unitOption?.Text ||
        detail.StockUnitDetails?.Text ||
        ''
      )
        .toString()
        .trim()
        .toLowerCase();
    } else {
      unitText = (detail.StockUnitDetails?.Text || '')
        .toString()
        .trim()
        .toLowerCase();
    }

    // --- Base amount calculation ---
    let baseAmount = 0;
    if (unitText === 'flat') {
      baseAmount = safeRate;
    } else {
      baseAmount = safeQty * safeRate;
    }

    // ❌ DO NOT TOUCH Quantity / Rate HERE (ngModel owns them)
    if (oGbThis.oDataEntity.grnHead.PoNumber.Code === '-1') {
      detail.Amount = +(baseAmount.toFixed(2));
    }

    // --- Taxable amount ---
    const taxableAmount = baseAmount - discountAmount;
    detail.TaxableAmount = +(taxableAmount.toFixed(2));

    const cgstPercent = parseFloat(detail.PerCGST) || 0;
    const sgstPercent = parseFloat(detail.PerSGST) || 0;
    const igstPercent = parseFloat(detail.PerIGST) || 0;
    const ugstPercent = parseFloat(detail.PerUGST) || 0;

    if (
      oGbThis.oDataEntity.grnHead.SupplierState.Code ===
      oGbThis.oDataEntity.grnHead.State.Code
    ) {
      detail.CGST = +(taxableAmount * cgstPercent / 100);
      detail.SGST = +(taxableAmount * sgstPercent / 100);
      detail.IGST = 0;
      detail.UGST = 0;
    } else {
      detail.CGST = 0;
      detail.SGST = 0;
      detail.IGST = +(taxableAmount * igstPercent / 100);
      detail.UGST = 0;
    }

    // --- Final amount ---
    detail.Amount = +(baseAmount.toFixed(2));
    detail.NetAmount = +(
      taxableAmount +
      detail.CGST +
      detail.SGST +
      detail.IGST +
      detail.UGST +
      tcsAmount
    ).toFixed(2);

    const poQty = parseFloat(detail.Poqty) || 0;

    if (detail._baseBalance === undefined) {
      detail._baseBalance =
        parseFloat(detail.BalancePoqty ?? detail.Quantity) || poQty;
    }

    const baseBalance = detail._baseBalance;
    const enteredQty = isNaN(qty) ? 0 : qty;

    //  DO NOT AUTO-RESET Quantity
    if (oGbThis.oDataEntity.grnHead.PoNumber.Code != '-1') {
      if (enteredQty > baseBalance) {
        oGbThis.oUxMsgService.showUxMessage(
          MsgType.Error,
          'Quantity exceeds PO balance',
          oGbThis
        );
        return;
      }
    }
    if (oGbThis.oDataEntity.grnHead.PoNumber.Code != '-1') {
      detail.BalancePoqty = +(baseBalance - enteredQty).toFixed(2);
    }
  }


  // calculateTDSAmount(): void {
  //   const head = oGbThis.oDataEntity.grnHead;
  //   const details = oGbThis.oDataEntity.grnDetails || [];
  //   const tdsOptionText = head.TDSNature?.Text || '';

  //   let tdsPercentMatch = tdsOptionText.match(/(\d+(\.\d+)?)%/);
  //   let tdsPercent = tdsPercentMatch ? parseFloat(tdsPercentMatch[1]) : 0;

  //   let totalTaxableAmount = 0;

  //   details.forEach(detail => {
  //     const qty = parseFloat(detail.Quantity) || 0;
  //     const rate = parseFloat(detail.Rate) || 0;
  //     const discount = parseFloat(detail.Discount) || 0;
  //     const base = qty * rate;
  //     const taxable = base - discount;

  //     totalTaxableAmount += taxable;
  //   });

  //   const tdsAmount = (totalTaxableAmount * tdsPercent) / 100;
  //   head.TotalTDS = +tdsAmount.toFixed(2);

  //   // // 🔁 Recalculate totals after applying TDS
  //   // oGbThis.getTotalAmount();
  // }


  calculateTDSAmount(): void {

  const head = oGbThis.oDataEntity.grnHead;
  const details = oGbThis.oDataEntity.grnDetails || [];

  const tdsPercent = Number(head.TdsPercentage) || 0;

  let totalTaxableAmount = 0;

  details.forEach(detail => {

    const qty = parseFloat(detail.Quantity) || 0;
    const rate = parseFloat(detail.Rate) || 0;
    const discount = parseFloat(detail.Discount) || 0;

    const base = qty * rate;
    const taxable = base - discount;

    totalTaxableAmount += taxable;
  });

  const tdsAmount = (totalTaxableAmount * tdsPercent) / 100;

  head.TotalTDS = parseFloat(tdsAmount.toFixed(2));
}

  getTotalAmount(): number {
    const head = oGbThis.oDataEntity?.grnHead;
    const details = oGbThis.oDataEntity?.grnDetails || [];

    if (!head) {
      return 0;
    }

    let totalAmount = 0;
    let totalDiscount = 0;
    let totalCGST = 0;
    let totalSGST = 0;
    let totalIGST = 0;
    let totalUGST = 0;
    let totalTCS = 0;

    details.forEach(detail => {
      if (detail.DataState.DBAction === 3) {
        return; // Skip deleted records
      }

      // const qty = parseFloat(detail.Quantity) || 0;
      // const rate = parseFloat(detail.Rate) || 0;
      const base = parseFloat(detail.Amount) || 0; // 🔥 ONLY CHANGE
      const discountAmt = parseFloat(detail.Discount) || 0;
      const sgstAmt = parseFloat(detail.SGST) || 0;
      const cgstAmt = parseFloat(detail.CGST) || 0;
      const igstAmt = parseFloat(detail.IGST) || 0;
      const ugstAmt = parseFloat(detail.UGST) || 0;
      const tcsAmt = parseFloat(detail.Tcs) || 0;
      const taxableAmt = base - discountAmt;

      totalAmount += base;
      totalDiscount += discountAmt;
      totalCGST += cgstAmt;
      totalSGST += sgstAmt;
      totalIGST += igstAmt;
      totalUGST += ugstAmt;
      totalTCS += tcsAmt;
    });

    head.TotalDiscount = +totalDiscount.toFixed(2);
    head.TotalCGST = +totalCGST.toFixed(2);
    head.TotalSGST = +totalSGST.toFixed(2);
    head.TotalIGST = +totalIGST.toFixed(2);
    head.TotalUGST = +totalUGST.toFixed(2);
    head.TotalAmount = +totalAmount.toFixed(2);
    head.TotalTcs = +totalTCS.toFixed(2);

    oGbThis.calculateTDSAmount();
    const totalTDS = parseFloat(head.TotalTDS ?? '0') || 0;
    const roundingAmount = parseFloat(oGbThis.oDataEntity?.grnHead.RoundingAmount ?? '0') || 0;

    oGbThis.grandTotalAmount = totalAmount - totalDiscount + totalCGST + totalSGST + totalIGST + totalUGST - totalTDS - totalTCS + roundingAmount;


    // ✅ ONLY CHANGE: skip GST addition when GST Type is RCM OR 0% GST
    // const gstCode = head.GSTType?.Code;
    // const isSkipGST = gstCode === '999539040' || gstCode === '999539042';
    const gstTypeText = head.GSTType?.Text || '';
    const isSkipGST = gstTypeText === 'RCM' || gstTypeText === '0% GST';

    oGbThis.grandTotalAmount =
      totalAmount - totalDiscount
      + (isSkipGST ? 0 : (totalCGST + totalSGST + totalIGST + totalUGST))
      - totalTDS
      + totalTCS
      + roundingAmount;

    if (typeof oGbThis.grandTotalAmount === 'number') {
      head.GrandAmount = +oGbThis.grandTotalAmount.toFixed(2);
    } else {
      console.error("grandTotalAmount is not a number", oGbThis.grandTotalAmount);
      head.GrandAmount = 0;
    }

    oGbThis.totalAmount = totalAmount;

    return oGbThis.grandTotalAmount;
  }


  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.grnHead?.IsDisable);
    //console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }

  recalculateAllDetailAmounts(): void {
    const details = oGbThis.oDataEntity?.grnDetails || [];

    details.forEach(detail => {
      if (detail.DataState?.DBAction === 3) {
        return; // skip deleted
      }

      // 🔁 reuse existing logic
      oGbThis.calculateDetailAmounts();
    });

    // recalc header totals
    oGbThis.getTotalAmount();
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









