import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';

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
import { ColDef, GridReadyEvent , ICellRendererParams, RowHeightParams } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { BaseBranch, Ledgers, SiteBranch,ColumnDrilldownSpec } from 'src/app/domain/global/global-domain-models';
import { ViewEncapsulation } from '@angular/core';
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';   
let sGbReportName = 'profit_loss';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-profitandlossreport',
  templateUrl: './profitandlossreport.component.html',
  styleUrls: ['./profitandlossreport.component.css'],
  encapsulation: ViewEncapsulation.None
})

export class ProfitLossComponent implements OnInit {
  _activeType: string;

 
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

	@ViewChildren('iconSelectAllLedgers,iconSelectAllBranches,iconSelectAllCurrency', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;
	@ViewChild('agGrid') agGrid!: AgGridAngular;    

	lPageDataLoaded: Promise<boolean>;
	nComboSetupStage: number = 0;  
	sDebugInfo: string = "";
	nTestCounter: number = 1;
  defaultColDef = {
    flex: 1,
    resizable: true
  };
  gridApi: any;
  gridApiLeft: any;
gridApiRight: any;
  rowData: any[] = [];
	oAppVariables: any = {};
	oAppDataLists: any = {};	
	oLogisticSessionData: LogisticSessionData	= this.oLocalStorageService.getSessionData();
   FinalColor: string = ''; 
	sFromDate: String = '';
	sToDate: String = '';

	aSelectedPayTypes: String[] = [];
  sReportType: String[] = [];


	aSelectedLedgers: Ledgers[] = [];
  aSelectedCurrency: Ledgers[] = [];
	aSelectedBranches: SiteBranch[] = [];

 

  lIsSelectAllBranches: boolean = false;
	
	lIsSelectAllLedgers: boolean = false;
	lIsSelectAllCurrency: boolean = false;
	
	lUseAllData: boolean = false;
	lUseAllDataDisabled: boolean = true;
  totalIncome:Number =0;
  totalExpenses:Number =0;
FinalOutPut : String='';
	// agGrid related model data
	oDefaultColDefLeft: ColDef = {};
  oDefaultColDefRight: ColDef = {};
	aColumnDefsLeft: ColDef[] = [];
  aColumnDefsRight: ColDef[] = [];
	aReportDataResultLeft: any[] = [];
aReportDataResultRight: any[] = [];
  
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
    oGbThis.getPayableOutstandingPageData(); 
  }
  
