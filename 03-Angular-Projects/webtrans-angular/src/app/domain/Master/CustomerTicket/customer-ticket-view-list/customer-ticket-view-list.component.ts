import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let oGbThis: any = null;

// CONFIRM: route path must match the app routing module
const sGbEntryRoute: string = '/customerticketentry';

@Component({
  selector: 'app-customer-ticket-view-list',
  templateUrl: './customer-ticket-view-list.component.html',
  styleUrls: ['./customer-ticket-view-list.component.css']
})
export class CustomerTicketViewListComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('Customer', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oLocalStorageService: LocalStorageService) { }

  sGbLegacySessionId: string = '';
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  // Tabs: 'OPEN' (status not Closed/Cancel) or 'CLOSED' (status Closed/Cancel). Open is the default.
  sActiveTab: string = 'OPEN';

  // Filters
  sSearchText: string = '';          // one box: Title / Description / Ticket ID
  sSelectedCategory: string = '';
  sSelectedStatus: string = '';
  P_Customer: ObjectReference = { "Code": "-1", "Text": "" };

  // Dropdown / count data returned by the stored procedure
  // aStatusCounts holds EVERY configured status (0 when no tickets) and also fills the Status dropdown
  aStatusCounts: any[] = [];
  aCategories: any[] = [];

  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 120,
  };

  // Tab badges: totals of the status counts that belong to each tab
  get nOpenCount(): number {
    return this.aStatusCounts
      .filter(oStatus => !oStatus.IsClosed)
      .reduce((nTotal, oStatus) => nTotal + (oStatus.StatusCount || 0), 0);
  }

  get nClosedCount(): number {
    return this.aStatusCounts
      .filter(oStatus => oStatus.IsClosed)
      .reduce((nTotal, oStatus) => nTotal + (oStatus.StatusCount || 0), 0);
  }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    // Always reloads from the database, so a ticket whose status was changed in the entry page
    // shows up in the correct tab (and counts) when the user comes back to this list.
    oGbThis.getTicketListData();
  }

  //Combo Boxes
  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack
      );
    }
  }

  comboDialogSetupDoneCallBack(): void { }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForCRM_Ticket':
        oGbThis.P_Customer = oEmptyFk;
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerForCRM_Ticket':
        oSearchDataSpec.CustomSearchParms['nLoginUserRowId'] =
          oGbThis.oLogisticSessionData?.LoginUser?.Code || '';
        break;
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lDataSelected: boolean = (aSelectedRecords.length > 0);
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForCRM_Ticket':
        oGbThis.P_Customer.Code = aSelectedRecords[0].Code;
        oGbThis.P_Customer.Text = aSelectedRecords[0].Text;
        break;
      default:
    }
  }

  getTicketListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp';
    let oInputParms: any = {
      nLoginUserRowId: oGbThis.oLogisticSessionData?.LoginUser?.Code || '',
      sSearch: oGbThis.sSearchText ? oGbThis.sSearchText.trim() : null,
      nCategory: oGbThis.sSelectedCategory || null,
      nStatus: oGbThis.sSelectedStatus || null,
      sTabType: oGbThis.sActiveTab,
      Custrow_ID: oGbThis.P_Customer?.Code && oGbThis.P_Customer.Code !== '-1' ? oGbThis.P_Customer.Code.toString() : ''
    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getListCustomerTicket",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.aStatusCounts = oApiResponse.oDataOutPackets.Result2 || [];
      oGbThis.aCategories = oApiResponse.oDataOutPackets.Result3 || [];
      oGbThis.rowData = result;
      if (!result.length) return;

      const excludeFields = ['RowId'];

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key)).map((key) => {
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
          onCellClicked: (params) => oGbThis.onClickGoToTicketEntry(params.data?.RowId),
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
    });
  }

  // Open / Closed tab switch - filters are kept, list and counts are reloaded for the selected tab
  onClickTab(sTab: string): void {
    if (oGbThis.sActiveTab === sTab) { return; }
    oGbThis.sActiveTab = sTab;
    oGbThis.getTicketListData();
  }

  // Click on a status chip: jump to the tab the status belongs to and filter by it
  onClickStatusChip(oStatus: any): void {
    oGbThis.sActiveTab = oStatus.IsClosed ? 'CLOSED' : 'OPEN';
    oGbThis.sSelectedStatus = oStatus.StatusCode.toString();
    oGbThis.getTicketListData();
  }

  // Clear Search / Category / Status (and Customer), keep the selected tab
  onClickClear(): void {
    oGbThis.sSearchText = '';
    oGbThis.sSelectedCategory = '';
    oGbThis.sSelectedStatus = '';
    oGbThis.P_Customer = { "Code": "-1", "Text": "" };
    oGbThis.getTicketListData();
  }

  onClickGoToTicketEntry(sEntityRowId: any) {
    oGbThis.oRouter.navigate([sGbEntryRoute], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  handleExportTicketList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'CustomerTicketList');
  }
}