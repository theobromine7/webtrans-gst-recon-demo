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
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_FIRSTMILE';
let oGbThis: any = null;


@Component({
  selector: 'app-first-mile-list',
  templateUrl: './first-mile-list.component.html',
  styleUrls: ['./first-mile-list.component.css']
})
export class FirstMileListComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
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
  lIsShowOpenFirstMileList: boolean = true;
  lIsCommonMigratedFirstmileVersion: boolean = false;
  oFisrtMileList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //rowData: any[] = [];
  recSearchText: string = '';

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

    oGbThis.getFirstMileListData ();
  }


  onClickTab(oEvent: any) {
    let lReloadViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenFirstMileViewList') && (!oGbThis.lIsShowOpenFirstMileList)) {
      lReloadViewList = true;
    } else if ((oEvent.target.id !== 'OpenFirstMileViewList') && (oGbThis.lIsShowOpenFirstMileList)) {
      lReloadViewList = true;
    }

    oGbThis.lIsShowOpenFirstMileList = (oEvent.target.id === 'OpenFirstMileViewList') ? true : false;
    if (lReloadViewList) {
      oGbThis.oFisrtMileList = [];
      oGbThis.getFirstMileListData ();
    }
  }
  onSearchInputChange() {
    oGbThis.getFirstMileListData ();

  }
  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getFirstMileListData (false);
  }
  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getFirstMileListData ();
  }
  onSearchFirstMileEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getFirstMileListData ();
  }

  onClickGoToFirstMileEntry( sEntityRowId: any) {
    // let sRoutePath: string = (oGbThis.lIsCommonMigratedFirstmileVersion) ? "firstmilecommon": "first-mile-entry";  

    let sRoutePath: string = "first-mile-entry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  getFirstMileListData (): void {
    let sContext = 'GetFirstmileList',
      oInputParms: any = {
          FromDate: oGbThis.Fromdate,
          ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
       // "lIsShowOpenFirstmileList": oGbThis.lIsShowOpenFirstMileList.toString()
        "lIsShowOpenFirstMileList": oGbThis.lIsShowOpenFirstMileList.toString(),

      },
      //  oDataInPackets: any = {
      //    "ProcedureName": "lgt_sp_getViewListForRepairReceive",
      //    "Parms": JSON.stringify(oInputParms),
      //    "SendSessionData": "true"
      //  };
      oDataInPackets: any = { "ViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
    
     const result = JSON.parse(oApiResponse.DataOutPackets["FirstmileList"]);
      oGbThis.rowData = result;
      console.log("result", result)

        oGbThis.lIsCommonMigratedFirstmileVersion = (oApiResponse.DataOutPackets["IsCommonMigratedVersion"] === 'True') ? true : false;
       console.log("IsCommonMigratedVersion flag = " + oGbThis.lIsCommonMigratedFirstmileVersion);
      if (!result.length) return;

      const excludeFields = ['RowId'];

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
          onCellClicked: (params) => oGbThis.onClickGoToFirstMileEntry(params.data?.RowId),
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


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'FirstMileList');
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

}
