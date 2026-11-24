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

let sGbComponentId = 'LGT_DRS';   // Drs Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let ManageDrsTypeState: any = {};
let ManageDrsGcDataActions: any = {};
let ManageDrsSummary: any = {};
let ManageDrsClientValidations: any = {};
let oGbDrsEnableDisableDataMatrix: any = {};
let ManageDrsGcScanFlow: any = {};
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-drsentrycommon',
  templateUrl: './drsentrycommon.component.html',
  styleUrls: ['./drsentrycommon.component.css']
})
export class DrsentrycommonComponent implements OnInit {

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

  @ViewChildren('VehicleRtoNo,RouteToAdd,Loader,Supervisor,VehicleVendor,LrNo,btnSelectGcListAvailableForDRS,FromLocation,ToLocation', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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


  /* Each page will have these data sets by sure just change 'oDRSDataEntity' to 'o<componentid>DataEntity' */
  oDRSDataEntity: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oDRSDetailEmptyRecord: any = {};
  oDRSRouteEmptyRecord: any = {};
  oSelectedRouteForLink: any = null;
  oCashDetailEmptyRecord: any = {};
  oDRSSaleChargeEmptyRecord: any = {};
  oDRSDetailSaleChargeEmptyRecord: any = {};
  oCashHeadEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  oDRSPurchaseChargesEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsCommonMigratedDrsVersion: boolean = false;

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
  oSelectedRouteToAdd: ObjectReference = { "Code": "-1", "Text": "" };
  ISEDIT: boolean = false;
  oLRD: string = '';
  oLRwID: number = 0;
  nPendingDrsCount = 0;
  nUnsettledcreditdrsCount = 0;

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
    let sUserEntryDrsEntityGraph: string = JSON.stringify(oGbThis.oDRSDataEntity);
    console.log(sUserEntryDrsEntityGraph);
    // this.CalculateGST('1');
    oGbThis.DrsEntrySave();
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
      oGbThis.CheckPreviousDayUnsettledDRS();
      oGbThis.CheckCreditUnFinalSettlementCount();
      oGbThis.getDrsEntryPageData();
    });
  }
  prepareDrsRouteList(): void {
    if (!oGbThis.oDRSDataEntity.drsRoutes) {
      oGbThis.oDRSDataEntity.drsRoutes = [];
    }

    if (oGbThis.oDRSDataEntity.drsRoutes.length < 1 && oGbThis.oDRSDataEntity?.drsHead?.LocalRouteName?.Code > 0) {
      let oNewRoute: any = JSON.parse(JSON.stringify(oGbThis.oDRSRouteEmptyRecord));
      oNewRoute.LocalRouteName.Code = oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Code;
      oNewRoute.LocalRouteName.Text = oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Text;
      oGbThis.oDRSDataEntity.drsRoutes.push(oNewRoute);
    }
  }

  getActiveDrsRoutes(): any[] {
    if (!this.oDRSDataEntity?.drsRoutes) {
      return [];
    }

    return this.oDRSDataEntity.drsRoutes.filter((oRoute: any) =>
      oRoute?.LocalRouteName?.Code > 0 && !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oRoute)
    );
  }

  getRouteSearchIds(): string {
    let aRouteIds: string[] = this.getActiveDrsRoutes().map((oRoute: any) => oRoute.LocalRouteName.Code.toString());
    return aRouteIds.length > 0 ? aRouteIds.join(',') : '-1';
  }

  isDetailRouteOutsideSelectedRoutes(oDrsDetail: any): boolean {
    let aRouteTexts: string[] = this.getActiveDrsRoutes().map((oRoute: any) => (oRoute.LocalRouteName.Text || '').toString().trim().toLowerCase());
    return aRouteTexts.length > 0 && aRouteTexts.indexOf((oDrsDetail.LrConsignee_Route || '').toString().trim().toLowerCase()) < 0;
  }

  addRouteToDrs(oEvent?: any, oSelectedRoute?: any): boolean {
    let oRouteToAdd: any = oSelectedRoute || oGbThis.oSelectedRouteToAdd;

    if (!oRouteToAdd?.Code || oRouteToAdd.Code == '-1') {
      ManageMsgPanel.showScreenMessage('error', "Please select Local Route to add", oGbThis);
      return false;
    }

    oGbThis.prepareDrsRouteList();
    let lRouteAlreadyAdded: boolean = oGbThis.getActiveDrsRoutes().some((oRoute: any) =>
      oRoute.LocalRouteName.Code.toString() === oRouteToAdd.Code.toString()
    );

    if (lRouteAlreadyAdded) {
      ManageMsgPanel.showScreenMessage('error', "Selected Local Route already added", oGbThis);
      return false;
    }

    let oNewRoute: any = JSON.parse(JSON.stringify(oGbThis.oDRSRouteEmptyRecord));
    oNewRoute.LocalRouteName.Code = oRouteToAdd.Code;
    oNewRoute.LocalRouteName.Text = oRouteToAdd.Text;
    oGbThis.oDRSDataEntity.drsRoutes.push(oNewRoute);
    oGbThis.syncHeaderLocalRouteFromRouteList();

    if (!oSelectedRoute) {
      oGbThis.oSelectedRouteToAdd = { "Code": "-1", "Text": "" };
      $("input[name='RouteToAdd_input']").val('');
      $("input[name='RouteToAdd_input']").parent().find(".k-clear-value").addClass('k-hidden');
      ($('#AddDrsRouteModal') as any).modal('hide');
    }

    return true;
  }

  removeRouteFromDrs(oRoute: any): void {
    let nIndexOfRecord: number = oGbThis.oDRSDataEntity.drsRoutes.indexOf(oRoute);
    if (nIndexOfRecord > -1) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nIndexOfRecord, oGbThis.oDRSDataEntity.drsRoutes);
      oGbThis.syncHeaderLocalRouteFromRouteList();
    }
  }

  syncHeaderLocalRouteFromRouteList(): void {
    let aRoutes: any[] = oGbThis.getActiveDrsRoutes();
    if (aRoutes.length > 0) {
      oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Code = aRoutes[0].LocalRouteName.Code;
      oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Text = aRoutes[0].LocalRouteName.Text;
    } else {
      oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Code = '-1';
      oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Text = '';
    }
  }

  onSelectAllChange(event: any): void {
    const isChecked = event.target.checked;

    if (this.getActiveDrsRoutes().length > 0 && this.oDRSDataEntity?.drsDetails) {
      this.oDRSDataEntity.drsDetails.forEach((detail: any) => {
        if (this.isDetailRouteOutsideSelectedRoutes(detail) && !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)) {
          detail.isSelected = isChecked;
        }
      });
    }
  }

  onRowCheckChange(): void {
    if (this.getActiveDrsRoutes().length > 0 && this.oDRSDataEntity?.drsDetails) {
      const activeDetails = this.oDRSDataEntity.drsDetails.filter((detail: any) =>
        this.isDetailRouteOutsideSelectedRoutes(detail) && !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)
      );

      this.oDRSDataEntity.drsHead.isAllSelected = activeDetails.length > 0 && activeDetails.every((detail: any) => detail.isSelected);
    }
  }

  isSubmittingroute: boolean = false;

  LinkConsineeRoute(oEvent: any): void {
    if (this.isSubmittingroute) return;

    const aActiveRoutes = this.getActiveDrsRoutes();
    if (aActiveRoutes.length < 1 || !this.oDRSDataEntity?.drsDetails) return;

    const selectedRecords = this.oDRSDataEntity.drsDetails.filter((detail: any) =>
      detail.isSelected &&
      this.isDetailRouteOutsideSelectedRoutes(detail) &&
      !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)
    );

    if (selectedRecords.length === 0) {
      alert('Please select at least one record to link.');
      return;
    }

    this.oSelectedRouteForLink = null;
    ($('#LinkDrsRouteModal') as any).modal('show');
  }

  onLinkRouteSelectionChange(oRoute: any, oEvent: any): void {
    this.oSelectedRouteForLink = oEvent?.target?.checked ? oRoute : null;
  }

  confirmLinkConsineeRoute(oEvent: any): void {
    if (this.isSubmittingroute) return;

    const oRouteToLink = this.oSelectedRouteForLink;
    if (!oRouteToLink?.LocalRouteName?.Code || oRouteToLink.LocalRouteName.Code == '-1') {
      ManageMsgPanel.showScreenMessage('error', "Please select one Local Route to link", this);
      return;
    }

    const selectedRecords = this.oDRSDataEntity.drsDetails.filter((detail: any) =>
      detail.isSelected &&
      this.isDetailRouteOutsideSelectedRoutes(detail) &&
      !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)
    );

    if (selectedRecords.length === 0) {
      alert('Please select at least one record to link.');
      ($('#LinkDrsRouteModal') as any).modal('hide');
      return;
    }

    const confirmMsg = 'Are you sure you want to Link Selected Consignee to selected local Route?';
    if (!confirm(confirmMsg)) {
      return;
    }

    this.isSubmittingroute = true;
    const commaSeparatedLrs = selectedRecords.map((detail: any) => detail.LrText).join(',');

    let sContext = 'executesp';
    const oInputParms: any = {
      nRowId: commaSeparatedLrs,
      localRoute: oRouteToLink.LocalRouteName.Code.toString()
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_Link_LocalRoute_ToConsinee',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'true'
    };

    const oLocalThis = this;
    oLocalThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
      if (oApiResponse.Result < 0) {
        oLocalThis.isSubmittingroute = false;
        return;
      }

      ($('#LinkDrsRouteModal') as any).modal('hide');
      let dialogTitle = 'Link Route';
      let dialogMessage = 'Local Route link Successfully To selected Consignee!';

      oLocalThis.oComboDialogService
        .openInfoDialog('Success', dialogTitle, dialogMessage, ['ok'])
        .afterClosed()
        .subscribe(() => {
          selectedRecords.forEach((detail: any) => {
            detail.LrConsignee_Route = oRouteToLink.LocalRouteName.Text;
            detail.isSelected = false;
          });

          if (oLocalThis.oDRSDataEntity?.drsHead) {
            oLocalThis.oDRSDataEntity.drsHead.isAllSelected = false;
          }

          oLocalThis.oSelectedRouteForLink = null;
        });

      oLocalThis.isSubmittingroute = false;
    });
  }
