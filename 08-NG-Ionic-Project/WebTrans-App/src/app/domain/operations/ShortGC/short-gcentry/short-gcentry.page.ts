import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
  IonChip,
  IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonMenuButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment, IonCheckbox
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle, cashOutline, checkmarkCircleOutline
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
import { TscPrinterService, CnStickerData, DwbStickerData, DEFAULT_DWB_STICKER_TEMPLATE } from 'src/services/tsc-printer.service';
import { QRCodeModule } from 'angularx-qrcode';
import { ScannerService } from 'src/framework/scannerServices/scanner.service';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';
import { EntryHeaderCardComponent, EntryStatusColorKey } from 'src/app/shared/entry-header-card.component';
import { gcStatusText, statusColorKey } from 'src/app/shared/entry-status';
import { PrintMenuButtonComponent, PrintMenuOption } from 'src/app/shared/print-menu-button.component';
import { LookupFieldComponent } from 'src/app/shared/lookup-field.component';
import { LookupService } from 'src/framework/core/lookup.service';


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

interface LrPrintForm {
  lrNo: string;
  origin: string;
  destination: string;
  noOfBox: number | null;
  printDate: string;
}
@Component({
  selector: 'app-short-gcentry',
  templateUrl: './short-gcentry.page.html',
  styleUrls: ['./short-gcentry.page.scss'],
  standalone: true,
  imports: [IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonMenuButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, IonCheckbox, QRCodeModule, EntryHeaderCardComponent, PrintMenuButtonComponent, LookupFieldComponent, EntryActionBarComponent],
})
export class ShortGCentryPage implements OnInit {
  //stickerData: LrPrintForm = this.getEmptyStickerData();
  isPrinterBusy = false;
  readonly logoPath = 'assets/icon/rightwaylogo.png';
  private handyScanBuffer = '';
  private handyScanLastKeyAt = 0;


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
  lOpenPrintOnLoad: boolean = false;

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
    private oActivatedRoute: ActivatedRoute,
    private featuresService: featuresService,
    private oRestApiService: RestApiService,
    private router: Router,
    private oLocalStorageService: LocalStorageService,
    private scannerService: ScannerService,
    private oLookupService: LookupService,
    public tscPrinterService: TscPrinterService
  ) {
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, qrCodeOutline, cashOutline, checkmarkCircleOutline });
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

  isAdmin: boolean = false;
  lDirectPrintNewCN: boolean = true;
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
  expectedDateError: boolean = false;
  totalItemActualWeight: number = 0;
  totalItemQty: number = 0;
  totalActualCBM: number = 0;
  totalInvoiceAmount: number = 0;
  invoiceNos = [];
  stickerList: any[] = [];
  printRangeFrom: number | null = null;
  dwbPrintRangeFrom: number | null = null;
  dwbPrintRangeTo: number | null = null;
  printRangeTo: number | null = null;
  isStickerModalVisible: boolean = false;
  isDwbPreviewVisible: boolean = false;
  totalChargesAmount: number = 0;
  Currentdatetime: string = '';
  isChargesModalVisible: boolean = false;

  get isEditMode(): boolean {
    return !!sGbEntityRowId && sGbEntityRowId !== '-1';
  }

  /* Built once, like CN Entry's. A getter returned a new array on every change
     detection pass, which kept the open menu re-rendering until the page froze.
     `enabled` stays a getter so the saved/unsaved rule is still evaluated live. */
  readonly printOptions: PrintMenuOption[] = (() => {
    const page = this;
    return [
      {
        label: 'Open Digital Waybill', icon: 'qr-code-outline', tone: 'purple',
        get enabled(): boolean {
          return page.isEditMode && !!String(page.oDataEntity?.lrHead?.LrId || '').trim();
        },
        disabledHint: 'Save to print',
        action: () => page.openDwbFromCurrentCn(),
      },
      { label: 'DWB Print', icon: 'document-text-outline', tone: 'green', action: () => page.saveAndPrintDwb() },
    ] as PrintMenuOption[];
  })();

  readonly searchToBranch = this.oLookupService.fromComboConfig('SelectToBranchForVehicleTat');

  @HostListener('document:keydown', ['$event'])
  onHandyScannerKey(event: KeyboardEvent): void {
    const now = Date.now();
    if (now - this.handyScanLastKeyAt > 120) this.handyScanBuffer = '';
    this.handyScanLastKeyAt = now;

    if (event.key === 'Enter') {
      const scannedValue = this.handyScanBuffer.trim();
      this.handyScanBuffer = '';
      const lrMatch = scannedValue.match(/(?:LR_NO-)?(\d{6,})$/i);
      if (lrMatch) {
        const targetUrl = this.getLrReportUrl(lrMatch[1]);
        console.log('[HandyScan Redirect URL]', targetUrl);
        window.open(targetUrl, '_blank');
        event.preventDefault();
      }
      return;
    }

    if (event.key.length === 1 && !event.ctrlKey && !event.altKey && !event.metaKey) {
      this.handyScanBuffer += event.key;
    }
  }

  get totalStickerPackages(): number {
    return Math.max(0, Number(this.oDataEntity?.lrHead?.TotalQty || 0));
  }

  get invoiceCopyStickers(): any[] {
    return this.stickerList.filter((sticker: any) => sticker.copyLabel === 'Invoice Copy');
  }

  get lrCopyStickers(): any[] {
    return this.stickerList.filter((sticker: any) => sticker.copyLabel === 'LR Copy');
  }

  get dwbBarcodeUrl(): string {
    return this.getLrReportUrl(this.oDataEntity?.lrHead?.LrId || '');
  }

  private getLrReportUrl(lrId: string): string {
    const defaultTemplate = 'http://178.63.40.241:8989/Reports/PrintView.aspx?report=LR_PRINT&param=LR_NO-{LR_NO}';
    const configuredTemplate = String(this.oAppVariables?.['DWB_BARCODE_URL'] || defaultTemplate).trim();
    const encodedLrNo = encodeURIComponent(lrId);
    return configuredTemplate
      .replace(/\{LR_NO\}/gi, encodedLrNo)
      .replace(/\{0\}/g, encodedLrNo);
  }

  openDwbFromCurrentCn(): void {
    const lrId = String(this.oDataEntity?.lrHead?.LrId || '').trim();
    if (!this.isEditMode || !lrId) return;
    const targetUrl = this.getLrReportUrl(lrId);
    console.log('[DWB Redirect URL]', targetUrl);
    window.open(targetUrl, '_blank');
  }

  get dwbStickerTemplateId(): string {
    return String(this.oAppVariables?.['DWB_STICKER_TEMPLATE'] || DEFAULT_DWB_STICKER_TEMPLATE).trim();
  }

  dwbDirection: 0 | 1 = 0;
  dwbOffsetXmm = 6;
  dwbOffsetYmm = 0;
  dwbBarcodeOffsetYmm = 0;
  dwbFromToOffsetYmm = 8;
  dwbPackageOffsetYmm = 2;
  dwbTotalOffsetYmm = 2;
  dwbGapMm = 3;

  rememberDwbSettings(): void {
    localStorage.setItem('shortgc-dwb-print-settings-v2', JSON.stringify({
      direction: this.dwbDirection,
      x: this.dwbOffsetXmm,
      y: this.dwbOffsetYmm,
      barcodeY: this.dwbBarcodeOffsetYmm,
      fromToY: this.dwbFromToOffsetYmm,
      packageY: this.dwbPackageOffsetYmm,
      totalY: this.dwbTotalOffsetYmm,
      gap: this.dwbGapMm
    }));
  }

  private get dwbPrintSettings() {
    this.rememberDwbSettings();
    return {direction: this.dwbDirection, offsetXmm: this.dwbOffsetXmm,
      offsetYmm: this.dwbOffsetYmm, barcodeOffsetYmm: this.dwbBarcodeOffsetYmm,
      fromToOffsetYmm: this.dwbFromToOffsetYmm, packageOffsetYmm: this.dwbPackageOffsetYmm,
      totalOffsetYmm: this.dwbTotalOffsetYmm, gapMm: this.dwbGapMm};
  }

  showDwbPreview(): void {
    if (this.isEditMode) {
      try {
        const settings = JSON.parse(localStorage.getItem('shortgc-dwb-print-settings-v2') || 'null');
        if (settings) {
          const numberOrDefault = (value: unknown, fallback: number) =>
            Number.isFinite(Number(value)) ? Number(value) : fallback;
          this.dwbDirection = Number(settings.direction) === 1 ? 1 : 0;
          this.dwbOffsetXmm = numberOrDefault(settings.x, 6);
          this.dwbOffsetYmm = numberOrDefault(settings.y, 0);
          this.dwbBarcodeOffsetYmm = numberOrDefault(settings.barcodeY, 0);
          this.dwbFromToOffsetYmm = numberOrDefault(settings.fromToY, 8);
          this.dwbPackageOffsetYmm = numberOrDefault(settings.packageY, 2);
          this.dwbTotalOffsetYmm = numberOrDefault(settings.totalY, 2);
          this.dwbGapMm = numberOrDefault(settings.gap, 3);
        }
      } catch { /* Keep defaults when stored printer settings are invalid. */ }
      console.log('[DWB Barcode URL]', this.dwbBarcodeUrl);
      this.dwbPrintRangeFrom = null;
      this.dwbPrintRangeTo = null;
      this.isDwbPreviewVisible = true;
    }
  }

  get dwbOriginText(): string {
    const head = this.oDataEntity?.lrHead || {};
    return this.resolveReferenceText(head.FromBranch, 'BRANCH')
      || this.resolveReferenceText(head.CollectionArea)
      || this.resolveReferenceText(head.CollectionAddress);
  }

  get dwbDestinationText(): string {
    const head = this.oDataEntity?.lrHead || {};
    return this.resolveReferenceText(head.ToBranch, 'BRANCH')
      || this.resolveReferenceText(head.DeliveryArea)
      || this.resolveReferenceText(head.DeliveryAddress);
  }

  getDwbPreviewTextSize(value: string): number {
    const textLength = String(value || '').trim().length;
    return textLength ? Math.max(10, Math.min(16, 160 / textLength)) : 16;
  }

  private resolveReferenceText(value: any, appListName?: string): string {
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

  get dwbPackageNumbers(): number[] {
    return Array.from({ length: this.totalStickerPackages }, (_, index) => index + 1);
  }

  closeDwbPreview(): void {
    this.isDwbPreviewVisible = false;
  }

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
  getAppElm(text: string, refeml: string): { Code: string | number; Text: string } | null {
    const data = oGbThis.oAppDataLists[refeml]?.find((option: any) => option.Text === text);
    return data ? { Code: data.Code, Text: data.Text } : null;
  }
  private setDefaultCollectionType(): void {
    const head = this.oDataEntity?.lrHead;
    if (!head) return;

    const godown = (this.oAppDataLists?.COLLECTION_TYPE || []).find(
      (option: any) => String(option?.Text || '').trim().toUpperCase() === 'GODOWN'
    );
    if (godown) {
      head.CollectionType = { Code: godown.Code, Text: godown.Text };
    }
  }
   private setDefaultReceiptMode(): void {
    const head = this.oDataEntity?.lrHead;
    if (!head) return;

    const cash = (this.oAppDataLists?.BILL_RECEIPT_TYPES || []).find(
      (option: any) => String(option?.Text || '').trim().toUpperCase() === 'CASH'
    );
    if (cash) {
      head.ReceiptMode = { Code: cash.Code, Text: cash.Text };
    }
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "AllConrForGodownBranchwise,ADDRESS_COMPARE,ActWt_cond_chk,Arco_STAX_cond,AutoWeight,BII_RECEIPTDATELOCK,CFT_BASE_FT_OR_INCH,COD_Amount,Chargedwt_cond_chk,Chk_Party_CreditPeriod,Clear_lr_Party_flds,Cntr_toBranch,ContractRateCompare,DelAtDisabled,FOV_Branch,FOV_value,GCPayableCond,GC_payable_by_Cond,GcPayableByEnable,IS_DATA_ACCESS_APPL,InvValue_cond_chk,Inv_No_cmp,Inv_Value_cmp,IsRouteComp,Jumping_Lr,LRChargesAmount,LR_INVNO_LENGTH,LR_INVNo_Duplicate,LR_InvNo_Val,LR_SP,LrUpdate,MAX_ITEM_IN_LR,MAX_SEARCH_PAGE_ROWS,MENUXML,Manually_Del_At,ODASALESCONTRACTKMWISE,ODC_BRANCH,PAIDLRSERTAXFORBATCO,PARTYWISE,PartyContractUnit,PreventDoublePrint,ReverseCollDel,SERIES_LENGTH,SaleCntrODA,ScheduledDateLog,Service_tax,TBBHide_cond_chk,Tolerance,Tolerance_Enable,UPDATE_LR_SP,consgmt_contract_unitwise,default_contract_chrge,hideTBBrateFromLR,lr_CFT_default_value,lr_cc_attach,lr_fov_Self_value,lr_fov_Transporter_value,lr_self,removepostback,sale_freight_0_applicable,shedule_date_masterwise,JWF-LR-SAVE-QUEUE,JWF-LR-PAGE-TYPE,JWF-LRDTLS-CUSTOM-ITEMDESC,JWF-LRDTLS-CUSTOM-ONKAR,JWF-LRDTLS-CUSTOM-CHIRAG,JWF-MANUAL-PINCODE,GST_EFFECTIVE_DATE,E_WAY_BILL_SAME_STATE,E_WAY_BILL,JWF-SHOW-PARKED-VEHICLES,JWF-CANCEL-GC-ENTRY-ENABLED,MALL,MODERN TRADE,CHECKEWAYBINNNO,JWF_COMPARE_EWAYBILL_GST,JWF_LR_GENERATE_EWAYBILLNO",
      "AppListRefNames": "INDENT_MODE,3PL,TARRIF_TYPE,MOVEMENT_TYPE,BANK,BUSINESS_UNIT,CARRIER,LR_BUSINESS_PROCESS,BILL_RECEIPT_TYPES,COLLECTION_TYPE,CONTRACT_CHARGE_APPLY,CONTRACT_CHARGE_SCOPE,CONTRACT_GEOGRAPHY,DELIVERY_TYPE,GC_PAYABLE_BY,GEN_UNITS,INSURANCE_BY,INSURANCE_COMPANY,ITEM_LIST,LR_OPS_STATUS,LR_PAYMENT_TYPES,LR_STATE,LR_TYPES,OBJECT_STATUS,PACKAGING_TYPES,TAX_PAYING_PARTY,TRANSPORT_MODE,VEHICLE_CONDITION_STATUS,REGION,ITEM_CATEGORY,ITEM_MASTER,BRANCH,LR_CHARGE_HEADS,LR_MODIFICATION_REASONS,VEHICLE_TYPES,VEHICLE_TYPES_CAPACITY,COUNTRY,STATE,VEHICLE_AGENT,ETA_REASON",
      "EntityRowId": sGbEntityRowId
      //"flag": "1"
    };
    oDataInPackets.AppVariableNames = `DWB_BARCODE_URL,DWB_STICKER_TEMPLATE,${oDataInPackets.AppVariableNames}`;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      //let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      //console.log("Legaccy Data",oRefinedSessionData);
      //oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sLRDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      if (sGbEntityRowId !== '-1' && oGbThis.oDataEntity.lrDetails && oGbThis.oDataEntity.lrDetails.length > 0
      ) {
        const detail = oGbThis.oDataEntity.lrDetails[0];
        oGbThis.oLRDetailEmptyRecord.ItemQty = detail.ItemQty;
        oGbThis.oLRDetailEmptyRecord.ItemActualWeight = detail.ItemActualWeight;
        // Older Short GCs were saved without a charged weight: show the weight there.
        oGbThis.oLRDetailEmptyRecord.ItemChargedWeight = oGbThis.toWeight(detail.ItemChargedWeight) === null
          ? detail.ItemActualWeight : detail.ItemChargedWeight;
        oGbThis.oLRDetailEmptyRecord.BeNo = detail.BeNo;
      }
      oGbThis.lastActualWeight = oGbThis.toWeight(oGbThis.oLRDetailEmptyRecord?.ItemActualWeight);
      oGbThis.oLRChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ChargesEmptyRecord"]);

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
        oGbThis.oDataEntity.lrHead.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
        oGbThis.oDataEntity.lrHead.FromBranch = {
          Code: oGbThis.oLogisticSessionData.LoginBranch.Code,
          Text: oGbThis.oLogisticSessionData.LoginBranch.Text
        };
      oGbThis.setDefaultCollectionType();
      oGbThis.setDefaultReceiptMode();


        //oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
        const defaultLR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find((option: any) => option.Text === 'TBB');
        if (defaultLR_PAYMENT_TYPES) {
          oGbThis.oDataEntity.lrHead.PaymentType.Code = defaultLR_PAYMENT_TYPES.Code;
          oGbThis.oDataEntity.lrHead.PaymentType.Text = defaultLR_PAYMENT_TYPES.Text;
        }
        const defaultMOVEMENT_TYPE = oGbThis.oAppDataLists.MOVEMENT_TYPE.find((option: any) => option.Text === 'Inbound');
        if (defaultMOVEMENT_TYPE) {
          oGbThis.oDataEntity.lrHead.MovementType.Code = defaultMOVEMENT_TYPE.Code;
          oGbThis.oDataEntity.lrHead.MovementType.Text = defaultMOVEMENT_TYPE.Text;
        }
      }
      else {
        //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
        oGbThis.oDataEntity.lrHead.CreationDate = oGbThis.entryCreationDateTime(oGbThis.oDataEntity.lrHead.CreationDate, sGbEntityRowId === '-1');
        oGbThis.oDataEntity.lrHead.UpduserIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.lrHead.updatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.lrHead.updatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.lrHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.UpdatedDate);
      }
      if (oGbThis.lOpenPrintOnLoad) {
        oGbThis.lOpenPrintOnLoad = false;
        oGbThis.showDwbPreview();
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      console.log(' oGbThis.oDataEntity.lrHead.Location.Code', oGbThis.oDataEntity.lrHead.Location.Code);
    });

  }

  showQrLabels() {
    const lrNo = oGbThis.oDataEntity.lrHead?.LrId || '';
    const origin = oGbThis.dwbOriginText;
    const destination = oGbThis.dwbDestinationText;
    const totalBoxes = Number(oGbThis.oDataEntity.lrHead?.TotalQty || 0);
    const totalQuantity = Number(oGbThis.oDataEntity.lrDetails[0].ItemQty)

    oGbThis.stickerList = [];
    let runningBoxNo = 1;

    if (Array.isArray(oGbThis.oDataEntity.lrDetails)) {
      for (const detail of oGbThis.oDataEntity.lrDetails) {
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)) continue;
        const qty = Number(detail.ItemQty || 0);
        for (let i = 0; i < qty; i++) {
          const boxNo = runningBoxNo++;
          for (const copyLabel of ['Invoice Copy', 'LR Copy']) {
            oGbThis.stickerList.push({ lrNo, origin, destination, totalBoxes, totalQuantity, boxNo, copyLabel, qrText: `${lrNo}-${boxNo}/${totalBoxes}` });
          }
        }
      }
    }

    if (oGbThis.stickerList.length === 0 && totalBoxes > 0) {
      for (let i = 1; i <= totalBoxes; i++) {
        for (const copyLabel of ['Invoice Copy', 'LR Copy']) {
          oGbThis.stickerList.push({ lrNo, origin, destination, totalBoxes, totalQuantity, boxNo: i, copyLabel, qrText: `${lrNo}-${i}/${totalBoxes}` });
        }
      }
    }

    oGbThis.printRangeFrom = null;
    oGbThis.printRangeTo = null;
    oGbThis.isStickerModalVisible = true;
  }

  closeStickerModal() {
    oGbThis.isStickerModalVisible = false;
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
          { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText, copyLabel: sticker.copyLabel } as CnStickerData,
          sticker.boxNo,
          sticker.totalBoxes
        );
      }
      await oGbThis.showPrinterAlert('Printed', `${oGbThis.stickerList.length} QR sticker(s) sent to printer (${oGbThis.totalStickerPackages} Invoice Copy and ${oGbThis.totalStickerPackages} LR Copy).`);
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
        { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText, copyLabel: sticker.copyLabel } as CnStickerData,
        sticker.boxNo,
        sticker.totalBoxes
      );
      await oGbThis.showPrinterAlert('Printed', `${sticker.copyLabel} ${sticker.boxNo}/${sticker.totalBoxes} sent to printer.`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print sticker.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async printCopyStickers(copyLabel: 'Invoice Copy' | 'LR Copy'): Promise<void> {
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }
    const stickers = copyLabel === 'Invoice Copy' ? oGbThis.invoiceCopyStickers : oGbThis.lrCopyStickers;
    try {
      oGbThis.isPrinterBusy = true;
      for (const sticker of stickers) {
        await oGbThis.tscPrinterService.printCnLabel(
          { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText, copyLabel } as CnStickerData,
          sticker.boxNo,
          sticker.totalBoxes
        );
      }
      await oGbThis.showPrinterAlert('Printed', `${stickers.length} ${copyLabel} sticker(s) sent to printer.`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || `Could not print ${copyLabel} stickers.`);
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  private getDwbStickerData(): DwbStickerData {
    const head = oGbThis.oDataEntity?.lrHead || {};
    return {
      dwbNo: head.LrId,
      origin: oGbThis.dwbOriginText,
      destination: oGbThis.dwbDestinationText,
      barcodeUrl: String(head.LrId || ''),
      templateId: oGbThis.dwbStickerTemplateId,
      ...this.dwbPrintSettings,
    };
  }

  /**
   * Data for the "LR Copy" / "Invoice Copy" cover stickers. LR Copy's barcode
   * carries just the LR number. Invoice Copy's barcode carries the full,
   * per-LR report URL (built from DWB_BARCODE_URL / the default template with
   * this record's own LR number substituted in) so that scanning it with a
   * handyscan gun — which just "types" the scanned text wherever focus is,
   * including directly into a browser's address bar — opens the LR PDF
   * immediately, with no app-side interpretation required.
   *
   * Caveat: the default report URL is ~90 characters. A Code128 barcode of
   * that length is very dense/wide even at the printer's narrowest bar
   * setting, and may not fit the 70x65mm label or scan reliably on every
   * scanner. If that's the case in testing, configure the DWB_BARCODE_URL app
   * variable to a SHORT redirect on your report server, e.g.
   * "http://178.63.40.241:8989/r/{LR_NO}" that 301s to the full PrintView.aspx
   * URL — no code change needed here, this already reads that app variable.
   */
  private getDwbCoverStickerData(copyLabel: 'LR Copy' | 'Invoice Copy'): DwbStickerData {
    const head = oGbThis.oDataEntity?.lrHead || {};
    const lrNo = String(head.LrId || '');
    // Invoice Copy's barcode is back to just the LR number (same as LR Copy) —
    // encoding the full report URL (~90 chars) made the Code128 barcode too
    // long/dense to print or scan reliably on this label. dwbBarcodeUrl (the
    // full per-LR URL) is still available/logged for reference (see
    // showDwbPreview) if a short-link solution ever makes the full-URL
    // barcode practical again.
    return {
      dwbNo: lrNo,
      origin: '',
      destination: '',
      barcodeUrl: lrNo,
      templateId: oGbThis.dwbStickerTemplateId,
      ...this.dwbPrintSettings,
      copyLabel,
    };
  }

  /**
   * Per-client template switch: some clients want the LR Copy + Invoice Copy
   * cover stickers (the new default), others should keep printing exactly
   * what this page printed before that feature was added (numbered package
   * stickers only). Controlled by the DWB_INCLUDE_COVER_STICKERS app
   * variable so it's a config choice per client/branch, not a code change —
   * set it to "N" for a client that wants the old behavior.
   */
  get includeDwbCoverStickers(): boolean {
    return String(oGbThis.oAppVariables?.['DWB_INCLUDE_COVER_STICKERS'] ?? 'Y').trim().toUpperCase() !== 'N';
  }

  /** Total DWB stickers including the 2 cover stickers (when enabled), e.g. Qty 5 -> 7 stickers. */
  get dwbTotalStickersWithCovers(): number {
    if (oGbThis.totalStickerPackages <= 0) return 0;
    return oGbThis.includeDwbCoverStickers ? oGbThis.totalStickerPackages + 2 : oGbThis.totalStickerPackages;
  }

  /** Prints just the two cover stickers (LR Copy, then Invoice Copy). */
  async printDwbCoverStickers(): Promise<void> {
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }
    if (!oGbThis.oDataEntity?.lrHead?.LrId) {
      await oGbThis.showPrinterAlert('Sticker Not Ready', 'DWB number is required.');
      return;
    }
    try {
      oGbThis.isPrinterBusy = true;
      await oGbThis.tscPrinterService.printDwbCoverLabel(oGbThis.getDwbCoverStickerData('LR Copy'));
      await oGbThis.tscPrinterService.printDwbCoverLabel(oGbThis.getDwbCoverStickerData('Invoice Copy'));
      await oGbThis.showPrinterAlert('Printed', 'LR Copy and Invoice Copy sticker(s) sent to printer.');
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print the LR Copy / Invoice Copy stickers.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  private async printDwbPackageNumbers(packageNumbers: number[]): Promise<void> {
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }

    const head = oGbThis.oDataEntity?.lrHead || {};
    const totalPackages = Math.max(0, Number(head.TotalQty || 0));
    if (!head.LrId) {
      await oGbThis.showPrinterAlert('Sticker Not Ready', 'DWB number is required.');
      return;
    }

    const data = oGbThis.getDwbStickerData();
    console.log('[DWB Barcode Value]', data.barcodeUrl);
    console.log('[DWB Redirect URL]', oGbThis.dwbBarcodeUrl);

    try {
      oGbThis.isPrinterBusy = true;
      for (const packageNo of packageNumbers) {
        await oGbThis.tscPrinterService.printDwbLabel(data, packageNo, totalPackages);
      }
      await oGbThis.showPrinterAlert('Printed', `${packageNumbers.length} DWB sticker(s) sent to printer.`);
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print DWB stickers.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async printDwbStickers(): Promise<void> {
    // Bulk print = 2 cover stickers (LR Copy, Invoice Copy) + one numbered sticker
    // per package, e.g. Qty 5 -> 7 stickers total — unless this client's template
    // (DWB_INCLUDE_COVER_STICKERS) is set to skip the covers, in which case it's
    // the original numbered-stickers-only print.
    if (!oGbThis.tscPrinterService.isConnected) {
      await oGbThis.showPrinterAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }
    const head = oGbThis.oDataEntity?.lrHead || {};
    if (!head.LrId) {
      await oGbThis.showPrinterAlert('Sticker Not Ready', 'DWB number is required.');
      return;
    }
    const packageNumbers: number[] = oGbThis.dwbPackageNumbers;
    const totalPackages = Math.max(0, Number(head.TotalQty || 0));
    const data = oGbThis.getDwbStickerData();
    const includeCovers = oGbThis.includeDwbCoverStickers;
    try {
      oGbThis.isPrinterBusy = true;
      if (includeCovers) {
        await oGbThis.tscPrinterService.printDwbCoverLabel(oGbThis.getDwbCoverStickerData('LR Copy'));
        await oGbThis.tscPrinterService.printDwbCoverLabel(oGbThis.getDwbCoverStickerData('Invoice Copy'));
      }
      for (const packageNo of packageNumbers) {
        await oGbThis.tscPrinterService.printDwbLabel(data, packageNo, totalPackages);
      }
      await oGbThis.showPrinterAlert(
        'Printed',
        includeCovers
          ? `${packageNumbers.length + 2} DWB sticker(s) sent to printer (LR Copy, Invoice Copy + ${packageNumbers.length} package sticker(s)).`
          : `${packageNumbers.length} DWB sticker(s) sent to printer.`
      );
    } catch (error: any) {
      await oGbThis.showPrinterAlert('Print Failed', error?.message || 'Could not print DWB stickers.');
    } finally {
      oGbThis.isPrinterBusy = false;
    }
  }

  async printSingleDwbSticker(packageNo: number): Promise<void> {
    await oGbThis.printDwbPackageNumbers([packageNo]);
  }

  async printDwbRangeStickers(): Promise<void> {
    const from = Number(oGbThis.dwbPrintRangeFrom);
    const to = Number(oGbThis.dwbPrintRangeTo);
    const total = oGbThis.totalStickerPackages;
    if (!Number.isInteger(from) || !Number.isInteger(to) || from < 1 || to < from || to > total) {
      await oGbThis.showPrinterAlert('Invalid Range', `Enter a range from 1 to ${total}.`);
      return;
    }
    await oGbThis.printDwbPackageNumbers(Array.from({ length: to - from + 1 }, (_, index) => from + index));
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

  closeChargesModal() {
    oGbThis.isChargesModalVisible = false;
  }

  getEntryPageDataIndentForLr(): void {
    let lReadyToCallApi = false, sContext = 'getEntityGraph_indent_for_lr';
    let oDataInPackets: any = {
      "AppVariableNames": "",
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
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sLRDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oLRChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ChargesEmptyRecord"]);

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
    oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
    const result = oGbThis.getAppElm('Boxes', 'PACKAGING_TYPES');
    if (result) {
      oGbThis.oLRDetailEmptyRecord.PackingType = { Code: result.Code, Text: result.Text };
    }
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
  onClickGoToGCEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "App/short-gcentry";
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }

  lSaveForPrint: boolean = false;
  lSaveForDwbPrint: boolean = false;
  async saveAndPrint(): Promise<void> {
    const lrId = oGbThis.oDataEntity?.lrHead?.LrId;
    if (lrId) {
      oGbThis.showQrLabels();
    } else {
      oGbThis.lSaveForPrint = true;
      await oGbThis.onSubmitLrForm(null);
    }
  }

  async saveAndPrintDwb(): Promise<void> {
    if (oGbThis.oDataEntity?.lrHead?.LrId) {
      oGbThis.showDwbPreview();
    } else {
      oGbThis.lSaveForDwbPrint = true;
      await oGbThis.onSubmitLrForm(null);
    }
  }

  isSubmitting: boolean = false;
  async onSubmitLrForm(oEvent: any): Promise<void> {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    if (oGbThis.isChargedBelowActual(oGbThis.oLRDetailEmptyRecord)) {
      oGbThis.isSubmitting = false;
      const alertEl = await this.alertController.create({
        header: 'Validation Error', message: 'Charged weight cannot be less than the weight.', buttons: ['OK']
      });
      await alertEl.present();
      return;
    }
    if (sGbEntityRowId === '-1' && oGbThis.oLogisticSessionData?.LoginBranch) {
      oGbThis.oDataEntity.lrHead.FromBranch = {
        Code: oGbThis.oLogisticSessionData.LoginBranch.Code,
        Text: oGbThis.oLogisticSessionData.LoginBranch.Text
      };
    }
    if (sGbEntityRowId === '-1' && oGbThis.oLogisticSessionData?.LoginBranch) {
      oGbThis.oDataEntity.lrHead.CurrentBranch = {
        Code: oGbThis.oLogisticSessionData.LoginBranch.Code,
        Text: oGbThis.oLogisticSessionData.LoginBranch.Text
      };
    }
    if (sGbEntityIndentRowId) {
      if (sGbEntityRowId === '-1' || sGbEntityRowId === undefined) {
        oGbThis.oDataEntity.lrHead.IsFromApp = 1;
      }
    }
    else if (sGbEntityRowId === '-1') {
      oGbThis.oDataEntity.lrHead.IsFromApp = 1;
    }

    if (!oGbThis.oDataEntity.lrDetails) {
      oGbThis.oDataEntity.lrDetails = [];
    }

    if (oGbThis.oDataEntity.lrDetails.length === 0) {
      oGbThis.oDataEntity.lrDetails.push(
        JSON.parse(JSON.stringify(oGbThis.oLRDetailEmptyRecord))
      );
    }
    else {
      Object.assign(oGbThis.oDataEntity.lrDetails[0], {
        ItemQty: oGbThis.oLRDetailEmptyRecord.ItemQty,
        ItemActualWeight: oGbThis.oLRDetailEmptyRecord.ItemActualWeight,
        ItemChargedWeight: oGbThis.oLRDetailEmptyRecord.ItemChargedWeight,
        BeNo: oGbThis.oLRDetailEmptyRecord.BeNo
      });
    }


    if (Array.isArray(oGbThis.oDataEntity.lrDetails)) {

      const isEditMode = sGbEntityRowId !== '-1' && sGbEntityRowId !== undefined && sGbEntityRowId !== null && sGbEntityRowId !== '';
      oGbThis.oDataEntity.lrDetails.forEach((oDetail: any) => {

        if (!oDetail) {
          return;
        }

        if (!oDetail.DataState) {
          oDetail.DataState = {
            DBAction: 0,
            Valid: true,
            Filtered: false
          };
        }

        if (isEditMode && oDetail.RowId > 0) {
          oDetail.DataState.DBAction = 2;
        } else if (!isEditMode) {
          oDetail.DataState.DBAction = 0;
        }
      });
    }

    if (Array.isArray(oGbThis.oDataEntity.lrDetails)) {

      const totalQty = oGbThis.oDataEntity.lrDetails.filter((oDetail: any) =>oDetail && (!oDetail.DataState || oDetail.DataState.DBAction !== 3))
        .reduce((total: number, oDetail: any) => {
          const qty = Number(oDetail.ItemQty || 0);
          return total + (isNaN(qty) ? 0 : qty);
        }, 0);

      if (!oGbThis.oDataEntity.lrHead) {
        oGbThis.oDataEntity.lrHead = {};
      }

      oGbThis.oDataEntity.lrHead.TotalQty = totalQty;

      console.log('Calculated TotalQty:', totalQty);
      console.log('LR Head TotalQty before save:', oGbThis.oDataEntity.lrHead.TotalQty);
    }
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    console.log('save lr', oGbThis.oDataEntity.lrHead);
    console.log('save detail', oGbThis.oDataEntity.lrDetails);
    console.log('save lr', oGbThis.oDataEntity);
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      // A failed Save & Print must not leave the print request armed: the next
      // plain Save would otherwise print instead of confirming.
      oGbThis.lSaveForPrint = false;
      oGbThis.lSaveForDwbPrint = false;

      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: `Please select ${invalidField}.`,
        buttons: ['OK']
      });

      await alertEl.present();
      return;
    }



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
            oGbThis.lSaveForDwbPrint = false;
          }
        },
        {
          text: 'Yes',
          handler: () => {
            oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
              (oApiResponse: any) => {
                if (oApiResponse.Result < 0) {
                  oGbThis.lSaveForPrint = false;
                  oGbThis.lSaveForDwbPrint = false;
                  console.error(oApiResponse.ErrorMsg);
                  oGbThis.oComboDialogService.openInfoDialog(MsgType.Error, '', oApiResponse.ErrorMsg, ['ok']);
                } else {
                  console.log("datapass", oApiResponse);
                  oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
                  sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
                  if (oGbThis.lSaveForDwbPrint) {
                    oGbThis.lSaveForDwbPrint = false;
                    oGbThis.showDwbPreview();
                  } else if (oGbThis.lSaveForPrint) {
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
                    oGbThis.router.navigateByUrl('/domain/short-gclist', { replaceUrl: true });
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
        if (oApiResponse.Result != 1) {
          console.log('DataOutPackets:', oApiResponse.ErrorMsg);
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
              oGbThis.router.navigate(['/domain/short-gclist']);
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
    const quantity = Number(oGbThis.oLRDetailEmptyRecord?.ItemQty);
    if (!Number.isFinite(quantity) || quantity <= 0) {
      return 'Quantity';
    }

    const weight = Number(oGbThis.oLRDetailEmptyRecord?.ItemActualWeight);
    if (!Number.isFinite(weight) || weight <= 0) {
      return 'Weight';
    }

    const requiredFields = [
      // { textValue: oGbThis.oDataEntity?.lrHead?.PayableBy?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.PayableBy?.Code, name: 'Payable By' },
      //{ textValue: oGbThis.oDataEntity?.lrHead?.LrType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.LrType?.Code, name: 'GC Type' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.Consignor?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.Consignor?.Code, name: 'Consignor' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.CollectionArea?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.CollectionArea?.Code, name: 'From Location' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.Consignee?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.Consignee?.Code, name: 'Consignee' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.DeliveryArea?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.DeliveryArea?.Code, name: 'To Location' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.DeliveryType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.DeliveryType?.Code, name: 'Delivery Type' },
      { textValue: oGbThis.oDataEntity?.lrHead?.ToBranch?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.ToBranch?.Code, name: 'To Branch' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.ModeOfPayment?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.ModeOfPayment?.Code, name: 'Payment Mode' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.Customer?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.Customer?.Code, name: 'Customer' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.CollectionType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.CollectionType?.Code, name: 'Collection Type' },
      //{ textValue: oGbThis.oDataEntity?.lrHead?.VehicleType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.VehicleType?.Code, name: 'Vehicle Type' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.CCType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.CCType?.Code, name: 'CC Type' },
      //  { textValue: oGbThis.oDataEntity?.lrHead?.TransportMode?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.TransportMode?.Code, name: 'Transport Mode' },
      //  { textValue: oGbThis.oDataEntity?.lrHead?.PaymentType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.PaymentType?.Code, name: 'Billing Type' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.Location?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.Location?.Code, name: 'Location' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.BusinessUnit?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.BusinessUnit?.Code, name: 'Customer Business Units' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.MovementType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.MovementType?.Code, name: 'Movement Type' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.FromBranch?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.FromBranch?.Code, name: 'From Branch' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.LrType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.LrType?.Code, name: 'Service Type' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.TarrifType?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.TarrifType?.Code, name: 'Tariff Type' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.TransportMode?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.TransportMode?.Code, name: 'Transport Mode' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.CollectionAddress?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.CollectionAddress?.Code, name: 'Collection Address' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.DeliveryAddress?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.DeliveryAddress?.Code, name: 'Delivery Address' },
      // { textValue: oGbThis.oDataEntity?.lrHead?.ExpectedCollectionDate, codeValue: null, name: 'Expected Collection Date' },
      //{ textValue: oGbThis.oDataEntity?.lrHead?.ReportingDate, codeValue: null, name: 'Expected Delivery Date' }
      //{ textValue: oGbThis.oDataEntity?.lrHead?.CreationDate, codeValue: null, name: 'Creation Date' },
    ];

    // Check required fields
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      // Check for empty or invalid text fields
      if (textValue === null || textValue.trim() === '' || textValue.trim() === 'Please select') {
        return name; // Return the first invalid text field name
      }

      // Check for invalid code fields (e.g., -1 or 0)
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name; // Return the first invalid code field name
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

    // // Validate lrDetails for at least one valid record
    // const hasValidRecord = Array.isArray(oGbThis.oDataEntity.lrDetails) &&
    //   oGbThis.oDataEntity.lrDetails.some((record: any) => record.DataState.DBAction !== 3);

    // if (!hasValidRecord) {
    //   return 'At least one valid record is required in the details list.'; // Return the issue with lrDetails
    // }

    // If all validations pass, return null
    return null;
  }
  ValidationsForDetails(): string | null {
    const requiredFields = [
      { value: oGbThis.oLRDetailEmptyRecord?.ItemType?.Code, name: 'Items Type' },
      //{ value: oGbThis.oLRDetailEmptyRecord?.PackingType?.Code, name: 'Packing Type' },
      // { value: oGbThis.oLRDetailEmptyRecord?.GeneralUnits?.Code, name: 'Units Type' },
      //{ value: oGbThis.oLRDetailEmptyRecord?.ItemDescription, name: 'Part Description' },
      //{ value: oGbThis.oLRDetailEmptyRecord?.Pieces, name: 'Part Qty', isNumeric: true, minValue: 1 },
      // { value: oGbThis.oLRDetailEmptyRecord?.PackingType?.Code, name: 'Packaging Type', isNumeric: true, minValue: 1 },
      { value: oGbThis.oLRDetailEmptyRecord?.ItemQty, name: 'Quantity', isNumeric: true, minValue: 1 },
      { value: oGbThis.oLRDetailEmptyRecord?.ItemActualWeight, name: 'Weight', isNumeric: true, minValue: 1 },
      //{ value: oGbThis.oLRDetailEmptyRecord?.ItemChargedWeight, name: 'Charged Weight', isNumeric: true, minValue: 1 },
      //{ value: oGbThis.oLRDetailEmptyRecord?.InvoiceNo, name: 'InvoiceNo', isNumeric: false, minValue: 1 },
      //{ value: oGbThis.oLRDetailEmptyRecord?.InvoiceAmount, name: 'Invoice Amount', isNumeric: true, minValue: 1 },
    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { value, name, isNumeric, minValue } = field;

      if (value === null || value === undefined || value === '' || value === '-1') {
        consolidatedMessage += `${name}, `;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0))) {
        consolidatedMessage += `${name}, `;
      }
    }
    // Charged weight must be >= actual weight, compared as numbers (the inputs give strings).
    if (oGbThis.isChargedBelowActual(oGbThis.oLRDetailEmptyRecord)) {
      consolidatedMessage += 'Charged Weight should be greater than or equal to Actual Weight, ';
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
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
    // The LR statuses are shared with CN ('CN Initiated'); show them as GC here.
    return gcStatusText(oGbThis?.oDataEntity?.lrHead?.OperationalStatus?.Text) || 'GC Initiated';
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

  get chargeCount(): number {
    return (oGbThis?.oDataEntity?.lrCharges || []).filter((charge: any) => Number(charge?.Amount) > 0).length;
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
  /** Last weight seen, so charged weight can follow it (same rule as the CN page). */
  private lastActualWeight: number | null = null;

  /** Weights come from text inputs as strings; compare them as numbers. */
  private toWeight(value: any): number | null {
    if (value === null || value === undefined || String(value).trim() === '') { return null; }
    const n = Number(value);
    return Number.isFinite(n) ? n : null;
  }

  /** Charged weight may never be below the weight (an empty charged weight counts as 0). */
  isChargedBelowActual(record: any): boolean {
    const actual = this.toWeight(record?.ItemActualWeight);
    if (actual === null || actual <= 0) { return false; }
    return (this.toWeight(record?.ItemChargedWeight) ?? 0) < actual;
  }

  /** Charged weight follows Weight while it is empty or still equal to the previous weight;
   *  a larger charged weight the user typed stays. */
  onActualWeightChanged(): void {
    const record = oGbThis.oLRDetailEmptyRecord;
    if (!record) { return; }
    const charged = oGbThis.toWeight(record.ItemChargedWeight);
    if (charged === null || charged === oGbThis.lastActualWeight) { record.ItemChargedWeight = record.ItemActualWeight; }
    oGbThis.lastActualWeight = oGbThis.toWeight(record.ItemActualWeight);
  }

  onWeightChanged(newWeight: number): void {
    oGbThis.oLRDetailEmptyRecord.ItemChargedWeight = newWeight;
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
    oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
    const result = oGbThis.getAppElm('Boxes', 'PACKAGING_TYPES');
    if (result) {
      oGbThis.oLRDetailEmptyRecord.PackingType = { Code: result.Code, Text: result.Text };
    }
  }
  closeModal() {
    oGbThis.isModalVisible = false;
  }
  cancelopenModal() {
    oGbThis.isCancelModalVisible = true;

  }
  closeCancelModal() {
    this.isCancelModalVisible = false;
  }
  goBack() {
    this.router.navigate(['/domain/short-gclist']); // navigate back to view list
  }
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
                oGbThis.filteredVehicle = suggestions;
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
      case 'VehicleNo': oGbThis.filteredVehicle = []; break;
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
        oGbThis.oDataEntity.lrHead.FromBranch = { Code: suggestion.Branch_code, Text: suggestion.Branch_Text };

        oGbThis.filteredConsignors = [];
        break;

      case 'Consignee':
        oGbThis.oDataEntity.lrHead.Consignee = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };

        oGbThis.oDataEntity.lrHead.DeliveryAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
        oGbThis.oDataEntity.lrHead.DeliveryArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
        oGbThis.oDataEntity.lrHead.ToBranch = { Code: suggestion.Branch_code, Text: suggestion.Branch_Text };

        oGbThis.filteredConsignees = [];
        break;


      case 'VehicleNo':
        oGbThis.oDataEntity.lrHead.VehicleNo = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        // oGbThis.oDataEntity.lrHead.VehicleNo.Code = aSelectedRecords[0].Code;
        // oGbThis.oDataEntity.lrHead.VehicleNo.Text = aSelectedRecords[0].Text;


        oGbThis.filteredVehicle = [];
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
        oGbThis.oDataEntity.lrHead.VehicleType = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredVehicleType = [];
        break;
    }
  }

  async connectPrinter(): Promise<void> {
    try {
      this.isPrinterBusy = true;
      const printerName = await this.tscPrinterService.connect();
      await this.showAlert('Connected', `Connected to: ${printerName}`);
    } catch (error: any) {
      await this.showAlert('Connection Failed', error?.message || 'Could not connect to printer.');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  async disconnectPrinter(): Promise<void> {
    try {
      this.isPrinterBusy = true;
      await this.tscPrinterService.disconnect();
      await this.showAlert('Disconnected', 'Printer disconnected.');
    } catch (error: any) {
      await this.showAlert('Disconnect Failed', error?.message || 'Could not disconnect printer.');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  async printRangeStickers(): Promise<void> {
    const from = Number(oGbThis.printRangeFrom);
    const to = Number(oGbThis.printRangeTo);
    const total = Number(oGbThis.oDataEntity?.lrHead?.TotalQty || 0);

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
          { cnNo: sticker.lrNo, origin: sticker.origin, destination: sticker.destination, noOfBox: sticker.totalBoxes, qrText: sticker.qrText, copyLabel: sticker.copyLabel } as CnStickerData,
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

  // async printSticker(): Promise<void> {
  //   if (!this.tscPrinterService.isConnected) {
  //     await this.showAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
  //     return;
  //   }

  //   try {
  //     this.isPrinterBusy = true;
  //     await this.tscPrinterService.printManualLabel(this.stickerData);
  //     await this.showAlert('Printed', 'Sticker sent to printer.');
  //   } catch (error: any) {
  //     await this.showAlert('Print Failed', error?.message || 'Could not print sticker.');
  //   } finally {
  //     this.isPrinterBusy = false;
  //   }
  // }

  // async testPrint(): Promise<void> {
  //   if (!this.tscPrinterService.isConnected) {
  //     await this.showAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
  //     return;
  //   }

  //   try {
  //     this.isPrinterBusy = true;
  //     await this.tscPrinterService.testPrint();
  //     await this.showAlert('Test Printed', 'Test sticker sent to printer.');
  //   } catch (error: any) {
  //     await this.showAlert('Test Print Failed', error?.message || 'Could not send test print.');
  //   } finally {
  //     this.isPrinterBusy = false;
  //   }
  // }

  //  private getEmptyStickerData(): LrPrintForm {
  //   return {
  //     lrNo: '',
  //     origin: '',
  //     destination: '',
  //     noOfBox: null,
  //     printDate: new Date().toISOString().slice(0, 10),
  //   };
  // }

  private async showAlert(header: string, message: string): Promise<void> {
    const alert = await this.alertController.create({
      header,
      message,
      buttons: ['OK'],
    });
    await alert.present();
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
