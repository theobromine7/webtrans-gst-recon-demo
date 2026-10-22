import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { FormsModule } from '@angular/forms';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_DISTANCE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbGdmEnableDisableDataMatrix: any = {};
let viewType = "branchToBranch";


@Component({
  selector: 'app-distanceviewlist',
  templateUrl: './distanceviewlist.component.html',
  styleUrls: ['./distanceviewlist.component.css']
})
export class DistanceviewlistComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

    constructor(private oActivatedRoute: ActivatedRoute,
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
  nNoOfDistanceEntriedLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  selectedType: string = 'branchToBranch';
  public tableHeaders: string[] = [];
  oData: any[] = [{}];
  flagvalue: number = 0;
  oDistanceList: any[] = [{}];

  originalTableHeaders: string[] = [];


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
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      
    });

    oGbThis.getData();
  }



  onSearchDistanceEntries() {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getDistanceListData();
  }

  onClickGoToDistanceEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "distanceentry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId, flag: this.selectedType },
      queryParamsHandling: null
    }
    );
  }


 
  
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        // "lIsShowOpenGdmList": oGbThis.lIsShowOpenGdmList.toString()
      },
      oDataInPackets: any = { "DistanceViewListSearchParms": JSON.stringify(oInputParms) };
    console.log(oDataInPackets);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oGdmList = oApiResponse.oDataOutPackets.Result1;
      //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oGdmList));
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfDistanceEntriedLoaded = oGbThis.oBranchToBranchList.length;
    });

  }
  getData(): void {

    let lReadyToCallApi = false, sContext = 'executesp';
    sGbComponentId = 'LGT_TOOLS';
    const oParams = {
      "flag": 0,

    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getDistanceViewList",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)
    };


    //oDataInPackets: any =  JSON.stringify(oInputParms);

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
                  onCellClicked: (params) => oGbThis.onClickGoToDistanceEntry(null,params.data?.row_id),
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



  onClickEdit(oEvent: any, sEntityRowId: any) {

  }
  getDistanceListData(): void {
    let lReadyToCallApi = false, sContext = 'executesp', sGbComponentId = 'LGT_TOOLS', flag = 0;
    if (this.selectedType === "branchToBranch") {
      flag = 0;
    }
    else if (this.selectedType === "branchToArea") {
      flag = 1;
    }
    else if (this.selectedType === "pincodeToPincode") {
      flag = 2;
    }


    let oInputParms: any = {

      "Flag": flag.toString(),
      "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
    }


    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getDistanceViewList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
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
                 onCellClicked: (params) => oGbThis.onClickGoToDistanceEntry(null,params.data?.row_id),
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




  //for toggle button
  toggleTab(tabId: string): void {
    this.selectedType = tabId;
    this.getDistanceListData();
  }


  // Get the modal target based on the selected tab
  getModalTarget(): string {
    switch (this.selectedType) {
      case 'branchToBranch':
        return '#ADDBranchToBranch';
      case 'branchToArea':
        return '#ADDBranchToArea';
      case 'pincodeToPincode':
        return '#ADDPincodeToPincode';
      default:
        return '';
    }
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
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
 

  exportTableData(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'DistanceList');
  }

}


