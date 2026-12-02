import { CommonModule } from '@angular/common';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener } from '@angular/core';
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
  flagOutline,
  personOutline, eyeOutline, eyeOffOutline, gridOutline, albumsOutline, cloudDownloadOutline, printOutline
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
import { SCAN_FORMATS, ScannerService } from 'src/framework/scannerServices/scanner.service';
import { LrReportOpenerService } from 'src/framework/scannerServices/lr-report-opener.service';
import { ScanButtonDirective } from 'src/framework/scannerServices/scan-button.directive';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListStatusTab, OPEN_CLOSED_TABS, tabsWithCounts } from 'src/app/shared/list-status-tabs.component';
import { ListDateRange } from 'src/app/shared/list-date-range.component';
import { ListEmptyStateComponent, ListStickerButtonComponent } from 'src/app/shared/list-card-parts.component';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';


let sGbComponentId = 'LGT_LR';
let oGbThis: any = null;
let sGbEntityRowId: string = '';

@Component({
  selector: 'app-short-gclist',
  templateUrl: './short-gclist.page.html',
  styleUrls: ['./short-gclist.page.scss'],
  standalone: true,
  imports: [ScanButtonDirective, CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonInfiniteScroll, IonInfiniteScrollContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonFab, IonFabButton, ListCreateFabComponent,
    ListHeaderComponent, ListStickerButtonComponent, ListEmptyStateComponent]
})
export class ShortGCListPage implements OnInit {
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
  private handyScanHandler = (event: KeyboardEvent) => { };

