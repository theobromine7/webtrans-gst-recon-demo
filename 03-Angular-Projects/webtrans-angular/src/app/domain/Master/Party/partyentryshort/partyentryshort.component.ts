import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, Inject } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';


let sGbComponentId = 'LGT_PARTY_MASTER';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-partyentryshort',
  templateUrl: './partyentryshort.component.html',
  styleUrls: ['./partyentryshort.component.css']
})
export class PartyentryshortComponent implements OnInit {

  isEditMode: boolean = false;
 
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    
    public dialogRef: MatDialogRef<PartyentryshortComponent>,
    @Inject(MAT_DIALOG_DATA) public data: any )

   {
    // Retrieve data passed from the opening component

    this.oDataEntity = data.oDataEntity;
    this.oAppDataLists = data.oAppDataLists;
    this.fieldToUpdate = data.fieldToUpdate;
  } 
 
   @ViewChildren('CustBranch,partyMasterArea,CityId,AddressCountryId,AddressStateId,AddressDistrictId,Region', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

   oDataEntity: any = {};
   oDataEntityWithNewEntryData: any = {};
   AddresDetailRecord: any = {};
   sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
   sUxMsgDetail: string = ''; sUxMsgHead: string = '';
   oAppVariables: any = {};
   oAppDataLists: any = {};  
   sDebugInfo: string = '';
   lPageDataLoaded: Promise<boolean>;
   nComboSetupStage: number = 0;
   oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
   oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
   Currentdatetime: string = '';
   fieldToUpdate: string;
 
   ngOnInit(): void {
 
     oGbThis = this;
     oGbThis.oActivatedRoute.queryParams.subscribe(params => {
       sGbEntityRowId ='-1';  // params['EntityRowId']; 
     });
  
     oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
     oGbThis.getPMEntryPageData();  
    
    }

    getPMEntryPageData(): void { 
      let lReadyToCallApi = false, sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "ACCOUNT_TYPES,OBJECT_STATUS",
        "EntityRowId": sGbEntityRowId
      };

      oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;
  
      oGbThis.oRestApiService.getPostApiResponse('LGT_PARTY_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {
        console.log("API Response:", oApiResponse);
        console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
        console.log("DropdownList:", oApiResponse.DataOutPackets["DropdownList"]);
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';
  
        let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
        oGbThis.oLogisticSessionData = oRefinedSessionData;
  
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);  
        oGbThis.AddresDetailRecord = oApiResponse.DataOutPackets["AddressEmptyRecord"];

        console.log("AppVariables", oGbThis.oDataEntity);
        console.log("DropdownList", oGbThis.AddresDetailRecord);
        console.log("DataEntity", oGbThis.oDataEntity);
        console.log("AddressEmptyRecord", oGbThis.AddresDetailRecord);
  
        oGbThis.lPageDataLoaded = Promise.resolve(true);
  
        if (sGbEntityRowId == '-1') {
  
          oGbThis.oDataEntity.partyMaster.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.partyMaster.CreateDate = oGbThis.Currentdatetime;
          oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIp;
          oGbThis.oDataEntity.partyMaster.CustBusAcc.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;

  
          const status = oGbThis.oAppDataLists.OBJECT_STATUS.find(option => option.Text === 'Active');
          if (status) {
            oGbThis.oDataEntity.partyMaster.BcStatus.Code = status.Code;
          } 

          const acType = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(option => option.Text === 'Supplier/Walk-In');
          if (acType) {
            oGbThis.oDataEntity.partyMaster.BcType.Code = acType.Code;
          } 

          if (oGbThis.oLogisticSessionData && oGbThis.oLogisticSessionData.LoginBranch) { 
            oGbThis.oDataEntity.partyMaster.BusCustBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
            oGbThis.oDataEntity.partyMaster.BusCustBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
          } 
        }               
        oGbThis.lPageDataLoaded = Promise.resolve(true);
      }); 
    }             
             
     
  onCloseClickParty(): void {
    this.dialogRef.close();
  }
  
  processcnEnableDisableDataMatrix(controlId: string): boolean {
    // Example: Disable the PartyType if a certain condition is met
    // if (controlId === 'PartyType' && this.oDataEntity.partyMaster.BcType.Code === 'some_predefined_code') {
    //   return true;
    // }
    return false; // Default to not disabled
  }
  

  onPartyApplistDropchange(type: string): void {
    console.log(`Dropdown changed in PartyEntryShortComponent: ${type}`);
    // Example: Update the Text property based on the selected Code for dropdowns
    if (type === 'ACCOUNT_TYPES' && this.oAppDataLists && this.oAppDataLists.ACCOUNT_TYPES) {
      const selectedOption = this.oAppDataLists.ACCOUNT_TYPES.find(option => option.Code === this.oDataEntity.partyMaster.BcType.Code);
      if (selectedOption) {
        this.oDataEntity.partyMaster.BcType.Text = selectedOption.Text;
      }
    }
    if (type === 'OBJECT_STATUS' && this.oAppDataLists && this.oAppDataLists.OBJECT_STATUS) {
      const selectedOption = this.oAppDataLists.OBJECT_STATUS.find(option => option.Code === this.oDataEntity.partyMaster.BcStatus.Code);
      if (selectedOption) {
        this.oDataEntity.partyMaster.BcStatus.Text = selectedOption.Text;
      }
    }
  }
  
   ///combo//
   ngAfterViewChecked() {
     if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
       console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
       oGbThis.nComboSetupStage = 1;
       oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
         oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
         oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
     }
   } 
 
   comboDialogSetupDoneCallBack(): void {
     let sLoadMsg: string = '';
 
     oGbThis.nComboSetupStage = 2;
 
     $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
     $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
 
     if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partyMaster)) {
       sLoadMsg = "Please enter data to create new entry";
 
     }
     else {
       sLoadMsg = "Selected record is open, data can be modified and saved";
     }
     ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
   }
 
   comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
     let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
 
     switch (oSearchDataSpec.ConfigId) {
       case 'SelectVendorForVehicle':
         break;
       case 'SelectBranchForPartyMaster':
         break;
       case 'SelectAreaForPartyMaster':
         break;
       case 'SelectFromCity':
 
         break;
       case 'SelectDistrictForParty_Master':
 
         break;
       case 'SelectStateLocationMaster':
 
         break;
 
       case 'SelectCountryForParty_Master':
 
         break;
 
       case 'SelectRegionForParty_Master':
         break;
     
       case 'SelectCustomerForPartyMaster':
         oSearchDataSpec.CustomSearchParms['LoginUserid'] = oSessionData.LoginUser.Code;
 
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
     
       case 'SelectAreaForPartyMaster':
         oGbThis.oDataEntity.partyAddress[0].AddressAreaId.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyAddress[0].AddressAreaId.Text = aSelectedRecords[0].Text;
 
         oGbThis.oDataEntity.partyAddress[0].CityId.Code = aSelectedRecords[0].city_Code;
         oGbThis.oDataEntity.partyAddress[0].CityId.Text = aSelectedRecords[0].cityname_Text;
 
         oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Code = aSelectedRecords[0].district_Code;
         oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Text = aSelectedRecords[0].districtname_Text;
 
         oGbThis.oDataEntity.partyAddress[0].AddressStateId.Code = aSelectedRecords[0].state_Code;
         oGbThis.oDataEntity.partyAddress[0].AddressStateId.Text = aSelectedRecords[0].state_Text;
 
         oGbThis.oDataEntity.partyAddress[0].AddressCountryId.Code = aSelectedRecords[0].country_Code;
         oGbThis.oDataEntity.partyAddress[0].AddressCountryId.Text = aSelectedRecords[0].country_Text;
      
         sShowInDebug = JSON.stringify(oGbThis.oDataEntity.partyAddress[0]?.CityId);
 
         oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyAddress[0], 'CityId,AddressDistrictId,AddressStateId,AddressCountryId', 'CityId,AddressDistrictId,AddressStateId,AddressCountryId');
 
 
         sComboTargetId = 'partyMasterArea';
         break;
       case 'SelectFromCity':
         oGbThis.oDataEntity.partyAddress[0].CityId.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyAddress[0].CityId.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'CityId';
         break;
       case 'SelectStateLocationMaster':
         oGbThis.oDataEntity.partyAddress[0].AddressStateId.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyAddress[0].AddressStateId.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'AddressStateId';
         break;
       case 'SelectDistrictForParty_Master':
         oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'AddressDistrictId';
         break;
       case 'SelectCountryForParty_Master':
         oGbThis.oDataEntity.partyAddress[0].AddressCountryId.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyAddress[0].AddressCountryId.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'AddressCountryId';
         break;
 
       case 'SelectRegionForParty_Master':
         oGbThis.oDataEntity.partyAddress[0].RegionId.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyAddress[0].RegionId.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'Region';
         break;

       case 'SelectBillingAddress_ForPartyMaster':
         oGbThis.oDataEntity.partyMaster.BillingAddress.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyMaster.BillingAddress.Text = aSelectedRecords[0].Text;
         // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
         sComboTargetId = 'BillAddress';
         break;
     
       case 'SelectLedgerForParty_Master':
         oGbThis.oDataEntity.partyMaster.BusCustLedger.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyMaster.BusCustLedger.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'CustLedger';
         break;
       case 'SelectBillingStationForPartyMaster':
         oGbThis.oDataEntity.partyMaster.BillingStationBranch.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyMaster.BillingStationBranch.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'BillingStation';
         break;
 
       case 'SelectCustomerForPartyMaster':
         oGbThis.oDataEntity.partyMaster.PartyBelongsToCustomer.Code = aSelectedRecords[0].Code;
         oGbThis.oDataEntity.partyMaster.PartyBelongsToCustomer.Text = aSelectedRecords[0].Text;
         sComboTargetId = 'PartyBelongsToCustomer';
         break;      
         
       default:
     }

     if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
     oGbThis.addDebugInfo(sShowInDebug);
 
   }
 
   comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
     let oPageFkFieldsKeys: any = {};  
     let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
 
     switch (sSearchDataConfigId) {
       case 'SelectBranchForPartyMaster':
         oGbThis.oDataEntity.partyMaster.BusCustBranch = oEmptyFk;
         sFieldName = 'CustBranch';
         break;
       case 'SelectRegionForParty_Master':
         oGbThis.oDataEntity.partyAddress[0].RegionId = oEmptyFk;
         sFieldName = 'Region';
         break; 
       
    
       case 'SelectLedgerForParty_Master':
         oGbThis.oDataEntity.partyMaster.BusCustLedger = oEmptyFk;
         sFieldName = 'CustLedger';
         break;
       case 'SelectBillingStationForPartyMaster':
         oGbThis.oDataEntity.partyMaster.BillingStationBranch = oEmptyFk;
         sFieldName = 'BillingStation';
         break;
       case 'SelectCustomerForPartyMaster':
         oGbThis.oDataEntity.partyMaster.PartyBelongsToCustomer = oEmptyFk;
         sFieldName = 'PartyBelongsToCustomer';
         break;
     
       case 'SelectFromCity':
         oGbThis.oDataEntity.partyAddress[0].CityId = oEmptyFk;
         sFieldName = 'City';
         break;
       case 'SelectDistrictForParty_Master':
         oGbThis.oDataEntity.partyAddress[0].AddressDistrictId = oEmptyFk;
         sFieldName = 'AddressDistrictId';
         break;
 
       case 'SelectStateLocationMaster':
         oGbThis.oDataEntity.partyAddress[0].AddressStateId = oEmptyFk;
         sFieldName = 'AddressStateId';
         break;
 
       case 'SelectCountryForParty_Master':
 
         oGbThis.oDataEntity.partyAddress[0].AddressCountryId = oEmptyFk;
         sFieldName = 'AddressCountryId';
 
         break;
 
       case 'SelectAreaForPartyMaster':
         oGbThis.oDataEntity.partyAddress[0].AddressAreaId = oEmptyFk;
         oGbThis.oDataEntity.partyAddress[0].CityId = oEmptyFk;
         oGbThis.oDataEntity.partyAddress[0].AddressDistrictId = oEmptyFk;
         oGbThis.oDataEntity.partyAddress[0].AddressStateId = oEmptyFk;
         oGbThis.oDataEntity.partyAddress[0].AddressCountryId = oEmptyFk;
         sFieldName = 'partyMasterArea';
         break;
 
       default:
     }
 
 
     return oPageFkFieldsKeys;
   } 
  
 
   onFormChangeEvent(oEvent: any) {
   }
  
 
   addDebugInfo(sDebugText: string) {
     oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
   }
   
 
   isSubmitting: boolean = false;

   SaveEntity(): void {
      if (oGbThis.isSubmitting) {
       return;
     }
     oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIP;
     oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIP;
 
     let sUserEntryPartyEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
       oDataInPackets: any = { DataEntity: sUserEntryPartyEntityGraph },
       sContext = "saveEntityGraph";
 
     const invalidField = oGbThis.validateForm();
     if (invalidField) {
       oGbThis.isSubmitting = false;
       ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}`);
 
       return;
     }
 
     if (confirm('Are you sure you want to Save Entry?')) {
       oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
         if (oApiResponse.Result < 0) {
           console.error(oApiResponse.ErrorMsg);
           ManageMsgPanel.showScreenMessage('error', oApiResponse.DataOutPackets["StatusMsg"] + '' + oApiResponse.ErrorMsg, 'head');
 
 
         } else {
           console.log("datapass", oApiResponse);
           oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
           oGbThis.oDataEntityWithNewEntryData = JSON.parse(oApiResponse.DataOutPackets['DataEntityWithNewEntryData']);

           const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
           const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
           console.log('Data saved successfully:', oApiResponse.DataOutPackets);
 
          // let sRoutePath: string = "/App/consignment-entry";
           oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
             .afterClosed().subscribe(() => {
               if (sGbEntityRowId > '0') {
                 sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];              
               } 
           
             });
             
            oGbThis.dialogRef.close({
              newPartySaved: true,
              Cust_Code: oGbThis.oDataEntityWithNewEntryData.partyMaster.RowId, 
              Cust_Text: oGbThis.oDataEntityWithNewEntryData.partyMaster.CustName,
              statusMessage: oApiResponse.DataOutPackets["StatusMsg"],
              fieldToUpdate: this.fieldToUpdate
            });
           console.log('Data saved successfully:', oApiResponse.DataOutPackets);
           console.log('New Party Data', oGbThis.oDataEntityWithNewEntryData);

         }
         oGbThis.isSubmitting = false;
       });
     }
     else {
       oGbThis.isSubmitting = false;
     }
   }  

   onApplistDropchange(dp: string) {
     switch (dp) {
 
       case 'ACCOUNT_TYPES':
         const ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(
           (option) => option.Code === oGbThis.oDataEntity.partyMaster.BcType.Code
         );
         if (ACCOUNT_TYPES) {
           oGbThis.oDataEntity.partyMaster.BcType.Text = ACCOUNT_TYPES.Text;
         }
         console.log('Party Type ', oGbThis.oDataEntity.partyMaster.BcType.Code, oGbThis.oDataEntity.partyMaster.BcType.Text);
         break;
        
         case 'OBJECT_STATUS':
          const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
            (option) => option.Code === oGbThis.oDataEntity.partyMaster.BcStatus.Code
          );
          if (OBJECT_STATUS) {
            oGbThis.oDataEntity.partyMaster.BcStatus.Text = OBJECT_STATUS.Text;
          }

         break; 
       default:
     }
   } 
   
   validateForm(): string | null {
    const requiredFields = [
      { value: this.oDataEntity.partyMaster.CustName, name: 'Party Name' },
      { value: this.oDataEntity.partyAddress[0]?.AddressAreaId.Text, name: 'Area' },
      { value: this.oDataEntity.partyAddress[0]?.CityId.Text, name: 'City' },
      { value: this.oDataEntity.partyAddress[0]?.AddressStateId.Text, name: 'State' }
    ];

    for (const field of requiredFields) {
      if (field.value === null || field.value === undefined || (typeof field.value === 'string' && field.value.trim() === '')) {
        return field.name;
      }

    }    
    return null; 
  }
   
 } 
 ManageMsgPanel = {
   showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
     if (page === 'detail') {
       oGbThis.sUxMsgMode_detail = sMsgType;
       oGbThis.sUxMsgDetail = sMsg;
     } else {
       oGbThis.sUxMsgMode_head = sMsgType;
       oGbThis.sUxMsgHead = sMsg;
     }
   }
 };