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
import { ObjectReference, LogisticSessionData, MsgType, EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';
import { getJSON } from 'jquery';

interface SettlementSummaryRecord {
  GCCount: number,
  Quantity: number,
  Weight: number,
  Amount: number
}

let sGbComponentId = 'LGT_SET';   // Settlement Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageSettlementTypeState: any = {};
let ManageSettlementGcDataActions: any = {};
let ManageSettlementSummary: any = {};
let ManageSettlementClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageMsgPanel: any = {};
let oGbSettlementEnableDisableDataMatrix: any = {};




@Component({
  selector: 'app-sngt-settlement-entry',
  templateUrl: './sngt-settlement-entry.component.html',
  styleUrls: ['./sngt-settlement-entry.component.css']
})
export class SngtSettlementEntryComponent implements OnInit {

  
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
  
  
    @ViewChildren('PartyWise,Bank,AssigneePerson,TemposheetNo,LRNo,btnSelectGcListAvailableForSett', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
    @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
    @ViewChild('modalbutton') SettlementsummaryModal;
    sticky: boolean = false;
    sDebugInfo: string = '';
    sUxMsg: string = '';
    sUxMsgMode: string = '';
    lPageDataLoaded: Promise<boolean>;
    //lComboSetupDone: boolean = false;
    nComboSetupStage: number = 0;
    oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));
  
    /* Each page will have these data sets by sure just change 'oSettlementDataEntity' to 'o<componentid>DataEntity' */
    oSettlementDataEntity: any = {};
    oSettlementDetailEmptyRecord: any = {};
    oAppVariables: any = {};
    oAppDataLists: any = {};
    oDropdownBankList: any = {};
    oTemposheetData1: any = {};
    nEnableCounter: number = 0;
    lIsSettlementTypeDisabled: boolean = false;
    oTemposheetChallenData: any = {};
    oGCChallenEntityData: any = {};
    ISShow: boolean = true;
    ISPartyModl: boolean = true;
    oTransactionDate: any = '';
    oSelectedSettlementType: string = 'Temposheet';
    ISTempo: boolean = true;
    ISVarFinal: boolean = false;
    ISGC: boolean = false;
    ISParty: boolean = false;
    IsPostDone: number = 0;
    GCRTO: number = 0; GCRETURN: number = 0; GCDELIVERY_DONE: number = 0; GCCash: number = 0; GCBank: number = 0; GCCredit: number = 0;
    GCRTOCSAmount: number = 0; GCRETURNCSAmount: number = 0; GCDELIVERY_DONECSAmount: number = 0; GCCashCSAmount: number = 0; GCBankCSAmount: number = 0; GCCreditCSAmount: number = 0;
    GCRTOdedAmount: number = 0; GCRETURNdedAmount: number = 0; GCDELIVERY_DONEdedAmount: number = 0; GCCashdedAmount: number = 0; GCBankdedAmount: number = 0; GCCreditdedAmount: number = 0;
    GCRTOTotalAmount: number = 0; GCRETURNTotalAmount: number = 0; GCDELIVERY_DONETotalAmount: number = 0; GCCashTotalAmount: number = 0; GCBankTotalAmount: number = 0; GCCreditTotalAmount: number = 0;
    GCTotalAmount: number = 0; GCDedTotalAmount: number = 0; GCAmount: number = 0; GCCount: number = 0;
    amounttoberecived: number = 0; MainDeduction: number = 0; NetAmount: number = 0;
    GCRTOTDSAmount: number = 0;
    GCRTODdelAmount: number = 0;
    GCRTOHamaliAmount: number = 0;
    //  GCRTOHamaliAmount GCRTODdelAmount
    GCRETURNTDSAmount: number = 0;
    GCRETURNHamaliAmount: number = 0; GCRETURNDdelAmount: number = 0;
    GCDELIVERY_DONETDSAmount: number = 0; GCCashTDSAmount: number = 0;
    GCCashDdelAmount: number = 0; GCCashhamaliAmount: number = 0;
    GCBankTDSAmount: number = 0;
    GCBankHamaliAmount: number = 0;
    GCBankDdelAmount: number = 0;
    // GCBankHamaliAmount  GCBankDdelAmount
  
    GCCreditTDSAmount: number = 0;
  
    GCCreditDDelAmount: number = 0;
    GCCreditHamaliAmount: number = 0;
    GCTDSTotalAmount: number = 0;
    GCDdelTotalAmount: number = 0;
    GCHamaliTotalAmount: number = 0;
  
    MainTDS: number = 0;
    MainDDel: number = 0;
    MainHamali: number = 0;
    IsSaveClicked: boolean = false;
    @HostListener('body:scroll', ['$event']) handleScroll() {
      const windowScroll = $("body")[0].scrollTop;
      if (this.menuElement.first.nativeElement.scrollHeight + 97 <= windowScroll) {
        this.sticky = true;
      }
      else {
        this.sticky = false;
      }
    }
    @HostListener('document:keydown.control.s', ['$event']) onKeydownHandler(event: KeyboardEvent) {
      event.preventDefault();
      let sUserEntryCashEntityGraph: string = JSON.stringify(oGbThis.oCashDataEntity);
      console.log(sUserEntryCashEntityGraph);
  
      this.SettlementEntrySave(event);
    }
  
    @HostListener('document:keydown.control.x', ['$event']) onKeydownHandlerX(event: KeyboardEvent) {
      event.preventDefault();
      let sUserEntryCashEntityGraph: string = JSON.stringify(oGbThis.oCashDataEntity);
      console.log(sUserEntryCashEntityGraph);
  
      this.onClickNewEntry(event, '-1');
    }
  
    // @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    //     console.log('Submitted');
    //     event.preventDefault();
    //     this.addLrtoGrid();
    // }
  
    ngOnInit(): void {
      oGbThis = this;
  
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        sGbEntityRowId = params['EntityRowId'];
        sGbLegacySessionId = params['LegacySessionId'];
        oGbThis.getSettlementEntryPageData();
      });
    }
  
    getSettlementEntryPageData(): void {
      let lReadyToCallApi = false, sContext = 'getSettlementEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "LGT_IS_COM_MODE_CRED,LGT_IS_PARTIAL_DS,LGT_IS_COM_MODE_UPI,LGT_IS_COM_MODE_UPI_CRED,LGT_ISDEFAULT_CHEQUE,ISCOMPUSORYTSHAMALIANDDOORDEL,LGT_ISDEFAULT_CASH,LGT_IS_DISABLEFINALNONADMIN,LGT_ISDEFAULT_CASHGC,LGT_IS_EDITADMINFINAL,WEIGHTOFGCLOCKFOREXPS,LGT_DRS_SETTLEMENT_PRINT_URL,Lgt_disableCSdrs_Deducton,Lgt_disableTds",
        "AppListRefNames": "BILL_RECEIPT_TYPES,SETTLEMENT_STATUS",
        "EntityRowId": sGbEntityRowId
      };
  
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);
  
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oSettlementDataEntity = JSON.parse(oApiResponse.DataOutPackets["SettlementDataEntity"]);
        console.log("oSettlementDataEntity.SettlementHead.EntryDate", oGbThis.oSettlementDataEntity.SettlementHead.EntryDate);
        // ✅ Convert date only when creating a new record
        if (sGbEntityRowId === '-1') {
  
          const backendDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.CreateDate);
          const local = new Date(backendDate.getTime() - backendDate.getTimezoneOffset() * 60000)
            .toISOString()
            .slice(0, 16); // "yyyy-MM-ddTHH:mm"
  
          oGbThis.oSettlementDataEntity.SettlementHead.EntryDate = local;
  
  
        }
        //
  
        let sCompCredit: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_CRED']
        let sCompUpi: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_UPI']
        let sCompUpiCred: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_UPI_CRED']
        const cashobj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          x => x.Text.toUpperCase() === "CASH"
        );
        if (sGbEntityRowId == '-1') {
          if (sCompCredit == "1") {
            const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
              x => x.Text.toUpperCase() === "CREDIT"
            );
  
            if (cardswapObj) {
              oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cardswapObj;
            } else {
              oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cashobj;
  
            }
          }
          else if (sCompUpi == "1") {
            const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
              x => x.Text.toUpperCase() === "UPI"
            );
  
            if (cardswapObj) {
              oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cardswapObj;
            } else {
              oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cashobj;
  
            }
          }
          else if (sCompUpiCred == "1") {
            const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
              x => x.Text.toUpperCase() === "UPI CREDIT"
            );
  
            if (cardswapObj) {
              oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cardswapObj;
            } else {
              oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cashobj;
  
            }
          }
  
  
        }
        //
  
        oGbThis.checkApproveAccess(oGbThis.oLogisticSessionData.LoginUser.Code);
        oGbThis.checkApproveAccessfortds(oGbThis.oLogisticSessionData.LoginUser.Code);
        oGbThis.checkApproveAccessforfinalandclose(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code);
  
  
        oGbThis.oSettlementDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SettlementDetailEmptyRecord"]);
        oGbThis.oDropdownBankList = JSON.parse(oApiResponse.DataOutPackets["DropdownBankList"]);
        oGbThis.setupSettlementVariable();
        oGbThis.onModeOfReceiptChange(oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code);
        oGbThis.lPageDataLoaded = Promise.resolve(true);
  
        oGbThis.setupSettlementEnableDisableDataMatrix();
        //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
  
        //oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
  
        ManageSettlementSummary.refreshSettlementSummaryData();
  
  
  
  
      });
    }
    isApproveAccessfinalandclose: boolean = false;
  
    checkApproveAccessforfinalandclose(loginUserRowId: number): void {
      const rfqControl = oGbThis.oAppVariables?.LGT_IS_DISABLEFINALNONADMIN;
  
      if (rfqControl) {
        const controlIds = rfqControl.split(',').map(id => id.trim());
        this.isApproveAccessfinalandclose = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
      } else {
        this.isApproveAccessfinalandclose = false;
      }
      // if(rfqControl===undefined)
      //   {
      //     this.isApproveAccessfinalandclose = true; 
  
      //   }
      console.log("isApproveAccesstds", this.isApproveAccessfinalandclose)
    }
    shouldDisableFinalClose: Boolean = false;
    onModeOfReceiptChange(selectedCode: string) {
      const Code = selectedCode;
      const selectedObj = this.oAppDataLists.BILL_RECEIPT_TYPES
        .find(x => x.Code === Code);
  
      if (selectedObj) {
        //  oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = selectedObj.Text;
      }
      const selectedOption = this.oAppDataLists.BILL_RECEIPT_TYPES
        .find(x => x.Code === selectedCode);
  
      // if (selectedOption && selectedOption.Text === "Cash") {
      //   this.ISVarFinal = true;   
      // } else {
      //   //this.ISVarFinal = false;  
      // }
      if (!oGbThis.isApproveAccessfinalandclose && oGbThis.oSelectedSettlementType == 'GCWise') {
        if (selectedOption.Text !== "Cash" && selectedOption.Text !== "Credit") {
          this.ISVarFinal = false;
          this.shouldDisableFinalClose = true;
        } else {
          this.shouldDisableFinalClose = false;
        }
      }
      oGbThis.oSettlementDataEntity.SettlementHead.isFinal = this.ISVarFinal ? 1 : 0;
  
    }
    isApproveAccessdeduction: boolean = false;
  
    checkApproveAccess(loginUserRowId: number): void {
      // const rfqControl = oGbThis.oAppVariables?.Lgt_disableCSdrs_Deducton;
  
      const rfqControl = oGbThis.oAppVariables?.LGT_DISABLECSDRS_DEDUCTON;
      if (rfqControl) {
        const controlIds = rfqControl.split(',').map(id => id.trim());
        this.isApproveAccessdeduction = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
      } else {
        this.isApproveAccessdeduction = false;
      }
      if (rfqControl === undefined) {
        this.isApproveAccessdeduction = true;
  
      }
    }
    isApproveAccesstds: boolean = false;
  
    checkApproveAccessfortds(loginUserRowId: number): void {
      //const rfqControl = oGbThis.oAppVariables?.Lgt_disableTds;
      const rfqControl = oGbThis.oAppVariables?.LGT_DISABLETDS;
  
      if (rfqControl) {
        const controlIds = rfqControl.split(',').map(id => id.trim());
        this.isApproveAccesstds = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
      } else {
        this.isApproveAccesstds = false;
      }
      if (rfqControl === undefined) {
        this.isApproveAccesstds = true;
  
      }
      console.log("isApproveAccesstds", this.isApproveAccesstds)
    }
  
    decimalFilter(event: any) {
      const reg = /^\d*(\.\d{0,2})?$/;
      let input = event.target.value + String.fromCharCode(event.charCode);
  
  
      if (!reg.test(input)) {
  
        event.preventDefault();
        //event.target.value=0;
      }
    }
  
    defaultFilter(event: any, item: any, values: any) {
  
      if (item == 'TDS') {
        if (values.TDS == '') {
          values.TDS = 0;
        }
      }
      else if (item == 'DED') {
        if (values.Deduction == '') {
          values.Deduction = 0;
        }
      }
  
    }
  
    setupSettlementVariable(): void {
      if (sGbEntityRowId != "-1") {
        console.log("tdate : " + oGbThis.oSettlementDataEntity.SettlementHead.transaction_date.toString());
        var date = new Date(oGbThis.oSettlementDataEntity.SettlementHead.transaction_date.toString())
  
        oGbThis.oSettlementDataEntity.SettlementHead.transaction_date = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
        console.log("tdate cnvrt: " + new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10));
  
        // var backendDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.EntryDate);
  
        // const local = new Date(
        //   backendDate.getTime() - backendDate.getTimezoneOffset() * 60000
        // ).toISOString().slice(0, 16); // yyyy-MM-ddTHH:mm
        // var EntryDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.EntryDate)
  
        //oGbThis.oSettlementDataEntity.SettlementHead.EntryDate = new Date(EntryDate.getTime() - EntryDate.getTimezoneOffset() * 60000).toISOString().substring(0,10); ;
      }
      else {
        oGbThis.oSettlementDataEntity.SettlementHead.transaction_date = (new Date()).toISOString().substring(0, 10);
      }
  
      oGbThis.IsPostDone = oGbThis.oSettlementDataEntity.SettlementHead.isFinal;
  
      if (oGbThis.IsPostDone == 1) {
        oGbThis.ISVarFinal = true;
      }
  
      oGbThis.oSettlementDataEntity.SettlementDetail.forEach(element => {
        //element.transaction_date =(new Date(element.transaction_date.toString())).toISOString().substring(0,10)
        var date = new Date(element.transaction_date.toString())
  
        element.transaction_date = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
  
      });
  
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
        oGbThis.oSelectedSettlementType = 'Temposheet';
        oGbThis.ISTempo = true;
        oGbThis.ISGC = false;
        oGbThis.ISParty = false;
        oGbThis.ISShow = true;
        oGbThis.ISPartyModl = true;
  
      }
      else if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 2) {
        oGbThis.oSelectedSettlementType = 'GCWise';
  
        oGbThis.ISTempo = false;
        oGbThis.ISGC = true;
        oGbThis.ISParty = false;
        oGbThis.ISShow = false;
        oGbThis.ISPartyModl = false;
      }
      else if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 3) {
  
        oGbThis.oSelectedSettlementType = 'PartyWise';
  
        oGbThis.ISTempo = false;
        oGbThis.ISGC = false;
        oGbThis.ISParty = true;
        oGbThis.ISShow = false;
        oGbThis.ISPartyModl = true;
  
  
      }
    }
  
    /* 
      *** Section 2 - All combo and dialogs on page to be setup  ***     
    */
    ngAfterViewInit() {
      console.log('from ngAfterViewInit()');
      
    }
  
    // ngAfterViewChecked() {
    //   oGbThis = this;
  
  
    //   if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
    //     console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
    //     oGbThis.nComboSetupStage = 1;
    //     //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
    //     oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
    //       oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    //     //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');  
  
    //   }
    // }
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
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
  }

  
    comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
  
      switch (oSearchDataSpec.ConfigId) {
  
  
        case 'SelectCommonCustomer':
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
          oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
          break;
  
        case 'SelectCommonBank':
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
          oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
         oSearchDataSpec.CustomSearchParms['paymode'] = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;

          break;
           case 'selectAssignToPerson':
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
          oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
          break;
          
  
        case 'SelectTemposheet':
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
          oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
          break;
  
        case 'SelectChallenHeadForSettlement':
          let spartyselect: boolean = true;
          oGbThis.checkApproveAccess(oGbThis.oLogisticSessionData.LoginUser.Code);
          oGbThis.checkApproveAccessfortds(oGbThis.oLogisticSessionData.LoginUser.Code);
          if (oGbThis.oSelectedSettlementType == 'PartyWise') {
            if (parseInt(oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code) <= 0) {
              spartyselect = false;
              alert("Please select Party to process Settlement");
  
            }
          }
          if (spartyselect) {
            oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
            oSearchDataSpec.CustomSearchParms['AssigneeRowid'] = oGbThis.oSettlementDataEntity.SettlementHead.AssigneePerson.Code || '-1';
            oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
            //oSearchDataSpec.ExcludeRowIds = ManageCashGcDataActions.getExistingCashGcRowIds();
            oSearchDataSpec.CustomSearchParms['sCustRowId'] = parseInt(oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code) <= 0 ? '' : oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code;
            console.log("search : lID: " + oSessionData.LoginBranch.Code + " Utext: " + oSearchDataSpec.UserSearchText + " customer :" + (oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code <= 0 ? '' : oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code));
            console.log("Assignee  : lID: " + oGbThis.oSettlementDataEntity.SettlementHead.AssigneePerson.Code );
          
          }
          break;
        case 'SelectChallenModal':
          let spartyselectModal: boolean = true;
          if (oGbThis.oSelectedSettlementType == 'PartyWise') {
            if (oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code <= 0) {
              spartyselectModal = false;
              alert("Please select Party to process Settlement");
  
            }
          }
          if (spartyselectModal) {
            oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
            oSearchDataSpec.UserSearchText = '%';
            //oSearchDataSpec.ExcludeRowIds = ManageCashGcDataActions.getExistingCashGcRowIds();
             oSearchDataSpec.CustomSearchParms['AssigneeRowid'] = oGbThis.oSettlementDataEntity.SettlementHead.AssigneePerson.Code || '-1';

            oSearchDataSpec.CustomSearchParms['sCustRowId'] = oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code <= 0 ? '' : oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code;
            console.log("SelectChallenModal search : lID: " + oSessionData.LoginBranch.Code + " Utext: " + oSearchDataSpec.UserSearchText + " customer :" + (oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code <= 0 ? '' : oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code));
  
          }
          break;
        default:
      }
  
      return oSearchDataSpec;
    }
    comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
        let oPageFkFieldsKeys: any = {};  // to be expanded more later
        let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
        switch (sSearchDataConfigId) {
          case 'selectAssignToPerson':
           oGbThis.oSettlementDataEntity.SettlementHead.AssigneePerson= oEmptyFk;
            sFieldName = 'AssigneePerson';
            break
    
          default:
        }
        return oPageFkFieldsKeys;
      }
    comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
      let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
      let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
      if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
  
      switch (sSearchDataConfigId) {
  
  
        case 'SelectTemposheet':
          if (oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code < 0) {
            oGbThis.oTemposheetData = aSelectedRecords;
            console.log('select T ' + oGbThis.oTemposheetData);
            oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code = aSelectedRecords[0].Code;
            oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Text = aSelectedRecords[0].Text;
            oGbThis.oSettlementDataEntity.SettlementHead.RtoNo.Code = aSelectedRecords[0].ts_vehicle2vehicle;
            oGbThis.oSettlementDataEntity.SettlementHead.RtoNo.Text = aSelectedRecords[0].rto_no;
            oGbThis.oSettlementDataEntity.SettlementHead.Suppervisor.Code = aSelectedRecords[0].temposheet_superviser2contact;
            oGbThis.oSettlementDataEntity.SettlementHead.Suppervisor.Text = aSelectedRecords[0].Supervisor_text;
               // ManageSettlementGcDataActions.reloadAllComboData();
         oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSettlementDataEntity.SettlementHead, 'RtoNo,Suppervisor', 'RtoNo,Suppervisor');

      //oGbThis.oComboDialogService.autoPopulateComboTexts( oGbThis.oSettlementDataEntity.SettlementHead, 'RtoNo,Suppervisor', 'VehRtoNoicleRtoNo,Suppervisor');

            oGbThis.addLrtoGrid();
            oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', false);
            oGbThis.onFormChangeEvent({ "target": { "id": 'TemposheetNo' } });
            lHeaderFieldChanged = false;
          }
          break;
  
        case 'SelectChallenHeadForSettlement':
          console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
  
  
          oGbThis.oAppLrDataLists = aSelectedRecords;
  
          oGbThis.addLrtoGrid();
          lHeaderFieldChanged = false;
  
          break;
        case 'SelectChallenModal':
          console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
          oGbThis.oAppLrDataLists = aSelectedRecords;
          console.log('select G ', oGbThis.oAppLrDataLists);
          let lIsGcNoAlreadyExists: boolean = false,
            lIssSingleLr: boolean = false,
            sDuplicateMsg: string = "Gc No '{0}' already added to Settlement, cannot add again",
            sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
          for (var i = 0; i < aSelectedRecords.length; i++) {
            lIsGcNoAlreadyExists = ManageSettlementGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);;
            //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
            if (lIsGcNoAlreadyExists) {
              sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedRecords[i].InvoiceNo);
              oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
  
  
              break;
            }
          }
          if (!lIsGcNoAlreadyExists) {
            for (var i = 0; i < aSelectedRecords.length; i++) {
              if (oGbThis.oSettlementDataEntity.SettlementDetail.length < 100) {
                oGbThis.GetGCChallen(aSelectedRecords[i].InvoiceNo, oSessionData.LoginBranch.Code)
              }
              else { alert("Not allowed to add more than 100 LR.") }
            }
          }
          //oGbThis.addLrtoGrid();
          lHeaderFieldChanged = false;
          break;
  
        case 'SelectCommonBank':
          console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
          //oGbThis.oAppLrDataLists =aSelectedRecords;
          //console.log('select G '  +  oGbThis.oAppLrDataLists);
          oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code = aSelectedRecords[0].Code;
          oGbThis.oSettlementDataEntity.SettlementHead.Bank.Text = aSelectedRecords[0].Text;
          lHeaderFieldChanged = false;
          oGbThis.onFormChangeEvent({ "target": { "id": 'Bank' } });
          break;
          //
           case 'selectAssignToPerson':
        
          oGbThis.oSettlementDataEntity.SettlementHead.AssigneePerson.Code = aSelectedRecords[0].Code;
          oGbThis.oSettlementDataEntity.SettlementHead.AssigneePerson.Text = aSelectedRecords[0].Text;
          lHeaderFieldChanged = false;
          
          break;
        case 'SelectCommonCustomer':
          console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
          //oGbThis.oAppLrDataLists =aSelectedRecords;
          //console.log('select G '  +  oGbThis.oAppLrDataLists);
          oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code = aSelectedRecords[0].Code;
          oGbThis.oSettlementDataEntity.SettlementHead.Customer.Text = aSelectedRecords[0].Text;
          oGbThis.ISPartyModl = false
          break;
  
        default:
      }
  
      /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
      if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
      oGbThis.addDebugInfo(sShowInDebug);
    }
  
  
    setupSettlementEnableDisableDataMatrix(): void {
      const isEditAdminFinal = oGbThis.oAppVariables?.['LGT_IS_EDITADMINFINAL'] === '1';
      let allRecords = oGbThis.oRafaiOrmWrapper
        .getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
  
      let hasAnyUnselected = allRecords.some(
        x => Number(x.IsRec) === 0 && x.ops_status2app_elm?.Text !== "RETURN"
      );
  
      oGbSettlementEnableDisableDataMatrix = {
        "CustomerName": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE' ? true : false"),
        "ModeofReceipt": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) ? true : false"),
        "CheqTransNo": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT'   ? true : false"),
        "CheqTransDate": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT'  ? true : false"),
        "Bank": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.IsPostDone == 1) || sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT'  ? true : false"),
        "TempoWiseRadio": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1') || sPsRadio==='TRUE'  ? true : false"),
        "GCWiseRadio": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1') || sPsRadio==='TRUE'  ? true : false"),
        "PartyWiseRadio": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1') || sPsRadio==='TRUE'  ? true : false"),
        // "Challencntrl": new EnableDisableEntry(ControlType.Html, "(((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')   ? true : false"),
        "Challencntrl": isEditAdminFinal
          ? new EnableDisableEntry(ControlType.Html,
            "(((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false"
          )
          : new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) ? true : false"),
  
        // ADDTNL CHRGE
        "ChallencntrlAC": isEditAdminFinal
          ? new EnableDisableEntry(ControlType.Html,
            "(((oGbThis.IsPostDone == 1 )) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false"
          )
          : new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1 )) ? true : false"),
  
        //
        //"Challencntrltds": new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1)  || !this.isApproveAccesstds)  ? true : false"),
        "Challencntrltds": isEditAdminFinal
          ? new EnableDisableEntry(ControlType.Html, "(((oGbThis.IsPostDone == 1 ) || (!this.isApproveAccesstds)) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false")
          : new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) ? true : false"),
  
        "deduction": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1)   ? true : false"),
        "ChallencntrlHide": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSelectedSettlementType !='Temposheet')  ? true : false"),
        "ChallencntrlHideremove": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSelectedSettlementType =='Temposheet')  ? true : false"),
  
        //"Save": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1  && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')  ? true : false"),
        "Save": isEditAdminFinal
          ? new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1  && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false")
          : new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1 ) ? true : false"),
        "IsTempoCheck": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSettlementDataEntity.SettlementHead.settlement_by === 1)  ? false : true"),
        "IsPartyCheck": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSettlementDataEntity.SettlementHead.settlement_by === 3)  ? false : true"),
        "TempoCheck": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code > -1)  ? true : false"),
        "PartyCheck": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.oSelectedSettlementType === 'PartyWise' && oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code < 0 )  ? true : false"),
        "PartyLoadCheck": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1')  ? true : false")
      };
    }
  
    /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
    processSettlementEnableDisableDataMatrix(sControlId: string): boolean {
      let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbSettlementEnableDisableDataMatrix[sControlId],
        lTelrikEnableState: boolean = null, sTsTempo: string = '', sPsRadio: string = '', sSettled: string = '', sPayModeRefText: string = '', scomboParty: string = '',
        aNonSettleAdvanceFields: string[] = ['CheqTransNo', 'CheqTransDate', 'Bank'],
        aNonsettleRadioAdvanceFields: string[] = ['TempoWiseRadio', 'GCWiseRadio', 'PartyWiseRadio'];;
      //console.log("oSelectedSettlementType "+oGbThis.oSelectedSettlementType);
      /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
  
      if ((aNonSettleAdvanceFields.indexOf(sControlId) > -1)) {
        var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code)
  
        sPayModeRefText = MOT.RefText;
      }
      if ((aNonsettleRadioAdvanceFields.indexOf(sControlId) > -1)) {
        if (ManageSettlementGcDataActions.isSettlementContainsAtLeastOneGC()) {
          sPsRadio = 'TRUE';
        }
      }
  
      if (sControlId == 'IsTempoCheck') {
        if (oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code > -1) {
          sTsTempo = 'TRUE';
        }
        else {
          sTsTempo = '';
        }
        //console.log('sTsTempo '+sTsTempo);
      }
      if (sControlId == 'IsTempoCheck') {
        if (oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code > -1) {
          sTsTempo = 'TRUE';
        }
        else {
          sTsTempo = '';
        }
        //console.log('sTsTempo '+sTsTempo);
      }
      // if(oGbThis.oSelectedSettlementType === 'PartyWise' && parseInt(oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code) < 0 )
      // {
      //   oGbThis.ISPartyModl=true;
      // }
      // else
      // {
      //   oGbThis.ISPartyModl=false;
      // }
  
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
  
  
    processSettlementDynamicEnableDisableDataMatrix(item: any): boolean {
      let sPayOPSRefText: string = '', lRetValue: boolean = null;
      lRetValue = false;
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
        let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(item)
        if (!lIsNewDataEntity) {
          var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === item.ops_status2app_elm.Code)
  
          sPayOPSRefText = OPS.RefText;
          // if(sPayOPSRefText!='DELIVERY_DONE')
          //   {
          //     lRetValue=true;
          //   }
          //   else
          //   {
          if (oGbThis.IsPostDone == 1) {
            lRetValue = true;
          }
          // }
  
        }
  
      }
  
      return lRetValue;
    }
  
    processSettlementReturnDynamicEnableDisableDataMatrix(item: any): boolean {
      let sPayOPSRefText: string = '', lRetValue: boolean = null;
      lRetValue = false;
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
        let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(item)
        if (!lIsNewDataEntity) {
          var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === item.ops_status2app_elm.Code)
  
          sPayOPSRefText = OPS.RefText;
          if (sPayOPSRefText != 'RETURN_T') {
            lRetValue = true;
          }
          else {
            if (oGbThis.IsPostDone == 1) {
              lRetValue = true;
            }
          }
  
        }
  
      }
  
      return lRetValue;
    }
  
    onPrintSettlementClick(): void {
      console.log('onPrintSettlementClick');
  
      let sId: string = oGbThis.oSettlementDataEntity.SettlementHead.SettlementNo;
      let sPrintUrl: string = oGbThis.oAppVariables['LGT_DRS_SETTLEMENT_PRINT_URL'];
      //let sPrintUrl: string = "Reports/LoadingSheetRpt.aspx?Rpt=Temposheet Settlement?Rdetails=MENU$Temposheet Settlement$2$rdo$No Filter$?";
  
      const newUrl = `${sPrintUrl}${sId}`;
  
      oGbThis.addDebugInfo('PrintURL', newUrl);
      console.log('Print URL:', newUrl);
  
      window.open(newUrl);
    }
  
    // DisableforCashCredit(MOTId:any):boolean
    // {
    //   let ret:boolean=false;
    //   var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === MOTId)
  
    //   if(MOT.RefText=="CASH")
    //     {
    //       ret=true;
    //     } 
    //     else if(MOT.RefText=="CREDIT")
    //     {
    //       ret=true;
    //     } 
    //     else if(MOT.RefText=="PLEASE SELECT")
    //     {
    //       ret=true;
    //     }
    //     if(oGbThis.IsPostDone == 1)
    //       {
    //         ret=true;
  
    //          // override condition
    //   if (
    //     oGbThis.oAppVariables?.['LGT_IS_EDITADMINFINAL'] === '1' &&
    //     oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin'
    //   ) {
    //     ret = false;
    //   }
    //       }
    //     return ret;
  
    // }
    DisableforCashCredit(MOTId: any): boolean {
      let ret: boolean = false;
  
      const MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === MOTId);
  
      if (MOT && (MOT.RefText === "CASH" || MOT.RefText === "CREDIT" || MOT.RefText === "PLEASE SELECT")) {
        return true;
      }
  
      if (oGbThis.IsPostDone == 1) {
        ret = true;
  
        if (
          oGbThis.oAppVariables?.['LGT_IS_EDITADMINFINAL'] === '1' &&
          oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin'
        ) {
          ret = false;
        }
      }
  
      return ret;
    }
  
    DisableforPayment(MOTId: any): boolean {
      let ret: boolean = false;
      if (oGbThis.oSelectedSettlementType == 'Temposheet') {
        var MOT = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === MOTId)
  
        if (MOT.RefText == "RETURN_T") {
          ret = true;
        }
        else if (MOT.RefText == "RTO_T") {
          ret = true;
        }
        else if (MOT.RefText == "PLEASE SELECT") {
          ret = true;
        }
        if (oGbThis.IsPostDone == 1 && oGbThis.oAppVariables?.['LGT_IS_EDITADMINFINAL'] != '1') {
          ret = true;
        }
      }
      return ret;
  
    }
    DisableforOps(MOTId: any): boolean {
      let ret: boolean = false;
      var MOT = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === MOTId)
  
      if (MOT.RefText == "RETURN_T") {
        ret = true;
      }
      else if (MOT.RefText == "RTO_T") {
        ret = true;
      }
  
      if (oGbThis.IsPostDone == 1) {
        ret = true;
      }
      return ret;
  
    }
    fieldsChange(values: any): void {
      console.log(values.currentTarget.checked);
      if (values.currentTarget.checked) {
  
        oGbThis.oSettlementDataEntity.SettlementHead.isFinal = 1;
  
      }
      else {
        oGbThis.oSettlementDataEntity.SettlementHead.isFinal = 0;
      }
  
    //   if(values.currentTarget.checked && oGbThis.oAppVariables['LGT_IS_PARTIAL_DS']=='1' && oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1){
        
    //      let allRecords = oGbThis.oRafaiOrmWrapper
    //       .getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
    //       allRecords.forEach(record => {
    //   record.IsRec = 1;
    // });
  //  let hasAnyUnselected = allRecords.some(
  //         x => Number(x.IsRec) === 0 && x.ops_status2app_elm?.Text !== "RETURN"
  //       );
        
     // }
    }
  
    OpsChange(values: any, settlement: any): void {
      const selectedCode = values.target.value;
  
      const selectedOption = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(
        (x: any) => x.Code == selectedCode
      );
  
      if (selectedOption) {
        settlement.ops_status2app_elm.Code = selectedOption.Code;
        settlement.ops_status2app_elm.Text = selectedOption.Text;
      }
      console.log("value", values.currentTarget.checked);
      let reset: boolean = false;
      if (values.target.value == "-1") {
        reset = true;
      }
      else {
        var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === values.target.value)
        if (OPS.RefText == "RETURN_T" || OPS.RefText == "RTO_T") {
          reset = true;
          
        }
      }
      if (reset) {
        //var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === "-1");
        var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.RefText === 'CASH');
        settlement.ModeOfPayment.Code = MOT.Code;
        settlement.ModeOfPayment.Text = MOT.Text;
        settlement.transaction_id = 0;
        settlement.transaction_date = (new Date()).toISOString().substring(0, 10);
        var Bank = oGbThis.oDropdownBankList.find(x => x.Code === -1);
  
        settlement.Bank.Code = Bank.Code;
        settlement.Bank.Text = Bank.Text;
  
        settlement.Total_Received_Amount = settlement.TotalAmount;
        settlement.TDS = 0;
        settlement.Deduction = 0;
        var Reasondata = oGbThis.oSettlementDataEntity.reasondata.find(x => x.Code === -1);
  
        settlement.DeductionReason.Code = Reasondata.Code;
        settlement.DeductionReason.Text = Reasondata.Text;
  
        var RetReasondata = oGbThis.oSettlementDataEntity.returnreasondata.find(x => x.Code === -1);
  
        settlement.ReturnReason.Code = RetReasondata.Code;
        settlement.ReturnReason.Text = RetReasondata.Text;
        
  let returnList = oGbThis.oSettlementDataEntity.returnreasondata;

  if (returnList && returnList.length > 1) {
    settlement.ReturnReason.Code = returnList[1].Code;
    settlement.ReturnReason.Text = returnList[1].Text;
  }
  
      }
  
    }
  
    // TDSChange(values:any):void {
  
    // if(values.Deduction=='')
    //   {
    //     values.Deduction=0;
    //   }
    //   if(values.TDS=='')
    //     {
    //       values.TDS=0;
    //     }
    //     console.log("TDS "+values.TDS);
    //     console.log("Recieved Amount "+values.Total_Received_Amount);
    //     console.log("TotalAmount "+values.TotalAmount);
    //     console.log("Deduction "+values.Deduction);
    //   let RecAmnt : number=0;
  
    //   RecAmnt=parseFloat(values.TotalAmount)-(parseFloat(values.TDS) + parseFloat(values.Deduction));
    //  if((parseFloat(values.TotalAmount)-(parseFloat(values.TDS) + parseFloat(values.Deduction)))< 1)
    //  {
    //   oGbThis.oComboDialogService.openConfirmDialog('dummy','TDS Val',"TDS and Deduction should be less than CSAmount",['Ok']);
    //   values.TDS=0;
    //   values.Deduction=0;
    //   values.Total_Received_Amount=parseFloat(values.TotalAmount).toFixed(2);
    // }
    //  else
    //  {
    //   values.Total_Received_Amount=RecAmnt;
    //  }
    // }
    TDSChange1(values: any): void {
      if (values.Deduction === '' || values.Deduction == null) values.Deduction = 0;
      if (values.TDS === '' || values.TDS == null) values.TDS = 0;
      if (values.AdditionalCharge === '' || values.AdditionalCharge == null) values.AdditionalCharge = 0;
      let returnList = oGbThis.oSettlementDataEntity.reasondata;

  
  if(values.Deduction > 0){
if (returnList && returnList.length > 1) {
    values.DeductionReason.Code = returnList[1].Code;
    values.DeductionReason.Text = returnList[1].Text;
  }
  }
  else{
if (returnList && returnList.length > 1) {
    values.DeductionReason.Code = returnList[0].Code;
    values.DeductionReason.Text = returnList[0].Text;
  }
  }
      // Always take CSAMOUNT as the original base
      let baseAmount = Number(values.CSAMOUNT) || 0;
      let additional = Number(values.AdditionalCharge) || 0;
      let tds = Number(values.TDS) || 0;
      let deduction = Number(values.Deduction) || 0;
  
      // New total = CSAMOUNT + AdditionalCharge
      let adjustedTotal = baseAmount + additional;
  
      // Received = adjustedTotal - (TDS + Deduction)
      let received = adjustedTotal - (tds + deduction);
  
      if (received < 0) {
        oGbThis.oComboDialogService.openConfirmDialog(
          'dummy',
          'TDS Val',
          "TDS and Deduction should be less than CSAmount + AdditionalCharge",
          ['Ok']
        );
  
        values.TDS = 0;
        values.Deduction = 0;
        values.AdditionalCharge = 0;
  
        adjustedTotal = baseAmount;
        received = baseAmount;
      }
  
      values.TotalAmount = adjustedTotal;
      values.Total_Received_Amount = received;
    }
