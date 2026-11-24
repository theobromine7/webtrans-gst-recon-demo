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

import { ObjectReference, LogisticSessionData, MsgType, EnableDisableEntry, ControlType, ScannedDocInfo } from 'src/app/framework/core/core-models';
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

let ManageDrsGcScanFlow: any = {};

@Component({
  selector: 'app-firstmilecommon',
  templateUrl: './firstmilecommon.component.html',
  styleUrls: ['./firstmilecommon.component.css']
})
export class FirstmilecommonComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  @ViewChildren('VehicleRtoNo,Loader,Supervisor,VehicleVendor,LrNo,btnSelectGcListAvailableForFirstmile', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
  @ViewChild('ScannedGcNo') ScannedGcNoElement: ElementRef;

  sticky: boolean = false;
  IsDirectPrint: boolean = true;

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
  oDetailSaleChargeEmptyRecord: any = {};
  oCashHeadEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  oFirstmileChargeEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsCommonMigratedVersion: boolean = false;

  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  lIsDrsTypeDisabled: boolean = false;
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
  nPendingDrsCount = 0;
  nPendingSettlementCount = 0;
  nGbEntityRowId: any = -1;

  /* Pradeep 08-05-2025 All handy scan UI linked data model */
  lIsGcAddingWithScanner: boolean = false;
  sActiveDataTab: string = 'AddGcManually';
  sScannedGcNo: string = '7835728977';
  aScannedGcList: ScannedDocInfo[] = [];
  sFilterGcBy: string = "";
  sSearchGcInDrsTable: string = "";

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
    let sUserEntryDrsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    console.log(sUserEntryDrsEntityGraph);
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
      oGbThis.CheckPreviousDayUnsettledFirstMile();
      oGbThis.getEntryPageData();
    });
  }

  getEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getFirstmileEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_DRS_PRINT_URL,LGT_GATEPASS_PRINT_URL,CHECKEWAYBINNNO_TS_HEAD,LGT_MIGRATED_DRS_VERSION",
      "AppListRefNames": "TEMPO_SHEET_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oFirstmileChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PurchaseChargeEmptyRecord"]);
      oGbThis.oSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SaleChargeEmptyRecord"]);
      oGbThis.oDetailSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailSaleChargeEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);
      console.log("oGbThis.oDataEntity", oGbThis.oDataEntity)
      console.log("oGbThis.chargePurchaseDetails", oGbThis.oDataEntity.chargePurchaseDetails)
      oGbThis.lIsCommonMigratedVersion = (oGbThis.oAppVariables["LGT_MIGRATED_DRS_VERSION"] === '1') ? true : false;
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;

      ManageDrsGcScanFlow.resetDrsScanStateOfPage();

      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      //oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupEnableDisableDataMatrix();
      oGbThis.SetPurchasechargeValue();

      oGbThis.oTotal = 0;
      console.log("FirstMileStatus : " + oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Code);
      console.log("FirstMile txt : " + oGbThis.oDataEntity.firstmileHead.FirstmileStatus.Text);
      if (sGbEntityRowId != "-1") {

      }


    });

  }

  /*
    *** Section 2 - All combo and dialogs on page to be setup  ***
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    console.log('from ngAfterViewChecked()');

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
    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageDrsTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFmileVehicle':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;

      case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      //  case 'SelectGcListAvailableForDrsCommonCombo': case 'SelectGcListAvailableForDrsCommonModal':		
      //    oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //    oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
      //    oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
      //    oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
      // oSearchDataSpec.CustomSearchParms['sScannedGcNos'] = '';
      // console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec))
      //    //oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
      //    break;    

      case 'SelectGcListAvailableforFirstmile':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageGcDataActions.getExistingGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;
      case 'SelectGcListforDRSModal':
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
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        oGbThis.oAppLrDataLists = aSelectedRecords;
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListAvailableForDrsCommonModal': case 'SelectGcListAvailableForDrsCommonCombo':
        ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aSelectedRecords, SearchDataMode.Dialog);
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListAvailableforFirstmile':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        //oGbThis.oAppLrDataLists =aSelectedRecords;
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;
      case 'SelectGcListforDRSModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists.length = 0;
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Cash, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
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

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    // oGbThis.addDebugInfo(sShowInDebug);
  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {

      oGbThis.doRefreshOfDrsExpenseDetails();
    }
  }

  doRefreshOfDrsExpenseDetails(): void {

    let oADV: number = 0;
    let oBal: number = 0;
    // for(let i=0; i < oGbThis.oDataEntity.chargePurchaseDetails.length; i++)
    //   {
    //     if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_code !=='@ADV' && oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_code !=='@BAL')
    //     {
    //       if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !==null)
    //       {
    //         if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !==0)
    //         {
    //           oGbThis.oTotal=oGbThis.oTotal+parseFloat(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value);
    //         }
    //       }
    //     }
    //     else
    //     {
    //       if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_code ==='@ADV')
    //       {
    //         if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !==null)
    //         {
    //           if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !==0)
    //           {
    //             oADV=parseFloat(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value);
    //           }
    //         }
    //       }
    //       else if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_code ==='@BAL')
    //       {
    //         if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !==null)
    //         {
    //           if(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !==0)
    //           {
    //             oBal=parseFloat(oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value);
    //           }
    //         }
    //       }
    //     }

    //   }

    oGbThis.oTotal = 0;
    oGbThis.oBalance = 0;
    let Purchaseitems: any;
    //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    Purchaseitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
    if (Purchaseitems) {
      oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
    }

    let PurchaseAdvitems: any;
    //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    PurchaseAdvitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@ADV'));
    if (PurchaseAdvitems) {
      oADV = parseFloat(PurchaseAdvitems.chrg_value);
    }

    let PurchaseBalitems: any;
    //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    PurchaseBalitems = oGbThis.oDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@BAL'));
    if (PurchaseBalitems) {
      oBal = parseFloat(PurchaseBalitems.chrg_value);
      PurchaseBalitems.chrg_value = (parseFloat(oGbThis.oTotal) - parseFloat(oADV.toString())).toFixed(2)
    }
    //oGbThis.oBalance=(parseFloat(oGbThis.Total)-parseFloat(oADV.toString())).toFixed(2);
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
  // getActiveDetailsCount(): number {
  //   return oGbThis.oDataEntity?.drsDetails
  //     ?.filter(x => x.DbAction !== 3).length || 0;
  // }

  // getTotalWeight(): number {
  //   return oGbThis.oDataEntity?.drsDetails
  //     ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
  //     .reduce((sum, item) => sum + (item.LrActualWeight || 0), 0) || 0;
  // }

  // getTotalAmount(): number {
  //   return (oGbThis.oDataEntity?.drsDetails
  //     ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
  //     .reduce((sum, item) => sum + Number(item.CSAmount || 0), 0)) ?? 0;
  // }

  getActiveDetailsCount(): number {
    return oGbThis.oDataEntity?.drsDetails
      ?.filter(x => x.DbAction !== 3).length ?? 0;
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

    if (sControlId == 'FirstMileEntrySave' || sControlId == '@ADV' || sControlId == '@FRT') {
      var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(x => x.Code === oGbThis.oDataEntity.firstmileHead.FirstMileStatus.Code)
      if (TempStatus.RefText == 'SETTLED') {
        sSettled = 'TRUE';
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

  isFreightAllowedToChangePostFirstmileSettled(sDrsSettled: string): boolean {
    let lRetValue: boolean = false, lIsAdminUser: boolean = UtilityService.isAdminUser(oGbThis.oLogisticSessionData);

    if (sDrsSettled !== 'TRUE') {
      lRetValue = true;               // if not settled any user can change
    } else if (lIsAdminUser || (!oGbThis.oDataEntity.firstmileHead.IsDisable)) {
      lRetValue = true;               // else only admin can change
    }
    else if (oGbThis.oDataEntity.firstmileHead.IsDisable) {
      lRetValue = false;               // disable for all
    }
    else {
      lRetValue = false;              // else not allow to change
    }

    /*
    console.log('Alowed to Change FRT post settled = ' + lRetValue + ' ,Is DRS Settled = ' + sDrsSettled + ' , User Access Class = '
      + oGbThis.oLogisticSessionData.LoginUserAccessClass.Text);
    */

    return lRetValue;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.firstmileHead);


  }

  CheckPreviousDayUnsettledFirstMile() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oParams = {
      "nLoginBranch": oSessionData.LoginBranch.Code,
    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetUnSettledFirstmileCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending FirstMile Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        oGbThis.nPendingFirstmileCount = oApiResponse.oDataOutPackets.Result1[0].fmile_count;
        oGbThis.nPendingSettlementCount = oApiResponse.oDataOutPackets.Result1[0].settlement_count;
        console.log("Pending Firstmile Count", oGbThis.nPendingFirstmileCount);
      }
      else { oGbThis.nPendingFirstmileCount = 0; oGbThis.nPendingSettlementCount = 0; }
    }
    );
  }

  onPrintClick(oEntityInfo: any): void {
    console.log('onPrintClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.firstmileHead.FirstmileNo : oEntityInfo.FirstmileNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_DRS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Code);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "first-mile-list";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  GetLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oDrsAppliedCharges: any = {};
      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oAppLrDataLists = oGbThis.oLRData;
      oGbThis.oReceiver = oGbThis.oLRData[0].LrConsignee;
      oDrsAppliedCharges = JSON.parse(oApiResponse.DataOutPackets["DrsAppliedCharges"]);
      oGbThis.oDataEntity.chargesDetails.forEach(function (oChargesDetail: any) {
        let dAppliedAmount: number = parseFloat(oDrsAppliedCharges[oChargesDetail.chrg_code].AppliedAmount);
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

      ManageGcDataActions.addSelectedGcsToDrsEntity();

      // let WsLRID: number=0;
      // WsLRID=parseInt(oGbThis.oLRData[0].Code)
      // let bkBookingAmount: number= parseFloat(oGbThis.oLRData[0].BookingAmount)
      //     if(bkBookingAmount > 0)
      //     {
      //       oGbThis.GetBookingChargesByLR(WsLRID)
      //     }
      oGbThis.oTDS = 0;
      oGbThis.oDeduction = 0;
      oGbThis.oReceiver = "";
      oGbThis.oAppLrDataLists.length = 0;
      // ManageCashSummary.refreshCashSummaryData();
      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus(); 

    });
  }

  addLrtoGrid(oEvent: any): void {

    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oDataEntity.chargesDetails[i].title + " " + oGbThis.oDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDataEntity.chargesDetails[i].chrg_value);
    }
    oGbThis.oAppLrDataLists[0].Receiver = oGbThis.oReceiver;
    oGbThis.oAppLrDataLists[0].AdditionalCharges = addval;
    oGbThis.oAppLrDataLists[0].CSAmount = addval + parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount);

    if (ManageGcDataActions.isAllowGcsToAddInNewMode()) {
      ManageGcDataActions.addSelectedGcsToDrsEntity();
      oGbThis.oReceiver = "";

      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.firstmileHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');

    }
    // console.log(oGbThis.oAppLrDataLists[0].toList());
  }
  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageGcDataActions.removeSelectedGcFromDrsEntity(sTargetId);
  }

  onClickEditClickGcNo() {
    //alert(oGbThis.oLRwID);
    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oDataEntity.chargesDetails[i].title + " " + oGbThis.oDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDataEntity.chargesDetails[i].chrg_value);
    }
    // alert(addval);
    let item: any;
    item = oGbThis.oDataEntity.drsDetails.find(x => x.RowId === oGbThis.oLRwID);
    if (item) {
      if (item.BookingAmount == null) {
        item.BookingAmount = 0;
      }
      item.AdditionalCharges = addval;
      item.CSAmount = addval + parseFloat(item.BookingAmount);
      item.Receiver = oGbThis.oReceiver;
      ///alert(item.CSAmount);
      if (item.drsSalesCharge.length > 0) {
        let arrID: any = [];
        // item.drsSalesCharge.forEach((element, index) => {
        //   if(element.LrID==item.DocumentID && element.ChargesType === oGbThis.oDataEntity.chargesDetails[i].RowId) {
        //     arrID.push(parseInt(element.RowId));
        //   }
        // });

        for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
          var Charge = item.drsSalesCharge.find(x => x.ChargesType === oGbThis.oDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            arrID.push(parseInt(Charge.RowId));
            //oGbThis.oDataEntity.chargesDetails[i].chrg_value=Charge.ChargesAmount;
          }

        }

        arrID.forEach((element) => {

          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), item.drsSalesCharge);
          oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, item.drsSalesCharge)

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
            item.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
          }
        }

      }
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
      let sSMsg: string = "Gc No '{0}' updated to DRS";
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
  onClickEditGcNo(oDrsDtl: any) {
    // let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    // ManageDrsGcDataActions.removeSelectedGcFromDrsEntity(sTargetId);
    oGbThis.ISEDIT = true;
    oGbThis.oLRD = oDrsDtl.LrText;
    oGbThis.oLRwID = oDrsDtl.RowId;
    //oGbThis.oReceiver=  oDrsDtl.LrConsignee

    let item: any;
    item = oGbThis.oDataEntity.drsDetails.find(x => x.RowId === oDrsDtl.RowId);
    if (item) {

      oGbThis.oReceiver = item.Receiver;
      let odrsSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(item.drsSalesCharge)
      if (odrsSalesCharge.length > 0) {


        for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
          var Charge = odrsSalesCharge.find(x => x.ChargesType === oGbThis.oDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            oGbThis.oDataEntity.chargesDetails[i].chrg_value = Charge.ChargesAmount;
          }
          else {
            oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
          }
        }
      }
      else {
        for (var i = 0; i < oGbThis.oDataEntity.chargesDetails.length; i++) {
          oGbThis.oDataEntity.chargesDetails[i].chrg_value = 0;
        }
      }
    }
  }



  onClickBackToDrsViewList(oEvent: any) {
    let sRoutePath: string = "DRSList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  SetPurchasechargeValue(): void {
    if (oGbThis.oDataEntity.drsPurchaseCharges.length > 0) {

      for (let i = 0; i < oGbThis.oDataEntity.drsPurchaseCharges.length; i++) {

        let item: any;
        //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
        item = oGbThis.oDataEntity.chargePurchaseDetails.find(x => x.RowId === oGbThis.oDataEntity.drsPurchaseCharges[i].ChargeHead);
        if (item) {
          item.chrg_value = oGbThis.oDataEntity.drsPurchaseCharges[i].Amount;
        }

      }
    }

  }

  SetupPurchasechargeValue(): void {

    for (let i = 0; i < oGbThis.oDataEntity.chargePurchaseDetails.length; i++) {

      let item: any;

      item = oGbThis.oDataEntity.drsPurchaseCharges.find(x => x.ChargeHead === oGbThis.oDataEntity.chargePurchaseDetails[i].RowId);
      if (item) {
        item.Amount = oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value;
        //item.DataState.DBAction=RafaiOrmDBActionState.Update;

      }
      else {
        let oNewDRSPurchaseChargesEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oFirstmileChargeEmptyRecord));
        oNewDRSPurchaseChargesEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewDRSPurchaseChargesEmptyRecord.ChargeHead = oGbThis.oDataEntity.chargePurchaseDetails[i].RowId;
        oNewDRSPurchaseChargesEmptyRecord.ParentRowId = -1;
        oNewDRSPurchaseChargesEmptyRecord.Amount = oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value;

        if (oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !== null) {
          if (oGbThis.oDataEntity.chargePurchaseDetails[i].chrg_value !== 0) {
            oGbThis.oDataEntity.drsPurchaseCharges.push(oNewDRSPurchaseChargesEmptyRecord);
          }
        }
      }
    }

  }

  FirstMileEntrySave(): void {
    if (oGbThis.IsSaveClicked === true) return;

    let sSettled: string = ';'
    var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(x => x.Code === oGbThis.oDataEntity.firstmileHead.FirstMileStatus.Code)
    if (TempStatus.RefText == 'SETTLED') {
      sSettled = 'TRUE';
    }
    if (sSettled != 'TRUE' || (!oGbThis.oDataEntity.firstmileHead.IsDisable && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin')) {
      let sValidationsFailedMsg: string = oGbThis.DRSError();

      if (sValidationsFailedMsg.length > 0) {
        //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${sValidationsFailedMsg}.  Cannot save DRS.`, oGbThis);
        ManageMsgPanel.showScreenMessage('error', `${sValidationsFailedMsg}.  Cannot save DRS.`, oGbThis);
      }
      else {

        oGbThis.SetupPurchasechargeValue();

        ManageMsgPanel.showScreenMessage('error', "", oGbThis);
        //this.IsSaveClick=true;
        let sUserEntryDrsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
          oDataInPackets: any = { "saveFirstmileEntityGraphMain": sUserEntryDrsEntityGraph },
          oDataSaveInfo: any = {}, sContext = "saveFirstmileEntityGraphMain",
          lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.firstmileHead)

        ManageMsgPanel.showScreenMessage('error', "", oGbThis);

        if (confirm("Are you sure you want to Save Entry?")) {
          oGbThis.IsSaveClicked = true;
          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            oGbThis.IsSaveClicked = false;

            if (oApiResponse.Result < 0) {
              ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
            }
            else if (lIsNewDataEntity) {
              // oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
              oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
              ManageGcDataActions.reloadAllComboData();
              oGbThis.SetPurchasechargeValue();
              // ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              oGbThis.oTotal = 0;
              alert(oApiResponse.DataOutPackets["StatusMsg"]);
              if (oGbThis.IsDirectPrint == true) {
                oGbThis.onPrintDRSClick(oApiResponse.DataOutPackets["DocEntityId"]);

              }
              oGbThis.onClickNewEntry(null, '-1');
            
            }
            else {
              oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
              oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
             // ManageGcDataActions.reloadAllComboData();
             // oGbThis.SetPurchasechargeValue();
              //ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              oGbThis.oTotal = 0;
              alert(oApiResponse.DataOutPackets["StatusMsg"]);
              oGbThis.onClickNewEntry(null, sGbEntityRowId);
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
    // else if (oGbThis.oDataEntity.firstmileHead.VehicleVendor.Text === 'MARKET VEHICLE') {
    //   const freightCharge = oGbThis.oDataEntity.chargePurchaseDetails.find(
    //     x => x.chrg_code === '@FRT'
    //   );

    //   if (!freightCharge || parseFloat(freightCharge.chrg_value) <= 0) {
    //     isval = false;
    //     strString = "{Please enter Freight Amount.}";
    //   }
    // }

    else if (oGbThis.oDataEntity.firstmileHead.DriverNumber != null && (oGbThis.oDataEntity.firstmileHead.DriverNumber != "" && oGbThis.oDataEntity.firstmileHead.DriverNumber.toString().length < 10)) {

      isval = false;
      strString = "{Please Enter Valid Mobile Number.}";

    }

    if (strString.length < 1) {

      if (!ManageGcDataActions.isDRSContainsAtLeastOneGC()) {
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

  defaultFilters(event: any, item: any) {
    if (event.target.value == '') {
      item.chrg_value = 0;
    }
    // const reg = /^\d*(\.\d{0,2})?$/;
    // let input = event.target.value + String.fromCharCode(event.charCode);


    // if (!reg.test(input)) {

    //     event.preventDefault();
    //     item.chrg_value=0;
    //     //event.target.value=0;
    // }
  }


  IntFilter(event: any) {
    const reg = /^\d*$/;
    let input = event.target.value + String.fromCharCode(event.charCode);

    if (!reg.test(input)) {
      event.preventDefault();
    }
  }



  FirstMilePrint(): void {
    // let sDrsPrintUrl: string = oGbThis.oAppVariables['LGT_Drs_PRINT_URL'],
    //   oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    // sDrsPrintUrl = sDrsPrintUrl.replace('{0}', oGbThis.oDataEntity.firstmileHead.DrsId).replace('{1}', oSessionData.LoginUser.Code);
    // sDrsPrintUrl = sDrsPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    // oGbThis.addDebugInfo(sDrsPrintUrl);
    // window.open(sDrsPrintUrl);
  }
  // BalanceDisble(item)
  // {
  //   return ((item.chrg_code == '@BAL') ? true: false)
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

      oGbThis.oBookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["BookingChargesByLRDataEntity"]);

      if (oGbThis.oBookingDataEntity.oChargesDetails.length > 0) {
        for (let i = 0; i < oGbThis.oBookingDataEntity.oChargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oBookingDataEntity.oChargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oBookingDataEntity.oChargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = lr_row_id;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value;

          if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== null) {
            if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== 0) {
              oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value = 0;

              let item: any;
              //oGbThis.oDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
              item = oGbThis.oDataEntity.drsDetails.find(x => x.RowId === DRDttID);
              if (item) {
                item.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
              }

            }
          }
        }
      }
    });
  }
  onPrintDRSClick(oEntityInfo: any): void {
    console.log('onPrintDRSClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.firstmileHead.DRSNo : oEntityInfo;
    oGbThis.openDynamicDrsPrint(sId);
  }

  openDynamicDrsPrint(sId: string): void {
    const oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const sDrsNo: string = (sId || '').trim().length < 1
      ? String(oGbThis.oDataEntity.firstmileHead.DRSNo || '').trim()
      : (sId || '').trim();
    const sPrintUrl = oGbThis.oRouter.serializeUrl(oGbThis.oRouter.createUrlTree(['/App/DynamicPrint'], {
      queryParams: {
        componentId: 'LGT_DRS_PRINT',
        branchRowId: oSessionData.LoginBranch.Code,
        parameters: JSON.stringify({ DRSNo: sDrsNo }),
        LegacySessionId: sGbLegacySessionId
      }
    }));
    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl, '_blank');
  }

  onPrintGatepassClick(oEntityInfo: any): void {
    console.log('onPrintGatepassClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDataEntity.firstmileHead.DRSNo : oEntityInfo.DRSNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_GATEPASS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Code);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  onClickNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "DrsEntryCommon";
    let sRoutePath: string = (oGbThis.lIsCommonMigratedVersion) ? "DrsEntryCommon" : "DRSEntry";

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

  /* Pradeep 08-05-2025 Handy scan changes/additions */
  onGcTabClick(oEvent: any) {
    if (oGbThis.lIsGcAddingWithScanner) {
      oGbThis.sActiveDataTab = oEvent.target.id;
    }
  }

  onGcAddByScannerToggle(oEvent: any) {
    ManageDrsGcScanFlow.resetDrsScanStateOfPage();
  }

  onGcAddByScan(oEvent: any) {
    let oScannedGcNo: ScannedDocInfo = { "Filtered": true, "DocNo": oGbThis.sScannedGcNo, "Index": 0 },
      nNextScanIndex: number = oGbThis.aScannedGcList.length, aSortedGcList: ScannedDocInfo[] = [];
    oGbThis.ScannedGcNoElement.nativeElement.focus();

    if (ManageDrsGcScanFlow.canScannedGcAddedToList(oGbThis.sScannedGcNo)) {
      oScannedGcNo.Index = nNextScanIndex;
      oGbThis.aScannedGcList.push(oScannedGcNo);

      aSortedGcList = oGbThis.aScannedGcList.sort((a: ScannedDocInfo, b: ScannedDocInfo) => b.Index - a.Index);
      oGbThis.aScannedGcNo = aSortedGcList;
    } else {
      ManageMsgPanel.showScreenMessage('error', "Gc No '{0}' already exists in Scanned GC list or DRS details".replace("{0}", oGbThis.sScannedGcNo), oGbThis);
    }
    oGbThis.sScannedGcNo = '';

  }

  removeScannedGcNo(oEvent: any) {
    ManageDrsGcScanFlow.removeScannedGcNo(oEvent.target.id.split('-')[1]);
  }

  onGcFilterInput(oEvent: any) {
    console.log(oGbThis.sFilterGcBy);
    oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo) {
      if (oGbThis.sFilterGcBy.length === 0) {
        oScannedGcNo.Filtered = true;
      } else if (oScannedGcNo.DocNo.indexOf(oGbThis.sFilterGcBy) > -1) {
        oScannedGcNo.Filtered = true;
      } else {
        oScannedGcNo.Filtered = false;
      }
    });
  }

  addScannedGcsToDrs(oEvent: any) {
    console.log('Arrived in addScannedGcsToDrs()');
    ManageDrsGcScanFlow.getExtendedInfoForScannedGcs();
  }
}