  getRowStyle(params: any) {

    const level = params.data?.Level;
  
    
    if (level === 1) {
      return {
        backgroundColor: '#d9e2f3',   // light blue
        fontWeight: 'bold'
      };
    }
  
    
    if (level === 2) {
      return {
        backgroundColor: '#fff2cc',   // light yellow
        fontWeight: '500'
      };
    }
  
    
    if (level === 3) {
      return {
        backgroundColor: '#f9f9f9'
      };
    }
  
    return null;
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

  getPayableOutstandingPageData(): void {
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
      
			
			oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
			ManageStandard.setup();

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

        case 'SelectAllBranchesForReports': 
        
        oGbThis.aSelectedBranches = aSelectedRecords;
     oGbThis.lIsSelectAllBranches = false;
     
      break;

      case 'SelectAllCurrencyForReports': 
        
      oGbThis.aSelectedCurrency = aSelectedRecords;
   oGbThis.lIsSelectAllCurrency = false;
   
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

  onChangeSelectAllCurrencyCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;
    
   
      if (oGbThis.lIsSelectAllCurrency) {
      
        oGbThis.aSelectedCurrency = JSON.parse(JSON.stringify(oGbThis.aGbAllCurrency));
      } else {
        oGbThis.aSelectedCurrency = [];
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

  removeClickedCurrency(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedCurrency(sBranchRowId, sWhichBranchList);
  }



onGridReadyLeft(params) {
  oGbThis.gridApiLeft = params.api;
}

onGridReadyRight(params) {
  oGbThis.gridApiRight = params.api;
}
 

 flattenData(type:string) {
const finalType = type || this._activeType || 'LEFT';

    const rows: any[] = [];
  
    const pushChildren = (nodes: any[]) => {
      nodes.forEach(node => {
  
        rows.push(node);
  
        // show children only if expanded
        if (node.expanded && node.children?.length) {
          pushChildren(node.children);
        }
  
      });
    };
  
    if (finalType === 'RIGHT') {
    pushChildren(this.aReportDataResultRight);
  } else {
    pushChildren(this.aReportDataResultLeft);
  }
    return rows;
  }
  buildHierarchy(data: any[]) {

    const roots: any[] = [];
  
    // Separate levels first (very important)
    const level1 = data.filter(x => Number(x.Level) === 1);
    const level2 = data.filter(x => Number(x.Level) === 2);
    const level3 = data.filter(x => Number(x.Level) === 3);
    const level4 = data.filter(x => Number(x.Level) === 4);
    // ----------------------------------
    // STEP 1: Prepare Level-2 nodes
    // ----------------------------------
   
   
level3.forEach(l3 => {
      l3.expanded = false;
      l3.children = [];
  
      const mainId = l3.ParentLevel3;
  
      const ledgers = level4.filter(l4 => l4.ParentLevel3 === mainId);
  
      l3.children.push(...ledgers);
    });

    level2.forEach(l2 => {
      l2.expanded = false;
      l2.children = [];
  
      const mainId = l2.ParentLevel2;
  
      const ledgers = level3.filter(l3 => l3.ParentLevel2 === mainId);
  
      l2.children.push(...ledgers);
    });
  
    
  
    // ----------------------------------
    // STEP 3: Attach Level-2 to Level-1
    // ----------------------------------
    level1.forEach(l1 => {
  
      l1.expanded = false;
      l1.children = [];
  
      const mainId = l1.ParentLevel1;
  
      const ledgers = level2.filter(l2 => l2.ParentLevel1 === mainId);
  
      l1.children.push(...ledgers);
  
      roots.push(l1);
    });
  
    return roots;
  }
 
  getRowHeight(params: RowHeightParams) {
    return params.data?.isChild ? 35 : 45;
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
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;
    
    aPayTypeDropdownList.forEach( function(oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete,1);
    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;    
  
    oGbThis.oDefaultColDefLeft = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,           
      minWidth: 150,
      flex: 1
    };   
    
     oGbThis.oDefaultColDefRight = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,           
      minWidth: 150,
      flex: 1
    }; 
	
	  // get dynamic columns
oGbThis.aColumnDefsLeft = this.prepareColumnDefs('LEFT');
oGbThis.aColumnDefsRight = this.prepareColumnDefs('RIGHT');

    
},
 prepareColumnDefs(type: 'LEFT' | 'RIGHT') {
  return oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations.map(col => {

    const newCol = { ...col };

    // ============================
    // ✅ CELL RENDERER (EXPAND ICON)
    // ============================
    if (col.columnDrilldownSpec?.navigateType === 'expandable') {

     newCol.cellRenderer = (params: any) => {

  const spec = col.columnDrilldownSpec;

  if (spec?.navigateType === 'expandable') {
    if (!params.data?.children) return params.value;

    const icon = params.data.expanded ? '-' : '+';

    return `<span style="cursor:pointer;font-weight:600;">
              ${icon} ${params.value}
            </span>`;
  }

  if (spec) {
    return `<a class="ag-drilldown-link">
              ${params.value ?? ''}
            </a>`;
  }

  return params.value;
};
    }

    
    // ============================
    // ✅ CLICK HANDLER (COMMON)
    // ============================
    if (col.columnDrilldownSpec) {

      newCol.onCellClicked = (params: any) => {

        const spec = col.columnDrilldownSpec;

        // --------------------------------
        // ✅ EXPAND LOGIC
        // --------------------------------
        if (spec.navigateType === 'expandable') {

          if (!params.data?.children) return;

          params.data.expanded = !params.data.expanded;

          if (type === 'LEFT') {
            oGbThis.gridApiLeft.setRowData(oGbThis.flattenData('LEFT'));
          } else {
            oGbThis.gridApiRight.setRowData(oGbThis.flattenData('RIGHT'));
          }

          return; // 🔥 IMPORTANT: stop further execution
        }

        // --------------------------------
        // ✅ DRILLDOWN LOGIC (YOUR FUNCTION INLINE)
        // --------------------------------
        let sEntityRowId = params.data[spec.entityRowIdField];
        let sEntityDocId = params.data[spec.entityDocIdField];

        let routeMap: { [key: string]: string } = {};
        GlobalDomainUtilityService.extractRoutesFromRouter(
          oGbThis.oRouter.config,
          routeMap
        );

        let sRoutePath: string =
          routeMap[spec.navigateTag] || spec.navigateTag;

        console.log(
          `Click Event: Field=${params.colDef.field}, RowId=${sEntityRowId}`
        );

        if (spec.navigateType === 'dialog') {

          const dialog = GlobalDomainUtilityService;
          const component =
            GlobalDomainUtilityService[spec.navigateTag];

          if (component && dialog) {
            const dialogConfig = new MatDialogConfig();
            dialogConfig.autoFocus = false;
            dialogConfig.panelClass = 'custom-dialog-container';
            dialogConfig.data = { ID: sEntityRowId };

            //dialog.open(component, dialogConfig);
          } else {
            console.error('Dialog/component missing');
          }

        } else {

          const sUrlPath: string = oGbThis.oRouter.serializeUrl(
            oGbThis.oRouter.createUrlTree([sRoutePath], {
              queryParams: {
                LegacySessionId: oGbThis.sGbLegacySessionId,
                EntityRowId: sEntityRowId,
              },
            })
          );

          const basePath = window.location.pathname
            .split('/')
            .slice(0, -1)
            .join('/');

          const fullUrl = window.location.origin + basePath + sUrlPath;

          window.open(fullUrl, '_blank');
        }
      };
    }

    return newCol;
  });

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
  removeClickedCurrency: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
	 
    
      console.log('removeClickedCurrency() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedCurrency.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedCurrency);
      oGbThis.aSelectedCurrency.splice(nWhichIndexToRemove, 1);
     
      oGbThis.lIsSelectAllCurrency=false
      console.log('removeClickedCurrency() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedCurrency.length)

      
  },
  getIndexOfBranchRowId: function(sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove:number = -1;    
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
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefsLeft),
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
        aLocalResult=oGbThis.buildHierarchy(aLocalResult);
        
        oGbThis.aReportDataResultLeft = aLocalResult;
        nResultSize = aLocalResult.length;
       
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);

        console.log(new Date() + "Debug 04 data is assigned to AG grid control");        
      }
    });
    let sqlParams = JSON.parse(oDataInPackets.ReportSqlParameters);


sqlParams.sGroup = 'E';   

oDataInPackets.ReportSqlParameters = JSON.stringify(sqlParams);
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
        aLocalResult=oGbThis.buildHierarchy(aLocalResult);
        
