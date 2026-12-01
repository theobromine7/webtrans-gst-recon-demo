import {
  Component,
  OnInit,
  Renderer2,
  AfterViewInit,
  ElementRef,
  ViewChild,
  ViewChildren,
  QueryList,
  ViewContainerRef,
  ComponentRef,
  NgZone,
} from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import {
  SearchDataSpec,
  SearchDataMode,
} from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ChangeDetectorRef } from '@angular/core';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';
import { LrPrintComponent } from 'src/app/Components/Print/lr-print/lr-print.component';
import { LoadingMemoComponent } from 'src/app/Components/Print/loading-memo/loading-memo.component';
import {
  ObjectReference,
  LogisticSessionData,
  ControlType,
  EnableDisableEntry,
  MsgType,
  ObjectDateTime,
} from 'src/app/framework/core/core-models';
import { VehicleentryComponent } from 'src/app/domain/Master/Vehicle/vehicleentry/vehicleentry.component';
import { Modal } from 'bootstrap';
import { PartyentryshortComponent } from 'src/app/domain/Master/Party/partyentryshort/partyentryshort.component';
import { validateConfiguredRequiredHeaderFields } from 'src/app/framework/core/ui-field-configuration-validation';

let sGbComponentId = 'LGT_LR';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let sCnRowId: string = '-1';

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
const EMPTY_OBJECTREF_DATA: ObjectReference = { Code: '-1', Text: '' };

@Component({
  selector: 'app-consignment-entry',
  templateUrl: './consignment-entry.component.html',
  styleUrls: ['./consignment-entry.component.css'],
})
export class ConsignmentEntryComponent implements OnInit {
  @ViewChildren(
    'Customer,VehicleType,VehicleNo,Consignee,Consignor,CustLocation,BusinessUnit,Part,FromBranch,ToBranch,Bparty,BStation,PODStation,FromLoc,ToLoc,ItemType,BankName',
    { read: ElementRef },
  )
  aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('vehicleEntryContainer', { read: ViewContainerRef, static: true })
  vehicleEntryContainer!: ViewContainerRef;
  vehicleEntryComponentRef!: ComponentRef<VehicleentryComponent>;
  oLogisticSessionData: LogisticSessionData =
    this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsgMode_detail: string = '';
  sUxMsgMode_head: string = '';
  sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = '';
  sUxMsgHead: string = '';
  sUxMsg_Cancle: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';

