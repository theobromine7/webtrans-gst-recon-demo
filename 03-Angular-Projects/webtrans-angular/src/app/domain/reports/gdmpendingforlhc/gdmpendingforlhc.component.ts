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
import { BaseBranch, Ledgers, SiteBranch } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';


let ManageMisc: any ={};
let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';   
let sGbReportName = 'Gc_pending_gdm_Forlhs_fig';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-gdmpendingforlhc',
  templateUrl: './gdmpendingforlhc.component.html',
  styleUrls: ['./gdmpendingforlhc.component.css']
})
export class GdmpendingforlhcComponent implements OnInit {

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

	@ViewChildren('iconSelectAllBranches,iconSelectAllVehical', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;
	@ViewChild('agGrid') agGrid!: AgGridAngular;    

	lPageDataLoaded: Promise<boolean>;
	nComboSetupStage: number = 0;  
	sDebugInfo: string = "";
	nTestCounter: number = 1;

	oAppVariables: any = {};
	oAppDataLists: any = {};	
	oLogisticSessionData: LogisticSessionData	= this.oLocalStorageService.getSessionData();
    
	sAsOnDate: String = '';
	sToDate: String = '';

	aSelectedPayTypes: String[] = [];
  sReportType: String[] = [];


	aSelectedLedgers: Ledgers[] = [];
  aSelectedVehical: Ledgers[] = [];
	aSelectedBranches: SiteBranch[] = [];



  lIsSelectAllBranches: boolean = false;
	
	lIsSelectAllLedgers: boolean = false;
	lIsSelectAllVehical: boolean = false;
	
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
        oGbThis.sReportType = 'Detail';
        oGbThis.get_pending_gdm_ForlhsageData(); 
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

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false,  sLoadMsg: string = '';    
    oGbThis.nComboSetupStage = 2;
  }  

  get_pending_gdm_ForlhsageData(): void {
    let sContext = 'getGridReportPageData',
      oDataInPackets:any = {         
        "ReportName": sGbReportName,
        "AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES",
        "AppListRefNames": "LR_PAYMENT_TYPES"
      };
      
      oGbThis.sApiCallContext = sContext;

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
      let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();        
      oGbThis.oLogisticSessionData = oRefinedSessionData;         

      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);

