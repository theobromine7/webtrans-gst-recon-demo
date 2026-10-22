//import { Component, OnInit } from '@angular/core';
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
import { event } from 'jquery';
import { HttpClient } from '@angular/common/http';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
//import { UxMsgService } from 'src/app/framework/core/uxmsg.service/';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
let sGbComponentId = 'LGT_LOADINGSHEET';   // Drs Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';


let ManageDrsTypeState: any = {};
let ManageDrsGcDataActions: any = {};
let ManageDrsSummary: any = {};
let ManageDrsClientValidations: any = {};
let oGbLhsEnableDisableDataMatrix: any = {};

let oGbDrsEnableDisableDataMatrix: any = {};
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-loading-sheet-entry',
  templateUrl: './loading-sheet-entry.component.html',
  styleUrls: ['./loading-sheet-entry.component.css']
})
export class LoadingSheetEntryComponent implements OnInit {

  transformedData: any[] = [];
  oPendingList: any[] = [{}];
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  FMdate: any = '';
  Submissiondate: any = '';
  Remark: any = '';
  FMinvoiceno: any = '';
  Location_Text: string = '';
  Currentdatetime: string = '';

  Location_Code: number = 0;
  MovementType = { "Code": "-1", "Text": "" };
  TransportMode = { "Code": "-1", "Text": "" };
  ServiceType = { "Code": "-1", "Text": "" };
  TarrifType = { "Code": "-1", "Text": "" };
  BillingType = { "Code": "-1", "Text": "" };
  // ProvisionMonth = { "Code": "-1", "Text": "" };
  ProvisionYear = { "Code": "-1", "Text": "" };
  Vehicle_Text: string = '';
  Vehicle_Code: number = 0;
  LhsNo: string = '';
  LrNo: string = '';
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  message: string | null = null;
  searchTerm: string = '';
  //sGbLegacySessionId: string = '';
  sRouteSearchText: string = '';
  nNoOfRoutesLoaded: number = 0;
  oFbtList: any[] = [];
  searchText: string = '';
  sGbEntityRowId: string = '';
  sDebugInfo: string = '';
  nComboSetupStage = 0;
  lIsProcessEnterKey: boolean = true;
  public tableHeaders: string[] = [];
  public tableHeaders2: string[] = [];
  tblheader: string[] = [];
  totalAmount: number = 0;
  totalAmounts: number = 0;
  advnceamount: number = 0;
  groupedInvoices: any[] = [];
  transformedDetails: any[] = []
  constructor(
    private http: HttpClient,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oUxMsgService: UxMsgService,

    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData, private sanitizer: DomSanitizer,
    private oLocalStorageService: LocalStorageService
  ) { }


  tableData = [
    {
      row_id: '',
      isSelected: false,
    },

  ];

  selectedRows: any[] = [];


  oData: any[] = [{}];
  @ViewChildren('Transporter,Location,Buisness,Vehicle,ToBranchBr2Br,btnselectchallenfordetail,LsVehicleNo2Vehicle,LsExecutive', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
  sticky: boolean = false;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  toDate: string = '';
  chargeHeadKeys: any = [];
  chargeAmountHeadKeys: any = [];
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  DetailEmptyRecord: any;
  sDetailEmpty: any = {};
  totalChargesAmount: number = 0;
  balanceAmount: number = 0;
  advanceAmount: number = 0;
  ngOnInit(): void {
    oGbThis = this;
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);

    // Format as 'yyyy-MM-dd'
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0'); // months are 0-indexed
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };

