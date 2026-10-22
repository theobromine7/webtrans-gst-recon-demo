import { AppDateTimePipe } from 'src/app/shared/date-time';
import { Component, OnInit, Renderer2 } from '@angular/core';
import { CommonModule } from '@angular/common';

import {
  IonContent, IonToggle, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment,
  IonMenuButton, IonSearchbar, IonFab, IonFabButton
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  flagOutline,
  personOutline, albumsOutline, gridOutline, createOutline
} from 'ionicons/icons';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { LogisticSessionData } from 'src/framework/core/core-models';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListEmptyStateComponent, ListStickerButtonComponent } from 'src/app/shared/list-card-parts.component';
import { OPEN_CLOSED_TABS } from 'src/app/shared/list-status-tabs.component';

let sGbComponentId = 'LGT_LAR';   // Lar Entry and View list both
let oGbThis: any = null;


@Component({
  selector: 'app-larviewlist',
  templateUrl: './larviewlist.page.html',
  styleUrls: ['./larviewlist.page.scss'],
    standalone: true,
    imports: [AppDateTimePipe, ListHeaderComponent, ListEmptyStateComponent, ListStickerButtonComponent, CommonModule,
      FormsModule,
      RouterModule,
      IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
      IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol,
      IonMenuButton, IonSearchbar, IonFab, IonFabButton, ListCreateFabComponent]
})
export class LARviewlistPage implements OnInit {
  readonly statusTabs = OPEN_CLOSED_TABS;
    isCardView: boolean = false;
    oLogisticSessionData: LogisticSessionData | null = null;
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
    addIcons({ add, albumsOutline, gridOutline, documentTextOutline, createOutline });
  }

  sGbLegacySessionId:string = '';
  sGbEntityRowId:string = '-1';
  lIsShowOpenLARList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfLarEntriedLoaded: number = 0;
  oLarList: any[] = [{}]; 

  // async ngOnInit(): Promise<void> {
  //   oGbThis = this;

  //   oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
  //     oGbThis.sGbLegacySessionId = params['LegacySessionId'];
  //   });

  //   oGbThis.getLARListData()
  // }
  async ngOnInit(): Promise<void> {
  oGbThis = this;

  const sessionData = await oGbThis.oLocalStorageService.getSessionData();

  if (!sessionData) {
    console.error('No session data found');
    return;
  }

  oGbThis.oLogisticSessionData = sessionData;

  console.log('Session Data =>', sessionData);

  oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
    console.log('Params =>', params);

    oGbThis.sGbLegacySessionId =
      params['LegacySessionId']
      || sessionData.LegacySessionId
      || '';
  });

  oGbThis.getLARListData();
}

  ngAfterViewChecked() {
         
  }

  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }

  toggleViewMode(): void {
    this.isCardView = !this.isCardView;
  }

  applySearch(value: string): void {
    this.sUmbrellaSearchText = value || '';
    this.getLARListData();
  }


  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getLARListData();
  }

  

  onClickGoToLAREntry(oEvent: any, sEntityRowId:any,GDMNo:any) {
       console.log('Navigate Clicked');
  console.log('EntityRowId=', sEntityRowId);
  console.log('GDMNo=', GDMNo);
  
  console.log('LegacySessionId=', this.sGbLegacySessionId);
    let sRoutePath: string = "/domain/LAREntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId,GDMID: GDMNo },
      queryParamsHandling :null}
    );
  }
  onClickGoToLAREntry1(oEvent: any, sEntityRowId:any,GDMNo:any) {
   
         console.log('Navigate Clicked');
  console.log('EntityRowId=', sEntityRowId);
  console.log('GDMNo=', GDMNo);
  console.log('LegacySessionId=', this.sGbLegacySessionId);

    oGbThis.oRouter.navigate(['/domain/LAREntry'],
      {
        queryParams:
        {
          EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number')? sEntityRowId: -1
        }
      }
    );

  }
  getLARListData(): void {        
    let lReadyToCallApi = false, sContext = 'GetLARList', 
      oInputParms: any = { 
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
        "lIsShowOpenLARList": oGbThis.lIsShowOpenLARList.toString()
      },  
      oDataInPackets: any = { "LARViewListSearchParms" : JSON.stringify(oInputParms)  };

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oLarList = JSON.parse(oApiResponse.DataOutPackets["LARList"]);       
    //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oLarList));
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfLarEntriedLoaded = oGbThis.oLarList.length;
     console.log('API Response =>', oApiResponse);
       console.log('LAR List =>', oGbThis.oLarList);
       console.table(oGbThis.oLarList);

  }); 
  

}

addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}
  public async refreshData(event: any) {
    await oGbThis.getLARListData();
    event.target.complete(); // Complete the refresh event
  }

    formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  /** Compact Open / Closed tabs in the shared list header. */
  onStatusTab(value: string): void {
    const open = value !== 'closed';
    if (open === oGbThis.lIsShowOpenLARList) return;
    oGbThis.lIsShowOpenLARList = open;
    oGbThis.oLarList = [];
    oGbThis.getLARListData();
  }

}
