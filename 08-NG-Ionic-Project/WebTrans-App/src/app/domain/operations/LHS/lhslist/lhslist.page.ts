import { AppDateTimePipe } from 'src/app/shared/date-time';
import { CommonModule } from '@angular/common';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
// import {
//   IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons,
//   IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
//   IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
// } from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  flagOutline,
  personOutline
} from 'ionicons/icons';
import {
  IonContent, IonToggle, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
} from '@ionic/angular';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { UtilityService } from 'src/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/framework/core/core-models';
//import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { merge } from 'jquery';
import { DatePipe } from '@angular/common';
import { ChangeDetectionStrategy } from '@angular/core';
import { MatButtonToggleModule } from '@angular/material/button-toggle';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { AlertController } from '@ionic/angular';
import { featuresService } from 'src/framework/core/features.service';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListEmptyStateComponent } from 'src/app/shared/list-card-parts.component';
import { OPEN_CLOSED_TABS } from 'src/app/shared/list-status-tabs.component';


let sGbComponentId = 'LGT_LHS';   // LHS Entry and View list both
let oGbThis: any = null;
let ManageLhsType: any = {};

const DEFAULT_LHS_TYPE_REFTEXT: string = 'REGULAR_LHS';
const FLEET_LHS_TYPE_REFTEXT: string = 'FLEET_LHS';
declare var bootstrap: any; // add this at the top if you're using Bootstrap 5 JS

@Component({
  selector: 'app-lhslist',
  templateUrl: './lhslist.page.html',
  styleUrls: ['./lhslist.page.scss'],
  standalone: true,
  imports: [AppDateTimePipe, CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    ListCreateFabComponent, ListHeaderComponent, ListEmptyStateComponent]
})
export class LhslistPage implements OnInit {
  readonly statusTabs = OPEN_CLOSED_TABS;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) {
    addIcons({ personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });

  }

  sGbLegacySessionId: string = '';
  // lPageDataLoaded: Promise<boolean>;
  oLogisticSessionData: LogisticSessionData | null = null;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(false)
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenLhsList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfLhsEntriedLoaded: number = 0;
  oLhsList: any[] = [];
  fromDate: string = '';
  toDate: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  isCardView: boolean = false;
  aAllowedLhsTypes: AppDropdownListElement[] = [];
  sDisplayStateOfLhsTypeOptions: string = '';
  sSelectedLhsType: string = '';
  sLhsTypeButtonText: string = '';

  async ngOnInit(): Promise<void> {
    oGbThis = this;
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);
    const sessionData = await oGbThis.oLocalStorageService.getSessionData();
    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0');
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };

    this.toDate = formatDate(today);
    this.fromDate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    console.log('Session Data:', this.oLogisticSessionData);
    oGbThis.getLhsListData(true);
  }

  // ngAfterViewChecked() {
  //   if (oGbThis.lIsShowOpenLhsList) {
  //       $('#OpenLhsViewList').removeClass('add-pointer');
  //       $('#ClosedLhsViewList').addClass('add-pointer');
  //   } else {
  //       $('#OpenLhsViewList').addClass('add-pointer');
  //       $('#ClosedLhsViewList').removeClass('add-pointer');
  //   }        
  // }

  onClickTab(oEvent: any) {
    const sClickedTabId: string = oEvent.currentTarget.id;
    let lReloadViewList: boolean = false;
    if (
      (sClickedTabId === 'OpenViewList' && !oGbThis.lIsShowOpenLhsList) ||
      (sClickedTabId === 'ClosedViewList' && oGbThis.lIsShowOpenLhsList)
    ) {
      lReloadViewList = true;
    }
    oGbThis.lIsShowOpenLhsList = (sClickedTabId === 'OpenViewList');
    if (lReloadViewList) {
      oGbThis.oLhsList = [];
      oGbThis.getLhsListData();
    }
  }

  onSearchLhsEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getLhsListData(false);
  }
  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }
  goToLhsPage(oIndent: any) {
    // If URL has query params already
    //oGbThis.oRouter.navigateByUrl(oIndent.url);

    // OR if you want to build it dynamically:
    oGbThis.oRouter.navigate(['/domain/lhsentry'], {
      queryParams: {
        EntityIndentRowId: oIndent.RowId
      }
    });

  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
    //return dDate;
  }
  public async refreshData(event: any) {
    await oGbThis.getLhsListData();
    event.target.complete(); // Complete the refresh event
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
    oGbThis.oRouter.navigate([sCommonRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  onClickGoToLhsEntry(sEntityRowId: any) {
    //let sRoutePath: string = "/domain/larentry";
    oGbThis.oRouter.navigate(['/domain/lhsentry'],
      {
        queryParams:
        {
          EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number')
            ? sEntityRowId
            : -1
        }
      }
    );

  }
  getLhsListData(lIsPageLoadApiCall: boolean): void {
    let lReadyToCallApi = false, sContext = 'getLhsList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "lIsShowOpenLhsList": oGbThis.lIsShowOpenLhsList.toString(),
        "lIsPageLoadApiCall": (lIsPageLoadApiCall ? 'true' : 'false'),
        "fromDate": oGbThis.fromDate,
        "toDate": oGbThis.toDate
      },
      oDataInPackets: any = { "LhsViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let aLhsList: any[] = JSON.parse(oApiResponse.DataOutPackets["LhsViewListResult"]);
      oGbThis.oLhsList = aLhsList;
      console.log("LHS List:-", oGbThis.oLhsList);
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

  /** Search from the shared list header (Enter or clear). */
  applySearch(term: string): void {
    oGbThis.sUmbrellaSearchText = (term || '').trim();
    oGbThis.onSearchLhsEntries(null);
  }

  /** Compact Open / Closed tabs in the shared list header. */
  onStatusTab(value: string): void {
    const open = value !== 'closed';
    if (open === oGbThis.lIsShowOpenLhsList) return;
    oGbThis.lIsShowOpenLhsList = open;
    oGbThis.oLhsList = [];
    oGbThis.getLhsListData();
  }

}

// ManageLhsType.setup()
ManageLhsType = {
  setup: function (): void {
    let sAppVarValue: string = oGbThis.oAppVariables['LGT_VIEWLIST_ADDLHS_OPTIONS'],
      aLhsTypesInAppVar: string[] = (sAppVarValue) ? sAppVarValue.split(',') : [],
      aAllLhsTypes: AppDropdownListElement[] = oGbThis.oAppDataLists['LHS_TYPE'];

    oGbThis.aAllowedLhsTypes = [];

    /* Pradeep 02-02-2025 Boundary condition check/provision
       We are going to have common LHS page for Regular and FTL type of LHS in near future So make sure if app var not 
       set or only regular LHS used i.e. FTL and Fleet not used by customer then also 'REGULAR_LHS' sent as LHS type 
       parm to common LHS Entry page
    */
    if ([0, 1].indexOf(aLhsTypesInAppVar.length) > -1) {
      oGbThis.sDisplayStateOfLhsTypeOptions = 'hideAllowedLhsTypeOptions'
      oGbThis.sSelectedLhsType = DEFAULT_LHS_TYPE_REFTEXT;
      oGbThis.sLhsTypeButtonText = '';
    } else {
      oGbThis.sDisplayStateOfLhsTypeOptions = 'showAllowedLhsTypeOptions';
      aAllLhsTypes.forEach(function (oAppDropdownListElement: AppDropdownListElement) {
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
