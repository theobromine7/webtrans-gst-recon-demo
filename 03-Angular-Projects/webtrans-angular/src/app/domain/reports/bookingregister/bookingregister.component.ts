import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { GridReportParameters, GridReportApiContext } from 'src/app/framework/core/core-models';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef, ICellRendererParams } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { BaseBranch, SiteBranch, ColumnDrilldownSpec } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'booking_register';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};
interface DeliveryType {
  Code: string;
  Text: string;
}

interface GcType {
  Code: string;
  Text: string;
}

interface Customer {
  Code: string;
  Text: string;
}
@Component({
  selector: 'app-bookingregister',
  templateUrl: './bookingregister.component.html',
  styleUrls: ['./bookingregister.component.css']
})

export class BookingregisterComponent implements OnInit {
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oWaitDialogService: WaitDialogService
  ) { }

  @ViewChildren('iconFromCntrBranches,iconToCntrBranches,iconSalesExecutive,iconFromSiteBranches,iconToSiteBranches,iconConsignor,iconConsignee,iconBillingParty,iconGcType,iconDeliveryType', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  sDebugInfo: string = "";
  nTestCounter: number = 1;

  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  sFromDate: String = '';
  sToDate: String = '';

  aSelectedPayTypes: String[] = [];
  aGbAllControllingBranches: BaseBranch[] = [];
  aGbAllSiteBranches: SiteBranch[] = [];

  aSelectedFromControllingBranches: BaseBranch[] = [];
  aSelectedFromSiteBranches: SiteBranch[] = [];

  aSelectedToControllingBranches: BaseBranch[] = [];
  aSelectedToSiteBranches: SiteBranch[] = [];
  aSelectedDeliveryTypes: DeliveryType[] = [];
  aSelectedSalesExecutive: Customer[] = [];
  aSelectedGcTypes: GcType[] = [];
  aSelectedBillingParty: Customer[] = [];
  aSelectedConsignor: Customer[] = [];
  aSelectedConsignee: Customer[] = [];
  lIsSelectAllFromCntrBranches: boolean = false;
  lIsSelectAllFromSiteBranches: boolean = false;

  lIsSelectAllToCntrBranches: boolean = false;
  lIsSelectAllToSiteBranches: boolean = false;

  lUseAllData: boolean = false;
  lUseAllDataDisabled: boolean = true;

  // agGrid related model data
  oDefaultColDef: ColDef = {};
  aColumnDefs: ColDef[] = [];
  aReportDataResult: any[] = [];
  // agGrid related model data  

  /* Report configuration as retrived from database */
  oReportConfigMetaData: any = {};

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();


    const today = new Date();
    const fromDate = new Date();
    fromDate.setDate(today.getDate() - 7);

    oGbThis.sToDate = today.toISOString().split('T')[0];
    oGbThis.sFromDate = fromDate.toISOString().split('T')[0];
    oGbThis.getBookingRegisterPageData();

  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log("setup done for '#{0}' no of combo controls".replace('{0}', oGbThis.aComboDlgControls.length.toString()));
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
  }

  getBookingRegisterPageData(): void {
    let sContext = 'getGridReportPageData',
      oDataInPackets: any = {
        "ReportName": sGbReportName,
        "AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES",
        "AppListRefNames": "LR_PAYMENT_TYPES"
      };

    oGbThis.sApiCallContext = sContext;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);

      oGbThis.lUseAllDataDisabled =
        UtilityService.isUserInAccessClasses(oGbThis.oLogisticSessionData,
          oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']) ? false : true;
      oGbThis.aGbAllControllingBranches = JSON.parse(oApiResponse.DataOutPackets["AllControllingBranches"]);
      oGbThis.aGbAllSiteBranches = JSON.parse(oApiResponse.DataOutPackets["AllSiteBranches"]);

      oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
      ManageStandard.setup();
      oGbThis.onClickRunReport(1);
      console.log('getBookingRegisterPageData() 01 Page load data keys = [' + Object.keys(oApiResponse.DataOutPackets) +
        '] Controlling / site branches = [' + oGbThis.aGbAllControllingBranches.length + ' / ' + oGbThis.aGbAllSiteBranches.length + ']' +
        ' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');
    });

  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData, sWhichBranchType: string = '';

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectSiteBranchesForControllingBranches': case 'SelectSiteBranchesForControllingBranches1':
        sWhichBranchType = (oSearchDataSpec.ConfigId.indexOf('1') < 0) ? 'FROM' : 'TO';
        console.log('comboDialogFilterCallBack() 01' + ',' + oSearchDataSpec.ConfigId + ',' + sWhichBranchType);

        oSearchDataSpec.CustomSearchParms['sReturnAllSiteBranches'] = '0';
        oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oSessionData.LoginUser.Code;
        oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds'] = ManageStandard.getSelectedControllingBranches(sWhichBranchType);
        oSearchDataSpec.CustomSearchParms['sFilterUserAssignedBranches'] = (sWhichBranchType === 'FROM') ? '1' : '0';
        oSearchDataSpec.CustomSearchParms['sUserAssignedBranchesModelStatus'] = '0';
        break;

      default:
    }
    //console.log('comboDialogFilterCallBack() ' + oSearchDataSpec.ConfigId + ',' + oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds']);	 
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false;

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;

      case 'SelectControllingBranches': case 'SelectControllingBranches1':
        if (sSearchDataConfigId.indexOf('1') < 0) {
          oGbThis.aSelectedFromControllingBranches = aSelectedRecords;
          oGbThis.lIsSelectAllFromCntrBranches = false;
          ManageStandard.resetSiteBranchDataState('FROM');
        } else {
          oGbThis.aSelectedToControllingBranches = aSelectedRecords;
          oGbThis.lIsSelectAllToCntrBranches = false;
          ManageStandard.resetSiteBranchDataState('TO');
        }
        break;

      case 'SelectSiteBranchesForControllingBranches': case 'SelectSiteBranchesForControllingBranches1':
        if (sSearchDataConfigId.indexOf('1') < 0) {
          oGbThis.aSelectedFromSiteBranches = aSelectedRecords;
          oGbThis.lIsSelectAllFromSiteBranches = false;
        } else {
          oGbThis.aSelectedToSiteBranches = aSelectedRecords;
          oGbThis.lIsSelectAllToSiteBranches = false;
        }
        break;
      case 'SelectSalesExecutiveForReports':
        oGbThis.aSelectedSalesExecutive = aSelectedRecords;
        break;
      case 'SelectDeliveryTypeForReports':
        oGbThis.aSelectedDeliveryTypes = aSelectedRecords;
        break;
      case 'SelectGcTypeForReports':
        oGbThis.aSelectedGcTypes = aSelectedRecords;
        break;
      case 'SelectBillingPartyForReports':
        oGbThis.aSelectedBillingParty = aSelectedRecords;
        break;
      case 'SelectConsignorForReports':
        oGbThis.aSelectedConsignor = aSelectedRecords;
        break;

      case 'SelectConsigneeForReports':
        oGbThis.aSelectedConsignee = aSelectedRecords;
        break;
    }
    console.log('comboDialogCloseCallBack() ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
  }

  onChangeSelectAllBranchesCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;

    if (sTargetId === 'SelectAllFromCntrBranches') {
      if (oGbThis.lIsSelectAllFromCntrBranches) {
        oGbThis.aSelectedFromControllingBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllControllingBranches));
      } else {
        oGbThis.aSelectedFromControllingBranches = [];
      }
      ManageStandard.resetSiteBranchDataState('FROM');
    } else if (sTargetId === 'SelectAllFromSiteBranches') {
      if (oGbThis.lIsSelectAllFromSiteBranches) {
        oGbThis.aSelectedFromSiteBranches = GlobalDomainUtilityService.getSiteBranchesForSelectedControllingBranches(oGbThis.aSelectedFromControllingBranches, oGbThis.aGbAllSiteBranches, true);
      } else {
        oGbThis.aSelectedFromSiteBranches = [];
      }
    } else if (sTargetId === 'SelectAllToCntrBranches') {
      if (oGbThis.lIsSelectAllToCntrBranches) {
        oGbThis.aSelectedToControllingBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllControllingBranches));
      } else {
        oGbThis.aSelectedToControllingBranches = [];
      }
      ManageStandard.resetSiteBranchDataState('TO');
    } else if (sTargetId === 'SelectAllToSiteBranches') {
      if (oGbThis.lIsSelectAllToSiteBranches) {
        oGbThis.aSelectedToSiteBranches = GlobalDomainUtilityService.getSiteBranchesForSelectedControllingBranches(oGbThis.aSelectedToControllingBranches, oGbThis.aGbAllSiteBranches, false);
      } else {
        oGbThis.aSelectedToSiteBranches = [];
      }
    }
  }

  removeClickedBranch(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedBranch(sBranchRowId, sWhichBranchList);
  }

  onClickRunReport(nRunContext: number): void {
    let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
    //alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);

    if (nRunContext === 1) {
      ManageStandard.getReportResultDataList();
    } else {
      ManageStandard.handleCsvExport();
    }
  }
}

