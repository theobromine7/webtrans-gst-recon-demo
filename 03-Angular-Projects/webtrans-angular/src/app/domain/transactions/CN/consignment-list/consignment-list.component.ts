import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, inject, OnDestroy, ChangeDetectionStrategy } from '@angular/core';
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
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_LR';   // CN Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-consignment-list',
  templateUrl: './consignment-list.component.html',
  styleUrls: ['./consignment-list.component.css']
})
export class ConsignmentListComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oCNList: any[] = [];
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfcNLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  lDirectPrintNewIndent: boolean = true;
  oAppDataLists: any = {};
  oDataEntity: any = {};
  TenderLoadRowId: number;
  LrId: string = '';
  CreatedDate: string;
  LrOpStatus: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignor: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignee: ObjectReference = { "Code": "-1", "Text": "" };
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  fromdate: string = '';
  todate: string = '';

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
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }
  @ViewChildren('Consignor,Consignee,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0');
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };
    oGbThis.todate = formatDate(today);
    oGbThis.fromdate = formatDate(sevenDaysAgo);
    oGbThis.getEntryPageData();
    oGbThis.getCNListData();
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.rowData = [];
    oGbThis.getCNListData();
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_LR', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }

  // ngAfterViewInit() {
  //   console.log('from ngAfterViewInit()');
  // }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {

      default:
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
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'selectparty_consignor':
        oGbThis.P_Consignor = oEmptyFk;
        sFieldName = 'Consignor';
        break;
      case 'selectparty_consignee':
        oGbThis.P_Consignee = oEmptyFk;
        sFieldName = 'Consignee';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  onClickGoToCNEntry(sEntityRowId: any) {
    let sRoutePath: string = "consignmententry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  getCNListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',

      oInputParms: any = {
        sLrId: `%${oGbThis.LrId}%` || '%',
        dCreatedDate: oGbThis.CreatedDate || null,
        sConsignor: oGbThis.P_Consignor.Code,
        sConsignee: oGbThis.P_Consignee.Code,
        sLrOpsStatus: oGbThis.LrOpStatus.Code === -1 ? '%' : oGbThis.LrOpStatus.Code || '%',
        nLoginUser: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        TabChoice: oGbThis.selectedTab,
        nUserLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,
        dFromDate: oGbThis.fromdate,
        dToDate: oGbThis.todate
        // nPageSize: 200,
      };

    const oDataInPackets = {
      ProcedureName: 'lgt_sp_lr_getSearchBrowseResult',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False',
    };
    console.log('oInputParms', oInputParms)

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, false, function
      (oApiResponse: any) {
      // oGbThis.oCNList = oApiResponse.oDataOutPackets.Result1;
      // console.log("Data", oApiResponse.oDataOutPackets.Result1);
      // oGbThis.nNoOfcNLoaded = oGbThis.oCNList?.length;
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;

      const excludeFields = ['RowId', 'url'];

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
          onCellClicked: (params) => oGbThis.onClickGoToCNEntry(params.data?.RowId),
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

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'LR_OPS_STATUS':
        const LR_OPS_STATUS = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
          (option) => option.Code === oGbThis.LrOpStatus?.Code
        );
        if (LR_OPS_STATUS) {
          oGbThis.LrOpStatus.Text = LR_OPS_STATUS.Text;
        }
        console.log('LR STATUS', oGbThis.LrOpStatus.Code, oGbThis.LrOpStatus.Text);
        break;

      default:
    }
  }

  handleExportIndentList(): void {
    const excludeFields = [
      'RowId', 'url'];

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

    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Consignments');
  }


  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  onSearchAdditionalEntries(oEvent: any) {
    oGbThis.getCNListData();
  }

}
