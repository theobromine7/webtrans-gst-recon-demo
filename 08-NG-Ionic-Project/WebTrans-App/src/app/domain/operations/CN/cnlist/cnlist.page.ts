// import { Component, OnInit } from '@angular/core';
// import { CommonModule } from '@angular/common';
// import { FormsModule } from '@angular/forms';
// import { IonContent, IonHeader, IonTitle, IonToolbar } from '@ionic/angular';
import { CommonModule } from '@angular/common';
import { Component, OnInit, Renderer2, AfterViewInit } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
import {
  IonContent, IonToggle, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonMenuButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment,
  IonSearchbar, IonFab, IonFabButton, IonInfiniteScroll, IonInfiniteScrollContent
} from '@ionic/angular';
import { ModalController } from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  flagOutline, personOutline, closeCircleOutline, eyeOutline, eyeOffOutline, gridOutline, albumsOutline, cloudDownloadOutline
} from 'ionicons/icons';
import { ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData } from 'src/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { AlertController } from '@ionic/angular';
import { featuresService } from 'src/framework/core/features.service';
import { SCAN_FORMATS } from 'src/framework/scannerServices/scanner.service';
import { ScanButtonDirective } from 'src/framework/scannerServices/scan-button.directive';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListDateRange } from 'src/app/shared/list-date-range.component';
import { ListStatusTab, OPEN_CLOSED_TABS, tabsWithCounts } from 'src/app/shared/list-status-tabs.component';
import { ListEmptyStateComponent, ListStickerButtonComponent } from 'src/app/shared/list-card-parts.component';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';


let oGbThis: any = null;

