import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';

import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';

let sGbComponentId = 'LGT_LHS';   // LHS Entry and View list both
let oGbThis: any = null;
let ManageLhsType: any = {};

const DEFAULT_LHS_TYPE_REFTEXT: string = 'REGULAR_LHS';
const FLEET_LHS_TYPE_REFTEXT: string = 'FLEET_LHS';
declare var bootstrap: any; // add this at the top if you're using Bootstrap 5 JS
@Component({
  selector: 'app-lhsadvance-list',
  templateUrl: './lhsadvance-list.component.html',
  styleUrls: ['./lhsadvance-list.component.css']
})
export class LhsadvanceListComponent implements OnInit {

  constructor(
      private oActivatedRoute: ActivatedRoute,
      private oRouter: Router, 
      public oRestApiService: RestApiService, 
      public oRafaiOrmWrapper: RafaiOrmWrapper,
      private oComboDialogService: ComboDialogService,
      private oRenderer: Renderer2,
      private oManageClientData: ManageClientData,
      private oLocalStorageService: LocalStorageService    
    ) { }
  
    sGbLegacySessionId:string = '';
    lPageDataLoaded: Promise<boolean>;
    sDebugInfo: string = '';
    sGbEntityRowId:string = '-1';
    lIsShowOpenLhsList: boolean = true;
    sUmbrellaSearchText: string = '';
    lIsProcessEnterKey: boolean = true;
    nNoOfLhsEntriedLoaded: number = 0;
    oLhsList: any[] = [];
    fromDate: string = '';
    toDate: string = '';
    oAppVariables: any = {}; 
    oAppDataLists: any = {};  
  
    aAllowedLhsTypes: AppDropdownListElement[] = [];
    sDisplayStateOfLhsTypeOptions: string = '';
    sSelectedLhsType: string = '';
    sLhsTypeButtonText: string = '';  
  
