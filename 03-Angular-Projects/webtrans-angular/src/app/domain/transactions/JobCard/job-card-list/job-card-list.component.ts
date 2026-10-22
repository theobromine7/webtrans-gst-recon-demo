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
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';
import { JobCardPrintComponent } from 'src/app/Components/Print/job-card-print/job-card-print.component';
let sGbComponentId = 'LGT_JobCard';  
let oGbThis: any = null;

@Component({
  selector: 'app-job-card-list',
  templateUrl: './job-card-list.component.html',
  styleUrls: ['./job-card-list.component.css']
})
export class JobCardListComponent implements OnInit {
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
     private oLocalStorageService: LocalStorageService ,
     public oRafaiMimetypeHandlar: RafaiMimetypeHandlar ,
     public dialog: MatDialog   
   ) { }
 
   sGbLegacySessionId:string = '';
     lPageDataLoaded: Promise<boolean>;
     sDebugInfo: string = '';
     sGbEntityRowId:string = '-1';   
     sUmbrellaSearchText: string = '';
     lIsProcessEnterKey: boolean = true;
     nNoOfEntriesLoaded: number = 0;
     oJobCardList: any[] = [];  
     oAppVariables: any = {}; 
     oAppDataLists: any = {};   
     CreatedDate: string;
     ToDate: string;
     ServiceId: string = ''; 
     lIsShowOpenjobCardList: boolean = true;
     oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
     selectedTab: 'Open' | 'Closed' = 'Open';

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
   
       this.ToDate = formatDate(today);
       this.CreatedDate = formatDate(sevenDaysAgo);
       oGbThis.oActivatedRoute.queryParams.subscribe(params => {
         oGbThis.sGbLegacySessionId = params['LegacySessionId'];
       });
   
       oGbThis.getJobCardListData(true);
     }
     ngAfterViewChecked() {
      if (oGbThis.lIsShowOpenJobCardList) {
        $('#OpenJobCardViewList').removeClass('add-pointer');
        $('#ClosedJobCardViewList').addClass('add-pointer');
      } else {
        $('#OpenJobCardViewList').addClass('add-pointer');
        $('#ClosedJobCardViewList').removeClass('add-pointer');
      }
    }
  
     onSearchEntries(oEvent: any) {
       oGbThis.lIsProcessEnterKey = false;
       oGbThis.getJobCardListData();
     }
     onSearchInputChange() {
      oGbThis.getJobCardListData();
     }
     GoToJobCardEntry( sEntityRowId: string) {
      let sCommonRoutePath: string = "jobcardentry"
 
      oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling :null}
      );
    } 
    onTabChange(tab: string): void {
      oGbThis.selectedTab = tab;
      oGbThis.rowData= [];
      oGbThis.getJobCardListData();
    }
    getJobCardListData(): void {
     const sGbComponentId = 'LGT_TOOLS';
     let sContext = 'executesp',
       oInputParms: any = {
        
         "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText ,
         "nBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code ,
         "nLoginUser":oGbThis.oLogisticSessionData.LoginUser.Code,
         "dCreatedDate": oGbThis.CreatedDate || null,
         "dToDate": oGbThis.ToDate || null,
         "TabChoice": oGbThis.selectedTab,
       },
       oDataInPackets: any = {
         "ProcedureName": "lgt_sp_getJobCardList",
         "Parms": JSON.stringify(oInputParms),
         "SendSessionData": "False"
       };
     console.log('oInputParms:', oInputParms);
     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
       (oApiResponse: any) => {
         console.log('API Response:', oApiResponse);
         if (oApiResponse) {
           console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
           //oGbThis.oJobCardList = oApiResponse.oDataOutPackets.Result1;
           //oGbThis.nNoOfEntriesLoaded = oGbThis.oJobCardList?.length;
           const result = oApiResponse.oDataOutPackets.Result1;
            oGbThis.rowData = result;
                   console.log("result", result)
                   if (!result?.length) return;
             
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
                                                    <span style="display:flex; gap:10px; align-items:center;">
      
      <span style="cursor: pointer;" class="edit-icon">
        <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
      </span>
      
      <span style="cursor: pointer;" class="print-icon">
        <i class="mdi mdi-printer text-success" title="Print"></i>
      </span>

    </span>`,
                       onCellClicked: (params) => {

                        // Detect which icon was clicked
                        if ((params.event.target as HTMLElement).closest('.edit-icon')) {
                          oGbThis.GoToJobCardEntry(params.data?.row_id);
                        }
                    
                        if ((params.event.target as HTMLElement).closest('.print-icon')) {
                          oGbThis.printJobCard(params.data);
                        }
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

   printJobCard(data: any) {
    console.log("Print clicked:", data);
    if (!data.row_id || data.row_id === '') return;
          const dialogConfig = new MatDialogConfig();
          dialogConfig.width = '80vw';
          dialogConfig.autoFocus = false;
          dialogConfig.panelClass = 'custom-dialog-container';
          dialogConfig.data = { ID: data.row_id };
          this.dialog.open(JobCardPrintComponent, dialogConfig);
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
  handleExportJobCardList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'JobCardList');
  }
}

