
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import {  ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_TOOLS';   // Vehicle Entry and View list both
let oGbThis: any = null;
//let y: string = '';

let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-dispatch-report',
  templateUrl: './dispatch-report.component.html',
  styleUrls: ['./dispatch-report.component.css']
})
export class DispatchReportComponent implements OnInit {

  @ViewChildren('Customer_name', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  public tableHeaders: string[] = [];
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 300,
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
   public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
 
 ) { }
    
     sGbLegacySessionId: string = '';
     sGbEntityRowId: string = '-1';
   
     sUmbrellaSearchText: string = '';
     lIsProcessEnterKey: boolean = true;
     nNoOfVehicleEntriedLoaded: number = 0;
     sDebugInfo: string = '';
     sUxMsg: string = '';
     sUxMsgMode: string = '';
     lPageDataLoaded: Promise<boolean>;
     nComboSetupStage: number = 0;
     //oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
     lDirectPrintNewVehicle: boolean = true;
     oAreaList: any[] = [{}];
     searchTerm: string = ''; 
     nNoOfEntriesLoaded: number = 0;
     oTripCategoryList: any[] = [];
     oAppVariables: any = {};
     oAppDataLists: any = {};
     recSearchText: string = '';
     sFromDate: String = '';
       oDataEntity: any = {};
	   sToDate: String = '';
     cust_name: ObjectReference= {"Code": '-1' ,"Text": ''}
    
   ngOnInit(): void {
     oGbThis = this;
     oGbThis.oActivatedRoute.queryParams.subscribe(params => {
       oGbThis.sGbLegacySessionId = params['LegacySessionId'];
     });
     const today = new Date();
  const oneMonthBack = new Date();
  oneMonthBack.setMonth(today.getMonth() - 1);

  oGbThis.sToDate   = today.toISOString().split('T')[0];         // yyyy-MM-dd
  oGbThis.sFromDate = oneMonthBack.toISOString().split('T')[0];  // yyyy-MM-dd
   oGbThis.getcityListData()
 }
   ngAfterViewChecked() {
      oGbThis = this;
      if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
        console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
        oGbThis.nComboSetupStage = 1;
        oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
          oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, 
          oGbThis.comboDialogSetupDoneCallBack);
      }
    }
 
 //for search on veiwList page
 
 onSearchEntries(oEvent: any) {
   oGbThis.lIsProcessEnterKey = false;
   oGbThis.getcityListData(false);
 }
 onSearchInputChange() {
   oGbThis.getcityListData();
 }
 onSearchClick(): void {
   console.log("Search button clicked. Filtering data...");
   oGbThis.getcityListData();
 }
 
//  ngAfterViewChecked() {
//    if (oGbThis.lIsShowOpenVhicleList) {
//        $('#OpenVehicleViewList').removeClass('add-pointer');
//        $('#ClosedVehicleViewList').addClass('add-pointer');
//    } else {
//        $('#OpenVehicleViewList').addClass('add-pointer');
//        $('#ClosedVehicleViewList').removeClass('add-pointer');
//    }        
//  }
 
 onClickTab(oEvent: any) {
   let lReloadVehicleViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     
 
   if ( (sClickedTabId === 'OpenCityViewList') && (!oGbThis.lIsShowOpenAreaList) ) {
     lReloadVehicleViewList = true;
   } else if ( (oEvent.target.id !== 'OpenCityViewList') && (oGbThis.lIsShowOpenAreaList) ) {
     lReloadVehicleViewList = true;
   }
 
   oGbThis.lIsShowOpenAreaList = (oEvent.target.id === 'OpenCityViewList') ? true : false;    
   if (lReloadVehicleViewList) {
     oGbThis.oAreaList = [];
     oGbThis.getcityListData();
   }
 }
   comboDialogSetupDoneCallBack(): void {
     let sLoadMsg: string = '';
 
     oGbThis.nComboSetupStage = 2;
 
     $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
     $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
 
    //  if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
    //    sLoadMsg = "Please enter data to create new entry";
    //  }
    //  else {
    //    sLoadMsg = "Selected record is open, data can be modified and saved";
    //  }
     // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    //  oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
   }
     comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
       let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
   
       switch (oSearchDataSpec.ConfigId) {
       
         // case 'SelectTDSNatureForTDS':
       //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
       //   break;
      //  case 'SelecCustomerforDispatchReport':
         // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        //  break;
 
         default:
       }
       return oSearchDataSpec;
     }
     comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
       let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
       let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
   
       if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
   
       console.log("API Response for Combo-Box:", aSelectedRecords);
   
       if (!aSelectedRecords || aSelectedRecords.length === 0) {
         console.warn("No records selected.");
         return;
       }
   switch (sSearchDataConfigId) {
 
           case 'SelecCustomerforDispatchReport':
            oGbThis.cust_name.Code = aSelectedRecords
    .map((x: any) => x.Code)
    .join(',');

  oGbThis.cust_name.Text = aSelectedRecords
    .map((x: any) => x.Text)
    .join(', ');
           sComboTargetId = 'Customer_name';
           break;
      
           default:
       }
       //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
       //oGbThis.addDebugInfo(sShowInDebug);
   
     }
 
 
 onClickGoToCityEntry(sEntityRowId: any) {
   let sRoutePath: string = "city-entry";
 
   oGbThis.oRouter.navigate([sRoutePath], {
     queryParams:
       { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
     queryParamsHandling: null
   }
   );
 }

 
 
 getcityListData(): void {
    
       let sContext = 'executesp',
       oInputParms: any = {
          FromDate: oGbThis.sFromDate,
          ToDate: oGbThis.sToDate,
          CustomerIds: oGbThis.cust_name.Code
       },
       oDataInPackets: any = {
         "ProcedureName": "lgt_DispatchReport",
         "Parms": JSON.stringify(oInputParms),
         "SendSessionData": "false"
       };
     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        //        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        // oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        // oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        // console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);

           oGbThis.lPageDataLoaded = Promise.resolve(true);
      //oGbThis.oGPSDeviceList = oApiResponse.oDataOutPackets.Result1;
       const result = oApiResponse.oDataOutPackets.Result1 || [];
       oGbThis.rowData = result;
       console.log("result", result)
       if (!result.length) return;
 
       const excludeFields = ['RowId'];
 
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
        //  {
        //    onCellClicked: (params) => oGbThis.onClickGoToCityEntry(params.data?.RowId),
        //    sortable: false,
        //    filter: false,
        //  },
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
 handleExportList(): void {
   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'DispatchReport');
 }
 addDebugInfo(sDebugText: string) {
   oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
 }
 
 
 }
 
 
