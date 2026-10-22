import {scanSearch,exactScanMatch} from 'src/framework/scannerServices/scan-lookup';





import {deliveryQuantity} from 'src/framework/scannerServices/delivery-package-rows';
import {parsePackageCode} from 'src/framework/scannerServices/package-scan';

import { AppDatePipe } from 'src/app/shared/date-time';
import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
  IonToggle, IonChip, IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment,
  IonMenuButton, IonFooter
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle, printOutline, saveOutline, createOutline, eyeOutline
} from 'ionicons/icons';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference, ControlType, EnableDisableEntry } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import {OperationDialogService as AlertController} from 'src/app/shared/operation-dialog.service';
import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { UtilityService } from 'src/framework/core/utility.service';
import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { MimeViewerPage } from 'src/app/components/mime-viewer/mime-viewer.page';
// import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';
import { ActionSheetController } from '@ionic/angular';
import { Camera, CameraResultType, CameraSource } from '@capacitor/camera';
import { SCAN_FORMATS } from 'src/framework/scannerServices/scanner.service';
import { ScanButtonDirective } from 'src/framework/scannerServices/scan-button.directive';
import { LookupService } from 'src/framework/core/lookup.service';
import { LookupFieldComponent } from 'src/app/shared/lookup-field.component';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';


let sGbComponentId = 'LGT_POD_ENTRY';
let oGbThis: any;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';
let ManageGdmTypeState: any = {};
let ManageControllingBranchFilter: any = {};

@Component({
  selector: 'app-deliveryentry',
  templateUrl: './deliveryentry.page.html',
  styleUrls: ['./deliveryentry.page.scss'],
  standalone: true,
  imports: [AppDatePipe, EntryHeaderCardComponent, EntryActionBarComponent, ScanButtonDirective, IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, IonCard, IonCardContent, IonToggle, IonMenuButton, IonFooter, LookupFieldComponent],
})
export class DeliveryentryPage implements OnInit {
 pageReady=false;
 nGbEntityRowId=-1;
 scannerBusy=false;
 private loadSequence=0;
 private routeSubscription?:Subscription;
 get deliveryBusy(){return this.isSubmitting || this.addingQrLr || this.scannerBusy || !this.pageReady;}
 get deliveryEditable(){return this.pageReady && !this.oDataEntity?.PodEntryHead?.IsDisableModify;}
 private async lookupPackageCn(lr:string):Promise<any>{
  const match=exactScanMatch(await scanSearch(this.oRestApiService,'SelectLRNoPodEntry',lr),lr);
  const row=typeof this.sDetailEmptyRecord==='string'?JSON.parse(this.sDetailEmptyRecord):JSON.parse(JSON.stringify(this.sDetailEmptyRecord||this.oDetailEmptyRecord));
  row.RowId=UtilityService.getRandomRowId();row.PODlrTolrHead={Code:match.Code,Text:match.Text};
  row.LrQuantity=deliveryQuantity(match);
  const status=this.oAppDataLists?.LR_OPS_STATUS?.find((option:any)=>option.Text==='Delivered');
  if(status)row.PODStatus={Code:status.Code,Text:status.Text};
  row.DataState={...row.DataState,DBAction:0};
  for(const field of ["DelDate","ArrivalDate"]) if(this.oDetailEmptyRecord?.[field]) row[field]=this.oDetailEmptyRecord[field];
  return row;
 }
 ngOnDestroy(){this.routeSubscription?.unsubscribe();this.loadSequence++;}
 ionViewWillEnter(){
  if(this.pageReady && this.oActivatedRoute.snapshot.queryParamMap.get('EntityRowId')==='-1' && !this.isSubmitting) this.resetNewDeliveryEntry();
 }

  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  @ViewChildren('fileInput') fileInputs!: QueryList<ElementRef>;

