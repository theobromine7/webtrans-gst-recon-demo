import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { GridReportParameters, GridReportApiContext } from 'src/app/framework/core/core-models';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef  } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORT_BOOKING_REGISTER';   
let sGbLegacySessionId: string = '';

let ManageMisc: any ={};

@Component({
  selector: 'app-topaypaidpending',
  templateUrl: './topaypaidpendingcustom.component.html',
  styleUrls: ['./topaypaidpendingcustom.component.css']
})

export class TopaypaidpendingcustomComponent implements OnInit {
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oWaitDialogService: WaitDialogService
  ) { }  
  
  @ViewChildren('btnFromBranches,btnToBranches', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;    
	
	lPageDataLoaded: Promise<boolean>;
	nComboSetupStage: number = 0;  
	sDebugInfo: string = "";

	oAppVariables: any = {};
	oAppDataLists: any = {};	
	oLogisticSessionData: LogisticSessionData	= this.oLocalStorageService.getSessionData();
	
	sFromDate: String = '';
	sToDate: String = '';

  aUserAssignedBranches: any[] = [];
  aToBranches: any[] = [];

	aSelectedPayTypes: String[] = [];  
	aSelectedFromBranches: any[] = [];
	aSelectedToBranches: any[] = [];
	lIsSelectAllFromBranches: boolean = false;
	lIsSelectAllToBranches: boolean = false;
	lExportCsvDisabled: boolean = false;
  lUseAllData: boolean = false;

	// agGrid related model data
	oDefaultColDef: ColDef = {};
	aColumnDefs: ColDef[] = [];
	aReportDataResult: any[] = [];
	// agGrid related model data  
  
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });	 
	  let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();		

    oGbThis.getBookingRegisterPageData();
  }

  ngAfterViewChecked() {    
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls, 
          oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, 
          oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false,  sLoadMsg: string = '';    
    oGbThis.nComboSetupStage = 2;
  }
  
  getBookingRegisterPageData(): void {
    let sContext = 'getBookingRegisterPageData',
      oDataInPackets:any = { 
        "AppVariableNames":"",
        "AppListRefNames": "LR_PAYMENT_TYPES"
      };
      
      oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
      oGbThis.sApiCallContext = sContext;

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
        let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();        
        oGbThis.oLogisticSessionData = oRefinedSessionData;

        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.aUserAssignedBranches = JSON.parse(oApiResponse.DataOutPackets["UserAssignedBranches"]);
        oGbThis.aToBranches = JSON.parse(oApiResponse.DataOutPackets["AllBranches"]);

        oGbThis.lPageDataLoaded = Promise.resolve(true);
        ManageMisc.setup();
        oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + JSON.stringify(oApiResponse);
        console.log('User assigned branch count =  ' + oGbThis.aUserAssignedBranches.length);
      });
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectLoginUserBranches1': 
        oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oSessionData.LoginUser.Code;    
        break;    

      default:
    }      
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], 
      oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false, lCallGstApi: boolean = false;

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }      

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;  

      case 'SelectLoginUserBranches1': case 'SelectLoginUserBranches2':
        if (sSearchDataConfigId.indexOf('1') > 0) {
          oGbThis.aSelectedFromBranches = aSelectedRecords;
        } else {
          oGbThis.aSelectedToBranches = aSelectedRecords;
        }        
        //console.log(sSearchDataConfigId + ' #selected records ' + JSON.stringify(oGbThis.aSelectedToBranches));        
        break;
    }
  }

  onClickFilterData() {
    oGbThis.getBookingListData();      
  }  
  
  getBookingListData(): void {
    let nStatusCode: number = 0, 
      sStatusMsg: string = '', aLocalResult: any[] = [], nResultSize: number = 0;
    let sContext: string = 'getGridReportWrapperResult', 
      oDataInPackets: GridReportParameters = {
        ReportName: "BookingList",
        ReportSqlParameters: JSON.stringify(ManageMisc.getReportSpParameters()),
        ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
        ReportLogicalSqlId: "",
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: "gc_row_id",
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };		

    console.log(new Date() + ' Debug 01 Dispatching Wrapper API call with  ' + oDataInPackets.ReportApiContext);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) { 
      nStatusCode = oApiResponse.Result;

      if (nStatusCode < 0) {
        console.log(new Date() + 
          "Debug 02 Report data fetch API got exception API Status = '{0}' Exception '{1}'"
            .replace('{0}',nStatusCode.toString()).replace('{1}',sStatusMsg));
				
        sStatusMsg = "Error occured during run report {0} ".replace('{0}', oApiResponse.ErrorMsg);
        oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', sStatusMsg, ['ok']);				
      } else {
        aLocalResult = oApiResponse.oDataOutPackets.Result1 || [];
        console.log(new Date() + "Debug 03 Got report #data records '{0}' assigning to AG Grid data list".replace('{0}',aLocalResult.length.toString()));        
        oGbThis.aReportDataResult = aLocalResult;
        nResultSize = aLocalResult.length;
        
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
        
        console.log(new Date() + "Debug 04 data is assigned to AG grid control");        
      }
    });
  }

  onChangeSelectAllBranchesCheckBox(oEvent: any): void {
    if (oEvent.target.id === 'SelectAllFromBranches') {
      if (oGbThis.lIsSelectAllFromBranches) {
        oGbThis.aSelectedFromBranches = oGbThis.aUserAssignedBranches;
      } else {
        oGbThis.aSelectedFromBranches = [];
      }
    } else {
      if (oGbThis.lIsSelectAllToBranches) {
        oGbThis.aSelectedToBranches = oGbThis.aToBranches;
      } else {
        oGbThis.aSelectedToBranches = [];
      }
    }
  }

  removeClickedBranch(sBranchRowId: string, sWhichBranchList: string): void {
    ManageMisc.removeClickedBranch(sBranchRowId,sWhichBranchList);
  }

  //oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.aReportDataResult, 'BookingList');
  handleExportBookingRegisterList(): void {   
    let sContext: string = 'getGridReportWrapperResult', 
      oDataInPackets: GridReportParameters = {
        ReportName: "BookingList",
        ReportSqlParameters: JSON.stringify(ManageMisc.getReportSpParameters()),
        ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
        ReportLogicalSqlId: "",
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: "gc_row_id",
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };
    
      console.log("Grid Report Wrapper API called with context as '{0}',#result body size in MB as '{1}'"
        .replace('{0}', oDataInPackets.ReportApiContext).replace('{1}', (oDataInPackets.ReportResultData.length/1000000).toString()));

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) { 
      let nResult: number = oApiResponse.Result, sDownloadUrl: string = '', sErrMsg: string = "";

      if (nResult > 0) {
        sDownloadUrl = oApiResponse.DataOutPackets["RetValue"].split(',')[1];
        console.log(sDownloadUrl);
        window.location.assign(sDownloadUrl);
      } else {
        sErrMsg = "Error occured during export CSV {0} ".replace('{0}', oApiResponse.ErrorMsg);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'CSV Export Status', sErrMsg, ['ok']);
      }
    });   
  }
}

