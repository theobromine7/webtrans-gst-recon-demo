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
import { ColDef  } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { BaseBranch, SiteBranch } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';   
let sGbReportName = 'godown_stock_detail';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};

@Component({
  selector: 'app-godownstockcustom',
  templateUrl: './godownstockcustom.component.html',
  styleUrls: ['./godownstockcustom.component.css']
})

export class GodownstockcustomComponent implements OnInit {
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
  sApiCallContext: string = "";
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

  /* Report configuration as retrieved from database */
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
    oGbThis.getGodownStockPageData();
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls && oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
  }

  getGodownStockPageData(): void {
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
    });
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData, sWhichBranchType: string = '';

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectSiteBranchesForControllingBranches': 
      case 'SelectSiteBranchesForControllingBranches1':
        sWhichBranchType = (oSearchDataSpec.ConfigId.indexOf('1') < 0) ? 'FROM' : 'TO';
        oSearchDataSpec.CustomSearchParms['sReturnAllSiteBranches'] = '0';
        oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oSessionData?.LoginUser?.Code || '';
        oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds'] = ManageStandard.getSelectedControllingBranches(sWhichBranchType);
        oSearchDataSpec.CustomSearchParms['sFilterUserAssignedBranches'] = (sWhichBranchType === 'FROM') ? '1' : '0';
        oSearchDataSpec.CustomSearchParms['sUserAssignedBranchesModelStatus'] = '0';
        break;

      case 'Selectrouteforgodownstock':
        oSearchDataSpec.CustomSearchParms['sBranchRowIds'] = ManageStandard.getSelectedSiteBranchCodes('FROM');
        break;

      default:
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    if (aSelectedRecords.length < 1) {
      return;
    }

    switch (sSearchDataConfigId) {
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
        break;
    }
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

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sApiContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
      ManageStandard.setup();
    });
  }

  onClickRunReport(nRunContext: number): void {
    if (nRunContext === 1) {
      ManageStandard.getReportResultDataList();
    } else {
      ManageStandard.handleCsvExport();
    }
  }
}

ManageStandard = {
  setup: function (): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] || [], nIndexToDelete: number = -1;

    aPayTypeDropdownList.forEach(function (oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') {
        nIndexToDelete = nIndex;
      }
    });
    if (nIndexToDelete >= 0) {
      aPayTypeDropdownList.splice(nIndexToDelete, 1);
    }

    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;

    oGbThis.oDefaultColDef = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,
      minWidth: 150,
      flex: 1
    };

    sGbLegacySessionId = oGbThis.oLogisticSessionData?.LegacySessionId || '';
    if (oGbThis.oReportConfigMetaData && oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig) {
      GlobalDomainUtilityService.processAgGridColumnDefinations(
        oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations,
        oGbThis.sGbLegacySessionId, oGbThis.oRouter, oGbThis
      );
      oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
    }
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

  removeClickedBranch: function (sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;

    if (sWhichBranchList === 'FromCntr') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromControllingBranches);
      if (nWhichIndexToRemove >= 0) oGbThis.aSelectedFromControllingBranches.splice(nWhichIndexToRemove, 1);
      ManageStandard.resetSiteBranchDataState('FROM');

    } else if (sWhichBranchList === 'ToCntr') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToControllingBranches);
      if (nWhichIndexToRemove >= 0) oGbThis.aSelectedToControllingBranches.splice(nWhichIndexToRemove, 1);
      ManageStandard.resetSiteBranchDataState('TO');

    } else if (sWhichBranchList === 'FromSite') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
      if (nWhichIndexToRemove >= 0) oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);

    } else if (sWhichBranchList === 'ToSite') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToSiteBranches);
      if (nWhichIndexToRemove >= 0) oGbThis.aSelectedToSiteBranches.splice(nWhichIndexToRemove, 1);

    } else if (sWhichBranchList === 'Route') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedRoutes);
      if (nWhichIndexToRemove >= 0) oGbThis.aSelectedRoutes.splice(nWhichIndexToRemove, 1);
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
      sStatusMsg: string = '', aLocalResult: any[] = [];
    let sContext: string = 'getGridReportWrapperResult',
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
        ReportLogicalSqlId: oGbThis.oReportConfigMetaData?.LogicalSqlId || '',
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: oGbThis.oReportConfigMetaData?.reportDashboardColumnsConfig?.ReportUniqueColumn || 'GcNo',
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      nStatusCode = oApiResponse.Result;

      if (nStatusCode < 0) {
        sStatusMsg = "Error occured during run report {0} ".replace('{0}', oApiResponse.ErrorMsg);
        oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', sStatusMsg, ['ok']);
      } else {
        aLocalResult = oApiResponse.oDataOutPackets.Result1 || [];
        oGbThis.aReportDataResult = aLocalResult;

        if (oGbThis.agGrid && oGbThis.agGrid.columnApi) {
          const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
          oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
        }
      }
    });
  },

  handleCsvExport(): void {
    let sContext: string = 'getGridReportWrapperResult',
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
        ReportLogicalSqlId: oGbThis.oReportConfigMetaData?.LogicalSqlId || '',
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: oGbThis.oReportConfigMetaData?.reportDashboardColumnsConfig?.ReportUniqueColumn || 'GcNo',
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let nResult: number = oApiResponse.Result, sDownloadUrl: string = '', sErrMsg: string = "";

      if (nResult > 0) {
        sDownloadUrl = oApiResponse.DataOutPackets["RetValue"].split(',')[1];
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
      oGbThis.aSelectedFromControllingBranches.forEach(function (oBranchData: any) {
        aSelectedBranches.push(oBranchData.Code);
      });
    } else {
      oGbThis.aSelectedToControllingBranches.forEach(function (oBranchData: any) {
        aSelectedBranches.push(oBranchData.Code);
      });
    }
    sRetValue = aSelectedBranches.join();
    return sRetValue;
  },

  getReportSqlParameters: function (): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [], aSelectedRouteCodes: string[] = [],
      oInputParms: any = {
        sPayType: oGbThis.aSelectedPayTypes.join(),
        sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sFromBranches: '',
        sToBranches: '',
        sRoutes: '',
        loginuser: (oGbThis.oLogisticSessionData && oGbThis.oLogisticSessionData.LoginUser && oGbThis.oLogisticSessionData.LoginUser.Code) ? oGbThis.oLogisticSessionData.LoginUser.Code : 0
      };

    oGbThis.aSelectedFromSiteBranches.forEach(function (oBranchData: any) {
      aSelectedFromBranches.push(oBranchData.Code);
    });

    oGbThis.aSelectedToSiteBranches.forEach(function (oBranchData: any) {
      aSelectedToBranches.push(oBranchData.Code);
    });

    oGbThis.aSelectedRoutes.forEach(function (oRouteData: any) {
      aSelectedRouteCodes.push(oRouteData.Code);
    });

    oInputParms.sFromBranches = aSelectedFromBranches.join();
    oInputParms.sToBranches = aSelectedToBranches.join();
    oInputParms.sRoutes = aSelectedRouteCodes.join();

    return oInputParms;
  }
};


