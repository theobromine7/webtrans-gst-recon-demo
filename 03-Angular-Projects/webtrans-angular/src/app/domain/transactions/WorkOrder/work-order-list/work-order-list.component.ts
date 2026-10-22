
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
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
let sGbComponentId = 'LGT_WorkOrder';  
let oGbThis: any = null;


@Component({
  selector: 'app-work-order-list',
  templateUrl: './work-order-list.component.html',
  styleUrls: ['./work-order-list.component.css']
})

export class WorkOrderListComponent implements OnInit {
@ViewChild('agGrid') agGrid!: AgGridAngular;

 //agGrid
 columnDefs: ColDef[] = [];
 rowData: any[] = [];
 defaultColDef: ColDef = {
   floatingFilter: true,
   resizable: true,
   sortable: true,
   filter: true,
   // minWidth: 450,
 };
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
 
   sGbLegacySessionId:string = '';
     lPageDataLoaded: Promise<boolean>;
     sDebugInfo: string = '';
     sGbEntityRowId:string = '-1';   
     sUmbrellaSearchText: string = '';
     lIsProcessEnterKey: boolean = true;
     nNoOfEntriesLoaded: number = 0;
     oWorkOrderList: any[] = [];  
     oAppVariables: any = {}; 
     oAppDataLists: any = {};    
     oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
     selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
     CreatedDate: string;
     WorkOrderId: string = ''; 
     ngOnInit(): void {
       oGbThis = this;
   
       oGbThis.oActivatedRoute.queryParams.subscribe(params => {
         oGbThis.sGbLegacySessionId = params['LegacySessionId'];
       });
   
       oGbThis.getWorkOrderListData(true);
     }
   
     onSearchEntries(oEvent: any) {
       oGbThis.lIsProcessEnterKey = false;
       oGbThis.getWorkOrderListData();
     }
    
     GoToWorkOrderEntry(sEntityRowId: string) {
      let sCommonRoutePath: string = "workorderentry"
 
      oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling :null}
      );
    } 
    GoToServiceEntry(nWorkOrderRowId: number) {
      event.stopPropagation(); 
      // Example: Navigate to service entry page
      let sRoutePath: string = "serviceentry";
      oGbThis.oRouter.navigate([sRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityWorkOrderRowId: nWorkOrderRowId },
        queryParamsHandling :null}
      );
    }
    getWorkOrderListData(): void {
     const sGbComponentId = 'LGT_TOOLS';
     let sContext = 'executesp',
       oInputParms: any = {
        
         "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText ,
         "nBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code ,
         "nLoginUser":oGbThis.oLogisticSessionData.LoginUser.Code,
         "dCreatedDate": oGbThis.CreatedDate || null,
         TabChoice: oGbThis.selectedTab,
        
       },
       oDataInPackets: any = {
         "ProcedureName": "lgt_sp_getWorkOrderList",
         "Parms": JSON.stringify(oInputParms),
         "SendSessionData": "False"
       };
     console.log('oInputParms:', oInputParms);
     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
       (oApiResponse: any) => {
         console.log('API Response:', oApiResponse);
         if (oApiResponse) {
           console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
          // oGbThis.oWorkOrderList = oApiResponse.oDataOutPackets.Result1;
          // oGbThis.nNoOfEntriesLoaded = oGbThis.oWorkOrderList?.length;
            const result = oApiResponse.oDataOutPackets.Result1;
                       oGbThis.rowData = result;
                              console.log("result", result)
                              if (!result.length) return;
                        
                              const excludeFields = ['row_id','vehicle2vehicle','Driver_Code','assigned_to2user'];
                        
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
                                    filter: 'agTextColumnFilter',
                                    filterParams: {
                                      textCustomComparator: (filter, value, filterText) => {
                                        if (!value || !filterText) return false;
                                        const terms = filterText.split(',').map(s => s.trim().toLowerCase());
                                        return terms.includes(value.toString().toLowerCase());
                                      },
                                    },
                                    valueFormatter: isDate
                                      ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                                      : undefined,
                                  };
                                });
                                oGbThis.columnDefs = [
                                  {
                                    headerName: 'Edit',
                                    field: 'edit',
                                    width: 60,
                                    pinned: 'left',
                                    cellRenderer: (params) => {
                                      const span = document.createElement('span');
                                      const isOpen = oGbThis.selectedTab === 'Open';
                                
                                      const icon = document.createElement('i');
                                      icon.classList.add('mdi', 'mdi-pencil', 'action-icon-table', 'action-btn-table');
                                      icon.classList.add(isOpen ? 'text-primary' : 'text-muted');
                                      span.style.cursor = isOpen ? 'pointer' : 'not-allowed';
                                      span.title = isOpen ? 'View / Edit' : 'Editing disabled for closed work orders';
                                
                                      if (isOpen) {
                                        span.addEventListener('click', () =>
                                          oGbThis.GoToServiceEntry(params.data?.row_id)
                                        );
                                      }
                                
                                      span.appendChild(icon);
                                      return span;
                                    },
                                    sortable: false,
                                    filter: false,
                                  },
                                  {
                                    headerName: 'Service Entry',
                                    field: 'goToService',
                                    width: 80,
                                    pinned: 'left',
                                    cellRenderer: (params) => {
                                      const span = document.createElement('span');
                                      const isOpen = oGbThis.selectedTab === 'Open';
                                
                                      const icon = document.createElement('span');
                                      icon.textContent = '➡️';
                                      icon.style.fontSize = '18px';
                                      icon.style.color = isOpen ? '#17a2b8' : '#999';
                                      span.style.cursor = isOpen ? 'pointer' : 'not-allowed';
                                      span.title = isOpen ? 'Go To Service Entry' : 'Service entry disabled for closed work orders';
                                
                                      if (isOpen) {
                                        span.addEventListener('click', () =>
                                          oGbThis.GoToServiceEntry(params.data?.row_id)
                                        );
                                      }
                                
                                      span.appendChild(icon);
                                      return span;
                                    },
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
                        
         } else {
           console.error('No API response received');
         }
       }
     );
   }
   addDebugInfo(sDebugText: string) {      
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.rowData= [];
    oGbThis.getWorkOrderListData();
  }
}
