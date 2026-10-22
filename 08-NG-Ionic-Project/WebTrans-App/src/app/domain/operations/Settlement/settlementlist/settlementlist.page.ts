import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import {
  IonContent, IonToggle, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
} from '@ionic/angular';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  flagOutline,
  personOutline
} from 'ionicons/icons';
import { addIcons } from 'ionicons';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { UtilityService } from 'src/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/framework/core/core-models';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListEmptyStateComponent } from 'src/app/shared/list-card-parts.component';
import { OPEN_CLOSED_TABS } from 'src/app/shared/list-status-tabs.component';

let sGbComponentId = 'LGT_SET';   // Settlement Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-settlementlist',
  templateUrl: './settlementlist.page.html',
  styleUrls: ['./settlementlist.page.scss'],
  standalone: true,
  imports: [CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    ListCreateFabComponent, ListHeaderComponent, ListEmptyStateComponent]
})
export class SettlementlistPage implements OnInit {
  readonly statusTabs = OPEN_CLOSED_TABS;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) {
    addIcons({ personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, briefcaseOutline });
  }

  oLogisticSessionData: LogisticSessionData | null = null;
  isCardView: boolean = false;
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenSettlementList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfSettlementEntriedLoaded: number = 0;
  oSettlementList: any[] = [{}];

  async ngOnInit(): Promise<void> {
    oGbThis = this;
    const sessionData = await this.oLocalStorageService.getSessionData();
    if (sessionData) {
      this.oLogisticSessionData = sessionData;
    }
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getSettlementListData()
  }

  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getSettlementListData();
  }

  onClickTab(oEvent: any) {

    const sClickedTabId: string = oEvent.currentTarget.id;

    let lReloadViewList: boolean = false;

    if (
      (sClickedTabId === 'OpenViewList' && !oGbThis.lIsShowOpenSettlementList) ||
      (sClickedTabId === 'ClosedViewList' && oGbThis.lIsShowOpenSettlementList)
    ) {
      lReloadViewList = true;
    }

    oGbThis.lIsShowOpenSettlementList = (sClickedTabId === 'OpenViewList');

    if (lReloadViewList) {
      oGbThis.oSettlementList = [];
      oGbThis.getSettlementListData();
    }
  }

  onClickGoToSettlementEntry(sEntityRowId: any) {
    oGbThis.oRouter.navigate(['/domain/SettlementEntry'],
      {
        queryParams:
          { EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number') ? sEntityRowId : -1 }
      });
  }


  getSettlementListData(): void {
    let lReadyToCallApi = false, sContext = 'GetSettlementList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "lIsShowOpenSetList": oGbThis.lIsShowOpenSettlementList.toString(),
        "sSettlementBy": "Temposheet"
      },
      oDataInPackets: any = { "SettlementViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const settlementList = JSON.parse(oApiResponse.DataOutPackets["SettlementList"] || '[]');
      oGbThis.oSettlementList = settlementList.filter((settlement: any) =>
        String(settlement?.SettlementBy || settlement?.SettlementType || settlement?.Settlement_By || '')
          .replace(/[\s_-]/g, '')
          .toLowerCase() === 'temposheet'
      );
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oSettlementList.length;
    });
  }

  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }

  public async refreshData(event: any) {
    await oGbThis.getSettlementListData();
    event.target.complete();
  }

  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }


  /** Search from the shared list header (Enter or clear). */
  applySearch(term: string): void {
    oGbThis.sUmbrellaSearchText = (term || '').trim();
    oGbThis.onSearchEntries(null);
  }

  /** Compact Open / Closed tabs in the shared list header. */
  onStatusTab(value: string): void {
    const open = value !== 'closed';
    if (open === oGbThis.lIsShowOpenSettlementList) return;
    oGbThis.lIsShowOpenSettlementList = open;
    oGbThis.oSettlementList = [];
    oGbThis.getSettlementListData();
  }

}
