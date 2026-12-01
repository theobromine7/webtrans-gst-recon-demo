
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
  IonChip,
  IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment, IonFooter
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';

import { personOutline } from 'ionicons/icons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle, saveOutline
} from 'ionicons/icons';
import { LookupService } from 'src/framework/core/lookup.service';
import { LookupFieldComponent, LookupItem } from 'src/app/shared/lookup-field.component';
import { LocalStorageService } from 'src/framework/core/localstorage.service';

import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference } from 'src/framework/core/core-models';
//import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { AlertController } from '@ionic/angular';
//import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';
import { Optional, Inject } from '@angular/core';


let sGbComponentId = 'LGT_VEHICLE';
let oGbThis: any = null;
//let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let sGbEntityIndentRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-vehicle',
  templateUrl: './vehicle.page.html',
  styleUrls: ['./vehicle.page.scss'],
  standalone: true,
  imports: [IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, IonFooter, LookupFieldComponent],
})
export class VehiclePage implements OnInit {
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
  isVehicleInputDisabled: boolean = false;
  public tableHeaders: string[] = [];
  // constructor
  //   (
  //     private oActivatedRoute: ActivatedRoute,
  //     private oRouter: Router,
  //     public oRestApiService: RestApiService,
  //     public oRafaiOrmWrapper: RafaiOrmWrapper,
  //     private oComboDialogService: ComboDialogService,
  //     private oRenderer: Renderer2,
  //     private oManageClientData: ManageClientData,
  //     private oLocalStorageService: LocalStorageService,
  //     @Optional() public dialogRef: MatDialogRef<VehiclePage>,
  //     @Optional() @Inject(MAT_DIALOG_DATA) public data: any
  //   ) { this.isModal = data?.isModal ?? false; }

