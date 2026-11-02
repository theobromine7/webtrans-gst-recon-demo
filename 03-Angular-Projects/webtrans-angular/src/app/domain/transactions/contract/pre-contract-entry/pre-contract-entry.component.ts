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
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';


let sGbComponentId = 'LGT_PRE_CNTR';   // Pre Cntr Entry and View list both

let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let ManagePreCntrTypeState: any = {};
let ManagePreCntrGCDDataActions: any = {};
let ManagePreCntrSummary: any = {};
let ManagePreCntrClientValidations: any = {};
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-pre-contract-entry',
  templateUrl: './pre-contract-entry.component.html',
  styleUrls: ['./pre-contract-entry.component.css']
})


export class PreContractEntryComponent implements OnInit {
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

  @ViewChildren('VehiType2AppElm,CntToBr2Branch,ToBr2Branch,CntFrmBr2Branch,FrmBr2Branch,Units2AppElm,GenUnits2AppElm,Items2AppElm,PkgType2AppAlm,Cone2BusCust,CustomerId', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  //lComboSetupDone: boolean = false;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  /* Each page will have these data sets by sure just change 'oDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  oPreCntrDetailEmptyRecordMain: any = {};
  oPreCntrDetailEmptyRecord: any = {};
  oPartyHistoryList: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oSelectedGCDIndex: number = -1;
  nEnableCounter: number = 0;
  lIsPreCntrTypeDisabled: boolean = false;
  IsApprover: number = 0;
  isRowVisible = false;
  /* 
    *** Section 1 - Angular component ngOnInit() i.e. initialize of component: three tasks to be managed here ***            
      (a) get page data then (b) get entity data by row id (c) complete promise 'lPageDataLoaded'
    At end of this steps all model data to render HTML is available and next in flow is combo & dialog initialization
  */
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      const sRawSessionData = this.oLocalStorageService.getData("LegacySessionData");
      const oSessionData = sRawSessionData ? JSON.parse(sRawSessionData) : {};
      sGbLegacySessionId = params['LegacySessionId'] ?? oSessionData.LegacySessionId ?? 'fursungi';
      console.log('EntityRowId:', sGbEntityRowId);
      console.log('LegacySessionId:', sGbLegacySessionId);

      oGbThis.getPreCntrEntryPageData();
    });
  }

  getPreCntrEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getPreCntrEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "MAX_ITEM_IN_GDM,LGT_GDM_NUM_SCHEME_PADSIZE,IsLHSInGDMCompulsory,LGT_GDM_PRINT_URL,PreCntrApproverUser",
      "AppListRefNames": "LR_PAYMENT_TYPES,GDM_STATE,GDM_OPS_STATUS,VEHICLE_OWNER_TYPE,VASULI_MEMO_TYPE,GDM_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["PreCntrDataEntity"]);
      oGbThis.oPreCntrDetailEmptyRecordMain = JSON.parse(oApiResponse.DataOutPackets["PreCntrDetailEmptyRecord"]);
      oGbThis.oPreCntrDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PreCntrDetailEmptyRecord"]);
      oGbThis.oPreCntrDetailEmptyRecord.ChargeType = false;
      oGbThis.oPartyHistoryList = JSON.parse(oApiResponse.DataOutPackets["PartyHistoryList"]);


      oGbThis.lPageDataLoaded = Promise.resolve(true);
      ManagePreCntrTypeState.setup();
      // ManagePreCntrSummary.setupPayTypeRowIdValues(oGbThis.oAppDataLists["LR_PAYMENT_TYPES"]);
      ManagePreCntrSummary.refreshPreCntrSummaryData();
      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      //oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
    });
  }

  /* 
    *** Section 2 - All combo and dialogs on page to be setup  ***     
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    oGbThis = this;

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
    ManagePreCntrTypeState.ManagePreCntrTypeState('ngAfterViewChecked() Combo setups are done');
    //  $('label#SingleGcNoToAdd_label').css('pointer-events','none');   
    //  $('label#SingleGcNoToAdd_label').css('opacity','0.3');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectPreCntrToBranch':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        //oSearchDataSpec.CustomSearchParms['sCntBranchRowId'] = oGbThis.oPreCntrDetailEmptyRecord.CntToBr2Branch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectPreCntrFromBranch':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        //oSearchDataSpec.CustomSearchParms['sCntBranchRowId'] = oGbThis.oPreCntrDetailEmptyRecord.CntFrmBr2Branch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break
      case 'SelectCommonGSTCustomer_PreCntr':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        console.log("Data", oSearchDataSpec);
        oGbThis.hideRow()
        break
      case 'SelectPreCntrCntToBranch': case 'SelectPreCntrCntFromBranch':
      case 'SelectCommonItemList': case 'SelectCommonCustomer_PreCntr':
      case 'SelectCommonVehicleType_PreCntr': case 'SelectCommonPkgList':
      case 'SelectCommonGenUnit': case 'SelectCommonAppUnit':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';

        break;

      // case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor': 
      //   oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';    
      //   oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //  break;

      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectPreCntrToBranch':
        oGbThis.oPreCntrDetailEmptyRecord.ToBr2Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.ToBr2Branch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBr2Branch';
        break;
      case 'SelectPreCntrCntToBranch':
        oGbThis.oPreCntrDetailEmptyRecord.CntToBr2Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.CntToBr2Branch.Text = aSelectedRecords[0].Text;
        oGbThis.oPreCntrDetailEmptyRecord.ToBr2Branch.Code = -1;
        oGbThis.oPreCntrDetailEmptyRecord.ToBr2Branch.Text = null;
        sComboTargetId = 'CntToBr2Branch';
        break;

      case 'SelectPreCntrCntFromBranch':
        oGbThis.oPreCntrDetailEmptyRecord.CntFrmBr2Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.CntFrmBr2Branch.Text = aSelectedRecords[0].Text;
        oGbThis.oPreCntrDetailEmptyRecord.FrmBr2Branch.Code = -1;
        oGbThis.oPreCntrDetailEmptyRecord.FrmBr2Branch.Text = null;
        break;
      case 'SelectPreCntrFromBranch':
        oGbThis.oPreCntrDetailEmptyRecord.FrmBr2Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.FrmBr2Branch.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectCommonGenUnit':
        oGbThis.oPreCntrDetailEmptyRecord.GenUnits2AppElm.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.GenUnits2AppElm.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonAppUnit':
        oGbThis.oPreCntrDetailEmptyRecord.Units2AppElm.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.Units2AppElm.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonItemList':
        oGbThis.oPreCntrDetailEmptyRecord.Items2AppElm.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.Items2AppElm.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectCommonPkgList':
        oGbThis.oPreCntrDetailEmptyRecord.PkgType2AppAlm.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.PkgType2AppAlm.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonCustomer_PreCntr':
        oGbThis.oPreCntrDetailEmptyRecord.Cone2BusCust.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.Cone2BusCust.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonVehicleType_PreCntr':
        oGbThis.oPreCntrDetailEmptyRecord.VehiType2AppElm.Code = aSelectedRecords[0].Code;
        oGbThis.oPreCntrDetailEmptyRecord.VehiType2AppElm.Text = aSelectedRecords[0].Text;

        break;
      case 'SelectCommonGSTCustomer_PreCntr':

        oGbThis.oDataEntity.preCntrHead.CustomerId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.preCntrHead.CustomerId.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.preCntrHead.CustomerGST_No = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.preCntrHead.CustomerName = aSelectedRecords[0].cust_name;
        oGbThis.oDataEntity.preCntrHead.CustomerAddress = aSelectedRecords[0].CustAdd;
        oGbThis.hideRow()
        break
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);
  }
  validateMaxLength(event: KeyboardEvent, maxLength: number): boolean {
    let input = event.target as HTMLInputElement;

    if (input.value.length >= maxLength) {
      event.preventDefault();
      return false;
    }
    return true;
  }

  /* 
    *** Section 3 - All UI handlers  ***           
  */
  onCancelBtnClick(oEvent: any) {
    oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
    oGbThis.oComboDialogService.enableOrDisableComboInputs('VehiType2AppElm,CntToBr2Branch,ToBr2Branch,CntFrmBr2Branch,FrmBr2Branch,Units2AppElm,GenUnits2AppElm,Items2AppElm,PkgType2AppAlm,Cone2BusCust,CustomerId', ((oGbThis.nEnableCounter % 2) === 1 ? true : false));
  }
  onAddBtnClick(oEvent: any) {
    ManagePreCntrGCDDataActions.addSelectedGCDEntity();
  }
  onoppupBtnClick(oEvent: any) {
    oGbThis.Ispopupshow = true
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.preCntrHead);
    // if (sTargetField === 'GdmType') {
    //   ManagePreCntrTypeState.checkAutoPopulateToBranch();
    //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.gdmHead, 'ToBranch', 'ToBranch');
    // } else if (sTargetField === 'ToBranch') {
    //   oGbThis.isGdmRoutesConfigured();
    // }
    ManagePreCntrTypeState.ManagePreCntrTypeState('onFormChangeEvent() is To Branch changed? ' + oEvent.target.id + ',' + sTargetField);
  }

  onClickRemovedGcNo(oEvent: any, sTargetId: any) {
    if (confirm("Are you sure you want to delete this record..!?")) {
      ManagePreCntrGCDDataActions.removeSelectedGCDFromEntity(sTargetId);
    }
  }
  onClickSelectGCD(sTargetId: any) {
    oGbThis.oSelectedGCDIndex = parseInt(sTargetId);
    let oSelectedGCD: any = JSON.parse(JSON.stringify(oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex]));
    oGbThis.oPreCntrDetailEmptyRecord = JSON.parse(JSON.stringify(oSelectedGCD));
    ManagePreCntrGCDDataActions.reloadAllDetailComboData();

  }

  onClickBackToPreCntrViewList(oEvent: any) {
    let sRoutePath: string = "PreCntrViewList";
    oGbThis.oRouter.navigate([sRoutePath],
      {
        queryParams:
          { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
      }
    );
  }
  PreCntrEntryApproveSave(oEvent: any): void {
    oGbThis.oDataEntity.preCntrHead.IsApproved = 1;
    oGbThis.PreCntrEntrySave(oEvent);
  }

  toggleRow() {
    this.isPopupVisible = !this.isPopupVisible;
    this.isRowVisible = !this.isRowVisible;
    if (this.isRowVisible) {
      oGbThis.GetPartyHistoryList();
    }
  }

  // Hide the row when the cross button is clicked
  hideRow() {
    this.isRowVisible = false;
    this.isPopupVisible = false;
  }

  isPopupVisible = false;  // State to track whether the popup is visible or not


  GetPartyHistoryList(): void {
    let lReadyToCallApi = false, sContext = 'GetPartyHistoryList',
      oInputParms: any = {
        "sPartyCode": oGbThis.oDataEntity.preCntrHead.CustomerId.Code
      },
      oDataInPackets: any = { "PreCntrPartyHistorySearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oPartyHistoryList = JSON.parse(oApiResponse.DataOutPackets["PartyHistoryList"]);
    });
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "PreCntrEntry";
    // let sRoutePath: string = "PreCntrEntry";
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

  PreCntrEntrySave(oEvent: any): void {
    let sUserEntryPreCntrEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "savePreCntrEntityGraph": sUserEntryPreCntrEntityGraph },
      oDataSaveInfo: any = {}, sContext = "savePreCntrEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.preCntrHead),
      sValidationsFailedMsg: string = ManagePreCntrClientValidations.isPreCntrEntryReadyToSave();

    if (sValidationsFailedMsg.length > 0) {
      ManageMsgPanel.showScreenMessage('error', sValidationsFailedMsg, oGbThis);
    } else {
      if (confirm("Are you sure you want to Save Pre Cntr Entry?")) {
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          debugger
          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

          } else {
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
                if (sGbEntityRowId == '-1') {
                  oGbThis.onClickGoToNewEntry(oEvent, '-1');
                }
                else { oGbThis.onClickGoToNewEntry(oEvent, updatedrowid); }
                if (lIsNewDataEntity) {
                  ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                  //oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
                  oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                  ManagePreCntrGCDDataActions.reloadAllDetailComboData();
                  ManagePreCntrGCDDataActions.reloadAllHeaderComboData();

                  ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);



                } else {
                  ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                  oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
                  oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                  ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                  ManagePreCntrGCDDataActions.reloadAllHeaderComboData();
                }
              });
          }

          // if (lIsNewDataEntity) {
          //   oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
          //   oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
          //   ManagePreCntrGCDDataActions.reloadAllDetailComboData();
          //   ManagePreCntrGCDDataActions.reloadAllHeaderComboData();

          //   ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);

          // } else {
          //   oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
          //   oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
          //   ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
          //   ManagePreCntrGCDDataActions.reloadAllHeaderComboData();
          // }
          ManagePreCntrTypeState.ManagePreCntrTypeState('Pre Cntr entry loaded');
        });
      }
    }
  }


  PreCntrPrint(): void {
    let sPreCntrPrintUrl: string = oGbThis.oAppVariables['LGT_GDM_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPreCntrPrintUrl = sPreCntrPrintUrl.replace('{0}', oGbThis.oDataEntity.PreCntrHead.PreContract_No).replace('{1}', oSessionData.LoginUser.Code);
    sPreCntrPrintUrl = sPreCntrPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    oGbThis.addDebugInfo(sPreCntrPrintUrl);
    window.open(sPreCntrPrintUrl);
  }



  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  parseDate(dateString: string): Date {
    return new Date(dateString);
  }

  // Helper function to format Date to YYYYMMDD format
  formatDateToYYYYMMDD(date: Date): string {
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}${month}${day}`;
  }
}

ManagePreCntrTypeState = {
  OdcPreCntrTypeRowId: '',
  NonBranchStation: { "Code": "-2", "Text": "" },
  CodeWiseRefText: {},
  setup: function () {

    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    if (oGbThis.oAppVariables['PRECNTRAPPROVERUSER'].includes(oSessionData.LoginUser.Code)) {
      oGbThis.IsApprover = 1;
    }
    if (oGbThis.oDataEntity.preCntrHead.IsApproved == 1) {
      ManageMsgPanel.showScreenMessage('info', "Note: This Pre contract has already been approved.", oGbThis);
    }

  },
  checkAutoPopulateToBranch: function (): void { },
  ManagePreCntrTypeState: function (sContext: string): void {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.preCntrHead),
      aPreCntrDetailsRecords: any[] = ManagePreCntrGCDDataActions.getNonDeletedPreCntrDetails();

  }
}

ManagePreCntrGCDDataActions = {
  reloadAllDetailComboData: function () {

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oPreCntrDetailEmptyRecord, 'VehiType2AppElm,CntToBr2Branch,ToBr2Branch,CntFrmBr2Branch,FrmBr2Branch,Units2AppElm,GenUnits2AppElm,Items2AppElm,PkgType2AppAlm,Cone2BusCust', 'VehiType2AppElm,CntToBr2Branch,ToBr2Branch,CntFrmBr2Branch,FrmBr2Branch,Units2AppElm,GenUnits2AppElm,Items2AppElm,PkgType2AppAlm,Cone2BusCust');

  },
  reloadAllHeaderComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.preCntrHead, 'CustomerId', 'CustomerId');

  },
  getNonDeletedPreCntrDetails: function (): any[] {
    let aPreCntrDetailsRecords: any[] = [];

    oGbThis.oDataEntity.preContractDetails.forEach(oPreCntrDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oPreCntrDetailRow)) {
        aPreCntrDetailsRecords.push(oPreCntrDetailRow);
      }
    });

    return aPreCntrDetailsRecords;
  },
  getExistingGCDRowIds: function (): string {
    let aRetValue: string[] = [], aPreCntrDetailsRecords: any[] = ManagePreCntrGCDDataActions.getNonDeletedPreCntrDetails();

    aPreCntrDetailsRecords.forEach(oPreCntrDetailRow => {
      aRetValue.push(oPreCntrDetailRow.RowId);
    });

    return aRetValue.join();
  },
  isGCDAlreadyExists(oSelectedGCDRecord: any): boolean {
    let lRetValue: boolean = false,
      aPreCntrDetailsRecords: any[] = ManagePreCntrGCDDataActions.getNonDeletedPreCntrDetails();

    lRetValue = aPreCntrDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (
        oDataRecord.FrmBr2Branch.Text === oSelectedGCDRecord.FrmBr2Branch.Text
        && oDataRecord.ToBr2Branch.Text === oSelectedGCDRecord.ToBr2Branch.Text
        && oDataRecord.Units2AppElm.Text === oSelectedGCDRecord.Units2AppElm.Text
        && oDataRecord.Items2AppElm.Text === oSelectedGCDRecord.Items2AppElm.Text
        && oDataRecord.PkgType2AppAlm.Text === oSelectedGCDRecord.PkgType2AppAlm.Text
        && oDataRecord.Cone2BusCust.Text === oSelectedGCDRecord.Cone2BusCust.Text
        && oDataRecord.VehiType2AppElm.Text === oSelectedGCDRecord.VehiType2AppElm.Text


      ) ? true : false;
      console.log('isGCDAlreadyExists() 01 Searching for  duplicate for ');
      return lFound;
    });

    return lRetValue;
  },
  validatePreCntrDetailRecord: function (): string {
    let oRec: any = oGbThis.oPreCntrDetailEmptyRecord, aMissing: string[] = [];
    const isEmpty = (oFk: any): boolean =>
      !oFk || oFk.Text === null || oFk.Text === undefined || String(oFk.Text).trim() === ''
      || oFk.Code === null || oFk.Code === undefined || String(oFk.Code) === '-1';

    if (isEmpty(oRec.FrmBr2Branch)) { aMissing.push('Fr Br'); }
    if (isEmpty(oRec.ToBr2Branch)) { aMissing.push('To Br'); }
    if (isEmpty(oRec.GenUnits2AppElm)) { aMissing.push('Gen Unit'); }
    if (isEmpty(oRec.Units2AppElm)) { aMissing.push('App. Unit'); }
    if (isEmpty(oRec.PkgType2AppAlm)) { aMissing.push('Pkg.Type'); }

    return (aMissing.length > 0)
      ? 'Please select (' + aMissing.join(', ') + ') before adding the Geo Scope.'
      : '';
  },
  addSelectedGCDEntity: function (): void {
    let lisGCDAlreadyExists: boolean = false,
      sDuplicateMsg: string = "From branch,To branch,Unit,Item,Pkg Type,Consignee & Vehicle Type already added to Pre Cntr, cannot add again";

    let sDetailValidationMsg: string = ManagePreCntrGCDDataActions.validatePreCntrDetailRecord();
    if (sDetailValidationMsg.length > 0) {
      ManageMsgPanel.showScreenMessage('error', sDetailValidationMsg, oGbThis);
      return;
    }

    let oSelectedGCD: any = JSON.parse(JSON.stringify(oGbThis.oPreCntrDetailEmptyRecord));

    if (oGbThis.oSelectedGCDIndex == -1) {
      lisGCDAlreadyExists = ManagePreCntrGCDDataActions.isGCDAlreadyExists(oSelectedGCD);

      if (lisGCDAlreadyExists) {
        // sDuplicateMsg = sDuplicateMsg.replace('{0}',oSelectedGCD.FrmBr2Branch.Text +' & '+ oSelectedGCD.ToBr2Branch.Text);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate Geo Scope Details', sDuplicateMsg, ['Ok']);
      }
    }


    if (!lisGCDAlreadyExists) {
      let oNewPreCntrDetailEmptyRecord: any = JSON.parse(JSON.stringify(oSelectedGCD));
      //let oNewPreCntrDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oPreCntrDetailEmptyRecordMain));
      if (oGbThis.oSelectedGCDIndex == -1) {
        oNewPreCntrDetailEmptyRecord.RowId = -UtilityService.getRandomRowId();
        oGbThis.oDataEntity.preContractDetails.push(oNewPreCntrDetailEmptyRecord);
      }
      else {


        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].CntFrmBr2Branch.Code = oSelectedGCD.CntFrmBr2Branch.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].CntFrmBr2Branch.Text = oSelectedGCD.CntFrmBr2Branch.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].FrmBr2Branch.Code = oSelectedGCD.FrmBr2Branch.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].FrmBr2Branch.Text = oSelectedGCD.FrmBr2Branch.Text;


        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].CntToBr2Branch.Code = oSelectedGCD.CntToBr2Branch.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].CntToBr2Branch.Text = oSelectedGCD.CntToBr2Branch.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].ToBr2Branch.Code = oSelectedGCD.ToBr2Branch.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].ToBr2Branch.Text = oSelectedGCD.ToBr2Branch.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].Units2AppElm.Code = oSelectedGCD.Units2AppElm.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].Units2AppElm.Text = oSelectedGCD.Units2AppElm.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].GenUnits2AppElm.Code = oSelectedGCD.GenUnits2AppElm.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].GenUnits2AppElm.Text = oSelectedGCD.GenUnits2AppElm.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].Items2AppElm.Code = oSelectedGCD.Items2AppElm.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].Items2AppElm.Text = oSelectedGCD.Items2AppElm.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].PkgType2AppAlm.Code = oSelectedGCD.PkgType2AppAlm.Code;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].FromKM = oSelectedGCD.FromKM;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].ToKM = oSelectedGCD.ToKM;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].FreightRate = oSelectedGCD.FreightRate;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].ExpressCharges = oSelectedGCD.ExpressCharges;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].HamaliRate = oSelectedGCD.HamaliRate;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].doordeliveryrate = oSelectedGCD.doordeliveryrate;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].Cone2BusCust.Code = oSelectedGCD.Cone2BusCust.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].Cone2BusCust.Text = oSelectedGCD.Cone2BusCust.Text;

        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].VehiType2AppElm.Code = oSelectedGCD.VehiType2AppElm.Code;
        oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].VehiType2AppElm.Text = oSelectedGCD.VehiType2AppElm.Text;

        if (oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex].RowId > 0) {
          oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.preContractDetails[oGbThis.oSelectedGCDIndex]);
        }
      }


      ManagePreCntrSummary.refreshPreCntrSummaryData();
      ManagePreCntrTypeState.ManagePreCntrTypeState('new GCs added');
    }

    //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
    return;
  },
  removeSelectedGCDFromEntity: function (sTargetId: string): void {
    let nRecordIndex: number, nRowId: number = parseInt(sTargetId);
    nRecordIndex = UtilityService.getDataRecordIndexByRowId(nRowId, oGbThis.oDataEntity.preContractDetails);
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oDataEntity.preContractDetails);
    ManagePreCntrSummary.refreshPreCntrSummaryData();
  }
}

ManagePreCntrSummary = {
  PayTypeRowIdValues: {
    "TBB": "0", "TO_PAY": "0", "PAID": "0"
  },
  setupPayTypeRowIdValues: function (aPayTypeDropdown: any[]): void {
    aPayTypeDropdown.forEach(oDropDownElement => {
      ManagePreCntrSummary.PayTypeRowIdValues[oDropDownElement.RefText] = oDropDownElement.Code;
    });
    //oGbThis.sDebugInfo = JSON.stringify(ManagePreCntrSummary.PayTypeRowIdValues);
  },
  refreshPreCntrSummaryData: function (): void {
    oGbThis.oPreCntrDetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oPreCntrDetailEmptyRecordMain));
    ManagePreCntrGCDDataActions.reloadAllDetailComboData();
    oGbThis.oSelectedGCDIndex = -1;
  }
};

ManagePreCntrClientValidations = {
  isPreCntrEntryReadyToSave: function (): string {
    let sValidationResult: string = ManagePreCntrClientValidations.checkPreCntrHeaderData(),
      aNonDeletedPreCntrDetails: any[] = [], nNoOfGeoNosInPreCntr: number = 0;

    if (sValidationResult.length < 1) {
      aNonDeletedPreCntrDetails = ManagePreCntrGCDDataActions.getNonDeletedPreCntrDetails();
      nNoOfGeoNosInPreCntr = aNonDeletedPreCntrDetails.length;

      if (nNoOfGeoNosInPreCntr < 1) {
        sValidationResult = 'Please add at least one Geo Scope';
      }
      //   else if (nNoOfGcNosInGdm > nMaxGcNosAllowed) {
      //   sValidationResult = "Number of GCs added are '{0}'. It exceeded max limit, only '{1}' GCs can be added into GDM.";
      //   sValidationResult = sValidationResult.replace('{0}', nNoOfGcNosInGdm.toString()).replace('{1}', nMaxGcNosAllowed.toString());
      // }
    }
    return sValidationResult;
  },
  checkPreCntrHeaderData: function (): string {
    let sHeaderDataMsg: string = '', aInvalidFields: string[] = [],
      aHeaderMandaotryFields: any[] = [
        { "Field": "CustomerId", "Label": "Customer GST No" },
        { "Field": "CustomerName", "Label": "Customer Name" },
        { "Field": "CustomerAddress", "Label": "Customer Address" },
        { "Field": "CntrEffectiveDate", "Label": "Cntr Effective Date" },
        { "Field": "CntrStartDate", "Label": "Cntr Start Date" },
        { "Field": "CntrEndDate", "Label": "Cntr End Date" }
      ];

    aHeaderMandaotryFields.forEach(oElement => {
      // if (oGbThis.oDataEntity.preCntrHead[oElement.Field].Code !=null && oGbThis.oDataEntity.preCntrHead[oElement.Field].Code === '-1') {
      //   aInvalidFields.push(oElement.Label);
      // }
      // else if(oGbThis.oDataEntity.preCntrHead[oElement.Field]=='')
      // {
      //   aInvalidFields.push(oElement.Label); 
      // }


      if (oGbThis.oDataEntity.preCntrHead[oElement.Field] != null) {
        const fieldData = oGbThis.oDataEntity.preCntrHead[oElement.Field];

        if (fieldData.Code != null && fieldData.Code === '-1') {
          aInvalidFields.push(oElement.Label);
        } else if (fieldData === '') {
          aInvalidFields.push(oElement.Label);
        }
      }
    });

    // Additional validation for date consistency (Start Date < Effective Date < End Date)
    const startDate = oGbThis.oDataEntity.preCntrHead['CntrStartDate'];
    const endDate = oGbThis.oDataEntity.preCntrHead['CntrEndDate'];
    const effectiveDate = oGbThis.oDataEntity.preCntrHead['CntrEffectiveDate'];

    if (startDate && endDate && effectiveDate) {
      // Convert to Date objects for comparison
      // const StartDate = new Date(startDate);
      // const EndDate = new Date(endDate);
      // const EffectiveDate = new Date(effectiveDate);

      if (endDate < startDate) {
        sHeaderDataMsg = 'Cntr End Date should not be less than Cntr Start Date';
      }

      // const formattedStartDate = oGbThis.formatDateToYYYYMMDD(start);
      // const formattedEndDate = oGbThis.formatDateToYYYYMMDD(end);
      // const formattedEffectiveDate = oGbThis.formatDateToYYYYMMDD(effective);

      // // Ensure that Start Date is not after End Date
      // if (start >= end) {
      //     //aInvalidFields.push('Cntr Start Date cannot be after the Cntr End Date');
      //    sHeaderDataMsg=sHeaderDataMsg +'  Start Date cannot be after the End Date'
      // }

      // if (StartDate >= EndDate) {
      //   //aInvalidFields.push('Cntr Start Date cannot be after the Cntr End Date');
      //   sHeaderDataMsg = sHeaderDataMsg + ' Start Date cannot be after the End Date'
      // }

      // // Ensure Effective Date is between Start Date and End Date
      // if (EffectiveDate <= StartDate || EffectiveDate >= EndDate) {
      //   //aInvalidFields.push('Cntr Effective Date must be between the Cntr Start Date and Cntr End Date');
      //   sHeaderDataMsg = sHeaderDataMsg + '  Effective Date must be between the  Start Date and  End Date'
      // }

    }


    if (aInvalidFields.length > 0) {
      sHeaderDataMsg = 'Please enter data for ({0}).'.replace('{0}', aInvalidFields.join());
    }
    return sHeaderDataMsg;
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


