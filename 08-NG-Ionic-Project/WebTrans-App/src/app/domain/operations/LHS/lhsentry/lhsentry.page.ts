import { AppDateTimePipe } from 'src/app/shared/date-time';
import { IonMenuButton } from '@ionic/angular';
import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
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
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference, EnableDisableEntry, ControlType, ObjectDateTime } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { AlertController } from '@ionic/angular';
import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { UtilityService } from 'src/framework/core/utility.service';
import { UxMsgService } from 'src/framework/core/uxmsg.service';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';
import { BodyPortalDirective } from 'src/app/shared/body-portal.directive';

let sGbComponentId = 'LGT_LHS';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let sGbEntityIndentRowId: string = '-1';
let oGbLhsEnableDisableDataMatrix: any = {};
let ManagePetrolPumpVendor: any = {};
let ManageAddManualRoutes: any = {};
let ManageGstCalc: any = {};
let ManageLhsEntityState: any = {};
let ManageDemandProcess: any = {};
let ManageLhsGdmDataActions: any = {};
let ManagePreSaveValidations: any = {};
let ManageLhsApplyContract: any = {};

enum TypeOfGstTax {
  UnionGst = 0,
  CentralStateGst = 1,
  IntegratedGst = 2
}
enum TypeOfLhsRoutes {
  AdhocOnActualParking = 0,
  MasterDataDriven = 1,
  ManualEntry = 2
}

@Component({
  selector: 'app-lhsentry',
  templateUrl: './lhsentry.page.html',
  styleUrls: ['./lhsentry.page.scss'],
  standalone: true,
  imports: [AppDateTimePipe, IonMenuButton, EntryHeaderCardComponent, EntryActionBarComponent, IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, BodyPortalDirective],
})
export class LhsentryPage implements OnInit {
  isCardView = true;
  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLhsDataEntity: any = {};
  oLhsEmptyRecords: any = {};
  oAdvanceActiveFormData: any = {};
  nComboSetupStage: number = 0;
  Currentdatetime: string = '';
  isChargesModalVisible: boolean = false;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  isModalVisible: boolean = false;
  isGdmModalOpen: boolean = false;
  gdmSearchText: string = '';
  filteredGdmList: any[] = [];
  gdmSearchModel: any = { Code: '', Text: '' };
  sExtendedAdvanceDivClass: string = 'lhs-advance-display-off';
  aSkipChargesInDisplay: string[] = ['ADV', 'BAL', 'TDS'];

