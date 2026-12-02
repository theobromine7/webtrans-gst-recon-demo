// import { Component, OnInit } from '@angular/core';
// import { CommonModule } from '@angular/common';
// import { FormsModule } from '@angular/forms';
// import { IonContent, IonHeader, IonTitle, IonToolbar } from '@ionic/angular';
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone, ChangeDetectorRef } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
  IonChip,
  IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonMenuButton, IonFooter, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment, IonSpinner
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle, bluetoothOutline, printOutline, pricetagOutline, unlinkOutline, cashOutline, saveOutline, createOutline, cloudDownloadOutline, checkmarkCircleOutline, sparklesOutline
} from 'ionicons/icons';
import { LocalStorageService } from 'src/framework/core/localstorage.service';

import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { AlertController } from '@ionic/angular';
import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { QRCodeModule } from 'angularx-qrcode';
import { SCAN_FORMATS, ScannerService } from 'src/framework/scannerServices/scanner.service';
import { LrReportOpenerService } from 'src/framework/scannerServices/lr-report-opener.service';
import { ScanButtonDirective } from 'src/framework/scannerServices/scan-button.directive';
import { LookupService } from 'src/framework/core/lookup.service';
import { LookupItem } from 'src/app/shared/lookup-field.component';
import { LookupFieldComponent } from 'src/app/shared/lookup-field.component';
import { TscPrinterService, CnStickerData } from 'src/services/tsc-printer.service';
import { PrintMenuButtonComponent, PrintMenuOption } from 'src/app/shared/print-menu-button.component';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';
import { EntryHeaderCardComponent, EntryStatusColorKey } from 'src/app/shared/entry-header-card.component';
import { BodyPortalDirective } from 'src/app/shared/body-portal.directive';
import { statusColorKey } from 'src/app/shared/entry-status';
import {
  CN_DEFAULT_VAL_APPVAR, CN_FALLBACK_MANDATORY, CN_FIELDS, CN_ITEM_DETAILS_KEY, CN_MANDATORY_APPVAR, CN_MANUAL_CN_KEY, CnFieldScope,
  cnField, isCnFieldEmpty, parseCnDefaults, parseCnMandatory, resolveCnDefault,
} from './cn-field-config';
import { CnScanService } from '../cn-scan/cn-scan.service';
import { CnScanField, CnScanParty, CnScanPartyDraft, CnScanResult } from '../cn-scan/cn-scan.model';

/** A party the AI scan read but could not add to the master on its own. */
interface AiPendingParty {
  role: 'consignor' | 'consignee';
  field: 'Consignor' | 'Consignee';
  party: CnScanParty;
  busy: boolean;
}

let sGbComponentId = 'LGT_LR';   // Indent Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let sGbEntityIndentRowId: string = '-1';
let oGbCNEnableDisableDataMatrix: any = {};
let ManageCNTypeState: any = {};
let ManageCNGcDataActions: any = {};
let ManageCNClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
let ManageCNSummary: any = {};
let ManageCnDataActions: any = {};
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };



@Component({
  selector: 'app-cnentry',
  templateUrl: './cnentry.page.html',
  styleUrls: ['./cnentry.page.scss'],
  standalone: true,
  imports: [ScanButtonDirective, IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonMenuButton, IonContent, IonFooter, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSpinner, CommonModule,
    FormsModule, QRCodeModule, LookupFieldComponent, PrintMenuButtonComponent, EntryHeaderCardComponent, EntryActionBarComponent, BodyPortalDirective],
})
export class CnentryPage implements OnInit {
  /** CN_default_Val_mob, resolved per load; empty = no configured defaults. */
  cnDefaults = new Map<string, unknown>();
  /** CN_mandatory_flds_mob; drives the red * and the save checks (see cn-field-config.ts). */
  cnMandatory = new Set<string>(CN_FALLBACK_MANDATORY);

