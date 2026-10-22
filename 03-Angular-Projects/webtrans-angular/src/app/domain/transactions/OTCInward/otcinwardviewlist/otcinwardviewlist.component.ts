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
  selector: 'app-otcinwardviewlist',
  templateUrl: './otcinwardviewlist.component.html',
  styleUrls: ['./otcinwardviewlist.component.css']
})
export class OTCinwardviewlistComponent implements OnInit {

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
    nNoOfOTCInwardEntriedLoaded: number = 0;
    oOTCInwardList: any[] = [];
    oAppVariables: any = {};
    oAppDataLists: any = {};
    //searchTerm: string ='';
    recSearchText: string = '';
    lIsShowOpenOTCInwardList: boolean = true;
  
    //agGrid
    columnDefs: ColDef[] = [];
    rowData: any[] = [];
    defaultColDef: ColDef = {
      floatingFilter: true,
      resizable: true,
      sortable: true,
      filter: true,
      minWidth: 250,
    };
  
    // ngOnInit(): void {
    //   oGbThis = this;
    //   oGbThis.oActivatedRoute.queryParams.subscribe(params => {
    //     oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    //   });
  
    //   oGbThis.getOTCInwardListData(true);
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
     
      oGbThis.getOTCInwardListData(true);
    }
   
    ngAfterViewChecked() {
      if (oGbThis.lIsShowOpenOTCInwardList) {
        $('#OpenOTCInwardViewList').removeClass('add-pointer');
        $('#ClosedOTCInwardViewList').addClass('add-pointer');
      } else {
        $('#OpenOTCInwardViewList').addClass('add-pointer');
        $('#ClosedOTCInwardViewList').removeClass('add-pointer');
      }
    }
  
    onClickTab(oEvent: any) {
      let lReloadOTCInwardViewList: boolean = false, sClickedTabId: string = oEvent.target.id;
  
      if ((sClickedTabId === 'OpenOTCInwardViewList') && (!oGbThis.lIsShowOpenOTCInwardList)) {
        lReloadOTCInwardViewList = true;
      } else if ((oEvent.target.id !== 'OpenOTCInwardViewList') && (oGbThis.lIsShowOpenOTCInwardList)) {
        lReloadOTCInwardViewList = true;
      }
  
      oGbThis.lIsShowOpenOTCInwardList = (oEvent.target.id === 'OpenOTCInwardViewList') ? true : false;
      if (lReloadOTCInwardViewList) {
        oGbThis.oOTCInwardList = [];
        oGbThis.getOTCInwardListData();
      }
    }
    onSearchOTCInwardEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.getOTCInwardListData(false);
    }
    onSearchClick(): void {
      console.log("Search button clicked. Filtering data...");
      oGbThis.getOTCInwardListData();
    }
    onClickGoToOTCInwardEntry(sEntityRowId: any) {
      let sRoutePath: string = "otcinwardentry";
  
      oGbThis.oRouter.navigate([sRoutePath], {
        queryParams:
          { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    }
    onSearchInputChange() {
      oGbThis.getOTCInwardListData();
  
    }
    getOTCInwardListData(): void {
      let lReadyToCallApi = false,
        sContext = 'executesp',
        oInputParms: any = {
          FromDate: oGbThis.Fromdate,
          ToDate: oGbThis.Todate,
          "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
          // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
          "lIsShowOpenOTCInwardList": oGbThis.lIsShowOpenOTCInwardList.toString()
        },
  
        oDataInPackets: any = {
          "ProcedureName": "lgt_sp_OTC_InwardViewlist",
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
            onCellClicked: (params) => oGbThis.onClickGoToOTCInwardEntry(params.data?.row_id),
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
    handleExportOTCInwardList(): void {
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'OTCInwardList');
    }
    addDebugInfo(sDebugText: string) {
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
    }
  

}
