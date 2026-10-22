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
import { Output, EventEmitter } from '@angular/core';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_DASHBOARD';
let oGbThis: any = null;

@Component({
  selector: 'app-pendingpickupcomplete',
  templateUrl: './pendingpickupcomplete.component.html',
  styleUrls: ['./pendingpickupcomplete.component.css']
})
export class PendingpickupcompleteComponent implements OnInit {
  @ViewChild('agGrid') agGrid: AgGridAngular;
  @Output() gdmEntryCount = new EventEmitter<number>();

  orders: any[] = [];
  fullscreenTable = false;
  public tableHeaders: string[] = [];
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 300,
  };
  //agGrid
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
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenStockList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfGdmEntriedLoaded: number = 0;
  oStockList: any[] = [{}];
  searchTerm: string = '';

  ngOnInit(): void {
    // Example: Fetch data on component initialization
    //this.fetchStockData('example search parameter');

    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getMyStock2()
  }


  showActionButtons = false; // Control visibility
  activeSection: 'aging' | 'summary' | null = null; // Initialize to null to hide data on load

  // Toggle between sections; if the same section is clicked, hide it
  toggleSection(section: 'aging' | 'summary') {
    this.activeSection = this.activeSection === section ? null : section;
  }
  toggleMenu() {
    this.showActionButtons = !this.showActionButtons; // Toggle visibility
  }
  toggleFullscreenTable(): void {
    this.fullscreenTable = !this.fullscreenTable;
  }

  showFullscreenTable(): void {
    this.fullscreenTable = true;
  }

  closeFullscreenTable(): void {
    this.fullscreenTable = false;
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
  // handleExportTable(): void {
  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'Pending For Pickup Complete');
  // }
  handleExportTable(): void {
    const excludeFields = ['RowId', 'Rfq_Code', 'Action', 'url'];

    const filteredNodes = oGbThis.agGrid.api.getModel().rowsToDisplay;

    const filteredData = filteredNodes.map((node: any) => {
      const row = node.data;
      const newRow: any = {};
      Object.keys(row).forEach((key) => {
        if (!excludeFields.includes(key)) {
          newRow[key] = row[key];
        }
      });
      return newRow;
    });

    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Pending For Pickup Complete');
  }

  onSearchInputChange() {
    oGbThis.getMyStock2();

  }
  get filteredTableHeaders() {
    return this.tableHeaders.filter(header => header !== 'RowId');
  }
  isDateColumn(header: string): boolean {
    return /\bdate\b/i.test(header) || /date/i.test(header);
  }


  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  getMyStock2(): void {

    //console.log("Fromdate",oGbThis.Fromdate)
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        //  sUmbrellaSearchText: `%${this.searchTerm}%`
        sUmbrellaSearchText: `${this.searchTerm}`,
        nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,


      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_PendingForPickupComplete",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "false"
      };
    console.log('datainpackets:', oDataInPackets);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      if (!oApiResponse || oApiResponse.Result <= 0) return console.error('No API response received');

      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.oStockList = result;
      oGbThis.rowData = result;

      if (!result.length) return;

      const excludeFields = ['row_id']; // Add more if needed

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key))
        .map(key => {
          const isDate = oGbThis.isDateColumn(key); // Reuse your util
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,
            filter: 'agTextColumnFilter',
            floatingFilter: true,
            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
            filterParams: {
              textCustomComparator: (filter, value, filterText) => {
                if (!value || !filterText) return false;
                const terms = filterText.split(',').map(s => s.trim().toLowerCase());
                return terms.includes(value.toString().toLowerCase());
              },
            }
          };
        });

      oGbThis.columnDefs = [

        ...dynamicCols
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      // Emit or trigger any other UI updates
      const count = result.length;
      oGbThis.nNoOfGdmEntriedLoaded = count;
      oGbThis.gdmEntryCount.emit(count);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }


  // getMyStock(): void {

  //   let lReadyToCallApi = false, sContext = 'GetStoredProcedureData',

  //     oInputParms: any = {
  //       "ProcedureName": "dashboard_outstandingrecievable",
  //       "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText
  //     },

  //     oDataInPackets: any = { "StockViewListSearchParms": JSON.stringify(oInputParms) };

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
  //     oGbThis.oStockList = JSON.parse(oApiResponse.DataOutPackets["Result"])[1].Result;
  //     console.log(JSON.parse(oApiResponse.DataOutPackets["Result"]));
  //     console.log(oGbThis.oStockList);
  //     oGbThis.lIsProcessEnterKey = true;
  //     oGbThis.nNoOfGdmEntriedLoaded = oGbThis.oStockList.length;
  //   });

  // }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onClickEdit(oEvent: any, sEntityRowId: any) {

  }
}