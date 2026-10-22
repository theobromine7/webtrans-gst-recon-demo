import { Component, OnInit, Renderer2, ViewChild, ViewChildren, ElementRef, QueryList } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LogisticSessionData, ObjectReference } from 'src/app/framework/core/core-models';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
@Component({
  selector: 'app-general-ledger-report-component',
  templateUrl: './general-ledger-report-component.component.html',
  styleUrls: ['./general-ledger-report-component.component.css']
})

  export class GeneralLedgerReportComponentComponent implements OnInit {
    @ViewChildren('Transporter,Location,Buisness,Customer', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
     @ViewChild('agGrid') agGrid!: AgGridAngular;
   
     oFbcList: any[] = [{}];
     Fromdate: any = '';
     Todate: any = '';
     
    
     ledgerType: ObjectReference = { "Code": "-1", "Text": "" };
     selectedLedgerType: string[] = []; // stores selected Codes
     ledgerTypeList: ObjectReference[] = [];

     ledger: ObjectReference = { "Code": "-1", "Text": "" };
     selectedLedger: string[] = []; // stores selected Codes
     ledgerDataList: ObjectReference[] = [];
     

     Customer_Text: string = '';
     Customer_Code: number = 0;
     transporter: ObjectReference = { "Code": "-1", "Text": "" };
     oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
     message: string | null = null;
     searchTerm: string = '';
     sGbLegacySessionId: string = '';
     sRouteSearchText: string = '';
     nNoOfRoutesLoaded: number = 0;
     oFbtList: any[] = [];
     searchText: string = '';
     sGbEntityRowId: string = '';
     sDebugInfo: string = ''
     lPageDataLoaded: Promise<boolean>;
     nComboSetupStage = 0;
     lIsProcessEnterKey: boolean = true;
     public tableHeaders: string[] = [];
     nNoOfEntriesLoaded: number = 0;
     oData: any[] = [{}];
   
     //agGrid
     columnDefs: ColDef[] = [];
     rowData: any[] = [];
     defaultColDef: ColDef = {
       floatingFilter: true,
       resizable: true,
       sortable: true,
       filter: true,
       minWidth: 120,
     };
     //agGrid
     constructor(
       private oActivatedRoute: ActivatedRoute,
       private oRouter: Router,
       public oRestApiService: RestApiService,
       public oRafaiOrmWrapper: RafaiOrmWrapper,
       private oComboDialogService: ComboDialogService,
       private oRenderer: Renderer2,
       private oManageClientData: ManageClientData,
       private oLocalStorageService: LocalStorageService,
       public oRafaiMimetypeHandlar: RafaiMimetypeHandlar) { }
   
   
   
     ngOnInit(): void {
       oGbThis = this;
       oGbThis.oActivatedRoute.queryParams.subscribe(params => {
         oGbThis.sGbLegacySessionId = params['LegacySessionId'];
       });
       const today = new Date();
       const firstDayOfMonth = new Date(Date.UTC(today.getFullYear(), today.getMonth(), 1));
       oGbThis.Fromdate = oGbThis.formatDate(today);
       oGbThis.Todate = oGbThis.formatDate(today);
       
       oGbThis.getEntryPageData();
     }
     formatDate(date: Date): string {
       const month = (date.getMonth() + 1).toString().padStart(2, '0'); // Ensure two digits
       const day = date.getDate().toString().padStart(2, '0');
       const year = date.getFullYear();
       return `${year}-${month}-${day}`; // This is YYYY-MM-DD format for <input type="date">
     }
      getEntryPageData(): void {
        let lReadyToCallApi = false, sContext = 'getEntryPageData';
        let oDataInPackets: any = {
          "AppListRefNames": "",
          "AppVariableNames": "",
          "EntityRowId": "-1"
        };
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          let lIsNewEntity: boolean = false, sLoadMsg: string = '';
    
          let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
          oGbThis.oLogisticSessionData = oRefinedSessionData;
    
          //oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
          oGbThis.ledgerDataList = [{ Code: "-1", Text: "Please Select" }];
          oGbThis.selectedLedger = ["-1"];
    
          oGbThis.ledgerTypeList = [{ Code: "-1", Text: "Please Select" }];
          oGbThis.ledgerTypeList = [
            { Code: "GroupwiseLedger", Text: "Groupwise Ledger" },
            { Code: "Ledger", Text: "Ledger" }
          ];
          oGbThis.selectedLedgerType = ["-1"];
    
          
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
      onLedgerTypeChanged() {
        if (oGbThis.selectedLedgerType === "GroupwiseLedger") {
          oGbThis.getledgerTypeData(oGbThis.selectedLedgerType);
        } 
        else if (oGbThis.selectedLedgerType === "Ledger") {
          oGbThis.getledgerTypeData(oGbThis.selectedLedgerType);
        }
      
       // oGbThis.selectedLedger = ""; // clear second dropdown
      }
      
      onClickFilterData() {
        if (
          oGbThis.selectedLedger &&
          oGbThis.selectedLedger.length > 0 )
         {
          oGbThis.getledgerListData();
    
        } else {
          alert("Please select at least one ledger.");
        }
      }
    
      onSearchChange() {
        oGbThis.getledgerListData();
      }
    
      onSearchRoutes(oEvent: any) {
        oGbThis.lIsProcessEnterKey = false;
        oGbThis.getledgerListData();
      }
      onSearchFBTEntries(oEvent: any) {
        oGbThis.getledgerListData();
      }
    
      comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
        let oPageFkFieldsKeys: any = {};  // to be expanded more later
        let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    
        switch (sSearchDataConfigId) {
          case 'SelectTransporter':
            //oGbThis.transporter = '',
            oGbThis.transporter = oEmptyFk,
              sFieldName = 'Transporter';
            break;
          case 'SelectCustomerMulti':
    
            //oGbThis.Customer_Code = '',
            oGbThis.customer = oEmptyFk,
            oGbThis.selectedCustomer = [];
            oGbThis.customerList = [];
              sFieldName = 'Customer';
            break;
          case 'SelectLocationMulti':
            //oGbThis.location = '',
            oGbThis.location = oEmptyFk,
              oGbThis.selectedLocations = [];
            oGbThis.locationList = [];
            sFieldName = 'Location';
            break;
        
          default:
        }
    
    
        return oPageFkFieldsKeys;
      }
    
      comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
        switch (oSearchDataSpec.ConfigId) {
          case 'SelectCustomerMulti':
            oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
            //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
            oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
            break;
          case 'SelectLocationMulti':
            console.log(oGbThis.locationList )
            oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.customer.Code;
            oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
            oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.location.Code;
          //  oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds();
            console.log("Customer")
            break;
         
          }
        return oSearchDataSpec;
      }
     
    
      comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
        let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
        let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    
        if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    
        switch (sSearchDataConfigId) {
    
          case 'SelectCustomerMulti':{
            oGbThis.customer.Text = "";
    
            // Step 1: Remove "-1" from selected list if present and other codes are selected
            const existingCodesSet = new Set(oGbThis.selectedCustomer || []);
            existingCodesSet.delete("-1"); // Always remove it initially
    
            // Step 2: Add newly selected records to the set
            aSelectedRecords.forEach(record => {
              existingCodesSet.add(record.Code);
            });
    
            // Step 3: Rebuild customerList, ensuring no "-1" entry
            const existingList = (oGbThis.customerList || []).filter(item => item.Code !== "-1");
    
            aSelectedRecords.forEach(record => {
              if (!existingList.some(item => item.Code === record.Code)) {
                existingList.push(record);
              }
            });
    
            // Step 4: Update state
            oGbThis.selectedCustomer = Array.from(existingCodesSet);
            oGbThis.customerList = existingList;
            oGbThis.customer.Code = oGbThis.selectedCustomer.join(',');
    
            // Step 5: Reset dependent dropdowns
            oGbThis.selectedLocations = ["-1"];
            oGbThis.locationList = [{ Code: "-1", Text: "Please Select" }];
            oGbThis.location.Code = '';
            oGbThis.location.Text = '';
    
            oGbThis.selectedBuisness = ["-1"];
            oGbThis.buisnessList = [{ Code: "-1", Text: "Select All" }];
            oGbThis.buisness.Code = '';
            oGbThis.buisness.Text = '';
    
            sComboTargetId = 'Customer';
            break;
          }
    
            case 'SelectLocationMulti': {
              oGbThis.location.Text = "";
            
              // Step 1: Remove "-1" from selected list if present and other codes are selected
              const existingCodesSet = new Set(oGbThis.selectedLocations || []);
              existingCodesSet.delete("-1"); // Always remove it initially
            
              // Step 2: Add newly selected records to the set
              aSelectedRecords.forEach(record => {
                existingCodesSet.add(record.Code);
              });
            
              // Step 3: Rebuild locationList, ensuring no "-1" entry
              const existingList = (oGbThis.locationList || []).filter(item => item.Code !== "-1");
            
              aSelectedRecords.forEach(record => {
                if (!existingList.some(item => item.Code === record.Code)) {
                  existingList.push(record);
                }
              });
            
              // Step 4: Update state
              oGbThis.selectedLocations = Array.from(existingCodesSet);
              oGbThis.locationList = existingList;
              oGbThis.location.Code = oGbThis.selectedLocations.join(',');
            
              // Step 5: Reset dependent dropdowns
              oGbThis.selectedBuisness = ["-1"];
              oGbThis.buisnessList = [{ Code: "-1", Text: "Select All" }];
              oGbThis.buisness.Code = '';
              oGbThis.buisness.Text = '';
            
              sComboTargetId = 'Location';
              break;
            }
          
            
          
        }
      }
      clearSelectedLedgerType() {
        oGbThis.selectedLedgerType = "";
        this.ledgerTypeList = [
          { Code: "-1", Text: "Please Select" }
        ];
      
        // Clear second dropdown also
        oGbThis.selectedLedgerData = "";
        oGbThis.ledgerDataList = [
          { Code: "-1", Text: "Please Select" }
        ];
      }
      
      clearSelectedledgerData() {
        oGbThis.selectedLedgerData = "";
        oGbThis.ledgerDataList = [
          { Code: "-1", Text: "Please Select" }
        ];
      }
      getledgerTypeData(ledgername:any): void {
   
        const sGbComponentId = 'LGT_TOOLS';
        let sContext = 'executesp',
          oInputParms: any = {
            LedgerType:ledgername,
            AccessClassRowId: oGbThis.oLogisticSessionData.LoginUserAccessClass?.Code || '%',
            nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
            LoginBranchRowId: oGbThis.oLogisticSessionData.LoginBranch?.Code || '%',
          },
          oDataInPackets: any = {
            "ProcedureName": "lgt_SP_GetTransLedgers",
            "Parms": JSON.stringify(oInputParms),
            "SendSessionData": "False"
          };
        console.log('datainpackets:', oDataInPackets);
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
          if (oApiResponse.Result > 0) {
            const res = oApiResponse.oDataOutPackets.Result1;
            if (res.length > 0) {
              if (ledgername === "GroupwiseLedger") {
                oGbThis.ledgerDataList = res;
              } 
              else if (ledgername === "Ledger") {
                oGbThis.ledgerDataList = res;
              }
            }
         
          }
         
         
    
         
        }
        );
      }
     getledgerListData(): void {
   
       const sGbComponentId = 'LGT_TOOLS';
       let sContext = 'executesp',
         oInputParms: any = {
           FromDate: oGbThis.Fromdate,
           Todate: oGbThis.Todate,
           LedgerRowId: oGbThis.selectedLedger,
           nLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || '',
           DepartmentRowId: oGbThis.oLogisticSessionData.LoginDept?.Code || '',
           GodownRowId:oGbThis.oLogisticSessionData.LoginGodown?.Code || '',
         },
         oDataInPackets: any = {
           "ProcedureName": "lgt_SP_GetVoucherwiseClosingBalance_ALLdetails",
           "Parms": JSON.stringify(oInputParms),
           "SendSessionData": "False"
         };
       console.log('datainpackets:', oDataInPackets);
       oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
         // if (oApiResponse.Result > 0) {
         //   oGbThis.oData = oApiResponse.oDataOutPackets.Result1;
         //   if (oGbThis.oData.length > 0) {
         //     oGbThis.tableHeaders = Object.keys(oGbThis.oData[0]);
         //   }
         //   oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;
         //  // oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;
         // }
         const result = oApiResponse.oDataOutPackets.Result1 || [];
         oGbThis.rowData = result;
         console.log("result", result)
         if (!result.length) return;
   
         const excludeFields = ['row_id', 'infavour','chqno','chqdate',
          'doc_num','vmaster2branch','vmaster2busdept','vch_createdfor2bus_acc'
          ,'lid','opening','closing','sub_name','create_date','sortrowid'];
   
         // const dynamicCols: ColDef[] = Object.keys(result[0])
         //   .filter(key => !excludeFields.includes(key))
         //   .map((key) => ({
         //     headerName: oGbThis.formatHeaderName(key),
         //     field: key,
         //     valueFormatter: (params) => oGbThis.formatIfDate(params.value),
         //   }));
         const dynamicCols: ColDef[] = Object.keys(result[0]).filter(key => !excludeFields.includes(key)).map((key) => {
           const sampleValue = result[0][key];
           const isDate = this.isDateTime(sampleValue);
         
           return {
             headerName: this.formatHeaderName(key),
              field: key,
             // flex: 1,
             // minWidth: 120,
             // resizable: true,
             // sortable: true,
             // filter: true,
             // floatingFilter: true,
             //hide: key.toLowerCase().includes('rowid') || key.toLowerCase().includes('url'),
             valueGetter: isDate
               ? (params) => this.formatIfDate(params.data?.[key])
               : (params) => params.data?.[key]
           };
         });
         
   
         oGbThis.columnDefs = [
           ...dynamicCols,
         ];
   
         // Auto-size columns
         setTimeout(() => {
           const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
           oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
         }, 200);
   
   
       }
       );
     }
     formatHeaderName(key: string): string {
       return key.replace(/([a-z])([A-Z])/g, '$1 $2');
     }
   
     formatIfDate(value: any): string {
       if (!value) return value;
       return this.isDateTime(value) ? this.oRafaiOrmWrapper.formatDisplayDate(value) : value;
     }
   
     isDateTime(value: any): boolean {
       if (typeof value !== 'string') return false;
       const isoDateRegex = /^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}(:\d{2})?)?$/;
       const altDateRegex = /^\d{2}\/\d{2}\/\d{4}$/;
       return (isoDateRegex.test(value) || altDateRegex.test(value)) && !isNaN(Date.parse(value));
     }
   
     formatDisplayDate(dDate: any): string {
       return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
     }
   
   
     handleExport(): void {
       oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'General Ledger Report');
     }
   }
   