  isAdmin: boolean = false;
  lDirectPrintNewCN: boolean = true;
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oDataEntity: any = {};
  oLRDetailEmptyRecord: any = {};
  sLRDetailEmptyRecord: string = '';
  oLRChargesEmptyRecord: any = {};
  oLRDetailsList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oUiFieldConfiguration: any[] = [];
  expectedDateError: boolean = false;
  totalItemActualWeight: number = 0;
  totalItemQty: number = 0;
  totalActualCBM: number = 0;
  totalInvoiceAmount: number = 0;
  invoiceNos = [];
  totalChargesAmount: number = 0;
  Currentdatetime: string = '';
  isVehicleEntryOpen = false;
  entryId: string;
  showHideFields: boolean = false;
  showBankDetails: boolean = false;
  showVolumeCFTDetails: boolean = false;
  _baseFreight: number | null = null;
  isVolumeCalcMode: boolean = false;
  selectedConsignorCustType: any = '';
  selectedConsigneeCustType: any = '';
  isExpanded = false;
  isHover = false;
  stateRowId: any = '';

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private cdr: ChangeDetectorRef,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public dialog: MatDialog,
    public ngZone: NgZone,
  ) {}

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe((params) => {
      ((sGbEntityRowId = params['EntityRowId']),
        (sGbLegacySessionId = params['LegacySessionId']),
        (sGbEntityIndentRowId = params['EntityIndentRowId']));
    });
    oGbThis.isAdmin =
      oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(
      new Date(),
    );
    if (sGbEntityIndentRowId) {
      if (sGbEntityIndentRowId === '-1') {
        sGbEntityRowId = sGbEntityIndentRowId;
        oGbThis.getEntryPageData();
      } else {
        oGbThis.getEntryPageDataIndentForLr();
      }
    } else if (sGbEntityRowId) {
      oGbThis.getEntryPageData();
    } else {
      console.error('No valid identifiers found in query parameters.');
    }
  }

  toggleFields(): void {
    oGbThis.showHideFields = !oGbThis.showHideFields;
  }

  openPartyEntryModal(fieldToUpdate: string): void {
    oGbThis.isPartyModal = true;

    const dialogConfig = new MatDialogConfig();
    dialogConfig.width = '70vw';
    dialogConfig.panelClass = 'custom-dialog-container';

    dialogConfig.data = {
      oDataEntity: this.oDataEntity,
      oAppDataLists: this.oAppDataLists,
      fieldToUpdate: fieldToUpdate,
    };

    const dialogRef = this.dialog.open(PartyentryshortComponent, dialogConfig);

    dialogRef.afterClosed().subscribe((result) => {
      console.log('The Party Entry Short dialog was closed', result);

      if (result && result.newPartySaved && result.Cust_Code) {
        console.log(
          `New party created: Code = ${result.Cust_Code}, Text = ${result.Cust_Text}`,
        );

        if (result.fieldToUpdate === 'Consignor') {
          oGbThis.oDataEntity.lrHead.Consignor.Code = result.Cust_Code;
          oGbThis.oDataEntity.lrHead.Consignor.Text = result.Cust_Text;
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.oDataEntity.lrHead,
            'Consignor',
            'Consignor',
          );
        } else if (result.fieldToUpdate === 'Consignee') {
          oGbThis.oDataEntity.lrHead.Consignee.Code = result.Cust_Code;
          oGbThis.oDataEntity.lrHead.Consignee.Text = result.Cust_Text;
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.oDataEntity.lrHead,
            'Consignee',
            'Consignee',
          );
        }
      }
    });
  }

  openVehicleEntry(): void {
    const dialogRef = oGbThis.dialog.open(VehicleentryComponent, {
      width: '70vw',
      disableClose: true,
      data: {
        isModal: true,
      },
    });

    dialogRef.afterClosed().subscribe((result) => {
      console.log('The Vehicle Entry Short dialog was closed', result);

      if (result && result.newVehicleSaved && result.Vehicle_Code) {
        console.log(
          `New Vehicle created: Code = ${result.Vehicle_Code}, Text = ${result.Vehicle_Text}`,
        );

        oGbThis.oDataEntity.LrHead.VehicleNo.Code = result.Vehicle_Code;
        oGbThis.oDataEntity.LrHead.VehicleNo.Text = result.Vehicle_Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.LrHead,
          'VehicleNo',
          'VehicleNo',
        );
      }
    });
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      AppVariableNames:
        'AppVar_CN_IS_CHARGES_ViSIBLE,AppVar_CN_IS_CHARGES_Editable,AppVar_CN_IS_Cdt_Editable',
      AppListRefNames:
        'GC_PAYABLE_BY,LR_TYPES,DELIVERY_TYPE,BILL_RECEIPT_TYPES,COLLECTION_TYPE,TRANSPORT_MODE,TAX_PAYING_PARTY,TARRIF_TYPE,LR_PAYMENT_TYPES,PACKAGING_TYPES,GEN_UNITS',
      EntityRowId: sGbEntityRowId,
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        let lIsNewEntity: boolean = false,
          sLoadMsg: string = '';
        console.log('fetching', oApiResponse);
        oGbThis.oAppVariables = JSON.parse(
          oApiResponse.DataOutPackets['AppVariables'],
        );
        console.log('oAppVariables', oGbThis.oAppVariables);
        oGbThis.oAppDataLists = JSON.parse(
          oApiResponse.DataOutPackets['DropdownList'],
        );
        oGbThis.oUiFieldConfiguration = oGbThis.parseUiFieldConfiguration(
          oApiResponse.DataOutPackets['UiFieldConfiguration'],
        );
        console.log('DropDown Values:-', oGbThis.oAppDataLists);
        oGbThis.oDataEntity = JSON.parse(
          oApiResponse.DataOutPackets['DataEntity'],
        );
        oGbThis.stateRowId =
          oApiResponse.DataOutPackets['StateRowId']?.toString() || '0';
        oGbThis.sLRDetailEmptyRecord =
          oApiResponse.DataOutPackets['DetailEmptyRecord'];
        oGbThis.oLRDetailEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['DetailEmptyRecord'],
        );
        oGbThis.oLRChargesEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['ChargesEmptyRecord'],
        );

        console.log('oDataEntity', oGbThis.oDataEntity);
        console.log('DetailEmptyRecord', oGbThis.oLRDetailEmptyRecord);
        console.log('oLRChargesEmptyRecord', oGbThis.oLRChargesEmptyRecord);

        if (sGbEntityRowId === '-1') {
          const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(
            oGbThis.oDataEntity.lrHead.CreationDate,
          );
          oGbThis.oDataEntity.lrHead.CreationDate = fullDateTime.split('T')[0];

          oGbThis.oDataEntity.lrHead.createdDate =
            oGbThis.oRafaiOrmWrapper.formatInputDateTime(
              oGbThis.oDataEntity.lrHead.createdDate,
            );
          oGbThis.oDataEntity.lrHead.ExpectedCollectionDate =
            oGbThis.oRafaiOrmWrapper.formatInputDateTime(
              oGbThis.oDataEntity.lrHead.ExpectedCollectionDate,
            );
          oGbThis.oDataEntity.lrHead.CrtuserIP = oGbThis.oLocalIP;
          oGbThis.oDataEntity.lrHead.createdBy.Code =
            oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.lrHead.createdBy.Text =
            oGbThis.oLogisticSessionData.LoginUser.Text;
          oGbThis.oDataEntity.lrHead.CreatedForBusDept.Code =
            oGbThis.oLogisticSessionData.LoginDept.Code;
          oGbThis.oDataEntity.lrHead.CreatedByBranch.Code =
            oGbThis.oLogisticSessionData.LoginBranch.Code;
          oGbThis.oDataEntity.lrHead.FromBranch.Code =
            oGbThis.oLogisticSessionData.LoginBranch.Code;
          oGbThis.oDataEntity.lrHead.FromBranch.Text =
            oGbThis.oLogisticSessionData.LoginBranch.Text;
          oGbThis.oDataEntity.lrHead.CurrentBranch.Code =
            oGbThis.oLogisticSessionData.LoginBranch.Code;
          oGbThis.oDataEntity.lrHead.CurrentBranch.Text =
            oGbThis.oLogisticSessionData.LoginBranch.Text;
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
          // Defaults match the option Text case-insensitively: the app lists return
          // upper-cased names (e.g. "SURFACE", "LOCAL COLLECTION"), so an exact
          // 'Surface' / 'Local Collection' compare never matched and the hidden,
          // required Transport Mode stayed unset, blocking every save.
          const defaultDELIVERY_TYPE = oGbThis.oAppDataLists.DELIVERY_TYPE.find(
            (option) =>
              String(option.Text).trim().toUpperCase() === 'GODOWN DELIVERY',
          );
          if (defaultDELIVERY_TYPE) {
            oGbThis.oDataEntity.lrHead.DeliveryType.Code =
              defaultDELIVERY_TYPE.Code;
            oGbThis.oDataEntity.lrHead.DeliveryType.Text =
              defaultDELIVERY_TYPE.Text;
          }
          const defaultCOLLECTION_TYPE =
            oGbThis.oAppDataLists.COLLECTION_TYPE.find(
              (option) =>
                String(option.Text).trim().toUpperCase() === 'LOCAL COLLECTION',
            );
          if (defaultCOLLECTION_TYPE) {
            oGbThis.oDataEntity.lrHead.CollectionType.Code =
              defaultCOLLECTION_TYPE.Code;
            oGbThis.oDataEntity.lrHead.CollectionType.Text =
              defaultCOLLECTION_TYPE.Text;
          }
          const defaultTRANSPORT_MODE =
            oGbThis.oAppDataLists.TRANSPORT_MODE.find(
              (option) =>
                String(option.Text).trim().toUpperCase() === 'SURFACE',
            );
          if (defaultTRANSPORT_MODE) {
            oGbThis.oDataEntity.lrHead.TransportMode.Code =
              defaultTRANSPORT_MODE.Code;
            oGbThis.oDataEntity.lrHead.TransportMode.Text =
              defaultTRANSPORT_MODE.Text;
          }
        } else {
          const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(
            oGbThis.oDataEntity.lrHead.CreationDate,
          );
          oGbThis.oDataEntity.lrHead.CreationDate = fullDateTime.split('T')[0];
          oGbThis.oDataEntity.lrHead.UpduserIP = oGbThis.oLocalIP;
          oGbThis.oDataEntity.lrHead.updatedBy.Code =
            oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.lrHead.updatedBy.Text =
            oGbThis.oLogisticSessionData.LoginUser.Text;
          oGbThis.oDataEntity.lrHead.UpdatedDate =
            oGbThis.oRafaiOrmWrapper.formatInputDateTime(
              oGbThis.oDataEntity.lrHead.UpdatedDate,
            );
        }
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        console.log(
          ' oGbThis.oDataEntity.lrHead.Location.Code',
          oGbThis.oDataEntity.lrHead.Location.Code,
        );
        if (oGbThis.oDataEntity.lrHead.RowId === '-1') {
          sCnRowId = '-1';
          console.log('sCnRowId', oGbThis.sCnRowId);
        }
      },
    );
  }
  getEntryPageDataIndentForLr(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntityGraph_indent_for_lr';
    let oDataInPackets: any = {
      AppVariableNames:
        'lr_CFT_default_value,AppVar_CN_IS_CHARGES_ViSIBLE,AppVar_CN_IS_CHARGES_Editable,AppVar_CN_IS_Cdt_Editable',
      AppListRefNames:
        'GC_PAYABLE_BY,LR_TYPES,DELIVERY_TYPE,BILL_RECEIPT_TYPES,COLLECTION_TYPE,TRANSPORT_MODE,TAX_PAYING_PARTY,TARRIF_TYPE,LR_PAYMENT_TYPES,PACKAGING_TYPES,GEN_UNITS',
      //"INDENT_MODE,3PL,TARRIF_TYPE,MOVEMENT_TYPE,BANK,BUSINESS_UNIT,CARRIER,LR_BUSINESS_PROCESS,BILL_RECEIPT_TYPES,COLLECTION_TYPE,CONTRACT_CHARGE_APPLY,CONTRACT_CHARGE_SCOPE,CONTRACT_GEOGRAPHY,DELIVERY_TYPE,GC_PAYABLE_BY,GEN_UNITS,INSURANCE_BY,INSURANCE_COMPANY,ITEM_LIST,LR_OPS_STATUS,LR_PAYMENT_TYPES,LR_STATE,LR_TYPES,OBJECT_STATUS,PACKAGING_TYPES,TAX_PAYING_PARTY,TRANSPORT_MODE,VEHICLE_CONDITION_STATUS,REGION,ITEM_CATEGORY,ITEM_MASTER,BRANCH,LR_CHARGE_HEADS,LR_MODIFICATION_REASONS,VEHICLE_TYPES,VEHICLE_TYPES_CAPACITY,COUNTRY,STATE,VEHICLE_AGENT,ETA_REASON",
      EntityRowId: sGbEntityIndentRowId,
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      function (oApiResponse: any) {
        console.log('fetching', oApiResponse);
        oGbThis.oAppVariables = JSON.parse(
          oApiResponse.DataOutPackets['AppVariables'],
        );
        oGbThis.oAppDataLists = JSON.parse(
          oApiResponse.DataOutPackets['DropdownList'],
        );
        oGbThis.oUiFieldConfiguration = oGbThis.parseUiFieldConfiguration(
          oApiResponse.DataOutPackets['UiFieldConfiguration'],
        );
        oGbThis.oDataEntity = JSON.parse(
          oApiResponse.DataOutPackets['DataEntity'],
        );
        oGbThis.sLRDetailEmptyRecord =
          oApiResponse.DataOutPackets['DetailEmptyRecord'];
        oGbThis.oLRDetailEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['DetailEmptyRecord'],
        );
        oGbThis.oLRChargesEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['ChargesEmptyRecord'],
        );
        console.log('oDataEntity', oGbThis.oDataEntity);
        console.log('oAppVariables', oGbThis.oAppVariables);
        console.log('DetailEmptyRecord', oGbThis.oLRDetailEmptyRecord);
        console.log('oLRChargesEmptyRecord', oGbThis.oLRChargesEmptyRecord);
        oGbThis.oDataEntity.lrHead.CreatedForBusDept.Code =
          oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.lrHead.CrtuserIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.lrHead.createdBy.Code =
          oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.lrHead.createdBy.Text =
          oGbThis.oLogisticSessionData.LoginUser.Text;
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(
          oGbThis.oDataEntity.lrHead.CreationDate,
        );
        oGbThis.oDataEntity.lrHead.CreationDate = fullDateTime.split('T')[0];
        oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(
          oGbThis.oDataEntity.lrHead,
        );
        oGbThis.oDataEntity.lrDetails.forEach((element) => {
          oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(element);
        });
        oGbThis.lPageDataLoaded = Promise.resolve(true);
      },
    );
  }

  private parseUiFieldConfiguration(sConfiguration: string | undefined): any[] {
    if (!sConfiguration) { return []; }

    try {
      const aConfiguration = JSON.parse(sConfiguration);
      return Array.isArray(aConfiguration) ? aConfiguration : [];
    } catch (_oError) {
      return [];
    }
  }

  private findUiFieldConfiguration(sFieldKey: string): any | undefined {
    const sNormalizedFieldKey = String(sFieldKey || '').trim().toLowerCase();
    return (this.oUiFieldConfiguration || []).find(
      (oConfiguration: any) =>
        String(oConfiguration?.FieldKey || '').trim().toLowerCase() === sNormalizedFieldKey
    );
  }

  isUiFieldActive(sFieldKey: string): boolean {
    const oFieldConfiguration = this.findUiFieldConfiguration(sFieldKey);
    if (!oFieldConfiguration) { return true; }

    const oIsActive = oFieldConfiguration.IsActive;
    return !(oIsActive === false || oIsActive === 0 || String(oIsActive).toLowerCase() === 'false');
  }

  getUiFieldLabel(sFieldKey: string, sFallbackLabel: string): string {
    const oFieldConfiguration = this.findUiFieldConfiguration(sFieldKey);
    const sConfiguredLabel = String(oFieldConfiguration?.LabelText || '').trim();
    return sConfiguredLabel || sFallbackLabel;
  }

  isUiFieldRequired(sFieldKey: string, lLegacyRequired = false): boolean {
    const oFieldConfiguration = this.findUiFieldConfiguration(sFieldKey);
    if (!oFieldConfiguration || oFieldConfiguration.IsRequired === undefined || oFieldConfiguration.IsRequired === null) {
      return lLegacyRequired;
    }
    const oIsRequired = oFieldConfiguration.IsRequired;
    return oIsRequired === true || oIsRequired === 1 || String(oIsRequired).toLowerCase() === 'true';
  }

  ngAfterViewChecked() {
    if (oGbThis.nComboSetupStage < 1 && oGbThis.aComboDlgControls.length > 0) {
      console.log(
        'comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length,
      );
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack,
      );
    }
  }

  private applyFlatRateToFreight(): void {
    if (!oGbThis.oDataEntity?.lrCharges) return;

    const totalFlatFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Flat')
      .reduce((sum: number, d: any) => sum + (d.ItemRate || 0), 0);

    const totalKgFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Kg')
      .reduce((sum: number, d: any) => {
        const rate = Number(d.ItemRate) || 0;
        const chargedWeight = Number(d.ItemChargedWeight) || 0;
        return sum + rate * chargedWeight;
      }, 0);

    const freightCharge = oGbThis.oDataEntity.lrCharges.find(
      (c: any) => c.ChargeHead.Text?.toUpperCase() === 'FREIGHT',
    );

    if (freightCharge) {
      freightCharge.Amount = totalFlatFreight + totalKgFreight;
      oGbThis.calculateTotalAmount();
    }
  }

  private applyKgRateToFreight(): void {
    if (!oGbThis.oDataEntity?.lrCharges) return;

    const totalKgFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Kg')
      .reduce((sum: number, d: any) => {
        const rate = Number(d.ItemRate) || 0;
        const chargedWeight = Number(d.ItemChargedWeight) || 0;
        return sum + rate * chargedWeight;
      }, 0);

    const totalFlatFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Flat')
      .reduce((sum: number, d: any) => sum + (d.ItemRate || 0), 0);

    const freightCharge = oGbThis.oDataEntity.lrCharges.find(
      (c: any) => c.ChargeHead.Text?.toUpperCase() === 'FREIGHT',
    );

    if (freightCharge) {
      freightCharge.Amount = totalFlatFreight + totalKgFreight;
      oGbThis.calculateTotalAmount();
    }
  }

  private applyNosRateToFreight(): void {
    if (!oGbThis.oDataEntity?.lrCharges) return;
    const totalNosFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Nos.')
      .reduce((sum: number, d: any) => {
        const rate = Number(d.ItemRate) || 0;
        const qty = Number(d.ItemQty) || 0;
        return sum + rate * qty;
      }, 0);

    const totalFlatFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Flat')
      .reduce((sum: number, d: any) => sum + (d.ItemRate || 0), 0);

    const totalKgFreight = (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Kg')
      .reduce((sum: number, d: any) => {
        const rate = Number(d.ItemRate) || 0;
        const chargedWeight = Number(d.ItemChargedWeight) || 0;
        return sum + rate * chargedWeight;
      }, 0);

    const freightCharge = oGbThis.oDataEntity.lrCharges.find(
      (c: any) => c.ChargeHead.Text?.toUpperCase() === 'FREIGHT',
    );

    if (freightCharge) {
      freightCharge.Amount =
        totalFlatFreight + totalKgFreight + totalNosFreight;
      oGbThis.calculateTotalAmount();
    }
  }

  private applyAllFreight(): void {
    if (!oGbThis.oDataEntity) return;

    const details = oGbThis.oDataEntity.lrDetails || [];

    oGbThis.oDataEntity.lrCharges = oGbThis.oDataEntity.lrCharges || [];
    let freightCharge = oGbThis.oDataEntity.lrCharges.find(
      (c: any) =>
        (c?.ChargeHead?.Text ?? '').toString().toUpperCase() === 'FREIGHT',
    );
    if (!freightCharge) return;

    if (oGbThis._baseFreight === null) {
      oGbThis._baseFreight = Number(freightCharge.Amount || 0);
    }

    const lastDetail = details[details.length - 1];
    if (!lastDetail) return;

    const unit = lastDetail.GeneralUnits?.Text;
    const rate = Number(lastDetail.ItemRate) || 0;

    let newFreight = 0;

    switch (unit) {
      case 'Kg': {
        const cw =
          Number(lastDetail.ItemChargedWeight ?? lastDetail.ChargedWeight) || 0;
        newFreight = rate * cw;
        break;
      }

      case 'Nos.': {
        const qty = Number(lastDetail.ItemQty ?? lastDetail.Qty) || 0;
        newFreight = rate * qty;
        break;
      }

      case 'Flat': {
        newFreight = rate;
        break;
      }

      default:
        newFreight = 0;
    }

    // const totalFlat = details
    //   .filter((d: any) => d.GeneralUnits?.Text === 'Flat')
    //   .reduce((s: number, d: any) => s + (Number(d.ItemRate) || 0), 0);

    // const totalKg = details
    //   .filter((d: any) => d.GeneralUnits?.Text === 'Kg')
    //   .reduce((s: number, d: any) => {
    //     const rate = Number(d.ItemRate) || 0;
    //     const cw = Number(d.ItemChargedWeight ?? d.ChargedWeight) || 0;
    //     return s + (rate * cw);
    //   }, 0);

    // const totalNos = details
    //   .filter((d: any) => d.GeneralUnits?.Text === 'Nos.')
    //   .reduce((s: number, d: any) => {
    //     const rate = Number(d.ItemRate) || 0;
    //     const qty = Number(d.ItemQty ?? d.Qty) || 0;
    //     return s + (rate * qty);
    //   }, 0);

    // const newlyCalculatedFreight = totalFlat + totalKg + totalNos;
    // const finalFreight = oGbThis._baseFreight + newlyCalculatedFreight;

    freightCharge.Amount = Number(
      (
        Number(freightCharge.Amount || oGbThis._baseFreight) + newFreight
      ).toFixed(2),
    );
    oGbThis.calculateTotalAmount();
  }

  private calculateKgFreightSum(): number {
    return (oGbThis.oDataEntity.lrDetails || [])
      .filter((d: any) => d.GeneralUnits?.Text === 'Kg')
      .reduce(
        (sum: number, d: any) =>
          sum + (d.ItemRate || 0) * (d.ItemChargedWeight || 0),
        0,
      );
  }

  onOpencancleModel() {
    const display = `Are you sure you want to Cancel Consignment Id: ${oGbThis.oDataEntity.lrHead.LrId} ?.`;
    ManageMsgPanel.showScreenMessage(MsgType.Warning, display, 'CancelCN');
  }

  onClickAddItems() {
    const invalidField = oGbThis.ValidationsForDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'detail',
      );
      return;
    }

    if (oGbThis.oLRDetailEmptyRecord.GeneralUnits?.Text === 'Volume CFT') {
      oGbThis.calculateVolumetricWeight();
      oGbThis.isVolumeCalcMode = true;
    }

    if (sGbEntityRowId == '-1' && oGbThis.oDataEntity.lrHead.RowId <= 0) {
      ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Save', 'detail');
    } else {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Ready To Update',
        'detail',
      );
    }

    const existingIndex = oGbThis.oDataEntity.lrDetails.findIndex(
      (record) => record.RowId === oGbThis.oLRDetailEmptyRecord.RowId,
    );
    if (existingIndex === -1) {
      const newRecord = { ...oGbThis.oLRDetailEmptyRecord };
      newRecord.RowId =
        newRecord.RowId || oGbThis.oDataEntity.lrDetails.length + 1;
      oGbThis.oDataEntity.lrDetails.push(newRecord);
      oGbThis.isAllDetailsDeleted = false;
      oGbThis.applyAllFreight();
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(
        oGbThis.oLRDetailEmptyRecord,
      );
      oGbThis.oDataEntity.lrDetails[existingIndex] = {
        ...oGbThis.oLRDetailEmptyRecord,
      };
      oGbThis.applyAllFreight();
    }

    oGbThis.calculateTotalsAndInvoiceNos();
    oGbThis.isEditMode = false;
    oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oLRDetailEmptyRecord,
      'ItemType',
      'ItemType',
    );
    const modalCloseButton = document.querySelector(
      '[data-bs-dismiss="modal"]',
    ) as HTMLButtonElement;
    if (modalCloseButton) {
      modalCloseButton.click();
    }
    oGbThis.isVolumeCalcMode = false;
  }
  isEditMode: boolean = false;
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.lrDetails.find(
      (record, index) => record.RowId === RowId || index === RowId,
    );

    if (recordToEdit) {
      oGbThis.oLRDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      if (
        oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
          oGbThis.oLRDetailEmptyRecord,
        )
      ) {
        sLoadMsg = 'Please enter part details';
        ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      } else {
      }
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oLRDetailEmptyRecord,
        'ItemType',
        'ItemType',
      );
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  ClearList() {
    let sLoadMsg: string = '';
    if (
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oLRDetailEmptyRecord,
      )
    ) {
      sLoadMsg = 'Please enter part details';
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    } else {
      sLoadMsg = 'Selected record is open, data can be modified';
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oLRDetailEmptyRecord,
      'ItemType',
      'ItemType',
    );
  }
  calculateTotalsAndInvoiceNos() {
    oGbThis.totalActualCBM = 0;
    oGbThis.totalItemQty = 0;
    oGbThis.totalItemActualWeight = 0;
    oGbThis.totalInvoiceAmount = 0;
    oGbThis.invoiceNosSet = new Set();

    if (Array.isArray(oGbThis.oDataEntity.lrDetails)) {
      oGbThis.oDataEntity.lrDetails.forEach((record) => {
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
          return;
        }
        oGbThis.totalActualCBM += parseFloat(record.ActualCBM || 0);
        oGbThis.totalItemQty += parseFloat(record.ItemQty || 0);
        oGbThis.totalItemActualWeight += parseFloat(
          record.ItemActualWeight || 0,
        );
        oGbThis.totalInvoiceAmount += parseFloat(record.InvoiceAmount || 0);

        if (record.InvoiceNo) {
          oGbThis.invoiceNosSet.add(record.InvoiceNo);
        }
      });
    } else {
      console.error(
        'oGbThis.oDataEntity.lrDetails is not an array:',
        oGbThis.oDataEntity.lrDetails,
      );
    }
    oGbThis.invoiceNos = Array.from(oGbThis.invoiceNosSet);
    const commaSeparatedInvoiceNos = oGbThis.invoiceNos.join(', ');

    oGbThis.oDataEntity.lrHead.TotalActualCBM = oGbThis.totalActualCBM;
    oGbThis.oDataEntity.lrHead.TotalQty = oGbThis.totalItemQty;
    oGbThis.oDataEntity.lrHead.TotalWeight = oGbThis.totalItemActualWeight;
    oGbThis.oDataEntity.lrHead.InvoiceValue = oGbThis.totalInvoiceAmount;
    oGbThis.oDataEntity.lrHead.InvoiceNo = commaSeparatedInvoiceNos;

    console.log('Calculated Totals:', {
      TotalActualCBM: oGbThis.oDataEntity.lrHead.TotalActualCBM,
      TotalQty: oGbThis.oDataEntity.lrHead.TotalQty,
      TotalWeight: oGbThis.oDataEntity.lrHead.TotalWeight,
      InvoiceValue: oGbThis.oDataEntity.lrHead.InvoiceValue,
      InvoiceNo: oGbThis.oDataEntity.lrHead.InvoiceNo,
    });
  }
  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.lrDetails,
    );
    oGbThis.calculateTotalsAndInvoiceNos();
  }

  calculateTotalAmount(): void {
    if (oGbThis.oDataEntity?.lrCharges?.length) {
      oGbThis.oDataEntity.lrHead.GrandTotal =
        oGbThis.oDataEntity.lrCharges.reduce(
          (sum, charge) => sum + (charge.Amount || 0),
          0,
        );
    }
  }

  /*
   *** Section 2 - All combo and dialogs on page to be setup  ***
   */

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false,
      lReadOnly: boolean = false,
      sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.lrHead,
      )
    ) {
      sLoadMsg = 'Please enter data to create new entry';
    } else if (oGbThis.oDataEntity.lrHead.IsDisableModify) {
      sLoadMsg =
        'Selected CN entry is loaded as closed, data can NOT be modified and saved';
    } else {
      sLoadMsg =
        'Selected CN entry loaded as open, data can be modified and saved';
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromBranch':
        break;
      case 'select_Billing_station':
        break;
      case 'select_POD_station':
        break;
      case 'SelectToBranchForVehicleTat':
        break;
      case 'selectBankForCN':
        break;
      default:
    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(
    sSearchDataConfigId: string,
    sButton: string,
    aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode,
  ): void {
    let sShowInDebug: string = '',
      lDataSelected: boolean = aSelectedRecords.length > 0 ? true : false;
    let lHeaderFieldChanged: boolean = true,
      sComboTargetId: string = 'Dummy';

    if (!lDataSelected) {
      sSearchDataConfigId = 'ignore processing';
    }
    switch (sSearchDataConfigId) {
      case 'selectparty_consignee':
        oGbThis.oDataEntity.lrHead.Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.Consignee.Text = aSelectedRecords[0].Text;
        const consignee = aSelectedRecords[0];
        oGbThis.handleConsigneeSelection(consignee);
        oGbThis.oDataEntity.lrHead.ToBranch.Code =
          aSelectedRecords[0].Branch_code;
        oGbThis.oDataEntity.lrHead.ToBranch.Text =
          aSelectedRecords[0].Branch_Text;

        oGbThis.oDataEntity.lrHead.DeliveryAddress.Code =
          aSelectedRecords[0].AddressCode;
        oGbThis.oDataEntity.lrHead.DeliveryAddress.Text =
          aSelectedRecords[0].AddressText;

        oGbThis.oDataEntity.lrHead.DeliveryArea.Code =
          aSelectedRecords[0].AreaCode;
        oGbThis.oDataEntity.lrHead.DeliveryArea.Text =
          aSelectedRecords[0].AreaText;

        oGbThis.oDataEntity.lrHead.ConsigneeGstNo =
          aSelectedRecords[0].BillingPartyGstNo;
        oGbThis.oDataEntity.lrHead.ConsigneeMobile =
          aSelectedRecords[0].PhoneNo;

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.lrHead,
          'DeliveryArea',
          'ToLoc',
        );
        sComboTargetId = 'Consignee';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.lrHead.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.Consignor.Text = aSelectedRecords[0].Text;
        const consignor = aSelectedRecords[0];
        oGbThis.handleConsignorSelection(consignor);
        oGbThis.oDataEntity.lrHead.CollectionAddress.Code =
          aSelectedRecords[0].AddressCode;
        oGbThis.oDataEntity.lrHead.CollectionAddress.Text =
          aSelectedRecords[0].AddressText;

        oGbThis.oDataEntity.lrHead.CollectionArea.Code =
          aSelectedRecords[0].AreaCode;
        oGbThis.oDataEntity.lrHead.CollectionArea.Text =
          aSelectedRecords[0].AreaText;

        oGbThis.oDataEntity.lrHead.ConsignorGstNo =
          aSelectedRecords[0].BillingPartyGstNo;
        oGbThis.oDataEntity.lrHead.ConsignorMobile =
          aSelectedRecords[0].PhoneNo;

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.lrHead,
          'CollectionArea',
          'FromLoc',
        );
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
        oGbThis.oLRDetailEmptyRecord.ItemDescription =
          aSelectedRecords[0].part_discription;
        sComboTargetId = 'Part';
        break;
      case 'SelectFromBranch':
        oGbThis.oDataEntity.lrHead.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForVehicleTat':
        oGbThis.oDataEntity.lrHead.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'select_Billing_party':
        oGbThis.oDataEntity.lrHead.BillingParty = {
          Code: aSelectedRecords[0].Code,
          Text: aSelectedRecords[0].Text,
        };
        oGbThis.oDataEntity.lrHead.BillingPartyGSTNo =
          aSelectedRecords[0].BillingPartyGstNo;

        sComboTargetId = 'Bparty';
        break;
      case 'select_Billing_station':
        oGbThis.oDataEntity.lrHead.BillingStationBranch = {
          Code: aSelectedRecords[0].Code,
          Text: aSelectedRecords[0].Text,
        };
        sComboTargetId = 'BStation';
        break;
      case 'select_POD_station':
        oGbThis.oDataEntity.lrHead.pod_station = {
          Code: aSelectedRecords[0].Code,
          Text: aSelectedRecords[0].Text,
        };
        sComboTargetId = 'PODStation';
        break;
      case 'SelectFromLocation':
        oGbThis.oDataEntity.lrHead.CollectionArea = {
          Code: aSelectedRecords[0].Code,
          Text: aSelectedRecords[0].Text,
        };
        sComboTargetId = 'FromLoc';
        break;
      case 'SelectToLocation':
        oGbThis.oDataEntity.lrHead.DeliveryArea = {
          Code: aSelectedRecords[0].Code,
          Text: aSelectedRecords[0].Text,
        };
        sComboTargetId = 'ToLoc';
        break;
      case 'selectItem':
        oGbThis.oLRDetailEmptyRecord.ItemType.Code = aSelectedRecords[0].Code;
        oGbThis.oLRDetailEmptyRecord.ItemType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ItemType';
        break;
      case 'selectBankForCN':
        oGbThis.oDataEntity.lrHead.BankName.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.lrHead.BankName.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BankName';
        break;
      default:
    }
  }
  comboDialogResetValueCallBack(
    sSearchDataConfigId: string,
    sFieldName: string,
  ): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { Code: '-1', Text: null };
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
        oGbThis.oDataEntity.lrHead.ToBranch = oEmptyFk;
        oGbThis.oDataEntity.lrHead.DeliveryAddress = oEmptyFk;
        oGbThis.oDataEntity.lrHead.DeliveryArea = oEmptyFk;
        oGbThis.oDataEntity.lrHead.ConsigneeGstNo = '';
        oGbThis.oDataEntity.lrHead.ConsigneeMobile = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.lrHead,
          'DeliveryArea',
          'ToLoc',
        );
        sFieldName = 'Consignee';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.lrHead.Consignor = oEmptyFk;
        oGbThis.oDataEntity.lrHead.FromBranch = oEmptyFk;
        oGbThis.oDataEntity.lrHead.CollectionAddress = oEmptyFk;
        oGbThis.oDataEntity.lrHead.CollectionArea = oEmptyFk;
        oGbThis.oDataEntity.lrHead.ConsignorGstNo = '';
        oGbThis.oDataEntity.lrHead.ConsignorMobile = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.lrHead,
          'CollectionArea',
          'FromLoc',
        );

        sFieldName = 'Consignor';
        break;
      case 'SelectVehicleRtoNumberForLhs':
        oGbThis.oDataEntity.lrHead.VehicleNo = oEmptyFk;
        sFieldName = 'VehicleNo';
        break;
      case 'SelectSupplierParts':
        oGbThis.oLRDetailEmptyRecord.Part = oEmptyFk;
        oGbThis.oLRDetailEmptyRecord.PartNo = '';
        oGbThis.oLRDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'Part';
        break;
      case 'SelectFromBranch':
        oGbThis.oDataEntity.IndentHead.FromBranch = oEmptyFk;
        sFieldName = 'FromBranch';
        break;
      case 'SelectToBranchForVehicleTat':
        oGbThis.oDataEntity.IndentHead.ToBranch.Code = oEmptyFk;
        sFieldName = 'ToBranch';
        break;
      case 'select_Billing_party':
        oGbThis.oDataEntity.lrHead.BillingParty = oEmptyFk;
        oGbThis.oDataEntity.lrHead.BillingPartyGSTNo = '';
        sFieldName = 'Bparty';
        break;
      default:
    }

    return oPageFkFieldsKeys;
  }

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue = false;
    const isEditable = appVarToBool(
      oGbThis.oAppVariables?.APPVAR_CN_IS_CHARGES_EDITABLE,
    );
    const isVisible = appVarToBool(
      oGbThis.oAppVariables?.APPVAR_CN_IS_CHARGES_VISIBLE,
    );
    const hasContract = !!oGbThis.oDataEntity?.lrHead?.ContractId;

    const lrHead = oGbThis.oDataEntity?.lrHead;
    if (!lrHead) return false;

    //   Global lock (highest priority)
    if (!lrHead.IsLrEntryEditable) {
      return true;
    }

    //   CN-specific hard rules (UNCHANGED)
    switch (sControlId) {
      case 'AppliedQuotationNo':
        lRetValue = true;
        return lRetValue;

      case 'ExpectedCollectionDate':
        return sGbEntityRowId != '-1';

      case 'charges':
        // ✅ Admin can always edit
        if (oGbThis.isAdmin) return false;

        return false;
      case 'UnitsType':
        // If contract exists → disable when NOT editable
        if (hasContract) {
          lRetValue = !isEditable;
        }
        return lRetValue;
      case 'Rates':
        // If contract exists → disable when NOT editable
        if (hasContract) {
          lRetValue = !isEditable;
        }
        return lRetValue;
      case 'CancelCN':
        return !lrHead.LrId;

      case 'lrid':
        return (
          (sGbEntityRowId != '-1' && !sGbEntityIndentRowId) ||
          !lrHead.IsManualCN
        );

      case 'IsManualCN':
        return sGbEntityRowId != '-1' && !sGbEntityIndentRowId;

      case 'CNDate':
        return appVarToBool(oGbThis.oAppVariables?.APPVAR_CN_IS_CDT_EDITABLE);
    }

    //   MATRIX-DRIVEN LOGIC (LIKE SALES CONTRACT)
    const oSpecification = oGbThis.oGbCnEnableDisableMatrix?.[sControlId];

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);

      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          sControlId,
          !lRetValue,
        );
      }
    }

    return lRetValue;
  }
  onClickGoToCNEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = 'consignmententry';
    oGbThis.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams: {
            LegacySessionId: sGbLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        });
      });
  }

  isSubmitting: boolean = false;
  isAllDetailsDeleted: boolean = false;
  onSubmitLrForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    console.log('save lr', oGbThis.oDataEntity.lrHead);
    console.log('save detail', oGbThis.oDataEntity.lrDetails);
    console.log('save lr', oGbThis.oDataEntity);
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'head',
      );
      return;
    }
    // const onlyDeleted =
    //   Array.isArray(oGbThis.oDataEntity.lrDetails) &&
    //   oGbThis.oDataEntity.lrDetails.length > 0 &&
    //   oGbThis.oDataEntity.lrDetails.every(
    //     (d) => d.DataState && d.DataState.DBAction === 3
    //   );
    // oGbThis.isAllDetailsDeleted = onlyDeleted;

    // const hasValidDetails =
    //   Array.isArray(oGbThis.oDataEntity.lrDetails) &&
    //   oGbThis.oDataEntity.lrDetails.some((d) => d.DBAction !== 3);

    // if (
    //   !Array.isArray(oGbThis.oDataEntity.lrDetails) ||
    //   oGbThis.oDataEntity.lrDetails.length === 0 ||
    //   oGbThis.isAllDetailsDeleted
    // ) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     'Please add at least one Detail record before.',
    //     'detail'
    //   );
    //   return;
    // }
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
            oGbThis.oUxMsgService.showUxMessage(
              MsgType.Error,
              oApiResponse.ErrorMsg,
              oGbThis,
            );
            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              oApiResponse.ErrorMsg,
              'head',
            );
          } else {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              oApiResponse.DataOutPackets['StatusMsg'],
              'head',
            );
            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets['DataEntity'],
            );
            sGbEntityRowId = oApiResponse.DataOutPackets['DocRowId'];
            let sRoutePath: string = '/consignmententry';
            oGbThis.oComboDialogService
              .openInfoDialog(
                'Save',
                'Save Status',
                oApiResponse.DataOutPackets['StatusMsg'],
                ['ok'],
              )
              .afterClosed()
              .subscribe(() => {
                if (sGbEntityRowId === '-1') {
                  oGbThis.oRouter
                    .navigateByUrl('/poc', { skipLocationChange: true })
                    .then(() => {
                      oGbThis.oRouter.navigate([sRoutePath], {
                        queryParams: {
                          LegacySessionId: sGbLegacySessionId,
                          EntityRowId: sGbEntityRowId,
                        },
                        queryParamsHandling: null,
                      });
                    });
                } else {
                  oGbThis.oActivatedRoute.queryParams.subscribe((params) => {
                    let updatedQueryParams = {
                      LegacySessionId: sGbLegacySessionId,
                      EntityRowId: sGbEntityRowId,
                    };
                    oGbThis.oRouter.navigate([sRoutePath], {
                      queryParams: updatedQueryParams,
                      queryParamsHandling: null,
                    });
                  });
                  const fullDateTime =
                    oGbThis.oRafaiOrmWrapper.formatInputDateTime(
                      oGbThis.oDataEntity.lrHead.CreationDate,
                    );
                  oGbThis.oDataEntity.lrHead.CreationDate =
                    fullDateTime.split('T')[0];
                  oGbThis.oDataEntity.lrHead.UpduserIP = oGbThis.oLocalIP;
                  oGbThis.oDataEntity.lrHead.updatedBy.Code =
                    oGbThis.oLogisticSessionData.LoginUser.Code;
                  oGbThis.oDataEntity.lrHead.updatedBy.Text =
                    oGbThis.oLogisticSessionData.LoginUser.Text;
                  oGbThis.oDataEntity.lrHead.UpdatedDate =
                    oGbThis.oRafaiOrmWrapper.formatInputDateTime(
                      oGbThis.oDataEntity.lrHead.UpdatedDate,
                    );
                }
              });
            console.log(
              'Data saved successfully:',
              oApiResponse.DataOutPackets,
            );
          }
          oGbThis.isSubmitting = false;
        },
      );
    } else {
      oGbThis.isSubmitting = false;
    }
  }

  onCnPrintClick(): void {
    if (!sGbEntityRowId || sGbEntityRowId === '-1') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Please save the entry before printing the CN.',
        'head',
      );
      return;
    }
    oGbThis.openlrPrint(sGbEntityRowId);
  }

  CancelCN(Operation: string): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sOpr: Operation,
        sDoc: oGbThis.oDataEntity.lrHead.RowId,
        sLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
        sRemark: oGbThis.oDataEntity.lrHead.Cancel_Remark,
      },
      oDataInPackets: any = {
        ProcedureName: 'lgt_sp_CRUD_OPERATION_CANCEL_DELETE',
        Parms: JSON.stringify(oInputParms),
        SendSessionData: 'False',
      };

    console.log('datainpackets:', oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse.Result != 1) {
          console.log('DataOutPackets:', oApiResponse.ErrorMsg);
        } else {
          const modal = document.getElementById('CancelCN'); // Make sure this matches your modal ID
          if (modal) {
            const modalCloseButton = modal.querySelector(
              '[data-bs-dismiss="modal"]',
            ) as HTMLButtonElement;
            if (modalCloseButton) {
              modalCloseButton.click();
            }
          }
          oGbThis.oComboDialogService
            .openInfoDialog(
              'Save',
              'Save Status',
              `Consignment ID: ${oGbThis.oDataEntity.lrHead.LrId} Canceled Succesfully`,
              ['ok'],
            )
            .afterClosed()
            .subscribe(() => {
              oGbThis.getEntryPageData();
            });
        }
      },
    );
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
          this.cdr.detectChanges();
        });

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      },
    );
  }

  validateForm(): string | null {
    const isFTL = oGbThis.oDataEntity?.lrHead?.LrType?.Text === 'FTL';
    const ispartL =
      oGbThis.oDataEntity?.lrHead?.LrType?.Text === 'P- Part Load';
    const ispayableConsignee =
      oGbThis.oDataEntity?.lrHead?.PayableBy.Text === 'Consignee';

    const oConfiguredRequiredField = validateConfiguredRequiredHeaderFields(
      oGbThis.oUiFieldConfiguration,
      oGbThis.oDataEntity?.lrHead,
      'MainEntry',
      [
        'PayableBy', 'LrType', 'Consignor', 'FromLoc', 'Consignee', 'ToLoc',
        'DeliveryType', 'ToBranch', 'PaymentMode', 'Bparty', 'CollectionType',
        'VehicleNo', 'VehicleType', 'CCType', 'TransportMode', 'PaymentType', 'lrid',
      ],
    );
    if (oConfiguredRequiredField) {
      return oConfiguredRequiredField.LabelText;
    }

    const requiredFields = [
      {
        fieldKey: 'PayableBy',
        textValue: oGbThis.oDataEntity?.lrHead?.PayableBy.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.PayableBy.Code,
        name: oGbThis.getUiFieldLabel('PayableBy', 'Payable By'),
      },
      {
        fieldKey: 'LrType',
        textValue: oGbThis.oDataEntity?.lrHead?.LrType?.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.LrType?.Code,
        name: oGbThis.getUiFieldLabel('LrType', '(GC)Service Type'),
      },
      {
        fieldKey: 'Consignor',
        textValue: oGbThis.oDataEntity?.lrHead?.Consignor?.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.Consignor?.Code,
        name: oGbThis.getUiFieldLabel('Consignor', 'Consignor'),
      },
      {
        fieldKey: 'FromLoc',
        textValue: oGbThis.oDataEntity?.lrHead?.CollectionArea.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.CollectionArea.Code,
        name: oGbThis.getUiFieldLabel('FromLoc', 'From Location'),
      },

      {
        fieldKey: 'Consignee',
        textValue: oGbThis.oDataEntity?.lrHead?.Consignee?.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.Consignee?.Code,
        name: oGbThis.getUiFieldLabel('Consignee', 'Consignee'),
      },
      {
        fieldKey: 'ToLoc',
        textValue: oGbThis.oDataEntity?.lrHead?.DeliveryArea.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.DeliveryArea.Code,
        name: oGbThis.getUiFieldLabel('ToLoc', 'To Location'),
      },

      {
        fieldKey: 'DeliveryType',
        textValue: oGbThis.oDataEntity?.lrHead?.DeliveryType.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.DeliveryType.Code,
        name: oGbThis.getUiFieldLabel('DeliveryType', 'Delivery Type'),
      },
      // { textValue: oGbThis.oDataEntity?.lrHead?.ToBranch?.Text, codeValue: oGbThis.oDataEntity?.lrHead?.ToBranch?.Code, name: 'To Branch' },
      ...(isFTL
        ? [
            {
              fieldKey: 'ToBranch',
              textValue: oGbThis.oDataEntity?.lrHead?.ToBranch?.Text,
              codeValue: oGbThis.oDataEntity?.lrHead?.ToBranch?.Code,
              name: oGbThis.getUiFieldLabel('ToBranch', 'To Branch'),
            },
          ]
        : []),

      {
        fieldKey: 'PaymentMode',
        textValue: oGbThis.oDataEntity?.lrHead?.ModeOfPayment.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.ModeOfPayment.Code,
        name: oGbThis.getUiFieldLabel('PaymentMode', 'Payment Mode'),
      },

      {
        fieldKey: 'Bparty',
        textValue: oGbThis.oDataEntity?.lrHead?.BillingParty.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.BillingParty.Code,
        name: oGbThis.getUiFieldLabel('Bparty', 'Customer'),
      },

      {
        fieldKey: 'CollectionType',
        textValue: oGbThis.oDataEntity?.lrHead?.CollectionType.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.CollectionType.Code,
        name: oGbThis.getUiFieldLabel('CollectionType', 'Collection Type'),
      },
      // ...(ispartL
      //   ? []
      //   : [
      //       {
      //         textValue: oGbThis.oDataEntity?.lrHead?.VehicleNo?.Text,
      //         codeValue: oGbThis.oDataEntity?.lrHead?.VehicleNo?.Code,
      //         name: 'Vehicle No  it is required for Part Load.',
      //       },
      //     ]),
      ...(ispartL
        ? [
            {
              fieldKey: 'VehicleNo',
              textValue: oGbThis.oDataEntity?.lrHead?.VehicleNo?.Text,
              codeValue: oGbThis.oDataEntity?.lrHead?.VehicleNo?.Code,
              name: oGbThis.getUiFieldLabel('VehicleNo', 'Vehicle No') + ' is required for Part Load.',
            },
          ]
        : []),
      {
        fieldKey: 'VehicleType',
        textValue: oGbThis.oDataEntity?.lrHead?.VehicleType?.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.VehicleType?.Code,
        name: oGbThis.getUiFieldLabel('VehicleType', 'Vehicle Type'),
      },
      // {
      //   textValue: oGbThis.oDataEntity?.lrHead?.CCType?.Text,
      //   codeValue: oGbThis.oDataEntity?.lrHead?.CCType?.Code,
      //   name: 'CC Type',
      // },
      {
        fieldKey: 'CCType',
        textValue: oGbThis.oDataEntity.lrHead?.CCType?.Text,
        codeValue: oGbThis.oDataEntity.lrHead?.CCType?.Code,
        name: oGbThis.getUiFieldLabel('CCType', 'CC Type'),
      },

      {
        fieldKey: 'TransportMode',
        textValue: oGbThis.oDataEntity?.lrHead?.TransportMode?.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.TransportMode?.Code,
        name: oGbThis.getUiFieldLabel('TransportMode', 'Transport Mode'),
      },

      //{ textValue: oGbThis.oDataEntity?.lrHead?.BillingStationBranch.Text, codeValue: oGbThis.oDataEntity?.lrHead?.BillingStationBranch.Code, name: 'Billing Station' },
      //{ textValue: oGbThis.oDataEntity?.lrHead?.pod_station.Text, codeValue: oGbThis.oDataEntity?.lrHead?.pod_station.Code, name: 'POD Station' },
      // {
      //   textValue: oGbThis.oDataEntity?.lrHead?.ServiceTaxPayableBy?.Text,
      //   codeValue: oGbThis.oDataEntity?.lrHead?.ServiceTaxPayableBy?.Code,
      //   name: 'Service Tax Payable By',
      // },

      // {
      //   textValue: oGbThis.oDataEntity?.lrHead?.TarrifType?.Text,
      //   codeValue: oGbThis.oDataEntity?.lrHead?.TarrifType?.Code,
      //   name: 'Tariff Type',
      // },
      {
        fieldKey: 'PaymentType',
        textValue: oGbThis.oDataEntity?.lrHead?.PaymentType?.Text,
        codeValue: oGbThis.oDataEntity?.lrHead?.PaymentType?.Code,
        name: oGbThis.getUiFieldLabel('PaymentType', 'Billing Type'),
      },
      // {
      //   textValue: oGbThis.oDataEntity?.lrHead?.DriverName,
      //   name: 'Driver Name',
      // },
      // {
      //   textValue: oGbThis.oDataEntity?.lrHead?.DriverCellNo,
      //   name: 'Driver Cell No',
      // },
    ];
    // for (const field of requiredFields) {
    //   const { textValue, codeValue, name } = field;
    //   if (
    //     textValue === null ||
    //     textValue.trim() === '' ||
    //     textValue.trim() === 'Please select'
    //   ) {
    //     return name;
    //   }
    //   if (
    //     codeValue !== null &&
    //     (codeValue === -1 || codeValue === 0 || codeValue === '-1')
    //   ) {
    //     return name;
    //   }
    // }

    for (const field of requiredFields) {
      const { fieldKey, textValue, codeValue, name } = field;
      if (!oGbThis.isUiFieldActive(fieldKey) || !oGbThis.isUiFieldRequired(fieldKey, true)) {
        continue;
      }

      // Check for empty or invalid text fields
      if (
        textValue === null ||
        textValue === undefined ||
        (typeof textValue === 'string' && textValue.trim() === '') ||
        (typeof textValue === 'string' && textValue.trim() === 'Please select')
      ) {
        return name; // Return the first invalid text field name
      }

      // Check for invalid code fields (e.g., -1 or 0)
      if (
        codeValue !== null &&
        (codeValue === -1 || codeValue === 0 || codeValue === '-1')
      ) {
        return name; // Return the first invalid code field name
      }
    }

    if (
      oGbThis.isUiFieldActive('lrid') &&
      oGbThis.isUiFieldRequired('lrid', true) &&
      oGbThis.oDataEntity?.lrHead?.IsManualCN &&
      (!oGbThis.oDataEntity?.lrHead?.LrId ||
        oGbThis.oDataEntity?.lrHead?.LrId.trim() === '')
    ) {
      return oGbThis.getUiFieldLabel('lrid', 'CN No');
    }
    if (
      oGbThis.isUiFieldActive('Remarks') &&
      oGbThis.oDataEntity?.lrHead?.Remarks &&
      oGbThis.oDataEntity.lrHead.Remarks.length > 500
    ) {
      return oGbThis.getUiFieldLabel('Remarks', 'Special Remarks');
    }

    // const dateFields = [
    //   {
    //     value: oGbThis.oDataEntity?.lrHead?.ExpectedCollectionDate,
    //     name: 'Expected Collection Date',
    //   },
    //   {
    //     value: oGbThis.oDataEntity?.lrHead?.ReportingDate,
    //     name: 'Expected Delivery Date',
    //   },
    // ];

    // const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(
    //   oGbThis.oDataEntity.lrHead.ExpectedCollectionDate
    // );
    // if (sGbEntityRowId === '-1') {
    //   if (selectedDateTime < oGbThis.Currentdatetime) {
    //     ManageMsgPanel.showScreenMessage(
    //       MsgType.Error,
    //       'Expected Collection Date must be (<=) to the current date and time.',
    //       'head'
    //     );
    //     oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
    //     const inputElement = document.getElementById(
    //       'ExpectedCollectionDate'
    //     ) as HTMLInputElement;
    //     if (inputElement) {
    //       inputElement.value = '';
    //     }
    //   } else {
    //     ManageMsgPanel.showScreenMessage(
    //       MsgType.Info,
    //       'Expected Collection Date is valid',
    //       'head'
    //     );
    //   }
    // }

    //Validate lrDetails for at least one valid record
    const hasValidRecord =
      Array.isArray(oGbThis.oDataEntity.lrDetails) &&
      oGbThis.oDataEntity.lrDetails.some(
        (record) => record.DataState.DBAction !== 3,
      );

    if (!hasValidRecord) {
      return 'At least one valid record is required in the details list.'; // Return the issue with lrDetails
    }

    // If all validations pass, return null
    return null;
  }
  ValidationsForDetails(): string | null {
    const requiredFields = [
      //{ value: oGbThis.oLRDetailEmptyRecord?.ItemDescription, name: 'Part Description' },
      //{ value: oGbThis.oLRDetailEmptyRecord?.Pieces, name: 'Part Qty', isNumeric: true, minValue: 1 },
      {
        fieldKey: 'PackingType',
        value: oGbThis.oLRDetailEmptyRecord?.PackingType?.Code,
        name: oGbThis.getUiFieldLabel('PackingType', 'Packaging Type'),
        isNumeric: true,
        minValue: 1,
      },
      // { value: oGbThis.oLRDetailEmptyRecord?.ItemQty, name: 'Package Qty', isNumeric: true, minValue: 1 },
      // { value: oGbThis.oLRDetailEmptyRecord?.ItemActualWeight, name: 'Weight', isNumeric: true, minValue: 1 },
      // { value: oGbThis.oLRDetailEmptyRecord?.ItemChargedWeight, name: 'Charged Weight', isNumeric: true, minValue: 1 },
      // { value: oGbThis.oLRDetailEmptyRecord?.InvoiceNo, name: 'InvoiceNo', isNumeric: true, minValue: 1 },
      // { value: oGbThis.oLRDetailEmptyRecord?.InvoiceAmount, name: 'Invoice Amount', isNumeric: true, minValue: 1 },
    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { fieldKey, value, name, isNumeric, minValue } = field;
      if (!oGbThis.isUiFieldActive(fieldKey) || !oGbThis.isUiFieldRequired(fieldKey, true)) {
        continue;
      }

      if (
        value === null ||
        value === undefined ||
        (typeof value === 'string' && value.trim() === '')
      ) {
        consolidatedMessage += `${name}, `;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0))) {
        consolidatedMessage += `${name}, `;
      }
    }
    // Additional condition: ItemChargedWeight should be greater than ItemActualWeight
    const itemActualWeight = oGbThis.oLRDetailEmptyRecord?.ItemActualWeight;
    const itemChargedWeight = oGbThis.oLRDetailEmptyRecord?.ItemChargedWeight;

    if (itemActualWeight !== undefined && itemChargedWeight !== undefined) {
      if (itemChargedWeight < itemActualWeight) {
        consolidatedMessage +=
          'Charged Weight should be greater than or equal to Actual Weight, ';
      }
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage
        .trim()
        .replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = oEvent.target.id ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(
      oGbThis.oDataEntity.lrHead,
    );
  }

  onChangeCharges(olrCharge: any) {
    console.log('charges', olrCharge);
    if (olrCharge.RowId > 0) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(olrCharge);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(olrCharge);
    }
  }
  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'MOVEMENT_TYPE':
        const MOVEMENT_TYPE = oGbThis.oAppDataLists.MOVEMENT_TYPE.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.lrHead?.MovementType.Code,
        );
        if (MOVEMENT_TYPE) {
          oGbThis.oDataEntity.lrHead.MovementType.Text = MOVEMENT_TYPE.Text;
          if (oGbThis.oDataEntity.lrHead.MovementType.Text === 'Inbound') {
            if (oGbThis.oDataEntity?.lrHead?.BillingParty?.Code != -1) {
              if (oGbThis.oDataEntity?.lrHead?.Consignee?.Code > 0) {
                oGbThis.oDataEntity.lrHead.Consignor.Code =
                  oGbThis.oDataEntity?.lrHead?.Consignee?.Code;
                oGbThis.oDataEntity.lrHead.Consignor.Text =
                  oGbThis.oDataEntity?.lrHead?.Consignee?.Text;
                oGbThis.oDataEntity.lrHead.CollectionAddress.Code =
                  oGbThis.oDataEntity?.lrHead?.DeliveryAddress?.Code;
                oGbThis.oDataEntity.lrHead.CollectionAddress.Text =
                  oGbThis.oDataEntity?.lrHead?.DeliveryAddress?.Text;
                oGbThis.oDataEntity.lrHead.FromBranch =
                  oGbThis.oDataEntity?.lrHead?.ToBranch;
              }
              if (oGbThis.oDataEntity?.lrHead?.Consignee?.Code < 0) {
                oGbThis.oDataEntity.lrHead.Consignor = {
                  ...EMPTY_OBJECTREF_DATA,
                };
                oGbThis.oDataEntity.lrHead.FromBranch = {
                  ...EMPTY_OBJECTREF_DATA,
                };
                oGbThis.oDataEntity.lrHead.CollectionAddress = {
                  ...EMPTY_OBJECTREF_DATA,
                };
              }

              oGbThis.oDataEntity.lrHead.Consignee.Code =
                oGbThis.oDataEntity?.lrHead?.BillingParty?.Code;
              oGbThis.oDataEntity.lrHead.Consignee.Text =
                oGbThis.oDataEntity?.lrHead?.BillingParty?.Text;
              oGbThis.oDataEntity.lrHead.DeliveryAddress.Code =
                oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Code;
              oGbThis.oDataEntity.lrHead.DeliveryAddress.Text =
                oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Text;
              oGbThis.oDataEntity.lrHead.ToBranch =
                oGbThis.oDataEntity?.lrHead?.BillingBranch;
            }
          } else if (
            oGbThis.oDataEntity.lrHead.MovementType.Text === 'Outbound'
          ) {
            if (oGbThis.oDataEntity?.lrHead?.BillingParty?.Code != -1) {
              if (oGbThis.oDataEntity?.lrHead?.Consignor?.Code > 0) {
                oGbThis.oDataEntity.lrHead.Consignee.Code =
                  oGbThis.oDataEntity?.lrHead?.Consignor?.Code;
                oGbThis.oDataEntity.lrHead.Consignee.Text =
                  oGbThis.oDataEntity?.lrHead?.Consignor?.Text;
                oGbThis.oDataEntity.lrHead.DeliveryAddress.Code =
                  oGbThis.oDataEntity?.lrHead?.CollectionAddress?.Code;
                oGbThis.oDataEntity.lrHead.DeliveryAddress.Text =
                  oGbThis.oDataEntity?.lrHead?.CollectionAddress?.Text;
                oGbThis.oDataEntity.lrHead.ToBranch =
                  oGbThis.oDataEntity?.lrHead?.FromBranch;
              }
              if (oGbThis.oDataEntity?.lrHead?.Consignor?.Code < 0) {
                oGbThis.oDataEntity.lrHead.Consignee = {
                  ...EMPTY_OBJECTREF_DATA,
                };
                oGbThis.oDataEntity.lrHead.ToBranch = {
                  ...EMPTY_OBJECTREF_DATA,
                };
                oGbThis.oDataEntity.lrHead.DeliveryAddress = {
                  ...EMPTY_OBJECTREF_DATA,
                };
              }
              oGbThis.oDataEntity.lrHead.Consignor.Code =
                oGbThis.oDataEntity?.lrHead?.BillingParty?.Code;
              oGbThis.oDataEntity.lrHead.Consignor.Text =
                oGbThis.oDataEntity?.lrHead?.BillingParty?.Text;
              oGbThis.oDataEntity.lrHead.CollectionAddress.Code =
                oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Code;
              oGbThis.oDataEntity.lrHead.CollectionAddress.Text =
                oGbThis.oDataEntity?.lrHead?.CustomerAddress?.Text;
              oGbThis.oDataEntity.lrHead.FromBranch =
                oGbThis.oDataEntity?.lrHead?.BillingBranch;
            }
          } else if (
            oGbThis.oDataEntity.lrHead.MovementType.Text ===
            'Supplier to Supplier'
          ) {
            oGbThis.oDataEntity.lrHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.CollectionAddress = {
              ...EMPTY_OBJECTREF_DATA,
            };
            oGbThis.oDataEntity.lrHead.DeliveryAddress = {
              ...EMPTY_OBJECTREF_DATA,
            };
            oGbThis.oDataEntity.lrHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
            oGbThis.oDataEntity.lrHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
          }
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.oDataEntity.lrHead,
            'Consignee,Consignor,ToBranch,FromBranch',
            'Consignee,Consignor,ToBranch,FromBranch',
          );
        }
        break;
      case 'PACKAGING_TYPES':
        const PACKAGING_TYPES = oGbThis.oAppDataLists.PACKAGING_TYPES.find(
          (option) =>
            option.Code === oGbThis.oLRDetailEmptyRecord.PackingType.Code,
        );
        if (PACKAGING_TYPES) {
          oGbThis.oLRDetailEmptyRecord.PackingType.Text = PACKAGING_TYPES.Text;
        }
        console.log(
          'package type',
          oGbThis.oLRDetailEmptyRecord.PackingType.Code,
          oGbThis.oLRDetailEmptyRecord.PackingType.Text,
        );
        break;
      case 'LR_TYPES':
        const LR_TYPES = oGbThis.oAppDataLists.LR_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.lrHead?.LrType.Code,
        );
        if (LR_TYPES) {
          oGbThis.oDataEntity.lrHead.LrType.Text = LR_TYPES.Text;
        }
        console.log(
          'service type',
          oGbThis.oDataEntity.lrHead?.LrType.Code,
          oGbThis.oDataEntity.lrHead.LrType.Text,
        );
        break;
      // case 'TARRIF_TYPE':
      //   const TARRIF_TYPE = oGbThis.oAppDataLists.TARRIF_TYPE.find(
      //     (option) =>
      //       option.Code === oGbThis.oDataEntity.lrHead?.TarrifType.Code
      //   );
      //   if (TARRIF_TYPE) {
      //     oGbThis.oDataEntity.lrHead.TarrifType.Text = TARRIF_TYPE.Text;
      //   }
      //   console.log(
      //     'tarrif type',
      //     oGbThis.oDataEntity.lrHead?.TarrifType.Code,
      //     oGbThis.oDataEntity.lrHead.TarrifType.Text
      //   );
      //   break;
      case 'TRANSPORT_MODE':
        const TRANSPORT_MODE = oGbThis.oAppDataLists.TRANSPORT_MODE.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.lrHead?.TransportMode.Code,
        );
        if (TRANSPORT_MODE) {
          oGbThis.oDataEntity.lrHead.TransportMode.Text = TRANSPORT_MODE.Text;
        }
        console.log(
          'transporter mode ',
          oGbThis.oDataEntity.lrHead?.TransportMode.Code,
          oGbThis.oDataEntity.lrHead.TransportMode.Text,
        );
        break;
      case 'LR_PAYMENT_TYPES':
        const LR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.lrHead?.PaymentType.Code,
        );
        if (LR_PAYMENT_TYPES) {
          oGbThis.oDataEntity.lrHead.PaymentType.Text = LR_PAYMENT_TYPES.Text;
        }
        console.log(
          'billing type ',
          oGbThis.oDataEntity.lrHead?.PaymentType.Code,
          oGbThis.oDataEntity.lrHead.PaymentType.Text,
        );
        break;
      case 'GC_PAYABLE_BY':
        const GC_PAYABLE_BY = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.lrHead?.PayableBy.Code,
        );
        if (GC_PAYABLE_BY) {
          oGbThis.oDataEntity.lrHead.PayableBy.Text = GC_PAYABLE_BY.Text;
        }
        oGbThis.handlePayableByChange();
        console.log(
          'payable type ',
          oGbThis.oDataEntity.lrHead?.PayableBy.Code,
          oGbThis.oDataEntity.lrHead.PayableBy.Text,
        );
        break;
      case 'CCType':
        const CCType = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
          (option) => option.Code === oGbThis.oDataEntity.lrHead?.CCType.Code,
        );
        if (CCType) {
          oGbThis.oDataEntity.lrHead.CCType.Text = CCType.Text;
        }
        //oGbThis.handlePayableByChange();
        console.log(
          'CC type ',
          oGbThis.oDataEntity.lrHead?.CCType.Code,
          oGbThis.oDataEntity.lrHead.CCType.Text,
        );
        break;

      case 'DELIVERY_TYPE':
        // The <select> binds only DeliveryType.Code; this sets the matching Text
        // so validateForm (which requires DeliveryType.Text) passes. Without this
        // case Delivery Type never got a Text and every save was blocked with
        // "Please select Delivery Type". String() compare: native selects yield a
        // string Code while the option Code may be a number.
        const DELIVERY_TYPE = oGbThis.oAppDataLists.DELIVERY_TYPE.find(
          (option) =>
            String(option.Code) ===
            String(oGbThis.oDataEntity.lrHead?.DeliveryType.Code),
        );
        if (DELIVERY_TYPE) {
          oGbThis.oDataEntity.lrHead.DeliveryType.Text = DELIVERY_TYPE.Text;
        }
        break;
      case 'COLLECTION_TYPE':
        const COLLECTION_TYPE = oGbThis.oAppDataLists.COLLECTION_TYPE.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.lrHead?.CollectionType.Code,
        );
        if (COLLECTION_TYPE) {
          oGbThis.oDataEntity.lrHead.CollectionType.Text = COLLECTION_TYPE.Text;
        }
        console.log(
          'collection type ',
          oGbThis.oDataEntity.lrHead?.CollectionType.Code,
          oGbThis.oDataEntity.lrHead.CollectionType.Text,
        );
        break;
      // case 'TAX_PAYING_PARTY':
      //   const TAX_PAYING_PARTY = oGbThis.oAppDataLists.TAX_PAYING_PARTY.find(
      //     (option) =>
      //       option.Code === oGbThis.oDataEntity.lrHead?.ServiceTaxPayableBy.Code
      //   );
      //   if (TAX_PAYING_PARTY) {
      //     oGbThis.oDataEntity.lrHead.ServiceTaxPayableBy.Text =
      //       TAX_PAYING_PARTY.Text;
      //   }
      //   console.log(
      //     'servicetaxpayableby type ',
      //     oGbThis.oDataEntity.lrHead?.ServiceTaxPayableBy.Code,
      //     oGbThis.oDataEntity.lrHead.ServiceTaxPayableBy.Text
      //   );
      //   break;
      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option) =>
            option.Code === oGbThis.oLRDetailEmptyRecord.GeneralUnits.Code,
        );
        if (GEN_UNITS) {
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text = GEN_UNITS.Text;
        }
        console.log(
          'GenUnits type ',
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Code,
          oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text,
        );
        const CnText = oGbThis.oLRDetailEmptyRecord.GeneralUnits.Text;
        if (CnText === 'Volume CFT') {
          oGbThis.showVolumeCFTDetails = true;
        } else {
          oGbThis.showVolumeCFTDetails = false;
        }
        break;
      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES =
          oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            (option) =>
              option.Code === oGbThis.oDataEntity.lrHead.ModeOfPayment.Code,
          );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.lrHead.ModeOfPayment.Text =
            BILL_RECEIPT_TYPES.Text;
        }
        console.log(
          'paymentMode',
          oGbThis.oDataEntity.lrHead.ModeOfPayment.Code,
          oGbThis.oDataEntity.lrHead.ModeOfPayment.Text,
        );
        const modeText = oGbThis.oDataEntity.lrHead.ModeOfPayment.Text;
        if (modeText === 'NEFT' || modeText === 'Cheque') {
          oGbThis.showBankDetails = true;
        } else {
          oGbThis.showBankDetails = false;
        }
        break;
      default:
    }
  }
  calculateVolumetricWeight() {
    const L = Number(oGbThis.oLRDetailEmptyRecord.ItemLength) || 0;
    const H = Number(oGbThis.oLRDetailEmptyRecord.ItemHeight) || 0;
    const W = Number(oGbThis.oLRDetailEmptyRecord.ItemWidth) || 0;
    if (L <= 0 || H <= 0 || W <= 0) {
      return;
    }
    const divisor = Number(oGbThis.oAppVariables?.LR_CFT_DEFAULT_VALUE) || 15;
    const volumetricWeight = (L * W * H) / divisor;
    oGbThis.oLRDetailEmptyRecord.VolumetricWeight = volumetricWeight;
    //oGbThis.updateFreightCharge(volumetricWeight);
  }
  updateFreightCharge(volumetricWeight: number) {
    const charges = this.oDataEntity.lrCharges;
    if (!charges || charges.length === 0) return;

    const positiveAmounts = charges.filter(
      (c) => c.Amount != null && c.Amount > 0,
    );
    let freightRow = null;

    if (positiveAmounts.length > 0) {
      const maxAmount = Math.max(...positiveAmounts.map((c) => c.Amount));
      freightRow = charges.find((c) => c.Amount === maxAmount);
    }

    if (freightRow) {
      const existingAmount = freightRow.Amount ?? 0;
      freightRow.Amount = existingAmount + volumetricWeight;
    }
    oGbThis.calculateTotalAmount();
  }

  ondatechangeValidation(df: string) {
    switch (df) {
      case 'ExpectedCollectionDate':
        const inputElement = document.getElementById(
          'ExpectedCollectionDate',
        ) as HTMLInputElement;
        if (!inputElement || !inputElement.value) {
          oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
          return;
        }
        const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(
          oGbThis.oDataEntity.lrHead.ExpectedCollectionDate,
        );

        if (sGbEntityRowId === '-1') {
          if (selectedDateTime < oGbThis.Currentdatetime) {
            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              'Expected Collection Date must be (<=) to the current date and time.',
              'head',
            );
            oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
            if (inputElement) {
              inputElement.value = '';
            }
          } else {
            (inputElement as HTMLInputElement).blur();
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              'Expected Collection Date is valid',
              'head',
            );
          }
        }
        break;
      default:
        break;
    }
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate);
  }

  openlrPrint(id: string): void {
    const oSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
    const sLrNo: string = String(id || oGbThis.oDataEntity?.lrHead?.LrId || '').trim();
    if (!sLrNo) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please save the LR before printing.', 'head');
      return;
    }
    const sPrintUrl = oGbThis.oRouter.serializeUrl(oGbThis.oRouter.createUrlTree(['/App/DynamicPrint'], {
      queryParams: {
        componentId: 'LGT_LR_PRINT',
        branchRowId: oSessionData.LoginBranch.Code,
        parameters: JSON.stringify({ LRNo: sLrNo }),
        LegacySessionId: sGbLegacySessionId
      }
    }));
    window.open(sPrintUrl, '_blank');
  }

  openLoadingMemoPrint(id: string): void {
    if (!id || id === '') return;
    const dialogConfig = new MatDialogConfig();
    //dialogConfig.width = '80vw';
    // dialogConfig.autoFocus = false;
    //dialogConfig.panelClass = 'custom-dialog-container';
    dialogConfig.data = { ID: id };
    this.dialog.open(LoadingMemoComponent, dialogConfig);
  }

  onClickGoToCnList(oEvent: any) {
    let sRoutePath: string = 'consignmentlist';
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams: { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null,
    });
  }

  updateBillingTypeAndPaymentMode(consignorType: string, payableBy: string) {
    if (payableBy === 'Consignee') {
      const toPay = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
        (x) => x.Text === 'To Pay',
      );
      if (toPay) {
        oGbThis.oDataEntity.lrHead.PaymentType.Code = toPay.Code;
        oGbThis.oDataEntity.lrHead.PaymentType.Text = toPay.Text;
      }
      oGbThis.isPaymentModeDisabled = false;
      return;
    }

    if (payableBy === 'Consignor') {
      let billingText = '';

      if (consignorType === 'Corporate') {
        billingText = 'TBB';
      } else {
        billingText = 'Paid';
      }

      const billingType = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
        (x) => x.Text === billingText,
      );

      if (billingType) {
        oGbThis.oDataEntity.lrHead.PaymentType.Code = billingType.Code;
        oGbThis.oDataEntity.lrHead.PaymentType.Text = billingType.Text;
      }
    }
  }

  updateBillingPartyFromPayableBy(): void {
    const lrHead = oGbThis.oDataEntity?.lrHead;
    if (!lrHead) return;

    const payableText = lrHead.PayableBy?.Text || '';

    oGbThis.isBillingPartyDisabled = false;

    if (payableText === 'Consignor') {
      const consignor = lrHead.Consignor;

      if (consignor?.Code) {
        lrHead.BillingParty = lrHead.BillingParty || {};
        lrHead.BillingParty.Code = consignor.Code;
        lrHead.BillingParty.Text = consignor.Text || '';

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          lrHead,
          'BillingParty',
          'Bparty',
        );

        oGbThis.isBillingPartyDisabled = true;
      }
    }
  }

  syncPayableByDependentLogic(): void {
    const lrHead = oGbThis.oDataEntity?.lrHead;
    if (!lrHead) return;

    const payableBy = lrHead.PayableBy?.Text || '';
    const consignorType = oGbThis.selectedConsignorCustType || '';

    // 1️⃣ Payment + Mode logic
    oGbThis.updateBillingTypeAndPaymentMode(consignorType, payableBy);

    // 2️⃣ Billing Party auto set + disable
    oGbThis.updateBillingPartyFromPayableBy();
  }

  handlePayableByChange() {
    const selected = oGbThis.oAppDataLists.GC_PAYABLE_BY.find(
      (x) => x.Code === oGbThis.oDataEntity.lrHead.PayableBy.Code,
    );

    if (!selected) return;
    oGbThis.oDataEntity.lrHead.PayableBy.Text = selected.Text;
    oGbThis.syncPayableByDependentLogic();
  }

  handleConsignorSelection(consignorRecord) {
    oGbThis.oDataEntity.lrHead.Consignor.Code = consignorRecord.Code;
    oGbThis.oDataEntity.lrHead.Consignor.Text = consignorRecord.Text;
    const consignorType = consignorRecord.CustType || '';
    oGbThis.selectedConsignorCustType = consignorRecord.CustType || '';
    oGbThis.syncPayableByDependentLogic(consignorType);
  }

  handleConsigneeSelection(consigneeRecord) {
    oGbThis.oDataEntity.lrHead.Consignee.Code = consigneeRecord.Code;
    oGbThis.oDataEntity.lrHead.Consignee.Text = consigneeRecord.Text;

    const consigneeType = consigneeRecord.CustType || '';
    oGbThis.selectedConsigneeCustType = consigneeType;

    oGbThis.updateBillingAndDisableLogic();
  }

  updateBillingAndDisableLogic() {
    const payable = oGbThis.oDataEntity.lrHead.PayableBy?.Text || '';

    const consignorType = oGbThis.selectedConsignorCustType || '';
    const consigneeType = oGbThis.selectedConsigneeCustType || '';

    if (payable === 'Consignor') {
      if (consignorType === 'Corporate') {
        const tbb = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
          (x) => x.Text === 'TBB',
        );
        if (tbb) {
          oGbThis.oDataEntity.lrHead.PaymentType.Code = tbb.Code;
          oGbThis.oDataEntity.lrHead.PaymentType.Text = tbb.Text;
        }

        return;
      }
      oGbThis.isPaymentModeDisabled = false;

      const paid = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
        (x) => x.Text === 'Paid',
      );
      if (paid) {
        oGbThis.oDataEntity.lrHead.PaymentType.Code = paid.Code;
        oGbThis.oDataEntity.lrHead.PaymentType.Text = paid.Text;
      }

      return;
    }
    if (payable === 'Consignee') {
      if (consigneeType === 'Corporate') {
        // Billing Type = TBB
        const tbb = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
          (x) => x.Text === 'TBB',
        );
        if (tbb) {
          oGbThis.oDataEntity.lrHead.PaymentType.Code = tbb.Code;
          oGbThis.oDataEntity.lrHead.PaymentType.Text = tbb.Text;
        }

        return;
      }

      // Non-corporate consignee
      const paid = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
        (x) => x.Text === 'Paid',
      );
      if (paid) {
        oGbThis.oDataEntity.lrHead.PaymentType.Code = paid.Code;
        oGbThis.oDataEntity.lrHead.PaymentType.Text = paid.Text;
      }

      return;
    }
  }

  oGbCnEnableDisableMatrix = {
    Bparty: new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      `
      oGbThis.oDataEntity.lrHead.PayableBy?.Text === 'Consignor'
      `,
    ),

    // PaymentMode: new EnableDisableEntry(
    //   ControlType.TelrikJqCombo,
    //   `
    //   (
    //     oGbThis.oDataEntity.lrHead.PayableBy?.Text === 'Consignor' &&
    //     oGbThis.selectedConsignorCustType === 'Corporate'
    //   ) ||
    //   (
    //     oGbThis.oDataEntity.lrHead.PayableBy?.Text === 'Consignee' &&
    //     oGbThis.selectedConsigneeCustType === 'Corporate'
    //   )
    //   `
    // ),
  };
  isAppVarTrue(key: string): boolean {
    return oGbThis.oAppVariables?.[key] === '1';
  }
  formColumnClass(key: string): string {
    var res = this.isAppVarTrue(key);
    return res ? 'col-lg-9' : 'col-lg-12';
  }
}
function appVarToBool(value: any): boolean {
  return value === '1';
}
ManageMsgPanel = {
  showScreenMessage: function (
    sMsgType: string,
    sMsg: string,
    page: string,
  ): void {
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
  },
};
