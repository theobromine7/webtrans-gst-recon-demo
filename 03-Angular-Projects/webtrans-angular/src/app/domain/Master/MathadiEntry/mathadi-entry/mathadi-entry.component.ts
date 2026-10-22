import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChildren } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { ColDef } from 'ag-grid-community';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';

let sGbComponentId = 'LGT_MATHADI_ENTRY';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let sGbLegacySessionId: string = '';
let ManageMsgPanel: any = {};


@Component({
  selector: 'app-mathadi-entry',
  templateUrl: './mathadi-entry.component.html',
  styleUrls: ['./mathadi-entry.component.css']
})
export class MathadiEntryComponent implements OnInit {

  constructor(
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oLocalStorageService: LocalStorageService,
    private oActivatedRoute: ActivatedRoute,
    private oRenderer: Renderer2,
    private oComboDialogService: ComboDialogService,
    private oUxMsgService: UxMsgService
  ) { }

  @ViewChildren('Vendor', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  lPageDataLoaded: Promise<boolean>;

  rowData: any[] = [];
  columnDefs: ColDef[] = [];
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgDetail: string = '';
  sUxMsgModeDetail: string = '';
  gridApi: any;
  isSubmitting: boolean = false;
  nComboSetupStage: number = 0;
  isEditMode: boolean = false;
  isHeaderEditable: boolean = false;
  isFinalJustChecked: boolean = false;

  oDataEntity: any = {};

  defaultColDef: ColDef = {
    sortable: true,
    resizable: true,
    minWidth: 150
  };

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || { head: [] };

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
      oGbThis.isEditMode = sGbEntityRowId !== '-1';
    });

    oGbThis.getEntryPageData(null);
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  toggleHeaderEditable(event: any) {
    oGbThis.isHeaderEditable = event.target.checked;
  }

  onGridReady(params: any) {

    this.gridApi = params.api;

    params.api.sizeColumnsToFit();

    setTimeout(() => {
      oGbThis.calculateTotals();
    }, 100);

  }

  onCellValueChanged(params: any) {

    // stop if final
    if (oGbThis.oDataEntity?.mathadiEntryHead?.IsFinal) {
      return;
    }

    // only act on Weight change
    if (params.colDef.field === 'Weight') {

      let weight = Number(params.data.Weight) || 0;
      let rate = Number(params.data.Rate);

      //  handle missing rate properly
      if (rate === undefined || rate === null || isNaN(rate)) {
        console.warn('Rate missing for row:', params.data);
        return;
      }

      params.data.Amount = weight * rate;

      // refresh only Amount column
      params.api.refreshCells({
        rowNodes: [params.node],
        columns: ['Amount'],
        force: true
      });
    }

    // always recalc totals
    oGbThis.calculateTotals();
  }
  calculateTotals() {

    let totalWeight = 0;
    let totalAmount = 0;

    this.gridApi.forEachNode((node: any) => {

      let weight = Number(node.data.Weight) || 0;
      let amount = Number(node.data.Amount) || 0;

      totalWeight += weight;
      totalAmount += amount;

    });

    this.oDataEntity.mathadiEntryHead.ExtraWeight = totalWeight;
    this.oDataEntity.mathadiEntryHead.ExtraDelAmount = totalAmount;

  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oEmptyFk = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'lgt_sp_Select_Vendor_MathadiEntry':
        oGbThis.oDataEntity.mathadiEntryHead.Vendor = oEmptyFk;
        break;


    }
    return {};
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    let sLoadMsg = oGbThis.isEditMode ?
      "Selected record is open, data can be modified and saved" : "Please enter data to create new entry";
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    if (aSelectedRecords.length === 0) return;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';


    switch (sSearchDataConfigId) {
      case 'Select_Vendor_MathadiEntry':

        oGbThis.oDataEntity.mathadiEntryHead.Vendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.mathadiEntryHead.Vendor.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Vendor';
        break;

    }
  }



  getEntryPageData(oEvent: any): void {
    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');


      // BIND EXISTING DETAILS IN EDIT MODE
      if (oGbThis.isEditMode && oGbThis.oDataEntity?.mathadiEntryDetails?.length > 0) {

        // Bind details to grid
        oGbThis.rowData = oGbThis.oDataEntity.mathadiEntryDetails;

        // Set same columns used in Fetch
        oGbThis.columnDefs = [

          {
            headerName: 'Docket No',
            field: 'LrId',
            flex: 1
          },
          {
            headerName: 'Doc Type',
            field: 'DocType',
            flex: 1
          },
          {
            headerName: 'Doc No',
            field: 'DocNo',
            flex: 1
          },
          {
            headerName: 'Doc Date',
            field: 'DocDate',
            flex: 1,
            valueFormatter: (params: any) => {
              return params.value ? new Date(params.value).toLocaleDateString() : '';
            }
          },
          {
            headerName: 'Vehicle No',
            field: 'VehicleNo',
            flex: 1
          },
          {
            headerName: 'Weight',
            field: 'Weight',
            flex: 1,
            editable: () => !oGbThis.oDataEntity?.mathadiEntryHead?.IsFinal,
            valueParser: (params: any) => Number(params.newValue) || 0
          },
          {
            headerName: 'Amount',
            field: 'Amount',
            flex: 1
          }

        ];

        // Calculate totals
        setTimeout(() => {
          oGbThis.calculateTotals();
        }, 200);
      }

      console.log('DataEntity', oGbThis.oDataEntity);

      if (oGbThis.oDataEntity?.mathadiEntryHead?.IsFinal) {
        oGbThis.isHeaderEditable = false;
      }

      if (!oGbThis.oDataEntity.mathadiEntryHead) {
        oGbThis.oDataEntity.mathadiEntryHead = {};
      }

      if (!oGbThis.oDataEntity.mathadiEntryHead.Vendor) {
        oGbThis.oDataEntity.mathadiEntryHead.Vendor = { Code: "-1", Text: "" };
      }

      if (!oGbThis.oDataEntity.mathadiEntryHead?.Vendor) {
        oGbThis.oDataEntity.mathadiEntryHead.Vendor = { Code: "-1", Text: "" };
      }

      if (oGbThis.oDataEntity?.mathadiEntryHead?.CreateDate) {

        oGbThis.oDataEntity.mathadiEntryHead.CreateDate =
          oGbThis.oDataEntity.mathadiEntryHead.CreateDate.split('T')[0];

      }

      if (oGbThis.oDataEntity?.mathadiEntryHead?.FromDate) {

        oGbThis.oDataEntity.mathadiEntryHead.FromDate =
          oGbThis.oDataEntity.mathadiEntryHead.FromDate.split('T')[0];

      }

      oGbThis.oDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["MathadiEntryDetails"]);
      oGbThis.sDetailEmptyRecord = oApiResponse.DataOutPackets["MathadiEntryDetails"];

      console.log('oDetailEmptyRecord:', oGbThis.oDetailEmptyRecord);

      if (!oGbThis.oDataEntity.mathadiEntryHead.Vendor) {
        oGbThis.oDataEntity.mathadiEntryHead.Vendor = { Code: "-1", Text: "" };
      }
      if (!oGbThis.oDataEntity.mathadiEntryDetails) {
        oGbThis.oDataEntity.mathadiEntryDetails = [];
      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      let msg = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.mathadiEntryHead) ?
        'Please enter data to create new entry' : 'Selected record is open, data can be modified and saved';
      ManageMsgPanel.showScreenMessage('info', msg, oGbThis);
    });
  }

  onTransactionDateChange() {

    const FromDate = this.oDataEntity?.mathadiEntryHead?.FromDate;

    if (FromDate) {
      this.oDataEntity.mathadiEntryHead.FromDate = FromDate;
      this.oDataEntity.mathadiEntryHead.ToDate = FromDate;
    }

  }


  onFetchData(): void {

    // HEADER FIELD VALIDATION
    if (!this.oDataEntity?.mathadiEntryHead?.FromDate) {
      ManageMsgPanel.showScreenMessage('error', 'Please select Transaction Date.', this);
      return;
    }

    let sContext = 'executesp';

    let oInputParms: any = {
      "DocDate": oGbThis.oDataEntity.mathadiEntryHead.FromDate,
      "nLoginBranchRowId": oGbThis.oLogisticSessionData?.LoginBranch.Code
    };

    console.log("Input Params: ", oInputParms);
    console.log("Logistic Session Data: ", oGbThis.oLogisticSessionData);

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_GetLHS_GDM_Details_For_Mathadi",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const result = oApiResponse?.oDataOutPackets?.Result1 || [];

        console.log("Result from API: ", result);

        // oGbThis.rowData = oGbThis.oDataEntity.mathadiEntryDetails;

        // RESET DETAILS ARRAY
        oGbThis.oDataEntity.mathadiEntryDetails = [];

        // CREATE DETAILS RECORDS
        result.forEach((row: any) => {

          let newDetail = JSON.parse(oGbThis.sDetailEmptyRecord);

          newDetail.LrId = row.lr_id;
          newDetail.DocType = row.DocType;
          newDetail.DocNo = row.DocNo;
          newDetail.DocDate = row.DocDate;
          newDetail.VehicleNo = row.rto_no;
          newDetail.Weight = row.lr_weight;
          newDetail.Amount = row.amount;
          newDetail.VehicleNoRowId = row.veh_no2vehicle_master;
          newDetail.DocNoRowId = row.doc_row_id;
          newDetail.LrRowId = row.lr_row_id;
          newDetail.Rate = row.rate;

          oGbThis.oDataEntity.mathadiEntryDetails.push(newDetail);

        });

        // NOW SET GRID DATA
        oGbThis.rowData = oGbThis.oDataEntity.mathadiEntryDetails;
        // CALCULATE TOTALS
        setTimeout(() => {
          oGbThis.calculateTotals();
        }, 200);

        // FIXED AG GRID COLUMNS
        oGbThis.columnDefs = [

          {
            headerName: 'Docket No',
            field: 'LrId',
            flex: 1
          },
          {
            headerName: 'Doc Type',
            field: 'DocType',
            flex: 1
          },
          {
            headerName: 'Doc No',
            field: 'DocNo',
            flex: 1
          },
          {
            headerName: 'Doc Date',
            field: 'DocDate',
            flex: 1,
            valueFormatter: (params: any) => {
              return params.value ? new Date(params.value).toLocaleDateString() : '';
            }
          },
          {
            headerName: 'Vehicle No',
            field: 'VehicleNo',
            flex: 1
          },
          {
            headerName: 'Weight',
            field: 'Weight',
            flex: 1,
            editable: () => !oGbThis.oDataEntity?.mathadiEntryHead?.IsFinal,
            valueParser: (params: any) => Number(params.newValue) || 0
          },
          {
            headerName: 'Amount',
            field: 'Amount',
            flex: 1,
            editable: false
          }
          // {
          //   headerName: 'Rate',
          //   field: 'Rate',
          //   flex: 1
          // }

        ];

      });

  }

