import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, Input } from '@angular/core';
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
import { Ledgers } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';
import { OnChanges, SimpleChanges } from '@angular/core';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';   
let sGbReportName = 'lr_dashboard_data_config';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-lrdashboardreport',
  templateUrl: './lrdashboardreport.component.html',
  styleUrls: ['./lrdashboardreport.component.css']
})
export class LrdashboardreportComponent implements OnInit {
  @Input() selectedStatuses: string[] = [];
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

  @ViewChildren('iconSelectAllLedgers', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;    

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;  
  sDebugInfo: string = "";
  nTestCounter: number = 1;
  LrOpStatus: ObjectReference = { "Code": "-1", "Text": "Please Select" };

  oAppVariables: any = {};
  oAppDataLists: any = {};	
  oLogisticSessionData: LogisticSessionData	= this.oLocalStorageService.getSessionData();
    
  sAsOnDate: String = '';
  sToDate: String = '';

  aSelectedPayTypes: String[] = [];
  sReportType: String[] = [];

lStatusReceived: boolean = false;
  aSelectedLedgers: Ledgers[] = [];



  lIsSelectAllLedgers: boolean = false;
  
  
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
    let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();		
  //     if (this.selectedStatuses && this.selectedStatuses.length > 0) {
  //   console.log("Status from dashboard:", this.selectedStatuses);

  //   this.aSelectedPayTypes = this.selectedStatuses;
  // }
//   if (this.selectedStatuses && this.selectedStatuses.length > 0) {

//   console.log("Status from dashboard:", this.selectedStatuses);

//   // set dropdown selected value
//   this.aSelectedPayTypes = this.selectedStatuses;

//   // automatically run report
//   setTimeout(() => {
//     ManageStandard.getReportResultDataList();
//   }, 300);

// }
    oGbThis.sReportType = 'Detail';
    oGbThis.getPayableOutstandingPageData(); 
  }
 ngOnChanges(changes: SimpleChanges): void {

  if (changes['selectedStatuses'] && changes['selectedStatuses'].currentValue) {

    console.log("📥 Status received from dashboard:", this.selectedStatuses);

    this.aSelectedPayTypes = this.selectedStatuses;

    // metadata already loaded → run report
    if (this.oReportConfigMetaData && this.oReportConfigMetaData.LogicalSqlId) {

      console.log("🚀 Running report now");

      setTimeout(() => {
        ManageStandard.getReportResultDataList();
      }, 200);

    }

  }

}
  ngAfterViewChecked() {    
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
    console.log("setup done for '#{0}' no of combo controls".replace('{0}',oGbThis.aComboDlgControls.length.toString()));
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls, 
          oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, 
          oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  onApplistDropchange(dp: string) {
      switch (dp) {
        case 'LR_OPS_STATUS':
          const LR_OPS_STATUS = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
            (option) => option.Code === oGbThis.LrOpStatus?.Code
          );
          if (LR_OPS_STATUS) {
            oGbThis.LrOpStatus.Text = LR_OPS_STATUS.Text;
          }
          console.log('LR STATUS', oGbThis.LrOpStatus.Code, oGbThis.LrOpStatus.Text);
          break;
  
        default:
      }
    }
  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false,  sLoadMsg: string = '';    
    oGbThis.nComboSetupStage = 2;
  }  

  getPayableOutstandingPageData(): void {
   let sContext = 'getGridReportPageData',
         oDataInPackets:any = {         
           "ReportName": sGbReportName,
           "AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES",
          "AppListRefNames": "LR_OPS_STATUS"
         };
         
         oGbThis.sApiCallContext = sContext;
   
         oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
         console.log("📥 Full API Response:", oApiResponse);
          let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();        
        oGbThis.oLogisticSessionData = oRefinedSessionData;         
   
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        console.log("📦 DataOutPackets Keys:",
        Object.keys(oApiResponse.DataOutPackets)
      );
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
   
        oGbThis.lUseAllDataDisabled = 
         UtilityService.isUserInAccessClasses(oGbThis.oLogisticSessionData, 
          oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']) ? false : true;
        
        
        oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
        ManageStandard.setup();
    console.log("Page metadata loaded");

if (oGbThis.lStatusReceived && oGbThis.aSelectedPayTypes.length > 0) {

  console.log("🚀 Auto running report with status:", oGbThis.aSelectedPayTypes);

  setTimeout(() => {
    ManageStandard.getReportResultDataList();
  }, 200);

}
         console.log('getBookingRegisterPageData() 01 Page load data keys = [' +  Object.keys(oApiResponse.DataOutPackets) +
             '] Controlling / site branches = [' + oGbThis.aGbAllLedgers.length + ']' +
           ' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');
         });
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
  
  removeClickedLedger(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedLedger(sBranchRowId, sWhichBranchList);
  }

  onClickRunReport(nRunContext: number): void {
    let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
    //alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);

    
      if (nRunContext === 1)
        {     
      
      ManageStandard.getReportResultDataList();
    } 
    else
     {
      ManageStandard.handleCsvExport();
    }
  }
}

