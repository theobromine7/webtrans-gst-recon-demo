import {PackageQuantityComponent} from 'src/framework/scannerServices/package-quantity.component';
import {ClientConfigService} from 'src/framework/core/client-config.service';
import { AppDateTimePipe } from 'src/app/shared/date-time';
import { PrintMenuButtonComponent, PrintMenuOption } from 'src/app/shared/print-menu-button.component';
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
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
    IonToggle, IonChip, IonFooter, IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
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
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';
interface GdmSummaryRecord {
    GCCount: number,
    Quantity: number,
    Weight: number,
    Amount: number
}
interface ScannedGcNo {
    Filtered: boolean,
    GcNo: string,
    Index: number
}
interface VehicleMaster {
    RowId: number,
    RtoNo: String,
    VehicleType: ObjectReference,
    VehicleNature: ObjectReference,
    VehicleVendor: ObjectReference,
    ValidationMsg: string,
    RcNo: string
    PanNo: string
}
interface Summary {
    payType: string;
    dktCount: number;
    quantity: number;
    weight: number;
    amount: number;
}
let sGbComponentId = 'LGT_GDM';   // Gdm Entry and View list both
let oGbThis: any = null;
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
const VEHICLE_MASTER_VALUE: VehicleMaster = {
    RowId: 0,
    RtoNo: "",
    VehicleType: { "Code": "-1", "Text": "" },
    VehicleNature: { "Code": "-1", "Text": "" },
    VehicleVendor: { "Code": "-1", "Text": "" },
    RcNo: "",
    PanNo: "",
    ValidationMsg: ""
};
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };
@Component({
    selector: 'app-gdmentry',
    templateUrl: './gdmentry.page.html',
    styleUrls: ['./gdmentry.page.scss'],
    standalone: true,
    imports: [PackageQuantityComponent,AppDateTimePipe, PrintMenuButtonComponent, IonMenuButton, EntryHeaderCardComponent, EntryActionBarComponent, LookupFieldComponent, IonFooter, PackageScanPanelComponent,IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
        , IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
        FormsModule, IonCard, IonCardContent, IonToggle],
})
export class GdmentryPage implements OnInit {
  /** One print type: the top-right printer icon prints it directly. */
  readonly printOptions: PrintMenuOption[] = [
    { label: 'GDM print', icon: 'document-text-outline', tone: 'blue', action: () => this.gdmPrint('') },
  ];
  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;
    vehicleEntryContainer!: ViewContainerRef;
    vehicleEntryComponentRef!: ComponentRef<VehiclePage>;
    @HostListener('paste', ['$event'])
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
        private oRouter: Router,
    ) {
        addIcons({gridOutline,albumsOutline,saveOutline,cameraOutline,barcodeOutline,printOutline,listOutline, closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });
    }
    // @ViewChildren('ToBranch,ToCity,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType,btnSelectGcListAvailableForGdm,btnselectLSForGdm,ToControlBranch,SingleGcNoToAdd,MVehicleType,MVehicleVendor,DriverMaster', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
    // @ViewChild('ScannedGcNo') ScannedGcNoElement: ElementRef;
    // @ViewChild('divWithoutScanner') oDivWithoutScanner: ElementRef;
    // @ViewChild('dlgAddNewVehicle') oVehicleDialog: ElementRef;
    // @ViewChild('MRtoNo') oMRtoNo: ElementRef;
    sDebugInfo: string = '';
    sUxMsg: string = '';
    //IsAdmin:boolean=false;
    sUxMsgMode: string = '';
    // lPageDataLoaded: Promise<boolean>;
    lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
    nComboSetupStage: number = 0;
    // oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    lDirectPrintNewGdm: boolean = true;
    nPendingGdmCount = 0;
    nPendingSettlementCount = 0;
    nGbEntityRowId: any = -1;
    // All local data model to manage filtering GC on controlling branch
    oToControllingBranch: ObjectReference = EMPTY_OBJECTREF_DATA;
    aReportingBranches: ObjectReference[] = [];
    // All local data model to manage handy scan GC adding
    lIsGcAddingWithScanner: boolean = false;
    sScannedGcNo: string = '';        // To capture scanned GC no
    aScannedGcNo: ScannedGcNo[] = []; // [{ "Filtered": true, "GcNo": "", "Index": -1 }];
 private packageScanner=inject(ScannerService);
 private clientConfig=inject(ClientConfigService);
 scanCount=scanCount;
 scan=new PackageScanController({saveConfirmation:'api',
  serviceUrl:()=>this.clientConfig.apiUrl,
  module:'GDM',head:'gdmHead',details:'gdmScreenDetail',
  entity:()=>this.oGdmDataEntity,setEntity:entity=>this.oGdmDataEntity=entity,
  context:()=>({variables:this.oAppVariables,lists:this.oAppDataLists,empty:this.oGdmDetailEmptyRecord,controllingBranch:this.oToControllingBranch,reportingBranches:this.aReportingBranches,lhs:this.aLhsNoToLink,selectedLs:this.sSelectedLsRowIds}),
  setContext:context=>{this.oAppVariables=context?.variables||{};this.oAppDataLists=context?.lists||{};this.oGdmDetailEmptyRecord=context?.empty||{};this.oToControllingBranch=context?.controllingBranch||EMPTY_OBJECTREF_DATA;this.aReportingBranches=context?.reportingBranches||[];this.aLhsNoToLink=context?.lhs||[];this.sSelectedLsRowIds=context?.selectedLs||[];},
  session:()=>this.oLogisticSessionData,record:()=>sGbEntityRowId,setRecord:id=>sGbEntityRowId=id,newDraftToken:()=>this.oActivatedRoute.snapshot.queryParamMap.get('ScanDraftId'),
  quantityValidationEnabled:()=>String(this.oAppVariables?.['LGT_IS_SCANN_VALIDATION_GDM']??'1').trim()==='1',
  editable:()=>!this.oGdmDataEntity?.gdmHead?.IsDisableModify,
  mark:row=>this.oRafaiOrmWrapper.markDataRecordAsUpdated(row),
  lookup:lr=>this.lookupScanCn(lr),
  reload:()=>this.getGdmEntryPageData()
 },this.packageScanner,this.dialog,this.ngZone);
 ionViewWillLeave(){this.scan.leave();}
 ionViewDidEnter(){if(!this.scan.ready&&this.scan.key){if(this.scan.restore())this.lPageDataLoaded=Promise.resolve(true);}}
 ngOnDestroy(){this.scan.leave();}
 getPendingScanQty(detail:any):number{return remainingQty(detail);}
 get scanRows(){return this.scan.sortedRows;}
    sFilterGcBy: string = "";
    sSearchGcInGdmTable: string = "";
    //sSelectedLsRowId: number = -1;
    sSelectedLsRowIds: number[] = [];
    /* Each page will have these data sets by sure just change 'oGdmDataEntity' to 'o<componentid>DataEntity' */
    oGdmDataEntity: any = {};
    oGdmDetailEmptyRecord: any = {};
    oAppVariables: any = {};
    oAppDataLists: any = {};
    lIsGdmTypeDisabled: boolean = false;
    oGdmSummary: any = { "TBB": {}, "TO_PAY": {}, "PAID": {}, "TOTAL": {} };
    aLhsNoToLink: ObjectReference[] = [{ "Code": "-1", "Text": "Lhs No Not Found" }];
    oVehicleMaster: VehicleMaster = VEHICLE_MASTER_VALUE;
    // oSummary: Summary[];
    isModalVisible: boolean = false;
    isCancelModalVisible: boolean = false;
    isEnabled: boolean = false;
    isScanning: boolean = false;
    gdmSearchModel: any = { Code: '', Text: '' };
    isCardView = true;
    /*
      *** Section 1 - Angular component ngOnInit() i.e. initialize of component: three tasks to be managed here ***
        (a) get page data then (b) get entity data by row id (c) complete promise 'lPageDataLoaded'
      At end of this steps all model data to render HTML is available and next in flow is combo & dialog initialization
    */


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

    async ngOnInit(): Promise<void> {
        oGbThis = this;

        oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
            if(oGbThis.scan.ready)oGbThis.scan.leave();
            sGbEntityRowId = params['EntityRowId'];
            oGbThis.nGbEntityRowId = parseInt(sGbEntityRowId)
            sGbLegacySessionId = params['LegacySessionId'];
            oGbThis.GetPreviousDayPendingGDMforLHScount();
            oGbThis.CheckPreviousDayUnsettledCashEntry();
            oGbThis.getGdmEntryPageData();
            //oGbThis.IsAdmin=oGbThis.oLogisticSessionData.LoginUserAccessClass.Text=='Admin';
        });

    }
    IsAdmin(): boolean {
        let sAdminAccessClass: string = oGbThis.oAppVariables['LGT_LHS_ADMIN_ACCESS_CLASS'];
        let lRetValue: boolean = ((sAdminAccessClass.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code))
        );
        return lRetValue;
    }

    getGdmEntryPageData(): void {
        if(this.scan.restore()){ManageGdmTypeState.setup();ManageGdmSummary.setupPayTypeRowIdValues(this.oAppDataLists['LR_PAYMENT_TYPES']);ManageGdmSummary.refreshGdmSummaryData();this.setupGdmEnableDisableDataMatrix();this.lPageDataLoaded=Promise.resolve(true);return;}
        let lReadyToCallApi = false, sContext = 'getGdmEntryPageData';
        let oDataInPackets: any = {
            "AppVariableNames": "LGT_IS_LS_ENABLE,LGT_IS_SCANN_VALIDATION_GDM,MAX_ITEM_IN_GDM,LGT_LHS_ADMIN_ACCESS_CLASS,LGT_GDM_NUM_SCHEME_PADSIZE,IsLHSInGDMCompulsory,LGT_GDM_PRINT_URL,ISALLOWROUTEFILECONFIGURATION,GDM-LOCK-IN-TRANSIT-VEHICLE,CHECKGDM_EWAYBILL",
            "AppListRefNames": "LR_PAYMENT_TYPES,GDM_STATE,GDM_OPS_STATUS,VEHICLE_OWNER_TYPE,VASULI_MEMO_TYPE,GDM_TYPE",
            "EntityRowId": sGbEntityRowId
        };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            let lIsNewEntity: boolean = false, sLoadMsg: string = '';
            let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
            oGbThis.oLogisticSessionData = oRefinedSessionData;
            oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
            oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
            oGbThis.oGdmDataEntity = JSON.parse(oApiResponse.DataOutPackets["GdmDataEntity"]);
            console.log("oAppDataLists", oGbThis.oAppDataLists)
            console.log("oGdmDataEntity", oGbThis.oGdmDataEntity)
            const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oGdmDataEntity.gdmHead.CreatedDate);
            oGbThis.oGdmDataEntity.gdmHead.CreatedDate = fullDateTime.substring(0, 16);
            oGbThis.oGdmDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["GdmDetailEmptyRecord"]);
            if (sGbEntityRowId > '0') {
                ManageLinkLhsNo.getLhsNoForGdm();
            }
            oGbThis.lPageDataLoaded = Promise.resolve(true);
            ManageGdmTypeState.setup();
            ManageGdmSummary.setupPayTypeRowIdValues(oGbThis.oAppDataLists["LR_PAYMENT_TYPES"]);
            ManageGdmSummary.refreshGdmSummaryData();
            lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead);
            sLoadMsg = (lIsNewEntity) ? "Please enter GDM data to create new GDM entry" : "Existing GDM data loaded on page";
            // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
            oGbThis.setupGdmEnableDisableDataMatrix();
            oGbThis.scan.loaded();
        });
    }

    /*
      *** Section 2 - All combo and dialogs on page to be setup  ***
    */
    ngAfterViewInit() {
        console.log('from ngAfterViewInit()');
    }

    // ngAfterViewChecked() {
    //   oGbThis = this;

    //   if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
    //     console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
    //     oGbThis.nComboSetupStage = 1;
    //     //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
    //     oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
    //       oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    //     //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');
    //   }
    // }

    comboDialogSetupDoneCallBack(): void {
        let sLoadMsg: string = '';

        oGbThis.nComboSetupStage = 2;
        ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
        $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
        $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead)) {
            sLoadMsg = "Please enter data to create new GDM entry";
        } else if (oGbThis.oGdmDataEntity.gdmHead.IsDisableModify) {
            sLoadMsg = "Selected GDM is Link to GDM or closed, loaded data cannot be modified and saved";
        } else {
            sLoadMsg = "Selected GDM is open, loaded data can be modified and saved";
        }
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    }

    comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
        let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

        switch (oSearchDataSpec.ConfigId) {
            case 'SelectGdmToBranch':
                oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
                break;

            // 'sControllingBranchRowId' parameter is just SP not to throw error in RWF call this is not used
            case 'SelectGdmToControllingBranch':
                oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
                oSearchDataSpec.CustomSearchParms['sContext'] = 'RWF';
                oSearchDataSpec.CustomSearchParms['sControllingBranchRowId'] = '-1';
                break;


            case 'SelectGdmVehicle':
                oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
                oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
                break;

            case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor':
                oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
                oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
                break;

            case 'SelectGcListAvailableForGdm': case 'SelectGcListAvailableForGdmCombo':
                oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
                oSearchDataSpec.CustomSearchParms['sGdmFromBranchRowId'] = oSessionData.LoginBranch.Code;
                oSearchDataSpec.CustomSearchParms['sGdmToBranchRowId'] = oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code;
                oSearchDataSpec.CustomSearchParms['sGdmTypeRefText'] = ManageGdmTypeState.CodeWiseRefText[oGbThis.oGdmDataEntity.gdmHead.GdmType.Code];
                oSearchDataSpec.CustomSearchParms['sScannedGcNos'] = '';
                oSearchDataSpec.CustomSearchParms['sReportingBranchRowIds'] = ManageControllingBranchFilter.getReportingBranchRowIds();
                oSearchDataSpec.ExcludeRowIds = ManageGdmGcDataActions.getExistingGdmGcRowIds();
                if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectGcListAvailableForGdmCombo')) {
                    oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
                }
                oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
                break;

            case 'selectLSForGdm':
                oSearchDataSpec.CustomSearchParms['sLoginBranch'] = oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code;
                oSearchDataSpec.CustomSearchParms['vehiclerowid'] = oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Code;
                break;

            case 'SelectDriverMasterName':
                // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.grnHead.Supplier.Code;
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
            case 'SelectGdmToBranch':
                oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.ToBranch.Text = aSelectedRecords[0].Text;
                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.ToBranch);
                sComboTargetId = 'ToBranch';
                break;

            case 'SelectGdmToControllingBranch':
                oGbThis.oToControllingBranch.Code = aSelectedRecords[0].Code;
                oGbThis.oToControllingBranch.Text = aSelectedRecords[0].Text;
                ManageControllingBranchFilter.getReportingBranchesForSelectingGcs(aSelectedRecords[0].Code);
                break;

            case 'SelectGdmToCity':
                oGbThis.oGdmDataEntity.gdmHead.ToCity.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.ToCity.Text = aSelectedRecords[0].Text;
                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.ToCity);
                break;

            case 'SelectGdmVehicle':
                oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

                oGbThis.oGdmDataEntity.gdmHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;

                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

                oGbThis.oGdmDataEntity.gdmHead.VehicleNature.Code = aSelectedRecords[0].VehicleNature_Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleNature.Text = aSelectedRecords[0].VehicleNature_Text;

                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.VehicleType);

                oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');
                ManageLinkLhsNo.getLhsNoForGdm(aSelectedRecords[0].VehicleStatus_Text);

                break;

            case 'SelectCommonVehicleVendor':
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor.Text = aSelectedRecords[0].Text;

                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.VehicleVendor);
                break;

            case 'SelectCommonVehicleVendor1':
                oGbThis.oVehicleMaster.VehicleVendor.Code = aSelectedRecords[0].Code;
                oGbThis.oVehicleMaster.VehicleVendor.Text = aSelectedRecords[0].Text;
                break;

            case 'SelectCommonVehicleType':
                oGbThis.oGdmDataEntity.gdmHead.VehicleType.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleType.Text = aSelectedRecords[0].Text;

                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.VehicleType);
                break;

            case 'SelectCommonVehicleType1':
                oGbThis.oVehicleMaster.VehicleType.Code = aSelectedRecords[0].Code;
                oGbThis.oVehicleMaster.VehicleType.Text = aSelectedRecords[0].Text;
                break;

            case 'SelectCommonContactLoader':
                oGbThis.oGdmDataEntity.gdmHead.Loader.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.Loader.Text = aSelectedRecords[0].Text;

                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.Loader);
                break;

            case 'SelectCommonContactSupervisor':
                oGbThis.oGdmDataEntity.gdmHead.Supervisor.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.Supervisor.Text = aSelectedRecords[0].Text;

                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.Supervisor);
                break;

            case 'SelectGcListAvailableForGdm': case 'SelectGcListAvailableForGdmCombo':
                console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
                if (ManageGdmGcDataActions.isAllowGcsToAddInNewMode()) {
                    ManageGdmGcDataActions.addSelectedGcsToGdmEntity(aSelectedRecords, oSearchDataMode);
                }
                lHeaderFieldChanged = false;
                break;


            // case 'selectLSForGdm':
            //   if (aSelectedRecords && aSelectedRecords.length > 0) {
            //     oGbThis.sSelectedLsRowId = Number(aSelectedRecords[0].Code);
            //     oGbThis.FetchLrFromLs(oGbThis.sSelectedLsRowId);
            //   }
            //   break;
            case 'selectLSForGdm':

                if (aSelectedRecords && aSelectedRecords.length > 0) {

                    // 🔹 collect all selected LS row ids
                    oGbThis.sSelectedLsRowIds = aSelectedRecords
                        .map(r => Number(r.Code))
                        .filter(id => !isNaN(id));

                    // 🔹 pass array
                    oGbThis.FetchLrFromLs(oGbThis.sSelectedLsRowIds);
                }

                break;



            case 'SelectDriverMasterName':
                oGbThis.oGdmDataEntity.gdmHead.DriverMaster.Code = aSelectedRecords[0].Code;
                oGbThis.oGdmDataEntity.gdmHead.DriverMaster.Text = aSelectedRecords[0].Text;

                // ✅ Assign VehicleCellNo directly (normal input)
                oGbThis.oGdmDataEntity.gdmHead.VehicleCellNo = aSelectedRecords[0].VehicleCellNo;

                console.log('DriverMaster Selected Data:', oGbThis.oGdmDataEntity.gdmHead);

                sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.DriverMaster);
                sComboTargetId = 'DriverMaster';
                break;

            default:
        }

        /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
        if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
        oGbThis.addDebugInfo(sShowInDebug);
    }

    /*
      *** Section 3 - All UI handlers  ***
    */
    onIsGcAddWithScannerClick(oEvent: any) {
        oGbThis.sDisplayOff = oGbThis.lIsGcAddingWithScanner ? 'gdm-div-display-off' : '';
    }

    onGcAddByScan(oEvent: any) {
        let oScannedGcNo: ScannedGcNo = { "Filtered": true, "GcNo": oGbThis.sScannedGcNo, "Index": 0 },
            nNextScanIndex: number = oGbThis.aScannedGcNo.length, aSortedGcList: ScannedGcNo[] = [];
        oGbThis.ScannedGcNoElement.nativeElement.focus();

        if (ManageGcScanFlow.canScannedGcAddedToList(oGbThis.sScannedGcNo)) {
            oScannedGcNo.Index = nNextScanIndex;
            oGbThis.aScannedGcNo.push(oScannedGcNo);

            aSortedGcList = oGbThis.aScannedGcNo.sort((a: ScannedGcNo, b: ScannedGcNo) => b.Index - a.Index);
            oGbThis.aScannedGcNo = aSortedGcList;
        } else {
            ManageMsgPanel.showScreenMessage('error', "Gc No '{0}' already exists in Scanned GC list or GDM details".replace("{0}", oGbThis.sScannedGcNo), oGbThis);
        }
        oGbThis.sScannedGcNo = '';
    }

    FetchLrFromLs(lsRowIds: number[]): void {

        if (!lsRowIds || lsRowIds.length === 0) {
            return;
        }

        // 🔹 convert array → CSV
        const lsRowIdCsv = lsRowIds.join(',');

        let oInputParms: any = {
            nLsRowId: lsRowIdCsv
        };

        let oDataInPackets: any = {
            ProcedureName: "lgt_sp_AvaillablrLR_from_LSForGdm",
            Parms: JSON.stringify(oInputParms),
            SendSessionData: "true"
        };

        oGbThis.oRestApiService.getPostApiResponse(
            'LGT_TOOLS',
            "executesp",
            oDataInPackets,
            true,
            (oApiResponse: any) => {
                const result = oApiResponse.oDataOutPackets?.Result1 || [];
                console.log("Result", result);
                oGbThis.bindLrToDetails(result);
            }
        );
    }

    bindLrToDetails1(aSelectedRecords: any[]): void {

        aSelectedRecords.forEach(oSelectedLr => {

            let oNewGdmDetailEmptyRecord: any =
                JSON.parse(JSON.stringify(oGbThis.oGdmDetailEmptyRecord));

            oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
            oNewGdmDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
            oNewGdmDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
            oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
            oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
            oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
            oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
            oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
            oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
            oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
            oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
            oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
            oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
            oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;

            oNewGdmDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
            oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;

            oNewGdmDetailEmptyRecord.DirectDelivery = false;

            oGbThis.oGdmDataEntity.gdmScreenDetail.push(oNewGdmDetailEmptyRecord);
        });

        ManageControllingBranchFilter.resetControllingBranchFilter();
        oGbThis.oGdmDataEntity.gdmHead.SingleGcNoToAdd = { Code: "-1", Text: "" };
        oGbThis.oComboDialogService.clearComboTexts("SingleGcNoToAdd");

        ManageGdmSummary.refreshGdmSummaryData();
        ManageGdmTypeState.manageGdmTypeState('new GCs added');
    }
    bindLrToDetails2(aSelectedRecords: any[]): void {

        aSelectedRecords.forEach(oSelectedLr => {

            // 🔴 DUPLICATE CHECK (LR already added?)
            const alreadyExists = oGbThis.oGdmDataEntity.gdmScreenDetail
                .some((d: any) =>
                    d.DispatchedLr?.Code === oSelectedLr.Code
                );

            // ⛔ Skip duplicate LR
            if (alreadyExists) {
                return;
            }

            // ✅ Create new record
            let oNewGdmDetailEmptyRecord: any =
                JSON.parse(JSON.stringify(oGbThis.oGdmDetailEmptyRecord));

            oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
            oNewGdmDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
            oNewGdmDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
            oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
            oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
            oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
            oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
            oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
            oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
            oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
            oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
            oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
            oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
            oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;

            oNewGdmDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
            oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;

            oNewGdmDetailEmptyRecord.DirectDelivery = false;

            // ✅ Push only unique LR
            oGbThis.oGdmDataEntity.gdmScreenDetail.push(oNewGdmDetailEmptyRecord);
        });

        ManageControllingBranchFilter.resetControllingBranchFilter();
        oGbThis.oGdmDataEntity.gdmHead.SingleGcNoToAdd = { Code: "-1", Text: "" };
        oGbThis.oComboDialogService.clearComboTexts("SingleGcNoToAdd");

        ManageGdmSummary.refreshGdmSummaryData();
        ManageGdmTypeState.manageGdmTypeState('new GCs added');
    }
    bindLrToDetails(aSelectedRecords: any[]): void {

        aSelectedRecords.forEach(oSelectedLr => {

            const selectedCode = String(oSelectedLr.Code);

            // 🔴 DUPLICATE CHECK (TYPE SAFE)
            const alreadyExists = oGbThis.oGdmDataEntity.gdmScreenDetail
                .some((d: any) =>
                    String(d.DispatchedLr?.Code) === selectedCode
                );

            if (alreadyExists) {
                console.warn(`LR already exists : ${oSelectedLr.Text}`);
                return;
            }

            let oNewGdmDetailEmptyRecord: any =
                JSON.parse(JSON.stringify(oGbThis.oGdmDetailEmptyRecord));

            oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
            oNewGdmDetailEmptyRecord.DispatchedLr.Code = selectedCode;
            oNewGdmDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
            oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
            oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
            oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
            oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
            oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
            oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
            oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
            oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
            oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
            oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
            oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;

            oNewGdmDetailEmptyRecord.LrPaymentType.Code = String(oSelectedLr.LrPaymentType_Code);
            oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;

            oNewGdmDetailEmptyRecord.DirectDelivery = false;

            oGbThis.oGdmDataEntity.gdmScreenDetail.push(oNewGdmDetailEmptyRecord);
        });

        ManageControllingBranchFilter.resetControllingBranchFilter();
        oGbThis.oGdmDataEntity.gdmHead.SingleGcNoToAdd = { Code: "-1", Text: "" };
        oGbThis.oComboDialogService.clearComboTexts("SingleGcNoToAdd");

        ManageGdmSummary.refreshGdmSummaryData();
        ManageGdmTypeState.manageGdmTypeState('new GCs added');
    }

    //console.log("Final Details:", oGbThis.oDataEntity.loadingSheetDetail);

    onGcFilterInput(oEvent: any) {
        oGbThis.aScannedGcNo.forEach(function (oScannedGcNo: ScannedGcNo) {
            if (oGbThis.sFilterGcBy.length === 0) {
                oScannedGcNo.Filtered = true;
            } else if (oScannedGcNo.GcNo.indexOf(oGbThis.sFilterGcBy) > -1) {
                oScannedGcNo.Filtered = true;
            } else {
                oScannedGcNo.Filtered = false;
            }
        });
    }

    onAddScannedGcsToGdm(oEvent: any) {
        ManageGcScanFlow.addScannedGcsToGdm();
    }

    removeScannedGcNo(oEvent: any) {
        ManageGcScanFlow.removeScannedGcNo(oEvent.target.id.split('-')[1]);
    }

    onFormChangeEvent(oEvent: any) {
        let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';

        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oGdmDataEntity.gdmHead);
        if (sTargetField === 'GdmType') {
            ManageGdmTypeState.checkAutoPopulateToBranch();
            oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'ToBranch', 'ToBranch');
        } else if (sTargetField === 'ToBranch') {
            oGbThis.isGdmRoutesConfigured();
        }
        ManageGdmTypeState.manageGdmTypeState('onFormChangeEvent() is To Branch changed? ' + oEvent.target.id + ',' + sTargetField);
    }


    onClickRemovedGcNo(oEvent: any) {
        let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;

        ManageGdmGcDataActions.removeSelectedGcFromGdmEntity(sTargetId);
    }

    isGdmRoutesConfigured() {
        let sContext = 'isGdmRoutesConfigured',
            oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData,
            oInputParms: any = {
                "sGdmFromBranchRowId": oSessionData.LoginBranch.Code,
                "sGdmToBranchRowId": oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code
            },
            oDataInPackets: any = { "GdmRoutesParms": JSON.stringify(oInputParms) };

        let lIsGdmRouteCheckingApplicable: boolean = (
            (parseInt(oGbThis.oAppVariables["ISALLOWROUTEFILECONFIGURATION"]) > 0) &&
            (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead)) &&
            (ManageGdmTypeState.CodeWiseRefText[oGbThis.oGdmDataEntity.gdmHead.GdmType.Code] === 'REGULAR_GDM')
        ) ? true : false;

        console.log('isGdmRoutesConfigured() Before API call lIsGdmRouteCheckingApplicable =' + lIsGdmRouteCheckingApplicable);

        /* On vehicle no form change event calls this unconditionally, but if feature is enabled then only API call made else ignored */
        if (lIsGdmRouteCheckingApplicable) {
            oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
                if (oApiResponse.Result < 0) {
                    ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

                } else if (oApiResponse.Result === 1) {
                    ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["GdmRouteStatusMsg"], oGbThis);
                }
            });
        }
    }

    onClickBackToGdmViewList(oEvent: any) {
        let sRoutePath: string = "GdmViewList";

        oGbThis.oRouter.navigate([sRoutePath], {
            queryParams:
                { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
        }
        );
    }

    setupGdmEnableDisableDataMatrix(): void {
        let sNewBtnCondition: string =
            "(oGbThis.oGdmDataEntity.gdmHead.GdmType.Code === '-1') ||" +
            "oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code === '-1' ||" +
            "(oGbThis.oGdmDataEntity.gdmHead.IsDisableModify) ? true : false";

        oGbGdmEnableDisableDataMatrix = {
            "GdmType": new EnableDisableEntry(ControlType.Html,
                "(oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1' && ManageGdmGcDataActions.getNoOfGcsInGdm() > 0) ? true : false"),
            "ToBranch": new EnableDisableEntry(ControlType.TelrikJqCombo,
                "(oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1' && ManageGdmGcDataActions.getNoOfGcsInGdm() > 0) ? true : false"),
            // "ToBranch": new EnableDisableEntry(
            //   ControlType.TelrikJqCombo,
            //   "(oGbThis.oAppVariables?.LGT_IS_LS_ENABLE == '1') ? " +
            //   "(oGbThis.oGdmDataEntity.gdmScreenDetail?.length > 0) : " +
            //   "(oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1' && ManageGdmGcDataActions.getNoOfGcsInGdm() > 0)"
            // ),

            "ToCity": new EnableDisableEntry(ControlType.TelrikJqCombo, "sCurrentGdmType === 'FTL_GDM' ? false : true"),
            "VehicleRtoNo": new EnableDisableEntry(ControlType.TelrikJqCombo,
                "(ManageGdmGcDataActions.isVehicleNoLocked()) ? true : false"),
            "btnSelectGcListAvailableForGdm": new EnableDisableEntry(ControlType.Html, sNewBtnCondition),
            "btnSave": new EnableDisableEntry(ControlType.Html, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "IsGcAddWithScanner": new EnableDisableEntry(ControlType.Html, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "VehicleVendor": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "Supervisor": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "Loader": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "ToControlBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "SingleGcNoToAdd": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "DriverName": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "DriverAmount": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "VehicleCellNo": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "UserWeight": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "Remarks": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),
            "LhsNoToLink": new EnableDisableEntry(ControlType.TelrikJqCombo, "oGbThis.oGdmDataEntity.gdmHead.IsDisableModify"),

            "DirectPrintNewGdm": new EnableDisableEntry(ControlType.Html, "!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead)"),
            "btnPrint": new EnableDisableEntry(ControlType.Html, "oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead)")
        };
    }

    /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
    processGdmEnableDisableDataMatrix(sControlId: string): boolean {
        let lRetValue: boolean = true, oSpecification: EnableDisableEntry = oGbGdmEnableDisableDataMatrix[sControlId],
            lTelrikEnableState: boolean = true, sCurrentGdmType: string = '';
        // if(oGbThis.IsAdmin() &&  oGbThis.oGdmDataEntity.gdmHead.GdmStatus.Text !== 'Closed'){
        //   lRetValue = false;
        // }
        if (!oGbThis.oGdmDataEntity.gdmHead.IsDisableModify) {
            lRetValue = false;
        }
        else {
            if (sControlId === 'ToCity') {
                sCurrentGdmType = UtilityService.getAppDropdownListElementByCode(
                    oGbThis.oAppDataLists,
                    'GDM_TYPE',
                    oGbThis.oGdmDataEntity.gdmHead.GdmType.Code
                ).RefText;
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
        }
        return lRetValue;
    }

    GetPreviousDayPendingGDMforLHScount() {
        let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
            oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
        const oParams = {
            "nLoginBranch": oSessionData.LoginBranch.Code,
        };
        let oDataInPackets: any = {
            "ProcedureName": "lgt_sp_getPreviousDayGdmCountPendingForLhs",
            "SendSessionData": "False",
            "Parms": JSON.stringify(oParams)

        };

        oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
            console.log("Pending GDM Count Response", oApiResponse);
            if (oApiResponse.Result > 0) {
                oGbThis.nPendingGdmCount = oApiResponse.oDataOutPackets.Result1[0].gdm_count;
                console.log("Pending GDM Count", oGbThis.nPendingGdmCount);
            }
            else { oGbThis.nPendingGdmCount = 0; }
        }
        );
    }

    CheckPreviousDayUnsettledCashEntry() {
        let lReadyToCallApi = false, sContext = 'executesp', sComponentIdT = 'LGT_TOOLS',
            oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
        const oParams = {
            "nLoginBranch": oSessionData.LoginBranch.Code,
        };
        let oDataInPackets: any = {
            "ProcedureName": "lgt_sp_GetUnSettledCashInvoiceCount",
            "SendSessionData": "False",
            "Parms": JSON.stringify(oParams)

        };

        oGbThis.oRestApiService.getPostApiResponse(sComponentIdT, sContext, oDataInPackets, true, function (oApiResponse: any) {
            console.log("Challan is pending for final tick for Previous Day", oApiResponse);
            if (oApiResponse.Result > 0) {
                //oGbThis.nPendingDrsCount = oApiResponse.oDataOutPackets.Result1[0].drs_count;
                oGbThis.nPendingSettlementCount = oApiResponse.oDataOutPackets.Result1[0].unsettled_cash_invoice_count;
                console.log("Pending DRS Count", oGbThis.nPendingSettlementCount);
            }
            else { oGbThis.nPendingSettlementCount = 0; }
        }
        );
    }



    resetControllingBranchFilter(oEvent: any) {
        ManageControllingBranchFilter.resetControllingBranchFilter();
        oEvent.preventDefault();
    }

    deleteReportingBranch(oEvent: any) {
        ManageControllingBranchFilter.deleteReportingBranch(oEvent.target.id);
        oEvent.preventDefault();
    }


    async gdmEntrySave(oEvent: any): Promise<void> {
        if(!this.scan.canSave())return;
        let sUserEntryGdmEntityGraph: string = oGbThis.scan.payload(),
            oDataInPackets: any = { "saveGdmEntityGraph": sUserEntryGdmEntityGraph },
            oDataSaveInfo: any = {}, sContext = "saveGdmEntityGraph",
            lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            sValidationsFailedMsg: string = ManageGdmClientValidations.isGdmEntryReadyToSave();
        let oGdmInfoForPrint: any = {};

        if (sValidationsFailedMsg.length > 0) {
            // ManageMsgPanel.showScreenMessage('error', sValidationsFailedMsg, oGbThis);
        } else {
            if (await this.alertController.confirm("Save GDM entry", "Are you sure you want to save this entry?")) {
                if(!this.scan.beginSave())return;
                        oDataInPackets.saveGdmEntityGraph=this.scan.payload();
                oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
                    if(!oGbThis.scan.saveResponse(oApiResponse)&&!(oApiResponse?.Result<0))return;
                    if (oApiResponse.Result < 0) {
                        // ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

                    } else if (lIsNewDataEntity) {
                        oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
                        oGbThis.oGdmDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                        ManageGdmGcDataActions.reloadAllComboData();
                        ManageLinkLhsNo.resetLhsNoListData();
                        console.log('Direct Print', oGbThis.lDirectPrintNewGdm);
                        if (oGbThis.lDirectPrintNewGdm) {
                            oGdmInfoForPrint = { "GdmId": oApiResponse.DataOutPackets["DocEntityId"], "GdmRowId": oApiResponse.DataOutPackets["DocRowId"] };
                            oGbThis.gdmPrint(oApiResponse.DataOutPackets["DocEntityId"]);
                        }

                        // ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);

                    } else {
                        oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
                        oGbThis.oGdmDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                        // ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                    }
                    if(oApiResponse.Result>=0&&oApiResponse.DataOutPackets?.DataEntity)oGbThis.scan.loaded();
                    ManageGdmTypeState.manageGdmTypeState('GDM entry loaded');
                });
            }
        }
    }

    // openVehicleDialog($event: any) {
    //     let oDropDownElementMarketHired: any = UtilityService.getAppDropdownListElementByRefText(oGbThis.oAppDataLists, 'VEHICLE_OWNER_TYPE', 'MARKET_HIRED');
    //     const oOverlayDiv = oGbThis.oRenderer.createElement('div');

    //     oGbThis.oVehicleMaster = JSON.parse(JSON.stringify(VEHICLE_MASTER_VALUE));
    //     oGbThis.oVehicleMaster.VehicleNature.Code = oDropDownElementMarketHired.Code;

    //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oVehicleMaster, 'VehicleVendor,VehicleType', 'MVehicleVendor,MVehicleType');

    //     oGbThis.oRenderer.addClass(oOverlayDiv, 'custom-dialog-overlay');
    //     oGbThis.oRenderer.setAttribute(oOverlayDiv, "data-display", "on");
    //     oGbThis.oRenderer.appendChild(document.body, oOverlayDiv);

    //     oGbThis.oRenderer.setAttribute(oGbThis.oVehicleDialog.nativeElement, "data-display", "on");
    //     $event.preventDefault();
    //     oGbThis.oMRtoNo.nativeElement.focus();
    // }

    // closeVehicleDialog($event: any, sButtonText: string) {
    //   let lInvokeSaveProcess: boolean = false, lRtoNoValid: boolean = false, lAllowClose: boolean = false;
    //     //oVehicleNoPattern: RegExp = new RegExp("^[A-Z][A-Z][0-9][0-9][A-Z][A-Z][0-9][0-9][0-9][0-9]$");

    //   oGbThis.oVehicleMaster.RtoNo = oGbThis.oVehicleMaster.RtoNo.trim().toUpperCase();
    //   /* User clicked save, so want to save vehicle so validate data and allow save only if valid data */
    //   if (sButtonText === 'Save') {
    //     if (
    //       (oGbThis.oVehicleMaster.RtoNo.trim().length < 1) ||
    //       (oGbThis.oVehicleMaster.VehicleType.Code === "-1") ||
    //       (oGbThis.oVehicleMaster.VehicleVendor.Code === "-1")
    //     ) {
    //       oGbThis.oVehicleMaster.ValidationMsg = "Enter values for RTO No, Type and Vendor are mandatory, cannot save new vehicle";
    //       lInvokeSaveProcess = false;
    //     } else {
    //       //lRtoNoValid = oVehicleNoPattern.test(oGbThis.oVehicleMaster.RtoNo);
    //       lRtoNoValid = UtilityService.isVehicleRtoNoValid(oGbThis.oVehicleMaster.RtoNo);
    //       if (lRtoNoValid) {
    //         lInvokeSaveProcess = true;
    //         oGbThis.oVehicleMaster.ValidationMsg = "";
    //       } else {
    //         lInvokeSaveProcess = false;
    //         oGbThis.oVehicleMaster.ValidationMsg = "RTO No value do not conform to vehicle no pattern";
    //       }
    //     }
    //     lAllowClose = (lInvokeSaveProcess) ? true : false;
    //     /* User want to cancel save allow close but do not call save */
    //   } else {
    //     lAllowClose = true;
    //   }

    //   if (lAllowClose) {
    //     oGbThis.oRenderer.setAttribute(oGbThis.oVehicleDialog.nativeElement, "data-display", "off");
    //     $("#dlgAddNewVehicle").attr("data-display", "off");
    //     $(".custom-dialog-overlay").attr("data-display", "off");
    //     $('.custom-dialog-overlay').remove();
    //   }

    //   if (lInvokeSaveProcess) {
    //     oGbThis.saveNewVehicle();
    //   }
    // }
    // closeVehicleDialog($event: any, sButtonText: string) {
    //   let lInvokeSaveProcess: boolean = false, lRtoNoValid: boolean = false, lAllowClose: boolean = false;

    //   oGbThis.oVehicleMaster.RtoNo = oGbThis.oVehicleMaster.RtoNo.trim().toUpperCase();

    //   if (sButtonText === 'Save') {
    //     if (
    //       (oGbThis.oVehicleMaster.RtoNo.trim().length < 1) ||
    //       (oGbThis.oVehicleMaster.VehicleType.Code === "-1") ||
    //       (oGbThis.oVehicleMaster.VehicleVendor.Code === "-1") ||
    //       (!oGbThis.oVehicleMaster.RcNo || oGbThis.oVehicleMaster.RcNo.trim().length < 1) ||
    //       (!oGbThis.oVehicleMaster.PanNo || oGbThis.oVehicleMaster.PanNo.trim().length < 1)
    //     ) {
    //       oGbThis.oVehicleMaster.ValidationMsg = "Enter values for RTO No, Type, Vendor, RC No and PAN No (all mandatory)";
    //       lInvokeSaveProcess = false;
    //     } else {
    //       lRtoNoValid = UtilityService.isVehicleRtoNoValid(oGbThis.oVehicleMaster.RtoNo);
    //       if (lRtoNoValid) {
    //         lInvokeSaveProcess = true;
    //         oGbThis.oVehicleMaster.ValidationMsg = "";
    //       } else {
    //         lInvokeSaveProcess = false;
    //         oGbThis.oVehicleMaster.ValidationMsg = "RTO No value does not conform to vehicle no pattern";
    //       }
    //     }
    //     lAllowClose = lInvokeSaveProcess;
    //   } else {
    //     lAllowClose = true;
    //   }

    //   if (lAllowClose) {
    //     oGbThis.oRenderer.setAttribute(oGbThis.oVehicleDialog.nativeElement, "data-display", "off");
    //     $("#dlgAddNewVehicle").attr("data-display", "off");
    //     $(".custom-dialog-overlay").attr("data-display", "off");
    //     $('.custom-dialog-overlay').remove();
    //   }

    //   if (lInvokeSaveProcess) {
    //     oGbThis.saveNewVehicle();
    //   }
    // }

    saveNewVehicle(): void {
        let sComponentId: string = "LGT_TACTICAL_MASTERS", sContext = "saveNewVehicle", oRetData: any = {},
            oDataInPackets: any = { "saveNewVehicle": JSON.stringify(oGbThis.oVehicleMaster) };
        let oDropDownElementMarketHired: any = UtilityService.getAppDropdownListElementByRefText(oGbThis.oAppDataLists, 'VEHICLE_OWNER_TYPE', 'MARKET_HIRED');

        oGbThis.oRestApiService.getPostApiResponse(sComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            oRetData = JSON.parse(oApiResponse.DataOutPackets["NewVehicle"]);
            if (parseInt(oRetData.Code) > -1) {
                ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);

                oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Code = oRetData.Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Text = oRetData.Text;

                oRetData = JSON.parse(oApiResponse.DataOutPackets["NewVehicleType"]);
                oGbThis.oGdmDataEntity.gdmHead.VehicleType.Code = oRetData.Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleType.Text = oRetData.Text;

                oRetData = JSON.parse(oApiResponse.DataOutPackets["NewVehicleVendor"]);
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor.Code = oRetData.Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor.Text = oRetData.Text;

                oGbThis.oGdmDataEntity.gdmHead.VehicleNature.Code = oDropDownElementMarketHired.Code;
                oGbThis.oGdmDataEntity.gdmHead.VehicleNature.Text = oDropDownElementMarketHired.Text;

                oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'VehicleRtoNo,VehicleVendor,VehicleType', 'VehicleRtoNo,VehicleVendor,VehicleType');
            } else {
                ManageMsgPanel.showScreenMessage('error', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            }
        });
    }

    getNewGdmEntityGraph(oEvent: any): void {
        let sContext = "getNewGdmEntityGraph", oDataInPackets: any = {};

        ManageGcScanFlow.resetDisplayToNormal();

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            if (oApiResponse.Result < 0) {
                ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

            } else {
                oGbThis.oGdmDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                ManageGdmGcDataActions.reloadAllComboData();
                ManageLinkLhsNo.resetLhsNoListData();

                ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            }
            ManageGdmTypeState.manageGdmTypeState('GDM entry loaded');
        });
    }
    onClickGoToGdmEntry(oEvent: any, sEntityRowId: any) {
        if(String(sEntityRowId)==='-1')this.scan.newEntry();
        let sRoutePath: string = "GdmEntry";
        const currentRoute = this.oRouter.url;
        // Navigate to a temporary route, then back to the original route
        this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
            this.oRouter.navigate(
                [sRoutePath], {
                queryParams:
                    { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId, ScanDraftId: String(sEntityRowId)==='-1' ? Date.now().toString(36)+'-'+Math.random().toString(36).slice(2) : null },
                queryParamsHandling: null
            }

            );
        });
    }
    /* gdmPrint() called via edit button click will have oNewGdmInfo={}. Via new GDM save post save stage oNewGdmInfo={GdmId,GdmRowId} */
    gdmPrint(sGdmId: string): void {
        sGdmId = (sGdmId.length < 1) ? oGbThis.oGdmDataEntity.gdmHead.GdmId : sGdmId;
        console.log(sGdmId, 'GDM ID');
        let sGdmPrintUrl: string = oGbThis.oAppVariables['LGT_GDM_PRINT_URL'],
            oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

        sGdmPrintUrl = sGdmPrintUrl.replace('{0}', sGdmId).replace('{1}', oSessionData.LoginUser.Code);
        sGdmPrintUrl = sGdmPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

        oGbThis.addDebugInfo(sGdmPrintUrl);
        window.open(sGdmPrintUrl);
    }

    isLinkLhsNoFeatureDisabled(): boolean {
        return ManageLinkLhsNo.isFeatureDisabled();
    }

    addDebugInfo(sDebugText: string) {
        oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
    }


    //new code  mobile app nnn...
    async startGdmQrScan():Promise<void>{await this.scan.camera();}
    private lookupScanCn(lrNo:string):Promise<any>{
      // Same eligible lookup/filter as manual Add Docket.
      const head=this.oGdmDataEntity?.gdmHead;
      if (!(Number(head?.GdmType?.Code)>0 && Number(head?.ToBranch?.Code)>0)) {
        return Promise.reject(new Error('Select GDM type and destination branch before adding a CN by scan.'));
      }
      return new Promise((resolve,reject)=>{
        const timeout=setTimeout(()=>reject(new Error('CN lookup was not confirmed. Check the connection and scan again.')),15000);
        this.lookupSearch('LrForGdm')(lrNo).then((response:any)=>{
          clearTimeout(timeout);
          try{
            const rows=response;
            const matches=rows.filter((r:any)=>String(r.Text).trim().toLowerCase()===lrNo.toLowerCase());
            if(matches.length!==1){resolve(null);return;}
            const match=matches[0],row=JSON.parse(JSON.stringify(this.oGdmDetailEmptyRecord));
            row.DispatchedLr={Code:match.Code,Text:match.Text};
            row.LrDate=match.LrCreatedDate||'';row.LrConsignor=match.LrConsignor||'';row.LrConsignee=match.LrConsignee||'';
            row.LrDeliveryArea=match.LrDeliveryArea||'';row.LrToBranch=match.LrToBranch||'';
            row.LrQuantity=match.LrOrginalQuantity;row.LrOrginalQuantity=match.LrOrginalQuantity;
            row.LrActualWeight=match.LrActualWeight||0;row.LrDeliveryType=match.LrDeliveryType||'';
            row.LrPaymentType=match.LrPaymentType||row.LrPaymentType;row.LrAmount=match.LrAmount||0;
            row.ScannedQty=0;resolve(row);
          }catch(error){reject(error);}
        }).catch(error=>{clearTimeout(timeout);reject(error);});
      });
    }
    toggleView(event: any) {
        this.isCardView = event.detail.checked;
    }
    filteredToBranch: ObjectReference[] = [];
    filteredToCity: ObjectReference[] = [];
    filteredVehicleRtoNo: ObjectReference[] = [];
    filteredVehicleVendor: ObjectReference[] = [];
    filteredVehicleType: ObjectReference[] = [];
    filteredLoader: ObjectReference[] = [];
    filteredSupervisor: ObjectReference[] = [];
    filteredLrForGdm: ObjectReference[] = [];

  private modalSearchCache: Record<string, LookupSearch> = {};
  lookupSearch(fieldType: string): LookupSearch {
    return this.modalSearchCache[fieldType] ??= (term: string) => {
      const input = term.trim().toLowerCase();
      let configId = '';
      let customParms: any = {};
      let userSearchText = '%' + input + '%';
      switch (fieldType) {
                case 'ToBranch':
                    configId = 'SelectGdmToBranch';
                    customParms = { sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0 };
                    break;
                case 'ToCity':
                    configId = 'SelectGdmToCity';
                    customParms = {};
                    break;
                case 'VehicleRtoNo':
                    configId = 'SelectGdmVehicle';
                    customParms = {};
                    break;
                case 'VehicleVendor':
                    configId = 'SelectCommonVehicleVendor';
                    customParms = {};
                    break;
                case 'VehicleType':
                    configId = 'SelectCommonVehicleType';
                    customParms = {};
                    break;
                case 'Loader':
                    configId = 'SelectCommonContactLoader';
                    customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
                    break;
                case 'Supervisor':
                    configId = 'SelectCommonContactSupervisor';
                    customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
                    break;
                case 'LrForGdm':
                    configId = 'SelectGcListAvailableForGdm_App';
                    customParms = {
                        sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0,
                        sGdmFromBranchRowId:
                            this.oLogisticSessionData?.LoginBranch?.Code || 0,
                        sGdmToBranchRowId:
                            this.oGdmDataEntity?.gdmHead?.ToBranch?.Code || 0,
                        sGdmTypeRefText:
                            ManageGdmTypeState.CodeWiseRefText[
                            this.oGdmDataEntity?.gdmHead?.GdmType?.Code
                            ] || 'REGULAR_GDM',
                        sScannedGcNos: '',
                        sReportingBranchRowIds:
                            ManageControllingBranchFilter.getReportingBranchRowIds() || ''
                    };
                    break;
            }
      const spec = { ConfigId: configId, ComboDialogMode: 0, UserSearchText: userSearchText, UmbrellaSearchText: '%%', ExcludeRowIds: fieldType === 'LrForGdm' ? ManageGdmGcDataActions.getExistingGdmGcRowIds() : '', ProcessExcludeRowIds: true, CustomSearchParms: customParms };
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
    this.oRafaiOrmWrapper.markDataRecordAsUpdated(this.oGdmDataEntity.gdmHead);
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
            let userSearchText = `%${input}%`; // default with wildcards
            switch (fieldType) {
                case 'ToBranch':
                    configId = 'SelectGdmToBranch';
                    customParms = { sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0 };
                    break;
                case 'ToCity':
                    configId = 'SelectGdmToCity';
                    customParms = {};
                    break;
                case 'VehicleRtoNo':
                    configId = 'SelectGdmVehicle';
                    customParms = {};
                    break;
                case 'VehicleVendor':
                    configId = 'SelectCommonVehicleVendor';
                    customParms = {};
                    break;
                case 'VehicleType':
                    configId = 'SelectCommonVehicleType';
                    customParms = {};
                    break;
                case 'Loader':
                    configId = 'SelectCommonContactLoader';
                    customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
                    break;
                case 'Supervisor':
                    configId = 'SelectCommonContactSupervisor';
                    customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
                    break;
                case 'LrForGdm':
                    configId = 'SelectGcListAvailableForGdm_App';
                    customParms = {
                        sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0,
                        sGdmFromBranchRowId:
                            this.oLogisticSessionData?.LoginBranch?.Code || 0,
                        sGdmToBranchRowId:
                            this.oGdmDataEntity?.gdmHead?.ToBranch?.Code || 0,
                        sGdmTypeRefText:
                            ManageGdmTypeState.CodeWiseRefText[
                            this.oGdmDataEntity?.gdmHead?.GdmType?.Code
                            ] || 'REGULAR_GDM',
                        sScannedGcNos: '',
                        sReportingBranchRowIds:
                            ManageControllingBranchFilter.getReportingBranchRowIds() || ''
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
                            case 'ToBranch':
                                oGbThis.filteredToBranch = suggestions;
                                break;
                            case 'ToCity':
                                oGbThis.filteredToCity = suggestions;
                                break;
                            case 'VehicleRtoNo':
                                oGbThis.filteredVehicleRtoNo = suggestions;
                                break;
                            case 'VehicleVendor':
                                oGbThis.filteredVehicleVendor = suggestions;
                                break;
                            case 'VehicleType':
                                oGbThis.filteredVehicleType = suggestions;
                                break;
                            case 'Loader':
                                oGbThis.filteredLoader = suggestions;
                                break;
                            case 'Supervisor':
                                oGbThis.filteredSupervisor = suggestions;
                                break;
                            case 'LrForGdm':
                                oGbThis.filteredLrForGdm = suggestions;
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
            case 'ToCity': oGbThis.filteredToCity = []; break;
            case 'VehicleRtoNo': oGbThis.filteredVehicleRtoNo = []; break;
            case 'VehicleVendor': oGbThis.filteredVehicleVendor = []; break;
            case 'VehicleType': oGbThis.filteredVehicleType = []; break;
            case 'Loader': oGbThis.filteredLoader = []; break;
            case 'Supervisor': oGbThis.filteredSupervisor = []; break;
            case 'LrForGdm': oGbThis.filteredLrForGdm = []; break;
        }
    }
    clearField(fieldType: string) {
        switch (fieldType) {
            case 'ToBranch':
                this.oGdmDataEntity.gdmHead.ToBranch = { Code: '', Text: '' };
                oGbThis.filteredToBranch = [];
                break;
            case 'ToCity':
                this.oGdmDataEntity.gdmHead.ToCity = { Code: '', Text: '' };
                oGbThis.filteredToCity = [];
                break;
            case 'VehicleRtoNo':
                this.oGdmDataEntity.gdmHead.VehicleRtoNo = { Code: '', Text: '' };
                oGbThis.filteredVehicleRtoNo = [];
                break;
            case 'VehicleVendor':
                this.oGdmDataEntity.gdmHead.VehicleVendor = { Code: '', Text: '' };
                oGbThis.filteredVehicleVendor = [];
                break;
            case 'VehicleType':
                this.oGdmDataEntity.gdmHead.VehicleType = { Code: '', Text: '' };
                oGbThis.filteredVehicleType = [];
                break;
            case 'Loader':
                this.oGdmDataEntity.gdmHead.Loader = { Code: '', Text: '' };
                oGbThis.filteredLoader = [];
                break;
            case 'Supervisor':
                this.oGdmDataEntity.gdmHead.Supervisor = { Code: '', Text: '' };
                oGbThis.filteredSupervisor = [];
                break;

            case 'LrForGdm':
                this.gdmSearchModel = { Code: '', Text: '' };
                oGbThis.filteredLrForGdm = [];
                break;
        }
    }
    // Select suggestion
    selectSuggestion(suggestion: any, fieldType: string) {
        switch (fieldType) {
            case 'ToBranch':
                oGbThis.oGdmDataEntity.gdmHead.ToBranch = {
                    Code: suggestion.Code,
                    Text: suggestion.Text
                };
                oGbThis.filteredToBranch = [];
                break;
            case 'ToCity':
                oGbThis.oGdmDataEntity.gdmHead.ToCity = {
                    Code: suggestion.Code,
                    Text: suggestion.Text
                };
                oGbThis.filteredToCity = [];
                break;

            case 'VehicleRtoNo':
                oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo = { Code: suggestion.Code, Text: suggestion.Text };

                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor = { Code: suggestion.VehicleVendor_Code, Text: suggestion.VehicleVendor_Text };
                oGbThis.oGdmDataEntity.gdmHead.VehicleType = { Code: suggestion.VehicleType_Code, Text: suggestion.VehicleType_Text };
                oGbThis.oGdmDataEntity.gdmHead.VehicleNature = { Code: suggestion.VehicleNature_Code, Text: suggestion.VehicleNature_Text };
                // // 👉 IMPORTANT (auto populate text if needed)
                // oGbThis.oComboDialogService.autoPopulateComboTexts(
                //     oGbThis.oGdmDataEntity.gdmHead,
                //     'VehicleVendor,VehicleType',
                //     'VehicleVendor,VehicleType'
                // );
                // // 👉 your existing logic
                // ManageLinkLhsNo.getLhsNoForGdm(suggestion.VehicleStatus_Text);
                oGbThis.filteredVehicleRtoNo = [];
                break;
            case 'VehicleVendor':
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor = {
                    Code: suggestion.Code,
                    Text: suggestion.Text
                };
                oGbThis.filteredVehicleVendor = [];
                break;
            case 'VehicleType':
                oGbThis.oGdmDataEntity.gdmHead.VehicleType = {
                    Code: suggestion.Code,
                    Text: suggestion.Text
                };
                oGbThis.filteredVehicleType = [];
                break;
            case 'Loader':
                oGbThis.oGdmDataEntity.gdmHead.Loader = {
                    Code: suggestion.Code,
                    Text: suggestion.Text
                };
                oGbThis.filteredLoader = [];
                break;
            case 'Supervisor':
                oGbThis.oGdmDataEntity.gdmHead.Supervisor = {
                    Code: suggestion.Code,
                    Text: suggestion.Text
                };
                oGbThis.filteredSupervisor = [];
                break;

            case 'LrForGdm':
                oGbThis.gdmSearchModel = {
                    Code: suggestion?.Code || '',
                    Text: suggestion?.Text || ''
                };
                let newDetail: any =
                    JSON.parse(
                        JSON.stringify(oGbThis.oGdmDetailEmptyRecord)
                    );
                newDetail.DispatchedLr = {
                    Code: suggestion?.Code || '',
                    Text: suggestion?.Text || ''
                };
                newDetail.LrDate = suggestion?.LrCreatedDate || '';
                newDetail.LrConsignor = suggestion?.LrConsignor || '';
                newDetail.LrConsignee = suggestion?.LrConsignee || '';
                newDetail.LrDeliveryArea = suggestion?.LrDeliveryArea || '';
                newDetail.LrToBranch = suggestion?.LrToBranch || '';
                newDetail.LrQuantity = suggestion?.LrOrginalQuantity || 0;
                newDetail.LrActualWeight = suggestion?.LrActualWeight || 0;
                newDetail.LrDeliveryType = suggestion?.LrDeliveryType || '';
                oGbThis.oGdmDataEntity.gdmScreenDetail.push(newDetail);
                oGbThis.filteredLrForGdm = [];

                // clear input field after adding into grid
                oGbThis.gdmSearchModel = {
                    Code: '',
                    Text: ''
                };

                (document.getElementById('btncancel') as HTMLElement)?.click();
                console.log(
                    'Grid Data:',
                    oGbThis.oGdmDataEntity.gdmScreenDetail
                );
                break;
        }
    }
    onCancel() {
        if (sGbEntityRowId && sGbEntityRowId.length > 0) {
            this.isEnabled = false; // Enable if condition is met
        } else {
            this.isEnabled = true;
        }
        oGbThis.isModalVisible = false;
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
    ClearList() {
        let sLoadMsg: string = '';
        oGbThis.isModalVisible = false;
    }
    openModal() {
        oGbThis.isModalVisible = true;
    }
    async deletedetailrecord(index: number): Promise<void> {
        const deleteAlert = await this.alertController.create({
            header: 'Confirm Delete',
            message: 'Are you sure you want to delete this record?',
            buttons: [
                {
                    text: 'Cancel',
                    role: 'cancel'
                },
                {
                    text: 'Delete',
                    handler: () => {
                        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
                            index,
                            oGbThis.oGdmDataEntity.gdmScreenDetail
                        );
                        // optional
                        // oGbThis.calculateTotalsAndInvoiceNos();
                    }
                }
            ]
        });

        await deleteAlert.present();
    }
    async gdmEntrySave1(oEvent: any): Promise<void> {
        if(!this.scan.canSave())return;

        if (sGbEntityRowId === '-1') {
            this.oGdmDataEntity.gdmHead.IsFromApp = 1;
        } else {
            this.oGdmDataEntity.gdmHead.IsFromApp = this.oGdmDataEntity.gdmHead.IsFromApp || 1;
        }


        let sUserEntryGdmEntityGraph: string = oGbThis.scan.payload(),
            oDataInPackets: any = { "saveGdmEntityGraph": sUserEntryGdmEntityGraph },
            sContext = "saveGdmEntityGraph",
            lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper
                .isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            sValidationsFailedMsg: string = ManageGdmClientValidations.isGdmEntryReadyToSave();

        let oGdmInfoForPrint: any = {};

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

        const hasValidRecord =
            Array.isArray(oGbThis.oGdmDataEntity.gdmScreenDetail) &&
            oGbThis.oGdmDataEntity.gdmScreenDetail.some((record: any) =>
                record.DataState.DBAction !== 3
            );
        if (!hasValidRecord) {
            const alertEl = await this.alertController.create({
                header: 'Validation Error',
                message: 'Please add at least one GC to GDM.',
                buttons: ['OK']
            });
            await alertEl.present();
            return;
        }

        // Booking Date Validation
        const bookingDate = new Date(oGbThis.oGdmDataEntity.gdmHead.CreatedDate);
        const currentDate = new Date();

        if (bookingDate > currentDate) {
            const alertEl = await this.alertController.create({
                header: 'Validation Error',
                message: 'Booking Date cannot be a future date.',
                buttons: ['OK']
            });

            await alertEl.present();
            return;
        }


        // Confirm Save
        const confirmAlert = await this.alertController.create({
            header: 'Confirm Save',
            message: 'Are you sure you want to Save Gdm Entry?',
            buttons: [
                {
                    text: 'Cancel',
                    role: 'cancel'
                },
                {
                    text: 'Yes',
                    handler: () => {
                        if(!this.scan.beginSave())return;
                        oDataInPackets.saveGdmEntityGraph=this.scan.payload();

                        oGbThis.oRestApiService.getPostApiResponse(
                            sGbComponentId,
                            sContext,
                            oDataInPackets,
                            true,
                            async function (oApiResponse: any) {
                                if(!oGbThis.scan.saveResponse(oApiResponse)&&!(oApiResponse?.Result<0))return;

                                if (oApiResponse.Result < 0) {

                                    const errorAlert = await oGbThis.alertController.create({
                                        header: 'Error',
                                        message: oApiResponse.ErrorMsg,
                                        buttons: ['OK']
                                    });

                                    await errorAlert.present();

                                } else if (lIsNewDataEntity) {

                                    const successAlert = await oGbThis.alertController.create({
                                        header: 'Save Status',
                                        message: oApiResponse.DataOutPackets["StatusMsg"],
                                        buttons: ['OK']
                                    });

                                    await successAlert.present();

                                    oGbThis.oGdmDataEntity = JSON.parse(
                                        oApiResponse.DataOutPackets["DataEntity"]
                                    );

                                    ManageGdmGcDataActions.reloadAllComboData();
                                    ManageLinkLhsNo.resetLhsNoListData();

                                    if (oGbThis.lDirectPrintNewGdm) {

                                        oGdmInfoForPrint = {
                                            "GdmId": oApiResponse.DataOutPackets["DocEntityId"],
                                            "GdmRowId": oApiResponse.DataOutPackets["DocRowId"]
                                        };

                                        oGbThis.gdmPrint(
                                            oApiResponse.DataOutPackets["DocEntityId"]
                                        );
                                    }

                                } else {

                                    oGbThis.sUxMsg =
                                        oApiResponse.DataOutPackets["StatusMsg"];

                                    oGbThis.oGdmDataEntity = JSON.parse(
                                        oApiResponse.DataOutPackets["DataEntity"]
                                    );

                                    const updateAlert = await oGbThis.alertController.create({
                                        header: 'Update Status',
                                        message: oApiResponse.DataOutPackets["StatusMsg"],
                                        buttons: ['OK']
                                    });

                                    await updateAlert.present();
                                }

                                if(oApiResponse.Result>=0&&oApiResponse.DataOutPackets?.DataEntity)oGbThis.scan.loaded();
                                ManageGdmTypeState.manageGdmTypeState('GDM entry loaded');
                            }
                        );
                    }
                }
            ]
        });

        await confirmAlert.present();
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
            disableClose: false,
            panelClass: 'vehicle-dialog-zindex',
            data: {
                isModal: true,
                vehicle: null,
                forceNew: true
            }
        });

        // dialogRef.afterClosed().subscribe((result: any) => {
        //     console.log('The Vehicle Entry Short dialog was closed', result);

        //     if (result && result.newVehicleSaved && result.Vehicle_Code) {
        //         console.log(`New Vehicle created: Code = ${result.Vehicle_Code}, Text = ${result.Vehicle_Text}`);

        //         oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Code = result.Vehicle_Code;
        //         oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Text = result.Vehicle_Text;
        //         oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'VehicleRtoNo', 'VehicleRtoNo');
        //         // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'VehicleType', 'VehicleType');
        //     }
        // });

        dialogRef.afterClosed().subscribe((result: any) => {
            console.log('Vehicle Dialog Closed:', result);
            if (result && result.newVehicleSaved) {
                oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo = {
                    Code: result.Vehicle_Code,
                    Text: result.Vehicle_Text
                };

                oGbThis.fetchVehicleDetails(result.Vehicle_Code);

                console.log(
                    'VehicleRtoNo Updated => ',
                    oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo
                );
            }
        });
    }
    openVehicleDialog(): void {
        oGbThis.openVehicleEntry(null);
    }
    fetchVehicleDetails(vehicleCode: string): void {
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
            (response: any) => {

                const vehicleData = JSON.parse(
                    response?.DataOutPackets?.DataEntity || '{}'
                );
                const vehicle = vehicleData.vehicleMasterDataModel;
                console.log('Fetched Vehicle => ', vehicle);
                // Vehicle Vendor
                oGbThis.oGdmDataEntity.gdmHead.VehicleVendor =
                    vehicle.VehicleVendorAccount;
                // Vehicle Type
                oGbThis.oGdmDataEntity.gdmHead.VehicleType =
                    vehicle.VehicleType;
                // Vehicle Nature
                oGbThis.oGdmDataEntity.gdmHead.VehicleNature =
                    vehicle.VehicleOwnershipType;
                // Optional
                if (oGbThis.oGdmDataEntity.gdmHead.VehicleOwner) {
                    oGbThis.oGdmDataEntity.gdmHead.VehicleOwner =
                        vehicle.VehicleOwnership;
                }
            }
        );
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


    //app code end
}







