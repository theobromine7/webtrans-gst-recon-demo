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

const PARTY_FILTER_GEO_SCOPE_IDS = {
  ZoneToZone: 805308819,
  CityZoneToCityZone: 805308821,
  CityZoneToCity: 805308827,
  CityToCityZone: 805308828,
  /* City zone masters belong to a party, so any scope with a city zone on one side must
     filter that side's location list by the selected party. */
  AirportToCityZone: 405308831
};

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
  isExcelImporting: boolean = false;
  excelImportFileName: string = '';
  excelImportSheetName: string = '';
  excelImportSourceRowCount: number = 0;
  excelImportIssues: Array<{ row: number; column: string; message: string; value?: any }> = [];
  excelImportSummary: string = '';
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
  isCloneMode: boolean = false;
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
      oGbThis.isCloneMode = oParams['CloneMode'] === 'true';
      oGbThis.getEntryPageData();
      // oGbThis.getSalesContractListData();

    });
  }

  getEntryPageData(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsgDetail: string = '';
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "CONTRACT_TYPES,CONTRACT_STATUS,OBJECT_STATUS,TRANSPORT_MODE,CONTRACT_GEOGRAPHY,CONTRACT_CHARGE_APPLY,GEN_UNITS,LR_TYPES,PACKAGING_TYPES,CLUB,COLLECTION_TYPE,DELIVERY_TYPE",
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
        oGbThis.clearPartyFilteredDraftLocations();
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
        oGbThis.clearPartyFilteredDraftLocations();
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
        delete oSearchDataSpec.CustomSearchParms['nPartyRowId'];
        if (oGbThis.shouldFilterLocationByParty('from') && oGbThis.hasSelectedParty()) {
          oSearchDataSpec.CustomSearchParms['nPartyRowId'] = String(
            oGbThis.oDataEntity.salescontracthead.Customer.Code
          );
        }
        break;
      case 'SelectToLocationSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sGeoScope'] = oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Text || '';
        delete oSearchDataSpec.CustomSearchParms['nPartyRowId'];
        if (oGbThis.shouldFilterLocationByParty('to') && oGbThis.hasSelectedParty()) {
          oSearchDataSpec.CustomSearchParms['nPartyRowId'] = String(
            oGbThis.oDataEntity.salescontracthead.Customer.Code
          );
        }
        break;
      default:
    }
    return oSearchDataSpec;
  }

  isSelfContractSelected(): boolean {
    const value = oGbThis.oDataEntity?.salescontracthead?.IsSelfContract;
    return value === true || value === 1 || value === '1';
  }

  hasSelectedParty(): boolean {
    const party = oGbThis.oDataEntity?.salescontracthead?.Customer;
    const code = Number(party?.Code);
    return Number.isFinite(code) && code > 0 && !!String(party?.Text ?? '').trim();
  }

  hasContractDetails(): boolean {
    return (oGbThis.oDataEntity?.salescontractDetail || []).some((detail: any) => {
      const action = detail?.DataState?.DBAction;
      return action !== 3 && action !== '3' && String(action).toLowerCase() !== 'delete';
    });
  }

  validatePartyBeforeDetailAction(action: string): boolean {
    if (oGbThis.isSelfContractSelected() || oGbThis.hasSelectedParty()) {
      return true;
    }
    ManageMsgPanel.showScreenMessage(
      MsgType.Error,
      `Party is required before you ${action} when Is Self Contract is unchecked.`,
      'detail'
    );
    return false;
  }

  shouldFilterLocationByParty(side: 'from' | 'to', record?: any): boolean {
    const geoScope = record?.GeoScope ?? record ?? oGbThis.oSalesContractDetailEmptyRecord?.GeoScope;
    const code = Number(geoScope?.Code ?? record?.GeoScope_Code ?? geoScope);
    const text = String(geoScope?.Text ?? record?.GeoScope_Text ?? '')
      .trim()
      .replace(/[\s-]+/g, '_')
      .toUpperCase();

    if (code === PARTY_FILTER_GEO_SCOPE_IDS.ZoneToZone || text === 'ZONE_TO_ZONE') return true;
    if (code === PARTY_FILTER_GEO_SCOPE_IDS.CityZoneToCityZone || text === 'CITY_ZONE_TO_CITY_ZONE') return true;
    if (side === 'from') {
      return code === PARTY_FILTER_GEO_SCOPE_IDS.CityZoneToCity || text === 'CITY_ZONE_TO_CITY';
    }
    /* Airport_to_City_zone: origin is an airport branch, destination is a party's city zone,
       so only the To side is party filtered. */
    return code === PARTY_FILTER_GEO_SCOPE_IDS.CityToCityZone || text === 'CITY_TO_CITY_ZONE'
      || code === PARTY_FILTER_GEO_SCOPE_IDS.AirportToCityZone || text === 'AIRPORT_TO_CITY_ZONE';
  }

  clearDetailLocationReferences(): void {
    if (!oGbThis.oSalesContractDetailEmptyRecord) return;
    oGbThis.oSalesContractDetailEmptyRecord.FromLocation = { Code: '-1', Text: null };
    oGbThis.oSalesContractDetailEmptyRecord.ToLocation = { Code: '-1', Text: null };
    if (oGbThis.nComboSetupStage > 0) {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oSalesContractDetailEmptyRecord,
        'FromLocation,ToLocation',
        'FromLocation,ToLocation'
      );
    }
  }

  clearPartyFilteredDraftLocations(): void {
    if (!oGbThis.oSalesContractDetailEmptyRecord) return;
    const fields: string[] = [];
    if (oGbThis.shouldFilterLocationByParty('from')) {
      oGbThis.oSalesContractDetailEmptyRecord.FromLocation = { Code: '-1', Text: null };
      fields.push('FromLocation');
    }
    if (oGbThis.shouldFilterLocationByParty('to')) {
      oGbThis.oSalesContractDetailEmptyRecord.ToLocation = { Code: '-1', Text: null };
      fields.push('ToLocation');
    }
    if (fields.length && oGbThis.nComboSetupStage > 0) {
      const fieldList = fields.join(',');
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oSalesContractDetailEmptyRecord,
        fieldList,
        fieldList
      );
    }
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
    const excludeFields = ['RowId', 'ParentRowId', 'DataState', 'ImportExcelRow', 'ImportExcelSheet'];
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
      CollectionType: "Collection Type",
      DeliveryType: "Delivery Type",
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
      "CollectionType",
      "DeliveryType",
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
      CollectionType: oGbThis.oDataEntity.salescontracthead.IsCollectionType,
      DeliveryType: oGbThis.oDataEntity.salescontracthead.IsDeliveryType,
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
    oGbThis.detailGrid.columnApi.setColumnVisible('CollectionType', head.IsCollectionType);
    oGbThis.detailGrid.columnApi.setColumnVisible('DeliveryType', head.IsDeliveryType);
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

      case 'CLUB':
        const clubmodeOption = oGbThis.oAppDataLists.CLUB.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.Club.Code
        );
        if (clubmodeOption) {
          oGbThis.oSalesContractDetailEmptyRecord.Club.Text = clubmodeOption.Text;
        }
        console.log('Club mode', oGbThis.oSalesContractDetailEmptyRecord.Club.Code, oGbThis.oSalesContractDetailEmptyRecord.Club.Text);
        break;

      case 'CONTRACT_GEOGRAPHY':
        const CONTRACT_GEOGRAPHY = oGbThis.oAppDataLists.CONTRACT_GEOGRAPHY.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Code
        );
        if (CONTRACT_GEOGRAPHY) {
          oGbThis.oSalesContractDetailEmptyRecord.GeoScope.Text = CONTRACT_GEOGRAPHY.Text;
        }
        oGbThis.clearDetailLocationReferences();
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

      case 'COLLECTION_TYPE':
        const COLLECTION_TYPE = oGbThis.oAppDataLists.COLLECTION_TYPE.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.CollectionType.Code
        );
        if (COLLECTION_TYPE) {
          oGbThis.oDataEntity.salescontracthead.ContractType.Text = COLLECTION_TYPE.Text;
        }
        console.log('Collection type', oGbThis.oSalesContractDetailEmptyRecord.CollectionType.Code, oGbThis.oSalesContractDetailEmptyRecord.CollectionType.Text);
        break;

      case 'DELIVERY_TYPE':
        const DELIVERY_TYPE = oGbThis.oAppDataLists.DELIVERY_TYPE.find(
          (option) => option.Code === oGbThis.oSalesContractDetailEmptyRecord.DeliveryType.Code
        );
        if (DELIVERY_TYPE) {
          oGbThis.oSalesContractDetailEmptyRecord.DeliveryType.Text = DELIVERY_TYPE.Text;
        }
        console.log('Delivery type', oGbThis.oSalesContractDetailEmptyRecord.DeliveryType.Code, oGbThis.oSalesContractDetailEmptyRecord.DeliveryType.Text);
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

    if (!oGbThis.validatePartyBeforeDetailAction('add contract details')) {
      return;
    }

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
          original.ToLocation?.Code === newRecord.ToLocation?.Code &&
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

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, 'head');
      return;
    }

    const overlapError = oGbThis.getDetailRangeOverlapError();
    if (overlapError) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, overlapError, 'head');
      return;
    }

    oGbThis.isSubmitting = true;
    let sUserEntrySalesContractEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "saveEntityGraph": sUserEntrySalesContractEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.salescontracthead)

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


  salescontractEntrySaveWithCloneValidation(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    const header = oGbThis.oDataEntity?.salescontracthead;
    const originalContractRowId = Number(header?.CloneRowId) || 0;

    // For a normal, non-cloned contract, retain the existing Save flow.
    if (originalContractRowId <= 0) {
      oGbThis.salescontractEntrySave(oEvent);
      return;
    }

    const invalidField = oGbThis.validateForm();

    if (invalidField) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'head'
      );
      return;
    }

    const overlapError = oGbThis.getDetailRangeOverlapError();

    if (overlapError) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        overlapError,
        'head'
      );
      return;
    }

    if (!confirm('Are you sure you want to Save SalesContract Entry?')) {
      return;
    }

    oGbThis.isSubmitting = true;

    oGbThis.validateClonedContractDetailsBeforeSave(() => {
      // Release the guard so the existing Save method can run normally.
      oGbThis.isSubmitting = false;

      // Call the original Save method without modifying its implementation.
      oGbThis.salescontractEntrySave(oEvent);
    });
  }


  getDetailRangeOverlapError(): string {
    const details = (oGbThis.oDataEntity?.salescontractDetail || []).filter((record: any) =>
      !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)
    );

    for (let firstIndex = 0; firstIndex < details.length; firstIndex++) {
      const first = details[firstIndex];
      const firstStart = Number(first.UnitStart);
      const firstEnd = Number(first.UnitEnd);
      if (!Number.isFinite(firstStart) || !Number.isFinite(firstEnd)) continue;

      for (let secondIndex = firstIndex + 1; secondIndex < details.length; secondIndex++) {
        const second = details[secondIndex];
        if (oGbThis.getDetailConfigurationKey(first) !== oGbThis.getDetailConfigurationKey(second)) continue;

        const secondStart = Number(second.UnitStart);
        const secondEnd = Number(second.UnitEnd);
        if (!Number.isFinite(secondStart) || !Number.isFinite(secondEnd)) continue;

        const overlaps = !(firstEnd < secondStart || firstStart > secondEnd);
        if (overlaps) {
          const firstLabel = oGbThis.getDetailSourceLabel(first, firstIndex);
          const secondLabel = oGbThis.getDetailSourceLabel(second, secondIndex);
          const lane = `${first.FromLocation?.Text || ''} to ${first.ToLocation?.Text || ''}`;
          const charge = first.ChargeHead?.Text || '';
          return `Cannot save: ${firstLabel} range ${firstStart}-${firstEnd} overlaps ${secondLabel} range ${secondStart}-${secondEnd} for ${lane}, ${charge}. Correct or remove one of these detail records.`;
        }
      }
    }
    return '';
  }

  getDetailConfigurationKey(record: any): string {
    const code = (field: any) => Number(field?.Code) || 0;
    return JSON.stringify([
      code(record.GeoScope), code(record.FromLocation), code(record.ToLocation),
      code(record.TransportMode), code(record.ChargeHead), code(record.Consignor),
      code(record.Consignee), code(record.PkgType), code(record.Item),
      code(record.VehicleType), code(record.LrType)
    ]);
  }

  getDetailSourceLabel(record: any, detailIndex: number): string {
    if (record.ImportExcelRow) {
      return `${record.ImportExcelSheet || 'Excel'} row ${record.ImportExcelRow}`;
    }
    return `detail row ${detailIndex + 1}`;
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
                queryParams: { EntityRowId: newDocRowId, LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId, CloneMode: 'true' },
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
    const isSelfContract = oGbThis.isSelfContractSelected();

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
        name: 'Party'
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



  onFileSelected(event: any): void {
    const input = event?.target as HTMLInputElement;
    const file: File = input?.files?.[0];
    if (!file || oGbThis.isExcelImporting) return;

    if (!oGbThis.validatePartyBeforeDetailAction('import contract details')) {
      input.value = '';
      return;
    }

    oGbThis.excelImportFileName = file.name;
    oGbThis.excelImportSheetName = '';
    oGbThis.excelImportSourceRowCount = 0;
    oGbThis.excelImportIssues = [];
    oGbThis.excelImportSummary = '';
    oGbThis.isExcelImporting = true;
    ManageMsgPanel.showScreenMessage(MsgType.Info, `Reading ${file.name}...`, 'detail');

    oGbThis.oRafaiMimetypeHandlar.readExcelFile(event, {
      requiredHeaders: [
        'Geo Scope', 'From Location', 'To Location', 'Transport Mode', 'Charge Head',
        'Unit', 'Unit Start Value', 'Unit End Value', 'Charge Type', 'Amount'
      ],
      selectLargestMatchingSheet: true,
      returnMetadata: true
    })
      .then((result: any) => {
        oGbThis.excelImportSheetName = result?.sheetName || 'First worksheet';
        let parsedResult: any[];
        try {
          parsedResult = oGbThis.parseExcelReaderResult(result);
        } catch (error) {
          oGbThis.showExcelImportFailure(
            `Could not read ${file.name}: ${oGbThis.getErrorText(error)}`,
            input,
            false
          );
          return;
        }

        if (!parsedResult.length) {
          oGbThis.showExcelImportFailure(
            `${file.name}, worksheet ${oGbThis.excelImportSheetName}, contains no data rows.`,
            input,
            false
          );
          return;
        }
        oGbThis.excelImportSourceRowCount = parsedResult.length;

        const prepared = oGbThis.prepareExcelImportRows(parsedResult);
        oGbThis.Jsondata = prepared.data;
        oGbThis.excelImportIssues = prepared.issues;

        if (prepared.issues.length) {
          const firstIssue = prepared.issues[0];
          const location = firstIssue.row > 0
            ? `${oGbThis.excelImportSheetName}, Excel row ${firstIssue.row}, ${firstIssue.column}`
            : firstIssue.column;
          oGbThis.showExcelImportFailure(
            `${file.name} was not imported. ${prepared.issues.length} validation error(s) found. First error: ${location}: ${firstIssue.message}`,
            input,
            false
          );
          return;
        }

        const deletedDetailRowIds = (oGbThis.oDataEntity?.salescontractDetail || [])
          .filter((record: any) =>
            oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record) && Number(record.RowId) > 0
          )
          .map((record: any) => Number(record.RowId))
          .join(',');
        const oDataInPackets = {
          JsonData: JSON.stringify(oGbThis.Jsondata),
          ContractHeadRowId: String(Number(oGbThis.oDataEntity?.salescontracthead?.RowId) || 0),
          DeletedDetailRowIds: deletedDetailRowIds,
          PartyRowId: String(Number(oGbThis.oDataEntity?.salescontracthead?.Customer?.Code) || 0),
          IsSelfContract: oGbThis.isSelfContractSelected() ? '1' : '0'
        };
        oGbThis.oRestApiService.getPostApiResponse(
          sGbComponentId,
          'ExcelImport',
          oDataInPackets,
          true,
          (oApiResponse: any) => oGbThis.handleExcelImportResponse(oApiResponse, file.name, input),
          {
            errorCallback: (error: any) => {
              oGbThis.showExcelImportFailure(
                `${file.name} upload failed before the backend returned data: ${oGbThis.getErrorText(error)}`,
                input
              );
            }
          }
        );
      })
      .catch((error: any) => {
        console.error('Error reading Excel file:', error);
        oGbThis.showExcelImportFailure(
          `Could not read ${file.name}: ${oGbThis.getErrorText(error)}`,
          input,
          false
        );
      });
  }


  validateClonedContractDetailsBeforeSave(onValid: () => void): void {
    const header = oGbThis.oDataEntity?.salescontracthead;
    const details = (oGbThis.oDataEntity?.salescontractDetail || [])
      .filter((detail: any) =>
        !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)
      );

    // Only run this additional validation for a cloned contract.
    const originalContractRowId = Number(header?.CloneRowId) || 0;

    if (originalContractRowId <= 0) {
      onValid();
      return;
    }

    if (!details.length) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'The cloned contract has no active detail rows to validate.',
        'head'
      );
      oGbThis.isSubmitting = false;
      return;
    }

    const validationRows = details.map((detail: any, index: number) => ({
      ExcelRowNumber: index + 2,
      ExcelSheetName: 'Manual Clone Validation',

      GeoScope: detail.GeoScope?.Text || '',
      FromLocation: detail.FromLocation?.Text || '',
      ToLocation: detail.ToLocation?.Text || '',
      TransportMode: detail.TransportMode?.Text || '',
      ChargeHead: detail.ChargeHead?.Text || '',

      FromKm: Number(detail.FromKm) || 0,
      ToKm: Number(detail.ToKm) || 0,

      ChargeUnit: detail.ChargeUnit?.Text || '',
      UnitStart: Number(detail.UnitStart) || 0,
      UnitEnd: Number(detail.UnitEnd) || 0,
      MinimumWeight: Number(detail.MinimumWeight) || 0,

      ChargeType: detail.ChargeType?.Text || '',
      RateAmount: Number(detail.RateAmount) || 0,
      MinAmt: Number(detail.MinAmt) || 0,

      Item: detail.Item?.Text || '',
      LrType: detail.LrType?.Text || '',
      PkgType: detail.PkgType?.Text || '',
      VehicleType: detail.VehicleType?.Text || '',
      Consignor: detail.Consignor?.Text || '',
      Consignee: detail.Consignee?.Text || '',
      IsClubCharges: detail.IsClubCharges === true
    }));

    const partyRowId = Number(header?.Customer?.Code) || 0;
    const isSelfContract = oGbThis.isSelfContractSelected();

    if (!isSelfContract && partyRowId <= 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Party is required before validating the cloned contract details.',
        'head'
      );
      oGbThis.isSubmitting = false;
      return;
    }

    const request = {
      JsonData: JSON.stringify(validationRows),

      // Compare against the original contract, not the cloned header.
      ContractHeadRowId: String(originalContractRowId),

      // Original contract details must remain eligible for comparison.
      DeletedDetailRowIds: '',

      PartyRowId: String(partyRowId),
      IsSelfContract: isSelfContract ? '1' : '0'
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'ExcelImport',
      request,
      true,
      (response: any) => {
        try {
          if (!response || Number(response.Result) !== 1) {
            const backendMessage = oGbThis.extractBackendError(response);

            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              `Clone validation failed. ${backendMessage}`,
              'head'
            );
            oGbThis.isSubmitting = false;
            return;
          }

          const rawResult = response.DataOutPackets?.ResultData;

          if (rawResult === undefined || rawResult === null || rawResult === '') {
            throw new Error('The validation response did not contain ResultData.');
          }

          const parsed = typeof rawResult === 'string'
            ? JSON.parse(rawResult)
            : rawResult;

          const mappedRows = Array.isArray(parsed) ? parsed : parsed?.data;

          if (!Array.isArray(mappedRows)) {
            throw new Error('The validation ResultData is not an array.');
          }

          const unreturnedIssues = oGbThis.findUnreturnedExcelRows(
            validationRows,
            mappedRows
          );

          const mappingValidation = oGbThis.validateBackendMappedRows(mappedRows);

          // The stored procedure reports matches against the original contract
          // through ExistingDetailRowId. Do not call
          // validateImportedRowsAgainstExistingDetails() here: the current
          // entity already contains the cloned details being checked.

          const restrictedGeoScopes = new Set<string>([
            'airport_to_city_zone',
            'zone_to_zone',
            'city_zone_to_city_zone',
            'city_zone_to_city',
            'city_to_city_zone'
          ]);

          // Index the submitted details by their ExcelRowNumber.
          const validationRowByNumber = new Map<number, any>(
            validationRows.map((row: any) => [
              Number(row.ExcelRowNumber),
              row
            ])
          );

          // Only treat matches in the restricted GeoScope list as conflicts.
          const conflicts = mappedRows.filter((row: any) => {
            const existingDetailRowId = Number(row.ExistingDetailRowId) || 0;

            // No matching existing detail.
            if (existingDetailRowId <= 0) {
              return false;
            }

            const excelRowNumber = Number(row.ExcelRowNumber);
            const sourceRow = validationRowByNumber.get(excelRowNumber);

            // Fail safely if we cannot identify the source detail.
            if (!sourceRow) {
              throw new Error(
                `Could not identify the submitted detail for validation row ${excelRowNumber}.`
              );
            }

            const geoScope = String(sourceRow.GeoScope ?? '')
              .trim()
              .toLowerCase()
              .replace(/[\s-]+/g, '_');

            // Preserve the existing conflict rule for the restricted scopes only.
            return restrictedGeoScopes.has(geoScope);
          });

          const conflictIssues = conflicts.map((row: any) => ({
            row: Number(row.ExcelRowNumber) || 0,
            column: 'Contract Detail',
            message:
              `This restricted GeoScope conflicts with an existing detail in the original contract ` +
              `(detail row ID ${Number(row.ExistingDetailRowId)}).`
          }));


          const issues = [
            ...unreturnedIssues,
            ...mappingValidation.issues,
            ...conflictIssues
          ];

          if (issues.length > 0) {
            const firstIssue = issues[0];
            const rowText = Number(firstIssue.row) > 0
              ? `Detail row ${Number(firstIssue.row) - 1}: `
              : '';

            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              `The cloned contract was not saved. ${issues.length} validation issue(s) found. ` +
              `${rowText}${firstIssue.column}: ${firstIssue.message}`,
              'head'
            );

            oGbThis.isSubmitting = false;
            return;
          }

          // Validation passed. Continue with the existing normal Save.
          onValid();
        } catch (error) {
          console.error('Cloned contract validation failed:', error, response);

          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            `Could not validate the cloned contract details: ${oGbThis.getErrorText(error)}`,
            'head'
          );

          oGbThis.isSubmitting = false;
        }
      },
      {
        errorCallback: (error: any) => {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            `Cloned contract validation request failed: ${oGbThis.getErrorText(error)}`,
            'head'
          );

          oGbThis.isSubmitting = false;
        }
      }
    );
  }


  parseExcelReaderResult(result: any): any[] {
    if (Array.isArray(result)) return result;
    if (result && typeof result === 'object' && Array.isArray(result.data)) return result.data;
    if (typeof result === 'string') {
      const parsed = JSON.parse(result);
      if (Array.isArray(parsed)) return parsed;
      if (parsed && typeof parsed === 'object') return [parsed];
    }
    if (result && typeof result === 'object') return [result];
    throw new Error('The worksheet could not be converted to rows.');
  }

  prepareExcelImportRows(rows: any[]): {
    data: any[];
    issues: Array<{ row: number; column: string; message: string; value?: any }>;
  } {
    const issues: Array<{ row: number; column: string; message: string; value?: any }> = [];
    const headerMap: any = {
      geoscope: 'GeoScope', fromlocation: 'FromLocation', tolocation: 'ToLocation',
      transportmode: 'TransportMode', chargehead: 'ChargeHead', fromkm: 'FromKm',
      tokm: 'ToKm', unit: 'ChargeUnit', unitstartvalue: 'UnitStart', unitendvalue: 'UnitEnd',
      minimumweight: 'MinimumWeight', minimumweightvalue: 'MinimumWeight',
      chargetype: 'ChargeType', amount: 'RateAmount', minimumamount: 'MinAmt',
      item: 'Item', lrtype: 'LrType', pkgtype: 'PkgType', vehicletype: 'VehicleType',
      consignor: 'Consignor', consignee: 'Consignee', isclubcharges: 'IsClubCharges'
    };
    const numericFields: any = {
      FromKm: 'From Km', ToKm: 'To Km', UnitStart: 'Unit Start Value', UnitEnd: 'Unit End Value',
      MinimumWeight: 'Minimum Weight', RateAmount: 'Amount', MinAmt: 'Minimum Amount'
    };
    const requiredFields: any = {
      GeoScope: 'Geo Scope', FromLocation: 'From Location', ToLocation: 'To Location',
      TransportMode: 'Transport Mode', ChargeHead: 'Charge Head', ChargeUnit: 'Unit',
      UnitStart: 'Unit Start Value', UnitEnd: 'Unit End Value', ChargeType: 'Charge Type',
      RateAmount: 'Amount'
    };

    const availableHeaders = new Set<string>();
    Object.keys(rows[0] || {}).forEach(key => {
      const normalized = oGbThis.normalizeExcelHeader(key);
      if (headerMap[normalized]) availableHeaders.add(headerMap[normalized]);
    });
    Object.keys(requiredFields).forEach(field => {
      if (!availableHeaders.has(field)) {
        issues.push({ row: 1, column: requiredFields[field], message: 'Required column is missing.' });
      }
    });

    const data = rows.map((item: any, index: number) => {
      const excelRow = index + 2;
      const cleanObj: any = {};
      const rowFields = new Set<string>();

      Object.keys(item || {}).forEach(key => {
        const normalizedHeader = oGbThis.normalizeExcelHeader(key);
        const mappedField = headerMap[normalizedHeader];
        let value = typeof item[key] === 'string' ? item[key].trim() : item[key];

        // Spreadsheet readers create Column21, Column22, etc. for formatted empty columns.
        if (!mappedField && /^column\d+$/.test(normalizedHeader) && oGbThis.isBlankExcelValue(value)) return;
        if (!mappedField) return;
        rowFields.add(mappedField);

        if (requiredFields[mappedField] && oGbThis.isBlankExcelValue(value)) {
          issues.push({ row: excelRow, column: requiredFields[mappedField], message: 'Required value is missing.' });
        }

        if (numericFields[mappedField]) {
          if (oGbThis.isBlankExcelValue(value)) {
            cleanObj[mappedField] = 0;
          } else {
            const numericValue = Number(value);
            if (!Number.isFinite(numericValue)) {
              issues.push({
                row: excelRow,
                column: numericFields[mappedField],
                message: 'Value must be numeric.',
                value
              });
              cleanObj[mappedField] = 0;
            } else {
              cleanObj[mappedField] = numericValue;
            }
          }
        } else if (mappedField === 'IsClubCharges') {
          const parsedBoolean = oGbThis.parseExcelBoolean(value);
          if (parsedBoolean === null) {
            issues.push({
              row: excelRow,
              column: 'IsClubCharges',
              message: 'Use blank, Yes/No, True/False, or 1/0.',
              value
            });
            cleanObj[mappedField] = false;
          } else {
            cleanObj[mappedField] = parsedBoolean;
          }
        } else {
          cleanObj[mappedField] = value;
        }
      });

      Object.keys(requiredFields).forEach(field => {
        if (availableHeaders.has(field) && !rowFields.has(field)) {
          issues.push({ row: excelRow, column: requiredFields[field], message: 'Required value is missing.' });
        }
      });

      if (Number(cleanObj.RateAmount) <= 0) {
        issues.push({ row: excelRow, column: 'Amount', message: 'Amount must be greater than 0.', value: cleanObj.RateAmount });
      }
      if (Number(cleanObj.UnitEnd) <= Number(cleanObj.UnitStart)) {
        issues.push({
          row: excelRow,
          column: 'Unit End Value',
          message: 'Unit End Value must be greater than Unit Start Value.',
          value: cleanObj.UnitEnd
        });
      }
      if (oGbThis.oDataEntity?.salescontracthead?.KmSlab) {
        if (Number(cleanObj.ToKm) <= Number(cleanObj.FromKm)) {
          issues.push({
            row: excelRow,
            column: 'To Km',
            message: 'To Km must be greater than From Km when Km Slab is enabled.',
            value: cleanObj.ToKm
          });
        }
      }

      // SQL ignores this field, but it keeps the original Excel row available in backend logs/errors.
      cleanObj.ExcelRowNumber = excelRow;
      cleanObj.ExcelSheetName = oGbThis.excelImportSheetName;
      return cleanObj;
    });

    return { data, issues };
  }

  normalizeExcelHeader(header: any): string {
    return String(header ?? '').replace(/^\uFEFF/, '').trim().replace(/[\s_-]+/g, '').toLowerCase();
  }

  isBlankExcelValue(value: any): boolean {
    return value === null || value === undefined || (typeof value === 'string' && value.trim() === '');
  }

  parseExcelBoolean(value: any): boolean | null {
    if (oGbThis.isBlankExcelValue(value)) return false;
    if (value === true || value === 1) return true;
    if (value === false || value === 0) return false;
    const normalized = String(value).trim().toLowerCase();
    if (['true', 'yes', 'y', '1'].includes(normalized)) return true;
    if (['false', 'no', 'n', '0'].includes(normalized)) return false;
    return null;
  }

  handleExcelImportResponse(oApiResponse: any, fileName: string, input: HTMLInputElement): void {
    try {
      if (!oApiResponse || Number(oApiResponse.Result) !== 1) {
        const backendMessage = oGbThis.extractBackendError(oApiResponse);
        oGbThis.showExcelImportFailure(
          `${fileName}, worksheet ${oGbThis.excelImportSheetName}, was rejected by the backend. ${backendMessage}`,
          input
        );
        return;
      }

      const rawResult = oApiResponse.DataOutPackets?.ResultData;
      if (rawResult === undefined || rawResult === null || rawResult === '') {
        throw new Error('The backend reported success but did not return ResultData.');
      }

      const parsed = typeof rawResult === 'string' ? JSON.parse(rawResult) : rawResult;
      oGbThis.uploadedResultData = Array.isArray(parsed) ? parsed : parsed?.data;
      if (!Array.isArray(oGbThis.uploadedResultData)) {
        throw new Error('ResultData is not an array.');
      }
      if (!oGbThis.uploadedResultData.length) {
        oGbThis.excelImportSummary = `No rows from ${fileName} matched backend data.`;
        ManageMsgPanel.showScreenMessage(MsgType.Warning, oGbThis.excelImportSummary, 'detail');
        oGbThis.finishExcelImport(input);
        return;
      }

      if (!Array.isArray(oGbThis.oDataEntity.salescontractDetail)) {
        oGbThis.oDataEntity.salescontractDetail = [];
      }
      const unreturnedRows = oGbThis.findUnreturnedExcelRows(oGbThis.Jsondata, oGbThis.uploadedResultData);
      const mappingValidation = oGbThis.validateBackendMappedRows(oGbThis.uploadedResultData);
      const existingDetailValidation = oGbThis.validateImportedRowsAgainstExistingDetails(
        mappingValidation.validRows
      );
      oGbThis.uploadedResultData = existingDetailValidation.validRows;
      oGbThis.excelImportIssues = [
        ...unreturnedRows,
        ...mappingValidation.issues,
        ...existingDetailValidation.issues
      ];
      const firstImportedIndex = oGbThis.oDataEntity.salescontractDetail.length;
      const importedRecords = oGbThis.uploadedResultData.map((record: any, index: number) => ({
        RowId: firstImportedIndex + 1 + index,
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
        IsClubCharges: record.IsClubCharges === true || record.IsClubCharges === 1,
        ImportExcelRow: Number(record.ExcelRowNumber) || 0,
        ImportExcelSheet: record.ExcelSheetName || oGbThis.excelImportSheetName,
        DataState: { DBAction: 0, Filtered: false, Valid: true }
      }));

      oGbThis.oDataEntity.salescontractDetail.push(...importedRecords);
      oGbThis.detailRowData = [...oGbThis.oDataEntity.salescontractDetail];
      oGbThis.getSalesContractListData();
      if (oGbThis.detailGrid?.api) {
        oGbThis.detailGrid.api.setRowData(oGbThis.detailRowData);
        oGbThis.detailGrid.api.ensureIndexVisible(firstImportedIndex, 'top');
      }

      const sourceDescription = `${fileName}, worksheet ${oGbThis.excelImportSheetName}`;
      if (oGbThis.excelImportIssues.length) {
        const rejectedRecordCount = new Set(
          oGbThis.excelImportIssues
            .map(issue => Number(issue.row))
            .filter(row => Number.isFinite(row) && row > 0)
        ).size;
        oGbThis.excelImportSummary = `${importedRecords.length} of ${oGbThis.excelImportSourceRowCount} row(s) imported from ${sourceDescription}. ${rejectedRecordCount} record(s) were rejected with ${oGbThis.excelImportIssues.length} issue(s); see every affected worksheet row below.`;
        ManageMsgPanel.showScreenMessage(MsgType.Warning, oGbThis.excelImportSummary, 'detail');
      } else {
        oGbThis.excelImportSummary = `${importedRecords.length} row(s) imported from ${sourceDescription} and added below the existing details.`;
        ManageMsgPanel.showScreenMessage(MsgType.Info, oGbThis.excelImportSummary, 'detail');
      }
      oGbThis.finishExcelImport(input);
    } catch (error) {
      console.error('Failed to process Excel import response:', error, oApiResponse);
      oGbThis.showExcelImportFailure(
        `${fileName} could not be added to the grid: ${oGbThis.getErrorText(error)}`,
        input
      );
    }
  }

  validateBackendMappedRows(backendRows: any[]): {
    validRows: any[];
    issues: Array<{ row: number; column: string; message: string; value?: any }>;
  } {
    const issues: Array<{ row: number; column: string; message: string; value?: any }> = [];
    const validRows: any[] = [];
    const mappings = [
      { code: 'GeoScope_Code', text: 'GeoScope_Text', column: 'Geo Scope', master: 'Contract Geography' },
      { code: 'FromLocation_Code', text: 'FromLocation_Text', column: 'From Location', master: 'location master for the selected Geo Scope' },
      { code: 'ToLocation_Code', text: 'ToLocation_Text', column: 'To Location', master: 'location master for the selected Geo Scope' },
      { code: 'TransportMode_Code', text: 'TransportMode_Text', column: 'Transport Mode', master: 'Transport Mode' },
      { code: 'ChargeHead_Code', text: 'ChargeHead_Text', column: 'Charge Head', master: 'LR Charge Template' },
      { code: 'ChargeUnit_Code', text: 'ChargeUnit_Text', column: 'Unit', master: 'Unit' },
      { code: 'ChargeType_Code', text: 'ChargeType_Text', column: 'Charge Type', master: 'Charge Apply' }
    ];
    const optionalMappings = [
      { code: 'Item_Code', text: 'Item_Text', column: 'Item', master: 'Item Master' },
      { code: 'LrType_Code', text: 'LrType_Text', column: 'Lr Type', master: 'LR Type' },
      { code: 'PkgType_Code', text: 'PkgType_Text', column: 'Pkg Type', master: 'Packaging Type' },
      { code: 'VehicleType_Code', text: 'VehicleType_Text', column: 'Vehicle Type', master: 'Vehicle Type' },
      { code: 'Consignor_Code', text: 'Consignor_Text', column: 'Consignor', master: 'Customer Master' },
      { code: 'Consignee_Code', text: 'Consignee_Text', column: 'Consignee', master: 'Customer Master' }
    ];

    backendRows.forEach(record => {
      const excelRow = Number(record.ExcelRowNumber) || oGbThis.findSourceExcelRow(record);
      let isValid = true;

      mappings.forEach(mapping => {
        const code = Number(record[mapping.code]);
        if (!Number.isFinite(code) || code <= 0) {
          isValid = false;
          const side: 'from' | 'to' | null = mapping.column === 'From Location'
            ? 'from'
            : mapping.column === 'To Location' ? 'to' : null;
          const master = side && oGbThis.shouldFilterLocationByParty(side, record)
            /* Case-insensitive: the scope names are not consistently cased - Airport_to_City_zone
               has a lower case "zone" - and an exact match would mislabel it as a Zone master. */
            ? `the selected Party's ${/city_?zone/i.test(String(record.GeoScope_Text || '')) ? 'City Zone' : 'Zone'} master`
            : mapping.master;
          const correction = side && oGbThis.shouldFilterLocationByParty(side, record)
            ? 'Create/correct the Party location mapping, then import again.'
            : 'Create/correct the master value, then import again.';
          issues.push({
            row: excelRow,
            column: mapping.column,
            message: `${mapping.column} "${record[mapping.text] || ''}" was not found in ${master}. ${correction}`,
            value: record[mapping.text]
          });
        }
      });

      optionalMappings.forEach(mapping => {
        const text = String(record[mapping.text] ?? '').trim();
        const code = Number(record[mapping.code]);
        if (text && (!Number.isFinite(code) || code <= 0)) {
          isValid = false;
          issues.push({
            row: excelRow,
            column: mapping.column,
            message: `${mapping.column} "${text}" was not found in ${mapping.master}. Create/correct the master value, then import again.`,
            value: text
          });
        }
      });

      if (isValid) validRows.push(record);
    });

    return { validRows, issues };
  }

  validateImportedRowsAgainstExistingDetails(backendRows: any[]): {
    validRows: any[];
    issues: Array<{ row: number; column: string; message: string; value?: any }>;
  } {
    const issues: Array<{ row: number; column: string; message: string; value?: any }> = [];
    const validRows: any[] = [];
    const existingEntries: Array<{ record: any; isBackend: boolean; label: string }> = [];
    const currentDetails = oGbThis.oDataEntity?.salescontractDetail || [];

    currentDetails.forEach((record: any, index: number) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
        existingEntries.push({
          record,
          isBackend: false,
          label: oGbThis.getExistingDetailLabel(record, index)
        });
      }
    });

    backendRows.forEach((record: any) => {
      const excelRow = Number(record.ExcelRowNumber) || oGbThis.findSourceExcelRow(record);
      const backendExistingRowId = Number(record.ExistingDetailRowId) || 0;
      if (backendExistingRowId > 0) {
        const unitStart = Number(record.UnitStart);
        const unitEnd = Number(record.UnitEnd);
        const existingStart = Number(record.ExistingUnitStart);
        const existingEnd = Number(record.ExistingUnitEnd);
        const isSameRange = unitStart === existingStart && unitEnd === existingEnd;
        issues.push({
          row: excelRow,
          column: 'Existing contract detail',
          message: isSameRange
            ? `This record already exists as DB detail row ${backendExistingRowId}; it was not imported again.`
            : `Range ${unitStart}-${unitEnd} overlaps DB detail row ${backendExistingRowId} range ${existingStart}-${existingEnd}; it was not imported.`,
          value: `${record.FromLocation_Text || ''} to ${record.ToLocation_Text || ''}, ${record.ChargeHead_Text || ''}`
        });
        return;
      }

      const exactKey = oGbThis.getMappedDetailBusinessKey(record, true);
      const semanticExactKey = oGbThis.getSemanticDetailBusinessKey(record, true);
      const configurationKey = oGbThis.getMappedConfigurationKey(record, true);
      const semanticConfigurationKey = oGbThis.getSemanticConfigurationKey(record, true);
      const unitStart = Number(record.UnitStart);
      const unitEnd = Number(record.UnitEnd);

      let conflict = existingEntries.find(entry =>
        oGbThis.getMappedDetailBusinessKey(entry.record, entry.isBackend) === exactKey ||
        oGbThis.getSemanticDetailBusinessKey(entry.record, entry.isBackend) === semanticExactKey
      );
      let conflictType = 'duplicate';

      if (!conflict && Number.isFinite(unitStart) && Number.isFinite(unitEnd)) {
        conflict = existingEntries.find(entry => {
          const hasSameConfiguration =
            oGbThis.getMappedConfigurationKey(entry.record, entry.isBackend) === configurationKey ||
            oGbThis.getSemanticConfigurationKey(entry.record, entry.isBackend) === semanticConfigurationKey;
          if (!hasSameConfiguration) {
            return false;
          }
          const existingStart = Number(entry.record.UnitStart);
          const existingEnd = Number(entry.record.UnitEnd);
          return Number.isFinite(existingStart) && Number.isFinite(existingEnd) &&
            !(existingEnd < unitStart || existingStart > unitEnd);
        });
        conflictType = 'overlap';
      }

      if (conflict) {
        const lane = `${record.FromLocation_Text || ''} to ${record.ToLocation_Text || ''}`;
        const charge = record.ChargeHead_Text || '';
        const existingStart = Number(conflict.record.UnitStart);
        const existingEnd = Number(conflict.record.UnitEnd);
        issues.push({
          row: excelRow,
          column: 'Existing contract detail',
          message: conflictType === 'duplicate'
            ? `This record already exists as ${conflict.label}; it was not imported again.`
            : `Range ${unitStart}-${unitEnd} overlaps ${conflict.label} range ${existingStart}-${existingEnd}; it was not imported.`,
          value: `${lane}, ${charge}`
        });
        return;
      }

      validRows.push(record);
      existingEntries.push({
        record,
        isBackend: true,
        label: `${record.ExcelSheetName || oGbThis.excelImportSheetName || 'Excel'} row ${excelRow}`
      });
    });

    return { validRows, issues };
  }

  getMappedDetailBusinessKey(record: any, isBackendRecord: boolean): string {
    const code = (backendName: string, detailName: string) => Number(
      isBackendRecord ? record[backendName] : record[detailName]?.Code
    ) || 0;
    const number = (field: string) => {
      const parsed = Number(record[field]);
      return Number.isFinite(parsed) ? parsed : 0;
    };

    return JSON.stringify([
      code('GeoScope_Code', 'GeoScope'),
      code('FromLocation_Code', 'FromLocation'),
      code('ToLocation_Code', 'ToLocation'),
      code('TransportMode_Code', 'TransportMode'),
      code('ChargeHead_Code', 'ChargeHead'),
      number('FromKm'), number('ToKm'),
      code('ChargeUnit_Code', 'ChargeUnit'),
      number('UnitStart'), number('UnitEnd'), number('MinimumWeight'),
      code('ChargeType_Code', 'ChargeType'),
      number('RateAmount'), number('MinAmt'),
      code('Item_Code', 'Item'),
      code('LrType_Code', 'LrType'),
      code('PkgType_Code', 'PkgType'),
      code('VehicleType_Code', 'VehicleType'),
      code('Consignor_Code', 'Consignor'),
      code('Consignee_Code', 'Consignee'),
      record.IsClubCharges === true || record.IsClubCharges === 1
    ]);
  }

  getMappedConfigurationKey(record: any, isBackendRecord: boolean): string {
    const code = (backendName: string, detailName: string) => Number(
      isBackendRecord ? record[backendName] : record[detailName]?.Code
    ) || 0;
    return JSON.stringify([
      code('GeoScope_Code', 'GeoScope'),
      code('FromLocation_Code', 'FromLocation'),
      code('ToLocation_Code', 'ToLocation'),
      code('TransportMode_Code', 'TransportMode'),
      code('ChargeHead_Code', 'ChargeHead'),
      code('Consignor_Code', 'Consignor'),
      code('Consignee_Code', 'Consignee'),
      code('PkgType_Code', 'PkgType'),
      code('Item_Code', 'Item'),
      code('VehicleType_Code', 'VehicleType'),
      code('LrType_Code', 'LrType')
    ]);
  }

  getSemanticDetailBusinessKey(record: any, isBackendRecord: boolean): string {
    const text = (backendName: string, detailName: string) => oGbThis.normalizeImportKeyText(
      isBackendRecord ? record[backendName] : record[detailName]?.Text
    );
    const number = (field: string) => {
      const parsed = Number(record[field]);
      return Number.isFinite(parsed) ? parsed : 0;
    };
    const isClubCharges = ['true', '1', 'yes'].includes(
      String(record.IsClubCharges ?? '').trim().toLowerCase()
    ) || record.IsClubCharges === true || record.IsClubCharges === 1;

    return JSON.stringify([
      text('GeoScope_Text', 'GeoScope'),
      text('FromLocation_Text', 'FromLocation'),
      text('ToLocation_Text', 'ToLocation'),
      text('TransportMode_Text', 'TransportMode'),
      text('ChargeHead_Text', 'ChargeHead'),
      number('FromKm'), number('ToKm'),
      text('ChargeUnit_Text', 'ChargeUnit'),
      number('UnitStart'), number('UnitEnd'), number('MinimumWeight'),
      text('ChargeType_Text', 'ChargeType'),
      number('RateAmount'), number('MinAmt'),
      text('Item_Text', 'Item'),
      text('LrType_Text', 'LrType'),
      text('PkgType_Text', 'PkgType'),
      text('VehicleType_Text', 'VehicleType'),
      text('Consignor_Text', 'Consignor'),
      text('Consignee_Text', 'Consignee'),
      isClubCharges
    ]);
  }

  getSemanticConfigurationKey(record: any, isBackendRecord: boolean): string {
    const text = (backendName: string, detailName: string) => oGbThis.normalizeImportKeyText(
      isBackendRecord ? record[backendName] : record[detailName]?.Text
    );
    return JSON.stringify([
      text('GeoScope_Text', 'GeoScope'),
      text('FromLocation_Text', 'FromLocation'),
      text('ToLocation_Text', 'ToLocation'),
      text('TransportMode_Text', 'TransportMode'),
      text('ChargeHead_Text', 'ChargeHead'),
      text('Consignor_Text', 'Consignor'),
      text('Consignee_Text', 'Consignee'),
      text('PkgType_Text', 'PkgType'),
      text('Item_Text', 'Item'),
      text('VehicleType_Text', 'VehicleType'),
      text('LrType_Text', 'LrType')
    ]);
  }

  normalizeImportKeyText(value: any): string {
    // Import refs use values such as City_Zone_To_City_Zone, while edit-mode
    // records load display text such as City Zone To City Zone.
    return String(value ?? '').trim().replace(/[\s_-]+/g, '').toLowerCase();
  }

  getExistingDetailLabel(record: any, detailIndex: number): string {
    if (record.ImportExcelRow) {
      return `${record.ImportExcelSheet || 'Excel'} row ${record.ImportExcelRow}`;
    }
    if (Number(record?.RowId) > 0 && Number(record?.DataState?.DBAction) !== 0) {
      return `DB detail row ${record.RowId}`;
    }
    return `detail row ${detailIndex + 1}`;
  }

  exportExcelImportIssues(): void {
    if (!oGbThis.excelImportIssues.length) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'There are no import errors to export.', 'detail');
      return;
    }

    const exportRows = oGbThis.excelImportIssues.map((issue: any, index: number) => ({
      'Error No.': index + 1,
      'Source File': oGbThis.excelImportFileName || '',
      'Worksheet': oGbThis.excelImportSheetName || '',
      'Excel Row': Number(issue.row) > 0 ? Number(issue.row) : '',
      'Column / Source': issue.column || '',
      'Error': issue.message || '',
      'Value': issue.value === undefined || issue.value === null ? '' : issue.value
    }));
    const sourceName = String(oGbThis.excelImportFileName || 'sales-contract')
      .replace(/\.[^.]+$/, '')
      .replace(/[^a-z0-9_-]+/gi, '-');

    try {
      oGbThis.oRafaiMimetypeHandlar.exportToExcel(
        exportRows,
        `${sourceName}-import-errors.xlsx`,
        'Import Errors'
      );
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        `${exportRows.length} import error(s) exported to Excel.`,
        'detail'
      );
    } catch (error) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Unable to export import errors: ${oGbThis.getErrorText(error)}`,
        'detail'
      );
    }
  }

  findSourceExcelRow(backendRecord: any): number {
    const backendKey = oGbThis.getExcelImportBusinessKey(backendRecord, true);
    const sourceRecord = oGbThis.Jsondata.find((record: any) =>
      oGbThis.getExcelImportBusinessKey(record, false) === backendKey
    );
    return Number(sourceRecord?.ExcelRowNumber) || 0;
  }

  findUnreturnedExcelRows(
    sourceRows: any[],
    backendRows: any[]
  ): Array<{ row: number; column: string; message: string; value?: any }> {
    const returnedCounts = new Map<string, number>();
    backendRows.forEach(record => {
      const key = oGbThis.getExcelImportBusinessKey(record, true);
      returnedCounts.set(key, (returnedCounts.get(key) || 0) + 1);
    });

    const issues: Array<{ row: number; column: string; message: string; value?: any }> = [];
    const firstSourceRowByKey = new Map<string, number>();
    sourceRows.forEach(record => {
      const key = oGbThis.getExcelImportBusinessKey(record, false);
      const excelRow = Number(record.ExcelRowNumber) || 0;
      const firstMatchingRow = firstSourceRowByKey.get(key);
      if (firstMatchingRow === undefined) firstSourceRowByKey.set(key, excelRow);
      const remaining = returnedCounts.get(key) || 0;
      if (remaining > 0) {
        returnedCounts.set(key, remaining - 1);
      } else {
        issues.push({
          row: excelRow,
          column: oGbThis.excelImportSheetName || 'Worksheet',
          message: firstMatchingRow !== undefined
            ? `Duplicate of Excel row ${firstMatchingRow}; the backend DISTINCT rule returned one copy.`
            : 'This record was not returned by the backend. The record was rejected or did not match the returned data.',
          value: `${record.FromLocation || ''} to ${record.ToLocation || ''}, ${record.ChargeHead || ''}`
        });
      }
    });
    return issues;
  }

  getExcelImportBusinessKey(record: any, isBackendRecord: boolean): string {
    const text = (value: any) => String(value ?? '').trim().toLowerCase();
    const number = (value: any) => {
      const parsed = Number(value);
      return Number.isFinite(parsed) ? parsed : 0;
    };
    const value = (inputName: string, outputName?: string) =>
      isBackendRecord ? record[outputName || inputName] : record[inputName];

    return JSON.stringify([
      text(value('GeoScope', 'GeoScope_Text')),
      text(value('FromLocation', 'FromLocation_Text')),
      text(value('ToLocation', 'ToLocation_Text')),
      text(value('TransportMode', 'TransportMode_Text')),
      text(value('ChargeHead', 'ChargeHead_Text')),
      number(value('FromKm')),
      number(value('ToKm')),
      text(value('ChargeUnit', 'ChargeUnit_Text')),
      number(value('UnitStart')),
      number(value('UnitEnd')),
      number(value('MinimumWeight')),
      text(value('ChargeType', 'ChargeType_Text')),
      number(value('RateAmount')),
      number(value('MinAmt')),
      text(value('Item', 'Item_Text')),
      text(value('LrType', 'LrType_Text')),
      text(value('PkgType', 'PkgType_Text')),
      text(value('VehicleType', 'VehicleType_Text')),
      text(value('Consignor', 'Consignor_Text')),
      text(value('Consignee', 'Consignee_Text')),
      !!value('IsClubCharges')
    ]);
  }

  extractBackendError(response: any): string {
    const candidates: any[] = [
      response?.ErrorMsg,
      response?.error?.message,
      response?.error,
      response?.Message,
      response?.message
    ];
    const packets = response?.DataOutPackets;
    if (packets && typeof packets === 'object') {
      Object.keys(packets).forEach(key => {
        if (/error|exception|excelimport/i.test(key)) candidates.push(packets[key]);
      });
    }
    for (const candidate of candidates) {
      const message = oGbThis.getErrorText(candidate, false);
      if (message) return message;
    }
    return 'No error detail was returned. Check the backend/API log for the ExcelImport request.';
  }

  getErrorText(error: any, useFallback: boolean = true): string {
    if (error === null || error === undefined) return useFallback ? 'Unknown error.' : '';
    if (typeof error === 'string') return error.trim();
    if (error instanceof Error) return error.message;
    if (error?.message) return String(error.message);
    try {
      const text = JSON.stringify(error);
      return text === '{}' && !useFallback ? '' : text;
    } catch {
      return useFallback ? 'Unknown error.' : '';
    }
  }

  showExcelImportFailure(message: string, input: HTMLInputElement, addBackendIssue: boolean = true): void {
    oGbThis.excelImportSummary = message;
    if (addBackendIssue && !oGbThis.excelImportIssues.length) {
      oGbThis.excelImportIssues = [{
        row: 0,
        column: 'Backend/API',
        message: `${message} The backend response did not identify a specific Excel row.`
      }];
    }
    ManageMsgPanel.showScreenMessage(MsgType.Error, message, 'detail');
    oGbThis.finishExcelImport(input);
  }

  finishExcelImport(input?: HTMLInputElement): void {
    oGbThis.isExcelImporting = false;
    if (input) input.value = '';
    oGbThis.cdr.detectChanges();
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
      "oGbThis.isSelfContractSelected()"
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

    const isSelf = oGbThis.isSelfContractSelected();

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

      oGbThis.clearPartyFilteredDraftLocations();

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