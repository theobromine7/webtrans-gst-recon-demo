import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, MsgType, EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';
import { event } from 'jquery';


enum RafaiOrmDBActionState {
  Create = 0,
  Read = 1,
  Update = 2,
  Delete = 3
}
let sGbComponentId = 'LGT_FIRSTMILE';   // Firstmile Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';


let ManageFirstmileTypeState: any = {};
let ManageGcDataActions: any = {};
let ManageFirstmileSummary: any = {};
let ManageFirstmileClientValidations: any = {};
let oGbFirstmileEnableDisableDataMatrix: any = {};
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-first-mile-entry',
  templateUrl: './first-mile-entry.component.html',
  styleUrls: ['./first-mile-entry.component.css']
})
export class FirstMileEntryComponent implements OnInit {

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

  @ViewChildren('VehicleRtoNo,Loader,Supervisor,VehicleVendor,LrNo,btnSelectGcListAvailableforFirstmile,FromLocation', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;

  sticky: boolean = false;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  lPageDataLoadCompleted: boolean = false;
  //lComboSetupDone: boolean = false;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();


  /* Each page will have these data sets by sure just change 'oDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oDetailEmptyRecord: any = {};
  oCashDetailEmptyRecord: any = {};
  oSaleChargeEmptyRecord: any = {};
  oListSaleChargeEmptyRecord: any = {};
  oCashHeadEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  oFirstmileChargeEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};

  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  lIsFirstmileTypeDisabled: boolean = false;
  ISShow: boolean = true;
  ISPartyDisable: boolean = false;
  ISDisable: boolean = true;
  oReceiver: string = "";
  IsSaveClick: boolean = false;
  IsSaveClicked: boolean = false;
  oTotal: number = 0;
  oBalance: number = 0;
  oLRData: any = {};
  ISEDIT: boolean = false;
  oLRD: string = '';
  oLRwID: number = 0;
  nPendingFirstmileCount = 0;
  nUnparkedLhsCount = 0;
  nPendingSettlementCount = 0;
  nGbEntityRowId: any = -1;
  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = $("body")[0].scrollTop;
    if (this.menuElement.first.nativeElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  @HostListener('document:keydown.control.s', ['$event']) onKeydownHandler(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    console.log(sUserEntryEntityGraph);
    // this.CalculateGST('1');
    oGbThis.FirstMileEntrySave();
    // todo
  }
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    // oGbThis.addLrtoGrid(event);
    if (oGbThis.ISEDIT == true) {
      this.onClickEditClickGcNo();
    }
    else {
      this.addLrtoGrid(event);
    }
    // todo
  }

  @HostListener('document:keydown.control.u', ['$event']) onKeydownHandler3(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    oGbThis.onClickEditClickGcNo();
  }


  @HostListener('document:keydown.control.x', ['$event']) onKeydownHandler2(event: KeyboardEvent) {
    console.log('Ctrl x');
    event.preventDefault();
    oGbThis.onClickNewEntry(KeyboardEvent, '-1');
  }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      oGbThis.nGbEntityRowId = parseInt(sGbEntityRowId)
      console.log('nGbEntityRowId', oGbThis.nGbEntityRowId)
      sGbLegacySessionId = params['LegacySessionId'];
      // oGbThis.CheckPreviousDayUnsettledFirstMile();
      // oGbThis.CheckPreviousDayDaysUnparkedLhs();
      oGbThis.getEntryPageData();
    });


  }

  getEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getFirstmileEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_FIRSTMILE_PRINT_URL,LGT_GATEPASS_PRINT_URL,CHECKEWAYBINNNO_TS_HEAD",
      "AppListRefNames": "TEMPO_SHEET_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oDataEntity.chargesDetails10", oGbThis.oDataEntity.chargesDetails);
      console.log("oDataEntity.chargePurchaseDetails", oGbThis.oDataEntity.chargePurchaseDetails);
      console.log("oGbThis.oDataEntity", oGbThis.oDataEntity);
      console.log("oDataEntity.firstmileCharges", oGbThis.oDataEntity.firstmileCharges);
      //console.log("oDataEntity.firstmileDetails[0].firstmileSalesCharge", oGbThis.oDataEntity.firstmileDetails.firstmileSalesCharge);

      if (sGbEntityRowId >= '1') {
        oGbThis.oDataEntity.chargePurchaseDetails.forEach(item => {
          const match = oGbThis.oDataEntity.firstmileCharges.find(x => x.ChargeHead === item.RowId);
          if (match) {
            item.chrg_value = match.Amount;
          }
        });

      }

      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oFirstmileChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["FirstmileChargeEmptyRecord"]);
      oGbThis.oSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SaleChargeEmptyRecord"]);
      oGbThis.oListSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ListSaleChargeEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;

      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      //oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupEnableDisableDataMatrix();
      oGbThis.SetPurchasechargeValue();

      oGbThis.oTotal = 0;
      // console.log("FirstMileStatus : " + oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Code);
      // console.log("FirstMile txt : " + oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Text);
      if (sGbEntityRowId != "-1") {

      }
    });

  }

   get isFinalDisabled(): boolean {
    const head = oGbThis.oDataEntity?.firstmileHead;

    // disable if:
    // 1. checkbox is checked (true)
    // 2. OR already saved record (RowId != -1) AND checked
    return head?.IsFinal === true && head?.RowId !== -1;
  }
    onCheckboxChange(event: Event): void {
    const isChecked = (event.target as HTMLInputElement).checked;
    this.oDataEntity.firstmileHead.IsFinal = isChecked ? 1 : 0;

   
  }
  /*
    *** Section 2 - All combo and dialogs on page to be setup  ***
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {

    // console.log('from ngAfterViewChecked()');
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.firstmileHead)) {
      sLoadMsg = "Please enter data to create new entry ";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFmileVehicle':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;

        case 'SelectFromLocation':
        //  console.log("oSearchDataSpec", oSearchDataSpec)
        break;

      case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;


      case 'SelectGcListAvailableforFirstmile':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageGcDataActions.getExistingGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;
      case 'SelectGcListforFirstMileModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%';
        oSearchDataSpec.ExcludeRowIds = ManageGcDataActions.getExistingGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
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

      case 'SelectFmileVehicle':


        oGbThis.oDataEntity.firstmileHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.firstmileHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.firstmileHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oDataEntity.firstmileHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.firstmileHead, 'VehicleVendor', 'VehicleVendor');
        break;

      case 'SelectVehicleVendorForFirstmile':
        oGbThis.oDataEntity.firstmileHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.firstmileHead.VehicleVendor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.firstmileHead.VehicleVendor);

        break;

      case 'SelectCommonContactLoader':
        oGbThis.oDataEntity.firstmileHead.Loader.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.firstmileHead.Loader.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.firstmileHead.Loader);

        break;

      case 'SelectCommonContactSupervisor':
        oGbThis.oDataEntity.firstmileHead.Supervisor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.firstmileHead.Supervisor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.firstmileHead.Supervisor);

        break;



      case 'SelectGcListAvailableforFirstmile':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        oGbThis.oDataEntity.firstmileHead.FromLocation.Text = aSelectedRecords[0].CollectionArea_Text;
        oGbThis.oDataEntity.firstmileHead.FromLocation.Code= aSelectedRecords[0].CollectionArea_Code;
         //oGbThis.oAppLrDataLists =aSelectedRecords;

          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.firstmileHead, 'FromLocation', 'FromLocation');
     
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListforFirstMileModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists.length = 0;
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Cash, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
          //console.log('addSelectedGcsToFirstmileEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedRecords[i].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
            break;
          }
        }
        if (!lIsGcNoAlreadyExists) {
          for (var i = 0; i < aSelectedRecords.length; i++) {
            oGbThis.GetMultiLRData(aSelectedRecords[i].Code);


          }



        }


        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      //from loacation
      case 'SelectFromLocation':
        oGbThis.oDataEntity.firstmileHead.FromLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.firstmileHead.FromLocation.Text = aSelectedRecords[0].Text;
        //sComboTargetId = 'FromLocation';

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.firstmileHead.FromLocation);

        break;       
     

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    // oGbThis.addDebugInfo(sShowInDebug);
  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  // ngDoCheck() {
  //   if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {

  //     oGbThis.doRefreshOfExpenseDetails();
  //   }
  // }

  // doRefreshOfExpenseDetails(): void {

  //   let oADV: number = 0;
  //   let oBal: number = 0;

  //   oGbThis.oTotal = 0;
  //   oGbThis.oBalance = 0;
  //   let Purchaseitems: any;
  //   //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
  //   Purchaseitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
  //   if (Purchaseitems) {
  //     oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
  //   }

  //   let PurchaseAdvitems: any;
  //   //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
  //   PurchaseAdvitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@ADV'));
  //   if (PurchaseAdvitems) {
  //     oADV = parseFloat(PurchaseAdvitems.chrg_value);
  //   }

  //   let PurchaseBalitems: any;
  //   //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
  //   PurchaseBalitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@BAL'));
  //   if (PurchaseBalitems) {
  //     oBal = parseFloat(PurchaseBalitems.chrg_value);
  //     PurchaseBalitems.chrg_value = (parseFloat(oGbThis.oTotal) - parseFloat(oADV.toString())).toFixed(2)
  //   }
  //   //oGbThis.oBalance=(parseFloat(oGbThis.Total)-parseFloat(oADV.toString())).toFixed(2);
  // }

  doRefreshOfExpenseDetails(): void {

    let oADV = 0;
    this.oTotal = 0;

    // Sum all purchase charges except ADV & BAL
    this.oDataEntity.chargePurchaseDetails.forEach(item => {

      const val = parseFloat(item.chrg_value) || 0;

      if (item.chrg_code !== '@ADV' && item.chrg_code !== '@BAL') {
        this.oTotal += val;
      }
    });

    // Advance
    const adv = this.oDataEntity.chargePurchaseDetails.find(x => x.chrg_code === '@ADV');
    if (adv) oADV = parseFloat(adv.chrg_value) || 0;

    // Balance = Total − Advance
    const bal = this.oDataEntity.chargePurchaseDetails.find(x => x.chrg_code === '@BAL');
    if (bal) bal.chrg_value = (this.oTotal - oADV).toFixed(2);
  }

  onChargeValueChanged(item: any) {
    // Ensure value is numeric
    item.chrg_value = parseFloat(item.chrg_value) || 0;

    // Now refresh totals
    oGbThis.doRefreshOfExpenseDetails();
  }

  /*
   *** Section 3 - All UI handlers  ***
  */
  onCancelBtnClick(oEvent: any) {
    oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
    oGbThis.oComboDialogService.enableOrDisableComboInputs('VehicleRtoNo,VehicleVendor,Supervisor,Loader,LrNo', ((oGbThis.nEnableCounter % 2) === 1 ? true : false));

  }
  getTotalAmount(): number {
    return oGbThis.oDataEntity?.firstmileDetails
      ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum, item) => sum + (item.CSAmount || 0), 0) || 0;
  }

  getTotalQuantity(): number {
    return oGbThis.oDataEntity?.firstmileDetails
      ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum, item) => sum + (item.LrQuantity || 0), 0) || 0;
  }

  getTotalWeight(): number {
    return oGbThis.oDataEntity?.firstmileDetails
      ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum, item) => sum + (item.LrActualWeight || 0), 0) || 0;
  }
  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
  setupEnableDisableDataMatrix(): void {
    oGbFirstmileEnableDisableDataMatrix = {
      "VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "VehicleVendor": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "Supervisor": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "Loader": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1') ? true : false"),
      "@BAL": new EnableDisableEntry(ControlType.Html, "true"),
      "FirstMileEntrySave": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostFirstmileSettled(sSettled) ? false : true"),
      //"@ADV" : new EnableDisableEntry(ControlType.Html, "(sSettled=='TRUE')? true : false"),
      "@ADV": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostFirstmileSettled(sSettled) ? false : true"),
      "@FRT": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostFirstmileSettled(sSettled) ? false : true"),

    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLhsEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbFirstmileEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sSettled: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
    // console.log('TEMPO_SHEET_STATUS:', oGbThis.oAppDataLists?.TEMPO_SHEET_STATUS);
    // console.log('FirstmileStatus Code:', oGbThis.oDataEntity.firstmileHead?.FirstmileStatus?.Code);


    // if (sControlId == 'FirstMileEntrySave' || sControlId == '@ADV' || sControlId == '@FRT') {
    //   var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(x => x.Code === oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Code)
    //   if (TempStatus.RefText == 'SETTLED') {
    //     sSettled = 'TRUE';
    //   }
    // }

    if (sControlId == 'FirstMileEntrySave' || sControlId == '@ADV' || sControlId == '@FRT') {
      if (oGbThis.oAppDataLists?.TEMPO_SHEET_STATUS && Array.isArray(oGbThis.oAppDataLists.TEMPO_SHEET_STATUS)) {
        const TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(
          x => x.Code === oGbThis.oDataEntity.firstmileHead?.FirstmileStatus?.Code
        );
        if (TempStatus?.RefText === 'SETTLED') {
          sSettled = 'TRUE';
        }
      }
    }

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        lTelrikEnableState = (lRetValue) ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
      }

      //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
    }
    return lRetValue;
  }

  isFreightAllowedToChangePostFirstmileSettled(sFmileSettled: string): boolean {
    let lRetValue: boolean = false, lIsAdminUser: boolean = UtilityService.isAdminUser(oGbThis.oLogisticSessionData);

    if (sFmileSettled !== 'TRUE') {
      lRetValue = true;               // if not settled any user can change
    } else if (lIsAdminUser) {
      lRetValue = true;               // else only admin can change
    } else {
      lRetValue = false;              // else not allow to change
    }

    /*
    console.log('Alowed to Change FRT post settled = ' + lRetValue + ' ,Is Firstmile Settled = ' + sFirstmileSettled + ' , User Access Class = '
      + oGbThis.oLogisticSessionData.LoginUserAccessClass.Text);
    */

    return lRetValue;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.firstmileHead);


  }

  // CheckPreviousDayUnsettledFirstMile() {
  //   let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
  //     oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
  //   const oParams = {
  //     "nLoginBranch": oSessionData.LoginBranch.Code,
  //   };
  //   let oDataInPackets: any = {
  //     "ProcedureName": "lgt_sp_GetUnSettledFirstmileCount",
  //     "SendSessionData": "False",
  //     "Parms": JSON.stringify(oParams)

  //   };

  //   oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
  //     console.log("Pending FirstMile Count Response", oApiResponse);
  //     if (oApiResponse.Result > 0) {
  //       oGbThis.nPendingFirstmileCount = oApiResponse.oDataOutPackets.Result1[0].fmile_count;
  //       oGbThis.nPendingSettlementCount = oApiResponse.oDataOutPackets.Result1[0].settlement_count;
  //       console.log("Pending Firstmile Count", oGbThis.nPendingFirstmileCount);
  //     }
  //     else { oGbThis.nPendingFirstmileCount = 0; oGbThis.nPendingSettlementCount = 0; }
  //   }
  //   );
  // }
  // CheckPreviousDayDaysUnparkedLhs() {
  //   let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
  //     oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
  //   console.log("oSessionData.LoginBranch.Code", oSessionData.LoginBranch.Code);

  //   const oParams = {
  //     "BranchId": oSessionData.LoginBranch.Code,

  //   };
  //   let oDataInPackets: any = {
  //     "ProcedureName": "lgt_sp_GetUnparkedLHSCountForFirstmile",
  //     "SendSessionData": "False",
  //     "Parms": JSON.stringify(oParams)

  //   };

  //   oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
  //     console.log("Pending Lhs Count Response", oApiResponse);
  //     if (oApiResponse.Result > 0) {
  //       oGbThis.nUnparkedLhsCount = oApiResponse.oDataOutPackets.Result1[0].UnparkedLHSCount;
  //       console.log("")


  //     }
  //     else { oGbThis.nUnparkedLhsCount = 0; }
  //   }
  //   );
  // }

  GetLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oAppliedCharges: any = {};
      console.log("GetLRDatafromAPI", oApiResponse.DataOutPackets);
      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oAppLrDataLists = oGbThis.oLRData;
      oGbThis.oReceiver = oGbThis.oLRData[0].LrConsignee;
      oAppliedCharges = JSON.parse(oApiResponse.DataOutPackets["FirstmileAppliedCharges"]);
      oGbThis.oDataEntity.chargesDetails.forEach(function (oChargesDetail: any) {
        let dAppliedAmount: number = parseFloat(oAppliedCharges[oChargesDetail.chrg_code].AppliedAmount);
        $('#DY' + oChargesDetail.RowId).prop("disabled", false);
        if (dAppliedAmount > 0) {
          oChargesDetail.chrg_value = dAppliedAmount;
          $('#DY' + oChargesDetail.RowId).prop("disabled", true);
        }
      });

      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus(); 

    });
  }

  GetMultiLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oReceiver = oGbThis.oLRData[0].LrConsignee;
      let addval: number = 0;

      for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
        oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
      }

      oGbThis.oTDS = 0;

      oGbThis.oDeduction = 0;

      oGbThis.oLRData[0].TDS = oGbThis.oTDS;
      oGbThis.oLRData[0].Deduction = oGbThis.oDeduction;
      oGbThis.oLRData[0].Receiver = oGbThis.oReceiver;
      oGbThis.oLRData[0].AdditionalCharges = addval.toFixed(2);
      oGbThis.oLRData[0].CSAmount = addval + parseFloat(oGbThis.oLRData[0].BookingAmount);
      let oAppLrDataListsEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord));
      oAppLrDataListsEmptyRecord = oGbThis.oLRData[0];

      oGbThis.oAppLrDataLists.push(oAppLrDataListsEmptyRecord);

      ManageGcDataActions.addSelectedGcsToFirstmileEntity();

      oGbThis.oTDS = 0;
      oGbThis.oDeduction = 0;
      oGbThis.oReceiver = "";

    });
  }

  addLrtoGrid(oEvent: any): void {

    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
      // console.log(oGbThis.oDataEntity.chargesDetails[i].title + " " + oGbThis.oDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDataEntity.chargesDetails[i].chrg_value);
    }
    oGbThis.oAppLrDataLists[0].Receiver = oGbThis.oReceiver;
    oGbThis.oAppLrDataLists[0].AdditionalCharges = addval;
    oGbThis.oAppLrDataLists[0].CSAmount = addval + parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount);

    if (ManageGcDataActions.isAllowGcsToAddInNewMode()) {
      ManageGcDataActions.addSelectedGcsToFirstmileEntity();
      oGbThis.oReceiver = "";

      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.firstmileHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');

    }
    // console.log(oGbThis.oAppLrDataLists[0].toList());
  }
  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageGcDataActions.removeSelectedGcFromEntity(sTargetId);
  }

  onClickEditClickGcNo() {
    //alert(oGbThis.oLRwID);
    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
      //  console.log(oGbThis.oDataEntity.chargesDetails[i].title + " " + oGbThis.oDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDataEntity.chargesDetails[i].chrg_value);
    }
    // alert(addval);
    let item: any;
    item = oGbThis.oDataEntity.firstmileDetails.find(x => x.RowId === oGbThis.oLRwID);
    if (item) {
      if (item.BookingAmount == null) {
        item.BookingAmount = 0;
      }
      item.AdditionalCharges = addval;
      item.CSAmount = addval + parseFloat(item.BookingAmount);
      item.Receiver = oGbThis.oReceiver;
      ///alert(item.CSAmount);
      if (item.firstmileSalesCharge.length > 0) {
        let arrID: any = [];

        for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
          var Charge = item.firstmileSalesCharge.find(x => x.ChargesType === oGbThis.oDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            arrID.push(parseInt(Charge.RowId));
            //oGbThis.oDataEntity.chargesDetails[i].chrg_value=Charge.ChargesAmount;
          }

        }

        arrID.forEach((element) => {

          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), item.firstmileSalesCharge);
          oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, item.firstmileSalesCharge)

        });


      }

      for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {

        let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSaleChargeEmptyRecord));
        oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDataEntity.chargesDetails[i].RowId;
        oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code;
        oNewCashChargDetailEmptyRecord.LrID = item.DocumentID;
        oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDataEntity.chargesDetails[i].chrg_value;

        if (oGbThis.oDataEntity.chargesDetails[i].chrg_value !== null) {
          if (oGbThis.oDataEntity.chargesDetails[i].chrg_value !== 0) {

            oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
            item.firstmileSalesCharge.push(oNewCashChargDetailEmptyRecord);
          }
        }

      }
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
      let sSMsg: string = "Gc No '{0}' updated to Firstmile";
      sSMsg = sSMsg.replace('{0}', oGbThis.oLRD);
      //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', sSMsg,['ok']);
    }
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;
    oGbThis.oReceiver = '';
    for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
      oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
    }

  }
  onClickEditCancelGcNo() {
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;
    oGbThis.oReceiver = '';
    for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
      oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
    }
  }
  // onClickEditGcNo(oFirstmileDtl: any) {
  //   // let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
  //   // ManageGcDataActions.removeSelectedGcFromEntity(sTargetId);
  //   oGbThis.ISEDIT = true;
  //   oGbThis.oLRD = oFirstmileDtl.LrText;
  //   oGbThis.oLRwID = oFirstmileDtl.RowId;

  //   let item: any;
  //   item = oGbThis.oDataEntity.firstmileDetails.find(x => x.RowId === oFirstmileDtl.RowId);
  //   if (item) {

  //     oGbThis.oReceiver = item.Receiver;
  //     let ofirstmileSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(item.firstmileSalesCharge)
  //     if (ofirstmileSalesCharge.length > 0) {


  //       for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
  //         var Charge = ofirstmileSalesCharge.find(x => x.ChargesType === oGbThis.oDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code));
  //         if (Charge) {
  //           oGbThis.oDataEntity.chargesDetails[i].chrg_value = Charge.ChargesAmount;
  //         }
  //         else {
  //           oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
  //         }
  //       }
  //     }
  //     else {
  //       for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
  //         oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
  //       }
  //     }
  //   }
  // }

  onClickEditGcNo(oFirstmileDtl: any) {
    oGbThis.ISEDIT = true;
    oGbThis.oLRD = oFirstmileDtl.LrText;
    oGbThis.oLRwID = oFirstmileDtl.RowId;

    let item: any = oGbThis.oDataEntity.firstmileDetails.find(
      x => x.RowId === oFirstmileDtl.RowId
    );

    if (item) {
      oGbThis.oReceiver = item.Receiver;

      let ofirstmileSalesCharge: any[] =
        oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(item.firstmileSalesCharge) || [];

      if (ofirstmileSalesCharge.length > 0) {
        for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
          let charge = ofirstmileSalesCharge.find(
            x =>
              x.ChargesType === oGbThis.oDataEntity.chargesDetails[i].RowId &&
              parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code)
          );

          oGbThis.oDataEntity.chargesDetails[i].chrg_value = charge
            ? charge.ChargesAmount
            : 0;
        }
      } else {
        for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
          oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
        }
      }
    }
  }



  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "first-mile-list";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  // SetPurchasechargeValue(): void {
  //   if (oGbThis.oDataEntity.firstmileCharges.length > 0) {

  //     for (let i = 0; i < oGbThis.oDataEntity.firstmileCharges.length; i++) {

  //       let item: any;
  //       //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
  //       item = oGbThis.oDataEntity.chargePurchaseDetails.find(x => x.RowId === oGbThis.oDataEntity.oNewfirstmileChargesEmptyRecord[i].ChargeHead);
  //       if (item) {
  //         item.chrg_value = oGbThis.oDataEntity.firstmileCharges[i].Amount;
  //       }

  //     }
  //   }

  // }




  SetupPurchasechargeValue(): void {

    for (let i = 0; i < oGbThis.oDataEntity.chargePurchaseDetails.length; i++) {

      let item: any;

      item = oGbThis.oDataEntity.firstmileCharges.find(x => x.ChargeHead === oGbThis.oDataEntity.chargePurchaseDetails[i].RowId);
      if (item) {
        item.Amount = oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value;
        //item.DataState.DBAction=RafaiOrmDBActionState.Update;

      }
      else {
        let oNewfirstmileChargesEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oFirstmileChargeEmptyRecord));
        oNewfirstmileChargesEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewfirstmileChargesEmptyRecord.ChargeHead = oGbThis.oDataEntity.chargePurchaseDetails[i].RowId;
        oNewfirstmileChargesEmptyRecord.ParentRowId = -1;
        oNewfirstmileChargesEmptyRecord.Amount = oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value;

        if (oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !== null) {
          if (oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !== 0) {
            oGbThis.oDataEntity.firstmileCharges.push(oNewfirstmileChargesEmptyRecord);
          }
        }
      }
    }

  }

  FirstMileEntrySave(): void {
    if (oGbThis.IsSaveClicked === true) return;

    let sSettled: string = ';'
    var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(x => x.Code === oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Code)
    if (TempStatus.RefText == 'SETTLED') {
      sSettled = 'TRUE';
    }
    if (sSettled != 'TRUE' || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin') {
      let sValidationsFailedMsg: string = oGbThis.FirstMileError();

      if (sValidationsFailedMsg.length > 0) {
        //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${sValidationsFailedMsg}.  Cannot save Firstmile.`, oGbThis);
        ManageMsgPanel.showScreenMessage('error', `${sValidationsFailedMsg}.  Cannot save Firstmile.`, oGbThis);
      }
      else {

        oGbThis.SetupPurchasechargeValue();

        ManageMsgPanel.showScreenMessage('error', "", oGbThis);
        //this.IsSaveClick=true;
        let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
          oDataInPackets: any = { "saveFirstmileEntityGraphMain": sUserEntryEntityGraph },
          oDataSaveInfo: any = {}, sContext = "saveFirstmileEntityGraphMain",
          lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.firstmileHead)

        ManageMsgPanel.showScreenMessage('error', "", oGbThis);

        if (confirm("Are you sure you want to Save Firstmile Entry?")) {
          oGbThis.IsSaveClicked = true;
          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            oGbThis.IsSaveClicked = false;

            if (oApiResponse.Result < 0) {
              ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
            }
            else if (lIsNewDataEntity) {
              // oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
              oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
              // ManageGcDataActions.reloadAllComboData();
              // oGbThis.SetPurchasechargeValue();
              // ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              oGbThis.oTotal = 0;
              alert(oApiResponse.DataOutPackets["StatusMsg"]);
              oGbThis.onClickNewEntry(null, '-1');
            }
            else {
              oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
              oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
              // ManageGcDataActions.reloadAllComboData();
              // oGbThis.SetPurchasechargeValue();
              //ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              oGbThis.oTotal = 0;
              //alert(oApiResponse.DataOutPackets["StatusMsg"]);
              // oGbThis.onClickNewEntry(null,'-1');
              oGbThis.oComboDialogService
                .openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
                .afterClosed()
                .subscribe(() => {
                  const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
                  oGbThis.onClickNewEntry(null, updatedrowid);
                });
            }


          });
        }

      }
    }
    else {
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', "Temposheet already settled.", ['ok']);
    }

  }

  FirstMileError(): string {

    let strString: string = "";
    let isval: boolean = true;
    if (oGbThis.oDataEntity.firstmileHead.VehicleRtoNo.Code == -1) {
      isval = false;
      strString = "{Please select Vehicle No.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }
    else if (oGbThis.oDataEntity.firstmileHead.VehicleVendor.Code == -1) {
      isval = false;
      strString = "{Please select Vehicle Vendor.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }

      else if (oGbThis.oDataEntity.firstmileHead.FromLocation.Code == -1) {
      isval = false;
      strString = "{Please select from Location.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }

    else if (oGbThis.oDataEntity.firstmileHead.DriverNumber != null && (oGbThis.oDataEntity.firstmileHead.DriverNumber != "" && oGbThis.oDataEntity.firstmileHead.DriverNumber.toString().length < 10)) {

      isval = false;
      strString = "{Please Enter Valid Mobile Number.}";

    }



    if (strString.length < 1) {

      if (!ManageGcDataActions.isContainsAtLeastOneGC()) {
        isval = false;
        strString = "{Please select alteast one LR}";
      }
    }

    if (strString.length < 1) {

      oGbThis.oTotal = 0;
      let oADV: number = 0;
      let oBal: number = 0;

      let Purchaseitems: any;
      //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      Purchaseitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
      if (Purchaseitems != null) {
        if (Purchaseitems.chrg_value !== null) {
          if (Purchaseitems.chrg_value !== 0) {
            oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
          }
        }
      }

      let PurchaseAdvitems: any;
      //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      PurchaseAdvitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@ADV'));
      if (PurchaseAdvitems != null) {
        oADV = parseFloat(PurchaseAdvitems.chrg_value);
      }

      let PurchaseBalitems: any;
      //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      PurchaseBalitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@BAL'));
      if (PurchaseBalitems != null) {
        oBal = parseFloat(PurchaseBalitems.chrg_value);
      }



      if (oGbThis.oTotal < oADV) {
        isval = false;
        strString = "{Total amount less than advance.}";
      }
      if (strString.length < 0) {
        if (parseFloat((oGbThis.oTotal - oADV).toString()).toFixed(2) != parseFloat(oBal.toString()).toFixed(2)) {
          isval = false;
          strString = "{Balance amount not correct.}";
        }
      }

    }

    return strString;
  }

  decimalFilter(event: any) {
    const reg = /^\d*(\.\d{0,2})?$/;
    let input = event.target.value + String.fromCharCode(event.charCode);


    if (!reg.test(input)) {

      event.preventDefault();
      //event.target.value=0;
    }
  }

  // defaultFilters(event: any, item: any) {
  //   if (event.target.value == '') {
  //     item.chrg_value = 0;
  //   }

  // }
  defaultFilters(event: any, item: any) {

    // If user clears value
    if (event.target.value == '') {
      item.chrg_value = 0;
    }

    // //  Update the underlying firstmileCharges array also
    // let charge = oGbThis.oDataEntity.firstmileCharges
    //     ?.find(x => x.ChargeHead == item.RowId);

    // if (charge) {
    //     charge.Amount = item.chrg_value ?? 0;
    // }
  }

  SetPurchasechargeValue(): void {

    //console.log("InsideSetPurchasechargeValue oGbThis.oDataEntity.firstmileCharges",oGbThis.oDataEntity.firstmileCharges);
    if (oGbThis.oDataEntity.firstmileCharges?.length > 0) {

      for (let i = 0; i < oGbThis.oDataEntity.firstmileCharges.length; i++) {

        if (!oGbThis.oDataEntity.oNewfirstmileChargesEmptyRecord
          || !oGbThis.oDataEntity.oNewfirstmileChargesEmptyRecord[i]) {
          continue; // skip if undefined
        }

        let item: any = oGbThis.oDataEntity.chargePurchaseDetails?.find(
          x => x.RowId === oGbThis.oDataEntity.oNewfirstmileChargesEmptyRecord[i].ChargeHead
        );

        if (item) {
          item.chrg_value = oGbThis.oDataEntity.firstmileCharges[i]?.Amount ?? 0;
        }
      }
    }
  }




  IntFilter(event: any) {
    const reg = /^\d*$/;
    let input = event.target.value + String.fromCharCode(event.charCode);

    if (!reg.test(input)) {
      event.preventDefault();
    }
  }



  FirstMilePrint(): void {
    // let sFirstMilePrintUrl: string = oGbThis.oAppVariables['LGT_Drs_PRINT_URL'],
    //   oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    // sFirstMilePrintUrl = sFirstMilePrintUrl.replace('{0}', oGbThis.oDataEntity.drsHead.DrsId).replace('{1}', oSessionData.LoginUser.Code);
    // sFirstMilePrintUrl = sFirstMilePrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    // oGbThis.addDebugInfo(sFirstMilePrintUrl);
    // window.open(sFirstMilePrintUrl);
  }

  // filterItemsOfType(type) {
  //   //console.log("oGbThis.oDataEntity.chargePurchaseDetails",oGbThis.oDataEntity.chargePurchaseDetails);
  //   if (type == '1') {
  //   //  return oGbThis.oDataEntity.chargePurchaseDetails.filter(x => x.chrg_code !== '@ADV' && x.chrg_code != '@BAL');
  //     oGbThis.oDataEntity.chargePurchaseDetails.forEach(detail => {
  //     const match = oGbThis.oDataEntity.firstmileCharges.find(fc => fc.ChargeHead === detail.RowId);
  //     if (match) {
  //       detail.chrg_value = match.Amount;  // Assign amount
  //     }
  //   });
  //    return oGbThis.oDataEntity.chargePurchaseDetails.filter(x => x.chrg_code !== '@ADV' && x.chrg_code != '@BAL');


  // }
  //   else {
  //     return oGbThis.oDataEntity.chargePurchaseDetails.filter(x => x.chrg_code === '@ADV' || x.chrg_code === '@BAL');
  //   }

  // }

  filterItemsOfType(type) {
    if (type == '1') {
      return oGbThis.oDataEntity.chargePurchaseDetails.filter(x => x.chrg_code !== '@ADV' && x.chrg_code != '@BAL');
    }
    else {
      return oGbThis.oDataEntity.chargePurchaseDetails.filter(x => x.chrg_code === '@ADV' || x.chrg_code === '@BAL');
    }
  }



  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getBookingChargesByLR(lr_row_id: number, DRDttID: any): void {
    let lReadyToCallApi = false, sContext = 'getBookingChargesByLR';

    let oDataInPackets: any = {
      "lr_row_id": lr_row_id.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oBookingCharges: any;
      oBookingCharges = JSON.parse(oApiResponse.DataOutPackets["BookingChargesByLRDataEntity"]);

      if (oBookingCharges.oChargesDetails.length > 0) {
        for (let i = 0; i < oBookingCharges.oChargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oBookingCharges.oChargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oBookingCharges.oChargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = lr_row_id;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oBookingCharges.oChargesDetails[i].chrg_value;

          if (oBookingCharges.oChargesDetails[i].chrg_value !== null) {
            if (oBookingCharges.oChargesDetails[i].chrg_value !== 0) {
              oBookingCharges.oChargesDetails[i].chrg_value = 0;

              let item: any;
              //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
              item = oGbThis.oDataEntity.firstmileDetails.find(x => x.RowId === DRDttID);
              if (item) {
                item.firstmileSalesCharge.push(oNewCashChargDetailEmptyRecord);
              }

            }
          }
        }
      }
    });
  }
  onPrintClick1(oEntityInfo: any): void {
    console.log('Inside onPrintClick');
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.firstmileHead.FirstmileNo : oEntityInfo.FirstmileNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_FIRSTMILE_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

     console.log('PrintURL', sPrintUrl);
      
    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Code);

    console.log('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  onPrintClick(oEntityInfo: any): void {
  console.log('Inside onPrintClick');

  let sId: string =
    (Object.keys(oEntityInfo).length < 1)
      ? oGbThis.oDataEntity.firstmileHead.FirstmileNo
      : oEntityInfo.FirstmileNo;

  let sPrintUrl: string = oGbThis.oAppVariables['LGT_FIRSTMILE_PRINT_URL'];
  let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

  console.log('PrintURL Before Replace:', sPrintUrl);

  if (!sPrintUrl) {
    console.error('error LGT_FIRSTMILE_PRINT_URL ');
    alert('Print URL is not configured properly.');
    return;
  }

  sPrintUrl = sPrintUrl
    .replace('{0}', sId)
    .replace('{1}', oSessionData.LoginBranch.Code)
    .replace('{2}', oSessionData.LoginUser.Text)
    .replace('{3}', oSessionData.LoginGodown.Code);

  console.log('Final PrintURL:', sPrintUrl);

  window.open(sPrintUrl, '_blank');
}

  onPrintGatepassClick(oEntityInfo: any): void {
    console.log('onPrintGatepassClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.firstmileHead.FirstmileNo : oEntityInfo.FirstmileNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_GATEPASS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Code);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  onClickNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "first-mile-entry";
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

}

/*
  Manage all difference logical code blocks to process for GCs deletion/additions to Firstmile entity, summary totals
  will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
*/
ManageGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.firstmileHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.firstmileHead),
      lFirstmileTypeAndToBranchSelected: boolean = true;

    return lFirstmileTypeAndToBranchSelected;
  },
  isContainsAtLeastOneGC: function (): boolean {
    let aFirstmileGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.firstmileDetails),
      lRetValue: boolean = (aFirstmileGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getNonDeletedfirstmileDetails: function (): any[] {
    let afirstmileDetailsRecords: any[] = [];

    oGbThis.oDataEntity.firstmileDetails.forEach(oFirstmileDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oFirstmileDetailRow)) {
        afirstmileDetailsRecords.push(oFirstmileDetailRow);
      }
    });

    return afirstmileDetailsRecords;
  },
  getExistingGcRowIdsxxNotUsed: function (): string {
    let aRetValue: string[] = [], afirstmileDetailsRecords: any[] = ManageGcDataActions.getNonDeletedfirstmileDetails();

    return aRetValue.join();
  },
  getExistingGcRowIds: function (): string {
    let aRetValue: string[] = [], afirstmileDetailsRecords: any[] = ManageGcDataActions.getNonDeletedfirstmileDetails();

    afirstmileDetailsRecords.forEach(function (ofirstmileDetailsRecord: any) {
      aRetValue.push(ofirstmileDetailsRecord.DocumentID.toString());
    });

    console.log("getExistingGcRowIds " + aRetValue);

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Code,
      afirstmileDetailsRecords: any[] = ManageGcDataActions.getNonDeletedfirstmileDetails();

    lRetValue = afirstmileDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.DocumentID) === parseInt(sLrId)) ? true : false;
      console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DocumentID + ',' + oSelectedGcRecord.sLrId);
      return lFound;
    });

    return lRetValue;
  },
  addSelectedGcsToFirstmileEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lIsGcNoAlreadyExists: boolean = false,
      lIssSingleLr: boolean = false,
      sDuplicateMsg: string = "Gc No '{0}' already added to FirstMile, cannot add again",
      sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";

    lIsGcNoAlreadyExists = ManageGcDataActions.isGcNoAlreadyExists(oGbThis.oAppLrDataLists[0]);
    console.log('addSelectedGcsToFirstmileEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
    if (lIsGcNoAlreadyExists) {
      sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists[0].Text);
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
    }
    if (!lIsGcNoAlreadyExists) {

      oGbThis.oAppLrDataLists.forEach(oSelectedLr => {
        let DRDttID = UtilityService.getRandomRowId();
        let oNewFmileDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDetailEmptyRecord));
        oNewFmileDetailEmptyRecord.RowId = DRDttID;
        oNewFmileDetailEmptyRecord.EntryDate = oGbThis.oDataEntity.firstmileHead.EntryDate;
        oNewFmileDetailEmptyRecord.DocumentStatus.Code = oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Code;
        oNewFmileDetailEmptyRecord.DocumentID = oSelectedLr.Code;
        oNewFmileDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewFmileDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewFmileDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;

        oNewFmileDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewFmileDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewFmileDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewFmileDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewFmileDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewFmileDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        oNewFmileDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewFmileDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewFmileDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewFmileDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType.Code;
        oNewFmileDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType.Text;
        oNewFmileDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewFmileDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewFmileDetailEmptyRecord.DirectDelivery = false;
        oNewFmileDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewFmileDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewFmileDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewFmileDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;

        oNewFmileDetailEmptyRecord.firstmileSalesCharge = JSON.parse(JSON.stringify(oGbThis.oListSaleChargeEmptyRecord));

        for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {

          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDataEntity.chargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = oSelectedLr.Code;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDataEntity.chargesDetails[i].chrg_value;

          if (oGbThis.oDataEntity.chargesDetails[i].chrg_value !== null) {
            if (oGbThis.oDataEntity.chargesDetails[i].chrg_value !== 0) {

              oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
              oNewFmileDetailEmptyRecord.firstmileSalesCharge.push(oNewCashChargDetailEmptyRecord);
            }
          }


        }
        oGbThis.oDataEntity.firstmileDetails.push(oNewFmileDetailEmptyRecord);

        let bkBookingAmount: number = parseFloat(oSelectedLr.BookingAmount)
        // if(bkBookingAmount > 0) //Alim
        // {
        //  oGbThis.getBookingChargesByLR(parseInt(oSelectedLr.Code),DRDttID)
        // }

      });

    }
    oGbThis.oAppLrDataLists.length = 0;
    $("input[name='LrNo_input']").val('');
    $("input[name='LrNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
    $("input[name='LrNo_input']").focus();


    return;
  },
  removeSelectedGcFromEntity: function (sTargetId: string): void {
    let nFmileDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nFmileDtlRowId, oGbThis.oDataEntity.firstmileDetails);
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nFmileDtlRowId, oGbThis.oDataEntity.firstmileDetails);
    let oDataRecord: any = oGbThis.oDataEntity.firstmileDetails[nRecordIndex];


    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oDataEntity.firstmileDetails);
    let nFirstmileDtlLrId: number = parseInt(sTargetId.split('-')[0], 10)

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

