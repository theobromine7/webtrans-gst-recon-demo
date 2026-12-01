import { Component, OnInit, ViewEncapsulation } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { ColDef } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { MatDialog } from '@angular/material/dialog';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';


let oGbThis: any = null;



@Component({
  selector: 'app-tracking',
  templateUrl: './tracking.component.html',
  styleUrls: ['./tracking.component.css'],
  encapsulation: ViewEncapsulation.None
})
export class TrackingComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oWaitDialogService: WaitDialogService,
    public dialog: MatDialog,
  ) { }

  selectedTab: string = 'DKT';

  searchModel = {
    ewayBillNo: '',
    refNo: '',
    dktId: '',

  };

  searchModelBill = {
    BillNo: ''
  };

  searchModelFirstMile = {
    FirstMileNo: ''
  };

  searchModelGdm = {
    GdmNo: ''
  };

  searchModelLhs = {
    LhsNo: ''
  };

  searchModelDrs = {
    DrsNo: ''
  };

  searchModelLar = {
    LarNo: ''
  };

  dktDetails: any[] = [];
  podDetails: any[] = [];
  billDetails: any[] = [];
  lhsDetails: any[] = [];
  cnGdmDetails: any[] = [];
  unloadingDetails: any[] = [];
  drsDetails: any[] = [];
  cashmemoDetails: any[] = [];
  stockTransferDetails: any[] = [];
  larDetails: any[] = [];

  // CN Tracking - First Mile

  CnFirstMileDetails: any[] = [];

  showCnFirstMile: boolean = false;

  cnFirstMileColumnDefs: ColDef[] = [];


  dktColumnDefs: ColDef[] = [];
  podColumnDefs: ColDef[] = [];
  billColumnDefs: ColDef[] = [];
  lhsColumnDefs: ColDef[] = [];
  cnGdmColumnDefs: ColDef[] = [];
  unloadingColumnDefs: ColDef[] = [];
  drsColumnDefs: ColDef[] = [];
  cashmemoColumnDefs: ColDef[] = [];
  lardetailsColumnDefs: ColDef[] = [];
  stockTransferColumnDefs: ColDef[] = [];

  //lrColumnDefs: ColDef[] = [];


  //  Bill Tab 

  billTrackingColumnDefs: ColDef[] = [];
  billTrackingItemColumnDefs: ColDef[] = [];
  billForwardColumnDefs: ColDef[] = [];
  billSubmissionColumnDefs: ColDef[] = [];
  receiptColumnDefs: ColDef[] = [];

  showOnlyFirstGrid: boolean = true;
  showPOD: boolean = false;
  showBill: boolean = false;
  showLhs: boolean = false;
  showCnGdm: boolean = false;
  showUnloading: boolean = false;
  showdrs: boolean = false;
  showcashmemo: boolean = false;
  showlardetails: boolean = false;
  showStockTransfer: boolean = false;



  showBillTracking: boolean = false;
  showBillTrackingItem: boolean = false;
  showBillForward: boolean = false;
  showBillSubmission: boolean = false;
  showReceipt: boolean = false;

  billTrackingDetails: any[] = [];
  billTrackingItemDetails: any[] = [];
  billForwardDetails: any[] = [];
  billSubmissionDetails: any[] = [];
  receiptDetails: any[] = [];

  // lhs tab 

  LhsheadTab: any[] = [];
  LhsDetailsTab: any[] = [];
  LhsLarDetails: any[] = [];
  LhspaymentDetails:any[]=[];

  showLhsHeadTab: boolean = false;
  showLhsDetailsTab: boolean = false;
  showLhsLarDetails: boolean = false;
  showLhsPayment:boolean=false;

  lhsTabColumnDefs: ColDef[] = [];
  lhsTabDetailsColumnDefs: ColDef[] = [];
  lhsLarDetailsColumnDefs: ColDef[] = [];
  lhsPaymentColumnDefs:ColDef[]=[];






  // GDM TAB

  gdmHeadDetails: any[] = [];
  gdmItemDetails: any[] = [];
  gdmLarDetailsTab: any[] = [];

  showGdmHead: boolean = false;
  showGdmDetails: boolean = false;
  showGdmLarDetailsTab: boolean = false;

  gdmHeadColumnDefs: ColDef[] = [];
  gdmDetailsColumnDefs: ColDef[] = [];
  gdmLarDetailsColumnDefs: ColDef[] = [];

  // LAR TAB

  larHeadDetails: any[] = [];
  larItemDetails: any[] = [];
  larExtraDetails: any[] = [];

  showLarHead: boolean = false;
  showLarDetailsTab: boolean = false;
  showLarExtraDetails: boolean = false;

  larHeadColumnDefs: ColDef[] = [];
  larDetailsColumnDefs: ColDef[] = [];
  larExtraDetailsColumnDefs: ColDef[] = [];









  // first mile tab

  firstMileHeadDetails: any[] = [];
  firstMileItemDetails: any[] = [];

  showFirstMileHead: boolean = false;
  showFirstMileDetails: boolean = false;

  firstMileHeadColumnDefs: ColDef[] = [];
  firstMileDetailsColumnDefs: ColDef[] = [];



  // DRS TAB

  drsHeadDetails: any[] = [];
  drsItemDetails: any[] = [];

  showDrsHead: boolean = false;
  showDrsDetails: boolean = false;

  drsHeadColumnDefs: ColDef[] = [];
  drsDetailsColumnDefs: ColDef[] = [];


  defaultColDef: ColDef = {
    resizable: true,
    sortable: false,
    filter: false,
    floatingFilter: false,
    suppressMenu: true,
    width: 200
  };

  rowHeight: number = 28;
  headerHeight: number = 32;
  gridVisibleRowLimit: number = 5;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sGbLegacySessionId: string = '';
  lIsCommonMigratedDrsVersion: boolean = false;
  showDocumentAccessDenied: boolean = false;
  accessDeniedDocumentType: string = '';
  accessDeniedDocumentNo: string = '';
  accessDeniedDocumentBranch: string = '';

  lPageDataLoaded: Promise<boolean>;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  ngOnInit(): void {
    oGbThis = this;

    this.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.showDocumentAccessDenied = params['AccessDenied'] === '1';
      oGbThis.accessDeniedDocumentType = params['DocumentType'] || '';
      oGbThis.accessDeniedDocumentNo = params['DocumentNo'] || '';
      oGbThis.accessDeniedDocumentBranch = params['DocumentBranch'] || '';
    });

    oGbThis.lPageDataLoaded = Promise.resolve(true);
    oGbThis.loadTrackingConfiguration();
  }

  loadTrackingConfiguration(): void {
    const oDataInPackets: any = {
      AppVariableNames: 'LGT_MIGRATED_DRS_VERSION',
      AppListRefNames: '',
      EntityRowId: '-1'
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'getEntryPageData',
      oDataInPackets,
      false,
      (oApiResponse: any) => {
        const appVariables = JSON.parse(oApiResponse?.DataOutPackets?.AppVariables || '{}');
        oGbThis.lIsCommonMigratedDrsVersion = appVariables['LGT_MIGRATED_DRS_VERSION'] === '1';
      }
    );
  }

  backToTracking(): void {
    this.oRouter.navigate(['/App/Tracking'], {
      queryParams: { LegacySessionId: this.sGbLegacySessionId },
      queryParamsHandling: null
    });
  }

  getAccessDeniedMessage(): string {
    const documentLabel = [this.accessDeniedDocumentType, this.accessDeniedDocumentNo]
      .filter((value: string) => !!value)
      .join(' ');
    const branchLabel = this.accessDeniedDocumentBranch
      ? ` This document belongs to ${this.accessDeniedDocumentBranch} branch.`
      : '';
    return `You are not authorized to open ${documentLabel || 'this document'} from your current login branch.${branchLabel}`;
  }

  changeTab(tab: string) {

    oGbThis.selectedTab = tab;
    // oGbThis.showOnlyFirstGrid = true;
    oGbThis.clearValidationMessage();

    // Clear search fields
    // oGbThis.searchModel = {};
    // oGbThis.searchModelBill = {};
    // oGbThis.searchModelFirstMile = {};
    // oGbThis.searchModelGdm = {};
    // oGbThis.searchModelLhs = {};
    // oGbThis.searchModelDrs = {};
    // oGbThis.searchModelLar = {};

    // // Clear results
    // oGbThis.clearAllData();
  }

  //   clearAllData() {

  //   // DKT
  //   oGbThis.dktDetails = [];
  //   oGbThis.lhsDetails = [];
  //   oGbThis.podDetails = [];
  //   oGbThis.CnFirstMileDetails = [];
  //   oGbThis.unloadingDetails = [];
  //   oGbThis.larDetails = [];
  //   oGbThis.drsDetails = [];
  //   oGbThis.cashmemoDetails = [];
  //   oGbThis.billDetails = [];

  //   // BILL
  //   oGbThis.billTrackingDetails = [];
  //   oGbThis.billTrackingItemDetails = [];
  //   oGbThis.billForwardDetails = [];
  //   oGbThis.billSubmissionDetails = [];
  //   oGbThis.receiptDetails = [];

  //   // FIRST MILE
  //   oGbThis.firstMileHeadDetails = [];
  //   oGbThis.firstMileItemDetails = [];

  //   // GDM
  //   oGbThis.gdmHeadDetails = [];
  //   oGbThis.gdmItemDetails = [];

  //   // LHS
  //   oGbThis.LhsheadTab = [];
  //   oGbThis.LhsDetailsTab = [];

  //   // DRS
  //   oGbThis.drsHeadDetails = [];
  //   oGbThis.drsItemDetails = [];

  //   // LAR
  //   oGbThis.larHeadDetails = [];
  //   oGbThis.larItemDetails = [];
  //   oGbThis.larExtraDetails = [];

  //   // Hide all sections
  //   oGbThis.showCnFirstMile = false;
  //   oGbThis.showLhs = false;
  //   oGbThis.showPOD = false;
  //   oGbThis.showdrs = false;
  //   oGbThis.showcashmemo = false;
  //   oGbThis.showBill = false;
  //   oGbThis.showUnloading = false;
  //   oGbThis.showlardetails = false;

  //   oGbThis.showBillTracking = false;
  //   oGbThis.showBillTrackingItem = false;
  //   oGbThis.showBillForward = false;
  //   oGbThis.showBillSubmission = false;
  //   oGbThis.showReceipt = false;

  //   oGbThis.showFirstMileHead = false;
  //   oGbThis.showFirstMileDetails = false;

  //   oGbThis.showGdmHead = false;
  //   oGbThis.showGdmDetails = false;

  //   oGbThis.showLhsHeadTab = false;
  //   oGbThis.showLhsDetailsTab = false;

  //   oGbThis.showDrsHead = false;
  //   oGbThis.showDrsDetails = false;

  //   oGbThis.showLarHead = false;
  //   oGbThis.showLarDetailsTab = false;
  //   oGbThis.showLarExtraDetails = false;
  // }

  hasAnyRows(rows: any[]): boolean {
    return Array.isArray(rows) && rows.length > 0;
  }

  getGridHeight(rows: any[], rowHeight: number = 30): number {
    // Calculate height based on actual rows (no limit) + header + scrollbar space
    const rowCount = Array.isArray(rows) ? rows.length : 0;
    const gridHeight = this.headerHeight + (rowCount * rowHeight) + 15;
    return Math.max(gridHeight, this.headerHeight + rowHeight);
  }

  onGridReady(event: any): void {
    // Set wider column widths to force horizontal scrollbar
    if (event?.api && event?.columnApi) {
      setTimeout(() => {
        // Get all columns and set them to fixed width
        const allCols = event.columnApi.getAllColumns();
        allCols?.forEach((col: any) => {
          col.setWidth(200, true); // Set each column to 200px
        });
      }, 200);
    }
  }

 

  clearValidationMessage(): void {
    this.sUxMsg = '';
    this.sUxMsgMode = '';
  }

  showValidationMessage(message: string): void {
    this.sUxMsg = message;
    this.sUxMsgMode = 'Warning';
  }

  hasSearchValue(searchModel: any, keys: string[]): boolean {
    return keys.some((key: string) => ((searchModel?.[key] || '') + '').trim().length > 0);
  }

  validateSearch(tabLabel: string, searchModel: any, keys: string[]): boolean {
    if (this.hasSearchValue(searchModel, keys)) {
      this.clearValidationMessage();
      return true;
    }

    this.showValidationMessage(`Please enter value for ${tabLabel}.`);
    return false;
  }

  hasCurrentTabData(): boolean {
    switch (this.selectedTab) {
      case 'DKT':
        return [
          this.dktDetails,
          this.CnFirstMileDetails,
          this.lhsDetails,
          this.cnGdmDetails,
          this.unloadingDetails,
          this.larDetails,
          this.podDetails,
          this.drsDetails,
          this.cashmemoDetails,     
          this.billDetails,
          this.stockTransferDetails.concat
        ].some((rows: any[]) => this.hasAnyRows(rows));
      case 'BILL':
        return [
          this.billTrackingDetails,
          this.billTrackingItemDetails,
          this.billForwardDetails,
          this.billSubmissionDetails,
          this.receiptDetails
        ].some((rows: any[]) => this.hasAnyRows(rows));
      case 'FIRSTMILE':
        return [this.firstMileHeadDetails, this.firstMileItemDetails].some((rows: any[]) => this.hasAnyRows(rows));
      case 'GDM':
        return [this.gdmHeadDetails, this.gdmItemDetails, this.gdmLarDetailsTab].some((rows: any[]) => this.hasAnyRows(rows));
      case 'LHS':
        return [this.LhsheadTab, this.LhsDetailsTab, this.LhsLarDetails, this.LhspaymentDetails].some((rows: any[]) => this.hasAnyRows(rows));
      case 'DRS':
        return [this.drsHeadDetails, this.drsItemDetails].some((rows: any[]) => this.hasAnyRows(rows));
      case 'LAR':
        return [this.larHeadDetails, this.larItemDetails, this.larExtraDetails].some((rows: any[]) => this.hasAnyRows(rows));
      default:
        return false;
    }
  }

  getSelectedTabLabel(): string {
    switch (this.selectedTab) {
      case 'DKT':
        return 'CN Tracking';
      case 'FIRSTMILE':
        return 'First Mile';
      case 'GDM':
        return 'GDM';
      case 'LHS':
        return 'LHS';
      case 'DRS':
        return 'DRS';
      case 'LAR':
        return 'LAR';
      case 'BILL':
        return 'Bill';
      default:
        return 'Tracking';
    }
  }

  onLhsSearchClick(): void {
    if (!oGbThis.validateSearch('LHS No', oGbThis.searchModelLhs, ['LhsNo'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;

    ManageStandard.getLhsTrackingResultDataList();
  }
  onBillSearchClick(): void {
    if (!oGbThis.validateSearch('Bill No', oGbThis.searchModelBill, ['BillNo'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;
    ManageStandard.getBillTrackingResultDataList();
  }
  onSearchClick(): void {
    if (!oGbThis.validateSearch('Eway Bill No, REF No, or CN No', oGbThis.searchModel, ['ewayBillNo', 'refNo', 'dktId'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;
    ManageStandard.getReportResultDataList();
  }
  onGdmSearchClick(): void {
    if (!oGbThis.validateSearch('GDM No', oGbThis.searchModelGdm, ['GdmNo'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;

    ManageStandard.getGdmTrackingResultDataList();
  }
  onLarSearchClick(): void {
    if (!oGbThis.validateSearch('LAR No', oGbThis.searchModelLar, ['LarNo'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;

    ManageStandard.getLarTrackingResultDataList();
  }
  onFirstMileSearchClick(): void {
    if (!oGbThis.validateSearch('First Mile No', oGbThis.searchModelFirstMile, ['FirstMileNo'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;

    ManageStandard.getFirstMileTrackingResultDataList();
  }
  onDrsSearchClick(): void {
    if (!oGbThis.validateSearch('DRS No', oGbThis.searchModelDrs, ['DrsNo'])) {
      return;
    }

    oGbThis.showOnlyFirstGrid = false;

    ManageStandard.getDrsTrackingResultDataList();
  }


  openPOD(rowData: any) {

    const docNumber =
      rowData?.['CN ID'] ||
      rowData?.['lr_no'] ||
      rowData?.['LR No'];


    if (!docNumber) {
      alert("CN number not found");
      return;
    }


    oGbThis.oRafaiMimetypeHandlar.GetPods(docNumber)
      .then((result: any) => {


        if (!result.success) {
          return;
        }


        const formattedFiles =
          result.files.map((file: any) => ({

            DOC: docNumber,
            fileName: file.FName,
            fileType: file.FileType,
            base64: file.Bytes.replace(/\s/g, '')

          }));


        oGbThis.dialog.open(MimeViewerComponent, {
          width: '90%',
          data: {
            files: formattedFiles
          }
        });


      })
      .catch((err: any) => {

        console.log(err);

      });

  }

  buildTrackingColumns(rows: any[], gridType: string): ColDef[] {
    if (!Array.isArray(rows) || rows.length === 0) {
      return [];
    }

    const hiddenFields = new Set([
      'row_id', 'lr_row_id', 'lhs_row_id', 'gdm_row_id', 'gdm_no_row_id',
      'pod_row_id', 'lar_row_id', 'drs_row_id', 'cm_row_id', 'bill_row_id',
      'firstmile_row_id', 'gdm_head_row_id', 'cash_inv_row_id', 'settlement_row_id',
      'bill_forwdr_rowid', 'submission_rowid', 'lar_head_row_id', 'payment_receipt_row_id',
      'document_branch_row_id', 'document_branch_name', 'lhs_type_ref'
    ]);

    const formatHeader = (field: string): string => {
      return field
        .replace(/_/g, ' ')
        .replace(/([a-z])([A-Z])/g, '$1 $2')
        .replace(/\b\w/g, (value: string) => value.toUpperCase());
    };

    const resultFields = Array.from(new Set(rows.reduce((fields: string[], row: any) => {
      Object.keys(row || {}).forEach((field: string) => {
        if (fields.indexOf(field) < 0) fields.push(field);
      });
      return fields;
    }, [])));

    const columns: ColDef[] = resultFields
      .filter((field: string) => {
        const logicalField = field.includes('__') ? field.substring(0, field.indexOf('__')) : field;
        const lowerField = logicalField.toLowerCase();
        return !hiddenFields.has(lowerField)
          && !lowerField.endsWith('_branch_row_id')
          && !lowerField.endsWith('_branch_name');
      })
      .map((field: string) => {
        const separatorIndex = field.indexOf('__');
        const logicalField = separatorIndex > -1 ? field.substring(0, separatorIndex) : field;
        const configuredHeader = separatorIndex > -1 ? field.substring(separatorIndex + 2).trim() : '';
        const lowerField = logicalField.toLowerCase();
        const isDate = lowerField.includes('date') || lowerField.endsWith('_dt') || configuredHeader.toLowerCase().includes('date');
        const column: ColDef = {
          headerName: configuredHeader || formatHeader(logicalField),
          field,
          minWidth: 150,
          width: 200,
          valueFormatter: (params: any) => {
            if (params.value === undefined || params.value === null) return '';
            return isDate
              ? oGbThis.formatTrackingDate(params.value)
              : params.value;
          }
        };

        if (this.isDocumentNumberColumn(gridType, lowerField)) {
          column.cellRenderer = (params: any) => oGbThis.createDocumentLink(params, gridType, lowerField);
        }

        return column;
      });

    if (gridType === 'Docket') {
      columns.unshift({
        headerName: 'Actions',
        field: 'actions',
        width: 130,
        minWidth: 130,
        cellRenderer: (params: any) => {
          if (params.data?.is_pod_created != 1) return '';
          const button = document.createElement('button');
          button.innerText = 'Show POD';
          button.className = 'btn btn-sm btn-outline-primary';
          button.addEventListener('click', () => oGbThis.openPOD(params.data));
          return button;
        }
      });
    }

    return columns;
  }

  formatTrackingDate(value: any): string {
    if (value === undefined || value === null || value === '') return '';

    const rawValue = `${value}`.trim();
    if (!rawValue || /^1900[-/]01[-/]01/.test(rawValue) || /^01[-/]01[-/]1900/.test(rawValue)) return '';

    const dayFirst = rawValue.match(/^(\d{1,2})[-/](\d{1,2})[-/](\d{4})/);
    if (dayFirst) {
      return `${dayFirst[1].padStart(2, '0')}-${dayFirst[2].padStart(2, '0')}-${dayFirst[3]}`;
    }

    const yearFirst = rawValue.match(/^(\d{4})[-/](\d{1,2})[-/](\d{1,2})/);
    if (yearFirst) {
      return `${yearFirst[3].padStart(2, '0')}-${yearFirst[2].padStart(2, '0')}-${yearFirst[1]}`;
    }

    const formattedValue = `${this.oRafaiOrmWrapper.formatDisplayDate(value) || ''}`.trim();
    const formattedDate = formattedValue.match(/^(\d{1,2})[-/](\d{1,2})[-/](\d{4})/);
    return formattedDate
      ? `${formattedDate[1].padStart(2, '0')}-${formattedDate[2].padStart(2, '0')}-${formattedDate[3]}`
      : formattedValue.split(/\s+/)[0];
  }

  isDocumentNumberColumn(gridType: string, field: string): boolean {
    const documentFieldsByGrid: any = {
      Docket: ['lr_no'],
      LHS: ['lhs_no', 'gdm_no', 'lr_id'],
      CN_GDM: ['gdm_no'],
      POD: ['pod_no', 'lrno'],
      CNFIRSTMILE: ['doc_id'],
      LAR: ['lar_number', 'gdm_no'],
      LARDETAILS: ['lar_number', 'lar_no', 'gdm_no'],
      DRS: ['drs_no', 'cash_inv_no', 'settlement_no'],
      CM: ['cash_memo_no', 'challen_id'],
      Bill: ['billno', 'lrno'],
      STOCK_TRANSR: ['transferno', 'lrno'],
      BillTracking: ['billno', 'invoice_no', 'challen_id'],
      BILLTRACKINGDETAILS: ['lr_no', 'lrno', 'lr_id'],
      BILLFORWARD: ['billfwd_no'],
      BILLSUBMISSION: ['submissionid'],
      RECEIPT: ['bill_number'],
      LHS_TRACKING: ['lhs_no'],
      LHS_TRACKING_DETAILS: ['gdm_id', 'gdm_no', 'gdmno'],
      LHS_LAR_DETAILS: ['lhs_no', 'lar_numer', 'lar_number', 'gdm_id', 'gdm_no', 'lr_no', 'lrno'],
      LHS_PAYMENT_DETAILS: ['bill_number', 'lhs_no'],
      GDM_TRACKING: ['gdm_id', 'gdm_no', 'gdmno'],
      GDM_TRACKING_DETAILS: ['dispatchedlr', 'lr_no', 'lrno'],
      GDM_LAR_DETAILS: ['lar_numer', 'lar_number', 'gdm_id', 'gdm_no', 'gdmno'],
      LAR_TRACKING: ['lar_numer', 'gdm_id', 'gdm_no', 'gdmno'],
      LAR_TRACKING_DETAILS: ['lr_no', 'lrno', 'gdm_id', 'gdm_no', 'gdmno'],
      LAR_TRACKING_EXTRA_DETAILS: ['lrno', 'lr_no', 'gdmno', 'gdm_no'],
      FIRSTMILE_TRACKING: ['firstmile_no', 'doc_id'],
      FIRSTMILE_TRACKING_DETAILS: ['lrno', 'lr_no'],
      DRS_TRACKING: ['temposheet_no', 'drs_no'],
      DRS_TRACKING_DETAILS: ['lrno', 'lr_no']
    };
    return (documentFieldsByGrid[gridType] || []).indexOf(field) > -1;
  }

  createDocumentLink(params: any, gridType: string, field: string): any {
    const value = params.value ?? '';
    const row = params.data || {};
    const linkSpec = this.getDocumentLinkSpec(gridType, field, row);

    if (!linkSpec || !linkSpec.entityRowId || !value) return value;

    const anchor = document.createElement('a');
    anchor.href = '#';
    anchor.textContent = value;
    anchor.style.color = '#006bd6';
    anchor.style.textDecoration = 'underline';
    anchor.style.cursor = 'pointer';
    anchor.addEventListener('click', (event: MouseEvent) => {
      event.preventDefault();
      event.stopPropagation();
      this.openTrackedDocument(
        linkSpec.documentType,
        row,
        linkSpec.entityRowId,
        value,
        linkSpec.routePath,
        linkSpec.extraQueryParams
      );
    });
    return anchor;
  }

  getDocumentLinkSpec(gridType: string, field: string, row: any): any {
    const get = (...keys: string[]): any => {
      for (const key of keys) {
        if (row[key] !== undefined && row[key] !== null && row[key] !== '') return row[key];
      }
      return null;
    };

    if (['lhs_no', 'lhsno'].indexOf(field) > -1) {
      return { documentType: 'LHS', entityRowId: get('lhs_row_id', 'LhsRowId', 'row_id') };
    }
    if (['drs_no', 'drsno', 'temposheet_no'].indexOf(field) > -1) {
      return { documentType: 'DRS', entityRowId: get('drs_row_id', 'DrsRowId', 'row_id') };
    }
    if (['lr_no', 'lrno', 'lr_id', 'dispatchedlr'].indexOf(field) > -1) {
      return { documentType: 'CN', entityRowId: get('lr_row_id', 'LRRowId', 'lar_det_lr_row_id', 'fm_det2lr_head', 'row_id'), routePath: '/App/JwfLrEntry_BD' };
    }
    if (['gdm_id', 'gdm_no', 'gdmno'].indexOf(field) > -1) {
      return { documentType: 'GDM', entityRowId: get('gdm_row_id', 'gdm_det2gdm_head', 'row_id'), routePath: '/App/GdmEntry' };
    }
    if (['lar_number', 'lar_no', 'lar_numer'].indexOf(field) > -1) {
      return {
        documentType: 'LAR',
        entityRowId: get('lar_row_id', 'lar_head_row_id', 'row_id'),
        routePath: '/App/LAREntry',
        extraQueryParams: { GDMID: get('gdm_id', 'gdm_no', 'GDMNO') || '' }
      };
    }
    if (['pod_no'].indexOf(field) > -1) {
      return { documentType: 'POD', entityRowId: get('pod_row_id', 'row_id'), routePath: '/App/podEntry' };
    }
    if (['doc_id', 'firstmile_no'].indexOf(field) > -1) {
      return { documentType: 'First Mile', entityRowId: get('firstmile_row_id', 'row_id'), routePath: '/App/first-mile-entry' };
    }
    if (field === 'cash_memo_no' || (field === 'challen_id' && gridType === 'CM')) {
      return { documentType: 'Cash Memo', entityRowId: get('cm_row_id', 'row_id'), routePath: '/App/CashMemoEntry' };
    }
    if (field === 'cash_inv_no') {
      return { documentType: 'Cash Memo', entityRowId: get('cash_inv_row_id'), routePath: '/App/CashMemoEntry' };
    }
    if (field === 'settlement_no') {
      return { documentType: 'DRS Settlement', entityRowId: get('settlement_row_id'), routePath: '/App/SettlementEntry' };
    }
    if (['billno', 'invoice_no'].indexOf(field) > -1) {
      return { documentType: 'Bill', entityRowId: get('bill_row_id', 'row_id'), routePath: '/App/CreditInvoiceEntry' };
    }
    if (field === 'challen_id' && gridType === 'BillTracking') {
      return { documentType: 'Bill', entityRowId: get('bill_row_id', 'row_id'), routePath: '/App/CreditInvoiceEntry' };
    }
    if (field === 'billfwd_no') {
      return {
        documentType: 'Bill Forwarding',
        entityRowId: get('bill_forwdr_rowId', 'bill_forwdr_rowid'),
        routePath: '/App/BillForwardingentry',
        extraQueryParams: { IsForwarded: 1 }
      };
    }
    if (field === 'submissionid') {
      return { documentType: 'Bill Submission', entityRowId: get('submission_rowId', 'submission_rowid'), routePath: '/App/BillSubmissionentry' };
    }
    if (field === 'bill_number') {
      if (gridType === 'LHS_PAYMENT_DETAILS') {
        return { documentType: 'Payment Receipt', entityRowId: get('payment_receipt_row_id'), routePath: '/App/PaymentEntry' };
      }
      return { documentType: 'Receipt', entityRowId: get('receipt_row_id', 'row_id'), routePath: '/App/ReceiptEntry' };
    }
    if (field === 'transferno') {
      return {
        documentType: 'Stock Transfer',
        entityRowId: get('transfer_row_id', 'row_id'),
        routePath: '/App/StockTransferEntry',
        extraQueryParams: { PageSource: 'TRANSFER' }
      };
    }
    return null;
  }

  getDocumentBranch(row: any, documentType: string): { rowId: string; name: string } {
    const prefixesByDocumentType: any = {
      'CN': ['lr'],
      'GDM': ['gdm'],
      'LHS': ['lhs'],
      'LAR': ['lar'],
      'POD': ['pod'],
      'First Mile': ['firstmile'],
      'DRS': ['drs'],
      'Cash Memo': ['cash_memo'],
      'Bill': ['bill'],
      'DRS Settlement': ['settlement'],
      'Bill Forwarding': ['bill_forwarding'],
      'Bill Submission': ['bill_submission'],
      'Receipt': ['receipt'],
      'Payment Receipt': ['payment_receipt'],
      'Stock Transfer': ['stock_transfer']
    };
    const prefixes: string[] = prefixesByDocumentType[documentType] || [];
    const getValue = (...keys: string[]): any => {
      const rowKeys = Object.keys(row || {});
      for (const key of keys) {
        const actualKey = rowKeys.find((rowKey: string) => rowKey.toLowerCase() === key.toLowerCase());
        if (actualKey && row[actualKey] !== undefined && row[actualKey] !== null) {
          return row[actualKey];
        }
      }
      return undefined;
    };

    for (const prefix of prefixes) {
      const rowId = getValue(`${prefix}_branch_row_id`, `${prefix}BranchRowId`);
      if (rowId !== undefined && rowId !== null && `${rowId}` !== '') {
        return {
          rowId: `${rowId}`,
          name: `${getValue(`${prefix}_branch_name`, `${prefix}BranchName`) ?? ''}`
        };
      }
    }

    // Never authorize a known document using another document's generic branch.
    if (prefixes.length > 0) {
      return { rowId: '', name: '' };
    }

    return {
      rowId: `${getValue('document_branch_row_id', 'DocumentBranchRowId') ?? ''}`,
      name: `${getValue('document_branch_name', 'DocumentBranchName') ?? ''}`
    };
  }

  openTrackedDocument(
    documentType: string,
    row: any,
    entityRowId: any,
    documentNo: string,
    configuredRoutePath?: string,
    extraQueryParams: any = {}
  ): void {
    const loginBranchRowId = `${this.oLogisticSessionData?.LoginBranch?.Code || ''}`;
    const documentBranch = this.getDocumentBranch(row, documentType);
    const documentBranchRowId = documentBranch.rowId;
    const documentBranchName = documentBranch.name;

    if (!documentBranchRowId || loginBranchRowId !== documentBranchRowId) {
      const deniedUrl = this.oRouter.serializeUrl(this.oRouter.createUrlTree(['/App/Tracking'], {
        queryParams: {
          LegacySessionId: this.sGbLegacySessionId,
          AccessDenied: '1',
          DocumentType: documentType,
          DocumentNo: documentNo,
          DocumentBranch: documentBranchName
        }
      }));
      window.open(deniedUrl, '_blank', 'noopener,noreferrer');
      return;
    }

    let routePath = configuredRoutePath || '/App/DRSEntry';
    if (documentType === 'LHS') {
      const lhsType = `${row.lhs_type_ref ?? row.LhsTypeRef ?? 'REGULAR_LHS'}`.toUpperCase();
      routePath = lhsType === 'FTL_LHS'
        ? '/App/ftllhsentry'
        : (lhsType === 'FLEET_LHS' ? '/App/fleetlhsentry' : '/App/LhsEntry');
    } else if (documentType === 'DRS' && this.lIsCommonMigratedDrsVersion) {
      routePath = '/App/DrsEntryCommon';
    }

    const documentUrl = this.oRouter.serializeUrl(this.oRouter.createUrlTree([routePath], {
      queryParams: {
        LegacySessionId: this.sGbLegacySessionId,
        EntityRowId: entityRowId,
        ...extraQueryParams
      }
    }));
    window.open(documentUrl, '_blank', 'noopener,noreferrer');
  }


}

let ManageStandard: any = {

  getReportResultDataList(): void {
    const oInputParms: any = {
      dktId: (oGbThis.searchModel.dktId || '').trim(),
      refNo: (oGbThis.searchModel.refNo || '').trim(),
      ewayBillNo: (oGbThis.searchModel.ewayBillNo || '').trim()
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_tracking',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'false'
    };

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oDataInPackets,
      true,
      (res: any) => {
        const packets = res?.oDataOutPackets || {};

        oGbThis.showPOD = false;
        oGbThis.showBill = false;
        oGbThis.showLhs = false;
        oGbThis.showCnGdm = false;
        oGbThis.showUnloading = false;
        oGbThis.showdrs = false;
        oGbThis.showcashmemo = false;
        oGbThis.showlardetails = false;
        oGbThis.showStockTransfer = false;

        oGbThis.dktDetails = packets.Result1 || [];
        oGbThis.lhsDetails = packets.Result2 || [];
        oGbThis.cnGdmDetails = packets.Result3 || [];
        oGbThis.podDetails = packets.Result4 || [];
        oGbThis.CnFirstMileDetails = packets.Result5 || [];
        oGbThis.unloadingDetails = packets.Result6 || [];
        oGbThis.larDetails = packets.Result7 || [];
        oGbThis.drsDetails = packets.Result8 || [];
        oGbThis.cashmemoDetails = packets.Result9 || [];
        oGbThis.billDetails = packets.Result10 || [];
        oGbThis.stockTransferDetails = packets.Result11 || [];

        oGbThis.dktColumnDefs = oGbThis.buildTrackingColumns(oGbThis.dktDetails, 'Docket');
        oGbThis.lhsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.lhsDetails, 'LHS');
        oGbThis.cnGdmColumnDefs = oGbThis.buildTrackingColumns(oGbThis.cnGdmDetails, 'CN_GDM');
        oGbThis.podColumnDefs = oGbThis.buildTrackingColumns(oGbThis.podDetails, 'POD');
        oGbThis.cnFirstMileColumnDefs = oGbThis.buildTrackingColumns(oGbThis.CnFirstMileDetails, 'CNFIRSTMILE');
        oGbThis.unloadingColumnDefs = oGbThis.buildTrackingColumns(oGbThis.unloadingDetails, 'LAR');
        oGbThis.lardetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.larDetails, 'LARDETAILS');
        oGbThis.drsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.drsDetails, 'DRS');
        oGbThis.cashmemoColumnDefs = oGbThis.buildTrackingColumns(oGbThis.cashmemoDetails, 'CM');
        oGbThis.billColumnDefs = oGbThis.buildTrackingColumns(oGbThis.billDetails, 'Bill');
        oGbThis.stockTransferColumnDefs = oGbThis.buildTrackingColumns(oGbThis.stockTransferDetails, 'STOCK_TRANSR');

        oGbThis.showPOD = oGbThis.podDetails.length > 0;
        oGbThis.showBill = oGbThis.billDetails.length > 0;
        oGbThis.showLhs = oGbThis.lhsDetails.length > 0;
        oGbThis.showCnGdm = oGbThis.cnGdmDetails.length > 0;
        oGbThis.showUnloading = oGbThis.unloadingDetails.length > 0;
        oGbThis.showdrs = oGbThis.drsDetails.length > 0;
        oGbThis.showcashmemo = oGbThis.cashmemoDetails.length > 0;
        oGbThis.showlardetails = oGbThis.larDetails.length > 0;
        oGbThis.showCnFirstMile = oGbThis.CnFirstMileDetails.length > 0;
        oGbThis.showStockTransfer = oGbThis.stockTransferDetails.length > 0;
      }
    );
  },

  getBillTrackingResultDataList(): void {
    const request: any = {
      ProcedureName: 'lgt_sp_BillTracking',
      Parms: JSON.stringify({ sBillNo: (oGbThis.searchModelBill.BillNo || '').trim() }),
      SendSessionData: 'false'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', request, true, (res: any) => {
      const p = res?.oDataOutPackets || {};
      oGbThis.billTrackingDetails = p.Result1 || [];
      oGbThis.billTrackingItemDetails = p.Result2 || [];
      oGbThis.billForwardDetails = p.Result3 || [];
      oGbThis.billSubmissionDetails = p.Result4 || [];
      oGbThis.receiptDetails = p.Result5 || [];
      oGbThis.billTrackingColumnDefs = oGbThis.buildTrackingColumns(oGbThis.billTrackingDetails, 'BillTracking');
      oGbThis.billTrackingItemColumnDefs = oGbThis.buildTrackingColumns(oGbThis.billTrackingItemDetails, 'BILLTRACKINGDETAILS');
      oGbThis.billForwardColumnDefs = oGbThis.buildTrackingColumns(oGbThis.billForwardDetails, 'BILLFORWARD');
      oGbThis.billSubmissionColumnDefs = oGbThis.buildTrackingColumns(oGbThis.billSubmissionDetails, 'BILLSUBMISSION');
      oGbThis.receiptColumnDefs = oGbThis.buildTrackingColumns(oGbThis.receiptDetails, 'RECEIPT');
      oGbThis.showBillTracking = oGbThis.billTrackingDetails.length > 0;
      oGbThis.showBillTrackingItem = oGbThis.billTrackingItemDetails.length > 0;
      oGbThis.showBillForward = oGbThis.billForwardDetails.length > 0;
      oGbThis.showBillSubmission = oGbThis.billSubmissionDetails.length > 0;
      oGbThis.showReceipt = oGbThis.receiptDetails.length > 0;
    });
  },

  getLhsTrackingResultDataList(): void {
    const request: any = {
      ProcedureName: 'lgt_sp_Lhs_Tracking',
      Parms: JSON.stringify({ sLhsNo: (oGbThis.searchModelLhs.LhsNo || '').trim() }),
      SendSessionData: 'false'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', request, true, (res: any) => {
      const p = res?.oDataOutPackets || {};
      oGbThis.LhsheadTab = p.Result1 || [];
      oGbThis.LhsDetailsTab = p.Result2 || [];
      oGbThis.LhsLarDetails = p.Result3 || [];
      oGbThis.LhspaymentDetails = p.Result4 || [];
      oGbThis.lhsTabColumnDefs = oGbThis.buildTrackingColumns(oGbThis.LhsheadTab, 'LHS_TRACKING');
      oGbThis.lhsTabDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.LhsDetailsTab, 'LHS_TRACKING_DETAILS');
      oGbThis.lhsLarDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.LhsLarDetails, 'LHS_LAR_DETAILS');
      oGbThis.lhsPaymentColumnDefs = oGbThis.buildTrackingColumns(oGbThis.LhspaymentDetails, 'LHS_PAYMENT_DETAILS');
      oGbThis.showLhsHeadTab = oGbThis.LhsheadTab.length > 0;
      oGbThis.showLhsDetailsTab = oGbThis.LhsDetailsTab.length > 0;
      oGbThis.showLhsLarDetails = oGbThis.LhsLarDetails.length > 0;
      oGbThis.showLhsPayment = oGbThis.LhspaymentDetails.length > 0;
    });
  },
  getGdmTrackingResultDataList(): void {
    const request: any = {
      ProcedureName: 'lgt_sp_Gdm_Tracking',
      Parms: JSON.stringify({ sGdmNo: (oGbThis.searchModelGdm.GdmNo || '').trim() }),
      SendSessionData: 'false'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', request, true, (res: any) => {
      const p = res?.oDataOutPackets || {};
      oGbThis.gdmHeadDetails = p.Result1 || [];
      oGbThis.gdmItemDetails = p.Result2 || [];
      oGbThis.gdmLarDetailsTab = p.Result3 || [];
      oGbThis.gdmHeadColumnDefs = oGbThis.buildTrackingColumns(oGbThis.gdmHeadDetails, 'GDM_TRACKING');
      oGbThis.gdmDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.gdmItemDetails, 'GDM_TRACKING_DETAILS');
      oGbThis.gdmLarDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.gdmLarDetailsTab, 'GDM_LAR_DETAILS');
      oGbThis.showGdmHead = oGbThis.gdmHeadDetails.length > 0;
      oGbThis.showGdmDetails = oGbThis.gdmItemDetails.length > 0;
      oGbThis.showGdmLarDetailsTab = oGbThis.gdmLarDetailsTab.length > 0;
    });
  },
  getLarTrackingResultDataList(): void {
    const request: any = {
      ProcedureName: 'lgt_sp_Lar_Tracking',
      Parms: JSON.stringify({ sLarNo: (oGbThis.searchModelLar.LarNo || '').trim() }),
      SendSessionData: 'false'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', request, true, (res: any) => {
      const p = res?.oDataOutPackets || {};
      oGbThis.larHeadDetails = p.Result1 || [];
      oGbThis.larItemDetails = p.Result2 || [];
      oGbThis.larExtraDetails = p.Result3 || [];
      oGbThis.larHeadColumnDefs = oGbThis.buildTrackingColumns(oGbThis.larHeadDetails, 'LAR_TRACKING');
      oGbThis.larDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.larItemDetails, 'LAR_TRACKING_DETAILS');
      oGbThis.larExtraDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.larExtraDetails, 'LAR_TRACKING_EXTRA_DETAILS');
      oGbThis.showLarHead = oGbThis.larHeadDetails.length > 0;
      oGbThis.showLarDetailsTab = oGbThis.larItemDetails.length > 0;
      oGbThis.showLarExtraDetails = oGbThis.larExtraDetails.length > 0;
    });
  },
  getFirstMileTrackingResultDataList(): void {
    const request: any = {
      ProcedureName: 'lgt_sp_tracking_firstmile',
      Parms: JSON.stringify({
        sFirstMileNo: (oGbThis.searchModelFirstMile.FirstMileNo || '').trim()
      }),
      SendSessionData: 'false'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', request, true, (res: any) => {
      const p = res?.oDataOutPackets || {};
      oGbThis.firstMileHeadDetails = p.Result1 || [];
      oGbThis.firstMileItemDetails = p.Result2 || [];
      oGbThis.firstMileHeadColumnDefs = oGbThis.buildTrackingColumns(oGbThis.firstMileHeadDetails, 'FIRSTMILE_TRACKING');
      oGbThis.firstMileDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.firstMileItemDetails, 'FIRSTMILE_TRACKING_DETAILS');
      oGbThis.showFirstMileHead = oGbThis.firstMileHeadDetails.length > 0;
      oGbThis.showFirstMileDetails = oGbThis.firstMileItemDetails.length > 0;
    });
  },
  getDrsTrackingResultDataList(): void {
    const request: any = {
      ProcedureName: 'lgt_sp_DRS_Tracking',
      Parms: JSON.stringify({
        sDrsNo: (oGbThis.searchModelDrs.DrsNo || '').trim()
      }),
      SendSessionData: 'false'
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', 'executesp', request, true, (res: any) => {
      const p = res?.oDataOutPackets || {};
      oGbThis.drsHeadDetails = p.Result1 || [];
      oGbThis.drsItemDetails = p.Result2 || [];
      oGbThis.drsHeadColumnDefs = oGbThis.buildTrackingColumns(oGbThis.drsHeadDetails, 'DRS_TRACKING');
      oGbThis.drsDetailsColumnDefs = oGbThis.buildTrackingColumns(oGbThis.drsItemDetails, 'DRS_TRACKING_DETAILS');
      oGbThis.showDrsHead = oGbThis.drsHeadDetails.length > 0;
      oGbThis.showDrsDetails = oGbThis.drsItemDetails.length > 0;
    });
  }
};
