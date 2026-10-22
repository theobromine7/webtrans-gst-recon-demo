import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
// AG Grid Imports and dependencies (REQUIRED)
import { ColDef, GridReadyEvent, GridApi } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-reasonmasterviewlist',
  templateUrl: './reasonmasterviewlist.component.html',
  styleUrls: ['./reasonmasterviewlist.component.css']
})
export class ReasonmasterviewlistComponent implements OnInit {

  @ViewChild('agGrid') agGrid!: AgGridAngular;
       private gridApi!: GridApi; // Store Grid API
     
       constructor(private oActivatedRoute: ActivatedRoute,
         private oRouter: Router,
         public oRestApiService: RestApiService,
         public oRafaiOrmWrapper: RafaiOrmWrapper,
         private oComboDialogService: ComboDialogService,
         private oRenderer: Renderer2,
         private oManageClientData: ManageClientData,
         private oLocalStorageService: LocalStorageService,
         // Inject RafaiMimetypeHandlar for export capability
         public oRafaiMimetypeHandlar: RafaiMimetypeHandlar) { }
     
       sGbLegacySessionId: string = '';
       lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
       sDebugInfo: string = '';
       sGbEntityRowId: string = '-1';
       lIsProcessEnterKey: boolean = true;
       nNoOfEntriesLoaded: number = 0;
       oviewList: any[] = [];
       oAppVariables: any = {};
       oAppDataLists: any = {};
       sUmbrellaSearchText: string = '';
     
       // AG Grid Properties (REQUIRED)
       columnDefs: ColDef[] = [];
       rowData: any[] = []; 
       defaultColDef: ColDef = {
         floatingFilter: true,
         resizable: true,
         sortable: true,
         filter: true,
         minWidth: 150,
       };
     
       ngOnInit(): void {
         oGbThis = this;
     
         oGbThis.oActivatedRoute.queryParams.subscribe(params => {
           oGbThis.sGbLegacySessionId = params['LegacySessionId'];
         });
         oGbThis.getReasonMasterListData();
       }
     
     
       onGridReady(params: GridReadyEvent) {
         this.gridApi = params.api;
         this.gridApi.sizeColumnsToFit();
       }
     
       onClickGoToReasonMasterEntry(sEntityRowId: any) {
         let sRoutePath: string = "reason_master_entry";
     
         oGbThis.oRouter.navigate([sRoutePath], {
           queryParams:
             { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
           queryParamsHandling: null
         }
         );
       }
     
       getReasonMasterListData(): void {
         oGbThis.lPageDataLoaded = Promise.resolve(false);
     
         const sGbComponentId = 'LGT_TOOLS';
         let sContext = 'executesp',
           oInputParms: any = {
             "sUmbrellaSearchText": `%${oGbThis.sUmbrellaSearchText}%`
           },
     
           oDataInPackets: any = {
             "ProcedureName": "lgt_sp_getReasonMasterList",
             "Parms": JSON.stringify(oInputParms),
             "SendSessionData": "False"
           };
     
         oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
           (oApiResponse: any) => {
             const result = oApiResponse?.oDataOutPackets?.Result1 || [];
     
             oGbThis.rowData = result;
             oGbThis.oviewList = result;
             oGbThis.nNoOfEntriesLoaded = result.length;
     
             if (!result.length && oGbThis.columnDefs.length === 0) {
               oGbThis.lPageDataLoaded = Promise.resolve(true);
               return;
             }
     
             if (result.length > 0 && oGbThis.columnDefs.length === 0) {
               const excludeFields = ['row_id'];
     
               const dynamicCols: ColDef[] = Object.keys(result[0])
                 .filter(key => !excludeFields.includes(key)).map((key) => {
                   const isDate = oGbThis.isDateColumn(key);
                   return {
                     headerName: oGbThis.formatHeaderName(key),
                     field: key,
                     minWidth: 200,
                     valueFormatter: isDate
                       ? (params: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                       : undefined,
                   };
                 });
     
               oGbThis.columnDefs = [
                 {
                   headerName: 'Action',
                   field: 'edit',
                   width: 100,
                   minWidth: 80,
                   maxWidth: 120,
                   pinned: 'left',
                   cellRenderer: () => `
     <span style="cursor: pointer;">
       <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
     </span>`,
                   onCellClicked: (params: any) => oGbThis.onClickGoToReasonMasterEntry(params.data?.row_id),
                   sortable: false,
                   filter: false,
                   floatingFilter: false,
                 },
                 ...dynamicCols,
               ];
             }
     
             if (oGbThis.gridApi) {
               oGbThis.gridApi.sizeColumnsToFit();
             } else {
               setTimeout(() => {
                 if (oGbThis.gridApi) {
                   oGbThis.gridApi.sizeColumnsToFit();
                 }
               }, 50);
             }
     
             oGbThis.lPageDataLoaded = Promise.resolve(true);
           }
         );
       }
     
       onSearchHsnMasterEntries(oEvent: any) {
         oGbThis.lIsProcessEnterKey = false;
         oGbThis.getReasonMasterListData();
       }
     
       formatHeaderName(key: string): string {
         return key.replace(/([a-z])([A-Z])/g, '$1 $2');
       }
     
       isDateColumn(header: string): boolean {
         return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
       }
     
       handleExportList(): void {
         oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'HsnMasterList');
       }
     
       addDebugInfo(sDebugText: string) {
         oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
       }
     }