    this.toDate = formatDate(today);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.getEntryPageData();
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    // oGbThis.calculateTotalCharges();
    // oGbThis.calculateBalanceAmount();
    // oGbThis.calculateAdvanceAmount();

  }
  ngAfterViewInit(): void {



  }


  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_LS_EXCLUDE_LR_DAY_REASON,LGT_LS_PRINT_URL",
      "AppListRefNames": "MOVEMENT_TYPE,TRANSPORT_MODE,LR_TYPES,TARRIF_TYPE,LR_PAYMENT_TYPES,MONTH,YEAR",
      "EntityRowId": sGbEntityRowId || "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_LOADINGSHEET', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      console.log("SD", oGbThis.oLogisticSessionData);
      //oGbThis.chargeHeadKeys=[];

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("DataEntity", oGbThis.oDataEntity);
      const excludeDay  = oGbThis.oAppVariables?.LGT_LS_EXCLUDE_LR_DAY_REASON
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      oGbThis.sadvanceDetailEmpty = oApiResponse.DataOutPackets["AdvanceEmptyRecord"];
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.setupEnableDisableDataMatrix();

      if (sGbEntityRowId == '-1') {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new  entry', oGbThis);
        console.log("date", oGbThis.oDataEntity.loadingSheetHead.LsCreateDateTime);
        const backendDate = new Date(oGbThis.oDataEntity.loadingSheetHead.LsCreateDateTime);
        const local = new Date(backendDate.getTime() - backendDate.getTimezoneOffset() * 60000)
          .toISOString()
          .slice(0, 16); // "yyyy-MM-ddTHH:mm"

        oGbThis.oDataEntity.loadingSheetHead.LsCreateDateTime = local;
        oGbThis.oDataEntity.loadingSheetHead.LsFromBr2Branch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.loadingSheetHead.LsFromBr2Branch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;

      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Existing data loaded on page', oGbThis);

      }
    });
  }

  onClickGoToList(oEvent: any) {
    let sRoutePath: string = "LoadingSheetList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );


  }
  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "LoadingSheetEntry";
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
  // onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
  //   // let sRoutePath: string = "/App/lhs-entry";   
  //   let sRoutePath: string = "/App/transporterinvoice";
  //   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //     oGbThis.oRouter.navigate(
  //       [sRoutePath], {
  //       queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
  //     }

  //     );
  //   });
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
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.loadingSheetHead)) {
      sLoadMsg = "Please enter data to create new  entry";
    }
    else {
      sLoadMsg = "Selected  entry loaded as open, data can be modified and saved";
    }
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }


  onSearchFBCEntries(oEvent: any) {
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'selectchallenfordetail':
        oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;

        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds();
        break;
      //case 'SelectLhsToTransportInvoince':disablem
      case 'SelectGdmToBranch':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;

        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds(); 
        break;
        case 'SelectGdmVehicle':
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
          oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
          break;

          case 'selectContactForLs':
            oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
            //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
            break;
          
  

    }
    return oSearchDataSpec;
  }
  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
  setupEnableDisableDataMatrix(): void {
    oGbLhsEnableDisableDataMatrix = {
      "LhsType": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      "BalancePayableAtBranch": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockSelectionFields()"),

      "ToBranchBr2Br": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oDataEntity.loadingSheetDetail && oGbThis.oDataEntity.loadingSheetDetail.length > 0"),

    };
  }
  processEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbLhsEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sLhsType: string = '', sPayModeRefText: string = ''
    // ,aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
    // if (sControlId === 'DestinationCity') {
    //   sLhsType = UtilityService.getAppDropdownListElementByCode(oGbThis.oAppDataLists,
    //     'GDM_TYPE',
    //     oGbThis.oLhsDataEntity.lhsHead.LoadType.Code
    //   ).RefText;
    // }

    /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
    // if ((oGbThis.oLhsDataEntity.lhsAdvances.length > 0) && (aNonCashAdvanceFields.indexOf(sControlId) > -1)) {
    //   sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
    //     oGbThis.oAppDataLists,
    //     'BILL_RECEIPT_TYPES',
    //     oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord].PayMode.Code
    //   ).RefText;
    // }

    try {
      if (oSpecification) {
        lRetValue = eval(oSpecification.Condition);
        // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
        if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
          lTelrikEnableState = (lRetValue) ? false : true;
          oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
        }
        //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
      }
    } catch (oError) {
      console.log('sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oError.message);
    }
    return lRetValue;
  }
  // processGdmEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = null, 
  //   //oSpecification: EnableDisableEntry = oGbGdmEnableDisableDataMatrix[sControlId],
  //     lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

  //   if (oGbThis.oDataEntity.loadingSheetHead.CreateDate === this.toDate || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text==="Admin") {
  //     lRetValue = false;
  //   }
  //   else {
  //     lRetValue = true;

  //   }
  //   return lRetValue;
  // }


  // Managepresavevalidation(): string {
  //   let msg = "";
  //   //const invoiceHead = oGbThis.oDataEntity.transInvoiceHead;
  //   // const invoiceDetails = oGbThis.oDataEntity.transInvoiceDetails;
  //   if (!oGbThis.oDataEntity.loadingSheetHead.AssignPerson2Contact.Text || oGbThis.oDataEntity.loadingSheetHead.AssignPerson2Contact.Code === '-1') {
  //     msg += "Please select Assignee. ";
  //   }

  //   return msg.trim();
  // }
  processGdmEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null;

    // const createDate = new Date(oGbThis.oDataEntity.loadingSheetHead.LsCreateDateTime);
    // const createDateOnly = createDate.toISOString().split('T')[0]; // "2025-09-11"

    // if ((createDateOnly === this.toDate || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === "Admin") && !oGbThis.oDataEntity.loadingSheetHead.IsDisable) {
    //   lRetValue = false;
    // } 
   const createDate = new Date(oGbThis.oDataEntity.loadingSheetHead.LsCreateDateTime);
