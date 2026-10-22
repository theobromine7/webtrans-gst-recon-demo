import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;


@Component({
  selector: 'app-purchase-orderViewList',
  templateUrl: './purchase-orderViewList.component.html',
  styleUrls: ['./purchase-orderViewList.component.css']
})
export class PurchaseOrderViewListComponent implements OnInit {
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

  Fromdate: any = '';
  Todate: any = '';
  sGbLegacySessionId: string = '';
  lPageDataLoaded: Promise<boolean>;
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfEntriesLoaded: number = 0;
  oPurchaseList: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //rowData: any[] = [];
  recSearchText: string = '';
  lIsShowOpenGrnList: boolean = true;


  //agGrid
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

    this.Todate = formatDate(today);
    this.Fromdate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getPurchaseListData(true);
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenGrnList) {
      $('#OpenGrnViewList').removeClass('add-pointer');
      $('#ClosedGrnViewList').addClass('add-pointer');
    } else {
      $('#OpenGrnViewList').addClass('add-pointer');
      $('#ClosedGrnViewList').removeClass('add-pointer');
    }
  }
  onClickTab(oEvent: any) {
    let lReloadGrnViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenGrnViewList') && (!oGbThis.lIsShowOpenGrnList)) {
      lReloadGrnViewList = true;
    } else if ((oEvent.target.id !== 'OpenGrnViewList') && (oGbThis.lIsShowOpenGrnList)) {
      lReloadGrnViewList = true;
    }

    oGbThis.lIsShowOpenGrnList = (oEvent.target.id === 'OpenGrnViewList') ? true : false;
    if (lReloadGrnViewList) {
      oGbThis.oGrnList = [];
      oGbThis.getPurchaseListData();
    }
  }
  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getPurchaseListData(false);
  }
  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getPurchaseListData();
  }

  GoToPurchaseEntry(sEntityRowId: any) {
    let sRoutePath: string = "purchase-orderEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  onSearchInputChange() {
    oGbThis.getPurchaseListData();

  }

  getPurchaseListData(): void {
    let sContext = 'executesp',
      oInputParms: any = {
        FromDate: oGbThis.Fromdate,
        ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        "lIsShowOpenGrnList": oGbThis.lIsShowOpenGrnList.toString()

      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getViewListForPurchaseOrder",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oGPSDeviceList = oApiResponse.oDataOutPackets.Result1;
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;

      const excludeFields = ['row_id', 'Req_rowid'];



      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key)).map((key) => {
          //const sampleValue = result[0][key];
          //const isDate = oGbThis.isDateTime(sampleValue);
          const isDate = oGbThis.isDateColumn(key);
          if (key.toLowerCase().trim() === 'req no') {
            return {
              headerName: oGbThis.formatHeaderName(key),
              field: key,
              cellRenderer: (params: any) => {
                if (!params.value || params.value === 0) return '-';

                // Create a container element
                const container = document.createElement('div');
                const link = document.createElement('a');

                link.textContent = params.value;
                link.style.cssText = 'color:blue; cursor:pointer; text-decoration:underline; display:inline-block;';
                link.className = 'req-link';

                // Direct click handler on the link element
                link.addEventListener('click', (event) => {
                  event.preventDefault();
                  event.stopPropagation();
                  console.log('Link clicked - Req_rowid:', params.data?.Req_rowid);
                  oGbThis.GoRequisitionEntry(params.data?.Req_rowid);
                });

                container.appendChild(link);
                return container;
              }
            };
          }
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,

            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
          };
        });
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
          onCellClicked: (params) => oGbThis.GoToPurchaseEntry(params.data?.row_id),
          sortable: false,
          filter: false,
        },
        ...dynamicCols,
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  GoRequisitionEntry(sEntityRowId: string) {
    let sCommonRoutePath: string = "partrequisitionentry"

    oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
    
  }
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'PurchaseOrderList');
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
}