  constructor(public dialog: MatDialog,
    public ngZone: NgZone, private modalController: ModalController,
    private alertController: AlertController,
    private navCtrl: NavController,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oActivatedRoute: ActivatedRoute,
    private featuresService: featuresService,
    private oRestApiService: RestApiService,
    private router: Router,
    private oLocalStorageService: LocalStorageService,
    private oLookupService: LookupService,
    @Optional() public dialogRef: MatDialogRef<VehiclePage>,
    @Optional() @Inject(MAT_DIALOG_DATA) public data: any) {
    this.isModal = !!this.data?.isModal;
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet, saveOutline });
  }

  @ViewChildren('VehicleVendor,VehicleType,VehicleOwnership,CostCenter,Branch,DriverContact', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
  //@ViewChild('vehicleEntryModal', { static: false }) modalElementRef!: ElementRef;
  //@ViewChild('vehicleModal', { static: false }) vehicleModalRef!: ElementRef;

  oDataEntity: any = {};
  oDataEntityWithNewEntryData: any = {};
  oDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  modalInstance: any;
  sDebugInfo: string = '';
  sUxMsgHead: string = '';
  sUxMsgMode_head: string = '';
  // lPageDataLoaded: Promise<boolean>;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);

  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();

  //oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  isModal: boolean = false;
  forceNew: boolean = false;
  //@Input() entryId: string = '-1';
  showModal: boolean = false;

  // ngOnInit(): void {

  //   oGbThis = this;

  //   if (this.data?.vehicle?.EntityRowId) {
  //     sGbEntityRowId = this.data.vehicle.EntityRowId;
  //   } else {
  //     sGbEntityRowId = '-1';
  //   }

  async ngOnInit(): Promise<void> {

    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      //sGbLegacySessionId = params['LegacySessionId'],
      sGbEntityRowId = params['EntityRowId']
      sGbEntityIndentRowId = params['EntityIndentRowId'];
      // console.log('Entity Row ID:', sGbEntityRowId);
    });

    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId'] ? params['EntityRowId'] : "-1";
      //sGbEntityRowId = oGbThis.entryId !== '-1' ? oGbThis.entryId : sGbEntityRowId;
      // sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

  }

  /**
   * Guarantees the nested reference objects the form binds to.
   *
   * Different API builds return this entity with the ObjectReference members
   * either populated, null or missing. A missing one makes its binding throw
   * while the template is being set up, and the fields render as empty boxes
   * with no label - the form looks blank even though the page loaded.
   */
  private ensureVehicleModelShape(): void {
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    const oModel = oGbThis.oDataEntity.vehicleMasterDataModel =
      oGbThis.oDataEntity.vehicleMasterDataModel || {};

    ['VehicleVendorAccount', 'VehicleType', 'VehicleOwnership', 'VehicleOwnershipType',
     'VehicleOwnerContact', 'CostCenter', 'Branch']
      .forEach((sField: string) => {
        if (!oModel[sField]) { oModel[sField] = { Code: '-1', Text: '' }; }
      });

    if (oModel.RtoNumber === undefined || oModel.RtoNumber === null) { oModel.RtoNumber = ''; }
  }

  onCloseClickVehicle(): void {
    this.closeAsModal();
  }

  /** Dismiss whichever host opened this page: Ionic modal, MatDialog or route. */
  private closeAsModal(oResult?: any): void {
    if (this.dialogRef) { this.dialogRef.close(oResult); return; }
    if (this.isModal) { void this.modalController.dismiss(oResult); return; }
    oGbThis.navCtrl.back();
  }

  ///combo//

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity?.vehicleMasterDataModel)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVendorForVehicle':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectVehicleTypeForVehicle':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectOwnerForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCostCenterForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectLinkToBranchForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectDriverForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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
      case 'SelectVendorForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership.Code = aSelectedRecords[0].Vehicle_Owner_Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership.Text = aSelectedRecords[0].Vehicle_Owner_Text;

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity, 'VehicleOwnership', 'VehicleOwnership');

        sComboTargetId = 'VehicleVendor';
        break;
      case 'SelectVehicleTypeForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'VehicleType';
        break;
      case 'SelectOwnerForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'VehicleOwnership';
        break;
      // case 'SelectCostCenterForVehicle':
      //   oGbThis.oDataEntity.CostCenter.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.CostCenter.Text = aSelectedRecords[0].Text;
      //   // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //   sComboTargetId = 'CostCenter';
      //   break;
      // case 'SelectLinkToBranchForVehicle':
      //   oGbThis.oDataEntity.Branch.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.Branch.Text = aSelectedRecords[0].Text;
      //   // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //   sComboTargetId = 'Branch';
      //   break;
      // case 'SelectDriverForVehicle':
      //   oGbThis.oDataEntity.DriverContact.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.DriverContact.Text = aSelectedRecords[0].Text;
      //   // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //   sComboTargetId = 'DriverContact';
      //   break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  filteredCustomers: ObjectReference[] = [];
  filteredLocations: ObjectReference[] = [];
  filteredBusinessUnits: ObjectReference[] = [];
  // Server-backed searches for the bottom-sheet lookups, same combo config ids
  // the old data-xcombo inputs used.
  readonly searchVendor = this.oLookupService.fromComboConfig('SelectVendorForVehicle');
  readonly searchVehicleType = this.oLookupService.fromComboConfig('SelectVehicleTypeForVehicle');
  readonly searchVehicleOwner = this.oLookupService.fromComboConfig('SelectOwnerForVehicle');

  /** Fixed-list dropdowns (Vehicle Nature) write straight back to their field. */
  onDropdownPicked(target: any, item: LookupItem): void {
    if (!target || !item) { return; }
    target.Code = item.Code;
    target.Text = item.Text;
  }

  filteredVehicleOwnerContact: ObjectReference[] = [];
  filteredVehicleType: ObjectReference[] = [];
  filteredVehicle: ObjectReference[] = [];
  filteredItemDescriptions: any[] = [];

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

        case 'VehicleVendor':
          configId = 'SelectVendorForVehicle';
          customParms = {
            //nCustomer: oGbThis.oDataEntity?.LrHead?.VehicleNo?.Code
          };
          break;
        case 'VehicleType':
          configId = 'SelectVehicleTypeForVehicle';
          customParms = {
            //nCustomer: oGbThis.oDataEntity?.LrHead?.VehicleNo?.Code
          };
          break;
        // case 'VehicleOwnerContact':
        //   configId = 'SelectOwnerForVehicle';
        //   customParms = {
        //     //nCustomer: oGbThis.oDataEntity?.LrHead?.VehicleNo?.Code
        //   };
        //   break;

        case 'VehicleOwnership':
          configId = 'SelectOwnerForVehicle';
          customParms = {
            //nCustomer: oGbThis.oDataEntity?.LrHead?.VehicleNo?.Code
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
          if (oApiResponse?.oDataOutPackets) {
            const aServerConfigs = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);
            const suggestions = aServerConfigs?.SearchDataResult?.resultDataRows || [];

            switch (fieldType) {

              case 'VehicleVendor':
                oGbThis.filteredVehicle = suggestions;

                break;
              case 'VehicleType':
                oGbThis.filteredVehicleType = suggestions;

                break;
              // case 'VehicleOwnerContact':
              //   oGbThis.filteredVehicleOwnerContact = suggestions;

              //   break;

              case 'VehicleOwnership':
                oGbThis.filteredVehicleOwnerContact = suggestions;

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

      case 'VehicleVendor': oGbThis.filteredVehicle = []; break;
      case 'VehicleType': oGbThis.filteredVehicleType = []; break;
      // case 'VehicleOwnerContact': oGbThis.filteredVehicleOwnerContact = []; break;
      case 'VehicleOwnership': oGbThis.filteredVehicleOwnerContact = []; break;


    }
  }

  // Select suggestion
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {


      case 'VehicleVendor':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        // oGbThis.oDataEntity.LrHead.VehicleNo.Code = aSelectedRecords[0].Code;
        // oGbThis.oDataEntity.LrHead.VehicleNo.Text = aSelectedRecords[0].Text;


        oGbThis.filteredVehicle = [];
        break;
      case 'VehicleType':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };


        oGbThis.filteredVehicleType = [];
        break;
      // case 'VehicleOwnerContact':
      //   oGbThis.oDataEntity.VehicleOwnerContact = {
      //     Code: suggestion.Code,
      //     Text: suggestion.Text
      //   };


      //   oGbThis.filteredVehicleOwnerContact = [];
      //   break;

      case 'VehicleOwnership':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };


        oGbThis.filteredVehicleOwnerContact = [];
        break;

    }
  }
  clearField(fieldType: string) {
    switch (fieldType) {


      case 'VehicleVendor':
        this.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount = { Code: '', Text: '' };
        this.filteredVehicle = [];
        break;
      case 'VehicleType':
        this.oDataEntity.vehicleMasterDataModel.VehicleType = { Code: '', Text: '' };
        this.filteredVehicleType = [];
        break;
      // case 'VehicleOwnerContact':
      //   this.oDataEntity.VehicleOwnerContact = { Code: '', Text: '' };
      //   this.filteredVehicleOwnerContact = [];
      //   break;

      case 'VehicleOwnership':
        this.oDataEntity.vehicleMasterDataModel.VehicleOwnership = { Code: '', Text: '' };
        this.filteredVehicleOwnerContact = [];
        break;
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": "" };

    switch (sSearchDataConfigId) {
      case 'SelectVendorForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount = oEmptyFk;
        sFieldName = 'VehicleVendor';
        break;

      case 'SelectVehicleTypeForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType = oEmptyFk;
        sFieldName = 'VehicleType';
        break;

      case 'SelectOwnerForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership = oEmptyFk;
        sFieldName = 'VehicleOwnership';
        break;

      // case 'SelectCostCenterForVehicle':
      //   oGbThis.oDataEntity.vehicleMasterDataModel.CostCenter = oEmptyFk;
      //   sFieldName = 'CostCenter';
      //   break;
      // case 'SelectLinkToBranchForVehicle':
      //   oGbThis.oDataEntity.vehicleMasterDataModel.Branch = oEmptyFk;
      //   sFieldName = 'Branch';
      //   break;

      case 'SelectDriverForVehicle':
        oGbThis.oDataEntit.vehicleMasterDataModely.DriverContact = oEmptyFk;
        sFieldName = 'DriverContact';
        break;

      default:
    }
    return oPageFkFieldsKeys;
  }

  //combo end

  onFormChangeEvent(oEvent: any) {
  }

  onClickGoToVehicleList(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "/App/VehicleList";

    oGbThis.oRouter.navigate([sRoutePath],
      {
        queryParams:
        {
          //LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: sEntityRowId
        },
        queryParamsHandling: null
      }
    );
  }


  onClickGoTovehicleEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "App/vehicleentry";
    //const currentRoute = oGbThis.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "OBJECT_STATUS,VEHICLE_OWNER_TYPE,ENGINE_TYPE",
      "EntityRowId": this.forceNew || this.data?.forceNew ? '-1' : sGbEntityRowId
    };
    this.isVehicleInputDisabled = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.ensureVehicleModelShape();
      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      console.log("DataEntity", oGbThis.oDataEntity);
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      console.log("oAppDataLists", oGbThis.oAppDataLists);
      // Opened as an Ionic modal, isModal arrives through componentProps before
      // this callback runs, so keep it; data?.isModal only covers MatDialog.
      oGbThis.isModal = oGbThis.isModal || oGbThis.data?.isModal || false;
      if (oGbThis.data?.vehicle) {
        oGbThis.oDataEntity = { ...oGbThis.data.vehicle };
      }

      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.CreatedIP = oGbThis.oLocalIp;

        // const defaultVehicleNature = oGbThis.oAppDataLists.VEHICLE_OWNER_TYPE.find((option: any) => option.Text === 'MARKET');
        // if (defaultVehicleNature) {
        //   oGbThis.oDataEntity.VehicleOwnership.Code = defaultVehicleNature.Code;
        //   oGbThis.oDataEntity.VehicleOwnership.Text = defaultVehicleNature.Text;
        // }
      }

      if (sGbEntityRowId !== '-1') {
        oGbThis.oDataEntity.UpdatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.UpdateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.UpdatedIP = oGbThis.oLocalIp;
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });

  }

  onApplistDropchange(dp: string) {
    switch (dp) {

      // case 'VEHICLE_OWNER_TYPE':
      //   const VEHICLE_OWNER_TYPE = oGbThis.oAppDataLists.VEHICLE_OWNER_TYPE.find(
      //     (option: any) => option.Code === oGbThis.oDataEntity.VehicleOwnership.Code
      //   );
      //   if (VEHICLE_OWNER_TYPE) {
      //     oGbThis.oDataEntity.VehicleOwnership.Text = VEHICLE_OWNER_TYPE.Text;
      //   }
      //   console.log('package type', oGbThis.oDataEntity.VehicleOwnership.Code, oGbThis.oDataEntity.VehicleOwnership.Text);
      //   break;


      default:
    }
  }



  isSubmitting: boolean = false;

  // async SaveEntity(oEvent: any): Promise<void> {
  //   if (oGbThis.isSubmitting) {
  //     return;
  //   }
  //   oGbThis.isSubmitting = true;
  //   // oGbThis.oDataEntity.CreatedIP = oGbThis.oLocalIP;
  //   // oGbThis.oDataEntity.UpdatedIP = oGbThis.oLocalIP;
  //   let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
  //     oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
  //     sContext = 'saveEntityGraph',
  //     lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.vehicleMasterDataModel);

  //   const invalidField = oGbThis.validateForm();
  //   if (invalidField) {
  //     oGbThis.isSubmitting = false;
  //     // ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}`);
  //     // return;
  //     const alertEl = await this.alertController.create({
  //       header: 'Validation Error',
  //       message: `Please select ${invalidField}.`,
  //       buttons: ['OK']
  //     });

  //     await alertEl.present();
  //     return;
  //   }

  //   (document.activeElement as HTMLElement)?.blur();
  //   const alertEl = await this.alertController.create({
  //     header: 'Confirm Save',
  //     message: 'Are you sure you want to Save Entry?',
  //     buttons: [
  //       {
  //         text: 'Cancel',
  //         role: 'cancel',
  //         handler: () => {
  //           oGbThis.isSubmitting = false;
  //         }
  //       },
  //       {
  //         text: 'Yes',
  //         handler: () => {

  //           oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
  //             if (oApiResponse.Result < 0) {
  //               console.error(oApiResponse.ErrorMsg);
  //               oGbThis.oComboDialogService.openInfoDialog(
  //                 MsgType.Error,
  //                 '',
  //                 oApiResponse.ErrorMsg,
  //                 ['ok']
  //               );

  //             } else {
  //               console.log("datapass", oApiResponse);

  //               if (oGbThis.isModal) {
  //                 const saved = oGbThis.oDataEntityWithNewEntryData;
  //                 oGbThis.dialogRef.close({
  //                   newVehicleSaved: true,
  //                   Vehicle_Code: saved.RowId,
  //                   Vehicle_Text: saved.RtoNumber,
  //                   fullVehicleObject: saved
  //                 });
  //               }

  //               const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
  //               const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
  //               console.log('Data saved successfully:', oApiResponse.DataOutPackets);

  //               oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
  //                 .afterClosed().subscribe(() => {

  //                   if (oGbThis.isModal) {
  //                     oGbThis.dialogRef.close({
  //                       newVehicleSaved: true,
  //                       Vehicle_Code: oGbThis.oDataEntityWithNewEntryData.RowId,
  //                       Vehicle_Text: oGbThis.oDataEntityWithNewEntryData.RtoNumber,
  //                       statusMessage: oApiResponse.DataOutPackets["StatusMsg"]
  //                     });
  //                   }
  //                   else {
  //                     //let sRoutePath: string = "/App/vehicleentry";
  //                     // if (sGbEntityRowId > '0') {
  //                     //   sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
  //                     //   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                     //     oGbThis.oRouter.navigate([sRoutePath], {
  //                     //       queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
  //                     //     });
  //                     //   });
  //                     // } else if (sGbEntityRowId === '-1') {
  //                     //   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                     //     oGbThis.oRouter.navigate([sRoutePath], {
  //                     //       queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
  //                     //     });
  //                     //   });
  //                     // }

  //                     let sRoutePath: string = "/App/vehicleentry";

  //                     oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {

  //                       oGbThis.oRouter.navigate([sRoutePath], {
  //                         queryParams: { EntityRowId: '-1' },
  //                         queryParamsHandling: null
  //                       });

  //                     });
  //                   }
  //                 });
  //               console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  //               console.log('New Party Data', oGbThis.oDataEntityWithNewEntryData);
  //             }
  //             oGbThis.isSubmitting = false;
  //           });
  //         }
  //       }
  //     ]
  //   });
  //   await alertEl.present();
  // }

  async SaveEntity(oEvent: any): Promise<void> {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { saveEntityGraph: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    // const invalidField = oGbThis.validateForm();
    // if (invalidField) {
    //   oGbThis.isSubmitting = false;
    //   const alertEl = await this.alertController.create({
    //     header: 'Validation Error',
    //     message: `Please select ${invalidField}.`,
    //     buttons: ['OK']
    //   });
    //   await alertEl.present();
    //   return;
    // }
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}`);
      return;
    }
    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        try {
          if (oApiResponse.Result < 0) {
            oGbThis.oComboDialogService.openInfoDialog(
              MsgType.Error,
              '',
              oApiResponse.ErrorMsg,
              ['ok']
            );
            return;
          }
          console.log('Save Response:', oApiResponse);
          console.log('Vehicle. Response:', oApiResponse.DataOutPackets.DocEntityId);
          console.log('Vehicle. Response:', oApiResponse.DataOutPackets.DocRowId);
          // console.log('all Response:', oApiResponse.DataOutPackets.DataEntity);
          const responseData = JSON.parse(oApiResponse.DataOutPackets.DataEntity);

          console.log('vehicleMasterDataModel:', responseData.vehicleMasterDataModel);

          // DataEntity Parse
          if (oApiResponse?.DataOutPackets?.DataEntity) {
            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets.DataEntity
            );
          }

          console.log('neww:', oGbThis.oDataEntity)
          // DataEntityWithNewEntryData Parse (Safe)
          if (oApiResponse?.DataOutPackets?.DataEntityWithNewEntryData) {
            oGbThis.oDataEntityWithNewEntryData = JSON.parse(
              oApiResponse.DataOutPackets.DataEntityWithNewEntryData
            );
          } else {
            // fallback
            oGbThis.oDataEntityWithNewEntryData = oGbThis.oDataEntity;
          }
          if (oGbThis.isModal) {
            const saved = oGbThis.oDataEntityWithNewEntryData;

            oGbThis.closeAsModal({
              newVehicleSaved: true,
              // CN Entry writes these two straight into lrHead.VehicleNo.
              VehicleRowId: oApiResponse.DataOutPackets.DocRowId,
              RtoNumber: oApiResponse.DataOutPackets.DocEntityId,
              Vehicle_Code: oApiResponse.DataOutPackets.DocRowId,
              Vehicle_Text: oApiResponse.DataOutPackets.DocEntityId,
              fullVehicleObject: saved
            });
            return;
          }
          const statusMessage = oApiResponse?.DataOutPackets?.StatusMsg || 'Data Saved Successfully';
          oGbThis.oComboDialogService
            .openInfoDialog(
              'Save',
              'Save Status',
              statusMessage,
              ['ok']
            )
          // .afterClosed().subscribe(() => {
          //   if (oGbThis.isModal) {
          //     const saved = oGbThis.oDataEntityWithNewEntryData || {};
          //     oGbThis.dialogRef.close({
          //       newVehicleSaved: true,
          //       Vehicle_Code:
          //         saved.RowId ||
          //         saved.Vehicle_Code ||
          //         '',
          //       Vehicle_Text:
          //         saved.RtoNumber ||
          //         saved.Vehicle_Text ||
          //         '',
          //       fullVehicleObject: saved,
          //       statusMessage: statusMessage
          //     });
          //   } else {
          //     let sRoutePath = '/App/vehicleentry';
          //     oGbThis.oRouter
          //       .navigateByUrl('/poc', {
          //         skipLocationChange: true
          //       })
          //       .then(() => {
          //         oGbThis.oRouter.navigate(
          //           [sRoutePath],
          //           {
          //             queryParams: {
          //               EntityRowId: '-1'
          //             },
          //             queryParamsHandling: null
          //           }
          //         );

          //       });
          //   }
          // });
        } catch (error) {
          console.error('Save Parse Error:', error);
          oGbThis.oComboDialogService.openInfoDialog(
            MsgType.Error,
            '',
            'Error while processing save response.',
            ['ok']
          );
        }
        finally {
          oGbThis.isSubmitting = false;
        }
      }
    );
  }

  validateForm(): string | null {
    const requiredFields = [
      { value: oGbThis.oDataEntity?.vehicleMasterDataModel?.RtoNumber, name: 'Rto Number' },
      { value: oGbThis.oDataEntity?.vehicleMasterDataModel?.VehicleVendorAccount?.Code, name: 'Vendor', isNumeric: true, minValue: 1 },
      { value: oGbThis.oDataEntity?.vehicleMasterDataModel?.VehicleType?.Code, name: 'Vehicle Type', isNumeric: true, minValue: 1 },
      { value: oGbThis.oDataEntity?.vehicleMasterDataModel?.VehicleOwnership?.Code, name: 'Vehicle Owner', isNumeric: true, minValue: 1 },
      { value: oGbThis.oDataEntity?.vehicleMasterDataModel?.VehicleOwnershipType?.Code, name: 'Vehicle Nature', isNumeric: true, minValue: 1 }

    ];

    // Conditionally add the 'Vehicle Owner' field for validation only when it is not a modal

    if (!oGbThis.isModal) {
      requiredFields.push({ value: oGbThis.oDataEntity?.vehicleMasterDataModel?.VehicleOwnership?.Code, name: 'Vehicle Owner', isNumeric: true, minValue: 1 });
    }

    let consolidatedMessage = '';

    for (const field of requiredFields) {
      const { value, name, isNumeric, minValue } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      }
      else if (isNumeric && (isNaN(value) || value < (minValue || 0))) {
        consolidatedMessage += `${name}, `;
      }
    }

    // // Validate PhoneNumber if it is provided
    // const phoneNumber = oGbThis.oDataEntity?.PhoneNumber;
    // if (phoneNumber && (phoneNumber.toString().length !== 10 || isNaN(phoneNumber))) {
    //   consolidatedMessage += `Phone Number must be a 10-digit number, `;
    // }

    const phoneNumber = oGbThis.oDataEntity?.PhoneNumber;

    // Only perform validation if phoneNumber has a value
    if (phoneNumber) {
      // Convert to string and check length and if it's a number
      if (phoneNumber.toString().length !== 10 || isNaN(phoneNumber)) {
        consolidatedMessage += `Phone Number must be a 10-digit number, `;
      }
    }

    // Validate Insurance Dates
    const insuranceFrom = oGbThis.oDataEntity?.InsuranceFrom ? new Date(oGbThis.oDataEntity.InsuranceFrom) : null;
    const insuranceTo = oGbThis.oDataEntity?.InsuranceTo ? new Date(oGbThis.oDataEntity.InsuranceTo) : null;

    if (insuranceFrom && insuranceTo && insuranceTo <= insuranceFrom) {
      consolidatedMessage += `Insurance To date must be greater than Insurance From date, `;
    }


    // Final error message construction
    if (consolidatedMessage) {
      consolidatedMessage = ` or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ')')}`;
    }

    return consolidatedMessage || null;
  }


  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;

    // switch (sControlId) {
    //   case 'VehicleNo':
    //     if (this.isVehicleInputDisabled) {
    //       lRetValue = true;
    //     }
    //     break;

    //   default:
    // }

    return lRetValue;
  }

  closeDatePicker(event: Event) {
    (event.target as HTMLInputElement).blur();
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
