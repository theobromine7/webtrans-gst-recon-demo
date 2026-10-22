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
  selector: 'app-battery-list',
  templateUrl: './battery-list.component.html',
  styleUrls: ['./battery-list.component.css']
})
export class BatteryListComponent implements OnInit {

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
   oBatteryList: any[] = [];
   oAppVariables: any = {};
   oAppDataLists: any = {};
   searchTerm: string = '';
   recSearchText: string = '';
   selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"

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
  
      oGbThis.getBatteryListData();
    }

    onTabChange(tab: string): void {
      oGbThis.selectedTab = tab;
      oGbThis.rowData= [];
      oGbThis.getBatteryListData();
    }
 
  onClickGoToBatteryEntry(sEntityRowId:any) {
      let sRoutePath: string = "batteryentry";   
  
      oGbThis.oRouter.navigate([sRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId},
        queryParamsHandling :null}
      );
    }

    onSearchEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.getBatteryListData(false);
    }
    onSearchInputChange() {
      oGbThis.getBatteryListData();  
    }
    onSearchClick(): void {
      console.log("Search button clicked. Filtering data...");
      oGbThis.getBatteryListData();
    }

getBatteryListData(): void {
   let sContext = 'executesp',
      oInputParms: any = {
       FromDate: oGbThis.Fromdate,
       ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        "TabChoice": oGbThis.selectedTab
        //nLoginUser: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        //nUserLoginBranch : oGbThis.oLogisticSessionData.LoginBranch.Code
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getViewListForBattery",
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
              onCellClicked: (params) => oGbThis.onClickGoToBatteryEntry(params.data?.row_id),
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
  handleExportList(): void {
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'BatteryList');
    }
  addDebugInfo(sDebugText: string) {      
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
    }
  
  }
  
  
  
  