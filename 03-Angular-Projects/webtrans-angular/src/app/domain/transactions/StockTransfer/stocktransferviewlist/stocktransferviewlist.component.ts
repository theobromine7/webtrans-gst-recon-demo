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
  selector: 'app-stocktransferviewlist',
  templateUrl: './stocktransferviewlist.component.html',
  styleUrls: ['./stocktransferviewlist.component.css']
})
export class StocktransferviewlistComponent implements OnInit {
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
  lIsShowOpenStockTransferList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfStockTransferEntriedLoaded: number = 0;
  oStockTransferList: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //searchTerm: string ='';
  recSearchText: string = '';

  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 400,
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
   
    oGbThis.getStockTransferListData(true);
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenStockTransferList) {
      $('#OpenStockTransferViewList').removeClass('add-pointer');
      $('#ClosedStockTransferViewList').addClass('add-pointer');
    } else {
      $('#OpenStockTransferViewList').addClass('add-pointer');
      $('#ClosedStockTransferViewList').removeClass('add-pointer');
    }
  }

  onClickTab(oEvent: any) {
    let lReloadStockTransferViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenStockTransferViewList') && (!oGbThis.lIsShowOpenStockTransferList)) {
      lReloadStockTransferViewList = true;
    } else if ((oEvent.target.id !== 'OpenStockTransferViewList') && (oGbThis.lIsShowOpenStockTransferList)) {
      lReloadStockTransferViewList = true;
    }

    oGbThis.lIsShowOpenStockTransferList = (oEvent.target.id === 'OpenStockTransferViewList') ? true : false;
    if (lReloadStockTransferViewList) {
      oGbThis.oStockTransferList = [];
      oGbThis.getStockTransferListData();
    }
  }
  onSearchStockTransferEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.getStockTransferListData(false);
    }
    onSearchClick(): void {
      console.log("Search button clicked. Filtering data...");
      oGbThis.getStockTransferListData();
    }
    // onClickGoToNewEntry(sEntityRowId: any) {
    //   let sRoutePath: string = "StockTransferEntry";
  
    //   oGbThis.oRouter.navigate([sRoutePath], {
    //     queryParams:
    //       { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
    //     queryParamsHandling: null
    //   }
    //   );
    // }
    onClickGoToNewEntry(sEntityRowId: any) {
      let sRoutePath: string = "StockTransferEntry";
    
      oGbThis.oRouter.navigate([sRoutePath], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: sEntityRowId,
          PageSource: 'TRANSFER'   // 👈 flag added
        },
        queryParamsHandling: null
      });
    }
    onSearchInputChange() {
      oGbThis.getStockTransferListData();
  
    }
    getStockTransferListData(): void {
      let lReadyToCallApi = false,
        sContext = 'executesp',
        oInputParms: any = {
          FromDate: oGbThis.Fromdate,
          ToDate: oGbThis.Todate,
          "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
          "lIsShowOpenStockTransferList": oGbThis.lIsShowOpenStockTransferList.toString()

        },
  
        oDataInPackets: any = {
          "ProcedureName": "lgt_sp_getViewListForStockTransfer",
          "Parms": JSON.stringify(oInputParms),
          "SendSessionData": "true"
        };
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        //oGbThis.oGPSDeviceList = oApiResponse.oDataOutPackets.Result1;
        const result = oApiResponse.oDataOutPackets.Result1 || [];
        oGbThis.rowData = result;
        console.log("result", result)
        if (!result.length) return;
  
        const excludeFields = ['row_id'];
  
  
  
        const dynamicCols: ColDef[] = Object.keys(result[0])
          .filter(key => !excludeFields.includes(key)).map((key) => {
            //const sampleValue = result[0][key];
            //const isDate = oGbThis.isDateTime(sampleValue);
            const isDate = oGbThis.isDateColumn(key);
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
            onCellClicked: (params) => oGbThis.onClickGoToNewEntry(params.data?.row_id),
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
    formatHeaderName(key: string): string {
      return key.replace(/([a-z])([A-Z])/g, '$1 $2');
    }
  
    isDateColumn(header: string): boolean {
      return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
    }
    formatDisplayDate(dDate: any): string {
      return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
    }
    handleExportStockTransferList(): void {
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'StockTransferList');
    }
    addDebugInfo(sDebugText: string) {
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
    }

}
