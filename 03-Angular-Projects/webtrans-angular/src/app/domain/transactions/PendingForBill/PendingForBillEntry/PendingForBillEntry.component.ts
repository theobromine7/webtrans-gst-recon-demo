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
import { PatternValidator } from '@angular/forms';
import { ColDef, GridReadyEvent } from 'ag-grid-community';


let sGbComponentId = 'LGT_BILLING';   // PendingForBill Entry 
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManagePendingForBillGcDataActions: any = {};
let ManagePendingForBillSummary: any = {};
let ManageMsgPanel: any = {};
let oGbPendingForBillEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-credit-bill-entry',
  templateUrl: './PendingForBillEntry.component.html',
  styleUrls: ['./PendingForBillEntry.component.css']
})
export class PendingForBillEntryComponent implements OnInit {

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

  @ViewChildren('btnSelectPendingForBillBulkPartyList,PartyName', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
  @ViewChild('modalbutton') PendingForBillsummaryModal;
  sticky: boolean = false;
  elementPosition: any;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));


  oPendingForBillList: any = {};
  oPendingForBillListold: any = {};
  oGenerateBillEntity: any = {};
  /* Each page will have these data sets by sure just change 'oPendingForBillingEntity' to 'o<componentid>DataEntity' */
  oPendingForBillingEntity: any = {};
  oBookingDataEntity: any = {};
  oBookingDataoldEntity: any = {};
  oCalulateGST: any = {};
  oPendingBillsEmptyRecord: any = {};
  oPendingBillListDataEntity: any = {};
  oPendingBillChargesEmptyRecord: any = {};
  oPendingBillChargesEmptyListRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  ISShow: boolean = true;
  ISDisable: boolean = true;
  ISPartyDisable: boolean = false;
  oReceiver: string = "";
  oTDS: number = 0;
  oDeduction: number = 0;
  isMODdisable: boolean = false;
  IsSaveClick: boolean = false;
  ISVarFinal: boolean = false;
  IsPostDone: number = 0;
  SelectedLRID: number = 0;
  oLRData: any = {};
  oLRD: string = '';
  ISEDIT: boolean = false;
  oSelectedBillType: string = 'bulk';
  ISsrchClick: boolean = false;
  ISTickall: boolean = false;
  oTaxAmount: number = 0;
  oTotalAmount: number = 0;
  oCGST: number = 0;
  oSGST: number = 0;
  oIGST: number = 0;
  oUGST: number = 0;
  sUmbrellaSearchText: string = '';
  aPendingBillsRecords: any[] = [];
  rowData: any[] = [];
  columnDefs: ColDef[] = [];
  defaultColDef: ColDef = {
    resizable: true,
    sortable: true,
    filter: true,
    floatingFilter: true,
    minWidth: 120
  };
  gridApi: any = null;
  selectedChargeRow: any = null;
  quickFilterText: string = '';

  get lrCount(): number {
    return Array.isArray(this.rowData) ? this.rowData.length : 0;
  }


  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = $("body")[0].scrollTop;
    if (this.menuElement.first.nativeElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();

  }

  fieldsChange(values: any, LRRowID: any): void {
    console.log(values.currentTarget.checked);

    if (values.currentTarget.checked) {
      let item: any;
      item = oGbThis.oPendingForBillList.oLRData.find(x => x.LRRowID === LRRowID);
      let item1: any;
      item1 = oGbThis.oPendingForBillListold.oLRData.find(x => x.LRRowID === LRRowID);

      if (item) {
        item.TickCheck = true;
      }
      if (item1) {
        item1.TickCheck = true;
      }
      oGbThis.oLRD = oGbThis.oLRD + LRRowID + ",";
    }
    else {
      let item: any;
      // item= oGbThis.oBookingDataoldEntity.oPendingForBillList.oLRData.find(x => x.LRRowID === LRRowID);
      item = oGbThis.oPendingForBillList.oLRData.find(x => x.LRRowID === LRRowID);
      if (item) {
        item.TickCheck = false;
      }
      let item1: any;
      item1 = oGbThis.oPendingForBillListold.oLRData.find(x => x.LRRowID === LRRowID);
      if (item1) {
        item1.TickCheck = false;
      }
      oGbThis.oLRD = oGbThis.oLRD.replace(LRRowID.toString() + ",", "");

    }

    oGbThis.syncSelectAllState();
    oGbThis.CalculateGST();
    oGbThis.refreshPendingBillGrid();


  }

  fieldsAllChange(values: any): void {
    console.log(values.currentTarget.checked);

    if (values.currentTarget.checked) {
      oGbThis.ISTickall = true;
      oGbThis.oPendingForBillList.oLRData.forEach(element => {
        element.TickCheck = true;
      });
      oGbThis.oPendingForBillListold.oLRData.forEach(element => {
        element.TickCheck = true;
      });
      oGbThis.oLRD = '';
      oGbThis.oPendingForBillListold.oLRData.forEach(element => {
        oGbThis.oLRD = oGbThis.oLRD + element.LRRowID + ',';
      });
    }
    else {
      oGbThis.ISTickall = false;
      oGbThis.oPendingForBillList.oLRData.forEach(element => {
        element.TickCheck = false;
      });
      oGbThis.oPendingForBillListold.oLRData.forEach(element => {
        element.TickCheck = false;
      });
      oGbThis.oLRD = '';

    }
    oGbThis.CalculateGST();
    oGbThis.refreshPendingBillGrid();


  }

  syncSelectAllState(): void {
    const aVisibleRows: any[] = Array.isArray(oGbThis.oPendingForBillList?.oLRData)
      ? oGbThis.oPendingForBillList.oLRData
      : [];

    oGbThis.ISTickall = aVisibleRows.length > 0 && aVisibleRows.every(row => row.TickCheck === true);
  }

  onBillTypeChange(sBillType: string): void {
    if (oGbThis.oSelectedBillType === sBillType) {
      return;
    }

    oGbThis.oSelectedBillType = sBillType;
    oGbThis.aPendingBillsRecords = [];
    if (oGbThis.oPendingForBillingEntity?.pendingforbillinghead?.Party) {
      oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = '-1';
      oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = '';
    }
    oGbThis.ClearSearch();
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
      item.ChrgValue = 0;
    }

  }

  defaultFilter(event: any, item: any) {

    if (item == 'DESC') {
      if (oGbThis.oDESC == '') {
        oGbThis.oDESC = 0;
      }
    }


  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {

      ManagePendingForBillSummary.refreshPendingForBillSummaryData();
    }
  }
  chargeHeadKeys: any = [];


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getPendingBillEntryPageData();
    });
  }

  getPendingBillEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "JWF_GST_STATE_COMPARE,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_CS_PRINT_URL,LGT_LR_PAGE_URL",
      "AppListRefNames": " ",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oPendingForBillingEntity = JSON.parse(oApiResponse.DataOutPackets["PendingBillDataEntity"]);
      console.log("Data Entity:-", oGbThis.oPendingForBillingEntity);
      oGbThis.oPendingBillsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PendingBillsEmptyRecord"]);
      console.log("Detail Empty Record:-", oGbThis.oPendingBillsEmptyRecord);
      oGbThis.chargeHeadKeys = JSON.parse(oApiResponse.DataOutPackets["ChargeHeadKeys"]);

      oGbThis.oPendingBillChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PendingBillChargesEmptyRecord"]);
      oGbThis.oPendingBillChargesEmptyListRecord = JSON.parse(oApiResponse.DataOutPackets["PendingBillChargesEmptyListRecord"]);
      oGbThis.buildPendingBillColumnDefs();
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      // ManagePendingForBillSummary.refreshPendingForBillSummaryData();
      oGbThis.addDebugInfo(JSON.stringify(oSessionData));
    //  oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupPendingForBillPageFieldDataMatrix();
    });
  }

  NavigatetoLrPage(lrId: string): void {
    let sCreditInvoicePrintUrl: string = oGbThis.oAppVariables['LGT_LR_PAGE_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sCreditInvoicePrintUrl = sCreditInvoicePrintUrl.replace('{0}',
      lrId);



    oGbThis.addDebugInfo(sCreditInvoicePrintUrl);
    window.open(sCreditInvoicePrintUrl);
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    console.log('comboDialogFilterCallBack()');
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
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

      case 'SelectPendingForBillPartyList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(oSessionData.LoginBranch.Code);
        break;
      case 'SelectPendingForBillBulkPartyList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsFor();
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        //console.log(oSessionData.LoginBranch.Code);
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

      case 'SelectPendingForBillPartyList':
        oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = "-1";
        oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = "";
        if (oGbThis.oSelectedBillType == 'party') {
          if (aSelectedRecords.length > 1) {
            alert("Selected type is party, please select only one record.");
            return;
          }
        }

        if (aSelectedRecords.length > 0) {
          var ntxt = '';
          var ncodes = '';
          for (var i = 0; i < aSelectedRecords.length; i++) {
            ntxt = ntxt + aSelectedRecords[i].Text + ",";
            ncodes = ncodes + aSelectedRecords[i].Code + ",";
          }
        }
        var lastChar = ntxt.slice(-1);
        if (lastChar == ',') {
          ntxt = ntxt.slice(0, -1);
        }
        var lastCharCd = ncodes.slice(-1);
        if (lastCharCd == ',') {
          ncodes = ncodes.slice(0, -1);
        }

        oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = ncodes;
        oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = ntxt;

        if (oGbThis.oSelectedBillType === 'party') {
          oGbThis.aPendingBillsRecords.length = 0;
          const oNewRecord: any = JSON.parse(JSON.stringify(oGbThis.oPendingBillsEmptyRecord));
          oNewRecord.Party.Code = ncodes;
          oNewRecord.Party.Text = ntxt;
          oGbThis.aPendingBillsRecords.push(oNewRecord);
        }

        oGbThis.ClearSearch();
        sShowInDebug = JSON.stringify(oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party);
        console.log(JSON.stringify("Selected Party:" + aSelectedRecords[0].Text))
        sComboTargetId = "PartyName";
        break;

      case 'SelectPendingForBillBulkPartyList':

        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewRecord: any = JSON.parse(JSON.stringify(oGbThis.oPendingBillsEmptyRecord));
          oNewRecord.RowId = UtilityService.getRandomRowId();
          oNewRecord.Party.Code = oSelectedRecord.Code;
          oNewRecord.Party.Text = oSelectedRecord.Text;
          oGbThis.aPendingBillsRecords.push(oNewRecord);
        });
        console.log("Updated Detail Object", oGbThis.aPendingBillsRecords);

        // oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = aSelectedRecords[0].Code;
        // oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = aSelectedRecords[0].Text;
        // if (oGbThis.oSelectedBillType == 'party') {
        //   if (aSelectedRecords.length > 1) {
        //     alert("Selected type is party, please select only one record.");
        //     return;
        //   }
        // }

        // if (aSelectedRecords.length > 0) {
        //   var ntxt = '';
        //   var ncodes = '';
        //   for (var i = 0; i < aSelectedRecords.length; i++) {
        //     if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code.toString() != '' && oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code.toString() != '-1') {
        //       if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code.indexOf(aSelectedRecords[i].Code) == -1) {
        //         ntxt = ntxt + aSelectedRecords[i].Text + ",";
        //         ncodes = ncodes + aSelectedRecords[i].Code + ",";
        //       }

        //     }
        //     else {
        //       ntxt = ntxt + aSelectedRecords[i].Text + ",";
        //       ncodes = ncodes + aSelectedRecords[i].Code + ",";
        //     }
        //   }
        // }
        // var lastChar = ntxt.slice(-1);
        // if (lastChar == ',') {
        //   ntxt = ntxt.slice(0, -1);
        // }
        // var lastCharCd = ncodes.slice(-1);
        // if (lastCharCd == ',') {
        //   ncodes = ncodes.slice(0, -1);
        // }
        // oGbThis.ClearSearch();
        // if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code.toString() != '' && oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code.toString() != '-1') {
        //   oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code + "," + ncodes;
        //   oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text + "," + ntxt;
        // }
        // else {
        //   oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = ncodes;
        //   oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = ntxt;
        // }
        // sShowInDebug = JSON.stringify(oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party);
        // console.log(oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text)


        sComboTargetId = 'btnSelectPendingForBillBulkPartyList';


        break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    oGbThis.addDebugInfo(sShowInDebug);
  }

  getSelectedPartiesText(): string {
    return oGbThis.aPendingBillsRecords
      .map(record => record.Party?.Text || '')
      .filter(name => name.trim() !== '');
  }


  getExcludeRowIdsFor(): string {
    let aPendingDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oPendingForBillingEntity),
      aPendingRowIds: string[] = [],
      sPendingRowIds: string = "";

    aPendingDetails.forEach(function (oPendingDetail: any) {
      if (oPendingDetail?.Party?.Code) {
        aPendingRowIds.push(oPendingDetail.Party.Code);
      }
    });
    sPendingRowIds = aPendingRowIds.join(',');
    return sPendingRowIds;
  }

  /* 
    *** Section 3 - All UI handlers  ***           
  */

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    // alert(oEvent.target.id);
    if ((oEvent.target.id == "BulkRadio") || (oEvent.target.id == "PartyWiseRadio")) {
      oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code = '-1'
      oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text = '';
      oGbThis.ClearSearch();
    }
    // oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oPendingForBillingEntity.pendingforbillinghead); 
  }

  onClickSummery(oEvent: any, oPendingForBillDetail: any) {
    oGbThis.oBookingDataEntity = {};
    oGbThis.oBookingDataoldEntity = {};
    if (!oPendingForBillDetail.shodetails) {

      oGbThis.oPendingForBillList.oLRData.forEach(element => {
        element.shodetails = false;
      });

      let nLRRowId: number = oPendingForBillDetail.LRRowID;
      if (oEvent && oEvent.target && oEvent.target.id) {
        let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
        nLRRowId = parseInt(sTargetId.split('-')[1], 10);
      }
      oGbThis.SelectedLRID = nLRRowId;
      oGbThis.selectedChargeRow = oPendingForBillDetail;
      console.log("oGbThis.oPendingForBillList.oLRData", oGbThis.oPendingForBillList.oLRData);
      oGbThis.getBookingChargestLRWise(nLRRowId, oPendingForBillDetail);
    } else {
      oGbThis.selectedChargeRow = null;
    }

    // ManagePendingForBillSummary.refreshPendingForBillSummaryData();
    //oGbThis.PendingForBillsummaryModal.click();

    oPendingForBillDetail.shodetails = !oPendingForBillDetail.shodetails
    oGbThis.refreshPendingBillGrid();
  }

  onClickSaveCharge(oEvent: any, oPendingForBillDetail: any) {
    let chrgeamount: number = 0;
    if (oGbThis.oBookingDataEntity.oPendingBillCharges.length > 0) {

      let oNewPendingBillChargesEmptyListRecord: any = JSON.parse(JSON.stringify(oGbThis.oPendingBillChargesEmptyListRecord));

      for (let i = 0; i < oGbThis.oBookingDataEntity.oPendingBillCharges.length; i++) {
        //
        if (oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChrgValue == 0) {
          let item: any;
          item = oGbThis.oBookingDataoldEntity.oPendingBillCharges.find(x => x.RowId === oGbThis.oBookingDataEntity.oPendingBillCharges[i].RowId);

          if (item) {
            if (item.ChrgValue == 0 && oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChrgValue == 0) {

            }
            else {
              let oNewPendingBillChargesEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oPendingBillChargesEmptyRecord));
              oNewPendingBillChargesEmptyRecord.LrRowId = oGbThis.SelectedLRID;
              oNewPendingBillChargesEmptyRecord.Amount = oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChrgValue;
              oNewPendingBillChargesEmptyRecord.ChargeHeadRowID = oGbThis.oBookingDataEntity.oPendingBillCharges[i].RowId;
              oNewPendingBillChargesEmptyRecord.ChargeBpElmID = oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChargeType.Code;
              oNewPendingBillChargesEmptyListRecord.push(oNewPendingBillChargesEmptyRecord);
              chrgeamount = chrgeamount + parseFloat(oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChrgValue);
            }
          }
        }
        else {
          let oNewPendingBillChargesEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oPendingBillChargesEmptyRecord));
          oNewPendingBillChargesEmptyRecord.LrRowId = oGbThis.SelectedLRID;
          oNewPendingBillChargesEmptyRecord.Amount = oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChrgValue;
          oNewPendingBillChargesEmptyRecord.ChargeHeadRowID = oGbThis.oBookingDataEntity.oPendingBillCharges[i].RowId;
          oNewPendingBillChargesEmptyRecord.ChargeBpElmID = oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChargeType.Code;
          oNewPendingBillChargesEmptyListRecord.push(oNewPendingBillChargesEmptyRecord);
          chrgeamount = chrgeamount + parseFloat(oGbThis.oBookingDataEntity.oPendingBillCharges[i].ChrgValue);
        }
      }

      if (oNewPendingBillChargesEmptyListRecord.length > 0) {
        let sUserEntryPendingBillEntityGraph: string = JSON.stringify(oNewPendingBillChargesEmptyListRecord),
          oDataInPackets: any = { "LRJson": sUserEntryPendingBillEntityGraph },
          oDataSaveInfo: any = {}, sContext = "SaveBookingChargestLRWise"
        let isval: boolean = true;

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          console.log('oApiResponse.Result:' + oApiResponse.Result)
          // oGbThis.oPendingForBillingEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
          }
          else {
            let item: any;

            item = oGbThis.oPendingForBillList.oLRData.find(x => x.LRRowID === oGbThis.SelectedLRID);
            if (item) {

              item.TotalAmount = chrgeamount;
              item.shodetails = false;
            }
            let item1: any;

            item1 = oGbThis.oPendingForBillListold.oLRData.find(x => x.LRRowID === oGbThis.SelectedLRID);
            if (item1) {

              item1.TotalAmount = chrgeamount;
            }

            const itemOld = oGbThis.oPendingForBillListold.oLRData.find(x => x.LRRowID === oGbThis.SelectedLRID);
            if (itemOld) {
              itemOld.TotalAmount = chrgeamount;
            }
            oGbThis.CalculateGST();
            const nLRRowId = oPendingForBillDetail.LRRowID;
            oGbThis.getBookingChargestLRWise(nLRRowId, oPendingForBillDetail);
            oGbThis.selectedChargeRow = null;
            oGbThis.refreshPendingBillGrid();


            ManageMsgPanel.showScreenMessage('success', "Lr Charges Saved Successfully!", oGbThis);
            ManageMsgPanel.showScreenMessage('success', "Lr Charges Saved Successfully!", oGbThis);
          }
        });
      }

    }
  }

  getGenerateBillPacketValue(oApiResponse: any, sPacketName: string): string {
    if (!oApiResponse || !oApiResponse.DataOutPackets || oApiResponse.DataOutPackets[sPacketName] === undefined || oApiResponse.DataOutPackets[sPacketName] === null) {
      return '';
    }
    return oApiResponse.DataOutPackets[sPacketName].toString().trim();
  }

  getGenerateBillErrorMessage(oApiResponse: any): string {
    const sStatusMsg = oGbThis.getGenerateBillPacketValue(oApiResponse, 'StatusMsg');
    const sErrorMsg = oApiResponse && oApiResponse.ErrorMsg ? oApiResponse.ErrorMsg.toString().trim() : '';

    return sStatusMsg || sErrorMsg;
  }

  onClickGenerateBill(oEvent: any, sEntityRowId: any): void {
    let sParty: string = '';

    oGbThis.oPendingForBillListold.oLRData.forEach(element => {
      if (element.TickCheck) {
        if (sParty != '') {
          sParty = element.BillingPartyID + ",";
        }
        else {
          if (sParty.indexOf(element.BillingPartyID) == -1) {
            sParty = sParty + element.BillingPartyID + ",";
          }
        }
      }

    });
    if (sParty != '') {

      if (oGbThis.oSelectedBillType === 'party') {
        if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code > 0 && oGbThis.oLRD != '') {
          let RndID = UtilityService.getRandomRowId();
          let sList = oGbThis.oLRD.slice(0, -1);
          localStorage.setItem(RndID.toString(), oGbThis.oLRD.toString());
          localStorage.setItem(RndID.toString() + "party", oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Text.toString());

          let sRoutePath: string = "CreditInvoiceEntry";

          oGbThis.oRouter.navigate([sRoutePath], {
            queryParams:
            {
              LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId, PartyID: oGbThis.oPendingForBillingEntity.pendingforbillinghead.Party.Code,
              GUID: RndID.toString()
            },
            queryParamsHandling: null
          }
          );
        }
        else {
          alert("Please select a party and enter a valid LRID");
        }
      }
      else if (oGbThis.oSelectedBillType === 'bulk' || oGbThis.oSelectedBillType === 'indent') {
        var lastCharParty = sParty.slice(-1);
        if (lastCharParty == ',') {
          sParty = sParty.slice(0, -1);
        }
        let aPendingForBillDetailsRecords: any[] = oGbThis.oPendingForBillListold.oLRData.filter(x => x.TickCheck === true);
        const oSelectedPendingForBillList = {
          ...oGbThis.oPendingForBillList,
          oLRData: aPendingForBillDetailsRecords
        };
        let sUserEntryGenaratebillEntityGraph: string = JSON.stringify(oSelectedPendingForBillList);
        let lReadyToCallApi = false, sContext = 'GenerateBulkBill',
          oDataInPackets: any = {
            "LRJson": sUserEntryGenaratebillEntityGraph,
            "PartyIds": sParty,
            "BillMode": oGbThis.oSelectedBillType
          };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oGbThis.getGenerateBillErrorMessage(oApiResponse) || 'Generate bill failed.', oGbThis);
            return;
          }

          const sGenerateBillErrorMsg = oGbThis.getGenerateBillErrorMessage(oApiResponse);
          if (sGenerateBillErrorMsg) {
            ManageMsgPanel.showScreenMessage('error', sGenerateBillErrorMsg, oGbThis);
          }

          const sGeneratedDocEntityId = oGbThis.getGenerateBillPacketValue(oApiResponse, 'DocEntityId');
          if (!sGeneratedDocEntityId) {
            if (!sGenerateBillErrorMsg) {
              ManageMsgPanel.showScreenMessage('error', 'Generate bill failed. No party invoice was generated.', oGbThis);
            }
            return;
          }

          let sMsg: string = "New Generate bill Entry created successfully '{0}'";
          sMsg = sMsg.replace('{0}', sGeneratedDocEntityId);
          ManageMsgPanel.showScreenMessage('info', sMsg, oGbThis);
          const sDialogMsg = sGenerateBillErrorMsg ? `${sMsg}\n\nFailed Records:\n${sGenerateBillErrorMsg}` : sMsg;
          oGbThis.oComboDialogService
            .openInfoDialog('Save', 'Save Status', sDialogMsg, ['ok'])
            .afterClosed()
            .subscribe(() => {
              if (!sGenerateBillErrorMsg) {
                const updatedrowid = '-1';
                oGbThis.onClickGoToNewEntry(updatedrowid);
              }
            });

          // oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', sMsg, ['ok']);
        });

      }
    }
    else {
      alert("Please select a party.");
    }

  }
  onClickGoToNewEntry(sEntityRowId: any) {
    let sRoutePath: string = "PendingForBillEntry";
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
  onSearchPendingBillEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.oLRD = '';
    // oGbThis.oComboDialogService.enableOrDisableComboInputs("PartyName", false);  
    let isval: boolean = true;
    isval = oGbThis.pendingForBillError();
    if (isval) {
      oGbThis.ISsrchClick = true;
      //oGbThis.getPendingBillList();
      oGbThis.getPendingBillList();




    }



    // oGbThis.getBookingChargestLRWise(nLRRowId, oGbThis.oPendingForBillList.oLRData);

  }

  onSearchLr(oEvent: any) {

    if (!oGbThis.oPendingForBillList?.oLRData || !oGbThis.oPendingForBillListold?.oLRData) {
      return;
    }
    oGbThis.oPendingForBillList.oLRData.forEach(element => {
      element.shodetails = false;
    });
    oGbThis.oPendingForBillListold.oLRData.forEach(element => {
      element.shodetails = false;
    });
    if (oEvent.target.value != "") {
      oGbThis.oPendingForBillList.oLRData = oGbThis.oPendingForBillListold.oLRData.filter(x => x.LrId.toString().indexOf(oEvent.target.value.toString()) > -1);
    }
    else {
      oGbThis.oPendingForBillList.oLRData = oGbThis.oPendingForBillListold.oLRData;
    }
    oGbThis.selectedChargeRow = null;
    oGbThis.rowData = oGbThis.oPendingForBillList.oLRData;
    oGbThis.refreshPendingBillGrid();
  }


  getPendingBillList(): void {

    let sParty: string = '';

    if (oGbThis.aPendingBillsRecords.length === 0) {
      sParty = '';
    } else {
      // Check if all have Party.Code = "-1"
      const allInvalid = oGbThis.aPendingBillsRecords.every(record => record.Party.Code === "-1");

      if (allInvalid) {
        sParty = '';
      } else {
        // Join all valid Party Codes into a string
        sParty = oGbThis.aPendingBillsRecords
          .filter(record => record.Party.Code !== "-1")
          .map(record => record.Party.Code)
          .join(', ');
      }
    }


    let lReadyToCallApi = false, sContext = 'getPendingBillList',
      oDataInPackets: any = {
        "Party": sParty,
        "FromDate": oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate,
        "ToDate": oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate,
        "SearchType": oGbThis.oSelectedBillType
      };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oPendingForBillList = JSON.parse(oApiResponse.DataOutPackets["PendingBillLRDataEntity"]);
      oGbThis.oPendingForBillListold = JSON.parse(oApiResponse.DataOutPackets["PendingBillLRDataEntity"]);

      if (Array.isArray(oGbThis.oPendingForBillList.oLRData)) {
        oGbThis.oPendingForBillList.oLRData.forEach((record) => {
          record.shodetails = false;
          record.TickCheck = !!record.TickCheck;
        });
        oGbThis.rowData = oGbThis.oPendingForBillList.oLRData;
      } else {
        oGbThis.rowData = [];
      }
      oGbThis.selectedChargeRow = null;
      oGbThis.buildPendingBillColumnDefs();
      oGbThis.refreshPendingBillGrid();
    });
  }

  getBookingChargestLRWise(LRRowID: number, row: any, lShowWaitDialog: boolean = true): void {
    let lReadyToCallApi = false, sContext = 'getBookingChargestLRWise';
    let oDataInPackets: any = {
      "LRRowID": LRRowID.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, lShowWaitDialog, function (oApiResponse: any) {

      oGbThis.oBookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["PendingBillLRChargeDataEntity"]);
      console.log("oBookingDataEntity", oGbThis.oBookingDataEntity)
      oGbThis.oBookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["PendingBillLRChargeDataEntity"]);
      let bookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["PendingBillLRChargeDataEntity"]);
      row.chargeData = bookingDataEntity.oPendingBillCharges;

      oGbThis.chargeHeadKeys = bookingDataEntity.oPendingBillCharges.map(charge => ({
        ChargeHead: charge.title,
        ChrgCode: charge.ChrgCode
      }));
      oGbThis.oBookingDataoldEntity = JSON.parse(oApiResponse.DataOutPackets["PendingBillLRChargeDataEntity"]);
      //oGbThis.PendingForBillsummaryModal.nativeElement.click();
      oGbThis.buildPendingBillColumnDefs();
      oGbThis.refreshPendingBillGrid();

    });
  }
  getChargeValue(chargeHead: string, row: any): number {
    const charge = row.chargeData?.find(c => c.title === chargeHead);
    return charge?.ChrgValue ?? 0;
  }


  CalculateGST(): void {

    let isval: boolean = true;
    oGbThis.oTaxAmount = 0;
    oGbThis.oTotalAmount = 0;
    oGbThis.oCGST = 0;
    oGbThis.oSGST = 0;
    oGbThis.oIGST = 0;
    oGbThis.oUGST = 0;
    //if(oGbThis.oSelectedBillType=='party')
    // {
    let LRstringComa: string = '';
    let LRstring: string = '';
    //  oGbThis.oPendingForBillList.oLRData=oGbThis.oPendingForBillListold.oLRData.filter(x => x.LrId.indexOf(oEvent.target.value.toString()) > -1 );
    let aPendingForBillDetailsRecords: any[] = oGbThis.oPendingForBillListold.oLRData.filter(x => x.TickCheck === true);
    if (aPendingForBillDetailsRecords.length > 0) {
      for (let i = 0; i < aPendingForBillDetailsRecords.length; i++) {
        var item: any;

        item = oGbThis.oPendingForBillListold.oLRData.find(x => x.LRRowID === aPendingForBillDetailsRecords[i].LRRowID);
        if (item) {
          item.CSAmount = parseFloat(aPendingForBillDetailsRecords[i].TotalAmount);
          item.RecievedAmount = parseFloat(aPendingForBillDetailsRecords[i].TotalAmount);
        }
        var item1: any;
        item1 = oGbThis.oPendingForBillList.oLRData.find(x => x.LRRowID === aPendingForBillDetailsRecords[i].LRRowID);
        if (item1) {
          item1.CSAmount = parseFloat(aPendingForBillDetailsRecords[i].TotalAmount);
          item1.RecievedAmount = parseFloat(aPendingForBillDetailsRecords[i].TotalAmount);
        }
        oGbThis.oTaxAmount = oGbThis.oTaxAmount + parseFloat(aPendingForBillDetailsRecords[i].TotalAmount.toFixed(2));
        LRstringComa = LRstringComa + aPendingForBillDetailsRecords[i].LRRowID.toString() + ':' + aPendingForBillDetailsRecords[i].TotalAmount.toString() + ',';

      }
    }
    //this.CalculateGST();
    if (isval) {
      if (oGbThis.oAppVariables['JWF-APPLY-GST'].toString() == '1') {
        var n = LRstringComa.lastIndexOf(",");
        LRstring = LRstringComa.substring(0, n)

        if (LRstring != '') {
          let lReadyToCallApi = false, sContext = 'CalulateGST';
          let oDataInPackets: any = {
            "JWF_GST_STATE_COMPARE": oGbThis.oAppVariables['JWF_GST_STATE_COMPARE'].toString(),
            "JWF_BUS_ACC_STATE": oGbThis.oAppVariables['JWF-BUS-ACC-STATE'].toString(),
            "LRSstr": LRstring.toString()
          };

          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

            oGbThis.oCalulateGST = JSON.parse(oApiResponse.DataOutPackets["CalulateGST"]);
            if (oGbThis.oCalulateGST.oBillingGstData.length > 0) {
              for (let i = 0; i < oGbThis.oCalulateGST.oBillingGstData.length; i++) {
                oGbThis.oCGST = oGbThis.oCGST + parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].CGST.toFixed(2));
                oGbThis.oSGST = oGbThis.oSGST + parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].SGST.toFixed(2));
                oGbThis.oIGST = oGbThis.oIGST + parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].IGST.toFixed(2));
                var item: any;

                item = oGbThis.oPendingForBillListold.oLRData.find(x => x.LRRowID === oGbThis.oCalulateGST.oBillingGstData[i].lrID);
                if (item) {
                  item.CGST = parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].CGST.toFixed(2));
                  item.SGST = parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].SGST.toFixed(2));
                  item.IGST = parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].IGST.toFixed(2));
                }

                var item1: any;
                item1 = oGbThis.oPendingForBillList.oLRData.find(x => x.LRRowID === oGbThis.oCalulateGST.oBillingGstData[i].lrID);
                if (item1) {
                  item1.CGST = parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].CGST.toFixed(2));
                  item1.SGST = parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].SGST.toFixed(2));
                  item1.IGST = parseFloat(oGbThis.oCalulateGST.oBillingGstData[i].IGST.toFixed(2));
                }

              }
            }
            oGbThis.oTotalAmount = (parseFloat(oGbThis.oTaxAmount.toString()) + parseFloat(oGbThis.oCGST.toString()) + parseFloat(oGbThis.oSGST.toString()) + parseFloat(oGbThis.oIGST.toString())).toFixed(2);

          });

        }
      }

    }
    // oGbThis.oTotalAmount=parseFloat(oGbThis.oTaxAmount.toString()) + parseFloat(oGbThis.oCGST.toString()) + parseFloat(oGbThis.oSGST.toString()) + parseFloat(oGbThis.oIGST.toString());

    //}
  }

  ClearSearch() {
    oGbThis.ISsrchClick = false;
    oGbThis.oLRD = '';
    oGbThis.oPendingForBillList = {};
    oGbThis.oPendingForBillListold = {};
    oGbThis.oBookingDataEntity = {};
    oGbThis.oBookingDataoldEntity = {};
    oGbThis.rowData = [];
    oGbThis.selectedChargeRow = null;
    oGbThis.quickFilterText = '';
    oGbThis.oTaxAmount = 0;
    oGbThis.oTotalAmount = 0;
    oGbThis.oCGST = 0;
    oGbThis.oSGST = 0;
    oGbThis.oIGST = 0;
    oGbThis.oUGST = 0;
    oGbThis.ISTickall = false;

    //  $("input[name='PartyName_input']").val('');
    //  $("input[name='PartyName_input']").parent().find(".k-clear-value").addClass('k-hidden');
    //  $("input[name='PartyName_input']").focus();  
    oGbThis.refreshPendingBillGrid();
  }

  onClear(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    oGbThis.ClearSearch();
  }

  PendingForBillPrint(): void {
    let sPendingForBillPrintUrl: string = oGbThis.oAppVariables['LGT_CASH_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    sPendingForBillPrintUrl = sPendingForBillPrintUrl.replace('{0}', oGbThis.oPendingForBillingEntity.pendingforbillinghead.Invoice).replace('{1}', oSessionData.LoginUser.Code);
    sPendingForBillPrintUrl = sPendingForBillPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    oGbThis.addDebugInfo(sPendingForBillPrintUrl);
    window.open(sPendingForBillPrintUrl);
  }

  setupPendingForBillPageFieldDataMatrix(): void {

    //if(sGbEntityRowId!="-1")
    // { 

    //  if(oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate !=null)
    //   {
    //   var date = new Date(oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate.toString())
    //   oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10);  
    //   }
    //}
    // else
    // {
    oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate = (new Date()).toISOString().substring(0, 10);
    // }

    //if(sGbEntityRowId!="-1")
    //{ 

    //  if(oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate !=null)
    //   {
    //   var date = new Date(oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate.toString())
    //   oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10);  
    //   }
    //}
    // else
    // {
    oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate = (new Date()).toISOString().substring(0, 10);
    //}

  }

  setupPendingForBillEnableDisableDataMatrix(): void {
    oGbPendingForBillEnableDisableDataMatrix = {
      "PartyName": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sParty==='TRUE') ? true : false"),

    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processPendingForBillEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbPendingForBillEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sParty: string = '', sFinal: string = '', sPayModeRefText: string = '', scomboParty: string = '';

    /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
    if (sControlId == 'PartyName') {
      if (oGbThis.ISsrchClick) {
        sParty = 'TRUE'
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

  pendingForBillError(): boolean {

    let strString: string = "";
    let isval: boolean = true;
    if (oGbThis.oSelectedBillType == 'party') {
      if (strString.length < 1) {
        if (!oGbThis.aPendingBillsRecords || oGbThis.aPendingBillsRecords.length === 0) {
          isval = false;
          strString = "{Please select Party}";

        }
      }
    }
    if (strString.length < 1) {
      if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate == '') {
        isval = false;
        strString = "{Please select From Date}";

      }
    }
    if (strString.length < 1) {

      if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate == '') {
        isval = false;
        strString = "{Please select To Date}";

      }
    }

    if (strString.length < 1) {

      if (oGbThis.oPendingForBillingEntity.pendingforbillinghead.FromDate > oGbThis.oPendingForBillingEntity.pendingforbillinghead.ToDate) {
        isval = false;
        strString = "{Please Enter To date greater that From date.}";
      }
    }

    if (!isval) {
      ManageMsgPanel.showScreenMessage('error', "Errors Found:  " + strString, oGbThis);
    }
    else {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);
    }
    return isval;




  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onGridReady(oEvent: GridReadyEvent): void {
    oGbThis.gridApi = oEvent.api;
    oGbThis.gridApi.sizeColumnsToFit();
  }

  buildPendingBillColumnDefs(): void {
    const aChargeColumns: ColDef[] = (oGbThis.chargeHeadKeys || []).map((charge: any) => ({
      headerName: charge.ChargeHead,
      colId: `charge_${charge.ChrgCode || charge.ChargeHead}`,
      minWidth: 110,
      valueGetter: (params) => oGbThis.getChargeValue(charge.ChargeHead, params.data)
    }));

    oGbThis.columnDefs = [
      {
        headerName: 'Tick',
        colId: 'TickCheck',
        width: 80,
        pinned: 'left',
        sortable: false,
        filter: false,
        cellRenderer: (params) => `<input type="checkbox" class="form-check-input m-auto" ${params.data?.TickCheck ? 'checked' : ''}>`,
        onCellClicked: (params) => oGbThis.fieldsChangeFromGrid(params.data)
      },
      {
        headerName: 'Charges',
        colId: 'Charges',
        width: 110,
        pinned: 'left',
        sortable: false,
        filter: false,
        cellRenderer: (params) => `<button type="button" class="btn btn-primary ChargesView">${params.data?.shodetails ? 'Close' : 'Charges'}</button>`,
        onCellClicked: (params) => oGbThis.onClickSummery(null, params.data)
      },
      {
        headerName: 'Lr Id',
        field: 'LrId',
        minWidth: 130,
        cellRenderer: (params) => `<a href="javascript:void(0);" class="pending-bill-lr-link">${params.value || ''}</a>`,
        onCellClicked: (params) => oGbThis.NavigatetoLrPage(params.data?.LRRowID)
      },
            { headerName: 'indentId', field: 'IndentId', minWidth: 180 },

      { headerName: 'Consignor', field: 'LrConsinor', minWidth: 180 },
      { headerName: 'Consignee', field: 'LrConsignee', minWidth: 180 },
      { headerName: 'Billing Party', field: 'BillingParty', minWidth: 190 },
      { headerName: 'Indent', field: 'IndentHeadId', minWidth: 120 },
      { headerName: 'From City', field: 'LrFromCity', minWidth: 140 },
      { headerName: 'To City', field: 'LrToCity', minWidth: 140 },
      { headerName: 'Qty', field: 'LrTotalQuantity', width: 95, type: 'rightAligned' },
      { headerName: 'Weight', field: 'LrTotalWeight', width: 115, type: 'rightAligned' },
      {
        headerName: 'Total Amount',
        field: 'TotalAmount',
        minWidth: 135,
        type: 'rightAligned',
        valueFormatter: (params) => params.value == null ? '' : Number(params.value).toFixed(2)
      },
      ...aChargeColumns
    ];
  }

  fieldsChangeFromGrid(oPendingForBillDetail: any): void {
    if (!oPendingForBillDetail) {
      return;
    }
    const lChecked = !oPendingForBillDetail.TickCheck;
    oGbThis.fieldsChange({ currentTarget: { checked: lChecked } }, oPendingForBillDetail.LRRowID);
  }

  onGridQuickFilter(oEvent: any): void {
    oGbThis.quickFilterText = oEvent.target.value;
    if (oGbThis.gridApi) {
      oGbThis.gridApi.setQuickFilter(oGbThis.quickFilterText);
    }
  }

  refreshPendingBillGrid(): void {
    if (oGbThis.gridApi) {
      oGbThis.gridApi.setRowData(oGbThis.rowData || []);
      oGbThis.gridApi.refreshCells({ force: true });
    }
  }

}

/* 
  Manage all difference logical code blocks to process for GCs deletion/additions to PendingForBill entity, summary totals 
  will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
*/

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
