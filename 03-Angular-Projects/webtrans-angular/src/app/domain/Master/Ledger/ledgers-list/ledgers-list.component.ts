import {Component,OnInit,Renderer2,ElementRef,ViewChild,HostListener} from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

// AG Grid Imports
import { ColDef, GridApi, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-ledgers-list',
  templateUrl: './ledgers-list.component.html',
  styleUrls: ['./ledgers-list.component.css']
})
export class LedgersListComponent implements OnInit {

  @ViewChild('agGrid') agGrid!: AgGridAngular;
  private gridApi!: GridApi;

  @HostListener('window:resize', ['$event'])
  onResize() {
    this.adjustGridSize();
  }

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
  ) {}

  // Variables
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

  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 150,
    flex: 1
  };

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe((params) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getBranchMasterListData();
  }

  onGridReady(params: GridReadyEvent): void {
    this.gridApi = params.api;
    this.adjustGridSize();
  }

  private adjustGridSize(): void {
    setTimeout(() => {
      if (this.gridApi) {
        const gridDiv = document.querySelector('.ag-root-wrapper') as HTMLElement;
        if (gridDiv && gridDiv.offsetWidth > 0) {
          this.gridApi.sizeColumnsToFit();
        }
      }
    }, 300);
  }

 onClickGoToTDSEntry(sEntityRowId: any) {
    let sRoutePath: string = "LedgersEntry";

    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
          queryParams:
            { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
          queryParamsHandling: null
        }
    
      );
    });
  }

  getBranchMasterListData(): void {
    oGbThis.lPageDataLoaded = Promise.resolve(false);

    const sContext = 'executesp';
    const oInputParms: any = {
      sUmbrellaSearchText: `%${oGbThis.sUmbrellaSearchText}%`
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_getViewListForLedgers',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    console.log('Fetching Branch Master List Data:', oInputParms);

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        const result = oApiResponse?.oDataOutPackets?.Result1 || [];

        oGbThis.rowData = result;
        oGbThis.oviewList = result;
        oGbThis.nNoOfEntriesLoaded = result.length;

        if (!result.length && oGbThis.columnDefs.length === 0) {
          oGbThis.lPageDataLoaded = Promise.resolve(true);
          return;
        }

        if (result.length > 0 && oGbThis.columnDefs.length === 0) {
          const excludeFields = ['row_id'];

          const dynamicCols: ColDef[] = Object.keys(result[0])
            .filter((key) => !excludeFields.includes(key))
            .map((key) => {
              const isDate = oGbThis.isDateColumn(key);
              return {
                headerName: oGbThis.formatHeaderName(key),
                field: key,
                flex: 1,
                minWidth: 120,
                valueFormatter: isDate
                  ? (params: any) =>
                      oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                  : undefined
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
              onCellClicked: (params: any) =>
                oGbThis.onClickGoToTDSEntry(params.data?.row_id),
              sortable: false,
              filter: false,
              floatingFilter: false
            },
            ...dynamicCols
          ];
        }

        // Delay to ensure render complete before fitting
        setTimeout(() => {
          if (oGbThis.gridApi) {
            oGbThis.gridApi.sizeColumnsToFit();
          }
        }, 500);

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      }
    );
  }

  onSearchBranchMasterEntries(): void {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getBranchMasterListData();
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(
      oGbThis.rowData,
      'BranchMasterList'
    );
  }

  addDebugInfo(sDebugText: string): void {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + '\n' + sDebugText;
  }
}

