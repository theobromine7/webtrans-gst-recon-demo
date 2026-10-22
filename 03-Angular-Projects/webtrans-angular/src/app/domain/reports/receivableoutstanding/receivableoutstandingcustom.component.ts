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
import { Ledgers } from 'src/app/domain/global/global-domain-models';
import { BaseBranch, SiteBranch } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';


let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';   
let sGbReportName = 'receivable_outstanding_detail_custom';
let sReload = '0';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-receivableoutstanding',
  templateUrl: './receivableoutstandingcustom.component.html',
  styleUrls: ['./receivableoutstandingcustom.component.css']
})

export class ReceivableoutstandingcustomComponent implements OnInit {  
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

	@ViewChildren('iconFromCntrBranches,iconFromSiteBranches,iconSelectAllLedgers,iconSelectAllDivision,iconSelectAllZone', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;
	@ViewChild('agGrid') agGrid!: AgGridAngular;    

	lPageDataLoaded: Promise<boolean>;
	nComboSetupStage: number = 0;  
	sDebugInfo: string = "";
	nTestCounter: number = 1;

	oAppVariables: any = {};
	oAppDataLists: any = {};	
	oLogisticSessionData: LogisticSessionData	= this.oLocalStorageService.getSessionData();
    
	sAsOnDate: String = '';
	sToDate: String = '';

	aSelectedPayTypes: String[] = [];
  sReportType: String[] = [];


	aSelectedLedgers: Ledgers[] = [];
  aSelectedDivision: Ledgers[] = [];
  aSelectedZone: Ledgers[] = [];


	lIsSelectAllLedgers: boolean = false;
	lIsSelectAllDivision: boolean = false;
	lIsSelectAllZone: boolean = false;

	aSelectedFromControllingBranches: any[] = [];
    aSelectedFromSiteBranches: any[] = [];
    lIsSelectAllFromCntrBranches: boolean = false;
    lIsSelectAllFromSiteBranches: boolean = false;
	lUseAllData: boolean = false;
	lUseAllDataDisabled: boolean = true;
  
	// agGrid related model data
	oDefaultColDef: ColDef = {};
	aColumnDefs: ColDef[] = [];
	aReportDataResult: any[] = [];
	// agGrid related model data  

  /* Report configuration as retrived from database */
  oReportConfigMetaData: any = {}; 

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });	 
	  let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();		
    oGbThis.sReportType = 'Detail';
    oGbThis.getPayableOutstandingPageData(); 
  }
  
  ngAfterViewChecked() {    
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
		console.log("setup done for '#{0}' no of combo controls".replace('{0}',oGbThis.aComboDlgControls.length.toString()));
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

  getPayableOutstandingPageData(): void {
    let sContext = 'getGridReportPageData',
      oDataInPackets:any = {         
        "ReportName": sGbReportName,
        "AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES",
		    "AppListRefNames": "LR_PAYMENT_TYPES"
      };
      
      oGbThis.sApiCallContext = sContext;

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
			let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();        
			oGbThis.oLogisticSessionData = oRefinedSessionData;         

			oGbThis.lPageDataLoaded = Promise.resolve(true);
			oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
			oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);

			oGbThis.lUseAllDataDisabled = 
			 UtilityService.isUserInAccessClasses(oGbThis.oLogisticSessionData, 
				oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']) ? false : true;
			oGbThis.aGbAllLedgers = JSON.parse(oApiResponse.DataOutPackets["AllReceivableLedgers"]);
      oGbThis.aGbAllControllingBranches = JSON.parse(oApiResponse.DataOutPackets["AllControllingBranches"]);
			oGbThis.aGbAllSiteBranches = JSON.parse(oApiResponse.DataOutPackets["AllSiteBranches"]);   
			oGbThis.aGbAllDivision = JSON.parse(oApiResponse.DataOutPackets["AllDivision"]);  
			oGbThis.aGbAllZone = JSON.parse(oApiResponse.DataOutPackets["AllZone"]);  

			
			oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);
			ManageStandard.setup();

      console.log('getBookingRegisterPageData() 01 Page load data keys = [' +  Object.keys(oApiResponse.DataOutPackets) +
          '] Controlling / site branches = [' + oGbThis.aGbAllLedgers.length + ']' +
        ' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');
      });
  }
  


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData, sWhichBranchType: string = '';
  
      switch (oSearchDataSpec.ConfigId) {  
        case 'SelectAllLedgersByType': 
		   oSearchDataSpec.CustomSearchParms['sLedgerType'] = 'Receivable';
           break;
           case 'SelectAllZoneForReports': 
           let aSelectedDivision:any [] = [];
           oGbThis.aSelectedDivision.forEach( function(oLedgersData: any, nIndex: number) {
            aSelectedDivision.push(oLedgersData.Code);
        }); 
          
           oSearchDataSpec.CustomSearchParms['sDivision'] = aSelectedDivision.join();
               break;
               
               case 'SelectControllingBranchesCustom':
                let aSelectedDivision1:any [] = [];
               oGbThis.aSelectedDivision.forEach( function(oLedgersData: any, nIndex: number) {
                aSelectedDivision1.push(oLedgersData.Code);
            }); 
              
              
               let aSelectedZone:any [] = [];
               oGbThis.aSelectedZone.forEach( function(oLedgersData: any, nIndex: number) {
                aSelectedZone.push(oLedgersData.Code);
            }); 
              oSearchDataSpec.CustomSearchParms['sDivision'] = aSelectedDivision1.join();
               oSearchDataSpec.CustomSearchParms['sZone'] = aSelectedZone.join();
                   break;  

        case 'SelectSiteBranchesForControllingBranchesCustom': 
        sWhichBranchType = (oSearchDataSpec.ConfigId.indexOf('1') < 0) ? 'FROM' : 'TO';
          console.log('comboDialogFilterCallBack() 01' + ',' + oSearchDataSpec.ConfigId + ',' + sWhichBranchType);
  
          oSearchDataSpec.CustomSearchParms['sReturnAllSiteBranches'] = '0';
          oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oSessionData.LoginUser.Code;
          oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds'] = ManageStandard.getSelectedControllingBranches(sWhichBranchType);
          oSearchDataSpec.CustomSearchParms['sFilterUserAssignedBranches'] = (sWhichBranchType === 'FROM') ? '1' : '0';
          oSearchDataSpec.CustomSearchParms['sUserAssignedBranchesModelStatus'] = '0';
          let aSelectedDivision2:any [] = [];
          oGbThis.aSelectedDivision.forEach( function(oLedgersData: any, nIndex: number) {
           aSelectedDivision2.push(oLedgersData.Code);
       }); 
         
         
          let aSelectedZone1:any [] = [];
          oGbThis.aSelectedZone.forEach( function(oLedgersData: any, nIndex: number) {
           aSelectedZone1.push(oLedgersData.Code);
       }); 
         oSearchDataSpec.CustomSearchParms['sDivision'] = aSelectedDivision2.join();
          oSearchDataSpec.CustomSearchParms['sZone'] = aSelectedZone1.join();
          break;
  
        default:
      }
     //console.log('comboDialogFilterCallBack() ' + oSearchDataSpec.ConfigId + ',' + oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds']);	 
      return oSearchDataSpec;
    }
  
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], 
        oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
      let lIgnoreEvent: boolean = false;
  
      if ((aSelectedRecords.length < 1)) {
        sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
        lIgnoreEvent = true;
      }      
  
      switch (sSearchDataConfigId) {
        case 'IgnoreEvent':
          break;  
          case 'SelectAllLedgersByType': 
        
          oGbThis.aSelectedLedgers = aSelectedRecords;
			 oGbThis.lIsSelectAllLedgers = false;
			 
        break;
        case 'SelectAllZoneForReports': 
        
        oGbThis.aSelectedZone = aSelectedRecords;
     oGbThis.lIsSelectAllZone = false;
     
     
     oGbThis.lIsSelectAllFromCntrBranches = false;
     oGbThis.aSelectedFromControllingBranches=[];
     ManageStandard.resetSiteBranchDataState('FROM');
     
      break;
      case 'SelectAllDivisionForReports': 
        
      oGbThis.aSelectedDivision = aSelectedRecords;
   oGbThis.lIsSelectAllDivision = false;
   oGbThis.lIsSelectAllZone = false;
   oGbThis.aSelectedZone=[];
   oGbThis.lIsSelectAllFromCntrBranches = false;
   oGbThis.aSelectedFromControllingBranches=[];
   ManageStandard.resetSiteBranchDataState('FROM');
   
    break;
        case 'SelectControllingBranchesCustom': 
          if (sSearchDataConfigId.indexOf('1') < 0) {
            oGbThis.aSelectedFromControllingBranches = aSelectedRecords;
         oGbThis.lIsSelectAllFromCntrBranches = false;
         ManageStandard.resetSiteBranchDataState('FROM');
          } else {
            oGbThis.aSelectedToControllingBranches = aSelectedRecords;
         oGbThis.lIsSelectAllToCntrBranches = false;
         ManageStandard.resetSiteBranchDataState('TO');			 
          }
          break;
  
      case 'SelectSiteBranchesForControllingBranchesCustom': 
       if (sSearchDataConfigId.indexOf('1') < 0) {
        oGbThis.aSelectedFromSiteBranches = aSelectedRecords;
        oGbThis.lIsSelectAllFromSiteBranches = false;
       } else {
        oGbThis.aSelectedToSiteBranches = aSelectedRecords;
        oGbThis.lIsSelectAllToSiteBranches = false;
       }
       break;
      }
     console.log('comboDialogCloseCallBack() ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
    } 
  
  onChangeSelectAllLedgersCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;
    
    if (sTargetId === 'SelectAllLedgers') {
      if (oGbThis.lIsSelectAllLedgers) {
      
        oGbThis.aSelectedLedgers = JSON.parse(JSON.stringify(oGbThis.aGbAllLedgers));
      } else {
        oGbThis.aSelectedLedgers = [];
      }
     
    } 
  }

  onChangeSelectAllDivisionCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id;
    
    if (sTargetId === 'SelectAllDivision') {
      if (oGbThis.lIsSelectAllDivision) {
      
        oGbThis.aSelectedDivision = JSON.parse(JSON.stringify(oGbThis.aGbAllDivision));
        oGbThis.aSelectedZone = [];
        oGbThis.aSelectedFromControllingBranches = [];
        oGbThis.aSelectedFromSiteBranches = [];
        oGbThis.lIsSelectAllZone = false;
        oGbThis.lIsSelectAllFromCntrBranches= false;
        oGbThis.lIsSelectAllFromSiteBranches = false;
      } else {
        oGbThis.aSelectedDivision = [];
        oGbThis.aSelectedZone = [];
        oGbThis.aSelectedFromControllingBranches = [];
        oGbThis.aSelectedFromSiteBranches = [];
        oGbThis.lIsSelectAllZone = false;
        oGbThis.lIsSelectAllFromCntrBranches= false;
        oGbThis.lIsSelectAllFromSiteBranches = false;
      }
     
    } 
  }
  onChangeSelectAllZoneCheckBox(oEvent: any): void {
    let sTargetId: string = oEvent.target.id, zonelist: any[] = [];
    
    if (sTargetId === 'SelectAllZone') {
      if (oGbThis.lIsSelectAllZone) {
        const selectedDivSet = new Set(
          oGbThis.aSelectedDivision.map((d: any) => d.Code)
        );
        
        zonelist = oGbThis.aGbAllZone.filter((z: any) =>
          selectedDivSet.has(z.DivisionCode)
        );
        oGbThis.aSelectedZone = JSON.parse(JSON.stringify(zonelist));
        oGbThis.aSelectedFromControllingBranches = [];
        oGbThis.aSelectedFromSiteBranches = [];
       
        oGbThis.lIsSelectAllFromCntrBranches= false;
        oGbThis.lIsSelectAllFromSiteBranches = false;
      } else {
        oGbThis.aSelectedZone = [];
        oGbThis.aSelectedFromControllingBranches = [];
        oGbThis.aSelectedFromSiteBranches = [];
        oGbThis.lIsSelectAllFromCntrBranches= false;
        oGbThis.lIsSelectAllFromSiteBranches = false;
      }
     
    } 
  }
  onChangeSelectAllBranchesCheckBox(oEvent: any): void {
      let sTargetId: string = oEvent.target.id;
      
      if (sTargetId === 'SelectAllFromCntrBranches') {
        if (oGbThis.lIsSelectAllFromCntrBranches) {
          let CntrBrlist: any[] = [];
          const divisionSet = new Set(
            oGbThis.aSelectedDivision.map((d: any) => d.Code)
          );
          
          const zoneSet = new Set(
            oGbThis.aSelectedZone.map((z: any) => z.Code)
          );
          
          CntrBrlist =
            oGbThis.aGbAllControllingBranches.filter((branch: any) =>
              divisionSet.has(branch.DivisionCode) &&
              zoneSet.has(branch.ZoneCode)
            );
          oGbThis.aSelectedFromControllingBranches = JSON.parse(JSON.stringify(CntrBrlist));
        } else {
          oGbThis.aSelectedFromControllingBranches = [];
        }
        ManageStandard.resetSiteBranchDataState('FROM');
      } else if (sTargetId === 'SelectAllFromSiteBranches') {
        if (oGbThis.lIsSelectAllFromSiteBranches) {        
          let Brlist: any[] = [];
          const divisionSet = new Set(
            oGbThis.aSelectedDivision.map((d: any) => d.Code)
          );
          
          const zoneSet = new Set(
            oGbThis.aSelectedZone.map((z: any) => z.Code)
          );
          const cntrSet = new Set(
            oGbThis.aSelectedFromControllingBranches.map((c: any) => c.Code)
          );
          
          Brlist =
            oGbThis.aGbAllSiteBranches.filter((branch: any) =>
              divisionSet.has(branch.DivisionCode) &&
              zoneSet.has(branch.ZoneCode)
              &&
              cntrSet.has(branch.ControllingBranchCode)
            );
          oGbThis.aSelectedFromSiteBranches = JSON.parse(JSON.stringify(Brlist));
        } else {
          oGbThis.aSelectedFromSiteBranches = [];
        }
      } else if (sTargetId === 'SelectAllToCntrBranches') {
        if (oGbThis.lIsSelectAllToCntrBranches) {
          oGbThis.aSelectedToControllingBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllControllingBranches));
        } else {
          oGbThis.aSelectedToControllingBranches = [];
        }
        ManageStandard.resetSiteBranchDataState('TO');
      } else if (sTargetId === 'SelectAllToSiteBranches') {
        if (oGbThis.lIsSelectAllToSiteBranches) {
          oGbThis.aSelectedToSiteBranches = GlobalDomainUtilityService.getSiteBranchesForSelectedControllingBranches(oGbThis.aSelectedToControllingBranches, oGbThis.aGbAllSiteBranches, false);
        } else {
          oGbThis.aSelectedToSiteBranches = [];
        }
      }
    }
  removeClickedBranch(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedBranch(sBranchRowId,sWhichBranchList);
  }
  removeClickedLedger(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedLedger(sBranchRowId, sWhichBranchList);
  }
  removeClickedDivision(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedDivision(sBranchRowId, sWhichBranchList);
  }
  removeClickedZone(sBranchRowId: string, sWhichBranchList: string): void {
    ManageStandard.removeClickedZone(sBranchRowId, sWhichBranchList);
  }

  onClickRunReport(nRunContext: number): void {
    let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
    //alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);

    
      if (nRunContext === 1)
        {     
      
      ManageStandard.getReportResultDataList();
    } 
    else
     {
      ManageStandard.handleCsvExport();
    }
  }
}

