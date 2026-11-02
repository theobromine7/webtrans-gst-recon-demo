import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

/* The generic executesp route, same as Route List. */
let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-lhs-rate-list',
  templateUrl: './lhs-rate-list.component.html',
  styleUrls: ['./lhs-rate-list.component.css']
})
export class LhsRateListComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  sGbLegacySessionId: string = '';
  recSearchText: string = '';
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  lPageDataLoaded: Promise<boolean>;
  sDebugInfo: string = '';

  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 150,
  };

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getRateListData();
  }

  onSearchRateEntries(oEvent: any) { oGbThis.getRateListData(); }
  onSearchClick(): void { oGbThis.getRateListData(); }
  onSearchInputChange() { oGbThis.getRateListData(); }

  onClickGoToRateEntry(sEntityRowId: any) {
    oGbThis.oRouter.navigate(['LhsRateEntry'], {
      queryParams: { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    });
  }

  getRateListData(): void {
    let sContext = 'executesp',
      oInputParms: any = {
        'sSearchText': oGbThis.recSearchText,
        'nFromBranchRowId': '-1'
      },
      oDataInPackets: any = {
        'ProcedureName': 'lgt_sp_getLhsRateList',
        'Parms': JSON.stringify(oInputParms),
        'SendSessionData': 'true'
      };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;

      if (!result.length) { oGbThis.columnDefs = []; return; }

      /* RowId drives the edit link, the *_Code columns are lookup keys - neither belongs on screen. */
      const excludeFields = ['RowId', 'FromBranch_Code', 'ToCity_Code', 'VehicleType_Code', 'RateId'];
      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key))
        .map((key) => ({
          headerName: oGbThis.formatHeaderName(key),
          field: key,
        }));

      oGbThis.columnDefs = [
        {
          headerName: 'Action',
          field: 'edit',
          width: 20,
          minWidth: 20,
          pinned: 'left',
          cellRenderer: () => `
                            <span style="cursor: pointer;">
                              <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                            </span>`,
          onCellClicked: (params) => oGbThis.onClickGoToRateEntry(params.data?.RowId),
          sortable: false,
          filter: false,
        },
        ...dynamicCols,
      ];

      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'LhsRateList');
  }
}