const today = new Date();

createDate.setHours(0,0,0,0);
today.setHours(0,0,0,0);

if (
  (createDate.getTime() === today.getTime() ||
   oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === "Admin"  || oGbThis.oDataEntity.loadingSheetHead.RowId < 1)
   && !oGbThis.oDataEntity.loadingSheetHead.IsDisable
) {
  return false;
}
    else {
      lRetValue = true;
    }

    return lRetValue;
  }

  Managepresavevalidation(): string {
    let msg = "";

    const creditRecoveryDetail = oGbThis.oDataEntity.loadingSheetDetail;

    // Validate Assignee
    if (
      !oGbThis.oDataEntity.loadingSheetHead.ToBranchBr2Br.Text ||
      oGbThis.oDataEntity.loadingSheetHead.ToBranchBr2Br.Code === '-1'
    ) {
      msg += "Please select To Branch. ";
    }

    //LsVehicleNo2Vehicle
    if (
      !oGbThis.oDataEntity.loadingSheetHead.LsVehicleNo2Vehicle.Text ||
      oGbThis.oDataEntity.loadingSheetHead.LsVehicleNo2Vehicle.Code === '-1'
    ) {
      msg += "Please select Vehicle No. ";
    }

    if (
      !oGbThis.oDataEntity.loadingSheetHead.LsExecutive.Text ||
      oGbThis.oDataEntity.loadingSheetHead.LsExecutive.Code === '-1'
    ) {
      msg += "Please select Executive ";
    }

    // Validate creditRecoveryDetail
    if (!creditRecoveryDetail || creditRecoveryDetail.length === 0) {
      msg += "Please add at least one record in detail. ";
    } else {
      // Filter out records with DBAction = 3
      const validDetails = creditRecoveryDetail.filter(
        (d: any) => d.DataState && d.DataState.DBAction !== 3
      );

      if (validDetails.length === 0) {
        msg += "Please add at least one record in detail. ";
      }

      //   validDetails.forEach((d: any) => {
      //     if (
      //       d.IsLrExcludeRemark === 1 &&
      //       (!d.LrExcludeRemark || d.LrExcludeRemark.trim() === "")
      //     ) {
      //       msg += `Please select exclude remark for LR No : ${d.RouteDet2LrHead?.Text}. `;
      //     }
      //   });
      // }
      // 🔹 Collect LR numbers with missing remarks
      // const excludeDay  = oGbThis.oAppVariables?.LGT_LS_EXCLUDE_LR_DAY_REASON

      // const lrNosWithoutRemark: string[] = [];

      // validDetails.forEach((d: any) => {
      //   if (
      //     d.IsLrExcludeRemark === 1 &&
      //     (!d.LrExcludeRemark || d.LrExcludeRemark.trim() === "")
      //   ) {
      //     if (d.RouteDet2LrHead?.Text) {
      //       lrNosWithoutRemark.push(d.RouteDet2LrHead.Text);
      //     }
      //   }
      // });

      // if (lrNosWithoutRemark.length > 0) {
      //   msg += `Please select exclude remark for LR No : ${lrNosWithoutRemark.join(', ')}. `;
      // }

      //exclude day condition
      const excludeDay = Number(oGbThis.oAppVariables?.LGT_LS_EXCLUDE_LR_DAY_REASON || 0);

const lrNosWithoutRemark: string[] = [];
const today = new Date();
today.setHours(0, 0, 0, 0); // normalize

validDetails.forEach((d: any) => {

  if (d.IsLrExcludeRemark !== 0) {
    return;
  }

  if (d.LrExcludeRemark && d.LrExcludeRemark.trim() !== '') {
    return;
  }

  if (!d.LrCreateDate) {
    return;
  }

  // 🔹 Parse LR Create Date safely
  const lrDate = new Date(d.LrCreateDate);
  if (isNaN(lrDate.getTime())) {
    return; // invalid date → skip
  }
  lrDate.setHours(0, 0, 0, 0);

  // 🔹 Difference in days
  const diffDays =
    Math.floor(
      (today.getTime() - lrDate.getTime()) / (1000 * 60 * 60 * 24)
    );

  // 🔹 ASK reason only if LR is OLDER than excludeDay
  if (diffDays > excludeDay) {
    if (d.RouteDet2LrHead?.Text) {
      lrNosWithoutRemark.push(d.RouteDet2LrHead.Text);
    }
  }
});


console.log("validDetails",validDetails)

// 
const hasSpecialLoadWithExclude = validDetails.some((d: any) =>
  d.IsLrExcludeRemark === 1 &&
  (d.LrType || '').toUpperCase() === 'SPECIALLOAD'
);

// if (lrNosWithoutRemark.length > 0) {
//   msg += `Please select exclude remark for LR No : ${lrNosWithoutRemark.join(', ')}. `;
// }

if (!hasSpecialLoadWithExclude && lrNosWithoutRemark.length > 0) {
  msg += `Please select exclude remark for LR No : ${lrNosWithoutRemark.join(', ')}. `;
}


//new special load condition



    }

    return msg.trim();

  }

  getExcludeRowIds(): string {
    let aTransportDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.loadingSheetDetail),
      aTransportRowIds: string[] = [],
      sTransportRowIds: string = "";

    aTransportDetails.forEach(function (oDetails: any) {
      if (oDetails?.Callen2ChallenHeadSale?.Code) {
        aTransportRowIds.push(oDetails.Callen2ChallenHeadSale.Code);
      }
    });
    sTransportRowIds = aTransportRowIds.join();

    return sTransportRowIds;
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectGdmToBranch':
        oGbThis.oDataEntity.loadingSheetHead.ToBranchBr2Br = oEmptyFk;
        sFieldName = 'ToBranchBr2Br';
        break;
        case 'SelectGdmVehicle':
          oGbThis.oDataEntity.loadingSheetHead.LsVehicleNo2Vehicle = oEmptyFk;
          sFieldName = 'LsVehicleNo2Vehicle';
          break;
          case 'selectContactForLs':
            oGbThis.oDataEntity.loadingSheetHead.LsExecutive = oEmptyFk;
            sFieldName = 'LsExecutive';
            break;
  //
      default:
    }


    return oPageFkFieldsKeys;
  }
  getLrList(): void {

    let oInputParms: any = {
      ToBranch: oGbThis.oDataEntity.loadingSheetHead.ToBranchBr2Br.Code
      //, nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,
      // nLoginUser: oGbThis.oLogisticSessionData.LoginBranch.Code
    };
    let oDataInPackets: any = {
      ProcedureName: "lgt_sp_GetAvaialbrLr_Forloadingsheet",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "true"
    };

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      "executesp",
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        const result = oApiResponse.oDataOutPackets.Result1 || [];

        console.log("Result", result);
        // Bind result
        this.bindLrToDetails(result);
      }
    );
  }
  bindLrToDetails(aSelectedRecords: any[]): void {

    aSelectedRecords.forEach(oSelectedRecord => {

      let oNewDetail: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));

      oNewDetail.RowId = UtilityService.getRandomRowId();

      // LR Head
      oNewDetail.RouteDet2LrHead.Code = oSelectedRecord.Code;
      oNewDetail.RouteDet2LrHead.Text = oSelectedRecord.Text;

      // Branches
      oNewDetail.FromBranch = oSelectedRecord.FromBranch;
      oNewDetail.ToBranch = oSelectedRecord.ToBranch;
      oNewDetail.LrStatus = oSelectedRecord.LrStatus;
      oNewDetail.LrType = oSelectedRecord.LrType;
      oNewDetail.LrDeliveryType = oSelectedRecord.LrDeliveryType;

      //LrType
      oNewDetail.LrCreateDate = oSelectedRecord.LrCreateDate;
      oNewDetail.IsLrExcludeRemark = true;

      // Push into details list
      oGbThis.oDataEntity.loadingSheetDetail.push(oNewDetail);
    });

    console.log("Final Details:", oGbThis.oDataEntity.loadingSheetDetail);
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

      case 'SelectGdmToBranch':
        oGbThis.oDataEntity.loadingSheetDetail = [];
        oGbThis.oDataEntity.loadingSheetHead.ToBranchBr2Br.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.loadingSheetHead.ToBranchBr2Br.Text = aSelectedRecords[0].Text;
        oGbThis.getLrList();
        sComboTargetId = 'ToBranchBr2Br';
        break;

        case 'SelectGdmVehicle':
          oGbThis.oDataEntity.loadingSheetHead.LsVehicleNo2Vehicle.Code = aSelectedRecords[0].Code;
          oGbThis.oDataEntity.loadingSheetHead.LsVehicleNo2Vehicle.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'LsVehicleNo2Vehicle';
        break;
        case 'selectContactForLs':

          oGbThis.oDataEntity.loadingSheetHead.LsExecutive.Code = aSelectedRecords[0].Code;
          oGbThis.oDataEntity.loadingSheetHead.LsExecutive.Text = aSelectedRecords[0].Text;
           oGbThis.oComboDialogService.autoPopulateComboTexts( oGbThis.oDataEntity.loadingSheetHead,'LsExecutive', 'LsExecutive');
        sComboTargetId = 'LsExecutive';
        break;


  

      case 'selectchallenfordetail':
        aSelectedRecords.forEach(oSelectedRecord => {

          let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
          // oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

          oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewDetailEmptyRecord.RouteDet2LrHead.Code = oSelectedRecord.Code;
          oNewDetailEmptyRecord.RouteDet2LrHead.Text = oSelectedRecord.Text;
          oNewDetailEmptyRecord.FromBranch = oSelectedRecord.ChallenStatus;
          oNewDetailEmptyRecord.ToBranch = oSelectedRecord.TotalAmount;

          oGbThis.oDataEntity.loadingSheetDetail.push(oNewDetailEmptyRecord);
          console.log("Details", oGbThis.oDataEntity.loadingSheetDetail);
        });
        sComboTargetId = 'btnselectchallenfordetail';
        break;
    }
  }
  editIndex: number | null = null;

  onRemoveCreditrecoveryDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.loadingSheetDetail);
      if (this.editIndex === index) {
        this.editIndex = -1;
      } else if (this.editIndex > index) {
        this.editIndex--;
      }
    }
  }
  gdmPrint(sGdmId: string): void {
   // sGdmId = (sGdmId.length < 1) ? oGbThis.oGdmDataEntity.gdmHead.GdmId : sGdmId;
    console.log(sGdmId, 'GDM ID');
    let sGdmPrintUrl: string = oGbThis.oAppVariables['LGT_LS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sGdmPrintUrl = sGdmPrintUrl.replace('{0}', oGbThis.oDataEntity.loadingSheetHead.LsNo).replace('{1}', oSessionData.LoginUser.Code);
    sGdmPrintUrl = sGdmPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    oGbThis.addDebugInfo(sGdmPrintUrl);
    window.open(sGdmPrintUrl);
  }
      addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
    oGbThis.oDataEntity.loadingSheetDetail.forEach((d: any) => {
      d.IsLrExcludeRemark = d.IsLrExcludeRemark ? 1 : 0;
    });
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.loadingSheetHead);

    console.log("Updated creditRecoveryHead:", oGbThis.oDataEntity.loadingSheetHead);
    console.log("Final transInvoiceDetails:", oGbThis.oDataEntity.transInvoiceDetails); // Debugging log
    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    else if (confirm('Are you sure you want to Save Entry?')) {
      console.log("Post Data", oDataInPackets);
      oGbThis.oRestApiService.getPostApiResponse('LGT_LOADINGSHEET', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          ManageMsgPanel.showScreenMessage('error', statusMessage, oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          // alert(statusMessage);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry('-1');
              }
              else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry(updatedrowid);
              }
            });
        }
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgModeAD = sMsgType;
      oGbThis.sUxMsgAD = sMsg;

    } else {
      oGbThis.sUxMsgMode = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }
  }
};
