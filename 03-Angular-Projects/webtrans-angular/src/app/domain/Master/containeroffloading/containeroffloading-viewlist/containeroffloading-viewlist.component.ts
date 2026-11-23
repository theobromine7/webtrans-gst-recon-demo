import { Component, OnInit, ViewChild, HostListener } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { BehaviorSubject } from 'rxjs';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { Location } from '@angular/common';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-containeroffloading-viewlist',
  templateUrl: './containeroffloading-viewlist.component.html',
  styleUrls: ['./containeroffloading-viewlist.component.css']
})
export class ContaineroffloadingViewlistComponent implements OnInit {

  @HostListener('document:keydown.escape')
  onEscKey(): void {
    if (oGbThis?.lShowEntryModal) {
      oGbThis.onCloseEntryModal();
    }
  }
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  lPageDataLoaded: Promise<boolean>;
  sGbLegacySessionId: string = '';
  selectedTab: string = 'Closed';   // Open = entry modal, Closed = saved entries list
  fromdate: string = '';
  todate: string = '';
  lShowEntryModal: boolean = false;
  nEntityRowId: number = -1;
  isLoading: boolean = false;
  sListMsg: string = '';
  // agGrid
  rowData: any[] = [];
  columnDefs: ColDef[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 140,
  };

  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oLocation: Location
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.setEntityRowIdInUrl(false);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    // Default range: last 30 days
    const dToday = new Date();
    const dFrom = new Date();
    dFrom.setDate(dToday.getDate() - 30);
    oGbThis.todate = oGbThis.toYmd(dToday);
    oGbThis.fromdate = oGbThis.toYmd(dFrom);

    oGbThis.getListData();
  }

  setEntryModal(lShow: boolean, nRowId: number = -1): void {
    oGbThis.nEntityRowId = lShow ? nRowId : -1;
    oGbThis.lShowEntryModal = lShow;
    document.body.classList.toggle('modal-open', lShow);
    oGbThis.setEntityRowIdInUrl(lShow, oGbThis.nEntityRowId);
  }

  setEntityRowIdInUrl(lShow: boolean, nRowId: number = -1): void {
    const sFull: string = oGbThis.oLocation.path();
    const nQ: number = sFull.indexOf('?');
    const sPath: string = nQ >= 0 ? sFull.substring(0, nQ) : sFull;
    const oParams = new URLSearchParams(nQ >= 0 ? sFull.substring(nQ + 1) : '');

    if (lShow) {
      oParams.set('EntityRowId', String(nRowId));
    } else {
      oParams.delete('EntityRowId');
    }
    oGbThis.oLocation.replaceState(sPath, oParams.toString());
  }

  onTabChange(sTab: string): void {
    if (oGbThis.lShowEntryModal || oGbThis.selectedTab === sTab) {
      return;
    }
    if (sTab === 'Open') {
      oGbThis.selectedTab = 'Open';
      oGbThis.setEntryModal(true);          // Open tab opens the Entry page
      return;
    }
    oGbThis.selectedTab = 'Closed';
    oGbThis.getListData();
  }

  // ---------- Modal ----------
  onEntrySaved(): void {
    oGbThis.setEntryModal(false);
    oGbThis.selectedTab = 'Closed';
    oGbThis.getListData();
  }

  onCloseEntryModal(): void {
    oGbThis.setEntryModal(false);
    oGbThis.selectedTab = 'Closed';
    oGbThis.getListData();
  }

  // ---------- Fetch list (Closed entries) ----------
  getListData(): void {
    if (oGbThis.isLoading) {
      return;
    }
    if (oGbThis.fromdate && oGbThis.todate && oGbThis.fromdate > oGbThis.todate) {
      oGbThis.sListMsg = 'From date cannot be greater than To date.';
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      return;
    }

    oGbThis.isLoading = true;
    oGbThis.sListMsg = '';

    let sContext = 'executesp',
      oInputParms: any = {
        sFromDate: oGbThis.fromdate || '',
        sToDate: oGbThis.todate || ''
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getContainerOffloadingList",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.isLoading = false;
      oGbThis.lPageDataLoaded = Promise.resolve(true);   // show the page even when there is no data

      const result = oApiResponse?.oDataOutPackets?.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result);

      if (!result.length) {
        oGbThis.sListMsg = 'No closed records found for the selected dates.';
        return;
      }
      oGbThis.sListMsg = `${result.length} record(s) found.`;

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
          width: 90,
          minWidth: 90,
          maxWidth: 90,
          pinned: 'left',
          cellRenderer: () => `
            <span style="cursor: pointer;">
              <i class="mdi mdi-pencil text-primary" title="View"></i>
            </span>`,
          onCellClicked: (params) => oGbThis.onClickGoToContainerOffloadingEntry(params.data?.RowId),
          sortable: false,
          filter: false,
          floatingFilter: false,
          resizable: false,
        },
        ...dynamicCols,
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid?.columnApi?.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid?.columnApi?.autoSizeColumns(allCols, false);
      }, 200);
    },
      {
        errorCallback: (oError: any) => {
          oGbThis.isLoading = false;
          oGbThis.rowData = [];
          oGbThis.lPageDataLoaded = Promise.resolve(true);
          oGbThis.sListMsg = `Could not load the list: ${oGbThis.getErrorText(oError)}`;
        }
      });
  }

  onClickGoToContainerOffloadingEntry(sEntityRowId: any) {
    const nRowId: number = Number(sEntityRowId);
    if (!nRowId || nRowId < 1) {
      return;
    }
    oGbThis.selectedTab = 'Open';
    oGbThis.setEntryModal(true, nRowId);      
  }

  // ---------- Helpers ----------
  toYmd(d: Date): string {
    const pad = (n: number) => ('0' + n).slice(-2);
    return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
  }

  formatHeaderName(key: string): string {
    return key.replace(/_/g, ' ').replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(key: string): boolean {
    return /date/i.test(key);
  }

  getErrorText(oError: any): string {
    if (!oError) return 'Unknown error';
    if (typeof oError === 'string') return oError;
    return oError?.message || oError?.statusText || 'Unknown error';
  }

}
