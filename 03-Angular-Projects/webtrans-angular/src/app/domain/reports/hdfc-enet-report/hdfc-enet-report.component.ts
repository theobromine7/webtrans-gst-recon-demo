
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import {  ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';
import * as XLSX from 'xlsx';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';   // Vehicle Entry and View list both
let oGbThis: any = null;
//let y: string = '';

let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-hdfc-enet-report',
  templateUrl: './hdfc-enet-report.component.html',
  styleUrls: ['./hdfc-enet-report.component.css']
})
export class HDFCEnetReportComponent implements OnInit {

  
      @ViewChild('agGrid') agGrid!: AgGridAngular;
      public tableHeaders: string[] = [];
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
      //agGrid
       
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
        
         sGbLegacySessionId: string = '';
         sGbEntityRowId: string = '-1';
       
         sUmbrellaSearchText: string = '';
         lIsProcessEnterKey: boolean = true;
         nNoOfVehicleEntriedLoaded: number = 0;
         sDebugInfo: string = '';
         sUxMsg: string = '';
         sUxMsgMode: string = '';
         lPageDataLoaded: Promise<boolean>;
         nComboSetupStage: number = 0;
         //oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
         lDirectPrintNewVehicle: boolean = true;
         oAreaList: any[] = [{}];
         searchTerm: string = ''; 
         nNoOfEntriesLoaded: number = 0;
         oTripCategoryList: any[] = [];
         oAppVariables: any = {};
         oAppDataLists: any = {};
         recSearchText: string = '';
         sFromDate: String = '';
           oDataEntity: any = {};
         sToDate: String = '';
        
       ngOnInit(): void {
         oGbThis = this;
         oGbThis.oActivatedRoute.queryParams.subscribe(params => {
           oGbThis.sGbLegacySessionId = params['LegacySessionId'];
         });
         const today = new Date();
      const oneMonthBack = new Date();
      oneMonthBack.setMonth(today.getMonth() - 1);
    
      oGbThis.sToDate   = today.toISOString().split('T')[0];         // yyyy-MM-dd
      oGbThis.sFromDate = oneMonthBack.toISOString().split('T')[0];  // yyyy-MM-dd
       oGbThis.getcityListData()
     }
     
     
     //for search on veiwList page
     
     onSearchEntries(oEvent: any) {
       oGbThis.lIsProcessEnterKey = false;
       oGbThis.getcityListData(false);
     }
     onSearchInputChange() {
       oGbThis.getcityListData();
     }
     onSearchClick(): void {
       console.log("Search button clicked. Filtering data...");
       oGbThis.getcityListData();
     }
     
  
     onClickTab(oEvent: any) {
       let lReloadVehicleViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     
     
       if ( (sClickedTabId === 'OpenCityViewList') && (!oGbThis.lIsShowOpenAreaList) ) {
         lReloadVehicleViewList = true;
       } else if ( (oEvent.target.id !== 'OpenCityViewList') && (oGbThis.lIsShowOpenAreaList) ) {
         lReloadVehicleViewList = true;
       }
     
       oGbThis.lIsShowOpenAreaList = (oEvent.target.id === 'OpenCityViewList') ? true : false;    
       if (lReloadVehicleViewList) {
         oGbThis.oAreaList = [];
         oGbThis.getcityListData();
       }
     }
  
     
     onClickGoToCityEntry(sEntityRowId: any) {
       let sRoutePath: string = "city-entry";
     
       oGbThis.oRouter.navigate([sRoutePath], {
         queryParams:
           { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
         queryParamsHandling: null
       }
       );
     }
    
     
     
     getcityListData(): void {
        
           let sContext = 'executesp',
           oInputParms: any = {
              FromDate: oGbThis.sFromDate,
              ToDate: oGbThis.sToDate
           },
           oDataInPackets: any = {
             "ProcedureName": "lgt_HDFCReport",
             "Parms": JSON.stringify(oInputParms),
             "SendSessionData": "false"
           };
         oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            //        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
            // oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
            // oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            // console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
    
               oGbThis.lPageDataLoaded = Promise.resolve(true);
          //oGbThis.oGPSDeviceList = oApiResponse.oDataOutPackets.Result1;
           const result = oApiResponse.oDataOutPackets.Result1 || [];
           oGbThis.rowData = result;
           console.log("result", result)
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
            //  {
            //    onCellClicked: (params) => oGbThis.onClickGoToCityEntry(params.data?.RowId),
            //    sortable: false,
            //    filter: false,
            //  },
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
       this.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'HDFC_ENET_REPORT');
     }
     
     addDebugInfo(sDebugText: string) {
       oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
     }
     
  
   
  
    // NEW — Excel export handled locally, service untouched
    handleExportListExcel(): void {
      this.exportToExcelLocal(oGbThis.rowData, 'HDFC_ENET_REPORT', ['No']);
    }
  
    private exportToExcelLocal(rowData: any[], fileName: string, textColumns: string[] = []): void {
      if (!rowData || !rowData.length) {
        return;
      }
  
      const worksheet: XLSX.WorkSheet = XLSX.utils.json_to_sheet(rowData);
      const headers = Object.keys(rowData[0]);
  
      rowData.forEach((row, rowIndex) => {
        headers.forEach((header, colIndex) => {
          if (textColumns.includes(header)) {
            const cellRef = XLSX.utils.encode_cell({ r: rowIndex + 1, c: colIndex }); // +1 skips header row
            const cell = worksheet[cellRef];
            if (cell) {
              cell.t = 's';                 // force type = string
              cell.v = String(cell.v);      // force value = string
              cell.z = '@';                 // force display format = Text
            }
          }
        });
      });
  
      const workbook: XLSX.WorkBook = {
        Sheets: { data: worksheet },
        SheetNames: ['data']
      };
  
      const excelBuffer: any = XLSX.write(workbook, { bookType: 'xlsx', type: 'array' });
      this.saveExcelFileLocal(excelBuffer, fileName);
    }
  
    private saveExcelFileLocal(buffer: any, fileName: string): void {
      const data: Blob = new Blob([buffer], {
        type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;charset=UTF-8'
      });
      const url = window.URL.createObjectURL(data);
      const link = document.createElement('a');
      link.href = url;
      link.download = `${fileName}_${new Date().getTime()}.xlsx`;
      link.click();
      window.URL.revokeObjectURL(url);
    }
     
     }
     
     
    
  