@Component({
  selector: 'app-cnlist',
  templateUrl: './cnlist.page.html',
  styleUrls: ['./cnlist.page.scss'],
  standalone: true,
  imports: [ScanButtonDirective, CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonInfiniteScroll, IonInfiniteScrollContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonFab, IonFabButton, ListCreateFabComponent,
    ListHeaderComponent, ListStickerButtonComponent, ListEmptyStateComponent]
})
export class CnlistPage implements OnInit {
  /** Open / Closed with the row count of each for the current search + date range. */
  statusTabs: ListStatusTab[] = tabsWithCounts(OPEN_CLOSED_TABS, {});
  private tabCounts: Record<string, number | null> = {};
  /** Bumped per list load, so a late response from an older filter is dropped. */
  private nListRequest = 0;
  /** Rows per page; the list SP returns newest first and the next page via nBeforeRowId. */
  readonly nPageSize = 200;
  /** The last page was full, so scrolling to the end loads the next one. */
  lHasMorePages = false;
  /** Open tab is date filtered only once the user picks a range (Closed always is). */
  lOpenUsesDates = false;
  isCardView: boolean = false;
  //@ViewChild('agGrid') agGrid!: AgGridAngular;
  selectedValue: string = 'open'; // Default selection
  MovementType = { "Code": "-1", "Text": "" };
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '';
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfIndentEntriedLoaded: number = 0;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false)
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData | null = null;
  lDirectPrintNewIndent: boolean = true;
  /* Starts empty so the empty state shows until the first result arrives; it
     used to seed [{}], which painted one blank card. */
  oCnList: any[] = [];
  oAppDataLists: any = {};
  oDataEntity: any = {};
  LoadId: string = '';
  LrId: String = '';
  //CreatedDate: string;
  CreatedDate: string = '';
  LrOpStatus: ObjectReference = { "Code": "-1", "Text": "" };
  OperationalStatus: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignee: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignor: ObjectReference = { "Code": "-1", "Text": "" };
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  //DataState: { DBAction: 2, Valid: true, Filtered: false }
  DataState = { DBAction: 2, Valid: true, Filtered: false };
  fromdate: string = '';
  todate: string = '';
  lIsShowOpenSettlementList: boolean = true;

  //public oRafaiMimetypeHandlar: RafaiMimetypeHandlar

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
    addIcons({ personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, qrCodeOutline, closeCircleOutline, eyeOutline, eyeOffOutline, gridOutline, albumsOutline, documentTextOutline, cloudDownloadOutline });
  }
  // async ngOnInit() {
  //   oGbThis = this;
  //   const lsValue = await this.oLocalStorageService.getStorage('UserDataEntity');
  //   if (lsValue) {
  //     const oUserDataEntity = JSON.parse(lsValue) as LogisticSessionData;
  //     this.oLogisticSessionData = oUserDataEntity;
  //     console.log('Indentlist Session Data:', this.oLogisticSessionData);
  //   }
  //   oGbThis.selectedValue = 'open';
  //   oGbThis.getIndentListData();
  //   oGbThis.getEntryPageData();
  //   this.lPageDataLoaded = Promise.resolve(true);
  // }
  async ngOnInit(): Promise<void> {
    oGbThis = this;
    // Fetch session data properly
    const sessionData = await oGbThis.oLocalStorageService.getSessionData();
    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0');
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };
    oGbThis.fromdate = formatDate(sevenDaysAgo);
    oGbThis.todate = formatDate(today);
    // Now safe to call APIs
    oGbThis.selectedValue = 'open';
    oGbThis.getIndentListData();
    oGbThis.getEntryPageData();
  }



  onClickGoToCNEntry(sEntityRowId: any) {
    oGbThis.oRouter.navigate(['/domain/CNEntry'],
      {
        queryParams:
        {
          EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number') ? sEntityRowId : -1
        }
      }
    );
  }

  onClickPrintCN(sEntityRowId: any) {
    oGbThis.oRouter.navigate(['/domain/CNEntry'], {
      queryParams: {
        EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number') ? sEntityRowId : -1,
        openPrint: 'true'
      }
    });
  }

  /** isCardView === true renders the wide table, false renders the cards. */
  toggleViewMode() {
    this.isCardView = !this.isCardView;
  }

  /** Search box submits on Enter / clears via the searchbar's clear button. */
  applySearch(term: string): void {
    oGbThis.LrId = (term || '').trim();
    oGbThis.getIndentListData();
  }

  /** From / To feed @dFromDate / @dToDate of lgt_sp_lr_getSearchBrowseResult. */
  onDateRange(range: ListDateRange): void {
    if (!range.from || !range.to) {
      // "All" chip: back to the undated Open list (Closed keeps the last range).
      oGbThis.lOpenUsesDates = false;
    } else {
      oGbThis.fromdate = range.from;
      oGbThis.todate = range.to;
      if (oGbThis.isOpenTab) { oGbThis.lOpenUsesDates = true; }
    }
    oGbThis.oCnList = [];
    oGbThis.getIndentListData();
  }

  onSegmentChange(value: string): void {
    const showOpen = value !== 'closed';
    if (showOpen === oGbThis.lIsShowOpenSettlementList) return;
    oGbThis.lIsShowOpenSettlementList = showOpen;
    oGbThis.selectedTab = showOpen ? 'Open' : 'Closed';
    oGbThis.oCnList = [];
    // Same search + range, so both counts are still right; load only the new tab's rows.
    oGbThis.getIndentListData(false);
  }

  /** Row-level link (POD / report) must not also open the entry screen. */
  openRowLink(event: Event, url: string): void {
    event.stopPropagation();
    if (url) { window.open(url, '_blank'); }
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getIndentListData();
  }

  getEntryPageData(): void {
    const sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_LR', sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }


  // comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
  //       let oPageFkFieldsKeys: any = {};  // to be expanded more later
  //         let oEmptyFk: ObjectReference = {"Code": "-1", "Text": null};
  //         switch (sSearchDataConfigId) {
  //           case 'selectparty_consignor':
  //                 oGbThis.P_Consignor = oEmptyFk;
  //             sFieldName = 'Consignor';
  //           break
  //           case 'selectparty_consignee':
  //                 oGbThis.P_Consignee = oEmptyFk;
  //             sFieldName = 'Consignee';
  //           break;
  //         default:
  //       }
  //       return oPageFkFieldsKeys;
  // }

  /**
   * Loads the active tab's rows. With lRefreshCounts (any search / date change) it also
   * runs the same SP for the other tab, only to show its count in the Open / Closed tabs.
   */
  getIndentListData(lRefreshCounts: boolean = true): void {
    const nRequest = ++oGbThis.nListRequest;
    const sActiveTab = oGbThis.selectedTab;
    oGbThis.callListSp(sActiveTab, true, (oRows: any[]) => {
      if (nRequest !== oGbThis.nListRequest) { return; }
      oGbThis.oCnList = oGbThis.sortNewestFirst(oRows);
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfIndentEntriedLoaded = oGbThis.oCnList?.length;
      oGbThis.lHasMorePages = oRows.length >= oGbThis.nPageSize;
      oGbThis.setTabCount(sActiveTab, oRows.length);
    });
    if (lRefreshCounts) {
      const sOtherTab = sActiveTab === 'Closed' ? 'Open' : 'Closed';
      oGbThis.setTabCount(sOtherTab, null);
      oGbThis.callListSp(sOtherTab, false, (oRows: any[]) => {
        if (nRequest === oGbThis.nListRequest) { oGbThis.setTabCount(sOtherTab, oRows.length); }
      });
    }
  }

  /**
   * Newest CN on top. CN row ids come from seq_lr_head, so a higher RowId is a newer
   * record; sorting descending guarantees the latest saved CN leads the list regardless
   * of the order the browse SP returns, and stays consistent with the Math.min(RowId)
   * next-page lookup in onLoadMore (which pages on the smallest RowId shown).
   */
  private sortNewestFirst(oRows: any[]): any[] {
    return [...(oRows || [])].sort((a, b) => (Number(b?.RowId) || 0) - (Number(a?.RowId) || 0));
  }

  private setTabCount(sTab: string, nCount: number | null): void {
    oGbThis.tabCounts = { ...oGbThis.tabCounts, [sTab.toLowerCase()]: nCount };
    // lgt_sp_lr_getSearchBrowseResult returns TOP 200, so 200 means "200 or more".
    oGbThis.statusTabs = tabsWithCounts(OPEN_CLOSED_TABS, oGbThis.tabCounts, 200);
  }

  get isOpenTab(): boolean {
    return oGbThis?.selectedTab !== 'Closed';
  }

  /** Closed is always filtered by the date range; Open only after the user picked one. */
  private tabUsesDates(sTab: string): boolean {
    return sTab === 'Closed' || oGbThis.lOpenUsesDates;
  }

  /** Infinite scroll: the page after the last row shown (rows are newest first by row id). */
  onLoadMore(event: any): void {
    const sTab = oGbThis.selectedTab;
    const nRequest = oGbThis.nListRequest;
    const nLastRowId = oGbThis.oCnList?.length ? Math.min(...oGbThis.oCnList.map((r: any) => Number(r.RowId) || 0)) : 0;
    if (!oGbThis.lHasMorePages || !nLastRowId) { event?.target?.complete(); return; }
    oGbThis.callListSp(sTab, false, (oRows: any[]) => {
      event?.target?.complete();
      if (nRequest !== oGbThis.nListRequest || sTab !== oGbThis.selectedTab) { return; }
      oGbThis.oCnList = oGbThis.sortNewestFirst([...oGbThis.oCnList, ...oRows]);
      oGbThis.nNoOfIndentEntriedLoaded = oGbThis.oCnList.length;
      oGbThis.lHasMorePages = oRows.length >= oGbThis.nPageSize;
      oGbThis.setTabCount(sTab, oGbThis.oCnList.length);
    }, nLastRowId);
  }

  private callListSp(sTabChoice: string, lShowWaitDlg: boolean, oOnRows: (oRows: any[]) => void, nBeforeRowId?: number): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sLrId: `%${oGbThis.LrId}%` || '%',
        dCreatedDate: oGbThis.CreatedDate || null,
        sConsignor: oGbThis.P_Consignor.Code,
        sConsignee: oGbThis.P_Consignee.Code,
        sLrOpsStatus: oGbThis.LrOpStatus.Code === -1 ? '%' : oGbThis.LrOpStatus.Code || '%',
        nLoginUser: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        TabChoice: sTabChoice,
        nUserLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,
        nPageSize: oGbThis.nPageSize,
        //bIsFromApp: '1',
      },

      oDataInPackets: any = null;
    // Dates only where the tab uses them (left out = the SP's null default = no date range).
    if (oGbThis.tabUsesDates(sTabChoice)) { oInputParms.dFromDate = oGbThis.fromdate; oInputParms.dToDate = oGbThis.todate; }
    if (nBeforeRowId) { oInputParms.nBeforeRowId = nBeforeRowId; }
    oDataInPackets = {
        "ProcedureName": "lgt_sp_lr_getSearchBrowseResult",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('oInputParms', oInputParms)

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, lShowWaitDlg, function (oApiResponse: any) {
      console.log('Full API Response:', oApiResponse);
      oOnRows([...(oApiResponse?.oDataOutPackets?.Result1 || [])]);
    });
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
      oGbThis.oCnList = [];
      oGbThis.getIndentListData();
    }
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  // handleExportIndentList(): void {
  //   const excludeFields = [
  //     'RowId',  'url' ];

  //   // 🔥 Get filtered and sorted rows from the grid
  //   const filteredNodes = oGbThis.agGrid.api.getModel().rowsToDisplay;

  //   const filteredData = filteredNodes.map((node: any) => {
  //     const row = node.data;
  //     const newRow: any = {};
  //     Object.keys(row).forEach((key) => {
  //       if (!excludeFields.includes(key)) {
  //         newRow[key] = row[key];
  //       }
  //     });
  //     return newRow;
  //   });

  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Consignments');
  // }


  // handleExportIndentList(): void {
  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oCnList, 'Consignments');
  // }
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
    await oGbThis.getIndentListData();
    event.target.complete(); // Complete the refresh event
  }
  async ionViewWillEnter(): Promise<void> {
    console.log('Page entered → refreshing indent list...');
    this.getIndentListData();
  }

  readonly lrScanFormats = SCAN_FORMATS.lrSticker;

  /** Read by the shared scanner (appScan on the toolbar QR button). */
  onQrScanned(raw: string): void {
    this.handleScannedValue(raw);
  }

  private handleScannedValue(raw: string): void {
    // QR format from sticker: "${cnNo}-${boxNo}/${totalBoxes}" e.g. "CN1234-2/10"
    const qrMatch = raw.match(/^(.+)-(\d+)\/(\d+)$/);
    oGbThis.LrId = qrMatch ? qrMatch[1] : raw;
    oGbThis.getIndentListData();
  }
}