// onSelectAllChange(event: any): void {
//   const isChecked = event.target.checked;
//   const headRouteText = this.oDRSDataEntity?.drsHead?.LocalRouteName?.Text;
//   const headRouteCode = this.oDRSDataEntity?.drsHead?.LocalRouteName?.Code;

//   if (headRouteCode > 0 && this.oDRSDataEntity?.drsDetails) {
//     this.oDRSDataEntity.drsDetails.forEach((detail: any) => {
//       // Only check boxes that pass your exact validation rule visibility constraint
//       if (headRouteText !== detail.LrConsignee_Route && !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)) {
//         detail.isSelected = isChecked;
//       }
//     });
//   }
// }
  getDrsEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getDRSEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_COM_LOCAL_ROUTE,LGT_IS_COM_GODOWN,LGT_DRS_PRINT_URL,LGT_GATEPASS_PRINT_URL,CHECKEWAYBINNNO_TS_HEAD,LGT_MIGRATED_DRS_VERSION,LGT_IS_COM_LOCTN,LGT_IS_COM_SUPERVISOR",
      "AppListRefNames": "TEMPO_SHEET_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDRSDataEntity = JSON.parse(oApiResponse.DataOutPackets["DRSDataEntity"]);
      oGbThis.oDRSDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSDetailEmptyRecord"]);
      oGbThis.oDRSRouteEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSRouteEmptyRecord"]);
      oGbThis.oDRSPurchaseChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSPurchaseChargeEmptyRecord"]);
      oGbThis.oDRSSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSSaleChargeEmptyRecord"]);
      oGbThis.oDRSDetailSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSDetailSaleChargeEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);
      console.log("oGbThis.oDRSDataEntity", oGbThis.oDRSDataEntity)
      oGbThis.prepareDrsRouteList();
      oGbThis.lIsCommonMigratedDrsVersion = (oGbThis.oAppVariables["LGT_MIGRATED_DRS_VERSION"] === '1') ? true : false;
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;

      ManageDrsGcScanFlow.resetDrsScanStateOfPage();

      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      //oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupDrsEnableDisableDataMatrix();
      oGbThis.SetPurchasechargeValue();

      oGbThis.oTotal = 0;
      console.log("DRSStatus : " + oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code);
      console.log("DRSStatus txt : " + oGbThis.oDRSDataEntity.drsHead.DRSStatus.Text);
      if (sGbEntityRowId != "-1") {

      }
      if (sGbEntityRowId == '-1') {
        oGbThis.oDRSDataEntity.drsHead.GodownName.Code = oGbThis.oLogisticSessionData.LoginGodown.Code
        oGbThis.oDRSDataEntity.drsHead.GodownName.Text = oGbThis.oLogisticSessionData.LoginGodown.Text
      }
      // setTimeout(function() {  
      //   if(sGbEntityRowId!="-1")
      //   {
      //   oGbThis.oComboDialogService.enableOrDisableComboInputs('VehicleRtoNo', false);
      //   oGbThis.oComboDialogService.enableOrDisableComboInputs('VehicleVendor', false);
      //   oGbThis.oComboDialogService.enableOrDisableComboInputs('Supervisor', false);
      //   oGbThis.oComboDialogService.enableOrDisableComboInputs('Loader', false);
      //   }
      // }, 500); 




    });

  }

  /*
    *** Section 2 - All combo and dialogs on page to be setup  ***
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  // ngAfterViewChecked() {


  //   if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
  //     console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
  //     oGbThis.nComboSetupStage = 1;
  //     //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
  //     oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
  //       oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
  //     //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');
  //   }
  // }

  // comboDialogSetupDoneCallBack(): void {
  //   oGbThis.nComboSetupStage = 2;
  //   // ManageGdmTypeState.manageDrsTypeState('ngAfterViewChecked() Combo setups are done');
  //   $('label#SingleGcNoToAdd_label').css('pointer-events','none');
  //   $('label#SingleGcNoToAdd_label').css('opacity','0.3');
  // }

  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }
  }
  comboDialogSetupDoneCallBack(): void {

    oGbThis.nComboSetupStage = 2;
    //ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');




  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelecLocalRouteParty':
        oGbThis.oSelectedRouteToAdd = oEmptyFk;
        sFieldName = 'RouteToAdd';
        break;

      // case 'SelectBankForBill':
      //   oGbThis.oDataEntity.paymentReceiptHead.ChequeBankLedger = oEmptyFk;
      //   sFieldName = 'ChequeBankLedger';
      //   break;

      default:
    }

    return oPageFkFieldsKeys;
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let sSelectedRoutes: string = oGbThis.getRouteSearchIds();
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectGdmVehicle':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
         case 'SelecLocalRouteParty':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
//
      case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectGcListAvailableForDrsCommonCombo': case 'SelectGcListAvailableForDrsCommonModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oSearchDataSpec.CustomSearchParms['sSearchRoute'] = sSelectedRoutes;
        oSearchDataSpec.CustomSearchParms['sScannedGcNos'] = '';
        console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec))
        //oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;

      case 'SelectGcListAvailableforDRS':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;
      case 'SelectGcListforDRSModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%';
        oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oSearchDataSpec.CustomSearchParms['sSearchRoute'] = sSelectedRoutes;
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

      case 'SelectGdmVehicle':


        oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDRSDataEntity.drsHead, 'VehicleVendor', 'VehicleVendor');
        break;

      case 'SelecLocalRouteParty':
        let nAddedRouteCount: number = 0;
        aSelectedRecords.forEach((oSelectedRoute: any) => {
          let lRouteAdded: boolean = oGbThis.addRouteToDrs(null, {
            Code: oSelectedRoute.Code,
            Text: oSelectedRoute.Text
          });
          if (lRouteAdded) {
            nAddedRouteCount++;
          }
        });

        oGbThis.oSelectedRouteToAdd = { "Code": "-1", "Text": "" };
        $("input[name='RouteToAdd_input']").val('');
        $("input[name='RouteToAdd_input']").parent().find(".k-clear-value").addClass('k-hidden');
        if (nAddedRouteCount > 0) {
          ($('#AddDrsRouteModal') as any).modal('hide');
        }
        
        break;
//
      case 'SelectCommonVehicleVendor':
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.VehicleVendor);

        break;

      case 'SelectCommonContactLoader':
        oGbThis.oDRSDataEntity.drsHead.Loader.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.Loader.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.Loader);

        break;
      //from loacation
      case 'SelectFromLocation':
        oGbThis.oDRSDataEntity.drsHead.FromLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.FromLocation.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.FromLocation);

        break;

      //to location

      case 'SelectToLocation':
        oGbThis.oDRSDataEntity.drsHead.ToLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.ToLocation.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.ToLocation);

        break;

      case 'SelectCommonContactSupervisor':
        oGbThis.oDRSDataEntity.drsHead.Supervisor.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.Supervisor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.Supervisor);

        break;

      case 'SelectGcListAvailableForDrsCommonCombo':
        oGbThis.oAppLrDataLists = aSelectedRecords;
        oGbThis.oReceiver = aSelectedRecords[0].Receiver || aSelectedRecords[0].LrConsignee || "";
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListAvailableForDrsCommonModal':
        ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aSelectedRecords, SearchDataMode.Dialog);
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListAvailableforDRS':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        //oGbThis.oAppLrDataLists =aSelectedRecords;
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;
      // case 'SelectGcListforDRSModal':
      //   console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
      //   oGbThis.oAppLrDataLists = aSelectedRecords;
      //   oGbThis.oAppLrDataLists.forEach(function (oSelectedLr: any) {
      //     oSelectedLr.Receiver = oSelectedLr.Receiver || oSelectedLr.LrConsignee || "";
      //     oSelectedLr.AdditionalCharges = oSelectedLr.AdditionalCharges || 0;
      //     oSelectedLr.CSAmount = parseFloat(oSelectedLr.AdditionalCharges || 0) + parseFloat(oSelectedLr.BookingAmount || 0);
      //   });
      //   ManageDrsGcDataActions.addSelectedGcsToDrsEntity();
      //   console.log('select G ' + oGbThis.oAppLrDataLists);
      //   lHeaderFieldChanged = false;
      //   break;
  case 'SelectGcListforDRSModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists.length = 0;
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Cash, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageDrsGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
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
    // for(let i=0; i < oGbThis.oDRSDataEntity.chargePurchaseDetails.length; i++)
    //   {
    //     if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_code !=='@ADV' && oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_code !=='@BAL')
    //     {
    //       if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !==null)
    //       {
    //         if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !==0)
    //         {
    //           oGbThis.oTotal=oGbThis.oTotal+parseFloat(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value);
    //         }
    //       }
    //     }
    //     else
    //     {
    //       if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_code ==='@ADV')
    //       {
    //         if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !==null)
    //         {
    //           if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !==0)
    //           {
    //             oADV=parseFloat(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value);
    //           }
    //         }
    //       }
    //       else if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_code ==='@BAL')
    //       {
    //         if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !==null)
    //         {
    //           if(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !==0)
    //           {
    //             oBal=parseFloat(oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value);
    //           }
    //         }
    //       }
    //     }

    //   }

    oGbThis.oTotal = 0;
    oGbThis.oBalance = 0;
    let Purchaseitems: any;
    //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    Purchaseitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
    if (Purchaseitems) {
      oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
    }

    let PurchaseAdvitems: any;
    //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    PurchaseAdvitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@ADV'));
    if (PurchaseAdvitems) {
      oADV = parseFloat(PurchaseAdvitems.chrg_value);
    }

    let PurchaseBalitems: any;
    //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    PurchaseBalitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@BAL'));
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
  // getTotalAmount(): number {
  //   return oGbThis.oDRSDataEntity?.drsDetails
  //     ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
  //     .reduce((sum, item) => sum + (item.CSAmount || 0), 0) || 0;
  // }

  // getTotalQuantity(): number {
  //   return oGbThis.oDRSDataEntity?.drsDetails
  //     ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
  //     .reduce((sum, item) => sum + (item.LrQuantity || 0), 0) || 0;
  // }
  // getActiveDetailsCount(): number {
  //   return oGbThis.oDRSDataEntity?.drsDetails
  //     ?.filter(x => x.DbAction !== 3).length || 0;
  // }

  // getTotalWeight(): number {
  //   return oGbThis.oDRSDataEntity?.drsDetails
  //     ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
  //     .reduce((sum, item) => sum + (item.LrActualWeight || 0), 0) || 0;
  // }
  getTotalAmount(): number {
    return (
      oGbThis.oDRSDataEntity?.drsDetails
        ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
        .reduce((sum, item) => {
          const amount = Number(item.CSAmount || 0);
          return sum + (amount > 0 ? amount : Number(item.BookingAmount || 0));
        }, 0)
    ) ?? 0;
  }
  // getTotalAmount(): number {
  //   return (oGbThis.oDRSDataEntity?.drsDetails
  //     ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
  //     .reduce((sum, item) => sum + Number(item.CSAmount || 0), 0)) ?? 0;
  // }

  getTotalQuantity(): number {
    return (oGbThis.oDRSDataEntity?.drsDetails
      ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum, item) => sum + Number(item.LrQuantity || 0), 0)) ?? 0;
  }

  getActiveDetailsCount(): number {
    return oGbThis.oDRSDataEntity?.drsDetails
      ?.filter(x => x.DbAction !== 3).length ?? 0;
  }

  getTotalWeight(): number {
    return (oGbThis.oDRSDataEntity?.drsDetails
      ?.filter(x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum, item) => sum + Number(item.LrActualWeight || 0), 0)) ?? 0;
  }


  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
  setupDrsEnableDisableDataMatrix(): void {
    oGbDrsEnableDisableDataMatrix = {
      "AddGcByDevice": new EnableDisableEntry(ControlType.Html, "(oGbThis.lIsGcAddingWithScanner) ? false : true"),
      //"VehicleRtoNo" : new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),
      "VehicleVendor": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "Supervisor": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "Loader": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1') ? true : false"),
      "@BAL": new EnableDisableEntry(ControlType.Html, "true"),
      "DrsEntrySave": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),
      //"@ADV" : new EnableDisableEntry(ControlType.Html, "(sSettled=='TRUE')? true : false"),
      "@ADV": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),
      "@FRT": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),

    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLhsEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbDrsEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sSettled: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */

    if (sControlId == 'DrsEntrySave' || sControlId == '@ADV' || sControlId == '@FRT') {
      var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(x => x.Code === oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code)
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

  isFreightAllowedToChangePostDrsSettled(sDrsSettled: string): boolean {
    let lRetValue: boolean = false, lIsAdminUser: boolean = UtilityService.isAdminUser(oGbThis.oLogisticSessionData);

    if (sDrsSettled !== 'TRUE') {
      lRetValue = true;               // if not settled any user can change
    } else if (lIsAdminUser || (!oGbThis.oDRSDataEntity.drsHead.IsDisable)) {
      lRetValue = true;               // else only admin can change
    }
    else if (oGbThis.oDRSDataEntity.drsHead.IsDisable) {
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

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDRSDataEntity.drsHead);


  }

  CheckPreviousDayUnsettledDRS() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oParams = {
      "nLoginBranch": oSessionData.LoginBranch.Code,
    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetUnSettledDRSCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending DRS Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        oGbThis.nPendingDrsCount = oApiResponse.oDataOutPackets.Result1[0].drs_count;
        oGbThis.nPendingSettlementCount = oApiResponse.oDataOutPackets.Result1[0].settlement_count;
        console.log("Pending DRS Count", oGbThis.nPendingDrsCount);
      }
      else { oGbThis.nPendingDrsCount = 0; oGbThis.nPendingSettlementCount = 0; }
    }
    );
  }

  CheckCreditUnFinalSettlementCount() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oParams = {
      "nLoginBranch": oSessionData.LoginBranch.Code,
    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetCreditUnFinalSettlementCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending DRS Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        //oGbThis.nUnsettledcreditdrsCount = oApiResponse.oDataOutPackets.Result1[0].CreditUnFinalSettlementCount;
        oGbThis.nUnsettledcreditdrsCount = 0;


      }
      else {
        oGbThis.nUnsettledcreditdrsCount = 0;
      }
    }
    );
  }
  CheckCreditUnFinalSettlementCount1() {
    let sContext = 'executesp',
      sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    const oParams = {
      "LoginBranchRowid": oSessionData.LoginBranch.Code
    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetCreditUnFinalSettlementCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sComponentIdT,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        console.log("Credit Settlement Count Response", oApiResponse);

        if (oApiResponse.Result > 0) {
          oGbThis.nCreditUnFinalSettlementCount =
            oApiResponse.oDataOutPackets.Result1[0].CreditUnFinalSettlementCount;

          console.log("Credit UnFinal Settlement Count",
            oGbThis.nCreditUnFinalSettlementCount);
        }
        else {
          oGbThis.nCreditUnFinalSettlementCount = 0;
        }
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
      oGbThis.oDRSDataEntity.chargesDetails.forEach(function (oChargesDetail: any) {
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

      for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
        oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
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

      ManageDrsGcDataActions.addSelectedGcsToDrsEntity();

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

    if (!oGbThis.oAppLrDataLists || oGbThis.oAppLrDataLists.length < 1) {
      ManageMsgPanel.showScreenMessage('error', "Please select at least one LR to add to DRS", oGbThis);
      return;
    }

    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oDRSDataEntity.chargesDetails[i].title + " " + oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value || 0);
    }

    oGbThis.oAppLrDataLists.forEach(function (oSelectedLr: any) {
      oSelectedLr.Receiver = oGbThis.oReceiver || oSelectedLr.Receiver || oSelectedLr.LrConsignee || "";
      oSelectedLr.AdditionalCharges = addval;
      oSelectedLr.CSAmount = addval + parseFloat(oSelectedLr.BookingAmount || 0);
    });

    if (ManageDrsGcDataActions.isAllowGcsToAddInNewMode()) {
      ManageDrsGcDataActions.addSelectedGcsToDrsEntity();
      oGbThis.oReceiver = "";

      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDRSDataEntity.drsHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');

    }
    // console.log(oGbThis.oAppLrDataLists[0].toList());
  }
  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageDrsGcDataActions.removeSelectedGcFromDrsEntity(sTargetId);
  }

  onClickEditClickGcNo() {
    //alert(oGbThis.oLRwID);
    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oDRSDataEntity.chargesDetails[i].title + " " + oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
    }
    // alert(addval);
    let item: any;
    item = oGbThis.oDRSDataEntity.drsDetails.find(x => x.RowId === oGbThis.oLRwID);
    if (item) {
      item.drsSalesCharge = item.drsSalesCharge || [];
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
        //   if(element.LrID==item.DocumentID && element.ChargesType === oGbThis.oDRSDataEntity.chargesDetails[i].RowId) {
        //     arrID.push(parseInt(element.RowId));
        //   }
        // });

        for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          var Charge = item.drsSalesCharge.find(x => x.ChargesType === oGbThis.oDRSDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            arrID.push(parseInt(Charge.RowId));
            //oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value=Charge.ChargesAmount;
          }

        }

        arrID.forEach((element) => {

          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), item.drsSalesCharge);
          oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, item.drsSalesCharge)

        });


      }

      for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {

        let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
        oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDRSDataEntity.chargesDetails[i].RowId;
        oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code;
        oNewCashChargDetailEmptyRecord.LrID = item.DocumentID;
        oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value;

        if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== null) {
          if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== 0) {

            oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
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
    for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
    }

  }
  onClickEditCancelGcNo() {
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;
    oGbThis.oReceiver = '';
    for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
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
    item = oGbThis.oDRSDataEntity.drsDetails.find(x => x.RowId === oDrsDtl.RowId);
    if (item) {
      item.drsSalesCharge = item.drsSalesCharge || [];

      oGbThis.oReceiver = item.Receiver;
      let odrsSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(item.drsSalesCharge)
      if (odrsSalesCharge.length > 0) {


        for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          var Charge = odrsSalesCharge.find(x => x.ChargesType === oGbThis.oDRSDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = Charge.ChargesAmount;
          }
          else {
            oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
          }
        }
      }
      else {
        for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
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
    if (oGbThis.oDRSDataEntity.drsPurchaseCharges.length > 0) {

      for (let i = 0; i < oGbThis.oDRSDataEntity.drsPurchaseCharges.length; i++) {

        let item: any;
        //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
        item = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => x.RowId === oGbThis.oDRSDataEntity.drsPurchaseCharges[i].ChargeHead);
        if (item) {
          item.chrg_value = oGbThis.oDRSDataEntity.drsPurchaseCharges[i].Amount;
        }

      }
    }

  }

  SetupPurchasechargeValue(): void {

    for (let i = 0; i < oGbThis.oDRSDataEntity.chargePurchaseDetails.length; i++) {

      let item: any;

      item = oGbThis.oDRSDataEntity.drsPurchaseCharges.find(x => x.ChargeHead === oGbThis.oDRSDataEntity.chargePurchaseDetails[i].RowId);
      if (item) {
        item.Amount = oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value;
        //item.DataState.DBAction=RafaiOrmDBActionState.Update;

      }
      else {
        let oNewDRSPurchaseChargesEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSPurchaseChargesEmptyRecord));
        oNewDRSPurchaseChargesEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewDRSPurchaseChargesEmptyRecord.ChargeHead = oGbThis.oDRSDataEntity.chargePurchaseDetails[i].RowId;
        oNewDRSPurchaseChargesEmptyRecord.ParentRowId = -1;
        oNewDRSPurchaseChargesEmptyRecord.Amount = oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value;

        if (oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !== null) {
          if (oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !== 0) {
            oGbThis.oDRSDataEntity.drsPurchaseCharges.push(oNewDRSPurchaseChargesEmptyRecord);
          }
        }
      }
    }

  }

  DrsEntrySave(): void {
    if (oGbThis.IsSaveClicked === true) return;

    if (oGbThis.ISEDIT === true) {
      ManageMsgPanel.showScreenMessage('error', "Please click 'Update LR' before saving the DRS.", oGbThis);
      return;
    }

    let sSettled: string = ';'
    var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(x => x.Code === oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code)
    if (TempStatus.RefText == 'SETTLED') {
      sSettled = 'TRUE';
    }
    if (sSettled != 'TRUE' || (!oGbThis.oDRSDataEntity.drsHead.IsDisable && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin')) {
      let sValidationsFailedMsg: string = oGbThis.DRSError();

      if (sValidationsFailedMsg.length > 0) {
        //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${sValidationsFailedMsg}.  Cannot save DRS.`, oGbThis);
        ManageMsgPanel.showScreenMessage('error', `${sValidationsFailedMsg}.  Cannot save DRS.`, oGbThis);
      }
      else {

        oGbThis.SetupPurchasechargeValue();
        oGbThis.syncHeaderLocalRouteFromRouteList();

        ManageMsgPanel.showScreenMessage('error', "", oGbThis);
        //this.IsSaveClick=true;
        let sUserEntryDrsEntityGraph: string = JSON.stringify(oGbThis.oDRSDataEntity),
          oDataInPackets: any = { "saveDRSEntityGraphMain": sUserEntryDrsEntityGraph },
          oDataSaveInfo: any = {}, sContext = "saveDRSEntityGraphMain",
          lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDRSDataEntity.drsHead)

        ManageMsgPanel.showScreenMessage('error', "", oGbThis);

        if (confirm("Are you sure you want to Save DRS Entry?")) {
          oGbThis.IsSaveClicked = true;
          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            oGbThis.IsSaveClicked = false;

            if (oApiResponse.Result < 0) {
            //  ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
            //  ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
          const errorMsg = oApiResponse.ErrorMsg || '';

  if (errorMsg.toLowerCase().indexOf('duplicate key') !== -1) {

    const dialogMessage = 'This entry seems to have already been saved (possibly by another user or a previous click). ' +
                           'Please click OK and Save again to continue.'
                           + errorMsg;

    oGbThis.oComboDialogService
      .openInfoDialog('Resave', 'Duplicate Entry Found', dialogMessage, ['ok'])
      .afterClosed()
      .subscribe(() => {
      oGbThis.DrsEntrySave();
      });

  } else {
    ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
  }
            }
            else if (lIsNewDataEntity) {
              // oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
              oGbThis.oDRSDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
              ManageDrsGcDataActions.reloadAllComboData();
              oGbThis.SetPurchasechargeValue();
              // ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              oGbThis.oTotal = 0;
              alert(oApiResponse.DataOutPackets["StatusMsg"]);
              if (oGbThis.IsDirectPrint == true) {
                oGbThis.onPrintDRSClick(oApiResponse.DataOutPackets["DocEntityId"]);

              }
              oGbThis.onClickNewEntry(null, '-1');

              oGbThis.onClickNewEntry(null, '-1');
            }
            else {
              oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
              oGbThis.oDRSDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
              ManageDrsGcDataActions.reloadAllComboData();
              oGbThis.SetPurchasechargeValue();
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

  DRSError(): string {
    let sCompLoctn: string = oGbThis.oAppVariables['LGT_IS_COM_LOCTN']
    let sSupervisorcom: string = oGbThis.oAppVariables['LGT_IS_COM_SUPERVISOR']


    let strString: string = "";
    let isval: boolean = true;
    if (oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code == -1) {
      isval = false;
      strString = "{Please select Vehicle No.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }
    if (sCompLoctn == "1") {
      if (oGbThis.oDRSDataEntity.drsHead.FromLocation.Code == -1) {
        isval = false;
        strString = "{Please select From Location.}";
      }
      else if (oGbThis.oDRSDataEntity.drsHead.ToLocation.Code == -1) {
        isval = false;
        strString = "{Please select To Location.}";
      }
    }

 if (sSupervisorcom == "1") {
      if (oGbThis.oDRSDataEntity.drsHead.Supervisor.Code == -1) {
        isval = false;
        strString = "{Please select Supervisor.}";
      }
    
    }

    if (oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code != -1) {

      let vehicleNo = oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Text;
      const validationMsg = UtilityService.validateVehicleNumber(vehicleNo);
      if (validationMsg) {
        isval = false;
        strString = `{${validationMsg}}`;
      }

    }
    //   if(oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code !=-1) {

    //     let vehicleNo = oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Text;

    //     if (vehicleNo) {
    //         // remove hyphens & spaces
    //         vehicleNo = vehicleNo.replace(/[-\s]/g, '').toUpperCase();

    //         const vehicleRegex = /^[A-Z]{2}[0-9]{1,2}[A-Z]{1,2}[0-9]{4}$/;

    //         if (!vehicleRegex.test(vehicleNo)) {
    //             isval = false;
    //             strString = "{Invalid Vehicle Number Format. Example: MH12AB1234}";
    //         }
    //     }
    // }
    else if (oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Code == -1) {
      isval = false;
      strString = "{Please select Vehicle Vendor.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }
    else if (sCompLoctn == "1") {
      if (oGbThis.oDRSDataEntity.drsHead.FromLocation.Code == -1) {
        isval = false;
        strString = "{Please select From Location.}";
      }
      else if (oGbThis.oDRSDataEntity.drsHead.ToLocation.Code == -1) {
        isval = false;
        strString = "{Please select To Location.}";
      }
    }

    else if (oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Text === 'MARKET VEHICLE') {
      const freightCharge = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(
        x => x.chrg_code === '@FRT'
      );

      if (!freightCharge || parseFloat(freightCharge.chrg_value) <= 0) {
        isval = false;
        strString = "{Please enter Freight Amount.}";
      }
    }

    // else if(oGbThis.oDRSDataEntity.drsHead.DriverName==null || oGbThis.oDRSDataEntity.drsHead.DriverName=="")
    // {
    //   isval=false;
    //   strString="{Please Enter Driver Name.}"; 
    //   //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    // }
    else if (oGbThis.oDRSDataEntity.drsHead.DriverNumber != null && (oGbThis.oDRSDataEntity.drsHead.DriverNumber != "" && oGbThis.oDRSDataEntity.drsHead.DriverNumber.toString().length < 10)) {

      isval = false;
      strString = "{Please Enter Valid Mobile Number.}";

    }


    // else if(oGbThis.oDRSDataEntity.drsHead.Supervisor.Code==-1)
    // {
    //   isval=false;
    //   strString="{Please select Supervisor.}"; 
    //   //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    // }

    // else if(oGbThis.oDRSDataEntity.drsHead.Loader.Code==-1)
    // {
    //   isval=false;
    //   strString= "{Please select Loader.}"; 
    //   //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    // }

    if (sGbEntityRowId == '-1' && oGbThis.oAppVariables?.LGT_IS_COM_GODOWN == '1') {
      if (oGbThis.oDRSDataEntity.drsHead.GodownName.Code < 0) {
        isval = false;
        strString = "{Please select Godown From Login Page}";
      }
    }
    //   if (sGbEntityRowId == '-1' && oGbThis.oAppVariables?.LGT_IS_COM_LOCAL_ROUTE == '1') {
    //   if (oGbThis.oDRSDataEntity.drsHead.LocalRouteName.Code < 0) {
    //     isval = false;
    //     strString = "{Please select Local Route}";
    //   }
    // }
    //
    if (strString.length < 1) {
      let aActiveRoutes: any[] = oGbThis.getActiveDrsRoutes();

      if (aActiveRoutes.length > 0) {
        let acheckRoute: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDRSDataEntity.drsDetails);
        let unlinkedRecords = acheckRoute.filter((detail: any) => oGbThis.isDetailRouteOutsideSelectedRoutes(detail));

        if (unlinkedRecords.length > 0) {
          isval = false;
          let sUnlinkedLrs = unlinkedRecords.map((detail: any) => detail.LrText).join(', ');
          strString = `{${sUnlinkedLrs} lr consignee local route is not linked. please link and save}`;
        }
      }
    }
    // 
    if (strString.length < 1) {

      if (!ManageDrsGcDataActions.isDRSContainsAtLeastOneGC()) {
        isval = false;
        strString = "{Please select alteast one LR}";
      }
    }

    if (strString.length < 1) {

      oGbThis.oTotal = 0;
      let oADV: number = 0;
      let oBal: number = 0;

      let Purchaseitems: any;
      //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      Purchaseitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
      if (Purchaseitems != null) {
        if (Purchaseitems.chrg_value !== null) {
          if (Purchaseitems.chrg_value !== 0) {
            oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
          }
        }
      }

      let PurchaseAdvitems: any;
      //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      PurchaseAdvitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@ADV'));
      if (PurchaseAdvitems != null) {
        oADV = parseFloat(PurchaseAdvitems.chrg_value);
      }

      let PurchaseBalitems: any;
      //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      PurchaseBalitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(x => (x.chrg_code === '@BAL'));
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



  DrsPrint(): void {
    oGbThis.openDynamicDrsPrint(oGbThis.oDRSDataEntity.drsHead.DRSNo);
  }
  // BalanceDisble(item)
  // {
  //   return ((item.chrg_code == '@BAL') ? true: false)
  // }
  filterItemsOfType(type) {
    if (type == '1') {
      return oGbThis.oDRSDataEntity.chargePurchaseDetails.filter(x => x.chrg_code !== '@ADV' && x.chrg_code != '@BAL');
    }
    else {
      return oGbThis.oDRSDataEntity.chargePurchaseDetails.filter(x => x.chrg_code === '@ADV' || x.chrg_code === '@BAL');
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
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oBookingDataEntity.oChargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oBookingDataEntity.oChargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = lr_row_id;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value;

          if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== null) {
            if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== 0) {
              oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value = 0;

              let item: any;
              //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
              item = oGbThis.oDRSDataEntity.drsDetails.find(x => x.RowId === DRDttID);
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
    const sId: string = (oEntityInfo == null || Object.keys(oEntityInfo).length < 1)
      ? oGbThis.oDRSDataEntity.drsHead.DRSNo
      : (typeof oEntityInfo === 'object'
        ? (oEntityInfo.DRSNo || oEntityInfo.DocEntityId || oEntityInfo.RowId || '')
        : String(oEntityInfo));
    oGbThis.openDynamicDrsPrint(sId);
  }

  openDynamicDrsPrint(sId: string): void {
    const oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const sDrsNo: string = (sId || '').trim().length < 1
      ? String(oGbThis.oDRSDataEntity.drsHead.DRSNo || '').trim()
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
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDRSDataEntity.drsHead.DRSNo : oEntityInfo.DRSNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_GATEPASS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Text);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  onClickNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "DrsEntryCommon";
    let sRoutePath: string = (oGbThis.lIsCommonMigratedDrsVersion) ? "DrsEntryCommon" : "DRSEntry";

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
ManageDrsGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDRSDataEntity.drsHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDRSDataEntity.drsHead),
      lDrsTypeAndToBranchSelected: boolean = true;

    return lDrsTypeAndToBranchSelected;
  },
  isDRSContainsAtLeastOneGC: function (): boolean {
    let aDRSGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDRSDataEntity.drsDetails),
      lRetValue: boolean = (aDRSGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getNonDeletedDrsDetails: function (): any[] {
    let aDrsDetailsRecords: any[] = [];

    oGbThis.oDRSDataEntity.drsDetails.forEach(oDrsDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oDrsDetailRow)) {
        aDrsDetailsRecords.push(oDrsDetailRow);
      }
    });

    return aDrsDetailsRecords;
  },
  getExistingDrsGcRowIds: function (): string {
    let aRetValue: string[] = [], aDrsDetailsRecords: any[] = ManageDrsGcDataActions.getNonDeletedDrsDetails();

    aDrsDetailsRecords.forEach(function (oDrsDetailsRecord: any) {
      aRetValue.push(oDrsDetailsRecord.DocumentID.toString());
    });

    console.log("getExistingDrsGcRowIds " + aRetValue);

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Code,
      aDrsDetailsRecords: any[] = ManageDrsGcDataActions.getNonDeletedDrsDetails();

    lRetValue = aDrsDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.DocumentID) === parseInt(sLrId)) ? true : false;
      console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DocumentID + ',' + oSelectedGcRecord.sLrId);
      return lFound;
    });

    return lRetValue;
  },
  addSelectedGcsToDrsEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
    let aSelectedLrs: any[] = oGbThis.oAppLrDataLists || [];
    let aDuplicateLrs: string[] = [];
    let aChargeDetails: any[] = JSON.parse(JSON.stringify(oGbThis.oDRSDataEntity.chargesDetails || []));

    if (aSelectedLrs.length < 1) {
      ManageMsgPanel.showScreenMessage('error', "Please select at least one LR to add to DRS", oGbThis);
      return;
    }

    aSelectedLrs = aSelectedLrs.filter(function (oSelectedLr: any) {
      let lIsGcNoAlreadyExists: boolean = ManageDrsGcDataActions.isGcNoAlreadyExists(oSelectedLr);
      if (lIsGcNoAlreadyExists) {
        aDuplicateLrs.push(oSelectedLr.Text);
      }
      return !lIsGcNoAlreadyExists;
    });

    if (aDuplicateLrs.length > 0) {
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', "Gc No '" + aDuplicateLrs.join(", ") + "' already added to Drs, cannot add again", ['Ok']);
    }

    if (aSelectedLrs.length > 0) {

      aSelectedLrs.forEach(oSelectedLr => {
        let DRDttID = UtilityService.getRandomRowId();
        let oNewDRSDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSDetailEmptyRecord));
        oNewDRSDetailEmptyRecord.RowId = DRDttID;
        oNewDRSDetailEmptyRecord.EntryDate = oGbThis.oDRSDataEntity.drsHead.EntryDate;
        oNewDRSDetailEmptyRecord.DocumentStatus.Code = oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code;
        oNewDRSDetailEmptyRecord.DocumentID = oSelectedLr.Code;
        oNewDRSDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewDRSDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewDRSDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;

        oNewDRSDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewDRSDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewDRSDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewDRSDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewDRSDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewDRSDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        oNewDRSDetailEmptyRecord.LrConsignee_Route = oSelectedLr.LrConsignee_Route;
        oNewDRSDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewDRSDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewDRSDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewDRSDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType?.Code || oSelectedLr.LrPaymentType_Code || "-1";
        oNewDRSDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType?.Text || oSelectedLr.LrPaymentType_Text || "";
        oNewDRSDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewDRSDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewDRSDetailEmptyRecord.DirectDelivery = false;
        oNewDRSDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewDRSDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewDRSDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewDRSDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;

        oNewDRSDetailEmptyRecord.drsSalesCharge = JSON.parse(JSON.stringify(oGbThis.oDRSDetailSaleChargeEmptyRecord));

        for (let i = 0; i < aChargeDetails.length; i++) {

          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = aChargeDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = aChargeDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = oSelectedLr.Code;
          oNewCashChargDetailEmptyRecord.ChargesAmount = aChargeDetails[i].chrg_value;

          if (aChargeDetails[i].chrg_value !== null) {
            if (parseFloat(aChargeDetails[i].chrg_value || 0) !== 0) {
              oNewDRSDetailEmptyRecord.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
            }
          }
        }
        oGbThis.oDRSDataEntity.drsDetails.push(oNewDRSDetailEmptyRecord);

        let bkBookingAmount: number = parseFloat(oSelectedLr.BookingAmount)
        // if(bkBookingAmount > 0)
        // {
        //  oGbThis.getBookingChargesByLR(parseInt(oSelectedLr.Code),DRDttID)
        // }

      });

      for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
        oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
      }

      //ManageDrsSummary.refreshDrsSummaryData();          
      // ManageDrsTypeState.manageDrsTypeState('new GCs added');
    }
    oGbThis.oAppLrDataLists.length = 0;
    $("input[name='LrNo_input']").val('');
    $("input[name='LrNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
    $("input[name='LrNo_input']").focus();

    // $("input[name='LrNo_input']").val('');
    // $("input[name='LrNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
    // $("input[name='LrNo_input']").focus();

    //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
    return;
  },
  removeSelectedGcFromDrsEntity: function (sTargetId: string): void {
    let nDrsDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nDrsDtlRowId, oGbThis.oDRSDataEntity.drsDetails);
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nDrsDtlRowId, oGbThis.oDRSDataEntity.drsDetails);
    let oDataRecord: any = oGbThis.oDRSDataEntity.drsDetails[nRecordIndex];


    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oDRSDataEntity.drsDetails);
    let nDrsDtlLrId: number = parseInt(sTargetId.split('-')[0], 10)

    // let item : any;
    // item=oGbThis.oDRSDataEntity.drsDetails.find(x => x.RowId === nDrsDtlRowId);
    //         if(item)
    //         {
    //             if(item.drsSalesCharge.length > 0)
    //             {
    //                 item.drsSalesCharge.forEach((element, index) => {
    //                   oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, item.drsSalesCharge);
    //               });  
    //             }
    //         }

  }
}

