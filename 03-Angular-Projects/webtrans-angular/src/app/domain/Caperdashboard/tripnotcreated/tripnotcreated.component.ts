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
import { RafaiMimetypeHandlar } from '../../../framework/core/rafaiMimeTypeHandlar-service';
import { Output, EventEmitter } from '@angular/core';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef, GridReadyEvent } from 'ag-grid-community';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;

@Component({
  selector: 'app-tripnotcreated',
  templateUrl: './tripnotcreated.component.html',
  styleUrls: ['./tripnotcreated.component.css']
})
export class TripnotcreatedComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @Output() gdmEntryCount = new EventEmitter<number>();

  orders: any[] = [];
  fullscreenTable = false;

  oData: any[] = [{}];
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenStockList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfGdmEntriedLoaded: number = 0;
  oStockList: any[] = [{}];
  message: string | null = null;
  searchTerm: string = '';
  sRouteSearchText: string = '';
  nNoOfRoutesLoaded: number = 0;
  oFbtList: any[] = [];
  searchText: string = '';
  sDebugInfo: string = '';
  SearchText: string = '';
  public tableHeaders: string[] = [];
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 200,
  };
  branch: ObjectReference = { "Code": "-1", "Text": "" };
  selectedBranch: string[] = []; // stores selected Codes
  branchList: ObjectReference[] = [];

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
  @ViewChildren('Transporter,Branch1,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  ngOnInit(): void {
    // Example: Fetch data on component initialization
    //this.fetchStockData('example search parameter');

    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getMyStock2()
    oGbThis.getEntryPageData();

  }


  showActionButtons = false; // Control visibility
  activeSection: 'aging' | 'summary' | null = null; // Initialize to null to hide data on load

  // Toggle between sections; if the same section is clicked, hide it
  toggleSection(section: 'aging' | 'summary') {
    this.activeSection = this.activeSection === section ? null : section;
  }
  toggleMenu() {
    this.showActionButtons = !this.showActionButtons; // Toggle visibility
  }
  toggleFullscreenTable(): void {
    this.fullscreenTable = !this.fullscreenTable;
  }

  showFullscreenTable(): void {
    this.fullscreenTable = true;
  }

  closeFullscreenTable(): void {
    this.fullscreenTable = false;
  }

  handleEmail(card: any) {
    console.log('Email button clicked for card:', card);
    // Add your email handling logic here
  }

  handleWhatsApp(card: any) {
    console.log('WhatsApp button clicked for card:', card);
    // Add your WhatsApp handling logic here
  }

  handleExport(card: any) {
    console.log('Export button clicked for card:', card);
    // Add your export handling logic here
  }

  handleEmailTable() {
    console.log('Email button clicked for table');
    // Add your email handling logic for the table here
  }

  handleWhatsAppTable() {
    console.log('WhatsApp button clicked for table');
    // Add your WhatsApp handling logic for the table here
  }
 
  getEntryPageData(): void {
      let lReadyToCallApi = false, sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "DEPARTMENT,TRIP_STATUS,VEHICLE_OWNER_TYPE",
        // "EntityRowId": sGbEntityRowId
        "EntityRowId": "-1"
      };
      oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        console.log(oApiResponse)
       
        oGbThis.branchList = [{ Code: "-1", Text: "Select All" }];
        oGbThis.selectedBranch = ["-1"];
        oGbThis.lPageDataLoaded = Promise.resolve(true);
  
      });
    }
    ngAfterViewInit() {
      console.log('from ngAfterViewInit()');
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
    comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
      switch (oSearchDataSpec.ConfigId) {
        case 'SelectTransporterMultiSelect':
          // oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
          //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
          oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.transporter.Code;
          break;
        case 'SelectBranchMultiSelect':
          oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
          // oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = '268436665';
          //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
          oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.branch.Code;
          break;
        default:
      }
  
      return oSearchDataSpec;
    }
    
    clearselectedBranch() {
      oGbThis.selectedBranch = ["-1"];
      oGbThis.branchList = [{ Code: "-1", Text: "Select All" }];
      oGbThis.branch.Code = '';
      oGbThis.branch.Text = '';
  
    }
    comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
      let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
      let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
      if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
      switch (sSearchDataConfigId) {
       
        case 'SelectBranchMultiSelect': {
          // Step 0: Clear display text
          oGbThis.branch.Text = "";
  
          // Step 1: Remove "-1" from selected list if present and other codes are selected
          const existingCodesSet = new Set(oGbThis.selectedBranch || []);
          existingCodesSet.delete("-1"); // Always remove it initially
  
          // Step 2: Add newly selected records to the set
          aSelectedRecords.forEach(record => {
            existingCodesSet.add(record.Code);
          });
  
          // Step 3: Rebuild branchList, ensuring no "-1" entry
          const existingList = (oGbThis.branchList || []).filter(item => item.Code !== "-1");
  
          aSelectedRecords.forEach(record => {
            if (!existingList.some(item => item.Code === record.Code)) {
              existingList.push(record);
            }
          });
  
          // Step 4: Update state
          oGbThis.selectedBranch = Array.from(existingCodesSet);
          oGbThis.branchList = existingList;
          oGbThis.branch.Code = oGbThis.selectedBranch.join(',');
  
          sComboTargetId = 'Branch1';
          break;
        }
  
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
  onSearchInputChange() {
    oGbThis.getMyStock2();

  }
  get filteredTableHeaders() {
    return this.tableHeaders.filter(header => header !== 'RowId');
  }
  isDateColumn(header: string): boolean {
    return /\bdate\b/i.test(header) || /date/i.test(header);
  }


  // formatDisplayDate(dDate:any): string {
  //     return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  //   }

  getMyStock2(): void {

    //console.log("Fromdate",oGbThis.Fromdate)
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        iLoginUserRowId:  oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        iLoginBranchRowId: oGbThis.oLogisticSessionData.LoginBranch.Code,
        //sSegmentRowId: oGbThis.LrOpStatus.Code ||null,
        sUmbrellaSearchText: `${this.SearchText}`,
        BranchId: (oGbThis.selectedBranch.length > 0) ? oGbThis.branch.Code : '',

      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_Trip_Not_Created",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "false"
      };
    console.log('datainpackets:', oDataInPackets);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      if (!oApiResponse || oApiResponse.Result <= 0) return console.error('No API response received');

      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.oStockList = result;
      oGbThis.rowData = result;
      console.log('📦Trip not Created Data:', result);

      if (!result.length) return;

      const excludeFields = ['row_id']; // Add more if needed

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key))
        .map(key => {
          const isDate = oGbThis.isDateColumn(key); // Reuse your util
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,
            filter: 'agTextColumnFilter',
            floatingFilter: true,
            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
              filterParams: {
                textCustomComparator: (filter, value, filterText) => {
                  if (!value || !filterText) return false;
              
                  const valueStr = value.toString().toLowerCase();
                  const terms = filterText.toLowerCase().split(',').map(s => s.trim());
              
                  // Match if any term is contained in the value (LIKE behavior)
                  return terms.some(term => valueStr.includes(term));
                },
              }
          };
        });

      oGbThis.columnDefs = [

        ...dynamicCols
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      // Emit or trigger any other UI updates
      const count = result.length;
      oGbThis.nNoOfGdmEntriedLoaded = count;
      oGbThis.gdmEntryCount.emit(count);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onClickEdit(oEvent: any, sEntityRowId: any) {

  }
  handleExportTable(): void {
    const excludeFields = ['RowId', 'Rfq_Code', 'Action', 'url'];
  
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
  
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Trip Not Created');
  }
}
