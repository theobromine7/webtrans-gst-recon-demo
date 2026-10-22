import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { GridReportParameters, GridReportApiContext } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'tds_report';

let ManageStandard: any = {};

@Component({
  selector: 'app-tds-report',
  templateUrl: './tds-report.component.html',
  styleUrls: ['./tds-report.component.css']
})
export class TdsReportComponent implements OnInit {

  constructor(
      private oActivatedRoute: ActivatedRoute,
      private oRouter: Router,
      public oRestApiService: RestApiService,
      private oComboDialogService: ComboDialogService
    ) { }

    @ViewChild('agGrid') agGrid!: AgGridAngular;

    lPageDataLoaded: Promise<boolean>;
    sDebugInfo: string = "";
    sGbLegacySessionId: string = '';

    oAppVariables: any = {};
    oAppDataLists: any = {};

    // Report filters (yyyy-MM-dd text exactly as produced by <input type="date">, so no timezone shift)
    sFromDate: string = '';
    sToDate: string = '';

    lUseAllData: boolean = false;

    // UI state
    lReportRunOnce: boolean = false;
    sNoRecordsMsg: string = '';

    // summary strip shown above the grid
    nSummaryCount: number = 0;
    sSummaryNetAmt: string = '0.00';
    sSummaryTdsAmt: string = '0.00';

    // agGrid related model data
    oDefaultColDef: ColDef = {};
    aColumnDefs: ColDef[] = [];
    aConfigColumnDefs: any[] = [];   // plain column config from database, used for CSV export
    aReportDataResult: any[] = [];

    /* Report configuration as retrived from database */
    oReportConfigMetaData: any = {};

