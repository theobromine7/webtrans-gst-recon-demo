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
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
let sGbComponentId = 'LGT_ServiceEntry';  
let oGbThis: any = null;

@Component({
  selector: 'app-service-entry-list',
  templateUrl: './service-entry-list.component.html',
  styleUrls: ['./service-entry-list.component.css']
})

export class ServiceEntryListComponent implements OnInit {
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
     oServiceEntryList: any[] = [];  
     oAppVariables: any = {}; 
     oAppDataLists: any = {};   
     CreatedDate: string;
     ServiceId: string = ''; 
     oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
     selectedTab: 'Open' | 'Closed' = 'Open';

     ngOnInit(): void {
       oGbThis = this;
   
       oGbThis.oActivatedRoute.queryParams.subscribe(params => {
         oGbThis.sGbLegacySessionId = params['LegacySessionId'];
       });
   
       oGbThis.getServiceEntryListData(true);
     }
   
     onSearchEntries(oEvent: any) {
       oGbThis.lIsProcessEnterKey = false;
       oGbThis.getServiceEntryListData();
     }
    
     GoToServiceEntry( sEntityRowId: string) {
      let sCommonRoutePath: string = "serviceentry"
 
      oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling :null}
      );
    } 
    onTabChange(tab: string): void {
      oGbThis.selectedTab = tab;
      oGbThis.rowData= [];
      oGbThis.getServiceEntryListData();
    }
    getServiceEntryListData(): void {
     const sGbComponentId = 'LGT_TOOLS';
     let sContext = 'executesp',
       oInputParms: any = {
        
         "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText ,
         "nBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code ,
         "nLoginUser":oGbThis.oLogisticSessionData.LoginUser.Code,
         "dCreatedDate": oGbThis.CreatedDate || null,
        
       },
       oDataInPackets: any = {
         "ProcedureName": "lgt_sp_getServiceEntryList",
         "Parms": JSON.stringify(oInputParms),
         "SendSessionData": "False"
       };
     console.log('oInputParms:', oInputParms);
     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
       (oApiResponse: any) => {
         console.log('API Response:', oApiResponse);
         if (oApiResponse) {
           console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
           //oGbThis.oServiceEntryList = oApiResponse.oDataOutPackets.Result1;
           //oGbThis.nNoOfEntriesLoaded = oGbThis.oServiceEntryList?.length;
           const result = oApiResponse.oDataOutPackets.Result1;
            oGbThis.rowData = result;
                   console.log("result", result)
                   if (!result.length) return;
             
                   const excludeFields = ['row_id','url','vehicle2vehicle','Driver_Code','assigned_to2user'];
             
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
                       headerName: 'Action',
                       field: 'edit',
                       width: 20,
                       minWidth: 20,
                       pinned: 'left',
                       cellRenderer: () => `
                                                   <span style="cursor: pointer;">
                                                     <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                                                   </span>`,
                       onCellClicked: (params) => oGbThis.GoToServiceEntry(params.data?.row_id),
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
}