// ManageDrsClientValidations = {
//   isDrsEntryReadyToSave: function(): string {
//     let sValidationResult: string = ManageDrsClientValidations.checkDrsHeaderData(),
//       nMaxGcNosAllowed: number = parseInt(oGbThis.oAppVariables["MAX_ITEM_IN_Drs"]),
//       aNonDeletedDrsDetails: any[] = [], nNoOfGcNosInDrs: number = 0,
//       lIsFtlDrsEntry: boolean = ManageDrsTypeState.CodeWiseRefText[oGbThis.oDRSDataEntity.drsHead.DrsType.Code] === 'FTL_Drs' ? true : false;

//     if (sValidationResult.length < 1) {
//       aNonDeletedDrsDetails = ManageDrsGcDataActions.getNonDeletedDrsDetails();
//       nNoOfGcNosInDrs = aNonDeletedDrsDetails.length;

//       if (nNoOfGcNosInDrs < 1) {
//         sValidationResult = 'Please add at least one GC to Drs';
//       } else if (lIsFtlDrsEntry) {
//         if (nNoOfGcNosInDrs > 1) {
//           sValidationResult = "For FTL Drs Type only one GC can be added into Drs.";
//         }
//       } else if (nNoOfGcNosInDrs > nMaxGcNosAllowed) {
//         sValidationResult = "Number of GCs added are '{0}'. It exceeded max limit, only '{1}' GCs can be added into Drs.";
//         sValidationResult = sValidationResult.replace('{0}',nNoOfGcNosInDrs.toString()).replace('{1}',nMaxGcNosAllowed.toString());
//       }
//     }

