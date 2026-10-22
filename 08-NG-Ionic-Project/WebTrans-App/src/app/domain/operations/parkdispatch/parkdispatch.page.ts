
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone, Renderer2 } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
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
  closeCircle
} from 'ionicons/icons';
import {

  informationCircle
} from 'ionicons/icons';
import { LocalStorageService } from 'src/framework/core/localstorage.service';

import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference, ControlType, EnableDisableEntry } from 'src/framework/core/core-models';
//import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { AlertController } from '@ionic/angular';
import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { UtilityService } from 'src/framework/core/utility.service';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { DomSanitizer } from '@angular/platform-browser';

let oGbThis: any = null;
let sGbComponentId = 'LGT_PARK';
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbGdmEnableDisableDataMatrix: any = {};

let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
@Component({
  selector: 'app-parkdispatch',
  templateUrl: './parkdispatch.page.html',
  styleUrls: ['./parkdispatch.page.scss'],
  standalone: true,
  imports: [CommonModule,
    FormsModule,
    RouterModule,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol]
})
export class ParkdispatchPage implements OnInit {
  Calc(unloadSpace: any, capacity: any, currentLoad: any): string {

    const nUnloadSpace = Number(unloadSpace || 0);
    const nCapacity = Number(capacity || 0);
    const nCurrentLoad = Number(currentLoad || 0);

    const result = nCapacity - (nCurrentLoad - nUnloadSpace);

    return result.toString()
  }



  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private _sanitizer: DomSanitizer,
    private elem: ElementRef,
    private alertController: AlertController

  ) { }

  oLogisticSessionData: LogisticSessionData | null = null;
  isCardView: boolean = false;
  selectedTab: string = 'inward';
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenSettlementList: boolean = true;
  sUmbrellaSearchTextParked: string = '';
  sLhsSearchDateDate: string = '';
  //lPageDataLoaded: Promise<boolean>;
  sUmbrellaSearchTextInwardVehicle: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfSettlementEntriedLoaded: number = 0;
  nNoOfSettlementEntriedLoaded1: number = 0;
  oSettlementList: any[] = [{}];
  option1 = true;
  option2 = false;
  sticky: boolean = false;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sDebugInfo: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oParkList: any[] = [];
  oDispatchList: any[] = [];
  nNoOfoparkdispatchdLoaded: number = 0;
  anchors: any;



  public async refreshData(event: any) {
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId']
      // console.log('Entity Row ID:', sGbEntityRowId);
    })

    if (sGbEntityRowId) {
      // Case where EntityRowId is present
      oGbThis.getEntryPageData();
    } else {
      console.error("No valid identifiers found in query parameters.");
    }
    event.target.complete(); // Complete the refresh event
  }
  //     async ngOnInit(): Promise<void> {
  //     oGbThis = this;

  //  oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
  //       oGbThis.sGbLegacySessionId = params['LegacySessionId'];
  //       oGbThis.getParkEntryPageData();

  //             //oGbThis.IsAdmin=oGbThis.oLogisticSessionData.LoginUserAccessClass.Text=='Admin';
  //         });

  //     }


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

    // this.toDate = formatDate(today);
    // this.fromDate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getParkEntryPageData()
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  //   toggleView(event: any) {
  //   this.isCardView = event.detail.checked;
  //   console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  // }
  //   toggleView(event: any) {
  //   this.isCardView = event.detail.checked;

  //   console.log(
  //     "View switched:",
  //     this.isCardView ? 'Parked' : 'Inward Vehicle'
  //   );

  //   if (this.isCardView) {
  //     // Parked data
  //     this.getSettlementListData();
  //   } else {
  //     // Inward vehicle data
  //     this.getSettlementListData();
  //   }
  // }
  toggleView(event: any) {
    this.isCardView = event.detail.checked;

    console.log(
      "View switched:",
      this.isCardView ? 'Parked Vehicle' : 'Inward Vehicle'
    );
  }
  onClickTab(oEvent: any) {
    let lReloadGdmViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenParkViewList') && (!oGbThis.lIsShowOpenGdmList)) {
      lReloadGdmViewList = true;
    } else if ((oEvent.target.id !== 'OpenParkViewList') && (oGbThis.lIsShowOpenGdmList)) {
      lReloadGdmViewList = true;
    }

    oGbThis.lIsShowOpenGdmList = (oEvent.target.id === 'OpenParkViewList') ? true : false;
    if (lReloadGdmViewList) {
      oGbThis.oGdmList = [];
      oGbThis.getSettlementListData();
    }
  }

  private decorateParkDispatchRows(list: any[]): any[] {
    if (!Array.isArray(list)) {
      return list;
    }

    return list.map(item => {
      const row = { ...item };
      row.InwardGDMText = this.buildInwardGdmText(row.GDMIds);
      row.ParkGDMHtml = this.buildParkGdmHtml(row.GDMIds, row.RowId);
      row.ShowPark = this.isParkRow(row);
      row.ShowDispatch = this.isDispatchRow(row);
      return row;
    });
  }

  // private buildInwardGdmText(IDS: string): string {
  //   if (!IDS) {
  //     return '';
  //   }
  //   const parts = IDS.split(',').map(gdm => gdm.split('|')[0]);
  //   return parts.join(',');
  // }
  private buildInwardGdmText(IDS: string): string {
    if (!IDS) {
      return '';
    }
    const parts = IDS.split(',').map(gdm => gdm.split('|')[0]);
    return parts.join(',');
  }

  // private buildParkGdmHtml(IDS: string, LHSID: any): any {
  //   if (!IDS) {
  //     return '';
  //   }

  //   let html = '';
  //   const gIDS = IDS.split(',');
  //   for (const gdm of gIDS) {
  //     const spltgdm = gdm.split('|');
  //     const code = spltgdm[0];
  //     const statusCode = spltgdm[1];
  //     const MOT = oGbThis.oAppDataLists?.GDM_OPS_STATUS?.find((x: any) => x.Code === statusCode);
  //     const classnm = MOT && (MOT.RefText === 'GDM_STATUS_CLOSED' || MOT.RefText === 'UNLOADING') ? ' badgeGreen' : ' badgeOrange';
  //     const idValue = code || '';
  //     const href = `/domain/LAREntry?LegacySessionId=${oGbThis.sGbLegacySessionId}&EntityRowId=-1&GDMID=${idValue}&LHSID=${LHSID}`;
  //     html += `<a class="parkBadge ${classnm}" href="${href}" rel="noopener noreferrer">${idValue}</a>`;
  //   }

  //   return this._sanitizer.bypassSecurityTrustHtml(html);
  // }
  private buildParkGdmHtml(IDS: string, LHSID: any): any {
    if (!IDS) {
      return '';
    }

    let html = '';
    const gIDS = IDS.split(',');
    gIDS.forEach((gdm, index) => {
      const spltgdm = gdm.split('|');
      const code = spltgdm[0];
      const statusCode = spltgdm[1];
      const MOT = oGbThis.oAppDataLists?.GDM_OPS_STATUS?.find((x: any) => x.Code === statusCode);
      const classnm = MOT && (MOT.RefText === 'GDM_STATUS_CLOSED' || MOT.RefText === 'UNLOADING') ? ' badgeGreen' : ' badgeOrange';
      const idValue = code || '';
      const sessionId = this.sGbLegacySessionId || this.oLogisticSessionData?.CoreSessionData?.LegacySessionId || (this.oLogisticSessionData as any)?.LegacySessionId || '';
      const draftId = String(Date.now()) + '-' + Math.random().toString(36).slice(2);
      const href = `/domain/LAREntry?LegacySessionId=${encodeURIComponent(sessionId)}&EntityRowId=-1&GDMID=${encodeURIComponent(idValue)}&LHSID=${encodeURIComponent(LHSID)}&ScanDraftId=${draftId}`;
      html += `<a class="parkBadge ${classnm}" href="${href}" rel="noopener noreferrer">${idValue}</a>`;
      if (index < gIDS.length - 1) {
        html += ', ';
      }
    });

    return this._sanitizer.bypassSecurityTrustHtml(html);
  }

  private isParkRow(Item: any): boolean {
    if (!Item || !Item.LHSStatus) {
      return false;
    }
    const MOT = oGbThis.oAppDataLists?.LHS_STATUS?.find((x: any) => x.Code === Item.LHSStatus.Code);
    return MOT?.RefText === 'PARKED';
  }

  private isDispatchRow(Item: any): boolean {
    return Item && Item.CurrentBranch?.Code === Item.ToBranch?.Code;
  }

  IsShowPark(Item: any): boolean {
    return !!Item?.ShowPark;
  }

  IsShowDispatch(Item: any): boolean {
    return !!Item?.ShowDispatch;
  }

  onParkClick(oEvent: any) {
    //alert(parseInt(oGbThis.oAppVariables['ISROUTECOMP']));
    if (confirm("Have you checked vehicle number?")) {


      if (parseInt(oGbThis.oAppVariables['ISROUTECOMP']) == 1) {

        let lReadyToCallApi = false, sContext = 'CheckSequesnceLHSPARK';
        let oDataInPackets: any = {
          "LHSID": oEvent.RowId.toString()
        };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

          let IsSequence: any = JSON.parse(oApiResponse.DataOutPackets["IsSequence"]);
          if (IsSequence.toString() != '') {

            if (IsSequence.toString() == '1') {

              oGbThis.UpdateVehiclePark(oEvent);
            }
            else {
              ManageMsgPanel.showScreenMessage('error', "Please check sequence.", oGbThis);
            }
          }

        });

      }
      else {
        ManageMsgPanel.showScreenMessage('error', '', oGbThis);
        oGbThis.UpdateVehiclePark(oEvent);
      }
    }
  }

  UpdateVehiclePark(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'UpdateParkLHSGraphMain';
    let oDataInPackets: any = {
      "LHSID": oEvent.RowId.toString()


    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      if (oApiResponse.Result < 0) {
        ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('error', '', oGbThis);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', 'Vehicle Park Successfully', ['ok']);
        oGbThis.getParkEntryPageData();

        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        // oGbThis.oParkList = JSON.parse(oApiResponse.DataOutPackets["ParkList"]);
        // oGbThis.oDispatchList = JSON.parse(oApiResponse.DataOutPackets["DispatchList"]);
        oGbThis.oParkList = oGbThis.decorateParkDispatchRows(
          JSON.parse(oApiResponse.DataOutPackets["ParkList"] || '[]')
        );

        oGbThis.oDispatchList = oGbThis.decorateParkDispatchRows(
          JSON.parse(oApiResponse.DataOutPackets["DispatchList"] || '[]')
        );
        oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oParkList.length;
        oGbThis.nNoOfSettlementEntriedLoaded1 = oGbThis.oDispatchList.length;
      }





    });
  }

  UpdateVehicleDispatch(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'UpdateDISPATCHEDLHSGraphMain';
    let oDataInPackets: any = {
      "LHSID": oEvent.RowId.toString()


    };



    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      if (oApiResponse.Result < 0) {
        ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

      }
      else {
        ManageMsgPanel.showScreenMessage('error', '', oGbThis);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', 'Vehicle Dispatch Successfully', ['ok']);
        oGbThis.getParkEntryPageData();
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oParkList = JSON.parse(oApiResponse.DataOutPackets["ParkList"]);
        oGbThis.oDispatchList = JSON.parse(oApiResponse.DataOutPackets["DispatchList"]);
        oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oParkList.length;
        oGbThis.nNoOfSettlementEntriedLoaded1 = oGbThis.oDispatchList.length;
      }





    });
  }

  onDispatchClick(oEvent: any) {
    // oGbThis.lIsProcessEnterKey = false;
    let GDMID: string = '';
    let IDS: string = oEvent.GDMIds;
    let isProcess: boolean = true;

    if (IDS != '') {
      var gIDS = IDS.split(',');
      if (gIDS.length > 0) {
        for (let i = 0; i < gIDS.length; i++) {
          var gdm = gIDS[i];
          var spltgdm = gdm.split('|');
          var MOT = oGbThis.oAppDataLists.GDM_OPS_STATUS.fi3333333333333333333nd((x: any) => x.Code === spltgdm[1]);
          if (MOT.RefText == 'GDM_STATUS_CLOSED' || MOT.RefText == 'UNLOADING') {

          } else {
            isProcess = false;
            GDMID = GDMID ? GDMID + "," + spltgdm[0] : spltgdm[0];
          }
        }

        if (isProcess) {
          oGbThis.UpdateVehicleDispatch(oEvent);
        } else {
          oGbThis.showPopupMessage(
            'Dispatch Message',
            'Please Unload all GDM to dispatch. ' + GDMID
          );
          //oGbThis.oComboDialogService.openConfirmDialog('dummy','Error Save Status', "Please Unload all GDM to dispatch.",['ok']);
        }
      }
    } else {
      if (parseInt(oGbThis.oAppVariables['ISROUTECOMP']) == 1) {
        oGbThis.UpdateVehicleDispatch(oEvent);
      }
    }



  }

  onInwardVehSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getSettlementListData();
  }


  onClickGDMEntry(GDMID: any, LHSID: any) {
    let sRoutePath: string = "/domain/LAREntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: -1, GDMID: GDMID, LHS: LHSID, ScanDraftId: String(Date.now()) + '-' + Math.random().toString(36).slice(2) },
      queryParamsHandling: null
    }
    );
  }


  onParkedSearchEntries(oEvent: any) {
    // oGbThis.lIsProcessEnterKey = false;
    oGbThis.getParkEntryPageData();
  }
  getParkEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'GetPArkDispatchList';
    let oDataInPackets: any = {
      "sUmbrellaSearchText": oGbThis.sUmbrellaSearchTextParked,
      "sLhsSearchDate": oGbThis.sLhsSearchDateDate,
      "AppVariableNames": "IsRouteComp",
      "AppListRefNames": "LHS_STATUS,GDM_OPS_STATUS"

    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      // oGbThis.oParkList = oGbThis.decorateParkDispatchRows(JSON.parse(oApiResponse.DataOutPackets["ParkList"]));
      // oGbThis.oDispatchList = oGbThis.decorateParkDispatchRows(JSON.parse(oApiResponse.DataOutPackets["DispatchList"]));
      oGbThis.oParkList =
        oGbThis.decorateParkDispatchRows(
          JSON.parse(oApiResponse.DataOutPackets["ParkList"] || '[]')
        );

      oGbThis.oDispatchList =
        oGbThis.decorateParkDispatchRows(
          JSON.parse(oApiResponse.DataOutPackets["DispatchList"] || '[]')
        );
      console.log("oGbThis.oParkList", oGbThis.oParkList)
      console.log("oGbThis.oDispatchList", oGbThis.oDispatchList)
      oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oParkList.length;
      oGbThis.nNoOfSettlementEntriedLoaded1 = oGbThis.oDispatchList.length;

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.addDebugInfo(JSON.stringify(oSessionData));

      // oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));





    });
  }

  onClickGoToSettlementEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "SettlementEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  //   getSettlementListData(): void {        
  //     let lReadyToCallApi = false, sContext = 'GetSettlementList', 
  //       oInputParms: any = { 
  //         "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
  //         "lIsShowOpenCashMemoList": oGbThis.lIsShowOpenSettlementList.toString()
  //       },  
  //       oDataInPackets: any = { "SettlementViewListSearchParms" : JSON.stringify(oInputParms)  };

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
  //     oGbThis.oSettlementList = JSON.parse(oApiResponse.DataOutPackets["SettlementList"]);       
  //     //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oSettlementList));
  //     oGbThis.lIsProcessEnterKey = true;
  //     oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oSettlementList.length;
  //   }); 

  // }
  getSettlementListData(): void {

    let sContext = 'GetPArkDispatchList';

    let oDataInPackets: any = {
      "sUmbrellaSearchText": oGbThis.sUmbrellaSearchTextParked || '',
      "sLhsSearchDate": oGbThis.sLhsSearchDateDate || '',
      "AppVariableNames": "IsRouteComp",
      "AppListRefNames": "LHS_STATUS,GDM_OPS_STATUS"
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {

        console.log('API RESPONSE', oApiResponse);

        // SAFETY CHECK
        if (!oApiResponse || !oApiResponse.DataOutPackets) {
          console.error('Invalid API Response');
          return;
        }

        // App Variables
        oGbThis.oAppVariables = JSON.parse(
          oApiResponse.DataOutPackets["AppVariables"] || '{}'
        );

        // Dropdowns
        oGbThis.oAppDataLists = JSON.parse(
          oApiResponse.DataOutPackets["DropdownList"] || '{}'
        );

        // Park List
        let parkList = JSON.parse(
          oApiResponse.DataOutPackets["ParkList"] || '[]'
        );

        // Dispatch List
        let dispatchList = JSON.parse(
          oApiResponse.DataOutPackets["DispatchList"] || '[]'
        );

        // Decorate rows
        oGbThis.oParkList =
          oGbThis.decorateParkDispatchRows(parkList);

        oGbThis.oDispatchList =
          oGbThis.decorateParkDispatchRows(dispatchList);

        // Counts
        oGbThis.nNoOfSettlementEntriedLoaded =
          oGbThis.oParkList.length;

        oGbThis.nNoOfSettlementEntriedLoaded1 =
          oGbThis.oDispatchList.length;

        console.log('Park List', oGbThis.oParkList);
        console.log('Dispatch List', oGbThis.oDispatchList);
      }
    );
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  async showPopupMessage(
    sHeader: string,
    sMessage: string
  ) {

    const alert = await this.alertController.create({
      header: sHeader,
      message: sMessage,
      buttons: ['OK'],
      backdropDismiss: false
    });

    await alert.present();
  }

}
// ManageMsgPanel = {
//   showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
//     oComponentRefObj.sUxMsgMode = sMsgType;
//     oComponentRefObj.sUxMsg = sMsg;

//     $('p.msg-panel').attr('data-xtype', sMsgType);

//     if (sMsgType === 'error') {
//       $('p.msg-panel i').addClass("fa fa-times-circle");

//     } else if (sMsgType === 'info') {
//       $('p.msg-panel i').addClass("fa fa-info-circle");
//     }
//   }
// }
ManageMsgPanel = {
  showScreenMessage: function (
    sMsgType: string,
    sMsg: string,
    oComponentRefObj: any
  ): void {

    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    console.log('MSG TYPE:', sMsgType);
    console.log('MESSAGE:', sMsg);
  }
}