ManageGdmTypeState = {
    OdcGdmTypeRowId: '',
    NonBranchStation: { "Code": "-2", "Text": "" },
    CodeWiseRefText: {},
    setup: function () {
        let aGdmTypeDdlList: any = oGbThis.oAppDataLists['GDM_TYPE'],
            sRwfOdcBranch: string = oGbThis.oAppVariables['RWF_ODC_BRANCH'],
            aRwfOdcBranch: string[] = sRwfOdcBranch.split(","),
            oNonBranchStation: ObjectReference = { Code: "-1", "Text": "" };

        if (aRwfOdcBranch.length > 1) {
            oNonBranchStation.Code = aRwfOdcBranch[0];
            oNonBranchStation.Text = aRwfOdcBranch[1];
        }

        for (const option of aGdmTypeDdlList || []) {
          ManageGdmTypeState.CodeWiseRefText[option.Code] = option.RefText || 'REGULAR_GDM';
          if (option.RefText === 'REGULAR_ODC_GDM') { ManageGdmTypeState.OdcGdmTypeRowId = option.Code; ManageGdmTypeState.NonBranchStation = oNonBranchStation; }
        }
        // aGdmTypeDdlList.forEach(oGdmTypeDdlListElement => {
        //   if (oGdmTypeDdlListElement.RefText === "REGULAR_ODC_GDM") {
        //     ManageGdmTypeState.OdcGdmTypeRowId = oGdmTypeDdlListElement.Code;
        //     ManageGdmTypeState.NonBranchStation.Code = oNonBranchStation.Code;
        //     ManageGdmTypeState.NonBranchStation.Text = oNonBranchStation.Text;
        //   }
        //   ManageGdmTypeState.CodeWiseRefText[oGdmTypeDdlListElement.Code] = oGdmTypeDdlListElement.RefText;
        // });
    },
    isOdcGdmType: function (): boolean {
        return (oGbThis.oGdmDataEntity.gdmHead.GdmType.Code === ManageGdmTypeState.OdcGdmTypeRowId) ? true : false;
    },
    checkAutoPopulateToBranch: function (): void {
        if (ManageGdmTypeState.isOdcGdmType()) {
            oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code = ManageGdmTypeState.NonBranchStation.Code;
            oGbThis.oGdmDataEntity.gdmHead.ToBranch.Text = ManageGdmTypeState.NonBranchStation.Text;
            //oGbThis.oComboDialogService.enableOrDisableComboInputs('ToBranch', false);
        } else {
            oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code = "-1";
            oGbThis.oGdmDataEntity.gdmHead.ToBranch.Text = "";
        }
    },
    manageGdmTypeState: function (sContext: string): void {
        let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();

        // To City has to be handled single ton no relation to new or edit or state of gdm type and to branch
        //oGbThis.oComboDialogService.enableOrDisableComboInputs('ToCity', ((ManageGdmTypeState.isOdcGdmType()) ? true: false));

        // return value true means disable gdm type only, to branch getting disable via call to combo service method
        if (!lIsNewDataEntity) {
            oGbThis.lIsGdmTypeDisabled = true;
            //oGbThis.oComboDialogService.enableOrDisableComboInputs('ToBranch,VehicleRtoNo', false);
        } else if ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code === '-1') || (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code === '-1')) {
            oGbThis.lIsGdmTypeDisabled = false;
            //oGbThis.oComboDialogService.enableOrDisableComboInputs('ToBranch', true);
        } else if (
            (oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') &&
            (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1') &&
            (aGdmDetailsRecords.length > 0)
        ) {
            oGbThis.lIsGdmTypeDisabled = true;
            //oGbThis.oComboDialogService.enableOrDisableComboInputs('ToBranch', false);
        }

        oGbThis.addDebugInfo(sContext + ' , ' + lIsNewDataEntity + ' , '
            + ManageGdmTypeState.CodeWiseRefText[oGbThis.oGdmDataEntity.gdmHead.GdmType.Code] + ' , '
            + oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code + ' , '
            + oGbThis.lIsGdmTypeDisabled);
    }
}