  constructor(public dialog: MatDialog,
    public ngZone: NgZone, private modalController: ModalController, private alertController: AlertController, private navCtrl: NavController, public oRafaiOrmWrapper: RafaiOrmWrapper, private oComboDialogService: ComboDialogService, private oActivatedRoute: ActivatedRoute, private featuresService: featuresService, private oRestApiService: RestApiService, private router: Router, private oLocalStorageService: LocalStorageService) {
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });
  }

  filteredBranch: ObjectReference[] = [];
  filteredVehicleNo: ObjectReference[] = [];
  filteredVehicleVendor: ObjectReference[] = [];
  filteredVehicleType: ObjectReference[] = [];
  filteredGdmForLhs: ObjectReference[] = [];

  async ngOnInit(): Promise<void> {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId']
      sGbEntityIndentRowId = params['EntityIndentRowId'];
    });
    const sessionData = await oGbThis.oLocalStorageService.getSessionData();

    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    console.log('locsess', oGbThis.oLogisticSessionData);
    oGbThis.getLhsEntryPageData();
  }

  public async refreshData(event: any) {
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId'],
        sGbEntityIndentRowId = params['EntityIndentRowId'];
    });


    if (sGbEntityRowId) {
      if (sGbEntityRowId === '-1') {
        sGbEntityRowId = sGbEntityRowId;
        oGbThis.getLhsEntryPageData();
      }
    }
    else {
      console.error("No valid identifiers found in query parameters.");
    }
    event.target.complete();
  }

  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {
      oGbThis.sExtendedAdvanceDivClass = (oGbThis.oLhsDataEntity.lhsAdvances.length > 0) ? '' : 'lhs-advance-display-off';
      oGbThis.doRefreshOfLhsCascadingData();
    }
  }

  doRefreshOfLhsCascadingData(): void {

    let aLhsCharges: any[] = oGbThis.oLhsDataEntity.lhsCharges || [];
    let aLhsAdvances: any[] = oGbThis.oLhsDataEntity.lhsAdvances || [];
    let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
      oGbThis.oLhsDataEntity.lhsDetails
    );

    let dBaseExpense: number = 0;
    let dTotalExpense: number = 0;
    let dTotalAdvance: number = 0;
    let dBalanceLhsAmount: number = 0;
    let dTdsAmount: number = 0;
    let dLhsWeight: number = 0;
    let dGstSumAmount: number = 0;

    const aValidCharges = aLhsCharges.filter((oLhsCharge: any) => {
      const chargeCode = (oLhsCharge.ChargeCode || '').trim().toUpperCase();

      return (
        !this.aSkipChargesInDisplay.includes(chargeCode) &&
        !ManageGstCalc.isGstChargeHead(chargeCode)
      );
    });

    aValidCharges.forEach((oLhsCharge: any) => {
      dBaseExpense += Number(oLhsCharge.Amount) || 0;
    });


    aLhsAdvances.forEach((oLhsAdvance: any) => {
      dTotalAdvance += Number(oLhsAdvance.Amount) || 0;
    });


    const tdsPercentage = Number(oGbThis.oLhsDataEntity.lhsHead.TdsPercentage) || 0;
    dTdsAmount = dBaseExpense * (tdsPercentage / 100);


    dGstSumAmount = ManageGstCalc.applyGstCharges(aValidCharges, dBaseExpense);


    dTotalExpense = dBaseExpense + dGstSumAmount;
    dBalanceLhsAmount = dTotalExpense - dTotalAdvance - dTdsAmount;


    oGbThis.oLhsDataEntity.lhsHead.TdsAmount = dTdsAmount;
    oGbThis.oLhsDataEntity.lhsHead.TotalAdvance = dTotalAdvance;
    oGbThis.oLhsDataEntity.lhsHead.TotalExpense = dTotalExpense;
    oGbThis.oLhsDataEntity.lhsHead.BalanceAmount = dBalanceLhsAmount;

    aLhsDetails.forEach((oLhsDetail: any) => {
      dLhsWeight += parseFloat(oLhsDetail.GdmWeight) || 0;
    });

    oGbThis.oLhsDataEntity.lhsHead.LhsWeight = dLhsWeight;
  }

  get aDisplayLhsCharges(): any[] {
    const aSkipChargesInDisplay: string[] = ['ADV', 'BAL', 'TDS'];
    return (this.oLhsDataEntity?.lhsCharges || []).filter((charge: any) => {
      const chargeCode = (charge.ChargeCode || '').trim().toUpperCase();
      return !aSkipChargesInDisplay.includes(chargeCode);
    });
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
        case 'FinalBranch':
          configId = 'SelectGdmToBranch';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          };
          break;

        case 'VehicleRtoNo':
          configId = 'SelectLhsVehicleWithVendorTds';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
          };
          break;

        case 'VehicleVendor':
          configId = 'SelectCommonVehicleVendor';
          customParms = {};
          break;

        case 'VehicleType':
          configId = 'SelectCommonVehicleType';
          customParms = {};
          break;

        case 'GdmForLhs':
          configId = 'selectgdmlistavailableforlhsApp';
          customParms = {
            sLhsLoadType: oGbThis.oLhsDataEntity.lhsHead.LoadType.Text,
            sCurrBranchRowId: oGbThis.oLogisticSessionData.LoginBranch.Code,
            sVehicleRowId: oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code,
            sVehicleVendor: oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code
            //sGdmId: oGbThis.gdmSearchModel.Text
          };
          break;
      }

      // Prepare SearchSpec
      const oSearchSpec: any = {
        ConfigId: configId,
        ComboDialogMode: 1,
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
              case 'FinalBranch':
                oGbThis.filteredBranch = suggestions;
                break;

              case 'VehicleRtoNo':
                oGbThis.filteredVehicleNo = suggestions;
                break;

              case 'VehicleVendor':
                oGbThis.filteredVehicleVendor = suggestions;
                break;

              case 'VehicleType':
                oGbThis.filteredVehicleType = suggestions;
                break;

              case 'GdmForLhs':
                oGbThis.filteredGdmForLhs = suggestions;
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
      case 'FinalBranch': oGbThis.filteredBranch = []; break;
      case 'VehicleRtoNo': oGbThis.filteredVehicleNo = []; break;
      case 'VehicleVendor': oGbThis.filteredVehicleVendor = []; break;
      case 'VehicleType': oGbThis.filteredVehicleType = []; break;
      case 'GdmForLhs': oGbThis.filteredGdmForLhs = []; break;
    }
  }

  clearField(fieldType: string) {
    switch (fieldType) {
      case 'FinalBranch':
        this.oLhsDataEntity.lhsHead.FinalBranch = { Code: '', Text: '' };
        this.filteredBranch = [];
        break;
      case 'VehicleRtoNo':
        this.oLhsDataEntity.lhsHead.VehicleRtoNo = { Code: '', Text: '' };
        this.oLhsDataEntity.lhsHead.VehicleNature = { Code: '', Text: '' };
        this.oLhsDataEntity.lhsHead.IsAttachedVehicle = false;
        this.filteredVehicleNo = [];
        break;
      case 'VehicleVendor':
        this.oLhsDataEntity.lhsHead.VehicleVendor = { Code: '', Text: '' };
        this.filteredVehicleVendor = [];
        break;
      case 'VehicleType':
        this.oLhsDataEntity.lhsHead.VehicleType = { Code: '', Text: '' };
        this.filteredVehicleType = [];
        break;
      case 'GdmForLhs':
        this.gdmSearchModel = { Code: '', Text: '' };
        this.filteredGdmForLhs = [];
        break;
    }
  }

  // Select suggestion
  async selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'FinalBranch':
        oGbThis.oLhsDataEntity.lhsHead.FinalBranch = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredBranch = [];
        oGbThis.manageLhsRoutesData();
        break;

      case 'VehicleRtoNo':
        oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo = { Code: suggestion.Code, Text: suggestion.Text };

        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor = { Code: suggestion.VehicleVendor_Code, Text: suggestion.VehicleVendor_Text };
        oGbThis.oLhsDataEntity.lhsHead.VehicleType = { Code: suggestion.VehicleType_Code, Text: suggestion.VehicleType_Text };
        oGbThis.oLhsDataEntity.lhsHead.VehicleNature = {
          Code: suggestion.VehicleNature_Code,
          Text: suggestion.VehicleNature_Text
        };
        oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle = suggestion.VehicleNature_Text === 'ATTACHED';
        oGbThis.oLhsDataEntity.lhsHead.TdsPercentage = suggestion.TdsPercentage
          ? Number(suggestion.TdsPercentage)
          : 0;
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oLhsDataEntity.lhsHead);
        oGbThis.filteredVehicleNo = [];
        break;

      case 'VehicleVendor':
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredVehicleVendor = [];
        break;

      case 'VehicleType':
        oGbThis.oLhsDataEntity.lhsHead.VehicleType = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredVehicleType = [];
        break;

      case 'GdmForLhs':
        const isAlreadyAdded = oGbThis.oLhsDataEntity.lhsDetails.some((detail: any) =>
          !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail) &&
          String(detail?.LinkedGdmId?.Code) === String(suggestion?.Code)
        );
        if (isAlreadyAdded) {
          const alert = await this.alertController.create({
            header: 'Already Added',
            message: `GDM "${suggestion?.Text || ''}" is already in the list.`,
            buttons: ['OK']
          });
          await alert.present();
          this.clearField('GdmForLhs');
          return;
        }
        oGbThis.gdmSearchModel = { Code: suggestion.Code, Text: suggestion.Text };
        const newDetail = JSON.parse(JSON.stringify(oGbThis.oLhsEmptyRecords["LhsDetail"]));
        newDetail.LinkedGdmId = { Code: suggestion.Code || '-1', Text: suggestion.Text || null };
        newDetail.GdmFromBranch = { Code: suggestion.GdmFromBranch_Code || '-1', Text: suggestion.GdmFromBranch_Text || null };
        newDetail.GdmToBranch = { Code: suggestion.GdmToBranch_Code || '-1', Text: suggestion.GdmToBranch_Text || null };
        newDetail.GdmWeight = suggestion.GdmWeight || 0;
        newDetail.GdmQuantity = suggestion.GdmQuantity || 0;
        newDetail.GdmEta = suggestion.GdmEta ? new Date(suggestion.GdmEta) : null;
        newDetail.LinkedDate = suggestion.linked_dt ? new Date(suggestion.linked_dt) : null;
        newDetail.LinkingBranch = { Code: oGbThis.oLogisticSessionData?.LoginBranch?.Code || '-1', Text: oGbThis.oLogisticSessionData?.LoginBranch?.Text || null };
        newDetail.LinkingUser = { Code: oGbThis.oLogisticSessionData?.LoginUser?.Code || '-1', Text: oGbThis.oLogisticSessionData?.LoginUser?.Text || null };
        oGbThis.filteredGdmForLhs = [];
        oGbThis.oLhsDataEntity.lhsDetails.push(newDetail);
        oGbThis.gdmSearchModel = { Code: '', Text: '' };
        oGbThis.doRefreshOfLhsCascadingData();
        console.log("Lhs Detail:-", oGbThis.oLhsDataEntity.lhsDetails);
        break;
    }
  }

  onChangeCharges(olrCharge: any): void {

    console.log('charges', olrCharge);

    if (olrCharge?.RowId > 0) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(olrCharge);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(olrCharge);
    }

    if (!oGbThis.oLhsDataEntity?.lhsCharges ||
      !oGbThis.oLhsDataEntity?.lhsHead) {
      return;
    }

    let total = 0;

    oGbThis.oLhsDataEntity.lhsCharges.forEach((charge: any) => {

      let amt = parseFloat(charge?.Amount);

      if (isNaN(amt)) {
        amt = 0;
      }

      charge.Amount = amt;
      total += amt;

    });

    oGbThis.oLhsDataEntity.lhsHead.TotalExpense = total;

    const head = oGbThis.oLhsDataEntity.lhsHead;

    const totalExpense = parseFloat(head.TotalExpense) || 0;
    const totalAdvance = parseFloat(head.TotalAdvance) || 0;
    const tdsAmount = parseFloat(head.TdsAmount) || 0;

    head.BalanceAmount = totalExpense - totalAdvance - tdsAmount;
    if (head.RowId > 0) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(head);
    }

  }

  calculateBalance(): void {

    const head = oGbThis.oLhsDataEntity.lhsHead;

    const totalExpense = parseFloat(head.TotalExpense) || 0;
    const totalAdvance = parseFloat(head.TotalAdvance) || 0;
    const tdsAmount = parseFloat(head.TdsAmount) || 0;

    head.BalanceAmount = totalExpense - totalAdvance - tdsAmount;

  }

  calculateTotalAmount(): void {
    if (oGbThis.oLhsDataEntity?.lhsCharges?.length) {
      oGbThis.oLhsDataEntity.lhsCharges.GrandTotal = oGbThis.oLhsDataEntity.lhsCharges
        .reduce((sum: any, charge: any) => sum + (charge.Amount || 0), 0);
    }
    // oGbThis.calculateBalanceAmount();
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oLhsDataEntity.lhsHead);
    //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrDetails);
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)) {
      sLoadMsg = "Please enter data to create new LHS entry";
    } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
      sLoadMsg = "Selected LHS entry is loaded as closed, data can NOT be modified and saved";
    } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
      sLoadMsg = "Selected LHS entry loaded as open, data can be modified and saved";
    }
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }

  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oLhsDataEntity.lhsDetails.find(
      (record: any, index: any) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oLhsDataEntity.lhsDetails = { ...recordToEdit };
      oGbThis.isModalVisible = true;
    } else {
      console.error('Record not found with RowId:', RowId);

    }
  }

  getLhsEntryPageData(): void {
    let sContext = 'getLhsEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "IsRouteComp,vech_owner_mkt_min_frt,MaxWeight,PurchaseCntrOnPartyArea,Mkt_Fr_percent_ratio,vech_market_percentage,APPLY_CONTRACTLHS_LAR,LGT_LHS_PRINT_URL,CHARGESEDIT,LGT_IS_TRIP_CREATE",
        "AppListRefNames": "GDM_TYPE,LHS_STATUS,LHS_ROUTE_STATUS,LHS_DEMAND_STATUS,VEHICLE_OWNER_TYPE,BILL_RECEIPT_TYPES,CHALLEN_TYPE,CHALLAN_DOC_TYPE",
        "EntityRowId": sGbEntityRowId
      };

    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oLhsDataEntity = JSON.parse(oApiResponse.DataOutPackets["LhsDataEntity"]);
      console.log(" oGbThis.oLhsDataEntity", oGbThis.oLhsDataEntity);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log(" oGbThis.oAppVariables", oGbThis.oAppVariables);
      oGbThis.oLhsEmptyRecords["LhsAdvance"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets["LhsEmptyRecords"])["LhsAdvance"]);
      oGbThis.oLhsEmptyRecords["LhsDetail"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets["LhsEmptyRecords"])["LhsDetail"]);
      oGbThis.oLhsEmptyRecords["LhsRoute"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets["LhsEmptyRecords"])["LhsRoute"]);
      oGbThis.oLhsDataEntity.lhsHead.CreatedDate = oGbThis.oLhsDataEntity.lhsHead.CreatedDate ? oGbThis.oLhsDataEntity.lhsHead.CreatedDate.split('T')[0] : '';
      // oGbThis.oLhsDataEntity.lhsHead.CreatedDate = fullDateTime.substring(0, 16);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;
      if (oGbThis.oLhsDataEntity.lhsAdvances.length < 1) {
        oGbThis.oAdvanceActiveFormData = oGbThis.oLhsEmptyRecords["LhsAdvance"];
      } else {
        oGbThis.oAdvanceActiveFormData = oGbThis.oLhsDataEntity.lhsAdvances[0];
      }
      oGbThis.setupLhsEnableDisableDataMatrix();
      //ManagePetrolPumpVendor.setup();
      // ManageAddManualRoutes.setup();
      // ManageGstCalc.setup();

      /* below is not functional is for debug */
      oGbThis.sApiOutput = JSON.stringify(oGbThis.oLhsEmptyRecords);
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + '\n' + JSON.stringify(oGbThis.oAppDataLists) + '\n\n' + JSON.stringify(oGbThis.oLhsEmptyRecords["LhsAdvance"]);
    });
  }

  processLhsEnableDisableDataMatrix(sControlId: string): boolean {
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

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oLhsDataEntity.lhsDetails);
    //oGbThis.calculateTotalsAndInvoiceNos();
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'GDM_TYPE':
        const GDM_TYPE = oGbThis.oAppDataLists.GDM_TYPE.find(
          (option: any) => option.Code === oGbThis.oLhsDataEntity.lhsHead.LoadType.Code
        );
        if (GDM_TYPE) {
          oGbThis.oLhsDataEntity.lhsHead.LoadType.Text = GDM_TYPE.Text;
        }
        console.log('Lhs type', oGbThis.oLhsDataEntity.lhsHead.LoadType.Code, oGbThis.oLhsDataEntity.lhsHead.LoadType.Text);
        break;



      default:
    }
  }

  openChargesModal() {
    oGbThis.isChargesModalVisible = true;
    if (!oGbThis.oLhsDataEntity.lhsCharges) {
      oGbThis.oLhsDataEntity.lhsCharges = [];
    }
  }

  closeChargesModal() {
    oGbThis.isChargesModalVisible = false;
  }

  // closeGdmPopup() {
  //   oGbThis.isGdmModalOpen = false;
  //   oGbThis.gdmSearchText = '';
  //   oGbThis.filteredGdmList = [];
  // }

  // onGdmSearch(event: any) {

  //   const input = (event?.target?.value || '').toLowerCase();

  //   if (!input || input.trim().length < 3) {
  //     this.filteredGdmList = [];
  //     return;
  //   }

  //   const oSearchSpec = {
  //     ConfigId: 'SelectGdmListAvailableForLhs',
  //     ComboDialogMode: 0,
  //     UserSearchText: `%${input}%`,
  //     UmbrellaSearchText: '%%',
  //     ExcludeRowIds: '',
  //     ProcessExcludeRowIds: true,
  //     CustomSearchParms: {
  //       sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0
  //     }
  //   };

  //   const oDataInPackets = {
  //     SearchSpec: JSON.stringify(oSearchSpec)
  //   };

  //   this.oRestApiService.getPostApiResponse(
  //     'SYS_COMBO_DIALOGS',
  //     'Get_SearchDataList',
  //     oDataInPackets,
  //     true,
  //     (oApiResponse: any) => {

  //       if (oApiResponse?.oDataOutPackets) {

  //         const result = JSON.parse(
  //           oApiResponse.DataOutPackets["Get_SearchDataList"]
  //         );

  //         oGbThis.filteredGdmList =
  //           result?.SearchDataResult?.resultDataRows || [];

  //       } else {
  //         oGbThis.filteredGdmList = [];
  //       }
  //     }
  //   );
  // }

  // selectGdmFromPopup(gdm: any) {

  //   const newDetail = {
  //     RowId: -1,
  //     LinkedGdmId: {
  //       Code: gdm.Code,
  //       Text: gdm.Text
  //     },
  //     GdmFromBranch: {
  //       Code: gdm.GdmFromBranch_Code,
  //       Text: gdm.GdmFromBranch_Text
  //     },
  //     GdmToBranch: {
  //       Code: gdm.GdmToBranch_Code,
  //       Text: gdm.GdmToBranch_Text
  //     },
  //     GdmWeight: gdm.GdmWeight,
  //     GdmQuantity: gdm.GdmQuantity,
  //     GdmEta: gdm.GdmEta,
  //     LinkedDate: new Date()
  //   };

  //   oGbThis.oLhsDataEntity.lhsDetails.push(newDetail);

  //   oGbThis.closeGdmPopup();
  // }

  // clearGdmSearch() {
  //   this.searchText = '';
  //   this.gdmList = [];
  // }

  setupLhsEnableDisableDataMatrix(): void {
    oGbLhsEnableDisableDataMatrix = {
      "LhsType": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      "BalancePayableAtBranch": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockSelectionFields()"),

      "FinalBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      // "VehicleRtoNo" : new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      //"VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "(oGbThis.oLhsDataEntity.lhsHead.IsDisableModify === true && !oGbThis.IsAdmin()) ? true : false"),
      //"VehicleRtoNo": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),

      "VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "!(oGbThis.oLhsDataEntity.lhsHead.RowId < 1 || (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment)) || oGbThis.oLhsDataEntity.lhsHead.IsDisableModify"),
      "DestinationCity": new EnableDisableEntry(ControlType.TelrikJqCombo, "sLhsType === 'FTL_GDM' ? false : true"),
      "DemandAmount": new EnableDisableEntry(ControlType.Html, "ManageDemandProcess.isDemandDisabled()"),
      "btnSelectGdmListAvailableForLhs": new EnableDisableEntry(ControlType.Html, "ManageLhsGdmDataActions.canGdmsAddedToLhs(0)"),
      // "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),
      "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html, "!(oGbThis.oLhsDataEntity.lhsHead.RowId < 1 || (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment)) || oGbThis.oLhsDataEntity.lhsHead.IsDisableModify"),

      "btnApplyPurchaseContract": new EnableDisableEntry(ControlType.Html, "ManageLhsApplyContract.isApplyButtonDisabled() "),
      "ChequeOrTransactionId": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
      "ChequeOrTransactionDate": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
      "BankName": new EnableDisableEntry(ControlType.TelrikJqCombo, "sPayModeRefText === 'CASH' ? true : false"),
      "DirectPrintNewLhs": new EnableDisableEntry(ControlType.Html, "!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)"),
      "PetrolPumpVendor": new EnableDisableEntry(ControlType.TelrikJqCombo, "!ManagePetrolPumpVendor.isInputDisabled()"),
      "TouchingBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageAddManualRoutes.isInputDisabled()"),
      "btnPrint": new EnableDisableEntry(ControlType.Html, "oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)")
    };
  }

  // processLhsEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbLhsEnableDisableDataMatrix[sControlId],
  //     lTelrikEnableState: boolean = null, sLhsType: string = '', sPayModeRefText: string = '',
  //     aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

  //   /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
  //   if (sControlId === 'DestinationCity') {
  //     sLhsType = UtilityService.getAppDropdownListElementByCode(oGbThis.oAppDataLists,
  //       'GDM_TYPE',
  //       oGbThis.oLhsDataEntity.lhsHead.LoadType.Code
  //     ).RefText;
  //   }

  //   /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
  //   if ((oGbThis.oLhsDataEntity.lhsAdvances.length > 0) && (aNonCashAdvanceFields.indexOf(sControlId) > -1)) {
  //     sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
  //       oGbThis.oAppDataLists,
  //       'BILL_RECEIPT_TYPES',
  //       oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord].PayMode.Code
  //     ).RefText;
  //   }

  //   try {
  //     if (oSpecification) {
  //       lRetValue = eval(oSpecification.Condition);
  //       // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
  //       if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
  //         lTelrikEnableState = (lRetValue) ? false : true;
  //         oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
  //       }
  //       //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
  //     }
  //   } catch (oError) {
  //     console.log('sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oError.message);
  //   }
  //   return lRetValue;
  // }

  async lhsEntryInvokeSaveApi(oEvent: any): Promise<void> {

    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oLhsDataEntity),
      oDataInPackets: any = { "saveLhsEntityGraph": sUserEntryLhsEntityGraph },
      sValidationsFailedMsg: string = ManagePreSaveValidations.isLhsEntryValidToSave();

    if (sValidationsFailedMsg) {
      oGbThis.isSubmitting = false;

      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: `${sValidationsFailedMsg}.`,
        buttons: ['OK']
      });

      await alertEl.present();
      return;
    }

    // if (ManageLhsApplyContract.isApplyContractNotApplicable()) {

    const confirmAlert = await this.alertController.create({
      header: 'Confirm Save',
      message: 'Are you sure you want to Save Lhs Entry?',
      buttons: [
        {
          text: 'Cancel',
          role: 'cancel',
          handler: () => {
            oGbThis.isSubmitting = false;
          }
        },
        {
          text: 'Yes',
          handler: () => {
            oGbThis.invokeLhsDataService('saveLhsEntityGraph', oDataInPackets);
          }
        }
      ]
    });

    await confirmAlert.present();

    // }
    // else if (oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount < 1) {

    //   oGbThis.oUxMsgService.showUxMessage(
    //     MsgType.Warning,
    //     "Please apply purchase contract before save",
    //     oGbThis
    //   );

    // }
    // else {

    //   const confirmAlert = await this.alertController.create({
    //     header: 'Confirm Save',
    //     message: 'Are you sure you want to Save Lhs Entry?',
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
    //           ManageLhsApplyContract.invokeApplyContractApiService(true);
    //         }
    //       }
    //     ]
    //   });

    //   await confirmAlert.present();
    // }
  }

  invokeLhsDataService(sApiContext: string, oDataInPackets: any): void {
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sApiContext, oDataInPackets, true, function (oApiResponse: any) {
      switch (sApiContext) {
        case 'saveLhsEntityGraph':
          oGbThis.lhsEntryProcessSaveApiResponse(oApiResponse);
          break;

        case 'applyLhsPurchaseContract':
          ManageLhsApplyContract.processApplyContractApiResponse(oApiResponse);
          break;

        default:
      }
    });
  }

  onClickRemovedGdmNo(event: any) {
    let oTarget: any = event.currentTarget || event.target, sTargetId: string = oTarget.id;
    ManageLhsGdmDataActions.removeSelectedGdmFromLhsEntity(sTargetId);
  }

  async lhsEntryProcessSaveApiResponse(oApiResponse: any) {

    let sStatusMsg = oApiResponse.DataOutPackets["StatusMsg"];
    let lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oLhsDataEntity.lhsHead
      );

    let sApplyContractMsg: string =
      (ManageLhsApplyContract.isApplyContractNotApplicable()) ? '' : ' Purchase contract applied again during save.';

    if (oApiResponse.Result < 0) {

      const errorAlert = await this.alertController.create({
        header: 'Error',
        message: oApiResponse.ErrorMsg,
        buttons: ['OK']
      });

      await errorAlert.present();
      return;
    }


    sStatusMsg = sStatusMsg + sApplyContractMsg;


    oGbThis.oLhsDataEntity =
      JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

    const successAlert = await this.alertController.create({
      header: 'Save Status',
      message: sStatusMsg,
      buttons: ['OK']
    });

    await successAlert.present();

    oGbThis.isSubmitting = false;

  }


  ClearList() {
    let sLoadMsg: string = '';
    oGbThis.isModalVisible = false;
  }

  openModal() {
    oGbThis.isModalVisible = true;
  }

  manageLhsRoutesData() {
    let oInputParms: any = {
      "FromBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code,
      "FinalBranchRowId": oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code
    },
      nTypeOfRouteSetup: number = parseInt(oGbThis.oAppVariables['ISROUTECOMP']),
      aLhsRoutes: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes),
      oDataInPackets: any = { "NewLhsEntryRouteParms": JSON.stringify(oInputParms) };

    /* Define closure functions to handle LHS routes as per app variable value */
    let SetupLhsRoutes = {
      handleAdhocRoutes: function () {
        let sFinalBranchRowId: string = oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code,
          oNewRouteRecord: any = JSON.parse((JSON.stringify(oGbThis.oLhsEmptyRecords["LhsRoute"])));

        if (aLhsRoutes.length < 1) {
          oNewRouteRecord.RowId = UtilityService.getRandomRowId();
          oNewRouteRecord.RouteViaBranch.Code = "-1";
          oNewRouteRecord.RouteViaBranch.Text = "";
          oNewRouteRecord.RouteSequenceNo = ManageAddManualRoutes.getNextRouteSeqNo();
          oGbThis.oLhsDataEntity.lhsRoutes.push(oNewRouteRecord);

          oGbThis.oUxMsgService.showUxMessage(MsgType.Info, "Default route added to LHS", oGbThis);
        }
      },
      handleDataDrivenRoutes: function () {
        let lFinalBranchSelected: boolean = (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1') ? true : false,
          lNewLheEntry: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead),
          lCanCallApi: boolean = ((lFinalBranchSelected) && (lNewLheEntry)) ? true : false;

        if (lCanCallApi) {
          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getNewLhsEntryRouteData', oDataInPackets, true, async function (oApiResponse: any) {
            let aFoundRoutes: any[] = [];

            try {
              aFoundRoutes = JSON.parse(oApiResponse.DataOutPackets["NewLhsEntryRouteData"]);
              oGbThis.oLhsDataEntity.lhsRoutes = aFoundRoutes;
              const successAlert = await oGbThis.alertController.create({
                header: 'Information',
                message: oApiResponse.DataOutPackets["StatusMsg"],
                buttons: ['OK']
              });

              await successAlert.present();
            } catch (oError) {
              const errorAlert = await oGbThis.alertController.create({
                header: 'Error',
                message: oApiResponse.DataOutPackets["StatusMsg"],
                buttons: ['OK']
              });

              await errorAlert.present();
            }
          });
        }
      },
      handleManualRoutes: function () {
        let aLhsRoutes: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes);
        if (aLhsRoutes.length < 1) {
          oGbThis.oUxMsgService.showUxMessage(MsgType.Info, "Enter at least one LHS route before saving", oGbThis);
        }
      }
    };

    if (nTypeOfRouteSetup === TypeOfLhsRoutes.AdhocOnActualParking) {
      SetupLhsRoutes.handleAdhocRoutes();

    } else if (nTypeOfRouteSetup === TypeOfLhsRoutes.MasterDataDriven) {
      SetupLhsRoutes.handleDataDrivenRoutes();

    } else if (nTypeOfRouteSetup === TypeOfLhsRoutes.ManualEntry) {
      SetupLhsRoutes.handleManualRoutes();
    }
  }

}

