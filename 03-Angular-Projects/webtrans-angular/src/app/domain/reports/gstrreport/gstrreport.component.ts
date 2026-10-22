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
import { BaseBranch, Ledgers, SiteBranch } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';

let ManageMisc: any = {};
let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'Gstr_Report_grid';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-gstrreport',
  templateUrl: './gstrreport.component.html',
  styleUrls: ['./gstrreport.component.css']
})
export class GstrreportComponent implements OnInit {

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


  @ViewChildren('iconSelectAllBranches,iconSelectAllarea', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  sDebugInfo: string = "";
  nTestCounter: number = 1;

  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  sAsOnDate: String = '';
  sToDate: String = '';

  aSelectedPayTypes: String[] = [];
  sReportType: String[] = [];


  aSelectedLedgers: Ledgers[] = [];
  aSelectedArea: Ledgers[] = [];
  aSelectedBranches: SiteBranch[] = [];



  lIsSelectAllBranches: boolean = false;

  lIsSelectAllLedgers: boolean = false;
  lIsSelectAllArea: boolean = false;

  lUseAllData: boolean = false;
  lUseAllDataDisabled: boolean = true;
  sFromDate: String = '';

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
    
    oGbThis.get_Gstr_Report();
  }

ngAfterViewChecked(): void {

  // Do not initialize combo dialogs until page data/configuration is loaded
  if (!oGbThis.lPageDataLoaded) {
    return;
  }

  if (oGbThis.nComboSetupStage >= 1) {
    return;
  }

  if (!oGbThis.aComboDlgControls || oGbThis.aComboDlgControls.length === 0) {
    return;
  }

  console.log(
    "Initializing ComboDialogService. Combo controls = " +
    oGbThis.aComboDlgControls.length
  );

  // Mark before calling service so Angular change detection
  // cannot repeatedly initialize the combo dialogs.
  oGbThis.nComboSetupStage = 1;

  try {

    oGbThis.oComboDialogService.subscribeComboDialogs(
      oGbThis.aComboDlgControls,
      oGbThis.comboDialogFilterCallBack,
      oGbThis.comboDialogCloseCallBack,
      oGbThis.oRenderer,
      oGbThis.comboDialogSetupDoneCallBack
    );

  } catch (error) {

    console.error(
      "ComboDialogService initialization failed:",
      error
    );

    // Allow retry if initialization itself failed
    oGbThis.nComboSetupStage = 0;
  }
}

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
  }

  
