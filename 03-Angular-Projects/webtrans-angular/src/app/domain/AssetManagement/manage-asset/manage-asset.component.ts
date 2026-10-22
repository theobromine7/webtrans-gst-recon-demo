import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
// import { GeneralStateService } from 'src/app/framework/core/general-state.service';
import{GeneralStateService} from 'src/app/framework/core/general-state-service.service'
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
let oGbThis: any = null;
let sGbComponentId = 'LGT_ManageAsset';
@Component({
  selector: 'app-manage-asset',
  templateUrl: './manage-asset.component.html',
  styleUrls: ['./manage-asset.component.css']
})
export class ManageAssetComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  @ViewChildren('CategoryName,Items', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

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
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private ogeneralStateService: GeneralStateService,
  ) { }
  Fromdate: any = '';
  Todate: any = '';
  recSearchText: string = '';
  sGbLegacySessionId: string = '';
  nComboSetupStage: number = 0;
  lPageDataLoaded: Promise<boolean>;
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfEntriesLoaded: number = 0;
  oAssetList: any[] = [];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  CreatedDate: string;
  ServiceId: string = '';
  addToList: any[] = [];
  AssetOpStatus: ObjectReference = { "Code": "-1", "Text": "" };
  Category: ObjectReference = { "Code": "-1", "Text": "" };
  Item: ObjectReference = { "Code": "-1", "Text": "" };
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  InStockCount: number = 0;
  AssignedCount: number = 0;
  RepairCount: number = 0;
  ScrapCount: number = 0;
  SoldCount: number = 0;
  TotalQty: number = 0;
  //selectedTab: 'Open' | 'Closed' = 'Open';

  ngOnInit(): void {
    oGbThis = this;
    // const today = new Date();
    // const sevenDaysAgo = new Date();
    // sevenDaysAgo.setDate(today.getDate() - 7);

    // // Format as 'yyyy-MM-dd'
    // const formatDate = (date: Date): string => {
    //   const year = date.getFullYear();
    //   const month = (date.getMonth() + 1).toString().padStart(2, '0'); // months are 0-indexed
    //   const day = date.getDate().toString().padStart(2, '0');
    //   return `${year}-${month}-${day}`;
    // };

    // oGbThis.Todate = formatDate(today);
    // oGbThis.Fromdate = formatDate(sevenDaysAgo);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getEntryPageData();
    oGbThis.getAssetListData(true);
  }
  onSearchInputChange() {
    oGbThis.getAssetListData();

  }

  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getAssetListData();
  }
  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getAssetListData();
  }


  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.rowData = [];
    oGbThis.getAssetListData();
  }
  getAssetListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        "nCategoryRowId": oGbThis.Category.Code,
        "nItemRowId": oGbThis.Item.Code,
        "nStatusRowId": oGbThis.AssetOpStatus.Code,
        //"sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "nBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code,
        "nLoginUser": oGbThis.oLogisticSessionData.LoginUser.Code,
        "dCreatedDate": oGbThis.CreatedDate || null,
        //"dCreatedDate": oGbThis.CreatedDate || null,
        "TabChoice": oGbThis.selectedTab,
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getAssetManagementDetails",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('oInputParms:', oInputParms);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse) {
          console.log('DataOutPackets:', oApiResponse.oDataOutPackets);

          const result = oApiResponse.oDataOutPackets.Result1;
          const dashboardCounts = oApiResponse.oDataOutPackets.Result2;

          if (dashboardCounts && dashboardCounts.length) {
            oGbThis.TotalQty = dashboardCounts[0].TotalQty || 0;
            oGbThis.InStockCount = dashboardCounts[0].InStockCount || 0;
            oGbThis.AssignedCount = dashboardCounts[0].AssignedCount || 0;
            oGbThis.RepairCount = dashboardCounts[0].RepairCount || 0;
            oGbThis.ScrapCount = dashboardCounts[0].ScrapCount || 0;
            oGbThis.SoldCount = dashboardCounts[0].SoldCount || 0;
          }
          oGbThis.rowData = result;
          console.log("result", result)
          if (!result?.length) return;

          const excludeFields = ['row_id', 'Item_rowid', 'CategoryName_Code', 'vehicle2vehicle', 'Driver_Code', 'Assignee_Code', 'assigneeType_Code', 'serial_no', 'Inventory_RowId', 'Unit2unit', 'stock_status2app_list_elm','Item_Code'];

          const dynamicCols: ColDef[] = Object.keys(result[0])
            .filter(key => !excludeFields.includes(key)).map((key) => {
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
              field: 'action',
              width: 160,
              minWidth: 150,
              pinned: 'left',
              sortable: false,
              filter: false,

              //           cellRenderer: (params) => {

              //             const status = (params.data?.StockStatus || '').toLowerCase();

              //             if (status.includes('instock') || status.includes('in stock') || status.includes('in_stock')) {
              //               return `
              //   <button class="btn btn-sm btn-primary action-btn" data-action="assign">Assign</button>
              //   <button class="btn btn-sm btn-warning action-btn" data-action="repair">Repair</button>
              // `;
              //             }

              //             if (status.includes('assigned')) {
              //               return `
              //   <button class="btn btn-sm btn-info action-btn" data-action="transfer">Transfer</button>
              //   <button class="btn btn-sm btn-warning action-btn" data-action="repair">Repair</button>
              // `;
              //             }

              //             if (status.includes('repair')) {
              //               return `
              //               <button class="btn btn-sm btn-warning action-btn" data-action="repair">Repair</button>
              //   <button class="btn btn-sm btn-success action-btn" data-action="receive">Receive</button>
              // `;
              //             }

              //             return '';
              //           },
              cellRenderer: (params) => {

                const status = (params.data?.StockStatus || '').toLowerCase();

                // ✅ Always show Edit button
                //               let buttons = `
                //   <span style="cursor: pointer;" class="edit-icon" data-action="edit">
                //   <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                // </span>
                // `;

                let buttons = '';
                if (status.includes('instock') || status.includes('in stock') || status.includes('in_stock')) {
                  buttons += `
      <button class="btn btn-sm btn-primary action-btn" data-action="assign">Assign</button>
      <button class="btn btn-sm btn-warning action-btn" data-action="repair">Repair</button>
    `;
                }

                else if (status.includes('assigned')) {
                  buttons += `
      <button class="btn btn-sm btn-info action-btn" data-action="transfer">Transfer</button>
      <button class="btn btn-sm btn-warning action-btn" data-action="repair">Repair</button>
    `;
                }

                else if (status.includes('repair')) {
                  buttons += `
      <button class="btn btn-sm btn-warning action-btn" data-action="repair">Repair</button>
      <button class="btn btn-sm btn-success action-btn" data-action="receive">Receive</button>
    `;
                }

                return buttons;
              },
              onCellClicked: (params) => {

                // const action = params.event.target.getAttribute('data-action');
                const action = (params.event.target as HTMLElement).closest('[data-action]')?.getAttribute('data-action');
                const row = params.data;

                if (!action) return;
                if (action === 'edit') {
                  oGbThis.GoToManageAssetEntry(row?.row_id);
                }

                if (action === 'assign') {
                  oGbThis.AssignAsset(row);
                }

                if (action === 'transfer') {
                  oGbThis.TransferAsset(row);
                }

                if (action === 'repair') {
                  oGbThis.RepairAsset(row);
                }

                if (action === 'receive') {
                  oGbThis.RepairReceive(row);
                }
              }
            },
            ...dynamicCols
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



  AssignAsset(oPartDetails) {
    //  if (!this.addToList || this.addToList.length === 0) {
    //     return;
    //   }
    if (!oPartDetails) { return; }
    const exists = oGbThis.addToList.some(
      x => x.PartNo?.Code === oPartDetails.PartNo?.Code
    );

    if (!exists) {
      oGbThis.addToList.push(oPartDetails);
    }
    console.log('AddTo List:', oGbThis.addToList);

    oGbThis.ogeneralStateService.set('PART_ITEMS', oGbThis.addToList);
    let sCommonRoutePath: string = "assetAllocationEntry"
    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams: { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: '-1', From: 'ManageAsset' },
      queryParamsHandling: null
    }
    );
  }

  TransferAsset(oPartDetails) {
    if (!oPartDetails) { return; }
    const exists = oGbThis.addToList.some(
      x => x.PartNo?.Code === oPartDetails.PartNo?.Code
    );

    if (!exists) {
      oGbThis.addToList.push(oPartDetails);
    }
    console.log('AddTo List:', oGbThis.addToList);

    oGbThis.ogeneralStateService.set('PART_ITEMS', oGbThis.addToList);
    let sCommonRoutePath: string = "assettransferentry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: '-1', From: 'ManageAsset' },
      queryParamsHandling: null
    }
    );
  }

  RepairAsset(oPartDetails) {
    if (!oPartDetails) { return; }
    const exists = oGbThis.addToList.some(
      x => x.PartNo?.Code === oPartDetails.PartNo?.Code
    );

    if (!exists) {
      oGbThis.addToList.push(oPartDetails);
    }
    console.log('AddTo List:', oGbThis.addToList);

    oGbThis.ogeneralStateService.set('PART_ITEMS', oGbThis.addToList);
    let sCommonRoutePath: string = "AssetRepairEntry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: '-1', From: 'ManageAsset' },
      queryParamsHandling: null
    }
    );
  }

  RepairReceive(oPartDetails) {
    if (!oPartDetails) { return; }
    const exists = oGbThis.addToList.some(
      x => x.PartNo?.Code === oPartDetails.PartNo?.Code
    );

    if (!exists) {
      oGbThis.addToList.push(oPartDetails);
    }
    console.log('AddTo List:', oGbThis.addToList);

    oGbThis.ogeneralStateService.set('PART_ITEMS', oGbThis.addToList);
    let sCommonRoutePath: string = "repairReceiveEntry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: '-1', From: 'ManageAsset' },
      queryParamsHandling: null
    }
    );
  }

  onclear(field: string): void {

    switch (field) {

      case 'CategoryName':
        this.Category = { Code: '-1', Text: '' };
        break;

      case 'Items':
        this.Item = { Code: '-1', Text: '' };
        break;

      case 'Status':
        this.AssetOpStatus = { Code: '-1', Text: '' };
        break;

    }

    this.getAssetListData();
  }
  GoToManageAssetEntry(nEntityRowId: any) {
    // if (!oPartDetails) { return; }
    // const exists = oGbThis.addToList.some(
    //   x => x.PartNo?.Code === oPartDetails.PartNo?.Code
    // );

    // if (!exists) {
    //   oGbThis.addToList.push(oPartDetails);
    // }
    // console.log('AddTo List:', oGbThis.addToList);

    // oGbThis.ogeneralStateService.set('PART_ITEMS', oGbThis.addToList);
    let sCommonRoutePath: string = "manageassetentry"

    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: nEntityRowId },
      queryParamsHandling: null
    }
    );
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
  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'ManageAssetList');
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "REQUISITION_STOCK_STATUS",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_ASSET_ALLOCATION', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }
  ngAfterViewChecked() {
    if (oGbThis.nComboSetupStage < 1 && oGbThis.aComboDlgControls.length > 0) {
      console.log(
        'comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length,
      );
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack,
      );
    }
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectItemCategoryForManageAsset':
        console.log("oSearchDataSpec", oSearchDataSpec)
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;

        break;
      case 'SelectItemsForManageAsset':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;       
        // oSearchDataSpec.CustomSearchParms['sSelectedCategoryId'] = oGbThis.Category?.Code || '';  // or appropriate value

        break;




      default:
    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectItemCategoryForManageAsset':
        oGbThis.Category.Code = aSelectedRecords[0].Code;
        oGbThis.Category.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CategoryName';
        break;
      case 'SelectItemsForManageAsset':
        oGbThis.Item.Code = aSelectedRecords[0].Code;
        oGbThis.Item.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Items';
        break;
      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectItemCategoryForManageAsset':
        oGbThis.Category = oEmptyFk;
        sFieldName = 'CategoryName';
        break;
      case 'SelectItemsForManageAsset':
        oGbThis.Item = oEmptyFk;
        sFieldName = 'Items';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'REQUISITION_STOCK_STATUS':
        const REQUISITION_STOCK_STATUS = oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS.find(
          (option) => option.Code === oGbThis.AssetOpStatus?.Code
        );
        if (REQUISITION_STOCK_STATUS) {
          oGbThis.AssetOpStatus.Text = REQUISITION_STOCK_STATUS.Text;
        }
        console.log('Stock STATUS', oGbThis.AssetOpStatus.Code, oGbThis.AssetOpStatus.Text);
        break;

      default:
    }
  }




}

