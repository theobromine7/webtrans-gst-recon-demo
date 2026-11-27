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
	sFromDate: string = '';
	sToDate: string = '';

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
  totalIncome: number = 0;
  totalExpenses: number = 0;
  profitLoss: number = 0;
FinalOutPut : String='';
	// agGrid related model data
	oDefaultColDefLeft: ColDef = {};
  oDefaultColDefRight: ColDef = {};
	aColumnDefsLeft: ColDef[] = [];
  aColumnDefsRight: ColDef[] = [];
	aReportDataResultLeft: any[] = [];
  aReportDataResultRight: any[] = [];
  aReportDataResult: any[] = [];
  lHasRunReport: boolean = false;
lShowSelectedBranches: boolean = false;
  
	// agGrid related model data  

  /* Report configuration as retrived from database */
  oReportConfigMetaData: any = {}; 

  ngOnInit(): void {
    oGbThis = this;
    this.setDefaultDateRange();
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });	 
	  let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();		
    oGbThis.sReportType = 'Detail';
    oGbThis.getPayableOutstandingPageData(); 
  }

  private setDefaultDateRange(): void {
    const today = new Date();
    const oneYearAgo = new Date(today);
    oneYearAgo.setFullYear(today.getFullYear() - 1);

    // Keep the last valid February date when today is 29 February.
    if (oneYearAgo.getMonth() !== today.getMonth()) {
      oneYearAgo.setDate(0);
    }

    this.sFromDate = this.formatInputDate(oneYearAgo);
    this.sToDate = this.formatInputDate(today);
  }

  private formatInputDate(date: Date): string {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }
  
  getRowStyle(params: any) {

    const rowType = params.data?.__rowType;
    if (rowType === 'section') {
      return { backgroundColor: '#edf4fa', color: '#203854', fontWeight: '700' };
    }
    if (rowType === 'subtotal') {
      return { backgroundColor: '#f5f7fa', color: '#263d57', fontWeight: '700', borderTop: '1px solid #dbe3eb' };
    }
    if (rowType === 'result') {
      return {
        backgroundColor: params.data?.__label === 'NET LOSS' ? '#fff1f1' : '#edf8f3',
        color: params.data?.__label === 'NET LOSS' ? '#a43f3f' : '#1f765b',
        fontWeight: '800',
        borderTop: '2px solid #b8c7d6'
      };
    }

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
  oGbThis.gridApi = params.api;
  params.api.sizeColumnsToFit();
}