  constructor(public dialog: MatDialog,
    private actionSheetCtrl: ActionSheetController,
    public ngZone: NgZone,
    private modalController: ModalController,
    private alertController: AlertController,
    private navCtrl: NavController,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oActivatedRoute: ActivatedRoute,
    private featuresService: featuresService,
    private oRestApiService: RestApiService,
    private router: Router,
    private oLocalStorageService: LocalStorageService,
    private oRouter: Router,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oLookupService: LookupService,
  ) {
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, qrCodeOutline, printOutline, saveOutline, createOutline, eyeOutline });
  }
  editingindex: number = -1;
  isEditingDetail: boolean = false;
  isEditingLrDetail: boolean = false;

  readonly searchDeliveryLr = this.oLookupService.fromComboConfig('SelectLRNoPodEntry');
  readonly searchReason = this.oLookupService.fromComboConfig('SelectReasonForPODEntry');
  readonly searchBank = this.oLookupService.fromComboConfig(
    'SelectBankForBill',
    () => ({
      sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0,
      LoggedinBusAcc: this.oLogisticSessionData?.LoginAccount?.Code || 0
    })
  );



  // @ViewChildren('pod2lrh,Sender,Receiver,DsHeadTobranch,User,Reason', { read: ElementRef, }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef;
  entityRowId: string = '';
  //legacySessionId: any = null;
  sDetailEmptyRecord: any;
  oDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //sUxMsg: any;
  selectedLrRowIds: string = '';
  oDataEntity: any;
  podEntrydetailemptyrecord: any;
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  nComboSetupStage: number = 0;
  // oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';

  selectedFiles: File[] = [];
  LRCreationDateValidation: any;
  isCardView = true;
  // isPODUpload: boolean = false;
  public async refreshData(event:any){
    if(!this.isSubmitting && !this.addingQrLr) this.getEntryPageData(null);
    event?.target?.complete();
  }
  async ngOnInit(): Promise<void> {
    oGbThis = this;
    this.routeSubscription = this.oActivatedRoute.queryParams.subscribe((params: any) => {
      sGbEntityRowId = String(params['EntityRowId'] ?? '-1');
      oGbThis.nGbEntityRowId = parseInt(sGbEntityRowId)
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getEntryPageData();            //oGbThis.IsAdmin=oGbThis.oLogisticSessionData.LoginUserAccessClass.Text=='Admin';
    });

  }

  formatDateTimeLocal(date: any): string {
    if (!date) return '';
    const d = new Date(date);
    const year = d.getFullYear();
    const month = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    const hours = String(d.getHours()).padStart(2, '0');
    const minutes = String(d.getMinutes()).padStart(2, '0');
    return `${year}-${month}-${day}T${hours}:${minutes}`;
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.PodEntryHead,
      )
    ) {
      sLoadMsg = 'Please enter data to create new entry ';
    } else {
      sLoadMsg = 'Selected record is open, data can be modified and saved';
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectLRNoPodEntry':
        oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';
        break;
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectLRNoPodEntry':
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Text = aSelectedRecords[0].Text;
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Code = aSelectedRecords[0].Code;
        oGbThis.LRCreationDateValidation = aSelectedRecords[0].CreationDate;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'PODlrTolrHead', 'pod2lrh', // input id
        );
        //oGbThis.RefreshSelectedLrRowIds();
        sComboTargetId = 'pod2lrh';
        break;
      case 'SelectSender':
        oGbThis.oDetailEmptyRecord.Sender.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Sender.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDetailEmptyRecord.Receiver.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Receiver.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;

      case 'SelectUserForPODEntry':
        oGbThis.oDetailEmptyRecord.User.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.User.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'User';
        break;

      case 'SelectReasonForPODEntry':
        oGbThis.oDetailEmptyRecord.Reason.Code = aSelectedRecords[0].Code;
        oGbThis.oDetailEmptyRecord.Reason.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Reason';
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  onFormChangeEvent(oEvent: any) {
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  RefreshSelectedLrRowIds(): void {
    const ids: string[] = [];
    if (!oGbThis.oDataEntity || !oGbThis.oDataEntity.PodEntryDetail) {
      oGbThis.selectedLrRowIds = '';
      return;
    }

    for (let i = 0; i < oGbThis.oDataEntity.PodEntryDetail.length; i++) {
      const row = oGbThis.oDataEntity.PodEntryDetail[i];

      // Ignore deleted rows (DBAction === 3)
      if (
        row &&
        (!row.DataState || row.DataState.DBAction !== 3) &&
        row.PODlrTolrHead &&
        row.PODlrTolrHead.Code
      ) {
        ids.push(row.PODlrTolrHead.Code.toString());
      }
    }

    oGbThis.selectedLrRowIds = ids.join(',');

    console.log('selectedLrRowIds updated:', oGbThis.selectedLrRowIds);
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": '' };
    switch (sSearchDataConfigId) {
      case 'SelectLRNoPodEntry':
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Text = oEmptyFk;
        oGbThis.oDetailEmptyRecord.PODlrTolrHead.Code = oEmptyFk;
        sFieldName = 'pod2lrh';
        break;
      case 'SelectSender':
        oGbThis.oDetailEmptyRecord.Sender.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.Sender.Text = oEmptyFk;
        sFieldName = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDetailEmptyRecord.Receiver.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.Receiver.Text = oEmptyFk;
        sFieldName = 'Receiver';
        break;
      case 'SelectUserForPODEntry':
        oGbThis.oDetailEmptyRecord.User.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.User.Text = oEmptyFk;
        sFieldName = 'User';
        break;

      case 'SelectReasonForPODEntry':
        oGbThis.oDetailEmptyRecord.Reason.Code = oEmptyFk;
        oGbThis.oDetailEmptyRecord.Reason.Text = oEmptyFk;
        sFieldName = 'Reason';
        break;
      default:
    }

    return oPageFkFieldsKeys;
  }

  getEntryPageData(oEvent: any): void {
    const sequence=++this.loadSequence;
    this.pageReady=false;
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "LR_OPS_STATUS,BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        if(sequence!==this.loadSequence)return;
        if(!oApiResponse || oApiResponse.Result<0 || !oApiResponse.DataOutPackets?.PODEntryDataEntity){
          this.alertController.create({header:"Load error",message:oApiResponse?.ErrorMsg || "Unable to load Delivery entry. Refresh to retry.",buttons:["OK"]}).then(modal=>modal.present());return;
        }
        let lIsNewEntity: boolean = false,
          sLoadMsg: string = '';
        // let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
        let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
        oGbThis.oLogisticSessionData = oRefinedSessionData;
        console.log('fetching', oApiResponse);
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        console.log('oAppDataLists', oGbThis.oAppDataLists);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["PODEntryDataEntity"]);
        oGbThis.sDetailEmptyRecord =
          oApiResponse.DataOutPackets['PODEntryDetailEmptyRecord'];
        oGbThis.oDetailEmptyRecord = JSON.parse(oGbThis.sDetailEmptyRecord);
        oGbThis.normalizeOptionalDates(oGbThis.oDetailEmptyRecord);
        console.log('oDataEntity', oGbThis.oDataEntity);
        console.log('oDetailEmptyRecord', oGbThis.oDetailEmptyRecord);
        // if (oGbThis.oDataEntity.PodEntryHead?.DsDate) {
        //   oGbThis.oDataEntity.PodEntryHead.DsDate =
        //     oGbThis.formatDateTimeLocal(oGbThis.oDataEntity.PodEntryHead.DsDate);
        // }
        if (sGbEntityRowId == '-1') {
          const today = new Date();
          const formatDate = (date: Date): string => {
            return date.toISOString().slice(0, 16); // yyyy-MM-ddTHH:mm
          };
          if (!oGbThis.oDataEntity.PodEntryHead)
            oGbThis.oDataEntity.PodEntryHead = {};

          if (!oGbThis.oDataEntity.PodEntryHead.DsDate) {
            oGbThis.oDataEntity.PodEntryHead.DsDate = formatDate(today);
          }

          if (!oGbThis.oDetailEmptyRecord)
            oGbThis.oDetailEmptyRecord = {};

          if (!oGbThis.oDetailEmptyRecord.DelDate) {
            oGbThis.oDetailEmptyRecord.DelDate = formatDate(today);
          }

          if (!oGbThis.oDetailEmptyRecord.ArrivalDate) {
            oGbThis.oDetailEmptyRecord.ArrivalDate = formatDate(today);
          }
          lIsNewEntity = true;
          const defaultOption = oGbThis.oAppDataLists.LR_OPS_STATUS.find((option: any) => option.Text === 'Delivered');
          if (defaultOption) {
            oGbThis.oDetailEmptyRecord.PODStatus.Code = defaultOption.Code;
            //  oGbThis.oDetailEmptyRecord.PODStatus = defaultOption.Text;
            oGbThis.onApplistDropchange('LR_OPS_STATUS');
          }

          // const defaultOptionpay = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((option: any) => option.Text === 'Cash');
          // if (defaultOption) {
          //   oGbThis.oDetailEmptyRecord.PayType.Code = defaultOptionpay.Code;
          //   //  oGbThis.oDetailEmptyRecord.PODStatus = defaultOption.Text;
          //   oGbThis.onApplistDropchange('BILL_RECEIPT_TYPES');
          // }
          // oGbThis.setDefaultPODStatus();
          oGbThis.oDataEntity.PodEntryHead.DsHeadTobranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;

          oGbThis.oDataEntity.PodEntryHead.DsHeadToBusAcc.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
          oGbThis.oDataEntity.PodEntryHead.DsHeadToBusAcc.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;

          oGbThis.oDataEntity.PodEntryHead.DsHeadToBusdept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
          oGbThis.oDataEntity.PodEntryHead.DsHeadToBusdept.Text = oGbThis.oLogisticSessionData.LoginDept.Text;
          // oGbThis.oDataEntity.CreateDate= oGbThis.Currentdatetime;
        } else {
          //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
          // oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
          // oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;
          oGbThis.setDefaultPODStatus();
        }
        oGbThis.pageReady=true;
        oGbThis.RefreshSelectedLrRowIds();
        oGbThis.lPageDataLoaded = Promise.resolve(true);
      },
    );
  }
  setDefaultPODStatus() {
    const defaultOption = oGbThis.oAppDataLists.LR_OPS_STATUS.find((option: any) => option.Text === 'Delivered');
    if (defaultOption) {
      oGbThis.oDetailEmptyRecord.PODStatus.Code = defaultOption.Code;
      //oGbThis.oDetailEmptyRecord.PODStatus = defaultOption.Text;
      oGbThis.onApplistDropchange('LR_OPS_STATUS');
    }
    console.log('Default POD Status:', oGbThis.oDetailEmptyRecord.PODStatus);
  }




  isSubmitting: boolean = false;
  async onSubmitForm(oEvent: any): Promise<void> {
    if(this.deliveryBusy)return;
    if(!this.deliveryEditable)return;
    if (this.isSubmitting) {
      return;
    }
    const sValidationsFailedMsg = this.ManagePreSaveValidation();
    // Validation
    if (sValidationsFailedMsg) {
      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: sValidationsFailedMsg,
        buttons: ['OK']
      });
      await alertEl.present();
      return;
    }
    const sUserEntryEntityGraph: string = this.serializeDeliveryForSave();
    const oDataInPackets: any = {
      DataEntity: sUserEntryEntityGraph
    };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean =
      this.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        this.oDataEntity.PodEntryHead
      );
    // Confirm Save
    const confirmAlert = await this.alertController.create({
      header: 'Confirm Save',
      message: 'Are you sure you want to Save POD Entry?',
      buttons: [
        {
          text: 'Cancel',
          role: 'cancel',
        },
        {
          text: 'Yes',
          handler: () => {
            if(this.deliveryBusy || !this.deliveryEditable)return;
            oDataInPackets.DataEntity=this.serializeDeliveryForSave();
            this.isSubmitting = true;
            this.oRestApiService.getPostApiResponse(
              sGbComponentId,
              sContext,
              oDataInPackets,
              true,
              async (oApiResponse: any) => {
                try {

                  // API Error
                  if (!oApiResponse || typeof oApiResponse.Result !== "number" || oApiResponse.Result < 0) {
                    const errorAlert = await this.alertController.create({
                      header: 'Error',
                      message: oApiResponse?.ErrorMsg || "The server did not return a save response. Check the saved record before retrying.",
                      buttons: ['OK']
                    });
                    await errorAlert.present();
                    return;
                  }
                  // NEW POD SAVE
                  else if (lIsNewDataEntity) {
                    const successAlert = await this.alertController.create({
                      header: 'Save Status',
                      message: oApiResponse.DataOutPackets?.['StatusMsg'] || 'Delivery entry saved successfully.',
                      buttons: ['OK']
                    });
                    await successAlert.present();
                    this.resetNewDeliveryEntry();
                  }
                  // UPDATE POD
                  else {
                    this.sUxMsg =
                      oApiResponse.DataOutPackets?.['StatusMsg'] || 'Delivery entry updated successfully.';
                    try {
                      const saved=JSON.parse(oApiResponse.DataOutPackets?.DataEntity || 'null');
                      if(saved?.PodEntryHead) this.oDataEntity=saved;
                      else this.getEntryPageData(null);
                    } catch { this.getEntryPageData(null); }
                    const updateAlert = await this.alertController.create({
                      header: 'Update Status',
                      message: this.sUxMsg,
                      buttons: ['OK']
                    });
                    await updateAlert.present();
                    this.RefreshSelectedLrRowIds();
                  }
                } finally {
                  this.isSubmitting = false;
                }
              },
              {
                // A failed save response may follow a committed transaction; never retry automatically.
                retryCount: 0,
                onError: async () => {
                  this.isSubmitting = false;
                  const errorAlert = await this.alertController.create({
                    header: 'Save response unavailable',
                    message: 'The hosted API failed to return a save result. Your entries are retained. Check the Delivery list before retrying to avoid a duplicate entry.',
                    buttons: ['OK']
                  });
                  await errorAlert.present();
                }
              }
            );
          }
        }
      ]
    });

    await confirmAlert.present();
  }



  async addDetail() {
    const invalidField = oGbThis.ManagePreSaveDetailValidation();

    if (invalidField !== '') {

      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: invalidField,
        buttons: [
          {
            text: 'OK',
            role: 'cancel'
          }
        ]
      });

      await alertEl.present();
      return;
    }

    const detail = oGbThis.oDetailEmptyRecord;
    const existingIndex = oGbThis.oDataEntity.PodEntryDetail.findIndex(
      (record: any) => record.RowId === detail.RowId
    );
    if (existingIndex === -1) {
      const newRecord = JSON.parse(JSON.stringify(detail));
      newRecord.RowId = UtilityService.getRandomRowId();
      newRecord.DataState = { ...newRecord.DataState, DBAction: 0 };
      oGbThis.oDataEntity.PodEntryDetail.push(newRecord);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detail);
      oGbThis.oDataEntity.PodEntryDetail[existingIndex] = {...detail};
      // IMPORTANT (fix for update validation/UI refresh)
      oGbThis.oDataEntity.PodEntryDetail = [
        ...oGbThis.oDataEntity.PodEntryDetail,
      ];
    }

    oGbThis.RefreshSelectedLrRowIds();
    // Reset form
    oGbThis.oDetailEmptyRecord = JSON.parse(this.sDetailEmptyRecord);
    oGbThis.normalizeOptionalDates(oGbThis.oDetailEmptyRecord);


    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'PODlrTolrHead', 'pod2lrh');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'User', 'User');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Reason', 'Reason');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Sender', 'Sender');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Receiver', 'Receiver');

    oGbThis.setDefaultPODStatus();

    // Clear file input after adding LR
    if (oGbThis.fileInputBulk) {
      oGbThis.fileInputBulk.nativeElement.value = '';
    }

    oGbThis.selectedFiles = [];
  }

  ManagePreSaveDetailValidation(): string {
    const detail = oGbThis.oDetailEmptyRecord;
    // --- Required Fields ---
    const requiredFields = [
      { value: detail?.PODlrTolrHead?.Text, name: 'LR No' },
      // { value: detail?.DelDate, name: 'Delivery Date' },
      { value: detail?.PODStatus?.Text, name: 'Status' }
    ];
    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // --- File Upload Mandatory Validation ---
    // if (!detail?.IsPODUpload) {
    //   messages += `POD File Upload, `;
    // }
    // --- Date Validations ---
    // --- LR Creation Date Validation ---
    if (oGbThis.LRCreationDateValidation && detail?.ArrivalDate) {
      const creationDate = new Date(oGbThis.LRCreationDateValidation);
      const arrivalDate = new Date(detail.ArrivalDate);
      if (arrivalDate < creationDate) {
        messages += `Arrival Date should not be less than LR Creation Date, `;
      }
    }
    if (detail?.ArrivalDate && detail?.DelDate) {
      const arrivalDate = new Date(detail.ArrivalDate);
      const deliveryDate = new Date(detail.DelDate);
      // Arrival Date must be less than or equal to Delivery Date
      if (arrivalDate > deliveryDate) {
        messages += `Delivery Date should be less than to Arrival Date(Also Please check time for same Date), `;
      }
    }

    // --- Acknowledgement Validation ---
    if (detail?.IsAcknoldged) {
      if (!detail?.AcknoldgedDate) {
        messages += `Acknowledgement Date, `;
      } else if (detail?.DelDate) {
        const ackDate = new Date(detail.AcknoldgedDate);
        const deliveryDate = new Date(detail.DelDate);
        if (ackDate < deliveryDate) {
          messages += `Acknowledgement Date should not be less than Delivery Date, `;
        }
      }
    }

    const paymentModeText =
      oGbThis.oDetailEmptyRecord?.PayType?.Text ||
      oGbThis.oDataEntity?.additionalhead?.PaymentMode?.Text;

    const paymentModes = ['Cheque', 'NEFT', 'RTGS', 'CARDSWAP'];

    if (paymentModes.includes(paymentModeText)) {
      const errors: string[] = [];

      const bankName = oGbThis.oDetailEmptyRecord?.BankName?.Text;
      const chequeDate = oGbThis.oDetailEmptyRecord?.ChequeDate;
      const transactionNo = oGbThis.oDetailEmptyRecord?.TransactionNo;

      if (!bankName || bankName.trim() === '') {
        errors.push('Bank');
      }

      if (!chequeDate) {
        errors.push('Cheque/Transaction Date');
      }

      if (!transactionNo || transactionNo.trim() === '') {
        errors.push('Cheque/Transaction No');
      }

      if (errors.length) {
        messages += `${errors.join(', ')}, `;
      }
    }
    // Clean trailing comma
    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
  }

  ManagePreSaveValidation(): string {
    let messages = '';
    const head = oGbThis.oDataEntity.PodEntryHead;
    // --- Header Required Fields ---
    const requiredFields = [
      { value: head?.DsDate, name: 'DS Date' }
    ];
    messages += requiredFields.reduce((msg, field) => {
      if (!field.value) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');
    // --- Detail List Validation ---
    const lrList = oGbThis.oDataEntity.PodEntryDetail;
    if (
      !Array.isArray(lrList) ||
      !lrList.some((detail: any) => detail?.DataState?.DBAction != 3)
    ) {
      messages += 'At least one active LR entry is required, ';
    }
    // --- Row-wise Validation ---
    lrList.forEach((detail: any, index: number) => {
      const rowNo = index + 1;
      // POD Upload Validation
      // if (!detail?.IsPODUpload) {
      //   messages += `POD not uploaded (Row ${rowNo}), `;
      // }

      // Date Validation
      if (detail?.ArrivalDate && detail?.DelDate) {
        const arrivalDate = new Date(detail.ArrivalDate);
        const deliveryDate = new Date(detail.DelDate);
        if (arrivalDate > deliveryDate) {
          messages += `Arrival should not be greater than Delivery (Row ${rowNo}), `;
        }
      }
      // Acknowledgement Validation
      if (detail?.IsAcknoldged) {
        if (!detail?.AcknoldgedDate) {
          messages += `Acknowledgement Date (Row ${rowNo}), `;
        } else if (detail?.DelDate) {
          const ackDate = new Date(detail.AcknoldgedDate);
          const deliveryDate = new Date(detail.DelDate);

          if (ackDate < deliveryDate) {
            messages += `Acknowledgement Date should not be less Delivery (Row ${rowNo}), `;
          }
        }
      }
    });

    // Clean trailing comma AFTER loop
    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
  }

  // getFilteredDeviceTypes() {
  //   return oGbThis.oAppDataLists.LR_OPS_STATUS.filter((option: any) => option.Text !== 'Booking'
  //     && option.Text !== 'Dispatched' && option.Text !== 'Unloaded' && option.Text !== 'Cancelled'
  //     && option.Text !== 'Crossing' && option.Text !== 'Closed' && option.Text !== 'Link to GDM'
  //     && option.Text !== 'LINK TO TRANSFER' && option.Text !== 'Indent Initiated' && option.Text !== 'Accepted'
  //     && option.Text !== 'Rejected' && option.Text !== 'Delivery Planned' && option.Text !== 'Returned'

  //   );
  // }

  getFilteredDeviceTypes() {
    return oGbThis.oAppDataLists.LR_OPS_STATUS.filter((option: any) =>
      option.Text === 'Please Select' ||
      option.Text === 'Delivered' ||
      option.Text === 'Returned'
    );
  }

  onFixedLookupPicked(option: any, field: 'status' | 'payment'): void {
    if (field === 'status') {
      this.oDetailEmptyRecord.PODStatus = { Code: option.Code, Text: option.Text };
      this.onApplistDropchange('LR_OPS_STATUS');
      return;
    }
    this.oDetailEmptyRecord.PayType = { Code: option.Code, Text: option.Text };
    this.onModeChange(option.Code);
  }

  private normalizeOptionalDates(detail: any): void {
    if (!detail) return;
    if (!this.isUsableBusinessDate(detail.ChequeDate)) detail.ChequeDate = null;
    if (!detail.IsAcknoldged) detail.AcknoldgedDate = null;
    else if (!this.isUsableBusinessDate(detail.AcknoldgedDate)) detail.AcknoldgedDate = null;
  }

  private serializeDeliveryForSave(): string {
    const entity = JSON.parse(JSON.stringify(this.oDataEntity));
    const template = JSON.parse(this.sDetailEmptyRecord || '{}');
    for (const detail of entity.PodEntryDetail || []) {
      // ChequeDate is DateTime (not DateTime?) in PODEntryDataModel.
      // Match the working web page's empty-record value instead of sending null.
      if (!this.isUsableBusinessDate(detail.ChequeDate)) {
        if (template.ChequeDate != null) detail.ChequeDate = template.ChequeDate;
        else delete detail.ChequeDate;
      }
    }
    return JSON.stringify(entity);
  }

  isUsableBusinessDate(value: any): boolean {
    if (!value) return false;
    const date = new Date(value);
    return !Number.isNaN(date.getTime()) && date.getFullYear() > 2001;
  }

  onAcknowledgedChange(): void {
    if (!this.oDetailEmptyRecord.IsAcknoldged) {
      this.oDetailEmptyRecord.AcknoldgedDate = null;
      return;
    }
    if (!this.isUsableBusinessDate(this.oDetailEmptyRecord.AcknoldgedDate)) {
      this.oDetailEmptyRecord.AcknoldgedDate = new Date().toISOString();
    }
  }

  hasPaymentMode(): boolean {
    const payment = this.oDetailEmptyRecord?.PayType;
    const text = String(payment?.Text || '').trim().toLowerCase();
    const code = String(payment?.Code ?? '').trim();
    return !!code && code !== '-1' && code !== '0' && !!text && text !== 'please select';
  }

  resetNewDeliveryEntry():void {
    sGbEntityRowId='-1';this.entityRowId='-1';this.nGbEntityRowId=-1;
    this.oDataEntity={PodEntryHead:{RowId:-1},PodEntryDetail:[]};
    this.oDetailEmptyRecord={};this.selectedLrRowIds='';this.selectedFiles=[];
    this.filteredPODlrTolrHead=[];
    this.isCardView=true;this.pageReady=false;
    this.getEntryPageData(null);
  }
  onClickGoToNewEntry(oEvent:any,sEntityRowId:any){
    if(this.isSubmitting || this.addingQrLr || this.scannerBusy)return;
    this.resetNewDeliveryEntry();
    this.oRouter.navigate(['/domain/deliveryentry'],{queryParams:{EntityRowId:-1},queryParamsHandling:null,replaceUrl:true});
  }

  onClickBackToPodList(oEvent: any) {
    let sRoutePath: string = 'podList';
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams: { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null,
    });
  }
  // openEditRecord(RowId: number) {
  //   let sLoadMsg: string = '';
  //   const recordToEdit = oGbThis.oDataEntity.PodEntryDetail.find(
  //     (record: any, index: number) => record.RowId === RowId || index === RowId
  //   );
  //   console.log("oGbThis.oDataEntity.PodEntryDetail", oGbThis.oDataEntity.PodEntryDetail)
  //   if (recordToEdit) {
  //     oGbThis.oDetailEmptyRecord = { ...recordToEdit };
  //     oGbThis.RefreshSelectedLrRowIds(); // ADD THIS
  //     console.log("oGbThis.oDetailEmptyRecord", oGbThis.oDetailEmptyRecord)
  //     // const statusObj = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
  //     //   (opt: any) => opt.Code === oGbThis.oDetailEmptyRecord.PODStatus?.Code
  //     // );

  //     // if (statusObj) {
  //     //   oGbThis.oDetailEmptyRecord.PODStatus = statusObj;
  //     // }
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'PODlrTolrHead', 'pod2lrh');
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'User', 'User');
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Reason', 'Reason');
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Sender', 'Sender');
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDetailEmptyRecord, 'Receiver', 'Receiver');


  //   } else {
  //     console.error('Record not found with RowId:', RowId);
  //   }
  // }
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.PodEntryDetail.find(
      (record: any, index: number) => record.RowId === RowId || index === RowId
    );
    console.log(
      "oGbThis.oDataEntity.PodEntryDetail",
      oGbThis.oDataEntity.PodEntryDetail
    );
    if (recordToEdit) {
      // Mark detail form as EDIT mode
      oGbThis.isEditingDetail = true;
      oGbThis.isEditingLrDetail = true;
      oGbThis.oDetailEmptyRecord = { ...recordToEdit };
      oGbThis.normalizeOptionalDates(oGbThis.oDetailEmptyRecord);
      oGbThis.RefreshSelectedLrRowIds();
      console.log(
        "oGbThis.oDetailEmptyRecord",
        oGbThis.oDetailEmptyRecord
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'PODlrTolrHead',
        'pod2lrh'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'User',
        'User'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'Reason',
        'Reason'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'Sender',
        'Sender'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oDetailEmptyRecord,
        'Receiver',
        'Receiver'
      );
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PodEntryDetail);
    //oGbThis.calculateTDSAmount();
    oGbThis.RefreshSelectedLrRowIds();
  }

  processEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    // if (!oGbThis.oDataEntity.IndentHead.IsLrEntryEditable) {
    //   lRetValue = true;
    // } else {
    //   switch (sControlId) {
    //     case 'rfq':
    //       if (oGbThis.savedLrType != 'Adhoc') {
    //         lRetValue = true
    //       }
    //       if (!oGbThis.oDataEntity.IndentHead.LrId) {
    //         lRetValue = true
    //       }
    //       break;
    //     case 'CancelIndent':
    //       if (!oGbThis.oDataEntity.IndentHead.LrId) {
    //         lRetValue = true
    //       }
    //       break;
    //     default:
    //   }
    // }
    return lRetValue;
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'LR_OPS_STATUS':
        const LR_OPS_STATUS = oGbThis.oAppDataLists.LR_OPS_STATUS.find(
          (option: any) => option.Code === oGbThis.oDetailEmptyRecord.PODStatus.Code,
        );
        if (LR_OPS_STATUS) {
          oGbThis.oDetailEmptyRecord.PODStatus.Text = LR_OPS_STATUS.Text;
        }

        console.log("oGbThis.oDetailEmptyRecord.PODStatus.Text", oGbThis.oDetailEmptyRecord.PODStatus.Text);
        break;
      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option: any) => option.Code === oGbThis.oDetailEmptyRecord.PayType.Code,
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDetailEmptyRecord.PayType.Text = BILL_RECEIPT_TYPES.Text;
        }

        console.log("oGbThis.oDetailEmptyRecord.PayType.Text", oGbThis.oDetailEmptyRecord.PayType.Text);
        break;


      default:
    }
  }


  //new app code for combo

  filteredPODlrTolrHead: ObjectReference[] = [];
  filteredUser: ObjectReference[] = [];
  filteredReason: ObjectReference[] = [];
  filteredBankName: ObjectReference[] = [];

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
      let userSearchText = `%${input}%`; // default with wildcards
      switch (fieldType) {
        case 'PODlrTolrHead':
          configId = 'SelectLRNoPodEntry';
          // oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';
          break;

        case 'User':
          configId = 'SelectUserForPODEntry';
          // oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';
          break;

        case 'Reason':
          configId = 'SelectReasonForPODEntry';
          // oSearchDataSpec.ExcludeRowIds = oGbThis.selectedLrRowIds.length > 0 ? oGbThis.selectedLrRowIds : '';
          break;

        case 'BankName':
          configId = 'SelectBankForBill';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0,
            LoggedinBusAcc: oGbThis.oLogisticSessionData?.LoginAccount?.Code || 0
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
              case 'PODlrTolrHead':
                oGbThis.filteredPODlrTolrHead = suggestions;
                break;

              case 'User':
                oGbThis.filteredUser = suggestions;
                break;

              case 'Reason':
                oGbThis.filteredReason = suggestions;
                break;

              case 'BankName':
                oGbThis.filteredBankName = suggestions;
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
      case 'ToBranch': oGbThis.filteredToBranch = []; break;
      case 'User': oGbThis.filteredUser = []; break;
      case 'Reason': oGbThis.filteredReason = []; break;
      case 'BankName': oGbThis.filteredBankName = []; break;

    }
  }
  clearField(fieldType: string) {
    switch (fieldType) {
      case 'PODlrTolrHead':
        this.oDetailEmptyRecord.PODlrTolrHead = { Code: '', Text: '' };
        oGbThis.filteredPODlrTolrHead = [];
        break;

      case 'User':
        this.oDetailEmptyRecord.User = { Code: '', Text: '' };
        oGbThis.filteredUser = [];
        break;

      case 'Reason':
        this.oDetailEmptyRecord.Reason = { Code: '', Text: '' };
        oGbThis.filteredReason = [];
        break;

      case 'BankName':
        this.oDetailEmptyRecord.BankName = { Code: '', Text: '' };
        oGbThis.filteredBankName = [];
        break;

    }
  }
  // Select suggestion
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'PODlrTolrHead':
        oGbThis.oDetailEmptyRecord.LrQuantity=deliveryQuantity(suggestion);
        oGbThis.oDetailEmptyRecord.PODlrTolrHead = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredPODlrTolrHead = [];
        break;

      case 'User':
        oGbThis.oDetailEmptyRecord.User = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredUser = [];
        break;
      case 'Reason':
        oGbThis.oDetailEmptyRecord.Reason = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredReason = [];
        break;
      case 'BankName':
        oGbThis.oDetailEmptyRecord.BankName = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredBankName = [];
        break;
    }
  }

  toggleView(event: any) {
    this.isCardView = event.detail.checked;
  }

  isBulkModalOpen: boolean = false;

  onOpenBulkPODModel() {

    const display = `Select files to upload.`;

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      display,
      'bulk'
    );

    this.isBulkModalOpen = true;
  }
  closeBulkModal() {
    this.isBulkModalOpen = false;
  }
  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = Array.from(input.files);
    }
  }
  async onUploadBulkPOD(): Promise<void> {
    if (!oGbThis.selectedFiles.length) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
      return;
    }
    oGbThis.handleFileUpload(oGbThis.selectedFiles, '');
  }

  async openUploadOptions(row: any) {
    const actionSheet = await this.actionSheetCtrl.create({
      cssClass: 'upload-action-sheet',
      buttons: [
        {
          text: 'Camera',
          icon: 'camera-outline',
          cssClass: 'camera-btn',
          handler: () => this.openCamera(row)
        },
        {
          text: 'Files',
          icon: 'folder-open-outline',
          cssClass: 'file-btn',
          handler: () => this.openFilePicker(row)
        },

        {
          text: 'Cancel',
          role: 'cancel',
          icon: 'close-outline',
          cssClass: 'cancel-btn centered-cancel'
        }

      ]
    });

    await actionSheet.present();
  }
  async openCamera(row: any) {

    try {

      const image = await Camera.getPhoto({
        quality: 80,
        allowEditing: false,
        resultType: CameraResultType.Uri,
        source: CameraSource.Camera
      });

      if (!image.webPath) return;

      const response = await fetch(image.webPath);
      const blob = await response.blob();

      const file = new File(
        [blob],
        `camera_${Date.now()}.jpeg`,
        { type: 'image/jpeg' }
      );

      this.handleFileUpload([file], row);

    } catch (error) {

      console.error('Camera error', error);

    }
  }
  openFilePicker(row: any) {

    const fileInput = this.fileInputs.first;

    if (fileInput) {
      fileInput.nativeElement.click();
    }

  }
  onRowFileSelected(event: any, row: any) {
    const files = Array.from(event.target.files);

    if (!files.length) return;

    oGbThis.handleFileUpload(files, row);
  }
  actionCellRenderer(params: any): HTMLElement {
    const container = document.createElement('div');
    const podStatus = params.data?.['Is POD Uploaded'];

    const fileInput = document.createElement('input');
    fileInput.type = 'file';
    fileInput.multiple = true;
    fileInput.accept = '.pdf,image/*';
    fileInput.style.marginRight = '5px';
    fileInput.addEventListener('change', (event: any) => {
      const files = Array.from(event.target.files);
      console.log('Selected files:', files);
      oGbThis.handleFileUpload(files, params.data);
    });
    container.appendChild(fileInput);

    if (podStatus === 'TRUE') {
      const btn = document.createElement('button');
      btn.className = 'btn-sm btn-outline-primary';
      btn.textContent = 'Show POD';
      btn.addEventListener('click', () => {
        oGbThis.showPOD(params.data);
      });
      container.appendChild(btn);
    }

    return container;
  }
  async handleFileUpload(files: File[], rowData: any): Promise<void> {
    if (!files || !files.length) return;

    this.isSubmitting = true;
    try {
      // const docNo = rowData?.['CN ID'] || 'BULK_UPLOAD';
      const docNo = rowData?.PODlrTolrHead?.Text || 'BULK_UPLOAD';
      const result = await this.oRafaiMimetypeHandlar.uploadPods(files, docNo);

      if (!result.success) {
        console.error("Upload error:", result.message);
        ManageMsgPanel.showScreenMessage(MsgType.Error, result.message, 'head');
      } else {
        this.oComboDialogService.openInfoDialog('Save', 'Save Status', result.message, ['ok'])
          .afterClosed().subscribe(() => {
            console.log("✅ Files uploaded:", result.message);
            ManageMsgPanel.showScreenMessage(MsgType.Info, result.message, 'head');
            // this.getList();
            // reset file input
            this.selectedFiles = [];
            if (this.fileInputBulk) {
              this.fileInputBulk.nativeElement.value = '';
            }
            this.closeBulkModal();
          });
      }

    } catch (err) {
      console.error("Unexpected upload error:", err);
      ManageMsgPanel.showScreenMessage(MsgType.Error, "Unexpected upload error", 'head');
    } finally {
      this.isSubmitting = false;
    }
  }
  showPOD(rowData: any) {
    // const docNumber = rowData?.['CN ID'];
    // const docNumber = this.oDetailEmptyRecord?.PODlrTolrHead?.Text;
    const docNumber = rowData?.PODlrTolrHead?.Text;
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.GetPods(docNumber)
      .then((result: any) => {
        if (!result.success) {
          // Show error from service
          ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewerPage, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          // oGbThis.getList();
        });
      })
      .catch((error: any) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
      });
  }



  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    const receiptTypeText = oGbThis.oDetailEmptyRecord.PayType.Text;
    const isCashOrCredit = receiptTypeText === 'Cash' || receiptTypeText === 'Credit';
    if (isCashOrCredit) {
      switch (sControlId) {
        case 'TransactionNo':
        case 'ChequeDate':
        case 'BankName':
          lRetValue = true;
          break;
        default:
          lRetValue = false;
          break;
      }
    }
    return lRetValue;
  }


  onModeChange(selectedCode: string) {
    // keep your old logic
    this.onApplistDropchange('BILL_RECEIPT_TYPES');
    // check text of selected mode
    const selectedMode = this.oAppDataLists.BILL_RECEIPT_TYPES.find(
      (x: any) => x.Code === selectedCode
    )?.Text;
    if (selectedMode === 'Cash') {
      // Clear cheque-related fields
      //this.oDataEntity.billReceiptHead.ChequeBankLedger = { Text: '' };
      // this.oDataEntity.additionalhead.BankName.Text = '';
      this.oDetailEmptyRecord.ChequeDate = null;
      this.oDetailEmptyRecord.TransactionNo = '';
    }
    if (selectedCode !== '268435633') {
      this.oDetailEmptyRecord.ChequeDate = null;
      this.oDetailEmptyRecord.TransactionNo = '';
      this.oDataEntity.additionalhead.BankName.Text = '';
    }

  }