ManageLinkLhsNo = {
    /* This method as of now not used to be discussed with team if app var 'ISLHSINGDMCOMPULSORY' to be used or not  */
    isFeatureDisabled: function (): boolean {
        let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            lFeatureOnViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['ISLHSINGDMCOMPULSORY']) > 0 ? true : false),
            //   lFeatureDisabled: boolean = (lIsNewDataEntity && lFeatureOnViaAppVar) ? null : true;
            lFeatureDisabled: boolean = (lIsNewDataEntity && lFeatureOnViaAppVar) ? false : true;
        //console.log('isFeatureDisabled()', lIsNewDataEntity + ',' + lFeatureOnViaAppVar + ',' + sFeatureDisabled);

        return lFeatureDisabled;
    },
    resetLhsNoListData: function (oLhsNoFetchedForGdm: ObjectReference) {
        if (oLhsNoFetchedForGdm === undefined) {
            oGbThis.aLhsNoToLink = [{ "Code": "-1", "Text": "Select LHS No" }];
            oGbThis.oGdmDataEntity.gdmHead.LhsNoToLink.Code = oGbThis.aLhsNoToLink[0].Code;
            oGbThis.oGdmDataEntity.gdmHead.LhsNoToLink.Text = oGbThis.aLhsNoToLink[0].Text;
        } else {
            oGbThis.aLhsNoToLink = [{ "Code": "-1", "Text": "Select LHS No" }];
            oGbThis.aLhsNoToLink.push({ "Code": oLhsNoFetchedForGdm.Code, "Text": oLhsNoFetchedForGdm.Text });
            oGbThis.oGdmDataEntity.gdmHead.LhsNoToLink.Code = oGbThis.aLhsNoToLink[0].Code;
            oGbThis.oGdmDataEntity.gdmHead.LhsNoToLink.Text = oGbThis.aLhsNoToLink[0].Text;
        }
        //console.log("resetLhsNoListData() 01 " + JSON.stringify(oLhsNoFetchedForGdm) + ',' + JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.LhsNoToLink));
    },
    getLhsNoForGdm: function (sVehicleStatusRefText: string) {
        let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

        let sContext = 'getLhsNoToLinkGdm',
            oInputParms: any = {
                "sVehicleNoRowId": oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Code,
                "sLoginBranchRowId": oSessionData.LoginBranch.Code,
                "GdmBranchRowId": oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code
            },
            oDataInPackets: any = { "LhsNoParms": JSON.stringify(oInputParms) },
            lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            lValidApiInputs: boolean = (oInputParms["sVehicleNoRowId"] !== '-1') && ((oInputParms["sLoginBranchRowId"] !== '-1')) ? true : false;

        //console.log('getLhsNoForGdm() 01 Before API call lIsNewDataEntity, lValidApiInputs =' + lIsNewDataEntity + ' ,' + lValidApiInputs);

        /* On vehicle no form change event calls this unconditionally, but if new and input data is entered properly by user in new entry */
        //if ((lIsNewDataEntity) && (lValidApiInputs)) {
        if ((lValidApiInputs)) {
            oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
                // let oLhsNo: ObjectReference = null;
                let oLhsNo: ObjectReference | null = null;

                //console.log('getLhsNoForGdm() 02 after API call response =' + JSON.stringify(oApiResponse));

                if (oApiResponse.Result < 0) {
                    ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
                    ManageLinkLhsNo.resetLhsNoListData(undefined);
                } else {
                    if (oApiResponse.DataOutPackets["LhsNo"].length > 0) {
                        oLhsNo = JSON.parse(oApiResponse.DataOutPackets["LhsNo"]);
                        ManageLinkLhsNo.resetLhsNoListData(oLhsNo);
                    } else {
                        ManageLinkLhsNo.resetLhsNoListData(undefined);
                    }
                    ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                }
            });
        }
    }
}

