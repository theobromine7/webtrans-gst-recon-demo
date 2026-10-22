
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import {
  IonChip,
  IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
} from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import { personOutline } from 'ionicons/icons';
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
import { ColDef } from 'ag-grid-community';


let sGbComponentId = 'LGT_PARTY_MASTER';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let sGbEntityIndentRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-party',
  templateUrl: './party.page.html',
  styleUrls: ['./party.page.scss'],
  standalone: true,
  imports: [IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule],
})
export class PartyPage implements OnInit {
  isEditMode: boolean = false;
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
    @Optional() public dialogRef: MatDialogRef<PartyPage>,
    @Optional() @Inject(MAT_DIALOG_DATA) public data: any) {
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });
  }

  // @ViewChildren('RecoveryBranch,CustBranch,partyMasterArea,CityId,CountryId,AddressStateId,AddressDistrictId,Region,btnadddepartment,BillAddress,Rout,CustLedger,BillingStation,Customer,partyMasterAreas,City,AddressDistrict,AddressState,RegionParty,AddressCountry,AddressStateIdGST,HolidayBranch,Employee,LocalRoute', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;
  @ViewChild('fileInput') fileInput!: ElementRef;
  // @ViewChild('agGrid') agGrid!: AgGridAngular;
  // @ViewChild('salesGrid') salesGrid!: AgGridAngular;
  // @ViewChild('holidayGrid') holidayGrid!: AgGridAngular;
  // @ViewChild('contactGrid') contactGrid!: AgGridAngular;
  // @ViewChild('billingcycleGrid') billingcycleGrid!: AgGridAngular;
  // @ViewChild('weeklyoffGrid') weeklyoffGrid!: AgGridAngular;
  oDataEntity: any = {};
  oAddressDetailEmptyRecord: any = {};
  sAddressDetailEmptyRecord: string = '';
  oSalesExecutiveDetailEmptyRecord: any = {};
  sSalesExecutiveDetailEmptyRecord: string = '';
  oHolidayDetailEmptyRecord: any = {};
  sHolidayDetailEmptyRecord: string = '';
  oContactDetailEmptyRecord: any = {};
  sContactDetailEmptyRecord: string = '';
  oBillingCycleDetailEmptyRecord: any = {};
  sBillingCycleDetailEmptyRecord: string = '';
  oWeeklyOffDetailEmptyRecord: any = {};
  sWeeklyOffDetailEmptyRecord: string = '';
  AddressEmptyRecord: any = {};
  DeptDetailRecord: any = {};
  DetailEmptyRecord: any;
  sDetailEmpty: any = {};
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sDebugInfo: string = '';
  // lPageDataLoaded: Promise<boolean>;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  nComboSetupStage: number = 0;
  // oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  isBillingSameAsShipping: boolean = false;
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  salesColumnDefs: ColDef[] = [];
  salesRowData: any[] = [];
  holidayColumnDefs: ColDef[] = [];
  holidayRowData: any[] = [];
  contactColumnDefs: ColDef[] = [];
  contactRowData: any[] = [];
  billingcycleColumnDefs: ColDef[] = [];
  billingcycleRowData: any[] = [];
  weeklyoffColumnDefs: ColDef[] = [];
  weeklyoffRowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 100,
  };
  sActiveDataTab: string = 'Basic';
  currentFileName: string = "";
  selectedFiles: File[] = [];
  editingIndex: number | null = null;
  stateRowId: any = '';
  editingAddressRowId: number | null = null;

  isModal: boolean = false;
  //@Input() entryId: string = '-1';
  showModal: boolean = false;
  modalInstance: any;

  // ngOnInit(): void {

  //   oGbThis = this;

  //   oGbThis.oActivatedRoute.queryParams.subscribe(params => {
  //     sGbLegacySessionId = params['LegacySessionId'];
  //     sGbEntityRowId = params['EntityRowId'];
  //   });
  //   oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
  //   oGbThis.getPMEntryPageData();

  // }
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
    oGbThis.getPMEntryPageData();

  }

  onCloseClickVehicle(): void {
    oGbThis.dialogRef.close();
  }
  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }

  ///combo//

  // ngAfterViewChecked() {
  //   if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
  //     console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
  //     oGbThis.nComboSetupStage = 1;
  //     oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
  //       oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
  //       oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
  //   }
  // }

  // onClickBackToViewList(oEvent: any) {
  //   let sRoutePath: string = "partylist";
  //   oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
  //   );
  // }

  // onClickBackToViewList(oEvent: any) {
  //   let sRoutePath: string = "asset-transfer-viewlist";
  //   oGbThis.oRouter.navigate([sRoutePath], {queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
  //   );
  // }  

  getExcludeRowIdsFor(): string {

    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.busCustDept),


      aPartyRowIds: string[] = [],
      sPartyRowIds: string = "";

    // // Add UserRoleRowId.Code from userRolemapping

    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.DeptToBusDeptId?.Code) {
        aPartyRowIds.push(oDeptDetail.DeptToBusDeptId.Code);
      }
    });


    // Optional: filter out rowIds if they meet a specific deletion condition
    // Example: exclude rowIds that are to be deleted (you can modify this logic)
    // aLhsRowIds = aLhsRowIds.filter(id => !idsToDelete.includes(id));

    sPartyRowIds = aPartyRowIds.join(',');

    return sPartyRowIds;
  }


  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partyMaster)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVendorForVehicle':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectBranchForPartyMaster':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'selectAreaForPartyMaster':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromCity':
        break;
      case 'SelectFromCityParty':
        break;
      case 'SelectStateLocationPartyMaster':
        break;
      case 'SelectDistrictForParty_Master':
        break;
      case 'SelectDistrictForParty_MasterBilling':
        break;
      case 'SelectStateLocationMaster':
        break;
      case 'SelectRegionForParty_MasterBilling':
        break;
      case 'SelectCountryForParty_Master':
        break;
      case 'SelectRegionForParty_Master':
        break;
      case 'SelectRoutForParty_Master':
        break;
      case 'SelectCustomerForPartyMaster':
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oSessionData.LoginUser.Code;
        break;

      case 'SelectDepartmentForUser':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsFor();
        break;

      //   case 'SelectLine1_Party_Master':
      //      // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      //   case 'SelectLine2_Party_Master':
      //     // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //  break;
      case 'SelectAreaForPartyMasterBilling':
        break;
      case 'SelectCountryForParty_MasterBilling':
        break;
      case 'SelectLedgerForParty_Master':
        break;
      case 'SelectFromBranchForRoute':
        break;
      case 'SelectBranchForPartyMasterHoliday':
        break;
      case 'SelectEmployeeForPartyMaster':
        break;
      case 'SelecLocalRouteParty':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      default:
    }

    return oSearchDataSpec;
  }
  ManageLhsEntityState = {
    reloadAllComboData: function () {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyAddress[0],
        'CityId,AddressDistrictId,AddressStateId,AddressCountryId', 'CityId,AddressDistrictId,AddressStateId,AddressCountryId');
    },

  };


  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectBranchForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BusCustBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BusCustBranch.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'CustBranch';
        break;
      case 'selectAreaForPartyMaster':
        oGbThis.oAddressDetailEmptyRecord.AddressAreaId.Code = aSelectedRecords[0].Code;
        oGbThis.oAddressDetailEmptyRecord.AddressAreaId.Text = aSelectedRecords[0].Text;

        //oGbThis.citytext = aSelectedRecords[0].cityname_Text;
        oGbThis.oAddressDetailEmptyRecord.CityId.Code = aSelectedRecords[0].city_Code;
        oGbThis.oAddressDetailEmptyRecord.CityId.Text = aSelectedRecords[0].cityname_Text;

        oGbThis.oAddressDetailEmptyRecord.Pincode = aSelectedRecords[0].pincode;

        oGbThis.oAddressDetailEmptyRecord.AddressDistrictId.Code = aSelectedRecords[0].district_Code;
        oGbThis.oAddressDetailEmptyRecord.AddressDistrictId.Text = aSelectedRecords[0].districtname_Text;

        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Code = aSelectedRecords[0].state_Code;
        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Text = aSelectedRecords[0].state_Text;

        oGbThis.oAddressDetailEmptyRecord.AddressCountryId.Code = aSelectedRecords[0].country_Code;
        oGbThis.oAddressDetailEmptyRecord.AddressCountryId.Text = aSelectedRecords[0].country_Text;

        sShowInDebug = JSON.stringify(oGbThis.oAddressDetailEmptyRecord?.CityId);

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAddressDetailEmptyRecord, 'CityId,AddressStateId,AddressCountryId', 'CityId,AddressStateId,CountryId');
        sComboTargetId = 'partyMasterArea';
        break;
      case 'SelectFromCity':
        oGbThis.oAddressDetailEmptyRecord.CityId.Code = aSelectedRecords[0].Code;
        oGbThis.oAddressDetailEmptyRecord.CityId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CityId';
        break;
      case 'SelectStateLocationMaster':
        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Code = aSelectedRecords[0].Code;
        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressStateId';
        break;
      case 'SelectDistrictForParty_Master':
        oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressDistrictId';
        break;
      case 'SelectCountryForParty_Master':
        oGbThis.oAddressDetailEmptyRecord.AddressCountryId.Code = aSelectedRecords[0].Code;
        oGbThis.oAddressDetailEmptyRecord.AddressCountryId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CountryId';
        break;

      case 'SelectRegionForParty_Master':
        oGbThis.oAddressDetailEmptyRecord.RegionId.Code = aSelectedRecords[0].Code;
        oGbThis.oAddressDetailEmptyRecord.RegionId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Region';
        break;
      // case 'SelectDistrictForParty_Master':
      //   oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.partyAddress[0].AddressDistrictId.Text = aSelectedRecords[0].Text;
      //   // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //   sComboTargetId = 'District';
      //   break;

      // case 'SelectDepartmenttForPartyMaster':
      //   oGbThis.oDataEntity.busCustDept[0].DeptToBusDeptId.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.busCustDept[0].DeptToBusDeptId.Text = aSelectedRecords[0].Text;
      //   // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //   sComboTargetId = 'Department';
      //   break;
      case 'SelectBillingAddress_ForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BillingAddress.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BillingAddress.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'BillAddress';
        break;
      case 'SelectRoutForParty_Master':
        oGbThis.oDataEntity.partyMaster.BusCustRout.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BusCustRout.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Rout';
        break;
      case 'SelectLedgerForParty_Master':
        oGbThis.oDataEntity.partyMaster.BusCustLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BusCustLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustLedger';
        break;
      case 'SelectBillingStationForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BillingStationBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BillingStationBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillingStation';
        break;
      case 'SelectCustomerForPartyMaster':
        oGbThis.oDataEntity.partyMaster.PartyBelongsToCustomer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.PartyBelongsToCustomer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        break;
      case 'SelectDepartmentForUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDepartmentRecord: any = JSON.parse(JSON.stringify(oGbThis.DeptDetailRecord));
          // oNewDepartmentRecord.RowId = UtilityService.getRandomRowId();

          oNewDepartmentRecord.DeptToBusDeptId.Code = oSelectedRecord.Code;
          oNewDepartmentRecord.DeptToBusDeptId.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.busCustDept.push(oNewDepartmentRecord);
          console.log("Details", oGbThis.oDataEntity.busCustDept.DeptToBusDeptId);
          console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnadddepartment';
        break;
      //  case 'SelectLine1_Party_Master': 
      //  oGbThis.AddressEmptyRecord.line1.Code = aSelectedRecords[0].Code;
      //  oGbThis.AddressEmptyRecord.line1.Text = aSelectedRecords[0].Text;
      //  // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //  sComboTargetId = 'Line1';
      //  break;

      //  case 'SelectLine2_Party_Master': 
      //  oGbThis.AddressEmptyRecord.line2.Code = aSelectedRecords[0].Code;
      //  oGbThis.AddressEmptyRecord.line2.Text = aSelectedRecords[0].Text;
      //  // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
      //  sComboTargetId = 'Line2';
      //  break;
      case 'SelectAreaForPartyMasterBilling':
        oGbThis.oDataEntity.partyMaster.Area.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.Area.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.partyMaster.City.Code = aSelectedRecords[0].city_Code;
        oGbThis.oDataEntity.partyMaster.City.Text = aSelectedRecords[0].cityname_Text;

        oGbThis.oDataEntity.partyMaster.AddressDistrict.Code = aSelectedRecords[0].district_Code;
        oGbThis.oDataEntity.partyMaster.AddressDistrict.Text = aSelectedRecords[0].districtname_Text;

        oGbThis.oDataEntity.partyMaster.AddressState.Code = aSelectedRecords[0].state_Code;
        oGbThis.oDataEntity.partyMaster.AddressState.Text = aSelectedRecords[0].state_Text;

        oGbThis.oDataEntity.partyMaster.AddressCountry.Code = aSelectedRecords[0].country_Code;
        oGbThis.oDataEntity.partyMaster.AddressCountry.Text = aSelectedRecords[0].country_Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.partyMaster.CityId);

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyMaster, 'City,AddressDistrict,AddressState,CountryId', 'City,AddressDistrict,AddressState,CountryId');
        sComboTargetId = 'partyMasterAreas';
        break;

      case 'SelectAreaForPartyMasterBilling':
        oGbThis.oDataEntity.partyMaster.Area.Code = aSelectedRecords[0].Code
        oGbThis.oDataEntity.partyMaster.Area.Text = aSelectedRecords[0].Text
        sComboTargetId = 'partyMasterAreas';
        break;
      case 'SelectFromCityParty':
        oGbThis.oDataEntity.partyMaster.City.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.City.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'City';
        break;
      case 'SelectDistrictForParty_MasterBilling':
        oGbThis.oDataEntity.partyMaster.AddressDistrict.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.AddressDistrict.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressDistrict';
        break;
      case 'SelectStateLocationPartyMaster':
        oGbThis.oDataEntity.partyMaster.AddressState.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.AddressState.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressState';
        break;
      case 'SelectCountryForParty_MasterBilling':
        oGbThis.oDataEntity.partyMaster.AddressCountry.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.AddressCountry.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressCountry';
        break;
      case 'SelectRegionForParty_MasterBilling':
        oGbThis.oDataEntity.partyMaster.Region.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.Region.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'RegionParty';
        break;
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.partyMaster.BcRecoveryBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BcRecoveryBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'RecoveryBranch';
        break;
      case 'SelectBranchForPartyMasterHoliday':
        oGbThis.oHolidayDetailEmptyRecord.Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oHolidayDetailEmptyRecord.Branch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'HolidayBranch';
        break;
      case 'SelectEmployeeForPartyMaster':
        oGbThis.oSalesExecutiveDetailEmptyRecord.EmployeeName.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesExecutiveDetailEmptyRecord.EmployeeName.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Employee';
        break;
      case 'SelecLocalRouteParty':
        oGbThis.oDataEntity.partyMaster.LocalRoute.Code = aSelectedRecords[0].Code
        oGbThis.oDataEntity.partyMaster.LocalRoute.Text = aSelectedRecords[0].Text
        sComboTargetId = 'LocalRoute';
        break;
      default:
    }


    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  // comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
  //   let oPageFkFieldsKeys: any = {};  // to be expanded more later
  //   let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

  //   switch (sSearchDataConfigId) {
  //     case 'SelectBranchForPartyMaster':
  //       oGbThis.oDataEntity.partyMaster.BusCustBranch = oEmptyFk;
  //       sFieldName = 'CustBranch';
  //       break;
  //     case 'SelectRegionForParty_Master':
  //       oGbThis.oDataEntity.partyAddress.RegionId = oEmptyFk;
  //       sFieldName = 'Region';
  //       break;
  //     case 'SelectBranchForPartyMasterHoliday':
  //       oGbThis.oHolidayDetailEmptyRecord.Branch = oEmptyFk;
  //       sFieldName = 'HolidayBranch';
  //       break;
  //     // case 'SelectDepartmenttForPartyMaster':
  //     //   oGbThis.oDataEntity.busCustDept[0].DeptToBusDeptId = oEmptyFk;
  //     //   sFieldName = 'Department';
  //     //   break;
  //     case 'SelectBillingAddress_ForPartyMaster':
  //       oGbThis.oDataEntity.partyMaster.BillingAddress = oEmptyFk;
  //       sFieldName = 'BillAddress';
  //       break;
  //     case 'SelectRoutForParty_Master':
  //       oGbThis.oDataEntity.partyMaster.BusCustRout = oEmptyFk;
  //       sFieldName = 'Rout';
  //       break;
  //     case 'SelectLedgerForParty_Master':
  //       oGbThis.oDataEntity.partyMaster.BusCustLedger = oEmptyFk;
  //       sFieldName = 'CustLedger';
  //       break;
  //     case 'SelectBillingStationForPartyMaster':
  //       oGbThis.oDataEntity.partyMaster.BillingStationBranch = oEmptyFk;
  //       sFieldName = 'BillingStation';
  //       break;
  //     case 'SelectCustomerForPartyMaster':
  //       oGbThis.oDataEntity.partyMaster.PartyBelongsToCustomer = oEmptyFk;
  //       sFieldName = 'Customer';
  //       break;
  //     case 'SelectFromCity':
  //       oGbThis.oDataEntity.partyAddress.CityId = oEmptyFk;
  //       sFieldName = 'City';
  //       break;
  //     case 'SelectDistrictForParty_Master':
  //       oGbThis.oDataEntity.partyAddress.AddressDistrictId = oEmptyFk;
  //       sFieldName = 'AddressDistrictId';
  //       break;
  //     case 'SelectStateLocationMaster':
  //       oGbThis.oDataEntity.partyAddress.AddressStateId = oEmptyFk;
  //       sFieldName = 'AddressStateId';
  //       break;
  //     case 'SelectCountryForParty_Master':
  //       oGbThis.oDataEntity.partyAddress.AddressCountryId = oEmptyFk;
  //       sFieldName = 'CountryId';
  //       break;
  //     case 'selectAreaForPartyMaster':
  //       oGbThis.oDataEntity.partyAddress.AddressAreaId = oEmptyFk;
  //       oGbThis.oDataEntity.partyAddress.CityId = oEmptyFk;
  //       oGbThis.oDataEntity.partyAddress.AddressDistrictId = oEmptyFk;
  //       oGbThis.oDataEntity.partyAddress.AddressStateId = oEmptyFk;
  //       oGbThis.oDataEntity.partyAddress.AddressCountryId = oEmptyFk;
  //       sFieldName = 'partyMasterArea';
  //       break;
  //     case 'SelectFromBranchForRoute':
  //       oGbThis.oDataEntity.partyMaster.BcRecoveryBranch = oEmptyFk;
  //       sFieldName = 'RecoveryBranch';
  //       break;
  //     case 'SelectEmployeeForPartyMaster':
  //       oGbThis.oSalesExecutiveDetailEmptyRecord.EmployeeName = oEmptyFk;
  //       sFieldName = 'Employee';
  //       break;
  //     case 'SelecLocalRouteParty':
  //       oGbThis.oDataEntity.partyMaster.LocalRoute = oEmptyFk;
  //       sFieldName = 'LocalRoute';
  //       break;
  //     default:
  //   }


  //   return oPageFkFieldsKeys;
  // }

  // onRemoveDepartmentDetail(index: number): void {
  //   const confirmation = window.confirm('Are you sure you want to delete this record?');
  //   if (confirmation) {
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.department);
  //   }
  // }

  // processcnEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = false,
  //     lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

  //   switch (sControlId) {
  //     case 'Gst':
  //       if (!oGbThis.oDataEntity.partyMaster.IsGstApplicable) {
  //         lRetValue = true;
  //       }
  //       break;
  //     case 'PartyCode':
  //       const corporateCode = 268435515;
  //       if (
  //         this.isEditMode ||
  //         (
  //           this.oDataEntity?.partyMaster?.BcType?.Code == corporateCode &&
  //           this.oDataEntity?.partyMaster?.CustId &&
  //           this.oDataEntity?.partyMaster?.CustId.trim() !== ''
  //         )
  //       ) {
  //         lRetValue = true;
  //       }
  //       break;
  //     // case 'PartyType':
  //     //   if (this.isEditMode) {
  //     //     lRetValue = true;
  //     //   }
  //     //   break;
  //     default:
  //   }
  //   return lRetValue;
  // }

  onFormChangeEvent(oEvent: any) {
  }

  onClickGoToPartyList(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "/App/partylist";

    oGbThis.oRouter.navigate([sRoutePath],
      {
        queryParams:
        {

          EntityRowId: sEntityRowId
        },
        queryParamsHandling: null
      }
    );
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  // showPOD(rowData: string) {
  //   const docNumber = rowData;
  //   if (!docNumber) return alert("Document number not found");

  //   oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
  //     .then((result) => {
  //       console.log("Getimg result:", result);
  //       if (!result.success) {
  //         // Show error from service
  //         ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
  //         return;
  //       }

  //       const formattedFiles = result.files!.map((file: any) => ({
  //         DOC: docNumber,
  //         fileName: file.FName,
  //         fileType: file.FileType,
  //         base64: file.Bytes.replace(/\s/g, '')
  //       }));

  //       const dialogRef = oGbThis.dialog.open(MimeViewOtherimgComponent, {
  //         width: '90vw',
  //         maxWidth: '95vw',
  //         height: '90vh',
  //         panelClass: 'full-image-dialog',
  //         data: { files: formattedFiles }
  //       });

  //       dialogRef.afterClosed().subscribe(() => {
  //         console.log("POD Viewer popup closed");
  //         //  oGbThis.getList();
  //       });
  //     })
  //     .catch((error) => {
  //       console.error("Unexpected error in GetPods:", error);
  //       ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
  //     });
  // }

  onEditDriverDocument(index: number, partyDetail: any) {

    oGbThis.editingIndex = index;

    // deep copy
    oGbThis.DetailEmptyRecord = JSON.parse(JSON.stringify(partyDetail));

    //  force same attachment id
    oGbThis.DetailEmptyRecord.Attachmentid = oGbThis.oDataEntity.partyMaster.Attachmentid;

    //  show existing file name (for UI only)
    oGbThis.currentFileName = oGbThis.DetailEmptyRecord.ImageName + '.' + oGbThis.DetailEmptyRecord.ImageExtension;

    //  mark update
    if (oGbThis.DetailEmptyRecord.DataState) {
      oGbThis.DetailEmptyRecord.DataState.DBAction = 2;
    }

    // reset file selection
    oGbThis.selectedFiles = [];

    console.log("EDIT EMP DOC:", oGbThis.DetailEmptyRecord);
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {

    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }


    oGbThis.deleteimg('', imgname);

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.partyDocuments
    );
  }

  deleteimg(docNumber: string, fileName: string): void {
    docNumber = 'BULK_UPLOAD'
    if (!docNumber || !fileName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Invalid document or file name',
        'head'
      );
      return;
    }

    // Optional confirm
    if (!confirm(`Are you sure you want to delete ${fileName}?`)) {
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result: any) => {
      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
        return;
      }

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        result.message,
        'head'
      );

      // 🔁 Refresh POD list after delete
      // this.showPOD(docNumber);
    })
      .catch((error: any) => {
        console.error('Unexpected error in deleteimg:', error);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to delete file',
          'head'
        );
      });
  }

  async onUploadBulkPOD(): Promise<void> {
    // ✅ skip file check if editing and file already exists

    // if (!oGbThis.selectedFiles.length && oGbThis.editingIndex == null) {
    //   ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
    //   return;
    // }

    await oGbThis.handleFileUpload(oGbThis.selectedFiles);
  }

  // isSubmitting: boolean = false;
  async handleFileUpload(files: File[]): Promise<void> {
    let msg: string[] = [];

    if (
      !this.DetailEmptyRecord.DocType2AppList ||
      !this.DetailEmptyRecord.DocType2AppList.Code ||
      this.DetailEmptyRecord.DocType2AppList.Code === "-1"
    ) {
      msg.push("Document Type");
      if (msg.length > 0) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select: ${msg.join(", ")}`,
          oGbThis
        );
        return;
      }
    }

    //File validation: only if no existing file in edit mode
    if ((!files || files.length === 0) && !oGbThis.DetailEmptyRecord.ImageName) {
      msg.push("upload Document File");
    }

    if (msg.length > 0) {
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, this);
      return;
    }

    oGbThis.isSubmitting = true;

    try {
      const attachmentId = oGbThis.oDataEntity.partyMaster.Attachmentid;
      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          "Attachment ID not found.",
          "head"
        );
        return;
      }

      //let UploadCount = this.oDataEntity.employeeMasterModel.UploadImgCount;
      let UploadCount = oGbThis.getNextUploadCount();

      //  edit → keep same index count
      if (oGbThis.editingIndex != null) {
        UploadCount = oGbThis.oDataEntity.partyDocuments[oGbThis.editingIndex]
          .ImageName.split("_")[1];
      }

      // ===============================
      //  Prepare files only if user selected new files
      // ===============================
      let renamedFiles: File[] = [];
      let lastExtension = "";
      let originalFileName = '';
      if (files && files.length > 0) {
        originalFileName = files[0].name;
      } else if (oGbThis.editingIndex != null) {
        originalFileName =
          oGbThis.oDataEntity.partyDocuments[oGbThis.editingIndex]
            .ActualFileName;
      }
      if (files && files.length > 0) {
        renamedFiles = files.map((file) => {
          const extension = file.name.split(".").pop() || "";
          lastExtension = extension;

          const newName = `${attachmentId}_${UploadCount}.${extension}`;
          return new File([file], newName, {
            type: file.type,
            lastModified: file.lastModified,
          });
        });

        // increase count only in add mode
        if (oGbThis.editingIndex == null) {
          oGbThis.oDataEntity.partyMaster.UploadImgCount += 1;
        }
      } else {
        lastExtension = oGbThis.DetailEmptyRecord.ImageExtension;
      }

      // ===============================
      //  Update or Add row
      // ===============================
      if (oGbThis.editingIndex != null) {
        oGbThis.oDataEntity.partyDocuments[oGbThis.editingIndex] = {
          ...oGbThis.oDataEntity.partyDocuments[oGbThis.editingIndex],
          ...oGbThis.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          ActualFileName: originalFileName,  //  ADD THIS

          DataState: { DBAction: 2 },
        };
        oGbThis.editingIndex = null;
      } else {
        oGbThis.oDataEntity.partyDocuments.push({
          ...oGbThis.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          ActualFileName: originalFileName,   //  ADD THIS

          ParentRowId: -1,
          DataState: { DBAction: 0 },
        });
      }

      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

      // ===============================
      //  Upload to server only if new files selected
      // ===============================
      if (renamedFiles.length > 0) {
        const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(
          renamedFiles,
          "BULK_UPLOAD"
        );

        if (!result.success) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            result.message,
            "head"
          );
          return;
        }

        oGbThis.oComboDialogService
          .openInfoDialog("Save", "Save Status", result.message, ["ok"])
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              result.message,
              "head"
            );
            oGbThis.selectedFiles = [];
            if (oGbThis.fileInputBulk) {
              oGbThis.fileInputBulk.nativeElement.value = "";
            }

          });
      }
      oGbThis.currentFileName = '';
    } catch (err) {
      console.error("Unexpected upload error:", err);
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        "Unexpected upload error",
        "head"
      );
    } finally {
      oGbThis.isSubmitting = false;
    }
  }


  private getNextUploadCount(): number {
    const docs = this.oDataEntity?.partyDocuments || [];

    if (!docs.length) {
      return 1;
    }

    let max = 0;

    docs.forEach((d: any) => {
      if (d.ImageName) {
        const parts = d.ImageName.split('_');
        const idx = Number(parts[1]);
        if (!isNaN(idx)) {
          max = Math.max(max, idx);
        }
      }
    });

    return max + 1;
  }

  // getPartyDetailsByGst(): void {

  //   let sContext = 'Get_PartyDetailsByGstNo';
  //   let sUserEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);

  //   let oDataInPackets: any = {
  //     "PartyGstNo": oGbThis.oAddressDetailEmptyRecord.GstCustWise,
  //     "StateRowId": oGbThis.stateRowId,
  //     DataEntity: sUserEntityGraph
  //   };

  //   oGbThis.oRestApiService.getPostApiResponse(
  //     sGbComponentId,
  //     sContext,
  //     oDataInPackets,
  //     true,
  //     function (oApiResponse: any) {

  //       console.log('GST Response:', oApiResponse);

  //       if (oApiResponse.Result === -1) {
  //         ManageMsgPanel.showScreenMessage(
  //           MsgType.Error,
  //           oApiResponse.ErrorMsg || 'GST Not Found',
  //           'head'
  //         );
  //         return;
  //       }

  //       let partyData = JSON.parse(oApiResponse.DataOutPackets["PartyDetails"]);


  //       oGbThis.oAddressDetailEmptyRecord.GstCustWise = partyData.GstCustWise;
  //       oGbThis.oDataEntity.partyMaster.CustName = partyData.CustName;
  //       oGbThis.oDataEntity.partyMaster.TaxType = partyData.TaxType;
  //       oGbThis.oAddressDetailEmptyRecord.Line1 = partyData.Line1;
  //       oGbThis.oAddressDetailEmptyRecord.Line2 = partyData.Line2;
  //       oGbThis.oAddressDetailEmptyRecord.Pincode = partyData.PinCode;
  //       if (oGbThis.oAddressDetailEmptyRecord.Pincode) {
  //         oGbThis.setAreaFromPincode(oGbThis.oAddressDetailEmptyRecord.Pincode);
  //       }

  //       ManageMsgPanel.showScreenMessage(
  //         MsgType.Info,
  //         'GST Data Loaded Successfully',
  //         'head'
  //       );

  //       oGbThis.ngZone.run(() => {
  //         oGbThis.cdr.detectChanges();
  //       });

  //       oGbThis.lPageDataLoaded = Promise.resolve(true);
  //     }
  //   );
  // }


  async getPartyDetailsByGst(): Promise<void> {
    try {
      const sContext = 'Get_PartyDetailsByGstNo';
      const sUserEntityGraph = JSON.stringify(oGbThis.oDataEntity);
      const oDataInPackets: any = {
        PartyGstNo: oGbThis.oAddressDetailEmptyRecord.GstCustWise,
        StateRowId: oGbThis.stateRowId,
        DataEntity: sUserEntityGraph
      };
      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          try {
            console.log('GST Response:', oApiResponse);
            if (oApiResponse.Result < 0) {
              oGbThis.oComboDialogService.openInfoDialog(
                MsgType.Error,
                'Error',
                oApiResponse.ErrorMsg || 'GST Not Found',
                ['ok']
              );
              return;
            }
            if (!oApiResponse?.DataOutPackets?.PartyDetails) {
              oGbThis.oComboDialogService.openInfoDialog(
                MsgType.Error,
                'Error',
                'Party details not found.',
                ['ok']
              );
              return;
            }
            const partyData = JSON.parse(
              oApiResponse.DataOutPackets.PartyDetails
            );
            oGbThis.oAddressDetailEmptyRecord.GstCustWise =
              partyData.GstCustWise;
            oGbThis.oDataEntity.partyMaster.CustName =
              partyData.CustName;
            oGbThis.oDataEntity.partyMaster.TaxType =
              partyData.TaxType;
            oGbThis.oAddressDetailEmptyRecord.Line1 =
              partyData.Line1;
            oGbThis.oAddressDetailEmptyRecord.Line2 =
              partyData.Line2;
            oGbThis.oAddressDetailEmptyRecord.Pincode =
              partyData.PinCode;
            if (partyData.PinCode) {
              oGbThis.setAreaFromPincode(partyData.PinCode);
            }
            oGbThis.oComboDialogService.openInfoDialog(
              'Success',
              'GST Status',
              'GST Data Loaded Successfully',
              ['ok']
            );
            // oGbThis.ngZone.run(() => {
            //   oGbThis.cdr.detectChanges();
            // });
            oGbThis.lPageDataLoaded = Promise.resolve(true);

          }
          catch (error) {
            console.error('GST Parse Error:', error);
            oGbThis.oComboDialogService.openInfoDialog(
              MsgType.Error,
              'Error',
              'Error while processing GST data.',
              ['ok']
            );
          }
        }
      );

    }
    catch (error) {

      console.error('GST API Error:', error);

      oGbThis.oComboDialogService.openInfoDialog(
        MsgType.Error,
        'Error',
        'Unable to fetch GST details.',
        ['ok']
      );

    }

  }

  getPMEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "ACCOUNT_TYPES,OBJECT_STATUS,CUST_BUSSINESS_TYPE,CONTRACTTYPEPARTY,CURRENCY,INSURANCE_BY,DELIVERY_TYPE,ITEM_LIST,CUST_ENTITY,CONTACT_ROLES,DRIVER_DOCTYPE",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse('LGT_PARTY_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      // const allowedPartyTypeCodes = ['-1', '268435515', '268435516', '268435670', '268435518'];
      // oGbThis.oAppDataLists.ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.filter(option => allowedPartyTypeCodes.includes(option.Code));
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oDataEntity.partyMaster.IsAllowAllBranch = oGbThis.oDataEntity.partyMaster.IsAllowAllBranch == 1;
      oGbThis.stateRowId = oApiResponse.DataOutPackets["StateRowId"]?.toString() || "0";
      oGbThis.getSalesExecutiveListData();
      oGbThis.getAddressListData();
      oGbThis.getHolidayListData();
      oGbThis.getContactListData();
      oGbThis.getBillingCycleListData();
      oGbThis.getWeeklyOffListData();
      oGbThis.sDetailDeptEmpty = oApiResponse.DataOutPackets["DeptDetailEmptyRecord"];
      oGbThis.DeptDetailRecord = JSON.parse(oGbThis.sDetailDeptEmpty);
      oGbThis.oAddressDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["AddressEmptyRecord"]);
      oGbThis.sAddressDetailEmptyRecord = oApiResponse.DataOutPackets["AddressEmptyRecord"];
      oGbThis.oSalesExecutiveDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SalesExecutive"]);
      oGbThis.sSalesExecutiveDetailEmptyRecord = oApiResponse.DataOutPackets["SalesExecutive"];
      oGbThis.oHolidayDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["Holiday"]);
      oGbThis.sHolidayDetailEmptyRecord = oApiResponse.DataOutPackets["Holiday"];
      oGbThis.oContactDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["Contact"]);
      oGbThis.sContactDetailEmptyRecord = oApiResponse.DataOutPackets["Contact"];
      oGbThis.oBillingCycleDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["BillingCycle"]);
      oGbThis.sBillingCycleDetailEmptyRecord = oApiResponse.DataOutPackets["BillingCycle"];
      oGbThis.oWeeklyOffDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["WeeklyOff"]);
      oGbThis.sWeeklyOffDetailEmptyRecord = oApiResponse.DataOutPackets["WeeklyOff"];
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      console.log("The DetailEmptyRecord is:-", oGbThis.DetailEmptyRecord);
      console.log("DropdownList", oGbThis.oAppDataLists);
      console.log("DepartmentEmptyRecord", oGbThis.DeptDetailRecord);
      console.log("DataEntity", oGbThis.oDataEntity);
      console.log("AddressEmptyRecord", oGbThis.oAddressDetailEmptyRecord);
      console.log("HolidayEmptyRecord", oGbThis.oHolidayDetailEmptyRecord);
      console.log("ContactEmptyRecord", oGbThis.oContactDetailEmptyRecord);
      console.log("SalesExecutiveEmptyRecord", oGbThis.oSalesExecutiveDetailEmptyRecord);
      console.log("BillingCycleEmptyRecord", oGbThis.oBillingCycleDetailEmptyRecord);
      console.log("WeeklyOffEmptyRecord", oGbThis.oWeeklyOffDetailEmptyRecord);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oDataEntity.partyMaster.CustBusAcc.Code = "268435457";

      if (sGbEntityRowId == '-1') {
        oGbThis.oAddressDetailEmptyRecord.IsPrimary = true;
        oGbThis.oDataEntity.partyMaster.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.partyMaster.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIp;
        // oGbThis.oDataEntity.partyMaster.Attachmentid = UtilityService.getRandomRowId();
        oGbThis.oDataEntity.partyMaster.UploadImgCount = 1;
        console.log("Party Document New Attachmentid", oGbThis.oDataEntity.partyMaster.Attachmentid);

        const defaultOption = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option: any) => option.Text === 'Active'
        );
        if (defaultOption) {
          oGbThis.oDataEntity.partyMaster.BcStatus.Code = defaultOption.Code;
        }

        if (sGbEntityRowId == '-1') {
          const defaultOptionpartytype = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(
            (option: any) => option.Text === 'Walk-In Enq.'
          );
          if (defaultOptionpartytype) {
            oGbThis.oDataEntity.partyMaster.BcType.Code = defaultOptionpartytype.Code;
          }
        }


      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
        oGbThis.oDataEntity.partyMaster.UpdatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.partyMaster.UpdateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIp;
        if (oGbThis.oDataEntity.partyMaster.BusCustLedger &&
          oGbThis.oDataEntity.partyMaster.BusCustLedger.Code) {
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyMaster, 'BusCustLedger', 'CustLedger');
        }
        if (!oGbThis.oDataEntity.partyMaster.Attachmentid) {

          if (oGbThis.oDataEntity.partyDocuments?.length) {
            const first = oGbThis.oDataEntity.partyDocuments[0].ImageName;
            oGbThis.oDataEntity.partyMaster.Attachmentid =
              first.split('_')[0];
          }
          // else {
          //   oGbThis.oDataEntity.partyMaster.Attachmentid = UtilityService.getRandomRowId();
          // }
        }
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });

  }

  onDocTypeChange(event: any) {
    const selectedCode = event.target.value;
    const selectedObj = oGbThis.oAppDataLists.DRIVER_DOCTYPE
      .find((x: any) => x.Code === selectedCode);

    if (selectedObj) {
      oGbThis.DetailEmptyRecord.DocType2AppList.Text = selectedObj.Text;
    }
  }

  onNewClick(oEvent: any) {

    const detail = oGbThis.oAddressDetailEmptyRecord;
    const isValid = oGbThis.validateAddressDetail();

    if (!isValid) {
      return;
    }
    const isCityInvalid =
      !detail.CityId?.Code || detail.CityId.Code === '-1';

    const isStateInvalid =
      !detail.AddressStateId?.Code || detail.AddressStateId.Code === '-1';

    const isAreaSelected =
      detail.AddressAreaId?.Code && detail.AddressAreaId.Code !== '-1';

    if (isAreaSelected && (isCityInvalid || isStateInvalid)) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Please select City and State for the selected Area.',
        'head'
      );
      return;
    }

    const existingRecords = oGbThis.oDataEntity.partyAddress.filter(
      (r: any) => r.RowId !== 0 && !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(r)
    );
    if (existingRecords.length === 0) {
      detail.IsPrimary = true;
    } else {
      // Otherwise keep whatever user selected
      detail.IsPrimary = !!detail.IsPrimary;
    }
    detail.IsBilling = !!detail.IsBilling;

    if (existingRecords.length === 0) {
      const gstNo = oGbThis.oAddressDetailEmptyRecord.GstCustWise?.trim();

      if (gstNo) {
        oGbThis.oDataEntity.partyMaster.GstCustWise = gstNo;
        console.log('First Address GST synced to Party Master:', gstNo);
      }
    }
    const detailCopy = JSON.parse(JSON.stringify(oGbThis.oAddressDetailEmptyRecord));

    if (oGbThis.isEditMode && oGbThis.editingAddressRowId !== null) {
      const index = oGbThis.oDataEntity.partyAddress
        .findIndex((r: any) => r.RowId === oGbThis.editingAddressRowId);

      if (index !== -1) {
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(detailCopy);
        oGbThis.oDataEntity.partyAddress[index] = detailCopy;
        oGbThis.oAddressDetailEmptyRecord.IsPrimary = '';
        oGbThis.oAddressDetailEmptyRecord.IsBilling = '';
        oGbThis.oAddressDetailEmptyRecord.Line1 = '';
        oGbThis.oAddressDetailEmptyRecord.Alias = '';
        oGbThis.oAddressDetailEmptyRecord.GstCustWise = '';
        $("input[name='partyMasterArea_input']").val('');
        $("input[name='partyMasterArea_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='CityId_input']").val('');
        $("input[name='CityId_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='AddressStateId_input']").val('');
        $("input[name='AddressStateId_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='CountryId_input']").val('');
        $("input[name='CountryId_input']").parent().find(".k-clear-value").addClass('k-hidden');
        console.log('Record updated', detailCopy);
      }
    } else {
      // ADD MODE
      if (!detailCopy.RowId || detailCopy.RowId === 0) {
        detailCopy.RowId = -Math.floor(Math.random() * 1000000);
      }
      detailCopy.DataState = { DBAction: 0, Filtered: false, Valid: true };
      oGbThis.oDataEntity.partyAddress.push(detailCopy);
      oGbThis.oAddressDetailEmptyRecord.IsPrimary = '';
      oGbThis.oAddressDetailEmptyRecord.IsBilling = '';
      oGbThis.oAddressDetailEmptyRecord.Line1 = '';
      oGbThis.oAddressDetailEmptyRecord.Alias = '';
      oGbThis.oAddressDetailEmptyRecord.GstCustWise = '';
      $("input[name='partyMasterArea_input']").val('');
      $("input[name='partyMasterArea_input']").parent().find(".k-clear-value").addClass('k-hidden');
      $("input[name='CityId_input']").val('');
      $("input[name='CityId_input']").parent().find(".k-clear-value").addClass('k-hidden');
      $("input[name='AddressStateId_input']").val('');
      $("input[name='AddressStateId_input']").parent().find(".k-clear-value").addClass('k-hidden');
      $("input[name='CountryId_input']").val('');
      $("input[name='CountryId_input']").parent().find(".k-clear-value").addClass('k-hidden');
      console.log('New record pushed', detailCopy);
    }
    if (oGbThis.agGrid?.api) {
      oGbThis.agGrid.api.setRowData(oGbThis.oDataEntity.partyAddress);
    } else {
      oGbThis.rowData = [...oGbThis.oDataEntity.partyAddress];
    }
    oGbThis.getAddressListData();
    console.log('🔄 Grid refreshed');
    oGbThis.isEditMode = false;
  }

  onNewClickContact(oEvent: any) {

    // const invalidField = oGbThis.validateDetailRecord();
    // if (invalidField) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
    //   return;
    // }

    const emptyIndex = oGbThis.oDataEntity.contact.findIndex(
      (record: any) => record.RowId === 0
    );


    const existingIndex = oGbThis.oDataEntity.contact.findIndex(
      (record: any) =>
        record.RowId === oGbThis.oDataEntity.contact.RowId &&
        oGbThis.oContactDetailEmptyRecord.RowId > 0
    );

    if (existingIndex === -1) {
      if (emptyIndex !== -1) {
        const filledRecord = { ...oGbThis.oContactDetailEmptyRecord };
        //filledRecord.RowId = oGbThis.oDataEntity.partyAddress.length + 1;
        filledRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.contact[emptyIndex] = filledRecord;
        console.log('Empty record replaced', filledRecord);
      }
      else {
        const newRecord = { ...oGbThis.oContactDetailEmptyRecord };
        newRecord.RowId = oGbThis.oDataEntity.contact.length + 1;
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.contact.push(newRecord);
        console.log('New record pushed', newRecord);
      }
      console.log('oGbThis.oDataEntity.contact', oGbThis.oDataEntity.contact);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.contact);
      oGbThis.oDataEntity.contact[existingIndex] = { ...oGbThis.oDataEntity.contact };
      console.log('Record updated', oGbThis.oDataEntity.contact[existingIndex]);
    }
    if (oGbThis.contactGrid?.api) {
      oGbThis.contactGrid.api.setRowData(oGbThis.oDataEntity.contact);
    } else {
      oGbThis.rowData = [...oGbThis.oDataEntity.contact];
    }
    oGbThis.getContactListData();
    console.log('🔄 Grid refreshed');
  }

  onNewClickHoliday(oEvent: any) {

    // const invalidField = oGbThis.validateDetailRecord();
    // if (invalidField) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
    //   return;
    // }

    const emptyIndex = oGbThis.oDataEntity.holiday.findIndex(
      (record: any) => record.RowId === 0
    );


    const existingIndex = oGbThis.oDataEntity.holiday.findIndex(
      (record: any) =>
        record.RowId === oGbThis.oHolidayDetailEmptyRecord.RowId &&
        oGbThis.oHolidayDetailEmptyRecord.RowId > 0
    );


    // const detail = oGbThis.oAdditionalchargeDetailEmptyRecord;

    if (existingIndex === -1) {
      if (emptyIndex !== -1) {
        const filledRecord = { ...oGbThis.oHolidayDetailEmptyRecord };
        //filledRecord.RowId = oGbThis.oDataEntity.partyAddress.length + 1;
        filledRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.holiday[emptyIndex] = filledRecord;
        console.log('Empty record replaced', filledRecord);
      }
      else {
        const newRecord = { ...oGbThis.oHolidayDetailEmptyRecord };
        newRecord.RowId = oGbThis.oDataEntity.holiday.length + 1;
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.holiday.push(newRecord);
        console.log('New record pushed', newRecord);
      }
      console.log('oGbThis.oDataEntity.holiday', oGbThis.oDataEntity.holiday);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oHolidayDetailEmptyRecord);
      oGbThis.oDataEntity.holiday[existingIndex] = { ...oGbThis.oHolidayDetailEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.holiday[existingIndex]);
    }
    if (oGbThis.holidayGrid?.api) {
      oGbThis.holidayGrid.api.setRowData(oGbThis.oDataEntity.holiday);
    } else {
      oGbThis.holidayRowData = [...oGbThis.oDataEntity.holiday];
    }
    oGbThis.getHolidayListData();
    console.log('🔄 Grid refreshed');
  }

  onNewClickSalesExecutive(oEvent: any) {

    const detail = oGbThis.oSalesExecutiveDetailEmptyRecord;

    const isEmployeeEmpty =
      !detail.EmployeeName ||
      detail.EmployeeName.Code === '-1' ||
      !detail.EmployeeName.Text ||
      detail.EmployeeName.Text.trim() === '';


    const isEmptyRecord =
      isEmployeeEmpty &&
      (!detail.FromDate) &&
      (!detail.ToDate) &&
      (!detail.Incentive || Number(detail.Incentive) === 0);

    if (isEmptyRecord) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Please enter at least one record in the Sales Executive tab.', 'head');
      return;
    }

    const emptyIndex = oGbThis.oDataEntity.salesexecutive.findIndex(
      (record: any) => record.RowId === 0
    );


    const existingIndex = oGbThis.oDataEntity.salesexecutive.findIndex(
      (record: any) =>
        record.RowId === oGbThis.oSalesExecutiveDetailEmptyRecord.RowId &&
        oGbThis.oSalesExecutiveDetailEmptyRecord.RowId > 0
    );


    // const detail = oGbThis.oAdditionalchargeDetailEmptyRecord;

    if (existingIndex === -1) {
      if (emptyIndex !== -1) {
        const filledRecord = { ...oGbThis.oSalesExecutiveDetailEmptyRecord };
        //filledRecord.RowId = oGbThis.oDataEntity.partyAddress.length + 1;
        filledRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.salesexecutive[emptyIndex] = filledRecord;
        console.log('Empty record replaced', filledRecord);
      }
      else {
        const newRecord = { ...oGbThis.oSalesExecutiveDetailEmptyRecord };
        newRecord.RowId = oGbThis.oDataEntity.salesexecutive.length + 1;
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.salesexecutive.push(newRecord);
        console.log('New record pushed', newRecord);
      }
      console.log('oGbThis.oDataEntity.salesexecutive', oGbThis.oDataEntity.salesexecutive);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oSalesExecutiveDetailEmptyRecord);
      oGbThis.oDataEntity.salesexecutive[existingIndex] = { ...oGbThis.oSalesExecutiveDetailEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.salesexecutive[existingIndex]);
    }
    if (oGbThis.salesGrid?.api) {
      oGbThis.salesGrid.api.setRowData(oGbThis.oDataEntity.salesexecutive);
    } else {
      oGbThis.rowData = [...oGbThis.oDataEntity.salesexecutive];
    }
    oGbThis.getSalesExecutiveListData();
    console.log('🔄 Grid refreshed');
  }

  onNewClickweeklyoff(oEvent: any) {

    // const invalidField = oGbThis.validateDetailRecord();
    // if (invalidField) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
    //   return;
    // }

    const emptyIndex = oGbThis.oDataEntity.weeklyoff.findIndex(
      (record: any) => record.RowId === 0
    );


    const existingIndex = oGbThis.oDataEntity.weeklyoff.findIndex(
      (record: any) =>
        record.RowId === oGbThis.oWeeklyOffDetailEmptyRecord.RowId &&
        oGbThis.oWeeklyOffDetailEmptyRecord.RowId > 0
    );


    if (existingIndex === -1) {
      if (emptyIndex !== -1) {
        const filledRecord = { ...oGbThis.oWeeklyOffDetailEmptyRecord };
        //filledRecord.RowId = oGbThis.oDataEntity.partyAddress.length + 1;
        filledRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.weeklyoff[emptyIndex] = filledRecord;
        console.log('Empty record replaced', filledRecord);
      }
      else {
        const newRecord = { ...oGbThis.oWeeklyOffDetailEmptyRecord };
        newRecord.RowId = oGbThis.oDataEntity.weeklyoff.length + 1;
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.weeklyoff.push(newRecord);
        console.log('New record pushed', newRecord);
      }
      console.log('oGbThis.oDataEntity.weeklyoff', oGbThis.oDataEntity.weeklyoff);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oWeeklyOffDetailEmptyRecord);
      oGbThis.oDataEntity.weeklyoff[existingIndex] = { ...oGbThis.oWeeklyOffDetailEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.weeklyoff[existingIndex]);
    }
    if (oGbThis.weeklyoffGrid?.api) {
      oGbThis.weeklyoffGrid.api.setRowData(oGbThis.oDataEntity.weeklyoff);
    } else {
      oGbThis.weeklyoffRowData = [...oGbThis.oDataEntity.weeklyoff];
    }
    oGbThis.getWeeklyOffListData();
    console.log('🔄 Grid refreshed');
  }

  onNewClickbillingcycle(oEvent: any) {

    // const invalidField = oGbThis.validateDetailRecord();
    // if (invalidField) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
    //   return;
    // }

    const emptyIndex = oGbThis.oDataEntity.billingcycle.findIndex(
      (record: any) => record.RowId === 0
    );


    const existingIndex = oGbThis.oDataEntity.billingcycle.findIndex(
      (record: any) =>
        record.RowId === oGbThis.oBillingCycleDetailEmptyRecord.RowId &&
        oGbThis.oBillingCycleDetailEmptyRecord.RowId > 0
    );


    if (existingIndex === -1) {
      if (emptyIndex !== -1) {
        const filledRecord = { ...oGbThis.oBillingCycleDetailEmptyRecord };
        //filledRecord.RowId = oGbThis.oDataEntity.partyAddress.length + 1;
        filledRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.billingcycle[emptyIndex] = filledRecord;
        console.log('Empty record replaced', filledRecord);
      }
      else {
        const newRecord = { ...oGbThis.oBillingCycleDetailEmptyRecord };
        newRecord.RowId = oGbThis.oDataEntity.billingcycle.length + 1;
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
        oGbThis.oDataEntity.billingcycle.push(newRecord);
        console.log('New record pushed', newRecord);
      }
      console.log('oGbThis.oDataEntity.billingcycle', oGbThis.oDataEntity.billingcycle);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oBillingCycleDetailEmptyRecord);
      oGbThis.oDataEntity.billingcycle[existingIndex] = { ...oGbThis.oBillingCycleDetailEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.billingcycle[existingIndex]);
    }
    if (oGbThis.billingcycleGrid?.api) {
      oGbThis.billingcycleGrid.api.setRowData(oGbThis.oDataEntity.billingcycle);
    } else {
      oGbThis.billingcycleRowData = [...oGbThis.oDataEntity.billingcycle];
    }
    oGbThis.getBillingCycleListData();
    console.log('🔄 Grid refreshed');
  }

  getAddressListData(): void {

    console.log("📌 getAddressListData() CALLED");

    if (!oGbThis.oDataEntity?.partyAddress) {
      console.error("❌ partyAddress missing");
      return;
    }

    const result = oGbThis.oDataEntity.partyAddress || [];
    oGbThis.rowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState', 'Pincode', 'Active', 'AddressDistrictId', 'Line2', 'RegionId'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      AddressAreaId: "Area",
      GstCustWise: "GST",
      CityId: "City",
      AddressStateId: "State",
      // RegionId: "Region",
      AddressCountryId: "Country",
      Line1: "Address Line 1",
      Alias: "Alias",
      IsPrimary: "Is Primary",
      IsBilling: "Is Billing"
    };

    const preferredSequence = [
      "AddressAreaId",
      "GstCustWise",
      "CityId",
      "AddressStateId",
      // "RegionId",
      "AddressCountryId",
      "Line1",
      "Alias",
      "IsPrimary",
      "IsBilling"
    ];

    // 👉 Sort keys by defined sequence
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));

    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);

      // ⭐ CASE 1: Nested object with Text
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          valueGetter: (params: any) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.columnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 110,
        minWidth: 110,
        pinned: 'left',
        cellRenderer: (params: any) => {
          return `
                <span style="display:flex; gap:10px; align-items:center;">
                  <i class="mdi mdi-pencil text-primary edit-btn"
                     title="Edit" style="cursor:pointer;"></i>
          
                  <i class="mdi mdi-delete delete-btn"
                     title="Delete" style="cursor:pointer; color:red;"></i>
                </span>
              `;
        },

        // Attach click events after cell is rendered
        onCellClicked: (params: any) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetailaddress(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecordaddress(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.agGrid?.columnApi?.getAllColumns()
        ?.map((c: any) => c.getColId()) || [];

      if (cols.length) {
        oGbThis.agGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final columnDefs =", oGbThis.columnDefs);
  }

  getHolidayListData(): void {

    console.log("📌 getHolidayListData() CALLED");

    if (!oGbThis.oDataEntity?.holiday) {
      console.error("❌ holiday missing");
      return;
    }

    const result = oGbThis.oDataEntity.holiday || [];
    oGbThis.holidayRowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      Name: "Name",
      Date: "Date"
    };

    const preferredSequence = [
      "Name",
      "Date"
    ];

    // 👉 Sort keys by defined sequence
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));

    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);

      // ⭐ CASE 1: Nested object with Text
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          valueGetter: (params: any) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.holidayColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 110,
        minWidth: 110,
        pinned: 'left',
        cellRenderer: (params: any) => {
          return `
                <span style="display:flex; gap:10px; align-items:center;">
                  <i class="mdi mdi-pencil text-primary edit-btn"
                     title="Edit" style="cursor:pointer;"></i>
          
                  <i class="mdi mdi-delete delete-btn"
                     title="Delete" style="cursor:pointer; color:red;"></i>
                </span>
              `;
        },

        // Attach click events after cell is rendered
        onCellClicked: (params: any) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetailholidayweek(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecordholidayweek(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.agGrid?.columnApi?.getAllColumns()
        ?.map((c: any) => c.getColId()) || [];

      if (cols.length) {
        oGbThis.agGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final columnDefs =", oGbThis.columnDefs);
  }

  getSalesExecutiveListData(): void {

    console.log("📌 getSalesExecutiveListData() CALLED");

    if (!oGbThis.oDataEntity?.salesexecutive) {
      console.error("❌ salesexecutive missing");
      return;
    }

    const result = oGbThis.oDataEntity.salesexecutive || [];
    oGbThis.salesRowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'CreatedBy', 'DataState', 'UpdatedBy', 'CreatedIP', 'UpdatedIP', 'CreateDate', 'UpdateDate', 'ParentRowId'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      EmployeeName: "Employee Name",
      FromDate: "From Date",
      ToDate: "To Date",
      Incentive: "Incentive"
    };

    const preferredSequence = [
      "EmployeeName",
      "FromDate",
      "ToDate",
      "Incentive"
    ];

    // 👉 Sort keys by defined sequence
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));

    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);

      // ⭐ CASE 1: Nested object with Text
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          valueGetter: (params: any) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.salesColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 110,
        minWidth: 110,
        pinned: 'left',
        cellRenderer: (params: any) => {
          return `
                <span style="display:flex; gap:10px; align-items:center;">
                  <i class="mdi mdi-pencil text-primary edit-btn"
                     title="Edit" style="cursor:pointer;"></i>
          
                  <i class="mdi mdi-delete delete-btn"
                     title="Delete" style="cursor:pointer; color:red;"></i>
                </span>
              `;
        },

        // Attach click events after cell is rendered
        onCellClicked: (params: any) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetailsalesexecutive(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecordsalesexecutive(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.salesGrid?.columnApi?.getAllColumns()
        ?.map((c: any) => c.getColId()) || [];

      if (cols.length) {
        oGbThis.agGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final salesColumnDefs =", oGbThis.salesColumnDefs);
  }

  getContactListData(): void {

    console.log("📌 getContactListData() CALLED");

    if (!oGbThis.oDataEntity?.contact) {
      console.error("❌ contact missing");
      return;
    }

    const result = oGbThis.oDataEntity.contact || [];
    oGbThis.contactRowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      Name: "Name",
      Email: "Email",
      Role: "Role",
      PhoneNo: "PhoneNo"
    };

    const preferredSequence = [
      "Name",
      "Email",
      "Role",
      "PhoneNo"
    ];

    // 👉 Sort keys by defined sequence
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));

    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);

      // ⭐ CASE 1: Nested object with Text
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          valueGetter: (params: any) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.contactColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 110,
        minWidth: 110,
        pinned: 'left',
        cellRenderer: (params: any) => {
          return `
                <span style="display:flex; gap:10px; align-items:center;">
                  <i class="mdi mdi-pencil text-primary edit-btn"
                     title="Edit" style="cursor:pointer;"></i>
          
                  <i class="mdi mdi-delete delete-btn"
                     title="Delete" style="cursor:pointer; color:red;"></i>
                </span>
              `;
        },

        // Attach click events after cell is rendered
        onCellClicked: (params: any) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetailcontact(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecordcontact(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.contactGrid?.columnApi?.getAllColumns()
        ?.map((c: any) => c.getColId()) || [];

      if (cols.length) {
        oGbThis.contactGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final contactColumnDefs =", oGbThis.contactColumnDefs);
  }

  getWeeklyOffListData(): void {

    console.log("📌 getWeeklyOffListData() CALLED");

    if (!oGbThis.oDataEntity?.weeklyoff) {
      console.error("❌ weeklyoff missing");
      return;
    }

    const result = oGbThis.oDataEntity.weeklyoff || [];
    oGbThis.weeklyoffRowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      Day: "Day"
    };

    const preferredSequence = [
      "Day"
    ];

    // 👉 Sort keys by defined sequence
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));

    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);

      // ⭐ CASE 1: Nested object with Text
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          valueGetter: (params: any) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.weeklyoffColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 110,
        minWidth: 110,
        pinned: 'left',
        cellRenderer: (params: any) => {
          return `
                <span style="display:flex; gap:10px; align-items:center;">
                  <i class="mdi mdi-pencil text-primary edit-btn"
                     title="Edit" style="cursor:pointer;"></i>
          
                  <i class="mdi mdi-delete delete-btn"
                     title="Delete" style="cursor:pointer; color:red;"></i>
                </span>
              `;
        },

        // Attach click events after cell is rendered
        onCellClicked: (params: any) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetailweeklyoff(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecordweeklyoff(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.weeklyoffGrid?.columnApi?.getAllColumns()
        ?.map((c: any) => c.getColId()) || [];

      if (cols.length) {
        oGbThis.weeklyoffGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final contactColumnDefs =", oGbThis.weeklyoffColumnDefs);
  }

  getBillingCycleListData(): void {

    console.log("📌 getBillingCycleListData() CALLED");

    if (!oGbThis.oDataEntity?.billingcycle) {
      console.error("❌ billingcycle missing");
      return;
    }

    const result = oGbThis.oDataEntity.billingcycle || [];
    oGbThis.billingcycleRowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      DayOfTheMonth: "Day Of The Month",
      Remark: "Remark"
    };

    const preferredSequence = [
      "DayOfTheMonth",
      "Remark"
    ];

    // 👉 Sort keys by defined sequence
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));

    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);

      // ⭐ CASE 1: Nested object with Text
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          valueGetter: (params: any) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p: any) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.billingcycleColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 110,
        minWidth: 110,
        pinned: 'left',
        cellRenderer: (params: any) => {
          return `
                <span style="display:flex; gap:10px; align-items:center;">
                  <i class="mdi mdi-pencil text-primary edit-btn"
                     title="Edit" style="cursor:pointer;"></i>
          
                  <i class="mdi mdi-delete delete-btn"
                     title="Delete" style="cursor:pointer; color:red;"></i>
                </span>
              `;
        },

        // Attach click events after cell is rendered
        onCellClicked: (params: any) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetailbillingcycle(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecordbillingcycle(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.billingcycleGrid?.columnApi?.getAllColumns()
        ?.map((c: any) => c.getColId()) || [];

      if (cols.length) {
        oGbThis.billingcycleGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final billingcycleColumnDefs =", oGbThis.billingcycleColumnDefs);
  }

  onEditDetailcontact(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.contact.find(
      (record: any, index: number) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oContactDetailEmptyRecord = { ...recordToEdit };
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Party Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onEditDetailsalesexecutive(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.salesexecutive.find(
      (record: any, index: number) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      let formattedRecord = { ...recordToEdit };

      if (formattedRecord.FromDate) {
        formattedRecord.FromDate = formattedRecord.FromDate.split('T')[0];
      }

      if (formattedRecord.ToDate) {
        formattedRecord.ToDate = formattedRecord.ToDate.split('T')[0];
      }

      oGbThis.oSalesExecutiveDetailEmptyRecord = formattedRecord;
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Party Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesExecutiveDetailEmptyRecord, 'Employee', 'Employee');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onEditDetailaddress(RowId: number): void {

    let sLoadMsg: string = '';

    // Always match strictly by RowId only
    const recordToEdit = oGbThis.oDataEntity.partyAddress
      .find((record: any) => record.RowId === RowId);

    if (!recordToEdit) {
      console.error('Record not found with RowId:', RowId);
      return;
    }

    // Store editing RowId separately (VERY IMPORTANT)
    oGbThis.editingAddressRowId = RowId;

    oGbThis.isEditMode = true;

    // Deep clone to avoid reference issues
    oGbThis.oAddressDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));

    if (recordToEdit.IsDisableModify) {
      sLoadMsg = "Selected Party Detail entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
    }

    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAddressDetailEmptyRecord, 'AddressAreaId', 'partyMasterArea');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAddressDetailEmptyRecord, 'CityId', 'CityId');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAddressDetailEmptyRecord, 'AddressStateId', 'AddressStateId');
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAddressDetailEmptyRecord, 'AddressCountryId', 'CountryId');
  }

  onEditDetailweeklyoff(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.weeklyoff.find(
      (record: any, index: number) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oWeeklyOffDetailEmptyRecord = { ...recordToEdit };
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Party Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onEditDetailbillingcycle(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.billingcycle.find(
      (record: any, index: number) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oBillingCycleDetailEmptyRecord = { ...recordToEdit };
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Party Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onEditDetailholidayweek(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.holiday.find(
      (record: any, index: number) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      let formattedRecord = { ...recordToEdit };

      if (formattedRecord.Date) {
        formattedRecord.Date = formattedRecord.Date.split('T')[0];
      }

      oGbThis.oHolidayDetailEmptyRecord = formattedRecord;
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Party Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Party Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesExecutiveDetailEmptyRecord, 'Employee', 'Employee');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  deletedetailrecordcontact(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.contact;

    const index = list.findIndex(
      (record: any, idx: number) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter((x: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    oGbThis.contactRowData = [...filtered];

    oGbThis.contactGrid.api.setRowData(oGbThis.contactRowData);
  }

  deletedetailrecordsalesexecutive(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.salesexecutive;

    const index = list.findIndex(
      (record: any, idx: number) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter((x: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    oGbThis.salesRowData = [...filtered];

    oGbThis.contactGrid.api.setRowData(oGbThis.salesRowData);
  }

  deletedetailrecordaddress(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.partyAddress;

    const index = list.findIndex(
      (record: any, idx: number) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter((x: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    oGbThis.rowData = [...filtered];

    oGbThis.agGrid.api.setRowData(oGbThis.rowData);
  }

  deletedetailrecordweeklyoff(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.weeklyoff;

    const index = list.findIndex(
      (record: any, idx: number) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter((x: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    oGbThis.weeklyoffRowData = [...filtered];

    oGbThis.weeklyoffGrid.api.setRowData(oGbThis.weeklyoffRowData);
  }

  deletedetailrecordholidayweek(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.holiday;

    const index = list.findIndex(
      (record: any, idx: number) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter((x: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    oGbThis.holidayRowData = [...filtered];

    oGbThis.holidayGrid.api.setRowData(oGbThis.holidayRowData);
  }

  deletedetailrecordbillingcycle(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.billingcycle;

    const index = list.findIndex(
      (record: any, idx: number) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter((x: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    oGbThis.billingcycleRowData = [...filtered];

    oGbThis.billingcycleGrid.api.setRowData(oGbThis.billingcycleRowData);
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

  setAreaFromPincode(pincode: string): void {

    let lReadyToCallApi = false,
      sContext = 'Get_AreaDetailsByPincode';

    let oDataInPackets: any = {
      "Pincode": pincode
    };

    if (!pincode) return;

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_PARTY_MASTER',
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {

        console.log("Area API Response:", oApiResponse);

        if (!oApiResponse || oApiResponse.Result !== 1) {
          console.log("Area not found for this pincode.");
          return;
        }

        let areaData = JSON.parse(oApiResponse.DataOutPackets["AreaDetails"]);

        if (!areaData) return;

        // ✅ Set values into Address Object
        oGbThis.oAddressDetailEmptyRecord.AddressAreaId.Code = areaData.AreaCode;
        oGbThis.oAddressDetailEmptyRecord.AddressAreaId.Text = areaData.AreaName;

        oGbThis.oAddressDetailEmptyRecord.CityId.Code = areaData.CityCode;
        oGbThis.oAddressDetailEmptyRecord.CityId.Text = areaData.CityName;

        oGbThis.oAddressDetailEmptyRecord.AddressDistrictId.Code = areaData.DistrictCode;
        oGbThis.oAddressDetailEmptyRecord.AddressDistrictId.Text = areaData.DistrictName;

        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Code = areaData.StateCode;
        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Text = areaData.StateName;

        oGbThis.oAddressDetailEmptyRecord.AddressCountryId.Code = areaData.CountryCode;
        oGbThis.oAddressDetailEmptyRecord.AddressCountryId.Text = areaData.CountryName;

        // ✅ Refresh Kendo Combo UI
        setTimeout(() => {
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.oAddressDetailEmptyRecord,
            'AddressAreaId,CityId,AddressStateId,AddressCountryId',
            'partyMasterArea,CityId,AddressStateId,CountryId'
          );
        }, 0);

      });

  }

  // isCorporateCustomer(): boolean {
  //   return oGbThis.oDataEntity.partyMaster?.BcType?.Code === '268435515';
  // }

  // isSubmitting: boolean = false;
  // SaveEntity(oEvent: any): void {
  //   if (oGbThis.isSubmitting) {
  //     return;
  //   }
  //   oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIP;
  //   oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIP;
  //   oGbThis.oDataEntity.partyMaster.IsAllowAllBranch = oGbThis.oDataEntity.partyMaster.IsAllowAllBranch ? 1 : 0;

  //   let sUserEntryPartyEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
  //     oDataInPackets: any = { DataEntity: sUserEntryPartyEntityGraph },
  //     sContext = "saveEntityGraph";

  //   const validationResult = oGbThis.validateForm();
  //   if (validationResult) {
  //     if (validationResult.type === 'required') {
  //       ManageMsgPanel.showScreenMessage(
  //         MsgType.Error,
  //         `Please select ${validationResult.message}.`,
  //         oGbThis
  //       );
  //     } else {
  //       ManageMsgPanel.showScreenMessage(
  //         MsgType.Error,
  //         validationResult.message,
  //         oGbThis
  //       );
  //     }
  //     this.isSubmitting = false;
  //     return;
  //   }

  //   if (confirm('Are you sure you want to Save Entry?')) {
  //     // Check if at least one record is not marked as delete (DBAction !== 3)
  //     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
  //       if (oApiResponse.Result < 0) {
  //         console.error(oApiResponse.ErrorMsg);
  //         ManageMsgPanel.showScreenMessage(
  //           MsgType.Error,
  //           oApiResponse.ErrorMsg || oApiResponse.DataOutPackets?.StatusMsg || 'Duplicate Party Name or Code Found. Please enter unique values.',
  //           oGbThis
  //         );
  //         oGbThis.isSubmitting = false;
  //         return;
  //         //  ManageMsgPanel.showScreenMessage('error', 'The provided GST number already exists. Please enter a unique GST number.', oGbThis);
  //       } else {
  //         console.log("datapass", oApiResponse);
  //         oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
  //         const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
  //         const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
  //         //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
  //         console.log('Data saved successfully:', oApiResponse.DataOutPackets);

  //         let sRoutePath: string = "partyentry";
  //         oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
  //           .afterClosed().subscribe(() => {
  //             if (sGbEntityRowId > '0') {
  //               sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
  //               oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                 oGbThis.oRouter.navigate(
  //                   [sRoutePath], {
  //                   queryParams: {  EntityRowId: sGbEntityRowId }, queryParamsHandling: null
  //                 }

  //                 );
  //               });
  //             } else
  //               if (sGbEntityRowId === '-1') {
  //                 oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                   oGbThis.oRouter.navigate(
  //                     [sRoutePath], {
  //                     queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
  //                   }
  //                   );
  //                 });
  //               }
  //           });
  //         console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  //       }
  //       oGbThis.isSubmitting = false;
  //     });
  //   }
  //   else {
  //     oGbThis.isSubmitting = false;
  //   }
  // }



  isSubmitting: boolean = false;
  async SaveEntity(oEvent: any): Promise<void> {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    try {
      oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.partyMaster.IsAllowAllBranch =
        oGbThis.oDataEntity.partyMaster.IsAllowAllBranch ? 1 : 0;
      const validationResult = oGbThis.validateForm();
      if (validationResult) {
        oGbThis.isSubmitting = false;
        oGbThis.oComboDialogService.openInfoDialog(
          MsgType.Error,
          'Validation Error',
          validationResult.type === 'required'
            ? `Please select ${validationResult.message}.`
            : validationResult.message,
          ['ok']
        );
        return;
      }
      // Add current address before save
      if (oGbThis.oAddressDetailEmptyRecord?.Line1?.trim()) {
        const detailCopy = JSON.parse(
          JSON.stringify(oGbThis.oAddressDetailEmptyRecord)
        );
        detailCopy.IsPrimary = true;
        detailCopy.IsBilling = !!detailCopy.IsBilling;
        if (!detailCopy.RowId || detailCopy.RowId === 0) {
          detailCopy.RowId = -Math.floor(Math.random() * 1000000);
        }
        detailCopy.DataState = {
          DBAction: 0,
          Filtered: false,
          Valid: true
        };
        // Remove existing address if you want only one address
        oGbThis.oDataEntity.partyAddress = [detailCopy];
        // Sync GST to Party Master
        if (detailCopy.GstCustWise) {
          oGbThis.oDataEntity.partyMaster.GstCustWise =
            detailCopy.GstCustWise;
        }
      }
      const sUserEntryPartyEntityGraph = JSON.stringify(oGbThis.oDataEntity);
      const oDataInPackets: any = {
        DataEntity: sUserEntryPartyEntityGraph
      };
      const sContext = 'saveEntityGraph';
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
                'Error',
                oApiResponse.ErrorMsg ||
                oApiResponse.DataOutPackets?.StatusMsg ||
                'Duplicate Party Name or Code Found.',
                ['ok']
              );
              return;
            }
            console.log('Save Response:', oApiResponse);
            if (oApiResponse?.DataOutPackets?.DataEntity) {
              oGbThis.oDataEntity = JSON.parse(
                oApiResponse.DataOutPackets.DataEntity
              );
            }
            const statusMessage =
              oApiResponse?.DataOutPackets?.StatusMsg ||
              'Data Saved Successfully';
            const docRowId =
              oApiResponse?.DataOutPackets?.DocRowId;
            // oGbThis.oComboDialogService
            //   .openInfoDialog(
            //     'Save',
            //     'Save Status',
            //     statusMessage,
            //     ['ok']
            //   )
            oGbThis.oComboDialogService
              .openInfoDialog(
                'Save',
                'Save Status',
                statusMessage,
                ['ok']
              )
              .afterClosed()
              .subscribe(() => {
                let sRoutePath = '/App/party';
                oGbThis.oRouter
                  .navigateByUrl('/poc', {
                    skipLocationChange: true
                  })
                  .then(() => {

                    oGbThis.oRouter.navigate(
                      [sRoutePath],
                      {
                        queryParams: {
                          EntityRowId: '-1'
                        },
                        queryParamsHandling: null
                      }
                    );

                  });

              });
          }
          catch (error) {
            console.error('Save Parse Error:', error);
            oGbThis.oComboDialogService.openInfoDialog(
              MsgType.Error,
              'Error',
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
    catch (error) {
      console.error('Save Error:', error);
      oGbThis.oComboDialogService.openInfoDialog(
        MsgType.Error,
        'Error',
        'Unexpected error occurred while saving.',
        ['ok']
      );
      oGbThis.isSubmitting = false;
    }
  }



  getFilteredDeviceTypes() {
    const accountTypes = oGbThis?.oAppDataLists?.ACCOUNT_TYPES || [];

    return accountTypes.filter(
      (option: any) =>
        option.Text !== 'Vehicle Agent' &&
        option.Text !== 'Other Customer' &&
        option.Text !== 'Other Vendor' &&
        option.Text !== 'Vehicle Vendor' &&
        option.Text !== 'Vehicle Owner' &&
        option.Text !== 'Franchise Agent' &&
        option.Text !== 'Octroi Agent'
    );
  }
  getFilteredStatusTypes() {
    const objectStatus = oGbThis?.oAppDataLists?.OBJECT_STATUS || [];
    return objectStatus.filter((option: any) => option.Text !== 'obsolete');
  }

  // openLedgerEntry(fieldToUpdate: string): void {

  //   const dialogRef = this.dialog.open(LedgersEntryComponent, {
  //     width: '70vw',
  //     disableClose: true,
  //     data: {
  //       isModal: true,
  //       fieldToUpdate: fieldToUpdate,
  //       EntityRowId: '-1'   //  ALWAYS NEW
  //     }
  //   });

  //   dialogRef.afterClosed().subscribe(result => {

  //     if (!result) return;

  //     if (result.fieldToUpdate === 'Ledger') {

  //       this.oDataEntity.partyMaster.BusCustLedger.Code = String(result.Ledger_Code);
  //       this.oDataEntity.partyMaster.BusCustLedger.Text = result.Ledger_Text;

  //       this.oComboDialogService.autoPopulateComboTexts(
  //         this.oDataEntity.partyMaster,
  //         'BusCustLedger',
  //         'CustLedger'
  //       );
  //     }
  //   });
  // }

  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = [input.files[0]];
    }
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'ACCOUNT_TYPES':

        const ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.BcType.Code
        );

        if (ACCOUNT_TYPES) {
          oGbThis.oDataEntity.partyMaster.BcType.Text = ACCOUNT_TYPES.Text;
        }

        console.log(
          'Party Type',
          oGbThis.oDataEntity.partyMaster.BcType.Code,
          oGbThis.oDataEntity.partyMaster.BcType.Text
        );

        const corporateCode = '268435515';
        if (oGbThis.oDataEntity.partyMaster.BcType?.Code !== corporateCode) {
          oGbThis.oDataEntity.partyMaster.CustId = '';
        }
        if (
          oGbThis.oDataEntity.partyMaster.BcType?.Code === corporateCode &&
          oGbThis.oDataEntity.partyMaster.RowId === 0 &&
          !oGbThis.oDataEntity.partyMaster.CustId
        ) {
          oGbThis.oRestApiService.getPostApiResponse(
            sGbComponentId,
            'GetCorporateCustomerCode',
            {},
            true,
            function (response: any) {

              if (response?.DataOutPackets?.GeneratedCode) {

                oGbThis.oDataEntity.partyMaster.CustId =
                  response.DataOutPackets.GeneratedCode;

                console.log(
                  'Generated Party Code:',
                  oGbThis.oDataEntity.partyMaster.CustId
                );
              }
            }
          );
        }

        break;
      case 'CONTRACTTYPEPARTY':
        const CONTRACTTYPEPARTY = oGbThis.oAppDataLists.CONTRACTTYPEPARTY.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.ContractType.Code
        );
        if (CONTRACTTYPEPARTY) {
          oGbThis.oDataEntity.partyMaster.ContractType.Text = CONTRACTTYPEPARTY.Text;
        }
        console.log('Contract Type ', oGbThis.oDataEntity.partyMaster.ContractType.Code, oGbThis.oDataEntity.partyMaster.ContractType.Text);
        break;
      case 'CURRENCY':
        const CURRENCY = oGbThis.oAppDataLists.CURRENCY.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.Currency.Code
        );
        if (CURRENCY) {
          oGbThis.oDataEntity.partyMaster.Currency.Text = CURRENCY.Text;
        }
        console.log('Currency', oGbThis.oDataEntity.partyMaster.Currency.Code, oGbThis.oDataEntity.partyMaster.Currency.Text);
        break;
      case 'INSURANCEBY':
        const INSURANCEBY = oGbThis.oAppDataLists.INSURANCE_BY.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.Currency.Code
        );
        if (INSURANCEBY) {
          oGbThis.oDataEntity.partyMaster.BusCustInsurance.Text = INSURANCEBY.Text;
        }
        console.log('Insurance By', oGbThis.oDataEntity.partyMaster.BusCustInsurance.Code, oGbThis.oDataEntity.partyMaster.BusCustInsurance.Text);
        break;
      case 'DELIVERY_TYPE':
        const DELIVERYTYPE = oGbThis.oAppDataLists.DELIVERY_TYPE.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.BusCustDelivery.Code
        );
        if (DELIVERYTYPE) {
          oGbThis.oDataEntity.partyMaster.BusCustDelivery.Text = DELIVERYTYPE.Text;
        }
        console.log('Delivery Type', oGbThis.oDataEntity.partyMaster.BusCustDeliveryCode, oGbThis.oDataEntity.partyMaster.BusCustDelivery.Text);
        break;
      case 'ITEM_LIST':
        const ITEMLIST = oGbThis.oAppDataLists.ITEM_LIST.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.BusCustIndustry.Code
        );
        if (ITEMLIST) {
          oGbThis.oDataEntity.partyMaster.BusCustIndustry.Text = ITEMLIST.Text;
        }
        console.log('Cust Industry Type', oGbThis.oDataEntity.partyMaster.BusCustIndustry, oGbThis.oDataEntity.partyMaster.BusCustIndustry.Text);
        break;
      case 'CUST_ENTITY':
        const CUSTENTITY = oGbThis.oAppDataLists.CUST_ENTITY.find(
          (option: any) => option.Code === oGbThis.oDataEntity.partyMaster.CustEntityType.Code
        );
        if (CUSTENTITY) {
          oGbThis.oDataEntity.partyMaster.CustEntityType.Text = CUSTENTITY.Text;
        }
        console.log('Cust Entity Type', oGbThis.oDataEntity.partyMaster.CustEntityType, oGbThis.oDataEntity.partyMaster.CustEntityType.Text);
        break;
      case 'CONTACT_ROLES':
        const CONTACTROLES = oGbThis.oAppDataLists.CONTACT_ROLES.find(
          (option: any) => option.Code === oGbThis.oContactDetailEmptyRecord.Role.Code
        );
        if (CONTACTROLES) {
          oGbThis.oContactDetailEmptyRecord.Role.Text = CONTACTROLES.Text;
        }
        console.log('Cust Entity Type', oGbThis.oContactDetailEmptyRecord.Role.Code, oGbThis.oContactDetailEmptyRecord.Role.Text);
        break;
      default:
    }
  }
  allowOnlyDigits(event: KeyboardEvent): boolean {
    const charCode = event.which ? event.which : event.keyCode;
    if (charCode < 48 || charCode > 57) {
      event.preventDefault();
      return false;
    }
    return true;
  }

  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }

    const allowedRegex = /^[a-zA-Z0-9 _&%]+$/;

    if (!allowedRegex.test(value)) {
      const invalidCharMatch = value.match(/[^a-zA-Z0-9 _&%]/);
      if (invalidCharMatch) {
        return `${fieldName} contains invalid character "${invalidCharMatch[0]}". Only ( _ & % ) this characters are allowed.`;
      }
    }

    return null;
  }

  validateAddressDetail(): boolean {

    const address = oGbThis.oAddressDetailEmptyRecord;


    if (!address.AddressAreaId?.Code || address.AddressAreaId.Code === '-1') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Please Select Area',
        'head'
      );
      return false;
    }


    if (!address.Line1 || address.Line1.trim() === '') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Please Enter Address Line 1',
        'head'
      );
      return false;
    }

    return true;
  }


  validateForm(): { type: 'required' | 'invalid', message: string } | null {

    const partyMaster = oGbThis.oDataEntity.partyMaster;
    const addressList = oGbThis.oDataEntity.partyAddress || [];

    const partyType = partyMaster.BcType?.Text?.trim();
    const isCustomer = partyType === 'Customer';
    const isVehicleVendor = partyType === 'Vehicle Vendor';

    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;

    /*
       REQUIRED FIELD VALIDATIONS
    */


    if (!partyMaster.BcType?.Code || partyMaster.BcType.Code === '-1') {
      return { type: 'required', message: 'Party Type' };
    }

    // if (oGbThis.isCorporateCustomer()) {
    //   if (
    //     !partyMaster.BusCustLedger?.Code ||
    //     partyMaster.BusCustLedger.Code === '-1'
    //   ) {
    //     return { type: 'required', message: 'Ledger' };
    //   }
    // }

    if (!partyMaster.CustName || partyMaster.CustName.trim() === '') {
      return { type: 'required', message: 'Party Name' };
    }

    // if (!partyMaster.ContractType?.Code || partyMaster.ContractType.Code === '-1') {
    //   return { type: 'required', message: 'Contract Type' };
    // }

    // if (!partyMaster.EmailId || partyMaster.EmailId.trim() === '') {
    //   return { type: 'required', message: 'Email' };
    // }

    if (!partyMaster.PhoneNo || partyMaster.PhoneNo.trim() === '') {
      return { type: 'required', message: 'Mobile No' };
    }

    if (partyMaster.TdsAllow) {

      if (
        partyMaster.TdsPercentage === null ||
        partyMaster.TdsPercentage === undefined ||
        partyMaster.TdsPercentage === '' ||
        Number(partyMaster.TdsPercentage) <= 0
      ) {
        return { type: 'required', message: 'TDS Percentage' };
      }

    }



    if (!addressList.length) {

      if (
        !oGbThis.oAddressDetailEmptyRecord.AddressAreaId?.Code ||
        oGbThis.oAddressDetailEmptyRecord.AddressAreaId.Code === '-1'
      ) {
        return { type: 'required', message: 'Area' };
      }

      if (
        !oGbThis.oAddressDetailEmptyRecord.Line1 ||
        oGbThis.oAddressDetailEmptyRecord.Line1.trim() === ''
      ) {
        return { type: 'required', message: 'Address Line 1' };
      }

      if (
        !oGbThis.oAddressDetailEmptyRecord.CityId?.Code ||
        oGbThis.oAddressDetailEmptyRecord.CityId.Code === '-1'
      ) {
        return { type: 'required', message: 'City' };
      }

      if (
        !oGbThis.oAddressDetailEmptyRecord.AddressStateId?.Code ||
        oGbThis.oAddressDetailEmptyRecord.AddressStateId.Code === '-1'
      ) {
        return { type: 'required', message: 'State' };
      }

    }

    // if (!partyMaster.Currency?.Code || partyMaster.Currency.Code === '-1') {
    //   return { type: 'required', message: 'Currency' };
    // }

    // if (!partyMaster.PaymentTerms || partyMaster.PaymentTerms.trim() === '') {
    //   return { type: 'required', message: 'Payment Terms' };
    // }

    // if (oGbThis.oDataEntity?.partyMaster?.RowId !== '-1') {
    //   if (!addressList.length) {
    //     return { type: 'required', message: 'Add At Least One Address' };
    //   }
    // }

    // if (!addressList.length) {

    //   if (!oGbThis.oAddressDetailEmptyRecord.AddressAreaId?.Code ||
    //     oGbThis.oAddressDetailEmptyRecord.AddressAreaId.Code === '-1') {
    //     return { type: 'required', message: 'Area' };
    //   }

    //   if (!oGbThis.oAddressDetailEmptyRecord.Line1 ||
    //     oGbThis.oAddressDetailEmptyRecord.Line1.trim() === '') {
    //     return { type: 'required', message: 'Address Line 1' };
    //   }

    // }

    // if (!partyAddress.CityId?.Code || partyAddress.CityId.Code === '-1') {
    //   return { type: 'required', message: 'City' };
    // }

    // if (!partyAddress.AddressCountryId?.Code || partyAddress.AddressCountryId.Code === '-1') {
    //   return { type: 'required', message: 'Country' };
    // }

    // const deptCount =
    //   oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
    //     oGbThis.oDataEntity.busCustDept
    //   ).length;

    // if (deptCount === 0) {
    //   return { type: 'required', message: 'Department' };
    // }

    // if (isCustomer) {
    //   if (!partyMaster.BusCustBranch?.Code || partyMaster.BusCustBranch.Code === '-1') {
    //     return { type: 'required', message: 'Party Belonging Branch' };
    //   }
    // }

    // if (!isVehicleVendor) {
    //   if (!partyMaster.BcStatus?.Code || partyMaster.BcStatus.Code === '-1') {
    //     return { type: 'required', message: 'Status' };
    //   }
    // }

    /*
       INVALID FORMAT VALIDATIONS
    */

    if (partyMaster.EmailId && !emailRegex.test(partyMaster.EmailId)) {
      return { type: 'invalid', message: 'Email Id (Invalid Format)' };
    }

    if (partyMaster.MgmtMailId && !emailRegex.test(partyMaster.MgmtMailId)) {
      return { type: 'invalid', message: 'Management Mail Id (Invalid Format)' };
    }

    /*
   GST VALIDATION (MULTIPLE ADDRESS SAFE)
*/

    const gst = new Set<string>();

    for (let i = 0; i < addressList.length; i++) {

      const address = addressList[i];

      const gstNoRaw = address.GstCustWise
        ? address.GstCustWise.trim()
        : '';

      if (gstNoRaw) {

        const gstNo = gstNoRaw.replace(/\s+/g, '').toUpperCase();

        const gstSpecialCharError = oGbThis.validateSpecialCharacters(
          gstNo,
          'GST No'
        );

        if (gstSpecialCharError) {
          return {
            type: 'invalid',
            message: `Invalid GST No`
          };
        }


        if (gstNo.length > 15) {
          return {
            type: 'invalid',
            message: `GST No. cannot be more than 15 characters)`
          };
        }

        if (gstNo.length < 15) {
          return {
            type: 'invalid',
            message: `GST No. must be exactly 15 characters)`
          };
        }


        if (gst.has(gstNo)) {
          return {
            type: 'invalid',
            message: `Duplicate GST No found in Address Details: ${gstNo}`
          };
        }

        gst.add(gstNo);
      }
    }

    const gstSet = new Set<string>();

    for (let address of addressList) {

      const gst = address.GstCustWise ? address.GstCustWise.trim().replace(/\s+/g, '').toUpperCase() : '';

      if (gst) {

        if (gstSet.has(gst)) {
          return {
            type: 'invalid',
            message: `Duplicate GST No found in Address Details: ${gst}`
          };
        }

        gstSet.add(gst);
      }
    }
    /*
       MOBILE NUMBER VALIDATION
    */

    const mobileNo = partyMaster.PhoneNo
      ? partyMaster.PhoneNo.replace(/\s+/g, '')
      : '';

    if (mobileNo.length > 0 && mobileNo.length !== 10) {
      return { type: 'invalid', message: 'Mobile No. should be exactly 10' };
    }

    /*
       NO ERRORS
    */
    return null;






  }



  getFilteredDepartmentDetails() {
    return oGbThis.oDataEntity.busCustDept[0]?.DeptToBusDeptId.filter(
      (udepartment: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(udepartment)
    );
  }

  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.busCustDept);
    }
  }

  onClickGoToPartyEntry(sEntityRowId: any) {
    let sRoutePath: string = "partyentry";
    oGbThis.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams: {
            // LegacySessionId: sGbLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        });
      });
  }

  onSameAsShippingChange(event: any) {
    const isChecked = event.target.checked;

    if (isChecked) {

      const shipping = oGbThis.oDataEntity.partyAddress[0];
      const billing = oGbThis.oDataEntity.partyMaster;

      billing.Line1 = shipping.Line1;

      billing.Area.Code = shipping.AddressAreaId.Code;
      billing.Area.Text = shipping.AddressAreaId.Text;

      billing.City.Code = shipping.CityId.Code;
      billing.City.Text = shipping.CityId.Text;

      billing.AddressDistrict.Code = shipping.AddressDistrictId.Code;
      billing.AddressDistrict.Text = shipping.AddressDistrictId.Text;

      billing.AddressState.Code = shipping.AddressStateId.Code;
      billing.AddressState.Text = shipping.AddressStateId.Text;


      billing.AddressCountry.Code = shipping.AddressCountryId.Code;
      billing.AddressCountry.Text = shipping.AddressCountryId.Text;

      oGbThis.oComboDialogService.autoPopulateComboTexts(billing, 'Area,City,AddressDistrict,AddressState,AddressCountry', 'partyMasterAreas,City,AddressDistrict,AddressState,AddressCountry');

    } else {
    }
  }


  //new combo code 
  filteredAddressAreaId: ObjectReference[] = [];
  filteredCityId: ObjectReference[] = [];
  filteredAddressStateId: ObjectReference[] = [];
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
        case 'AddressAreaId':
          configId = 'selectAreaForPartyMaster';
          // customParms = { sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;
        case 'CityId':
          configId = 'SelectFromCity';
          break;
        case 'AddressStateId':
          configId = 'SelectStateLocationMaster';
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
              case 'AddressAreaId':
                oGbThis.filteredAddressAreaId = suggestions;
                break;
              case 'CityId':
                oGbThis.filteredCityId = suggestions;
                break;
              case 'AddressStateId':
                oGbThis.filteredAddressStateId = suggestions;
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
      case 'filteredAddressAreaId': oGbThis.filteredAddressAreaId = []; break;
      case 'filteredCityId': oGbThis.filteredCityId = []; break;
      case 'filteredAddressStateId': oGbThis.filteredAddressStateId = []; break;
    }
  }
  clearField(fieldType: string) {
    switch (fieldType) {
      case 'AddressAreaId':
        this.oAddressDetailEmptyRecord.AddressAreaId = { Code: '', Text: '' };
        oGbThis.filteredAddressAreaId = [];
        break;
      case 'CityId':
        this.oAddressDetailEmptyRecord.CityId = { Code: '', Text: '' };
        oGbThis.filteredCityId = [];
        break;
      case 'AddressStateId':
        this.oAddressDetailEmptyRecord.AddressStateId = { Code: '', Text: '' };
        oGbThis.filteredAddressStateId = [];
        break;

    }
  }
  // Select suggestion
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'AddressAreaId':
        oGbThis.oAddressDetailEmptyRecord.AddressAreaId = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredAddressAreaId = [];
        break;
      case 'CityId':
        oGbThis.oAddressDetailEmptyRecord.CityId = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredCityId = [];
        break;
      case 'AddressStateId':
        oGbThis.oAddressDetailEmptyRecord.AddressStateId = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredAddressStateId = [];
        break;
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