get_Gstr_Report(): void {

  
  let sContext = 'getGridReportPageData',
    oDataInPackets: any = {
      "ReportName": sGbReportName,
      "AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES",
      "AppListRefNames": "LR_PAYMENT_TYPES"
    };

    
  oGbThis.sApiCallContext = sContext;

  oGbThis.oRestApiService.getPostApiResponse(
    sGbComponentId,
    sContext,
    oDataInPackets,
    
    true,
    function (oApiResponse: any) {

      console.log("GSTR API Response:", oApiResponse);

      let oDataOutPackets = oApiResponse?.DataOutPackets;

      if (!oDataOutPackets) {
        console.error("DataOutPackets is missing:", oApiResponse);
        return;
      }
      if (oApiResponse?.Result < 0) {
  console.error("Server error:", oApiResponse.ErrorMsg, oApiResponse.DataOutPackets);
  oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Load',
    'Report failed to load: ' + oApiResponse.ErrorMsg, ['ok']);
  return;
}

      oGbThis.oLogisticSessionData =
        oGbThis.oLocalStorageService.getSessionData();

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // ---------------------------------------------------------
      // AppVariables
      // ---------------------------------------------------------
      const sAppVariables = oDataOutPackets["AppVariables"];

      if (sAppVariables && sAppVariables !== "undefined") {
        try {
          oGbThis.oAppVariables = JSON.parse(sAppVariables);
        } catch (e) {
          console.error("Invalid AppVariables JSON:", sAppVariables, e);
          oGbThis.oAppVariables = {};
        }
      } else {
        console.warn("AppVariables is empty/undefined");
        oGbThis.oAppVariables = {};
      }

      // ---------------------------------------------------------
      // DropdownList
      // ---------------------------------------------------------
      const sDropdownList = oDataOutPackets["DropdownList"];

      if (sDropdownList && sDropdownList !== "undefined") {
        try {
          oGbThis.oAppDataLists = JSON.parse(sDropdownList);
        } catch (e) {
          console.error("Invalid DropdownList JSON:", sDropdownList, e);
          oGbThis.oAppDataLists = {};
        }
      } else {
        console.warn("DropdownList is empty/undefined");
        oGbThis.oAppDataLists = {};
      }

      // ---------------------------------------------------------
      // All Site Branches
      // ---------------------------------------------------------
      const sAllSiteBranches = oDataOutPackets["AllSiteBranches"];

      if (sAllSiteBranches && sAllSiteBranches !== "undefined") {
        try {
          oGbThis.aGbAllBranches = JSON.parse(sAllSiteBranches);
        } catch (e) {
          console.error(
            "Invalid AllSiteBranches JSON:",
            sAllSiteBranches,
            e
          );
          oGbThis.aGbAllBranches = [];
        }
      } else {
        console.warn("AllSiteBranches is empty/undefined");
        oGbThis.aGbAllBranches = [];
      }

      // ---------------------------------------------------------
      // All Site Area
      // ---------------------------------------------------------
      const sAllSiteArea = oDataOutPackets["AllSiteArea"];

      if (sAllSiteArea && sAllSiteArea !== "undefined") {
        try {
          oGbThis.aGbAllArea = JSON.parse(sAllSiteArea);
        } catch (e) {
          console.error(
            "Invalid AllSiteArea JSON:",
            sAllSiteArea,
            e
          );
          oGbThis.aGbAllArea = [];
        }
      } else {
        console.warn("AllSiteArea is empty/undefined");
        oGbThis.aGbAllArea = [];
      }

      // ---------------------------------------------------------
      // ReportConfigMetaData
      // ---------------------------------------------------------
      const sReportConfigMetaData =
        oDataOutPackets["ReportConfigMetaData"];

      if (
        sReportConfigMetaData &&
        sReportConfigMetaData !== "undefined"
      ) {
        try {
          oGbThis.oReportConfigMetaData =
            JSON.parse(sReportConfigMetaData);
        } catch (e) {
          console.error(
            "Invalid ReportConfigMetaData JSON:",
            sReportConfigMetaData,
            e
          );

          oGbThis.oReportConfigMetaData = {};
          return;
        }
      } else {
        console.error("ReportConfigMetaData is empty/undefined");
        oGbThis.oReportConfigMetaData = {};
        return;
      }

      // ---------------------------------------------------------
      // Check required report configuration
      // ---------------------------------------------------------
      if (
        !oGbThis.oReportConfigMetaData ||
        !oGbThis.oReportConfigMetaData.LogicalSqlId
      ) {
        console.error(
          "LogicalSqlId is missing from ReportConfigMetaData:",
          oGbThis.oReportConfigMetaData
        );
        return;
      }

      // ---------------------------------------------------------
      // Access class
      // ---------------------------------------------------------
      oGbThis.lUseAllDataDisabled =
        UtilityService.isUserInAccessClasses(
          oGbThis.oLogisticSessionData,
          oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']
        )
          ? false
          : true;

      // ---------------------------------------------------------
      // Setup report
      // ---------------------------------------------------------
      ManageStandard.setup();

      oGbThis.onClickRunReport(1);

      console.log(
        'getGridReportPageData() Page load data keys = [' +
        Object.keys(oDataOutPackets) +
        '] Logical Sql Id for report SP = [' +
        oGbThis.oReportConfigMetaData.LogicalSqlId +
        ']'
      );
    }
  );
}

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData, sWhichBranchType: string = '';

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectAllLedgersByType':
        oSearchDataSpec.CustomSearchParms['sLedgerType'] = 'Payable';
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

      case 'SelectAllLedgersByType':

        oGbThis.aSelectedLedgers = aSelectedRecords;
        oGbThis.lIsSelectAllLedgers = false;

        break;

      case 'SelectAllBranchesForReports':

        oGbThis.aSelectedBranches = aSelectedRecords;
        oGbThis.lIsSelectAllBranches = false;

        break;



    }
    console.log('comboDialogCloseCallBack() ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
  }

  onChangeSelectAllLedgersCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;

    if (sTargetId === 'SelectAllLedgers') {
      if (oGbThis.lIsSelectAllLedgers) {

        oGbThis.aSelectedLedgers = JSON.parse(JSON.stringify(oGbThis.aGbAllLedgers));
      } else {
        oGbThis.aSelectedLedgers = [];
      }

    }
  }


  onChangeSelectAllBranchesCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;


    if (oGbThis.lIsSelectAllBranches) {

      oGbThis.aSelectedBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllBranches));
    } else {
      oGbThis.aSelectedBranches = [];
    }

  }

  removeClickedLedger(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedLedger(sBranchRowId, sWhichBranchList);
  }
  //removeClickedArea
  removeClickedBranches(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedBranches(sBranchRowId, sWhichBranchList);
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
    let aPayTypeDropdownList: any[] =   oGbThis.oAppDataLists?.['LR_PAYMENT_TYPES'] || [], nIndexToDelete: number = 0;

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


    GlobalDomainUtilityService.processAgGridColumnDefinations(
      oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations,
      oGbThis.sGbLegacySessionId, oGbThis.oRouter, oGbThis
    );

    oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;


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
  removeClickedLedger: function (sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;

    if (sWhichBranchList === 'Ledgers') {
      console.log('removeClickedLedger() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedLedgers);
      oGbThis.aSelectedLedgers.splice(nWhichIndexToRemove, 1);

      oGbThis.lIsSelectAllLedgers = false
      console.log('removeClickedLedger() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

    }
  },
  removeClickedBranches: function (sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;


    console.log('removeClickedBranches() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedBranches.length)

    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedBranches);
    oGbThis.aSelectedBranches.splice(nWhichIndexToRemove, 1);

    oGbThis.lIsSelectAllBranches = false
    console.log('removeClickedBranches() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedBranches.length)


  },


  getIndexOfBranchRowId: function (sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove: number = -1;
    aBranchList.forEach(function (oBranchData: any, nIndex: number) {
      if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
    });
    return nWhichIndexToRemove;
  },
  getIndexOfAAreaRowId: function (sAreaRowId: string, aAreaList: any[]): number {
    let nWhichIndexToRemove: number = -1;
    aAreaList.forEach(function (oAreaData: any, nIndex: number) {
      if (oAreaData.Code === sAreaRowId) { nWhichIndexToRemove = nIndex; }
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
        oGbThis.aReportDataResult = aLocalResult;
        setTimeout(function () {
  if (oGbThis.agGrid && oGbThis.agGrid.columnApi) {
    const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map((c: any) => c.getColId()) || [];
    oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
  }
}, 0);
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
        // ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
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
  getSelectedControllingArea: function (sWhichAreaType: string): string {
    let sRetValue: string = '', aSelectedArea: string[] = [];

    if (sWhichAreaType === 'FROM') {
      oGbThis.aSelectedToControllingArea.forEach(function (oAreaData: any, nIndex: number) {
        aSelectedArea.push(oAreaData.Code);
      });
    } else {
      oGbThis.aSelectedToControllingArea.forEach(function (oAreaData: any, nIndex: number) {
        aSelectedArea.push(oAreaData.Code);
      });
    }
    sRetValue = aSelectedArea.join();
    console.log(sWhichAreaType + ' , ' + sRetValue);
    return sRetValue;
  },

getReportSqlParameters: function (): any {
  // If no branch selected, fall back to all branches
  const aBranches = (oGbThis.aSelectedBranches && oGbThis.aSelectedBranches.length > 0)
    ? oGbThis.aSelectedBranches
    : (oGbThis.aGbAllBranches || []);

  const oInputParms = {
     frombranchId: aBranches.map((x: any) => x.Code).join(','),
    //frombranchId:'268437244',
    FromDate: oGbThis.sFromDate,
    ToDate: oGbThis.sToDate
  };

  console.log("Final SQL Parameters:", oInputParms);
  return oInputParms;
},
  getReportSpParameters: function (): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
      oInputParms: any = {
        FromDate: oGbThis.sFromDate,
        ToDate: oGbThis.sToDate,
        PayType: oGbThis.aSelectedPayTypes.join(),
        billing_party: oGbThis.aSelectedArea.map(x => x.Code).join(','),

        // sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        // sFromBranches: '',
        tobranch: ''
      };

    oGbThis.aSelectedFromBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedFromBranches.push(oBranchData.Code);
    });

    oGbThis.aSelectedToBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedToBranches.push(oBranchData.Code);
    });
    oInputParms.sFromBranches = aSelectedFromBranches.join();
    oInputParms.sToBranches = aSelectedToBranches.join();
    oInputParms.sPayType = oGbThis.aSelectedPayTypes.join();
    oInputParms.sArea = oGbThis.aSelectedArea.join();


    return oInputParms;
  }

}
ManageMisc = {
  setup: function (): void {
    let aPayTypeDropdownList: any[] =   oGbThis.oAppDataLists?.['LR_PAYMENT_TYPES'] || [], nIndexToDelete: number = 0;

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


  },
  removeClickedBranch: function (sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;

    if (sWhichBranchList === 'FROM') {
      oGbThis.aSelectedFromBranches.forEach(function (oBranchData: any, nIndex: number) {
        if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
      });
      oGbThis.aSelectedFromBranches.splice(nWhichIndexToRemove, 1);
    } else {
      oGbThis.aSelectedToBranches.forEach(function (oBranchData: any, nIndex: number) {
        if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
      });
      oGbThis.aSelectedToBranches.splice(nWhichIndexToRemove, 1);
    }
  },
 
  getReportSpParameters: function (): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
      oInputParms: any = {
        FromDate: oGbThis.sFromDate,
        ToDate: oGbThis.sToDate,
        PayType: oGbThis.aSelectedPayTypes.join(),
        billing_party: oGbThis.aSelectedArea.map(x => x.Code).join(','),
        //sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        //sFromBranches: '',
        sToBranches: ''

      };

    oGbThis.aSelectedFromBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedFromBranches.push(oBranchData.Code);
    });

    oGbThis.aSelectedToBranches.forEach(function (oBranchData: any, nIndex: number) {
      aSelectedToBranches.push(oBranchData.Code);
    });
    oInputParms.sFromBranches = aSelectedFromBranches.join();
    oInputParms.sToBranches = aSelectedToBranches.join();
    oInputParms.sPayType = oGbThis.aSelectedPayTypes.join();
    oInputParms.sArea = oGbThis.aSelectedArea.join();

    return oInputParms;
  }
}