/*
  Manage all difference logical code blocks to process for GCs deletion/additions to GDM entity, summary totals
  will change etc so regular event code remains tidy/modular instead of going in long lines of code at one place
  ManageGdmGcDataActions.addSelectedGcsToGdmEntity(aSelectedGcRecords:any[], oSearchDataMode: SearchDataMode)
*/
ManageGdmGcDataActions = {
    isVehicleNoLocked: function (): boolean {
        let lRetValue: boolean = false,
            lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            oDropDownElementGdmLoading: any = UtilityService.getAppDropdownListElementByRefText(oGbThis.oAppDataLists, 'GDM_OPS_STATUS', 'LOADING'),
            lGdmTypeAndToBranchSelected: boolean =
                ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') && (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1')) ? true : false;

        if (lIsNewDataEntity) {
            lRetValue = (lGdmTypeAndToBranchSelected) ? false : true;
        } else {
            lRetValue = (oGbThis.oGdmDataEntity.gdmHead.GdmStatus.Code === oDropDownElementGdmLoading.Code) ? false : true;
        }
        //console.log('ManageGdmGcDataActions.isVehicleNoLocked Loading Element ' + JSON.stringify(oDropDownElementGdmLoading) + ' , ' + lRetValue);
        return lRetValue;
    },
    reloadAllComboData: function () {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'ToBranch,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType', 'ToBranch,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType');
    },
    isAllowGcsToAddInNewMode: function (): boolean {
        let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            lGdmTypeAndToBranchSelected: boolean =
                ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') && (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1')) ? true : false;

        if (!lGdmTypeAndToBranchSelected) {
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Add GCs Check', 'Cannot add GC in new GDM without both GDM type and to branch selected', [' Ok ']);
        }
        return lGdmTypeAndToBranchSelected;
    },
    getNoOfGcsInGdm: function (): number {
        let aGdmDetails: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();
        return aGdmDetails.length;
    },
    //   getNonDeletedGdmDetails: function (): any[] {
    //     let aGdmDetailsRecords: any[] = [];

    //     oGbThis.oGdmDataEntity.gdmScreenDetail.forEach(oGdmDetailRow => {
    //       if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
    //         aGdmDetailsRecords.push(oGdmDetailRow);
    //       }
    //     });

    //     return aGdmDetailsRecords;
    //   },
    getExistingGdmGcRowIds: function (): string {
        let aRetValue: string[] = [], aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();

        aGdmDetailsRecords.forEach(oGdmDetailRow => {
            aRetValue.push(oGdmDetailRow.DispatchedLr.Code);
        });

        return aRetValue.join();
    },
    isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
        let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Text,
            aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();

        lRetValue = aGdmDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
            let lFound = (oDataRecord.DispatchedLr.Text === sLrId) ? true : false;
            console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
            return lFound;
        });

        return lRetValue;
    },
    addSelectedGcsToGdmEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
        let lIsGcNoAlreadyExists: boolean = false, lAddSelectedGcs: boolean = true,
            sDuplicateMsg: string = "Gc No '{0}' already added to GDM, cannot add again";

        // Pradeep 04-05-2024 Fix for incorrect if statements code flow a) data selected - donot add GC
        if (aSelectedGcRecords.length < 1) {
            lAddSelectedGcs = false;

            // b) if duplicate GC selected (only possible in combo control) then do not add GC
        } else if ((oSearchDataMode === SearchDataMode.Combo) && (aSelectedGcRecords.length === 1)) {
            lIsGcNoAlreadyExists = ManageGdmGcDataActions.isGcNoAlreadyExists(aSelectedGcRecords[0]);
            //console.log('addSelectedGcsToGdmEntity() 01 Search results for LR id duplicate ' + aSelectedGcRecords[0].Text + ',' + lIsGcNoAlreadyExists);
            if (lIsGcNoAlreadyExists) {
                sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedGcRecords[0].Text);
                oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
                lAddSelectedGcs = false;
            }
        }

        // c) Add GC - it means selected data has more then zero GC selected and same GC do not exit in details table
        if (lAddSelectedGcs) {
            aSelectedGcRecords.forEach(oSelectedLr => {
                let oNewGdmDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oGdmDetailEmptyRecord));

                oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
                oNewGdmDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
                oNewGdmDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
                oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
                oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
                oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
                oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
                oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
                oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
                oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
                oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
                oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
                oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
                oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
                oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
                oNewGdmDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
                oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
                oNewGdmDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
                oNewGdmDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
                oNewGdmDetailEmptyRecord.DirectDelivery = false;

                oGbThis.oGdmDataEntity.gdmScreenDetail.push(oNewGdmDetailEmptyRecord);
                ManageControllingBranchFilter.resetControllingBranchFilter();
            });
            oGbThis.oGdmDataEntity.gdmHead.SingleGcNoToAdd = JSON.parse('{ "Code": "-1", "Text": "" }');
            oGbThis.oComboDialogService.clearComboTexts("SingleGcNoToAdd");

            ManageGdmSummary.refreshGdmSummaryData();
            ManageGdmTypeState.manageGdmTypeState('new GCs added');
        }

        //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
        return;
    },
    removeSelectedGcFromGdmEntity: function (sTargetId: string): void {
        let nGdmDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
            nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nGdmDtlRowId, oGbThis.oGdmDataEntity.gdmScreenDetail);

        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oGdmDataEntity.gdmScreenDetail);
        ManageGdmSummary.refreshGdmSummaryData();
    }
}


