import { Component, OnInit, Renderer2, ViewChild } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

// ✅ AG Grid Imports
import { ColDef, GridReadyEvent, GridApi } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-partydivisorviewlist',
  templateUrl: './partydivisorviewlist.component.html',
  styleUrls: ['./partydivisorviewlist.component.css']
})
export class PartydivisorviewlistComponent implements OnInit {

  // ✅ AG Grid references
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  private gridApi!: GridApi;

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

  // ✅ Variables
  sGbLegacySessionId: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  lIsProcessEnterKey: boolean = true;
  nNoOfEntriesLoaded: number = 0;
  oviewList: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sUmbrellaSearchText: string = '';

  // ✅ AG Grid settings
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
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
    oGbThis.getPartyDivisorListData();
  }

  // ✅ When grid is ready
  onGridReady(params: GridReadyEvent) {
    this.gridApi = params.api;

    // ✅ Resize once grid is visible
    setTimeout(() => {
      this.gridApi.sizeColumnsToFit();
    }, 200);

    // ✅ Auto-resize on window resize
    window.addEventListener('resize', () => {
      if (this.gridApi) {
        this.gridApi.sizeColumnsToFit();
      }
    });
  }

  // ✅ Navigate to entry page
  onClickGoToPartyDivisorEntry(sEntityRowId: any) {
    const sRoutePath: string = "partydivisorentry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams: {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: sEntityRowId
      },
      queryParamsHandling: null
    });
  }

  // ✅ Load data for AG Grid
  getPartyDivisorListData(): void {
    oGbThis.lPageDataLoaded = Promise.resolve(false);

    const sContext = 'executesp';
    const oInputParms: any = {
      "sUmbrellaSearchText": `%${oGbThis.sUmbrellaSearchText}%`
    };

    const oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getPartyDivisorList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    console.log('Fetching Party Divisor List Data:', oInputParms);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        const result = oApiResponse?.oDataOutPackets?.Result1 || [];

        oGbThis.rowData = result;
        oGbThis.oviewList = result;
        oGbThis.nNoOfEntriesLoaded = result.length;

        if (!result.length && oGbThis.columnDefs.length === 0) {
          oGbThis.lPageDataLoaded = Promise.resolve(true);
          return;
        }

        // ✅ Build dynamic AG Grid columns
        if (result.length > 0 && oGbThis.columnDefs.length === 0) {
          const excludeFields = ['row_id'];

          const dynamicCols: ColDef[] = Object.keys(result[0])
            .filter(key => !excludeFields.includes(key))
            .map((key) => {
              const isDate = oGbThis.isDateColumn(key);
              return {
                headerName: oGbThis.formatHeaderName(key),
                field: key,
                minWidth: 200,
                valueFormatter: isDate
                  ? (params: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                  : undefined,
              };
            });

          oGbThis.columnDefs = [
            {
              headerName: 'Action',
              field: 'edit',
              width: 100,
              minWidth: 80,
              maxWidth: 120,
              pinned: 'left',
              cellRenderer: () => `
                <span style="cursor: pointer;">
                  <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                </span>`,
              onCellClicked: (params: any) => oGbThis.onClickGoToPartyDivisorEntry(params.data?.row_id),
              sortable: false,
              filter: false,
              floatingFilter: false,
            },
            ...dynamicCols,
          ];
        }

        // ✅ Fix: Ensure full width after data is loaded
        setTimeout(() => {
          if (oGbThis.gridApi) {
            oGbThis.gridApi.sizeColumnsToFit();
          }
        }, 300);

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      }
    );
  }

  // ✅ Search function
  onSearchPartyDivisorEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getPartyDivisorListData();
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'PartyDivisorList');
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
}
