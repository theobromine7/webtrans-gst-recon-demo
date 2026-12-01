import {scanApi,scanSearch,exactScanMatch,prepareScannedDetail} from 'src/framework/scannerServices/scan-lookup';
import {PackageQuantityComponent} from 'src/framework/scannerServices/package-quantity.component';
import {ClientConfigService} from 'src/framework/core/client-config.service';
import { AppDateTimePipe } from 'src/app/shared/date-time';
import { IonMenuButton } from '@ionic/angular';
import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
import { gridOutline, albumsOutline } from 'ionicons/icons';
import { LookupFieldComponent, LookupSearch } from 'src/app/shared/lookup-field.component';
import { saveOutline } from 'ionicons/icons';
import {cameraOutline,barcodeOutline,printOutline,listOutline} from 'ionicons/icons';
import {inject} from '@angular/core';
import {ScannerService} from 'src/framework/scannerServices/scanner.service';
import {PackageScanController} from 'src/framework/scannerServices/package-scan-controller';
import {PackageScanPanelComponent} from 'src/framework/scannerServices/package-scan-panel.component';
import {remainingQty,scanCount} from 'src/framework/scannerServices/package-scan';
// import { Component, OnInit } from '@angular/core';
// import { CommonModule } from '@angular/common';
// import { FormsModule } from '@angular/forms';
// import { IonFooter, IonContent, IonHeader, IonTitle, IonToolbar } from '@ionic/angular';
//import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList,HostListener } from '@angular/core';

import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone, Renderer2 } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
  IonChip,
  IonFooter, IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment, IonToggle
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle,
  personOutline
} from 'ionicons/icons';
import { LocalStorageService } from 'src/framework/core/localstorage.service';

import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { ControlType, EnableDisableEntry, LogisticSessionData, MsgType, ObjectListReference, ObjectReference, ScannedDocInfo } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import {OperationDialogService as AlertController} from 'src/app/shared/operation-dialog.service';
import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { UtilityService } from 'src/framework/core/utility.service';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';


enum RafaiOrmDBActionState {
  Create = 0,
  Read = 1,
  Update = 2,
  Delete = 3
}

