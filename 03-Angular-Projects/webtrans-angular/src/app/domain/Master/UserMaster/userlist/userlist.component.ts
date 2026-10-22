import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { DomSanitizer } from '@angular/platform-browser';
import { ActivatedRoute, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
let sGbComponentId = 'LGT_USER';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
@Component({
  selector: 'app-userlist',
  templateUrl: './userlist.component.html',
  styleUrls: ['./userlist.component.css']
})
export class UserlistComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfUserEntriedLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewIndent: boolean = true;
  oUserList: any[] = [{}];
  searchTerm: ObjectReference = { "Code": "-1", "Text": "" };
  P_Department : ObjectReference  = { "Code": "-1", "Text": "" };
  LoginId: String = '';

  oAppDataLists: any = {};
  oDataEntity: any = {};
 //agGrid
 columnDefs: ColDef[] = [];
 rowData: any[] = [];
 defaultColDef: ColDef = {
   floatingFilter: true,
   resizable: true,
   sortable: true,
   filter: true,
   minWidth: 450,
 };
  @ViewChildren('Department', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.getUserListData();
    //oGbThis.getEntryPageData();

  }
  // onSearchChange() {
  //   oGbThis.getUserListData();
  // }
  getUserListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp';
    let oInputParms: any = {
     // sUmbrellaSearchText: `%${this.searchTerm}%`, // Fixed template literal usage

      //sLoginId: oGbThis.LoginId,
      sLoginId: oGbThis.searchTerm.Text || null,     

      sDepartment : oGbThis.P_Department.Text || null
    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getListUser",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
           oGbThis.rowData = result;
           console.log("result", result)
           if (!result.length) return;
     
           const excludeFields = ['RowId','Mobile','Email','Status','UserToAppConfig','UserToUserRole','createdDate','CreatedBy','UpdateDate','ModifydBy','ResetPasswordDate','createdIp','updatedIp'];
     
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
                 // flex: 1,
                 // minWidth: 120,
                 // resizable: true,
                 // sortable: true,
                 // filter: true,
                 // floatingFilter: true,
                 //hide: key.toLowerCase().includes('rowid') || key.toLowerCase().includes('url'),
                 // valueGetter: isDate
                 //   ? (params) => oGbThis.formatIfDate(params.data?.[key])
                 //   : (params) => params.data?.[key]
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
               onCellClicked: (params) => oGbThis.onClickGoToUserEntry(params.data?.RowId),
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
  onClickGoToUserEntry(sEntityRowId: any) {
    let sRoutePath: string = "userentry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        {LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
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
  onSearchUserEntries(oEvent: any) {
    oGbThis.getUserListData();
  }
  handleExportUserList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'UserList');
  }
  



  
}