  //public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  constructor(private alertController: AlertController, private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private scannerService: ScannerService,
    private lrReportOpener: LrReportOpenerService,
    private featuresService: featuresService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
  ) {
    addIcons({ personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, qrCodeOutline, eyeOutline, eyeOffOutline, gridOutline, albumsOutline, documentTextOutline, cloudDownloadOutline, printOutline });
    this.handyScanHandler = this.scannerService.createHandyScanListener((value) => this.applyScanValue(value));
  }

  // Handheld/USB "handyscan" barcode gun input (keyboard-wedge) — works alongside
  // the camera scan button below so both mobile scan and a handyscan gun work here.
  @HostListener('document:keydown', ['$event'])
  onHandyScannerKey(event: KeyboardEvent): void {
    this.handyScanHandler(event);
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
  //   oGbThis.getShortGcListData();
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
    oGbThis.getShortGcListData();
    oGbThis.getEntryPageData();
  }



  onClickGoToGCEntry(sEntityRowId: any) {
    oGbThis.oRouter.navigate(['/domain/short-gcentry'],
      {
        queryParams:
        {
          EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number')? sEntityRowId: -1
        }
      }
    );

  }

  onClickPrintGC(sEntityRowId: any): void {
    oGbThis.oRouter.navigate(['/domain/short-gcentry'], {
      queryParams: {
        EntityRowId: (typeof sEntityRowId === 'string' || typeof sEntityRowId === 'number') ? sEntityRowId : -1,
        openPrint: 'true'
      }
    });
  }

  getFromDisplay(oCn: any): string {
    return this.getReferenceText(oCn?.FromBranch ?? oCn?.['From Branch'] ?? oCn?.FromBranchName ?? oCn?.lr_frm2branch, 'BRANCH')
      || this.getReferenceText(oCn?.CollectionArea)
      || this.getReferenceText(oCn?.CollectionAddress)
      || this.getReferenceText(oCn?.FromLocation ?? oCn?.From);
  }

  getToDisplay(oCn: any): string {
    return this.getReferenceText(oCn?.ToBranch ?? oCn?.['To Branch'] ?? oCn?.ToBranchName ?? oCn?.lr_to2branch, 'BRANCH')
      || this.getReferenceText(oCn?.DeliveryArea)
      || this.getReferenceText(oCn?.DeliveryAddress)
      || this.getReferenceText(oCn?.ToLocation ?? oCn?.To);
  }

  private getReferenceText(value: any, appListName?: string): string {
    if (value === null || value === undefined) return '';
    if (typeof value === 'object') {
      const text = String(value.Text || value.Name || value.Description || '').trim();
      if (text) return text;
      value = value.Code ?? value.RowId;
    }
    const rawValue = String(value ?? '').trim();
    if (!rawValue || rawValue === '-1') return '';
    if (appListName) {
      const option = (this.oAppDataLists?.[appListName] || []).find(
        (item: any) => String(item.Code ?? item.RowId) === rawValue
      );
      const optionText = String(option?.Text || option?.Name || '').trim();
      if (optionText) return optionText;
    }
    return rawValue;
  }

  /** isCardView === true renders the wide table, false renders the cards. */
  toggleViewMode() {
    this.isCardView = !this.isCardView;
  }

  /** Search box submits on Enter / clears via the searchbar's clear button. */
  applySearch(term: string): void {
    oGbThis.LrId = (term || '').trim();
    oGbThis.getShortGcListData();
  }

  /** From / To feed @dFromDate / @dToDate of lgt_sp_lr_getSearchBrowseResult (same as CN List). */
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
    oGbThis.getShortGcListData();
  }

  onSegmentChange(value: string): void {
    const tab = value === 'closed' ? 'Closed' : 'Open';
    if (tab === oGbThis.selectedTab) return;
    oGbThis.oCnList = [];
    oGbThis.selectedTab = tab;
    // Same search + range, so both counts are still right; load only the new tab's rows.
    oGbThis.getShortGcListData(false);
  }

  /** Row-level actions must not also open the entry screen. */
  openRowLink(event: Event, url: string): void {
    event.stopPropagation();
    if (url) { window.open(url, '_blank'); }
  }

  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getShortGcListData();
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "DWB_BARCODE_URL",
      "AppListRefNames": "LR_OPS_STATUS,BRANCH",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_LR', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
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
  getShortGcListData(lRefreshCounts: boolean = true): void {
    const nRequest = ++oGbThis.nListRequest;
    const sActiveTab = oGbThis.selectedTab;
    oGbThis.callListSp(sActiveTab, true, (oRows: any[]) => {
      if (nRequest !== oGbThis.nListRequest) { return; }
      oGbThis.oCnList = oRows;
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
      oGbThis.oCnList = [...oGbThis.oCnList, ...oRows];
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
        nPageSize: oGbThis.nPageSize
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
    await oGbThis.getShortGcListData();
    event.target.complete(); // Complete the refresh event
  }
  async ionViewWillEnter(): Promise<void> {
    console.log('Page entered → refreshing indent list...');
    this.getShortGcListData();   // 🔥 Indent list refresh
  }

  // Mobile camera scan of an LR/DWB sticker. Works together with the handyscan
  // (handheld/USB scanner) keydown listener above — both feed applyScanValue().
  readonly lrScanFormats = SCAN_FORMATS.lrSticker;

  /** Read by the shared scanner (appScan on the toolbar QR button). */
  onQrScanned(raw: string): void {
    void this.applyScanValue(raw);
  }

  // Shared by both the camera scan and the handyscan gun. An "Invoice Copy" DWB
  // sticker's barcode is a full LR-PDF print URL -> open it. Anything else (an
  // "LR Copy" sticker, a CN box QR, or a bare LR number) -> filter this list by it.
  private async applyScanValue(raw: string): Promise<void> {
    const parsed = oGbThis.scannerService.interpretScan(raw, oGbThis.oAppVariables?.['DWB_BARCODE_URL']);
    if (parsed.kind === 'url') {
      const url = parsed.lrNo
        ? oGbThis.scannerService.buildLrReportUrl(parsed.lrNo, oGbThis.oAppVariables?.['DWB_BARCODE_URL'])
        : '';
      if (url) {
        try {
          await this.lrReportOpener.open(url, parsed.lrNo);
        } catch (error) {
          console.error('Could not download the LR report PDF.', error);
          const alert = await this.alertController.create({
            header: 'LR print',
            message: error instanceof Error ? error.message : 'Could not download the LR report PDF.',
            buttons: ['OK']
          });
          await alert.present();
        }
        return;
      }
      void oGbThis.alertController.create({
        header: 'LR print',
        message: parsed.lrNo
          ? 'DWB_BARCODE_URL is not configured.'
          : 'The scanned print barcode does not contain an LR number.',
        buttons: ['OK']
      }).then((alert: any) => alert.present());
      return;
    }
    oGbThis.LrId = parsed.lrNo;
    oGbThis.getShortGcListData();
  }
}