ManageStandard = {
  setup: function(): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_OPS_STATUS'], nIndexToDelete: number = 0;
    
    aPayTypeDropdownList.forEach( function(oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete,1);
    oGbThis.oAppDataLists['LR_OPS_STATUS'] = aPayTypeDropdownList;    
  
    oGbThis.oDefaultColDef = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,           
      minWidth: 350,
      flex: 1
    };      
  GlobalDomainUtilityService.processAgGridColumnDefinations(
     oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations, 
     oGbThis.sGbLegacySessionId, oGbThis.oRouter ,oGbThis
    );
    
    oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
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
  removeClickedLedger: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
   
    if (sWhichBranchList === 'Ledgers') {
      console.log('removeClickedLedger() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedLedgers);
      oGbThis.aSelectedLedgers.splice(nWhichIndexToRemove, 1);
     

      console.log('removeClickedLedger() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

    }     
  },
  
  getIndexOfBranchRowId: function(sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove:number = -1;    
    aBranchList.forEach(function (oBranchData: any, nIndex: number) {
      if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
    });  
    return nWhichIndexToRemove;
  },
  getReportResultDataList(): void {
    console.log("🔥 getReportResultDataList triggered");
console.log("SQL Params:", ManageStandard.getReportSqlParameters());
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
            .replace('{0}',nStatusCode.toString()).replace('{1}',sStatusMsg));
        
        sStatusMsg = "Error occured during run report {0} ".replace('{0}', oApiResponse.ErrorMsg);
        oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', sStatusMsg, ['ok']);				
      } else {
        aLocalResult = oApiResponse.oDataOutPackets.Result1 || [];
        console.log(new Date() + "Debug 03 Got report #data records '{0}' assigning to AG Grid data list".replace('{0}',aLocalResult.length.toString()));        
        oGbThis.aReportDataResult = aLocalResult;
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
  getSelectedControllingBranches: function(sWhichBranchType: string): string {
    let sRetValue: string = '', aSelectedBranches: string[] = [];

    if (sWhichBranchType === 'FROM') {  
      oGbThis.aSelectedFromControllingBranches.forEach( function(oBranchData: any, nIndex: number) { 
        aSelectedBranches.push(oBranchData.Code);
      });
    } else {      
      oGbThis.aSelectedToControllingBranches.forEach( function(oBranchData: any, nIndex: number) { 
        aSelectedBranches.push(oBranchData.Code);
      });    
    }
    sRetValue = aSelectedBranches.join();
    console.log(sWhichBranchType + ' , ' + sRetValue);
    return sRetValue;
  },
  // getReportSqlParameters: function(): any {
  //   let aSelectedLedgers: string[] = [],
  //     oInputParms: any = {
  //       // sToDate: oGbThis.sAsOnDate, 	  
  //       // sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
  //       // sLedgers:'',
  //       sLrOpsStatus: oGbThis.LrOpStatus.Code
        
  //     };		
   
  //     oGbThis.aSelectedLedgers.forEach( function(oLedgersData: any, nIndex: number) {
  //       aSelectedLedgers.push(oLedgersData.Code);
  //   }); 
  //      oInputParms.sLedgers = aSelectedLedgers.join();		// '368437135,100001077,268436502';

  //   return oInputParms;  
  // }
  getReportSqlParameters: function(): any {

  let oInputParms: any = {
    // sLrOpsStatus: oGbThis.LrOpStatus.Code,
    sLrOpsStatus: oGbThis.aSelectedPayTypes.join(),
    iLoginBranchRowId: oGbThis.oLogisticSessionData.LoginBranch.Code,

  };
 console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)
    console.log('Input Parameters for getReportSqlParameters:', oInputParms);
  return oInputParms;
}


}