TDSChange2(values: any, field?: string): void {

  if (values.Deduction === '' || values.Deduction == null) values.Deduction = 0;
  if (values.TDS === '' || values.TDS == null) values.TDS = 0;
  if (values.AdditionalCharge === '' || values.AdditionalCharge == null) values.AdditionalCharge = 0;
  if (values.Total_Received_Amount === '' || values.Total_Received_Amount == null) values.Total_Received_Amount = 0;

  let returnList = oGbThis.oSettlementDataEntity.reasondata;

  let baseAmount = Number(values.total_pending_amount) || 0;
  let additional = Number(values.AdditionalCharge) || 0;
  let tds = Number(values.TDS) || 0;

  let deduction = Number(values.Deduction) || 0;
  let received = Number(values.Total_Received_Amount) || 0;

  let adjustedTotal = baseAmount + additional;

 
  if (field === 'received') {

    if (received > adjustedTotal) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'Validation',
        "Received amount should be less than or equal to Total Amount",
        ['Ok']
      );

      received = adjustedTotal;
    }

    //deduction = adjustedTotal - received;
    if (deduction < 0) deduction = 0;

    values.Deduction = deduction;
  }

  // ✅ CASE 2: USER EDITED DEDUCTION
  if (field === 'deduction') {

    if (deduction > adjustedTotal) {
      

      deduction = 0;
    }

    //received = adjustedTotal - deduction;
    if (received < 0) received = 0;

    values.Total_Received_Amount = received;
  }

  // ✅ Deduction Reason logic (same as yours)
  if (values.Deduction > 0) {
    if (returnList && returnList.length > 1) {
      values.DeductionReason.Code = returnList[1].Code;
      values.DeductionReason.Text = returnList[1].Text;
    }
  } else {
    if (returnList && returnList.length > 1) {
      values.DeductionReason.Code = returnList[0].Code;
      values.DeductionReason.Text = returnList[0].Text;
    }
  }

  // ✅ Final calculation with TDS
  let finalReceived = adjustedTotal - (tds + values.Deduction);

  if (finalReceived < 0) {
    oGbThis.oComboDialogService.openConfirmDialog(
      'dummy',
      'TDS Val',
      "TDS and Deduction should be less than CSAmount + AdditionalCharge",
      ['Ok']
    );

    values.TDS = 0;
    values.Deduction = 0;
    values.AdditionalCharge = 0;

    adjustedTotal = baseAmount;
    finalReceived = baseAmount;
  }

  values.TotalAmount = adjustedTotal;
  //values.Total_Received_Amount = finalReceived;
}
TDSChange(values: any, field?: string): void {

  if(oGbThis.oSelectedSettlementType == 'Temposheet')
{
if (values.Deduction === '' || values.Deduction == null) values.Deduction = 0;
  if (values.TDS === '' || values.TDS == null) values.TDS = 0;
  if (values.AdditionalCharge === '' || values.AdditionalCharge == null) values.AdditionalCharge = 0;
  if (values.Total_Received_Amount === '' || values.Total_Received_Amount == null) values.Total_Received_Amount = 0;

  let returnList = oGbThis.oSettlementDataEntity.reasondata;

  let baseAmount = Number(values.CSAMOUNT) || 0;
  let additional = Number(values.AdditionalCharge) || 0;
  let tds = Number(values.TDS) || 0;

  let deduction = Number(values.Deduction) || 0;
  let received = Number(values.Total_Received_Amount) || 0;

  let adjustedTotal = baseAmount + additional;

  
  if (field === 'received') {

    if (received > adjustedTotal) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'Validation',
        "Received amount should be less than or equal to Total Amount",
        ['Ok']
      );

      received = adjustedTotal;
    }

    deduction = adjustedTotal - received;
    if (deduction < 0) deduction = 0;

    values.Deduction = deduction;
  }

  
  if (field === 'deduction') {

    if (deduction > adjustedTotal) {
      

      deduction = 0;
    }

    received = adjustedTotal - deduction;
    if (received < 0) received = 0;

    values.Total_Received_Amount = received;
  }

  
  if (values.Deduction > 0) {
    if (returnList && returnList.length > 1) {
      values.DeductionReason.Code = returnList[1].Code;
      values.DeductionReason.Text = returnList[1].Text;
    }
  } else {
    if (returnList && returnList.length > 1) {
      values.DeductionReason.Code = returnList[0].Code;
      values.DeductionReason.Text = returnList[0].Text;
    }
  }

  
  let finalReceived = adjustedTotal - (tds + values.Deduction);

  if (finalReceived < 0) {
    oGbThis.oComboDialogService.openConfirmDialog(
      'dummy',
      'TDS Val',
      "TDS and Deduction should be less than CSAmount + AdditionalCharge",
      ['Ok']
    );

    values.TDS = 0;
    values.Deduction = 0;
    values.AdditionalCharge = 0;

    adjustedTotal = baseAmount;
    finalReceived = baseAmount;
  }

  values.TotalAmount = adjustedTotal;
  values.Total_Received_Amount = finalReceived;
}
    