ManagePreSaveValidations = {
  isLhsEntryValidToSave: function (): string {
    let sConsolidatedValidMsg: string = "";

    sConsolidatedValidMsg = ManagePreSaveValidations.isMainEntryDataValid();

    if (sConsolidatedValidMsg.length < 1) {
      sConsolidatedValidMsg = ManagePreSaveValidations.isAdvanceTabDataValid();
    }

    if (sConsolidatedValidMsg.length < 1) {
      sConsolidatedValidMsg = ManagePreSaveValidations.isExpenseChargesDataValid();
    }

    if (sConsolidatedValidMsg.length < 1) {
      sConsolidatedValidMsg = ManagePreSaveValidations.isRoutesDataValid();
    }

    if (ManagePreSaveValidations.isNothingChanged()) {
      sConsolidatedValidMsg = "No data is added or changed after LHS entry loaded last on screen.";
    }

    return sConsolidatedValidMsg;
  },
  isNothingChanged: function (): boolean {
    return false;
  },

  isMainEntryDataValid: function (): string {
    let sMainLhsEntryDataValidMsg: string = '',
      sLhsType: string = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'GDM_TYPE',
        oGbThis.oLhsDataEntity.lhsHead.DemandStatus.Code
      ).RefText;
    let lIsLhsFtlType: boolean = (sLhsType === 'FTL_GDM') ? true : false, sDriverAndVehicleCellNo: string = '';
    const lhsCharges = oGbThis.oLhsDataEntity.lhsCharges;
    const minFreight = parseFloat(oGbThis.oAppVariables.VECH_OWNER_MKT_MIN_FRT || '0');
    const freightCharge = lhsCharges?.find(
      (charge: { ChargeHead: { Text: string; }; }) => charge.ChargeHead?.Text.toLowerCase() === 'freight'
    );
    // sDriverAndVehicleCellNo = (oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo === null) ? '' : oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim();
    // sDriverAndVehicleCellNo = (oGbThis.oLhsDataEntity.lhsHead.DriverCellNo === null) ? sDriverAndVehicleCellNo : (sDriverAndVehicleCellNo + oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim());
    // sDriverAndVehicleCellNo =  sDriverAndVehicleCellNo.trim();
    if (oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo != null && oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim().length > 0) {
      sDriverAndVehicleCellNo += oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo.trim();
    }
    // if (oGbThis.oLhsDataEntity.lhsHead.DriverCellNo != null && oGbThis.oLhsDataEntity.lhsHead.DriverCellNo.trim().length > 0) {
    //   sDriverAndVehicleCellNo += oGbThis.oLhsDataEntity.lhsHead.DriverCellNo.trim();
    // }

    sDriverAndVehicleCellNo = sDriverAndVehicleCellNo.trim();

    if (oGbThis.oLhsDataEntity.lhsHead.LoadType.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select LHS Type";
    } else if (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Final Branch";
    } else if ((lIsLhsFtlType) && (oGbThis.oLhsDataEntity.lhsHead.DestinationCity.Code === '-1')) {
      sMainLhsEntryDataValidMsg = "Please select Destination City for FTL Lhs Type it is mandatory";
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Vehicle No";
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code != '-1') {

      let vehicleNo = oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Text;


      //const validationMsg = UtilityService.validateVehicleNumber(vehicleNo);

      // if (validationMsg) {
      //   sMainLhsEntryDataValidMsg = validationMsg;
      // }
    }
    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Vehicle Vendor";
    }
    // else if (sDriverAndVehicleCellNo.length < 1) {      
    //   sMainLhsEntryDataValidMsg = "Please enter at least one of the cell no either Vehicle or Drive both cannot be blank";
    // } 
    // else if (oGbThis.oLhsDataEntity.lhsHead.DriverName.trim().length < 1) {
    //   sMainLhsEntryDataValidMsg = "Please enter Driver Name";
    // } 
    else if (sDriverAndVehicleCellNo.length < 1) {
      sMainLhsEntryDataValidMsg = "Please enter at least one of the cell numbers: Vehicle or Driver. Both cannot be blank";
    }
    // else if (
    //   !oGbThis.oLhsDataEntity.lhsHead.DriverName ||
    //   oGbThis.oLhsDataEntity.lhsHead.DriverName.trim().length < 1
    // ) {
    //   sMainLhsEntryDataValidMsg = "Please enter Driver Name";
    // }
    else if (
      (!oGbThis.oLhsDataEntity.lhsHead.IsDriverMaster &&
        (
          !oGbThis.oLhsDataEntity.lhsHead.DriverName ||
          oGbThis.oLhsDataEntity.lhsHead.DriverName.trim().length < 1
        )
      ) ||
      (oGbThis.oLhsDataEntity.lhsHead.IsDriverMaster &&
        (
          !oGbThis.oLhsDataEntity.lhsHead.DriverMaster ||
          !oGbThis.oLhsDataEntity.lhsHead.DriverMaster.Text ||
          oGbThis.oLhsDataEntity.lhsHead.DriverMaster.Text.trim().length < 1
        )
      )
    ) {
      sMainLhsEntryDataValidMsg = oGbThis.oLhsDataEntity.lhsHead.IsDriverMaster
        ? "Please select Driver Master"
        : "Please enter Driver Name";
    }

    else if (oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Text === 'MARKET_HIRED' || oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Text === 'MARKET') {
      const lhsCharges = oGbThis.oLhsDataEntity.lhsCharges;

      const isFreightAmountZero = lhsCharges?.some(
        (charge: { ChargeHead: { Text: string; }; Amount: number; }) => charge.ChargeHead?.Text.toLowerCase() === 'freight' && charge.Amount <= 0
      );

      if (isFreightAmountZero) {
        sMainLhsEntryDataValidMsg = "Please enter freight amount";
      }
    }
    else if (freightCharge && freightCharge.Amount < minFreight) {
      sMainLhsEntryDataValidMsg = `Freight amount must be at least ₹${minFreight}`;
    }

    else if (oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Code === '-1') {
      sMainLhsEntryDataValidMsg = "Please select Balance Payable at Branch";
    }

    if (sMainLhsEntryDataValidMsg.length < 1) {
      if (!ManageLhsGdmDataActions.isLhsContainsAtLeastOneGdm()) {
        sMainLhsEntryDataValidMsg = "Please add at least one GDM into LHS"
      }
    }
    return sMainLhsEntryDataValidMsg;
  },

  isRoutesDataValid: function (): string {
    let sRouteTabDataValidMsg: string = '', lRoutesMandatory: boolean = (oGbThis.oAppVariables['ISROUTECOMP'] === '1') ? true : false,
      aLhsRouteRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsRoutes);

    if ((lRoutesMandatory) && (aLhsRouteRecords.length < 1)) {
      sRouteTabDataValidMsg = 'No routes found on LHS';
    }
    return sRouteTabDataValidMsg;
  },
  isAdvanceTabDataValid: function (): string {
    let sAdvanceTabDataValidMsg: string = "", sPayModeRefText: string = '', sChequeTranRef: string = '', sChequeTranDate = '',
      aLhsAdvanceRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsAdvances);

    for (let nIndex = 0; nIndex < aLhsAdvanceRecords.length; nIndex++) {
      let oLhsAddvance: any = aLhsAdvanceRecords[nIndex],
        sLhsDateAsSqlStr: string = UtilityService.convertJsonDateToSqlDateString(oGbThis.oLhsDataEntity.lhsHead.EntryDate),
        oPayDateTime: ObjectDateTime = oLhsAddvance.PayDate, oChqTransDateTime: ObjectDateTime = oLhsAddvance.ChequeOrTransactionDate;

      oPayDateTime.SqlValue = UtilityService.convertEntryDateToSqlString(oPayDateTime.EntryValue);
      oChqTransDateTime.SqlValue = UtilityService.convertEntryDateToSqlString(oChqTransDateTime.EntryValue);

      //console.log("Advance validations pay, trans, today date " 
      //  + oPayDateTime.EntryValue + ' , ' + oGbThis.oLhsDataEntity.lhsHead.EntryDate + ' , ' + sLhsDateAsSqlStr);

      sAdvanceTabDataValidMsg = '';
      sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'BILL_RECEIPT_TYPES',
        oLhsAddvance.PayMode.Code
      ).RefText;

      if (oLhsAddvance.Amount <= 0) {
        sAdvanceTabDataValidMsg = "Please enter advance amount greate than zero";
      } else if (oLhsAddvance.PayMode.Code === '-1') {
        sAdvanceTabDataValidMsg = "Please select pay mode for advance";
      } else if ((oPayDateTime.EntryValue === null) || (oPayDateTime.EntryValue.trim().length < 1)) {
        sAdvanceTabDataValidMsg = "Please enter advance pay date";
      } else if (!UtilityService.isDateTimeStringValid(oPayDateTime)) {
        sAdvanceTabDataValidMsg = "Invalid advance pay date '{0}' please enter correct date".replace('{0}', oLhsAddvance.PayDate.EntryValue);
      } else if (oPayDateTime.SqlValue < sLhsDateAsSqlStr) {
        sAdvanceTabDataValidMsg = "Invalid advance pay date '{0}' cannot be less then LHS date".replace('{0}', oLhsAddvance.PayDate.EntryValue);
      } else if (oLhsAddvance.PayableAtBranch.Code === '-1') {
        sAdvanceTabDataValidMsg = "Please select advance payable at Branch";
      } else if (sPayModeRefText !== 'CASH') {
        sChequeTranRef = oLhsAddvance.ChequeOrTransactionId;

        if ((sChequeTranRef === null) || (sChequeTranRef.trim().length < 1)) {
          sAdvanceTabDataValidMsg = "Please enter Cheque or Reference for non-cash transaction";
        } else if ((oChqTransDateTime.EntryValue === null) || (oChqTransDateTime.EntryValue.trim().length < 1)) {
          sAdvanceTabDataValidMsg = "Please enter Cheque or Transaction Date for non-cash transaction";
        } else if (!UtilityService.isDateTimeStringValid(oChqTransDateTime)) {
          sAdvanceTabDataValidMsg = "Invalid Cheque or Transaction Date '{0}' please enter correct date".replace('{0}', oChqTransDateTime.EntryValue);
        } else if (oChqTransDateTime.SqlValue < sLhsDateAsSqlStr) {
          sAdvanceTabDataValidMsg = "InvalidCheque or Transaction Date '{0}' cannot be less then LHS date".replace('{0}', oChqTransDateTime.EntryValue);
        } else if (oLhsAddvance.BankName.Code === '-1') {
          sAdvanceTabDataValidMsg = "Please select Bank Name of for non-cash transaction";
        }
      }

      if (sPayModeRefText === 'CASH') {
        oLhsAddvance.ChequeOrTransactionId = null;
        oLhsAddvance.ChequeOrTransactionDate.EntryValue = null;
        oLhsAddvance.BankName = { "Code": "-1", "Text": "" };
      }

      if (sAdvanceTabDataValidMsg.length > 0) { break; }
    }
    return sAdvanceTabDataValidMsg;
  },
  isExpenseChargesDataValid: function (): string {
    let aLhsCharges: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsCharges),
      sExpenseChargesDataValidMsg: string = "", dFrtAmount: number = 0, dCombineAmount: number = 0;

    aLhsCharges.forEach(function (oLhsCharge: any, nIndex: number) {
      if (oLhsCharge.ChargeCode === 'FRT') {
        dFrtAmount = oLhsCharge.Amount;
      }
    });
    dCombineAmount = dFrtAmount + oGbThis.oLhsDataEntity.lhsHead.TotalAdvance;

    if (dCombineAmount === 0) {
      sExpenseChargesDataValidMsg = '';
    } else if (oGbThis.oLhsDataEntity.lhsHead.TotalAdvance < dFrtAmount) {
      sExpenseChargesDataValidMsg = '';
    } else if ((oGbThis.oLhsDataEntity.lhsHead.TotalAdvance > dFrtAmount) && (oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle)) {
      sExpenseChargesDataValidMsg = '';
    } else if (dFrtAmount < oGbThis.oLhsDataEntity.lhsHead.TotalAdvance) {
      sExpenseChargesDataValidMsg = 'LHS cannot have Fright less than advance amount';
    }

    return sExpenseChargesDataValidMsg;
  }

}