ManageStandard = {
  configureBookingColumns: function (): void {
    const aColumns: ColDef[] = oGbThis.aColumnDefs;
    const sNormalizeHeader = (sHeader: string): string => sHeader.toLowerCase().replace(/[^a-z0-9]/g, '');

    const aRequestedColumns: { column: ColDef; sourceFields: string[] }[] = [

       { column: { headerName: 'MR No', field: 'mr_no' }, sourceFields: ['mr_no', 'mrno', 'MRNo', 'mr_number', 'MRNumber'] },
      { column: { headerName: 'To City', field: 'to_city' }, sourceFields: ['to_city', 'to_city_name', 'delivery_city'] },
      { column: { headerName: 'Vehicle No.', field: 'vehicle_no' }, sourceFields: ['vehicle_no', 'vehicle_number', 'veh_no'] },
      { column: { headerName: 'Vehicle Type', field: 'vehicle_type' }, sourceFields: ['vehicle_type', 'type_vehicle'] },
      { column: { headerName: 'Vehicle Owner', field: 'vehicle_owner' }, sourceFields: ['vehicle_owner', 'vehicle_owner_name', 'owner_name'] }
    ];

    aRequestedColumns.forEach((oRequested: { column: ColDef; sourceFields: string[] }) => {
      const sHeader = sNormalizeHeader(String(oRequested.column.headerName || ''));
      const oExistingColumn = aColumns.find((oColumn: ColDef) =>
        sNormalizeHeader(String(oColumn.headerName || '')) === sHeader ||
        oRequested.sourceFields.indexOf(String(oColumn.field || '')) >= 0
      );

      if (oExistingColumn) {
        oExistingColumn.headerName = oRequested.column.headerName;
      } else {
        aColumns.push(oRequested.column);
      }
    });

    const moveColumnAfter = (sTargetHeader: string, sTargetField: string, sAnchorHeader: string, sAnchorField: string): void => {
      const nTargetIndex = aColumns.findIndex((oColumn: ColDef) =>
        sNormalizeHeader(String(oColumn.headerName || '')) === sTargetHeader ||
        oColumn.field === sTargetField
      );
      if (nTargetIndex < 0) { return; }

      const oTargetColumn = aColumns.splice(nTargetIndex, 1)[0];
      const nAnchorIndex = aColumns.findIndex((oColumn: ColDef) =>
        sNormalizeHeader(String(oColumn.headerName || '')) === sAnchorHeader ||
        oColumn.field === sAnchorField
      );
      if (nAnchorIndex >= 0) {
        aColumns.splice(nAnchorIndex + 1, 0, oTargetColumn);
      } else {
        aColumns.push(oTargetColumn);
      }
    };

    moveColumnAfter('tocity', 'to_city', 'tobranch', 'to_branch_name');
    moveColumnAfter('recdate', 'rec_date', 'mrno', 'mr_no');
  },
  setup: function (): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;

    aPayTypeDropdownList.forEach(function (oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete, 1);
    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;

    oGbThis.oDefaultColDef = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,
      minWidth: 150,
      flex: 1
    };

    /* 
      Pradeep 05-02-2026 All developers need to note.  Below variables go to global click event method by reference 
       i.e. pointer in memory, all variables are in angular page / memory scope, but when click event runs global code 
      get executed and it access variables values in page memory 
    */
    sGbLegacySessionId = oGbThis.oLogisticSessionData.LegacySessionId;
    GlobalDomainUtilityService.processAgGridColumnDefinations(
      oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations,
      sGbLegacySessionId, oGbThis.oRouter
    );

    oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
    ManageStandard.configureBookingColumns();
  },
  resetSiteBranchDataState(sWhichControllingDataChanged: string) {
    if (sWhichControllingDataChanged === 'FROM') {
      oGbThis.aSelectedFromSiteBranches = [];
      oGbThis.lIsSelectAllFromSiteBranches = false;
    } else {
      oGbThis.aSelectedToSiteBranches = [];
      oGbThis.lIsSelectAllToSiteBranches = false;
    }
  },
  removeClickedBranch: function (sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;

    console.log('removeClickedBranch() 00 ' + sBranchRowId + ',' + nWhichIndexToRemove)

    if (sWhichBranchList === 'FromCntr') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromControllingBranches);
      oGbThis.aSelectedFromControllingBranches.splice(nWhichIndexToRemove, 1);
      ManageStandard.resetSiteBranchDataState('FROM');

      console.log('removeClickedBranch() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

    } else if (sWhichBranchList === 'ToCntr') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToControllingBranches);
      oGbThis.aSelectedToControllingBranches.splice(nWhichIndexToRemove, 1);
      ManageStandard.resetSiteBranchDataState('TO');

      console.log('removeClickedBranch() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

    } else if (sWhichBranchList === 'FromSite') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
      oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 03 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

    } else if (sWhichBranchList === 'ToSite') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToSiteBranches);
      oGbThis.aSelectedToSiteBranches.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 04 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)
    }
    else if (sWhichBranchList === 'SalesExecutive') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedSalesExecutive);
      oGbThis.aSelectedSalesExecutive.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 04 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)
    }
    else if (sWhichBranchList === 'GcType') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedGcTypes);
      oGbThis.aSelectedGcTypes.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 04 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)
    }
    else if (sWhichBranchList === 'Consignee') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedConsignee);
      oGbThis.aSelectedConsignee.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 04 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)
    }
    else if (sWhichBranchList === 'Consignor') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedConsignor);
      oGbThis.aSelectedConsignor.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 04 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)
    }
    else if (sWhichBranchList === 'DeliveryType') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedDeliveryTypes);
      oGbThis.aSelectedDeliveryTypes.splice(nWhichIndexToRemove, 1);

      console.log('removeClickedBranch() 04 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)
    }
  },
  getIndexOfBranchRowId: function (sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove: number = -1;
    aBranchList.forEach(function (oBranchData: any, nIndex: number) {
      if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
    });
    return nWhichIndexToRemove;
  },
  getReportResultDataList(): void {
    let nStatusCode: number = 0,
      sStatusMsg: string = '', aLocalResult: any[] = [], nResultSize: number = 0;
    let sContext: string = 'getGridReportWrapperResult',
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
        ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"GcNo",		  
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };

    console.log(new Date() + ' Debug 01 Dispatching Wrapper API call with  ' + oDataInPackets.ReportApiContext);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      nStatusCode = oApiResponse.Result;

      if (nStatusCode < 0) {
        console.log(new Date() +
          "Debug 02 Report data fetch API got exception API Status = '{0}' Exception '{1}'"
            .replace('{0}', nStatusCode.toString()).replace('{1}', sStatusMsg));

        sStatusMsg = "Error occured during run report {0} ".replace('{0}', oApiResponse.ErrorMsg);
        oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', sStatusMsg, ['ok']);
      } else {
        aLocalResult = oApiResponse.oDataOutPackets.Result1 || [];
        console.log(new Date() + "Debug 03 Got report #data records '{0}' assigning to AG Grid data list".replace('{0}', aLocalResult.length.toString()));
        oGbThis.aReportDataResult = aLocalResult.map((oRow: any) => ({
          ...oRow,
          to_city: oRow.to_city ?? oRow.to_city_name ?? oRow.delivery_city ?? '',
          vehicle_no: oRow.vehicle_no ?? oRow.vehicle_number ?? oRow.veh_no ?? '',
          vehicle_type: oRow.vehicle_type ?? oRow.type_vehicle ?? '',
          vehicle_owner: oRow.vehicle_owner ?? oRow.vehicle_owner_name ?? oRow.owner_name ?? ''
        }));
        nResultSize = aLocalResult.length;

        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);

        console.log(new Date() + "Debug 04 data is assigned to AG grid control");
      }
    });
  },
  handleCsvExport(): void {   
    let sContext: string = 'getGridReportWrapperResult', nColumnLen: number = oGbThis.aColumnDefs.length,
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
        ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
        ReportDisplayColumns: JSON.stringify(UtilityService.cleanKeysFromDictionaryArray(oGbThis.aColumnDefs, 'columnDrilldownSpec')),
        ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"GcNo",
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };    

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) { 
      let nResult: number = oApiResponse.Result, sDownloadUrl: string = '', sErrMsg: string = "";

      if (nResult > 0) {
        sDownloadUrl = oApiResponse.DataOutPackets["RetValue"].split(',')[1];
        console.log(sDownloadUrl);
        window.location.assign(sDownloadUrl);
      } else {
        sErrMsg = "Error occured during export CSV {0} ".replace('{0}', oApiResponse.ErrorMsg);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'CSV Export Status', sErrMsg, ['ok']);
      }
    });   
  },
  getSelectedControllingBranches: function (sWhichBranchType: string): string {
    let sRetValue: string = '', aSelectedBranches: string[] = [];

    if (sWhichBranchType === 'FROM') {
      oGbThis.aSelectedFromControllingBranches.forEach(function (oBranchData: any, nIndex: number) {
        aSelectedBranches.push(oBranchData.Code);
      });
    } else {
      oGbThis.aSelectedToControllingBranches.forEach(function (oBranchData: any, nIndex: number) {
        aSelectedBranches.push(oBranchData.Code);
      });
    }
    sRetValue = aSelectedBranches.join();
    console.log(sWhichBranchType + ' , ' + sRetValue);
    return sRetValue;
  },
  getReportSqlParameters: function (): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
      aSelectedConsignor: string[] = [], aSelectedConsignee: string[] = [],
      aSelectedGcType: string[] = [], aSelectedDeliveryType: string[] = [], aSelectedSalesExecutive: string[] = [],
      oInputParms: any = {
        sFromDate: oGbThis.sFromDate,
        sToDate: oGbThis.sToDate,
        sPayType: oGbThis.aSelectedPayTypes.join(),
        sFromBranches: '',
        sToBranches: '',
        sConsignor: '',
        sConsignee: '',
        sDeliveryType: '',
        sGcType: '',
        sSalesExecutive: ''
      };

    oGbThis.aSelectedFromSiteBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedFromBranches.push(oBranchData.Code);
    });

    oGbThis.aSelectedToSiteBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedToBranches.push(oBranchData.Code);
    });
    oGbThis.aSelectedConsignor.forEach(function (oData: any, nIndex: number) {
      aSelectedConsignor.push(oData.Code);
    });
    oGbThis.aSelectedConsignee.forEach(function (oData: any, nIndex: number) {
      aSelectedConsignee.push(oData.Code);
    });
    oGbThis.aSelectedGcTypes.forEach(function (oData: any, nIndex: number) {
      aSelectedGcType.push(oData.Code);
    });
    oGbThis.aSelectedDeliveryTypes.forEach(function (oData: any, nIndex: number) {
      aSelectedDeliveryType.push(oData.Code);
    });

    oGbThis.aSelectedSalesExecutive.forEach(function (oData: any, nIndex: number) {
      aSelectedSalesExecutive.push(oData.Code);
    });
    oInputParms.sFromBranches = aSelectedFromBranches.join();	// '100001077,100001756,268436227'
    oInputParms.sToBranches = aSelectedToBranches.join();		// '368437135,100001077,268436502';
    oInputParms.sConsignor = aSelectedConsignor.join();
    oInputParms.sConsignee = aSelectedConsignee.join();
    oInputParms.sDeliveryType = aSelectedDeliveryType.join();
    oInputParms.sGcType = aSelectedGcType.join();
    oInputParms.sSalesExecutive = aSelectedSalesExecutive.join();
    return oInputParms;
  }
}