        oGbThis.aReportDataResultRight = aLocalResult;
         oGbThis.totalExpenses = oGbThis.aReportDataResultRight
  .filter(d => d.Level === 1)
  .reduce((sum, item) => {
    const amt = Number(item.amount) || 0;
    return sum + (item.amount_type === 'Dr' ? -amt : amt);
  }, 0);
   oGbThis.totalIncome = oGbThis.aReportDataResultLeft
  .filter(d => d.Level === 1)
  .reduce((sum, item) => {
    const amt = Number(item.amount) || 0;
    return sum + (item.amount_type === 'Dr' ? -amt : amt);
  }, 0);
        nResultSize = aLocalResult.length;
      

const diff = oGbThis.totalIncome - oGbThis.totalExpenses;

if (diff > 0) {
  oGbThis.FinalOutPut = "  Profit Transfer : " + diff;
  oGbThis.FinalColor = '#2e7d32'; // 
} else {
  oGbThis.FinalOutPut = "   Loss Transfer : " + Math.abs(diff);
  oGbThis.FinalColor = '#c62828'; // 
}
       const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);

        console.log(new Date() + "Debug 04 data is assigned to AG grid control");        
      }
    });
  },  
  
  handleCsvExport(): void {   
    let sContext: string = 'getGridReportWrapperResult', nColumnLen: number = oGbThis.aColumnDefsLeft.length,
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
        ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefsLeft),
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
  getReportSqlParameters: function(): any {
    let aSelectedLedgers: string[] = [],aSelectedBranch: string[] = [],
      oInputParms: any = {
        sToDate: oGbThis.sToDate, 	
        sFromDate: oGbThis.sFromDate,
        sGroup:'I',
        sBranch:''
        
      };		
	 
     

       oGbThis.aSelectedBranches.forEach( function(oLedgersData: any, nIndex: number) {
        aSelectedBranch.push(oLedgersData.Code);
    }); 
       oInputParms.sBranch = aSelectedBranch.join();

       

    return oInputParms;  
  }
}