      oGbThis.lUseAllDataDisabled = 
       UtilityService.isUserInAccessClasses(oGbThis.oLogisticSessionData, 
        oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']) ? false : true;
      
      oGbThis.aGbAllBranches = JSON.parse(oApiResponse.DataOutPackets["AllSiteBranches"]);
      oGbThis.aGbAllVehical = JSON.parse(oApiResponse.DataOutPackets["AllSiteArea"]);
     
      
      oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
      ManageStandard.setup();
      oGbThis.onClickRunReport(1);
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

      // case 'SelectAllLedgersByType': 
        
      //     oGbThis.aSelectedLedgers = aSelectedRecords;
      //  oGbThis.lIsSelectAllLedgers = false;
       
      //   break;

        case 'SelectAllBranchesForReports': 
        
        oGbThis.aSelectedBranches = aSelectedRecords;
     oGbThis.lIsSelectAllBranches = false;
     
      break;

      case 'SelectVehicleTypeForLhsReport': 
        
      oGbThis.aSelectedVehical = aSelectedRecords;
   oGbThis.lIsSelectAllVehical = false;
   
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

  onChangeSelectAllVehicalCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;
    
   
      if (oGbThis.lIsSelectAllVehical) {
      
        oGbThis.aSelectedVehical = JSON.parse(JSON.stringify(oGbThis.aGbAllVehical));
      } else {
        oGbThis.aSelectedVehical = [];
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

  removeClickedBranches(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedBranches(sBranchRowId, sWhichBranchList);
  }
    removeClickedVehicals(sAreaRowId: string, sWhichAreaList: string): void {
    ManageStandard.removeClickedVehicals(sAreaRowId, sWhichAreaList);
  }

  removeClickedCurrency(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedCurrency(sBranchRowId, sWhichBranchList);
  }


  // onClickRunReport(nRunContext: number): void {
  //   let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
  //   //alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);

    
  //     if (nRunContext === 1)
  //       {     
      
  //     ManageStandard.getReportResultDataList();
  //   } 
  //   else
  //    {
  //     ManageStandard.handleCsvExport();
  //   }
  // }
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
  setup: function(): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;
    
    aPayTypeDropdownList.forEach( function(oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete,1);
    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;    
  
    oGbThis.oDefaultColDef = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,           
      minWidth: 150,
      flex: 1
    };      
  
    
  //  sGbLegacySessionId = oGbThis.oLogisticSessionData.LegacySessionId;
  //  GlobalDomainUtilityService.processAgGridColumnDefinations(
  //   oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations, 
  //   sGbLegacySessionId, oGbThis.oRouter
  //  );
GlobalDomainUtilityService.processAgGridColumnDefinations(
 oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations, 
 oGbThis.oLogisticSessionData.LegacySessionId,
 oGbThis.oRouter ,
 oGbThis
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
  removeClickedLedger: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
   
    if (sWhichBranchList === 'Ledgers') {
      console.log('removeClickedLedger() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedLedgers);
      oGbThis.aSelectedLedgers.splice(nWhichIndexToRemove, 1);
     
      oGbThis.lIsSelectAllLedgers=false
      console.log('removeClickedLedger() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

    }     
  },
  removeClickedBranches: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
   
   
      console.log('removeClickedBranches() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedBranches.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedBranches);
      oGbThis.aSelectedBranches.splice(nWhichIndexToRemove, 1);
     
      oGbThis.lIsSelectAllBranches=false
      console.log('removeClickedBranches() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedBranches.length)

      
  },
    removeClickedVehicals: function(sAreaRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
   
   
      console.log('removeClickedVehicals() 01 ' + sAreaRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedVehical.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sAreaRowId, oGbThis.aSelectedVehical);
      oGbThis.aSelectedVehical.splice(nWhichIndexToRemove, 1);
     
      oGbThis.lIsSelectAllVehical=false
      console.log('removeClickedVehicals() 02 ' + sAreaRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedVehical.length)

      
  },
  // removeClickedCurrency: function(sBranchRowId: string, sWhichBranchList: string): void {
  //   let nWhichIndexToRemove: number = -1;
   
    
  //     console.log('removeClickedCurrency() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedArea.length)

  //     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedArea);
  //     oGbThis.aSelectedArea.splice(nWhichIndexToRemove, 1);
     
  //     oGbThis.lIsSelectAllArea=false
  //     console.log('removeClickedCurrency() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedArea.length)

      
  // },
  getIndexOfBranchRowId: function(sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove:number = -1;    
    aBranchList.forEach(function (oBranchData: any, nIndex: number) {
      if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
    });  
    return nWhichIndexToRemove;
  },
    getIndexOfAVehicalRowId: function(sAreaRowId: string, aAreaList: any[]): number {
    let nWhichIndexToRemove:number = -1;    
    aAreaList.forEach(function (oVehicalData: any, nIndex: number) {
      if (oVehicalData.Code === sAreaRowId) { nWhichIndexToRemove = nIndex; }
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
    getSelectedControllingArea: function(sWhichAreaType: string): string {
    let sRetValue: string = '', aSelectedVehical: string[] = [];

    if (sWhichAreaType === 'FROM') {  
      oGbThis.aSelectedToControllingArea.forEach( function(oVehicalData: any, nIndex: number) { 
        aSelectedVehical.push(oVehicalData.Code);
      });
    } else {      
      oGbThis.aSelectedToControllingArea.forEach( function(oVehicalData: any, nIndex: number) { 
        aSelectedVehical.push(oVehicalData.Code);
      });    
    }
    sRetValue = aSelectedVehical.join();
    console.log(sWhichAreaType + ' , ' + sRetValue);
    return sRetValue;
  },

 getReportSqlParameters: function(): any {

  let aSelectedBranch: string[] = [];
  let aSelectedVehical: string[] = [];


  oGbThis.aSelectedBranches.forEach(function(oBranchData:any){
    aSelectedBranch.push(oBranchData.Code);
  });

  oGbThis.aSelectedVehical.forEach(function(oVehicalData:any){
    aSelectedVehical.push(oVehicalData.Code);
  });

  // Convert RefText -> Code
;

  let oInputParms = {
    sFromBranches: aSelectedBranch.join(),
    veh_row_id: aSelectedVehical.join()

  };

  console.log("Final SQL Parameters:", oInputParms);

  return oInputParms;
},
  // getReportSqlParameters: function(): any {
  //   let aSelectedLedgers: string[] = [],aSelectedBranch: string[] = [],aSelectedAreas: string[] = [],
  //     oInputParms: any = {
            
      
        
  //       frombranch_row_id:'',
  //       collarea_row_id:'',
  //       paytype_row_id: oGbThis.aSelectedPayTypes.join(),
        
        
  //     };		
   
  //     oGbThis.aSelectedBranches.forEach( function(oLedgersData: any, nIndex: number) {
  //       aSelectedBranch.push(oLedgersData.Code);
  //   }); 
  //   oGbThis.aSelectedArea.forEach( function(oBranchData: any, nIndex: number) {
  //       aSelectedAreas.push(oBranchData.Code);
  //   });    
  //      oInputParms.frombranch_row_id = aSelectedBranch.join();
  //      oInputParms.collarea_row_id = aSelectedAreas.join();
  //      oInputParms.paytype_row_id = oGbThis.aSelectedPayTypes.join()


       

  //   return oInputParms;  
  // },
    getReportSpParameters: function(): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
      oInputParms: any = {
        sFromDate: oGbThis.sFromDate, 
        sToDate: oGbThis.sToDate,
        // sPayType: oGbThis.aSelectedPayTypes.join(), 
        sArea: oGbThis.aSelectedVehical.join(),

        sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sFromBranches: '',
        sToBranches: ''
      };

    oGbThis.aSelectedFromBranches.forEach( function(oBranchData: any, nIndex: number) { 
      aSelectedFromBranches.push(oBranchData.Code);
    });    

    oGbThis.aSelectedToBranches.forEach( function(oBranchData: any, nIndex: number) {
        aSelectedToBranches.push(oBranchData.Code);
    });    
    oInputParms.sFromBranches = aSelectedFromBranches.join();
    oInputParms.sToBranches = aSelectedToBranches.join();

    oInputParms.sArea = oGbThis.aSelectedVehical.join();


    return oInputParms;
  }
  
}
ManageMisc = {
  setup: function(): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;
    
    aPayTypeDropdownList.forEach( function(oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete,1);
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
  removeClickedBranch: function(sBranchRowId: string, sWhichBranchList: string): void {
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
    removeClickedVehical: function(sAreaRowId: string, sWhichAreaList: string): void {
    let nWhichIndexToRemove: number = -1;

    if (sWhichAreaList === 'FROM') {
      oGbThis.aSelectedFromBranches.forEach(function (oVehicalData: any, nIndex: number) {
        if (oVehicalData.Code === sAreaRowId) { nWhichIndexToRemove = nIndex; }
      });
      oGbThis.aSelectedFromBranches.splice(nWhichIndexToRemove, 1);  
    } else {
      oGbThis.aSelectedToBranches.forEach(function (oVehicalData: any, nIndex: number) {
        if (oVehicalData.Code === sAreaRowId) { nWhichIndexToRemove = nIndex; }
      });
      oGbThis.aSelectedToArea.splice(nWhichIndexToRemove, 1);  
    }  
  },
  getReportSpParameters: function(): any {
         let aSelectedVehical: string[] = [];

    let aSelectedFromBranches: string[] = [], 
    
    aSelectedToBranches: string[] = [],
      oInputParms: any = {
        // sFromDate: oGbThis.sFromDate, 
        // sToDate: oGbThis.sToDate,

        sArea:oGbThis.aSelectedVehical.join(), 


        // sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sFromBranches: '',
        // sToBranches: ''
      };

    oGbThis.aSelectedFromBranches.forEach( function(oBranchData: any, nIndex: number) { 
      aSelectedFromBranches.push(oBranchData.Code);
    });    

    oGbThis.aSelectedToBranches.forEach( function(oBranchData: any, nIndex: number) {
        aSelectedToBranches.push(oBranchData.Code);
    });    
    
    oGbThis.aSelectedVehical.forEach( function(oBranchData: any, nIndex: number) {
        aSelectedVehical.push(oBranchData.Code);
    }); 
    oInputParms.sFromBranches = aSelectedFromBranches.join();
    // oInputParms.sToBranches = aSelectedToBranches.join();
     oInputParms.sVehical = oGbThis.aSelectedVehical.join();

    return oInputParms;
  }
}
