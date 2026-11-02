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
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { ChangeDetectorRef } from '@angular/core';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_FRANCHISECONTRACT';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let oGbFranchiseContractEnableDisableMatrix: any = {};

@Component({
  selector: 'app-franchisecontractentry',
  templateUrl: './franchisecontractentry.component.html',
  styleUrls: ['./franchisecontractentry.component.css']
})
export class FranchisecontractentryComponent implements OnInit {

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
    private cdr: ChangeDetectorRef
  ) { }

  @ViewChildren('Customer,Consignor,Consignee,ChargeHead,FromLocation,ToLocation', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  //ISVarSelfContract: boolean = false;
  _uiFlag: boolean = false;
  oDataEntity: any = {};
  oFranchiseContractDetailEmptyRecord: any = {};
  sFranchiseContractDetailEmptyRecord: string = '';
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  nComboSetupStage: number = 0;
  oAppVariables: any = {};
  oAppDataLists: any = {};
  uploadedResultData: any[] = [];
  Jsondata: any[] = [];
  sSelectedFileName: string = '';
  lPageDataLoaded: Promise<boolean>;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 130,
  };

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.getEntryPageData();
      // oGbThis.getSalesContractListData();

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
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.franchisecontracthead)) {
      sLoadMsg = "Please enter data to create new Franchise Contract entry";
    } else if (oGbThis.oDataEntity.franchisecontracthead.IsDisableModify) {
      sLoadMsg = "Selected Franchise Contract entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Franchise Contract entry loaded as open, data can be modified and saved";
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
        oGbThis.oFranchiseContractDetailEmptyRecord.ChargeHead.Code = aSelectedRecords[0].Code;
        oGbThis.oFranchiseContractDetailEmptyRecord.ChargeHead.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectFromLocationSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.FromLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oFranchiseContractDetailEmptyRecord.FromLocation.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectToLocationSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.ToLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oFranchiseContractDetailEmptyRecord.ToLocation.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectConsignorSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oFranchiseContractDetailEmptyRecord.Consignor.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectCommonConsignee':
        oGbThis.oFranchiseContractDetailEmptyRecord.Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oFranchiseContractDetailEmptyRecord.Consignee.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectCustomerFranchise':
        oGbThis.oDataEntity.franchisecontracthead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.franchisecontracthead.Customer.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      default:
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectCustomerFranchise':
        oGbThis.oDataEntity.franchisecontracthead.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'SelectFromLocationSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.FromLocation = oEmptyFk;
        sFieldName = 'FromLocation';
        break;
      case 'SelectToLocationSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.ToLocation = oEmptyFk;
        sFieldName = 'ToLocation';
        break;
      case 'SelectChargeHeadSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.ChargeHead = oEmptyFk;
        sFieldName = 'ChargeHead';
        break;
      case 'SelectConsignorSalesContract':
        oGbThis.oFranchiseContractDetailEmptyRecord.Consignor = oEmptyFk;
        sFieldName = 'Consignor';
        break;
      case 'SelectCommonConsignee':
        oGbThis.oFranchiseContractDetailEmptyRecord.Consignee = oEmptyFk;
        sFieldName = 'Consignee';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectCustomerFranchise':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectConsignorSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectCommonConsignee':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectChargeHeadSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectFromLocationSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sGeoScope'] = oGbThis.oFranchiseContractDetailEmptyRecord.GeoScope.Text || '';
        break;
      case 'SelectToLocationSalesContract':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sGeoScope'] = oGbThis.oFranchiseContractDetailEmptyRecord.GeoScope.Text || '';
        break;
      default:
    }
    return oSearchDataSpec;
  }

  getEntryPageData(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsgDetail: string = '';
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "CONTRACT_STATUS,TRANSPORT_MODE,CONTRACT_GEOGRAPHY,CONTRACT_CHARGE_APPLY,GEN_UNITS,FRANCHISE_ENTRY",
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
      console.log("Data Entity:-", oGbThis.oDataEntity);
      if (oGbThis.oDataEntity.franchisecontracthead.IsSelfContract == null) {
        oGbThis.oDataEntity.franchisecontracthead.IsSelfContract = false;
      }
      console.log("📌 Calling getFranchiseContractListData AFTER DataEntity is loaded");
      oGbThis.getFranchiseContractListData();
      oGbThis.oFranchiseContractDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sFranchiseContractDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oFranchiseContractDetailEmptyRecord)) {
        sLoadMsgDetail = "Please enter data to create new Franchise Contract Detail entry";
      } else if (oGbThis.oDataEntity.franchisecontractDetail.IsDisableModify) {
        sLoadMsgDetail = "Selected Franchise Contract Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsgDetail, 'detail');

      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.franchisecontracthead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.franchisecontracthead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.franchisecontracthead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.franchisecontracthead.CreatedByBranch.Text = oGbThis.oLogisticSessionData.LoginBranch.Text;
      } else {
        oGbThis.oDataEntity.franchisecontracthead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      }
      oGbThis.lPageDataLoadCompleted = true;
    });
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.franchisecontracthead);
    //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.LrDetails);
  }

  getFranchiseContractListData(): void {

    console.log("📌 getFranchiseContractListData() CALLED");

    if (!oGbThis.oDataEntity?.franchisecontracthead) {
      console.error("❌ franchisecontractDetail missing");
      return;
    }

    const result = oGbThis.oDataEntity.franchisecontractDetail || [];
    oGbThis.rowData = result;

    console.log("result =", result);

    if (!result.length) return;

    // 👉 SKIP THESE COLUMNS
    const excludeFields = ['RowId', 'ParentRowId', 'DataState'];

    // 👉 Define custom sequence and rename mapping
    const columnOrderMap: any = {
      GeoScope: "Geo Scope",
      FromLocation: "From Location",
      ToLocation: "To Location",
      TransportMode: "Transport Mode",
      ChargeHead: "Charge Head",
      FromKm: "From Km",
      ToKm: "To Km",
      ChargeUnit: "Unit",
      UnitStart: "Unit Start Value",
      UnitEnd: "Unit End Value",
      ChargeType: "Charge Apply",
      RateAmount: "Amount",
      MinimumWeight: "Minimum Weight",
      Consignor: "Consignor",
      Consignee: "Consignee"
    };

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
      "ChargeType",
      "RateAmount",
      "MinimumWeight",
      "Consignor",
      "Consignee"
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
    oGbThis.columnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 90,
        minWidth: 90,
        maxWidth: 110,
        filter: false,
        sortable: false,
        floatingFilter: false,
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
            oGbThis.onEditDetail(params.data.RowId);
            return;
          }

          // DELETE BUTTON CLICKED
          if (target.classList.contains('delete-btn')) {
            console.log("🗑 Delete clicked RowId =", params.data.RowId);
            oGbThis.deletedetailrecord(params.data.RowId);
            return;
          }

        }

      },
      ...dynamicCols
    ];

    // 👉 Auto-size columns
    setTimeout(() => {
      const cols = oGbThis.agGrid?.columnApi?.getAllColumns()
        ?.map(c => c.getColId()) || [];

      if (cols.length) {
        oGbThis.agGrid.columnApi.autoSizeColumns(cols, false);
      }
    }, 200);

    console.log("Final columnDefs =", oGbThis.columnDefs);
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  clearGridFilters(): void {
    if (!oGbThis.agGrid?.api) return;

    oGbThis.agGrid.api.setFilterModel(null);
    oGbThis.agGrid.api.onFilterChanged();
  }

  exportGridCsv(): void {
    if (!oGbThis.agGrid?.api) return;

    const aColumnKeys: string[] = oGbThis.columnDefs
      .filter(oColumn => oColumn.field && oColumn.field !== 'edit')
      .map(oColumn => oColumn.field as string);

    oGbThis.agGrid.api.exportDataAsCsv({
      fileName: 'FranchiseContractLanes.csv',
      columnKeys: aColumnKeys
    });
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
          (option) => option.Code === oGbThis.oFranchiseContractDetailEmptyRecord.TransportMode.Code
        );
        if (transportmodeOption) {
          oGbThis.oFranchiseContractDetailEmptyRecord.TransportMode.Text = transportmodeOption.Text;
        }
        console.log('transport mode', oGbThis.oFranchiseContractDetailEmptyRecord.TransportMode.Code, oGbThis.oFranchiseContractDetailEmptyRecord.TransportMode.Text);
        break;

      case 'CONTRACT_GEOGRAPHY':
        const CONTRACT_GEOGRAPHY = oGbThis.oAppDataLists.CONTRACT_GEOGRAPHY.find(
          (option) => option.Code === oGbThis.oFranchiseContractDetailEmptyRecord.GeoScope.Code
        );
        if (CONTRACT_GEOGRAPHY) {
          oGbThis.oFranchiseContractDetailEmptyRecord.GeoScope.Text = CONTRACT_GEOGRAPHY.Text;
        }
        console.log('payment mode type', oGbThis.oFranchiseContractDetailEmptyRecord.GeoScope.Code, oGbThis.oFranchiseContractDetailEmptyRecord.GeoScope.Text);
        break;

      case 'CONTRACT_CHARGE_APPLY':
        const CONTRACT_CHARGE_APPLY = oGbThis.oAppDataLists.CONTRACT_CHARGE_APPLY.find(
          (option) => option.Code === oGbThis.oFranchiseContractDetailEmptyRecord.ChargeType.Code
        );
        if (CONTRACT_CHARGE_APPLY) {
          oGbThis.oFranchiseContractDetailEmptyRecord.ChargeType.Text = CONTRACT_CHARGE_APPLY.Text;
        }
        console.log('charge type', oGbThis.oFranchiseContractDetailEmptyRecord.ChargeType.Code, oGbThis.oFranchiseContractDetailEmptyRecord.ChargeType.Text);
        break;

      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option) => option.Code === oGbThis.oFranchiseContractDetailEmptyRecord.ChargeUnit.Code
        );
        if (GEN_UNITS) {
          oGbThis.oFranchiseContractDetailEmptyRecord.ChargeUnit.Text = GEN_UNITS.Text;
        }
        console.log('charge unit type', oGbThis.oFranchiseContractDetailEmptyRecord.ChargeUnit.Code, oGbThis.oFranchiseContractDetailEmptyRecord.ChargeUnit.Text);
        break;

      case 'CONTRACT_STATUS':
        const CONTRACT_STATUS = oGbThis.oAppDataLists.CONTRACT_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.franchisecontracthead.Status.Code
        );
        if (CONTRACT_STATUS) {
          oGbThis.oDataEntity.franchisecontracthead.Status.Text = CONTRACT_STATUS.Text;
        }
        console.log('Status', oGbThis.oDataEntity.franchisecontracthead.Status.Code, oGbThis.oDataEntity.franchisecontracthead.Status.Text);
        break;
      case 'FRANCHISE_ENTRY':
        const FRANCHISE_ENTRY = oGbThis.oAppDataLists.FRANCHISE_ENTRY.find(
          (option) => option.Code === oGbThis.oDataEntity.franchisecontracthead.FranchiseType.Code
        );
        if (FRANCHISE_ENTRY) {
          oGbThis.oDataEntity.franchisecontracthead.FranchiseType.Text = FRANCHISE_ENTRY.Text;
        }
        console.log('FranchiseType', oGbThis.oDataEntity.franchisecontracthead.FranchiseType.Code, oGbThis.oDataEntity.franchisecontracthead.FranchiseType.Text);
        break;
    }
  }

  onClickBackToFranchiseContractViewList(oEvent: any) {
    let sRoutePath: string = "FranchiseContractList";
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

    const existingIndex = oGbThis.oDataEntity.franchisecontractDetail.findIndex(
      (record) => record.RowId === oGbThis.oFranchiseContractDetailEmptyRecord.RowId
    );

    // const detail = oGbThis.oAdditionalchargeDetailEmptyRecord;

    if (existingIndex === -1) {
      const newRecord = { ...oGbThis.oFranchiseContractDetailEmptyRecord };
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.franchisecontractDetail.length + 1;
      if (newRecord.DataState) {
        newRecord.DataState = { DBAction: 0, Filtered: false, Valid: true }; // 1 = Active / Insert
      }
      console.log('newRecord', newRecord);
      oGbThis.oDataEntity.franchisecontractDetail.push(newRecord);
      console.log('oGbThis.oDataEntity.franchisecontractDetail', oGbThis.oDataEntity.franchisecontractDetail);
    } else {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oFranchiseContractDetailEmptyRecord);
      oGbThis.oDataEntity.franchisecontractDetail[existingIndex] = { ...oGbThis.oFranchiseContractDetailEmptyRecord };
      console.log('Record updated', oGbThis.oDataEntity.franchisecontractDetail[existingIndex]);
    }
    if (oGbThis.agGrid?.api) {
      oGbThis.agGrid.api.setRowData(oGbThis.oDataEntity.franchisecontractDetail);
    } else {
      oGbThis.rowData = [...oGbThis.oDataEntity.franchisecontractDetail];
    }
    oGbThis.getFranchiseContractListData();
    console.log('🔄 Grid refreshed');
    oGbThis.oFranchiseContractDetailEmptyRecord = JSON.parse(oGbThis.sFranchiseContractDetailEmptyRecord);
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oFranchiseContractDetailEmptyRecord,
      'FromLocation',
      'FromLocation'
    );

    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oFranchiseContractDetailEmptyRecord,
      'ToLocation',
      'ToLocation'
    );
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oFranchiseContractDetailEmptyRecord,
      'ChargeHead',
      'ChargeHead'
    );
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oFranchiseContractDetailEmptyRecord,
      'Consignor',
      'Consignor'
    );
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oFranchiseContractDetailEmptyRecord,
      'Consignee',
      'Consignee'
    );
  }

  validateDetailRecord(): string {
    const record = oGbThis.oFranchiseContractDetailEmptyRecord;
    const requiredFields = [
      { value: record?.GeoScope?.Text, name: 'GeoScope' },
      { value: record?.FromLocation?.Text, name: 'From Location' },
      { value: record?.ToLocation?.Text, name: 'To Location' },
      { value: record?.TransportMode?.Text, name: 'Transport Mode' },
      { value: record?.ChargeHead?.Text, name: 'ChargeHead' },
      { value: record?.FromKm, name: 'From Km' },
      { value: record?.ToKm, name: 'To Km' },
      { value: record?.ChargeUnit.Text, name: 'Unit' },
      { value: record?.UnitStart, name: 'Unit Value Start' },
      { value: record?.UnitEnd, name: 'Unit Value End' },
      { value: record?.ChargeType.Text, name: 'Charge Apply' },
      { value: record?.RateAmount, name: 'Amount' }
    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { value, name } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      }
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
  }

  isSubmitting: boolean = false;
  franchisecontractEntrySave(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    let sUserEntryFranchiseContractEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "saveEntityGraph": sUserEntryFranchiseContractEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.franchisecontracthead)


    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, 'head');
      return;
    }

    if (confirm("Are you sure you want to Save Franchise Contract Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        } else {
          //oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = '/FranchiseContractEntry';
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
                oGbThis.oDataEntity.franchisecontracthead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.franchisecontracthead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.franchisecontracthead.UpdateDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.franchisecontracthead.UpdateDate);
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }

  }

  validateForm(): string {
    // For a self contract the party (Customer) is not mandatory.
    const isSelfContract = oGbThis.oDataEntity?.franchisecontracthead?.IsSelfContract === true
      || oGbThis.oDataEntity?.franchisecontracthead?.IsSelfContract === 1;

    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.franchisecontracthead?.ContractId, name: 'Contract Id' },
      ...(isSelfContract ? [] : [{ textValue: oGbThis.oDataEntity.franchisecontracthead.Customer.Text, codeValue: oGbThis.oDataEntity.franchisecontracthead.Customer.Code, name: 'Customer' }]),
      { textValue: oGbThis.oDataEntity?.franchisecontracthead?.Description, name: 'Description' },
      { textValue: oGbThis.oDataEntity?.franchisecontracthead?.StartDate, name: 'Start Date' },
      { textValue: oGbThis.oDataEntity?.franchisecontracthead?.EndDate, name: 'End Date' },
    ];
    // for (const field of requiredFields) {
    //   const { textValue, codeValue, name } = field;

    //   // Check for empty or invalid text fields
    //   if (textValue === null) {
    //     return name; // Return the first invalid text field name
    //   }

    //   // Check for invalid code fields (e.g., -1 or 0)
    //   if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
    //     return name; // Return the first invalid code field name
    //   }
    // }
    // return null;
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;
      if (textValue === null || textValue.trim() === '') {
        return name;
      }
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name;
      }
    }
    if (oGbThis.oDataEntity?.franchisecontracthead?.Remarks && oGbThis.oDataEntity.franchisecontracthead.Remarks.length > 500) {
      return 'Special Remarks';
    }

    const hasValidRecord = Array.isArray(oGbThis.oDataEntity.franchisecontractDetail) &&
      oGbThis.oDataEntity.franchisecontractDetail.some(record => record.DataState.DBAction !== 3);

    if (!hasValidRecord) {
      return 'At least one valid record is required in the details list.';
    }
    return null;
  }

  onEditDetail(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.franchisecontractDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oFranchiseContractDetailEmptyRecord = { ...recordToEdit };
      if ('IsDisableModify' in recordToEdit) {
        if (recordToEdit.IsDisableModify) {
          sLoadMsg = "Selected Franchise Contract Detail entry is loaded as closed, data can NOT be modified and saved";
        } else {
          sLoadMsg = "Selected Franchise Contract Detail entry loaded as open, data can be modified and saved";
        }
      } else {
        sLoadMsg = "Selected Franchise Contract Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFranchiseContractDetailEmptyRecord, 'Consignor', 'Consignor');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFranchiseContractDetailEmptyRecord, 'Consignee', 'Consignee');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFranchiseContractDetailEmptyRecord, 'ChargeHead', 'ChargeHead');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFranchiseContractDetailEmptyRecord, 'FromLocation', 'FromLocation');
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oFranchiseContractDetailEmptyRecord, 'ToLocation', 'ToLocation');
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }

  onClickGoToFranchiseEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "/FranchiseContractEntry";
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

    const list = oGbThis.oDataEntity.franchisecontractDetail;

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

    this.rowData = [...filtered];

    this.agGrid.api.setRowData(this.rowData);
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
      oGbThis.sSelectedFileName = file.name;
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
                  case "chargeapply":
                    cleanObj["ChargeType"] = cleanValue;
                    break;
                  case "amount":
                    cleanObj["RateAmount"] = Number(cleanValue) || 0;
                    break;
                  case "consignor":
                    cleanObj["Consignor"] = cleanValue;
                    break;
                  case "consignee":
                    cleanObj["Consignee"] = cleanValue;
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

                    // Step 5: Map backend data into salescontractDetail grid
                    oGbThis.uploadedResultData.forEach((record: any, index: number) => {
                      const newRecord = {
                        RowId: oGbThis.oDataEntity.franchisecontractDetail.length + 1 + index,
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
                        ChargeType: { Code: record.ChargeType_Code || 0, Text: record.ChargeType_Text || '' },
                        RateAmount: record.RateAmount || 0,
                        Consignor: { Code: record.Consignor_Code || 0, Text: record.Consignor_Text || '' },
                        Consignee: { Code: record.Consignee_Code || 0, Text: record.Consignee_Text || '' },
                        DataState: { DBAction: 0, Filtered: false, Valid: true }
                      };
                      oGbThis.oDataEntity.franchisecontractDetail.push(newRecord);
                    });
                    if (oGbThis.agGrid?.api) {
                      oGbThis.agGrid.api.setRowData([...oGbThis.oDataEntity.franchisecontractDetail]);
                    } else {
                      oGbThis.rowData = [...oGbThis.oDataEntity.franchisecontractDetail];
                    }
                    oGbThis.getFranchiseContractListData();
                    console.log("✅ Final Grid Data:", oGbThis.oDataEntity.franchisecontractDetail);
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
              const fileInput = document.getElementById("upload") as HTMLInputElement;
              if (fileInput) fileInput.value = "";
              oGbThis.sSelectedFileName = '';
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
    const filePath = 'assets/Templatefile/Franchise_Contract.xlsx', FileName = 'Franchise_Contract.xlsx';
    oGbThis.oRafaiMimetypeHandlar.DownloadTemplatefile(filePath, FileName);
  }

  processFranchiseContractEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;

    const oSpecification = this.oGbFranchiseContractEnableDisableMatrix[sControlId];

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

  finalChange(values: any): void {
    const checked = !!values.currentTarget.checked;
    console.log(checked);

    // keep your existing data field (used on save/DB)
    oGbThis.oDataEntity.franchisecontracthead.IsSelfContract = checked ? 1 : 0;

    // keep the template checkbox binding in sync
    //oGbThis.ISVarSelfContract = checked;

    // force Angular/matrix re-evaluation (toggle dummy UI flag)
    if (typeof oGbThis._uiFlag === 'undefined') {
      oGbThis._uiFlag = false;
    }
    oGbThis._uiFlag = !oGbThis._uiFlag;
  }

  oGbFranchiseContractEnableDisableMatrix = {
    "Customer": new EnableDisableEntry(
      ControlType.TelrikJqCombo,
      "oGbThis.oDataEntity.franchisecontracthead.IsSelfContract === true"
    )
  };

  onIsSelfContractChanged() {
    // When self contract is toggled, clear the party so a stale customer is not saved,
    // and re-evaluate the enable/disable state of the Customer combo.
    if (oGbThis.oDataEntity?.franchisecontracthead?.IsSelfContract) {
      oGbThis.oDataEntity.franchisecontracthead.Customer = { Code: '-1', Text: null };
    }
    oGbThis.processFranchiseContractEnableDisableDataMatrix('Customer');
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