let sGbComponentId = 'LGT_DRS';   // Drs Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let ManageDrsTypeState: any = {};
let ManageDrsGcDataActions: any = {};
let ManageDrsSummary: any = {};
let ManageDrsClientValidations: any = {};
let oGbDrsEnableDisableDataMatrix: any = {};
let ManageDrsGcScanFlow: any = {};
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-drsentry',
  templateUrl: './drsentry.page.html',
  styleUrls: ['./drsentry.page.scss'],
  standalone: true,
  imports: [PackageQuantityComponent,AppDateTimePipe, IonMenuButton, EntryHeaderCardComponent, EntryActionBarComponent, LookupFieldComponent, IonFooter, PackageScanPanelComponent,IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent,
    IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, IonToggle],
})
export class DrsentryPage implements OnInit {
  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private alertController: AlertController,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    public ngZone: NgZone,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) {
    addIcons({gridOutline,albumsOutline,saveOutline,cameraOutline,barcodeOutline,printOutline,listOutline, closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, qrCodeOutline });
  }

  @ViewChildren('VehicleRtoNo,Loader,Supervisor,VehicleVendor,LrNo,btnSelectGcListAvailableForDRS,FromLocation,ToLocation', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef> | undefined;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement!: QueryList<ElementRef>;
  // /@ViewChildren('stickyMenu', {read: ElementRef}) menuElement: QueryList<ElementRef>;
  //@ViewChild('ScannedGcNo') ScannedGcNoElement: ElementRef;
  @ViewChild('ScannedGcNo') ScannedGcNoElement!: ElementRef;

  sticky: boolean = false;
  IsDirectPrint: boolean = true;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  lPageDataLoadCompleted: boolean = false;
  //lComboSetupDone: boolean = false;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();


  /* Each page will have these data sets by sure just change 'oDRSDataEntity' to 'o<componentid>DataEntity' */
  oDRSDataEntity: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oDRSDetailEmptyRecord: any = {};
  oCashDetailEmptyRecord: any = {};
  oDRSSaleChargeEmptyRecord: any = {};
  oDRSDetailSaleChargeEmptyRecord: any = {};
  oCashHeadEmptyRecord: any = {};
  oLRDetailEmptyRecord: any = {};
  oDRSPurchaseChargesEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsCommonMigratedDrsVersion: boolean = false;
  oLRD: any = { Code: '', Text: '' };
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  lIsDrsTypeDisabled: boolean = false;
  ISShow: boolean = true;
  ISPartyDisable: boolean = false;
  ISDisable: boolean = true;
  oReceiver: string = "";
  IsSaveClick: boolean = false;
  IsSaveClicked: boolean = false;
  oTotal: number = 0;
  oBalance: number = 0;
  oLRData: any = {};
  ISEDIT: boolean = false;
  oLRwID: number = 0;
  nPendingDrsCount = 0;
  nUnsettledcreditdrsCount = 0;

  nPendingSettlementCount = 0;
  nGbEntityRowId: any = -1;

  /* Pradeep 08-05-2025 All handy scan UI linked data model */
  lIsGcAddingWithScanner: boolean = false;
  sActiveDataTab: string = 'AddGcManually';
  sScannedGcNo: string = '7835728977';
  aScannedGcList: ScannedDocInfo[] = [];
 private dialog=inject(MatDialog);
 private packageScanner=inject(ScannerService);
 private clientConfig=inject(ClientConfigService);
 scanCount=scanCount;
 scan=new PackageScanController({saveConfirmation:'api',
  serviceUrl:()=>this.clientConfig.apiUrl,
  module:'DRS',head:'drsHead',details:'drsDetails',
  entity:()=>this.oDRSDataEntity,setEntity:entity=>this.oDRSDataEntity=entity,
  context:()=>({variables:this.oAppVariables,lists:this.oAppDataLists,empty:this.oDRSDetailEmptyRecord,purchase:this.oDRSPurchaseChargesEmptyRecord,sale:this.oDRSSaleChargeEmptyRecord,detailSale:this.oDRSDetailSaleChargeEmptyRecord,lrDetail:this.oLRDetailEmptyRecord,lrLists:this.oAppLrDataLists,common:this.lIsCommonMigratedDrsVersion}),
  setContext:context=>{this.oAppVariables=context?.variables||{};this.oAppDataLists=context?.lists||{};this.oDRSDetailEmptyRecord=context?.empty||{};this.oDRSPurchaseChargesEmptyRecord=context?.purchase||{};this.oDRSSaleChargeEmptyRecord=context?.sale||{};this.oDRSDetailSaleChargeEmptyRecord=context?.detailSale||{};this.oLRDetailEmptyRecord=context?.lrDetail||{};this.oAppLrDataLists=context?.lrLists||{};this.lIsCommonMigratedDrsVersion=!!context?.common;},
  session:()=>this.oLogisticSessionData,record:()=>sGbEntityRowId,setRecord:id=>sGbEntityRowId=id,newDraftToken:()=>this.oActivatedRoute.snapshot.queryParamMap.get('ScanDraftId'),
  quantityValidationEnabled:()=>String(this.oAppVariables?.['LGT_IS_SCANN_VALIDATION_DRS']??'1').trim()==='1',
  editable:()=>!this.oDRSDataEntity?.drsHead?.IsDisable && this.oAppDataLists?.TEMPO_SHEET_STATUS?.find((s:any)=>s.Code===this.oDRSDataEntity?.drsHead?.DRSStatus?.Code)?.RefText!=='SETTLED',
  lookup:lr=>this.lookupPackageCn(lr),mark:row=>this.oRafaiOrmWrapper.markDataRecordAsUpdated(row),

  reload:()=>this.getDrsEntryPageData()
 },this.packageScanner,this.dialog,this.ngZone);

 private async lookupPackageCn(lr:string):Promise<any>{
  const packets=await scanApi(this.oRestApiService,sGbComponentId,'getExtendedInfoForScannedGcs',{
    getExtendedInfoForScannedGcs:JSON.stringify({nTopRows:'10000',sUserSearchText:'%',sUmbrellaSearchText:'%',sExcludeRowIds:'',sLoginBranchRowId:this.oLogisticSessionData?.LoginBranch?.Code,sCustRowId:'',sScannedGcNos:lr})
  });
  const match=exactScanMatch(JSON.parse(packets.Data||'[]'),lr);
  const oSelectedLr=match;
 let oNewDRSDetailEmptyRecord: any = JSON.parse(JSON.stringify(this.oDRSDetailEmptyRecord));
        oNewDRSDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewDRSDetailEmptyRecord.EntryDate = this.oDRSDataEntity.drsHead.EntryDate;
        oNewDRSDetailEmptyRecord.DocumentStatus.Code = this.oDRSDataEntity.drsHead.DRSStatus.Code;

        oNewDRSDetailEmptyRecord.DocumentID = oSelectedLr.Code;
        oNewDRSDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewDRSDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewDRSDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewDRSDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewDRSDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewDRSDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewDRSDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewDRSDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewDRSDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        //  oNewDRSDetailEmptyRecord.LrConsigneeCode = oSelectedLr.LrConsigneeCode;
        oNewDRSDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewDRSDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewDRSDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewDRSDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
        oNewDRSDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
        oNewDRSDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewDRSDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewDRSDetailEmptyRecord.DirectDelivery = false;
        oNewDRSDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewDRSDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewDRSDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewDRSDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;

        oNewDRSDetailEmptyRecord.drsSalesCharge = JSON.parse(JSON.stringify(this.oDRSDetailSaleChargeEmptyRecord));


  oNewDRSDetailEmptyRecord.ScannedQty=0;
  return prepareScannedDetail(oNewDRSDetailEmptyRecord);
 }
 ionViewWillLeave(){this.scan.leave();}
 ionViewDidEnter(){if(!this.scan.ready&&this.scan.key){if(this.scan.restore())this.lPageDataLoaded=Promise.resolve(true);}}
 ngOnDestroy(){this.scan.leave();}
 getPendingScanQty(detail:any):number{return remainingQty(detail);}
 get scanRows(){return this.scan.sortedRows;}
  sFilterGcBy: string = "";
  sSearchGcInDrsTable: string = "";
  isCardView = true;

  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = document.scrollingElement?.scrollTop || 0;
    const menuElement = this.menuElement?.first?.nativeElement;
    if (menuElement && menuElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  @HostListener('document:keydown.control.s', ['$event']) onKeydownHandler(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    let sUserEntryDrsEntityGraph: string = oGbThis.scan.payload();
    console.log(sUserEntryDrsEntityGraph);
    // this.CalculateGST('1');
    oGbThis.DrsEntrySave();
    // todo
  }
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    // oGbThis.addLrtoGrid(event);
    if (oGbThis.ISEDIT == true) {
      this.onClickEditClickGcNo();
    }
    else {
      this.addLrtoGrid();
    }
    // todo
  }

  @HostListener('document:keydown.control.u', ['$event']) onKeydownHandler3(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    oGbThis.onClickEditClickGcNo();
  }


  @HostListener('document:keydown.control.x', ['$event']) onKeydownHandler2(event: KeyboardEvent) {
    console.log('Ctrl x');
    event.preventDefault();
    oGbThis.onClickNewEntry(KeyboardEvent, '-1');
  }


  async ngOnInit(): Promise<void> {
    oGbThis = this;


    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      if(oGbThis.scan.ready)oGbThis.scan.leave();
            sGbEntityRowId = params['EntityRowId'];
      oGbThis.nGbEntityRowId = parseInt(sGbEntityRowId)
      console.log('nGbEntityRowId', oGbThis.nGbEntityRowId)
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.CheckPreviousDayUnsettledDRS();
      oGbThis.CheckCreditUnFinalSettlementCount();
      oGbThis.getDrsEntryPageData();

    });
  }

  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log(
      'View switched:',
      this.isCardView ? 'Card View' : 'Table View'
    );
  }
  public async refreshData(event: any) {


    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      if(oGbThis.scan.ready)oGbThis.scan.leave();
            sGbEntityRowId = params['EntityRowId'];
      // console.log('Entity Row ID:', sGbEntityRowId);
    });



    oGbThis.getDrsEntryPageData();

    // Complete the refresh event
  }
  getDrsEntryPageData(): void {
    if(this.scan.restore()){this.setupDrsEnableDisableDataMatrix();this.lPageDataLoadCompleted=true;this.lPageDataLoaded=Promise.resolve(true);return;}

    let lReadyToCallApi = false, sContext = 'getDRSEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_COM_GODOWN,LGT_IS_SCANN_VALIDATION_DRS,LGT_DRS_PRINT_URL,LGT_GATEPASS_PRINT_URL,CHECKEWAYBINNNO_TS_HEAD,LGT_MIGRATED_DRS_VERSION,LGT_IS_COM_LOCTN",
      "AppListRefNames": "TEMPO_SHEET_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDRSDataEntity = JSON.parse(oApiResponse.DataOutPackets["DRSDataEntity"]);
      oGbThis.oDRSDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSDetailEmptyRecord"]);
      oGbThis.oDRSPurchaseChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSPurchaseChargeEmptyRecord"]);
      oGbThis.oDRSSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSSaleChargeEmptyRecord"]);
      oGbThis.oDRSDetailSaleChargeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DRSDetailSaleChargeEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);
      console.log("oGbThis.oDRSDataEntity", oGbThis.oDRSDataEntity)
      oGbThis.lIsCommonMigratedDrsVersion = (oGbThis.oAppVariables["LGT_MIGRATED_DRS_VERSION"] === '1') ? true : false;
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;

      ManageDrsGcScanFlow.resetDrsScanStateOfPage();

      oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupDrsEnableDisableDataMatrix();
      oGbThis.SetPurchasechargeValue();

      oGbThis.oTotal = 0;
      console.log("DRSStatus : " + oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code);
      console.log("DRSStatus txt : " + oGbThis.oDRSDataEntity.drsHead.DRSStatus.Text);
      if (sGbEntityRowId != "-1") {

      }
      if (sGbEntityRowId == '-1') {
        oGbThis.oDRSDataEntity.drsHead.GodownName.Code = oGbThis.oLogisticSessionData.LoginGodown.Code
        oGbThis.oDRSDataEntity.drsHead.GodownName.Text = oGbThis.oLogisticSessionData.LoginGodown.Text
        oGbThis.oDRSDataEntity.drsHead.EntryDate = oGbThis.oDRSDataEntity.drsHead.EntryDate ? oGbThis.oDRSDataEntity.drsHead.EntryDate.split('T')[0] : '';

      }
      else {
        oGbThis.oDRSDataEntity.drsHead.EntryDate = oGbThis.oDRSDataEntity.drsHead.EntryDate ? oGbThis.oDRSDataEntity.drsHead.EntryDate.split('T')[0] : '';

      }
      oGbThis.scan.loaded();
      console.log("end txt : " + 'o1');
    });
  }

  async onClickScanLrQrCode():Promise<void>{await this.scan.camera();}

  async DrsEntrySave(): Promise<void> {
    if(!this.scan.canSave())return;

    if (oGbThis.scan.saving) return;

    let sSettled: string = ';';

    const TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find(
      (x: { Code: any }) =>
        x.Code === oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code
    );

    if (TempStatus?.RefText === 'SETTLED') {
      sSettled = 'TRUE';
    }

    if (
      sSettled != 'TRUE' || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin'
    ) {

      let sValidationsFailedMsg: string = oGbThis.DRSError();

      if (sValidationsFailedMsg.length > 0) {

        const validationAlert = await oGbThis.alertController.create({
          header: 'Validation Error', message: `${sValidationsFailedMsg}. Cannot save DRS.`, buttons: ['OK']
        });
        await validationAlert.present();
        return;
      }
      oGbThis.SetupPurchasechargeValue();
      // ManageMsgPanel.showScreenMessage('error', "", oGbThis);
      let sUserEntryDrsEntityGraph: string =
        oGbThis.scan.payload(),
        oDataInPackets: any = { "saveDRSEntityGraphMain": sUserEntryDrsEntityGraph },
        oDataSaveInfo: any = {},
        sContext = "saveDRSEntityGraphMain",

        lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDRSDataEntity.drsHead);
      const confirmAlert = await oGbThis.alertController.create({
        header: 'Confirm Save',
        message: 'Are you sure you want to Save DRS Entry?',
        buttons: [
          {
            text: 'Cancel',
            role: 'cancel',
            handler: () => {
              oGbThis.IsSaveClicked = false;
            }
          },
          {
            text: 'Yes',
            handler: () => {
              if(!oGbThis.scan.beginSave())return;
              oDataInPackets.saveDRSEntityGraphMain=oGbThis.scan.payload();
              oGbThis.IsSaveClicked = true;
              oGbThis.oRestApiService.getPostApiResponse(
                sGbComponentId,
                sContext,
                oDataInPackets,
                true,

                async function (oApiResponse: any) {
                  oGbThis.IsSaveClicked = false;
                  if(!oGbThis.scan.saveResponse(oApiResponse)&&!(oApiResponse?.Result<0))return;
                  if (oApiResponse.Result < 0) {
                    const errorAlert =
                      await oGbThis.alertController.create({
                        header: 'Save Error',
                        message: oApiResponse.ErrorMsg, buttons: ['OK']
                      });
                    await errorAlert.present();
                  }
                  else if (lIsNewDataEntity) {
                    oGbThis.oDRSDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                    oGbThis.oTotal = 0;
                    const successAlert =
                      await oGbThis.alertController.create({
                        header: 'Save Successful',
                        message: oApiResponse.DataOutPackets["StatusMsg"], buttons: ['OK']
                      });
                    await successAlert.present();
                    oGbThis.onClickNewEntry(null, '-1');
                  }
                  else {
                    oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
                    oGbThis.oDRSDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                    oGbThis.oTotal = 0;

                    const updateAlert =
                      await oGbThis.alertController.create({
                        header: 'Update Successful',
                        message: oApiResponse.DataOutPackets["StatusMsg"], buttons: ['OK']
                      });
                    await updateAlert.present();
                    const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
                    oGbThis.onClickNewEntry(null, updatedrowid);
                  }
                }
              );
            }
          }
        ]
      });

      await confirmAlert.present();
    }
    else {

      const settledAlert = await oGbThis.alertController.create({
        header: 'Save Status',
        message: 'Temposheet already settled.',
        buttons: ['OK']
      });
      await settledAlert.present();
    }
  }

  /*
    *** Section 2 - All combo and dialogs on page to be setup  ***
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {


    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');
    }
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageDrsTypeState('ngAfterViewChecked() Combo setups are done');
    const label = document.querySelector('label#SingleGcNoToAdd_label') as HTMLElement | null;
    if (label) {
      label.style.pointerEvents = 'none';
      label.style.opacity = '0.3';
    }
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectGdmVehicle':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;

      case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectGcListAvailableForDrsCommonCombo': case 'SelectGcListAvailableForDrsCommonModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oSearchDataSpec.CustomSearchParms['sScannedGcNos'] = '';
        console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec))
        //oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;

      case 'SelectGcListAvailableforDRS':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;
      case 'SelectGcListforDRSModal':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%';
        oSearchDataSpec.ExcludeRowIds = ManageDrsGcDataActions.getExistingDrsGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        break;
      default:
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {

      case 'SelectGdmVehicle':


        oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDRSDataEntity.drsHead, 'VehicleVendor', 'VehicleVendor');
        break;

      case 'SelectCommonVehicleVendor':
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.VehicleVendor);

        break;

      case 'SelectCommonContactLoader':
        oGbThis.oDRSDataEntity.drsHead.Loader.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.Loader.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.Loader);

        break;
      //from loacation
      case 'SelectFromLocation':
        oGbThis.oDRSDataEntity.drsHead.FromLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.FromLocation.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.FromLocation);

        break;

      //to location

      case 'SelectToLocation':
        oGbThis.oDRSDataEntity.drsHead.ToLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.ToLocation.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.ToLocation);

        break;

      case 'SelectCommonContactSupervisor':
        oGbThis.oDRSDataEntity.drsHead.Supervisor.Code = aSelectedRecords[0].Code;
        oGbThis.oDRSDataEntity.drsHead.Supervisor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oDRSDataEntity.drsHead.Supervisor);

        break;

      case 'SelectGcListAvailableForDrsCommonCombo':
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        oGbThis.oAppLrDataLists = aSelectedRecords;
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListAvailableForDrsCommonModal': case 'SelectGcListAvailableForDrsCommonCombo':
        ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aSelectedRecords, SearchDataMode.Dialog);
        lHeaderFieldChanged = false;
        break;

      case 'SelectGcListAvailableforDRS':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.GetLRData(aSelectedRecords[0].Code);
        //oGbThis.oAppLrDataLists =aSelectedRecords;
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;
      case 'SelectGcListforDRSModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        oGbThis.oAppLrDataLists.length = 0;
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Cash, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageDrsGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedRecords[i].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
            break;
          }
        }
        if (!lIsGcNoAlreadyExists) {
          for (var i = 0; i < aSelectedRecords.length; i++) {
            oGbThis.GetMultiLRData(aSelectedRecords[i].Code);
          }
        }


        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    // oGbThis.addDebugInfo(sShowInDebug);
  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {

      oGbThis.doRefreshOfDrsExpenseDetails();
    }
  }

  doRefreshOfDrsExpenseDetails(): void {

    let oADV: number = 0;
    let oBal: number = 0;


    oGbThis.oTotal = 0;
    oGbThis.oBalance = 0;
    let Purchaseitems: any;
    //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    Purchaseitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
    if (Purchaseitems) {
      oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
    }

    let PurchaseAdvitems: any;
    //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    PurchaseAdvitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => (x.chrg_code === '@ADV'));
    if (PurchaseAdvitems) {
      oADV = parseFloat(PurchaseAdvitems.chrg_value);
    }

    let PurchaseBalitems: any;
    //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
    PurchaseBalitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => (x.chrg_code === '@BAL'));
    if (PurchaseBalitems) {
      oBal = parseFloat(PurchaseBalitems.chrg_value);
      PurchaseBalitems.chrg_value = (parseFloat(oGbThis.oTotal) - parseFloat(oADV.toString())).toFixed(2)
    }
    //oGbThis.oBalance=(parseFloat(oGbThis.Total)-parseFloat(oADV.toString())).toFixed(2);
  }

  /*
   *** Section 3 - All UI handlers  ***
  */
  onCancelBtnClick(oEvent: any) {
    oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
    oGbThis.oComboDialogService.enableOrDisableComboInputs('VehicleRtoNo,VehicleVendor,Supervisor,Loader,LrNo', ((oGbThis.nEnableCounter % 2) === 1 ? true : false));

  }
  filteredVehicle: ObjectReference[] = [];
  filteredVehicleVendor: ObjectReference[] = [];
  filteredFromLocation: ObjectReference[] = [];
  filteredToLocation: ObjectReference[] = [];
  filteredLrId: ObjectReference[] = [];


  private modalSearchCache: Record<string, LookupSearch> = {};
  lookupSearch(fieldType: string): LookupSearch {
    return this.modalSearchCache[fieldType] ??= (term: string) => {
      const input = term.trim().toLowerCase();
      let configId = '';
      let customParms: any = {};
      let userSearchText = '%' + input + '%';
      switch (fieldType) {
        case 'VehicleRtoNo':
          configId = 'SelectGdmVehicle';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;

        //SelectCommonVehicleVendor
        case 'VehicleVendor':
          configId = 'SelectCommonVehicleVendor';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;
        case 'FromLocation':
          configId = 'SelectFromLocation';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;
        case 'ToLocation':
          configId = 'SelectToLocation';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;
        //
        case 'Location':
          configId = 'SelectCustomerLocation';
          customParms = {
            nCustomer: oGbThis.oDataEntity?.lrHead?.Customer?.Code,
            LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          };
          userSearchText = `${input}`; // no % at end
          break;

        case 'BusinessUnit':
          configId = 'SelectCustomerBusinessUnit';
          customParms = {
            nLocation: oGbThis.oDataEntity?.lrHead?.Location?.Code
          };
          break;

        case 'Consignor':
          configId = 'selectparty_consignor';
          customParms = {
            nCustomer: oGbThis.oDataEntity?.lrHead?.Consignor?.Code
          };
          break;

        case 'Consignee':
          configId = 'selectparty_consignee';
          // customParms = {
          //   nCustomer: oGbThis.oDataEntity?.lrHead?.Consignee?.Code
          // };
          break;
        case 'VehicleNo':
          configId = 'SelectVehicleRtoNumberForLhs';
          customParms = {
            //nCustomer: oGbThis.oDataEntity?.lrHead?.VehicleNo?.Code
          };
          break;
        case 'LRId':
          configId = 'SelectGcListAvailableforDRS_App';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          };
          break;
      }
      const spec = { ConfigId: configId, ComboDialogMode: 0, UserSearchText: userSearchText, UmbrellaSearchText: '%%', ExcludeRowIds: fieldType === 'LRId' ? ManageDrsGcDataActions.getExistingDrsGcRowIds() : '', ProcessExcludeRowIds: true, CustomSearchParms: customParms };
      return new Promise((resolve, reject) => {
        this.oRestApiService.getPostApiResponse('SYS_COMBO_DIALOGS', 'Get_SearchDataList', {SearchSpec: JSON.stringify(spec)}, false, (response: any) => {
          if (!response || response.Result === -10) { reject(new Error(response?.ErrorMsg || 'Could not load options.')); return; }
          try {
            if (!response.DataOutPackets?.Get_SearchDataList) throw new Error('Search response is missing.');
            resolve(JSON.parse(response.DataOutPackets.Get_SearchDataList)?.SearchDataResult?.resultDataRows || []);
          } catch (error) { reject(error); }
        });
      });
    };
  }
  pickLookup(item: any, fieldType: string) {
    this.selectSuggestion(item, fieldType);
    this.oRafaiOrmWrapper.markDataRecordAsUpdated(this.oDRSDataEntity.drsHead);
    this.scan.persist();
  }
  onInputChange(event: any, fieldType: string) {
    const input = (event?.target?.value || '').toLowerCase();
    if (!input) {
      this.clearFilteredLists(fieldType);

      return;
    }
    if (input && input.trim().length >= 3) {
      const sGbComponentId = 'SYS_COMBO_DIALOGS';
      const sContext = 'Get_SearchDataList';

      let configId = '';
      let customParms: any = {};
      let userSearchText = `%${input}%`;

      switch (fieldType) {
        case 'VehicleRtoNo':
          configId = 'SelectGdmVehicle';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;

        //SelectCommonVehicleVendor
        case 'VehicleVendor':
          configId = 'SelectCommonVehicleVendor';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;
        case 'FromLocation':
          configId = 'SelectFromLocation';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;
        case 'ToLocation':
          configId = 'SelectToLocation';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;
        //
        case 'Location':
          configId = 'SelectCustomerLocation';
          customParms = {
            nCustomer: oGbThis.oDataEntity?.lrHead?.Customer?.Code,
            LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          };
          userSearchText = `${input}`; // no % at end
          break;

        case 'BusinessUnit':
          configId = 'SelectCustomerBusinessUnit';
          customParms = {
            nLocation: oGbThis.oDataEntity?.lrHead?.Location?.Code
          };
          break;

        case 'Consignor':
          configId = 'selectparty_consignor';
          customParms = {
            nCustomer: oGbThis.oDataEntity?.lrHead?.Consignor?.Code
          };
          break;

        case 'Consignee':
          configId = 'selectparty_consignee';
          // customParms = {
          //   nCustomer: oGbThis.oDataEntity?.lrHead?.Consignee?.Code
          // };
          break;
        case 'VehicleNo':
          configId = 'SelectVehicleRtoNumberForLhs';
          customParms = {
            //nCustomer: oGbThis.oDataEntity?.lrHead?.VehicleNo?.Code
          };
          break;
        case 'LRId':
          configId = 'SelectGcListAvailableforDRS_App';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          };
          break;
      }

      // Prepare SearchSpec
      const oSearchSpec: any = {
        ConfigId: configId,
        ComboDialogMode: 0,
        UserSearchText: userSearchText,
        UmbrellaSearchText: '%%',
        ExcludeRowIds: '',
        ProcessExcludeRowIds: true,
        CustomSearchParms: customParms
      };

      const oDataInPackets: any = {
        SearchSpec: JSON.stringify(oSearchSpec)
      };

      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse?.DataOutPackets) {
            const aServerConfigs = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);
            const suggestions = aServerConfigs?.SearchDataResult?.resultDataRows || [];

            switch (fieldType) {
              case 'VehicleRtoNo':
                oGbThis.filteredVehicle = suggestions;
                break;
              case 'VehicleVendor':
                oGbThis.filteredVehicleVendor = suggestions;
                break;
              case 'FromLocation':
                oGbThis.filteredFromLocation = suggestions;
                break;
              case 'ToLocation':
                oGbThis.filteredToLocation = suggestions;
                break;
              case 'LRId':
                oGbThis.filteredLrId = suggestions;
                break;
            }

          }
          else {
            oGbThis.clearFilteredLists(fieldType);
          }
        }
      );
    } else {
      oGbThis.clearFilteredLists(fieldType);
    }
  }

  // Clear list when no input
  clearFilteredLists(fieldType: string) {
    switch (fieldType) {
      case 'VehicleRtoNo': oGbThis.filteredVehicle = []; break;
      case 'VehicleVendor': oGbThis.filteredVehicleVendor = []; break;
      case 'FromLocation': oGbThis.filteredFromLocation = []; break;
      case 'ToLocation': oGbThis.filteredToLocation = []; break;
      case 'LRId': oGbThis.filteredLrId = []; break;
    }
  }
  clearField(fieldType: string) {
    switch (fieldType) {
      case 'VehicleRtoNo':
        oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo = { Code: '', Text: '' };
        oGbThis.filteredVehicle = [];
        break;
      case 'VehicleVendor':
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor = { Code: '', Text: '' };
        oGbThis.filteredVehicleVendor = [];
        break;
      case 'FromLocation':
        oGbThis.oDRSDataEntity.drsHead.FromLocation = { Code: '', Text: '' };
        oGbThis.filteredFromLocation = [];
        break;
      case 'ToLocation':
        oGbThis.oDRSDataEntity.drsHead.ToLocation = { Code: '', Text: '' };
        oGbThis.filteredToLocation = [];
        break;
      case 'LRId':
        oGbThis.oLRD = { Code: '', Text: '' };
        oGbThis.filteredLrId = [];
        break;

    }
  }
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'VehicleRtoNo':
        oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor = { Code: suggestion.VehicleVendor_Code, Text: suggestion.VehicleVendor_Text };
        oGbThis.filteredVehicle = [];
        break;

      case 'VehicleVendor':
        oGbThis.oDRSDataEntity.drsHead.VehicleVendor = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.filteredVehicleVendor = [];
        break;

      case 'FromLocation':
        oGbThis.oDRSDataEntity.drsHead.FromLocation = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.filteredFromLocation = [];
        break;

      case 'ToLocation':
        oGbThis.oDRSDataEntity.drsHead.ToLocation = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.filteredToLocation = [];
        break;
      case 'LRId':
        oGbThis.oLRD = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.filteredLrId = [];
        oGbThis.GetLRData(suggestion.Code);
        break;
    }
  }

  getTotalAmount(): number {
    if (!this.oDRSDataEntity?.drsDetails?.length) {
      return 0;
    }

    return this.oDRSDataEntity.drsDetails
      .filter((item: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(item))
      .reduce((sum: number, item: any) => {
        const csAmount = Number(item?.CSAmount) || 0;
        const bookingAmount = Number(item?.BookingAmount) || 0;

        return sum + (csAmount > 0 ? csAmount : bookingAmount);
      }, 0);
  }

  getTotalQuantity(): number {
    if (!this.oDRSDataEntity?.drsDetails?.length) {
      return 0;
    }

    return this.oDRSDataEntity.drsDetails
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum: number, item: any) => {
        return sum + (Number(item?.LrQuantity) || 0);
      }, 0);
  }

  getActiveDetailsCount(): number {
    return this.oDRSDataEntity?.drsDetails
      ?.filter((x: any) => x?.DbAction !== 3)
      ?.length || 0;
  }

  getTotalWeight(): number {
    if (!this.oDRSDataEntity?.drsDetails?.length) {
      return 0;
    }

    return this.oDRSDataEntity.drsDetails
      .filter((x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x))
      .reduce((sum: number, item: any) => {
        return sum + (Number(item?.LrActualWeight) || 0);
      }, 0);
  }


  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
  setupDrsEnableDisableDataMatrix(): void {
    oGbDrsEnableDisableDataMatrix = {
      "AddGcByDevice": new EnableDisableEntry(ControlType.Html, "(oGbThis.lIsGcAddingWithScanner) ? false : true"),
      //"VehicleRtoNo" : new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),
      "VehicleVendor": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "Supervisor": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') ? true : false"),
      "Loader": new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1') ? true : false"),
      "@BAL": new EnableDisableEntry(ControlType.Html, "true"),
      "DrsEntrySave": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),
      //"@ADV" : new EnableDisableEntry(ControlType.Html, "(sSettled=='TRUE')? true : false"),
      "@ADV": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),
      "@FRT": new EnableDisableEntry(ControlType.Html, "oGbThis.isFreightAllowedToChangePostDrsSettled(sSettled) ? false : true"),

    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLhsEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false, oSpecification: EnableDisableEntry = oGbDrsEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = false, sSettled: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */

    if (sControlId == 'DrsEntrySave' || sControlId == '@ADV' || sControlId == '@FRT') {
      var TempStatus = oGbThis.oAppDataLists.TEMPO_SHEET_STATUS.find((x: any) => x.Code === oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code)
      if (TempStatus.RefText == 'SETTLED') {
        sSettled = 'TRUE';
      }
    }


    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        lTelrikEnableState = (lRetValue) ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
      }

      //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
    }
    return lRetValue;
  }

  isFreightAllowedToChangePostDrsSettled(sDrsSettled: string): boolean {
    let lRetValue: boolean = false, lIsAdminUser: boolean = UtilityService.isAdminUser(oGbThis.oLogisticSessionData);

    if (sDrsSettled !== 'TRUE') {
      lRetValue = true;               // if not settled any user can change
    } else if (lIsAdminUser || (!oGbThis.oDRSDataEntity.drsHead.IsDisable)) {
      lRetValue = true;               // else only admin can change
    }
    else if (oGbThis.oDRSDataEntity.drsHead.IsDisable) {
      lRetValue = false;               // disable for all
    }
    else {
      lRetValue = false;              // else not allow to change
    }

    /*
    console.log('Alowed to Change FRT post settled = ' + lRetValue + ' ,Is DRS Settled = ' + sDrsSettled + ' , User Access Class = '
      + oGbThis.oLogisticSessionData.LoginUserAccessClass.Text);
    */

    return lRetValue;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDRSDataEntity.drsHead);


  }

  CheckPreviousDayUnsettledDRS() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oParams = {
      "nLoginBranch": oSessionData.LoginBranch.Code,
    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetUnSettledDRSCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending DRS Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        oGbThis.nPendingDrsCount = oApiResponse.oDataOutPackets.Result1[0].drs_count;
        oGbThis.nPendingSettlementCount = oApiResponse.oDataOutPackets.Result1[0].settlement_count;
        console.log("Pending DRS Count", oGbThis.nPendingDrsCount);
      }
      else { oGbThis.nPendingDrsCount = 0; oGbThis.nPendingSettlementCount = 0; }
    }
    );
  }

  CheckCreditUnFinalSettlementCount() {
    let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oParams = {
      "nLoginBranch": oSessionData.LoginBranch.Code,
    };
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetCreditUnFinalSettlementCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)

    };

    oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Pending DRS Count Response", oApiResponse);
      if (oApiResponse.Result > 0) {
        //oGbThis.nUnsettledcreditdrsCount = oApiResponse.oDataOutPackets.Result1[0].CreditUnFinalSettlementCount;
        oGbThis.nUnsettledcreditdrsCount = 0;


      }
      else {
        oGbThis.nUnsettledcreditdrsCount = 0;
      }
    }
    );
  }
  CheckCreditUnFinalSettlementCount1() {
    let sContext = 'executesp',
      sComponentIdT = 'LGT_TOOLS',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    const oParams = {
      "LoginBranchRowid": oSessionData.LoginBranch.Code
    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetCreditUnFinalSettlementCount",
      "SendSessionData": "False",
      "Parms": JSON.stringify(oParams)
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sComponentIdT,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        console.log("Credit Settlement Count Response", oApiResponse);

        if (oApiResponse.Result > 0) {
          oGbThis.nCreditUnFinalSettlementCount =
            oApiResponse.oDataOutPackets.Result1[0].CreditUnFinalSettlementCount;

          console.log("Credit UnFinal Settlement Count",
            oGbThis.nCreditUnFinalSettlementCount);
        }
        else {
          oGbThis.nCreditUnFinalSettlementCount = 0;
        }
      }
    );
  }



  GetLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oDrsAppliedCharges: any = {};
      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oAppLrDataLists = oGbThis.oLRData;
      oGbThis.oReceiver = oGbThis.oLRData[0].LrConsignee;
      oDrsAppliedCharges = JSON.parse(oApiResponse.DataOutPackets["DrsAppliedCharges"]);
      oGbThis.oDRSDataEntity.chargesDetails.forEach(function (oChargesDetail: any) {
        let dAppliedAmount: number = parseFloat(oDrsAppliedCharges[oChargesDetail.chrg_code].AppliedAmount);
        const element = document.getElementById('DY' + oChargesDetail.RowId) as HTMLInputElement | null;

        if (element) {
          element.disabled = false;

          if (dAppliedAmount > 0) {
            oChargesDetail.chrg_value = dAppliedAmount;
            element.disabled = true;
          }
        }
      });
      oGbThis.addLrtoGrid();
      oGbThis.filteredLrId = [];
      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus();

    });
  }

  GetMultiLRData(LRID: number): void {
    let lReadyToCallApi = false, sContext = 'GetLRData',
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "sLoginBranchRowId": oSessionData.LoginBranch.Code,
      "sPartyRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oLRData = JSON.parse(oApiResponse.DataOutPackets["LRDetailsData"]);
      oGbThis.oReceiver = oGbThis.oLRData[0].LrConsignee;
      let addval: number = 0;

      for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
        oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
      }

      oGbThis.oTDS = 0;

      oGbThis.oDeduction = 0;

      oGbThis.oLRData[0].TDS = oGbThis.oTDS;
      oGbThis.oLRData[0].Deduction = oGbThis.oDeduction;
      oGbThis.oLRData[0].Receiver = oGbThis.oReceiver;
      oGbThis.oLRData[0].AdditionalCharges = addval.toFixed(2);
      oGbThis.oLRData[0].CSAmount = addval + parseFloat(oGbThis.oLRData[0].BookingAmount);
      let oAppLrDataListsEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord));
      oAppLrDataListsEmptyRecord = oGbThis.oLRData[0];

      oGbThis.oAppLrDataLists.push(oAppLrDataListsEmptyRecord);

      ManageDrsGcDataActions.addSelectedGcsToDrsEntity();

      // let WsLRID: number=0;
      // WsLRID=parseInt(oGbThis.oLRData[0].Code)
      // let bkBookingAmount: number= parseFloat(oGbThis.oLRData[0].BookingAmount)
      //     if(bkBookingAmount > 0)
      //     {
      //       oGbThis.GetBookingChargesByLR(WsLRID)
      //     }
      oGbThis.oTDS = 0;
      oGbThis.oDeduction = 0;
      oGbThis.oReceiver = "";
      oGbThis.oAppLrDataLists.length = 0;
      // ManageCashSummary.refreshCashSummaryData();
      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus();

    });
  }

  addLrtoGrid(): void {

    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oDRSDataEntity.chargesDetails[i].title + " " + oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
    }
    oGbThis.oAppLrDataLists[0].Receiver = oGbThis.oReceiver;
    oGbThis.oAppLrDataLists[0].AdditionalCharges = addval;
    oGbThis.oAppLrDataLists[0].CSAmount = addval + parseFloat(oGbThis.oAppLrDataLists[0].BookingAmount);

    if (ManageDrsGcDataActions.isAllowGcsToAddInNewMode()) {
      ManageDrsGcDataActions.addSelectedGcsToDrsEntity();
      oGbThis.oReceiver = "";
      //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDRSDataEntity.drsHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');
    }
    oGbThis.oLRD = { Code: '', Text: '' };
    // console.log(oGbThis.oAppLrDataLists[0].toList());
  }
  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageDrsGcDataActions.removeSelectedGcFromDrsEntity(sTargetId);
  }

  onClickEditClickGcNo() {
    //alert(oGbThis.oLRwID);
    let addval: number = 0;
    for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      console.log(oGbThis.oDRSDataEntity.chargesDetails[i].title + " " + oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
      addval = addval + parseFloat(oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value);
    }
    // alert(addval);
    let item: any;
    item = oGbThis.oDRSDataEntity.drsDetails.find((x: any) => x.RowId === oGbThis.oLRwID);
    if (item) {
      if (item.BookingAmount == null) {
        item.BookingAmount = 0;
      }
      item.AdditionalCharges = addval;
      item.CSAmount = addval + parseFloat(item.BookingAmount);
      item.Receiver = oGbThis.oReceiver;
      ///alert(item.CSAmount);
      if (item.drsSalesCharge.length > 0) {
        let arrID: any = [];


        for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          var Charge = item.drsSalesCharge.find((x: any) => x.ChargesType === oGbThis.oDRSDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            arrID.push(parseInt(Charge.RowId));
            //oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value=Charge.ChargesAmount;
          }

        }

        arrID.forEach((element: any) => {

          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), item.drsSalesCharge);
          oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, item.drsSalesCharge)

        });


      }

      for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {

        let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
        oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDRSDataEntity.chargesDetails[i].RowId;
        oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code;
        oNewCashChargDetailEmptyRecord.LrID = item.DocumentID;
        oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value;

        if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== null) {
          if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== 0) {

            oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
            item.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
          }
        }

      }
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
      let sSMsg: string = "Gc No '{0}' updated to DRS";
      sSMsg = sSMsg.replace('{0}', oGbThis.oLRD);
      //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', sSMsg,['ok']);
    }
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;
    oGbThis.oReceiver = '';
    for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
    }

  }
  onClickEditCancelGcNo() {
    oGbThis.ISEDIT = false;
    oGbThis.oLRD = '';
    oGbThis.oLRwID = 0;
    oGbThis.oReceiver = '';
    for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
      oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
    }
  }
  onClickEditGcNo(oDrsDtl: any) {

    oGbThis.ISEDIT = true;
    oGbThis.oLRD.Text = oDrsDtl.LrText;
    oGbThis.oLRwID = oDrsDtl.RowId;


    let item: any;
    item = oGbThis.oDRSDataEntity.drsDetails.find((x: any) => x.RowId === oDrsDtl.RowId);
    if (item) {

      oGbThis.oReceiver = item.Receiver;
      let odrsSalesCharge: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(item.drsSalesCharge)
      if (odrsSalesCharge.length > 0) {


        for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          var Charge = odrsSalesCharge.find(x => x.ChargesType === oGbThis.oDRSDataEntity.chargesDetails[i].RowId && parseInt(x.ChargesHeadID) === parseInt(oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code));
          if (Charge) {
            oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = Charge.ChargesAmount;
          }
          else {
            oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
          }
        }
      }
      else {
        for (var i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
        }
      }
    }
  }



  onClickBackToDrsViewList(oEvent: any) {
    let sRoutePath: string = "DRSList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  SetPurchasechargeValue(): void {
    if (oGbThis.oDRSDataEntity.drsPurchaseCharges.length > 0) {

      for (let i = 0; i < oGbThis.oDRSDataEntity.drsPurchaseCharges.length; i++) {

        let item: any;
        //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
        item = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => x.RowId === oGbThis.oDRSDataEntity.drsPurchaseCharges[i].ChargeHead);
        if (item) {
          item.chrg_value = oGbThis.oDRSDataEntity.drsPurchaseCharges[i].Amount;
        }

      }
    }

  }

  SetupPurchasechargeValue(): void {

    for (let i = 0; i < oGbThis.oDRSDataEntity.chargePurchaseDetails.length; i++) {

      let item: any;

      item = oGbThis.oDRSDataEntity.drsPurchaseCharges.find((x: any) => x.ChargeHead === oGbThis.oDRSDataEntity.chargePurchaseDetails[i].RowId);
      if (item) {
        item.Amount = oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value;
        //item.DataState.DBAction=RafaiOrmDBActionState.Update;

      }
      else {
        let oNewDRSPurchaseChargesEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSPurchaseChargesEmptyRecord));
        oNewDRSPurchaseChargesEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewDRSPurchaseChargesEmptyRecord.ChargeHead = oGbThis.oDRSDataEntity.chargePurchaseDetails[i].RowId;
        oNewDRSPurchaseChargesEmptyRecord.ParentRowId = -1;
        oNewDRSPurchaseChargesEmptyRecord.Amount = oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value;

        if (oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !== null) {
          if (oGbThis.oDRSDataEntity.chargePurchaseDetails[i].chrg_value !== 0) {
            oGbThis.oDRSDataEntity.drsPurchaseCharges.push(oNewDRSPurchaseChargesEmptyRecord);
          }
        }
      }
    }

  }



  DRSError(): string {
    let sCompLoctn: string = oGbThis.oAppVariables['LGT_IS_COM_LOCTN']

    let strString: string = "";
    let isval: boolean = true;
    if (oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code == -1) {
      isval = false;
      strString = "{Please select Vehicle No.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }
    if (sCompLoctn == "1") {
      if (oGbThis.oDRSDataEntity.drsHead.FromLocation.Code == -1) {
        isval = false;
        strString = "{Please select From Location.}";
      }
      else if (oGbThis.oDRSDataEntity.drsHead.ToLocation.Code == -1) {
        isval = false;
        strString = "{Please select To Location.}";
      }
    }
    if (oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Code != -1) {

      let vehicleNo = oGbThis.oDRSDataEntity.drsHead.VehicleRtoNo.Text;
      const validationMsg = UtilityService.validateVehicleNumber(vehicleNo);
      if (validationMsg) {
        isval = false;
        strString = `{${validationMsg}}`;
      }

    }

    else if (oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Code == -1) {
      isval = false;
      strString = "{Please select Vehicle Vendor.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    }
    else if (sCompLoctn == "1") {
      if (oGbThis.oDRSDataEntity.drsHead.FromLocation.Code == -1) {
        isval = false;
        strString = "{Please select From Location.}";
      }
      else if (oGbThis.oDRSDataEntity.drsHead.ToLocation.Code == -1) {
        isval = false;
        strString = "{Please select To Location.}";
      }
    }

    else if (oGbThis.oDRSDataEntity.drsHead.VehicleVendor.Text === 'MARKET VEHICLE') {
      const freightCharge = oGbThis.oDRSDataEntity.chargePurchaseDetails.find(
        (x: any) => x.chrg_code === '@FRT'
      );

      if (!freightCharge || parseFloat(freightCharge.chrg_value) <= 0) {
        isval = false;
        strString = "{Please enter Freight Amount.}";
      }
    }

    // else if(oGbThis.oDRSDataEntity.drsHead.DriverName==null || oGbThis.oDRSDataEntity.drsHead.DriverName=="")
    // {
    //   isval=false;
    //   strString="{Please Enter Driver Name.}";
    //   //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    // }
    else if (oGbThis.oDRSDataEntity.drsHead.DriverNumber != null && (oGbThis.oDRSDataEntity.drsHead.DriverNumber != "" && oGbThis.oDRSDataEntity.drsHead.DriverNumber.toString().length < 10)) {

      isval = false;
      strString = "{Please Enter Valid Mobile Number.}";

    }


    if (sGbEntityRowId == '-1' && oGbThis.oAppVariables?.LGT_IS_COM_GODOWN == '1') {
      if (oGbThis.oDRSDataEntity.drsHead.GodownName.Code < 0) {
        isval = false;
        strString = "{Please select Godown From Login Page}";
      }
    }
    if (strString.length < 1) {

      if (!ManageDrsGcDataActions.isDRSContainsAtLeastOneGC()) {
        isval = false;
        strString = "{Please select alteast one LR}";
      }
    }

    if (strString.length < 1) {

      oGbThis.oTotal = 0;
      let oADV: number = 0;
      let oBal: number = 0;

      let Purchaseitems: any;
      //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      Purchaseitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => (x.chrg_code !== '@ADV' && x.chrg_code !== '@BAL'));
      if (Purchaseitems != null) {
        if (Purchaseitems.chrg_value !== null) {
          if (Purchaseitems.chrg_value !== 0) {
            oGbThis.oTotal = oGbThis.oTotal + parseFloat(Purchaseitems.chrg_value);
          }
        }
      }

      let PurchaseAdvitems: any;
      //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      PurchaseAdvitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => (x.chrg_code === '@ADV'));
      if (PurchaseAdvitems != null) {
        oADV = parseFloat(PurchaseAdvitems.chrg_value);
      }

      let PurchaseBalitems: any;
      //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
      PurchaseBalitems = oGbThis.oDRSDataEntity.chargePurchaseDetails.find((x: any) => (x.chrg_code === '@BAL'));
      if (PurchaseBalitems != null) {
        oBal = parseFloat(PurchaseBalitems.chrg_value);
      }



      if (oGbThis.oTotal < oADV) {
        isval = false;
        strString = "{Total amount less than advance.}";
      }
      if (strString.length < 0) {
        if (parseFloat((oGbThis.oTotal - oADV).toString()).toFixed(2) != parseFloat(oBal.toString()).toFixed(2)) {
          isval = false;
          strString = "{Balance amount not correct.}";
        }
      }

    }

    return strString;
  }

  decimalFilter(event: any) {
    const reg = /^\d*(\.\d{0,2})?$/;
    let input = event.target.value + String.fromCharCode(event.charCode);


    if (!reg.test(input)) {

      event.preventDefault();
      //event.target.value=0;
    }
  }

  defaultFilters(event: any, item: any) {
    if (event.target.value == '') {
      item.chrg_value = 0;
    }
    // const reg = /^\d*(\.\d{0,2})?$/;
    // let input = event.target.value + String.fromCharCode(event.charCode);


    // if (!reg.test(input)) {

    //     event.preventDefault();
    //     item.chrg_value=0;
    //     //event.target.value=0;
    // }
  }


  IntFilter(event: any) {
    const reg = /^\d*$/;
    let input = event.target.value + String.fromCharCode(event.charCode);

    if (!reg.test(input)) {
      event.preventDefault();
    }
  }



  DrsPrint(): void {
    // let sDrsPrintUrl: string = oGbThis.oAppVariables['LGT_Drs_PRINT_URL'],
    //   oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    // sDrsPrintUrl = sDrsPrintUrl.replace('{0}', oGbThis.oDRSDataEntity.drsHead.DrsId).replace('{1}', oSessionData.LoginUser.Code);
    // sDrsPrintUrl = sDrsPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    // oGbThis.addDebugInfo(sDrsPrintUrl);
    // window.open(sDrsPrintUrl);
  }
  // BalanceDisble(item)
  // {
  //   return ((item.chrg_code == '@BAL') ? true: false)
  // }
  filterItemsOfType(type: any) {
    if (type == '1') {
      return oGbThis.oDRSDataEntity.chargePurchaseDetails.filter((x: any) => x.chrg_code !== '@ADV' && x.chrg_code != '@BAL');
    }
    else {
      return oGbThis.oDRSDataEntity.chargePurchaseDetails.filter((x: any) => x.chrg_code === '@ADV' || x.chrg_code === '@BAL');
    }

  }





  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getBookingChargesByLR(lr_row_id: number, DRDttID: any): void {
    let lReadyToCallApi = false, sContext = 'getBookingChargesByLR';
    let oDataInPackets: any = {
      "lr_row_id": lr_row_id.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oBookingDataEntity = JSON.parse(oApiResponse.DataOutPackets["BookingChargesByLRDataEntity"]);

      if (oGbThis.oBookingDataEntity.oChargesDetails.length > 0) {
        for (let i = 0; i < oGbThis.oBookingDataEntity.oChargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oBookingDataEntity.oChargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oBookingDataEntity.oChargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = lr_row_id;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value;

          if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== null) {
            if (oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value !== 0) {
              oGbThis.oBookingDataEntity.oChargesDetails[i].chrg_value = 0;

              let item: any;
              //oGbThis.oDRSDataEntity.CashHead.find(x => x.RowId === oSelectedLr.ParentRowId).CGST=oGbThis.oCalulateGST.oGSTDATA[i].CGST;
              item = oGbThis.oDRSDataEntity.drsDetails.find((x: any) => x.RowId === DRDttID);
              if (item) {
                item.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
              }

            }
          }
        }
      }
    });
  }
  onPrintDRSClick(oEntityInfo: any): void {
    console.log('onPrintDRSClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDRSDataEntity.drsHead.DRSNo : oEntityInfo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_DRS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Code);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  onPrintGatepassClick(oEntityInfo: any): void {
    console.log('onPrintGatepassClick')
    let sId: string = (Object.keys(oEntityInfo).length < 1) ? oGbThis.oDRSDataEntity.drsHead.DRSNo : oEntityInfo.DRSNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_GATEPASS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginGodown.Text);

    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  onClickNewEntry(oEvent: any, sEntityRowId: any) {
    if(String(sEntityRowId)==='-1')this.scan.newEntry();

    let sRoutePath: string =
      (oGbThis.lIsCommonMigratedDrsVersion) ? '/domain/DRSEntry' : '/domain/DrsEntryCommon';

    oGbThis.oRouter.navigate(
      [sRoutePath],
      {
        queryParams: {
          ScanDraftId: String(sEntityRowId)==='-1' ? Date.now().toString(36)+'-'+Math.random().toString(36).slice(2) : null,
          EntityRowId:
            (typeof sEntityRowId === 'string' ||
              typeof sEntityRowId === 'number')
              ? sEntityRowId
              : -1
        },
        replaceUrl: true
      }
    );
  }

  /* Pradeep 08-05-2025 Handy scan changes/additions */
  onGcTabClick(oEvent: any) {
    if (oGbThis.lIsGcAddingWithScanner) {
      oGbThis.sActiveDataTab = oEvent.target.id;
    }
  }

  onGcAddByScannerToggle(oEvent: any) {
    ManageDrsGcScanFlow.resetDrsScanStateOfPage();
  }

  onGcAddByScan(oEvent: any) {
    let oScannedGcNo: ScannedDocInfo = { "Filtered": true, "DocNo": oGbThis.sScannedGcNo, "Index": 0 },
      nNextScanIndex: number = oGbThis.aScannedGcList.length, aSortedGcList: ScannedDocInfo[] = [];
    oGbThis.ScannedGcNoElement.nativeElement.focus();

    if (ManageDrsGcScanFlow.canScannedGcAddedToList(oGbThis.sScannedGcNo)) {
      oScannedGcNo.Index = nNextScanIndex;
      oGbThis.aScannedGcList.push(oScannedGcNo);

      aSortedGcList = oGbThis.aScannedGcList.sort((a: ScannedDocInfo, b: ScannedDocInfo) => b.Index - a.Index);
      oGbThis.aScannedGcNo = aSortedGcList;
    } else {
      ManageMsgPanel.showScreenMessage('error', "Gc No '{0}' already exists in Scanned GC list or DRS details".replace("{0}", oGbThis.sScannedGcNo), oGbThis);
    }
    oGbThis.sScannedGcNo = '';

  }

  removeScannedGcNo(oEvent: any) {
    ManageDrsGcScanFlow.removeScannedGcNo(oEvent.target.id.split('-')[1]);
  }

  onGcFilterInput(oEvent: any) {
    console.log(oGbThis.sFilterGcBy);
    oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo) {
      if (oGbThis.sFilterGcBy.length === 0) {
        oScannedGcNo.Filtered = true;
      } else if (oScannedGcNo.DocNo.indexOf(oGbThis.sFilterGcBy) > -1) {
        oScannedGcNo.Filtered = true;
      } else {
        oScannedGcNo.Filtered = false;
      }
    });
  }

  addScannedGcsToDrs(oEvent: any) {
    console.log('Arrived in addScannedGcsToDrs()');
    ManageDrsGcScanFlow.getExtendedInfoForScannedGcs();
  }
}