ManageMisc = {
  setup: function(): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;
    
    aPayTypeDropdownList.forEach( function(oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete,1);
    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;    
	 
	oGbThis.oDefaultColDef = {
		filter: true,
		floatingFilter: true,
		resizable: true,
		sortable: true,           
		minWidth: 150,
		flex: 1
	};      

	oGbThis.aColumnDefs = [
		{ headerName:"LR NO", field: "GcNo" },
		{ headerName:"DATE", field: "GcDate" },
		{ headerName:"FROM BRANCH", field: "FromBranch" },
		{ headerName:"TO BRANCH", field: "ToBranch" },
		{ headerName:"CONSIGNER", field: "Consignor" },
		{ headerName:"CONSIGNEE", field: "Consignee" },
		{ headerName:"BILLING PARTY", field: "BillingParty" },
		{ headerName:"DELIVERY AT", field: "DeliveryArea" },
		{ headerName:"DELIVERY PINCODE", field: "DeliveryPincode" },
		{ headerName:"QTY", field: "Quantity" },	 
		{ headerName:"ACTUAL WT", field: "Weight" },
		{ headerName:"CHARGE WT", field: "ChargedWeight" },	 
		{ headerName:"INV NO", field: "InvoiceNos" },
		{ headerName:"INV VALUE", field: "InvoiceValue" },
		{ headerName:"PAY TYPE", field: "PayType" },
		{ headerName:"MODE", field: "transport_mode" },
		{ headerName:"STATUS", field: "custom_status" },
		{ headerName:"POD STATUS WITH DATE", field: "pod_status" },
		{ headerName:"LAST STATUS DATE", field: "last_status_date" },	 
		{ headerName:"SCHEDULE DATE", field: "scheduled_date" },
		{ headerName:"REMARK", field: "remarks" },
    { headerName:"Ref No", field: "reference_no" }        
	];
  },
  removeClickedBranch: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;

    if (sWhichBranchList === 'FROM') {
      oGbThis.aSelectedFromBranches.forEach(function (oBranchData: any, nIndex: number) {
        if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
      });
      oGbThis.aSelectedFromBranches.splice(nWhichIndexToRemove, 1);  
    } else {
      oGbThis.aSelectedToBranches.forEach(function (oBranchData: any, nIndex: number) {
        if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
      });
      oGbThis.aSelectedToBranches.splice(nWhichIndexToRemove, 1);  
    }  
  },
  getReportSpParameters: function(): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
      oInputParms: any = {
        sFromDate: oGbThis.sFromDate, 
        sToDate: oGbThis.sToDate,
        sPayType: oGbThis.aSelectedPayTypes.join(), 
        sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sFromBranches: '',
        sToBranches: ''
      };

    oGbThis.aSelectedFromBranches.forEach( function(oBranchData: any, nIndex: number) { 
      aSelectedFromBranches.push(oBranchData.Code);
    });    

    oGbThis.aSelectedToBranches.forEach( function(oBranchData: any, nIndex: number) {
        aSelectedToBranches.push(oBranchData.Code);
    });    
    oInputParms.sFromBranches = aSelectedFromBranches.join();
    oInputParms.sToBranches = aSelectedToBranches.join();
    oInputParms.sPayType = oGbThis.aSelectedPayTypes.join();

    return oInputParms;
  }
}


