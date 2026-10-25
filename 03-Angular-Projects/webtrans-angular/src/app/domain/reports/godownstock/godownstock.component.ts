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
import { ColDef } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { BaseBranch, SiteBranch } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'godown_stock_detail';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-godownstock',
  templateUrl: './godownstock.component.html',
  styleUrls: ['./godownstock.component.css']
})

export class GodownstockComponent implements OnInit {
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

  @ViewChildren('iconFromCntrBranches,iconToCntrBranches,iconRoute,iconFromSiteBranches,iconToSiteBranches', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  sDebugInfo: string = "";
  nTestCounter: number = 1;

  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sReportMode: string = 'detail';
  sFromDate: String = '';
  sToDate: String = '';

  aSelectedPayTypes: String[] = [];
  sReportType: String[] = [];
  aGbAllControllingBranches: BaseBranch[] = [];
  aGbAllSiteBranches: SiteBranch[] = [];
aSelectedRoutes: any[] = [];

  aSelectedFromControllingBranches: BaseBranch[] = [];
  aSelectedFromSiteBranches: SiteBranch[] = [];

  aSelectedToControllingBranches: BaseBranch[] = [];
  aSelectedToSiteBranches: SiteBranch[] = [];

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
    oGbThis.sReportType = 'Detail';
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
        console.log("setup done for '#{0}' no of combo controls".replace('{0}', oGbThis.aComboDlgControls.length.toString()));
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
      case 'SelectSiteBranchesForControllingBranches': 
      case 'SelectSiteBranchesForControllingBranches1':
        sWhichBranchType = (oSearchDataSpec.ConfigId.indexOf('1') < 0) ? 'FROM' : 'TO';
        console.log('comboDialogFilterCallBack() 01' + ',' + oSearchDataSpec.ConfigId + ',' + sWhichBranchType);

        oSearchDataSpec.CustomSearchParms['sReturnAllSiteBranches'] = '0';
        oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oSessionData.LoginUser.Code;
        oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds'] = ManageStandard.getSelectedControllingBranches(sWhichBranchType);
        oSearchDataSpec.CustomSearchParms['sFilterUserAssignedBranches'] = (sWhichBranchType === 'FROM') ? '1' : '0';
        oSearchDataSpec.CustomSearchParms['sUserAssignedBranchesModelStatus'] = '0';
        break;

       case 'Selectrouteforgodownstock':
        oSearchDataSpec.CustomSearchParms['sBranchRowIds'] = ManageStandard.getSelectedSiteBranchCodes('FROM');
       break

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

      case 'SelectControllingBranches':
       case 'SelectControllingBranches1':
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

      case 'SelectSiteBranchesForControllingBranches': 
      case 'SelectSiteBranchesForControllingBranches1':
        if (sSearchDataConfigId.indexOf('1') < 0) {
          oGbThis.aSelectedFromSiteBranches = aSelectedRecords;
          oGbThis.lIsSelectAllFromSiteBranches = false;
          oGbThis.aSelectedRoutes = [];
        } else {
          oGbThis.aSelectedToSiteBranches = aSelectedRecords;
          oGbThis.lIsSelectAllToSiteBranches = false;
        }
        break;
        case 'Selectrouteforgodownstock':
          oGbThis.aSelectedRoutes = aSelectedRecords;
       break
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
  onChangeReportMode(oEvent: any): void {
    let sApiContext = 'getChangedReportModeConfiguration',
      sChangedReportName: string = (oGbThis.sReportMode === 'detail') ? 'godown_stock_detail' : 'godown_stock_summary',
      oDataInPackets: any = { "ReportName": sChangedReportName };

    console.log('onChangeReportMode() 01 ' + oGbThis.sReportMode);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sApiContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
      ManageStandard.setup();
    });
  }
  onClickRunReport(nRunContext: number): void {
    let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
    //alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);


    if (nRunContext === 1) {

      ManageStandard.getReportResultDataList();
    }
    else {
      ManageStandard.handleCsvExport();
    }
  }
  
}