ManageGdmGcDataActions = {
    isVehicleNoLocked: function (): boolean {
        let lRetValue: boolean = false,
            lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            oDropDownElementGdmLoading: any = UtilityService.getAppDropdownListElementByRefText(oGbThis.oAppDataLists, 'GDM_OPS_STATUS', 'LOADING'),
            lGdmTypeAndToBranchSelected: boolean =
                ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') && (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1')) ? true : false;

        if (lIsNewDataEntity) {
            lRetValue = (lGdmTypeAndToBranchSelected) ? false : true;
        } else {
            lRetValue = (oGbThis.oGdmDataEntity.gdmHead.GdmStatus.Code === oDropDownElementGdmLoading.Code) ? false : true;
        }
        //console.log('ManageGdmGcDataActions.isVehicleNoLocked Loading Element ' + JSON.stringify(oDropDownElementGdmLoading) + ' , ' + lRetValue);
        return lRetValue;
    },
    reloadAllComboData: function () {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'ToBranch,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType', 'ToBranch,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType');
    },
    isAllowGcsToAddInNewMode: function (): boolean {
        let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
            lGdmTypeAndToBranchSelected: boolean =
                ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') && (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1')) ? true : false;

        if (!lGdmTypeAndToBranchSelected) {
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Add GCs Check', 'Cannot add GC in new GDM without both GDM type and to branch selected', [' Ok ']);
        }
        return lGdmTypeAndToBranchSelected;
    },
    getNoOfGcsInGdm: function (): number {
        let aGdmDetails: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();
        return aGdmDetails.length;
    },
    getNonDeletedGdmDetails: function (): any[] {
        let aGdmDetailsRecords: any[] = [];
        oGbThis.oGdmDataEntity.gdmScreenDetail.forEach((oGdmDetailRow: any) => {
            if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
                aGdmDetailsRecords.push(oGdmDetailRow);
            }
        });
        return aGdmDetailsRecords;
    },


    getExistingGdmGcRowIds: function (): string {
        let aRetValue: string[] = [], aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();

        aGdmDetailsRecords.forEach(oGdmDetailRow => {
            aRetValue.push(oGdmDetailRow.DispatchedLr.Code);
        });

        return aRetValue.join();
    },
    isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
        let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Text,
            aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();

        lRetValue = aGdmDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
            let lFound = (oDataRecord.DispatchedLr.Text === sLrId) ? true : false;
            console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
            return lFound;
        });

        return lRetValue;
    },
    addSelectedGcsToGdmEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
        let lIsGcNoAlreadyExists: boolean = false, lAddSelectedGcs: boolean = true,
            sDuplicateMsg: string = "Gc No '{0}' already added to GDM, cannot add again";

        // Pradeep 04-05-2024 Fix for incorrect if statements code flow a) data selected - donot add GC
        if (aSelectedGcRecords.length < 1) {
            lAddSelectedGcs = false;

            // b) if duplicate GC selected (only possible in combo control) then do not add GC
        } else if ((oSearchDataMode === SearchDataMode.Combo) && (aSelectedGcRecords.length === 1)) {
            lIsGcNoAlreadyExists = ManageGdmGcDataActions.isGcNoAlreadyExists(aSelectedGcRecords[0]);
            //console.log('addSelectedGcsToGdmEntity() 01 Search results for LR id duplicate ' + aSelectedGcRecords[0].Text + ',' + lIsGcNoAlreadyExists);
            if (lIsGcNoAlreadyExists) {
                sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedGcRecords[0].Text);
                oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
                lAddSelectedGcs = false;
            }
        }

        // c) Add GC - it means selected data has more then zero GC selected and same GC do not exit in details table
        if (lAddSelectedGcs) {
            aSelectedGcRecords.forEach(oSelectedLr => {
                let oNewGdmDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oGdmDetailEmptyRecord));

                oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
                oNewGdmDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
                oNewGdmDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
                oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
                oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
                oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
                oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
                oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
                oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
                oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
                oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
                oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
                oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
                oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
                oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
                oNewGdmDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
                oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
                oNewGdmDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
                oNewGdmDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
                oNewGdmDetailEmptyRecord.DirectDelivery = false;

                oGbThis.oGdmDataEntity.gdmScreenDetail.push(oNewGdmDetailEmptyRecord);
                ManageControllingBranchFilter.resetControllingBranchFilter();
            });
            oGbThis.oGdmDataEntity.gdmHead.SingleGcNoToAdd = JSON.parse('{ "Code": "-1", "Text": "" }');
            oGbThis.oComboDialogService.clearComboTexts("SingleGcNoToAdd");

            ManageGdmSummary.refreshGdmSummaryData();
            ManageGdmTypeState.manageGdmTypeState('new GCs added');
        }

        //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
        return;
    },
    removeSelectedGcFromGdmEntity: function (sTargetId: string): void {
        let nGdmDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
            nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nGdmDtlRowId, oGbThis.oGdmDataEntity.gdmScreenDetail);

        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oGdmDataEntity.gdmScreenDetail);
        ManageGdmSummary.refreshGdmSummaryData();
    }
}
ManageGdmSummary = {
    PayTypeRowIdValues: {
        "TBB": "0", "TO_PAY": "0", "PAID": "0"
    },
    setupPayTypeRowIdValues: function (aPayTypeDropdown: any[]): void {
        aPayTypeDropdown.forEach(oDropDownElement => {
            ManageGdmSummary.PayTypeRowIdValues[oDropDownElement.RefText] = oDropDownElement.Code;
        });
        //oGbThis.sDebugInfo = JSON.stringify(ManageGdmSummary.PayTypeRowIdValues);
    },
    refreshGdmSummaryData: function (): void {
        let sTmplSummaaryData: string = JSON.stringify({ GCCount: 0, Weight: 0, Quantity: 0, Amount: 0 }),
            aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();
        let dWeight: number = 0.0, dQuantity: number = 0.0, dAmount: number = 0.0;
        let sRowIdList: string = '';

        ManageGdmSummary.calculateGdmSummary(aGdmDetailsRecords);
        oGbThis.oGdmSummary["TOTAL"]["GCCount"] = aGdmDetailsRecords.length;
        oGbThis.oGdmSummary["TOTAL"]["Weight"] = 0.0;
        oGbThis.oGdmSummary["TOTAL"]["Quantity"] = 0.0;
        oGbThis.oGdmSummary["TOTAL"]["Amount"] = 0.0;

        oGbThis.oGdmSummary["TBB"]["GCCount"] = 0;
        oGbThis.oGdmSummary["TBB"]["Weight"] = 0.0;
        oGbThis.oGdmSummary["TBB"]["Quantity"] = 0.0;
        oGbThis.oGdmSummary["TBB"]["Amount"] = 0.0;

        oGbThis.oGdmSummary["TO_PAY"]["GCCount"] = 0;
        oGbThis.oGdmSummary["TO_PAY"]["Weight"] = 0.0;
        oGbThis.oGdmSummary["TO_PAY"]["Quantity"] = 0.0;
        oGbThis.oGdmSummary["TO_PAY"]["Amount"] = 0.0;

        oGbThis.oGdmSummary["PAID"]["GCCount"] = 0;
        oGbThis.oGdmSummary["PAID"]["Weight"] = 0.0;
        oGbThis.oGdmSummary["PAID"]["Quantity"] = 0.0;
        oGbThis.oGdmSummary["PAID"]["Amount"] = 0.0;

        aGdmDetailsRecords.forEach(oGdmDetailRow => {
            dWeight = parseFloat(oGdmDetailRow.LrActualWeight);
            dQuantity = parseFloat(oGdmDetailRow.LrQuantity);
            dAmount = parseFloat(oGdmDetailRow.LrAmount);

            oGbThis.oGdmSummary["TOTAL"]["Weight"] = oGbThis.oGdmSummary["TOTAL"]["Weight"] + dWeight;
            oGbThis.oGdmSummary["TOTAL"]["Quantity"] = oGbThis.oGdmSummary["TOTAL"]["Quantity"] + dQuantity;
            oGbThis.oGdmSummary["TOTAL"]["Amount"] = oGbThis.oGdmSummary["TOTAL"]["Amount"] + dAmount;

            if (oGdmDetailRow.LrPaymentType.Code === ManageGdmSummary.PayTypeRowIdValues["TBB"]) {
                oGbThis.oGdmSummary["TBB"]["GCCount"] = oGbThis.oGdmSummary["TBB"]["GCCount"] + 1;
                oGbThis.oGdmSummary["TBB"]["Weight"] = oGbThis.oGdmSummary["TBB"]["Weight"] + dWeight;
                oGbThis.oGdmSummary["TBB"]["Quantity"] = oGbThis.oGdmSummary["TBB"]["Quantity"] + dQuantity;
                oGbThis.oGdmSummary["TBB"]["Amount"] = oGbThis.oGdmSummary["TBB"]["Amount"] + dAmount;

            } else if (oGdmDetailRow.LrPaymentType.Code === ManageGdmSummary.PayTypeRowIdValues["TO_PAY"]) {
                oGbThis.oGdmSummary["TO_PAY"]["GCCount"] = oGbThis.oGdmSummary["TO_PAY"]["GCCount"] + 1;
                oGbThis.oGdmSummary["TO_PAY"]["Weight"] = oGbThis.oGdmSummary["TO_PAY"]["Weight"] + dWeight;
                oGbThis.oGdmSummary["TO_PAY"]["Quantity"] = oGbThis.oGdmSummary["TO_PAY"]["Quantity"] + dQuantity;
                oGbThis.oGdmSummary["TO_PAY"]["Amount"] = oGbThis.oGdmSummary["TO_PAY"]["Amount"] + dAmount;

            } else if (oGdmDetailRow.LrPaymentType.Code === ManageGdmSummary.PayTypeRowIdValues["PAID"]) {
                oGbThis.oGdmSummary["PAID"]["GCCount"] = oGbThis.oGdmSummary["PAID"]["GCCount"] + 1;
                oGbThis.oGdmSummary["PAID"]["Weight"] = oGbThis.oGdmSummary["PAID"]["Weight"] + dWeight;
                oGbThis.oGdmSummary["PAID"]["Quantity"] = oGbThis.oGdmSummary["PAID"]["Quantity"] + dQuantity;
                oGbThis.oGdmSummary["PAID"]["Amount"] = oGbThis.oGdmSummary["PAID"]["Amount"] + dAmount;
            }
            sRowIdList = sRowIdList + ',' + oGdmDetailRow.LrPaymentType.Code;
        });
        //oGbThis.sDebugInfo = JSON.stringify(oGbThis.oGdmSummary) + '[' + sRowIdList + ']';
    },
    calculateGdmSummary: function (details: any[]): Summary[] {
        console.log("refreshGdmSummaryData", details);
        const summaryMap = details.reduce((acc, detail) => {
            const payType = detail.LrPaymentType.Text;
            if (!acc[payType]) {
                acc[payType] = {
                    payType: payType,
                    dktCount: 0,
                    quantity: 0,
                    weight: 0,
                    amount: 0
                };
            }

            acc[payType].dktCount = Number(acc[payType].dktCount) + Number(1);
            acc[payType].quantity = Number(acc[payType].quantity) + Number(detail.LrQuantity);
            acc[payType].weight = Number(acc[payType].weight) + Number(detail.LrActualWeight);
            acc[payType].amount = Number(acc[payType].amount) + Number(detail.LrAmount);

            return acc;
        }, {});
        oGbThis.oSummary = Object.values(summaryMap);
        return Object.values(summaryMap);
    }
}