ManageGstCalc = {
  GstChrgList: ['CGS', 'SGS', 'IGS', 'UGS'],
  TypeOfGstTax: TypeOfGstTax.CentralStateGst,
  IsGstApplicable: true,              // Default is calculate GST
  GstCalculationData: {},
  setup: function (): void {
    let lNewLhsEntry: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead),
      nGstCallContext: number = (lNewLhsEntry) ? 0 : 1;
    ManageGstCalc.getGstCalculationData(nGstCallContext, true);
  },
  isGstChargeHead(sChrgHead: string): boolean {
    let lRetValue: boolean = ManageGstCalc.GstChrgList.some(function (sChrgCode: string) {
      return (sChrgHead === sChrgCode) ? true : false;
    });
    return lRetValue;
  },
  getGstCalculationData(nContext: number, lIsGstApplicable: boolean): void {
    let oInputParms: any = {
      "VendorRowId": (nContext < 1) ? "-1" : oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code,
      "FromBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code,
      "ToBranchRowId": (nContext < 1) ? "-1" : oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code
    },
      oDataInPackets: any = { "getGstCalculationData": JSON.stringify(oInputParms) };

    ManageGstCalc.IsGstApplicable = lIsGstApplicable;   // from page load get default value as 1 and from combo actual value 1 or 0
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getGstCalculationData', oDataInPackets, true, function (oApiResponse: any) {
      ManageGstCalc.GstCalculationData = JSON.parse(oApiResponse.DataOutPackets["GstCalculationData"]);
      ManageGstCalc.TypeOfGstTax = ManageGstCalc.GstCalculationData["TypeOfGstTax"];

      //console.log("GST context, enum type, JSON data " + nContext + ' , ' + ManageGstCalc.TypeOfGstTax + ' , '  + JSON.stringify(ManageGstCalc.GstCalculationData));
    });
  },
  applyGstCharges(aLhsCharges: any[], dBaseExpenseAmount: number): number {
    let dGstTaxSum: number = 0, lIsGstCharge: boolean = false;

    aLhsCharges.forEach(function (oLhscharge: any) {
      lIsGstCharge = ManageGstCalc.isGstChargeHead(oLhscharge.ChargeCode);

      if (lIsGstCharge) {
        oLhscharge.Amount = 0.0;

        if (ManageGstCalc.IsGstApplicable) {
          if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.CentralStateGst) && (oLhscharge.ChargeCode === 'CGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["CgstReg"]) / 100);

          } else if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.CentralStateGst) && (oLhscharge.ChargeCode === 'SGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["SgstReg"]) / 100);

          } else if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.IntegratedGst) && (oLhscharge.ChargeCode === 'IGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["IgstReg"]) / 100);

          } else if ((ManageGstCalc.TypeOfGstTax === TypeOfGstTax.UnionGst) && (oLhscharge.ChargeCode === 'UGS')) {
            oLhscharge.Amount = dBaseExpenseAmount * (parseFloat(ManageGstCalc.GstCalculationData["UgstReg"]) / 100);
          }
        }
        dGstTaxSum = dGstTaxSum + oLhscharge.Amount;
      }
    });

    return dGstTaxSum;
  }
}

