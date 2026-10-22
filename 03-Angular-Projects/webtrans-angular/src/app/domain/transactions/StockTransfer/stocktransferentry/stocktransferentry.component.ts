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

let sGbComponentId = 'LGT_STOCKTRANSFER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let oGbLhsEnableDisableDataMatrix: any = {};
let ManageGdmSummary: any = {};


@Component({
  selector: 'app-stocktransferentry',
  templateUrl: './stocktransferentry.component.html',
  styleUrls: ['./stocktransferentry.component.css']
})
export class StocktransferentryComponent implements OnInit {
  @ViewChildren('ToBranch,FromBranch,VehiclertoNo,VehicleType,VehicleVendor,btnSelectLrListAvailableForSTockTransfer', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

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
  DetailEmptyRecord: any = {};
  StockChargesEmptyRecord: any = {};
  stocktransferCharges: any = {};
  totalAmount: number = 0;
  advanceAmount: number = 0;
  balanceAmount: number = 0;

  //sPageSource: string = 'TRANSFER';
  lPageSource: boolean = false;
  lHideSaveAndAddNew: boolean = false;
  lHideReceiveButton: boolean = false;
lIsNewMode: boolean = false;


  // ngOnInit(): void {
  //   oGbThis = this;
  //   oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
  //     sGbEntityRowId = oParams['EntityRowId'];
  //     sGbLegacySessionId = oParams['LegacySessionId'];
  //     oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
  //     oGbThis.getEntryPageData();

  //   });
  // }




  // ngOnInit(): void {
  //   oGbThis = this;

  //   oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
  //     sGbEntityRowId = oParams['EntityRowId'];
  //     sGbLegacySessionId = oParams['LegacySessionId'];

  //     oGbThis.sPageSource = oParams['PageSource'] || 'TRANSFER';

  //     // 🔹 Hide Save & Add New when coming from RECEIVE
  //     oGbThis.lHideSaveAndAddNew = (oGbThis.sPageSource === 'RECEIVE');

  //     // 🔹 Hide Receive button when coming from TRANSFER (New + Edit)
  //     oGbThis.lHideReceiveButton = (oGbThis.sPageSource === 'TRANSFER');

  //     oGbThis.Currentdatetime =
  //       oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

  //     oGbThis.getEntryPageData();
  //   });
  // }
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
  oGbThis.lIsNewMode = (!sGbEntityRowId || sGbEntityRowId === '-1');

      sGbLegacySessionId = oParams['LegacySessionId'];
      const pageSourceParam = oParams['PageSource'];
      // -------------------------------
      // PageSource mapping (0 / 1)
      // -------------------------------
      if (pageSourceParam === 'RECEIVE') {
        oGbThis.lPageSource = true;   // 1 → RECEIVE
      } else {
        oGbThis.lPageSource = false;  // 0 → TRANSFER
      }
      // -------------------------------
      // UI control logic
      // -------------------------------
      oGbThis.lHideSaveAndAddNew = (oGbThis.lPageSource === true);
      oGbThis.lHideReceiveButton = (oGbThis.lPageSource === false);
      oGbThis.Currentdatetime =oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData();
    });
  }


  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "BILL_RECEIPT_TYPES,DEDUCTION_REASON,LGT_RECEIPT_PRINT_URL",
      "EntityRowId": sGbEntityRowId
    }
    oGbThis.oRestApiService.getPostApiResponse('LGT_STOCKTRANSFER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oDataEntity.stocktransferHead.PageSource = oGbThis.lPageSource;

      console.log("Data", oGbThis.oDataEntity);
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.StockTransferDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      console.log("DetailEmptyRecord", oGbThis.sDetailEmpty)


      oGbThis.sstockcharges = oApiResponse.DataOutPackets["StockChargesEmptyRecord"];
      oGbThis.StockTransferChargesEmptyRecord = JSON.parse(oGbThis.sstockcharges);
      console.log("StockChargesEmptyRecord", oGbThis.sstockcharges)
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.StockChargesEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)

      // oGbThis.oDataEntity.stocktransferHead.FromBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      // oGbThis.oDataEntity.stocktransferHead.FromBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

      // SET PAGE SOURCE
      oGbThis.oDataEntity.stocktransferHead.PageSource = oGbThis.lPageSource;

      /* -------------------------------------------------
         SET FROM BRANCH BASED ON MODE
      --------------------------------------------------*/

      // ✔ NEW / TRANSFER MODE
      if (sGbEntityRowId === '-1' && oGbThis.lPageSource === false) {
        oGbThis.oDataEntity.stocktransferHead.FromBranch.Code =
          oGbThis.oLogisticSessionData.LoginBranch.Code;

        oGbThis.oDataEntity.stocktransferHead.FromBranch.Text =
          oGbThis.oLogisticSessionData.LoginBranch.Text;
      }

      // ✔ RECEIVE MODE → DO NOTHING (keep DB value)
      // else block intentionally empty


      oGbThis.calculateTotalAmount();
      oGbThis.calculateSummary();


      if (sGbEntityRowId === '-1') {
        oGbThis.oDataEntity.stocktransferHead.TransferDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.stocktransferHead.TransferDate);
        oGbThis.oDataEntity.stocktransferHead.ReceiveDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.stocktransferHead.ReceiveDate);

        ManageMsgPanel.showScreenMessage('info', ' Please enter data to create new entry', oGbThis);
      }
      else {
        oGbThis.oDataEntity.stocktransferHead.TransferDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.stocktransferHead.TransferDate);
        oGbThis.oDataEntity.stocktransferHead.ReceiveDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.stocktransferHead.ReceiveDate);

        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);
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

    oGbThis.calculateTotalAmount();

  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.stocktransferHead)) {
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
      case 'SelectStockTransferToBranch':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectStockTransferFromBranch':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectVehicleNoForStockTransfer':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectCommonVehicleTypeForStockTransfer':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectCommonVehicleVendorForStockTransfer':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectLrListAvailableForSTockTransfer':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sGdmFromBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sGdmToBranchRowId'] = oGbThis.oDataEntity.stocktransferHead.ToBranch.Code;
        oSearchDataSpec.CustomSearchParms['sScannedGcNos'] = '';
        oSearchDataSpec.CustomSearchParms['sGdmTypeRefText'] = '';
        oSearchDataSpec.CustomSearchParms['sReportingBranchRowIds'] = '';
        const excludeCodes = (oGbThis.oDataEntity.stocktransferDetails || []).map(detail => detail.lrID.Code).filter(Code => Code).join(',');
        // Set into custom search params, fallback to '-1' if no codes found
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';
        console.log("ExcludeCode", excludeCodes)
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

      case 'SelectStockTransferToBranch':
        oGbThis.oDataEntity.stocktransferHead.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.stocktransferHead.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectStockTransferFromBranch':
        oGbThis.oDataEntity.stocktransferHead.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.stocktransferHead.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectVehicleNoForStockTransfer':
        oGbThis.oDataEntity.stocktransferHead.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.stocktransferHead.VehicleNo.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.stocktransferHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        oGbThis.oDataEntity.stocktransferHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;

        oGbThis.oDataEntity.stocktransferHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oDataEntity.stocktransferHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.stocktransferHead, 'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');

        sComboTargetId = 'VehiclertoNo';
        break;
      case 'SelectCommonVehicleTypeForStockTransfer':
        oGbThis.oDataEntity.stocktransferHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.stocktransferHead.VehicleType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleType';
        break;
      case 'SelectCommonVehicleVendorForStockTransfer':
        oGbThis.oDataEntity.stocktransferHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.stocktransferHead.VehicleVendor.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleVendor';
        break;

      case 'SelectLrListAvailableForSTockTransfer':
        oGbThis.transformedDetails = [];
        aSelectedRecords.forEach(oSelectedRecord => {
          let oStockDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.StockTransferDetailEmptyRecord));
          oStockDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oStockDetailEmptyRecord.lrID.Code = oSelectedRecord.Code;
          oStockDetailEmptyRecord.lrID.Text = oSelectedRecord.Text;
          oStockDetailEmptyRecord.LrDate = oSelectedRecord.LrCreatedDate;
          oStockDetailEmptyRecord.LrAmount = oSelectedRecord.LrAmount;
          oStockDetailEmptyRecord.LrQuantity = oSelectedRecord.LrOrginalQuantity;
          oStockDetailEmptyRecord.LrWeight = oSelectedRecord.LrTotalWeight;
          oStockDetailEmptyRecord.LrConsignor = oSelectedRecord.LrConsignor;
          oStockDetailEmptyRecord.LrConsignee = oSelectedRecord.LrConsignee;
          oStockDetailEmptyRecord.LrDeliveryArea = oSelectedRecord.LrDeliveryArea;
          oStockDetailEmptyRecord.LrToBranch = oSelectedRecord.LrToBranch;
          oStockDetailEmptyRecord.LrPaymentType.Code = oSelectedRecord.LrPaymentType_Code;
          oStockDetailEmptyRecord.LrPaymentType.Text = oSelectedRecord.LrPaymentType_Text;

          oGbThis.oDataEntity.stocktransferDetails.push(oStockDetailEmptyRecord);

        });
        sComboTargetId = 'btnSelectLrListAvailableForSTockTransfer';
        oGbThis.calculateSummary();
        break;
      default:
    }



  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectStockTransferFromBranch':
        oGbThis.oDataEntity.stocktransferHead.FromBranch = oEmptyFk;
        sFieldName = 'FromBranch';
        break;

      case 'SelectStockTransferToBranch':
        oGbThis.oDataEntity.stocktransferHead.ToBranch = oEmptyFk;
        sFieldName = 'ToBranch';
        break;

      case 'SelectVehicleNoForStockTransfer':
        oGbThis.oDataEntity.stocktransferHead.VehicleNo = oEmptyFk;
        oGbThis.oDataEntity.stocktransferHead.VehicleType = oEmptyFk;
        oGbThis.oDataEntity.stocktransferHead.VehicleVendor = oEmptyFk;
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.stocktransferHead,
          'VehicleVendor,VehicleType',
          'VehicleVendor,VehicleType'
        );
        sFieldName = 'VehiclertoNo';
        break;



      default:
    }


    return oPageFkFieldsKeys;
  }



  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "StockTransferEntry";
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



  // onClickBackToViewList(oEvent: any) {
  //   let sRoutePath: string = "StockTransferViewlist";
  //   oGbThis.oRouter.navigate([sRoutePath], {
  //     queryParams:
  //       { LegacySessionId: sGbLegacySessionId ,PageSource: 'TRANSFER'}, queryParamsHandling: null
  //   }
  //   );
  // }
  onClickBackToViewList(oEvent: any) {

    const isReceiveMode = oGbThis.lPageSource === true;

    const sRoutePath: string = isReceiveMode
      ? 'StockReceivelist'
      : 'StockTransferViewlist';

    const pageSource = isReceiveMode ? 'RECEIVE' : 'TRANSFER';

    this.oRouter.navigate([sRoutePath], {
      queryParams: {
        LegacySessionId: sGbLegacySessionId,
        PageSource: pageSource
      },
      queryParamsHandling: null
    });
  }


  onFormChangeEvent(oEvent: any) {
  }

  onRemoveStockTransferDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.stocktransferDetails);
    }
    oGbThis.calculateSummary();

  }

  isSubmitting: boolean = false;

  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    oGbThis.oDataEntity.stocktransferHead.PageSource = oGbThis.lPageSource;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
      sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean =
        oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
          oGbThis.oDataEntity.stocktransferHead
        );

    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'head'
      );
      return;
    }

    if (!confirm('Are you sure you want to Save Entry?')) {
      return;
    }

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_STOCKTRANSFER',
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        // 🔴 BACKEND VALIDATION ERROR
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg,   // ✅ backend error shown
            'head'
          );
          return;
        }

        // 🟢 SUCCESS FLOW
        const statusMessage = oApiResponse.DataOutPackets.StatusMsg;

        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
          .afterClosed()
          .subscribe(() => {

            oGbThis.oDataEntity =
              JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

            const updatedrowid =
              oApiResponse.DataOutPackets.DocRowId;

            if (sGbEntityRowId == '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
            }

            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              statusMessage,
              oGbThis
            );
          });
      }
    );
  }

  onSubmitReceiveForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    // RECEIVE mode flag already set
    oGbThis.oDataEntity.stocktransferHead.PageSource = oGbThis.lPageSource;

    oGbThis.oDataEntity.stocktransferHead.IsReceived=true;
    
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';

    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'head'
      );
      return;
    }

    if (!confirm('Are you sure you want to Save Entry?')) {
      return;
    }

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_STOCKTRANSFER',
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        // 🔴 BACKEND VALIDATION ERROR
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
          .afterClosed()
          .subscribe(() => {

            // ✅ Update entity with latest data
            oGbThis.oDataEntity =
              JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

            // ✅ RECEIVE MODE → NO navigation / NO refresh
            if (oGbThis.lPageSource === true) {
              ManageMsgPanel.showScreenMessage(
                MsgType.Info,
                statusMessage,
                'head'
              );
              return;
            }

            // 🔁 OTHER MODES (TRANSFER / NEW)
            const updatedRowId = oApiResponse.DataOutPackets.DocRowId;

            if (sGbEntityRowId === '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent, updatedRowId);
            }
          });
      }
    );
  }




  Managepresavevalidation(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.stocktransferHead?.ToBranch?.Text, codeValue: oGbThis.oDataEntity?.stocktransferHead?.ToBranch?.Code, name: 'ToBranch' },
      { textValue: oGbThis.oDataEntity?.stocktransferHead?.VehicleNo?.Text, codeValue: oGbThis.oDataEntity?.stocktransferHead?.VehicleNo?.Code, name: 'Vehicle No' },
    ];
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;
      if (textValue === null || textValue.trim() === '') {
        return name;
      }
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name;
      }
    }

    const hasValidRecord = Array.isArray(oGbThis.oDataEntity.stocktransferDetails) &&
      oGbThis.oDataEntity.stocktransferDetails.some(record => record.DataState.DBAction !== 3);

    if (!hasValidRecord) {
      return 'At least one valid record is required in the details list.';
    }
    const charges = oGbThis.oDataEntity?.stocktransferCharges || [];

    const freightCharge = charges.find(x => x.ChargeHead?.Text === 'FREIGHT');
    const advanceCharge = charges.find(x => x.ChargeHead?.Text === 'ADVANCE');

    const freightAmount = freightCharge?.Amount || 0;
    const advanceAmount = advanceCharge?.Amount || 0;

    if (advanceAmount > freightAmount) {
      return 'Advance amount should not be greater than Freight amount.';
    }
    return null;
  }
  calculateTotalAmount(): void {
    if (!oGbThis.oDataEntity?.stocktransferCharges?.length) {
      this.totalAmount = 0;
      return;
    }


    // Find FREIGHT and ADVANCE charges
    const freightCharge = oGbThis.oDataEntity.stocktransferCharges.find(
      charge => charge.ChargeHead?.Text === 'FREIGHT'
    );
    const advanceCharge = oGbThis.oDataEntity.stocktransferCharges.find(
      charge => charge.ChargeHead?.Text === 'ADVANCE'
    );

    const freightAmount = freightCharge?.Amount || 0;
    const advanceAmount = advanceCharge?.Amount || 0;

    // Calculate Balance
    const balanceAmount = freightAmount - advanceAmount;
    this.totalAmount = balanceAmount;

    // Update the BALANCE charge in stocktransferCharges
    const balanceCharge = oGbThis.oDataEntity.stocktransferCharges.find(
      charge => charge.ChargeHead?.Text === 'BALANCE'
    );

    if (balanceCharge) {
      balanceCharge.Amount = balanceAmount;
    }

    // If you have other logic that uses the balance, call it here
    if (oGbThis.calculateBalanceAmount) {
      oGbThis.calculateBalanceAmount();
    }



  }
  calculateSummary(): void {
    const details = oGbThis.oDataEntity.stocktransferDetails || [];

    // Reset oSummary
    oGbThis.oSummary = {
      TOTAL: { GCCount: 0, Quantity: 0, Weight: 0, Amount: 0 },
      PayTypeSummary: []   // Only array of active pay types
    };

    // Local temp map for pay types
    const payTypes = {};

    details.forEach(d => {
      const qty = Number(d.LrQuantity) || 0;
      const wt = Number(d.LrWeight) || 0;
      const amt = Number(d.LrAmount) || 0;

      const pt = (d.LrPaymentType?.Text || "").trim().toUpperCase().replace(" ", "_");
      // "TO PAY" → "TO_PAY"

      // ------------------------------
      // UPDATE TOTAL (for top summary)
      // ------------------------------
      oGbThis.oSummary.TOTAL.GCCount += 1;
      oGbThis.oSummary.TOTAL.Quantity += qty;
      oGbThis.oSummary.TOTAL.Weight += wt;
      oGbThis.oSummary.TOTAL.Amount += amt;

      // ------------------------------
      // UPDATE PAY TYPE SUMMARY
      // ------------------------------
      if (!payTypes[pt]) {
        payTypes[pt] = {
          payType: pt.replace("_", " "), // show "TO PAY"
          GCCount: 0,
          Quantity: 0,
          Weight: 0,
          Amount: 0
        };
      }

      payTypes[pt].GCCount += 1;
      payTypes[pt].Quantity += qty;
      payTypes[pt].Weight += wt;
      payTypes[pt].Amount += amt;
    });

    // Convert map → array for table
    oGbThis.oSummary.PayTypeSummary = Object.values(payTypes);
  }

  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.stocktransferHead?.IsDisable);
    console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }
  processIsReceiveEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsReceiveDisable = Number(oGbThis.oDataEntity?.stocktransferHead?.IsReceiveDisable);
    console.log('Disable flag:', nIsReceiveDisable);
    return nIsReceiveDisable === 1;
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