ManageGdmClientValidations = {
    isGdmEntryReadyToSave: function (): string {
        let sValidationResult: string = ManageGdmClientValidations.checkGdmHeaderData(),
            nMaxGcNosAllowed: number = parseInt(oGbThis.oAppVariables["MAX_ITEM_IN_GDM"]),
            aNonDeletedGdmDetails: any[] = [], nNoOfGcNosInGdm: number = 0,
            lIsFtlGdmEntry: boolean = ManageGdmTypeState.CodeWiseRefText[oGbThis.oGdmDataEntity.gdmHead.GdmType.Code] === 'FTL_GDM' ? true : false;

        if (sValidationResult.length < 1) {
            aNonDeletedGdmDetails = ManageGdmGcDataActions.getNonDeletedGdmDetails();
            nNoOfGcNosInGdm = aNonDeletedGdmDetails.length;

            if (nNoOfGcNosInGdm < 1) {
                sValidationResult = 'Please add at least one GC to GDM';
            } else if (lIsFtlGdmEntry) {
                if (nNoOfGcNosInGdm > 1) {
                    sValidationResult = "For FTL Gdm Type only one GC can be added into GDM.";
                }
            } else if (nNoOfGcNosInGdm > nMaxGcNosAllowed) {
                sValidationResult = "Number of GCs added are '{0}'. It exceeded max limit, only '{1}' GCs can be added into GDM.";
                sValidationResult = sValidationResult.replace('{0}', nNoOfGcNosInGdm.toString()).replace('{1}', nMaxGcNosAllowed.toString());
            }
        }
        // ManageMsgPanel.showScreenMessage('info', 'GDM data valid to save', oGbThis);
        return sValidationResult;
    },
    checkGdmHeaderData: function (): string {
        let sHeaderDataMsg: string = '', aInvalidFields: string[] = [],
            aHeaderMandaotryFields: any[] = [
                { "Field": "ToBranch", "Label": "To Branch" },
                { "Field": "VehicleRtoNo", "Label": "Vehicle No" },
                { "Field": "VehicleType", "Label": "Vehicle Type" },
                { "Field": "VehicleVendor", "Label": "Vehicle Vendor" },
                { "Field": "VehicleNature", "Label": "Vehicle Nature" }
                //          { "Field": "Loader", "Label": "Loader" },
                //          { "Field": "Supervisor", "Label": "Supervisor" }
            ];

        aHeaderMandaotryFields.forEach(oElement => {
            if (oGbThis.oGdmDataEntity.gdmHead[oElement.Field].Code === '-1') {
                aInvalidFields.push(oElement.Label);
            }
        });

        if (aInvalidFields.length > 0) {
            sHeaderDataMsg = 'Please enter data for ({0}).'.replace('{0}', aInvalidFields.join());
        }

        if (oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Code !== '-1') {

            let vehicleNo = oGbThis.oGdmDataEntity.gdmHead.VehicleRtoNo.Text;

            const validationMsg = UtilityService.validateVehicleNumber(vehicleNo);

            if (validationMsg) {
                return validationMsg;
            }
        }
        return sHeaderDataMsg;
    }
}

