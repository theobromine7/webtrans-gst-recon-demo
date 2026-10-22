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
import { ColDef, GridReadyEvent, ICellRendererParams, RowHeightParams } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { BaseBranch, Ledgers, SiteBranch, ColumnDrilldownSpec } from 'src/app/domain/global/global-domain-models';
import { ViewEncapsulation } from '@angular/core';
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';
import jsPDF from 'jspdf';
import autoTable from 'jspdf-autotable';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'general_ledger';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-generalledger',
  templateUrl: './generalledger.component.html',
  styleUrls: ['./generalledger.component.css'],
  encapsulation: ViewEncapsulation.None
})

export class GeneralLedgerComponent implements OnInit {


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

  @ViewChildren('iconSelectAllLedgers,iconSelectAllBranches,iconSelectAllCurrency', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
  rowData: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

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
    oGbThis.getPayableOutstandingPageData();
  }

   downloadPDF(): void {

    if (!oGbThis.aReportDataResult || oGbThis.aReportDataResult.length === 0) {
      console.log("No data found");
      return;
    }

    const pdf = new jsPDF({
      orientation: 'landscape',
      unit: 'mm',
      format: 'a4'
    });

    // Columns from AG Grid
    const columns = oGbThis.aColumnDefs.map((col: any) => {
      return {
        header: col.headerName,
        dataKey: col.field
      };
    });

    // Rows from API data
    const rows = oGbThis.aReportDataResult.map((row: any) => {

      let obj: any = {};

      oGbThis.aColumnDefs.forEach((col: any) => {

        let value = row[col.field];

        if (value === undefined || value === null)
          value = '';

        obj[col.field] = value;

      });

      return obj;

    });

    const fromDate = oGbThis.sFromDate ? String(oGbThis.sFromDate) : 'N/A';
    const toDate = oGbThis.sToDate ? String(oGbThis.sToDate) : 'N/A';
    const selectedLedgerText = oGbThis.aSelectedLedgers && oGbThis.aSelectedLedgers.length > 0
      ? oGbThis.aSelectedLedgers
        .map((ledger: any) => {
          return ledger.Text
            || ledger.Name
            || ledger.LedgerName
            || ledger.Description
            || '';
        })
        .filter((x: string) => x)
        .join(', ')
      : 'All';

    autoTable(pdf, {

      columns: columns,

      body: rows,

      startY: 35,

      theme: 'grid',

      styles: {
        fontSize: 6,
        cellPadding: 2
      },

      headStyles: {
        fontSize: 7
      },

      margin: {
        top: 10,
        left: 5,
        right: 5
      },

      // THIS CREATES MULTIPLE PAGES
      pageBreak: 'auto',

      // repeat header on every page
      showHead: 'everyPage',

      didDrawPage: (data: any) => {

        if (data.pageNumber === 1) {

          pdf.setFontSize(10);
          pdf.setFont('helvetica', 'bold');
          pdf.text('General Ledger Report', 5, 8);

          pdf.setFontSize(8);
          pdf.setFont('helvetica', 'normal');

          let headerText =
            `From Date: ${fromDate}     To Date: ${toDate}`;

          pdf.text(headerText, 5, 16);


          // Ledger name
          const ledgerText =
            `Ledger: ${selectedLedgerText}`;

          pdf.text(ledgerText, 5, 22);

        }

      }

    });

    pdf.save(`General_Ledger_Report_${fromDate}_to_${toDate}.pdf`);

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

  getPayableOutstandingPageData(): void {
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
      oGbThis.aGbAllLedgers = JSON.parse(oApiResponse.DataOutPackets["AllLedgers"]);
      oGbThis.aGbAllBranches = JSON.parse(oApiResponse.DataOutPackets["AllSiteBranches"]);




      oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
      ManageStandard.setup();

      console.log('getBookingRegisterPageData() 01 Page load data keys = [' + Object.keys(oApiResponse.DataOutPackets) +
        '] Controlling / site branches = [' + oGbThis.aGbAllLedgers.length + ']' +
        ' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');
    });
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData, sWhichBranchType: string = '';

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectAllLedgerForGL':
        oSearchDataSpec.CustomSearchParms['sLedgerType'] = '';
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

      case 'SelectAllLedgerForGL':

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

    if (sTargetId === 'SelectAllLedgerForGL') {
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

  onGridReady(params: GridReadyEvent) {

    oGbThis.gridApi = params.api;
    oGbThis.rowData = oGbThis.flattenData();
  }

  flattenData() {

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

    pushChildren(oGbThis.aReportDataResult);

    return rows;
  }

  buildHierarchy(data: any[]) {

    const roots: any[] = [];

    // Separate levels first (very important)
    const level1 = data.filter(x => Number(x.Level) === 1);
    const level2 = data.filter(x => Number(x.Level) === 2);
    const level3 = data.filter(x => Number(x.Level) === 3);

    // ----------------------------------
    // STEP 1: Prepare Level-2 nodes
    // ----------------------------------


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

    // get dynamic columns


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
  removeClickedCurrency: function (sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;


    console.log('removeClickedCurrency() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedCurrency.length)

    nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedCurrency);
    oGbThis.aSelectedCurrency.splice(nWhichIndexToRemove, 1);

    oGbThis.lIsSelectAllCurrency = false
    console.log('removeClickedCurrency() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedCurrency.length)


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
    let aSelectedLedgers: string[] = [], aSelectedBranch: string[] = [], aSelectedCurrency: string[] = [],
      oInputParms: any = {
        sToDate: oGbThis.sToDate,
        sFromDate: oGbThis.sFromDate,
        sLedger: '',
        sBranch: ''

      };

    oGbThis.aSelectedLedgers.forEach(function (oLedgersData: any, nIndex: number) {
      aSelectedLedgers.push(oLedgersData.Code);
    });
    oInputParms.sLedger = aSelectedLedgers.join();		// '368437135,100001077,268436502';



    oGbThis.aSelectedBranches.forEach(function (oLedgersData: any, nIndex: number) {
      aSelectedBranch.push(oLedgersData.Code);
    });
    oInputParms.sBranch = aSelectedBranch.join();



    return oInputParms;
  }
}