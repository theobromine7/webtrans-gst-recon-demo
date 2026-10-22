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
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-asset-repair-view-list',
  templateUrl: './asset-repair-view-list.component.html',
  styleUrls: ['./asset-repair-view-list.component.css']
})
export class AssetRepairViewListComponent implements OnInit {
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
  oAssetList: any[] = [];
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

    oGbThis.getAssetListData(true);
  }


  GoToAssetEntry(sEntityRowId: string) {
    let sCommonRoutePath: string = "AssetRepairEntry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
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
      oGbThis.getAssetListData();
    }
  }

  onSearchInputChange() {
    oGbThis.getAssetListData();

  }
  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getAssetListData(false);
  }
  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getAssetListData();
  }


  getAssetListData(): void {
    let sContext = 'executesp',
      oInputParms: any = {
        FromDate: oGbThis.Fromdate,
        ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        "lIsShowOpenGrnList": oGbThis.lIsShowOpenGrnList.toString()

      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getViewListForAssetRepair",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oGPSDeviceList = oApiResponse.oDataOutPackets.Result1;
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;

      const excludeFields = ['row_id','status2_app_list'];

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
      // oGbThis.columnDefs = [
      //   {
      //     headerName: 'Action',
      //     field: 'edit',
      //     width: 20,
      //     minWidth: 20,
      //     pinned: 'left',
      //     cellRenderer: () => `
      //                         <span style="cursor: pointer;">
      //                           <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
      //                         </span>`,
      //     onCellClicked: (params) => oGbThis.GoToAssetEntry(params.data?.row_id),
      //     sortable: false,
      //     filter: false, 
      //   },
      //   {
      //     headerName: 'Repair Receive',
      //     width: 150,
      //     cellRenderer: () => {
      //       return `<button class="btn btn-success btn-sm">Repair Receive</button>`;
      //     },
      //     onCellClicked: (params) => {
      //       this.GoToRepairReceive(params.data);
      //     }
      //   },
      //         ...dynamicCols,
      // ];

oGbThis.columnDefs = [
  {
    headerName: 'Action',
    field: 'action',
    width: 180,
    minWidth: 180,
    pinned: 'left',
    sortable: false,
    filter: false,
  







// cellRenderer: (params) => {

//   const showRepairButton =
//     params.data.status2_app_list == 999539051 &&     // Approved
//     params.data.isreceivecreated == 0;               // Repair Receive not created

//   return `
//     <span class="edit-btn" style="cursor:pointer; margin-right:10px;">
//       <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
//     </span>

//     ${
//       showRepairButton
//         ? `<button class="btn btn-success btn-sm repair-btn">
//              Repair Receive
//            </button>`
//         : ``
//     }
//   `;
// },

cellRenderer: (params) => {

  const showRepairButton =
    params.data.Status === 'Approved' &&
    params.data.isreceivecreated == 0;

  return `
    <span class="edit-btn" style="cursor:pointer; margin-right:10px;">
      <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
    </span>

    ${
      showRepairButton
        ? `<button class="btn btn-success btn-sm repair-btn">
             Repair Receive
           </button>`
        : ``
    }
  `;
},


onCellClicked: (params) => {
  const target = params.event.target;

  // Edit
  if (
    target.closest('.edit-btn') ||
    target.classList.contains('mdi-pencil')
  ) {
    oGbThis.GoToAssetEntry(params.data?.row_id);
  }

  // Repair Receive
  else if (target.closest('.repair-btn')) {

    if (params.data.isreceivecreated == 1) {
      return; // Already created, do nothing
    }

    oGbThis.GoToRepairReceive(params.data);
  }
}



  },

  ...dynamicCols
];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  GoToRepairReceive(data: any) {

  this.oRouter.navigate(
    ['repairReceiveEntry'],
    {
      queryParams: {
                LegacySessionId: oGbThis.sGbLegacySessionId,

        EntityRowId: -1,
        ARHeadRowId: data.row_id,    
        IssueNo: data['Repair Issue Number'],
      }
    }

  );
    console.log( data.row_id);
    console.log( data['Repair Issue Number']);


}
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'AssetRepairList');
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


