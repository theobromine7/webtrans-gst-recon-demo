import { Component, OnInit, ViewEncapsulation } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { GridReportParameters, GridReportApiContext, LogisticSessionData } from 'src/app/framework/core/core-models';
import { ColDef } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { GlobalDomainUtilityService } from '../../global/global-domain-utility.service';
import { Console } from 'console';
import { MatDialog } from '@angular/material/dialog';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';


let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'tracking_cn';
let sGbReportNameBill = 'bill_tracking_main';
let sGbReportNameLhs = 'tracking_lhs_main';
let sGbReportNameGdm = 'tracking_gdm_main';
let sGbReportNameLar = 'tracking_lar_main';
let sGbReportNameFirstMile = 'tracking_firstmile_main';
let sGbReportNameDrs = 'tracking_drs_main';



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

  oReportConfigMetaDataLar: any = {};








  // first mile tab

  firstMileHeadDetails: any[] = [];
  firstMileItemDetails: any[] = [];

  showFirstMileHead: boolean = false;
  showFirstMileDetails: boolean = false;

  firstMileHeadColumnDefs: ColDef[] = [];
  firstMileDetailsColumnDefs: ColDef[] = [];

  oReportConfigMetaDataFirstMile: any = {};


  // DRS TAB

  drsHeadDetails: any[] = [];
  drsItemDetails: any[] = [];

  showDrsHead: boolean = false;
  showDrsDetails: boolean = false;

  drsHeadColumnDefs: ColDef[] = [];
  drsDetailsColumnDefs: ColDef[] = [];

  oReportConfigMetaDataDrs: any = {};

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

  lPageDataLoaded: Promise<boolean>;

  oReportConfigMetaDataCN: any = {};
  oReportConfigMetaDataBill: any = {};
  oReportConfigMetaDataLhs: any = {};
  oReportConfigMetaDataGdm: any = {};
  oReportConfigMetaDataLhsLar: any = {};

  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  ngOnInit(): void {
    oGbThis = this;

    this.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getPageData('Docket');
    oGbThis.getPageDataBill('BillTracking');
    oGbThis.getPageDataLhs('LHS_TRACKING');
    oGbThis.getPageDataGdm('GDM_TRACKING');
    oGbThis.getPageDataLar('LAR_TRACKING');
    oGbThis.getPageDataFirstMile('FIRSTMILE_TRACKING');
    oGbThis.getPageDataDrs('DRS_TRACKING');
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


  getPageData(gridType?: string): void {
    const oDataInPackets: any = {
      ReportName: sGbReportName,
      AppVariableNames: 'LGT_USE_ALL_DATA_PRIV_CLASSES',
      AppListRefNames: 'LR_PAYMENT_TYPES'
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,
      // (res: any) => {
      //   oGbThis.lPageDataLoaded = Promise.resolve(true);

      //   oGbThis.oAppVariables = JSON.parse(res.DataOutPackets['AppVariables']);
      //   oGbThis.oAppDataLists = JSON.parse(res.DataOutPackets['DropdownList']);
      //   oGbThis.oReportConfigMetaData = JSON.parse(res.DataOutPackets['ReportConfigMetaData']);

      //   ManageStandard.setup(gridType);
      // }

      (res: any) => {

        console.log('FULL RESPONSE => ', res);
        console.log('DataOutPackets => ', res.DataOutPackets);

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oAppVariables =
          res?.DataOutPackets?.['AppVariables']
            ? JSON.parse(res.DataOutPackets['AppVariables'])
            : {};

        oGbThis.oAppDataLists =
          res?.DataOutPackets?.['DropdownList']
            ? JSON.parse(res.DataOutPackets['DropdownList'])
            : {};

        oGbThis.oReportConfigMetaDataCN =
          res?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(res.DataOutPackets['ReportConfigMetaData'])
            : {};

        ManageStandard.setup(gridType);
      }
    );
  }

  getPageDataBill(gridType?: string): void {
    const oDataInPackets: any = {
      ReportName: sGbReportNameBill,
      AppVariableNames: 'LGT_USE_ALL_DATA_PRIV_CLASSES',
      AppListRefNames: 'LR_PAYMENT_TYPES'
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,

      (res: any) => {

        console.log('FULL RESPONSE => ', res);
        console.log('DataOutPackets => ', res.DataOutPackets);

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oAppVariables =
          res?.DataOutPackets?.['AppVariables']
            ? JSON.parse(res.DataOutPackets['AppVariables'])
            : {};

        oGbThis.oAppDataLists =
          res?.DataOutPackets?.['DropdownList']
            ? JSON.parse(res.DataOutPackets['DropdownList'])
            : {};

        oGbThis.oReportConfigMetaDataBill = res?.DataOutPackets?.['ReportConfigMetaData'] ? JSON.parse(res.DataOutPackets['ReportConfigMetaData']) : {};

        ManageStandard.setup(gridType);
      }
    );
  }

  getPageDataLhs(gridType?: string): void {
    const oDataInPackets: any = {
      ReportName: sGbReportNameLhs,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,

      (res: any) => {

        console.log('FULL RESPONSE => ', res);
        console.log('DataOutPackets => ', res.DataOutPackets);

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oAppVariables =
          res?.DataOutPackets?.['AppVariables']
            ? JSON.parse(res.DataOutPackets['AppVariables'])
            : {};

        oGbThis.oAppDataLists =
          res?.DataOutPackets?.['DropdownList']
            ? JSON.parse(res.DataOutPackets['DropdownList'])
            : {};

        oGbThis.oReportConfigMetaDataLhs = res?.DataOutPackets?.['ReportConfigMetaData'] ? JSON.parse(res.DataOutPackets['ReportConfigMetaData']) : {};

        ManageStandard.setup(gridType);
      }
    );
  }

  getPageDataGdm(gridType?: string): void {

    const oDataInPackets: any = {

      ReportName: sGbReportNameGdm,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,

      (res: any) => {

        console.log('GDM PAGE DATA => ', res);

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oAppVariables =
          res?.DataOutPackets?.['AppVariables']
            ? JSON.parse(res.DataOutPackets['AppVariables'])
            : {};

        oGbThis.oAppDataLists =
          res?.DataOutPackets?.['DropdownList']
            ? JSON.parse(res.DataOutPackets['DropdownList'])
            : {};

        oGbThis.oReportConfigMetaDataGdm =
          res?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(res.DataOutPackets['ReportConfigMetaData'])
            : {};

        ManageStandard.setup(gridType);
      }
    );
  }
  getPageDataLar(gridType?: string): void {

    const oDataInPackets: any = {

      ReportName: sGbReportNameLar,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,

      (res: any) => {

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oReportConfigMetaDataLar =
          res?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(res.DataOutPackets['ReportConfigMetaData'])
            : {};

        ManageStandard.setup(gridType);
      }
    );
  }
  getPageDataFirstMile(gridType?: string): void {

    const oDataInPackets: any = {

      ReportName: sGbReportNameFirstMile,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,

      (res: any) => {

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oReportConfigMetaDataFirstMile =
          res?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(res.DataOutPackets['ReportConfigMetaData'])
            : {};

        ManageStandard.setup(gridType);
      }
    );
  }

  getPageDataDrs(gridType?: string): void {

    const oDataInPackets: any = {

      ReportName: sGbReportNameDrs,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataInPackets,
      true,

      (res: any) => {

        oGbThis.lPageDataLoaded = Promise.resolve(true);

        oGbThis.oReportConfigMetaDataDrs =
          res?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(res.DataOutPackets['ReportConfigMetaData'])
            : {};

        ManageStandard.setup(gridType);
      }
    );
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


}

let ManageStandard: any = {

  setup: function (gridType?: string): void {

    let cols: any[] = [];

    // =========================
    // PICK CORRECT METADATA
    // =========================

    if (
      gridType === 'BillTracking' ||
      gridType === 'BILLTRACKINGDETAILS' ||
      gridType === 'BILLFORWARD' ||
      gridType === 'BILLSUBMISSION' ||
      gridType === 'RECEIPT'
    ) {

      cols =
        oGbThis.oReportConfigMetaDataBill?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];

    }
    else if (
      gridType === 'LHS_TRACKING' ||
      gridType === 'LHS_TRACKING_DETAILS' ||
      gridType === 'LHS_LAR_DETAILS' ||
      gridType === 'LHS_PAYMENT_DETAILS'
      
    ) {

      cols =
        oGbThis.oReportConfigMetaDataLhs?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];

    }
    else if (
      gridType === 'GDM_TRACKING' ||
      gridType === 'GDM_TRACKING_DETAILS' ||
      gridType === 'GDM_LAR_DETAILS'
    ) {

      cols =
        oGbThis.oReportConfigMetaDataGdm?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];

    }
    else if (
      gridType === 'LAR_TRACKING' ||
      gridType === 'LAR_TRACKING_DETAILS' ||
      gridType === 'LAR_TRACKING_EXTRA_DETAILS'
    ) {

      cols =
        oGbThis.oReportConfigMetaDataLar?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];
    }
    else if (
      gridType === 'FIRSTMILE_TRACKING' ||
      gridType === 'FIRSTMILE_TRACKING_DETAILS'
    ) {

      cols =
        oGbThis.oReportConfigMetaDataFirstMile
          ?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];
    }
    else if (
      gridType === 'DRS_TRACKING' ||
      gridType === 'DRS_TRACKING_DETAILS'
    ) {

      cols =
        oGbThis.oReportConfigMetaDataDrs
          ?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];
    }

    else {

      cols =
        oGbThis.oReportConfigMetaDataCN?.reportDashboardColumnsConfig
          ?.ColumnDefinations || [];

    }

    // =========================
    // PROCESS COLUMN DEFINITIONS
    // =========================

    GlobalDomainUtilityService.processAgGridColumnDefinations(
      cols,
      oGbThis.sGbLegacySessionId,
      oGbThis.oRouter,
      oGbThis
    );

    cols = cols.map((col: ColDef) => ({
      ...col,
      width: col.width || 200,
      minWidth: col.minWidth || 150,
      flex: undefined,
      maxWidth: col.maxWidth || undefined,
      cellClass: [col.cellClass, 'tracking-grid-cell'].filter(Boolean).join(' ')
    }));

    if (gridType === 'LAR' || gridType === 'LARDETAILS') {
      cols = cols.map((col: any) => {
        if (col.field === 'lar_number' || col.field === 'lar_no') {
          return {
            ...col,
            cellRenderer: (params: any) => {
              const value = params.value || params.data?.lar_number || params.data?.lar_no || '';
              const entityRowId = params.data?.lar_row_id || params.data?.lar_rowid || params.data?.EntityRowId;
              const gdmId = params.data?.gdm_no || params.data?.gdm_id || params.data?.GDMID || params.data?.gdm_no_row_id;

              if (!entityRowId) {
                return value;
              }

              const sessionId = encodeURIComponent(oGbThis.sGbLegacySessionId || '');
              let href = `/App/LAREntry?LegacySessionId=${sessionId}&EntityRowId=${encodeURIComponent(entityRowId)}`;
              if (gdmId) {
                href += `&GDMID=${encodeURIComponent(gdmId)}`;
              }

              const anchor = document.createElement('a');
              anchor.href = href;
              anchor.target = '_blank';
              anchor.rel = 'noopener noreferrer';
              anchor.textContent = value;
              anchor.style.color = '#7b7dfa';
              anchor.style.textDecoration = 'underline';
              anchor.style.cursor = 'pointer';

              anchor.addEventListener('click', (event: MouseEvent) => {
                event.preventDefault();
                event.stopPropagation();
                window.open(href, '_blank', 'noopener');
              });

              return anchor;
            }
          };
        }

        return col;
      });
    }

    if (gridType === 'STOCK_TRANSR') {
      cols = cols.map((col: any) => {
        if (col.field === 'transferno') {
          return {
            ...col,
            cellRenderer: (params: any) => {
              const value = params.value || params.data?.transferno || '';
              const entityRowId = params.data?.row_id;

              if (!entityRowId) {
                return value;
              }

              const sessionId = encodeURIComponent(oGbThis.sGbLegacySessionId || '');
              const href = `/App/StockTransferEntry?LegacySessionId=${sessionId}&EntityRowId=${encodeURIComponent(entityRowId)}&PageSource=TRANSFER`;

              const anchor = document.createElement('a');
              anchor.href = href;
              anchor.target = '_blank';
              anchor.rel = 'noopener noreferrer';
              anchor.textContent = value;
              anchor.style.color = '#7b7dfa';
              anchor.style.textDecoration = 'underline';
              anchor.style.cursor = 'pointer';

              anchor.addEventListener('click', (event: MouseEvent) => {
                event.preventDefault();
                event.stopPropagation();
                window.open(href, '_blank', 'noopener');
              });

              return anchor;
            }
          };
        }

        return col;
      });
    }

    // =========================
    // CN TAB
    // =========================

    // Add Show POD button first

    if (gridType === 'Docket') {

      cols.unshift({

        headerName: 'Actions',

        field: 'actions',

        width: 130,

        cellRenderer: (params: any) => {

          if (params.data?.is_pod_created == 1) {

            const button = document.createElement('button');

            button.innerText = "Show POD";

            button.className = "btn btn-sm btn-outline-primary";


            button.addEventListener('click', () => {

              oGbThis.openPOD(params.data);

            });


            return button;
          }


          return '';

        }

      });


      oGbThis.dktColumnDefs = [...cols];

    }

    if (gridType === 'LHS') {
      oGbThis.lhsColumnDefs = [...cols];
    }

    if (gridType === 'Bill') {
      oGbThis.billColumnDefs = [...cols];
    }

    if (gridType === 'POD') {
      oGbThis.podColumnDefs = [...cols];
    }

    if (gridType === 'LR') {
      oGbThis.lrColumnDefs = [...cols];
    }

    if (gridType === 'DRS') {
      oGbThis.drsColumnDefs = [...cols];
    }

    if (gridType === 'CM') {
      oGbThis.cashmemoColumnDefs = [...cols];
    }

    if (gridType === 'LARDETAILS') {
      oGbThis.lardetailsColumnDefs = [...cols];
    }

    if (gridType === 'LAR') {
      oGbThis.unloadingColumnDefs = [...cols];
    }
    if (gridType === 'CNFIRSTMILE') {
      oGbThis.cnFirstMileColumnDefs = [...cols];
    }

    if (gridType === 'STOCK_TRANSR') {
      oGbThis.stockTransferColumnDefs = [...cols];
    }

    // =========================
    // BILL TAB
    // =========================  

    if (gridType === 'BillTracking') {
      oGbThis.billTrackingColumnDefs = [...cols];
    }

    if (gridType === 'BILLTRACKINGDETAILS') {
      oGbThis.billTrackingItemColumnDefs = [...cols];
    }

    if (gridType === 'BILLFORWARD') {
      oGbThis.billForwardColumnDefs = [...cols];
    }

    if (gridType === 'BILLSUBMISSION') {
      oGbThis.billSubmissionColumnDefs = [...cols];
    }

    if (gridType === 'RECEIPT') {
      oGbThis.receiptColumnDefs = [...cols];
    }

    // =========================
    // LHS TAB
    // =========================

    if (gridType === 'LHS_TRACKING') {
      oGbThis.lhsTabColumnDefs = [...cols];
    }

    if (gridType === 'LHS_TRACKING_DETAILS') {
      oGbThis.lhsTabDetailsColumnDefs = [...cols];
    }

    if (gridType === 'LHS_LAR_DETAILS') {

      oGbThis.lhsLarDetailsColumnDefs = [...cols];

    }

     if (gridType === 'LHS_PAYMENT_DETAILS') {

      oGbThis.lhsPaymentColumnDefs = [...cols];

    }

    

    // Gdm tab

    if (gridType === 'GDM_TRACKING') {
      oGbThis.gdmHeadColumnDefs = [...cols];
    }

    if (gridType === 'GDM_TRACKING_DETAILS') {
      oGbThis.gdmDetailsColumnDefs = [...cols];
    }
    if (gridType === 'GDM_LAR_DETAILS') {
      oGbThis.gdmLarDetailsColumnDefs = [...cols];
    }

    // Lar tab
    if (gridType === 'LAR_TRACKING') {
      oGbThis.larHeadColumnDefs = [...cols];
    }

    if (gridType === 'LAR_TRACKING_DETAILS') {
      oGbThis.larDetailsColumnDefs = [...cols];
    }
    if (gridType === 'LAR_TRACKING_EXTRA_DETAILS') {
      oGbThis.larExtraDetailsColumnDefs = [...cols];
    }

    // First Mile tab
    if (gridType === 'FIRSTMILE_TRACKING') {
      oGbThis.firstMileHeadColumnDefs = [...cols];
    }

    if (gridType === 'FIRSTMILE_TRACKING_DETAILS') {
      oGbThis.firstMileDetailsColumnDefs = [...cols];
    }
    if (gridType === 'DRS_TRACKING') {
      oGbThis.drsHeadColumnDefs = [...cols];
    }

    if (gridType === 'DRS_TRACKING_DETAILS') {
      oGbThis.drsDetailsColumnDefs = [...cols];
    }

  },



  getReportResultDataList(): void {
    sGbReportName = "tracking_lhs";
    oGbThis.getPageData('LHS')
    sGbReportName = "tracking_pod";
    oGbThis.getPageData('POD')
    sGbReportName = "tracking_bill";
    oGbThis.getPageData('Bill')
    sGbReportName = "tracking_cn";     // --
    oGbThis.getPageData('LR')
    sGbReportName = "tracking_drs";
    oGbThis.getPageData('DRS')
    sGbReportName = "tracking_cm";
    oGbThis.getPageData('CM')
    sGbReportName = "tracking_lar_details";
    oGbThis.getPageData('LARDETAILS')
    sGbReportName = "tracking_lar";
    oGbThis.getPageData('LAR')
    sGbReportName = "tracking_firstmile_cn";
    oGbThis.getPageData('CNFIRSTMILE');
    sGbReportName = "tracking_stock_transfer";
    oGbThis.getPageData('STOCK_TRANSR');

    const oDataInPackets: GridReportParameters = {
      ReportName: sGbReportName,
      ReportSqlParameters: JSON.stringify({
        ewayBillNo: oGbThis.searchModel.ewayBillNo,
        refNo: oGbThis.searchModel.refNo,
        dktId: oGbThis.searchModel.dktId
      }),
      ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
      ReportLogicalSqlId: oGbThis.oReportConfigMetaDataCN.LogicalSqlId,
      ReportDisplayColumns: "",
      ReportUniqueField: oGbThis.oReportConfigMetaDataCN.reportDashboardColumnsConfig.ReportUniqueColumn,
      ReportResultData: '',
      ReportUseAllData: '0'
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGridReportWrapperResult',
      oDataInPackets,
      true,
      (res: any) => {

        const data = res.oDataOutPackets?.Result1 || [];

        oGbThis.showPOD = false;
        oGbThis.showBill = false;
        oGbThis.showLhs = false;
        oGbThis.showUnloading = false;
        oGbThis.showdrs = false;
        oGbThis.showcashmemo = false;
        oGbThis.showlardetails = false;
        oGbThis.showStockTransfer = false;

        if (data.length > 0) {

          oGbThis.dktDetails = res.oDataOutPackets?.Result1 || [];
          oGbThis.lhsDetails = res.oDataOutPackets?.Result2 || [];
          oGbThis.podDetails = res.oDataOutPackets?.Result3 || [];
          oGbThis.CnFirstMileDetails = res.oDataOutPackets?.Result4 || [];
          oGbThis.unloadingDetails = res.oDataOutPackets?.Result5 || [];
          oGbThis.larDetails = res.oDataOutPackets?.Result6 || [];
          oGbThis.drsDetails = res.oDataOutPackets?.Result7 || [];
          oGbThis.cashmemoDetails = res.oDataOutPackets?.Result8 || [];
          oGbThis.billDetails = res.oDataOutPackets?.Result9 || [];
          oGbThis.stockTransferDetails = res.oDataOutPackets?.Result10 || [];

          console.log('Data Out Packets All Result Lr => ',  res.oDataOutPackets);
          console.log('Lr Tracking => ', oGbThis.dktDetails);
          console.log('First Mile Details => ', oGbThis.CnFirstMileDetails);
          console.log('CN LHS Details => ', oGbThis.lhsDetails);
          console.log('lhsDetails length', oGbThis.lhsDetails.length);
          console.log('Stock Transfer Details', oGbThis.stockTransferDetails);


          oGbThis.showPOD = oGbThis.podDetails.length > 0;
          oGbThis.showBill = oGbThis.billDetails.length > 0;
          oGbThis.showLhs = oGbThis.lhsDetails.length > 0;
          oGbThis.showUnloading = oGbThis.unloadingDetails.length > 0;
          oGbThis.showdrs = oGbThis.drsDetails.length > 0;
          oGbThis.showcashmemo = oGbThis.cashmemoDetails.length > 0;
          oGbThis.showlardetails = oGbThis.larDetails.length > 0;
          oGbThis.showCnFirstMile = oGbThis.CnFirstMileDetails.length > 0;
          oGbThis.showStockTransfer = oGbThis.stockTransferDetails.length > 0;

        } else {

          oGbThis.dktDetails = data;
          oGbThis.collectionDetails = [];
          oGbThis.transferDetails = [];
          oGbThis.lhsDetails = [];
          oGbThis.podDetails = [];
          oGbThis.CnFirstMileDetails = [];
          oGbThis.unloadingDetails = [];
          oGbThis.larDetails = [];
          oGbThis.drsDetails = [];
          oGbThis.cashmemoDetails = [];
          oGbThis.billDetails = [];
          oGbThis.stockTransferDetails = [];
        }
      }
    );
  },

  getBillTrackingResultDataList(): void {
    sGbReportNameBill = "bill_tracking_main";
    oGbThis.getPageDataBill('BillTracking');
    sGbReportNameBill = "bill_tracking_details";
    oGbThis.getPageDataBill('BILLTRACKINGDETAILS');
    sGbReportNameBill = "bill_forwd_tracking";
    oGbThis.getPageDataBill('BILLFORWARD');
    sGbReportNameBill = "bill_submission_tracking";
    oGbThis.getPageDataBill('BILLSUBMISSION');
    sGbReportNameBill = "receipt_tracking";
    oGbThis.getPageDataBill('RECEIPT')

    const oDataPagePackets: any = {
      ReportName: sGbReportNameBill,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGridReportPageData',
      oDataPagePackets,
      true,

      (pageRes: any) => {

        oGbThis.oReportConfigMetaDataBill = pageRes?.DataOutPackets?.['ReportConfigMetaData'] ? JSON.parse(pageRes.DataOutPackets['ReportConfigMetaData']) : {};
        const oDataInPackets: GridReportParameters = {
          ReportName: sGbReportNameBill,
          ReportSqlParameters: JSON.stringify({ sBillNo: oGbThis.searchModelBill.BillNo }),
          ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
          ReportLogicalSqlId: oGbThis.oReportConfigMetaDataBill?.LogicalSqlId,
          ReportDisplayColumns: "",
          ReportUniqueField: oGbThis.oReportConfigMetaDataBill?.reportDashboardColumnsConfig?.ReportUniqueColumn,
          ReportResultData: '',
          ReportUseAllData: '0'
        };

        oGbThis.oRestApiService.getPostApiResponse(

          sGbComponentId,
          'getGridReportWrapperResult',
          oDataInPackets,
          true,

          (res: any) => {

            console.log('BILL RESULT => ', res);

            oGbThis.billTrackingDetails = res?.oDataOutPackets?.Result1 || [];       // Head
            oGbThis.billTrackingItemDetails = res?.oDataOutPackets?.Result2 || [];   // Details


            console.log('Result3 billTrackingItemDetails Data =>', oGbThis.billTrackingItemDetails);
            console.log('Result3 billTrackingItemDetails Count =>', oGbThis.billTrackingItemDetails.length);
            console.log('billTrackingItemDetails Columns =>', oGbThis.drsDetailsColumnDefs);
            console.log('Show billTrackingItemDetails Grid =>', oGbThis.showBillTrackingItem);

            oGbThis.billForwardDetails = res?.oDataOutPackets?.Result3 || [];
            oGbThis.billSubmissionDetails = res?.oDataOutPackets?.Result4 || [];
            oGbThis.receiptDetails = res?.oDataOutPackets?.Result5 || [];


            oGbThis.showBillTracking = oGbThis.billTrackingDetails.length > 0;
            oGbThis.showBillTrackingItem = oGbThis.billTrackingItemDetails.length > 0;
            oGbThis.showBillForward = oGbThis.billForwardDetails.length > 0;
            oGbThis.showBillSubmission = oGbThis.billSubmissionDetails.length > 0;
            oGbThis.showReceipt = oGbThis.receiptDetails.length > 0;

          }
        );
      }
    );
  },

  getLhsTrackingResultDataList(): void {

    sGbReportNameLhs = "tracking_lhs_main";
    oGbThis.getPageDataLhs('LHS_TRACKING');
    sGbReportNameLhs = "tracking_lhs_details_main";
    oGbThis.getPageDataLhs('LHS_TRACKING_DETAILS');
    sGbReportNameLhs = "tracking_lhs_lar_details";
    oGbThis.getPageDataLhs('LHS_LAR_DETAILS');
     sGbReportNameLhs = "tracking_lhs_payment_details";
    oGbThis.getPageDataLhs('LHS_PAYMENT_DETAILS');


    const oDataPagePackets: any = { ReportName: sGbReportNameLhs, AppVariableNames: '', AppListRefNames: '' };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getGridReportPageData', oDataPagePackets, true,

      (pageRes: any) => {

        console.log('LHS PAGE DATA => ', pageRes);

        oGbThis.oReportConfigMetaDataLhs = pageRes?.DataOutPackets?.['ReportConfigMetaData']
          ? JSON.parse(pageRes.DataOutPackets['ReportConfigMetaData']) : {};

        const oDataInPackets: GridReportParameters = {

          ReportName: sGbReportNameLhs,
          ReportSqlParameters: JSON.stringify({ sLhsNo: oGbThis.searchModelLhs.LhsNo }),
          ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
          ReportLogicalSqlId: oGbThis.oReportConfigMetaDataLhs?.LogicalSqlId,
          ReportDisplayColumns: "",
          ReportUniqueField: oGbThis.oReportConfigMetaDataLhs?.reportDashboardColumnsConfig?.ReportUniqueColumn || "",
          ReportResultData: '',
          ReportUseAllData: '0'
        };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getGridReportWrapperResult', oDataInPackets, true,

          (res: any) => {

            console.log('LHS RESULT => ', res);

            oGbThis.LhsheadTab = [...(res?.oDataOutPackets?.Result1 || [])];
            oGbThis.LhsDetailsTab = [...(res?.oDataOutPackets?.Result2 || [])];
            oGbThis.LhsLarDetails = [...(res?.oDataOutPackets?.Result3 || [])];
            oGbThis.LhspaymentDetails = [...(res?.oDataOutPackets?.Result4 || [])];


            oGbThis.showLhsHeadTab = oGbThis.LhsheadTab.length > 0;
            oGbThis.showLhsDetailsTab = oGbThis.LhsDetailsTab.length > 0;
            oGbThis.showLhsLarDetails = oGbThis.LhsLarDetails.length > 0;
            oGbThis.showLhsPayment = oGbThis.LhspaymentDetails.length > 0;

            console.log('Result 2 => ', oGbThis.LhsDetailsTab);

          }
        );
      }
    );
  },
  getGdmTrackingResultDataList(): void {

    sGbReportNameGdm = "tracking_gdm_main";
    oGbThis.getPageDataGdm('GDM_TRACKING');

    sGbReportNameGdm = "tracking_gdm_details";
    oGbThis.getPageDataGdm('GDM_TRACKING_DETAILS');

    sGbReportNameGdm = "tracking_Gdm_Lar_Details";
    oGbThis.getPageDataGdm('GDM_LAR_DETAILS');

    const oDataPagePackets: any = {

      ReportName: sGbReportNameGdm,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getGridReportPageData', oDataPagePackets, true,
      (pageRes: any) => {

        console.log('GDM PAGE DATA => ', pageRes);

        oGbThis.oReportConfigMetaDataGdm = pageRes?.DataOutPackets?.['ReportConfigMetaData']
          ? JSON.parse(pageRes.DataOutPackets['ReportConfigMetaData']) : {};

        const oDataInPackets: GridReportParameters = {

          ReportName: sGbReportNameGdm,
          ReportSqlParameters: JSON.stringify({ sGdmNo: oGbThis.searchModelGdm.GdmNo }),
          ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
          ReportLogicalSqlId: oGbThis.oReportConfigMetaDataGdm?.LogicalSqlId,
          ReportDisplayColumns: "",
          ReportUniqueField: oGbThis.oReportConfigMetaDataGdm?.reportDashboardColumnsConfig?.ReportUniqueColumn || "",
          ReportResultData: '',
          ReportUseAllData: '0'
        };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, 'getGridReportWrapperResult', oDataInPackets, true,

          (res: any) => {

            console.log('GDM RESULT => ', res);

            oGbThis.gdmHeadDetails = [...(res?.oDataOutPackets?.Result1 || [])];
            oGbThis.gdmItemDetails = [...(res?.oDataOutPackets?.Result2 || [])];
            oGbThis.gdmLarDetailsTab = [...(res?.oDataOutPackets?.Result3 || [])];

            oGbThis.showGdmHead = oGbThis.gdmHeadDetails.length > 0;
            oGbThis.showGdmDetails = oGbThis.gdmItemDetails.length > 0;
            oGbThis.showGdmLarDetailsTab = oGbThis.gdmLarDetailsTab.length > 0;
          }
        );
      }
    );
  },
  getLarTrackingResultDataList(): void {

    sGbReportNameLar = "tracking_lar_main";
    oGbThis.getPageDataLar('LAR_TRACKING');

    sGbReportNameLar = "tracking_lar_tab_details";
    oGbThis.getPageDataLar('LAR_TRACKING_DETAILS');

    sGbReportNameLar = "tracking_lar_extra_details";
    oGbThis.getPageDataLar('LAR_TRACKING_EXTRA_DETAILS');

    const oDataPagePackets: any = {

      ReportName: sGbReportNameLar,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataPagePackets,
      true,

      (pageRes: any) => {

        console.log('LAR PAGE DATA => ', pageRes);

        oGbThis.oReportConfigMetaDataLar =
          pageRes?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(pageRes.DataOutPackets['ReportConfigMetaData'])
            : {};

        const oDataInPackets: GridReportParameters = {

          ReportName: sGbReportNameLar,

          ReportSqlParameters: JSON.stringify({
            sLarNo: oGbThis.searchModelLar.LarNo
          }),

          ReportApiContext: GridReportApiContext.RunReportOnly.toString(),

          ReportLogicalSqlId:
            oGbThis.oReportConfigMetaDataLar?.LogicalSqlId,

          ReportDisplayColumns: "",

          ReportUniqueField:
            oGbThis.oReportConfigMetaDataLar
              ?.reportDashboardColumnsConfig
              ?.ReportUniqueColumn || "",

          ReportResultData: '',

          ReportUseAllData: '0'
        };

        oGbThis.oRestApiService.getPostApiResponse(

          sGbComponentId,
          'getGridReportWrapperResult',
          oDataInPackets,
          true,

          (res: any) => {

            console.log('LAR RESULT => ', res);

            oGbThis.larHeadDetails =
              [...(res?.oDataOutPackets?.Result1 || [])];

            oGbThis.larItemDetails =
              [...(res?.oDataOutPackets?.Result2 || [])];

            oGbThis.larExtraDetails =
              [...(res?.oDataOutPackets?.Result3 || [])];

            console.log('Result3 Data =>', oGbThis.larExtraDetails);
            console.log('Result3 Count =>', oGbThis.larExtraDetails.length);
            console.log('Extra Columns =>', oGbThis.larExtraDetailsColumnDefs);
            console.log('Show Extra Grid =>', oGbThis.showLarExtraDetails);


            oGbThis.larItemDetails = res?.oDataOutPackets?.Result2 || [];

            console.log(oGbThis.larItemDetails);
            console.log(Array.isArray(oGbThis.larItemDetails));

            oGbThis.showLarHead =
              oGbThis.larHeadDetails.length > 0;

            oGbThis.showLarDetailsTab =
              oGbThis.larItemDetails.length > 0;

            oGbThis.showLarExtraDetails =
              oGbThis.larExtraDetails.length > 0;
          }
        );
      }
    );
  },
  getFirstMileTrackingResultDataList(): void {

    sGbReportNameFirstMile = "tracking_firstmile_main";
    oGbThis.getPageDataFirstMile('FIRSTMILE_TRACKING');

    sGbReportNameFirstMile = "tracking_firstmile_details";
    oGbThis.getPageDataFirstMile('FIRSTMILE_TRACKING_DETAILS');

    const oDataPagePackets: any = {

      ReportName: sGbReportNameFirstMile,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataPagePackets,
      true,

      (pageRes: any) => {

        oGbThis.oReportConfigMetaDataFirstMile =
          pageRes?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(pageRes.DataOutPackets['ReportConfigMetaData'])
            : {};

        const oDataInPackets: GridReportParameters = {

          ReportName: sGbReportNameFirstMile,

          ReportSqlParameters: JSON.stringify({

            sFirstMileNo:
              oGbThis.searchModelFirstMile.FirstMileNo
          }),

          ReportApiContext: GridReportApiContext.RunReportOnly.toString(),

          ReportLogicalSqlId: oGbThis.oReportConfigMetaDataFirstMile?.LogicalSqlId,

          ReportDisplayColumns: "",
          ReportUniqueField:
            oGbThis.oReportConfigMetaDataFirstMile
              ?.reportDashboardColumnsConfig
              ?.ReportUniqueColumn || "",
          ReportResultData: '',
          ReportUseAllData: '0'
        };

        oGbThis.oRestApiService.getPostApiResponse(
          sGbComponentId,
          'getGridReportWrapperResult',
          oDataInPackets,
          true,

          (res: any) => {

            console.log('FIRSTMILE RESULT => ', res);

            oGbThis.firstMileHeadDetails = [...(res?.oDataOutPackets?.Result1 || [])];

            oGbThis.firstMileItemDetails = [...(res?.oDataOutPackets?.Result2 || [])];

            oGbThis.showFirstMileHead = oGbThis.firstMileHeadDetails.length > 0;

            oGbThis.showFirstMileDetails = oGbThis.firstMileItemDetails.length > 0;

            console.log('FIRSTMILE RESULT =>', res);

            console.log('Result1 =>', res?.oDataOutPackets?.Result1);
            console.log('Result2 =>', res?.oDataOutPackets?.Result2);

            console.log('Head Cols =>', oGbThis.firstMileHeadColumnDefs);
            console.log('Detail Cols =>', oGbThis.firstMileDetailsColumnDefs);
          }
        );
      }
    );
  },
  getDrsTrackingResultDataList(): void {

    sGbReportNameDrs = "tracking_drs_main";
    oGbThis.getPageDataDrs('DRS_TRACKING');

    sGbReportNameDrs = "tracking_drs_details";
    oGbThis.getPageDataDrs('DRS_TRACKING_DETAILS');

    const oDataPagePackets: any = {

      ReportName: sGbReportNameDrs,
      AppVariableNames: '',
      AppListRefNames: ''
    };

    oGbThis.oRestApiService.getPostApiResponse(

      sGbComponentId,
      'getGridReportPageData',
      oDataPagePackets,
      true,

      (pageRes: any) => {

        oGbThis.oReportConfigMetaDataDrs =
          pageRes?.DataOutPackets?.['ReportConfigMetaData']
            ? JSON.parse(pageRes.DataOutPackets['ReportConfigMetaData'])
            : {};

        const oDataInPackets: GridReportParameters = {

          ReportName: sGbReportNameDrs,

          ReportSqlParameters: JSON.stringify({
            sDrsNo: oGbThis.searchModelDrs.DrsNo
          }),

          ReportApiContext:
            GridReportApiContext.RunReportOnly.toString(),

          ReportLogicalSqlId:
            oGbThis.oReportConfigMetaDataDrs?.LogicalSqlId,

          ReportDisplayColumns: "",

          ReportUniqueField:
            oGbThis.oReportConfigMetaDataDrs
              ?.reportDashboardColumnsConfig
              ?.ReportUniqueColumn || "",

          ReportResultData: '',
          ReportUseAllData: '0'
        };

        oGbThis.oRestApiService.getPostApiResponse(

          sGbComponentId,
          'getGridReportWrapperResult',
          oDataInPackets,
          true,

          (res: any) => {

            console.log('DRS RESULT => ', res);

            oGbThis.drsHeadDetails =
              [...(res?.oDataOutPackets?.Result1 || [])];

            oGbThis.drsItemDetails =
              [...(res?.oDataOutPackets?.Result2 || [])];

            console.log('DRS Details Data =>', oGbThis.drsHeadDetails);
            console.log('DRS Item Details Count =>', oGbThis.drsItemDetails.length);
            console.log('DRS Item Details Columns =>', oGbThis.drsItemColumnDefs);
            console.log('Show DRS Item Details Grid =>', oGbThis.showDrsDetails);


            oGbThis.showDrsHead =
              oGbThis.drsHeadDetails.length > 0;

            oGbThis.showDrsDetails =
              oGbThis.drsItemDetails.length > 0;
          }
        );
      }
    );
  }
};
