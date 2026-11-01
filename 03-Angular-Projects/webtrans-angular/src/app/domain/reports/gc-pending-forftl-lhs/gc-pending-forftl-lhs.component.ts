// import { Component, OnInit } from '@angular/core';

// @Component({
//   selector: 'app-gc-pending-forftl-lhs',
//   templateUrl: './gc-pending-forftl-lhs.component.html',
//   styleUrls: ['./gc-pending-forftl-lhs.component.css']
// })
// export class GcPendingForftlLhsComponent implements OnInit {

//   constructor() { }

//   ngOnInit(): void {
//   }

// }


import {
  Component,
  OnInit,
  Renderer2,
  ElementRef,
  ViewChild,
  ViewChildren,
  QueryList,
  AfterViewChecked
} from '@angular/core';

import { ActivatedRoute } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import {
  SearchDataSpec,
  SearchDataMode
} from 'src/app/framework/dialogs/combo-dialog-model';

import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import {
  GridReportApiContext,
  LogisticSessionData,
  ObjectReference
} from 'src/app/framework/core/core-models';

import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

// Same callback pattern as GstrreportComponent
let oGbThis: any = null;

const sGbToolsComponentId = 'LGT_TOOLS';
const sGbProcedureName = 'lgt_sp_avaiablegcforftllhs_report';

@Component({
  selector: 'app-gc-pending-forftl-lhs',
  templateUrl: './gc-pending-forftl-lhs.component.html',
  styleUrls: ['./gc-pending-forftl-lhs.component.css']
})
export class GcPendingForftlLhsComponent
  implements OnInit, AfterViewChecked {

  @ViewChildren('iconSelectAllBranches', { read: ElementRef })
  aComboDlgControls!: QueryList<ElementRef>;

  @ViewChild('agGrid')
  agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);

  nComboSetupStage: number = 0;
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData =
    this.oLocalStorageService.getSessionData();

  oReportConfigMetaData: any = {
    Title: 'GC Pending for FTL LHS'
  };

  // Filters
  aSelectedBranches: ObjectReference[] = [];
  sGcNos: string = '';

  // AG Grid
  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 130,
    flex: 0
  };

  aColumnDefs: ColDef[] = [];
  aReportDataResult: any[] = [];
  lReportLoaded: boolean = false;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  // ------------------------------------------------------------
  // Lifecycle
  // ------------------------------------------------------------

  ngOnInit(): void {
    oGbThis = this;

    this.oActivatedRoute.queryParams.subscribe(params => {
      this.sGbLegacySessionId = params['LegacySessionId'];
    });

    this.getReportResultDataList();
  }

  ngAfterViewChecked(): void {
    oGbThis = this;

    if (this.nComboSetupStage >= 1) {
      return;
    }

    if (!this.aComboDlgControls ||
        this.aComboDlgControls.length === 0) {
      return;
    }

    // Prevent duplicate combo-dialog initialization.
    this.nComboSetupStage = 1;

    try {
      this.oComboDialogService.subscribeComboDialogs(
        this.aComboDlgControls,
        this.comboDialogFilterCallBack,
        this.comboDialogCloseCallBack,
        this.oRenderer,
        this.comboDialogSetupDoneCallBack,
        this.comboDialogResetValueCallBack
      );
    } catch (error) {
      console.error(
        'ComboDialogService initialization failed:',
        error
      );

      this.nComboSetupStage = 0;
    }
  }

  // ------------------------------------------------------------
  // Combo dialog callbacks
  // ------------------------------------------------------------

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
  }

  comboDialogFilterCallBack(
    oSearchDataSpec: SearchDataSpec
  ): SearchDataSpec {
    return oSearchDataSpec;
  }

  comboDialogResetValueCallBack(
    sSearchDataConfigId: string,
    sFieldName: string
  ): any {
    if (sSearchDataConfigId === 'SelectAllBranchesForReports') {
      oGbThis.aSelectedBranches = [];
    }

    return {};
  }

  comboDialogCloseCallBack(
    sSearchDataConfigId: string,
    sButton: string,
    aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode,
    sCoreElementId: string
  ): void {

    if (!aSelectedRecords || aSelectedRecords.length < 1) {
      return;
    }

    switch (sSearchDataConfigId) {
      case 'SelectAllBranchesForReports':

        // Add selected branches without duplicates.
        aSelectedRecords.forEach((oRecord: ObjectReference) => {
          const lExists = oGbThis.aSelectedBranches.some(
            (oBranch: ObjectReference) =>
              oBranch.Code === oRecord.Code
          );

          if (!lExists) {
            oGbThis.aSelectedBranches.push(oRecord);
          }
        });

        break;

      default:
        break;
    }
  }

  // ------------------------------------------------------------
  // Filter events
  // ------------------------------------------------------------

  removeClickedBranches(
    sBranchRowId: string,
    sWhichBranchList: string
  ): void {
    this.aSelectedBranches = this.aSelectedBranches.filter(
      (oBranch: ObjectReference) =>
        oBranch.Code !== sBranchRowId
    );
  }

  // onClickRunReport(nRunContext: number): void {
  //   if (nRunContext === GridReportApiContext.RunReportOnly) {
  //     this.getReportResultDataList();
  //   } else {
  //     this.handleCsvExport();
  //   }
  // }
  