/*
  Manage all difference logical code blocks to process for GCs deletion/additions to Drs entity, summary totals
  will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
*/
ManageDrsGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDRSDataEntity.drsHead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDRSDataEntity.drsHead),
      lDrsTypeAndToBranchSelected: boolean = true;

    return lDrsTypeAndToBranchSelected;
  },
  isDRSContainsAtLeastOneGC: function (): boolean {
    let aDRSGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDRSDataEntity.drsDetails),
      lRetValue: boolean = (aDRSGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getNonDeletedDrsDetails: function (): any[] {
    let aDrsDetailsRecords: any[] = [];

    oGbThis.oDRSDataEntity.drsDetails.forEach((oDrsDetailRow: any) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oDrsDetailRow)) {
        aDrsDetailsRecords.push(oDrsDetailRow);
      }
    });

    return aDrsDetailsRecords;
  },
  getExistingDrsGcRowIds: function (): string {
    let aRetValue: string[] = [], aDrsDetailsRecords: any[] = ManageDrsGcDataActions.getNonDeletedDrsDetails();

    aDrsDetailsRecords.forEach(function (oDrsDetailsRecord: any) {
      aRetValue.push(oDrsDetailsRecord.DocumentID.toString());
    });

    console.log("getExistingDrsGcRowIds " + aRetValue);

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Code,
      aDrsDetailsRecords: any[] = ManageDrsGcDataActions.getNonDeletedDrsDetails();

    lRetValue = aDrsDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.DocumentID) === parseInt(sLrId)) ? true : false;
      console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DocumentID + ',' + oSelectedGcRecord.sLrId);
      return lFound;
    });

    return lRetValue;
  },
  addSelectedGcsToDrsEntity: function (): void {
    let lIsGcNoAlreadyExists: boolean = false,
      lIssSingleLr: boolean = false,
      sDuplicateMsg: string = "Gc No '{0}' already added to Drs, cannot add again",
      sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";

    lIsGcNoAlreadyExists = ManageDrsGcDataActions.isGcNoAlreadyExists(oGbThis.oAppLrDataLists[0]);
    console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
    if (lIsGcNoAlreadyExists) {
      sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists[0].Text);
      oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
    }
    if (!lIsGcNoAlreadyExists) {

      oGbThis.oAppLrDataLists.forEach((oSelectedLr: any) => {
        let DRDttID = UtilityService.getRandomRowId();
        let oNewDRSDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSDetailEmptyRecord));
        oNewDRSDetailEmptyRecord.RowId = DRDttID;
        oNewDRSDetailEmptyRecord.EntryDate = oGbThis.oDRSDataEntity.drsHead.EntryDate;
        oNewDRSDetailEmptyRecord.DocumentStatus.Code = oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code;
        oNewDRSDetailEmptyRecord.DocumentID = oSelectedLr.Code;
        oNewDRSDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewDRSDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewDRSDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;

        oNewDRSDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewDRSDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewDRSDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewDRSDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewDRSDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewDRSDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        oNewDRSDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewDRSDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewDRSDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewDRSDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType.Code;
        oNewDRSDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType.Text;
        oNewDRSDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewDRSDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewDRSDetailEmptyRecord.DirectDelivery = false;
        oNewDRSDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewDRSDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewDRSDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewDRSDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;

        oNewDRSDetailEmptyRecord.drsSalesCharge = JSON.parse(JSON.stringify(oGbThis.oDRSDetailSaleChargeEmptyRecord));

        for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {

          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDRSDataEntity.chargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = oSelectedLr.Code;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value;

          if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== null) {
            if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== 0) {

              oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
              oNewDRSDetailEmptyRecord.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
            }
          }
        }
        oGbThis.oDRSDataEntity.drsDetails.push(oNewDRSDetailEmptyRecord);

        let bkBookingAmount: number = parseFloat(oSelectedLr.BookingAmount)


      });


    }
    oGbThis.oAppLrDataLists.length = 0;
    const lrNoInput = document.querySelector("input[name='LrNo_input']") as HTMLInputElement | null;
    if (lrNoInput) {
      lrNoInput.value = '';
      lrNoInput.focus();
    }

    // $("input[name='LrNo_input']").val('');
    // $("input[name='LrNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
    // $("input[name='LrNo_input']").focus();

    //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
    return;
  },
  removeSelectedGcFromDrsEntity: function (sTargetId: string): void {
    let nDrsDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nDrsDtlRowId, oGbThis.oDRSDataEntity.drsDetails);
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nDrsDtlRowId, oGbThis.oDRSDataEntity.drsDetails);
    let oDataRecord: any = oGbThis.oDRSDataEntity.drsDetails[nRecordIndex];


    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oDRSDataEntity.drsDetails);
    let nDrsDtlLrId: number = parseInt(sTargetId.split('-')[0], 10)

    // let item : any;
    // item=oGbThis.oDRSDataEntity.drsDetails.find(x => x.RowId === nDrsDtlRowId);
    //         if(item)
    //         {
    //             if(item.drsSalesCharge.length > 0)
    //             {
    //                 item.drsSalesCharge.forEach((element, index) => {
    //                   oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, item.drsSalesCharge);
    //               });
    //             }
    //         }

  }
}

