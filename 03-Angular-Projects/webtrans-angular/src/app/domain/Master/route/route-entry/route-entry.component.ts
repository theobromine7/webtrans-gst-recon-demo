import { ChangeDetectorRef, Component, ElementRef, HostListener, NgZone, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
//import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
//import { UtilityService } from 'src/app/framework/core/utility.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { ColDef } from 'ag-grid-community';


let sGbComponentId = 'LGT_ROUTE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let oGbGdmEnableDisableDataMatrix: any = {};

let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};


const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-route-entry',
  templateUrl: './route-entry.component.html',
  styleUrls: ['./route-entry.component.css']
})
export class RouteEntryComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
    , private cdr: ChangeDetectorRef, private zone: NgZone
  ) { }

  @ViewChildren('ToBranch,FromBranch,ChargeHead,VisitingBranchToSite', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();

    this.onAddRouteDetail(event);

  }

  aReportingBranches: ObjectReference[] = [];


  lIsGcAddingWithScanner: boolean = false;
  sScannedGcNo: string = '';


  DetailEmptyRecord: any = {}; // Updated to be typed
  // ChargeDetailEmptyRecord: RouteCharge; // Updated to be typed
  ChargeDetailEmptyRecord: any = {};
  sDetailEmpty: string;
  sChargeDetailEmpty: string;

  sFilterGcBy: string = "";
  sSearchGcInGdmTable: string = "";
  oGdmDataEntity: any = {};
  oGdmDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oRouteDetail: any = {};
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';

  lIsGdmTypeDisabled: boolean = false;
  oDataEntity: any = {};

  nEditingChargeIndex: number = -1;
  isChargeEditMode: boolean = false;
  isDetailEditMode: boolean = false;
  editingChargeIndex: number = -1;
  editingDetailIndex: number = -1;


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId']

      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getRouteEntryPageData();
    });

  }

  // getSortedRouteDetails(): any[] {
  //   if (!this.oDataEntity?.routeDetail) {
  //     return [];
  //   }

  //   return this.oDataEntity.routeDetail
  //     .filter((d: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d))
  //     .sort((a: any, b: any) => a.SequenceId - b.SequenceId); 
  // }




  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.routeMaster.FromBranch = oEmptyFk;
        sFieldName = 'FromBranch';
        break;

      case 'SelectToBranchForRoute':
        oGbThis.oDataEntity.routeMaster.ToBranch = oEmptyFk;
        sFieldName = 'ToBranch';
        break;
      case 'SelectVisitingBranchToSite':
        oGbThis.DetailEmptyRecord.VisitingBranchToSite = oEmptyFk;
        sFieldName = 'VisitingBranchToSite';
        break;
      case 'SelectChargesForRouteMaster':
        oGbThis.ChargeDetailEmptyRecord.RouteChargToChargHead = oEmptyFk;
        sFieldName = 'ChargeHead';
        break;


      default:
    }


    return oPageFkFieldsKeys;
  }

  onEditRouteCharges(RowId: number): void {
    // Find the index and the record
    const index = oGbThis.oDataEntity.routeCharges.findIndex((r: any) => r.RowId === RowId);
    const record = oGbThis.oDataEntity.routeCharges[index];

    if (index === -1 || !record) return;

    // Clear combo UI visually
    $("input[name='ChargeHead_input']").val('');

    // Clone the record into our "entry" object
    oGbThis.ChargeDetailEmptyRecord = JSON.parse(JSON.stringify(record));

    // Set UI State
    oGbThis.isChargeEditMode = true;
    oGbThis.editingChargeIndex = index; // Store the index for the update method

    // Populate the combo text
    setTimeout(() => {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.ChargeDetailEmptyRecord,
        'RouteChargToChargHead',
        'ChargeHead'
      );
    }, 0);

    document.getElementById('ChargeHead')?.scrollIntoView({ behavior: 'smooth' });
  }

  onUpdateRouteDetails(): void {
    if (this.editingDetailIndex === -1) return;

    const record = this.DetailEmptyRecord;

    if (!this.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(record)) {
      record.DataState.DBAction = 2; // UPDATE
    }

    this.oDataEntity.routeDetail[this.editingDetailIndex] = { ...record };

    this.onCancelRouteDetailEdit();
  }

  onCancelRouteDetailEdit(): void {
    this.isDetailEditMode = false;
    this.editingDetailIndex = -1;

    this.DetailEmptyRecord = JSON.parse(this.sDetailEmpty);
    this.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

    $("input[name='VisitingBranchToSite_input']").val('');
    $("input[name='VisitingBranchToSite_input']")
      .parent()
      .find(".k-clear-value")
      .addClass('k-hidden');
  }



  onUpdateRouteCharges(): void {
    const record = this.ChargeDetailEmptyRecord;

    if (this.editingChargeIndex > -1) {
      // Ensure the record is marked for Update if it's not a brand new record
      if (!this.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(record)) {
        // This tells the server to UPDATE the existing row instead of deleting/ignoring
        record.DataState.DBAction = 2;
      }

      this.oDataEntity.routeCharges[this.editingChargeIndex] = { ...record };
      this.isChargeEditMode = false;
      this.onCancelRouteChargeEdit();
    }
  }

  GetDistanceBetweenBranch(): void {

    const fromBranchId = oGbThis.oDataEntity.routeMaster?.FromBranch?.Code;
    const toBranchId = oGbThis.DetailEmptyRecord?.VisitingBranchToSite?.Code;

    if (!fromBranchId || fromBranchId === "-1") return;
    if (!toBranchId || toBranchId === "-1") return;

    let sContext = 'executesp';

    let oInputParms: any = {
      nFromBranchID: fromBranchId,
      nToBranchID: toBranchId
    };

    let oDataInPackets: any = {
      ProcedureName: "lgt_sp_GetBranchDistance",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "False"
    };

    console.log("Distance SP Call:", oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {

        const result = oApiResponse?.oDataOutPackets?.Result1 || [];

        console.log("Distance Result:", result);

        if (!result.length) return;


        oGbThis.DetailEmptyRecord.Distance = result[0].DistanceValue;

      }
    );
  }

  onCancelRouteChargeEdit(): void {
    // 1. Reset the editing state to hide Update/Cancel and show Add
    this.isChargeEditMode = false;
    this.editingChargeIndex = -1;

    // 2. Reset the entry object to its empty state
    if (this.sChargeDetailEmpty) {
      this.ChargeDetailEmptyRecord = JSON.parse(this.sChargeDetailEmpty);
      // Assign a new random ID for the next "Add" operation
      this.ChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    }

    // 3. Clear the UI combo display manually
    $("input[name='ChargeHead_input']").val('');
    $("input[name='ChargeHead_input']")
      .parent()
      .find(".k-clear-value")
      .addClass('k-hidden');

    // Optional: Clear any existing screen messages
    this.sUxMsg = '';
    this.sUxMsgMode = '';
  }


  //  FIX APPLIED HERE in onAddRouteCharges
  onAddRouteCharges(oEvent: any): void {
    const record = oGbThis.ChargeDetailEmptyRecord;
    let msg = "";

    if (!record.RouteChargToChargHead || record.RouteChargToChargHead.Code === "-1") {
      msg = "Please select Charge Head before adding route charges.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);
      return;
    }
    if (!record.Amount1 || record.Amount1 === null || record.Amount1 === "" || record.Amount1 === 0) {
      msg = "Please enter Amount 1 before adding route charges.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);
      return;
    }

    if (!record.Amount2 || record.Amount2 === null || record.Amount2 === "" || record.Amount2 === 0) {
      msg = "Please enter Amount 2 before adding route charges.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);
      return;
    }

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.routeMaster)) {
      msg = "Please enter data to create new entry";
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);


    }
    else {
      msg = "Selected record is open, data can be modified and saved";
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);

    }
    oGbThis.oDataEntity.routeCharges.push(record);

    // --- FIX STARTS HERE ---
    // Reset the input record using the original empty JSON string
    oGbThis.ChargeDetailEmptyRecord = JSON.parse(oGbThis.sChargeDetailEmpty);
    oGbThis.ChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    // --- FIX ENDS HERE ---


    // This is used to clear combo when we add in detail

    $("input[name='ChargeHead_input']").val(''); // Assuming ChargeHead_input is the combo input name
    $("input[name='ChargeHead_input']").parent().find(".k-clear-value").addClass('k-hidden');
    //$("input[name='VisitingBranchToSite_input']").focus(); // This seems wrong for charges, I'll keep the focus on the actual ChargeHead input.

  }
  onAddRouteDetail(oEvent: any): void {
    const record = oGbThis.DetailEmptyRecord;
    let msg = "";

    if (!record.VisitingBranchToSite || record.VisitingBranchToSite.Code === "-1") {
      msg = "Please select Branch before adding route detail.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);

      return;
    }
    if (!record.SequenceId || record.SequenceId === "-1") {
      msg = "Please select Sequence ID before adding route detail.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);

      return;
    }
    let routeDetailsRecords = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
      oGbThis.oDataEntity.routeDetail
    );



    if (!record.Distance || record.Distance === null || record.Distance === "" || record.Distance === 0) {
      msg = "Please enter Distance before adding route detail.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);

      return;
    }


    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.routeMaster)) {
      msg = "Please enter data to create new entry";
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);


    }
    else {
      msg = "Selected record is open, data can be modified and saved";
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);

    }

    const isDuplicateBranch = routeDetailsRecords.some(
      (r: any) =>
        r.VisitingBranchToSite?.Code === record.VisitingBranchToSite.Code
    );

    if (isDuplicateBranch) {
      msg = `Branch "${record.VisitingBranchToSite.Text}" is already exists in Route Details.`;
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);
      return;
    }

    let isDuplicate = routeDetailsRecords.some(
      (r: any) => r.SequenceId === record.SequenceId
    );

    if (isDuplicate) {
      msg = "Sequence ID already exists in route detail.";
      ManageMsgPanel.showScreenMessage('error', msg, oGbThis);
      return;
    }


    oGbThis.oDataEntity.routeDetail.push(record);

    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();


    // This is used to clear combo when we add in detail

    $("input[name='VisitingBranchToSite_input']").val('');
    $("input[name='VisitingBranchToSite_input']").parent().find(".k-clear-value").addClass('k-hidden');
    //$("input[name='VisitingBranchToSite_input']").focus(); 

  }


  onRemoveRouteDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.routeDetail)


  }
  onRemoveRouteCharges(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.routeCharges)


  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "RouteEntry";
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
  onClickGoToRouteList(oEvent: any) {
    let sRoutePath: string = "RouteList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }
  onClickBackToGdmViewList(oEvent: any) {
    let sRoutePath: string = "GdmViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  onEditRouteDetail(RowId: number): void {
    const index = oGbThis.oDataEntity.routeDetail.findIndex(
      (r: any) => r.RowId === RowId
    );

    if (index === -1) return;

    // Clone record
    oGbThis.DetailEmptyRecord = JSON.parse(
      JSON.stringify(oGbThis.oDataEntity.routeDetail[index])
    );

    //  TURN ON EDIT MODE
    oGbThis.isDetailEditMode = true;
    oGbThis.editingDetailIndex = index;

    setTimeout(() => {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.DetailEmptyRecord,
        'VisitingBranchToSite',
        'VisitingBranchToSite'
      );
    }, 0);
    document.getElementById('VisitingBranchToSite')?.scrollIntoView({ behavior: 'smooth' });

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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.routeMaster)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromBranchForRoute':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToBranchForRoute':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectVisitingBranchToSite':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.routeMaster.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.routeMaster.FromBranch.Text = aSelectedRecords[0].Text;

        if (oGbThis.DetailEmptyRecord?.VisitingBranchToSite?.Code !== "-1") {
          oGbThis.GetDistanceBetweenBranch();
        }

        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForRoute':
        oGbThis.oDataEntity.routeMaster.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.routeMaster.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectVisitingBranchToSite':
        oGbThis.DetailEmptyRecord.VisitingBranchToSite.Code = aSelectedRecords[0].Code;
        oGbThis.DetailEmptyRecord.VisitingBranchToSite.Text = aSelectedRecords[0].Text;

        oGbThis.GetDistanceBetweenBranch();

        sComboTargetId = 'VisitingBranchToSite';
        break;

      case 'SelectChargesForRouteMaster':
        oGbThis.ChargeDetailEmptyRecord.RouteChargToChargHead.Code = aSelectedRecords[0].Code;
        oGbThis.ChargeDetailEmptyRecord.RouteChargToChargHead.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ChargeHead';
        break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  onFormChangeEvent(oEvent: any) {
  }
  // onClickGoToRouteList(oEvent: any, sEntityRowId:any) {
  //   let sRoutePath: string = "routeList";   

  //   oGbThis.oRouter.navigate([sRoutePath], { queryParams:
  //     { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
  //     queryParamsHandling :null}
  //   );
  // }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getRouteEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "CURRENCY",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_ROUTE', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oGbThis.oDataEntity", oGbThis.oDataEntity);

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.sChargeDetailEmpty = oApiResponse.DataOutPackets["ChargesEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      oGbThis.ChargeDetailEmptyRecord = JSON.parse(oGbThis.sChargeDetailEmpty);
      console.log("oGbThis.ChargeDetailEmptyRecord", oGbThis.ChargeDetailEmptyRecord);

      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.ChargeDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.mainGroup)) {
      //   ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      // }
      // else {
      //   ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      // }
    });
  }
  isSubmitting: boolean = false;

  onSubmitRouteForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    const sUserEntryRouteEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryRouteEntityGraph };
    const sContext = 'saveEntityGraph';

    const lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.routeMaster
      );


    const validationResult = oGbThis.Managepresavevalidation();

    if (validationResult) {
      if (validationResult.type === 'required') {
        ManageMsgPanel.showScreenMessage(
          'error',
          `Please select ${validationResult.message}.`,
          oGbThis
        );
      } else {
        ManageMsgPanel.showScreenMessage(
          'error',
          validationResult.message,
          oGbThis
        );
      }
      this.isSubmitting = false;
      return;
    }
    if (!confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = false;
      return;
    }

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_ROUTE',
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        this.isSubmitting = false;

        /* ===========================
         HANDLE API ERROR FIRST
           =========================== */
        if (oApiResponse.Result < 0 || oApiResponse.ErrorMsg) {
          const errorMsg =
            oApiResponse.ErrorMsg ||
            oApiResponse.DataOutPackets?.StatusMsg ||
            'Something went wrong while saving';

          ManageMsgPanel.showScreenMessage('error', errorMsg, oGbThis);
          return; // STOP further execution
        }

        /* ===========================
        SUCCESS FLOW ONLY
           =========================== */
        const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
        const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
          .afterClosed()
          .subscribe(() => {

            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets['DataEntity']
            );

            if (sGbEntityRowId === '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
            }

            ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
          });
      }
    );
  }



  validateSequence(value: number, fieldName: string): string | null {
    if (value === null || value === undefined) {
      return null; // handled by required validation
    }

    if (value < 0) {
      return `${fieldName} cannot be a negative number.`;
    }

    return null;
  }




  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }

    const allowedRegex = /^[a-zA-Z0-9 _&%]+$/;

    if (!allowedRegex.test(value)) {
      const invalidCharMatch = value.match(/[^a-zA-Z0-9 _&%]/);
      if (invalidCharMatch) {
        return `${fieldName} contains invalid character "${invalidCharMatch[0]}". Only ( _ & % ) this characters are allowed.`;
      }
    }

    return null;
  }


  Managepresavevalidation(): { type: 'required' | 'invalid', message: string } | null {

    const routeMaster = oGbThis.oDataEntity?.routeMaster;
    const routeDetail = oGbThis.oDataEntity?.routeDetail;
    const routeCharges = oGbThis.oDataEntity?.routeCharges;

    /* 
       REQUIRED VALIDATIONS
 */

    if (!routeMaster?.RouteName || routeMaster.RouteName.trim() === '') {
      return { type: 'required', message: 'Route Name' };
    }

    if (!routeMaster?.FromBranch?.Text || routeMaster.FromBranch.Code === '-1') {
      return { type: 'required', message: 'From Branch' };
    }

    if (!routeMaster?.ToBranch?.Text || routeMaster.ToBranch.Code === '-1') {
      return { type: 'required', message: 'To Branch' };
    }

    if (routeMaster.TotalDistance === null || routeMaster.TotalDistance === undefined || routeMaster.TotalDistance === '') {
      return { type: 'required', message: 'Distance' };
    }

    if (routeMaster.TatDays === null || routeMaster.TatDays === undefined || routeMaster.TatDays === '') {
      return { type: 'required', message: 'Tat Days' };
    }


    /* 
       ROUTE DETAILS
    */

    if (!routeDetail || routeDetail.length === 0) {
      return { type: 'required', message: 'Route Details' };
    } else {
      const validDetails = routeDetail.filter(
        (d: any) => d.DataState && d.DataState.DBAction !== 3
      );

      if (validDetails.length === 0) {
        return { type: 'required', message: 'Route Details' };
      }
    }

    /*
       ROUTE CHARGES
   */

    // if (!routeCharges || routeCharges.length === 0) {
    //   return { type: 'required', message: 'Route Charges' };
    // } else {
    //   const validCharges = routeCharges.filter(
    //     (d: any) => d.DataState && d.DataState.DBAction !== 3
    //   );

    //   if (validCharges.length === 0) {
    //     return { type: 'required', message: 'Route Charges' };
    //   }
    // }

    /*
       INVALID VALUE VALIDATIONS
      */

    //  Negative sequence not allowed
    if (routeMaster.SequenceNo < 0) {
      return { type: 'invalid', message: 'Sequence No cannot be a negative number.' };
    }

    //  Special characters in Route Name
    const routeNameCharError = this.validateSpecialCharacters(
      routeMaster.RouteName,
      'Route Name'
    );

    if (routeNameCharError) {
      return { type: 'invalid', message: routeNameCharError };
    }

    return null;
  }

  blockNegative(event: KeyboardEvent): void {
    if (event.key === '-' || event.key === 'Minus') {
      event.preventDefault();
    }
  }


  onSubmit() {
    const success = true;

    if (success) {
      this.oRouter.navigate(['routeList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.routeMaster?.RowId || '-1',

        },
        queryParamsHandling: 'merge',
      });
    } else {
      this.oRouter.navigate(['routeList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.routeMaster?.RowId || '-1',
          message: 'Route Not Added!',
        },
        queryParamsHandling: 'merge',
      });
    }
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