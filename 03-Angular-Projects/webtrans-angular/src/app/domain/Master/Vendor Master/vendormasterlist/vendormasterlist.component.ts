import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList, AfterViewInit } from '@angular/core';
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

let sGbComponentId = 'LGT_VENDOR';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-vendormasterlist',
  templateUrl: './vendormasterlist.component.html',
  styleUrls: ['./vendormasterlist.component.css']
})
export class VendormasterlistComponent implements OnInit, AfterViewInit { // Added AfterViewInit for completeness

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

    sGbLegacySessionId: string = '';
    sGbEntityRowId: string = '-1';
    sUmbrellaSearchText: string = '';
    lIsProcessEnterKey: boolean = true;
    nNoOfPartyEntriesLoaded: number = 0;
    sDebugInfo: string = '';
    sUxMsg: string = '';
    sUxMsgMode: string = '';
    lPageDataLoaded: Promise<boolean>;
    nComboSetupStage: number = 0;
    oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  
    oPartyList: any[] = [{}];
    //searchTerm: string = '';
    searchTerm: ObjectReference = { "Code": "-1", "Text": "" };
    ACCOUNTType = { "Code": "-1", "Text": "" };
    DEpartment = { "Code": "-1", "Text": "" };
  
    P_CustBranch: ObjectReference = { "Code": "-1", "Text": "" };
    P_Customer: ObjectReference = { "Code": "-1", "Text": "" };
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
      minWidth: 200,
    };
    //agGrid
  
    @ViewChildren('CustomerPart,CustBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  ngOnInit(): void {
      oGbThis = this;
      oGbThis.oActivatedRoute.queryParams.subscribe(params => { 
        oGbThis.sGbLegacySessionId = params['LegacySessionId'];
        sGbEntityRowId = params['EntityRowId'];
      });
 
    oGbThis.getEntryPageData();
    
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
  
    //combo
    comboDialogSetupDoneCallBack(): void {
  
    }
  
    comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
       switch (oSearchDataSpec.ConfigId) {
        case 'SelectCustomerForPartyMaster':
          //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.partyMaster.P_Customer.Code;
          oSearchDataSpec.CustomSearchParms['LoginUserid'] = oSessionData.LoginUser.Code;
          break;
          case 'SelectBranchForPartyMaster':
            //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.partyMaster.P_Customer.Code;
          // oSearchDataSpec.CustomSearchParms['LoginUserid'] = oSessionData.LoginUser.Code;
            break;
         
  }
  return oSearchDataSpec;
    }
    comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
      let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
      let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
  
      if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
  
      switch (sSearchDataConfigId) {
        case 'SelectCustomerForPartyMaster':
          oGbThis.P_Customer.Code = aSelectedRecords[0].Code;
          oGbThis.P_Customer.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'CustomerPart';
          break;
        case 'SelectBranchForPartyMaster':
          oGbThis.P_CustBranch.Code = aSelectedRecords[0].Code;
          oGbThis.P_CustBranch.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'CustBranch';
          break;
     
  
        default:
      }
    }
  
    comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
      let oPageFkFieldsKeys: any = {};  // to be expanded more later
      let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
      switch (sSearchDataConfigId) {
        case 'SelectCustomerForPartyMaster':
          oGbThis.P_Customer = oEmptyFk;    
          sFieldName = 'CustomerPart';
          break
        case 'SelectBranchForPartyMaster':
          oGbThis.P_CustBranch = oEmptyFk;
          sFieldName = 'CustBranch';
          break;
       
        default:
      }
      return oPageFkFieldsKeys;
    }
  
  
  
    onClickGoToPartyEntry(sEntityRowId: any) {
      let sRoutePath: string = "App/VendorEntry";
      oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
        oGbThis.oRouter.navigate(
          [sRoutePath], {
          queryParams: {LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId }, queryParamsHandling: null
        }
        );
      });
    }
  
    getEntryPageData(): void {
  
      let lReadyToCallApi = false, sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "ACCOUNT_TYPES,DEPARTMENT",
        //"EntityRowId": sGbEntityRowId
        "EntityRowId": "-1"
      };
  
      oGbThis.oRestApiService.getPostApiResponse('LGT_VENDOR', sContext, oDataInPackets, true, function (oApiResponse: any) {
        console.log("API Response:", oApiResponse);
        console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
  
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);

        console.log("AppDataList", oGbThis.oAppDataLists);
        
        const defaultOptionCustomer = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(option => option.Text === 'Vehicle Agent');
          if (defaultOptionCustomer) {
            oGbThis.ACCOUNTType.Code = defaultOptionCustomer.Code;
            oGbThis.ACCOUNTType.Text = defaultOptionCustomer.Text;
          }
          // const dept = oGbThis.oAppDataLists.DEPARTMENT.find(option => option.Text === '4PL');
          // if (dept) {
          //   oGbThis.DEpartment.Code = dept.Code;
          //   oGbThis.DEpartment.Text = dept.Text;
          // }
          oGbThis.getPartyListData();
      });
    }
  
  
  onClickFilterData() {
    const accountTypeCode = oGbThis.ACCOUNTType?.Code; // Will be string "268435516"
    //const departmentCode = oGbThis.DEpartment?.Code;  // Add department validation
  
    console.log("Party Type Code:", accountTypeCode);   
  
    // Only apply validation if the values are not set to default
    if (!accountTypeCode || accountTypeCode === "-1") {
      alert("Please select a Party Type.");
      return;
    }
  
    // if (!departmentCode || departmentCode === "-1") {
    //   alert("Please select a Department.");
    //   return;
    // }
  
    // Proceed with the data fetching only if both conditions are satisfied
    oGbThis.getPartyListData();
  }
    
    getPartyListData(): void {
      const sGbComponentId = 'LGT_TOOLS';
      let sContext = 'executesp',
        oInputParms: any = {
          // sUmbrellaSearchText: `%${this.searchTerm}%`,
          sParty: oGbThis.searchTerm.Text || null,     
        //  sCustomer: oGbThis.P_Customer.Code || null,
        //  sCustBranch: oGbThis.P_CustBranch.Code || null,
          sACCOUNT_TYPES: oGbThis.ACCOUNTType.Code || null,
          
      //    sDEPARTMENT:oGbThis.DEpartment.Code||null,
        },
        oDataInPackets: any = {
          "ProcedureName": "lgt_sp_getVendorMasterList",
          "Parms": JSON.stringify(oInputParms),
          "SendSessionData": "False"
        };
      console.log('oInputParms:', oInputParms);
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
        (oApiResponse: any) => {
         
  
          const result = oApiResponse.oDataOutPackets.Result1 || [];
          oGbThis.lPageDataLoaded = Promise.resolve(true);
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
                    onCellClicked: (params) => oGbThis.onClickGoToPartyEntry(params.data?.RowId),
                    sortable: false,
                    filter: false,
                  },
                  ...dynamicCols,
                ];          
              
                setTimeout(() => {
                  const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
                  oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
                }, 200);
          
                
        }
      );
    }
  
  
    onApplistDropchange(dp: string) {
      switch (dp) {
  
  case 'ACCOUNT_TYPES':
          const ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(
            (option) => option.Code ===oGbThis.ACCOUNTType.Code
          );
          if (ACCOUNT_TYPES) {
            oGbThis.ACCOUNTTypeText = ACCOUNT_TYPES.Text;
          }
          console.log('Party Type ', oGbThis.ACCOUNTTypeCode, oGbThis.ACCOUNTType.Text);
  
          break;
  
        default:
      }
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
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'VendorList');
    }
    getFilteredDeviceTypes() {
      return oGbThis.oAppDataLists.ACCOUNT_TYPES.filter(option => option.Text !== 'Octroi Agent' && option.Text !== 'Walk-In Enq.'
        && option.Text !== 'Corporate Customer' && option.Text !== 'Franchise Agent' && option.Text !== 'Other Customer'
      );
    }
}