    ngOnInit(): void {
      oGbThis = this;
      oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
        oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      });

      /* No default dates: the user selects From Date and To Date and clicks Search */
      oGbThis.getTdsReportPageData();
    }

    getTdsReportPageData(): void {
      let sContext = 'getGridReportPageData',
        oDataInPackets: any = {
          "ReportName": sGbReportName,
          "AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES",
          "AppListRefNames": "LR_PAYMENT_TYPES"    // API getTdsReportPageData() reads this key, request fails if it is missing
        };

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Page Load Status',
            "Error occured during page load {0} ".replace('{0}', oApiResponse.ErrorMsg), ['ok'], () => {});
          return;
        }

        /* Only keys really sent by getTdsReportPageData(): ReportConfigMetaData, AppVariables, DropdownList,
           AllSiteBranches, AllSiteArea. (Reading AllControllingBranches / AllMainGroup here crashed the page load) */
        oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);

        console.log('getTdsReportPageData() 01 Page load data keys = [' + Object.keys(oApiResponse.DataOutPackets) + ']' +
          ' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');

        ManageStandard.setup();
        oGbThis.lPageDataLoaded = Promise.resolve(true);   // show page only after config + columns are ready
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
    setup: function(): void {
      oGbThis.oDefaultColDef = {
        filter: true,
        floatingFilter: true,
        resizable: true,
        sortable: true,
        minWidth: 150,
        flex: 1
      };

      oGbThis.aConfigColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
      oGbThis.aColumnDefs = ManageStandard.decorateColumns(oGbThis.aConfigColumnDefs);
      oGbThis.aReportDataResult = [];
    },
    /* Display-only polish (date / amount formatting, alignment, widths). Column list, field names and headers still
       come from the database configuration; the plain config is what CSV export uses. */
    decorateColumns: function(aConfigCols: any[]): ColDef[] {
      const fmtDate = (oParams: any): string => {
        const sVal: string = (oParams.value === null || oParams.value === undefined) ? '' : String(oParams.value);
        const aMatch = sVal.match(/^(\d{4})-(\d{2})-(\d{2})/);       // plain text split, no Date() => no timezone shift
        return aMatch ? (aMatch[3] + '-' + aMatch[2] + '-' + aMatch[1]) : sVal;
      };
      const fmtAmt = (oParams: any): string => {
        const nVal: number = Number(oParams.value);
        return (oParams.value === null || oParams.value === undefined || isNaN(nVal)) ? '' :
          nVal.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
      };
      const fmtRate = (oParams: any): string => {
        const nVal: number = Number(oParams.value);
        return (oParams.value === null || oParams.value === undefined || isNaN(nVal)) ? '' : nVal.toFixed(2) + ' %';
      };

      return (aConfigCols || []).map((oCol: any) => {
        const oNew: any = Object.assign({}, oCol);
        switch (oCol.field) {
          case 'ReportDate': case 'MemoDate':
            oNew.valueFormatter = fmtDate; oNew.minWidth = 130; break;
          case 'VendorName':
            oNew.minWidth = 240; oNew.flex = 2; break;
          case 'NetAmt': case 'TdsAmount':
            oNew.valueFormatter = fmtAmt; oNew.type = 'rightAligned'; oNew.minWidth = 130; break;
          case 'DeductionRate':
            oNew.valueFormatter = fmtRate; oNew.type = 'rightAligned'; oNew.minWidth = 130; break;
          case 'Section': case 'CodeNo':
            oNew.minWidth = 100; break;
          default:
        }
        return oNew;
      });
    },
    formatAmount: function(nVal: number): string {
      return nVal.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    },
    validateDateRange: function(): boolean {
      let sMsg: string = '';
      const sFrom: string = (oGbThis.sFromDate || '').toString().trim(), sTo: string = (oGbThis.sToDate || '').toString().trim();

      if (sFrom === '' || sTo === '') {
        sMsg = 'Please select both From Date and To Date.';
      } else if (sFrom > sTo) {          // yyyy-MM-dd text compares correctly
        sMsg = 'From Date cannot be later than To Date.';
      }

      if (sMsg !== '') {
        oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Parameters', sMsg, ['ok'], () => {});
        return false;
      }
      return true;
    },
    getReportResultDataList(): void {
      let nStatusCode: number = 0,
        sStatusMsg: string = '', aLocalResult: any[] = [], nResultSize: number = 0;

      if (!ManageStandard.validateDateRange()) { return; }

      let sContext: string = 'getGridReportWrapperResult',
        oDataInPackets: GridReportParameters = {
          ReportName: sGbReportName,
          ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
          ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
          ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
          ReportDisplayColumns: JSON.stringify(oGbThis.aConfigColumnDefs),
          ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  // "MemoNo"
          ReportResultData: "",
          ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
        };

      console.log(new Date() + ' Debug 01 Dispatching Wrapper API call with SQL parameters ' + oDataInPackets.ReportSqlParameters);

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        nStatusCode = oApiResponse.Result;

        if (nStatusCode < 0) {
          sStatusMsg = oApiResponse.ErrorMsg;
          console.log(new Date() +
            " Debug 02 Report data fetch API got exception API Status = '{0}' Exception '{1}'"
              .replace('{0}', nStatusCode.toString()).replace('{1}', sStatusMsg));

          sStatusMsg = "Error occured during run report {0} ".replace('{0}', oApiResponse.ErrorMsg);
          oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', sStatusMsg, ['ok'], () => {});
        } else {
          /* wrapper returns the SP rows as a flat list in oDataOutPackets.Result1 */
          const oOutPackets: any = oApiResponse.oDataOutPackets || oApiResponse.OdataOutPackets || oApiResponse.ODataOutPackets || {};
          aLocalResult = oOutPackets.Result1 || [];
          nResultSize = aLocalResult.length;
          console.log(new Date() + " Debug 03 Got report #data records '{0}' assigning to AG Grid data list".replace('{0}', nResultSize.toString()));

          oGbThis.aReportDataResult = aLocalResult;
          oGbThis.lReportRunOnce = true;
          oGbThis.sNoRecordsMsg = (nResultSize < 1) ? 'No records found for the selected From Date and To Date.' : '';

          oGbThis.nSummaryCount = nResultSize;
          oGbThis.sSummaryNetAmt = ManageStandard.formatAmount(aLocalResult.reduce((n: number, o: any) => n + (Number(o.NetAmt) || 0), 0));
          oGbThis.sSummaryTdsAmt = ManageStandard.formatAmount(aLocalResult.reduce((n: number, o: any) => n + (Number(o.TdsAmount) || 0), 0));

          console.log(new Date() + " Debug 04 data is assigned to AG grid control");
        }
      });
    },
    handleCsvExport(): void {
      if (!ManageStandard.validateDateRange()) { return; }

      let sContext: string = 'getGridReportWrapperResult',
        oDataInPackets: GridReportParameters = {
          ReportName: sGbReportName,
          ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
          ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
          ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
          ReportDisplayColumns: JSON.stringify(UtilityService.cleanKeysFromDictionaryArray(oGbThis.aConfigColumnDefs, 'columnDrilldownSpec')),
          ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,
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
          oGbThis.oComboDialogService.openConfirmDialog('dummy', 'CSV Export Status', sErrMsg, ['ok'], () => {});
        }
      });
    },
    getReportSqlParameters: function(): any {
      /* lgt_sp_TdsReport has exactly two parameters: @FromDate, @ToDate (same order, same names).
         Nothing else is sent: extra keys (sUseAllData, sFromBranches ...) are not SP parameters. */
      let oInputParms: any = {
          FromDate: (oGbThis.sFromDate || '').toString().trim(),
          ToDate: (oGbThis.sToDate || '').toString().trim()
        };

      return oInputParms;
    }
  }
