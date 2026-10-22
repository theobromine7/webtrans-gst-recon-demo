import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { MatDialog } from '@angular/material/dialog';
import { ChangeDetectorRef } from '@angular/core';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_SALESCONTRACT';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';

let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let oGbSalesContractEnableDisableMatrix: any = {};

@Component({
  selector: 'app-salescontractentry',
  templateUrl: './salescontractentry.component.html',
  styleUrls: ['./salescontractentry.component.css']
})
export class SalescontractentryComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private dialog: MatDialog,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private cdr: ChangeDetectorRef,

  ) { }
  @ViewChildren('Customer,Consignor,Consignee,ChargeHead,FromLocation,ToLocation,Item,ChargeHeads,VehicleType', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  // @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChild('chargesGrid') chargesGrid!: AgGridAngular;
  @ViewChild('detailGrid') detailGrid!: AgGridAngular;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;

  transformedDetails: any[] = []
  selectedFiles: File[] = [];
  sUxMsgbulk: string = '';
  isEditMode: boolean = false;
  selectedUnitLabel: string = 'Unit';
  sActiveDataTab: string = 'Details';
  aSkipChargesInDisplay: string[] = [];
  totalAmount: number = 0;
  ISVarSelfContract: boolean = false;
  _uiFlag: boolean = false;
  oDataEntity: any = {};
  oSalesContractDetailEmptyRecord: any = {};
  sSalesContractDetailEmptyRecord: string = '';
  oContractChargesEmptyRecord: any = {};
  sContractChargesEmptyRecord: string = '';
  salescontractCharges: any = {};
  AttachmentDetailEmptyRecord: any;
  sAttachmentDetailEmpty: string;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  nComboSetupStage: number = 0;
  oAppVariables: any = {};
  oAppDataLists: any = {};
  nAdditionalchargeDetailActiveRecord: number = 0;
  uploadedResultData: any[] = [];
  Jsondata: any[] = [];
  lPageDataLoaded: Promise<boolean>;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgMode_charges: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsgCharges: string = '';
  //agGrid
  columnDefs: ColDef[] = [];
  //rowData: any[] = [];
  chargesRowData: any[] = [];
  detailRowData: any[] = [];
  selectedChargeHead: string[] = []; // stores selected Codes
  customerList: ObjectReference[] = [];
  chargesColumnDefs: ColDef[] = [];
  detailColumnDefs: ColDef[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 100,
  };
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];

      // ✅ If EntityRowId exists and > 0 → Edit Mode
      oGbThis.isEditMode = sGbEntityRowId && +sGbEntityRowId > 0;
      oGbThis.getEntryPageData();
      // oGbThis.getSalesContractListData();

    });
  }

  getEntryPageData(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsgDetail: string = '';
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "CONTRACT_TYPES,CONTRACT_STATUS,OBJECT_STATUS,TRANSPORT_MODE,CONTRACT_GEOGRAPHY,CONTRACT_CHARGE_APPLY,GEN_UNITS,LR_TYPES,PACKAGING_TYPES",
        "EntityRowId": sGbEntityRowId
      };
    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log("Drop Down Values:-", oGbThis.oAppDataLists);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      // Convert datetime to date only
      if (oGbThis.oDataEntity?.salescontracthead?.StartDate) {
        oGbThis.oDataEntity.salescontracthead.StartDate =
          oGbThis.oDataEntity.salescontracthead.StartDate.split('T')[0];
      }

      if (oGbThis.oDataEntity?.salescontracthead?.EndDate) {
        oGbThis.oDataEntity.salescontracthead.EndDate =
          oGbThis.oDataEntity.salescontracthead.EndDate.split('T')[0];
      }
      console.log("Data Entity:-", oGbThis.oDataEntity);
      console.log("📌 Calling getSalesContractListData AFTER DataEntity is loaded");
      oGbThis.getSalesContractListData();
      oGbThis.getSalesContractChargesListData();
      oGbThis.oSalesContractDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sSalesContractDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];


      // set checkbox default false on page load
      oGbThis.oSalesContractDetailEmptyRecord.IsClubCharges = false;
      oGbThis.oContractChargesEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ContractChargesEmptyRecord"]);
      oGbThis.sContractChargesEmptyRecord = oApiResponse.DataOutPackets["ContractChargesEmptyRecord"];

      oGbThis.sAttachmentDetailEmpty = oApiResponse.DataOutPackets["AttachmentDetailEmptyRecord"];
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      console.log(" oGbThis.AttachmentDetailEmptyRecord", oGbThis.AttachmentDetailEmptyRecord);

      if (sGbEntityRowId == '-1') {
        //oGbThis.oDataEntity.purchaseOrderHead.Attachmentid = UtilityService.getRandomRowId();
        oGbThis.oDataEntity.salescontracthead.Attachmentid = UtilityService.getRandomRowId();
        console.log(" oGbThis.oDataEntity.salescontracthead.Attachmentid", oGbThis.oDataEntity.salescontracthead.Attachmentid)
      }
      if ((!oGbThis.oDataEntity.salescontractAttachment ||
        oGbThis.oDataEntity.salescontractAttachment.length === 0) && sGbEntityRowId != '-1') {
        oGbThis.oDataEntity.salescontracthead.Attachmentid = oGbThis.oDataEntity.salescontracthead.ContractId;
        console.log(" oGbThis.oDataEntity.salescontracthead.Attachmentid", oGbThis.oDataEntity.salescontracthead.Attachmentid)
      }

      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSalesContractDetailEmptyRecord)) {
        sLoadMsgDetail = "Please enter data to create new Sales Contract Detail entry";
      } else if (oGbThis.oDataEntity.salescontractDetail.IsDisableModify) {
        sLoadMsgDetail = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
      }

      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsgDetail, 'detail');
      // ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsgCharges, 'charges');


      if (sGbEntityRowId === '-1') {
        const defaultOptionnormal = oGbThis.oAppDataLists.OBJECT_STATUS
          .find(option => option.Text === 'Active');
        if (defaultOptionnormal) {
          oGbThis.oDataEntity.salescontracthead.Status.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.salescontracthead.Status.Text = defaultOptionnormal.Text;
        }
      }

      if (sGbEntityRowId === '-1') {
        const defaultOptionnormal = oGbThis.oAppDataLists.CONTRACT_STATUS
          .find(option => option.Text === 'New');
        if (defaultOptionnormal) {
          oGbThis.oDataEntity.salescontracthead.ContractStatus.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.salescontracthead.ContractStatus.Text = defaultOptionnormal.Text;
        }
      }


      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.salescontracthead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.salescontracthead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.salescontracthead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.salescontracthead.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
      } else {
        oGbThis.oDataEntity.salescontracthead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      }
      oGbThis.lPageDataLoadCompleted = true;
    });
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.salescontracthead)) {
      sLoadMsg = "Please enter data to create new Sales Contract entry";
    } else if (oGbThis.oDataEntity.salescontracthead.IsDisableModify) {
      sLoadMsg = "Selected Sales Contract entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Sales Contract entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false, lCallGstApi: boolean = false, sComboTargetId: string = 'Dummy';

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;

      case 'SelectChargeHeadSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.ChargeHead.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.ChargeHead.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectChargeHead_SalesCharges':
        oGbThis.oContractChargesEmptyRecord.ChargeHeads.Code = aSelectedRecords[0].Code;
        oGbThis.oContractChargesEmptyRecord.ChargeHeads.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectFromLocationSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.FromLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.FromLocation.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectToLocationSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.ToLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.ToLocation.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectConsignorSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.Consignor.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectCommonConsignee':
        oGbThis.oSalesContractDetailEmptyRecord.Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.Consignee.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectCustomerSales':
        oGbThis.oDataEntity.salescontracthead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.salescontracthead.Customer.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'Select_ItemForSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.Item.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.Item.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectVehicleTypeForLhs':
        oGbThis.oSalesContractDetailEmptyRecord.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oSalesContractDetailEmptyRecord.VehicleType.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      default:
    }
  }




  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectCustomerSales':
        oGbThis.oDataEntity.salescontracthead.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'SelectFromLocationSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.FromLocation = oEmptyFk;
        sFieldName = 'FromLocation';
        break;
      case 'SelectToLocationSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.ToLocation = oEmptyFk;
        sFieldName = 'ToLocation';
        break;
      case 'SelectChargeHeadSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.ChargeHead = oEmptyFk;
        sFieldName = 'ChargeHead';
        break;
      case 'SelectChargeHead_SalesCharges':
        oGbThis.oContractChargesEmptyRecord.ChargeHeads = oEmptyFk;
        sFieldName = 'ChargeHeads';
        break;
      case 'SelectConsignorSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.Consignor = oEmptyFk;
        sFieldName = 'Consignor';
        break;
      case 'SelectCommonConsignee':
        oGbThis.oSalesContractDetailEmptyRecord.Consignee = oEmptyFk;
        sFieldName = 'Consignee';
        break;
      case 'Select_ItemForSalesContract':
        oGbThis.oSalesContractDetailEmptyRecord.Item = oEmptyFk;
        sFieldName = 'Item';
        break;
      case 'SelectVehicleTypeForLhs':
        oGbThis.oSalesContractDetailEmptyRecord.VehicleType = oEmptyFk;
        sFieldName = 'VehicleType';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    if (!oSearchDataSpec.CustomSearchParms) {
      oSearchDataSpec.CustomSearchParms = {};
    }
    switch (oSearchDataSpec.ConfigId) {

      case 'SelectCustomerSales':
        //oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        console.log('ContractType:', oGbThis.oDataEntity.salescontracthead.ContractType?.Code);
        oSearchDataSpec.CustomSearchParms['sContractTypeText'] = oGbThis.oDataEntity.salescontracthead.ContractType?.Text ?? null;
        break;

      case 'SelectConsignorSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectCommonConsignee':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;

      // case 'SelectChargeHeadSalesContract':
      //   oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
      //   break;

      // case 'SelectChargeHead_SalesCharges':
      //   oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
      //   break;


      // case 'SelectChargeHeadSalesContract':
      //   oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.oSalesContractDetailEmptyRecord.ChargeHead.Code;
      //   break;


      // case 'SelectChargeHead_SalesCharges':
      //   oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.oContractChargesEmptyRecord.ChargeHeads.Code;
      //   break;


      // case 'SelectChargeHeadSalesContract': {
      //   const detailCodes = (oGbThis.oDataEntity.salescontractDetail || []).map(d => d?.ChargeHead?.Code).filter(Boolean);
      //   const chargeCodes = (oGbThis.oDataEntity.salescontractCharges || []).map(d => d?.ChargeHeads?.Code).filter(Boolean);
      //   const excludeCodes = [...detailCodes, ...chargeCodes].join(',');
      //   oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';
      //   console.log("ExcludeCode", excludeCodes);
      //   break;
      // }

      // case 'SelectChargeHead_SalesCharges': {
      //   const detailCodes = (oGbThis.oDataEntity.salescontractDetail || []).map(d => d?.ChargeHead?.Code).filter(Boolean);
      //   const chargeCodes = (oGbThis.oDataEntity.salescontractCharges || []).map(d => d?.ChargeHeads?.Code).filter(Boolean);
      //   const excludeCodes = [...detailCodes, ...chargeCodes].join(',');
      //   oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';
      //   console.log("ExcludeCode", excludeCodes);
      //   break;
      // }

      case 'SelectChargeHeadSalesContract': {
        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = '-1';
        break;
      }
      case 'SelectChargeHead_SalesCharges': {

        const detailCodes = (oGbThis.oDataEntity.salescontractDetail || [])
          .map(d => d?.ChargeHead?.Code)
          .filter(Boolean);

        const excludeCodes = detailCodes.join(',');

        oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';

        console.log("ExcludeCode", excludeCodes);

        break;
      }
      case 'Select_ItemForSalesContract':
        //oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;

      case 'SelectVehicleTypeForLhs':
        //oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectFromLocationSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sGeoScope'] = oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Text || '';
        break;
      case 'SelectToLocationSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sGeoScope'] = oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Text || '';
        break;
      default:
    }
    return oSearchDataSpec;
  }







  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.salescontracthead);
    //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.LrDetails);
  }





  getSalesContractListData(): void {
    console.log("📌 getSalesContractListData() CALLED");
    if (!oGbThis.oDataEntity?.salescontractDetail) {
      console.error("❌ salescontractDetail missing");
      return;
    }
    const result = oGbThis.oDataEntity.salescontractDetail || [];
    oGbThis.detailRowData = result;
    console.log("result =", result);
    if (!result.length) return;
    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];
    const unitLabel = oGbThis.selectedUnitLabel || "Unit";
    // 👉 Custom Header Names
    const columnOrderMap: any = {
      GeoScope: "Geo Scope",
      FromLocation: "From Location",
      ToLocation: "To Location",
      TransportMode: "Transport Mode",
      ChargeHead: "Charge Head",
      FromKm: "From Km",
      ToKm: "To Km",
      ChargeUnit: "Unit",
      // UnitStart: "Unit Start Value",
      // UnitEnd: "Unit End Value",
      UnitStart: `${unitLabel} Value Start`,
      UnitEnd: `${unitLabel} Value End`,
      MinimumWeight: "Minimum Weight",
      ChargeType: "Charge Type",
      RateAmount: "Amount",
      MinAmt: "Minimum Amount",
      Item: "Item",
      LrType: "Lr Type",
      PkgType: "Pkg Type",
      VehicleType: "Vehicle Type",
      Consignor: "Consignor",
      Consignee: "Consignee",
      IsClubCharges: "IsClubCharges"
    };

    // 👉 Column sequence
    const preferredSequence = [
      "GeoScope",
      "FromLocation",
      "ToLocation",
      "TransportMode",
      "ChargeHead",
      "FromKm",
      "ToKm",
      "ChargeUnit",
      "UnitStart",
      "UnitEnd",
      "MinimumWeight",
      "ChargeType",
      "RateAmount",
      "MinAmt",
      "Item",
      "LrType",
      "PkgType",
      "VehicleType",
      "Consignor",
      "Consignee",
      "IsClubCharges",
    ];

    // 👉 Visibility mapping (SAME AS YOUR FORM)
    const visibilityMap: any = {
      Item: oGbThis.oDataEntity.salescontracthead.IsItem,
      LrType: oGbThis.oDataEntity.salescontracthead.IsLrType,
      PkgType: oGbThis.oDataEntity.salescontracthead.IsPkgType,
      VehicleType: oGbThis.oDataEntity.salescontracthead.IsVehicleType,
      Consignor: oGbThis.oDataEntity.salescontracthead.IsConsignor,
      Consignee: oGbThis.oDataEntity.salescontracthead.IsConsignee,
      FromKm: oGbThis.oDataEntity.salescontracthead.KmSlab,
      ToKm: oGbThis.oDataEntity.salescontracthead.KmSlab
    };
    // 👉 Sort keys
    const sortedKeys = Object.keys(result[0])
      .filter(key => !excludeFields.includes(key))
      .sort((a, b) => preferredSequence.indexOf(a) - preferredSequence.indexOf(b));
    // 👉 Build dynamic columns
    const dynamicCols: ColDef[] = sortedKeys.map(key => {
      const sampleValue = result[0][key];
      const header = columnOrderMap[key] || oGbThis.formatHeaderName(key);
      const isVisible =
        visibilityMap[key] !== undefined ? visibilityMap[key] : true;
      // ⭐ CASE 1: Nested object { Text, Code }
      if (sampleValue && typeof sampleValue === 'object' && sampleValue.Text !== undefined) {
        return {
          headerName: header,
          field: key,
          hide: !isVisible,
          valueGetter: (params) => params.data[key]?.Text || ""
        };
      }
      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);
      return {
        headerName: header,
        field: key,
        hide: !isVisible,
        valueFormatter: isDate
          ? (p) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.detailColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 90,
        minWidth: 80,
        pinned: 'left',
        cellRenderer: (params) => {
          return `
            <span style="display:flex; gap:10px; align-items:center;">
              <i class="mdi mdi-pencil text-primary edit-btn"
                 title="Edit" style="cursor:pointer;"></i>
  
              <i class="mdi mdi-delete delete-btn"
                 title="Delete" style="cursor:pointer; color:red;"></i>
  
              <i class="mdi mdi-content-duplicate clone-btn"
                 title="Clone" style="cursor:pointer; color:orange;"></i>
            </span>
          `;
        },
        onCellClicked: (params) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditDetail(params.data.RowId);
            return;
          }

          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecord(params.data.RowId);
            return;
          }

          if (target.classList.contains('clone-btn')) {
            console.log("📄 Clone clicked RowId =", params.data.RowId);
            oGbThis.onClickCloneDetail(params.data);
            return;
          }
        }
      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.detailGrid?.columnApi?.getAllColumns()
        ?.map(c => c.getColId()) || [];

      if (cols.length) {
        oGbThis.detailGrid.columnApi.autoSizeColumns(cols, false);
      }

      // ✅ Ensure initial visibility matches checkboxes
      oGbThis.updateColumnVisibility?.();
    }, 200);

    console.log("Final columnDefs =", oGbThis.detailColumnDefs);
  }


  updateColumnVisibility(): void {
    if (!oGbThis.detailGrid?.columnApi) return;

    const head = oGbThis.oDataEntity.salescontracthead;

    oGbThis.detailGrid.columnApi.setColumnVisible('Item', head.IsItem);
    oGbThis.detailGrid.columnApi.setColumnVisible('LrType', head.IsLrType);
    oGbThis.detailGrid.columnApi.setColumnVisible('PkgType', head.IsPkgType);
    oGbThis.detailGrid.columnApi.setColumnVisible('VehicleType', head.IsVehicleType);
    oGbThis.detailGrid.columnApi.setColumnVisible('Consignor', head.IsConsignor);
    oGbThis.detailGrid.columnApi.setColumnVisible('Consignee', head.IsConsignee);
    oGbThis.detailGrid.columnApi.setColumnVisible('FromKm', head.KmSlab);
    oGbThis.detailGrid.columnApi.setColumnVisible('ToKm', head.KmSlab);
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
  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'TRANSPORT_MODE':
        const transportmodeOption = oGbThis.oAppDataLists.TRANSPORT_MODE.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.TransportMode.Code
        );
        if (transportmodeOption) {
          oGbThis.oSalesContractDetailEmptyRecord.TransportMode.Text = transportmodeOption.Text;
        }
        console.log('transport mode', oGbThis.oSalesContractDetailEmptyRecord.TransportMode.Code, oGbThis.oSalesContractDetailEmptyRecord.TransportMode.Text);
        break;

      case 'CONTRACT_GEOGRAPHY':
        const CONTRACT_GEOGRAPHY = oGbThis.oAppDataLists.CONTRACT_GEOGRAPHY.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Code
        );
        if (CONTRACT_GEOGRAPHY) {
          oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Text = CONTRACT_GEOGRAPHY.Text;
        }
        console.log('payment mode type', oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Code, oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Text);
        break;

      // case 'CONTRACT_CHARGE_APPLY':
      //   const CONTRACT_CHARGE_APPLY = oGbThis.oAppDataLists.CONTRACT_CHARGE_APPLY.find(
      //     (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Code
      //   );
      //   if (CONTRACT_CHARGE_APPLY) {
      //     oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Text = CONTRACT_CHARGE_APPLY.Text;
      //   }
      //   console.log('charge type', oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Code, oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Text);
      //   break;



      case 'CONTRACT_CHARGE_TYPE':
        const chargeTypeOption = oGbThis.oAppDataLists.CONTRACT_CHARGE_APPLY.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Code
        );

        if (chargeTypeOption) {
          oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Text = chargeTypeOption.Text;
        }

        console.log(
          'charge type',
          oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Code,
          oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Text
        );
        break;


      case 'CONTRACT_CHARGES_APPLY':
        const chargesApplyOption = oGbThis.oAppDataLists.CONTRACT_CHARGE_APPLY.find(
          (option) => option.Code === oGbThis.oContractChargesEmptyRecord.ChargesApply.Code
        );

        if (chargesApplyOption) {
          oGbThis.oContractChargesEmptyRecord.ChargesApply.Text = chargesApplyOption.Text;
        }

        console.log(
          'charges apply',
          oGbThis.oContractChargesEmptyRecord.ChargesApply.Code,
          oGbThis.oContractChargesEmptyRecord.ChargesApply.Text
        );
        break;


      // case 'GEN_UNITS':
      //   const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
      //     (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Code
      //   );
      //   if (GEN_UNITS) {
      //     oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Text = GEN_UNITS.Text;
      //   }
      //   console.log('charge unit type', oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Code, oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Text);
      //   break;


      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Code
        );

        if (GEN_UNITS) {
          oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Text = GEN_UNITS.Text;

          // 👇 ADD THIS LINE
          oGbThis.selectedUnitLabel = GEN_UNITS.Text;
        } else {
          oGbThis.selectedUnitLabel = 'Unit';
        }

        console.log(
          'charge unit type',
          oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Code,
          oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Text
        );
        break;


      case 'CONTRACT_STATUS':
        const CONTRACT_STATUS = oGbThis.oAppDataLists.CONTRACT_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.salescontracthead.ContractStatus.Code
        );
        if (CONTRACT_STATUS) {
          oGbThis.oDataEntity.salescontracthead.ContractStatus.Text = CONTRACT_STATUS.Text;
        }
        console.log('Status', oGbThis.oDataEntity.salescontracthead.ContractStatus.Code, oGbThis.oDataEntity.salescontracthead.ContractStatus.Text);
        break;


      case 'OBJECT_STATUS':
        const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.salescontracthead.Status.Code
        );
        if (OBJECT_STATUS) {
          oGbThis.oDataEntity.salescontracthead.Status.Text = OBJECT_STATUS.Text;
        }
        console.log('Status', oGbThis.oDataEntity.salescontracthead.Status.Code, oGbThis.oDataEntity.salescontracthead.Status.Text);
        break;


      case 'LR_TYPES':
        const LR_TYPES = oGbThis.oAppDataLists.LR_TYPES.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.LrType.Code
        );
        if (LR_TYPES) {
          oGbThis.oSalesContractDetailEmptyRecord.LrType.Text = LR_TYPES.Text;
        }
        console.log('charge unit type', oGbThis.oSalesContractDetailEmptyRecord.LrType.Code, oGbThis.oSalesContractDetailEmptyRecord.LrType.Text);
        break;

      case 'PACKAGING_TYPES':
        const PACKAGING_TYPES = oGbThis.oAppDataLists.PACKAGING_TYPES.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.PkgType.Code
        );
        if (PACKAGING_TYPES) {
          oGbThis.oSalesContractDetailEmptyRecord.PkgType.Text = PACKAGING_TYPES.Text;
        }
        console.log('charge unit type', oGbThis.oSalesContractDetailEmptyRecord.PkgType.Code, oGbThis.oSalesContractDetailEmptyRecord.PkgType.Text);
        break;


      case 'CONTRACT_TYPES':
        const CONTRACT_TYPES = oGbThis.oAppDataLists.CONTRACT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.salescontracthead.ContractType.Code
        );
        if (CONTRACT_TYPES) {
          oGbThis.oDataEntity.salescontracthead.ContractType.Text = CONTRACT_TYPES.Text;
        }
        console.log('charge unit type', oGbThis.oDataEntity.salescontracthead.ContractType.Code, oGbThis.oDataEntity.salescontracthead.ContractType.Text);
        break;

    }
  }

  onClickBackToSalesContractViewList(oEvent: any) {
    let sRoutePath: string = "salescontractlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }



  onNewClick(oEvent: any) {

    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
      return;
    }


    // ✅ Range validation for UnitStart and UnitEnd
    const start = oGbThis.oSalesContractDetailEmptyRecord.UnitStart;
    const end = oGbThis.oSalesContractDetailEmptyRecord.UnitEnd;

    if (start == null || end == null || start === '' || end === '') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unit Start and Unit End are required.',
        'detail'
      );
      return;
    }

    if (+start > +end) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unit Start cannot be greater than Unit End.',
        'detail'
      );
      return;
    }

    // Ensure ChargeType Text is populated
    const chargesApplyOption = oGbThis.oAppDataLists.CONTRACT_CHARGE_APPLY.find(
      (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Code
    );

    if (chargesApplyOption) {
      oGbThis.oSalesContractDetailEmptyRecord.ChargeType.Text = chargesApplyOption.Text;
    }

    const existingIndex = oGbThis.oDataEntity.salescontractDetail.findIndex(
      (record) => record.RowId === oGbThis.oSalesContractDetailEmptyRecord.RowId
    );

    const newRecord = { ...oGbThis.oSalesContractDetailEmptyRecord };

    // 🔴 CLONE VALIDATION (Must modify before add)
    if (newRecord.IsCloned) {

      const original = oGbThis.oDataEntity.salescontractDetail.find(
        x => x.RowId === newRecord.CloneRowId?.Code
      );

      if (original) {

        const isSame =
          // original.Consignor?.Code === newRecord.Consignor?.Code &&
          // original.Consignee?.Code === newRecord.Consignee?.Code &&
          original.ChargeHead?.Code === newRecord.ChargeHead?.Code &&
          original.FromLocation?.Code === newRecord.FromLocation?.Code &&
          original.ToLocation?.Code === newRecord.ToLocation?.Code&&
          original.UnitStart == newRecord.UnitStart &&
          original.UnitEnd == newRecord.UnitEnd;

        //original.Item?.Code === newRecord.Item?.Code &&
        //original.VehicleType?.Code === newRecord.VehicleType?.Code;

        if (isSame) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            'Cloned record must be modified before adding.',
            'detail'
          );
          return;
        }
      }
    }

    // 🔴 GLOBAL DUPLICATE CHECK (Clone + Edit + Normal Add)
    const isDuplicate = oGbThis.oDataEntity.salescontractDetail.some(record => {

      // Ignore same record while editing
      if (record.RowId === newRecord.RowId) return false;

      return (
        record.Consignor?.Code === newRecord.Consignor?.Code &&
        record.Consignee?.Code === newRecord.Consignee?.Code &&
        record.ChargeHead?.Code === newRecord.ChargeHead?.Code &&
        record.FromLocation?.Code === newRecord.FromLocation?.Code &&
        record.ToLocation?.Code === newRecord.ToLocation?.Code &&
        record.Item?.Code === newRecord.Item?.Code &&
        record.VehicleType?.Code === newRecord.VehicleType?.Code &&
        record.UnitStart == newRecord.UnitStart &&
        record.UnitEnd == newRecord.UnitEnd
      );
    });

    if (isDuplicate) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Duplicate record not allowed.',
        'detail'
      );
      return;
    }

    if (existingIndex === -1) {

      // 🔵 Insert
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.salescontractDetail.length + 1;

      if (newRecord.DataState) {
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true };
      }

      delete newRecord.IsCloned;
      delete newRecord.CloneRowId;

      oGbThis.oDataEntity.salescontractDetail.push(newRecord);

    } else {

      // 🔵 Update
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(newRecord);
      oGbThis.oDataEntity.salescontractDetail[existingIndex] = { ...newRecord };
    }

    // 🔄 Refresh Grid
    if (oGbThis.detailGrid?.api) {
      oGbThis.detailGrid.api.setRowData(oGbThis.oDataEntity.salescontractDetail);
    } else {
      oGbThis.detailRowData = [...oGbThis.oDataEntity.salescontractDetail];
    }

    oGbThis.getSalesContractListData();

    // 🔄 Reset Form
    oGbThis.oSalesContractDetailEmptyRecord =
      JSON.parse(oGbThis.sSalesContractDetailEmptyRecord);

    const comboFields = [
      'FromLocation', 'ToLocation', 'ChargeHead',
      'Consignor', 'Consignee', 'Item', 'VehicleType'
    ];

    comboFields.forEach(field => {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oSalesContractDetailEmptyRecord,
        field,
        field
      );
    });


    // ✅ Show message for next entry
    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      'Please enter data to create new Sales Contract Detail entry',
      'detail'
    );

    console.log('🔄 Grid refreshed');
  }


  onClickCloneDetail(detail: any): void {
    if (!detail) return;

    const details = oGbThis.oDataEntity.salescontractDetail;

    // 🔵 Deep copy
    const clonedRow = JSON.parse(JSON.stringify(detail));

    // 🔵 Generate new RowId
    const maxRowId = details.length > 0
      ? Math.max(...details.map((x: any) => Number(x.RowId) || 0))
      : 0;

    clonedRow.RowId = maxRowId + 1;

    // 🔵 Reset DBAction
    clonedRow.DataState = clonedRow.DataState || {};
    clonedRow.DataState.DBAction = 0;

    // 🔵 Mark as cloned
    clonedRow.IsCloned = true;   // 🔥 IMPORTANT
    clonedRow.CloneRowId = { Code: detail.RowId };

    // 🔵 Set as edit record
    oGbThis.oSalesContractDetailEmptyRecord = { ...clonedRow };

    const comboFields = [
      'Consignor', 'Consignee', 'ChargeHead',
      'FromLocation', 'ToLocation', 'Item', 'VehicleType'
    ];

    comboFields.forEach(field => {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oSalesContractDetailEmptyRecord, field, field
      );
    });

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      'Cloned record ready. Modify fields before saving.',
      'detail'
    );
  }

  validateDetailRecord(): string {
    const record = oGbThis.oSalesContractDetailEmptyRecord;
    const isKmSlabChecked = oGbThis.oDataEntity?.salescontracthead?.KmSlab;
    const requiredFields = [
      { value: record?.GeoScope?.Text, name: 'GeoScope' },
      { value: record?.FromLocation?.Text, name: 'From Location' },
      { value: record?.ToLocation?.Text, name: 'To Location' },
      { value: record?.TransportMode?.Text, name: 'Transport Mode' },
      { value: record?.ChargeHead?.Text, name: 'ChargeHead' },
      // { value: record?.FromKm, name: 'From Km' },
      // { value: record?.ToKm, name: 'To Km' },
      { value: record?.ChargeUnit.Text, name: 'Unit' },
      { value: record?.UnitStart, name: 'Unit Value Start' },
      { value: record?.UnitEnd, name: 'Unit Value End' },
      // { value: record?.ChargeType.Text, name: 'Charge Type' },
      // { value: record?.RateAmount, name: 'Amount' },
      // { value: record?.MinAmt, name: 'Min Amount' },
      // { value: record?.Item?.Text, name: 'Item' },
      // { value: record?.LrType?.Text, name: 'Lr Type' },
      // { value: record?.PkgType?.Text, name: 'Pkg Type' },
      // { value: record?.VehicleType?.Text, name: 'Vehicle Type' },
    ];

    let consolidatedMessage = '';
    // Validate each required field
    for (const field of requiredFields) {
      const { value, name } = field;
      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      }
    }

    const amount = Number(record?.RateAmount);
    if (
      record?.RateAmount === null ||
      record?.RateAmount === undefined ||
      record?.RateAmount === '' ||
      isNaN(amount) ||
      amount <= 0
    ) {
      consolidatedMessage += 'Amount must be greater than 0, ';
    }
    // ✅ Special Validation for Charge Type (like ChargeApply)
    const chargeTypeCode = record?.ChargeType?.Code;
    if (
      chargeTypeCode === undefined ||
      chargeTypeCode === null ||
      chargeTypeCode === -1 ||
      chargeTypeCode === 0 ||
      chargeTypeCode === '-1'
    ) {
      consolidatedMessage += 'Charge Type, ';
    }
    // 🔹 KmSlab validation (ONLY when checkbox is ticked)
    if (isKmSlabChecked) {
      const fromKm = Number(record?.FromKm);
      const toKm = Number(record?.ToKm);
      // Check required
      if (!fromKm && fromKm !== 0) {
        consolidatedMessage += 'From Km, ';
      }
      if (!toKm && toKm !== 0) {
        consolidatedMessage += 'To Km, ';
      }
      // Check range only if both are valid numbers
      if (
        fromKm !== null &&
        toKm !== null &&
        !isNaN(fromKm) &&
        !isNaN(toKm)
      ) {
        if (toKm <= fromKm) {
          consolidatedMessage += 'To Km must be greater than From Km, ';
        }
      }
    }
    // 🔹 Unit range validation (UnitEnd must be greater than UnitStart)
    const unitStart = Number(record?.UnitStart);
    const unitEnd = Number(record?.UnitEnd);
    // Check only if both are entered and valid numbers
    if (
      record?.UnitStart !== null &&
      record?.UnitStart !== undefined &&
      record?.UnitStart !== '' &&
      record?.UnitEnd !== null &&
      record?.UnitEnd !== undefined &&
      record?.UnitEnd !== '' &&
      !isNaN(unitStart) &&
      !isNaN(unitEnd)
    ) {
      if (unitEnd <= unitStart) {
        consolidatedMessage += 'Unit Value End must be greater than Unit Value Start, ';
      }
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }
    return consolidatedMessage || null;
  }

  isSubmitting: boolean = false;
  salescontractEntrySave(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    let sUserEntrySalesContractEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "saveEntityGraph": sUserEntrySalesContractEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.salescontracthead)


    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, 'head');
      return;
    }

    if (confirm("Are you sure you want to Save SalesContract Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        } else {
          //oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = '/salescontractentry';
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams:
                    {
                      EntityRowId: sGbEntityRowId,
                      LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId
                    },
                    queryParamsHandling: null
                  }
                  );
                });
              }
              else {
                oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                  let updatedQueryParams = { EntityRowId: sGbEntityRowId, LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId }; // Overwrite with new EntityRowId
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
                });
                oGbThis.oDataEntity.salescontracthead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.salescontracthead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.salescontracthead.UpdateDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.salescontracthead.UpdateDate);
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }

  }






  cloneSalesContract(): void {
    // 1. Validation: Use your existing validateForm
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }

    if (oGbThis.isSubmitting || !confirm("Save current changes and clone this Sales Contract?")) return;

    oGbThis.isSubmitting = true;

    // 2. Prepare Payload for Save
    let sUserEntrySalesContractEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "saveEntityGraph": sUserEntrySalesContractEntityGraph },
      sContext = "saveEntityGraph";

    // 3. STEP 1: Save the Original
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oSaveResponse: any) => {
      if (oSaveResponse.Result < 0) {
        oGbThis.isSubmitting = false;
        ManageMsgPanel.showScreenMessage(MsgType.Error, oSaveResponse.ErrorMsg, 'head');
        return;
      }

      // Update local data with saved response
      oGbThis.oDataEntity = JSON.parse(oSaveResponse.DataOutPackets['DataEntity']);
      ManageMsgPanel.showScreenMessage(MsgType.Info, "Original saved. Starting clone...");

      // 4. STEP 2: Clone Logic (Resetting IDs for new entry)
      const clonedEntity = JSON.parse(JSON.stringify(oGbThis.oDataEntity));

      // Reset Header
      clonedEntity.salescontracthead.CloneRowId = clonedEntity.salescontracthead.RowId;
      clonedEntity.salescontracthead.RowId = -1;
      clonedEntity.salescontracthead.ContractId = "CopyOf_" + clonedEntity.salescontracthead.ContractId;
      clonedEntity.salescontracthead.DataState.DBAction = "Create";
      clonedEntity.salescontracthead.UpdateDate = null;
      clonedEntity.salescontracthead.CreateDate = new Date();
      clonedEntity.salescontracthead.ContractStatus.Code = 268435660; // Use the actual ID for 'New'
      clonedEntity.salescontracthead.ContractStatus.Text = "New";
      // Reset Details
      if (Array.isArray(clonedEntity.salescontractDetail)) {
        clonedEntity.salescontractDetail.forEach((d: any) => {
          d.RowId = -1;
          d.ParentRowId = -1;
          d.DataState.DBAction = "Create";
        });
      }

      // Reset Charges
      if (Array.isArray(clonedEntity.salescontractCharges)) {
        clonedEntity.salescontractCharges.forEach((c: any) => {
          c.RowId = -1;
          c.ParentRowId = -1;
          c.DataState.DBAction = "Create";
        });
      }

      // 5. STEP 3: Save the Cloned Entity
      oGbThis.oDataEntity = clonedEntity;
      let sCloneGraph: string = JSON.stringify(oGbThis.oDataEntity),
        oClonePackets: any = { "saveEntityGraph": sCloneGraph };

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oClonePackets, true, (oCloneResponse: any) => {
        oGbThis.isSubmitting = false;

        if (oCloneResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, "Clone failed: " + oCloneResponse.ErrorMsg, 'head');
        } else {
          // Success!
          oGbThis.oDataEntity = JSON.parse(oCloneResponse.DataOutPackets['DataEntity']);
          const newDocRowId = oCloneResponse.DataOutPackets["DocRowId"];

          oGbThis.oComboDialogService.openInfoDialog('Clone', 'Clone Status', 'Contract Cloned Successfully', ['ok'])
            .afterClosed().subscribe(() => {
              // Navigate to the new record
              let sRoutePath: string = '/salescontractentry';
              oGbThis.oRouter.navigate([sRoutePath], {
                queryParams: { EntityRowId: newDocRowId, LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId },
                queryParamsHandling: null
              });
            });
        }

        // Force UI update to hide loader and show new data
        if (oGbThis.cd) { oGbThis.cd.detectChanges(); }
      });
    });
  }






  validateForm(): string {
    const isSelfContract =
      oGbThis.oDataEntity?.salescontracthead?.IsSelfContract === true;

    const requiredFields: any[] = [
      {
        textValue: oGbThis.oDataEntity?.salescontracthead?.ContractId,
        name: 'Contract Id'
      }
    ];

    //  Customer validation ONLY when NOT self contract
    if (!isSelfContract) {
      requiredFields.push({
        textValue: oGbThis.oDataEntity.salescontracthead.Customer?.Text,
        codeValue: oGbThis.oDataEntity.salescontracthead.Customer?.Code,
        name: 'Customer'
      }),
        requiredFields.push({
          textValue: oGbThis.oDataEntity.salescontracthead.ContractStatus?.Text,
          codeValue: oGbThis.oDataEntity.salescontracthead.ContractStatus?.Code,
          name: 'Contract State'
        }),
        requiredFields.push({
          textValue: oGbThis.oDataEntity.salescontracthead.Status?.Text,
          codeValue: oGbThis.oDataEntity.salescontracthead.Status?.Code,
          name: 'Status'
        });
    }

    requiredFields.push(
      {
        textValue: oGbThis.oDataEntity?.salescontracthead?.Description,
        name: 'Description'
      },
      {
        textValue: oGbThis.oDataEntity?.salescontracthead?.StartDate,
        name: 'Start Date'
      },
      {
        textValue: oGbThis.oDataEntity?.salescontracthead?.EndDate,
        name: 'End Date'
      }
    );

    // 🔹 Validation loop
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      if (textValue === null || textValue === undefined || String(textValue).trim() === '') {
        return name;
      }

      if (
        codeValue !== undefined &&
        (codeValue === -1 || codeValue === 0 || codeValue === '-1')
      ) {
        return name;
      }
    }

    // ✅ Contract Id validation
    const contractId = oGbThis.oDataEntity?.salescontracthead?.ContractId;

    if (contractId) {
      const contractIdRegex = /^[a-zA-Z0-9&_~' ]*$/;

      if (!contractIdRegex.test(contractId)) {
        return "Contract Id allows only letters, numbers and (& _ ~ ')";
      }
    }

    // ✅ ADD HERE
    const description = oGbThis.oDataEntity?.salescontracthead?.Description;

    if (description) {
      const descriptionRegex = /^[a-zA-Z0-9&_~' ]*$/;

      if (!descriptionRegex.test(description)) {
        return "Description allows only letters, numbers and (& _ ~ ')";
      }
    }


    // 🔹 Remarks length check
    if (
      oGbThis.oDataEntity?.salescontracthead?.Remarks &&
      oGbThis.oDataEntity.salescontracthead.Remarks.length > 500
    ) {
      return 'Special Remarks';
    }

    // // Grid-level validation (at least one row should exist)
    // const hasValidRow = Array.isArray(oGbThis.chargesRowData) && oGbThis.chargesRowData.length > 0;
    // if (!hasValidRow) {
    //   return 'At least one fixed charge record is required.';
    // }

    const hasValidRecord = Array.isArray(oGbThis.oDataEntity.salescontractDetail) &&
      oGbThis.oDataEntity.salescontractDetail.some(record => record.DataState.DBAction !== 3);
    if (!hasValidRecord) {
      return 'At least one valid record is required in the details list.';
    }

    // const startDate = oGbThis.oDataEntity?.salescontracthead?.StartDate;
    // const endDate = oGbThis.oDataEntity?.salescontracthead?.EndDate;
    // if (startDate && endDate) {
    //   const start = new Date(startDate);
    //   const end = new Date(endDate);

    //   if (end < start) {
    //     return 'Contract End Date should not be less than Contract Start Date.';
    //   }
    // }
    const startDate = oGbThis.oDataEntity?.salescontracthead?.StartDate;
    const endDate = oGbThis.oDataEntity?.salescontracthead?.EndDate;
    if (startDate && endDate) {
      const start = startDate.split('T')[0]; // 2026-04-16
      const end = endDate.split('T')[0];     // 2026-04-24
      if (end < start) {
        return 'Contract End Date should not be less than Contract Start Date.';
      }
    }

    //     // 🔹 Duplicate check for salescontractDetail grid (strict as per save)
    // const details = oGbThis.oDataEntity.salescontractDetail;
    // const duplicates: string[] = [];

    // for (let i = 0; i < details.length; i++) {
    //   for (let j = i + 1; j < details.length; j++) {
    //     const a = details[i];
    //     const b = details[j];

    //     // ✅ Strict duplicate check (only ChargeHead + FromLocation + ToLocation)
    //     if (
    //       a.ChargeHead?.Code === b.ChargeHead?.Code &&
    //       a.FromLocation?.Code === b.FromLocation?.Code &&
    //       a.ToLocation?.Code === b.ToLocation?.Code
    //     ) {
    //       duplicates.push(`Row ${i + 1} & ${j + 1}`);
    //     }
    //   }
    // }

    // if (duplicates.length) {
    //   return `Duplicate records found (ChargeHead + FromLocation + ToLocation must be unique): ${duplicates.join(', ')}`;
    // }


    return null;
  }

  onEditDetail(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.salescontractDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oSalesContractDetailEmptyRecord = { ...recordToEdit };

      // ✅ 🔥 ADD UNIT LABEL LOGIC HERE
      if (oGbThis.oSalesContractDetailEmptyRecord?.ChargeUnit?.Code) {

        const selectedUnit = oGbThis.oAppDataLists.GEN_UNITS.find(
          u => u.Code === oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Code
        );

        if (selectedUnit) {
          oGbThis.selectedUnitLabel = selectedUnit.Text;
          oGbThis.oSalesContractDetailEmptyRecord.ChargeUnit.Text = selectedUnit.Text;
        } else {
          oGbThis.selectedUnitLabel = 'Unit';
        }
      } else {
        oGbThis.selectedUnitLabel = 'Unit';
      }
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Sales Contract Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'Consignor', 'Consignor');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'Consignee', 'Consignee');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'ChargeHead', 'ChargeHead');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'FromLocation', 'FromLocation');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'ToLocation', 'ToLocation');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'Item', 'Item');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'VehicleType', 'VehicleType');

    } else {
      console.error('Record not found with RowId:', RowId);
    }

  }

  onclonedetail(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.salescontractDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oSalesContractDetailEmptyRecord = { ...recordToEdit };
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Sales Contract Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'Consignor', 'Consignor');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'Consignee', 'Consignee');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'ChargeHead', 'ChargeHead');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'FromLocation', 'FromLocation');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'ToLocation', 'ToLocation');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'Item', 'Item');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSalesContractDetailEmptyRecord, 'VehicleType', 'VehicleType');

    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }



  onClickGoToSalesEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "/salescontractentry";
    const currentRoute = this.oRouter.url;
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  deletedetailrecord(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.salescontractDetail;

    const index = list.findIndex(
      (record, idx) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter(x =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    this.detailRowData = [...filtered];

    this.detailGrid.api.setRowData(this.detailRowData);
  }




  getCodeByText(configId: string, text: string): Promise<string> {
    return new Promise((resolve) => {
      const filterSpec: any = {
        ConfigId: configId,
        UserSearchText: `%${text}%`,
        CustomSearchParms: {},
        PageIndex: 1,
        PageSize: 1
      };
      oGbThis.oRestApiService.getPostApiResponse('SYS_COMBO_DIALOGS', 'Search', filterSpec, false, (apiResult: any) => {
        if (apiResult?.Data && apiResult.Data.length > 0) {
          resolve(apiResult.Data[0].Code || '');
        } else {
          resolve('');
        }
      }
      );
    });
  }



  onFileSelected(event: any) {
    const file: File = event.target.files[0];
    if (file) {
      // Step 1: Read Excel and parse to JSON
      oGbThis.oRafaiMimetypeHandlar.readExcelFile(event)
        .then(async (result) => {
          if (!result) {
            alert("Uploaded Excel file is empty or invalid.");
            return;
          }

          // ✅ Step 1.5: Ensure result is always an array before mapping
          let parsedResult: any[] = [];

          // Case 1: If result is already an array
          if (Array.isArray(result)) {
            parsedResult = result;
          }
          // Case 2: If result is an object with data property
          else if (result && typeof result === 'object' && Array.isArray(result.data)) {
            parsedResult = result.data;
          }
          // Case 3: If result is a stringified JSON
          else if (typeof result === 'string') {
            try {
              const temp = JSON.parse(result);
              parsedResult = Array.isArray(temp) ? temp : [temp];
            } catch (e) {
              console.error("❌ Failed to parse Excel result JSON:", e);
              ManageMsgPanel.showScreenMessage(MsgType.Error, "Invalid Excel JSON format.");
              return;
            }
          }
          // Case 4: Fallback - wrap single object
          else if (result && typeof result === 'object') {
            parsedResult = [result];
          }
          // Case 5: Anything else -> invalid
          else {
            console.error("❌ Unexpected result format from Excel reader:", result);
            ManageMsgPanel.showScreenMessage(MsgType.Error, "Invalid Excel format.");
            return;
          }

          // ✅ Step 2: Clean & normalize JSON keys/values before sending to backend
          oGbThis.Jsondata = parsedResult.map((item: any) => {
            const cleanObj: any = {};

            for (let key in item) {
              if (item.hasOwnProperty(key)) {
                // 1️⃣ Clean key name (trim + remove internal spaces)
                let cleanKey = key.trim().replace(/\s+/g, "");
                // 2️⃣ Clean value (trim spaces)
                let cleanValue = typeof item[key] === "string" ? item[key].trim() : item[key];

                // 3️⃣ Map Excel headers to backend field names
                switch (cleanKey.toLowerCase()) {
                  case "geoscope":
                    cleanObj["GeoScope"] = cleanValue;
                    break;
                  case "fromlocation":
                    cleanObj["FromLocation"] = cleanValue;
                    break;
                  case "tolocation":
                    cleanObj["ToLocation"] = cleanValue;
                    break;
                  case "transportmode":
                    cleanObj["TransportMode"] = cleanValue;
                    break;
                  case "chargehead":
                    cleanObj["ChargeHead"] = cleanValue;
                    break;
                  case "fromkm":
                    cleanObj["FromKm"] = Number(cleanValue) || 0;
                    break;
                  case "tokm":
                    cleanObj["ToKm"] = Number(cleanValue) || 0;
                    break;
                  case "unit":
                    cleanObj["ChargeUnit"] = cleanValue;
                    break;
                  case "unitstartvalue":
                    cleanObj["UnitStart"] = Number(cleanValue) || 0;
                    break;
                  case "unitendvalue":
                    cleanObj["UnitEnd"] = Number(cleanValue) || 0;
                    break;
                  case "minimumweightvalue":
                    cleanObj["MinimumWeight"] = Number(cleanValue ?? 0);
                    break;
                  case "chargetype":
                    cleanObj["ChargeType"] = cleanValue;
                    break;
                  case "amount":
                    cleanObj["RateAmount"] = Number(cleanValue) || 0;
                    break;
                  case "minimumamount":
                    cleanObj["MinAmt"] = Number(cleanValue) || 0;
                    break;
                  case "item":
                    cleanObj["Item"] = cleanValue;
                    break;
                  case "lrtype":
                    cleanObj["LrType"] = cleanValue;
                    break;
                  case "pkgtype":
                    cleanObj["PkgType"] = cleanValue;
                    break;
                  case "vehicletype":
                    cleanObj["VehicleType"] = cleanValue;
                    break;
                  case "consignor":
                    cleanObj["Consignor"] = cleanValue;
                    break;
                  case "consignee":
                    cleanObj["Consignee"] = cleanValue;
                    break;
                  case "isclubcharges":
                    cleanObj["IsClubCharges"] = cleanValue;
                    break;
                  default:
                    cleanObj[cleanKey] = cleanValue; // fallback for extra columns
                }
              }
            }
            return cleanObj;
          });

          console.log("✅ Cleaned JSON ready for backend:", oGbThis.Jsondata);

          // ✅ Step 3: Call backend API to process Excel data
          const sContext = "ExcelImport";
          const oDataInPackets = {
            JsonData: JSON.stringify(oGbThis.Jsondata),
          };

          oGbThis.oRestApiService.getPostApiResponse(
            sGbComponentId,
            sContext,
            oDataInPackets,
            true,
            (oApiResponse: any) => {
              try {
                if (oApiResponse.DataOutPackets && oApiResponse.DataOutPackets["ResultData"]) {
                  // Step 4: Parse processed data returned from backend
                  oGbThis.uploadedResultData = JSON.parse(oApiResponse.DataOutPackets["ResultData"]);

                  if (oGbThis.uploadedResultData && oGbThis.uploadedResultData.length > 0) {
                    console.log("Processed & Mapped Data:", oGbThis.uploadedResultData);
                    console.log(oGbThis.uploadedResultData, 'uploadedResultData');
                    // Step 5: Map backend data into salescontractDetail grid
                    oGbThis.uploadedResultData.forEach((record: any, index: number) => {
                      const newRecord = {
                        RowId: oGbThis.oDataEntity.salescontractDetail.length + 1 + index,
                        GeoScope: { Code: record.GeoScope_Code || 0, Text: record.GeoScope_Text || '' },
                        FromLocation: { Code: record.FromLocation_Code || 0, Text: record.FromLocation_Text || '' },
                        ToLocation: { Code: record.ToLocation_Code || 0, Text: record.ToLocation_Text || '' },
                        TransportMode: { Code: record.TransportMode_Code || 0, Text: record.TransportMode_Text || '' },
                        ChargeHead: { Code: record.ChargeHead_Code || 0, Text: record.ChargeHead_Text || '' },
                        FromKm: record.FromKm || 0,
                        ToKm: record.ToKm || 0,
                        ChargeUnit: { Code: record.ChargeUnit_Code || 0, Text: record.ChargeUnit_Text || '' },
                        UnitStart: record.UnitStart || 0,
                        UnitEnd: record.UnitEnd || 0,
                        MinimumWeight: record.MinimumWeight || 0,
                        ChargeType: { Code: record.ChargeType_Code || 0, Text: record.ChargeType_Text || '' },
                        RateAmount: record.RateAmount || 0,
                        MinAmt: record.MinAmt || 0,
                        Item: { Code: record.Item_Code || 0, Text: record.Item_Text || '' },
                        LrType: { Code: record.LrType_Code || 0, Text: record.LrType_Text || '' },
                        PkgType: { Code: record.PkgType_Code || 0, Text: record.PkgType_Text || '' },
                        VehicleType: { Code: record.VehicleType_Code || 0, Text: record.VehicleType_Text || '' },
                        Consignor: { Code: record.Consignor_Code || 0, Text: record.Consignor_Text || '' },
                        Consignee: { Code: record.Consignee_Code || 0, Text: record.Consignee_Text || '' },
                        IsClubCharges: record.IsClubCharges === true,

                        DataState: { DBAction: 0, Filtered: false, Valid: true }
                      };
                      oGbThis.oDataEntity.salescontractDetail.push(newRecord);
                    });
                    // // ✅ Refresh grid after Excel import
                    // if (oGbThis.detailRowData?.api) {
                    //   oGbThis.detailRowData.api.setRowData([...oGbThis.oDataEntity.salescontractDetail]);
                    // } else {
                    //   oGbThis.detailRowData = [...oGbThis.oDataEntity.salescontractDetail];
                    // }

                    // ✅ Refresh grid properly
                    oGbThis.detailRowData = [...oGbThis.oDataEntity.salescontractDetail];

                    if (oGbThis.detailGrid?.api) {
                      oGbThis.detailGrid.api.setRowData(oGbThis.detailRowData);
                    }
                    oGbThis.getSalesContractListData();

                    console.log("✅ Final Grid Data:", oGbThis.oDataEntity.salescontractDetail);
                    ManageMsgPanel.showScreenMessage(MsgType.Info, "Excel data successfully imported into grid.");
                  } else {
                    ManageMsgPanel.showScreenMessage(MsgType.Warning, "No data returned from backend.");
                  }
                } else {
                  ManageMsgPanel.showScreenMessage(MsgType.Error, "Invalid backend response structure.");
                }
              } catch (e) {
                console.error("Failed to parse uploaded result data:", e);
                ManageMsgPanel.showScreenMessage(MsgType.Error, "Error parsing backend response.");
              }

              // Reset file input for next upload
              const fileInput = document.getElementById("excel-upload") as HTMLInputElement;
              if (fileInput) fileInput.value = "";
            }
          );
        })
        .catch((error) => {
          console.error("Error reading Excel file:", error);
          ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to read Excel file.");
          oGbThis.isSubmitting = false;
        });
    }
  }






  DownloadTemplatefile() {
    const filePath = 'assets/Templatefile/Sales_Contract.xlsx', FileName = 'Sales_Contract.xlsx';
    oGbThis.oRafaiMimetypeHandlar.DownloadTemplatefile(filePath, FileName);
  }

  finalChange(values: any): void {
    const checked = !!values.currentTarget.checked;
    console.log(checked);

    // keep your existing data field (used on save/DB)
    oGbThis.oDataEntity.salescontracthead.IsSelfContract = checked ? 1 : 0;

    // keep the template checkbox binding in sync
    oGbThis.ISVarSelfContract = checked;

    // force Angular/matrix re-evaluation (toggle dummy UI flag)
    if (typeof oGbThis._uiFlag === 'undefined') {
      oGbThis._uiFlag = false;
    }
    oGbThis._uiFlag = !oGbThis._uiFlag;
  }

  processSalesContractEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;

    const oSpecification = this.oGbSalesContractEnableDisableMatrix[sControlId];

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);

      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
        const enableState = lRetValue ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          sControlId,
          enableState
        );
      }
    }

    return lRetValue;
  }

  oGbSalesContractEnableDisableMatrix = {
    "Customer": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "oGbThis.oDataEntity.salescontracthead.IsSelfContract === true"
    )
  };

  // onIsSelfContractChanged() {
  //   const isSelf = oGbThis.oDataEntity?.salescontracthead?.IsSelfContract === true;
  //   oGbThis.processSalesContractEnableDisableDataMatrix('Customer');
  //   if (isSelf) {
  //     oGbThis.oDataEntity.salescontracthead.Customer = {
  //       Code: null,
  //       Text: null
  //     };
  //   }
  // }


  onIsSelfContractChanged() {

    const isSelf = oGbThis.oDataEntity?.salescontracthead?.IsSelfContract === true;

    if (isSelf) {

      oGbThis.oDataEntity.salescontracthead.Customer.Code = -1;

      setTimeout(() => {

        oGbThis.oDataEntity.salescontracthead.Customer.Text = null;

        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.salescontracthead,
          'Customer',
          'Customer'
        );

      });

    }

    oGbThis.processSalesContractEnableDisableDataMatrix('Customer');
  }


  ///charges related code

  onNewClickaddcharges(oEvent: any) {

    const invalidField = oGbThis.validateCharges();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, 'head');
      return;
    }
    oGbThis.oSalesContractDetailEmptyRecord.IsClubCharges = false;


    // Ensure Text is populated
    const chargesApplyOption = oGbThis.oAppDataLists.CONTRACT_CHARGE_APPLY.find(
      (option) => option.Code === oGbThis.oContractChargesEmptyRecord.ChargesApply.Code
    );

    if (chargesApplyOption) {
      oGbThis.oContractChargesEmptyRecord.ChargesApply.Text = chargesApplyOption.Text;
    }


    const existingIndex = oGbThis.oDataEntity.salescontractCharges.findIndex(
      (record) => record.RowId === oGbThis.oContractChargesEmptyRecord.RowId
    );

    if (existingIndex === -1) {
      const newRecord = { ...oGbThis.oContractChargesEmptyRecord };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.salescontractCharges.length + 1;
      if (newRecord.DataState) {
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true }; // 1 = Active / Insert
      }
      console.log('newRecord', newRecord);
      oGbThis.oDataEntity.salescontractCharges.push(newRecord);
      console.log('oGbThis.oDataEntity.salescontractCharges', oGbThis.oDataEntity.salescontractCharges);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oContractChargesEmptyRecord);
      oGbThis.oDataEntity.salescontractCharges[existingIndex] = { ...oGbThis.oContractChargesEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.salescontractCharges[existingIndex]);
    }
    if (oGbThis.chargesGrid?.api) {
      oGbThis.chargesGrid.api.setRowData(oGbThis.oDataEntity.salescontractCharges);
    } else {
      oGbThis.chargesRowData = [...oGbThis.oDataEntity.salescontractCharges];
    }
    oGbThis.getSalesContractChargesListData();
    console.log('🔄 Grid refreshed');
    oGbThis.oContractChargesEmptyRecord = JSON.parse(oGbThis.sContractChargesEmptyRecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oContractChargesEmptyRecord,
      'ChargeHeads',
      'ChargeHeads'
    );

  }


  getSalesContractChargesListData(): void {

    console.log("📌 getSalesContractChargesListData() CALLED");

    if (!oGbThis.oDataEntity?.salescontractCharges) {
      console.error("❌ salescontractCharges missing");
      return;
    }

    const result = oGbThis.oDataEntity.salescontractCharges || [];
    oGbThis.chargesRowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];
    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      ChargeHeads: "Charge Head",
      ChargesApply: "Charge Apply",
      Amount: "Amount",
      MinAmt: "MinAmount",
    };

    const preferredSequence = [
      "ChargeHeads",
      "ChargesApply",
      "Amount",
      "MinAmt",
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
          valueGetter: (params) => params.data[key]?.Text || ""
        };
      }

      // ⭐ CASE 2: Date column
      const isDate = oGbThis.isDateColumn(key);

      return {
        headerName: header,
        field: key,
        valueFormatter: isDate
          ? (p) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(p.value)
          : undefined
      };
    });

    // 👉 Add Action column
    oGbThis.chargesColumnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 20,
        minWidth: 20,
        pinned: 'left',
        cellRenderer: (params) => {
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
        onCellClicked: (params) => {
          const event = params.event;
          if (!event) return;

          const target = event.target;

          // EDIT BUTTON CLICKED
          if (target.classList.contains('edit-btn')) {
            console.log("✏️ Edit clicked RowId =", params.data.RowId);
            oGbThis.onEditCharges(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deleteChargesrecord(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.chargesGrid?.columnApi?.getAllColumns()
        ?.map(c => c.getColId()) || [];

      if (cols.length) {
        oGbThis.chargesGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final columnDefs =", oGbThis.columnDefs);
  }


  onEditCharges(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.salescontractCharges.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oContractChargesEmptyRecord = { ...recordToEdit };
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Sales Contract Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Sales Contract Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oContractChargesEmptyRecord, 'ChargeHeads', 'ChargeHeads');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  deleteChargesrecord(RowIdOrIndex: number) {

    const list = oGbThis.oDataEntity.salescontractCharges;

    const index = list.findIndex(
      (record, idx) => record.RowId === RowIdOrIndex || idx === RowIdOrIndex
    );

    if (index === -1) return;

    // 🔥 Mark as deleted
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, list);

    // 🔥 RELOAD filtered data
    const filtered = list.filter(x =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    );

    this.chargesRowData = [...filtered];

    this.chargesGrid.api.setRowData(this.chargesRowData);
  }


  validateCharges(): string {
    const charge = oGbThis.oContractChargesEmptyRecord;
    // Required field validations
    if (!charge.ChargeHeads?.Text || charge.ChargeHeads.Text.trim() === '') {
      return 'Charge Heads';
    }
    if (
      charge.ChargesApply?.Code === undefined ||
      charge.ChargesApply?.Code === -1 ||
      charge.ChargesApply?.Code === 0 ||
      charge.ChargesApply?.Code === '-1'
    ) {
      return 'Charge Apply';
    }
    if (!charge.Amount || Number(charge.Amount) <= 0) {
      return 'Amount';
    }
    // if (!charge.MinAmt || Number(charge.MinAmt) < 0) {
    //   return 'Min Amount';
    // }
    return null;
  }


  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }

  getFilteredItem() {
    return oGbThis.oAppDataLists.GEN_UNITS.filter(option => option.Text !== 'Pound' && option.Text !== 'Tonnes' && option.Text !== 'Miles' && option.Text !== 'Volume CFT');
  }

  getFilteredStatus() {
    return oGbThis.oAppDataLists.OBJECT_STATUS.filter(option => option.Text !== 'Absolute');
  }
  // handleExportSalesContractList(): void {
  //   const exportData = oGbThis.detailRowData.map(({ RowId, ...rest }) => rest);
  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(exportData, 'SalesContractDetailList');
  // }




  // handleExportSalesContractDeatailsList(): void {
  //   oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.detailRowData, 'SalesContractDetailsList');
  // }
  handleExportSalesContractDeatailsList(): void {
    if (!oGbThis.detailRowData?.length) return;

    // Always include RowId and ParentRowId first
    const exportKeys = ['RowId', 'ParentRowId', ...oGbThis.detailColumnDefs
      .filter(col => col.field !== 'edit' && col.field !== 'RowId' && col.field !== 'ParentRowId')
      .map(col => col.field)];

    // Map the data to flatten nested Text values
    const exportData = oGbThis.detailRowData.map(row => {
      const flatRow: any = {};
      exportKeys.forEach(key => {
        const val = row[key];

        // If nested { Text, Code }, use Text
        if (val && typeof val === 'object' && val.Text !== undefined) {
          flatRow[key] = val.Text;
        } else {
          flatRow[key] = val ?? "";
        }
      });
      return flatRow;
    });

    oGbThis.oRafaiMimetypeHandlar.exportToCSV(exportData, 'SalesContractDetailsList');
  }





  onFilesSelectedmulti(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = Array.from(input.files);
    }
  }
  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;

    if (input.files && input.files.length > 0) {
      // ✅ keep only first selected file
      oGbThis.selectedFiles = [input.files[0]];
    }
  }

  async onUploadBulkPOD(): Promise<void> {
    if (!oGbThis.selectedFiles.length) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
      return;
    }

    oGbThis.handleFileUpload(oGbThis.selectedFiles, '');
  }
  isuploadSubmitting: boolean = false;


  async handleFileUpload(files: File[], rowData: any): Promise<void> {
    if (!files || !files.length) return;
    let lastExtension = '';   // ✅ declare outside

    oGbThis.isuploadSubmitting = true;

    try {
      const docNo = 'BULK_UPLOAD';
      const attachmentId = oGbThis.oDataEntity?.salescontracthead?.Attachmentid;
      const UploadCount = oGbThis.oDataEntity?.salescontracthead?.UploadImgCount;

      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Attachment ID not found.',
          'head'
        );
        return;
      }

      // ✅ Rename files
      const renamedFiles: File[] = files.map((file, index) => {
        // const extension = file.name.split('.').pop();
        const extension = file.name.split('.').pop() || '';
        lastExtension = extension
        const newName = `${attachmentId}_${UploadCount}.${extension}`;
        return new File([file], newName, {
          type: file.type,
          lastModified: file.lastModified
        });
      });
      oGbThis.oDataEntity.salescontracthead.UploadImgCount = oGbThis.oDataEntity.salescontracthead.UploadImgCount + 1;
      // ===============================
      // ✅ Attachment Detail Entry
      // ===============================
      // const attachmentRecord = JSON.parse(this.sAttachmentDetailEmpty);

      oGbThis.AttachmentDetailEmptyRecord.Attachmentid = oGbThis.oDataEntity?.salescontracthead.Attachmentid;
      oGbThis.AttachmentDetailEmptyRecord.ImageName = `${attachmentId}_${UploadCount}`;
      oGbThis.AttachmentDetailEmptyRecord.ImageExtension = lastExtension;
      // oGbThis.AttachmentDetailEmptyRecord.LinkedDate = new Date();
      oGbThis.AttachmentDetailEmptyRecord.ParentRowId = -1;
      oGbThis.AttachmentDetailEmptyRecord.DataState.DBAction = 0; // INSERT

      oGbThis.oDataEntity.salescontractAttachment.push(oGbThis.AttachmentDetailEmptyRecord);
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      // ✅ Upload RENAMED files
      const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(
        renamedFiles,
        docNo
      );

      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
      } else {
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', 'Document Uploaded Succesfully', ['ok'])
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              result.message,
              'head'
            );

            // reset
            oGbThis.selectedFiles = [];
            if (oGbThis.fileInputBulk) {
              oGbThis.fileInputBulk.nativeElement.value = '';
            }
          });
      }
    } catch (err) {
      console.error('Unexpected upload error:', err);
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unexpected upload error',
        'head'
      );
    } finally {
      oGbThis.isuploadSubmitting = false;
    }
  }


  showPOD(rowData: string) {
    const docNumber = rowData;
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
      .then((result) => {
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

        const dialogRef = oGbThis.dialog.open(MimeViewOtherimgComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          oGbThis.getList();
        });
      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
      });
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {
    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }
    oGbThis.deleteimg('', imgname);
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index, oGbThis.oDataEntity.salescontractAttachment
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

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result) => {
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
      .catch((error) => {
        console.error('Unexpected error in deleteimg:', error);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to delete file',
          'head'
        );
      });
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
    }
    else if (page === 'charges') {
      oGbThis.sUxMsgMode_charges = sMsgType;
      oGbThis.sUxMsgCharges = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};