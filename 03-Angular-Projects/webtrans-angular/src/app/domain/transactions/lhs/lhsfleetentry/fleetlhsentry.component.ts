import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';

let sGbComponentId = 'LGT_FLEET_LHS';           // Lhs Entry and View list both

let oGbThis: any = null;
let sGbLegacySessionId:string = '';
let sGbEntityRowId:string = '';
let oGbLhsEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-fleetlhsentry',
  templateUrl: './fleetlhsentry.component.html',
  styleUrls: ['./fleetlhsentry.component.css']
})
export class FleetLhsentryComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router, 
    public oRestApiService: RestApiService, 
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
  ) { }

  @ViewChildren('BillingParty,FromArea,ToArea,VehicleRtoNo,VehicleVendor,VehicleType,PayableAtBranch,BankName', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  lPageDataLoaded: Promise<boolean>;
  lPageDataLoadCompleted: boolean = false;
  sActiveDataTab: string = 'MainEntry'; 
  sActiveChargeTab: string = 'PurchaseCharges'; 
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData	= this.oLocalStorageService.getSessionData();

  /* Each page will have 'oLhsDataEntity' to 'o<componentid>DataEntity' */
  oAppVariables: any = {}; 
  oAppDataLists: any = {};

  oFleetLhsDataEntity: any = {};
  oFleetLhsEmptyRecords: any = {};    

  /* All data model variables to manage LHS advances data binding to HTML controls/grid */
  nLhsAdvanceActiveRecord: number = 0;
  sExtendedAdvanceDivClass: string = 'grid-form-display-off';
  oAdvanceActiveFormData: any = {};
  aSkipLhsChargesInDisplay: string[] = ['ADV','BAL','TDS'];

  /* All data model variables to manage LHS diesel data binding to HTML controls/grid */
  nLhsDieselActiveRecord: number = 0;
  sExtendedDieselDivClass: string = 'grid-form-display-off';
  oDieselActiveFormData: any = {};
  
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.getFleetLhsEntryPageData();
    });  
  }

  getFleetLhsEntryPageData(): void {        
    let sContext = 'getFleetLhsEntryPageData',
      oDataInPackets:any = { 
        "AppVariableNames":"CHECKGDM_EWAYBILL,IsRouteComp,MaxWeight,PurchaseCntrOnPartyArea,Mkt_Fr_percent_ratio,vech_market_percentage,APPLY_CONTRACTLHS_LAR,LGT_LHS_PRINT_URL,LGT_LHS_ADMIN_ACCESS_CLASS",
        "AppListRefNames": "LR_PAYMENT_TYPES,LHS_STATUS,LHS_ROUTE_STATUS,LHS_DEMAND_STATUS,VEHICLE_OWNER_TYPE,BILL_RECEIPT_TYPES,CHALLEN_TYPE,CHALLAN_DOC_TYPE",
        "EntityRowId": sGbEntityRowId
      };
      let oEmptyRecords: any = {};

      oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
      oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
      oGbThis.sApiCallContext = sContext;

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
        let oRefinedSessionData:  LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();        
        oGbThis.oLogisticSessionData = oRefinedSessionData;

        oGbThis.oFleetLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets["FleetLhsDataEntity"]); 
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
console.log("oGbThis.oFleetLhsDataEntity",oGbThis.oFleetLhsDataEntity)
        oEmptyRecords = JSON.parse(oApiResponse.DataOutPackets["FleetLhsEmptyRecords"]);
        oGbThis.oFleetLhsEmptyRecords["LhsAdvance"] =  JSON.parse(oEmptyRecords.LhsAdvance);
        oGbThis.oFleetLhsEmptyRecords["FleetDieselEntry"] = JSON.parse(oEmptyRecords.FleetDieselEntry);
        
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        oGbThis.lPageDataLoadCompleted = true;
        
        if (oGbThis.oFleetLhsDataEntity.lhsAdvances.length < 1) {
          oGbThis.oAdvanceActiveFormData = oGbThis.oFleetLhsEmptyRecords["LhsAdvance"];
        } else {
          oGbThis.oAdvanceActiveFormData = oGbThis.oFleetLhsDataEntity.lhsAdvances[0];
        }     

        if (oGbThis.oFleetLhsDataEntity.fleetDieselEntries.length < 1) {
          oGbThis.oDieselActiveFormData = oGbThis.oFleetLhsEmptyRecords["FleetDieselEntry"];
        } else {
          oGbThis.oDieselActiveFormData = oGbThis.oFleetLhsDataEntity.fleetDieselEntries[0];
        }
        oGbThis.sDebugInfo = JSON.stringify(oGbThis.oFleetLhsDataEntity.fleetDieselEntries);
        console.log(oGbThis.oFleetLhsDataEntity.fleetDieselEntries.length + ',' + oGbThis.oFleetLhsDataEntity.lhsAdvances.length);
        //oGbThis.setupLhsEnableDisableDataMatrix();

        /* below is not functional is for debug */
        if(sGbEntityRowId=='-1'){
         // oGbThis.oUxMsgService.showUxMessage(MsgType.Info, 'Fleet LHS page skeleton loaded', oGbThis); 
         oGbThis.oUxMsgService.showUxMessage(MsgType.Info, 'Please Enter Data To Create New Fleet LHS Entry ', oGbThis); 

          }
          else{
            oGbThis.oUxMsgService.showUxMessage(MsgType.Info, 'Existing Fleet LHS Entry Loaded On page', oGbThis); 

          }
      });
  }
  onClickBackToLhsFleetViewList(oEvent: any) {
    let sRoutePath: string = "fleetlhsviewlist";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  onClickGoToEntry( sEntityRowId: any) {
    let sRoutePath: string = "fleetlhsentry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls, 
          oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, 
          oGbThis.comboDialogSetupDoneCallBack , oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false,  sLoadMsg: string = '';    
    oGbThis.nComboSetupStage = 2;
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
      let oEmptyFk: ObjectReference = {"Code": "-1", "Text": null};
      switch (sSearchDataConfigId) {
        case 'SelectFleetBillingParty':
          oGbThis.oFleetLhsDataEntity.BillingParty = oEmptyFk;
          break;
        case 'SelectLhsVehicleWithVendorTds':
          oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleRtoNo = oEmptyFk; 
          oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleType = oEmptyFk;  
          oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleVendor = oEmptyFk;  
          oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleNature = oEmptyFk;
  
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFleetLhsDataEntity.lhsFleetHead, 
            'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');
          break;
      }      
    return oPageFkFieldsKeys;
  }
  
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectGenericNonLoginBranch': 
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;    
        break;    

      case 'SelectLhsVehicleWithVendorTds':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';    
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectCommonBankName':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';    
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

      case 'SelectFleetBillingParty':
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.BillingParty.Code = aSelectedRecords[0].Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.BillingParty.Text = aSelectedRecords[0].Text;  

        break;

      case 'SelectFleetFromArea':
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.FromArea.Code = aSelectedRecords[0].Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.FromArea.Text = aSelectedRecords[0].Text;  
        break;
  
      case 'SelectFleetToArea':
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.ToArea.Code = aSelectedRecords[0].Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.ToArea.Text = aSelectedRecords[0].Text;  
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.DestinationCity.Code = aSelectedRecords[0].City_Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.DestinationCity.Text = aSelectedRecords[0].City_Text;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.TripDistance = parseFloat('2.2');
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.ToAreaCityDistance = 
          oGbThis.oFleetLhsDataEntity.lhsFleetHead.DestinationCity.Text + ' ' + oGbThis.oFleetLhsDataEntity.lhsFleetHead.TripDistance +  ' km';
        break;
  
      case 'SelectGenericNonLoginBranch':
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Text = aSelectedRecords[0].Text;
        break;        
        
      case 'SelectLhsVehicleWithVendorTds':
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;

        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleNature.Code = aSelectedRecords[0].VehicleNature_Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleNature.Text = aSelectedRecords[0].VehicleNature_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFleetLhsDataEntity.lhsFleetHead, 'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');

        /*
          oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle = (aSelectedRecords[0].VehicleNature_Text === 'ATTACHED') ? true : false;
          //console.log('Is attached vehicle ' + oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle);
          //console.log("Vendor Is Attached vehicle / TDS % = " + ((aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0));
          oGbThis.oLhsDataEntity.lhsHead.TdsPercentage = (aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0;
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');
          lCallGstApi = true;
        */
        break;

      case 'SelectCommonVehicleVendor':
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleVendor.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectCommonVehicleType':
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oFleetLhsDataEntity.lhsFleetHead.VehicleType.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonBankName':
        oGbThis.oAdvanceActiveFormData.BankName.Code = aSelectedRecords[0].Code;  
        oGbThis.oAdvanceActiveFormData.BankName.Text = aSelectedRecords[0].Text;  
        break;                  
  
      default:
    }    
  }

  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  } 

  onChargesTabClick(oEvent: any) {
    oGbThis.sActiveChargeTab = oEvent.target.id;
    console.log('Active tab ' + oGbThis.sActiveChargeTab + ' ' + oEvent.target.id);
  }

  /* Centralized form change event for all controls on screen */
  onFormChangeEvent(oEvent: any) {
    let sTargetId: string = oEvent.target.id, oTargetObject: HTMLElement = oEvent.target as HTMLElement, 
        sFormId: string = undefined, lIsKendoJqCombobox: boolean = (oEvent.target.role === 'combobox') ? true : false;

    /* Get form id of form control changed by user from div elegement attribute set in HTML page */
    if (typeof(sTargetId) === 'string') {
      sFormId = $(oTargetObject).closest("div[data-x-formid^='id']").attr('data-x-formid');
      if (sFormId) { sFormId = sFormId.split(':')[1]; }      
      oGbThis.setupDbActionFlags(sTargetId, sFormId);
    }
    //console.log(`target id, form id, target name, targer role, Is Kendo Jq Combobox '${sTargetId}', ${sFormId}, ${oEvent.target.name}, ${lIsKendoJqCombobox}`);     
  }

  setupDbActionFlags(sTargetId: string, sFormId: string): void {
    let oDataRecord: any = {}, nChargeIndexNo: number = 0, nDbAction: number = 0;
    if ((sFormId === undefined) || (sFormId === null)) { return; }

    switch (sFormId) {
      case 'lhsFleetHead':
        oDataRecord = oGbThis.oFleetLhsDataEntity.lhsFleetHead;
        break;

      case 'fleetDieselEntries':
          oDataRecord = oGbThis.oFleetLhsDataEntity.fleetDieselEntries[oGbThis.nLhsDieselActiveRecord];
          break;   

      case 'lhsAdvances':
        oDataRecord = oGbThis.oFleetLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord];
        break;

      case 'lhsCharges':
        nChargeIndexNo = parseInt(sTargetId.split('-')[0]);
        oDataRecord = oGbThis.oFleetLhsDataEntity.lhsCharges[nChargeIndexNo];
        break;  

      case 'lrCharges':
        nChargeIndexNo = parseInt(sTargetId.split('-')[0]);
        oDataRecord = oGbThis.oFleetLhsDataEntity.lrCharges[nChargeIndexNo];
        break;                 
    }

    nDbAction = oDataRecord.DataState.DBAction;
    //console.log(`Current DB action flag for this data record is  ${sFormId} = ${nDbAction}`);
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oDataRecord); 
    nDbAction = oDataRecord.DataState.DBAction;
    //console.log(`Post DB action flag for this data record is  ${sFormId} = ${nDbAction}`);
  }


  onAdvanceRowClick(nAdvanceRowNo: number) {    
    oGbThis.nLhsAdvanceActiveRecord = nAdvanceRowNo;
    oGbThis.oAdvanceActiveFormData = oGbThis.oFleetLhsDataEntity.lhsAdvances[nAdvanceRowNo];

    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  }

  onAdvanceNewClick(oEvent: any) {
    let oAdvanceRecord: any = JSON.parse(JSON.stringify(oGbThis.oFleetLhsEmptyRecords["LhsAdvance"])), 
      nNoOfAdvanceRecords: number = 0, nNewRecordIndex: number = 0;
    
    /* This display new record in advance grid controls via Angular two way binding */  
    oGbThis.oFleetLhsDataEntity.lhsAdvances.push(oAdvanceRecord);      
   
    nNoOfAdvanceRecords = oGbThis.oFleetLhsDataEntity.lhsAdvances.length;
    nNewRecordIndex = nNoOfAdvanceRecords - 1;
    oGbThis.nLhsAdvanceActiveRecord = nNewRecordIndex;
    oGbThis.oFleetLhsDataEntity.lhsAdvances[nNewRecordIndex].AdvanceIndexNo = nNewRecordIndex;

    /* This display new data in advance form controls via Angular two way binding */  
    oGbThis.oAdvanceActiveFormData = oGbThis.oFleetLhsDataEntity.lhsAdvances[nNewRecordIndex];
    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  }
  
  onDieselRowClick(nDieselRowNo: number) {      
    oGbThis.nLhsDieselActiveRecord = nDieselRowNo;
    oGbThis.oDieselActiveFormData = oGbThis.oFleetLhsDataEntity.fleetDieselEntries[nDieselRowNo];

    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  }
  
  onDieselNewClick(oEvent: any) {
    let oDieselEntryRecord: any = JSON.parse(JSON.stringify(oGbThis.oFleetLhsEmptyRecords["FleetDieselEntry"])), 
      nNoOfDieselEntryRecords: number = 0, nNewRecordIndex: number = 0;
    
    /* This display new record in advance grid controls via Angular two way binding */  
    oGbThis.oFleetLhsDataEntity.fleetDieselEntries.push(oDieselEntryRecord);      
   
    nNoOfDieselEntryRecords = oGbThis.oFleetLhsDataEntity.fleetDieselEntries.length;
    nNewRecordIndex = nNoOfDieselEntryRecords - 1;
    oGbThis.nLhsDieselActiveRecord = nNewRecordIndex;
    oGbThis.oFleetLhsDataEntity.fleetDieselEntries[nNewRecordIndex].DieselIndexNo = nNewRecordIndex;

    /* This display new data in advance form controls via Angular two way binding */  
    oGbThis.oDieselActiveFormData = oGbThis.oFleetLhsDataEntity.fleetDieselEntries[nNewRecordIndex];
    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  }  

  ngDoCheck() {    
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {             
      oGbThis.sExtendedAdvanceDivClass = (oGbThis.oFleetLhsDataEntity.lhsAdvances.length > 0) ? '' : 'grid-form-display-off';
      oGbThis.sExtendedDieselDivClass = (oGbThis.oFleetLhsDataEntity.fleetDieselEntries.length > 0) ? '' : 'grid-form-display-off';
    }
  }

  // fleetLhsEntryInvokeSaveApi(oEvent: any): void {  
  //   let sContext: string = 'saveFleetLhsEntityGraph', sUserEntryFleetLhsEntity:string = JSON.stringify(oGbThis.oFleetLhsDataEntity), 
  //       oDataInPackets:any = { "saveFleetLhsEntity": sUserEntryFleetLhsEntity }; 

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
  //     alert('ok save response has came to UI');
  //   });    
  // }
  fleetLhsEntryInvokeSaveApi1(oEvent: any): void {  
    if (!confirm('Are you sure you want to save entry?')) {
      return; 
    }
    let sContext: string = 'saveFleetLhsEntityGraph', 
        sUserEntryFleetLhsEntity: string = JSON.stringify(oGbThis.oFleetLhsDataEntity), 
        oDataInPackets: any = { "saveFleetLhsEntity": sUserEntryFleetLhsEntity }; 
  
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
  
      if (oApiResponse.Result < 0) {
        console.error(oApiResponse.ErrorMsg);
        const statusMessage = oApiResponse.DataOutPackets?.StatusMsg || "An unexpected error occurred.";
       // ManageMsgPanel.showScreenMessage('error', statusMessage, oGbThis);
       oGbThis.oUxMsgService.showUxMessage(MsgType.Info, statusMessage, oGbThis); 

        return;
      }
  
      console.log("Fleet LHS Save Response:", oApiResponse);
      oGbThis.oFleetLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
      const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
      const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
   console.log("oGbThis.oFleetLhsDataEntity",oGbThis.oFleetLhsDataEntity)
      // ✅ Open info dialog just like in creditRecovery
      oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
        .afterClosed().subscribe(() => {
          if (sGbEntityRowId == '-1') {
            //ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            oGbThis.oUxMsgService.showUxMessage(MsgType.Info, statusMessage, oGbThis); 

            oGbThis.onClickGoToEntry('-1');
          } else {
          //  ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            oGbThis.oUxMsgService.showUxMessage(MsgType.Info, statusMessage, oGbThis); 

            oGbThis.onClickGoToEntry(updatedrowid);
          }
        });
    });    
  }
  isSubmitting: boolean = false;

  fleetLhsEntryInvokeSaveApi(oEvent: any): void {  
    if (this.isSubmitting) {
      return;
    }
  
    this.isSubmitting = true;
  
    const invalidField = oGbThis.ManageFleetPresaveValidation();
    if (invalidField !== "") {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Error, invalidField, oGbThis);
      this.isSubmitting = false;
      return;
    }
  
    if (!confirm('Are you sure you want to save entry?')) {
      this.isSubmitting = false;
      return;
    }
  
    let sContext: string = 'saveFleetLhsEntityGraph', 
        sUserEntryFleetLhsEntity: string = JSON.stringify(oGbThis.oFleetLhsDataEntity), 
        oDataInPackets: any = { "saveFleetLhsEntity": sUserEntryFleetLhsEntity }; 
  
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
  
      if (oApiResponse.Result < 0) {
        console.error(oApiResponse.ErrorMsg);
        const statusMessage = oApiResponse.DataOutPackets?.StatusMsg || "An unexpected error occurred.";
        oGbThis.oUxMsgService.showUxMessage(MsgType.Info, statusMessage, oGbThis);
        this.isSubmitting = false;
        return;
      }
  
      console.log("Fleet LHS Save Response:", oApiResponse);
      oGbThis.oFleetLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
      const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
      const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
  
      oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
        .afterClosed().subscribe(() => {
          oGbThis.oUxMsgService.showUxMessage(MsgType.Info, statusMessage, oGbThis);
  
          if (sGbEntityRowId == '-1') {
            oGbThis.onClickGoToEntry('-1');
          } else {
            oGbThis.onClickGoToEntry(updatedrowid);
          }
        });
  
      this.isSubmitting = false;
    });
  }
  
  ManageFleetPresaveValidation(): string {
    let msg = "";
  
    const lhsFleetHead = oGbThis.oFleetLhsDataEntity.lhsFleetHead;
  //Validate BillingParty 
  if (!lhsFleetHead.BillingParty?.Text || lhsFleetHead.BillingParty.Text.trim() === "") {
    msg += "Please select Customer. ";
  }
  
     // Validate Pay Type
     if (!lhsFleetHead.PayType?.Code || lhsFleetHead.PayType.Code === "-1") {
      msg += "Please select Pay Type. ";
    }
    // Validate Vehicle RTO No
    if (!lhsFleetHead.VehicleRtoNo?.Text || lhsFleetHead.VehicleRtoNo.Text.trim() === "") {
      msg += "Please select Vehicle RTO No. ";
    }
  
     // ValidateFromArea
     if (!lhsFleetHead.FromArea?.Text || lhsFleetHead.FromArea.Text.trim() === "") {
      msg += "Please select From Area. ";
    }
      // ValidateFromArea
      if (!lhsFleetHead.ToArea?.Text || lhsFleetHead.ToArea.Text.trim() === "") {
        msg += "Please select To Area. ";
      }

    // Validate Vehicle Type
    if (!lhsFleetHead.VehicleType?.Text || lhsFleetHead.VehicleType.Text.trim() === "") {
      msg += "Please select Vehicle Type. ";
    }
  // //FromArea
  // if (!lhsFleetHead.FromArea?.Text || lhsFleetHead.VehicleType.FromArea.trim() === "") {
  //   msg += "Please select From Area . ";
  // }
  //  //ToArea
  //  if (!lhsFleetHead.ToArea?.Text || lhsFleetHead.VehicleType.ToArea.trim() === "") {
  //   msg += "Please select To Area . ";
  // }
    return msg.trim();
  }
  
  

}