onClickRunReport(nRunContext: number): void {
  if (nRunContext === 1) {
    // Search: execute the stored procedure and refresh the grid.
    this.getReportResultDataList();
  } else if (nRunContext === 2) {
    // Export: export the report data to CSV.
    this.handleCsvExport();
  }
}


  // ------------------------------------------------------------
  // Stored procedure parameters
  // ------------------------------------------------------------

  getReportSqlParameters(): any {
    return {
      sBranchRowIds: (this.aSelectedBranches || [])
        .map((oBranch: ObjectReference) => oBranch.Code)
        .join(','),

      // Pass comma-separated GC numbers to the stored procedure.
      sGcNos: (this.sGcNos || '').trim()
    };
  }

  // ------------------------------------------------------------
  // Execute report
  // ------------------------------------------------------------

  getReportResultDataList(): void {
    const oInputParms: any = this.getReportSqlParameters();

    const oDataInPackets: any = {
      ProcedureName: sGbProcedureName,
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'true'
    };

    this.lReportLoaded = false;

    this.oRestApiService.getPostApiResponse(
      sGbToolsComponentId,
      'executesp',
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const nStatusCode: number = oApiResponse.Result;

        if (nStatusCode < 0) {
          this.lReportLoaded = true;

          const sStatusMsg =
            'Error occurred while running GC Pending for FTL LHS report: '
            + oApiResponse.ErrorMsg;

          this.oComboDialogService.openConfirmDialog(
            'Error',
            'Report Run Status',
            sStatusMsg,
            ['ok'],
            () => { }
          );

          return;
        }

        const aLocalResult: any[] =
          oApiResponse.oDataOutPackets?.Result1 || [];

        this.aReportDataResult = aLocalResult;
        this.lReportLoaded = true;

        if (!aLocalResult.length) {
          this.aColumnDefs = [];
          return;
        }

        this.aColumnDefs = this.getDynamicColumnDefs(
          aLocalResult[0]
        );

        // Auto-size columns after the grid receives its data.
        setTimeout(() => {
          if (this.agGrid && this.agGrid.columnApi) {
            const aAllCols: string[] =
              this.agGrid.columnApi.getAllColumns()
                ?.map((oColumn: any) => oColumn.getColId()) || [];

            if (aAllCols.length) {
              this.agGrid.columnApi.autoSizeColumns(
                aAllCols,
                false
              );
            }
          }
        }, 200);
      }
    );
  }

  // ------------------------------------------------------------
  // Dynamic grid columns
  // ------------------------------------------------------------

  getDynamicColumnDefs(oFirstRecord: any): ColDef[] {
const aExcludeFields: string[] = ['row_id', 'Code', 'code'];
    const aIndexFieldNames: string[] = [
      'srno',
      'sno',
      'serialno',
      'rowno',
      'rownum'
    ];

    return Object.keys(oFirstRecord || {})
      .filter((sKey: string) => {
        const sNormalizedKey = sKey
          .toLowerCase()
          .replace(/[^a-z0-9]/g, '');

        return !aExcludeFields.includes(sKey)
          && !aIndexFieldNames.includes(sNormalizedKey);
      })
      .map((sKey: string): ColDef => {
        const lIsDate = this.isDateColumn(sKey);
        const lIsNumber =
          typeof oFirstRecord[sKey] === 'number';

        return {
          headerName: this.formatHeaderName(sKey),
          field: sKey,
          maxWidth: 320,
          type: lIsNumber ? 'numericColumn' : undefined,
          valueFormatter: lIsDate
            ? (params: any) =>
                this.formatDisplayDate(params.value)
            : undefined
        };
      });
  }

  // ------------------------------------------------------------
  // Export
  // ------------------------------------------------------------

  handleCsvExport(): void {
    this.oRafaiMimetypeHandlar.exportToCSV(
      this.aReportDataResult,
      'GcPendingForftlLhs'
    );
  }

  // ------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------

  formatHeaderName(sKey: string): string {
    return sKey
      .replace(/[_-]+/g, ' ')
      .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
      .replace(/\b[a-z]/g, (sChar: string) =>
        sChar.toUpperCase()
      );
  }

  isDateColumn(sKey: string): boolean {
    return this.oRafaiOrmWrapper.isDateColumn(sKey);
  }

  formatDisplayDate(dDate: any): string {
    return this.oRafaiOrmWrapper.formatDisplayDate(dDate);
  }
}
