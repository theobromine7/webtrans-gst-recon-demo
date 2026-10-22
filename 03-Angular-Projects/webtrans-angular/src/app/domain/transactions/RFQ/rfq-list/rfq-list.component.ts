import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';

import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-rfq-list',
  templateUrl: './rfq-list.component.html',
  styleUrls: ['./rfq-list.component.css']
})
export class RFQListComponent implements OnInit {

  @ViewChild('agGrid') agGrid!: AgGridAngular;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  searchTerm: string = '';
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"

  orders: any[] = [];
  fullscreenTable = false;
  public tableHeaders: string[] = [];

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenStockList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true; 
  nNoOfEntriesLoaded: number = 0;
  sDebugInfo: string = '';

  oData: any[] = [{}];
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
  //agGrid
  ngOnInit(): void {
    // Example: Fetch data on component initialization
    //this.fetchStockData('example search parameter');

    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getData()
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getData();
  }
  onClickGoToEntry(sEntityRowId: any) {
    let sRoutePath: string = "rfq-entry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  GoToRFQEntry(oEvent: any, sEntityRowId: string) {
    let sCommonRoutePath: string = "rfq-entry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  showFullscreenTable(): void {
    this.fullscreenTable = true;
  }

  closeFullscreenTable(): void {
    this.fullscreenTable = false;
  }
  get filteredTableHeaders() {
    return this.tableHeaders.filter(header => header !== 'row_id');
  }
 

  handleEmail(card: any) {
    console.log('Email button clicked for card:', card);
    // Add your email handling logic here
  }

  handleWhatsApp(card: any) {
    console.log('WhatsApp button clicked for card:', card);
    // Add your WhatsApp handling logic here
  }

  handleExport(card: any) {
    console.log('Export button clicked for card:', card);
    // Add your export handling logic here
  }

  handleEmailTable() {
    console.log('Email button clicked for table');
    // Add your email handling logic for the table here
  }

  handleWhatsAppTable() {
    console.log('WhatsApp button clicked for table');
    // Add your WhatsApp handling logic for the table here
  }

  handleExportTable() {
    console.log('Export button clicked for table');
    // Add your export handling logic for the table here
  }
  onSearchChange() {
    this.getData();
  }
  onSearchEntries(oEvent: any) {
    this.getData();
  }
  getData(): void {

    let lReadyToCallApi = false, sContext = 'executesp';
    sGbComponentId = 'LGT_TOOLS';
    const oParams = {
      sUmbrellaSearchText: `%${this.searchTerm}%`,
      LoginUserid: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
      TabChoice: oGbThis.selectedTab

    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getViewListForRFQ",
      // "ProcedureName": "WEBTRANS_FMCATPILLAR.dbo.USP_RFQ_Operation",

      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)
    };

    //oDataInPackets: any =  JSON.stringify(oInputParms);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      // if (oApiResponse.Result > 0) {
      //   oGbThis.oData = oApiResponse.oDataOutPackets.Result1;
      //   if (oGbThis.oData.length > 0) {
      //     oGbThis.tableHeaders = Object.keys(oGbThis.oData[0]);
      //     oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;

      //   }


      //   //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oGdmList));
      //   oGbThis.lIsProcessEnterKey = true;

      // }
      // else { console.error("getData", oApiResponse.ErrorMsg); }
      const result = oApiResponse.oDataOutPackets.Result1 || [];
            oGbThis.rowData = result;
            console.log("result", result)
            if (!result.length) return;
      
            const excludeFields = ['row_id'];
      
            // const dynamicCols: ColDef[] = Object.keys(result[0])
            //   .filter(key => !excludeFields.includes(key))
            //   .map((key) => ({
            //     headerName: oGbThis.formatHeaderName(key),
            //     field: key,
            //     valueFormatter: (params) => oGbThis.formatIfDate(params.value),
            //   }));
      
            const dynamicCols: ColDef[] = Object.keys(result[0])
              .filter(key => !excludeFields.includes(key)).map((key) => {
                //const sampleValue = result[0][key];
                //const isDate = oGbThis.isDateTime(sampleValue);
                const isDate = oGbThis.isDateColumn(key);
                return {
                  headerName: oGbThis.formatHeaderName(key),
                  field: key,
                  // flex: 1,
                  // minWidth: 120,
                  // resizable: true,
                  // sortable: true,
                  // filter: true,
                  // floatingFilter: true,
                  //hide: key.toLowerCase().includes('rowid') || key.toLowerCase().includes('url'),
                  // valueGetter: isDate
                  //   ? (params) => oGbThis.formatIfDate(params.data?.[key])
                  //   : (params) => params.data?.[key]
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
                onCellClicked: (params) => oGbThis.onClickGoToEntry(params.data?.row_id),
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
  handleExportRfqList(): void {
   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'RfqList');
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
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onClickEdit(oEvent: any, sEntityRowId: any) {

  }


}

