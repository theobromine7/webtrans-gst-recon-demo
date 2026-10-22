import { Component, OnInit, Renderer2, ElementRef, ViewChild } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_ASSET_TRANSFER';
let oGbThis: any = null;

@Component({
  selector: 'app-asset-transfer-viewlist',
  templateUrl: './asset-transfer-viewlist.component.html',
  styleUrls: ['./asset-transfer-viewlist.component.css']
})
export class AssetTransferViewlistComponent implements OnInit {

  // AG Grid ViewChild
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
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfEntriesLoaded: number = 0;
  oAssetList: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  Fromdate: any = '';
  Todate: any = '';

  // AG Grid Properties
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 250,
  };

  ngOnInit(): void {
    oGbThis = this;

     const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);

    // Format as 'yyyy-MM-dd'
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0'); // months are 0-indexed
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };

    oGbThis.Todate = formatDate(today);
    oGbThis.Fromdate = formatDate(sevenDaysAgo);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getAssetListData();
  }

  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getAssetListData();
  }

  GoToAssetEntry(oEvent: any, sEntityRowId: string) {
    const sCommonRoutePath: string = 'assettransferentry';

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams: {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: sEntityRowId
      },
      queryParamsHandling: null
    });
  }

  getAssetListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sContext = 'executesp';

    const oInputParms: any = {

        FromDate: oGbThis.Fromdate,
          ToDate: oGbThis.Todate,
      "sUmbrellaSearchText": `%${oGbThis.sUmbrellaSearchText}%`,
      
    };

    const oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getAssetTransferList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        const result = oApiResponse.oDataOutPackets.Result1 || [];

        oGbThis.oAssetList = result;
        oGbThis.nNoOfEntriesLoaded = result.length;
        oGbThis.rowData = result;

        // ✅ FIXED: Keep columns visible even if no records found
        if (!result.length) {
          oGbThis.rowData = [];
          oGbThis.lPageDataLoaded = Promise.resolve(true);

          // Optional: Show AG Grid overlay for "No Rows Found"
          setTimeout(() => {
            oGbThis.agGrid?.api?.showNoRowsOverlay();
          }, 100);

          return;
        } else {
          oGbThis.agGrid?.api?.hideOverlay();
        }

        const excludeFields = ['row_id'];

        const dynamicCols: ColDef[] = Object.keys(result[0])
          .filter(key => !excludeFields.includes(key))
          .map((key) => {
            const isDate = oGbThis.isDateColumn(key);
            return {
              headerName: oGbThis.formatHeaderName(key),
              field: key,
              minWidth: 250,
              valueFormatter: isDate
                ? (params: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                : undefined,
            };
          });

        // Define the full column set, starting with the Action column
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
            onCellClicked: (params: any) => oGbThis.GoToAssetEntry(null, params.data?.row_id),
            sortable: false,
            filter: false,
            floatingFilter: false,
          },
          ...dynamicCols,
        ];

        // Auto-size columns after grid is rendered
        setTimeout(() => {
          const allCols = oGbThis.agGrid?.columnApi?.getAllColumns()?.map((col: any) => col.getColId()) || [];
          if (oGbThis.agGrid?.columnApi) {
            oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
          }
        }, 200);

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      }
    );
  }

  // Helper methods
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'AssetTransferList');
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + '\n' + sDebugText;
  }
}