// ManageDrsClientValidations = {
//   isDrsEntryReadyToSave: function(): string {
//     let sValidationResult: string = ManageDrsClientValidations.checkDrsHeaderData(),
//       nMaxGcNosAllowed: number = parseInt(oGbThis.oAppVariables["MAX_ITEM_IN_Drs"]),
//       aNonDeletedDrsDetails: any[] = [], nNoOfGcNosInDrs: number = 0,
//       lIsFtlDrsEntry: boolean = ManageDrsTypeState.CodeWiseRefText[oGbThis.oDRSDataEntity.drsHead.DrsType.Code] === 'FTL_Drs' ? true : false;

//     if (sValidationResult.length < 1) {
//       aNonDeletedDrsDetails = ManageDrsGcDataActions.getNonDeletedDrsDetails();
//       nNoOfGcNosInDrs = aNonDeletedDrsDetails.length;

//       if (nNoOfGcNosInDrs < 1) {
//         sValidationResult = 'Please add at least one GC to Drs';
//       } else if (lIsFtlDrsEntry) {
//         if (nNoOfGcNosInDrs > 1) {
//           sValidationResult = "For FTL Drs Type only one GC can be added into Drs.";
//         }
//       } else if (nNoOfGcNosInDrs > nMaxGcNosAllowed) {
//         sValidationResult = "Number of GCs added are '{0}'. It exceeded max limit, only '{1}' GCs can be added into Drs.";
//         sValidationResult = sValidationResult.replace('{0}',nNoOfGcNosInDrs.toString()).replace('{1}',nMaxGcNosAllowed.toString());
//       }
//     }

