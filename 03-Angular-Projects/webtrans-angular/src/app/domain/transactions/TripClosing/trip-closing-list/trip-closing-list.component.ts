import { Component, OnInit, Renderer2, ElementRef, ViewChild } from '@angular/core';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { Router, ActivatedRoute } from '@angular/router';
import { CellClickedEvent } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let oGbThis: any = null;

@Component({
  selector: 'app-trip-closinglist',
  templateUrl: './trip-closing-list.component.html',
  styleUrls: ['./trip-closing-list.component.css']
})
export class TripClosinglistComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"

  tripSearchTerm: string = '';
  sGbLegacySessionId: string = '';
  openTripList: any[] = [];
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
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


  tripColumnDefs = [
    { field: 'VehicleNo', headerName: 'Vehicle', sortable: true, filter: true },
    { field: 'TripId', headerName: 'Trip ID', sortable: true, filter: true },
    { field: 'OwnershipType', headerName: 'Ownership Type', sortable: true, filter: true },
    { headerName: 'Action', cellRenderer: params => {
        return `<button class="btn btn-primary btn-sm" style="cursor:pointer;">
                  Close Trip
                </button>`;
      }
    }
  ];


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

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    this.getOpenTripList();
  }

  onSearchChange() {
    this.getOpenTripList();
  }

  onSearchOpenTrips() {
    this.getOpenTripList();
  }

  getOpenTripList1(): void {
    const sGbComponentId = 'LGT_TOOLS';
    const oInputParms: any = { SearchTerm: `%${this.tripSearchTerm}%` };
    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_getTripClosingList',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "False"
    };

    this.oRestApiService.getPostApiResponse(sGbComponentId, 'executesp', oDataInPackets, true,
      (oApiResponse: any) => {
        if (oApiResponse?.oDataOutPackets?.Result1) {
          this.openTripList = oApiResponse.oDataOutPackets.Result1;
      
          console.log(oApiResponse);
        } else {
          this.openTripList = [];
        }
      }
    );
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    //oGbThis.rowData= [];
    oGbThis.getOpenTripList();
  }
  getOpenTripList(): void {
      const sGbComponentId = 'LGT_TOOLS';
      const sContext = 'executesp';
  
      const oInputParms: any = {
        "SearchTerm": `%${oGbThis.tripSearchTerm}%`,
        TabChoice: oGbThis.selectedTab,

        //"sFromDate": oGbThis.sFromDate,
        //"sToDate": oGbThis.sToDate
      };
  
      const oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getTripClosingList",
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
          // oGbThis.columnDefs = [
          //   {
          //     headerName: 'Action',
          //     field: 'edit',
          //     width: 160,
          //     minWidth: 150,
          //     maxWidth: 200,
          //     pinned: 'left',
          //     cellRenderer: (params: any) => {
          //       return `
          //         <button type="button"
          //           class="btn btn-primary btn-icon-text btn-sm"
          //           data-action="closeTrip"
          //           style="padding: 0.25rem 0.5rem;">
          //           <i class="mdi mdi-pencil action-btn-icon-prepend"></i>
          //           Close Trip
          //         </button>
          //       `;
          //     },
          //     onCellClicked: (params: any) => {
          //       if (!params.event.target) return;
            
          //       const btn = params.event.target.closest("button[data-action='closeTrip']");
          //       if (btn) {
          //         const rowId = params.data?.row_id;
          //         if (rowId) {
          //           oGbThis.goToTripClosing(rowId);   // 🔥 Call your method
          //         }
          //       }
          //     },
          //     sortable: false,
          //     filter: false,
          //     floatingFilter: false,
          //   },
            
          //   ...dynamicCols,
          // ];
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
              onCellClicked: (params) => oGbThis.goToTripClosing(params.data?.row_id),
              sortable: false,
              filter: false,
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
    formatHeaderName(key: string): string {
      return key.replace(/([a-z])([A-Z])/g, '$1 $2');
    }
  
    isDateColumn(header: string): boolean {
      // Do not use the shared /date/i check here: "Updated User" and
      // "Updated Branch" both contain the letters "date" inside "Updated",
      // which caused their text values to be sent to the date formatter and
      // rendered as blank. Match only an actual Date/DateTime field token.
      return /(^|[\s_-])(date|datetime)(?=$|[\s_-])/i.test(header)
        || /(Date|DateTime)$/.test(header);
    }
  
  // ------------------- Child Entity Helpers -------------------

// Empty Run
// -------------------- TripClosing Helpers --------------------

/**
 * Get TripEntity by RowId (or first element if not specified)
 */






  goToTripClosing(tripRow :any) {
    console.log(tripRow)
    this.oRouter.navigate(['/Tripclosingentry'], {
      queryParams: {
        LegacySessionId: this.sGbLegacySessionId,
        EntityRowId: tripRow
      }
    });
  }

  onCellClicked($event: CellClickedEvent) {
    if ($event.colDef.headerName === 'Action') {
      this.goToTripClosing($event.data);
    }
  }

  exportOpenTripsTableData() {
    console.log('Export clicked', this.openTripList);
    // Implement export logic if required
  }

}
