import { AppDateTimePipe } from 'src/app/shared/date-time';
import { carOutline } from 'ionicons/icons';
import { IonSearchbar, IonFooter } from '@ionic/angular';
import { gridOutline, albumsOutline, createOutline } from 'ionicons/icons';
// import { Component, OnInit } from '@angular/core';
// import { CommonModule } from '@angular/common';
// import { FormsModule } from '@angular/forms';
// import { IonContent, IonHeader, IonTitle, IonToolbar } from '@ionic/angular';
import { CommonModule } from '@angular/common';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
import {
  IonContent, IonToggle, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  flagOutline,
  personOutline
} from 'ionicons/icons';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { UtilityService } from 'src/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/framework/core/core-models';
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
import { ListEmptyStateComponent, ListStickerButtonComponent } from 'src/app/shared/list-card-parts.component';
import { OPEN_CLOSED_TABS } from 'src/app/shared/list-status-tabs.component';

let sGbComponentId = 'LGT_GDM';   // Gdm Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-gdmviewlist',
  templateUrl: './gdmviewlist.page.html',
  styleUrls: ['./gdmviewlist.page.scss'],
  standalone: true,
  imports: [AppDateTimePipe, ListHeaderComponent, ListEmptyStateComponent, IonSearchbar, IonFooter, CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol, ListCreateFabComponent]
})
export class GdmviewlistPage implements OnInit {
  readonly statusTabs = OPEN_CLOSED_TABS;
 createEntry() { this.oRouter.navigate(['/domain/GDMEntry'], {queryParams:{EntityRowId:-1,ScanDraftId:globalThis.crypto.randomUUID()}}); }


  isCardView: boolean = false;
  selectedValue: string = 'open'; // Default selection 
  nNoOfIndentEntriedLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false)
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData | null = null;
  lDirectPrintNewIndent: boolean = true;
  oAppDataLists: any = {};
  oDataEntity: any = {};
  LoadId: string = '';
  GdmId: String = '';
  CreatedDate: string = '';
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  DataState = { DBAction: 2, Valid: true, Filtered: false };
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenGdmList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfGdmEntriedLoaded: number = 0;
  // oGdmList: any[] = [{}];  
  oGdmList: any[] = [];
  fromDate: string = '';
  toDate: string = '';

  constructor(private alertController: AlertController, private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private featuresService: featuresService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
  ) {
    addIcons({carOutline,gridOutline,albumsOutline,createOutline, personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });
  }
  async ngOnInit(): Promise<void> {
    oGbThis = this;
    const sessionData = await this.oLocalStorageService.getSessionData();
    if (sessionData) {
      this.oLogisticSessionData = sessionData;
    }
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
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getGdmListData()
  }

  // ngAfterViewChecked() {
  //   if (oGbThis.lIsShowOpenGdmList) {
  //       $('#OpenGdmViewList').removeClass('add-pointer');
  //       $('#ClosedGdmViewList').addClass('add-pointer');
  //   } else {
  //       $('#OpenGdmViewList').addClass('add-pointer');
  //       $('#ClosedGdmViewList').removeClass('add-pointer');
  //   }        
  // }

  onClickTab(oEvent: any) {
    let lReloadGdmViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenGdmViewList') && (!oGbThis.lIsShowOpenGdmList)) {
      lReloadGdmViewList = true;
    } else if ((oEvent.target.id !== 'OpenGdmViewList') && (oGbThis.lIsShowOpenGdmList)) {
      lReloadGdmViewList = true;
    }

    oGbThis.lIsShowOpenGdmList = (oEvent.target.id === 'OpenGdmViewList') ? true : false;
    if (lReloadGdmViewList) {
      oGbThis.oGdmList = [];
      oGbThis.getGdmListData();
    }
  }

  onSearchGdmEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getGdmListData();
  }

  // onClickGoToGdmEntry(oEvent: any, sEntityRowId:any) {
  //   let sRoutePath: string = "GDMEntry";   

  //   oGbThis.oRouter.navigate([sRoutePath], { queryParams:
  //     { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
  //     queryParamsHandling :null}
  //   );
  // }
  onClickGoToGdmEntry(sEntityRowId: any) {
    //let sRoutePath: string = "/domain/larentry";
    oGbThis.oRouter.navigate(['/domain/GDMEntry'],
      {
        queryParams:
        {
          ScanDraftId: String(sEntityRowId)==='-1' ? Date.now().toString(36)+'-'+Math.random().toString(36).slice(2) : null,
          EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number')
            ? sEntityRowId
            : -1
        }
      }
    );

  }
  getGdmListData(): void {
    let lReadyToCallApi = false, sContext = 'GetGDMList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "lIsShowOpenGdmList": oGbThis.lIsShowOpenGdmList.toString(),
        "fromDate": oGbThis.fromDate,
        "toDate": oGbThis.toDate,
        // bIsFromApp: '1',
         bIsFromApp: 1
      },
      oDataInPackets: any = { "GdmViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oGdmList = JSON.parse(oApiResponse.DataOutPackets["GdmList"]);
      oGbThis.addDebugInfo(JSON.stringify(oGbThis.oGdmList));
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfGdmEntriedLoaded = oGbThis.oGdmList.length;
    });

  }



  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }


  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getGdmListData();
  }
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  async onOpenExportModel() {
    const display = `Do you want to export ${oGbThis.oCnList?.length || 0} consignments?`;

    const alertEl = await this.alertController.create({
      header: 'Export',
      message: `${display}`,
      buttons: [
        {
          text: 'No',
          role: 'cancel'
        },
        {
          text: 'Export',
          handler: () => {
            // Trigger your export function
            this.handleExportIndentListConfirm();
          }
        }
      ]
    });

    await alertEl.present();
  }

  // Actual export logic (separated from alert)
  handleExportIndentListConfirm() {
    //oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oCnList, 'Consignments');
    oGbThis.featuresService.exportExcel(oGbThis.oCnList, 'Consignments');
  }


  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  public async refreshData(event: any) {
    await oGbThis.getGdmListData();
    event.target.complete(); // Complete the refresh event
  }
  async ionViewWillEnter(): Promise<void> {
    console.log('Page entered → refreshing indent list...');
    this.getGdmListData();   // 🔥 Indent list refresh
  }


  /** Compact Open / Closed tabs in the shared list header. */
  onStatusTab(value: string): void {
    const open = value !== 'closed';
    if (open === oGbThis.lIsShowOpenGdmList) return;
    oGbThis.lIsShowOpenGdmList = open;
    oGbThis.oGdmList = [];
    oGbThis.getGdmListData();
  }


  /** Search from the shared list header (Enter or clear). */
  applySearch(term: string): void {
    oGbThis.sUmbrellaSearchText = (term || '').trim();
    oGbThis.getGdmListData();
  }

}
