import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_PURCHASE';  
let oGbThis: any = null;
@Component({
  selector: 'app-purchase-view-list',
  templateUrl: './purchase-view-list.component.html',
  styleUrls: ['./purchase-view-list.component.css']
})
export class PurchaseViewListComponent implements OnInit {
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
  FromDate: string | null = null;
  ToDate: string | null = null;
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenReceiptList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfReceiptEntriedLoaded: number = 0;
  oReceiptList: any[] = [{}];
  recSearchText: string = '';
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 300,
  };
    oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    ngOnInit(): void {
      oGbThis = this;
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      });
      oGbThis.getPurchaseListData()
      console.log("Logistics Session Date:-",oGbThis.oLogisticSessionData);
    }
    ngAfterViewChecked() {
      if (oGbThis.lIsShowOpenReceiptList) {
        $('#OpenReceiptViewList').removeClass('add-pointer');
        $('#ClosedReceiptViewList').addClass('add-pointer');
      } else {
        $('#OpenReceiptViewList').addClass('add-pointer');
        $('#ClosedReceiptViewList').removeClass('add-pointer');
      }
    }
    
    onClickTab(oEvent: any) {
      let lReloadReceiptViewList: boolean = false, sClickedTabId: string = oEvent.target.id;
  
      if ((sClickedTabId === 'OpenReceiptViewList') && (!oGbThis.lIsShowOpenReceiptList)) {
        lReloadReceiptViewList = true;
      } else if ((oEvent.target.id !== 'OpenReceiptViewList') && (oGbThis.lIsShowOpenReceiptList)) {
        lReloadReceiptViewList = true;
      }
  
      oGbThis.lIsShowOpenReceiptList = (oEvent.target.id === 'OpenReceiptViewList') ? true : false;
      if (lReloadReceiptViewList) {
        oGbThis.oReceiptList = [];
        oGbThis.getPurchaseListData();
      }
    }
    onSearchReceiptEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.getPurchaseListData();
    }
    onSearchClick(): void {
    
      console.log("Search button clicked. Filtering data...");
      oGbThis.getPurchaseListData();
    }
    onClickGoToReceiptEntry(sEntityRowId: any) {
      let sRoutePath: string = "PurchaseEntry";
  
      oGbThis.oRouter.navigate([sRoutePath], {
        queryParams:
          { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    }
    onSearchInputChange() {
      oGbThis.getPurchaseListData();
  
    }
    getPurchaseListData(): void {
           let lReadyToCallApi = false, sContext = 'executesp',
             oInputParms: any = {

              nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,
              nLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
              sUmbrellaSearchText: `%${oGbThis.recSearchText}%`,
              lIsShowOpenReceiptList: ''
             },
             oDataInPackets: any = {
               "ProcedureName": "lgt_sp_getPurchaseList",
               "Parms": JSON.stringify(oInputParms),
               "SendSessionData": "false"
             };
           console.log("oDataInPackets", oDataInPackets)
           oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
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
        addDebugInfo(sDebugText: string) {
          oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
        }
        handleExportList(): void {
          oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'Purchaseviewlist');
        } 
    
 


}