    ngOnInit(): void {
      oGbThis = this;
      const today = new Date();
      const sevenDaysAgo = new Date();
      sevenDaysAgo.setDate(today.getDate() - 7);
  
      // Format as 'yyyy-MM-dd'
      const formatDate = (date: Date): string => {
        const year = date.getFullYear();
        const month = (date.getMonth() + 1).toString().padStart(2, '0'); // months are 0-indexed
        const day = date.getDate().toString().padStart(2, '0');
        return `${year}-${month}-${day}`;
      };
  
      this.toDate = formatDate(today);
      this.fromDate = formatDate(sevenDaysAgo);
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      });
  
      oGbThis.getLhsListData(true);
    }
  
    ngAfterViewChecked() {
      if (oGbThis.lIsShowOpenLhsList) {
          $('#OpenLhsViewList').removeClass('add-pointer');
          $('#ClosedLhsViewList').addClass('add-pointer');
      } else {
          $('#OpenLhsViewList').addClass('add-pointer');
          $('#ClosedLhsViewList').removeClass('add-pointer');
      }        
    }
  
    onClickTab(oEvent: any) {
      let lReloadLhsViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     
  
      if ( (sClickedTabId === 'OpenLhsViewList') && (!oGbThis.lIsShowOpenLhsList) ) {
        lReloadLhsViewList = true;
      } else if ( (oEvent.target.id !== 'OpenLhsViewList') && (oGbThis.lIsShowOpenLhsList) ) {
        lReloadLhsViewList = true;
      }
  
      oGbThis.lIsShowOpenLhsList = (oEvent.target.id === 'OpenLhsViewList') ? true : false;    
      if (lReloadLhsViewList) {
        oGbThis.oLhsList = [];
        oGbThis.getLhsListData(false);
      }
    }
  
    onSearchLhsEntries(oEvent: any) {
      oGbThis.lIsProcessEnterKey = false;
      oGbThis.getLhsListData(false);
    }
    onClickGoToLhsEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "LhsAdvance";
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
    onClickGoToLhsEntry1(oEvent: any, sEntityRowId: string, sLhsTypeRowIdOrRefText: string) {
      let sCommonRoutePath: string = "LhsEntry", sFleetLhsPath: string = 'LhsFleetEntry', 
        sLhsRefTypeParm: string = (sEntityRowId !== '-1') ? ManageLhsType.getLhsTypeRefTextFromCode(sLhsTypeRowIdOrRefText) : sLhsTypeRowIdOrRefText,
        lIsCommonLhsPage: boolean = (sLhsRefTypeParm === FLEET_LHS_TYPE_REFTEXT) ? false : true;
  
      /*
      Pradeep - 03-03-2025 code as below to be added after FTL page is ready as common page for Regular and FTL
       console.log('aAllowedLhsTypes.length, sEntityRowId, lIsCommonLhsPage, sLhsRefTypeParm ' 
        + oGbThis.aAllowedLhsTypes.length + ',' + sEntityRowId + ',' + lIsCommonLhsPage + ',' + sLhsRefTypeParm); 
      a) below in this page 
         if (lIsCommonLhsPage) { open regular page with REGULAR/FTL as parm } else { open fleet page }
      b) LHS regular page to be changed to handle additional paramter
      */
      oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling :null}
      );
    }
  
    getLhsListData(lIsPageLoadApiCall: boolean): void {        
      let lReadyToCallApi = false, sContext = 'getLhsListAdvance', 
        oInputParms: any = { 
          "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
          "lIsShowOpenLhsList": oGbThis.lIsShowOpenLhsList.toString(),
          "lIsPageLoadApiCall": (lIsPageLoadApiCall ? 'true' : 'false'),
          "fromDate": oGbThis.fromDate,  // make sure this is in yyyy-MM-dd format
          "toDate": oGbThis.toDate       // make sure this is in yyyy-MM-dd format
        },  
        oDataInPackets: any = { "LhsViewListSearchParms" : JSON.stringify(oInputParms)  };
    
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
        let aLhsList: any[] = JSON.parse(oApiResponse.DataOutPackets["LhsViewListResult"]);
        oGbThis.oLhsList = aLhsList;
        oGbThis.lIsProcessEnterKey = true;
       
        oGbThis.addDebugInfo(JSON.stringify(oGbThis.oLhsList));
        oGbThis.nNoOfLhsEntriedLoaded = oGbThis.oLhsList.length;
        if (lIsPageLoadApiCall) {
          oGbThis.lPageDataLoaded = Promise.resolve(true);
          oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
          oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
          ManageLhsType.setup();
        }
      }); 
    }
     selectedLat: number = 0;
    selectedLng: number = 0;
  openMapModal(lat: number, lng: number): void {
    this.selectedLat = lat;
    this.selectedLng = lng;
  
    const modalEl = document.getElementById('mapModal');
    if (modalEl) {
      const modal = new bootstrap.Modal(modalEl);
      modal.show();
    }
  }
    addDebugInfo(sDebugText: string) {      
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
    }
  
    onChangeLhsType(oEvent: any) {
      ManageLhsType.onChangeLhsType(oGbThis.sSelectedLhsType);
    }
  }
  
  // ManageLhsType.setup()
  ManageLhsType = {
    setup: function(): void {  
      let sAppVarValue:string = oGbThis.oAppVariables['LGT_VIEWLIST_ADDLHS_OPTIONS'], 
        aLhsTypesInAppVar: string[] = (sAppVarValue) ? sAppVarValue.split(',') : [],
        aAllLhsTypes: AppDropdownListElement[] = oGbThis.oAppDataLists['LHS_TYPE'];      
      
      oGbThis.aAllowedLhsTypes = [];
  
      /* Pradeep 02-02-2025 Boundary condition check/provision
         We are going to have common LHS page for Regular and FTL type of LHS in near future So make sure if app var not 
         set or only regular LHS used i.e. FTL and Fleet not used by customer then also 'REGULAR_LHS' sent as LHS type 
         parm to common LHS Entry page
      */
      if ([0,1].indexOf(aLhsTypesInAppVar.length) > -1) {
        oGbThis.sDisplayStateOfLhsTypeOptions = 'hideAllowedLhsTypeOptions'
        oGbThis.sSelectedLhsType = DEFAULT_LHS_TYPE_REFTEXT;
        oGbThis.sLhsTypeButtonText = '';  
      } else {
        oGbThis.sDisplayStateOfLhsTypeOptions = 'showAllowedLhsTypeOptions';
        aAllLhsTypes.forEach( function(oAppDropdownListElement: AppDropdownListElement) {
          if (aLhsTypesInAppVar.indexOf(oAppDropdownListElement.RefText) > -1) {
            oGbThis.aAllowedLhsTypes.push(oAppDropdownListElement);        
          }
        });
        let oSelectedLhsTypeRecord: AppDropdownListElement = UtilityService.getAppDropdownListElementByRefText(
          oGbThis.oAppDataLists,
          'LHS_TYPE',
          aLhsTypesInAppVar[0]
        );
        oGbThis.sSelectedLhsType = oSelectedLhsTypeRecord.RefText;
        oGbThis.sLhsTypeButtonText = oSelectedLhsTypeRecord.Text;
      }
  
      //console.log('Allowed Lhs Types, selected LHS type on page load ' + oGbThis.aAllowedLhsTypes.length 
      //    + ',' + oGbThis.sSelectedLhsType + ',' + oGbThis.sLhsTypeButtonText);              
    },
    onChangeLhsType(sSelectedLhsRefType: string): void {
      let oSelectedLhsTypeRecord: AppDropdownListElement = UtilityService.getAppDropdownListElementByRefText(
        oGbThis.oAppDataLists,
        'LHS_TYPE',
        sSelectedLhsRefType
      );
      oGbThis.sLhsTypeButtonText = oSelectedLhsTypeRecord.Text;
      //console.log('Lhs Type changed target,value ' + sSelectedLhsRefType + ',' + JSON.stringify(oSelectedLhsTypeRecord));
    },
    getLhsTypeRefTextFromCode(sLhsTypeCode: string): string {
      let sRetLhsTypeRef: string = DEFAULT_LHS_TYPE_REFTEXT;
  
      if (sLhsTypeCode !== '-1') {
        let oSelectedLhsTypeRecord: AppDropdownListElement = UtilityService.getAppDropdownListElementByCode(
          oGbThis.oAppDataLists,
          'LHS_TYPE',
          sLhsTypeCode
        );
        sRetLhsTypeRef = oSelectedLhsTypeRecord.RefText;
      }
      return sRetLhsTypeRef;
    }
  };
  