//     return sValidationResult;
//   },
//   checkDrsHeaderData: function(): string {
//     let sHeaderDataMsg: string = '', aInvalidFields: string[] = [],
//       aHeaderMandaotryFields: any[] = [
//         //{ "Field": "ToBranch", "Label": "To Branch" },
//         { "Field": "VehicleRtoNo", "Label": "Vehicle No" },
//         //{ "Field": "VehicleType", "Label": "Vehicle Type" },
//         { "Field": "VehicleVendor", "Label": "Vehicle Vendor" },
//         //{ "Field": "VehicleNature", "Label": "Vehicle Nature" },
//         { "Field": "Loader", "Label": "Loader" },
//         { "Field": "Supervisor", "Label": "Supervisor" },
//         //{ "Field": "DriverName", "Label": "DriverName" }
//       ];

//     aHeaderMandaotryFields.forEach(oElement => {
//       if (oGbThis.oDRSDataEntity.drsHead[oElement.Field].Code === '-1') {
//         aInvalidFields.push(oElement.Label);
//       }
//     });

//     if (aInvalidFields.length > 0) {
//       sHeaderDataMsg = 'Please enter data for ({0}).'.replace('{0}', aInvalidFields.join());
//     }
//     return sHeaderDataMsg;
//   }
// }