/*
  Manage all difference logical code blocks to process for GCs deletion/additions to Drs entity, summary totals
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



ManageDrsGcScanFlow = {
  resetScanGcData: function (): void {
    oGbThis.sScannedGcNo = '';
    oGbThis.aScannedGcList = [];
    oGbThis.sFilterGcBy = '';
    oGbThis.sSearchGcInDrsTable = "";
  },
  resetDrsScanStateOfPage: function (): void {
    oGbThis.sActiveDataTab = (oGbThis.lIsGcAddingWithScanner) ? 'AddGcByDevice' : 'AddGcManually';
    ManageDrsGcScanFlow.resetScanGcData();
  },
  getAllScannedGcNos: function (): string {
    let sRetValue: string = '', aScannedGcNos: string[] = [];

    oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo) {
      aScannedGcNos.push(oScannedGcNo.DocNo);
    });
    sRetValue = aScannedGcNos.join(",");
    return sRetValue;
  },
  removeScannedGcNo(sClickedGcNo: string): void {
    let nWhichIndexToRemove: number = -1;

    oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo, nIndex: number) {
      if (oScannedGcNo.DocNo === sClickedGcNo) { nWhichIndexToRemove = nIndex; }
    });
    oGbThis.aScannedGcList.splice(nWhichIndexToRemove, 1);
  },
  canScannedGcAddedToList: function (sScannedGcNo: string) {
    let lRetValue: boolean = true, aDrsDetailsRecords: any[] = ManageGcDataActions.getNonDeletedDrsDetails(), nFoundGcCounter: number = 0;

    aDrsDetailsRecords.forEach(function (oDrsDetailRecord: any) {
      if (oDrsDetailRecord.LrText === sScannedGcNo) {
        nFoundGcCounter++;
      }
    });

    if (nFoundGcCounter < 1) {
      oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo) {
        if (oScannedGcNo.DocNo === sScannedGcNo) {
          nFoundGcCounter++;
        };
      });
    }

    lRetValue = (nFoundGcCounter > 0) ? false : true;
    return lRetValue;
  },
  getExtendedInfoForScannedGcs: function (): void {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let oDataSaveInfo: any = {}, sContext = "getExtendedInfoForScannedGcs", sAllScannedGcNos: string = ManageDrsGcScanFlow.getAllScannedGcNos(),
      oSqlParms: any = {
        "nTopRows": '10000',
        "sUserSearchText": '%',
        "sUmbrellaSearchText": '%',
        "sExcludeRowIds": "",
        "sLoginBranchRowId": oSessionData.LoginBranch.Code,
        "sCustRowId": '',
        "sScannedGcNos": ManageDrsGcScanFlow.getAllScannedGcNos()
      },
      oDataInPackets: any = { "getExtendedInfoForScannedGcs": JSON.stringify(oSqlParms) };

    if (oGbThis.aScannedGcList.length < 1) {
      ManageMsgPanel.showScreenMessage('error', "No GCs scanned, please at least add one GC and click Add to Drs", oGbThis);
    } else {
      ManageMsgPanel.showScreenMessage('info', "Getting data for server for scanned GC list", oGbThis);
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        let nRejectedGcCount: number = parseInt(oApiResponse.DataOutPackets["RejectedGcCount"]),
          aGcDataToDrs: any[] = JSON.parse(oApiResponse.DataOutPackets["Data"]), lShowSuccessMsg: boolean = false;
        console.log('API call done ' + aGcDataToDrs.length + ',' + nRejectedGcCount + ',' + oApiResponse.DataOutPackets["StatusMsg"]);
        if (nRejectedGcCount < 1) {
          ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aGcDataToDrs, SearchDataMode.Dialog);
          oGbThis.aScannedGcList = [];
          lShowSuccessMsg = true;

        } else if ((nRejectedGcCount > 0) && (aGcDataToDrs.length === 0)) {
          ManageMsgPanel.showScreenMessage('error', 'No valid GC to add to DRS from scanned GC list. Please scan and add valid GCs.', oGbThis);

        } else if ((nRejectedGcCount > 0) && (aGcDataToDrs.length > 0)) {
          oGbThis.oComboDialogService.openConfirmDialog('AddScannedGcsToDrs', 'Confirm to Add',
            oApiResponse.DataOutPackets["StatusMsg"], ['Add Verified GCs to Drs', 'Cancel'], function (sDialogId: string, sButtonText: string) {
              if (sButtonText !== 'Cancel') {
                ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aGcDataToDrs, SearchDataMode.Dialog);
                oGbThis.aScannedGcList = [];
                lShowSuccessMsg = true;
              }
            });
        }

        if (lShowSuccessMsg) {
          ManageMsgPanel.showScreenMessage('info', "Scan more GC nos or save DRS if all are added to Drs", oGbThis);
          oGbThis.onClickEditClickGcNo();
          console.log("oGbThis.oDataEntity?.drsDetails", oGbThis.oDataEntity?.drsDetails)
        }
      });
    }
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

