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
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'recieveableoutstanding_bd';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-recievableoutstanding-bd',
  templateUrl: './recievableoutstanding-bd.component.html',
  styleUrls: ['./recievableoutstanding-bd.component.css']
})
export class RecievableoutstandingBdComponent implements OnInit {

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
    private oWaitDialogService: WaitDialogService) { }

  @ViewChildren('iconBillingParty', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
  aSelectedBillingParty: ObjectReference[] = [];
  lSelectAllBillingParty: boolean = false;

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
    oGbThis.getRecieveableOutstandingBd();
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

  removeClickedBranch(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedBranch(sBranchRowId, sWhichBranchList);
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
  }

  getRecieveableOutstandingBd(): void {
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

      oGbThis.lUseAllDataDisabled =
        UtilityService.isUserInAccessClasses(oGbThis.oLogisticSessionData,
          oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']) ? false : true;
      oGbThis.aGbAllSiteBranches = JSON.parse(oApiResponse.DataOutPackets["AllSiteBranches"]);

      oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
      ManageStandard.setup();
      oGbThis.onClickRunReport(1);
      console.log('getBookingRegisterPageData() 01 Page load data keys = [' + Object.keys(oApiResponse.DataOutPackets) +
        '] Controlling / site branches = [' + oGbThis.aGbAllControllingBranches.length + ' / ' + oGbThis.aGbAllSiteBranches.length + ']' +
        ' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');
    });

  }

  private buildReceivableRows(raw: any[]): any[] {
    const groups = new Map<string, any>();

    for (const r of raw || []) {
      const ref = String(r['Ref. No.'] ?? '').trim();
      if (ref === 'Total :') { continue; }   // CHANGE 1: Total row is for the export only; the grid builds its own pinned Total
      const srl = r['Srl No'] ?? r.Srl ?? '';   // CHANGE 2: SP returns 'Srl No'
      const key = ref || `__row_${srl}`;
      const billing = Number(r.Billing) || 0;
      const adjusted = Number(r.Adjusted) || 0;

      let g = groups.get(key);
      if (!g) {
        g = {
          'Srl No': srl, 'Srl': srl, 'Date': r.Date, 'Bill No': '',
          'Particulars': r.Particulars || '', 'Ref. No.': ref,
          'Billing': 0, 'Adjusted': 0, 'Outstanding': 0, '_lines': [] as any[]
        };
        groups.set(key, g);
      }

      g['Billing'] += billing;
      g['Adjusted'] += adjusted;
      g['Outstanding'] = Number(r.Outstanding) || 0;   // SP is ordered, last line = closing balance

      g['_lines'].push({
        date: r.Date,
        billNo: r['Bill No'] || '',
        particulars: r.Particulars || '',
        billing, adjusted,
        outstanding: Number(r.Outstanding) || 0,
        payMode: r['Mode of Pay'] || ''
      });
    }
    return Array.from(groups.values());
  }

  private buildReceivableTotal(rows: any[]): any {
    const sum = (k: string) => rows.reduce((s, r) => s + (Number(r[k]) || 0), 0);
    const billing = sum('Billing'), adjusted = sum('Adjusted'), outstanding = sum('Outstanding');
    return {
      'Ref. No.': 'Total :', 'Billing': billing, 'Adjusted': adjusted, 'Outstanding': outstanding,
      '_lines': [{ date: '', billNo: '', particulars: '', billing, adjusted, outstanding, payMode: '' }]
    };
  }

  // renderStack stays exactly as it is

  private stackFor(p: any, textFn: (l: any, i: number) => any,
    opts: { right?: boolean; center?: boolean } = {}): HTMLElement {
    const lines: any[] = p.data?._lines || [];
    return this.renderStack(
      lines.map((l, i) => ({ t: textFn(l, i) })),
      !!opts.right,
      !!opts.center);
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
      case 'SelectBillingPartyReports':
        oGbThis.aSelectedBillingParty = UtilityService.extractObjectRefernceList(aSelectedRecords);
        break;

    }
    console.log('comboDialogCloseCallBack() ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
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

  private amountOrBlank(v: any): string {
    return Number(v) ? this.formatPayableAmount(v) : '';
  }

  private formatPayableAmount(value: any): string {
    const amount = Number(value);

    if (!Number.isFinite(amount)) {
      return '0.00';
    }

    return amount.toLocaleString('en-IN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }


  private renderStack(items: { t: any; sub?: string }[], alignRight = false, center = false): HTMLElement {
    const wrap = document.createElement('div');
    wrap.className = 'payable-outstanding-cell' + (alignRight ? ' payable-right' : '');
    if (center) {
      wrap.style.width = '100%';
      wrap.style.textAlign = 'center';
    }
    items.forEach(it => {
      const line = document.createElement('div');
      line.className = 'payable-outstanding-primary';
      if (center) {
        line.style.textAlign = 'center';   // overrides any right-align rule on the line itself
      }
      line.textContent = it.t === null || it.t === undefined || it.t === '' ? '\u00A0' : String(it.t);
      wrap.appendChild(line);
      if (it.sub !== undefined) {
        const s = document.createElement('div');
        s.className = 'payable-outstanding-secondary';
        if (center) {
          s.style.textAlign = 'center';
        }
        s.textContent = it.sub ? it.sub : '\u00A0';
        wrap.appendChild(s);
      }
    });
    return wrap;
  }

  private fmtDate(v: any): string {
    if (!v) return '';
    const m = String(v).match(/^(\d{4})-(\d{2})-(\d{2})/);
    return m ? `${m[3]}-${m[2]}-${m[1]}` : String(v);
  }

}
ManageStandard = {
  setup: function (): void {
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

    oGbThis.aColumnDefs = [
      {
        headerName: 'Srl No', field: 'Srl No', colId: 'SrlNo', minWidth: 90, autoHeight: true,
        valueGetter: (p: any) => p.data?.['Srl No'],
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l, i) => i === 0 ? p.value : '')
      },
      {
        headerName: 'Date', field: 'Date', minWidth: 150, autoHeight: true,
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l) => oGbThis.fmtDate(l.date))
      },
      {
        headerName: 'Bill No', field: 'Bill No', minWidth: 130, autoHeight: true,
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l) => l.billNo)
      },
      {
        headerName: 'Particulars', field: 'Particulars', minWidth: 230, autoHeight: true,
        cellRenderer: (p: any) => p.data?.['Ref. No.'] === 'Total :'
          ? oGbThis.renderStack([{ t: '' }])
          : oGbThis.stackFor(p, (l) => l.particulars)
      },
      {
        headerName: 'Ref. No.', field: 'Ref. No.', colId: 'RefNo', minWidth: 150, autoHeight: true,
        valueGetter: (p: any) => p.data?.['Ref. No.'],
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l, i) => i === 0 ? p.value : '')
      },
      {
        headerName: 'Billing', field: 'Billing', minWidth: 130, autoHeight: true,
        headerClass: 'rcv-center-header',
        cellClass: 'payable-billing rcv-center-cell',
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l) => oGbThis.amountOrBlank(l.billing), { center: true })
      },

      {
        headerName: 'Adjusted', field: 'Adjusted', minWidth: 130, autoHeight: true,
        headerClass: 'rcv-center-header',
        cellClass: 'payable-adjusted rcv-center-cell',
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l) => oGbThis.amountOrBlank(l.adjusted), { center: true })
      },

      {
        headerName: 'Outstanding', field: 'Outstanding', minWidth: 145, autoHeight: true,
        headerClass: 'rcv-center-header',
        cellClass: 'payable-outstanding rcv-center-cell',
        cellRenderer: (p: any) => oGbThis.stackFor(p, (l) => oGbThis.formatPayableAmount(l.outstanding), { center: true })
      }
    ];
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
    else if (sWhichBranchList === 'BillingParty') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedBillingParty);
      oGbThis.aSelectedBillingParty.splice(nWhichIndexToRemove, 1);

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
        aLocalResult = oApiResponse.oDataOutPackets?.Result1 || [];
        const sName = String(sGbReportName || '').toLowerCase();
        if (sGbReportName === 'payableoutstanding_bd') {
          aLocalResult = oGbThis.buildPayableRows(aLocalResult);
          oGbThis.agGrid.api.setPinnedBottomRowData([oGbThis.buildPayableTotal(aLocalResult)]);
        } else if (sName.startsWith('rec') && sName.endsWith('outstanding_bd')) {
          aLocalResult = oGbThis.buildReceivableRows(aLocalResult);
          oGbThis.agGrid.api.setPinnedBottomRowData([oGbThis.buildReceivableTotal(aLocalResult)]);
        } else {
          // other reports: make sure no stale Total row stays pinned
          oGbThis.agGrid.api.setPinnedBottomRowData([]);
        }

        oGbThis.aReportDataResult = aLocalResult;
        nResultSize = aLocalResult.length;


        setTimeout(() => {
          const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
          oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
        }, 0);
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
    let aSelectedBillingParty: string[] = [],
      oInputParms: any = {
        sFromDate: oGbThis.sFromDate,
        sToDate: oGbThis.sToDate,
        iBillingPartyRowId: '-1'
      };
    oGbThis.aSelectedBillingParty.forEach(function (oData: any, nIndex: number) {
      aSelectedBillingParty.push(oData.Code);
    });
    oInputParms.iBillingPartyRowId = aSelectedBillingParty.join();
    return oInputParms;
  }
}