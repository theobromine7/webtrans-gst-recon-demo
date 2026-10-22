import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList, AfterViewInit, AfterViewChecked } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-route-utility-viewlist',
  templateUrl: './route-utility-viewlist.component.html',
  styleUrls: ['./route-utility-viewlist.component.css']
})
export class RouteUtilityViewlistComponent implements OnInit {
@ViewChild('agGrid') agGrid!: AgGridAngular;

  P_city: ObjectReference = { "Code": "-1", "Text": "" };


  // --- fields / state
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';

  ACCOUNTTypeText: string = '';
  ACCOUNTTypeCode: string = '';

  P_CustBranch: ObjectReference = { Code: '-1', Text: '' };
  P_Customer: ObjectReference = { Code: '-1', Text: '' };
  searchTerm: ObjectReference = { Code: '-1', Text: '' };
  ACCOUNTType: ObjectReference = { Code: '-1', Text: '' };
  DEpartment: ObjectReference = { Code: '-1', Text: '' };
  gstno: ObjectReference = { Code: '-1', Text: '' };

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  oPartyList: any[] = [{}];
  oAppDataLists: any = {};
  oDataEntity: any = {};
  filteredAccountTypes: any[] = [];

  // agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];

  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 200,
  };
  // agGrid
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  @ViewChildren('City', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      console.log("Logistics Session Date:-", oGbThis.oLogisticSessionData);
    });
    oGbThis.initializeDefaultGridColumns();
    oGbThis.getEntryPageData();
    oGbThis.getPartyListData();
  }

  ngAfterViewInit() {
   console.log("ngAfterViewInit called()")
  }



  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls && oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack
      );
    }
  }

  // ---------- Initial page data ----------
  getEntryPageData(): void {
    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "ACCOUNT_TYPES,DEPARTMENT",
      "EntityRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_PARTY_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      if (Array.isArray(oGbThis.oAppDataLists?.ACCOUNT_TYPES)) {
        oGbThis.filteredAccountTypes =
          oGbThis.oAppDataLists.ACCOUNT_TYPES.filter(option =>
            option?.Text !== 'Vehicle Agent' &&
            option?.Text !== 'Other Customer' &&
            option?.Text !== 'Other Vendor' &&
            option?.Text !== 'Vehicle Vendor' &&
            option?.Text !== 'Vehicle Owner' &&
            option?.Text !== 'Franchise Agent' &&
            option?.Text !== 'Octroi Agent'
          );
      }
      const allowedPartyTypeCodes = ['-1', '268435515', '268435516'];
      oGbThis.oAppDataLists.ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.filter(option => allowedPartyTypeCodes.includes(option.Code));
      if (oGbThis.oAppDataLists && oGbThis.oAppDataLists.ACCOUNT_TYPES) {
        const defaultOption = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(
          (option: any) => option.Text === 'Corporate Customer'
        );
        if (defaultOption) {
          oGbThis.ACCOUNTType.Code = defaultOption.Code;
          oGbThis.ACCOUNTType.Text = defaultOption.Text;
        }
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      console.log("AppDataLists", oGbThis.oAppDataLists);
    });
  }

  // Initialize a minimal set of columns so headers appear on empty grid
  initializeDefaultGridColumns(): void {
    this.columnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 80,
        minWidth: 80,
        pinned: 'left',
        cellRenderer: () => `<span style="cursor: pointer;"><i class="mdi mdi-pencil text-primary" title="View / Edit"></i></span>`,
        onCellClicked: (params: any) => this.onClickGoToPartyEntry(params.data?.RowId),
        sortable: false,
        filter: false,
      },
      { headerName: 'Date', field: 'Date' },
      { headerName: 'Party Name', field: 'PartyName' },
      { headerName: 'Party Type', field: 'PartyType' },
      { headerName: 'Email Id', field: 'EmailId' },
      { headerName: 'Mobile Number', field: 'MobileNumber' },
      { headerName: 'City', field: 'City' },
      { headerName: 'State', field: 'State' },
      { headerName: 'Country', field: 'Country' },
      { headerName: 'Department', field: 'Department' },
      { headerName: 'Ledger', field: 'Ledger' },
      { headerName: 'Status', field: 'Status' }
    ];
  }

  // ---------- Combo dialog callbacks ----------
  comboDialogSetupDoneCallBack(): void {
    // placeholder if you need post-setup actions
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerForPartyMaster':
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData?.LoginUser?.Code;
        break;
      // case 'SelectFromCity':
      //   break;
      default:
        break;
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode?: SearchDataMode): void {
    let lDataSelected: boolean = (aSelectedRecords && aSelectedRecords.length > 0);
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectCustomerForPartyMaster':
        oGbThis.P_Customer.Code = aSelectedRecords[0].Code;
        oGbThis.P_Customer.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectBranchForPartyMaster':
        oGbThis.P_CustBranch.Code = aSelectedRecords[0].Code;
        oGbThis.P_CustBranch.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectPartyForGSTPartyLinking':
        oGbThis.searchTerm.Code = aSelectedRecords[0].Code;
        oGbThis.searchTerm.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectFromCity':
        oGbThis.P_city.Code = aSelectedRecords[0].Code;
        oGbThis.P_city.Text = aSelectedRecords[0].Text;
        break;
      default:
        break;
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName?: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { Code: '-1', Text: '' };
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForPartyMaster':
        oGbThis.P_Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'SelectBranchForPartyMaster':
        oGbThis.P_CustBranch = oEmptyFk;
        sFieldName = 'CustBranch';
        break;
      case 'SelectPartyForGSTPartyLinking':
        oGbThis.searchTerm = oEmptyFk;
        sFieldName = 'Partyname';
        break;
      case 'SelectFromCity':
        oGbThis.P_city = oEmptyFk;
        sFieldName = 'City';
        break;
      default:
        break;
    }
    return oPageFkFieldsKeys;
  }

  getFilteredDeviceTypes() {

    const accountTypes = oGbThis?.oAppDataLists?.ACCOUNT_TYPES;

    if (!Array.isArray(accountTypes)) {
      return [];
    }

    return accountTypes.filter(option =>
      option?.Text !== 'Vehicle Agent' &&
      option?.Text !== 'Other Customer' &&
      option?.Text !== 'Other Vendor' &&
      option?.Text !== 'Vehicle Vendor' &&
      option?.Text !== 'Vehicle Owner' &&
      option?.Text !== 'Franchise Agent' &&
      option?.Text !== 'Octroi Agent'
    );
  }

  // ---------- Navigation ----------
  onClickGoToPartyEntry(sEntityRowId: any) {
    let sRoutePath: string = "routeutilityentry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams: { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    });
  }



  // ---------- Filtering / Searching ----------
  onClickFilterData() {
    const accountTypeCode = oGbThis.ACCOUNTType?.Code;
    const customerCode = oGbThis.P_Customer?.Code;
    const isSupplierOrWalkIn = accountTypeCode === "268435516";

    // Make Customer mandatory only for Supplier/Walk-In
    // if (isSupplierOrWalkIn && (!customerCode || customerCode === "-1")) {
    //   alert("Please select a Customer for Supplier/Walk-In.");
    //   return;
    // }
    // // Always require Party Type
    // if (!accountTypeCode || accountTypeCode === "-1") {
    //   return;
    // }

    // All checks passed
    oGbThis.getPartyListData();
  }

  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getPartyListData();
  }

  // ---------- Main data fetch ----------
  getPartyListData(): void {
    const sGbComponentIdLocal = 'LGT_TOOLS';
    let sContext = 'executesp';
    let oInputParms: any = {
      sParty: oGbThis.searchTerm.Text || null,
      sCity: oGbThis.P_city.Code || null,
      sGstNo: oGbThis.gstno.Text || null,
      sACCOUNT_TYPES: oGbThis.ACCOUNTType.Code || null
    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getPartyMasterList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    console.log('oInputParms:', oInputParms);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentIdLocal, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      oGbThis.oPartyList = result;


      if (result.length > 0) {
        const excludeFields = ['RowId', 'Sap/ReferenceCode', 'CatVendorCode', 'PartyBelongsToCustomer'];
        const dynamicCols: ColDef[] = Object.keys(result[0])
          .filter(key => !excludeFields.includes(key))
          .map((key) => {
            const isDate = oGbThis.isDateColumn(key);
            return {
              headerName: oGbThis.formatHeaderName(key),
              field: key,
              valueFormatter: isDate
                ? (params: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                : undefined,
            } as ColDef;
          });


        const actionCol = oGbThis.columnDefs && oGbThis.columnDefs.length ? oGbThis.columnDefs[0] : {
          headerName: 'Action',
          field: 'edit',
          width: 20,
          pinned: 'left',
          cellRenderer: () => `<span style="cursor: pointer;"><i class="mdi mdi-pencil text-primary" title="View / Edit"></i></span>`,
          onCellClicked: (params: any) => oGbThis.onClickGoToPartyEntry(params.data?.RowId),
          sortable: false,
          filter: false,
        };

        oGbThis.columnDefs = [actionCol, ...dynamicCols];
      }
      setTimeout(() => {
        try {
          if (oGbThis.agGrid && oGbThis.agGrid.columnApi) {
            const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map((c: any) => c.getColId()) || [];
            if (allCols && allCols.length) {
              oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
              setTimeout(() => {
                try {
                  oGbThis.agGrid.api.sizeColumnsToFit();
                } catch (e) { /* ignore */ }
              }, 50);
            } else {
              try { oGbThis.agGrid.api.sizeColumnsToFit(); } catch (e) { /* ignore */ }
            }
          }
        } catch (ex) {
          console.warn('Auto size columns failed', ex);
        }
      }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'ACCOUNT_TYPES':
        const ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.find((option: any) => option.Code === oGbThis.ACCOUNTType.Code);
        if (ACCOUNT_TYPES) {
          oGbThis.ACCOUNTTypeText = ACCOUNT_TYPES.Text;
          oGbThis.ACCOUNTTypeCode = ACCOUNT_TYPES.Code;
        }
        console.log('Party Type ', oGbThis.ACCOUNTTypeCode, oGbThis.ACCOUNTType.Text);
        break;
      default:
        break;
    }
  }

  // ---------- Helpers ----------
  formatHeaderName(key: string): string {
    return key ? key.replace(/([a-z])([A-Z])/g, '$1 $2') : key;
  }

  isDateColumn(headerOrKey: string): boolean {
    // If the wrapper has an isDateColumn method, prefer that
    try {
      if (oGbThis.oRafaiOrmWrapper && typeof oGbThis.oRafaiOrmWrapper.isDateColumn === 'function') {
        return oGbThis.oRafaiOrmWrapper.isDateColumn(headerOrKey);
      }
    } catch (e) { /* ignore */ }
    // Fallback: consider common date-like names
    if (!headerOrKey) return false;
    const h = headerOrKey.toLowerCase();
    return h.includes('date') || h.includes('dt') || h.includes('created') || h.includes('time');
  }

  formatDisplayDate(dDate: any): string {
    try {
      return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate);
    } catch (e) {
      return dDate ? String(dDate) : '';
    }
  }

  handleExportGRNList(): void {
    // kept from original, pointing to GRNList maybe used elsewhere
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'GRNList');
  }

  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'PartyList');
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = (oGbThis.sDebugInfo ? oGbThis.sDebugInfo + "\n" : '') + sDebugText;
  }
}