onGridReadyRight(params) {
  oGbThis.gridApiRight = params.api;
}
 

 flattenData(type?: string) {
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

  private getStatementField(preferredNames: string[], fallbackIndex: number): string {
    const columns = this.aColumnDefsLeft || [];
    const preferred = columns.find((column: any) => {
      const field = String(column.field || '').toLowerCase();
      const header = String(column.headerName || '').toLowerCase();
      return preferredNames.some(name => field === name || field.includes(name) || header.includes(name));
    });
    return (preferred && preferred.field) || (columns[fallbackIndex] && columns[fallbackIndex].field) || '';
  }

  private createStatementRow(rowType: string, label: string, amount?: number, amountType?: string): any {
    const row: any = { __rowType: rowType, __label: label, Level: 0 };
    const labelField = this.getStatementField(['main_group', 'particular', 'ledger_name'], 0);
    const amountField = this.getStatementField(['amount'], Math.max(0, this.aColumnDefsLeft.length - 2));
    const amountTypeField = this.getStatementField(['amount_type'], -1);

    if (labelField) row[labelField] = label;
    if (amountField && amount !== undefined) row[amountField] = Math.abs(amount);
    if (amountTypeField && amountTypeField !== amountField && amountType) row[amountTypeField] = amountType;
    return row;
  }

  rebuildStatementRows(): void {
    const incomeRows = this.flattenData('LEFT');
    const expenseRows = this.flattenData('RIGHT');
    const resultLabel = this.profitLoss < 0 ? 'NET LOSS' : 'NET PROFIT';

    this.aReportDataResult = [
      this.createStatementRow('section', 'INCOME'),
      ...incomeRows,
      this.createStatementRow('subtotal', 'TOTAL INCOME', this.totalIncome, 'Cr'),
      this.createStatementRow('section', 'EXPENSES'),
      ...expenseRows,
      this.createStatementRow('subtotal', 'TOTAL EXPENSES', this.totalExpenses, 'Dr'),
      this.createStatementRow('result', resultLabel, this.profitLoss, this.profitLoss < 0 ? 'Dr' : 'Cr')
    ];

    if (this.gridApi) {
      this.gridApi.setRowData(this.aReportDataResult);
      this.gridApi.sizeColumnsToFit();
    }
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
    if (params.data?.__rowType === 'section') return 46;
    if (params.data?.__rowType === 'subtotal' || params.data?.__rowType === 'result') return 42;
    return params.data?.isChild ? 35 : 45;
  }

  abs(value: number): number {
    return Math.abs(value);
  }

  printReport(): void {
    window.print();
  }

  onClickRunReport(nRunContext: number): void {
    let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
    //alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);

    
      if (nRunContext === 1)
        {     
      oGbThis.lHasRunReport = true;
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

  if (params.data?.__rowType) {
    return `<span class="finance-statement-label">${params.value ?? params.data.__label ?? ''}</span>`;
  }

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
        if (params.data?.__rowType) return;

        // --------------------------------
        // ✅ EXPAND LOGIC
        // --------------------------------
        if (spec.navigateType === 'expandable') {

          if (params.data?.__rowType || !params.data?.children) return;

          params.data.expanded = !params.data.expanded;
          oGbThis.rebuildStatementRows();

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
    const sContext = 'getGridReportWrapperResult';
    const baseSqlParams = ManageStandard.getReportSqlParameters();
    const createRequest = (sGroup: string, columnDefs: ColDef[]): GridReportParameters => ({
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify({ ...baseSqlParams, sGroup }),
        ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
		    ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,		  		  
        ReportDisplayColumns: JSON.stringify(columnDefs),
        ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"GcNo",		  
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      });

    const updateProfitLossSummary = (): void => {
      const diff = oGbThis.totalIncome + oGbThis.totalExpenses;
      oGbThis.profitLoss = diff;

      if (diff > 0) {
        oGbThis.FinalOutPut = 'Profit Transfer : ' + diff;
        oGbThis.FinalColor = '#2e7d32';
      } else {
        oGbThis.FinalOutPut = 'Loss Transfer : ' + Math.abs(diff);
        oGbThis.FinalColor = '#c62828';
      }
    };

    const handleError = (oApiResponse: any): boolean => {
      if (oApiResponse.Result >= 0) return false;
      const statusMsg = `Error occured during run report ${oApiResponse.ErrorMsg}`;
      oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', statusMsg, ['ok']);
      return true;
    };

    const leftRequest = createRequest('I', oGbThis.aColumnDefsLeft);
    const rightRequest = createRequest('E', oGbThis.aColumnDefsRight);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, leftRequest, true, function (oApiResponse: any) {
      if (handleError(oApiResponse)) return;

      const leftResult = oGbThis.buildHierarchy(oApiResponse.oDataOutPackets.Result1 || []);
      oGbThis.aReportDataResultLeft = leftResult;
      oGbThis.totalIncome = leftResult
        .filter((item: any) => item.Level === 1)
        .reduce((sum: number, item: any) => {
          const amount = Number(item.amount) || 0;
          return sum + (item.amount_type === 'Dr' ? -amount : amount);
        }, 0);
      updateProfitLossSummary();
      oGbThis.rebuildStatementRows();
    });

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, rightRequest, true, function (oApiResponse: any) {
      if (handleError(oApiResponse)) return;

      const rightResult = oGbThis.buildHierarchy(oApiResponse.oDataOutPackets.Result1 || []);
      oGbThis.aReportDataResultRight = rightResult;
      oGbThis.totalExpenses = rightResult
        .filter((item: any) => item.Level === 1)
        .reduce((sum: number, item: any) => {
          const amount = Number(item.amount) || 0;
          return sum + (item.amount_type === 'Dr' ? -amount : amount);
        }, 0);
      updateProfitLossSummary();
      oGbThis.rebuildStatementRows();
    });
  },  
  
  handleCsvExport(): void {   
    if (!oGbThis.gridApi || !oGbThis.aReportDataResult?.length) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'CSV Export Status',
        'Run the report before exporting the Profit and Loss statement.',
        ['ok']
      );
      return;
    }

    oGbThis.gridApi.exportDataAsCsv({
      fileName: `Profit_and_Loss_${oGbThis.sFromDate}_to_${oGbThis.sToDate}.csv`,
      allColumns: true,
      onlySelected: false,
      skipColumnGroupHeaders: false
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
