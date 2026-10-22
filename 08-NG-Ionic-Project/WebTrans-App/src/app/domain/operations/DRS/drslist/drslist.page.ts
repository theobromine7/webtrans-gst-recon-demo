import { AppDateTimePipe } from 'src/app/shared/date-time';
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
  flagOutline, personOutline, carOutline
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
import { SCAN_FORMATS } from 'src/framework/scannerServices/scanner.service';
import { ScanButtonDirective } from 'src/framework/scannerServices/scan-button.directive';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListEmptyStateComponent } from 'src/app/shared/list-card-parts.component';
import { OPEN_CLOSED_TABS } from 'src/app/shared/list-status-tabs.component';

let sGbComponentId = 'LGT_DRS';
let oGbThis: any = null;

@Component({
  selector: 'app-drslist',
  templateUrl: './drslist.page.html',
  styleUrls: ['./drslist.page.scss'],
  standalone: true,
  imports: [AppDateTimePipe, ScanButtonDirective, ListHeaderComponent, ListEmptyStateComponent, IonSearchbar, IonFooter, CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol, ListCreateFabComponent]
})
export class DrslistPage implements OnInit {
  readonly statusTabs = OPEN_CLOSED_TABS;
 createEntry() { this.oRouter.navigate(['/domain/DRSEntry'], {queryParams:{EntityRowId:-1,ScanDraftId:globalThis.crypto.randomUUID()}}); }

  isCardView: boolean = false;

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
    addIcons({qrCodeOutline, gridOutline,albumsOutline,createOutline, personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, carOutline });
  }

  oLogisticSessionData: LogisticSessionData | null = null;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false)
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenDRSList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfDRSEntriedLoaded: number = 0;
  lIsCommonMigratedDrsVersion: boolean = false;
  oDRSList: any[] = [{}];


  async ngOnInit(): Promise<void> {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    const sessionData = await oGbThis.oLocalStorageService.getSessionData();
    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);
    oGbThis.getDRSListData()
  }
  toggleView(event: any) {
    oGbThis.isCardView = event.detail.checked;
    console.log("View switched:", oGbThis.isCardView ? 'Table View' : 'Card View');
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getIndentListData();
  }
  // ngAfterViewChecked() {
  //   if (oGbThis.lIsShowOpenDRSList) {
  //     $('#OpenDRSViewList').removeClass('add-pointer');
  //     $('#ClosedDRSViewList').addClass('add-pointer');
  //   } else {
  //     $('#OpenDRSViewList').addClass('add-pointer');
  //     $('#ClosedDRSViewList').removeClass('add-pointer');
  //   }
  // }

  onClickTab(oEvent: any) {

    const sClickedTabId: string = oEvent.currentTarget.id;

    let lReloadViewList: boolean = false;

    if (
      (sClickedTabId === 'OpenViewList' && !oGbThis.lIsShowOpenDRSList) ||
      (sClickedTabId === 'ClosedViewList' && oGbThis.lIsShowOpenDRSList)
    ) {
      lReloadViewList = true;
    }

    oGbThis.lIsShowOpenDRSList = (sClickedTabId === 'OpenViewList');

    if (lReloadViewList) {
      oGbThis.oDRSList = [];
      oGbThis.getDRSListData();
    }
  }

  onSearchDRSEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getDRSListData();
  }

  onClickGoToDRSEntry(oEvent: any, sEntityRowId: any) {
    oGbThis.oRouter.navigate(['/domain/DRSEntry'],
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

  onClickGoToSettlement(oEvent: Event, drs: any): void {
    oEvent.stopPropagation();
    oGbThis.oRouter.navigate(['/domain/SettlementEntry'], {
      queryParams: {
        EntityRowId: -1,
        DrsRowId: drs.RowId,
        DrsNo: drs.TemposheetNumber
      }
    });
  }

  readonly drsScanFormats = SCAN_FORMATS.drsSheet;

  /**
   * Read by the shared scanner (appScan on the toolbar QR button). A DRS sheet
   * QR is either JSON ({"DRSNo": ...}) or the plain DRS number; the number goes
   * through the page's normal search, exactly as if it had been typed.
   */
  onDrsQrScanned(sScannedQRCode: string): void {
    let sDRSNo = '';
    try {
      const oParsedData = JSON.parse(sScannedQRCode);
      sDRSNo = String(oParsedData?.DRSNo ?? '').trim();
    } catch {
      sDRSNo = sScannedQRCode.trim();
    }
    if (!sDRSNo) { return; }
    oGbThis.sUmbrellaSearchText = sDRSNo;
    oGbThis.onSearchDRSEntries(null);
  }

  getDRSListData(): void {
    let lReadyToCallApi = false, sContext = 'GetDRSList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "lIsShowOpenDRSList": oGbThis.lIsShowOpenDRSList.toString()
      },
      oDataInPackets: any = { "DRSViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oDRSList = JSON.parse(oApiResponse.DataOutPackets["DRSList"]);

      oGbThis.lIsCommonMigratedDrsVersion = (oApiResponse.DataOutPackets["IsCommonMigratedVersion"] === 'True') ? true : false;

      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfDRSEntriedLoaded = oGbThis.oDRSList.length;
    });

  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  handleExportIndentListConfirm() {
    //oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oCnList, 'Consignments');
    oGbThis.featuresService.exportExcel(oGbThis.oDRSList, 'DRS List');
  }


  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  public async refreshData(event: any) {
    await oGbThis.getDRSListData();
    event.target.complete();
  }

  /** Search from the shared list header (Enter or clear). */
  applySearch(term: string): void {
    oGbThis.sUmbrellaSearchText = (term || '').trim();
    oGbThis.onSearchDRSEntries(null);
  }

  /** Compact Open / Closed tabs in the shared list header. */
  onStatusTab(value: string): void {
    const open = value !== 'closed';
    if (open === oGbThis.lIsShowOpenDRSList) return;
    oGbThis.lIsShowOpenDRSList = open;
    oGbThis.oDRSList = [];
    oGbThis.getDRSListData();
  }

}
