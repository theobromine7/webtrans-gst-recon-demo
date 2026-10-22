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
  selector: 'app-additional-charges-list',
  templateUrl: './additional-charges-list.component.html',
  styleUrls: ['./additional-charges-list.component.css']
})
export class AdditionalChargesListComponent implements OnInit {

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
  nNoOfAdditionalChargesEntriedLoaded: number = 0;
  oAdditionalChargesList: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //searchTerm: string ='';
  recSearchText: string = '';
  lIsShowAdditionalChargesList: boolean = true;

  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 500,
  };

  // ngOnInit(): void {
  //   oGbThis = this;
  //   oGbThis.oActivatedRoute.queryParams.subscribe(params => {
  //     oGbThis.sGbLegacySessionId = params['LegacySessionId'];
  //   });

  //   oGbThis.getAdditionalChargesListData(true);
  // }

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
   
    oGbThis.getAdditionalChargesListData(true);
  }
 
  ngAfterViewChecked() {
    if (oGbThis.lIsShowAdditionalChargesList) {
      $('#OpenAdditionalChargesViewList').removeClass('add-pointer');
      $('#ClosedAdditionalChargesViewList').addClass('add-pointer');
    } else {
      $('#OpenAdditionalChargesViewList').addClass('add-pointer');
      $('#ClosedAdditionalChargesViewList').removeClass('add-pointer');
    }
  }

  onClickTab(oEvent: any) {
    let lReloadAdditionalChargesViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenAdditionalChargesViewList') && (!oGbThis.lIsShowAdditionalChargesList)) {
      lReloadAdditionalChargesViewList = true;
    } else if ((oEvent.target.id !== 'OpenAdditionalChargesViewList') && (oGbThis.lIsShowAdditionalChargesList)) {
      lReloadAdditionalChargesViewList = true;
    }

    oGbThis.lIsShowAdditionalChargesList = (oEvent.target.id === 'OpenAdditionalChargesViewList') ? true : false;
    if (lReloadAdditionalChargesViewList) {
      oGbThis.oAdditionalChargesList = [];
      oGbThis.getAdditionalChargesListData();
    }
  }
  onSearchAdditionalChargesEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getAdditionalChargesListData(false);
  }
  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getAdditionalChargesListData();
  }
  onClickGoToAdditionlaChargeEntry(sEntityRowId: any) {
    let sRoutePath: string = "AdditionalEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  onSearchInputChange() {
    oGbThis.getAdditionalChargesListData();

  }
  getAdditionalChargesListData(): void {
    let lReadyToCallApi = false,
      sContext = 'executesp',
      oInputParms: any = {
        FromDate: oGbThis.Fromdate,
        ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
        "lIsShowAdditionalChargesList": oGbThis.lIsShowAdditionalChargesList.toString()
      },

      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getAdditionalChargeList",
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
          onCellClicked: (params) => oGbThis.onClickGoToAdditionlaChargeEntry(params.data?.row_id),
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
  handleExportAdditionalChargesList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'AdditionalChargesList');
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }


}