  @ViewChildren('Customer,VehicleVendor,VehicleType,VehicleNo,Consignee,Consignor,CustLocation,BusinessUnit,Part,FromBranch,ToBranch,FromLoc,ToLoc', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  @ViewChild('vehicleEntryContainer', { read: ViewContainerRef, static: true })
  vehicleEntryContainer!: ViewContainerRef;
  vehicleEntryComponentRef!: ComponentRef<VehiclePage>;
  @HostListener('paste', ['$event'])
  onPaste(event: ClipboardEvent) {
    const input = event.target as HTMLInputElement;
    const clipboardData = event.clipboardData?.getData('text');
    if (!input || !clipboardData) return;

    const isDateInput = input.type === 'date';
    const isDatetimeInput = input.type === 'datetime-local';
    if (!isDateInput && !isDatetimeInput) return;

    const rawText = clipboardData.trim();
    const parsedDate = this.oRafaiOrmWrapper.parseDateString(rawText);
    if (!parsedDate) return;

    // Use shared formatter
    let formattedValue = '';
    if (isDateInput) {
      formattedValue = parsedDate.toISOString().slice(0, 10); // YYYY-MM-DD
    } else if (isDatetimeInput) {
      formattedValue = this.oRafaiOrmWrapper.formatDateForDatetimeLocal(parsedDate); // ✅ USE IT HERE
    }

    event.preventDefault();
    input.value = formattedValue;
    input.dispatchEvent(new Event('input', { bubbles: true }));
  }
  isModalVisible: boolean = false;
  isCancelModalVisible: boolean = false;
  isEnabled: boolean = false;

  formData = {
    customer: '',
    location: '',
    businessUnit: '',
    movement: '',
    consignor: '',
    consignee: '',
    service: '',
    tariff: 'Standard',
    transport: '',
    vehicle: '',
    collectionDate: ''
  };
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  constructor(public dialog: MatDialog,
    public ngZone: NgZone,
    private modalController: ModalController,
    private alertController: AlertController,
    private navCtrl: NavController,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oLookupService: LookupService,
    private oActivatedRoute: ActivatedRoute,
    private featuresService: featuresService,
    private oRestApiService: RestApiService,
    private router: Router,
    private oLocalStorageService: LocalStorageService,
    private scannerService: ScannerService,
    private lrReportOpener: LrReportOpenerService,
    private cnScanService: CnScanService,
    public tscPrinterService: TscPrinterService,
    // Never injected before: every oGbThis.cdr.detectChanges() call on this page
    // threw "Cannot read properties of undefined".
    private cdr: ChangeDetectorRef) {
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, bluetoothOutline, printOutline, pricetagOutline, unlinkOutline, cashOutline, saveOutline, createOutline, cloudDownloadOutline, qrCodeOutline, checkmarkCircleOutline, sparklesOutline });
  }
  //oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  LoginBranch: ObjectReference | null = null;
  searchText: string = '';
  Username: string = '';
  UserCode: string = '';
  isLoading: boolean = false;

  oLocalIP: any = '0.1.M'//this.oLocalStorageService.getData('LocalIp');
  // oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  qrList: any[] = [];
  showQrModal = false;
  isStickerModalVisible: boolean = false;
  isPrinterBusy: boolean = false;
  stickerList: any[] = [];
  printRangeFrom: number | null = null;
  printRangeTo: number | null = null;
  readonly printOptions: PrintMenuOption[] = [
    { label: 'Thermal Sticker (4x6)', icon: 'pricetag-outline', tone: 'blue', action: () => this.saveAndPrint() },
    { label: 'LR Consignment Note', icon: 'document-text-outline', tone: 'green', action: () => this.openCnCopy() },
    { label: 'Digital Waybill QR', icon: 'qr-code-outline', tone: 'purple', action: () => this.showQrLabels() },
  ];
  readonly lrPrintScanFormats = SCAN_FORMATS.lrSticker;

  get isEditMode(): boolean {
    return !!sGbEntityRowId && sGbEntityRowId !== '-1';
  }

  isAdmin: boolean = false;
  lDirectPrintNewCN: boolean = true;
  lOpenPrintOnLoad: boolean = false;
  //lPageDataLoaded: Promise<boolean>;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);

  nComboSetupStage: number = 0;
  /* Each page will have these data sets by sure just change 'oDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  oLRDetailEmptyRecord: any = {};
  sLRDetailEmptyRecord: string = '';
  oLRChargesEmptyRecord: any = {};
  olrDetailsList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  /** Branch's state, from getEntryPageData. Picks the provider GSTIN for the
   *  E-Way Bill call when the caller does not pass one explicitly. */
  stateRowId: string = '';
  expectedDateError: boolean = false;
  totalItemActualWeight: number = 0;
  totalItemQty: number = 0;
  totalActualCBM: number = 0;
  totalInvoiceAmount: number = 0;
  invoiceNos = [];
  totalChargesAmount: number = 0;
  Currentdatetime: string = '';
  isChargesModalVisible: boolean = false;

  // ngOnInit() {
  //   oGbThis = this;
  //   this.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
  //     sGbEntityRowId = params['EntityRowId'];
  //     // console.log('Entity Row ID:', sGbEntityRowId);
  //   });
  // }
  public async refreshData(event: any) {


    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId'],
        sGbEntityIndentRowId = params['EntityIndentRowId'];
      // console.log('Entity Row ID:', sGbEntityRowId);
    });


    if (sGbEntityIndentRowId) {
      if (sGbEntityIndentRowId === '-1') {
        // Case where EntityIndentRowId is -1
        sGbEntityRowId = sGbEntityIndentRowId;
        oGbThis.getEntryPageData();
      } else {
        // Case where EntityIndentRowId exists and is not -1
        oGbThis.getEntryPageDataIndentForLr();
      }
    }
    else if (sGbEntityRowId) {
      // Case where EntityRowId is present
      oGbThis.getEntryPageData();
    } else {
      console.error("No valid identifiers found in query parameters.");
    }
    event.target.complete(); // Complete the refresh event
  }
  async ngOnInit(): Promise<void> {

    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      //sGbLegacySessionId = params['LegacySessionId'],
      sGbEntityRowId = params['EntityRowId']
      sGbEntityIndentRowId = params['EntityIndentRowId'];
      oGbThis.lOpenPrintOnLoad = params['openPrint'] === 'true';
      // Opened from the dashboard AI scanner: an extracted CN is waiting to overlay.
      oGbThis.aiPrefillPending = (params['aiPrefill'] === '1' || params['aiPrefill'] === 'true') && oGbThis.cnScanService.hasPending();
      // console.log('Entity Row ID:', sGbEntityRowId);
    });

    // Fetch session data properly
    const sessionData = await oGbThis.oLocalStorageService.getSessionData();

    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    console.log('locsess', oGbThis.oLogisticSessionData);

    if (sGbEntityRowId) {
      oGbThis.getEntryPageData();
    }
    else if (sGbEntityIndentRowId) {
      oGbThis.getEntryPageDataIndentForLr();
    }
    else {
      console.error("No valid identifiers found.");
    }
  }
  async openVehicleMasterModal() {
    console.log('STEP-1 CN CLICK');
    const modal = await this.modalController.create({
      component: VehiclePage,
      componentProps: {
        isModal: true,
        entityRowId: '-1'
      },
      cssClass: 'vehicle-master-modal'
    });
    console.log('STEP-2 MODAL CREATED');
    await modal.present();
    console.log('STEP-3 MODAL PRESENTED');
    const { data } = await modal.onDidDismiss();

    if (data) {
      console.log('Vehicle Saved : ', data);
      oGbThis.oDataEntity.lrHead.VehicleNo = {
        Code: data.VehicleRowId,
        Text: data.RtoNumber
      };
    }
  }
  /** Reads CN_default_Val_mob and CN_mandatory_flds_mob from the loaded app variables. */
  private loadCnFieldConfig(): void {
    oGbThis.cnDefaults = parseCnDefaults(oGbThis.oAppVariables);
    oGbThis.cnMandatory = parseCnMandatory(oGbThis.oAppVariables);
  }

  /** Copies the configured defaults of one scope onto a record (lrHead or a detail line). */
  private applyCnDefaults(record: any, scope: CnFieldScope): any {
    if (!record) { return record; }
    for (const field of CN_FIELDS) {
      if (field.scope !== scope || !oGbThis.cnDefaults.has(field.key)) { continue; }
      const value = resolveCnDefault(field, oGbThis.cnDefaults.get(field.key), oGbThis.oAppDataLists);
      if (value === undefined) {
        console.warn(`${CN_DEFAULT_VAL_APPVAR}: default for ${field.key} not found in this database; left empty.`);
        continue;
      }
      record[field.key] = typeof value === 'object' ? { ...(value as object) } : value;
    }
    return record;
  }

  private applyItemDefaults(record: any): any {
    return oGbThis.applyCnDefaults(record, 'item');
  }

  /** Red * on a field: the same CN_mandatory_flds_mob list the save check uses. */
  isRequired(key: string): boolean {
    return this.cnMandatory.has(key);
  }

  /** "ManualCN" in CN_mandatory_flds_mob: the client books on pre-printed stationery, so the CN
   *  number is always typed (Is Manual CN locked on, no auto-numbering). */
  get manualCnRequired(): boolean {
    return this.cnMandatory.has(CN_MANUAL_CN_KEY);
  }

  /** Suffix for ion-input labels, which carry the * in their text. */
  reqMark(key: string): string {
    return this.isRequired(key) ? ' *' : '';
  }

  /**
   * The API serialises the detail part number as `partno`, while this page reads
   * and writes `PartNo`. A reopened CN therefore showed the description in the
   * part-no slot and editing a line failed "Please select Part No". The server
   * binds case-insensitively, so keeping only `PartNo` saves to the same column.
   */
  private normalizePartNo(record: any): void {
    if (!record || !('partno' in record)) { return; }
    record.PartNo = record.PartNo || record.partno || record.Part?.Text || '';
    delete record.partno;
  }

  private normalizeLoadedDetails(): void {
    (oGbThis.oDataEntity?.lrDetails || []).forEach((d: any) => oGbThis.normalizePartNo(d));
    oGbThis.normalizePartNo(oGbThis.oLRDetailEmptyRecord);
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "AllConrForGodownBranchwise,ADDRESS_COMPARE,ActWt_cond_chk,Arco_STAX_cond,AutoWeight,BII_RECEIPTDATELOCK,CFT_BASE_FT_OR_INCH,COD_Amount,Chargedwt_cond_chk,Chk_Party_CreditPeriod,Clear_lr_Party_flds,Cntr_toBranch,ContractRateCompare,DelAtDisabled,FOV_Branch,FOV_value,GCPayableCond,GC_payable_by_Cond,GcPayableByEnable,IS_DATA_ACCESS_APPL,InvValue_cond_chk,Inv_No_cmp,Inv_Value_cmp,IsRouteComp,Jumping_Lr,LRChargesAmount,LR_INVNO_LENGTH,LR_INVNo_Duplicate,LR_InvNo_Val,LR_SP,LrUpdate,MAX_ITEM_IN_LR,MAX_SEARCH_PAGE_ROWS,MENUXML,Manually_Del_At,ODASALESCONTRACTKMWISE,ODC_BRANCH,PAIDLRSERTAXFORBATCO,PARTYWISE,PartyContractUnit,PreventDoublePrint,ReverseCollDel,SERIES_LENGTH,SaleCntrODA,ScheduledDateLog,Service_tax,TBBHide_cond_chk,Tolerance,Tolerance_Enable,UPDATE_LR_SP,consgmt_contract_unitwise,default_contract_chrge,hideTBBrateFromLR,lr_CFT_default_value,lr_cc_attach,lr_fov_Self_value,lr_fov_Transporter_value,lr_self,removepostback,sale_freight_0_applicable,shedule_date_masterwise,JWF-LR-SAVE-QUEUE,JWF-LR-PAGE-TYPE,JWF-LRDTLS-CUSTOM-ITEMDESC,JWF-LRDTLS-CUSTOM-ONKAR,JWF-LRDTLS-CUSTOM-CHIRAG,JWF-MANUAL-PINCODE,GST_EFFECTIVE_DATE,E_WAY_BILL_SAME_STATE,E_WAY_BILL,JWF-SHOW-PARKED-VEHICLES,JWF-CANCEL-GC-ENTRY-ENABLED,MALL,MODERN TRADE,CHECKEWAYBINNNO,JWF_COMPARE_EWAYBILL_GST,JWF_LR_GENERATE_EWAYBILLNO," + CN_DEFAULT_VAL_APPVAR + "," + CN_MANDATORY_APPVAR,
      "AppListRefNames": "INDENT_MODE,3PL,TARRIF_TYPE,MOVEMENT_TYPE,BANK,BUSINESS_UNIT,CARRIER,LR_BUSINESS_PROCESS,BILL_RECEIPT_TYPES,COLLECTION_TYPE,CONTRACT_CHARGE_APPLY,CONTRACT_CHARGE_SCOPE,CONTRACT_GEOGRAPHY,DELIVERY_TYPE,GC_PAYABLE_BY,GEN_UNITS,INSURANCE_BY,INSURANCE_COMPANY,ITEM_LIST,LR_OPS_STATUS,LR_PAYMENT_TYPES,LR_STATE,LR_TYPES,OBJECT_STATUS,PACKAGING_TYPES,TAX_PAYING_PARTY,TRANSPORT_MODE,VEHICLE_CONDITION_STATUS,REGION,ITEM_CATEGORY,ITEM_MASTER,BRANCH,LR_CHARGE_HEADS,LR_MODIFICATION_REASONS,VEHICLE_TYPES,VEHICLE_TYPES_CAPACITY,COUNTRY,STATE,VEHICLE_AGENT,ETA_REASON",
      "EntityRowId": sGbEntityRowId
      //"flag": "1"
    };
    oDataInPackets.AppVariableNames = `DWB_BARCODE_URL,${oDataInPackets.AppVariableNames}`;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      //let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      //console.log("Legaccy Data",oRefinedSessionData);
      //oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.loadCnFieldConfig();
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sLRDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.applyItemDefaults(oGbThis.oLRDetailEmptyRecord);
      oGbThis.normalizeLoadedDetails();
      oGbThis.oLRChargesEmptyRecord =JSON.parse(oApiResponse.DataOutPackets["ChargesEmptyRecord"]);
      // The API has always returned this; nothing read it, so the eway bill call
      // went out with StateRowId undefined and could not resolve a provider GSTIN.
      oGbThis.stateRowId = oApiResponse.DataOutPackets["StateRowId"] || '';

      console.log('oAppDataLists', oGbThis.oAppDataLists);
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oLRDetailEmptyRecord);
      console.log('oLRChargesEmptyRecord', oGbThis.oLRChargesEmptyRecord);


      if (sGbEntityRowId === '-1') {
        oGbThis.oDataEntity.lrHead.CreationDate = oGbThis.entryCreationDateTime(oGbThis.oDataEntity.lrHead.CreationDate, sGbEntityRowId === '-1');
        oGbThis.oDataEntity.lrHead.createdDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.createdDate);
        oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.ExpectedCollectionDate);
        oGbThis.oDataEntity.lrHead.CrtuserIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.lrHead.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.lrHead.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.lrHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.lrHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.lrHead.CurrentBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.lrHead.CurrentBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.lrHead.FromBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.lrHead.FromBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.lrHead.UserCreated.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.lrHead.UserCreated.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

        // Payable By stays an explicit operator choice unless the client configures a default.
        oGbThis.oDataEntity.lrHead.PayableBy = { Code: '', Text: '' };
        // Billing Type, GC Type, Collection / Delivery Type, Transport Mode, ... come from
        // CN_default_Val_mob (they used to be hard-coded here).
        oGbThis.applyCnDefaults(oGbThis.oDataEntity.lrHead, 'head');
        if (oGbThis.manualCnRequired) { oGbThis.oDataEntity.lrHead.IsManualCN = true; }
        // Blank entity and client defaults are in place; overlay the AI scan last.
        oGbThis.applyAiPrefillIfPending();
      }
      else {
        //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
        oGbThis.oDataEntity.lrHead.CreationDate = oGbThis.entryCreationDateTime(oGbThis.oDataEntity.lrHead.CreationDate, sGbEntityRowId === '-1');
        oGbThis.oDataEntity.lrHead.UpduserIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.lrHead.updatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.lrHead.updatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.lrHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.UpdatedDate);
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      console.log(' oGbThis.oDataEntity.lrHead.Location.Code', oGbThis.oDataEntity.lrHead.Location.Code);
      if (oGbThis.lOpenPrintOnLoad) {
        oGbThis.lOpenPrintOnLoad = false;
        setTimeout(() => oGbThis.showQrLabels(), 400);
      }
    });

  }
  fetchVehicleForEdit(vehicleCode: string): void {
    const sGbComponentId = 'LGT_VEHICLE';
    const sContext = 'getEntryPageData';
    const oDataInPackets = {
      AppVariableNames: '',
      AppListRefNames: 'OBJECT_STATUS,VEHICLE_OWNER_TYPE,ENGINE_TYPE',
      EntityRowId: vehicleCode
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        const vehicleData = JSON.parse(oApiResponse?.DataOutPackets?.DataEntity || '{}');
        oGbThis.openVehicleEntry(vehicleData);
      }
    );
  }

  openVehicleEntry(vehicleData: any): void {
    const dialogRef = oGbThis.dialog.open(VehiclePage, {
      width: '90vw',
      height: '60vh',
      disableClose: true,
      data: {
        isModal: true,
        vehicle: null,
        forceNew: true
      }
    });

    dialogRef.afterClosed().subscribe((result: any) => {
      console.log('The Vehicle Entry Short dialog was closed', result);

      if (result && result.newVehicleSaved && result.Vehicle_Code) {
        console.log(`New Vehicle created: Code = ${result.Vehicle_Code}, Text = ${result.Vehicle_Text}`);

        oGbThis.oDataEntity.lrHead.VehicleNo.Code = result.Vehicle_Code;
        oGbThis.oDataEntity.lrHead.VehicleNo.Text = result.Vehicle_Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'VehicleNo', 'VehicleNo');
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'VehicleType', 'VehicleType');
      }
    });
  }

  openVehicleDialog(): void {
    // const vehicleCode = oGbThis.oDataEntity?.lrHead?.VehicleNo?.Code;
    // const hasValidCode = vehicleCode && vehicleCode.trim() !== '' && vehicleCode !== '-1';
    // if (hasValidCode) {
    //   oGbThis.fetchVehicleForEdit(vehicleCode);
    // } else {
    //   oGbThis.openVehicleEntry("-1");
    // }
    oGbThis.openVehicleEntry(null);
  }

  openChargesModal() {
    oGbThis.isChargesModalVisible = true;
    if (!oGbThis.oDataEntity.lrCharges) {
      oGbThis.oDataEntity.lrCharges = [];
    }
  }

  async closeChargesModal() {

    const isValid = await oGbThis.validateCharges();
    if (!isValid) {
      return;
    }
    oGbThis.isChargesModalVisible = false;
  }
  getEntryPageDataIndentForLr(): void {
    let lReadyToCallApi = false, sContext = 'getEntityGraph_indent_for_lr';
    let oDataInPackets: any = {
      "AppVariableNames": CN_DEFAULT_VAL_APPVAR + "," + CN_MANDATORY_APPVAR,
      "AppListRefNames": "INDENT_MODE,3PL,TARRIF_TYPE,MOVEMENT_TYPE,BANK,BUSINESS_UNIT,CARRIER,LR_BUSINESS_PROCESS,BILL_RECEIPT_TYPES,COLLECTION_TYPE,CONTRACT_CHARGE_APPLY,CONTRACT_CHARGE_SCOPE,CONTRACT_GEOGRAPHY,DELIVERY_TYPE,GC_PAYABLE_BY,GEN_UNITS,INSURANCE_BY,INSURANCE_COMPANY,ITEM_LIST,LR_OPS_STATUS,LR_PAYMENT_TYPES,LR_STATE,LR_TYPES,OBJECT_STATUS,PACKAGING_TYPES,TAX_PAYING_PARTY,TRANSPORT_MODE,VEHICLE_CONDITION_STATUS,REGION,ITEM_CATEGORY,ITEM_MASTER,BRANCH,LR_CHARGE_HEADS,LR_MODIFICATION_REASONS,VEHICLE_TYPES,VEHICLE_TYPES_CAPACITY,COUNTRY,STATE,VEHICLE_AGENT,ETA_REASON",
      "EntityRowId": sGbEntityIndentRowId
      //"flag": "1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      //console.log("Legaccy Data",oRefinedSessionData);
      //oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.loadCnFieldConfig();
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sLRDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.applyItemDefaults(oGbThis.oLRDetailEmptyRecord);
      oGbThis.normalizeLoadedDetails();
      oGbThis.oLRChargesEmptyRecord =JSON.parse(oApiResponse.DataOutPackets["ChargesEmptyRecord"]);
      // The API has always returned this; nothing read it, so the eway bill call
      // went out with StateRowId undefined and could not resolve a provider GSTIN.
      oGbThis.stateRowId = oApiResponse.DataOutPackets["StateRowId"] || '';

      //console.log('oAppVariables' , oGbThis.oAppVariables );
      //console.log('oAppDataLists' , oGbThis.oAppDataLists );
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oLRDetailEmptyRecord);
      console.log('oLRChargesEmptyRecord', oGbThis.oLRChargesEmptyRecord);
      // if (oGbThis.oDataEntity.lrHead.RowId   === -1){

      //oGbThis.oDataEntity.lrHead.CreationDate =  oGbThis.Currentdatetime;
      //oGbThis.oDataEntity.lrHead.ExpectedCollectionDate =    oGbThis.Currentdatetime;
      //oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

      // const defaultLR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(option => option.Text === 'TBB');
      // if (defaultLR_PAYMENT_TYPES) {
      //   oGbThis.oDataEntity.lrHead.PaymentType.Code = defaultLR_PAYMENT_TYPES.Code;
      //   oGbThis.oDataEntity.lrHead.PaymentType.Text = defaultLR_PAYMENT_TYPES.Text;
      // }
      // const defaultMOVEMENT_TYPE = oGbThis.oAppDataLists.MOVEMENT_TYPE.find(option => option.Text === 'Inbound');
      // if (defaultMOVEMENT_TYPE) {
      //   oGbThis.oDataEntity.lrHead.MovementType.Code = defaultMOVEMENT_TYPE.Code;
      //   oGbThis.oDataEntity.lrHead.MovementType.Text = defaultMOVEMENT_TYPE.Text;
      // }
      oGbThis.oDataEntity.lrHead.CreationDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.CreationDate);
      oGbThis.oDataEntity.lrHead.createdDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.createdDate);
      oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.ExpectedCollectionDate);
      oGbThis.oDataEntity.lrHead.CrtuserIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.lrHead.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.lrHead.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      oGbThis.oDataEntity.lrHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
      oGbThis.oDataEntity.lrHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;


      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(oGbThis.oDataEntity.lrHead);
      oGbThis.oDataEntity.lrDetails.forEach((element: ElementRef) => {
        oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(element);
      });

      //}
      // else{
      //   oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
      // }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });

  }
  openPrintUrl(url: string | null | undefined): void {
    if (url) {
      window.open(url, '_blank');
    } else {
      console.warn('Print URL is not available.');
    }
  }

  /**
   * CN Copy: opens the LR_PRINT report PDF for this consignment. The old button
   * read lrHead.LrPrintUrl, a field the API never sends, so it never opened
   * anything. The LR report base URL comes from DWB_BARCODE_URL.
   */
  get cnCopyUrl(): string {
    const sLrId = String(oGbThis?.oDataEntity?.lrHead?.LrId || '').trim();
    if (!sLrId) { return ''; }
    return oGbThis.scannerService.buildLrReportUrl(sLrId, oGbThis?.oAppVariables?.['DWB_BARCODE_URL']);
  }

  onLrPrintBarcodeScanned(raw: string): void {
    const parsed = this.scannerService.interpretScan(raw);
    const lrNo = String(parsed.lrNo || '').replace(/^LR_NO-/i, '').trim();
    if (!/^[A-Za-z0-9]+$/.test(lrNo)) {
      void this.showPrinterAlert('LR print', 'Scan a valid LR barcode.');
      return;
    }
    const url = this.scannerService.buildLrReportUrl(lrNo, this.oAppVariables?.['DWB_BARCODE_URL']);
    if (!url) {
      void this.showPrinterAlert('LR print', 'DWB_BARCODE_URL is not configured.');
      return;
    }
    void this.openLrReport(url, lrNo);
  }

  private async openLrReport(url: string, lrNo: string): Promise<void> {
    try {
      await this.lrReportOpener.open(url, lrNo);
    } catch (error) {
      console.error('Could not download the LR report PDF.', error);
      await this.showPrinterAlert('LR print', error instanceof Error ? error.message : 'Could not download the LR report PDF.');
    }
  }

  async openCnCopy(): Promise<void> {
    const sUrl = oGbThis.cnCopyUrl;
    if (!sUrl) {
      const hasLrNo = !!String(oGbThis?.oDataEntity?.lrHead?.LrId || '').trim();
      await oGbThis.showPrinterAlert('CN Copy', hasLrNo
        ? 'DWB_BARCODE_URL is not configured.'
        : 'Save the consignment first: a CN number is needed to print the copy.');
      return;
    }
    await oGbThis.openLrReport(sUrl, String(oGbThis.oDataEntity?.lrHead?.LrId || '').trim());
  }

  showQrLabels() {
    const lrNo = oGbThis.oDataEntity.lrHead?.LrId || '';
    const origin = oGbThis.oDataEntity.lrHead?.CollectionArea?.Text || '';
    const destination = oGbThis.oDataEntity.lrHead?.DeliveryArea?.Text || '';
    const totalBoxes = Number(oGbThis.oDataEntity.lrHead?.TotalQty || 0);

    oGbThis.stickerList = [];
    let runningBoxNo = 1;

    if (Array.isArray(oGbThis.oDataEntity.lrDetails)) {
      for (const detail of oGbThis.oDataEntity.lrDetails) {
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)) continue;
        const qty = Number(detail.ItemQty || 0);
        for (let i = 0; i < qty; i++) {
          const boxNo = runningBoxNo++;
          oGbThis.stickerList.push({ lrNo, origin, destination, totalBoxes, boxNo, qrText: `${lrNo}-${boxNo}/${totalBoxes}` });
        }
      }
    }

    if (oGbThis.stickerList.length === 0 && totalBoxes > 0) {
      for (let i = 1; i <= totalBoxes; i++) {
        oGbThis.stickerList.push({ lrNo, origin, destination, totalBoxes, boxNo: i, qrText: `${lrNo}-${i}/${totalBoxes}` });
      }
    }

    oGbThis.printRangeFrom = null;
    oGbThis.printRangeTo = null;
    oGbThis.isStickerModalVisible = true;
  }

  closeStickerModal() {
    oGbThis.isStickerModalVisible = false;
  }

  async connectPrinter(): Promise<void> {
    try {
      oGbThis.isPrinterBusy = true;
      const printerName = await oGbThis.tscPrinterService.connect();
      await oGbThis.showPrinterAlert('Connected', `Connected to: ${printerName}`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Connection Failed', error?.message || 'Could not connect to printer.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async disconnectPrinter(): Promise<void> {
    try {
      oGbThis.isPrinterBusy = true;
      await oGbThis.tscPrinterService.disconnect();
      await oGbThis.showPrinterAlert('Disconnected', 'Printer disconnected.');
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Disconnect Failed', error?.message || 'Could not disconnect printer.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async testPrintPrinter(): Promise<void> {
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }
    try {
      oGbThis.isPrinterBusy = true;
      await oGbThis.tscPrinterService.testPrint();
      await oGbThis.showPrinterAlert('Test Printed', 'Test sticker sent to printer.');
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Test Print Failed', error?.message || 'Could not send test print.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async printAllStickers(): Promise<void> {
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }
    try {
      oGbThis.isPrinterBusy = true;
      for (const sticker of oGbThis.stickerList) {
        await oGbThis.tscPrinterService.printCnLabel(
          { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText } as CnStickerData,
          sticker.boxNo,
          sticker.totalBoxes
        );
      }
      await oGbThis.showPrinterAlert('Printed', `${oGbThis.stickerList.length} sticker(s) sent to printer.`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print stickers.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async printRangeStickers(): Promise<void> {
    const from = Number(oGbThis.printRangeFrom);
    const to = Number(oGbThis.printRangeTo);
    const total = oGbThis.stickerList.length;

    if (!from || !to || from < 1 || to < 1) {
      await oGbThis.showPrinterAlert('Invalid Range', 'Please enter a valid From and To box number.');
      return;
    }
    if (from > to) {
      await oGbThis.showPrinterAlert('Invalid Range', '"From" must be less than or equal to "To".');
      return;
    }
    if (from > total || to > total) {
      await oGbThis.showPrinterAlert('Invalid Range', `Range must be within 1 to ${total}.`);
      return;
    }
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }

    const rangeStickers = oGbThis.stickerList.filter((s: any) => s.boxNo >= from && s.boxNo <= to);
    try {
      oGbThis.isPrinterBusy = true;
      for (const sticker of rangeStickers) {
        await oGbThis.tscPrinterService.printCnLabel(
          { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText } as CnStickerData,
          sticker.boxNo,
          sticker.totalBoxes
        );
      }
      await oGbThis.showPrinterAlert('Printed', `Stickers ${from} to ${to} (${rangeStickers.length} sticker(s)) sent to printer.`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print stickers.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async printSingleStickerAt(sticker: any): Promise<void> {
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }
    try {
      oGbThis.isPrinterBusy = true;
      await oGbThis.tscPrinterService.printCnLabel(
        { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText } as CnStickerData,
        sticker.boxNo,
        sticker.totalBoxes
      );
      await oGbThis.showPrinterAlert('Printed', `Sticker ${sticker.boxNo}/${sticker.totalBoxes} sent to printer.`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print sticker.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  private async showPrinterAlert(header: string, message: string): Promise<void> {
    const alert = await this.alertController.create({ header, message, buttons: ['OK'] });
    await alert.present();
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  clearField(fieldType: string) {
    switch (fieldType) {
      case 'Customer':
        this.oDataEntity.lrHead.Customer = { Code: '', Text: '' };
        // Billing Party mirrors Customer; clear both so lr_billingparty2bc_cust
        // does not keep a stale party after the Billing Party field is cleared.
        this.oDataEntity.lrHead.BillingParty = { Code: '', Text: '' };
        this.filteredCustomers = [];
        break;

      case 'Location':
        this.oDataEntity.lrHead.Location = { Code: '', Text: '' };
        this.filteredLocations = [];
        break;

      case 'BusinessUnit':
        this.oDataEntity.lrHead.BusinessUnit = { Code: '', Text: '' };
        this.filteredBusinessUnits = [];
        break;

      case 'Consignor':
        this.oDataEntity.lrHead.Consignor = { Code: '', Text: '' };
        this.filteredConsignors = [];
        break;

      case 'Consignee':
        this.oDataEntity.lrHead.Consignee = { Code: '', Text: '' };
        this.filteredConsignees = [];
        break;

      case 'VehicleNo':
        this.oDataEntity.lrHead.VehicleNo = { Code: '', Text: '' };
        this.filteredVehicle = [];
        break;

      case 'FromLoc':
        this.oDataEntity.lrHead.CollectionArea = { Code: '', Text: '' };
        this.filteredFromLocation = [];
        break;

      case 'ToLoc':
        this.oDataEntity.lrHead.DeliveryArea = { Code: '', Text: '' };
        this.filteredToLocation = [];
        break;

      case 'ToBranch':
        this.oDataEntity.lrHead.ToBranch = { Code: '', Text: '' };
        this.filteredToBranch = [];
        break;

      case 'VehicleType':
        this.oDataEntity.lrHead.VehicleType = { Code: '', Text: '' };
        this.filteredVehicleType = [];
        break;

      case 'ItemDescription':
        this.oLRDetailEmptyRecord.Part = { Code: '', Text: '' };
        this.oLRDetailEmptyRecord.PartNo = '';
        this.oLRDetailEmptyRecord.ItemDescription = '';
        this.filteredItemDescriptions = [];
        break;

      case 'ItemType':
        this.oLRDetailEmptyRecord.ItemType.Text = { Code: '', Text: '' };
        this.filteredItemType = [];
        break;

    }
  }

  async onOpencancleModel() {
    const display = `Are you sure you want to Cancel Consignment Id: ${oGbThis.oDataEntity.lrHead.LrId} ?.`
    //ManageMsgPanel.showScreenMessage(MsgType.Warning, display, 'CancelCN');
    const alertEl = await this.alertController.create({
      header: MsgType.Warning,
      message: `${display}.`,
      buttons: [
        {
          text: 'No',
          role: 'cancel'
        },
        {
          text: 'CancelCN',
          handler: () => {
            this.CancelCN('CancelCN');
          }
        }
      ]

      // buttons: ['CancelIndent']
    });

    await alertEl.present();
  }
  // onClickAddItems() {
  //   const invalidField = oGbThis.ValidationsForDetails();
  //   if (invalidField) {
  //     oGbThis.isSubmitting = false;
  //     ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
  //     return;
  //   } else {

  //     const existingIndex = oGbThis.oDataEntity.lrDetails.findIndex(
  //       (record: any) => record.RowId === oGbThis.oLRDetailEmptyRecord.RowId
  //     );
  //     // const recordToEdit = oGbThis.oDataEntity.lrDetails.find(
  //     //   (record) => record.RowId === oGbThis.oLRDetailEmptyRecord.RowId
  //     // );
  //     // Assign index as RowId if RowId is not present
  //     if (existingIndex === -1) {
  //       const newRecord = { ...oGbThis.oLRDetailEmptyRecord };
  //       newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.lrDetails.length + 1;
  //       //newRecord.CreatedDate = new Date().toISOString(); // Set current date and time
  //       console.log('newRecord', newRecord);
  //       oGbThis.oDataEntity.lrDetails.push(newRecord);
  //       console.log('oGbThis.oDataEntity.lrDetails', oGbThis.oDataEntity.lrDetails);

  //     } else {
  //       // Update the existing record
  //       oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oLRDetailEmptyRecord)
  //       oGbThis.oDataEntity.lrDetails[existingIndex] = { ...oGbThis.oLRDetailEmptyRecord };
  //       console.log('Record updated', oGbThis.oDataEntity.lrDetails[existingIndex]);
  //     }

  //     oGbThis.calculateTotalsAndInvoiceNos();
  //     oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
  //     //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLRDetailEmptyRecord, 'Part', 'Part');
  //     oGbThis.oLRDetailEmptyRecord = {};
  //     oGbThis.isModalVisible = false;
  //     // const modalCloseButton = document.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
  //     // if (modalCloseButton) {
  //     //   modalCloseButton.click(); // Trigger the click event on the close button
  //     // }
  //   }
  // }
  async onClickAddItems() {
    const invalidField = oGbThis.ValidationsForDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;

      // Validation popup (same style as LR submit form)
      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: `Please select ${invalidField}.`,
        buttons: ['OK']
      });

      await alertEl.present();
      return;
    } else {
      const existingIndex = oGbThis.oDataEntity.lrDetails.findIndex(
        (record: any) => record.RowId === oGbThis.oLRDetailEmptyRecord.RowId
      );

      if (existingIndex === -1) {
        const newRecord = { ...oGbThis.oLRDetailEmptyRecord };
        newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.lrDetails.length + 1;
        console.log('newRecord', newRecord);

        oGbThis.oDataEntity.lrDetails.push(newRecord);
        console.log('oGbThis.oDataEntity.lrDetails', oGbThis.oDataEntity.lrDetails);

      } else {
        // Update existing record
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oLRDetailEmptyRecord)
        oGbThis.oDataEntity.lrDetails[existingIndex] = { ...oGbThis.oLRDetailEmptyRecord };
        console.log('Record updated', oGbThis.oDataEntity.lrDetails[existingIndex]);
      }

      oGbThis.calculateTotalsAndInvoiceNos();

      // Reset record
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
      oGbThis.oLRDetailEmptyRecord = {};
      oGbThis.isModalVisible = false;
    }
  }

  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.lrDetails.find(
      (record: any, index: any) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oLRDetailEmptyRecord = { ...recordToEdit };
      // Editing an existing line: the counter reflects the number already on it,
      // and that number counts as fetched so reopening does not re-hit the portal.
      oGbThis.ewayBillTypedLength = String(recordToEdit.EwayBillNumber || '').trim().length;
      oGbThis.sLastFetchedEwayDetail = String(recordToEdit.EwayBillNumber || '').trim();

      //   if (oGbThis.oLRDetailEmptyRecord.InvoiceDate) {
      //     oGbThis.oLRDetailEmptyRecord.InvoiceDate =
      //       oGbThis.formatDateOnly(oGbThis.oLRDetailEmptyRecord.InvoiceDate);
      //   }
      //   if (oGbThis.oLRDetailEmptyRecord.EwayBillDate) {
      //     oGbThis.oLRDetailEmptyRecord.EwayBillDate =
      //       oGbThis.formatDateOnly(oGbThis.oLRDetailEmptyRecord.EwayBillDate);
      //   }
      //   if (oGbThis.oLRDetailEmptyRecord.EwayBillValidupto) {
      //     oGbThis.oLRDetailEmptyRecord.EwayBillValidupto =
      //       oGbThis.formatDateOnly(oGbThis.oLRDetailEmptyRecord.EwayBillValidupto);
      //   }

      //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLRDetailEmptyRecord, 'Part', 'Part');
      //   //console.log('Editing Record:', oGbThis.oLRDetailEmptyRecord);
      //   if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLRDetailEmptyRecord)) {
      //     sLoadMsg = "Please enter part details";
      //     ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      //   }
      //   else {
      //     sLoadMsg = "Selected record is open, data can be modified ";
      //     ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      //   }
      // } else {
      //   console.error('Record not found with RowId:', RowId);
      // }
      oGbThis.isModalVisible = true;
    } else {
      console.error('Record not found with RowId:', RowId);

    }
  }
  ClearList() {
    let sLoadMsg: string = '';
    // if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLRDetailEmptyRecord)) {
    //   sLoadMsg = "Please enter part details";
    //   ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    // }
    // else {
    //   sLoadMsg = "Selected record is open, data can be modified";
    //   ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    // }
    oGbThis.oLRDetailEmptyRecord = oGbThis.applyItemDefaults(JSON.parse(oGbThis.sLRDetailEmptyRecord));
    oGbThis.isModalVisible = false;

    //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLRDetailEmptyRecord, 'Part', 'Part');
  }
  calculateTotalsAndInvoiceNos() {
    // Initialize totals to 0
    oGbThis.totalActualCBM = 0;
    oGbThis.totalItemQty = 0;
    oGbThis.totalItemActualWeight = 0;
    oGbThis.totalInvoiceAmount = 0;

    // Initialize InvoiceNo tracking
    oGbThis.invoiceNosSet = new Set();

    // Check if lrDetails is a valid array before iterating
    if (Array.isArray(oGbThis.oDataEntity.lrDetails)) {
      oGbThis.oDataEntity.lrDetails.forEach((record: any) => {
        // Use the provided function to check if the record is marked as deleted
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
          console.log('Skipping deleted record:', record);
          return;
        }

        // Process the record
        console.log('Processing record:', record);
        oGbThis.totalActualCBM += parseFloat(record.ActualCBM || 0);
        oGbThis.totalItemQty += parseFloat(record.ItemQty || 0);
        oGbThis.totalItemActualWeight += parseFloat(record.ItemActualWeight || 0);
        oGbThis.totalInvoiceAmount += parseFloat(record.InvoiceAmount || 0);

        if (record.InvoiceNo) {
          oGbThis.invoiceNosSet.add(record.InvoiceNo);
        }
      });
    } else {
      console.error('oGbThis.oDataEntity.lrDetails is not an array:', oGbThis.oDataEntity.lrDetails);
    }

    // Convert Set to Array and create comma-separated InvoiceNos
    oGbThis.invoiceNos = Array.from(oGbThis.invoiceNosSet);
    const commaSeparatedInvoiceNos = oGbThis.invoiceNos.join(', ');

    // Update lrHead with calculated values
    oGbThis.oDataEntity.lrHead.TotalActualCBM = oGbThis.totalActualCBM;
    oGbThis.oDataEntity.lrHead.TotalQty = oGbThis.totalItemQty;
    oGbThis.oDataEntity.lrHead.TotalWeight = oGbThis.totalItemActualWeight;
    oGbThis.oDataEntity.lrHead.InvoiceValue = oGbThis.totalInvoiceAmount;
    oGbThis.oDataEntity.lrHead.InvoiceNo = commaSeparatedInvoiceNos;

    // Log results for debugging
    console.log('Calculated Totals:', {
      TotalActualCBM: oGbThis.oDataEntity.lrHead.TotalActualCBM,
      TotalQty: oGbThis.oDataEntity.lrHead.TotalQty,
      TotalWeight: oGbThis.oDataEntity.lrHead.TotalWeight,
      InvoiceValue: oGbThis.oDataEntity.lrHead.InvoiceValue,
      InvoiceNo: oGbThis.oDataEntity.lrHead.InvoiceNo,
    });
  }
  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.lrDetails);
    oGbThis.calculateTotalsAndInvoiceNos();
  }
  calculateTotalAmount(): void {
    if (oGbThis.oDataEntity?.lrCharges?.length) {
      oGbThis.oDataEntity.lrHead.GrandTotal = oGbThis.oDataEntity.lrCharges
        .reduce((sum: any, charge: any) => sum + (charge.Amount || 0), 0);
    }
    // oGbThis.calculateBalanceAmount();
  }
  /* 
 *** Section 2 - All combo and dialogs on page to be setup  ***     
*/
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity?.lrHead)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');

  }
  getExcludeRowIds(): string {
    let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.userRolemapping),
      aLocDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.location),
      aBranchDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.branch),
      aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.department),


      aLhsRowIds: string[] = [],
      sLhsRowIds: string = "";

    // Add UserRoleRowId.Code from userRolemapping
    aLhsDetails.forEach(function (oLhsDetail: any) {
      if (oLhsDetail?.UserRoleRowId?.Code) {
        aLhsRowIds.push(oLhsDetail.UserRoleRowId.Code);
      }
    });

    // Add UserRoleRowId.Code from location details
    aLocDetails.forEach(function (oLocDetail: any) {
      if (oLocDetail?.UserLocation?.Code) {
        aLhsRowIds.push(oLocDetail.UserLocation.Code);
      }
    });
    aBranchDetails.forEach(function (oBranchDetail: any) {
      if (oBranchDetail?.UserBranch?.Code) {
        aLhsRowIds.push(oBranchDetail.UserBranch.Code);
      }
    });
    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.UserDepartment?.Code) {
        aLhsRowIds.push(oDeptDetail.UserDepartment.Code);
      }
    });




    // Optional: filter out rowIds if they meet a specific deletion condition
    // Example: exclude rowIds that are to be deleted (you can modify this logic)
    // aLhsRowIds = aLhsRowIds.filter(id => !idsToDelete.includes(id));

    sLhsRowIds = aLhsRowIds.join(',');

    return sLhsRowIds;
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerBusinessUnit':
        oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.lrHead.Location.Code;
        break;
      case 'SelectCustomerLocation':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;
      case 'selectparty_consignee':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Consignee.Code;
        break;
      case 'selectparty_consignor':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Consignor.Code;
        break;
      // case 'SelectFromBranch':
      //   oSearchDataSpec.CustomSearchParms['BrRowid'] = oGbThis.oDataEntity.lrHead.FromBranch.Code;
      //   break;
      // case 'SelectToBranch':
      //   oSearchDataSpec.CustomSearchParms['BrRowid'] = oGbThis.oDataEntity.lrHead.ToBranch.Code;
      //   break;
      case 'selectparty_customer':
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;
      case 'SelectFromLocation':
        //oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;
      case 'SelectToLocation':
        //oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;
      case 'SelectToBranchForVehicleTat':
        //oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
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
      case 'selectparty_customer':
        oGbThis.oDataEntity.lrHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.Customer.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.lrHead.BillingParty = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'Customer';
        break;

      case 'SelectCustomerLocation':
        oGbThis.oDataEntity.lrHead.Location = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };

        oGbThis.oDataEntity.lrHead.BillingParty = { Code: aSelectedRecords[0].BillingParty_Code, Text: aSelectedRecords[0].BillingParty_Text };
        oGbThis.oDataEntity.lrHead.CustomerAddress = { Code: aSelectedRecords[0].BillingPartyAddress_Code, Text: aSelectedRecords[0].BillingPartyAddress_Text };
        oGbThis.oDataEntity.lrHead.BillingBranch = { Code: aSelectedRecords[0].Branch_Code, Text: aSelectedRecords[0].Branch_Text };

        if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Inbound') {
          oGbThis.oDataEntity.lrHead.Consignee = { Code: aSelectedRecords[0].LocParty_Code, Text: aSelectedRecords[0].LocParty_Text };
          oGbThis.oDataEntity.lrHead.DeliveryAddress = { Code: aSelectedRecords[0].LocPartyAddress_Code, Text: aSelectedRecords[0].LocPartyAddress_Text };
          oGbThis.oDataEntity.lrHead.ToBranch = { Code: aSelectedRecords[0].LocBranch_Code, Text: aSelectedRecords[0].LocBranch_Text };
          oGbThis.oDataEntity.lrHead.DeliveryArea = { Code: aSelectedRecords[0].LocArea_Code, Text: aSelectedRecords[0].LocArea_Text };

          oGbThis.oDataEntity.lrHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };
        } else if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Outbound') {
          oGbThis.oDataEntity.lrHead.Consignor = { Code: aSelectedRecords[0].LocParty_Code, Text: aSelectedRecords[0].LocParty_Text };
          oGbThis.oDataEntity.lrHead.CollectionAddress = { Code: aSelectedRecords[0].LocPartyAddress_Code, Text: aSelectedRecords[0].LocPartyAddress_Text };
          oGbThis.oDataEntity.lrHead.FromBranch = { Code: aSelectedRecords[0].LocBranch_Code, Text: aSelectedRecords[0].LocBranch_Text };
          oGbThis.oDataEntity.lrHead.CollectionArea = { Code: aSelectedRecords[0].LocArea_Code, Text: aSelectedRecords[0].LocArea_Text };

          oGbThis.oDataEntity.lrHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
        }
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'Consignee,Consignor,ToBranch,FromBranch', 'Consignee,Consignor,ToBranch,FromBranch');
        //oGbThis.onApplistDropchange('MOVEMENT_TYPE');
        sComboTargetId = 'CustLocation';
        break;
      case 'SelectCustomerBusinessUnit':
        oGbThis.oDataEntity.lrHead.BusinessUnit.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.BusinessUnit.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BusinessUnit';
        break;
      case 'selectparty_consignee':
        oGbThis.oDataEntity.lrHead.Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.Consignee.Text = aSelectedRecords[0].Text;
        // To Branch is intentionally NOT derived from the consignee (client requirement):
        // it comes from the CN_default_Val_mob default or a manual pick, not the consignee's
        // branch. Mirrors selectSuggestion('Consignee').
        oGbThis.syncBillingPartyWithPayableBy(aSelectedRecords[0]);

        //oGbThis.oDataEntity.lrHead.ToBranch.Code = aSelectedRecords[0].Branch_code;
        //oGbThis.oDataEntity.lrHead.ToBranch.Text = aSelectedRecords[0].Branch_Text;

        //oGbThis.oDataEntity.lrHead.DeliveryAddress.Code = aSelectedRecords[0].AddressCode;
        //oGbThis.oDataEntity.lrHead.DeliveryAddress.Text = aSelectedRecords[0].AddressText;

        //oGbThis.oDataEntity.lrHead.DeliveryArea.Code = aSelectedRecords[0].AreaCode;
        //oGbThis.oDataEntity.lrHead.DeliveryArea.Text = aSelectedRecords[0].AreaText;
        //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'ToBranch', 'ToBranch');
        sComboTargetId = 'Consignee';
        break;
      case 'selectparty_consignor':    //   b.row_id AddressCode, b.address as AddressText,      b.area_row_id as AreaCode, b.area_name as AreaText,  
        oGbThis.oDataEntity.lrHead.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.Consignor.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.lrHead.FromBranch.Code = aSelectedRecords[0].Branch_code;
        oGbThis.oDataEntity.lrHead.FromBranch.Text = aSelectedRecords[0].Branch_Text;

        oGbThis.oDataEntity.lrHead.CollectionAddress.Code = aSelectedRecords[0].AddressCode;
        oGbThis.oDataEntity.lrHead.CollectionAddress.Text = aSelectedRecords[0].AddressText;

        oGbThis.oDataEntity.lrHead.CollectionArea.Code = aSelectedRecords[0].AreaCode;
        oGbThis.oDataEntity.lrHead.CollectionArea.Text = aSelectedRecords[0].AreaText;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'FromBranch', 'FromBranch');
        oGbThis.syncBillingPartyWithPayableBy(aSelectedRecords[0]);
        sComboTargetId = 'Consignor';
        break;
      case 'SelectVehicleRtoNumberForLhs':
        oGbThis.oDataEntity.lrHead.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.VehicleNo.Text = aSelectedRecords[0].Text;

        //oGbThis.oDataEntity.lrHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        //oGbThis.oDataEntity.lrHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;

        //sShowInDebug = JSON.stringify(oGbThis.oDataEntity.lrHead.VehicleType);

        //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'VehicleType', 'VehicleType');
        // ManageLinkLhsNo.getLhsNoForGdm(aSelectedRecords[0].VehicleStatus_Text);
        sComboTargetId = 'VehicleNo';
        break;
      case 'SelectVehicleTypeForLhs':
        oGbThis.oDataEntity.lrHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.VehicleType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleType';
        break;
      case 'SelectSupplierParts':
        oGbThis.oLRDetailEmptyRecord.Part.Code = aSelectedRecords[0].Code;
        oGbThis.oLRDetailEmptyRecord.Part.Text = aSelectedRecords[0].Text;
        oGbThis.oLRDetailEmptyRecord.PartNo = aSelectedRecords[0].Text;
        oGbThis.oLRDetailEmptyRecord.ItemDescription = aSelectedRecords[0].part_discription;
        sComboTargetId = 'Part';
        break;
      case 'SelectFromBranch':
        oGbThis.oDataEntity.lrHead.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranch':
        oGbThis.oDataEntity.lrHead.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectVendorForLhs':
        oGbThis.oDataEntity.lrHead.Transporter.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.Transporter.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleVendor';
        break;
      case 'SelectFromLocation':
        oGbThis.oDataEntity.lrHead.CollectionArea.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.CollectionArea.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromLoc';
        break;
      case 'SelectToLocation':
        oGbThis.oDataEntity.lrHead.DeliveryArea.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.DeliveryArea.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToLoc';
        break;
      case 'SelectToBranchForVehicleTat':
        oGbThis.oDataEntity.lrHead.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": "" };
    switch (sSearchDataConfigId) {
      case 'selectparty_customer':
        oGbThis.oDataEntity.lrHead.Customer = oEmptyFk;
        oGbThis.oDataEntity.lrHead.BillingParty = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'SelectVehicleTypeForLhs':
        oGbThis.oDataEntity.lrHead.VehicleType = oEmptyFk;
        sFieldName = 'VehicleType';
        break;
      case 'SelectCustomerLocation':
        oGbThis.oDataEntity.lrHead.Location = oEmptyFk;
        oGbThis.oDataEntity.lrHead.BillingParty = oEmptyFk;
        oGbThis.oDataEntity.lrHead.CustomerAddress = oEmptyFk;
        oGbThis.onApplistDropchange('MOVEMENT_TYPE');
        sFieldName = 'CustLocation';
        break;
      case 'SelectCustomerBusinessUnit':
        oGbThis.oDataEntity.lrHead.BusinessUnit = oEmptyFk;
        sFieldName = 'BusinessUnit';
        break;
      case 'selectparty_consignee':
        oGbThis.oDataEntity.lrHead.Consignee = oEmptyFk;
        //oGbThis.oDataEntity.lrHead.ToBranch = oEmptyFk;
        //oGbThis.oDataEntity.lrHead.DeliveryAddress = oEmptyFk;
        //oGbThis.oDataEntity.lrHead.DeliveryArea = oEmptyFk;
        sFieldName = 'Consignee';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.lrHead.Consignor = oEmptyFk;
        oGbThis.oDataEntity.lrHead.FromBranch = oEmptyFk;
        oGbThis.oDataEntity.lrHead.CollectionAddress = oEmptyFk;
        oGbThis.oDataEntity.lrHead.CollectionArea = oEmptyFk;
        sFieldName = 'Consignor';
        break;
      case 'SelectVehicleRtoNumberForLhs':
        oGbThis.oDataEntity.lrHead.VehicleNo = oEmptyFk;
        //oGbThis.oDataEntity.lrHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        //oGbThis.oDataEntity.lrHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;
        //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'VehicleType', 'VehicleType');
        sFieldName = 'VehicleNo';
        break;
      case 'SelectSupplierParts':
        oGbThis.oLRDetailEmptyRecord.Part = oEmptyFk;
        oGbThis.oLRDetailEmptyRecord.PartNo = '';
        oGbThis.oLRDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'Part';
        break;
      case 'SelectFromBranch':
        oGbThis.oDataEntity.lrHead.FromBranch = oEmptyFk;
        sFieldName = 'FromBranch';
        break;
      case 'SelectToBranch':
        oGbThis.oDataEntity.lrHead.ToBranch.Code = oEmptyFk;
        sFieldName = 'ToBranch';
        break;
      case 'SelectVendorForLhs':
        oGbThis.oDataEntity.lrHead.Transporter = oEmptyFk;
        sFieldName = 'VehicleVendor';
        break;
      case 'SelectFromLocation':
        oGbThis.oDataEntity.lrHead.CollectionArea = oEmptyFk;
        sFieldName = 'FromLoc';
        break;
      case 'SelectToLocation':
        oGbThis.oDataEntity.lrHead.DeliveryArea = oEmptyFk;
        sFieldName = 'ToLoc';
        break;
      case 'SelectToBranchForVehicleTat':
        oGbThis.oDataEntity.lrHead.ToBranch = oEmptyFk;
        sFieldName = 'ToBranch';
        break;
      default:
    }


    return oPageFkFieldsKeys;
  }
  processcnEnableDisableDataMatrixCharges(sControlId: string): boolean {
    let lRetValue: boolean = false;

    if (!oGbThis || !oGbThis.oDataEntity || !oGbThis.oDataEntity.lrHead) {
      return false; // or true, depending on default state
    }

    if (!oGbThis.oDataEntity.lrHead.IsLrEntryEditable) {
      if (oGbThis.isAdmin) {
        if (!oGbThis.oDataEntity.lrHead.IsChallanPrepared) {
          lRetValue = false;
        } else {
          lRetValue = true;
        }
      } else {
        lRetValue = true;
      }
    }

    return lRetValue;
  }

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean | null = null, sCurrentGdmType: string = '';
    if (!oGbThis.oDataEntity.lrHead.IsLrEntryEditable) {
      lRetValue = true;
    } else {
      switch (sControlId) {
        case 'ExpectedCollectionDate':
          lRetValue = sGbEntityRowId != '-1'
          break;

        case 'CancelCN':
          if (!oGbThis.oDataEntity.lrHead.LrId) {
            lRetValue = true
          }
          else if (oGbThis.oDataEntity.lrHead.OperationalStatus.Code != '268435473') {
            lRetValue = true
          }
          break;
        default:
      }
    }
    return lRetValue;
  }
  onClickGoToCNEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "App/consignment-entry";
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }


  isSubmitting: boolean = false;
  lSaveForPrint: boolean = false;

  async saveAndPrint(): Promise<void> {
    const lrId = oGbThis.oDataEntity?.lrHead?.LrId;
    if (lrId) {
      oGbThis.showQrLabels();
    } else {
      oGbThis.lSaveForPrint = true;
      await oGbThis.onSubmitLrForm(null);
    }
  }

  async onSubmitLrForm(oEvent: any): Promise<void> {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    if (sGbEntityIndentRowId) {
      if (sGbEntityRowId === '-1' || sGbEntityRowId === undefined) {
        oGbThis.oDataEntity.lrHead.IsFromApp = 1;
      }
    }
    else if (sGbEntityRowId === '-1') {
      oGbThis.oDataEntity.lrHead.IsFromApp = 1;
    }
    oGbThis.syncBillingPartyWithPayableBy();
    oGbThis.ensureFromBranch();
    // Billing Party and Customer are the same party on this screen. Guarantee
    // lr_billingparty2bc_cust is written on every save path: if sync did not set
    // BillingParty (Payable By is not Consignor/Consignee), fall back to Customer.
    // Also heals a legacy CN reopened in edit mode whose BillingParty came back empty.
    oGbThis.reconcileBillingPartyWithCustomer();
    // Manual CN: the typed number is saved as the CN No (lgt_sp_postSaveLrEntity keeps it
    // and refuses a duplicate), so it must be there before the request goes out.
    if (oGbThis.manualCnRequired && !oGbThis.isEditMode) { oGbThis.oDataEntity.lrHead.IsManualCN = true; }
    if (oGbThis.isManualCnSelected && !oGbThis.isEditMode) {
      oGbThis.oDataEntity.lrHead.LrId = String(oGbThis.oDataEntity.lrHead.LrId ?? '').trim();
      if (!oGbThis.oDataEntity.lrHead.LrId) {
        oGbThis.isSubmitting = false;
        oGbThis.lSaveForPrint = false;
        const alertEl = await this.alertController.create({
          header: 'Validation Error', message: 'Please enter the manual CN number.', buttons: ['OK']
        });
        await alertEl.present();
        return;
      }
    }
    // Every item line (cards are editable, e-way lines are filled there): charged >= actual.
    const lowCharged = (oGbThis.oDataEntity.lrDetails || []).filter((d: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d) && oGbThis.isChargedBelowActual(d));
    if (lowCharged.length) {
      oGbThis.isSubmitting = false;
      oGbThis.lSaveForPrint = false;
      const names = lowCharged.map((d: any) => d.PartNo || d.ItemDescription || 'item').join(', ');
      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: `Charged weight cannot be less than the actual weight (${names}).`,
        buttons: ['OK']
      });
      await alertEl.present();
      return;
    }
    const sContext = 'saveEntityGraph';
    console.log('save lr', oGbThis.oDataEntity.lrHead);
    console.log('save detail', oGbThis.oDataEntity.lrDetails);
    console.log('save lr', oGbThis.oDataEntity);
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      // A failed Save & Print must not leave the print request armed: the next
      // plain Save would otherwise print instead of confirming.
      oGbThis.lSaveForPrint = false;

      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: `Please select ${invalidField}.`,
        buttons: ['OK']
      });

      await alertEl.present();
      return;
    }

    const sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph };

    const alertEl = await this.alertController.create({
      header: 'Confirm Save',
      message: 'Are you sure you want to Save Entry?',
      buttons: [
        {
          text: 'Cancel',
          role: 'cancel',
          handler: () => {
            oGbThis.isSubmitting = false;
            oGbThis.lSaveForPrint = false;
          }
        },
        {
          text: 'Yes',
          handler: () => {
            oGbThis.oRestApiService.getPostApiResponse(
              sGbComponentId,
              sContext,
              oDataInPackets,
              true,
              (oApiResponse: any) => {
                if (oApiResponse.Result < 0) {
                  oGbThis.lSaveForPrint = false;
                  console.error(oApiResponse.ErrorMsg);
                  oGbThis.oComboDialogService.openInfoDialog(
                    MsgType.Error,
                    '',
                    oApiResponse.ErrorMsg,
                    ['ok']
                  );
                } else {
                  console.log("datapass", oApiResponse);

                  oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
                  oGbThis.normalizeLoadedDetails();
                  sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];

                  if (oGbThis.lSaveForPrint) {
                    oGbThis.lSaveForPrint = false;
                    oGbThis.showQrLabels();
                  } else {
                    oGbThis.oComboDialogService.openInfoDialog(
                      'Save',
                      'Save Status',
                      oApiResponse.DataOutPackets["StatusMsg"],
                      ['ok']
                    );

                    oGbThis.oDataEntity = {};
                    oGbThis.router.navigateByUrl('/domain/CNList', { replaceUrl: true });
                  }
                  console.log('Data saved successfully:', oApiResponse.DataOutPackets);
                }
                oGbThis.isSubmitting = false;
              }
            );
          }
        }
      ]
    });
    await alertEl.present();
  }

  generateQrForLr() {

    this.qrList = [];

    const lrNo =
      this.oDataEntity.lrHead.LrId;

    const totalBoxes =
      Number(this.oDataEntity.lrHead.TotalQty);

    let runningBoxNo = 1;

    for (const detail of this.oDataEntity.lrDetails) {

      const qty =
        Number(detail.ItemQty || 0);

      for (let i = 0; i < qty; i++) {

        const qrText =
          `${lrNo}-${runningBoxNo}/${totalBoxes}`;

        this.qrList.push({
          lrNo: lrNo,
          boxNo: runningBoxNo,
          totalBoxes: totalBoxes,
          qrText: qrText
        });

        runningBoxNo++;
      }
    }

    console.log(this.qrList);
  }

  saveQrDetails(qrList: any[]) {

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveQrDetails',
      { QrList: qrList },
      true,
      (response: any) => {

        console.log(
          'QR Saved Successfully',
          response
        );
      }
    );
  }

  CancelCN(Operation: string): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sOpr: Operation,
        sDoc: oGbThis.oDataEntity.lrHead.RowId,
        sLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
        sRemark: oGbThis.oDataEntity.lrHead.Cancel_Remark
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_CRUD_OPERATION_CANCEL_DELETE",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };

    console.log('datainpackets:', oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        // A failure used to be console-only, so the sheet just stayed open. The SP
        // reports a refused cancel (CN no longer in Booking) as status 0 + ReturnMSg.
        const oSpRow = oApiResponse?.oDataOutPackets?.Result1?.[0];
        if (oApiResponse.Result != 1 || (oSpRow && String(oSpRow.status) === '0')) {
          console.log('DataOutPackets:', oApiResponse.ErrorMsg);
          oGbThis.oComboDialogService.openInfoDialog(MsgType.Error, '',
            oSpRow?.ReturnMSg || oApiResponse.ErrorMsg || 'Could not cancel the CN.', ['ok']);
        } else {
          const modal = document.getElementById('CancelCN'); // Make sure this matches your modal ID
          if (modal) {
            const modalCloseButton = modal.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
            if (modalCloseButton) {
              modalCloseButton.click();
            }
          }
          // setTimeout(() => {
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', `Consignment ID: ${oGbThis.oDataEntity.lrHead.LrId} Canceled Succesfully`, ['ok'])
            .afterClosed().subscribe(() => {
              //oGbThis.getEntryPageData();
              //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
              oGbThis.router.navigate(['/domain/CNList']);
              // let sRoutePath: string = "/App/consignment-entry";
              // oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
              //   oGbThis.oRouter.navigate(
              //     [sRoutePath], {
              //     queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
              //   }
              //   );
              // });
            });
          /// }, 2000); // 2000 milliseconds = 2 seconds delay
        }
      }
    );
  }
  validateForm(): string | null {
    // Header fields listed in CN_mandatory_flds_mob (the same list that shows the red *).
    const head = oGbThis.oDataEntity?.lrHead;
    for (const field of CN_FIELDS) {
      if (field.scope === 'head' && oGbThis.cnMandatory.has(field.key) && isCnFieldEmpty(field, head?.[field.key])) {
        return field.label; // Return the first missing field name
      }
    }
    // Additional custom validation (e.g., special remarks length)
    // if (oGbThis.oDataEntity?.lrHead?.Remarks && oGbThis.oDataEntity.lrHead.Remarks.length > 500) {
    //   return 'Special Remarks'; // Return the field name if remarks exceed length
    // }

    // Validate date fields (for ExpectedCollectionDate and ReportingDate)
    const dateFields = [
      { value: oGbThis.oDataEntity?.lrHead?.ExpectedCollectionDate, name: 'Expected Collection Date' },
      { value: oGbThis.oDataEntity?.lrHead?.ReportingDate, name: 'Expected Delivery Date' }
    ];

    const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.ExpectedCollectionDate);
    if (sGbEntityRowId === '-1') {
      //const currentDateTime = new Date(); // Get current date and time
      if (selectedDateTime < oGbThis.Currentdatetime) {
        ManageMsgPanel.showScreenMessage(MsgType.Error, 'Expected Collection Date must be (<=) to the current date and time.', 'head');
        //this.expectedDateError = true;
        oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
        const inputElement = document.getElementById('ExpectedCollectionDate') as HTMLInputElement;
        if (inputElement) {
          inputElement.value = '';
        } // Reset invalid value
      } else {
        ManageMsgPanel.showScreenMessage(MsgType.Info, 'Expected Collection Date is valid', 'head');
        //this.expectedDateError = false;
      }
    }

    // At least one item line, unless the client left "ItemDetails" out of CN_mandatory_flds_mob.
    const hasValidRecord = Array.isArray(oGbThis.oDataEntity.lrDetails) &&
      oGbThis.oDataEntity.lrDetails.some((record: any) => record.DataState.DBAction !== 3);

    if (!hasValidRecord && oGbThis.cnMandatory.has(CN_ITEM_DETAILS_KEY)) {
      return 'at least one item'; // the caller shows "Please select at least one item."
    }

    // If all validations pass, return null
    return null;
  }
  ValidationsForDetails(): string | null {
    let consolidatedMessage = '';

    // Item fields listed in CN_mandatory_flds_mob (the same list that shows the red *).
    for (const field of CN_FIELDS) {
      if (field.scope === 'item' && oGbThis.cnMandatory.has(field.key)
        && isCnFieldEmpty(field, oGbThis.oLRDetailEmptyRecord?.[field.key])) {
        consolidatedMessage += `${field.label}, `;
      }
    }
    // Charged weight must be >= actual weight. Compared as numbers: the inputs give strings,
    // and the old string comparison accepted "9" against "10" and rejected "100" against "20".
    if (oGbThis.isChargedBelowActual(oGbThis.oLRDetailEmptyRecord)) {
      consolidatedMessage += 'Charged Weight should be greater than or equal to Actual Weight, ';
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
  }
  async validateCharges(): Promise<boolean> {

    if (!oGbThis.oDataEntity?.lrCharges) {
      return true;
    }

    for (const charge of oGbThis.oDataEntity.lrCharges) {

      const amount = Number(charge.Amount);

      if (!isNaN(amount) && amount < 0) {

        await oGbThis.oComboDialogService.openInfoDialog(
          MsgType.Error,
          'Validation',
          `${charge.ChargeHead?.Text} charge should not be negative.`,
          ['ok']
        );

        return false;
      }
    }

    return true;
  }
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
    //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrDetails);
  }

  get isManualCnSelected(): boolean {
    const value = oGbThis?.oDataEntity?.lrHead?.IsManualCN;
    return value === true || value === 1 || value === '1';
  }

  get entryHeaderStatus(): string {
    return oGbThis?.oDataEntity?.lrHead?.OperationalStatus?.Text || 'CN Initiated';
  }

  get entryHeaderStatusColor(): EntryStatusColorKey {
    return statusColorKey(this.entryHeaderStatus);
  }

  /** Raw CN date (local 'YYYY-MM-DDTHH:mm'); the header card formats it. */
  get entryHeaderDate(): string {
    return oGbThis?.oDataEntity?.lrHead?.CreationDate || '';
  }

  /** CN date is picked on new entries only; a saved CN keeps its date. */
  get canEditCreationDate(): boolean {
    return !this.isEditMode && !!oGbThis?.oDataEntity?.lrHead?.IsLrEntryEditable;
  }

  /** No future dates. End of today rather than this minute, so the bound
      does not change between change-detection passes. */
  get creationDateMax(): string {
    return oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date()).slice(0, 10) + 'T23:59';
  }

  /**
   * CN date with its time, as 'YYYY-MM-DDTHH:mm'. Loading used to cut it to the
   * date part, so the header always read 12:00 AM. A new entry keeps the
   * server's business date but takes the current clock time, because the
   * server sends that date at midnight.
   */
  entryCreationDateTime(value: any, isNew: boolean): string {
    const now = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    const server = value ? oGbThis.oRafaiOrmWrapper.formatInputDateTime(value) : '';
    if (!server) return isNew ? now : '';
    return isNew ? server.slice(0, 10) + now.slice(10) : server;
  }

  onCreationDateChange(value: string): void {
    if (!value) return;
    oGbThis.oDataEntity.lrHead.CreationDate = value;
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
  }

  onManualCnChange(checked: boolean): void {
    oGbThis.oDataEntity.lrHead.IsManualCN = checked;
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
  }

  onManualCnNumberChange(value: string): void {
    oGbThis.oDataEntity.lrHead.LrId = value;
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
  }
  onChangeCharges(olrCharge: any) {
    console.log('charges', olrCharge)
    if (olrCharge.RowId > 0) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(olrCharge);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(olrCharge);
    }
  }
  onWeightChanged(newWeight: number): void {
    oGbThis.oLRDetailEmptyRecord.ItemChargedWeight = newWeight;
  }

  /** Last actual weight seen per item card, so charged weight can follow it (see below). */
  private lastActualWeight = new WeakMap<object, number | null>();

  /** Weights come from number inputs as strings; compare them as numbers. */
  private toWeight(value: any): number | null {
    if (value === null || value === undefined || String(value).trim() === '') { return null; }
    const n = Number(value);
    return Number.isFinite(n) ? n : null;
  }

  /** Charged weight may never be below the actual weight (an empty charged weight counts as 0). */
  isChargedBelowActual(record: any): boolean {
    const actual = this.toWeight(record?.ItemActualWeight);
    if (actual === null || actual <= 0) { return false; }
    return (this.toWeight(record?.ItemChargedWeight) ?? 0) < actual;
  }

  onListWeightChanged(record: any, changed?: 'actual'): void {
    if (!record) { return; }
    if (changed === 'actual') {
      // Charged weight follows the actual weight while it is empty or still equal to the
      // previous actual weight (as the add-item sheet does); a larger charged weight stays.
      const previous = oGbThis.lastActualWeight.has(record) ? oGbThis.lastActualWeight.get(record) : null;
      const charged = oGbThis.toWeight(record.ItemChargedWeight);
      if (charged === null || charged === previous) { record.ItemChargedWeight = record.ItemActualWeight; }
      oGbThis.lastActualWeight.set(record, oGbThis.toWeight(record.ItemActualWeight));
    }
    if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(record)) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(record);
    }
    oGbThis.calculateTotalsAndInvoiceNos();
  }

  /* Dropdowns are <app-lookup-field [options]> now, not <ion-select>, so the
     picked row has to be written onto the {Code,Text} reference before the
     existing change hook runs — that hook carries the business rules. */
  onDropdownPicked(target: any, item: LookupItem, changeKey: string): void {
    if (!target || !item) { return; }
    target.Code = item.Code;
    target.Text = item.Text;
    this.onApplistDropchange(changeKey);
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'MOVEMENT_TYPE':
        // Get the current movement type
        const MOVEMENT_TYPE = oGbThis.oAppDataLists.MOVEMENT_TYPE.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead?.MovementType.Code
        );
        if (MOVEMENT_TYPE) {
          oGbThis.oDataEntity.lrHead.MovementType.Text = MOVEMENT_TYPE.Text;
          console.log('mov type', oGbThis.oDataEntity.lrHead?.MovementType.Code, oGbThis.oDataEntity.lrHead.MovementType.Text);
          // Inbound Logic
          if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Inbound') {
            if (oGbThis.oDataEntity?.lrHead?.BillingParty?.Code != -1) {
              // if (oGbThis.oDataEntity?.lrHead?.Consignee?.Code > 0) {
              //   oGbThis.oDataEntity.lrHead.Consignor.Code = oGbThis.oDataEntity?.lrHead?.Consignee?.Code;
              //   oGbThis.oDataEntity.lrHead.Consignor.Text = oGbThis.oDataEntity?.lrHead?.Consignee?.Text;
              //   oGbThis.oDataEntity.lrHead.CollectionAddress.Code = oGbThis.oDataEntity?.lrHead?.DeliveryAddress?.Code;
              //   oGbThis.oDataEntity.lrHead.CollectionAddress.Text = oGbThis.oDataEntity?.lrHead?.DeliveryAddress?.Text;
              //   oGbThis.oDataEntity.lrHead.FromBranch = oGbThis.oDataEntity?.lrHead?.ToBranch;
              // }
              // if (oGbThis.oDataEntity?.lrHead?.Consignee?.Code < 0) {
              oGbThis.oDataEntity.lrHead.Consignee = { Code: oGbThis.oDataEntity.lrHead.Consignor.Code, Text: oGbThis.oDataEntity.lrHead.Consignor.Text };
              oGbThis.oDataEntity.lrHead.DeliveryAddress = { Code: oGbThis.oDataEntity.lrHead.CollectionAddress.Code, Text: oGbThis.oDataEntity.lrHead.CollectionAddress.Text };
              oGbThis.oDataEntity.lrHead.ToBranch = { Code: oGbThis.oDataEntity.lrHead.FromBranch.Code, Text: oGbThis.oDataEntity.lrHead.FromBranch.Text };
              oGbThis.oDataEntity.lrHead.DeliveryArea = { Code: oGbThis.oDataEntity.lrHead.CollectionArea.Code, Text: oGbThis.oDataEntity.lrHead.CollectionArea.Text };

              oGbThis.oDataEntity.lrHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.lrHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.lrHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.lrHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };

              // }

              // oGbThis.oDataEntity.lrHead.Consignee.Code = oGbThis.oDataEntity?.lrHead?.BillingParty?.Code;
              // oGbThis.oDataEntity.lrHead.Consignee.Text = oGbThis.oDataEntity?.lrHead?.BillingParty?.Text;
              // oGbThis.oDataEntity.lrHead.DeliveryAddress.Code = oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Code;
              // oGbThis.oDataEntity.lrHead.DeliveryAddress.Text = oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Text;
              // oGbThis.oDataEntity.lrHead.ToBranch = oGbThis.oDataEntity?.lrHead?.BillingBranch;
            }
          }
          // Outbound Logic
          else if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Outbound') {
            if (oGbThis.oDataEntity?.lrHead?.BillingParty?.Code != -1) {
              //if (oGbThis.oDataEntity?.lrHead?.Consignor?.Code > 0) {
              //   oGbThis.oDataEntity.lrHead.Consignee.Code = oGbThis.oDataEntity?.lrHead?.Consignor?.Code;
              //   oGbThis.oDataEntity.lrHead.Consignee.Text = oGbThis.oDataEntity?.lrHead?.Consignor?.Text;
              //   oGbThis.oDataEntity.lrHead.DeliveryAddress.Code = oGbThis.oDataEntity?.lrHead?.CollectionAddress?.Code;
              //   oGbThis.oDataEntity.lrHead.DeliveryAddress.Text = oGbThis.oDataEntity?.lrHead?.CollectionAddress?.Text;
              //   oGbThis.oDataEntity.lrHead.ToBranch = oGbThis.oDataEntity?.lrHead?.FromBranch;
              // }
              // if (oGbThis.oDataEntity?.lrHead?.Consignor?.Code < 0) {
              oGbThis.oDataEntity.lrHead.Consignor = { Code: oGbThis.oDataEntity.lrHead.Consignee.Code, Text: oGbThis.oDataEntity.lrHead.Consignee.Text };
              oGbThis.oDataEntity.lrHead.CollectionAddress = { Code: oGbThis.oDataEntity.lrHead.DeliveryAddress.Code, Text: oGbThis.oDataEntity.lrHead.DeliveryAddress.Text };
              oGbThis.oDataEntity.lrHead.FromBranch = { Code: oGbThis.oDataEntity.lrHead.ToBranch.Code, Text: oGbThis.oDataEntity.lrHead.ToBranch.Text };
              oGbThis.oDataEntity.lrHead.CollectionArea = { Code: oGbThis.oDataEntity.lrHead.DeliveryArea.Code, Text: oGbThis.oDataEntity.lrHead.DeliveryArea.Text };


              oGbThis.oDataEntity.lrHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.lrHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.lrHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.lrHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
              // }
              // oGbThis.oDataEntity.lrHead.Consignor.Code = oGbThis.oDataEntity?.lrHead?.BillingParty?.Code;
              // oGbThis.oDataEntity.lrHead.Consignor.Text = oGbThis.oDataEntity?.lrHead?.BillingParty?.Text;
              // oGbThis.oDataEntity.lrHead.CollectionAddress.Code = oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Code;
              // oGbThis.oDataEntity.lrHead.CollectionAddress.Text = oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Text;
              // oGbThis.oDataEntity.lrHead.FromBranch = oGbThis.oDataEntity?.lrHead?.BillingBranch;
            }
          }
          // Supplier to Supplier Logic
          else if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Supplier to Supplier') {
            console.log('test change Supplier to Supplier');
            // Reset Consignor and Consignee to avoid incorrect assignments
            oGbThis.oDataEntity.lrHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
          }
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.lrHead, 'Consignee,Consignor,ToBranch,FromBranch', 'Consignee,Consignor,ToBranch,FromBranch');
        }
        break;
      case 'PACKAGING_TYPES':
        const PACKAGING_TYPES = oGbThis.oAppDataLists.PACKAGING_TYPES.find(
          (option: any) => option.Code === oGbThis.oLRDetailEmptyRecord.PackingType.Code
        );
        if (PACKAGING_TYPES) {
          oGbThis.oLRDetailEmptyRecord.PackingType.Text = PACKAGING_TYPES.Text;
        }
        console.log('package type', oGbThis.oLRDetailEmptyRecord.PackingType.Code, oGbThis.oLRDetailEmptyRecord.PackingType.Text);
        break;
      case 'LR_TYPES':
        const LR_TYPES = oGbThis.oAppDataLists.LR_TYPES.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead.LrType.Code
        );
        if (LR_TYPES) {
          oGbThis.oDataEntity.lrHead.LrType.Text = LR_TYPES.Text;
        }
        console.log('GC type', oGbThis.oDataEntity.lrHead?.LrType.Code, oGbThis.oDataEntity.lrHead.LrType.Text);
        break;
      case 'TARRIF_TYPE':
        const TARRIF_TYPE = oGbThis.oAppDataLists.TARRIF_TYPE.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead?.TarrifType.Code
        );
        if (TARRIF_TYPE) {
          oGbThis.oDataEntity.lrHead.TarrifType.Text = TARRIF_TYPE.Text;
        }
        console.log('tarrif type', oGbThis.oDataEntity.lrHead?.TarrifType.Code, oGbThis.oDataEntity.lrHead.TarrifType.Text);
        break;
      case 'TRANSPORT_MODE':
        const TRANSPORT_MODE = oGbThis.oAppDataLists.TRANSPORT_MODE.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead?.TransportMode.Code
        );
        if (TRANSPORT_MODE) {
          oGbThis.oDataEntity.lrHead.TransportMode.Text = TRANSPORT_MODE.Text;
        }
        console.log('transporter mode ', oGbThis.oDataEntity.lrHead?.TransportMode.Code, oGbThis.oDataEntity.lrHead.TransportMode.Text);
        break;
      case 'LR_PAYMENT_TYPES':
        const LR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead?.PaymentType.Code
        );
        if (LR_PAYMENT_TYPES) {
          oGbThis.oDataEntity.lrHead.PaymentType.Text = LR_PAYMENT_TYPES.Text;
        }
        console.log('billing type ', oGbThis.oDataEntity.lrHead?.PaymentType.Code, oGbThis.oDataEntity.lrHead.PaymentType.Text);
        break;
      case 'VEHICLE_TYPES':
        const VEHICLE_TYPES = oGbThis.oAppDataLists.VEHICLE_TYPES.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead?.VehicleType.Code
        );
        if (VEHICLE_TYPES) {
          oGbThis.oDataEntity.lrHead.VehicleType.Text = VEHICLE_TYPES.Text;
        }
        console.log('vehicle Type ', oGbThis.oDataEntity.lrHead?.VehicleType.Code, oGbThis.oDataEntity.lrHead.VehicleType.Text);
        break;
      case 'GC_PAYABLE_BY':
        const GC_PAYABLE_BY = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead.PayableBy.Code
        );
        if (GC_PAYABLE_BY) {
          oGbThis.oDataEntity.lrHead.PayableBy.Text = GC_PAYABLE_BY.Text;
        }
        oGbThis.syncBillingPartyWithPayableBy();
        console.log('Payable By ', oGbThis.oDataEntity.lrHead.PayableBy.Code, oGbThis.oDataEntity.lrHead.PayableBy.Text);
        break;
      case 'DELIVERY_TYPE':
        const DELIVERY_TYPE = oGbThis.oAppDataLists.DELIVERY_TYPE.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead.DeliveryType.Code
        );
        if (DELIVERY_TYPE) {
          oGbThis.oDataEntity.lrHead.DeliveryType.Text = DELIVERY_TYPE.Text;
        }
        console.log('Delivery Type', oGbThis.oDataEntity.lrHead.DeliveryType.Code, oGbThis.oDataEntity.lrHead.DeliveryType.Text);
        break;
      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead.ModeOfPayment.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.lrHead.ModeOfPayment.Text = BILL_RECEIPT_TYPES.Text;
        }
        console.log('Bill Receipt Types', oGbThis.oDataEntity.lrHead.ModeOfPayment.Code, oGbThis.oDataEntity.lrHead.ModeOfPayment.Text);
        break;
      case 'COLLECTION_TYPE':
        const COLLECTION_TYPE = oGbThis.oAppDataLists.COLLECTION_TYPE.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead.CollectionType.Code,
        );
        if (COLLECTION_TYPE) {
          oGbThis.oDataEntity.lrHead.CollectionType.Text = COLLECTION_TYPE.Text;
        }
        console.log('collection type ', oGbThis.oDataEntity.lrHead?.CollectionType.Code, oGbThis.oDataEntity.lrHead.CollectionType.Text,);
        break;
      case 'CCType':
        const CCType = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
          (option: any) => option.Code === oGbThis.oDataEntity.lrHead?.CCType.Code,
        );
        if (CCType) {
          oGbThis.oDataEntity.lrHead.CCType.Text = CCType.Text;
        }
        console.log('CC type ', oGbThis.oDataEntity.lrHead?.CCType.Code, oGbThis.oDataEntity.lrHead.CCType.Text,);
        break;
      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option: any) => option.Code === oGbThis.oLRDetailEmptyRecord.GeneralUnits.Code,
        );
        if (GEN_UNITS) {
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text = GEN_UNITS.Text;
        }
        console.log('General Units ', oGbThis.oLRDetailEmptyRecord.GeneralUnits.Code, oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text,);
        break;
      default:
    }
  }
  ondatechangeValidation(df: string) {
    switch (df) {
      case 'ExpectedCollectionDate':
        const inputElement = document.getElementById('ExpectedCollectionDate') as HTMLInputElement;

        // Check if input is cleared
        if (!inputElement || !inputElement.value) {
          oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
          return; // Exit function if cleared
        }

        // Format the selected date
        const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.ExpectedCollectionDate);

        if (sGbEntityRowId === '-1') {
          if (selectedDateTime < oGbThis.Currentdatetime) {
            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              'Expected Collection Date must be (<=) to the current date and time.',
              'head'
            );
            // Reset invalid value
            oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
            if (inputElement) {
              inputElement.value = '';
            }
          } else {
            (inputElement as HTMLInputElement).blur();
            ManageMsgPanel.showScreenMessage(MsgType.Info, 'Expected Collection Date is valid', 'head');
          }
        }
        break;

      default:
        break;
    }
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  formatInputDateTime(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatInputDateTime(dDate)
  }
  formatDateOnly(date: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDateOnly(date)

  }
  submitForm() {
    console.log('Form submitted:', this.formData);
    // You can save the data here
  }
  onCancel() {
    if (sGbEntityRowId && sGbEntityRowId.length > 0) {
      this.isEnabled = false; // Enable if condition is met
    } else {
      this.isEnabled = true;
    }
    oGbThis.isModalVisible = false;
  }
  openModal() {
    oGbThis.isModalVisible = true;
    // oGbThis.isActivityEdit = false;
    // oGbThis.isEnabled = false;
    // A fresh sheet starts on an empty field, so the counter and the
    // already-fetched guard both reset with it.
    oGbThis.ewayBillTypedLength = 0;
    oGbThis.sLastFetchedEwayDetail = '';
    oGbThis.oLRDetailEmptyRecord = oGbThis.applyItemDefaults(JSON.parse(oGbThis.sLRDetailEmptyRecord));
  }
  closeModal() {
    oGbThis.isModalVisible = false;
  }
  isTransportModalVisible: boolean = false;

  openTransportModal(): void {
    oGbThis.isTransportModalVisible = true;
  }

  closeTransportModal(): void {
    oGbThis.isTransportModalVisible = false;
  }
  cancelopenModal() {
    oGbThis.isCancelModalVisible = true;

  }
  closeCancelModal() {
    this.isCancelModalVisible = false;
  }
  goBack() {
    this.router.navigate(['/domain/cnviewlist']); // navigate back to view list
  }
  /* ------------------------------------------------------------------ *
   * E-Way Bill auto-fill
   *
   * An eway bill number is 12 digits, so the fetch fires as soon as the
   * field holds 12, in the header and in the item sheet alike. The number
   * that was last fetched is remembered per field so re-focusing, a stray
   * ionInput or a paste of the same value does not hit the portal twice.
   * ------------------------------------------------------------------ */
  readonly nEwayBillNoLength: number = 12;
  isEwayBillLoading: boolean = false;
  /** Drives the n/12 counter under the field. */
  ewayBillTypedLength: number = 0;

  /** Any sheet open? Drives the shared backdrop. */
  get isAnyPopupOpen(): boolean {
    return !!(oGbThis?.isModalVisible || oGbThis?.isChargesModalVisible
      || oGbThis?.isCancelModalVisible || oGbThis?.isStickerModalVisible
      || oGbThis?.isTransportModalVisible);
  }

  /** Tapping the backdrop closes whichever sheet is showing. */
  dismissTopPopup(): void {
    if (oGbThis.isStickerModalVisible) { oGbThis.closeStickerModal(); return; }
    if (oGbThis.isChargesModalVisible) { oGbThis.closeChargesModal(); return; }
    if (oGbThis.isCancelModalVisible) { oGbThis.closeCancelModal(); return; }
    if (oGbThis.isTransportModalVisible) { oGbThis.closeTransportModal(); return; }
    if (oGbThis.isModalVisible) { oGbThis.closeModal(); }
  }

  /** How many charge lines actually carry an amount, for the LR charges card. */
  get chargeCount(): number {
    const aCharges = oGbThis?.oDataEntity?.lrCharges;
    if (!aCharges || !aCharges.length) { return 0; }
    return aCharges.filter((oCharge: any) => Number(oCharge?.Amount) > 0).length;
  }
  private sLastFetchedEwayHead: string = '';
  private sLastFetchedEwayDetail: string = '';

  /* The first bill on a CN fixes the parties and route. Every later bill only
     contributes items, and must belong to the same parties - a CN cannot carry
     two consignors. sHeaderEwayBillNo is the bill that set the header, kept for
     the message shown when a later one does not match. */
  isEwayHeaderLocked: boolean = false;
  sHeaderEwayBillNo: string = '';

  /* AI Scan-to-Create CN: set when this new CN was opened from the dashboard
     scanner. aiWarnings / aiLowLabels drive the review banner at the top of the
     form. See applyAiPrefill(). */
  aiPrefillPending: boolean = false;
  aiPrefillActive: boolean = false;
  aiWarnings: string[] = [];
  aiLowLabels: string[] = [];
  /* Parties the scan read but could not add on its own (no / invalid GSTIN); the
     banner offers "Create party" for each. See onCreateAiParty(). */
  aiPendingParties: AiPendingParty[] = [];
  isScanning: boolean = false;

  onEwayBillInput(sValue: any, sTarget: 'head' | 'detail'): void {
    const sEwayBillNo = String(sValue ?? '').trim();
    oGbThis.ewayBillTypedLength = sEwayBillNo.length;

    // Clearing the field re-arms the fetch for that number.
    if (sEwayBillNo.length < oGbThis.nEwayBillNoLength) {
      if (sTarget === 'head') { oGbThis.sLastFetchedEwayHead = ''; }
      else { oGbThis.sLastFetchedEwayDetail = ''; }
      return;
    }
    if (sEwayBillNo.length > oGbThis.nEwayBillNoLength) { return; }

    const sLastFetched = sTarget === 'head' ? oGbThis.sLastFetchedEwayHead : oGbThis.sLastFetchedEwayDetail;
    if (sLastFetched === sEwayBillNo || oGbThis.isEwayBillLoading) { return; }

    if (sTarget === 'head') { oGbThis.sLastFetchedEwayHead = sEwayBillNo; }
    else { oGbThis.sLastFetchedEwayDetail = sEwayBillNo; }

    oGbThis.fetchEwayBill(sEwayBillNo, sTarget);
  }

  /**
   * Scans a barcode or QR carrying an e-way bill number and fetches it straight
   * away, so a bill can be added without opening the Item details sheet.
   *
   * Couriers print the number in several shapes - bare, prefixed, or embedded in
   * a longer payload - so the first run of 12 digits is taken rather than trusting
   * the whole payload.
   */
  readonly ewayBillScanFormats = SCAN_FORMATS.ewayBill;

  /**
   * The shared scanner (appScan on the e-way bill scan button) hands over the
   * value it read; module download, permission, cancel and errors are handled
   * there. The bill number is fetched straight away.
   */
  async onEwayBillScanned(sRaw: string): Promise<void> {
    const sEwayBillNo = oGbThis.extractEwayBillNo(sRaw);

    if (!sEwayBillNo) {
      await oGbThis.showPrinterAlert('E-Way Bill',
        'That code does not contain a 12-digit e-way bill number' + (sRaw ? ' (read: ' + sRaw + ').' : '.'));
      return;
    }

    oGbThis.ngZone.run(() => {
      oGbThis.oDataEntity.lrHead.EwayBillNumber = sEwayBillNo;
      oGbThis.ewayBillTypedLength = sEwayBillNo.length;
      // Scanning the same bill twice should re-fetch rather than be swallowed
      // by the typed-input guard.
      oGbThis.sLastFetchedEwayHead = sEwayBillNo;
      oGbThis.fetchEwayBill(sEwayBillNo, 'head');
    });
  }

  /** "Enter manually" on the scanner sheet: put the cursor in the e-way bill field. */
  focusEwayBillInput(): void {
    void (document.getElementById('EwayBillNo') as HTMLIonInputElement | null)?.setFocus();
  }

  /** First 12-digit run in a scanned payload. */
  private extractEwayBillNo(sRaw: string): string {
    const aMatch = String(sRaw || '').match(/\d{12}/);
    return aMatch ? aMatch[0] : '';
  }

  /**
   * An e-way bill may sit on only one CN. Before calling the provider, ask the DB whether this
   * number is already recorded against another CN (lgt_sp_lr_ewaybill_check, excluding the CN being
   * edited); if so, tell the operator and stop. The hard guarantee is still the save-time guard in
   * lgt_sp_lr_ewaybill_sync. If the check call itself fails, the provider fetch still runs (the save
   * will reject a true duplicate anyway).
   */
  fetchEwayBill(sEwayBillNo: string, sTarget: 'head' | 'detail'): void {
    oGbThis.isEwayBillLoading = true;
    const oCheckParms = {
      sEwayBillNo: sEwayBillNo,
      nExcludeLrHead: (sGbEntityRowId && sGbEntityRowId !== '-1') ? sGbEntityRowId : -1,
    };
    const oCheckPackets = {
      ProcedureName: 'lgt_sp_lr_ewaybill_check',
      Parms: JSON.stringify(oCheckParms),
      SendSessionData: 'False',
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', oCheckPackets, false,
      function (oCheckResponse: any) {
        const oRow = oCheckResponse?.oDataOutPackets?.Result1?.[0];
        if (oRow && String(oRow.status) === '1') {
          oGbThis.isEwayBillLoading = false;
          oGbThis.reportEwayBillProblem(sEwayBillNo, sTarget,
            oRow.ReturnMSg || ('E-Way Bill ' + sEwayBillNo + ' is already used in another CN.'));
          return;
        }
        oGbThis.fetchEwayBillFromProvider(sEwayBillNo, sTarget);
      });
  }

  private fetchEwayBillFromProvider(sEwayBillNo: string, sTarget: 'head' | 'detail'): void {
    const sContext = 'Get_EwayBillData';
    // No StateRowId: the API derives the provider GSTIN from the login branch.
    // The id this page holds comes from lgt_sp_getBranchStateRowId, which returns
    // TBL_STATEWISEUSERDATA.id, not the STATEROW_ID the eway service looks up.
    const oDataInPackets: any = {
      EwayBillNo: sEwayBillNo,
      Target: sTarget,
      Gstin: '',
    };

    oGbThis.isEwayBillLoading = true;

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId, sContext, oDataInPackets, true,
      function (oApiResponse: any) {
        oGbThis.isEwayBillLoading = false;
        try {
          const oPackets = oApiResponse?.DataOutPackets || {};
          const oHead = oPackets['EwayBillHead'] ? JSON.parse(oPackets['EwayBillHead']) : null;
          const aItems = oPackets['EwayBillItems'] ? JSON.parse(oPackets['EwayBillItems']) : [];

          if (!oHead) {
            oGbThis.reportEwayBillProblem(sEwayBillNo, sTarget, oPackets['StatusMsg'] || oApiResponse?.ErrorMsg);
            return;
          }

          /* Re-opening an existing CN must not make the next bill look like the
             first bill. A saved detail carrying an e-waybill proves the header
             was already established, so it is locked before mismatch checks. */
          if (!oGbThis.isEwayHeaderLocked) {
            const oExistingBill = (oGbThis.oDataEntity?.lrDetails || []).find(
              (oDetail: any) => oDetail?.EwayBillNumber &&
                !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oDetail));
            if (oExistingBill) {
              oGbThis.isEwayHeaderLocked = true;
              oGbThis.sHeaderEwayBillNo = oExistingBill.EwayBillNumber;
            }
          }

          /* Once the header is set by the first bill it stays put. A later bill
             is only allowed to add items, and only if it belongs to the same
             parties - otherwise its items would be filed under a consignor that
             never shipped them. */
          if (oGbThis.isEwayHeaderLocked) {
            const sMismatch = oGbThis.describeEwayPartyMismatch(oHead);
            if (sMismatch) {
              oGbThis.reportEwayBillProblem(sEwayBillNo, sTarget, sMismatch);
              return;
            }
          } else {
            oGbThis.applyEwayBillHead(oHead);
            oGbThis.isEwayHeaderLocked = true;
            oGbThis.sHeaderEwayBillNo = oHead.EwayBillNo || sEwayBillNo;
          }

          if (sTarget === 'detail') {
            oGbThis.applyEwayBillToDetailRecord(oHead, aItems);
          } else {
            oGbThis.appendEwayBillItems(oHead, aItems);
            // Entered from the header field: the number belongs to the items it
            // just added, so the box is cleared ready for the next bill.
            oGbThis.oDataEntity.lrHead.EwayBillNumber = '';
            oGbThis.ewayBillTypedLength = 0;
            oGbThis.sLastFetchedEwayHead = '';
          }

          oGbThis.ngZone.run(() => oGbThis.cdr.detectChanges());
        } catch (oError: any) {
          oGbThis.isEwayBillLoading = false;
          oGbThis.reportEwayBillProblem(sEwayBillNo, sTarget, oError?.message);
        }
      },
    );
  }

  /**
   * Checks a later bill against the parties the header already holds.
   *
   * Compares on GST number rather than party code: the portal's GSTIN is the
   * stable identity, whereas the resolved code depends on what the party master
   * matched. An unregistered party comes back with a blank GSTIN (the SP strips
   * 'URP'), and two blanks are not evidence of the same party, so the name is
   * compared in that case.
   *
   * Returns null when the bill may be added, or the reason it may not.
   */
  private describeEwayPartyMismatch(oHead: any): string | null {
    const oLrHead = oGbThis.oDataEntity?.lrHead;
    if (!oLrHead) { return null; }

    const normalise = (value: any): string => String(value || '').trim().toUpperCase();
    const sBillingGst = normalise(oLrHead.BillingPartyGSTNo);
    const sBillingCode = String(oLrHead.BillingParty?.Code || '');
    const sBillingName = normalise(oLrHead.BillingParty?.Text);
    const lBillingIsConsignor = sBillingCode === String(oLrHead.Consignor?.Code || '') ||
      (!!sBillingName && sBillingName === normalise(oLrHead.Consignor?.Text));
    const lBillingIsConsignee = sBillingCode === String(oLrHead.Consignee?.Code || '') ||
      (!!sBillingName && sBillingName === normalise(oLrHead.Consignee?.Text));
    const aIncomingBillingGsts = lBillingIsConsignor ? [normalise(oHead.ConsignorGstNo)]
      : lBillingIsConsignee ? [normalise(oHead.ConsigneeGstNo)]
      : [normalise(oHead.ConsignorGstNo), normalise(oHead.ConsigneeGstNo)];

    if (sBillingGst && !aIncomingBillingGsts.includes(sBillingGst)) {
      return 'Billing party GST does not match the first e-way bill ('
        + (oGbThis.sHeaderEwayBillNo || '')
        + '). The CN header and item details were not changed.';
    }

    const sameParty = (sExistingGst: string, sExistingName: string,
                       sNewGst: string, sNewName: string): boolean => {
      const sOldGst = String(sExistingGst || '').trim().toUpperCase();
      const sNewGstin = String(sNewGst || '').trim().toUpperCase();
      if (sOldGst && sNewGstin) { return sOldGst === sNewGstin; }
      return String(sExistingName || '').trim().toUpperCase()
           === String(sNewName || '').trim().toUpperCase();
    };

    if (!sameParty(oLrHead.ConsignorGstNo, oLrHead.ConsignorName, oHead.ConsignorGstNo, oHead.ConsignorText)) {
      return 'This e-way bill is for a different consignor ('
        + (oHead.ConsignorText || oHead.ConsignorGstNo || 'unknown')
        + '). CN ' + (oGbThis.sHeaderEwayBillNo || '') + ' was booked for '
        + (oLrHead.ConsignorName || oLrHead.ConsignorGstNo || 'another party')
        + '. Book it on a separate CN.';
    }

    if (!sameParty(oLrHead.ConsigneeGstNo, oLrHead.ConsigneeName, oHead.ConsigneeGstNo, oHead.ConsigneeText)) {
      return 'This e-way bill is for a different consignee ('
        + (oHead.ConsigneeText || oHead.ConsigneeGstNo || 'unknown')
        + '). CN ' + (oGbThis.sHeaderEwayBillNo || '') + ' was booked for '
        + (oLrHead.ConsigneeName || oLrHead.ConsigneeGstNo || 'another party')
        + '. Book it on a separate CN.';
    }

    return null;
  }

  /** Consignor, consignee and the route they imply, plus the GST numbers the
   *  save-time duplicate check reads. Anything the operator already picked is
   *  left alone; the portal only fills blanks. */
  private applyEwayBillHead(oHead: any): void {
    const oLrHead = oGbThis.oDataEntity?.lrHead;
    if (!oLrHead) { return; }

    oGbThis.assignReference(oLrHead, 'Consignor', oHead.ConsignorCode, oHead.ConsignorText);
    oGbThis.assignReference(oLrHead, 'CollectionArea', oHead.CollectionAreaCode, oHead.CollectionAreaText);
    oGbThis.assignReference(oLrHead, 'Consignee', oHead.ConsigneeCode, oHead.ConsigneeText);
    oGbThis.assignReference(oLrHead, 'DeliveryArea', oHead.DeliveryAreaCode, oHead.DeliveryAreaText);

    if (oHead.ConsignorText) { oLrHead.ConsignorName = oHead.ConsignorText; }
    if (oHead.ConsigneeText) { oLrHead.ConsigneeName = oHead.ConsigneeText; }
    if (oHead.ConsignorGstNo) { oLrHead.ConsignorGstNo = oHead.ConsignorGstNo; }
    if (oHead.ConsigneeGstNo) { oLrHead.ConsigneeGstNo = oHead.ConsigneeGstNo; }

    const aCreated: string[] = [];
    if (oHead.ConsignorIsNew) { aCreated.push('Consignor ' + (oHead.ConsignorText || '')); }
    if (oHead.ConsigneeIsNew) { aCreated.push('Consignee ' + (oHead.ConsigneeText || '')); }
    if (aCreated.length) {
      void oGbThis.showPrinterAlert('New party created', aCreated.join(' and ') + ' was not in the party master and has been added.');
    }
  }

  /** Fills the open item sheet from the first line of the eway bill. */
  private applyEwayBillToDetailRecord(oHead: any, aItems: any[]): void {
    const oRecord = oGbThis.oLRDetailEmptyRecord;
    if (!oRecord) { return; }

    const oItem = aItems && aItems.length ? aItems[0] : null;

    oRecord.EwayBillNumber = oHead.EwayBillNo || oRecord.EwayBillNumber;
    oRecord.EwayBillDate = oHead.EwayBillDate || oRecord.EwayBillDate;
    oRecord.EwayBillValidupto = oHead.EwayBillValidupto || oRecord.EwayBillValidupto;

    if (!oItem) { return; }

    oRecord.PartNo = oItem.PartNo || oItem.ProductName || oItem.ItemTypeText || oRecord.PartNo;
    oGbThis.applyItemDefaults(oRecord);

    if (oItem.ItemDescription) { oRecord.ItemDescription = oItem.ItemDescription; }
    if (oItem.ItemQty) { oRecord.ItemQty = oItem.ItemQty; }
    if (oItem.InvoiceNo) { oRecord.InvoiceNo = oItem.InvoiceNo; }
    if (oItem.InvoiceAmount) { oRecord.InvoiceAmount = oItem.InvoiceAmount; }

    // More than one line on the bill: the rest go straight into the list so
    // nothing from the bill is silently dropped.
    if (aItems.length > 1) {
      oGbThis.appendEwayBillItems(oHead, aItems.slice(1));
    }
  }

  /** Appends every line of the bill to the item list, skipping ones already there. */
  private appendEwayBillItems(oHead: any, aItems: any[]): void {
    if (!aItems || !aItems.length) { return; }
    oGbThis.oDataEntity.lrDetails = oGbThis.oDataEntity.lrDetails || [];

    aItems.forEach((oItem: any) => {
      const lAlreadyAdded = oGbThis.oDataEntity.lrDetails.some((oExisting: any) =>
        oExisting?.EwayBillNumber === oHead.EwayBillNo &&
        String(oExisting?.PartNo || oExisting?.ItemDescription || '') ===
          String(oItem.PartNo || oItem.ProductName || oItem.ItemDescription || ''));
      if (lAlreadyAdded) { return; }

      const oRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord || '{}');
      oRecord.RowId = oGbThis.oDataEntity.lrDetails.length + 1;
      oRecord.EwayBillNumber = oHead.EwayBillNo;
      oRecord.EwayBillDate = oHead.EwayBillDate;
      oRecord.EwayBillValidupto = oHead.EwayBillValidupto;
      oRecord.PartNo = oItem.PartNo || oItem.ProductName || oItem.ItemTypeText || '';
      oRecord.ItemDescription = oItem.ItemDescription;
      oRecord.ItemQty = oItem.ItemQty;
      oRecord.InvoiceNo = oItem.InvoiceNo;
      oRecord.InvoiceAmount = oItem.InvoiceAmount;
      oGbThis.applyItemDefaults(oRecord);

      oGbThis.oDataEntity.lrDetails.push(oRecord);
    });

    oGbThis.calculateTotalsAndInvoiceNos();
  }

  /**
   * Only a resolved reference is written.
   *
   * An item type the portal named but ITEM_LIST does not carry comes back with a
   * null Code. Showing its text anyway made the field look filled while it still
   * had no Code, so Save failed with "Please select (Items Type)" on a field the
   * operator could see was populated. The portal's wording still reaches them
   * through Item Description; the reference itself stays empty until they pick a
   * real one.
   */
  private assignReference(oTarget: any, sField: string, oCode: any, sText: any): void {
    if (!oTarget) { return; }
    if (oCode === null || oCode === undefined || oCode === '' || String(oCode) === '-1') {
      return;
    }
    oTarget[sField] = { Code: String(oCode), Text: sText || '' };
  }

  private reportEwayBillProblem(sEwayBillNo: string, sTarget: 'head' | 'detail', sMessage?: string): void {
    // Re-arm so a retry on the same number is allowed.
    if (sTarget === 'head') { oGbThis.sLastFetchedEwayHead = ''; }
    else { oGbThis.sLastFetchedEwayDetail = ''; }
    void oGbThis.showPrinterAlert('E-Way Bill', sMessage || ('Could not read E-Way Bill ' + sEwayBillNo + '.'));
  }

  // ---- AI Scan-to-Create CN: pre-fill from a scanned document ------------

  /** A new CN opened from the dashboard AI scanner carries aiPrefill=1 and an
   *  extracted CN waiting in CnScanService. Overlay it once the blank entity and
   *  the client defaults are in place. */
  private applyAiPrefillIfPending(): void {
    if (!oGbThis.aiPrefillPending) { return; }
    oGbThis.aiPrefillPending = false;
    const oResult = oGbThis.cnScanService.consumePending();
    if (oResult) { void oGbThis.applyAiPrefill(oResult); }
  }

  /**
   * Overlays an AI-extracted CN onto the new entity. This is a DATA OVERLAY only:
   * it writes the same head references, party names/GSTINs and item lines the
   * manual E-Way Bill auto-fill writes (applyEwayBillHead / appendEwayBillItems),
   * and deliberately does not touch the EWB input field, the portal-fetch state,
   * IsManualCN or CN numbering - so both manual EWB flows behave exactly as before.
   * The operator reviews every field and saves through the normal saveEntityGraph.
   */
  private async applyAiPrefill(oResult: CnScanResult): Promise<void> {
    const oLrHead = oGbThis.oDataEntity?.lrHead;
    if (!oLrHead) { return; }

    oGbThis.aiPrefillActive = true;
    oGbThis.aiLowLabels = [];
    oGbThis.aiPendingParties = [];
    oGbThis.aiWarnings = Array.isArray(oResult.warnings) ? [...oResult.warnings] : [];

    const oHead = oResult.head || {};
    oGbThis.cnScanService.setStage('mapping');

    // Party names + GSTINs the save-time duplicate check reads.
    oGbThis.applyAiParty(oLrHead, oResult.parties?.consignor, 'Consignor', 'ConsignorName', 'ConsignorGstNo');
    oGbThis.applyAiParty(oLrHead, oResult.parties?.consignee, 'Consignee', 'ConsigneeName', 'ConsigneeGstNo');

    // Vehicle No needs a master pick and the document date needs a date control,
    // so they are surfaced as notes rather than forced into their fields.
    const sVehicle = String(oHead['VehicleNo']?.value || '').trim();
    if (sVehicle && !oGbThis.isResolvedRef(oLrHead.VehicleNo)) {
      oGbThis.aiWarnings.push('Vehicle read from the document: ' + sVehicle + ' - select it in Vehicle No.');
    }
    const sLrDate = String(oHead['LrDate']?.value || '').trim();
    if (sLrDate) { oGbThis.aiWarnings.push('Document date read: ' + sLrDate + ' - set the CN date if needed.'); }

    // Item lines - same build as appendEwayBillItems (new records from the server template).
    const aItems = Array.isArray(oResult.items) ? oResult.items : [];
    const sEwbNo = oResult.ewbUsed ? String(oHead['EwayBillNumber']?.value || '').trim() : '';
    if (aItems.length) {
      oGbThis.oDataEntity.lrDetails = oGbThis.oDataEntity.lrDetails || [];
      aItems.forEach((oRow: Record<string, CnScanField>, nIndex: number) => {
        const oRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord || '{}');
        oRecord.RowId = oGbThis.oDataEntity.lrDetails.length + 1;
        oGbThis.setAiItemField(oRecord, 'PartNo', oRow['PartNo'], nIndex);
        oGbThis.setAiItemField(oRecord, 'ItemDescription', oRow['ItemDescription'], nIndex);
        oGbThis.setAiItemField(oRecord, 'ItemQty', oRow['ItemQty'], nIndex);
        oGbThis.setAiItemField(oRecord, 'InvoiceNo', oRow['InvoiceNo'], nIndex);
        oGbThis.setAiItemField(oRecord, 'InvoiceAmount', oRow['InvoiceAmount'], nIndex);
        oGbThis.setAiItemField(oRecord, 'ItemActualWeight', oRow['ItemActualWeight'], nIndex);
        oGbThis.setAiItemField(oRecord, 'ItemChargedWeight', oRow['ItemChargedWeight'], nIndex);
        if (sEwbNo) { oRecord.EwayBillNumber = sEwbNo; }
        oGbThis.applyItemDefaults(oRecord);
        oGbThis.oDataEntity.lrDetails.push(oRecord);
      });
      oGbThis.calculateTotalsAndInvoiceNos();
    }

    // When the EWB API was the source of truth the header parties are established;
    // lock it so a later bill is validated against them (as the manual flow does).
    if (sEwbNo) {
      oGbThis.isEwayHeaderLocked = true;
      oGbThis.sHeaderEwayBillNo = sEwbNo;
    }

    // Route each resolved party through the SAME handler a manual pick uses (selectSuggestion),
    // so its dependent fields - address, area, from/to branch, billing party - cascade exactly as
    // if the operator had selected it. The party's full lookup row is fetched first (the party SPs
    // match on GSTIN) because those dependents live in extra columns the backend resolver omits.
    // Awaited one after another so each parent's cascade settles before the next.
    oGbThis.cnScanService.setStage('dependents');
    // Billing Type and Payable By printed on the GC go in first: picking the parties then
    // derives the billing party / branch from the payable-by side (syncBillingPartyWithPayableBy).
    oGbThis.applyAiListRef(oLrHead, 'PaymentType', 'LR_PAYMENT_TYPES', oHead['PaymentType']);
    oGbThis.applyAiListRef(oLrHead, 'PayableBy', 'GC_PAYABLE_BY', oHead['PayableBy']);
    await oGbThis.applyAiResolvedParty(oGbThis.searchConsignor, 'Consignor', oResult.parties?.consignor, oHead['Consignor']);
    await oGbThis.applyAiResolvedParty(oGbThis.searchConsignee, 'Consignee', oResult.parties?.consignee, oHead['Consignee']);
    // From / To Location: the party's own address area wins; the place printed on the
    // document fills it when the party has none (or was just created from this scan).
    oGbThis.applyAiArea(oLrHead, 'CollectionArea', oHead['CollectionArea'], oHead['Consignor']);
    oGbThis.applyAiArea(oLrHead, 'DeliveryArea', oHead['DeliveryArea'], oHead['Consignee']);
    oGbThis.syncBillingPartyWithPayableBy();

    oGbThis.cnScanService.setStage('completing');
    oGbThis.ngZone.run(() => oGbThis.cdr.detectChanges());
    setTimeout(() => oGbThis.cnScanService.clearStage(), 650);
  }

  /**
   * Fills a resolved party reference the way a manual pick does: fetch its full lookup
   * row via the field's own search, then hand that row to selectSuggestion so every
   * dependent field (address, area, from/to branch, billing party) cascades. Generic -
   * the same code serves any party field. Falls back to a bare {Code,Text} assignment if
   * the lookup can't be fetched, so the party still shows.
   */
  private async applyAiResolvedParty(
    oSearch: (sTerm: string) => Promise<any[]>, sFieldType: string,
    oParty?: CnScanParty, oRefField?: CnScanField): Promise<void> {
    const sCode = String(oRefField?.code ?? oParty?.code ?? '').trim();
    if (!oGbThis.isResolvedCode(sCode)) { return; }
    const sGst = String(oParty?.gstNo ?? '').trim();
    const sText = String(oRefField?.text ?? oRefField?.value ?? oParty?.text ?? '');
    try {
      const aRows = (await oSearch(sGst || sText)) || [];
      const oRow = aRows.find((r: any) => String(r.Code) === sCode) ?? aRows[0];
      if (oRow) {
        oGbThis.selectSuggestion(oRow, sFieldType);
        if (oRefField?.lowConfidence) { oGbThis.aiLowLabels.push(cnField(sFieldType)?.label || sFieldType); }
        return;
      }
    } catch {
      // Lookup unavailable - fall through to a direct assignment so the field is not left blank.
    }
    oGbThis.oDataEntity.lrHead[sFieldType] = { Code: sCode, Text: sText };
  }

  private applyAiParty(oLrHead: any, oParty: CnScanParty | undefined,
                       sRefField: string, sNameField: string, sGstField: string): void {
    if (!oParty) { return; }
    if (oParty.text) { oLrHead[sNameField] = oParty.text; }
    if (oParty.gstNo) { oLrHead[sGstField] = oParty.gstNo; }
    if (oParty.needsCreation && oParty.text && (sRefField === 'Consignor' || sRefField === 'Consignee')) {
      // Shown in the banner with a "Create party" button (see onCreateAiParty).
      oGbThis.aiPendingParties.push({
        role: sRefField === 'Consignor' ? 'consignor' : 'consignee',
        field: sRefField, party: oParty, busy: false,
      });
    }
  }

  /**
   * Sets a list-backed head field (Billing Type, Payable By) from the scan. Only a code
   * that exists in the screen's own option list is taken, so a value this client does
   * not offer leaves the field on its default.
   */
  private applyAiListRef(oLrHead: any, sField: string, sList: string, oRef?: CnScanField): void {
    const sCode = String(oRef?.code ?? '').trim();
    if (!oGbThis.isResolvedCode(sCode)) { return; }
    const aOptions: any[] = oGbThis.oAppDataLists?.[sList] || [];
    const oOption = aOptions.find((o: any) => String(o.Code) === sCode);
    if (!oOption) { return; }
    oLrHead[sField] = { Code: oOption.Code, Text: oOption.Text };
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oLrHead);
    if (oRef?.lowConfidence) { oGbThis.aiLowLabels.push(cnField(sField)?.label || sField); }
  }

  /** From / To Location from the scan, when the party cascade left it empty or the party is new. */
  private applyAiArea(oLrHead: any, sField: string, oArea?: CnScanField, oPartyRef?: CnScanField): void {
    const sCode = String(oArea?.code ?? '').trim();
    if (!oGbThis.isResolvedCode(sCode)) { return; }
    if (oGbThis.isResolvedRef(oLrHead[sField]) && oPartyRef?.source !== 'created') { return; }
    oLrHead[sField] = { Code: sCode, Text: String(oArea?.text ?? oArea?.value ?? '') };
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oLrHead);
  }

  /** Pending parties still to show: hidden once the operator picks a party for that field. */
  get visibleAiPendingParties(): AiPendingParty[] {
    return oGbThis.aiPendingParties.filter((p: AiPendingParty) => !oGbThis.isResolvedRef(oGbThis.oDataEntity?.lrHead?.[p.field]));
  }

  aiPartyLabel(oPending: AiPendingParty): string {
    return cnField(oPending.field)?.label || oPending.field;
  }

  /**
   * "Create party" in the scan review banner. The operator confirms or corrects the
   * name / GSTIN the scan read, then the backend adds the party (with its address and
   * branch link) through the same resolver the E-Way Bill path uses. The new party is
   * then picked into the field like a manual selection, so address, area and branches
   * cascade. The CN itself is still only saved when the operator taps Save.
   */
  async onCreateAiParty(oPending: AiPendingParty): Promise<void> {
    if (oPending.busy) { return; }
    const oParty = oPending.party;
    const sLabel = oGbThis.aiPartyLabel(oPending);
    const sWhere = [oParty.address, oParty.pincode].filter(s => !!(s || '').trim()).join(', ');

    const oAlert = await oGbThis.alertController.create({
      header: 'Add ' + sLabel.toLowerCase() + ' to party master',
      message: sWhere ? 'Address read from the document: ' + sWhere : 'No address was read from the document.',
      inputs: [
        { name: 'name', type: 'text', value: oParty.text || '', placeholder: 'Party name' },
        { name: 'gstin', type: 'text', value: oParty.gstNo || '', placeholder: 'GSTIN (leave blank if unregistered)' },
      ],
      buttons: [
        { text: 'Cancel', role: 'cancel' },
        { text: 'Create party', role: 'confirm' },
      ],
    });
    await oAlert.present();
    const { role, data } = await oAlert.onDidDismiss();
    if (role !== 'confirm') { return; }

    const oValues = data?.values || {};
    const oDraft: CnScanPartyDraft = {
      name: String(oValues.name ?? '').trim(),
      gstin: String(oValues.gstin ?? '').trim().toUpperCase(),
      address: oParty.address || '',
      pincode: oParty.pincode || '',
      place: oParty.place || '',
    };
    if (!oDraft.name) {
      await oGbThis.showSimpleAlert('Party not created', 'Enter the party name.');
      return;
    }

    oPending.busy = true;
    try {
      const oCreated = await oGbThis.cnScanService.createParty(oPending.role, oDraft);
      oGbThis.aiPendingParties = oGbThis.aiPendingParties.filter((p: AiPendingParty) => p !== oPending);
      oGbThis.aiWarnings.push(oCreated.isNew
        ? sLabel + ' "' + oCreated.text + '" was added to the party master.'
        : sLabel + ' "' + oCreated.text + '" was already in the party master and has been selected.');

      const oCreatedParty: CnScanParty = {
        ...oParty, code: oCreated.code, text: oCreated.text, gstNo: oCreated.gstNo,
        matched: true, needsCreation: false, isNew: oCreated.isNew,
      };
      const oRef: CnScanField = {
        value: oCreated.text, code: oCreated.code, text: oCreated.text,
        confidence: 1, lowConfidence: false, source: 'created',
      };
      const oLrHead = oGbThis.oDataEntity.lrHead;
      oLrHead[oPending.field + 'Name'] = oCreated.text;
      if (oCreated.gstNo) { oLrHead[oPending.field + 'GstNo'] = oCreated.gstNo; }
      await oGbThis.applyAiResolvedParty(
        oPending.field === 'Consignor' ? oGbThis.searchConsignor : oGbThis.searchConsignee,
        oPending.field, oCreatedParty, oRef);
    } catch (oError: any) {
      await oGbThis.showSimpleAlert('Party not created', oError?.message || 'The party could not be added.');
    } finally {
      oPending.busy = false;
      oGbThis.ngZone.run(() => oGbThis.cdr.detectChanges());
    }
  }

  private async showSimpleAlert(sHeader: string, sMessage: string): Promise<void> {
    const oAlert = await oGbThis.alertController.create({ header: sHeader, message: sMessage, buttons: ['OK'] });
    await oAlert.present();
  }

  private setAiItemField(oRecord: any, sKey: string, oField: CnScanField | undefined, nIndex: number): void {
    if (!oField || oField.value == null || String(oField.value).trim() === '') { return; }
    oRecord[sKey] = oField.value;
    if (oField.lowConfidence) {
      oGbThis.aiLowLabels.push((cnField(sKey)?.label || sKey) + ' (line ' + (nIndex + 1) + ')');
    }
  }

  private isResolvedCode(sCode: string): boolean {
    const sValue = (sCode || '').trim();
    return sValue.length > 0 && sValue !== '-1' && sValue !== '0';
  }

  private isResolvedRef(oRef: any): boolean {
    return !!oRef && oGbThis.isResolvedCode(String(oRef.Code ?? ''));
  }

  dismissAiPrefill(): void { oGbThis.aiPrefillActive = false; }

  getEwayBillData(key: string): void {
    let lReadyToCallApi = false,
      sContext = 'Get_EWaybill';
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    let Ewaybillno: string;
    if (key == 'detail') {
      if (!oGbThis.oLRDetailEmptyRecord.EwayBillNumber || oGbThis.oLRDetailEmptyRecord.EwayBillNumber.trim() === '') {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'please Enter EwayBill NO',
          key,
        );
        return;
      } else {
        Ewaybillno = oGbThis.oLRDetailEmptyRecord.EwayBillNumber;
      }
    } else {
      if (!oGbThis.oDataEntity.lrHead.EwayBillNumber || oGbThis.oDataEntity.lrHead.EwayBillNumber.trim() === '') {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'please Enter EwayBill NO',
          key,
        );
        return;
      } else {
        Ewaybillno = oGbThis.oDataEntity.lrHead.EwayBillNumber;
      }
    }

    let oDataInPackets: any = {
      EwayBillNo: Ewaybillno,
      StateRowId: oGbThis.stateRowId,
      DataEntity: sUserEntryLhsEntityGraph,
    };
    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        console.log(oApiResponse);

        oGbThis.oDataEntity = JSON.parse(
          oApiResponse.DataOutPackets['DataEntity'],
        );
        let statusMsg = oApiResponse?.['ErrorMsg']?.trim();
        //  Only show message if it actually has text
        if (!statusMsg || statusMsg.length === 0) {
          statusMsg = 'Please enter data to create new entry.';
        }
        ManageMsgPanel.showScreenMessage(
          statusMsg.includes('Duplicate Entry!') ? MsgType.Error : MsgType.Info,
          statusMsg,
          'head',
        );
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.LrHead,
          'Consignee',
          'Consignee',
        );
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.LrHead,
          'Consignor',
          'Consignor',
        );
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.LrHead,
          'CollectionArea',
          'CollectionArea',
        );
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.LrHead,
          'DeliveryArea',
          'DeliveryArea',
        );

        if (key == 'detail') {
          oGbThis.oLRDetailEmptyRecord.EwayBillNumber = '';
        } else {
          oGbThis.oDataEntity.lrHead.EwayBillNumber = '';
        }
        console.log('ewaydata', oGbThis.oDataEntity);
        oGbThis.ngZone.run(() => {
          oGbThis.cdr.detectChanges();
        });

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      },
    );
  }

  // Class properties to hold filtered suggestions

  /* Server lookups for <app-lookup-field>. Each one wraps the same
     SYS_COMBO_DIALOGS / Get_SearchDataList call the old inline typeahead made,
     using the same config id and custom parms. Dependent fields read their
     parent through a closure, so they always see the current selection. */
  readonly searchCustomer = this.oLookupService.fromComboConfig('select_Billing_party');
  readonly searchLocation = this.oLookupService.fromComboConfig(
    'SelectCustomerLocation',
    () => ({
      nCustomer: this.oDataEntity?.lrHead?.Customer?.Code,
      LoginUserid: this.oLogisticSessionData?.LoginUser?.Code,
    }),
    false, // this config matches from the start of the string
  );
  readonly searchBusinessUnit = this.oLookupService.fromComboConfig(
    'SelectCustomerBusinessUnit',
    () => ({ nLocation: this.oDataEntity?.lrHead?.Location?.Code }),
  );
  readonly searchConsignor = this.oLookupService.fromComboConfig(
    'selectparty_consignor',
    () => ({ nCustomer: this.oDataEntity?.lrHead?.Consignor?.Code }),
  );
  readonly searchConsignee = this.oLookupService.fromComboConfig('selectparty_consignee');
  /** Line under each consignor / consignee in the lookup: GSTIN and area. The party SPs
      also match the search text against the GSTIN (GstNo is the matched one). */
  readonly partySubtitle = (item: any): string =>
    [item?.GstNo || item?.BillingPartyGstNo, item?.AreaText || item?.CityText].filter(Boolean).join(' · ');
  readonly searchVehicleNo = this.oLookupService.fromComboConfig('SelectVehicleRtoNumberForLhs');
  readonly searchVehicleType = this.oLookupService.fromComboConfig('SelectVehicleTypeForLhs');
  readonly searchFromLoc = this.oLookupService.fromComboConfig('SelectFromLocation');
  readonly searchToLoc = this.oLookupService.fromComboConfig('SelectToLocation');
  readonly searchToBranch = this.oLookupService.fromComboConfig('SelectToBranchForVehicleTat');
  readonly searchItemDescription = this.oLookupService.fromComboConfig('SelectSupplierParts');
  readonly searchItemType = this.oLookupService.fromComboConfig('selectItem');

  filteredCustomers: ObjectReference[] = [];
  filteredLocations: ObjectReference[] = [];
  filteredBusinessUnits: ObjectReference[] = [];
  filteredConsignors: ObjectReference[] = [];
  filteredConsignees: ObjectReference[] = [];
  filteredVehicle: ObjectReference[] = [];
  filteredItemDescriptions: any[] = [];
  filteredFromLocation: ObjectReference[] = [];
  filteredToLocation: ObjectReference[] = [];
  filteredToBranch: ObjectReference[] = [];
  filteredVehicleType: ObjectReference[] = [];
  filteredVehicleNo: ObjectReference[] = [];
  filteredItemType: ObjectReference[] = [];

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
        case 'Customer':
          configId = 'select_Billing_party';
          //  customParms = {
          //    LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // //   // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          //  };
          break;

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
        case 'ItemDescription':
          configId = 'SelectSupplierParts';
          customParms = {};
          break;

        case 'ItemType':
          configId = 'selectItem';
          customParms = {};
          break;

        case 'FromLoc':
          configId = 'SelectFromLocation';
          customParms = {};
          break;

        case 'ToLoc':
          configId = 'SelectToLocation';
          customParms = {};
          break;

        case 'ToBranch':
          configId = 'SelectToBranchForVehicleTat';
          customParms = {};
          break;

        case 'VehicleNo':
          configId = 'SelectVehicleRtoNumberForLhs';
          customParms = {};
          break;

        case 'VehicleType':
          configId = 'SelectVehicleTypeForLhs';
          customParms = {};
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
          if (oApiResponse?.oDataOutPackets) {
            const aServerConfigs = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);
            const suggestions = aServerConfigs?.SearchDataResult?.resultDataRows || [];

            switch (fieldType) {
              case 'Customer':
                oGbThis.filteredCustomers = suggestions;
                break;

              case 'Location':
                oGbThis.filteredLocations = suggestions;
                break;

              case 'BusinessUnit':
                oGbThis.filteredBusinessUnits = suggestions;
                break;

              case 'Consignor':
                oGbThis.filteredConsignors = suggestions;
                break;

              case 'Consignee':
                oGbThis.filteredConsignees = suggestions;
                break;
              case 'VehicleNo':
                oGbThis.filteredVehicleNo = suggestions;
                break;
              case 'ItemDescription':
                oGbThis.filteredItemDescriptions = suggestions;
                break;
              case 'ItemType':
                oGbThis.filteredItemType = suggestions;
                break;

              case 'FromLoc':
                oGbThis.filteredFromLocation = suggestions;
                break;

              case 'ToLoc':
                oGbThis.filteredToLocation = suggestions;
                break;

              case 'ToBranch':
                oGbThis.filteredToBranch = suggestions;
                break;

              case 'VehicleType':
                oGbThis.filteredVehicleType = suggestions;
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
      case 'Customer': oGbThis.filteredCustomers = []; break;
      case 'Location': oGbThis.filteredLocations = []; break;
      case 'BusinessUnit': oGbThis.filteredBusinessUnits = []; break;
      case 'Consignor': oGbThis.filteredConsignors = []; break;
      case 'Consignee': oGbThis.filteredConsignees = []; break;
      case 'VehicleNo': oGbThis.filteredVehicleNo = []; break;
      case 'ItemDescription': oGbThis.filteredItemDescriptions = []; break;
      case 'FromLoc': oGbThis.filteredFromLocation = []; break;
      case 'ToLoc': oGbThis.filteredToLocation = []; break;
      case 'ToBranch': oGbThis.filteredToBranch = []; break;
      case 'VehicleType': oGbThis.filteredVehicleType = []; break;
      case 'ItemType': oGbThis.filteredItemType = []; break;
    }
  }

  // Select suggestion
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'Customer':

        oGbThis.oDataEntity.lrHead.Customer = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        // Billing Party is this same lookup: keep lr_billingparty2bc_cust in step with
        // customer2bus_cust. Without this the column saved NULL (only Customer was set),
        // unless Payable By happened to be Consignor/Consignee and sync filled it later.
        oGbThis.oDataEntity.lrHead.BillingParty = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredCustomers = [];
        break;

      case 'Location':
        oGbThis.oDataEntity.lrHead.Location = { Code: suggestion.Code, Text: suggestion.Text };

        oGbThis.oDataEntity.lrHead.BillingParty = { Code: suggestion.BillingParty_Code, Text: suggestion.BillingParty_Text };
        oGbThis.oDataEntity.lrHead.CustomerAddress = { Code: suggestion.BillingPartyAddress_Code, Text: suggestion.BillingPartyAddress_Text };
        oGbThis.oDataEntity.lrHead.BillingBranch = { Code: suggestion.Branch_Code, Text: suggestion.Branch_Text };

        if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Inbound') {
          oGbThis.oDataEntity.lrHead.Consignee = { Code: suggestion.LocParty_Code, Text: suggestion.LocParty_Text };
          oGbThis.oDataEntity.lrHead.DeliveryAddress = { Code: suggestion.LocPartyAddress_Code, Text: suggestion.LocPartyAddress_Text };
          oGbThis.oDataEntity.lrHead.ToBranch = { Code: suggestion.LocBranch_Code, Text: suggestion.LocBranch_Text };
          oGbThis.oDataEntity.lrHead.DeliveryArea = { Code: suggestion.LocArea_Code, Text: suggestion.LocArea_Text };

          oGbThis.oDataEntity.lrHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };
        } else if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Outbound') {
          oGbThis.oDataEntity.lrHead.Consignor = { Code: suggestion.LocParty_Code, Text: suggestion.LocParty_Text };
          oGbThis.oDataEntity.lrHead.CollectionAddress = { Code: suggestion.LocPartyAddress_Code, Text: suggestion.LocPartyAddress_Text };
          oGbThis.oDataEntity.lrHead.FromBranch = { Code: suggestion.LocBranch_Code, Text: suggestion.LocBranch_Text };
          oGbThis.oDataEntity.lrHead.CollectionArea = { Code: suggestion.LocArea_Code, Text: suggestion.LocArea_Text };

          oGbThis.oDataEntity.lrHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.lrHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
        }

        oGbThis.filteredLocations = [];
        break;

      case 'BusinessUnit':
        oGbThis.oDataEntity.lrHead.BusinessUnit = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredBusinessUnits = [];
        break;

      case 'Consignor':
        oGbThis.oDataEntity.lrHead.Consignor = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };

        oGbThis.oDataEntity.lrHead.CollectionAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
        oGbThis.oDataEntity.lrHead.CollectionArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
        const consignorBranch = oGbThis.getPartyBranch(suggestion);
        if (consignorBranch) {
          oGbThis.oDataEntity.lrHead.FromBranch = { ...consignorBranch };
        }
        oGbThis.syncBillingPartyWithPayableBy(suggestion);

        oGbThis.filteredConsignors = [];
        break;

      case 'Consignee':
        oGbThis.oDataEntity.lrHead.Consignee = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };

        oGbThis.oDataEntity.lrHead.DeliveryAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
        oGbThis.oDataEntity.lrHead.DeliveryArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
        // To Branch is intentionally NOT derived from the consignee (client requirement).
        // It comes from the client's CN_default_Val_mob default (e.g. "A3") on a new CN, or
        // from a manual pick - so selecting a consignee never changes an already-set To Branch.
        // Delivery Address / Area still cascade from the consignee. Applies to the AI-scan
        // path too, since it routes resolved parties through this same handler.
        oGbThis.syncBillingPartyWithPayableBy(suggestion);

        oGbThis.filteredConsignees = [];
        break;


      case 'VehicleNo':
        oGbThis.oDataEntity.lrHead.VehicleNo = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.oDataEntity.lrHead.VehicleType = { Code: suggestion.VehicleType_Code, Text: suggestion.VehicleType_Text };
        oGbThis.filteredVehicleNo = [];
        break;
      case 'ItemDescription':
        oGbThis.oLRDetailEmptyRecord.Part.Code = suggestion.Code;
        oGbThis.oLRDetailEmptyRecord.Part.Text = suggestion.Text;
        oGbThis.oLRDetailEmptyRecord.PartNo = suggestion.Text;
        oGbThis.oLRDetailEmptyRecord.ItemDescription = suggestion.part_discription;

        oGbThis.filteredItemDescriptions = [];
        break;
      case 'ItemType':
        oGbThis.oLRDetailEmptyRecord.ItemType = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredItemType = [];
        break;
      case 'FromLoc':
        oGbThis.oDataEntity.lrHead.CollectionArea = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredFromLocation = [];
        break;

      case 'ToLoc':
        oGbThis.oDataEntity.lrHead.DeliveryArea = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredToLocation = [];
        break;

      case 'ToBranch':
        oGbThis.oDataEntity.lrHead.ToBranch = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredToBranch = [];
        break;

      case 'VehicleType':
        oGbThis.oDataEntity.lrHead.VehicleType = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.filteredVehicleType = [];
        break;
    }
  }

  private getPartyBranch(suggestion: any): any | null {
    const code = suggestion?.Branch_code
      ?? suggestion?.Branch_Code
      ?? suggestion?.LocBranch_Code
      ?? suggestion?.FromBranch_Code
      ?? suggestion?.ToBranch_Code;
    const text = suggestion?.Branch_Text
      ?? suggestion?.Branch_text
      ?? suggestion?.LocBranch_Text
      ?? suggestion?.FromBranch_Text
      ?? suggestion?.ToBranch_Text;
    return code !== undefined && code !== null && String(code) !== ''
      ? { Code: code, Text: text || '' }
      : null;
  }

  private syncBillingPartyWithPayableBy(suggestion?: any): void {
    const head: any = this.oDataEntity?.lrHead;
    if (!head) return;

    const payableBy = String(head.PayableBy?.Text || '').trim().toLowerCase();
    const party = payableBy.includes('consignor')
      ? head.Consignor
      : payableBy.includes('consignee')
        ? head.Consignee
        : null;

    if (!party?.Code || !party?.Text) return;

    const billingParty = { Code: party.Code, Text: party.Text };
    head.Customer = { ...billingParty };
    head.BillingParty = { ...billingParty };

    const selectedBranch = this.getPartyBranch(suggestion);
    const partyBranch = payableBy.includes('consignor') ? head.FromBranch : head.ToBranch;
    const billingBranch = selectedBranch || (partyBranch?.Code ? partyBranch : null);
    if (billingBranch) {
      if (payableBy.includes('consignor')) {
        head.FromBranch = { ...billingBranch };
      } else {
        head.ToBranch = { ...billingBranch };
      }
      head.BillingBranch = { ...billingBranch };
    }
    this.oRafaiOrmWrapper.markDataRecordAsUpdated(head);
  }

  /** Billing Party == Customer on the CN screen. When BillingParty is empty but a
   *  Customer is picked, copy it across so lr_billingparty2bc_cust is never left NULL. */
  private reconcileBillingPartyWithCustomer(): void {
    const head: any = this.oDataEntity?.lrHead;
    if (!head) return;

    const isSet = (fk: any) =>
      fk && fk.Code !== undefined && fk.Code !== null &&
      String(fk.Code).trim() !== '' && String(fk.Code).trim() !== '-1';

    if (isSet(head.Customer) && !isSet(head.BillingParty)) {
      head.BillingParty = { Code: head.Customer.Code, Text: head.Customer.Text };
      this.oRafaiOrmWrapper.markDataRecordAsUpdated(head);
    }
  }

  private ensureFromBranch(): void {
    const head: any = this.oDataEntity?.lrHead;
    if (!head) return;

    const currentCode = head.FromBranch?.Code;
    if (currentCode && String(currentCode) !== '-1') return;

    const fallback = head.BillingBranch?.Code && String(head.BillingBranch.Code) !== '-1'
      ? head.BillingBranch
      : this.oLogisticSessionData?.LoginBranch;

    if (fallback?.Code && String(fallback.Code) !== '-1') {
      head.FromBranch = { Code: fallback.Code, Text: fallback.Text || '' };
      this.oRafaiOrmWrapper.markDataRecordAsUpdated(head);
    }
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelCN') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