ManageStandard = {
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
  removeClickedLedger: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
	 
    if (sWhichBranchList === 'Ledgers') {
      console.log('removeClickedLedger() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedLedgers);
      oGbThis.aSelectedLedgers.splice(nWhichIndexToRemove, 1);
     

      console.log('removeClickedLedger() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedLedgers.length)

    }     
  },
  removeClickedDivision: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
	 
    if (sWhichBranchList === 'Division') {
      console.log('removeClickedDivision() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedDivision.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedDivision);
      oGbThis.aSelectedDivision.splice(nWhichIndexToRemove, 1);
     
      
      oGbThis.aSelectedZone = [];
      oGbThis.aSelectedFromControllingBranches = [];
      oGbThis.aSelectedFromSiteBranches = [];
      oGbThis.lIsSelectAllDivision = false;
      oGbThis.lIsSelectAllZone = false;
      oGbThis.lIsSelectAllFromCntrBranches= false;
      oGbThis.lIsSelectAllFromSiteBranches = false;
      console.log('removeClickedDivision() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedDivision.length)

    }     
  },

  removeClickedZone: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
	 
    if (sWhichBranchList === 'Division') {
      console.log('removeClickedDivision() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedZone.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedZone);
      oGbThis.aSelectedZone.splice(nWhichIndexToRemove, 1);
     
      oGbThis.aSelectedFromControllingBranches = [];
      oGbThis.aSelectedFromSiteBranches = [];
      oGbThis.lIsSelectAllZone = false;
      oGbThis.lIsSelectAllFromCntrBranches= false;
      oGbThis.lIsSelectAllFromSiteBranches = false;
      console.log('removeClickedZone() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedZone.length)

    }     
  },
  removeClickedBranch: function(sBranchRowId: string, sWhichBranchList: string): void {
    let nWhichIndexToRemove: number = -1;
	 
    if (sWhichBranchList === 'FromCntr') {
      console.log('removeClickedBranch() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromControllingBranches);
      oGbThis.aSelectedFromControllingBranches.splice(nWhichIndexToRemove, 1);
      ManageStandard.resetSiteBranchDataState('FROM');
      oGbThis.lIsSelectAllFromCntrBranches= false;
     
      console.log('removeClickedBranch() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

    } else if (sWhichBranchList === 'ToCntr') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToControllingBranches);
      oGbThis.aSelectedToControllingBranches.splice(nWhichIndexToRemove, 1);
      ManageStandard.resetSiteBranchDataState('TO');

    } else if (sWhichBranchList === 'FromSite') {
      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
      oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);
      oGbThis.lIsSelectAllFromSiteBranches = false;
    } else if (sWhichBranchList === 'ToSite') {

      nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToSiteBranches);
      oGbThis.aSelectedToSiteBranches.splice(nWhichIndexToRemove, 1);
    }     
  },
  getIndexOfBranchRowId: function(sBranchRowId: string, aBranchList: any[]): number {
    let nWhichIndexToRemove:number = -1;    
    aBranchList.forEach(function (oBranchData: any, nIndex: number) {
      if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
    });  
    return nWhichIndexToRemove;
  },
 
  getReportResultDataList(): void {
    let nStatusCode: number = 0, 
      sStatusMsg: string = '', aLocalResult: any[] = [], nResultSize: number = 0;
    let sContext: string = 'getGridReportWrapperResult', 
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
		    ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,		  		  
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"GcNo",		  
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
  },  
  
  handleCsvExport(): void {   
    let sContext: string = 'getGridReportWrapperResult', nColumnLen: number = oGbThis.aColumnDefs.length,
      oDataInPackets: GridReportParameters = {
        ReportName: sGbReportName,
        ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
        ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
        ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
        ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
        ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"GcNo",
        ReportResultData: "",
        ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
      };    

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
  },
  getSelectedControllingBranches: function(sWhichBranchType: string): string {
    let sRetValue: string = '', aSelectedBranches: string[] = [];

    if (sWhichBranchType === 'FROM') {  
      oGbThis.aSelectedFromControllingBranches.forEach( function(oBranchData: any, nIndex: number) { 
        aSelectedBranches.push(oBranchData.Code);
      });
    } else {      
      oGbThis.aSelectedToControllingBranches.forEach( function(oBranchData: any, nIndex: number) { 
        aSelectedBranches.push(oBranchData.Code);
      });    
    }
    sRetValue = aSelectedBranches.join();
    console.log(sWhichBranchType + ' , ' + sRetValue);
    return sRetValue;
  },
  getReportSqlParameters: function(): any {
    let aSelectedLedgers: string[] = [],aSelectedBranches: string[] = [],
      oInputParms: any = {
        sToDate: oGbThis.sAsOnDate, 	  
        sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sLedgers:'',
        sBranch:''
        
      };		
	 
      oGbThis.aSelectedLedgers.forEach( function(oLedgersData: any, nIndex: number) {
        aSelectedLedgers.push(oLedgersData.Code);
    }); 
       oInputParms.sLedgers = aSelectedLedgers.join();		// '368437135,100001077,268436502';

       oGbThis.aSelectedFromSiteBranches.forEach( function(oData: any, nIndex: number) {
        aSelectedBranches.push(oData.Code);
    }); 
       oInputParms.sBranch = aSelectedBranches.join();

    return oInputParms;  
  }
}