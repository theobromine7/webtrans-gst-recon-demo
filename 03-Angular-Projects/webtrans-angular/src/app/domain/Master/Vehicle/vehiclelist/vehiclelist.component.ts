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
let sGbComponentId = 'LGT_VEHICLE';
let oGbThis: any = null;

@Component({
  selector: 'app-vehiclelist',
  templateUrl: './vehiclelist.component.html',
  styleUrls: ['./vehiclelist.component.css']
})
export class VehiclelistComponent implements OnInit {

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }

  sGbLegacySessionId: string = '';
  lPageDataLoaded: Promise<boolean>;
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  lIsProcessEnterKey: boolean = true;
  nNoOfVehicleEntriedLoaded: number = 0;
  oVehicleList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsShowOpenVehicleList: boolean = true;
  sUmbrellaSearchText: string = '';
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

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getVehicleListData();
  }

  onClickGoToVehicleEntry( sEntityRowId: any) {
    let sRoutePath: string = "VehicleEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }0

  getVehicleListData1(): void {
    let lReadyToCallApi = false, sContext = 'GetVehicleList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
      },
      oDataInPackets: any = { "VehicleViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oVehicleList = JSON.parse(oApiResponse.DataOutPackets["VehicleList"]);
      console.log("List Data:-",oGbThis.oVehicleList);
      //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oGdmList));
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfVehicleEntriedLoaded = oGbThis.oVehicleList.length;
    });
  }
  getVehicleListData(): void {
    let lReadyToCallApi = false,
      sContext = 'GetVehicleList', // keep your original context
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
      },
      oDataInPackets: any = {
        "VehicleViewListSearchParms": JSON.stringify(oInputParms)
      };
  
    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        try {
          // ✅ Parse and bind data
          const vehicleList = JSON.parse(oApiResponse.DataOutPackets["VehicleList"]);
          console.log("Vehicle List Data:", vehicleList);
  
          if (!vehicleList || !vehicleList.length) {
            console.warn("No vehicle data found.");
            return;
          }
  
          oGbThis.rowData = vehicleList;
  
          // ✅ Exclude unnecessary fields if needed
          const excludeFields = ['RowId'];
  
          // ✅ Generate AG Grid column definitions dynamically
          // const dynamicCols: ColDef[] = Object.keys(vehicleList[0])
          //   .filter(key => !excludeFields.includes(key))
          //   .map((key) => {
          //     const isDate = oGbThis.isDateColumn ? oGbThis.isDateColumn(key) : false;
          //     return {
          //       headerName: oGbThis.formatHeaderName ? oGbThis.formatHeaderName(key) : key,
          //       field: key,
          //       valueFormatter: isDate
          //         ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
          //         : undefined,
          //       sortable: true,
          //       filter: true,
          //       resizable: true,
          //     };
          //   });
          const dynamicCols: ColDef[] = Object.keys(vehicleList[0])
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
  
          // ✅ Add action column (Edit/View)
          oGbThis.columnDefs = [
            {
              headerName: 'Action',
              field: 'edit',
              width: 80,
              minWidth: 60,
              maxWidth: 120,
              pinned: 'left',
              cellRenderer: () => `
                                <span style="cursor: pointer;">
                                  <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                                </span>`,
              onCellClicked: (params) => oGbThis.onClickGoToVehicleEntry(params.data?.RowId),
              sortable: false,
              filter: false,
            },
            ...dynamicCols,
          ];
          // oGbThis.columnDefs = [
          //   {
          //     headerName: 'Action',
          //     field: 'edit',
          //     width: 60,
          //     pinned: 'left',
          //     cellRenderer: () => `
          //       <span style="cursor: pointer;">
          //         <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
          //       </span>`,
          //     onCellClicked: (params) => oGbThis.onClickGoToVehicleEntry(params.data?.RowId),
          //     sortable: false,
          //     filter: false,
          //   },
          //   ...dynamicCols,
          // ];
  
          // ✅ Auto-size columns after load
          setTimeout(() => {
            const allCols = oGbThis.agGrid.columnApi
              ?.getAllColumns()
              ?.map(col => col.getColId()) || [];
            oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
          }, 200);
  
          // ✅ Final setup
          oGbThis.lIsProcessEnterKey = true;
          oGbThis.nNoOfVehicleEntriedLoaded = vehicleList.length;
          oGbThis.lPageDataLoaded = Promise.resolve(true);
  
        } catch (err) {
          console.error("Error parsing vehicle list:", err);
        }
      }
    );
  }
  
  
  getListData(): void {
    let lReadyToCallApi = false, sContext = 'executesp',
      oInputParms: any = {
       FromDate: oGbThis.Fromdate ,
        ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
        "lIsShowOpenReceiptList": oGbThis.lIsShowOpenReceiptList.toString()
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getRoutetList",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    console.log("oDataInPackets", oDataInPackets)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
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
          onCellClicked: (params) => oGbThis.onClickGoToReceiptEntry(params.data?.RowId),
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
  onSearchVehicleEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getVehicleListData();
  }

}
