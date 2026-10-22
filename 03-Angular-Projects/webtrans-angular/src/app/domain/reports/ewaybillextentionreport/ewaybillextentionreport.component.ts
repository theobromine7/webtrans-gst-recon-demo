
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
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

import { BaseBranch, Ledgers, SiteBranch } from 'src/app/domain/global/global-domain-models';

let sGbComponentId = 'LGT_TOOLS';   // Vehicle Entry and View list both
let oGbThis: any = null;
//let y: string = '';
let ManageStandard: any = {};

let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};
  
@Component({
  selector: 'app-ewaybillextentionreport',
  templateUrl: './ewaybillextentionreport.component.html',
  styleUrls: ['./ewaybillextentionreport.component.css']
})
export class EwaybillextentionreportComponent implements OnInit {

 
 @ViewChildren('iconSelectAllBranches,Customer_name', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
    sSelectedStockStatus: string = 'Expiring'; 
    nStatus: number = 2; 
      sGbLegacySessionId: string = '';
      sGbEntityRowId: string = '-1';
      aSelectedBranches: SiteBranch[] = [];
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
  
          
        case 'SelectAllStateForReports':
 
         oGbThis.aSelectedBranches = aSelectedRecords;
         oGbThis.lIsSelectAllBranches = false;
 
         break;
            default:
        }
        //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
        //oGbThis.addDebugInfo(sShowInDebug);
    
      }
        removeClickedBranches(sBranchRowId: string, sWhichBranchList: string): void {
     ManageStandard.removeClickedBranches(sBranchRowId, sWhichBranchList);
   }
 setStockStatus(sStatus: string): void {
    this.sSelectedStockStatus = sStatus;

    let sts: number;

    // Mapping string values from dropdown to the numeric API statuses
    if (sStatus === 'Success') {
        sts = 1;
    } else if (sStatus === 'Expiring') {
        sts = 2;
    } else if (sStatus === 'Intransit') {
        sts = 3;
    } else if (sStatus === 'Ewaybill') {
        sts = 4; // Or whatever number your SP expects for Ewaybill Data
    } else {
        sts = 0; // Default / Failed
    }

    this.nStatus = sts;

    console.log(
        'Selected GRN Status => ',
        this.sSelectedStockStatus,
        'Mapped nStatus => ',
        this.nStatus
    );
}

  
 
 
  
  
  getcityListData(): void {
       let sSelectedBranchIds = oGbThis.aSelectedBranches.map((oBranch: any) => oBranch.Code).join(',');
        let sContext = 'executesp',
        oInputParms: any = {
           BillDate: oGbThis.sToDate,
           State:  sSelectedBranchIds,
           Status: oGbThis.nStatus,
          
        },
        oDataInPackets: any = {
          "ProcedureName": "PSP_EwayBillFailedDetails",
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
   onChangeSelectAllBranchesCheckBox(oEvent: any): void {
     let sTargetId: string = oEvent.target.id;
 
 
     if (oGbThis.lIsSelectAllBranches) {
 
       oGbThis.aSelectedBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllBranches));
     } else {
       oGbThis.aSelectedBranches = [];
     }
 
   }
 
  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'EwaybillExtensionData');
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
 
  
  }
  ManageStandard = {
   setup: function (): void {
     let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;
 
     aPayTypeDropdownList.forEach(function (oPayTypeDataRecord: any, nIndex: number) {
       if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
     });
     aPayTypeDropdownList.splice(nIndexToDelete, 1);
     oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;
 
     oGbThis.oDefaultColDef = {
       filter: true,
       floatingFilter: true,
       resizable: true,
       sortable: true,
       minWidth: 150,
       flex: 1
     };
 
 
     GlobalDomainUtilityService.processAgGridColumnDefinations(
       oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations,
       oGbThis.sGbLegacySessionId, oGbThis.oRouter, oGbThis
     );
 
     oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
 
 
   },
   resetSiteBranchDataState(sWhichControllingDataChanged: string) {
     if (sWhichControllingDataChanged === 'FROM') {
       oGbThis.aSelectedFromSiteBranches = [];
       oGbThis.lIsSelectAllFromSiteBranches = false;
     } else {
       oGbThis.aSelectedToSiteBranches = [];
       oGbThis.lIsSelectAllToSiteBranches = false;
     }
   },
   removeClickedLedger: function (sBranchRowId: string, sWhichBranchList: string): void {
     let nWhichIndexToRemove: number = -1;
 
     if (sWhichBranchList === 'Ledgers') {
       console.log('removeClickedLedger() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)
 
       nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedLedgers);
       oGbThis.aSelectedLedgers.splice(nWhichIndexToRemove, 1);
 
       oGbThis.lIsSelectAllLedgers = false
       console.log('removeClickedLedger() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)
 
     }
   },
   removeClickedBranches: function (sBranchRowId: string, sWhichBranchList: string): void {
     let nWhichIndexToRemove: number = -1;
 
 
     console.log('removeClickedBranches() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedBranches.length)
 
     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedBranches);
     oGbThis.aSelectedBranches.splice(nWhichIndexToRemove, 1);
 
     oGbThis.lIsSelectAllBranches = false
     console.log('removeClickedBranches() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedBranches.length)
 
 
   },
   removeClickedArea: function (sAreaRowId: string, sWhichBranchList: string): void {
     let nWhichIndexToRemove: number = -1;
 
 
     console.log('removeClickedArea() 01 ' + sAreaRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedArea.length)
 
     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sAreaRowId, oGbThis.aSelectedArea);
     oGbThis.aSelectedArea.splice(nWhichIndexToRemove, 1);
 
     oGbThis.lIsSelectAllAreas = false
     console.log('removeClickedArea() 02 ' + sAreaRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedArea.length)
 
 
   },
   removeClickedCurrency: function (sBranchRowId: string, sWhichBranchList: string): void {
     let nWhichIndexToRemove: number = -1;
 
 
     console.log('removeClickedCurrency() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedArea.length)
 
     nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedArea);
     oGbThis.aSelectedArea.splice(nWhichIndexToRemove, 1);
 
     oGbThis.lIsSelectAllArea = false
     console.log('removeClickedCurrency() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedArea.length)
 
 
   },
   getIndexOfBranchRowId: function (sBranchRowId: string, aBranchList: any[]): number {
     let nWhichIndexToRemove: number = -1;
     aBranchList.forEach(function (oBranchData: any, nIndex: number) {
       if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
     });
     return nWhichIndexToRemove;
   },
   getIndexOfAAreaRowId: function (sAreaRowId: string, aAreaList: any[]): number {
     let nWhichIndexToRemove: number = -1;
     aAreaList.forEach(function (oAreaData: any, nIndex: number) {
       if (oAreaData.Code === sAreaRowId) { nWhichIndexToRemove = nIndex; }
     });
     return nWhichIndexToRemove;
   },
 
 
   
 
   getSelectedControllingBranches: function (sWhichBranchType: string): string {
     let sRetValue: string = '', aSelectedBranches: string[] = [];
 
     if (sWhichBranchType === 'FROM') {
       oGbThis.aSelectedFromControllingBranches.forEach(function (oBranchData: any, nIndex: number) {
         aSelectedBranches.push(oBranchData.Code);
       });
     } else {
       oGbThis.aSelectedToControllingBranches.forEach(function (oBranchData: any, nIndex: number) {
         aSelectedBranches.push(oBranchData.Code);
       });
     }
     sRetValue = aSelectedBranches.join();
     console.log(sWhichBranchType + ' , ' + sRetValue);
     return sRetValue;
   },
   getSelectedControllingArea: function (sWhichAreaType: string): string {
     let sRetValue: string = '', aSelectedArea: string[] = [];
 
     if (sWhichAreaType === 'FROM') {
       oGbThis.aSelectedToControllingArea.forEach(function (oAreaData: any, nIndex: number) {
         aSelectedArea.push(oAreaData.Code);
       });
     } else {
       oGbThis.aSelectedToControllingArea.forEach(function (oAreaData: any, nIndex: number) {
         aSelectedArea.push(oAreaData.Code);
       });
     }
     sRetValue = aSelectedArea.join();
     console.log(sWhichAreaType + ' , ' + sRetValue);
     return sRetValue;
   },
 
   getReportSqlParameters: function (): any {
 
     let aSelectedBranch: string[] = [];
     let aSelectedArea: string[] = [];
     let aSelectedPayType: string[] = [];
 
     oGbThis.aSelectedBranches.forEach(function (oBranchData: any) {
       aSelectedBranch.push(oBranchData.Code);
     });
 
     oGbThis.aSelectedArea.forEach(function (oAreaData: any) {
       aSelectedArea.push(oAreaData.Code);
     });
 
     // Convert RefText -> Code
     oGbThis.aSelectedPayTypes.forEach(function (payRefText: any) {
 
       let payObj = oGbThis.oAppDataLists['LR_PAYMENT_TYPES']
         .find((x: any) => x.RefText === payRefText);
 
       if (payObj) {
         aSelectedPayType.push(payObj.RefText);
       }
 
     });
 
     let oInputParms = {
       //  sFromDate: oGbThis.sFromDate, 
       //     sToDate: oGbThis.sToDate,
 
       // frombranch_row_id: aSelectedBranch.join(),
       // collarea_row_id: aSelectedArea.join(),
       // paytype_row_id: aSelectedPayType.join()
 
       FromDate: oGbThis.sFromDate,
       ToDate: oGbThis.sToDate,
       PayType: aSelectedPayType.join(),
       billing_party: oGbThis.aSelectedArea.map(x => x.Code).join(','),
       tobranch: oGbThis.aSelectedBranches.map(x => x.Code).join(','),
 
       // sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
       // sFromBranches: '',
 
     };
 
     console.log("Final SQL Parameters:", oInputParms);
 
     return oInputParms;
   },
   // getReportSqlParameters: function(): any {
   //   let aSelectedLedgers: string[] = [],aSelectedBranch: string[] = [],aSelectedAreas: string[] = [],
   //     oInputParms: any = {
 
 
 
   //       frombranch_row_id:'',
   //       collarea_row_id:'',
   //       paytype_row_id: oGbThis.aSelectedPayTypes.join(),
 
 
   //     };		
 
   //     oGbThis.aSelectedBranches.forEach( function(oLedgersData: any, nIndex: number) {
   //       aSelectedBranch.push(oLedgersData.Code);
   //   }); 
   //   oGbThis.aSelectedArea.forEach( function(oBranchData: any, nIndex: number) {
   //       aSelectedAreas.push(oBranchData.Code);
   //   });    
   //      oInputParms.frombranch_row_id = aSelectedBranch.join();
   //      oInputParms.collarea_row_id = aSelectedAreas.join();
   //      oInputParms.paytype_row_id = oGbThis.aSelectedPayTypes.join()
 
 
 
 
   //   return oInputParms;  
   // },
   
   getReportSpParameters: function (): any {
     let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
       oInputParms: any = {
         FromDate: oGbThis.sFromDate,
         ToDate: oGbThis.sToDate,
         PayType: oGbThis.aSelectedPayTypes.join(),
         billing_party: oGbThis.aSelectedArea.map(x => x.Code).join(','),
 
         // sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
         // sFromBranches: '',
         tobranch: ''
       };
 
     oGbThis.aSelectedFromBranches.forEach(function (oBranchData: any, nIndex: number) {
       aSelectedFromBranches.push(oBranchData.Code);
     });
 
     oGbThis.aSelectedToBranches.forEach(function (oBranchData: any, nIndex: number) {
       aSelectedToBranches.push(oBranchData.Code);
     });
     oInputParms.sFromBranches = aSelectedFromBranches.join();
     oInputParms.sToBranches = aSelectedToBranches.join();
     oInputParms.sPayType = oGbThis.aSelectedPayTypes.join();
     oInputParms.sArea = oGbThis.aSelectedArea.join();
 
 
     return oInputParms;
   }
 
 }
  
  
  
 