ManageStandard = {
  setup: function (): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;

    aPayTypeDropdownList.forEach(function (oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') {
        nIndexToDelete = nIndex;
        aPayTypeDropdownList.splice(nIndexToDelete, 1);
      }

    });

    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;

    oGbThis.oDefaultColDef = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,
      minWidth: 150,
      flex: 1
    };

    sGbLegacySessionId = oGbThis.oLogisticSessionData.LegacySessionId;
    GlobalDomainUtilityService.processAgGridColumnDefinations(
      oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations,
      oGbThis.sGbLegacySessionId, oGbThis.oRouter, oGbThis
    );
    oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
    oGbThis.aReportDataResult = [];
  },
  resetSiteBranchDataState(sWhichControllingDataChanged: string) {
    if (sWhichControllingDataChanged === 'FROM') {
      oGbThis.aSelectedFromSiteBranches = [];
      oGbThis.lIsSelectAllFromSiteBranches = false;
        oGbThis.aSelectedRoutes = []; 
    } else {
      oGbThis.aSelectedToSiteBranches = [];
      oGbThis.lIsSelectAllToSiteBranches = false;
    }
  },
  // removeClickedBranch: function (sBranchRowId: string, sWhichBranchList: string): void {
  //   let nWhichIndexToRemove: number = -1;

  //   if (sWhichBranchList === 'FromCntr') {
  //     console.log('removeClickedBranch() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

  //     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromControllingBranches);
  //     oGbThis.aSelectedFromControllingBranches.splice(nWhichIndexToRemove, 1);
  //     ManageStandard.resetSiteBranchDataState('FROM');

  //     console.log('removeClickedBranch() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

  //   } else if (sWhichBranchList === 'ToCntr') {
  //     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToControllingBranches);
  //     oGbThis.aSelectedToControllingBranches.splice(nWhichIndexToRemove, 1);
  //     ManageStandard.resetSiteBranchDataState('TO');

  //   } else if (sWhichBranchList === 'FromSite') {
  //     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
  //     oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);

  //   } else if (sWhichBranchList === 'ToSite') {

  //     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToSiteBranches);
  //     oGbThis.aSelectedToSiteBranches.splice(nWhichIndexToRemove, 1);
  //   }
  // },
  removeClickedBranch: function (sBranchRowId: string, sWhichBranchList: string): void {
  let nWhichIndexToRemove: number = -1;

  if (sWhichBranchList === 'FromCntr') {
    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromControllingBranches);
    oGbThis.aSelectedFromControllingBranches.splice(nWhichIndexToRemove, 1);
    ManageStandard.resetSiteBranchDataState('FROM');

  } else if (sWhichBranchList === 'ToCntr') {
    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToControllingBranches);
    oGbThis.aSelectedToControllingBranches.splice(nWhichIndexToRemove, 1);
    ManageStandard.resetSiteBranchDataState('TO');

  } else if (sWhichBranchList === 'FromSite') {
    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
    oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);

  } else if (sWhichBranchList === 'ToSite') {
    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToSiteBranches);
    oGbThis.aSelectedToSiteBranches.splice(nWhichIndexToRemove, 1);

  } else if (sWhichBranchList === 'Route') {
    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedRoutes);
    oGbThis.aSelectedRoutes.splice(nWhichIndexToRemove, 1);
  }
},
  getIndexOfBranchRowId: function (sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove: number = -1;
    aBranchList.forEach(function (oBranchData: any, nIndex: number) {
      if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
    });
    return nWhichIndexToRemove;
  },
  getSelectedSiteBranchCodes: function (sWhichBranchType: string): string {
    let sRetValue: string = '', aSelectedCodes: string[] = [];

    if (sWhichBranchType === 'FROM') {
      oGbThis.aSelectedFromSiteBranches.forEach(function (oBranchData: any) {
        aSelectedCodes.push(oBranchData.Code);
      });
    } else {
      oGbThis.aSelectedToSiteBranches.forEach(function (oBranchData: any) {
        aSelectedCodes.push(oBranchData.Code);
      });
    }
    sRetValue = aSelectedCodes.join();
    return sRetValue;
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
        oGbThis.aReportDataResult = aLocalResult;
        nResultSize = aLocalResult.length;

        if (oGbThis.agGrid && oGbThis.agGrid.columnApi) {
          const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
          oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
        }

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
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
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
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],aSelectedRouteCodes: string[] = [],
      oInputParms: any = {
        sPayType: oGbThis.aSelectedPayTypes.join(),
        sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sFromBranches: '',
        sToBranches: '',
       sRoutes: '',
       loginuser: (oGbThis.oLogisticSessionData && oGbThis.oLogisticSessionData.LoginUser && oGbThis.oLogisticSessionData.LoginUser.Code) ? oGbThis.oLogisticSessionData.LoginUser.Code : 0

      };

    oGbThis.aSelectedFromSiteBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedFromBranches.push(oBranchData.Code);
    });

    oGbThis.aSelectedToSiteBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedToBranches.push(oBranchData.Code);
    });
      oGbThis.aSelectedRoutes.forEach(function (oRouteData: any, nIndex: number) {
      aSelectedRouteCodes.push(oRouteData.Code);
    });
    oInputParms.sFromBranches = aSelectedFromBranches.join();	// '100001077,100001756,268436227'
    oInputParms.sToBranches = aSelectedToBranches.join();	// '368437135,100001077,268436502';
    oInputParms.sRoutes = aSelectedRouteCodes.join();	


       console.log("Login User:", oGbThis.oLogisticSessionData.LoginUser);
    console.log("Login User RowId:", oGbThis.oLogisticSessionData.LoginUser.Code);
    console.log("Report SQL Parameters:", oInputParms);


    return oInputParms;
  }
}