ManageLhsGdmDataActions = {
  getExistingGdmGcRowIds: function (): string {
    let aLhsGdmRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsDetails),
      aRetValue: string[] = [];
    aLhsGdmRecords.forEach(oLhsDetailRow => {
      aRetValue.push(oLhsDetailRow.LinkedGdmId.Code);
    });

    return aRetValue.join();
  },
  canGdmsAddedToLhs: function (nContext: number): boolean {
    /* Get classical value can add = true else false */
    let lRetValue: boolean = (
      (oGbThis.oLhsDataEntity.lhsHead.LoadType.Code !== '-1') &&
      (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1')
      && (oGbThis.oLhsDataEntity.lhsHead.Status.Text !== 'Closed')
      //  &&(oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1')
    ) ? true : false;

    /* 
      nContext=0 means return value used for enable / disable button, null = enable. true = disable button
      ncontext=1 means can GDM added real logical value, false = do not allow add GDM. true = allow to add GDM 
    */
    if (nContext === 0) {
      lRetValue = (lRetValue) ? false : true;
    }  // else return use classical true/false value

    return lRetValue;
  },
  isLhsContainsAtLeastOneGdm: function (): boolean {
    let aLhsGdmRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsDetails),
      lRetValue: boolean = (aLhsGdmRecords.length > 0) ? true : false;
    return lRetValue
  },
  addSelectedGdmsToLhsEntity: function (aSelectedGdmRecords: any[]): void {
    /* control will never come here as button gets disabled if Gdms cannot be added but included as safety */
    if (ManageLhsGdmDataActions.canGdmsAddedToLhs(1)) {
      aSelectedGdmRecords.forEach(oSelectedGdm => {
        let oNewLhsDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLhsEmptyRecords["LhsDetail"]));

        oNewLhsDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewLhsDetailEmptyRecord.LinkedGdmId.Code = oSelectedGdm.Code;
        oNewLhsDetailEmptyRecord.LinkedGdmId.Text = oSelectedGdm.Text;
        oNewLhsDetailEmptyRecord.LinkedDate = oSelectedGdm.linked_dt;

        oNewLhsDetailEmptyRecord.LinkingBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oNewLhsDetailEmptyRecord.LinkingUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;

        oNewLhsDetailEmptyRecord.GdmFromBranch.Code = oSelectedGdm.GdmFromBranch_Code;
        oNewLhsDetailEmptyRecord.GdmFromBranch.Text = oSelectedGdm.GdmFromBranch_Text;

        oNewLhsDetailEmptyRecord.GdmToBranch.Code = oSelectedGdm.GdmToBranch_Code;
        oNewLhsDetailEmptyRecord.GdmToBranch.Text = oSelectedGdm.GdmToBranch_Text;
        if (oGbThis.oLhsDataEntity.lhsHead.DriverName === "" || oGbThis.oLhsDataEntity.lhsHead.DriverName == null) {
          oGbThis.oLhsDataEntity.lhsHead.DriverName = oSelectedGdm.GdmDriverName;
        }
        if (oGbThis.oLhsDataEntity.lhsHead.DriverCellNo === "" || oGbThis.oLhsDataEntity.lhsHead.DriverCellNo == null) {
          oGbThis.oLhsDataEntity.lhsHead.DriverCellNo = oSelectedGdm.GdmVehicleCellNo;
        }
        if (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code === '-1') {
          oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code = oSelectedGdm.VehicleNoCode;
          oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Text = oSelectedGdm.VehicleNo;
        }
        oNewLhsDetailEmptyRecord.GdmWeight = parseFloat(oSelectedGdm.GdmWeight);
        oNewLhsDetailEmptyRecord.GdmQuantity = parseFloat(oSelectedGdm.GdmQuantity);
        oNewLhsDetailEmptyRecord.GdmEta = oSelectedGdm.GdmEta;
        oGbThis.oLhsDataEntity.lhsDetails.push(oNewLhsDetailEmptyRecord);
      });
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oLhsDataEntity.lhsHead,
        'VehicleRtoNo',
        'VehicleRtoNo'
      );
    } else {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Warning, "Cannot add GDMs unless LHS Type, Final Branch and Vehicle No is entered", oGbThis);
    }
    return;
  },
  removeSelectedGdmFromLhsEntity: function (sTargetId: string): void {
    let nLhsDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nLhsDtlRowId, oGbThis.oLhsDataEntity.lhsDetails);
    //console.log('Got rowid of LHS detail record ? ' + nLhsDtlRowId + ' , ' + oGbThis.oLhsDataEntity.lhsDetails.length + ' , ' + nRecordIndex);

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oLhsDataEntity.lhsDetails);
  }
};

