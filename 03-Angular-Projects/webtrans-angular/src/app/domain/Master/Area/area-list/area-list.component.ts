import { Component, OnInit, Renderer2, ViewChild } from '@angular/core';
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
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';


let sGbComponentId = 'LGT_AREA_MASTER'; 
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};
@Component({
  selector: 'app-area-list',
  templateUrl:'./area-list.component.html',
  styleUrls: ['./area-list.component.css']
})
export class AreaListComponent implements OnInit {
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
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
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
    oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    
    lDirectPrintNewVehicle: boolean = true;
    oAreaList: any[] = [{}];
    searchTerm: string = '';
   
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
  });
  oGbThis.getAreaListData()
}

//for search on veiwList page
onSearchChangearea(){
  oGbThis.getAreaListData();
}
onSearchAreaEntries(oEvent: any) {
  this.getAreaListData(); 
}


ngAfterViewChecked() {
  if (oGbThis.lIsShowOpenVhicleList) {
      $('#OpenVehicleViewList').removeClass('add-pointer');
      $('#ClosedVehicleViewList').addClass('add-pointer');
  } else {
      $('#OpenVehicleViewList').addClass('add-pointer');
      $('#ClosedVehicleViewList').removeClass('add-pointer');
  }        
}

onClickTab(oEvent: any) {
  let lReloadVehicleViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

  if ( (sClickedTabId === 'OpenVehicleViewList') && (!oGbThis.lIsShowOpenAreaList) ) {
    lReloadVehicleViewList = true;
  } else if ( (oEvent.target.id !== 'OpenVehicleViewList') && (oGbThis.lIsShowOpenAreaList) ) {
    lReloadVehicleViewList = true;
  }

  oGbThis.lIsShowOpenAreaList = (oEvent.target.id === 'OpenVehicleViewList') ? true : false;    
  if (lReloadVehicleViewList) {
    oGbThis.oAreaList = [];
    oGbThis.getAreaListData();
  }
}



onClickGoToAreaEntry( sEntityRowId:any) {
  console.log("Selected row_id:", sEntityRowId);
  
  let sRoutePath: string = "/App/area-entry";   
  oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
    this.oRouter.navigate(
      [sRoutePath], {
        queryParams:
          {LegacySessionId: oGbThis.sGbLegacySessionId,  EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
    )
  });
  
}



getAreaListData(): void {
  const sGbComponentId = 'LGT_TOOLS';
  let sContext = 'executesp',
    oInputParms: any = {
      sUmbrellaSearchText: `%${this.searchTerm}%` 
     },
    oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getAreaList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };
  console.log('datainpackets:', oDataInPackets);
  this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
    (oApiResponse: any) => {
      console.log('API Response:', oApiResponse);
      if (oApiResponse) {
        // console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
        // this.oAreaList = oApiResponse.oDataOutPackets.Result1;
        // this.nNoOfVehicleEntriedLoaded = this.oAreaList.length;
        const result = oApiResponse.oDataOutPackets.Result1 || [];
              oGbThis.rowData = result;
              console.log("result", result)
              if (!result.length) return;
        
              const excludeFields = ['RowId', 'URL'];
        
              // const dynamicCols: ColDef[] = Object.keys(result[0])
              //   .filter(key => !excludeFields.includes(key))
              //   .map((key) => ({
              //     headerName: oGbThis.formatHeaderName(key),
              //     field: key,
              //     valueFormatter: (params) => oGbThis.formatIfDate(params.value),
              //   }));
              const dynamicCols: ColDef[] = Object.keys(result[0]).filter(key => !excludeFields.includes(key)).map((key) => {
                const sampleValue = result[0][key];
                const isDate = this.isDateTime(sampleValue);
              
                return {
                  headerName: this.formatHeaderName(key),
                   field: key,
                  // flex: 1,
                  // minWidth: 120,
                  // resizable: true,
                  // sortable: true,
                  // filter: true,
                  // floatingFilter: true,
                  //hide: key.toLowerCase().includes('rowid') || key.toLowerCase().includes('url'),
                  valueGetter: isDate
                    ? (params) => this.formatIfDate(params.data?.[key])
                    : (params) => params.data?.[key]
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
                  onCellClicked: (params) => oGbThis.onClickGoToAreaEntry(params.data?.RowId),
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
formatDisplayDate(dDate:any): string {
  return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
}

formatHeaderName(key: string): string {
  return key.replace(/([a-z])([A-Z])/g, '$1 $2');
}

formatIfDate(value: any): string {
  if (!value) return value;
  return this.isDateTime(value) ? this.oRafaiOrmWrapper.formatDisplayDate(value) : value;
}

isDateTime(value: any): boolean {
  if (typeof value !== 'string') return false;
  const isoDateRegex = /^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}(:\d{2})?)?$/;
  const altDateRegex = /^\d{2}\/\d{2}\/\d{4}$/;
  return (isoDateRegex.test(value) || altDateRegex.test(value)) && !isNaN(Date.parse(value));
}




handleExportList(): void {
  oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'AreaList' );
}

}