ManageDrsGcScanFlow = {
  resetScanGcData: function (): void {
    oGbThis.sScannedGcNo = '';
    oGbThis.aScannedGcList = [];
    oGbThis.sFilterGcBy = '';
    oGbThis.sSearchGcInDrsTable = "";
  },
  resetDrsScanStateOfPage: function (): void {
    oGbThis.sActiveDataTab = (oGbThis.lIsGcAddingWithScanner) ? 'AddGcByDevice' : 'AddGcManually';
    ManageDrsGcScanFlow.resetScanGcData();
  },
  getAllScannedGcNos: function (): string {
    let sRetValue: string = '', aScannedGcNos: string[] = [];

    oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo) {
      aScannedGcNos.push(oScannedGcNo.DocNo);
    });
    sRetValue = aScannedGcNos.join(",");
    return sRetValue;
  },
  removeScannedGcNo(sClickedGcNo: string): void {
    let nWhichIndexToRemove: number = -1;

    oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo, nIndex: number) {
      if (oScannedGcNo.DocNo === sClickedGcNo) { nWhichIndexToRemove = nIndex; }
    });
    oGbThis.aScannedGcList.splice(nWhichIndexToRemove, 1);
  },
  canScannedGcAddedToList: function (sScannedGcNo: string) {
    let lRetValue: boolean = true, aDrsDetailsRecords: any[] = ManageDrsGcDataActions.getNonDeletedDrsDetails(), nFoundGcCounter: number = 0;

    aDrsDetailsRecords.forEach(function (oDrsDetailRecord: any) {
      if (oDrsDetailRecord.LrText === sScannedGcNo) {
        nFoundGcCounter++;
      }
    });

    if (nFoundGcCounter < 1) {
      oGbThis.aScannedGcList.forEach(function (oScannedGcNo: ScannedDocInfo) {
        if (oScannedGcNo.DocNo === sScannedGcNo) {
          nFoundGcCounter++;
        };
      });
    }

    lRetValue = (nFoundGcCounter > 0) ? false : true;
    return lRetValue;
  },
  getExtendedInfoForScannedGcs: function (): void {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let oDataSaveInfo: any = {}, sContext = "getExtendedInfoForScannedGcs", sAllScannedGcNos: string = ManageDrsGcScanFlow.getAllScannedGcNos(),
      oSqlParms: any = {
        "nTopRows": '10000',
        "sUserSearchText": '%',
        "sUmbrellaSearchText": '%',
        "sExcludeRowIds": "",
        "sLoginBranchRowId": oSessionData.LoginBranch.Code,
        "sCustRowId": '',
        "sScannedGcNos": ManageDrsGcScanFlow.getAllScannedGcNos()
      },
      oDataInPackets: any = { "getExtendedInfoForScannedGcs": JSON.stringify(oSqlParms) };

    if (oGbThis.aScannedGcList.length < 1) {
      ManageMsgPanel.showScreenMessage('error', "No GCs scanned, please at least add one GC and click Add to Drs", oGbThis);
    } else {
      ManageMsgPanel.showScreenMessage('info', "Getting data for server for scanned GC list", oGbThis);
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        let nRejectedGcCount: number = parseInt(oApiResponse.DataOutPackets["RejectedGcCount"]),
          aGcDataToDrs: any[] = JSON.parse(oApiResponse.DataOutPackets["Data"]), lShowSuccessMsg: boolean = false;
        console.log('API call done ' + aGcDataToDrs.length + ',' + nRejectedGcCount + ',' + oApiResponse.DataOutPackets["StatusMsg"]);
        if (nRejectedGcCount < 1) {
          ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aGcDataToDrs, SearchDataMode.Dialog);
          oGbThis.aScannedGcList = [];
          lShowSuccessMsg = true;

        } else if ((nRejectedGcCount > 0) && (aGcDataToDrs.length === 0)) {
          ManageMsgPanel.showScreenMessage('error', 'No valid GC to add to DRS from scanned GC list. Please scan and add valid GCs.', oGbThis);

        } else if ((nRejectedGcCount > 0) && (aGcDataToDrs.length > 0)) {
          oGbThis.oComboDialogService.openConfirmDialog('AddScannedGcsToDrs', 'Confirm to Add',
            oApiResponse.DataOutPackets["StatusMsg"], ['Add Verified GCs to Drs', 'Cancel'], function (sDialogId: string, sButtonText: string) {
              if (sButtonText !== 'Cancel') {
                ManageDrsGcScanFlow.addSelectedGcsToDrsEntity(aGcDataToDrs, SearchDataMode.Dialog);
                oGbThis.aScannedGcList = [];
                lShowSuccessMsg = true;
              }
            });
        }

        if (lShowSuccessMsg) {
          ManageMsgPanel.showScreenMessage('info', "Scan more GC nos or save DRS if all are added to Drs", oGbThis);
          oGbThis.onClickEditClickGcNo();
          console.log("oGbThis.oDRSDataEntity?.drsDetails", oGbThis.oDRSDataEntity?.drsDetails)
        }
      });
    }
  },
  addSelectedGcsToDrsEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lIsGcNoAlreadyExists: boolean = false;
    console.log('addSelectedGcsToDrsEntity() 01 ' + aSelectedGcRecords.length);

    if (!lIsGcNoAlreadyExists) {
      aSelectedGcRecords.forEach(function (oSelectedLr: any) {
        let DRDttID = UtilityService.getRandomRowId();
        let oNewDRSDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSDetailEmptyRecord));
        oNewDRSDetailEmptyRecord.RowId = DRDttID;
        oNewDRSDetailEmptyRecord.EntryDate = oGbThis.oDRSDataEntity.drsHead.EntryDate;
        oNewDRSDetailEmptyRecord.DocumentStatus.Code = oGbThis.oDRSDataEntity.drsHead.DRSStatus.Code;

        oNewDRSDetailEmptyRecord.DocumentID = oSelectedLr.Code;
        oNewDRSDetailEmptyRecord.Receiver = oSelectedLr.Receiver;
        oNewDRSDetailEmptyRecord.LrText = oSelectedLr.Text;
        oNewDRSDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewDRSDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewDRSDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewDRSDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewDRSDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewDRSDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewDRSDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        //  oNewDRSDetailEmptyRecord.LrConsigneeCode = oSelectedLr.LrConsigneeCode;
        oNewDRSDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewDRSDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewDRSDetailEmptyRecord.LrFromBranch = oSelectedLr.LrFromBranch;
        oNewDRSDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
        oNewDRSDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
        oNewDRSDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewDRSDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewDRSDetailEmptyRecord.DirectDelivery = false;
        oNewDRSDetailEmptyRecord.AdditionalCharges = oSelectedLr.AdditionalCharges;
        oNewDRSDetailEmptyRecord.CSAmount = oSelectedLr.CSAmount;
        oNewDRSDetailEmptyRecord.BookingAmount = oSelectedLr.BookingAmount;
        oNewDRSDetailEmptyRecord.last_lr_ops_status2app_elm = oSelectedLr.LrStatusID;

        oNewDRSDetailEmptyRecord.drsSalesCharge = JSON.parse(JSON.stringify(oGbThis.oDRSDetailSaleChargeEmptyRecord));

        for (let i = 0; i < oGbThis.oDRSDataEntity.chargesDetails.length; i++) {
          let oNewCashChargDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oDRSSaleChargeEmptyRecord));
          oNewCashChargDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewCashChargDetailEmptyRecord.ChargesType = oGbThis.oDRSDataEntity.chargesDetails[i].RowId;
          oNewCashChargDetailEmptyRecord.ChargesHeadID = oGbThis.oDRSDataEntity.chargesDetails[i].Charge_Type.Code;
          oNewCashChargDetailEmptyRecord.LrID = oSelectedLr.Code;
          oNewCashChargDetailEmptyRecord.ChargesAmount = oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value;

          if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== null) {
            if (oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value !== 0) {
              oGbThis.oDRSDataEntity.chargesDetails[i].chrg_value = 0;
              oNewDRSDetailEmptyRecord.drsSalesCharge.push(oNewCashChargDetailEmptyRecord);
            }
          }
        }
        oGbThis.oDRSDataEntity.drsDetails.push(oNewDRSDetailEmptyRecord);
        let bkBookingAmount: number = parseFloat(oSelectedLr.BookingAmount)
        // if(bkBookingAmount > 0)
        // {
        //  oGbThis.getBookingChargesByLR(parseInt(oSelectedLr.Code),DRDttID)
        // }
      });
    }
    oGbThis.oAppLrDataLists.length = 0;
    const lrNoInput = document.querySelector("input[name='LrNo_input']") as HTMLInputElement | null;
    if (lrNoInput) {
      lrNoInput.value = '';
      lrNoInput.focus();
    }
    return;
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    const panel = document.querySelector('p.msg-panel');
    const icon = panel?.querySelector('i');
    panel?.setAttribute('data-xtype', sMsgType);
    if (icon) {
      icon.className = sMsgType === 'error' ? 'fa fa-times-circle' : 'fa fa-info-circle';
    }
  }
}
