import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { merge } from 'jquery';
import { DatePipe } from '@angular/common';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import {ChangeDetectionStrategy} from '@angular/core';
import {MatButtonToggleModule} from '@angular/material/button-toggle';
import {MatCheckboxModule} from '@angular/material/checkbox';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';



let sGbComponentId = 'LGT_INDENT';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-indentlist',
  templateUrl: './indentlist.component.html',
  styleUrls: ['./indentlist.component.css']
})
export class IndentlistComponent implements OnInit {
    @ViewChild('agGrid') agGrid!: AgGridAngular;

    oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  
  selectedValue: string = 'open'; // Default selection
  MovementType = { "Code": "-1", "Text": "" };
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfIndentEntriedLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  lDirectPrintNewIndent: boolean = true;
  oIndentList: any[] = [{}];
  oAppDataLists: any = {};
  oDataEntity: any = {};
  LoadId: string = '';
  LrId: String = '';
  CreatedDate: string;
  OperationalStatus : ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignee : ObjectReference  = { "Code": "-1", "Text": "" };
  P_Consignor : ObjectReference  = { "Code": "-1", "Text": "" };
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  DataState: { DBAction: 2, Valid: true, Filtered: false }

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
  //agGrid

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

  @ViewChildren('Consignor,Consignee,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  ngOnInit(): void {
    oGbThis = this;
    
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.selectedValue = 'open';
    oGbThis.getIndentListData();
    oGbThis.getEntryPageData();
  }
  
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getIndentListData();
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_INDENT', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }
  onClickGoToIndentEntry( sEntityRowId: any) {
    let sRoutePath: string = "/indent";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectCustomerLocation':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.IndentHead.Customer.Code;
        break;
      case 'SelectCustomerBusinessUnit':
        oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.IndentHead.Location.Code;
        break;

    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'selectparty_consignor':
        oGbThis.P_Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.P_Consignor.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Consignor';
        break;
      case 'selectparty_consignee':
        oGbThis.P_Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.P_Consignee.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Consignee';
        break;

      default:
    }
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
        let oPageFkFieldsKeys: any = {};
          let oEmptyFk: ObjectReference = {"Code": "-1", "Text": null};
          switch (sSearchDataConfigId) {
            case 'selectparty_consignor':
                  oGbThis.P_Consignor = oEmptyFk;
              sFieldName = 'Consignor';
            break
            case 'selectparty_consignee':
                  oGbThis.P_Consignee = oEmptyFk;
              sFieldName = 'Consignee';
            break;
          default:
        }
        return oPageFkFieldsKeys;
  }
  
  getIndentListData(): void {

    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sLoadId: oGbThis.LoadId,
        sLrId: oGbThis.LrId,
        dCreatedDate: oGbThis.CreatedDate || null,
        sConsignor: oGbThis.P_Consignor.Text || null,
        sConsignee: oGbThis.P_Consignee.Text || null,
        sLrOpsStatus: oGbThis.MovementType.Code || null,
        TabChoice: oGbThis.selectedTab,
        nLoginUser: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        nUserLoginBranch : oGbThis.oLogisticSessionData.LoginBranch.Code,
        LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId
      },

      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_indent_getSearchBrowseResult",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('oInputParms', oInputParms)

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function
      (oApiResponse: any) {
      // oGbThis.oIndentList = oApiResponse.oDataOutPackets.Result1;
      // console.log("Data", oApiResponse.oDataOutPackets.Result1);
      // //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oIndentList));
      // oGbThis.lIsProcessEnterKey = true;
      // oGbThis.nNoOfIndentEntriedLoaded = oGbThis.oIndentList?.length;
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;

      const excludeFields = ['RowId','Rfq_Code','Action', 'url'];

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
          // Add hyperlink renderers for specific fields
          let cellRenderer: any = undefined;
          let onCellClicked: any = undefined;
      
          if (key === 'Indent ID') {
            cellRenderer = (params: any) => {
              return `<span style="color: #007bff; text-decoration: underline; cursor: pointer;">${params.value}</span>`;
            };
            onCellClicked = (params: any) => {
              oGbThis.oRouter.navigate(['/indent'], {
                queryParams: { EntityRowId: params.data.RowId },
              });
            };
          }
          
          if (key === 'RFQ ID') {
            cellRenderer = (params: any) => {
              return `<span style="color: #007bff; text-decoration: underline; cursor: pointer;">${params.value}</span>`;
            };
            onCellClicked = (params: any) => {
              oGbThis.oRouter.navigate(['/rfq-entry'], {
                queryParams: { EntityRowId: params.data.Rfq_Code },
              });
            };
          }
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,
            filter: 'agTextColumnFilter',
            cellRenderer: cellRenderer,
            onCellClicked: onCellClicked,
            filterParams: {
              textCustomComparator: (filter, value, filterText) => {
                if (!value || !filterText) return false;
                const terms = filterText.split(',').map(s => s.trim().toLowerCase());
                return terms.includes(value.toString().toLowerCase());
              },
            },
            valueFormatter: isDate && !cellRenderer
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
          };
        });
        oGbThis.columnDefs = [
          {
            headerName: 'Action',
            field: 'edit',
            width: 100,
            minWidth: 100,
            pinned: 'left',
            cellRenderer: (params: any) => {
              const actionText = params.data?.Action || '';
              const url = params.data?.url || '#';
        
              return `
                <span class="action-icon-table"
                     ">
                  <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                </span>
                |
                <span class="cn-link" style="color: #007bff; text-decoration: underline; cursor: pointer; margin-left: 4px;">
      ${actionText}
    </span>
              `;
            },
            onCellClicked: (params: any) => {
              const clickedEl = params.event?.target;
            
              // Edit icon clicked
              if (clickedEl?.classList?.contains('mdi-pencil')) {
                oGbThis.onClickGoToIndentEntry(params.data?.RowId);
              }
            
              // CN+ link clicked
              if (clickedEl?.classList?.contains('cn-link')) {
                const url = params.data?.url;
                if (url) {
                  oGbThis.oRouter.navigateByUrl(url); // Uses Angular router
                }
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


    });
  }

 formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
   
  // handleExportIndentList(): void {
  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oIndentList, 'IndentList');
  // }
  handleExportIndentList(): void {
    const excludeFields = [
      'RowId',  'Rfq_Code','Action','url' ];
  
    // 🔥 Get filtered and sorted rows from the grid
    const filteredNodes = oGbThis.agGrid.api.getModel().rowsToDisplay;
  
    const filteredData = filteredNodes.map((node: any) => {
      const row = node.data;
      const newRow: any = {};
      Object.keys(row).forEach((key) => {
        if (!excludeFields.includes(key)) {
          newRow[key] = row[key];
        }
      });
      return newRow;
    });
  
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'IndentList');
  }
  
  formatDisplayDate(dDate:any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

}