onFinalChange() {
 
  this.isFinalJustChecked = true;

  if (this.gridApi) {
    this.gridApi.refreshCells({ force: true });
  }
}


  validateForm() {

    //  Vendor validation
    if (!this.oDataEntity?.mathadiEntryHead?.Vendor ||
      !this.oDataEntity.mathadiEntryHead.Vendor.Code ||
      this.oDataEntity.mathadiEntryHead.Vendor.Code === "-1") {

      return { message: 'Please select Vendor.' };
    }

    //  Details validation
    const validDetails = this.oDataEntity.mathadiEntryDetails
      ?.filter(x => x?.DataState?.DBAction !== 3);

    if (!validDetails || validDetails.length === 0) {
      return { message: 'Please add at least one details record.' };
    }

    return null;
  }

  SaveEntity(oEvent: any): void {
    if (this.isSubmitting) return;

    const validationResult = oGbThis.validateForm();
    if (validationResult) {
      ManageMsgPanel.showScreenMessage('error', validationResult.message, oGbThis);
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = true;
      let oDataInPackets = { DataEntity: JSON.stringify(this.oDataEntity) };
      this.oRestApiService.getPostApiResponse(sGbComponentId, "saveEntityGraph", oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
        } else {
          const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              oGbThis.onClickGoToNewEntry(oEvent, (sGbEntityRowId === '-1') ? '-1' : updatedrowid);
            });
        }
        this.isSubmitting = false;
      });
    }
  }

  onClickBackToViewList(oEvent: any) {
    this.oRouter.navigate(["mathadientrylist"], { queryParams: { LegacySessionId: sGbLegacySessionId } });
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(["mathadientry"], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }
      });
    });
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: any): void {
    oGbThis.sUxMsgMode = sMsgType;
    oGbThis.sUxMsg = sMsg;
  }
};