else
{
  values.Deduction = Number(values.Deduction) || 0;
  values.TDS = Number(values.TDS) || 0;
  values.AdditionalCharge = Number(values.AdditionalCharge) || 0;
  values.Total_Received_Amount = Number(values.Total_Received_Amount) || 0;

  let returnList = oGbThis.oSettlementDataEntity.reasondata;

  let pendingAmount = Number(values.total_pending_amount) || 0;

  let additional = values.AdditionalCharge;
  let received = values.Total_Received_Amount;
  let deduction = values.Deduction;
  let tds = values.TDS;

  let maxBase = pendingAmount + additional;

  
  if (field === 'received') {

    let maxAllowedReceived = maxBase - deduction;

    if (received > maxAllowedReceived) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'Validation',
        "Received amount should be ≤ (Pending + Additional - Deduction)",
        ['Ok']
      );

      values.Total_Received_Amount = maxAllowedReceived;
      received = maxAllowedReceived;
    }

    if (received < 0) {
      values.Total_Received_Amount = 0;
      received = 0;
    }
  }

  
  if (field === 'deduction') {

    let maxAllowedDeduction = maxBase - received;

    if (deduction > maxAllowedDeduction) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'Validation',
        "Deduction should be ≤ (Pending + Additional - Received)",
        ['Ok']
      );

      values.Deduction = maxAllowedDeduction;
      deduction = maxAllowedDeduction;
    }

    if (deduction < 0) {
      values.Deduction = 0;
      deduction = 0;
    }
  }


  if (values.Deduction > 0) {
    if (returnList && returnList.length > 1) {
      values.DeductionReason.Code = returnList[1].Code;
      values.DeductionReason.Text = returnList[1].Text;
    }
  } else {
    if (returnList && returnList.length > 1) {
      values.DeductionReason.Code = returnList[0].Code;
      values.DeductionReason.Text = returnList[0].Text;
    }
  }

  
  if ((tds + deduction) > maxBase) {
    oGbThis.oComboDialogService.openConfirmDialog(
      'dummy',
      'Validation',
      "TDS + Deduction should be less than or equal to (Pending + Additional)",
      ['Ok']
    );

    values.TDS = 0;
    values.Deduction = 0;
  }

}
}
  
  
  
    /* 
      *** Section 3 - All UI handlers  ***           
    */
    onCancelBtnClick(oEvent: any) {
      oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
      oGbThis.oComboDialogService.enableOrDisableComboInputs('ToBranch,ToCity,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType,SingleGcNoToAdd', ((oGbThis.nEnableCounter % 2) === 1 ? true : false));
    }
  
    onFormChangeEvent(oEvent: any) {
      let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  
      if (oGbThis.oSelectedSettlementType == 'Temposheet') {
        oGbThis.oComboDialogService.enableOrDisableComboInputs('PartyWise', false);
      }
  
      if (oGbThis.oSelectedSettlementType == 'PartyWise') {
        if (oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code > -1) {
          oGbThis.oComboDialogService.enableOrDisableComboInputs('PartyWise', false);
        }
        //alert(oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code);
      }
  
      if (sTargetField === 'TempoWiseRadio') {
        oGbThis.ISShow = true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', true);
        oGbThis.oComboDialogService.enableOrDisableComboInputs('PartyWise', false);
        oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 1;
        oGbThis.ISPartyModl = true;
        oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code = '-1';
        oGbThis.oSettlementDataEntity.SettlementHead.Customer.Text = '';
        $("input[name='PartyWise_input']").val('');
        $("input[name='PartyWise_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='PartyWise_input']").focus();
        //alert( oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code);
        //PartyWise,Bank,TemposheetNo,LRNo
      }
      else {
        if (sTargetField === 'PartyWiseRadio') {
  
          oGbThis.oComboDialogService.enableOrDisableComboInputs('PartyWise', true);
          oGbThis.ISPartyModl = true;
  
          oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', false);
          oGbThis.ISShow = false;
          oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 3;
  
        }
        else if (sTargetField === 'GCWiseRadio') {
          oGbThis.oComboDialogService.enableOrDisableComboInputs('PartyWise', false);
          oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', false);
          oGbThis.ISShow = false;
          oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 2;
          oGbThis.ISPartyModl = false;
          oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code = '-1';
          oGbThis.oSettlementDataEntity.SettlementHead.Customer.Text = '';
          $("input[name='PartyWise_input']").val('');
          $("input[name='PartyWise_input']").parent().find(".k-clear-value").addClass('k-hidden');
          $("input[name='PartyWise_input']").focus();
          //alert( oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code);
        }
  
      }
  
      if (sTargetField === 'PaymentStatus' || sTargetField === 'Bank' || sTargetField === 'CheqTransNo' || sTargetField === 'CheqTransDate') {
        if (oGbThis.oSelectedSettlementType != 'Temposheet') {
          var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code)
          if (MOT.RefText == "CASH" || MOT.RefText == "CREDIT") {
            oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code = "-1";
            oGbThis.oSettlementDataEntity.SettlementHead.Bank.Text = "";
            oGbThis.oSettlementDataEntity.SettlementHead.transaction_id = '';
            $("input[name='Bank_input']").val('');
            $("input[name='Bank_input']").parent().find(".k-clear-value").addClass('k-hidden');
          }
  
  
          let oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails()
          oSettlementRowDetailsRecords.forEach(element => {
            element.ModeOfPayment.Code = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;;
            element.ModeOfPayment.Text = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;
            element.Bank.Code = oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code;;
            element.Bank.Text = oGbThis.oSettlementDataEntity.SettlementHead.Bank.Text;;
            element.transaction_id = oGbThis.oSettlementDataEntity.SettlementHead.transaction_id;
            element.transaction_date = oGbThis.oSettlementDataEntity.SettlementHead.transaction_date;;
          });
        }
      }
  
  
  
    }
  
    onClickRemovedGcNo(oEvent: any) {
      let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
      ManageSettlementGcDataActions.removeSelectedGcFromSettlementEntity(sTargetId);
    }
    onClickSummery() {
      ManageSettlementSummary.refreshSettlementSummaryData();
      //oGbThis.SettlementsummaryModal.click();
      oGbThis.SettlementsummaryModal.nativeElement.click();
    }
  
  
    onClickBackToSettlementViewList(oEvent: any) {
      let sRoutePath: string = "SettlementListsngt";
  
      oGbThis.oRouter.navigate([sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
      }
      );
    }
  
    onClickNewEntry(oEvent: any, sEntityRowId: any) {
      let sRoutePath: string = "SettlementEntrysngt";
  
      const currentRoute = this.oRouter.url;
      // Navigate to a temporary route, then back to the original route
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
  
    addLrtoGrid(): void {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
      if (oGbThis.ISShow) {
        let oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails(),
          sDuplicateMsg: string = "Temposheet No '{0}' already added to Settlement, cannot add again";
  
        let lRetValue = oSettlementRowDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
          let lFound = (oDataRecord.set_for2ts_head === oGbThis.oTemposheetData[0].Code) ? true : false;
          //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
          return lFound;
        });
  
  
        if (!lRetValue) {
          oGbThis.GetTemposheetChallen(oGbThis.oTemposheetData[0].Code, oSessionData.LoginBranch.Code);
        }
        else {
          sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oTemposheetData[0].Text);
          oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
        }
      }
      else {
  
  
        let oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails(),
          sDuplicateMsg: string = "GC No '{0}' already added to Settlement, cannot add again";
  
        let lRetValue = oSettlementRowDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
          let lFound = (parseInt(oDataRecord.challen2challen_head) === parseInt(oGbThis.oAppLrDataLists[0].Code)) ? true : false;
          //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
          return lFound;
        });
  
  
        if (!lRetValue) {
          oGbThis.GetGCChallen(oGbThis.oAppLrDataLists[0].InvoiceNo, oSessionData.LoginBranch.Code)
          $("input[name='LRNo_input']").val('');
          $("input[name='LRNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
          $("input[name='LRNo_input']").focus();
  
        }
        else {
          sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists[0].lrid);
          oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
        }
        $("input[name='LRNo_input']").val('');
        $("input[name='LRNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='LRNo_input']").focus();
      }
    }
    isTBBLr(oSettlementDetail: any) {
      return oSettlementDetail.LrPayType === 'TBB' ? true : false;
    }
    isToPay(oSettlementDetail: any) {
      return (oSettlementDetail.LrPayType === 'TO_PAY' || oSettlementDetail.LrPayType === 'To Pay') ? true : false;
    }
    ManageMaxWeight() {
      if (oGbThis.ISTempo) {
        let dThresholdWightToLockDdr: number = parseFloat(oGbThis.oAppVariables['WEIGHTOFGCLOCKFOREXPS']);
        oGbThis.oSettlementDataEntity.SettlementDetail.forEach(element => {
          if (element.LrTotalWeight >= dThresholdWightToLockDdr) {
            element.DoorDeliveryAmount = 0;
            element.HamaliAmount = 0;
          }
        });
      }
    }
    isHamaliAndDdrDisabled(oSettlementDetail: any, sColumnId: string) {
      let lRetValue: boolean = false, lGotContractRate: boolean = (oSettlementDetail.ChargeDetailsRowId > 0 ? true : false),
        dHamaliAmount: number = parseFloat(oSettlementDetail.HamaliAmount), dDdrAmount: number = parseFloat(oSettlementDetail.DoorDeliveryAmount),
        lNoManualEntryAllowed: boolean = parseInt(oGbThis.oAppVariables['ISCOMPUSORYTSHAMALIANDDOORDEL']) > 0 ? true : false,
        dThresholdWightToLockDdr: number = parseFloat(oGbThis.oAppVariables['WEIGHTOFGCLOCKFOREXPS']);
  
      if (lNoManualEntryAllowed) {
        lRetValue = false;
      } else if (oSettlementDetail.LrPayType === 'TBB') {
        lRetValue = true;
      }
      // else if (sColumnId === 'DDR' && !this.isDoorDelivery(oSettlementDetail.LrDeliveryType)){
      //   lRetValue = true;
      // }
      else {
        if (lGotContractRate) {
          if ((sColumnId === 'DDR')) {//&& (dDdrAmount > 0)
            lRetValue = true;
          } else if ((sColumnId === 'HML')) {//&& (dHamaliAmount > 0) 
            lRetValue = true;
          }
        } else if ((sColumnId === 'DDR')) {
          lRetValue = true;
          if ((oSettlementDetail.LrTotalWeight >= dThresholdWightToLockDdr)) {
            oSettlementDetail.DoorDeliveryAmount = 0;
          }
  
        } else if ((sColumnId === 'DDR') || (sColumnId === 'HML')) {
          lRetValue = true;
        }
      }
      return lRetValue;
    }
  
    GetTemposheetChallen(TemposheetID: number, LoginId: number): void {
      let lReadyToCallApi = false, sContext = 'getTemposheetChallenData';
      let oDataInPackets: any = {
        "TemposheetID": TemposheetID.toString(),
        "LoginID": LoginId.toString()
      };
  
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        let sDebugMsg: string = 'GetTemposheetChallen() API with DRS Row Id, Branch Row Id {0} {1} as parameters. #Records and 20th data row returned from API = ';
        oGbThis.oTemposheetChallenData = JSON.parse(oApiResponse.DataOutPackets["TemposheetChallenData"]);
  
        console.log(sDebugMsg.replace('{0}', TemposheetID.toString()).replace('{1}', LoginId.toString())
          + oGbThis.oTemposheetChallenData.oChallenData.length + ' , '
          + JSON.stringify(oGbThis.oTemposheetChallenData.oChallenData[0]) + ' , '
          + Object.keys(oGbThis.oSettlementDetailEmptyRecord) + ' , '
          + JSON.stringify(oGbThis.oTemposheetData));
        if (oGbThis.oTemposheetChallenData != null) {
          if (oGbThis.oTemposheetChallenData.oChallenData != null) {
            if (oGbThis.oTemposheetChallenData.oChallenData.length > 0) {
              for (let i = 0; i < oGbThis.oTemposheetChallenData.oChallenData.length; i++) {
                let oNewSettlementDetEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSettlementDetailEmptyRecord));
                oNewSettlementDetEmptyRecord.RowId = UtilityService.getRandomRowId();
                ;
                if (sGbEntityRowId != "-1") {
                  oNewSettlementDetEmptyRecord.ParentRowId = sGbEntityRowId;
                }
                oNewSettlementDetEmptyRecord.challen2challen_head = oGbThis.oTemposheetChallenData.oChallenData[i].row_id;
                oNewSettlementDetEmptyRecord.lr2lr_head = oGbThis.oTemposheetChallenData.oChallenData[i].lr_head;
                oNewSettlementDetEmptyRecord.LrQuantity = oGbThis.oTemposheetChallenData.oChallenData[i].LrQuantity;
                oNewSettlementDetEmptyRecord.Consignee = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee;
                oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oTemposheetChallenData.oChallenData[i].LrPayType;
                oNewSettlementDetEmptyRecord.LrDeliveryType = oGbThis.oTemposheetChallenData.oChallenData[i].LrDeliveryType;
  
                oNewSettlementDetEmptyRecord.InvoiceNo = oGbThis.oTemposheetChallenData.oChallenData[i].challen_id;
                oNewSettlementDetEmptyRecord.IsRec = oGbThis.oTemposheetChallenData.oChallenData[i].IsRec ;
                oNewSettlementDetEmptyRecord.transaction_date = (new Date()).toISOString().substring(0, 10);
  
                oNewSettlementDetEmptyRecord.DoorDeliveryAmount = parseFloat(
                  (oGbThis.oTemposheetChallenData.oChallenData[i].DoorDeliveryAmount === null ? 0.0 : oGbThis.oTemposheetChallenData.oChallenData[i].DoorDeliveryAmount)
                );
                oNewSettlementDetEmptyRecord.HamaliAmount = parseFloat(
                  (oGbThis.oTemposheetChallenData.oChallenData[i].HamaliAmount === null ? 0.0 : oGbThis.oTemposheetChallenData.oChallenData[i].HamaliAmount)
                );
                oNewSettlementDetEmptyRecord.ChargeDetailsRowId = parseInt(oGbThis.oTemposheetChallenData.oChallenData[i].ChargeDetailsRowId)
  
                oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oTemposheetChallenData.oChallenData[i].LrPayType;
                oNewSettlementDetEmptyRecord.LrTotalWeight = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].LrTotalWeight);
                oNewSettlementDetEmptyRecord.LrQuantity = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].LrQuantity);
                oNewSettlementDetEmptyRecord.Consignee = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee;
  
                oNewSettlementDetEmptyRecord.LrDeliveryType = oGbThis.oTemposheetChallenData.oChallenData[i].LrDeliveryType;
  
                oNewSettlementDetEmptyRecord.LRId = oGbThis.oTemposheetChallenData.oChallenData[i].lr_id;
                oNewSettlementDetEmptyRecord.Total_Received_Amount = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].TotalAmount.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.TDS = 0
                oNewSettlementDetEmptyRecord.Deduction = 0
                oNewSettlementDetEmptyRecord.set_for2ts_head = oGbThis.oTemposheetData[0].Code;
                oNewSettlementDetEmptyRecord.createdate = oGbThis.oSettlementDataEntity.SettlementHead.EntryDate;
                oNewSettlementDetEmptyRecord.CGST = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].CGST.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.SGST = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].SGST.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.IGST = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].IGST.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.TotalAmount = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].TotalAmount.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.CSAMOUNT = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].WithoutGSTtotal_amount.toString()).toFixed(2);
                var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Text.toUpperCase() === 'CASH');
                var MOTCREDIT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Text.toUpperCase() === 'CREDIT');
                var MOTCHEQUE = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Text.toUpperCase() === 'CHEQUE');
                var MOTUPICREDIT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Text.toUpperCase() === "UPI CREDIT");
                if (oGbThis.oAppVariables?.['LGT_ISDEFAULT_CASH'] == '1') {
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOT.Code;
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOT.Text;
                }
                if (oGbThis.oAppVariables?.['LGT_IS_COM_MODE_UPI_CRED'] == '1') {
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTUPICREDIT.Code;
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTUPICREDIT.Text;
                }
                if (oGbThis.oAppVariables?.['LGT_IS_COM_MODE_CRED'] == '1') {
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTCREDIT.Code;
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTCREDIT.Text;
                }
                if (oGbThis.oAppVariables?.['LGT_ISDEFAULT_CHEQUE'] == '1') {
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTCHEQUE.Code;
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTCHEQUE.Text;
                }
                var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.RefText == "DELIVERY_DONE")
                oNewSettlementDetEmptyRecord.ops_status2app_elm.Code = OPS.Code;
                oNewSettlementDetEmptyRecord.ops_status2app_elm.Text = OPS.Text;
                oNewSettlementDetEmptyRecord.LrRemark = '';
                oGbThis.oSettlementDataEntity.SettlementDetail.push(oNewSettlementDetEmptyRecord);
  
              }
            }
          }
        }
        oGbThis.ManageMaxWeight();
        // $("input[name='TemposheetNo_input']").val('');
        //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
        // $("input[name='TemposheetNo_input']").focus(); 
  
      });
    }
    onIsRecChange(item: any) {
      item.IsRec = item.IsRec ? 1 : 0;
    }
    GetGCChallen(ChalID: number, LoginId: number): void {
      let lReadyToCallApi = false, sContext = 'getGCChallenData';
      let oDataInPackets: any = {
        "ChallenID": ChalID.toString(),
        "LoginID": LoginId.toString()
      };
  
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
  
        oGbThis.oGCChallenEntityData = JSON.parse(oApiResponse.DataOutPackets["GCChallenData"]);
  
        if (oGbThis.oGCChallenEntityData != null) {
          if (oGbThis.oGCChallenEntityData.oGCChallenData != null) {
            if (oGbThis.oGCChallenEntityData.oGCChallenData.length > 0) {
              for (let i = 0; i < oGbThis.oGCChallenEntityData.oGCChallenData.length; i++) {
                let oNewSettlementDetEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSettlementDetailEmptyRecord));
                oNewSettlementDetEmptyRecord.RowId = UtilityService.getRandomRowId();
                ;
                if (sGbEntityRowId != "-1") {
                  oNewSettlementDetEmptyRecord.ParentRowId = sGbEntityRowId;
                }
                oNewSettlementDetEmptyRecord.challen2challen_head = oGbThis.oGCChallenEntityData.oGCChallenData[i].Code;
                oNewSettlementDetEmptyRecord.lr2lr_head = oGbThis.oGCChallenEntityData.oGCChallenData[i].LRRowID;
  
                oNewSettlementDetEmptyRecord.InvoiceNo = oGbThis.oGCChallenEntityData.oGCChallenData[i].InvoiceNo;
                oNewSettlementDetEmptyRecord.transaction_date = oGbThis.oSettlementDataEntity.SettlementHead.transaction_date;
  
                oNewSettlementDetEmptyRecord.LRId = oGbThis.oGCChallenEntityData.oGCChallenData[i].Text.split('|')[1];
                oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrPayType;
  
                oNewSettlementDetEmptyRecord.LrTotalWeight = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].LrTotalWeight.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.LrQuantity = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrQuantity;
                oNewSettlementDetEmptyRecord.Consignee = oGbThis.oGCChallenEntityData.oGCChallenData[i].Consignee;
                oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrPayType;
                oNewSettlementDetEmptyRecord.LrDeliveryType = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrDeliveryType;
  
                oNewSettlementDetEmptyRecord.Total_Received_Amount = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].Total_Received_Amount.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.total_pending_amount = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].total_pending_amount.toString()).toFixed(2);
                if (oGbThis.oGCChallenEntityData.oGCChallenData[0].TDS != null) {
                  oNewSettlementDetEmptyRecord.TDS = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].TDS.toString()).toFixed(2);
                }
                else {
                  oNewSettlementDetEmptyRecord.TDS = 0;
                }
                if (oGbThis.oGCChallenEntityData.oGCChallenData[0].Deduction != null) {
                  oNewSettlementDetEmptyRecord.Deduction = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].Deduction.toString()).toFixed(2);
                }
                else {
                  oNewSettlementDetEmptyRecord.Deduction = 0;
                }
                //oNewSettlementDetEmptyRecord.set_for2ts_head = 0; 
                oNewSettlementDetEmptyRecord.createdate = oGbThis.oSettlementDataEntity.SettlementHead.EntryDate;
                if (oGbThis.oAppVariables?.['LGT_ISDEFAULT_CASHGC'] == '1') {
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Code = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;
                  oNewSettlementDetEmptyRecord.ModeOfPayment.Text = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;
                }
                // oNewSettlementDetEmptyRecord.ModeOfPayment.Code = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;
                // oNewSettlementDetEmptyRecord.ModeOfPayment.Text = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;
  
                oNewSettlementDetEmptyRecord.CGST = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].CGST.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.SGST = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].SGST.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.IGST = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].IGST.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.CSAMOUNT = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].WithoutGSTtotal_amount.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.TotalAmount = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].total_amount.toString()).toFixed(2);
                oNewSettlementDetEmptyRecord.transaction_id = oGbThis.oSettlementDataEntity.SettlementHead.transaction_id;
                oNewSettlementDetEmptyRecord.Bank.Code = oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code;
                oNewSettlementDetEmptyRecord.Bank.Text = oGbThis.oSettlementDataEntity.SettlementHead.Bank.Text;
  
  
                oGbThis.oSettlementDataEntity.SettlementDetail.push(oNewSettlementDetEmptyRecord);
  
              }
            }
          }
        }
  
        // $("input[name='TemposheetNo_input']").val('');
        // $("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
        // $("input[name='TemposheetNo_input']").focus(); 
  
      });
    }
  
    isDoorDelivery(sDeliveryType: string) {
      return sDeliveryType.toLowerCase().includes('door') ? true : false;
    }
  
    SettlementEntrySave(oEvent: any): void {
      if (oGbThis.IsSaveClicked === true) return;
      // if(oGbThis.IsPostDone == 1  && oGbThis.oSelectedSettlementType =='Temposheet' && oGbThis.oSettlementDataEntity.SettlementHead.IsDisableTemposheetForCredit ){
      //   oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', 'Settlement already final and close.',['ok']);
      // return;
      // }
  
      if (oGbThis.IsPostDone != 1 || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text == 'Admin') {
        let sUserEntrySettlementEntityGraph: string = JSON.stringify(oGbThis.oSettlementDataEntity),
          oDataInPackets: any = { "saveSettlementEntityGraph": sUserEntrySettlementEntityGraph },
          oDataSaveInfo: any = {}, sContext = "saveSettlementEntityGraph",
          lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSettlementDataEntity.SettlementHead),
          sValidationsFailedMsg: string = ManageSettlementClientValidations.isSettlementEntryReadyToSave();
  
        if (sValidationsFailedMsg.length > 0) {
          ManageMsgPanel.showScreenMessage('error', sValidationsFailedMsg, oGbThis);
        } else {
  
          ManageMsgPanel.showScreenMessage('error', "", oGbThis);
          let sConfirmMessage: string = oGbThis.oSettlementDataEntity.SettlementHead.isFinal ? "Are you sure to Save Settlement Entry?" : "Final & Close Not Tick, Do you want to Save without Final & Close?";
  
          if (confirm(sConfirmMessage)) {
            oGbThis.IsSaveClicked = true;
            oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
              oGbThis.IsSaveClicked = false;
              if (oApiResponse.Result < 0) {
                ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
  
              } else if (lIsNewDataEntity) {
                // oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
                oGbThis.oSettlementDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', true);
                ManageSettlementGcDataActions.reloadAllComboData();
  
                //ManageLinkLhsNo.resetLhsNoListData();
                oGbThis.IsPostDone = oGbThis.oSettlementDataEntity.SettlementHead.isFinal;
  
                oGbThis.setupSettlementVariable();
                oGbThis.lPageDataLoaded = Promise.resolve(true);
  
                oGbThis.setupSettlementEnableDisableDataMatrix();
  
  
                ManageSettlementSummary.refreshSettlementSummaryData();
  
                ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                alert(oApiResponse.DataOutPackets["StatusMsg"]);
                oGbThis.onClickNewEntry(null, '-1');
  
              } else {
                oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
                oGbThis.oSettlementDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                oGbThis.IsPostDone = oGbThis.oSettlementDataEntity.SettlementHead.isFinal;
                oGbThis.setupSettlementVariable();
                oGbThis.setupSettlementEnableDisableDataMatrix();
                ManageSettlementSummary.refreshSettlementSummaryData();
                alert(oApiResponse.DataOutPackets["StatusMsg"]);
                oGbThis.onClickNewEntry(null, '-1');
              }
              //ManageSettlementTypeState.manageSettlementTypeState('Settlement entry loaded');      
            });
          }
        }
      }
      else {
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', 'Settlement already final and close.', ['ok']);
      }
    }
  
    SettlementPrint(): void {
      let sSettlementPrintUrl: string = oGbThis.oAppVariables['LGT_Settlement_PRINT_URL'],
        oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
  
      sSettlementPrintUrl = sSettlementPrintUrl.replace('{0}', oGbThis.oSettlementDataEntity.SettlementHead.SettlementId).replace('{1}', oSessionData.LoginUser.Code);
      sSettlementPrintUrl = sSettlementPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);
  
      oGbThis.addDebugInfo(sSettlementPrintUrl);
      window.open(sSettlementPrintUrl);
    }
  
  
  
    addDebugInfo(sDebugText: string) {
      oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
    }
  }
  
  
  
  
  /* 
    Manage all difference logical code blocks to process for GCs deletion/additions to Settlement entity, summary totals 
    will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
  */
  ManageSettlementGcDataActions = {
    reloadAllComboData: function () {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSettlementDataEntity.SettlementHead, 'Customer,Bank,Temposheet,RtoNo,Suppervisor', 'PartyWise,Bank,TemposheetNo,RtoNo,Suppervisor');
    },
    isAllowGcsToAddInNewMode: function (): boolean {
      let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSettlementDataEntity.SettlementHead),
        lSettlementTypeAndToBranchSelected: boolean = false;
  
      return lSettlementTypeAndToBranchSelected;
    },
    getNonDeletedSettlementDetails: function (): any[] {
      let oSettlementRowDetailsRecords: any[] = [];
  
      oGbThis.oSettlementDataEntity.SettlementDetail.forEach(oSettlementRow => {
        if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oSettlementRow)) {
          oSettlementRowDetailsRecords.push(oSettlementRow);
        }
      });
  
      return oSettlementRowDetailsRecords;
    },
    getExistingSettlementGcRowIds: function (): string {
      let aRetValue: string[] = [], oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails();
  
      oSettlementRowDetailsRecords.forEach(oSettlementRow => {
        aRetValue.push(oSettlementRow.lr2lr_head);
      });
  
      return aRetValue.join();
    },
    isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
      let lRetValue: boolean = false, sChalHeadId: string = oSelectedGcRecord.Code,
        aSettlementDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails();
  
      lRetValue = aSettlementDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
        let lFound = (parseInt(oDataRecord.challen2challen_head) === parseInt(sChalHeadId)) ? true : false;
        console.log('isGcNoAlreadyExists() 01 Searching for Challen id duplicate for ' + oDataRecord.InvoiceNo);
        return lFound;
      });
  
      return lRetValue;
    },
    addSelectedGcsToSettlementEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
      let lIsGcNoAlreadyExists: boolean = false,
        sDuplicateMsg: string = "Gc No '{0}' already added to Settlement, cannot add again";
  
      if ((oSearchDataMode === SearchDataMode.Combo) && (aSelectedGcRecords.length === 1)) {
        lIsGcNoAlreadyExists = ManageSettlementGcDataActions.isGcNoAlreadyExists(aSelectedGcRecords[0]);
        console.log('addSelectedGcsToSettlementEntity() 01 Search results for LR id duplicate ' + aSelectedGcRecords[0].Text + ',' + lIsGcNoAlreadyExists);
        if (lIsGcNoAlreadyExists) {
          sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedGcRecords[0].Text);
          oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
        }
      }
  
      if (!lIsGcNoAlreadyExists) {
        aSelectedGcRecords.forEach(oSelectedLr => {
          let oNewSettlementDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSettlementDetailEmptyRecord));
  
          oNewSettlementDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewSettlementDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
          oNewSettlementDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
          oNewSettlementDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
          oNewSettlementDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
          oNewSettlementDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
          oNewSettlementDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
          oNewSettlementDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
          oNewSettlementDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
          oNewSettlementDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
          oNewSettlementDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
          oNewSettlementDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
          oNewSettlementDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
          oNewSettlementDetailEmptyRecord.LrPaymentType = oSelectedLr.LrPaymentType;
          oNewSettlementDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
          oNewSettlementDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
          oNewSettlementDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
          oNewSettlementDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
          oNewSettlementDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
          oNewSettlementDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
          oNewSettlementDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
          oNewSettlementDetailEmptyRecord.LrRemark = '';
          oNewSettlementDetailEmptyRecord.DirectDelivery = false;
  
          oGbThis.oSettlementDataEntity.SettlementDetail.push(oNewSettlementDetailEmptyRecord);
  
        });
        ManageSettlementSummary.refreshSettlementSummaryData();
        //ManageSettlementTypeState.manageSettlementTypeState('new GCs added');
      }
  
      //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
      return;
    },
    isSettlementContainsAtLeastOneGC: function (): boolean {
      let aCashGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail),
        lRetValue: boolean = (aCashGCRecords.length > 0) ? true : false;
      return lRetValue
    },
    removeSelectedGcFromSettlementEntity: function (sTargetId: string): void {
      let nSettlementDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
        nChallenId: number = parseInt(sTargetId.split('-')[0], 10);
      //let aoSettlementDataEntity: any[] = oGbThis.oSettlementDataEntity.SettlementDetail;
      let aoSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
      //set_for2ts_head
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
        let arrID: any = [];
        aoSettlementDataEntity.forEach((element, index) => {
          if (element.set_for2ts_head == parseInt(sTargetId.split('-')[2], 10)) {
            arrID.push(parseInt(element.RowId));
          }
        });
        arrID.forEach((element) => {
  
          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oSettlementDataEntity.SettlementDetail);
          oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oSettlementDataEntity.SettlementDetail)
  
        });
      }
      else {
        let arrID: any = [];
        aoSettlementDataEntity.forEach((element, index) => {
          if (element.challen2challen_head == nChallenId) {
            arrID.push(parseInt(element.RowId));
          }
        });
        arrID.forEach((element) => {
  
          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oSettlementDataEntity.SettlementDetail);
          oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oSettlementDataEntity.SettlementDetail)
  
        });
      }
      let aDeloSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
      if (!(aDeloSettlementDataEntity.length > 0)) {
        if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
          oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', true);
          oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code = -1;
          oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Text = '';
          //alert(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code);
          $("input[name='TemposheetNo_input']").val('');
          $("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
          $("input[name='TemposheetNo_input']").focus();
  
        }
      }
      //for(let i=0;i<oGbThis.oSettlementDataEntity.SettlementDetail.length;i)
  
      ManageSettlementSummary.refreshSettlementSummaryData();
    }
  }
  
  ManageSettlementSummary = {
  
    refreshSettlementSummaryData: function (): void {
      oGbThis.GCRTO = 0; oGbThis.GCRETURN = 0; oGbThis.GCDELIVERY_DONE = 0; oGbThis.GCCash = 0; oGbThis.GCBank = 0; oGbThis.GCCredit = 0;
      oGbThis.GCRTOCSAmount = 0; oGbThis.GCRETURNCSAmount = 0; oGbThis.GCDELIVERY_DONECSAmount = 0; oGbThis.GCCashCSAmount = 0; oGbThis.GCBankCSAmount = 0; oGbThis.GCCreditCSAmount = 0;
      oGbThis.GCRTOdedAmount = 0; oGbThis.GCRETURNdedAmount = 0; oGbThis.GCDELIVERY_DONEdedAmount = 0; oGbThis.GCCashdedAmount = 0; oGbThis.GCBankdedAmount = 0; oGbThis.GCCreditdedAmount = 0;
      oGbThis.GCRTOTDSAmount = 0;
      oGbThis.GCRTOHamaliAmount = 0;
      oGbThis.GCRTODdelAmount = 0;
      //  GCRTOHamaliAmount GCRTODdelAmount
  
      oGbThis.GCRETURNTDSAmount = 0;
      // GCRETURNHamaliAmount GCRETURNDdelAmount
      oGbThis.GCRETURNHamaliAmount = 0; oGbThis.GCRETURNDdelAmount = 0;
      oGbThis.GCDELIVERY_DONETDSAmount = 0; oGbThis.GCCashTDSAmount = 0;
      oGbThis.GCCashhamaliAmount = 0;
      oGbThis.GCCashDdelAmount = 0; oGbThis.GCBankTDSAmount = 0;
      // GCBankHamaliAmount  GCBankDdelAmount
  
      oGbThis.GCBankHamaliAmount = 0;
      oGbThis.GCBankDdelAmount = 0;
      oGbThis.GCCreditTDSAmount = 0;
      oGbThis.GCCreditDDelAmount = 0;
      oGbThis.GCCreditHamaliAmount = 0;
      oGbThis.GCRTOTotalAmount = 0; oGbThis.GCRETURNTotalAmount = 0; oGbThis.GCDELIVERY_DONETotalAmount = 0; oGbThis.GCCashTotalAmount = 0; oGbThis.GCBankTotalAmount = 0; oGbThis.GCCreditTotalAmount = 0;
      oGbThis.GCTotalAmount = 0; oGbThis.GCDedTotalAmount = 0; oGbThis.GCAmount = 0; oGbThis.GCCount = 0; oGbThis.GCTDSTotalAmount = 0;
      oGbThis.GCDdelTotalAmount = 0; oGbThis.GCHamaliTotalAmount = 0;
  
      oGbThis.amounttoberecived = 0; oGbThis.MainDeduction = 0; oGbThis.NetAmount = 0; oGbThis.MainTDS = 0;
  
      oGbThis.MainDDel = 0;
      oGbThis.MainHamali = 0;
  
      //oGbThis.sDebugInfo = JSON.stringify(oGbThis.oSettlementSummary) + '[' + sRowIdList + ']';
      let aoSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
  
      aoSettlementDataEntity.forEach(element => {
        if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
          var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === element.ops_status2app_elm.Code)
          if (OPS.RefText == "DELIVERY_DONE") {
            oGbThis.GCDELIVERY_DONE = oGbThis.GCDELIVERY_DONE + 1;
            oGbThis.GCDELIVERY_DONECSAmount = oGbThis.GCDELIVERY_DONECSAmount + parseFloat(element.TotalAmount);
            var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === element.ModeOfPayment.Code)
  
            if (MOT.RefText == "CASH") {
              oGbThis.GCCash = oGbThis.GCCash + 1;
              oGbThis.GCCashCSAmount = oGbThis.GCCashCSAmount + parseFloat(element.TotalAmount);
              oGbThis.GCCashdedAmount = oGbThis.GCCashdedAmount + parseFloat(element.Deduction);
              oGbThis.GCCashTDSAmount = oGbThis.GCCashTDSAmount + parseFloat(element.TDS);
              oGbThis.GCCashhamaliAmount = oGbThis.GCCashhamaliAmount + parseFloat(element.HamaliAmount);
              oGbThis.GCCashDdelAmount = oGbThis.GCCashDdelAmount + parseFloat(element.DoorDeliveryAmount);
              oGbThis.GCCashTotalAmount = parseFloat(oGbThis.GCCashCSAmount.toString()) + parseFloat(oGbThis.GCCashhamaliAmount.toString()) + parseFloat(oGbThis.GCCashDdelAmount.toString()) - parseFloat(oGbThis.GCCashdedAmount.toString()) - parseFloat(oGbThis.GCCashTDSAmount.toString());
            }
            else if (MOT.RefText == "CREDIT") {
              oGbThis.GCCredit = oGbThis.GCCredit + 1;
              oGbThis.GCCreditCSAmount = oGbThis.GCCreditCSAmount + parseFloat(element.TotalAmount);
              oGbThis.GCCreditdedAmount = oGbThis.GCCreditdedAmount + parseFloat(element.Deduction);
              oGbThis.GCCreditTDSAmount = oGbThis.GCCreditTDSAmount + parseFloat(element.TDS);
              oGbThis.GCCreditDDelAmount = oGbThis.GCCreditDDelAmount + parseFloat(element.DoorDeliveryAmount);
              oGbThis.GCCreditHamaliAmount = oGbThis.GCCreditHamaliAmount + parseFloat(element.HamaliAmount);
              oGbThis.GCCreditTotalAmount = parseFloat(oGbThis.GCCreditDDelAmount.toString()) + parseFloat(oGbThis.GCCreditHamaliAmount.toString()) + parseFloat(oGbThis.GCCreditCSAmount.toString()) - parseFloat(oGbThis.GCCreditdedAmount.toString()) - parseFloat(oGbThis.GCCreditTDSAmount.toString());
            }
            else if (MOT.RefText == "PLEASE SELECT") {
  
            }
            else {
              oGbThis.GCBank = oGbThis.GCBank + 1;
              oGbThis.GCBankCSAmount = oGbThis.GCBankCSAmount + parseFloat(element.TotalAmount);
              oGbThis.GCBankdedAmount = oGbThis.GCBankdedAmount + parseFloat(element.Deduction);
              oGbThis.GCBankTDSAmount = oGbThis.GCBankTDSAmount + parseFloat(element.TDS);
              oGbThis.GCBankDdelAmount = oGbThis.GCBankDdelAmount + parseFloat(element.DoorDeliveryAmount);
              oGbThis.GCBankHamaliAmount = oGbThis.GCBankHamaliAmount + parseFloat(element.HamaliAmount);
              oGbThis.GCBankTotalAmount = parseFloat(oGbThis.GCBankDdelAmount.toString()) + parseFloat(oGbThis.GCBankHamaliAmount.toString()) + parseFloat(oGbThis.GCBankCSAmount.toString()) - parseFloat(oGbThis.GCBankdedAmount.toString()) - parseFloat(oGbThis.GCBankTDSAmount.toString());
  
              //oGbThis.GCBankTotalAmount= parseFloat(oGbThis.GCBankCSAmount.toString())- parseFloat(oGbThis.GCBankdedAmount.toString())- parseFloat(oGbThis.GCBankTDSAmount.toString());
            }
  
          }
          if (OPS.RefText == "RETURN_T") {
            oGbThis.GCRETURN = oGbThis.GCRETURN + 1;
            oGbThis.GCRETURNCSAmount = oGbThis.GCRETURNCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCRETURNdedAmount = oGbThis.GCRETURNdedAmount + parseFloat(element.Deduction);
            oGbThis.GCRETURNTDSAmount = oGbThis.GCRETURNTDSAmount + parseFloat(element.TDS);
            oGbThis.GCRETURNDdelAmount = oGbThis.GCRETURNDdelAmount + parseFloat(element.DoorDeliveryAmount);
            oGbThis.GCRETURNHamaliAmount = oGbThis.GCRETURNHamaliAmount + parseFloat(element.HamaliAmount);
            // GCRETURNHamaliAmount GCRETURNDdelAmount
  
            oGbThis.GCRETURNTotalAmount = parseFloat(oGbThis.GCRETURNCSAmount.toString()) - parseFloat(oGbThis.GCRETURNdedAmount.toString()) - parseFloat(oGbThis.GCRETURNTDSAmount.toString());
          }
          if (OPS.RefText == "RTO_T") {
            oGbThis.GCRTO = oGbThis.GCRTO + 1;
            oGbThis.GCRTOCSAmount = oGbThis.GCRTOCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCRTOdedAmount = oGbThis.GCRTOdedAmount + parseFloat(element.Deduction);
            oGbThis.GCRTOTDSAmount = oGbThis.GCRTOTDSAmount + parseFloat(element.TDS);
            oGbThis.GCRTOHamaliAmount = oGbThis.GCRTOHamaliAmount + parseFloat(element.HamaliAmount);
            oGbThis.GCRTODdelAmount = oGbThis.GCRTODdelAmount + parseFloat(element.DoorDeliveryAmount);
            //  GCRTOHamaliAmount GCRTODdelAmount
  
            oGbThis.GCRTOTotalAmount = parseFloat(oGbThis.GCRTOCSAmount.toString()) - parseFloat(oGbThis.GCRTOdedAmount.toString()) - parseFloat(oGbThis.GCRTOTDSAmount.toString());
          }
  
        }
        else {
          oGbThis.GCDELIVERY_DONE = oGbThis.GCDELIVERY_DONE + 1;
          oGbThis.GCDELIVERY_DONECSAmount = oGbThis.GCDELIVERY_DONECSAmount + parseFloat(element.TotalAmount);
          var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === element.ModeOfPayment.Code)
  
          if (MOT.RefText == "CASH") {
  
            oGbThis.GCCash = oGbThis.GCCash + 1;
            oGbThis.GCCashCSAmount = oGbThis.GCCashCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCCashdedAmount = oGbThis.GCCashdedAmount + parseFloat(element.Deduction);
            oGbThis.GCCashTDSAmount = oGbThis.GCCashTDSAmount + parseFloat(element.TDS);
            oGbThis.GCCashhamaliAmount = oGbThis.GCCashhamaliAmount + parseFloat(element.HamaliAmount) || 0;
            oGbThis.GCCashDdelAmount = oGbThis.GCCashDdelAmount + parseFloat(element.DoorDeliveryAmount) || 0;
            oGbThis.GCCashTotalAmount = parseFloat(oGbThis.GCCashCSAmount.toString()) + parseFloat(oGbThis.GCCashhamaliAmount.toString()) + parseFloat(oGbThis.GCCashDdelAmount.toString()) - parseFloat(oGbThis.GCCashdedAmount.toString()) - parseFloat(oGbThis.GCCashTDSAmount.toString());
            // oGbThis.GCCashTotalAmount= parseFloat(oGbThis.GCCashCSAmount.toString())- parseFloat(oGbThis.GCCashdedAmount.toString())-parseFloat(oGbThis.GCCashTDSAmount.toString());             
          }
          else if (MOT.RefText == "CREDIT") {
            oGbThis.GCCredit = oGbThis.GCCredit + 1;
            oGbThis.GCCreditCSAmount = oGbThis.GCCreditCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCCreditdedAmount = oGbThis.GCCreditdedAmount + parseFloat(element.Deduction);
            oGbThis.GCCreditTDSAmount = oGbThis.GCCreditTDSAmount + parseFloat(element.TDS);
            oGbThis.GCCreditDDelAmount = oGbThis.GCCreditDDelAmount + parseFloat(element.DoorDeliveryAmount) || 0;
            oGbThis.GCCreditHamaliAmount = oGbThis.GCCreditHamaliAmount + parseFloat(element.HamaliAmount) || 0;
            oGbThis.GCCreditTotalAmount = parseFloat(oGbThis.GCCreditDDelAmount.toString()) + parseFloat(oGbThis.GCCreditHamaliAmount.toString()) + parseFloat(oGbThis.GCCreditCSAmount.toString()) - parseFloat(oGbThis.GCCreditdedAmount.toString()) - parseFloat(oGbThis.GCCreditTDSAmount.toString());
  
            // oGbThis.GCCreditTotalAmount= parseFloat(oGbThis.GCCreditCSAmount.toString())- parseFloat(oGbThis.GCCreditdedAmount.toString())-parseFloat(oGbThis.GCCreditTDSAmount.toString());                    
          }
          else if (MOT.RefText == "PLEASE SELECT") {
  
          }
          else {
            oGbThis.GCBank = oGbThis.GCBank + 1;
            oGbThis.GCBankCSAmount = oGbThis.GCBankCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCBankdedAmount = oGbThis.GCBankdedAmount + parseFloat(element.Deduction);
            oGbThis.GCBankTDSAmount = oGbThis.GCBankTDSAmount + parseFloat(element.TDS);
            // oGbThis.GCBankTotalAmount= parseFloat(oGbThis.GCBankCSAmount.toString())- parseFloat(oGbThis.GCBankdedAmount.toString())- parseFloat(oGbThis.GCBankTDSAmount.toString());
            oGbThis.GCBankDdelAmount = oGbThis.GCBankDdelAmount + parseFloat(element.DoorDeliveryAmount) || 0;
            oGbThis.GCBankHamaliAmount = oGbThis.GCBankHamaliAmount + parseFloat(element.HamaliAmount) || 0;
            oGbThis.GCBankTotalAmount = parseFloat(oGbThis.GCBankDdelAmount.toString()) + parseFloat(oGbThis.GCBankHamaliAmount.toString()) + parseFloat(oGbThis.GCBankCSAmount.toString()) - parseFloat(oGbThis.GCBankdedAmount.toString()) - parseFloat(oGbThis.GCBankTDSAmount.toString());
  
          }
        }
  
  
  
      });
  
      oGbThis.GCTotalAmount = oGbThis.GCRETURNTotalAmount + oGbThis.GCRTOTotalAmount + oGbThis.GCCashTotalAmount + oGbThis.GCCreditTotalAmount + oGbThis.GCBankTotalAmount;
      oGbThis.GCDedTotalAmount = oGbThis.GCRETURNdedAmount + oGbThis.GCRTOdedAmount + oGbThis.GCCashdedAmount + oGbThis.GCCreditdedAmount + oGbThis.GCBankdedAmount;
  
      oGbThis.GCHamaliTotalAmount = oGbThis.GCCashhamaliAmount + oGbThis.GCBankHamaliAmount + oGbThis.GCCreditHamaliAmount + oGbThis.GCRETURNHamaliAmount + oGbThis.GCRTOHamaliAmount;
      oGbThis.GCDdelTotalAmount = oGbThis.GCCashDdelAmount + oGbThis.GCBankDdelAmount + oGbThis.GCCreditDDelAmount + oGbThis.GCRETURNDdelAmount + oGbThis.GCRTODdelAmount;
  
  
      oGbThis.GCTDSTotalAmount = oGbThis.GCRETURNTDSAmount + oGbThis.GCRTOTDSAmount + oGbThis.GCCashTDSAmount + oGbThis.GCCreditTDSAmount + oGbThis.GCBankTDSAmount;
      oGbThis.GCAmount = oGbThis.GCRETURNCSAmount + oGbThis.GCRTOCSAmount + oGbThis.GCCashCSAmount + oGbThis.GCCreditCSAmount + oGbThis.GCBankCSAmount;
      oGbThis.GCCount = oGbThis.GCRETURN + oGbThis.GCRTO + oGbThis.GCCash + oGbThis.GCCredit + oGbThis.GCBank;
  
  
      oGbThis.amounttoberecived = parseFloat(oGbThis.GCCashTotalAmount.toString()) + parseFloat(oGbThis.GCBankTotalAmount.toString());
      oGbThis.MainDeduction = parseFloat(oGbThis.GCCashdedAmount.toString()) + parseFloat(oGbThis.GCBankdedAmount.toString());
      oGbThis.MainTDS = parseFloat(oGbThis.GCCashTDSAmount.toString()) + parseFloat(oGbThis.GCBankTDSAmount.toString());
      oGbThis.MainDDel = parseFloat(oGbThis.GCCashDdelAmount.toString()) + parseFloat(oGbThis.GCBankDdelAmount.toString());
      oGbThis.MainHamali = parseFloat(oGbThis.GCCashhamaliAmount.toString()) + parseFloat(oGbThis.GCBankHamaliAmount.toString());
  
  
      oGbThis.NetAmount = parseFloat(oGbThis.amounttoberecived.toString()) + parseFloat(oGbThis.MainDeduction.toString()) + parseFloat(oGbThis.MainTDS.toString()) - parseFloat(oGbThis.MainDDel.toString()) - parseFloat(oGbThis.MainHamali.toString());
  
    }
  };
  
  ManageSettlementClientValidations = {
    isSettlementEntryReadyToSave: function (): string {
      let sValidationResult: string = '';
      sValidationResult = ManageSettlementClientValidations.checkSettlementHeaderData();
  
      if (sValidationResult.length < 1) {
        // let aoSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
        let allRecords = oGbThis.oRafaiOrmWrapper
          .getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
  
        let aoSettlementDataEntity = allRecords.filter(x => x.IsRec == 1);
        aoSettlementDataEntity.forEach(element => {
          if (sValidationResult.length < 1) {
  
            if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
  
  
              if (element.ops_status2app_elm.Code <= 0) {
                sValidationResult = "{Please select OPS Status}";
              }
              else if (element.Total_Received_Amount.toString() == "") {
                sValidationResult = "{Please enter Received Amount}";
              }
              if (sValidationResult.length < 1) {
                if (element.ModeOfPayment.Code <= 0) {
                  var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === element.ops_status2app_elm.Code)
                  if (OPS.RefText == "DELIVERY_DONE") {
                    sValidationResult = "{Please select Payment Status}";
                  }
                }
                else if (element.ModeOfPayment.Code > 0) {
                  var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === element.ops_status2app_elm.Code)
                  if (OPS.RefText == "DELIVERY_DONE") {
                    var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === element.ModeOfPayment.Code)
  
                    if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {
                      if (element.transaction_date == "") {
                        sValidationResult = "{Please Enter Payment date}";
                      }
                      else if (element.transaction_id == "") {
                        sValidationResult = "{Please Enter Transaction Id}";
                      }
                      else if (element.transaction_id == 0) {
                        sValidationResult = "{Please Enter Transaction Id}";
                      }
                      else if (element.Bank.Code <= 0) {
                        sValidationResult = "{Please Select Bank }";
                      }
                    }
  
                  }
                }
  
              }
  
              if (sValidationResult.length < 1) {
                var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === element.ops_status2app_elm.Code)
                if (OPS.RefText == "DELIVERY_DONE") {
  
                  if (element.Deduction != '') {
                    if (element.Deduction != 0) {
                      if (element.DeductionReason.Code < 0) {
                        sValidationResult = "{Please Select Deduction Reason.}";
                      }
                    }
                  }
  
                }
              }
              if (sValidationResult.length < 1) {
                var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(x => x.Code === element.ops_status2app_elm.Code)
                if (OPS.RefText == "RETURN_T") {
                  if (element.ReturnReason.Code < 0) {
                    sValidationResult = "{Please Select Return Reason.}";
                  }
                }
              }
  
  
  
  
            }
            if (sValidationResult.length < 1) {
  
  
              if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by != 1) {
                if (element.ModeOfPayment.Code <= 0) {
                  sValidationResult = "{Please select Payment Status}";
                }
                else if (element.ModeOfPayment.Code > 0) {
                  var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === element.ModeOfPayment.Code)
  
                  if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {
                    if (element.transaction_date == "") {
                      sValidationResult = "{Please Enter Payment date}";
                    }
                    else if (element.transaction_id == "") {
                      sValidationResult = "{Please Enter Transaction Id}";
                    }
                    else if (element.transaction_id == 0) {
                      sValidationResult = "{Please Enter Transaction Id}";
                    }
                    else if (element.Bank.Code <= 0) {
                      sValidationResult = "{Please Select Bank }";
                    }
                  }
                }
              }
  
            }
          }
  
        });
      }
  
      return sValidationResult;
    },
    checkSettlementHeaderData: function (): string {
      let sValidationResult: string = '';
      if (!oGbThis.oSettlementDataEntity.SettlementHead.EntryDate) {
        sValidationResult = "{Please select Final and close date}";
      } else {
        // Convert EntryDate to Date
        const selectedDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.EntryDate);
  
        // Get today's date without time
        const today = new Date();
        today.setHours(0, 0, 0, 0);
  
        // Get selected date without time
        const compareDate = new Date(selectedDate);
        compareDate.setHours(0, 0, 0, 0);
  
        if (compareDate > today) {
          sValidationResult = "{Future dates are not allowed For Final Date}";
        }
        
  
       
      }
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
         let allRecords = oGbThis.oRafaiOrmWrapper
          .getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
   let hasAnyUnselected = allRecords.some(
          x => Number(x.IsRec) === 0 && x.ops_status2app_elm?.Text !== "RETURN"
        );
        if (hasAnyUnselected &&  oGbThis.oSettlementDataEntity.SettlementHead.isFinal==1) {
          sValidationResult = "{Please receive all LRs before final submission}";
  
        }
        if (!hasAnyUnselected &&  oGbThis.oSettlementDataEntity.SettlementHead.isFinal==0 && oGbThis.oAppVariables['LGT_IS_PARTIAL_DS']=='1') {
          sValidationResult = "{Please select final & Close}";
  
        }
  
  
      }
      else {
        if (oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code <= 0) {
          sValidationResult = "{Please select Mode Of Payment}";
        }
        else if (oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code > 0) {
          var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code)
  
          if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {
  
  
            if (oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code == "") {
              sValidationResult = "{Please select Bank},";
            }
            else if (oGbThis.oSettlementDataEntity.SettlementHead.transaction_date == "") {
              sValidationResult = "{Please Enter TransactionDate},";
            }
            else if (oGbThis.oSettlementDataEntity.SettlementHead.transaction_id <= 0) {
              sValidationResult = "{Please Enter Transaction No},";
            }
          }
        }
      }
  
      if (sValidationResult.length < 1) {
        if (!ManageSettlementGcDataActions.isSettlementContainsAtLeastOneGC()) {
          sValidationResult = "{Please select alteast one LR}";
        }
       
      }
  
      return sValidationResult;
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
  
  