//     return sValidationResult;
//   },
//   checkDrsHeaderData: function(): string {
//     let sHeaderDataMsg: string = '', aInvalidFields: string[] = [],
//       aHeaderMandaotryFields: any[] = [
//         //{ "Field": "ToBranch", "Label": "To Branch" },
//         { "Field": "VehicleRtoNo", "Label": "Vehicle No" },
//         //{ "Field": "VehicleType", "Label": "Vehicle Type" },
//         { "Field": "VehicleVendor", "Label": "Vehicle Vendor" },
//         //{ "Field": "VehicleNature", "Label": "Vehicle Nature" },
//         { "Field": "Loader", "Label": "Loader" },
//         { "Field": "Supervisor", "Label": "Supervisor" },
//         //{ "Field": "DriverName", "Label": "DriverName" }
//       ];

//     aHeaderMandaotryFields.forEach(oElement => {
//       if (oGbThis.oDRSDataEntity.drsHead[oElement.Field].Code === '-1') {
//         aInvalidFields.push(oElement.Label);
//       }
//     });

//     if (aInvalidFields.length > 0) {
//       sHeaderDataMsg = 'Please enter data for ({0}).'.replace('{0}', aInvalidFields.join());
//     }
//     return sHeaderDataMsg;
//   }
// }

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
    let lRetValue: boolean = true, aDrsDetailsRecords: any[] = ManageDrsGcDataActions.getNonDeletedDrsDetails(), nFoundGcCounter: number = 0;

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
          console.log("oGbThis.oDRSDataEntity?.drsDetails", oGbThis.oDRSDataEntity?.drsDetails)
        }
      });
    }
  },
  addSelectedGcsToDrsEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lIsGcNoAlreadyExists: boolean = false;
    console.log('addSelectedGcsToDrsEntity() 01 ' + aSelectedGcRecords.length);

    if (!lIsGcNoAlreadyExists) {
      aSelectedGcRecords.forEach(function (oSelectedLr: any) {
        let DRDttID = UtilityService.getRandomRowId();
        let oNewDRSDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSDetailEmptyRecord));
        oNewDRSDetailEmptyRecord.RowId = DRDttID;
        oNewDRSDetailEmptyRecord.EntryDate = oGbThis.oDRSDataEntity.drsHead.EntryDate;
        oNewDRSDetailEmptyRecord.DocumentStatus.Code = oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code;

        oNewDRSDetailEmptyRecord.DocumentID = oSelectedLr.Code;
        oNewDRSDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewDRSDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewDRSDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewDRSDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewDRSDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewDRSDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewDRSDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewDRSDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewDRSDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        //  oNewDRSDetailEmptyRecord.LrConsigneeCode = oSelectedLr.LrConsigneeCode;
        oNewDRSDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewDRSDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewDRSDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewDRSDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
        oNewDRSDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
        oNewDRSDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewDRSDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewDRSDetailEmptyRecord.DirectDelivery = false;
        oNewDRSDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewDRSDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewDRSDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewDRSDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;

        oNewDRSDetailEmptyRecord.drsSalesCharge = JSON.parse(JSON.stringify(oGbThis.oDRSDetailSaleChargeEmptyRecord));

        for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDRSDataEntity.chargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = oSelectedLr.Code;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value;

          if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== null) {
            if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== 0) {
              oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
              oNewDRSDetailEmptyRecord.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
            }
          }
        }
        oGbThis.oDRSDataEntity.drsDetails.push(oNewDRSDetailEmptyRecord);
        let bkBookingAmount: number = parseFloat(oSelectedLr.BookingAmount)
        // if(bkBookingAmount > 0)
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
