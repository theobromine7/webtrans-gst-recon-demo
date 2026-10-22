import { CommonModule } from '@angular/common';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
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
import { ColDef } from 'ag-grid-community';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListEmptyStateComponent, ListStickerButtonComponent } from 'src/app/shared/list-card-parts.component';

let sGbComponentId = 'LGT_TOOLS';   
let oGbThis: any = null;

@Component({
  selector: 'app-deliveryentryviewlist',
  templateUrl: './deliveryentryviewlist.page.html',
  styleUrls: ['./deliveryentryviewlist.page.scss'],
  standalone: true,
  imports: [ListHeaderComponent, ListEmptyStateComponent, ListStickerButtonComponent, CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol,
    IonMenuButton, IonSearchbar, IonFab, IonFabButton, ListCreateFabComponent]
})
export class DeliveryentryviewlistPage implements OnInit {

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
  
  CreatedDate: string = '';
  selectedTab: 'Open' | 'Closed' = 'Open'; // Default to "Open"
  DataState = { DBAction: 2, Valid: true, Filtered: false };
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenGdmList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfGdmEntriedLoaded: number = 0;
  rowData: any[] = [];
  Fromdate: any = '';
   Todate: any = '';
   nNoOfEntriedLoaded: number = 0;
   oList: any[] = [{}];
   recSearchText: string = '';

  constructor(private alertController: AlertController, private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private featuresService: featuresService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,) {
    addIcons({ personOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, albumsOutline, gridOutline, createOutline, documentTextOutline });

  }

 async ngOnInit(): Promise<void>  {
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

    oGbThis.Todate = formatDate(today);
    oGbThis.Fromdate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });


    oGbThis.getListData(true);
  }

  // ngAfterViewChecked() {
  //   if (oGbThis.lIsShowOpenList) {
  //     $('#OpenViewList').removeClass('add-pointer');
  //     $('#ClosedViewList').addClass('add-pointer');
  //   } else {
  //     $('#OpenViewList').addClass('add-pointer');
  //     $('#ClosedViewList').removeClass('add-pointer');
  //   }
  // }
  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getListData();
  }
  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getListData();
  }
  // GoToEntry(sEntityRowId: any) {
  //   let sRoutePath: string = "deliveryentry";

  //   oGbThis.oRouter.navigate([sRoutePath], {
  //     queryParams:
  //       { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
  //     queryParamsHandling: null
  //   }
  //   );
  // }
 GoToEntry(sEntityRowId: any) {
    //let sRoutePath: string = "/domain/larentry";
    oGbThis.oRouter.navigate(['/domain/DeliveryEntry'],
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

  onSearchInputChange() {
    oGbThis.getListData();

  }
  getListData(): void {
    let lReadyToCallApi = false, sContext = 'executesp',
      oInputParms: any = {
        FromDate: oGbThis.Fromdate,
        ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
        "bShowReceived": (!oGbThis.lIsShowOpenList).toString()
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_ViewListForPODEntry",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    console.log("oDataInPackets", oDataInPackets)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;
      const excludeFields = ['row_id'];
      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key)).map((key) => {

          const isDate = oGbThis.isDateColumn(key);
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,

            valueFormatter: isDate
              ? (params: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
          };
        });
      oGbThis.columnDefs = [
        {
          headerName: 'Action',
          field: 'edit',
          width: 10,
          minWidth: 10,
          pinned: 'left',
          cellRenderer: () => `
                             <span style="cursor: pointer;">
                               <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                             </span>`,
          onCellClicked: (params: any) => oGbThis.GoToEntry(params.data?.row_id),
          sortable: false,
          filter: false,
        },
        ...dynamicCols,
      ];

      // Auto-size columns
      // setTimeout(() => {
      //   const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map((col:any) => col.getColId()) || [];
      //   oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      // }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });



  }


  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }
  toggleViewMode(): void {
    this.isCardView = !this.isCardView;
  }
  applySearch(value: string): void {
    this.recSearchText = value || '';
    this.getListData();
  }
  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getListData();
  }
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  handleExportList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'PodEntryList');
  }

 public async refreshData(event: any) {
    await oGbThis.getListData();
    event.target.complete(); // Complete the refresh event
  }
  async ionViewWillEnter(): Promise<void> {
    console.log('Page entered → refreshing indent list...');
    this.getListData();   // 🔥 Indent list refresh
  }

}