readonly lrScanFormats = SCAN_FORMATS.lrSticker;

/**
 * Read by the shared scanner (appScan on the LR No QR button).
 * QR format: "LR12345" or a CN box sticker "LR12345-1/5" (both add an LR without counting packages).
 */
private addingQrLr = false;
async onLrQrScanned(rawValue: string): Promise<void> {
  if (this.addingQrLr || this.isSubmitting || !this.pageReady) return;
  this.addingQrLr = true;
  try {
    if (!this.deliveryEditable) throw new Error('This delivery entry cannot currently be changed.');
    let lr: string;
    try { lr = parsePackageCode(rawValue).lrNo; }
    catch {
      lr = String(rawValue || '').replace(/^\][A-Za-z][0-9]/, '').trim();
      if (!/^[A-Za-z0-9][A-Za-z0-9/_.-]*$/.test(lr) || /-\d+\/\d+#?$/.test(lr))
        throw new Error('Scan a valid LR QR code.');
    }
    const entity = this.oDataEntity;
    const exists = () => (entity.PodEntryDetail || []).some((row:any) => row.DataState?.DBAction !== 3 && String(row.PODlrTolrHead?.Text || '').trim().toLowerCase() === lr.toLowerCase());
    if (exists()) throw new Error('LR ' + lr + ' is already in the details.');
    const row = await this.lookupPackageCn(lr);
    if (this.oDataEntity !== entity || !this.deliveryEditable) throw new Error('Entry changed during lookup. Scan again.');
    if (exists()) throw new Error('LR ' + lr + ' is already in the details.');

    entity.PodEntryDetail ??= [];
    entity.PodEntryDetail.push(row);
    this.RefreshSelectedLrRowIds();
  } catch (error:any) {
    const modal = await this.alertController.create({header:'Scan validation',message:error.message || 'Unable to add LR.',tone:'warning',buttons:['OK']});
    await modal.present();
  } finally { this.addingQrLr = false; }
}


}

let ManageMsgPanel: any = {};
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    if(typeof oComponentRefObj !== 'object' || !oComponentRefObj)oComponentRefObj=oGbThis;
    if(sMsg && (sMsgType==='error'||sMsgType==='warning'))void oComponentRefObj.alertController.create({header:sMsgType==='error'?'Error':'Validation',message:sMsg,buttons:['OK']}).then((modal:any)=>modal.present());
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass("fa fa-times-circle");

    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass("fa fa-info-circle");
    }
  }


}