ManageControllingBranchFilter = {
    getReportingBranchRowIds: function (): string {
        let aRowIds: string[] = [], sRetValue: string = "";
        oGbThis.aReportingBranches.forEach(function (oReportingBranch: ObjectReference) {
            aRowIds.push(oReportingBranch.Code);
        });
        sRetValue = aRowIds.join(",");
        // console.log("getReportingBranchRowIds",sRetValue)
        return sRetValue;
    },
    resetControllingBranchFilter: function (aReportingBranches: any[]): void {
        oGbThis.oToControllingBranch = EMPTY_OBJECTREF_DATA;
        oGbThis.oComboDialogService.clearComboTexts("ToControlBranch");
        oGbThis.aReportingBranches = [];
    },
    deleteReportingBranch: function (sReportingBranchCode: string): void {
        let nReportingBranchIndex: number = -1, lFound: boolean = false;

        if (oGbThis.aReportingBranches.some(function (oReportingBranchCode: ObjectReference, nIndex: number, aArray: ObjectReference[]) {
            lFound = (oReportingBranchCode.Code === sReportingBranchCode) ? true : false;
            if (lFound) { nReportingBranchIndex = nIndex; }
            return lFound;
        })) {
            console.log('Reporting branch user deleted is ' + JSON.stringify(oGbThis.aReportingBranches[nReportingBranchIndex]));
            oGbThis.aReportingBranches.splice(nReportingBranchIndex, 1);
        }
    },
    getReportingBranchesForSelectingGcs: function (sControllingBranchRowId: string): void {
        let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

        let sContext = 'getReportingBranchesForSelectingGcs',
            oInputParms: any = {
                "sLoginBranchRowId": oSessionData.LoginBranch.Code,
                "sControllingBranchRowId": oGbThis.oToControllingBranch.Code
            },
            oDataInPackets: any = { "ReportingBranchesParms": JSON.stringify(oInputParms) };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
            if (oApiResponse.Result < 0) {
                ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
                ManageControllingBranchFilter.resetControllingBranchFilter();
            } else {
                if (oApiResponse.DataOutPackets["ReportingBranchList"].length > 0) {
                    oGbThis.aReportingBranches = JSON.parse(oApiResponse.DataOutPackets["ReportingBranchList"]);
                } else {
                    ManageControllingBranchFilter.resetControllingBranchFilter();
                }
                ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            }
        });
    }
};
