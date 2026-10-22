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
  personOutline, albumsOutline, gridOutline
} from 'ionicons/icons';
import {
  IonContent, IonHeader, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
  IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol, IonRefresher, IonRefresherContent,
  IonMenuButton, IonSearchbar, IonFab, IonFabButton
} from '@ionic/angular';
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



let sGbComponentId = 'LGT_INDENT';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
@Component({
  selector: 'app-indentlist',
  templateUrl: './indentlist.page.html',
  styleUrls: ['./indentlist.page.scss'],
  standalone: true,
  imports: [ListHeaderComponent, ListEmptyStateComponent, ListStickerButtonComponent, 
    CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol,
    IonMenuButton, IonSearchbar, IonFab, IonFabButton, ListCreateFabComponent
  ]
})
export class IndentlistPage implements OnInit {
  readonly statusTabs = OPEN_CLOSED_TABS;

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
  oIndentList: any[] = [{}];
  oAppDataLists: any = {};
  oDataEntity: any = {};
  LoadId: string = '';
  LrId: String = '';
  //CreatedDate: string;
  CreatedDate: string = '';
  OperationalStatus: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignee: ObjectReference = { "Code": "-1", "Text": "" };
  P_Consignor: ObjectReference = { "Code": "-1", "Text": "" };
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  //DataState: { DBAction: 2, Valid: true, Filtered: false }
  DataState = { DBAction: 2, Valid: true, Filtered: false };

  //public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  constructor(private alertController: AlertController, private oActivatedRoute: ActivatedRoute,
    private featuresService: featuresService,
    private oRouter: Router,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
  ) {
    addIcons({ personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, documentTextOutline, arrowForward, albumsOutline, gridOutline });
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

    // Get query params
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });


    // Fetch session data properly
    const sessionData = await oGbThis.oLocalStorageService.getSessionData();
    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);

    // Now safe to call APIs
    oGbThis.selectedValue = 'open';
    oGbThis.getIndentListData();
    oGbThis.getEntryPageData();
  }

  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }

  toggleViewMode(): void {
    this.isCardView = !this.isCardView;
  }

  applySearch(value: string): void {
    this.LrId = value || '';
    this.getIndentListData();
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getIndentListData();
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS",
      // "EntityRowId": sGbEntityRowId
      "EntityRowId": "-1"
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_INDENT', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(oApiResponse)
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  onClickGoToIndentEntry(sEntityRowId: any) {
    //let sRoutePath: string = "/domain/larentry";
    oGbThis.oRouter.navigate(['/domain/IndentEntry'],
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

  getIndentListData(): void {

    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sLoadId: oGbThis.LoadId,
        sLrId: oGbThis.LrId,
        dCreatedDate: oGbThis.CreatedDate || null,
        sConsignor: oGbThis.P_Consignor.Text || null,
        sConsignee: oGbThis.P_Consignee.Text || null,
        sLrOpsStatus: oGbThis.MovementType.Code || null,
        TabChoice: oGbThis.selectedTab,
        bIsFromApp: '1',
        nLoginUser: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%'
      },

      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_indent_getSearchBrowseResult",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('oInputParms', oInputParms)

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log('Full API Response:', oApiResponse);

      oGbThis.oIndentList = oApiResponse.oDataOutPackets.Result1;
      console.log("Data", oApiResponse.oDataOutPackets.Result1);
      console.log('Result1:', oApiResponse.oDataOutPackets.Result1);

      //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oIndentList));
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfIndentEntriedLoaded = oGbThis.oIndentList?.length;
    });
  }
  // getIndentListData1(): void {
  //   const sGbComponentId = 'LGT_TOOLS';
  //   let sContext = 'executesp';
  //   let oInputParms: any = {
  //     sLoadId: this.LoadId,
  //     sLrId: this.LrId,
  //     dCreatedDate: this.CreatedDate || null,
  //     sConsignor: this.P_Consignor.Text || null,
  //     sConsignee: this.P_Consignee.Text || null,
  //     sLrOpsStatus: this.MovementType.Code || null,
  //     TabChoice: this.selectedTab,
  //     nLoginUser: this.oLogisticSessionData.LoginUser?.Code || '%'
  //   };

  //   let oDataInPackets: any = {
  //     "ProcedureName": "lgt_sp_indent_getSearchBrowseResult",
  //     "Parms": JSON.stringify(oInputParms),
  //     "SendSessionData": "False"
  //   };

  //   console.log('Input Params:', oInputParms);

  //   this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
  //     console.log('Full API Response:', oApiResponse);

  //     const result = oApiResponse.oDataOutPackets?.Result1;
  //     console.log('Result1:', result);

  //     if (result && result.length > 0) {
  //       console.log('First Item:', result[0]);
  //     } else {
  //       console.warn('No data returned from API!');
  //     }

  //     this.oIndentList = result || [];
  //     console.log('oIndentList set to:', this.oIndentList);
  //   });
  // }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  // handleExportIndentList(): void {
  //   const excludeFields = [
  //     'RowId',  'Rfq_Code','Action','url' ];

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

  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'IndentList');
  // }
  async onOpenExportModel() {
    const display = `Do you want to export ${oGbThis.oIndentList?.length || 0} indents?`;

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
    oGbThis.featuresService.exportExcel(oGbThis.oIndentList, 'Indents');
  }

  public async refreshData(event: any) {
    await oGbThis.getIndentListData();
    event.target.complete(); // Complete the refresh event
  }
  goToCnPage(oIndent: any) {
    // If URL has query params already
    //oGbThis.oRouter.navigateByUrl(oIndent.url);

    // OR if you want to build it dynamically:
    oGbThis.oRouter.navigate(['/domain/CNEntry'], {
      queryParams: {
        EntityIndentRowId: oIndent.RowId
      }
    });

  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
    //return dDate;
  }
  async ionViewWillEnter(): Promise<void> {
    console.log('Page entered → refreshing indent list...');
    this.getIndentListData();   // 🔥 Indent list refresh
  }

  /** Compact Open / Closed tabs in the shared list header. */
  onStatusTab(value: string): void {
    const tab = value === 'closed' ? 'Closed' : 'Open';
    if (tab === oGbThis.selectedTab) return;
    oGbThis.oIndentList = [];
    oGbThis.onTabChange(tab);
  }

}