ManageLhsApplyContract = {
  LhsPurchaseContract: {},
  CalledViaSaveClick: false,
  ApplyRatesWithValidParameters: false,
  isLhsDataStageReady: function (): boolean {
    return true;
  },
  isChargeDisabled: function (oLhsCharge: any): boolean {
    return true;
  },
  isApplyContractNotApplicable: function (): boolean {
    let lContractApplyCustomerFlagOff: boolean = (oGbThis.oAppVariables['APPLY_CONTRACTLHS_LAR'] === '0') ? true : false;
    return lContractApplyCustomerFlagOff;
  },
  isApplyButtonDisabled: function (): boolean {
    let lRetValue: boolean = false, lContractParmValuesSelected: boolean =
      ((oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1') && (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1')) ? true : false;

    if (ManageLhsApplyContract.isApplyContractNotApplicable()) {
      lRetValue = true;
    } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify && !oGbThis.IsAdmin()) {
      lRetValue = true;
    } else if (!lContractParmValuesSelected) {
      lRetValue = true;
    }
    return lRetValue;
  },
  invokeApplyContractApiService: function (isArtificialCall: boolean): void {
    let lNewLhsEntry: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead) ? true : false;
    let sFromBranchRowId: string = (lNewLhsEntry) ? oGbThis.oLogisticSessionData.LoginBranch.Code : oGbThis.oLhsDataEntity.lhsHead.OriginalBranch.Code,
      sToBranchRowId: string = oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code,
      sLhsDate = (new Date()).toISOString().split('T')[0];

    ManageLhsApplyContract.ApplyRatesWithValidParameters = (
      (oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code !== '-1') && (oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code !== '-1')
    ) ? true : false;

    let oInputParms: any = {
      "VehicleVendorRowId": oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code,
      "VehicleNoRowId": oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code,
      "FromBranchRowId": sFromBranchRowId,
      "ToBranchRowId": sToBranchRowId,
      "LhsDate": sLhsDate
    },
      oDataInPackets: any = { "applyContractParms": JSON.stringify(oInputParms) };

    //console.log('Check context of call ? ' + ((isArtificialCall) ? 'Called via save btn click' : 'called by apply btn click') )
    if (isArtificialCall) {
      ManageLhsApplyContract.CalledViaSaveClick = true;
    }

    oGbThis.invokeLhsDataService('applyLhsPurchaseContract', oDataInPackets);
  },
  processApplyContractApiResponse: function (oApiResponse: any): void {
    let oDataInPackets: any = { "saveLhsEntityGraph": "" };

    ManageLhsApplyContract.LhsPurchaseContract = JSON.parse(oApiResponse.DataOutPackets["applyLhsPurchaseContract"]);
    ManageLhsApplyContract.applyContractRates(ManageLhsApplyContract.LhsPurchaseContract);

    // If artifically called get latest apply rate modified lhs entity and pass it to save API as input data
    if (ManageLhsApplyContract.CalledViaSaveClick) {
      oDataInPackets = { "saveLhsEntityGraph": JSON.stringify(oGbThis.oLhsDataEntity) };
      ManageLhsApplyContract.CalledViaSaveClick = false;
      oGbThis.invokeLhsDataService('saveLhsEntityGraph', oDataInPackets);
    } else {
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
    }
  },
  applyContractRates: function (oLhsApplyContractResult: any) {
    let aLhsCharges: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsCharges),
      aSkipCharges: string[] = oGbThis.aSkipChargesInDisplay.slice(),
      getLhsChargeIndex: (sChargeHead: string) => number = function (sChargeHead) {
        let nChargeIndex: number = -1;
        aLhsCharges.forEach(function (oLhsCharge: any, nIndex: number) {
          if (sChargeHead === oLhsCharge.ChargeCode) {
            nChargeIndex = nIndex;
          }
        });
        return nChargeIndex;
      };
    aSkipCharges.push('FRT');
    //console.log(JSON.stringify(oLhsApplyContractResult)); 

    oLhsApplyContractResult.lhsApplyContractCharges.forEach(function (oLhsApplyContractCharge: any, nIndex: number) {
      let nLhsChargeIndex: number = getLhsChargeIndex(oLhsApplyContractCharge.ChargeCode);

      //console.log('Contract Charge Code, nLhsChargeIndex ' +  oLhsApplyContractCharge.ChargeCode + ', ' + nLhsChargeIndex);

      if (nLhsChargeIndex > -1) {
        aLhsCharges[nLhsChargeIndex].Amount = oLhsApplyContractCharge.AmountRate;
        aLhsCharges[nLhsChargeIndex].AppliedChargeScopeRowId = oLhsApplyContractCharge.ChargeScopeRowId;
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(aLhsCharges[nLhsChargeIndex]);
      }
    });

    if (ManageLhsApplyContract.ApplyRatesWithValidParameters) {
      oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount = oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount + 1;
    }
    //console.log('No contract found still reached end point of apply rate process ' + oGbThis.oLhsDataEntity.lhsHead.AppliedContractCount);
  }
}
