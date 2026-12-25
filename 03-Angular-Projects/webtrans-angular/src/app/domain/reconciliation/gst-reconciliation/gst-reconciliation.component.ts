import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';

let oGbThis: any = null;
const sGbComponentId = 'LGT_RECON_GST';

@Component({
  selector: 'app-gst-reconciliation',
  templateUrl: './gst-reconciliation.component.html',
  styleUrls: ['./gst-reconciliation.component.css'],
})
export class GstReconciliationComponent implements OnInit {
  @ViewChild('workbenchGrid') workbenchGrid!: AgGridAngular;
  @ViewChild('purchaseGrid') purchaseGrid!: AgGridAngular;
  @ViewChild('gstr3bGrid') gstr3bGrid!: AgGridAngular;
  @ViewChild('itcControlGrid') itcControlGrid!: AgGridAngular;
  @ViewChild('importGrid') importGrid!: AgGridAngular;
  @ViewChild('candidateGrid') candidateGrid!: AgGridAngular;
  @ViewChild('purchaseCandidateGrid') purchaseCandidateGrid!: AgGridAngular;
  @ViewChild('vendorGrid') vendorGrid!: AgGridAngular;
  @ViewChild('exceptionGrid') exceptionGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  lPageReady = false;
  sGbLegacySessionId = '';
  sActiveTab = 'overview';
  sNavSection = 'overview';
  sReconSource = '';
  sSchemaVariant = '';
  sCompanyName = '';
  sCompanyGstin = '';
  aGstinList: any[] = [];
  sGstinPanelOpen = false;
  sNewGstin = '';
  sNewGstinLegalName = '';
  sEmailProvider: any = {};

  // Filters
  sReturnPeriod = '';
  sFromDate = '';
  sToDate = '';
  sOurGstin = '';
  sMatchStatus = '';
  sActionStatus = '';
  sPageNo = 1;
  sPageSize = 25;

  // GSTR-2B purchase workbench
  sPurchaseMatchStatus = '';
  sPurchaseActionStatus = '';
  sPurchasePageNo = 1;
  sPurchasePageSize = 25;
  aPurchaseRows: any[] = [];
  nPurchaseTotalCount = 0;
  sPurchaseFileName = '';
  sPurchaseFileContent = '';
  lPurchaseImportBusy = false;
  lPurchasePreviewBusy = false;
  lPurchasePreviewReady = false;
  aPurchasePreviewRows: any[] = [];
  aPurchaseWarnings: string[] = [];
  aPurchaseErrors: string[] = [];

  // AI exception queue
  sExceptionTypeFilter = '';
  sPurchaseExceptionTypeFilter = '';
  sQueueExceptionType = '';
  sQueueScope = '';
  sQueueActionStatus = 'OPEN';
  sQueueMatchStatus = '';
  nQueuePageNo = 1;
  sQueuePageSize = 50;
  aExceptionRows: any[] = [];
  aQueueByType: any[] = [];
  nExceptionTotalCount = 0;
  aDashboardExceptions: any[] = [];
  lAgentBusy = false;
  sSelectedAiException = '';
  sSelectedAiAction = '';
  sSelectedAiDetail = '';
  sSelectedAiConfidence: any = null;
  oFreshness: any = {};
  lShowAllColumns = false;
  lShowVendors = false;
  lShowAdvancedFilters = false;
  sContextText = '';
  sContextButton = '';
  sContextAction = '';
  oProviderStatus: any = {};
  oNextAction: any = { label: '', action: '' };
  lDrawerOpen = false;
  oDrawerRow: any = null;
  sDrawerContext = '';
  nDrawerIndex = -1;
  lDrawerBusy = false;
  sDrawerReason = '';
  sDrawerNote = '';
  sDrawerReopenReason = '';
  aDrawerCandidates: any[] = [];
  aDrawerHistory: any[] = [];
  lDrawerCandidatesBusy = false;
  aExceptionTypeOptions: Array<{ Code: string; Label: string }> = [
    { Code: 'INVOICE_NUMBER_MISMATCH', Label: 'Invoice number mismatch' },
    { Code: 'DATE_MISMATCH', Label: 'Invoice date mismatch' },
    { Code: 'MISSING_IN_GSTR2B', Label: 'Missing in GSTR-2B' },
    { Code: 'MISSING_IN_WEBTRANS', Label: 'Missing in WebTrans' },
    { Code: 'GST_AMOUNT_MISMATCH', Label: 'GST amount mismatch' },
    { Code: 'DUPLICATE_INVOICE', Label: 'Duplicate invoice' },
    { Code: 'INCORRECT_GSTIN', Label: 'Incorrect GSTIN' },
    { Code: 'RCM_MISMATCH', Label: 'RCM mismatch' },
    { Code: 'INELIGIBLE_ITC', Label: 'Ineligible ITC' },
    { Code: 'MISSING_IN_GSTR1', Label: 'Missing in GSTR-1' },
    { Code: 'MISSING_IN_BOOKS', Label: 'Missing in books' },
    { Code: 'GSTR3B_UNDER_REPORTED', Label: 'GSTR-3B under-reported' },
    { Code: 'GSTR3B_OVER_REPORTED', Label: 'GSTR-3B over-reported' },
    { Code: 'ITC_SHORT_CLAIMED', Label: 'ITC short claimed' },
    { Code: 'ITC_EXCESS_CLAIMED', Label: 'ITC excess claimed' },
    { Code: 'ITC_REVERSAL_MISMATCH', Label: 'ITC reversal mismatch' }
  ];

  // Import
  sFileSource = 'GSTR1';
  sSelectedFileName = '';
  sFileContent = '';
  lImportBusy = false;
  lImportPreviewBusy = false;
  lImportAcknowledged = false;
  oImportPreview: any = null;
  aImportPreviewRows: any[] = [];
  aImportWarnings: string[] = [];
  aImportErrors: string[] = [];
  sPreviewSource = '';
  sPreviewPeriod = '';
  sPreviewGstin = '';
  sPreviewFileName = '';
  nSelectedImportRowId = 0;
  nReplaceImportRowId = 0;
  aImportErrorRows: any[] = [];
  sImportErrorTitle = '';

  // Review / manual match
  aSelectedWorkbenchRows: any[] = [];
  sReviewReason = '';
  sReviewNote = '';
  sReopenReason = '';
  aMatchCandidates: any[] = [];
  aMatchHistory: any[] = [];
  sCandidateSearch = '';
  sCandidateSide = '';
  nCandidateMatchRowId = 0;
  lCandidateBusy = false;
  lMatchBusy = false;

  // Period close
  sPeriodStatus = 'DRAFT';
  oPeriod: any = {};
  sPeriodReason = '';
  sPeriodRemarks = '';

  // Vendor follow-up
  aVendorRows: any[] = [];
  sVendorStatus = 'NOT_STARTED';
  sVendorNote = '';
  sVendorLastContact = '';
  sVendorContactName = '';
  sVendorEmailTo = '';
  sVendorEmailCc = '';
  lEmailBusy = false;
  oEmailPreview: any = null;

  // Manual GSTR-3B entry
  a3BManualRows: any[] = [];

  // Data
  oDashboard: any = {};
  aDashboardStatus: any[] = [];
  aWorkbenchRows: any[] = [];
  aGstr3BControlRows: any[] = [];
  aGstr3BSummaryRows: any[] = [];
  aItcControlRows: any[] = [];
  aImportRows: any[] = [];
  nTotalCount = 0;
  sStatusMsg = '';
  sErrorMsg = '';

  oDefaultColDef: ColDef = {
    filter: true,
    floatingFilter: true,
    resizable: true,
    sortable: true,
    minWidth: 120,
  };

  private readonly aSalesSecondaryFields = ['MatchType', 'Section', 'BookGstin', 'BookTax', 'PortalParty', 'PortalGstin', 'PortalTax', 'Remarks'];
  private readonly aPurchaseSecondaryFields = ['MatchType', 'BookTax', 'PortalTax', 'Remarks'];
  private readonly aExceptionSecondaryFields = ['ExceptionDetail', 'ReasonCode', 'Remarks'];

  aWorkbenchColumnDefs: ColDef[] = [
    { headerName: 'Status', field: 'MatchStatus', minWidth: 180, pinned: 'left',
      valueFormatter: (p: any) => this.formatMatchStatus(p.value),
      cellClassRules: {
        'recon-cell-good': (p: any) => ['MATCHED'].includes(p.value),
        'recon-cell-warn': (p: any) => ['MATCHED_WITH_DIFFERENCE'].includes(p.value),
        'recon-cell-bad': (p: any) => String(p.value || '').startsWith('MISSING')
      } },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 120,
      valueFormatter: (p: any) => this.formatActionStatus(p.value),
      cellClassRules: {
        'recon-cell-good': (p: any) => ['ACCEPTED', 'RESOLVED'].includes(p.value),
        'recon-cell-warn': (p: any) => ['OPEN', 'IN_REVIEW', 'WAITING_ON_CLIENT', 'REOPENED'].includes(p.value),
        'recon-cell-bad': (p: any) => ['IGNORED'].includes(p.value)
      } },
    { headerName: 'AI Exception', field: 'ExceptionType', minWidth: 170,
      valueFormatter: (p: any) => this.formatExceptionType(p.value),
      cellClassRules: {
        'recon-cell-bad': (p: any) => String(p.value || '').startsWith('MISSING') || ['DUPLICATE_INVOICE', 'INELIGIBLE_ITC', 'RCM_MISMATCH', 'INCORRECT_GSTIN'].includes(p.value),
        'recon-cell-warn': (p: any) => !!p.value && !['DUPLICATE_INVOICE', 'INELIGIBLE_ITC', 'RCM_MISMATCH', 'INCORRECT_GSTIN'].includes(p.value) && !String(p.value).startsWith('MISSING')
      } },
    { headerName: 'AI Recommended Action', field: 'RecommendedAction', minWidth: 230 },
    { headerName: 'Match Type', field: 'MatchType', minWidth: 130, hide: true,
      valueFormatter: (p: any) => this.formatMatchType(p.value) },
    { headerName: 'Section', field: 'Section', minWidth: 90, hide: true },
    { headerName: 'Book Doc No', field: 'BookDocNo', minWidth: 160 },
    { headerName: 'Book Date', field: 'BookDocDate', minWidth: 115 },
    { headerName: 'Book Party', field: 'BookParty', minWidth: 220 },
    { headerName: 'Book GSTIN', field: 'BookGstin', minWidth: 160, hide: true },
    { headerName: 'Book Taxable', field: 'BookTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Book Tax', field: 'BookTax', minWidth: 120, type: 'numericColumn', hide: true },
    { headerName: 'Portal Doc No', field: 'PortalDocNo', minWidth: 160 },
    { headerName: 'Portal Date', field: 'PortalDocDate', minWidth: 115 },
    { headerName: 'Portal Party', field: 'PortalParty', minWidth: 220, hide: true },
    { headerName: 'Portal GSTIN', field: 'PortalGstin', minWidth: 160, hide: true },
    { headerName: 'Portal Taxable', field: 'PortalTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Portal Tax', field: 'PortalTax', minWidth: 120, type: 'numericColumn', hide: true },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 150 },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200, hide: true },
  ];

  aPurchaseColumnDefs: ColDef[] = [
    { headerName: 'Status', field: 'MatchStatus', minWidth: 180, pinned: 'left',
      valueFormatter: (p: any) => this.formatMatchStatus(p.value),
      cellClassRules: {
        'recon-cell-good': (p: any) => ['MATCHED'].includes(p.value),
        'recon-cell-warn': (p: any) => ['MATCHED_WITH_DIFFERENCE'].includes(p.value),
        'recon-cell-bad': (p: any) => String(p.value || '').startsWith('MISSING')
      } },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 120,
      valueFormatter: (p: any) => this.formatActionStatus(p.value),
      cellClassRules: {
        'recon-cell-good': (p: any) => ['ACCEPTED', 'RESOLVED'].includes(p.value),
        'recon-cell-warn': (p: any) => ['OPEN', 'IN_REVIEW', 'WAITING_ON_CLIENT', 'REOPENED'].includes(p.value),
        'recon-cell-bad': (p: any) => ['IGNORED'].includes(p.value)
      } },
    { headerName: 'AI Exception', field: 'ExceptionType', minWidth: 170,
      valueFormatter: (p: any) => this.formatExceptionType(p.value),
      cellClassRules: {
        'recon-cell-bad': (p: any) => String(p.value || '').startsWith('MISSING') || ['DUPLICATE_INVOICE', 'INELIGIBLE_ITC', 'RCM_MISMATCH', 'INCORRECT_GSTIN'].includes(p.value),
        'recon-cell-warn': (p: any) => !!p.value && !['DUPLICATE_INVOICE', 'INELIGIBLE_ITC', 'RCM_MISMATCH', 'INCORRECT_GSTIN'].includes(p.value) && !String(p.value).startsWith('MISSING')
      } },
    { headerName: 'AI Recommended Action', field: 'RecommendedAction', minWidth: 230 },
    { headerName: 'Match Type', field: 'MatchType', minWidth: 140, hide: true,
      valueFormatter: (p: any) => this.formatMatchType(p.value) },
    { headerName: 'Supplier GSTIN', field: 'MatchGstin', minWidth: 160 },
    { headerName: 'Supplier', field: 'MatchParty', minWidth: 220 },
    { headerName: 'Book Docs', field: 'BookDocCount', minWidth: 100, type: 'numericColumn' },
    { headerName: 'Book Doc No', field: 'BookDocNo', minWidth: 160 },
    { headerName: 'Book Date', field: 'BookDocDate', minWidth: 115 },
    { headerName: 'Book Taxable', field: 'BookTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Book Tax', field: 'BookTax', minWidth: 120, type: 'numericColumn', hide: true },
    { headerName: '2B Docs', field: 'ReturnDocCount', minWidth: 100, type: 'numericColumn' },
    { headerName: '2B Doc No', field: 'PortalDocNo', minWidth: 160 },
    { headerName: '2B Date', field: 'PortalDocDate', minWidth: 115 },
    { headerName: '2B Taxable', field: 'PortalTaxable', minWidth: 130, type: 'numericColumn' },
    { headerName: '2B Tax', field: 'PortalTax', minWidth: 120, type: 'numericColumn', hide: true },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 190 },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200, hide: true },
  ];

  aGstr3BColumnDefs: ColDef[] = [
    { headerName: '3B Table', field: 'TableNo', minWidth: 100, pinned: 'left' },
    { headerName: 'GSTR-1 Value', field: 'Gstr1Value', minWidth: 130, type: 'numericColumn' },
    { headerName: '3B Value', field: 'Gstr3BValue', minWidth: 130, type: 'numericColumn' },
    { headerName: 'GSTR-1 Tax', field: 'Gstr1Tax', minWidth: 125, type: 'numericColumn' },
    { headerName: '3B Tax', field: 'Gstr3BTax', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Status', field: 'MatchStatus', minWidth: 190 },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 160 },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 100 },
  ];

  aGstr3BSummaryColDefs: ColDef[] = [
    { headerName: 'Table', field: 'TableNo', minWidth: 90 },
    { headerName: 'Description', field: 'Description', minWidth: 260 },
    { headerName: 'Taxable', field: 'TaxableValue', minWidth: 130, type: 'numericColumn' },
    { headerName: 'IGST', field: 'Igst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'CGST', field: 'Cgst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'SGST', field: 'Sgst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Cess', field: 'Cess', minWidth: 100, type: 'numericColumn' },
    { headerName: 'ITC Available', field: 'ItcAvailable', minWidth: 125, type: 'numericColumn' },
    { headerName: 'ITC Reversed', field: 'ItcReversed', minWidth: 125, type: 'numericColumn' },
    { headerName: 'ITC Net', field: 'ItcNet', minWidth: 110, type: 'numericColumn' },
  ];

  aItcControlColumnDefs: ColDef[] = [
    { headerName: '3B Table', field: 'TableNo', minWidth: 100, pinned: 'left' },
    { headerName: 'GSTR-2B ITC', field: 'Gstr2BItc', minWidth: 140, type: 'numericColumn' },
    { headerName: '3B ITC', field: 'Gstr3BItc', minWidth: 140, type: 'numericColumn' },
    { headerName: 'Difference', field: 'DifferenceTax', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Status', field: 'MatchStatus', minWidth: 190 },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 170 },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 110 },
  ];

  aImportPreviewColumnDefs: ColDef[] = [
    { headerName: 'Doc / Table', field: 'DocNo', minWidth: 150, pinned: 'left' },
    { headerName: 'Date', field: 'DocDate', minWidth: 110 },
    { headerName: 'Section', field: 'Section', minWidth: 100 },
    { headerName: 'Party / Description', field: 'Party', minWidth: 240 },
    { headerName: 'GSTIN', field: 'Gstin', minWidth: 160 },
    { headerName: 'Taxable', field: 'Taxable', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Tax', field: 'Tax', minWidth: 120, type: 'numericColumn' },
  ];

  aImportColumnDefs: ColDef[] = [
    { headerName: 'Import ID', field: 'ImportRowId', minWidth: 100 },
    { headerName: 'Source', field: 'SourceType', minWidth: 100 },
    { headerName: 'Period', field: 'ReturnPeriod', minWidth: 100 },
    { headerName: 'Version', field: 'VersionNo', minWidth: 90, type: 'numericColumn' },
    { headerName: 'Active', field: 'IsActive', minWidth: 85 },
    { headerName: 'File', field: 'FileName', minWidth: 260 },
    { headerName: 'Status', field: 'Status', minWidth: 110 },
    { headerName: 'Total', field: 'TotalRows', minWidth: 90 },
    { headerName: 'Success', field: 'SuccessRows', minWidth: 90 },
    { headerName: 'Errors', field: 'ErrorRows', minWidth: 90 },
    { headerName: 'Imported On', field: 'ImportedOn', minWidth: 170 },
  ];

  aImportErrorColumnDefs: ColDef[] = [
    { headerName: 'Row', field: 'RowNo', minWidth: 70 },
    { headerName: 'Field', field: 'FieldName', minWidth: 120 },
    { headerName: 'Raw Value', field: 'RawValue', minWidth: 180 },
    { headerName: 'Message', field: 'ErrorMessage', minWidth: 500 },
  ];

  aCandidateColumnDefs: ColDef[] = [
    { headerName: 'Doc No', field: 'DocNo', minWidth: 160, pinned: 'left' },
    { headerName: 'Date', field: 'DocDate', minWidth: 110 },
    { headerName: 'Type', field: 'DocType', minWidth: 90 },
    { headerName: 'Party', field: 'PartyName', minWidth: 220 },
    { headerName: 'GSTIN', field: 'PartyGstin', minWidth: 160 },
    { headerName: 'Taxable', field: 'TaxableValue', minWidth: 130, type: 'numericColumn' },
    { headerName: 'IGST', field: 'Igst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'CGST', field: 'Cgst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'SGST', field: 'Sgst', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Score', field: 'Score', minWidth: 80, type: 'numericColumn' },
  ];

  aMatchHistoryColumnDefs: ColDef[] = [
    { headerName: 'When', field: 'ActionOn', minWidth: 170 },
    { headerName: 'Action', field: 'Action', minWidth: 140 },
    { headerName: 'Old', field: 'OldValue', minWidth: 220 },
    { headerName: 'New', field: 'NewValue', minWidth: 220 },
    { headerName: 'Reason / Note', field: 'Reason', minWidth: 260 },
    { headerName: 'User', field: 'ActionBy', minWidth: 90 },
  ];

  aVendorColumnDefs: ColDef[] = [
    { headerName: 'Supplier GSTIN', field: 'SupplierGstin', minWidth: 170, pinned: 'left' },
    { headerName: 'Supplier', field: 'SupplierName', minWidth: 240 },
    { headerName: 'Rows', field: 'TotalRows', minWidth: 80, type: 'numericColumn' },
    { headerName: 'Missing in 2B', field: 'MissingIn2BCount', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Missing in 2B value', field: 'MissingIn2BValue', minWidth: 155, type: 'numericColumn' },
    { headerName: 'In 2B, not in books', field: 'MissingInBooksCount', minWidth: 155, type: 'numericColumn' },
    { headerName: 'In 2B value', field: 'MissingInBooksValue', minWidth: 130, type: 'numericColumn' },
    { headerName: 'With difference', field: 'DifferenceCount', minWidth: 130, type: 'numericColumn' },
    { headerName: 'Follow-up', field: 'FollowupStatus', minWidth: 140 },
    { headerName: 'Last contact', field: 'LastContactOn', minWidth: 120 },
    { headerName: 'Note', field: 'FollowupNote', minWidth: 240 },
  ];

  aExceptionColumnDefs: ColDef[] = [
    { headerName: 'Exception', field: 'ExceptionType', minWidth: 190, pinned: 'left',
      valueFormatter: (p: any) => this.formatExceptionType(p.value),
      cellClassRules: {
        'recon-cell-bad': (p: any) => String(p.value || '').startsWith('MISSING') || ['DUPLICATE_INVOICE', 'INELIGIBLE_ITC', 'RCM_MISMATCH', 'INCORRECT_GSTIN'].includes(p.value),
        'recon-cell-warn': (p: any) => !!p.value && !['DUPLICATE_INVOICE', 'INELIGIBLE_ITC', 'RCM_MISMATCH', 'INCORRECT_GSTIN'].includes(p.value) && !String(p.value).startsWith('MISSING')
      } },
    { headerName: 'Recommended Action', field: 'RecommendedAction', minWidth: 240 },
    { headerName: 'Scope', field: 'MatchScope', minWidth: 140,
      valueFormatter: (p: any) => this.formatScope(p.value) },
    { headerName: 'Status', field: 'MatchStatus', minWidth: 180,
      valueFormatter: (p: any) => this.formatMatchStatus(p.value) },
    { headerName: 'Action', field: 'ActionStatus', minWidth: 110,
      valueFormatter: (p: any) => this.formatActionStatus(p.value) },
    { headerName: 'Party', field: 'MatchParty', minWidth: 220 },
    { headerName: 'Book Doc', field: 'BookDocNo', minWidth: 150 },
    { headerName: 'Portal Doc', field: 'PortalDocNo', minWidth: 150 },
    { headerName: 'Diff Value', field: 'DifferenceValue', minWidth: 120, type: 'numericColumn' },
    { headerName: 'Diff Tax', field: 'DifferenceTax', minWidth: 110, type: 'numericColumn' },
    { headerName: 'Confidence', field: 'ExceptionConfidence', minWidth: 100, type: 'numericColumn' },
    { headerName: 'AI Detail', field: 'ExceptionDetail', minWidth: 520, wrapText: true, autoHeight: true, hide: true },
    { headerName: 'Reason', field: 'ReasonCode', minWidth: 170, hide: true },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 200, hide: true },
  ];

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
  ) {}

  ngOnInit(): void {
    oGbThis = this;
    this.oActivatedRoute.queryParams.subscribe((params) => {
      this.sGbLegacySessionId = params['LegacySessionId'];
      if (params['matchStatus'] !== undefined) this.sMatchStatus = params['matchStatus'] || '';
      if (params['purchaseMatchStatus'] !== undefined) this.sPurchaseMatchStatus = params['purchaseMatchStatus'] || '';
      if (params['exceptionType'] !== undefined) this.sQueueExceptionType = params['exceptionType'] || '';
      if (params['scope'] !== undefined) this.sQueueScope = params['scope'] || '';
      if (params['actionStatus'] !== undefined) {
        this.sQueueActionStatus = params['actionStatus'] || '';
        this.sActionStatus = params['actionStatus'] || '';
        this.sPurchaseActionStatus = params['actionStatus'] || '';
      }
    });
    this.oActivatedRoute.paramMap.subscribe((params) => {
      this.applySection(params.get('section') || 'overview');
    });

    const dToday = new Date();
    const dPreviousMonth = new Date(dToday.getFullYear(), dToday.getMonth() - 1, 1);
    this.sReturnPeriod = this.toPeriod(dPreviousMonth);
    this.setPeriodDates(this.sReturnPeriod);
    this.loadPageData();
  }

  applySection(sSection: string): void {
    const sKey = (sSection || 'overview').toLowerCase();
    const oMap: any = {
      overview: 'overview',
      imports: 'import',
      sales: 'workbench',
      purchase: 'gstr2b',
      gstr3b: 'gstr3b',
      exceptions: 'exceptions',
      vendors: 'vendors',
      close: 'period',
      history: 'history',
    };
    this.sNavSection = sKey;
    this.sActiveTab = oMap[sKey] || 'overview';
    if (!this.lPageReady) return;
    if (this.sActiveTab === 'workbench') this.loadWorkbench();
    if (this.sActiveTab === 'gstr2b') this.loadPurchaseWorkbench();
    if (this.sActiveTab === 'gstr3b') this.loadGstr3BSummary();
    if (this.sActiveTab === 'vendors') { this.lShowVendors = true; this.loadVendors(); }
    if (this.sActiveTab === 'period') this.loadPeriodStatus();
    if (this.sActiveTab === 'history' || this.sActiveTab === 'import') this.loadImports();
    if (this.sActiveTab === 'exceptions') this.loadExceptionQueue();
  }

  private resetListFilters(): void {
    this.sMatchStatus = '';
    this.sActionStatus = '';
    this.sPurchaseMatchStatus = '';
    this.sPurchaseActionStatus = '';
    this.sExceptionTypeFilter = '';
    this.sPurchaseExceptionTypeFilter = '';
    this.sQueueExceptionType = '';
    this.sQueueScope = '';
    this.sQueueActionStatus = 'OPEN';
    this.sPageNo = 1;
    this.sPurchasePageNo = 1;
    this.nQueuePageNo = 1;
  }

  goToSection(sSection: string, oQuery?: any): void {
    if (!oQuery) this.resetListFilters();
    const oTargetMap: any = {
      overview: 'overview', imports: 'import', sales: 'workbench', purchase: 'gstr2b',
      gstr3b: 'gstr3b', exceptions: 'exceptions', vendors: 'vendors', close: 'period', history: 'history',
    };
    const sKey = Object.keys(oTargetMap).find(k => oTargetMap[k] === this.sActiveTab) || 'overview';
    if (sKey === sSection) {
      this.applySection(sSection);
      return;
    }
    this.oRouter.navigate(['/App/GstReconciliation', sSection], {
      queryParams: { LegacySessionId: this.sGbLegacySessionId, ...(oQuery || {}) }
    });
  }

  openSalesStatus(sStatus: string): void {
    this.resetListFilters();
    this.sMatchStatus = sStatus || '';
    this.sPageNo = 1;
    if (this.sActiveTab === 'workbench') { this.loadWorkbench(); return; }
    this.goToSection('sales', sStatus ? { matchStatus: sStatus } : undefined);
  }

  openPurchaseStatus(sStatus: string): void {
    this.resetListFilters();
    this.sPurchaseMatchStatus = sStatus || '';
    this.sPurchasePageNo = 1;
    if (this.sActiveTab === 'gstr2b') { this.loadPurchaseWorkbench(); return; }
    this.goToSection('purchase', sStatus ? { purchaseMatchStatus: sStatus } : undefined);
  }

  openExceptionType(sType: string): void {
    this.resetListFilters();
    this.sQueueExceptionType = sType || '';
    this.nQueuePageNo = 1;
    if (this.sActiveTab === 'exceptions') { this.loadExceptionQueue(); return; }
    this.goToSection('exceptions', sType ? { exceptionType: sType } : undefined);
  }

  open3B(): void {
    this.goToSection('gstr3b');
  }

  toggleVendors(): void {
    this.lShowVendors = !this.lShowVendors;
    if (this.lShowVendors) this.loadVendors();
  }

  downloadPurchaseTemplate(): void {
    const sCsv = 'Invoice No,Invoice Date,Supplier GSTIN,Supplier Name,Taxable Value,IGST,CGST,SGST,Cess,Invoice Value\r\n' +
      'INV-001,01-12-2025,27AAAAA0000A1Z5,Example Supplier,10000,0,900,900,0,11800\r\n';
    const oBlob = new Blob([sCsv], { type: 'text/csv;charset=utf-8;' });
    const sUrl = URL.createObjectURL(oBlob);
    const oLink = document.createElement('a');
    oLink.href = sUrl;
    oLink.download = 'purchase-register-template.csv';
    oLink.click();
    URL.revokeObjectURL(sUrl);
  }

  // ------------------------------------------------------------------
  // Page data / filters
  // ------------------------------------------------------------------
  loadPageData(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconPageData',
      { CompanyRowId: this.getCompanyRowId(), Gstin: this.sOurGstin },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load GST reconciliation data.');
          oGbThis.loadPageDataDone();
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        const aSettings = oGbThis.parseJson(oPackets['Settings'], []);
        if (aSettings.length > 0) {
          oGbThis.oDashboard = { ...oGbThis.oDashboard, Settings: aSettings[0] };
        }
        oGbThis.aImportRows = oGbThis.parseJson(oPackets['Imports'], []);
        oGbThis.sReconSource = oPackets['ReconSource'] || '';
        oGbThis.sSchemaVariant = oPackets['SchemaVariant'] || '';
        oGbThis.sCompanyName = oPackets['CompanyName'] || '';
        oGbThis.sCompanyGstin = oPackets['CompanyGstin'] || '';
        oGbThis.aGstinList = oGbThis.parseJson(oPackets['GstinList'], []);
        oGbThis.sEmailProvider = oGbThis.parseJson(oPackets['EmailProvider'], {});
        const sSelectedGstin = oPackets['SelectedGstin'] || oPackets['CompanyGstin'] || '';
        if (sSelectedGstin) {
          oGbThis.sOurGstin = sSelectedGstin;
        }
        oGbThis.oProviderStatus = oGbThis.parseJson(oPackets['ProviderStatus'], {});
        if (!oGbThis.sOurGstin && oGbThis.sCompanyGstin) {
          oGbThis.sOurGstin = oGbThis.sCompanyGstin;
        }
        const sLatestPeriod = oPackets['LatestPeriod'] || '';
        if (sLatestPeriod && sLatestPeriod.length === 7) {
          oGbThis.sReturnPeriod = sLatestPeriod;
          oGbThis.setPeriodDates(sLatestPeriod);
        }
        oGbThis.lPageReady = true;
        oGbThis.loadPageDataDone();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
        oGbThis.loadPeriodStatus();
        if (oGbThis.sActiveTab === 'exceptions') oGbThis.loadExceptionQueue();
        if (oGbThis.sActiveTab === 'vendors') oGbThis.loadVendors();
      },
    );
  }

  loadPageDataDone(): void {
    this.lPageDataLoaded = Promise.resolve(true);
  }

  onPeriodChanged(): void {
    this.clearImportPreview();
    this.setPeriodDates(this.sReturnPeriod);
    this.sPageNo = 1;
    this.sPurchasePageNo = 1;
    this.aMatchCandidates = [];
    this.aMatchHistory = [];
    this.loadWorkbench();
    this.loadPurchaseWorkbench();
    this.loadGstr3BSummary();
    this.loadDashboard();
    this.loadPeriodStatus();
    this.nQueuePageNo = 1;
    if (this.sActiveTab === 'exceptions') this.loadExceptionQueue();
    if (this.sActiveTab === 'vendors') this.loadVendors();
  }

  onGstinChanged(): void {
    this.clearImportPreview();
    this.sPageNo = 1;
    this.sPurchasePageNo = 1;
    this.nQueuePageNo = 1;
    this.oEmailPreview = null;
    this.loadImports();
    this.loadWorkbench();
    this.loadPurchaseWorkbench();
    this.loadGstr3BSummary();
    this.loadDashboard();
    this.loadPeriodStatus();
    if (this.sActiveTab === 'exceptions') this.loadExceptionQueue();
    if (this.sActiveTab === 'vendors') this.loadVendors();
  }

  addGstin(): void {
    if (!this.sNewGstin || !this.sNewGstin.trim()) {
      this.showError('Enter a GSTIN first.');
      return;
    }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconGstin',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sNewGstin.trim().toUpperCase(),
        LegalName: this.sNewGstinLegalName || '',
        IsDefault: '1',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to save GSTIN.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aGstinList = oGbThis.parseJson(oPackets['GstinList'], oGbThis.aGstinList);
        oGbThis.sOurGstin = oPackets['Gstin'] || oGbThis.sNewGstin.trim().toUpperCase();
        oGbThis.sNewGstin = '';
        oGbThis.sNewGstinLegalName = '';
        oGbThis.sGstinPanelOpen = false;
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'GSTIN saved.';
        oGbThis.onGstinChanged();
      },
    );
  }

  setTab(sTab: string): void {
    const oMap: any = {
      import: 'imports',
      workbench: 'sales',
      gstr2b: 'purchase',
      gstr3b: 'gstr3b',
      exceptions: 'exceptions',
      vendors: 'vendors',
      period: 'close',
      history: 'history',
      overview: 'overview',
    };
    this.goToSection(oMap[sTab] || 'overview');
  }

  setPeriodDates(sPeriod: string): void {
    if (!sPeriod || sPeriod.length !== 7) return;
    const aParts = sPeriod.split('-');
    const nYear = parseInt(aParts[0], 10);
    const nMonth = parseInt(aParts[1], 10);
    const dFrom = new Date(nYear, nMonth - 1, 1);
    const dTo = new Date(nYear, nMonth, 0);
    this.sFromDate = this.toLocalDateString(dFrom);
    this.sToDate = this.toLocalDateString(dTo);
  }

  // ------------------------------------------------------------------
  // Book extract / match
  // ------------------------------------------------------------------
  refreshBook(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'refreshGstReconBook',
      {
        CompanyRowId: this.getCompanyRowId(),
        FromDate: this.sFromDate,
        ToDate: this.sToDate,
        OurGstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Book extract failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Book extract refreshed.';
        oGbThis.setContextAction('Book extract refreshed.', 'Run Book vs GSTR-1', 'RUN_SALES');
        oGbThis.loadDashboard();
        oGbThis.loadWorkbench();
      },
    );
  }

  runMatch(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchScope: 'BOOK_VS_GSTR1',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Match run failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Match run completed.';
        oGbThis.setContextAction('Sales match completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oGbThis.sPageNo = 1;
        oGbThis.loadWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  run3BControl(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchScope: 'GSTR1_VS_3B',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || '3B control run failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || '3B control completed.';
        oGbThis.setContextAction('GSTR-1 vs 3B control completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
      },
    );
  }

  runItcControl(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchScope: 'GSTR2B_VS_3B',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'GSTR-2B vs 3B ITC control failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'GSTR-2B vs 3B ITC control completed.';
        oGbThis.setContextAction('GSTR-2B vs 3B ITC control completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
      },
    );
  }

  refreshPurchase(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'refreshGstReconPurchase',
      {
        CompanyRowId: this.getCompanyRowId(),
        FromDate: this.sFromDate,
        ToDate: this.sToDate,
        OurGstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Purchase extract failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Purchase extract refreshed.';
        oGbThis.setContextAction('Purchase extract refreshed.', 'Run Book vs GSTR-2B', 'RUN_PURCHASE');
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  run2BMatch(): void {
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchScope: 'BOOK_VS_GSTR2B',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'GSTR-2B match failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'GSTR-2B match completed.';
        oGbThis.setContextAction('GSTR-2B match completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oGbThis.sPurchasePageNo = 1;
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  fetchFromProvider(): void {
    if (!this.oProviderStatus?.IsConfigured) {
      this.showError('No GST API provider is configured. Upload the portal JSON file instead.');
      return;
    }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'fetchGstReconApiStatement',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnType: this.sFileSource,
        ReturnPeriod: this.sReturnPeriod,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Provider fetch failed.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.sSelectedFileName = oPackets['FileName'] || 'provider-statement.json';
        oGbThis.sFileContent = oPackets['FileContent'] || '';
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'Statement fetched. Preview before importing.';
        oGbThis.previewImport();
      },
    );
  }

  // ------------------------------------------------------------------
  // Import
  // ------------------------------------------------------------------
  onFileSelected(oEvent: any): void {
    const oFile = oEvent?.target?.files?.[0];
    this.clearImportPreview();
    if (!oFile) {
      this.sSelectedFileName = '';
      this.sFileContent = '';
      return;
    }
    this.sSelectedFileName = oFile.name;
    const oReader = new FileReader();
    oReader.onload = () => {
      oGbThis.sFileContent = String(oReader.result || '');
      oGbThis.sStatusMsg = `Loaded ${oFile.name} (${Math.round(oFile.size / 1024)} KB). Preview before importing.`;
    };
    oReader.onerror = () => oGbThis.showError('Unable to read the selected file.');
    oReader.readAsText(oFile);
  }

  previewImport(): void {
    this.clearMessages();
    this.clearImportPreview();
    if (!this.sFileContent) {
      this.showError('Choose a GSTR-1, GSTR-2B or GSTR-3B JSON file first.');
      return;
    }
    this.lImportPreviewBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'previewGstReconImport',
      {
        CompanyRowId: this.getCompanyRowId(),
        SourceType: this.sFileSource,
        FileName: this.sSelectedFileName,
        FileContent: this.sFileContent,
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lImportPreviewBusy = false;
        const oPackets = oApiResponse?.DataOutPackets || {};
        if (oApiResponse?.Result !== 1) {
          oGbThis.oImportPreview = null;
          oGbThis.aImportPreviewRows = [];
          oGbThis.aImportWarnings = [];
          oGbThis.aImportErrors = oGbThis.parseJson(oPackets['Errors'], []);
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Preview failed.');
          return;
        }
        oGbThis.oImportPreview = oPackets;
        oGbThis.aImportPreviewRows = oGbThis.parseJson(oPackets['PreviewRows'], []);
        oGbThis.aImportWarnings = oGbThis.parseJson(oPackets['Warnings'], []);
        oGbThis.aImportErrors = oGbThis.parseJson(oPackets['Errors'], []);
        oGbThis.lImportAcknowledged = oGbThis.aImportWarnings.length === 0;
        oGbThis.sPreviewSource = oGbThis.sFileSource;
        oGbThis.sPreviewPeriod = oGbThis.sReturnPeriod;
        oGbThis.sPreviewGstin = oGbThis.sOurGstin;
        oGbThis.sPreviewFileName = oGbThis.sSelectedFileName;
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'Preview ready. Review the file before importing.';
      },
    );
  }

  importFile(): void {
    this.clearMessages();
    if (!this.sFileContent) {
      this.showError('Choose a GSTR-1, GSTR-2B or GSTR-3B JSON file first.');
      return;
    }
    if (!this.oImportPreview) {
      this.showError('Preview the file before importing it.');
      return;
    }
    if (this.sPreviewSource !== this.sFileSource ||
        this.sPreviewPeriod !== this.sReturnPeriod ||
        this.sPreviewGstin !== this.sOurGstin ||
        this.sPreviewFileName !== this.sSelectedFileName) {
      this.showError('The file, return type, period or GSTIN changed after preview. Preview again before importing.');
      return;
    }
    if (this.aImportWarnings.length > 0 && !this.lImportAcknowledged) {
      this.showError('Review the warnings and tick the confirmation box before importing.');
      return;
    }
    this.lImportBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'importGstReconFile',
      {
        CompanyRowId: this.getCompanyRowId(),
        SourceType: this.sFileSource,
        FileName: this.sSelectedFileName,
        FileContent: this.sFileContent,
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        ReplaceImportRowId: String(this.nReplaceImportRowId || ''),
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lImportBusy = false;
        if (oApiResponse?.Result !== 1) {
          const aErrors = oGbThis.parseJson(oApiResponse?.DataOutPackets?.ErrorReport, []);
          oGbThis.showError((oApiResponse?.ErrorMsg || 'Import failed.') + (aErrors.length ? ' ' + aErrors.join('; ') : ''));
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'Import completed.';
        if (oGbThis.sFileSource === 'GSTR1') oGbThis.setContextAction('GSTR-1 imported.', 'Run Book vs GSTR-1', 'RUN_SALES');
        else if (oGbThis.sFileSource === 'GSTR2B') oGbThis.setContextAction('GSTR-2B imported.', 'Run Book vs GSTR-2B', 'RUN_PURCHASE');
        else oGbThis.setContextAction('GSTR-3B imported.', 'Run GSTR-1 vs 3B', 'RUN_3B');
        oGbThis.nReplaceImportRowId = 0;
        oGbThis.clearImportPreview();
        oGbThis.loadImports();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
        oGbThis.loadPeriodStatus();
      },
    );
  }

  onPurchaseFileSelected(oEvent: any): void {
    const aFiles = oEvent?.target?.files || [];
    this.lPurchasePreviewReady = false;
    this.aPurchasePreviewRows = [];
    this.aPurchaseWarnings = [];
    this.aPurchaseErrors = [];
    if (aFiles.length === 0) {
      this.sPurchaseFileName = '';
      this.sPurchaseFileContent = '';
      return;
    }
    const oFile: File = aFiles[0];
    this.sPurchaseFileName = oFile.name;
    this.sPurchaseFileContent = '';
    const oReader = new FileReader();
    oReader.onload = () => {
      this.sPurchaseFileContent = String(oReader.result || '');
      this.sStatusMsg = `${oFile.name} loaded. Click Preview Purchase Register.`;
    };
    oReader.onerror = () => this.showError('The selected file could not be read.');
    oReader.readAsText(oFile);
  }

  previewPurchaseRegister(): void {
    if (!this.sPurchaseFileContent) {
      this.showError('Select a purchase register CSV file first.');
      return;
    }
    if (!this.sOurGstin) {
      this.showError('Select the company GSTIN before previewing the purchase register.');
      return;
    }
    this.clearMessages();
    this.lPurchasePreviewBusy = true;
    this.lPurchasePreviewReady = false;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'previewGstReconPurchaseRegister',
      {
        CompanyRowId: this.getCompanyRowId(),
        FileName: this.sPurchaseFileName,
        FileContent: this.sPurchaseFileContent,
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      false,
      (oApiResponse: any) => {
        oGbThis.lPurchasePreviewBusy = false;
        const oPackets = oApiResponse?.DataOutPackets || {};
        oGbThis.aPurchasePreviewRows = oGbThis.parseJson(oPackets['PreviewRows'], []);
        oGbThis.aPurchaseWarnings = oGbThis.parseJson(oPackets['Warnings'], []);
        oGbThis.aPurchaseErrors = oGbThis.parseJson(oPackets['Errors'], []);
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Purchase register preview failed.');
          return;
        }
        oGbThis.lPurchasePreviewReady = true;
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'Purchase register preview ready.';
      },
    );
  }

  importPurchaseRegister(): void {
    if (!this.lPurchasePreviewReady || !this.sPurchaseFileContent) {
      this.showError('Preview the purchase register before importing it.');
      return;
    }
    if (this.aPurchaseErrors.length > 0 &&
        !window.confirm(`${this.aPurchaseErrors.length} row warning(s) were found. Import the valid rows anyway?`)) {
      return;
    }
    this.clearMessages();
    this.lPurchaseImportBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'importGstReconPurchaseRegister',
      {
        CompanyRowId: this.getCompanyRowId(),
        FileName: this.sPurchaseFileName,
        FileContent: this.sPurchaseFileContent,
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lPurchaseImportBusy = false;
        if (oApiResponse?.Result !== 1) {
          const aErrors = oGbThis.parseJson(oApiResponse?.DataOutPackets?.ErrorReport, []);
          oGbThis.showError((oApiResponse?.ErrorMsg || 'Purchase register import failed.') +
            (aErrors.length ? ' ' + aErrors.join('; ') : ''));
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.sStatusMsg = oPackets['StatusMsg'] || 'Purchase register imported.';
        oGbThis.setContextAction('Purchase register imported.', 'Run Book vs GSTR-2B', 'RUN_PURCHASE');
        oGbThis.sPurchaseFileName = '';
        oGbThis.sPurchaseFileContent = '';
        oGbThis.lPurchasePreviewReady = false;
        oGbThis.aPurchasePreviewRows = [];
        oGbThis.aPurchaseWarnings = [];
        oGbThis.aPurchaseErrors = [];
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadImports();
        oGbThis.loadDashboard();
      },
    );
  }

  clearImportPreview(): void {
    this.oImportPreview = null;
    this.aImportPreviewRows = [];
    this.aImportWarnings = [];
    this.aImportErrors = [];
    this.lImportAcknowledged = false;
    this.sPreviewSource = '';
    this.sPreviewPeriod = '';
    this.sPreviewGstin = '';
    this.sPreviewFileName = '';
  }

  onImportSourceChanged(): void {
    this.clearImportPreview();
  }

  loadImports(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconImportList',
      { CompanyRowId: this.getCompanyRowId(), Gstin: this.sOurGstin },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result === 1) {
          oGbThis.aImportRows = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Imports'], []);
        }
      },
    );
  }

  onImportSelectionChanged(): void {
    const aSelected = this.importGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    this.nSelectedImportRowId = oRow ? Number(oRow.ImportRowId) : 0;
    if (!oRow) {
      this.aImportErrorRows = [];
      this.sImportErrorTitle = '';
    }
  }

  loadImportErrors(): void {
    if (!this.nSelectedImportRowId) {
      this.showError('Select an import history row first.');
      return;
    }
    this.clearMessages();
    this.aImportErrorRows = [];
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconImportErrors',
      { CompanyRowId: this.getCompanyRowId(), ImportRowId: String(this.nSelectedImportRowId) },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load import errors.');
          return;
        }
        oGbThis.aImportErrorRows = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Rows'], []);
        oGbThis.sImportErrorTitle = oGbThis.aImportErrorRows.length > 0
          ? `Import ${oGbThis.nSelectedImportRowId}: ${oGbThis.aImportErrorRows.length} error row(s)`
          : `Import ${oGbThis.nSelectedImportRowId}: no row-level errors stored.`;
      },
    );
  }

  deleteSelectedImport(): void {
    const aSelected = this.importGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) {
      this.showError('Select an import history row first.');
      return;
    }
    if (!window.confirm(`Delete import ${oRow.ImportRowId} (${oRow.SourceType} ${oRow.ReturnPeriod})? Its documents will be removed from the active reconciliation.`)) {
      return;
    }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'deleteGstReconImport',
      { CompanyRowId: this.getCompanyRowId(), ImportRowId: String(oRow.ImportRowId) },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Delete failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Import deleted.';
        oGbThis.nSelectedImportRowId = 0;
        oGbThis.aImportErrorRows = [];
        oGbThis.loadImports();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
      },
    );
  }

  replaceSelectedImport(): void {
    const aSelected = this.importGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) {
      this.showError('Select an import history row first.');
      return;
    }
    this.nReplaceImportRowId = Number(oRow.ImportRowId);
    this.sFileSource = oRow.SourceType || 'GSTR1';
    this.sReturnPeriod = oRow.ReturnPeriod || this.sReturnPeriod;
    this.setPeriodDates(this.sReturnPeriod);
    this.sSelectedFileName = '';
    this.sFileContent = '';
    this.clearImportPreview();
    this.setTab('import');
    this.sStatusMsg = `Replacement mode: import ${oRow.ImportRowId} (${oRow.SourceType} ${oRow.ReturnPeriod}) will be replaced after preview and confirmation.`;
  }

  // ------------------------------------------------------------------
  // Workbench / summary / dashboard
  // ------------------------------------------------------------------
  loadWorkbench(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconWorkbench',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
        MatchStatus: this.sMatchStatus,
        ActionStatus: this.sActionStatus,
        ExceptionType: this.sExceptionTypeFilter,
        PageNo: String(this.sPageNo),
        PageSize: String(this.sPageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load workbench.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aWorkbenchRows = oGbThis.parseJson(oPackets['Rows'], []);
        oGbThis.nTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  loadPurchaseWorkbench(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconGstr2BWorkbench',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: 'BOOK_VS_GSTR2B',
        MatchStatus: this.sPurchaseMatchStatus,
        ActionStatus: this.sPurchaseActionStatus,
        ExceptionType: this.sPurchaseExceptionTypeFilter,
        PageNo: String(this.sPurchasePageNo),
        PageSize: String(this.sPurchasePageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load the GSTR-2B workbench.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aPurchaseRows = oGbThis.parseJson(oPackets['Rows'], []);
        oGbThis.nPurchaseTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  loadGstr3BSummary(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconGstr3BSummary',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) return;
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aGstr3BControlRows = oGbThis.parseJson(oPackets['ControlRows'], []);
        oGbThis.aGstr3BSummaryRows = oGbThis.parseJson(oPackets['SummaryRows'], []);
        oGbThis.aItcControlRows = oGbThis.parseJson(oPackets['ItcControlRows'], []);
      },
    );
  }

  loadDashboard(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconDashboard',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) return;
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.oDashboard = oGbThis.parseJson(oPackets['Summary'], {});
        oGbThis.aDashboardStatus = oGbThis.parseJson(oPackets['ByStatus'], []);
        oGbThis.aDashboardExceptions = oGbThis.parseJson(oPackets['Exceptions'], []);
        oGbThis.oFreshness = oGbThis.parseJson(oPackets['Freshness'], {});
        oGbThis.refreshNextAction();
      },
    );
  }

  // ------------------------------------------------------------------
  // Plain-language labels, freshness, next action
  // ------------------------------------------------------------------
  formatMatchStatus(sValue: string): string {
    const oMap: any = {
      MATCHED: 'Matched',
      MATCHED_WITH_DIFFERENCE: 'Matched with difference',
      MISSING_IN_GSTR1: 'Missing in GSTR-1',
      MISSING_IN_GSTR2B: 'Missing in GSTR-2B',
      MISSING_IN_BOOKS: 'Missing in books',
      NOT_COMPARABLE: 'Not comparable',
      UNDER_REPORTED_IN_3B: 'Under-reported in 3B',
      OVER_REPORTED_IN_3B: 'Over-reported in 3B',
      ITC_SHORT_CLAIMED: 'ITC short claimed',
      ITC_EXCESS_CLAIMED: 'ITC excess claimed',
      REVERSAL_MISMATCH: 'Reversal mismatch',
      INELIGIBLE_CLAIMED: 'Ineligible ITC claimed',
    };
    return oMap[sValue] || sValue || '';
  }

  formatActionStatus(sValue: string): string {
    const oMap: any = {
      OPEN: 'Open',
      IN_REVIEW: 'In review',
      WAITING_ON_CLIENT: 'Waiting on client',
      ACCEPTED: 'Accepted',
      IGNORED: 'Ignored',
      RESOLVED: 'Resolved',
      REOPENED: 'Reopened',
    };
    return oMap[sValue] || sValue || '';
  }

  formatMatchType(sValue: string): string {
    const oMap: any = {
      AUTO_EXACT: 'Exact match',
      AUTO_NORMALIZED: 'Normalised match',
      AUTO_AGGREGATE: 'Aggregate match',
      AUTO_NONE: 'Unmatched',
      MANUAL: 'Manual link',
    };
    return oMap[sValue] || sValue || '';
  }

  formatScope(sValue: string): string {
    const oMap: any = {
      BOOK_VS_GSTR1: 'GSTR-1 Sales',
      BOOK_VS_GSTR2B: 'GSTR-2B Purchase',
      GSTR1_VS_3B: 'GSTR-1 vs 3B',
      GSTR2B_VS_3B: 'GSTR-2B vs 3B ITC',
    };
    return oMap[sValue] || sValue || '';
  }

  private isNewer(sSource: string, sMatch: string): boolean {
    if (!sSource) return false;
    return !sMatch || sSource > sMatch;
  }

  isSalesStale(): boolean {
    return this.isNewer(this.oFreshness?.LastSalesExtract, this.oFreshness?.LastSalesMatch) ||
      this.isNewer(this.oFreshness?.LastGstr1Import, this.oFreshness?.LastSalesMatch);
  }

  isPurchaseStale(): boolean {
    return this.isNewer(this.oFreshness?.LastPurchaseExtract, this.oFreshness?.LastPurchaseMatch) ||
      this.isNewer(this.oFreshness?.LastGstr2bImport, this.oFreshness?.LastPurchaseMatch);
  }

  is3BStale(): boolean {
    return this.isNewer(this.oFreshness?.LastGstr1Import, this.oFreshness?.LastGstr1Vs3B) ||
      this.isNewer(this.oFreshness?.LastGstr3bImport, this.oFreshness?.LastGstr1Vs3B);
  }

  isItcStale(): boolean {
    return this.isNewer(this.oFreshness?.LastGstr2bImport, this.oFreshness?.LastGstr2bVs3B) ||
      this.isNewer(this.oFreshness?.LastGstr3bImport, this.oFreshness?.LastGstr2bVs3B);
  }

  hasOpenException(): boolean {
    return (this.aDashboardExceptions || []).some((o: any) => Number(o.ExceptionCount || 0) > 0);
  }

  totalOpenExceptions(): number {
    return (this.aDashboardExceptions || []).reduce((n: number, o: any) => n + Number(o.ExceptionCount || 0), 0);
  }

  refreshNextAction(): void {
    const oDash: any = this.oDashboard || {};
    if (Number(oDash.Gstr1Docs || 0) === 0) {
      this.oNextAction = { label: 'Upload GSTR-1', action: 'UPLOAD_GSTR1' };
    } else if (Number(oDash.BookDocs || 0) === 0) {
      this.oNextAction = { label: 'Refresh Book Extract', action: 'REFRESH_BOOK' };
    } else if (!this.oFreshness?.LastSalesMatch) {
      this.oNextAction = { label: 'Run Book vs GSTR-1', action: 'RUN_SALES' };
    } else if (Number(oDash.Gstr2BDocs || 0) === 0) {
      this.oNextAction = { label: 'Upload GSTR-2B', action: 'UPLOAD_GSTR2B' };
    } else if (this.sSchemaVariant !== 'MIGRATED' && Number(oDash.PurchaseDocs || 0) === 0) {
      this.oNextAction = { label: 'Refresh Purchase Extract', action: 'REFRESH_PURCHASE' };
    } else if (!this.oFreshness?.LastPurchaseMatch && (Number(oDash.PurchaseDocs || 0) > 0 || Number(oDash.Gstr2BDocs || 0) > 0)) {
      this.oNextAction = { label: 'Run Book vs GSTR-2B', action: 'RUN_PURCHASE' };
    } else if (Number(oDash.Gstr3BRows || 0) === 0) {
      this.oNextAction = { label: 'Enter or import GSTR-3B', action: 'UPLOAD_3B' };
    } else if (this.isSalesStale() || this.isPurchaseStale()) {
      this.oNextAction = { label: 'Re-run stale match', action: 'RUN_STALE' };
    } else if (!this.oFreshness?.LastGstr1Vs3B) {
      this.oNextAction = { label: 'Run GSTR-1 vs 3B', action: 'RUN_3B' };
    } else if (this.totalOpenExceptions() > 0) {
      this.oNextAction = { label: `Review ${this.totalOpenExceptions()} open exception(s)`, action: 'OPEN_EXCEPTIONS' };
    } else {
      this.oNextAction = { label: 'Review and close period', action: 'CLOSE' };
    }
  }

  doNextAction(): void {
    const sAction = this.oNextAction?.action;
    if (sAction === 'UPLOAD_GSTR1') { this.sFileSource = 'GSTR1'; this.goToSection('imports'); }
    else if (sAction === 'UPLOAD_GSTR2B') { this.sFileSource = 'GSTR2B'; this.goToSection('imports'); }
    else if (sAction === 'UPLOAD_3B') { this.sFileSource = 'GSTR3B'; this.goToSection('imports'); }
    else if (sAction === 'REFRESH_BOOK') this.refreshBook();
    else if (sAction === 'REFRESH_PURCHASE') this.refreshPurchase();
    else if (sAction === 'RUN_SALES') this.runMatch();
    else if (sAction === 'RUN_PURCHASE') this.run2BMatch();
    else if (sAction === 'RUN_3B') this.run3BControl();
    else if (sAction === 'RUN_STALE') {
      if (this.isSalesStale()) this.runMatch();
      if (this.isPurchaseStale()) this.run2BMatch();
    }
    else if (sAction === 'OPEN_EXCEPTIONS') this.goToSection('exceptions');
    else if (sAction === 'CLOSE') this.goToSection('close');
  }

  toggleAllColumns(): void {
    this.lShowAllColumns = !this.lShowAllColumns;
    this.applyColumnVisibility(this.workbenchGrid, this.aSalesSecondaryFields, this.lShowAllColumns);
    this.applyColumnVisibility(this.purchaseGrid, this.aPurchaseSecondaryFields, this.lShowAllColumns);
    this.applyColumnVisibility(this.exceptionGrid, this.aExceptionSecondaryFields, this.lShowAllColumns);
  }

  private applyColumnVisibility(oTargetGrid: AgGridAngular | undefined, aFields: string[], lVisible: boolean): void {
    if (!oTargetGrid?.columnApi) return;
    aFields.forEach((sField: string) => {
      const oCol = oTargetGrid.columnApi.getColumn(sField);
      if (oCol) oCol.setVisible(lVisible);
    });
  }

  setContextAction(sText: string, sButton: string, sAction: string): void {
    this.sContextText = sText;
    this.sContextButton = sButton;
    this.sContextAction = sAction;
  }

  clearContextAction(): void {
    this.sContextText = '';
    this.sContextButton = '';
    this.sContextAction = '';
  }

  doContextAction(): void {
    switch (this.sContextAction) {
      case 'RUN_SALES': this.runMatch(); break;
      case 'RUN_PURCHASE': this.run2BMatch(); break;
      case 'RUN_3B': this.run3BControl(); break;
      case 'OPEN_EXCEPTIONS': this.openExceptionType(''); break;
      case 'OPEN_IMPORT': this.goToSection('imports'); break;
      case 'OPEN_PURCHASE': this.goToSection('purchase'); break;
      case 'RUN_AGENT': this.runExceptionAgent(); break;
    }
  }

  loadExceptionQueue(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconExceptionQueue',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: this.sQueueScope,
        ExceptionType: this.sQueueExceptionType,
        ActionStatus: this.sQueueActionStatus,
        MatchStatus: this.sQueueMatchStatus,
        PageNo: String(this.nQueuePageNo),
        PageSize: String(this.sQueuePageSize),
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load the AI exception queue.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aExceptionRows = oGbThis.parseJson(oPackets['Rows'], []);
        oGbThis.aQueueByType = oGbThis.parseJson(oPackets['ByType'], []);
        oGbThis.nExceptionTotalCount = parseInt(oPackets['TotalCount'] || '0', 10) || 0;
      },
    );
  }

  setQueueType(sType: string): void {
    this.sQueueExceptionType = sType || '';
    this.nQueuePageNo = 1;
    this.loadExceptionQueue();
  }

  runExceptionAgent(): void {
    this.clearMessages();
    this.lAgentBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'runGstReconExceptionAgent',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lAgentBusy = false;
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'AI exception review failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'AI exception review completed.';
        oGbThis.setContextAction('AI exception review completed.', 'Review Open Items', 'OPEN_EXCEPTIONS');
        oGbThis.nQueuePageNo = 1;
        oGbThis.loadExceptionQueue();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  onExceptionSelectionChanged(): void {
    const aSelected = this.exceptionGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    this.setSelectedAi(oRow);
    if (!oRow) return;
    this.sReviewReason = oRow.ReasonCode || '';
    this.sReviewNote = oRow.Remarks || '';
    this.sReopenReason = '';
  }

  private setSelectedAi(oRow: any): void {
    this.sSelectedAiException = oRow?.ExceptionType || '';
    this.sSelectedAiAction = oRow?.RecommendedAction || '';
    this.sSelectedAiDetail = oRow?.ExceptionDetail || '';
    this.sSelectedAiConfidence = oRow?.ExceptionConfidence ?? null;
  }

  saveExceptionDecision(sActionStatus: string): void {
    const aSelected = this.exceptionGrid?.api?.getSelectedRows() || [];
    this.saveDecisionForRows(aSelected, sActionStatus, 'AI exception queue');
  }

  formatExceptionType(sCode: string): string {
    if (!sCode) return '';
    const oFound = this.aExceptionTypeOptions.find(o => o.Code === sCode);
    return oFound ? oFound.Label : sCode;
  }

  getExceptionTypeCount(sCode: string): number {
    const oFound = (this.aDashboardExceptions || []).find((o: any) => o.ExceptionType === sCode);
    return oFound ? Number(oFound.ExceptionCount || 0) : 0;
  }

  nQueuePageNext(): void {
    if (this.nQueuePageNo * this.sQueuePageSize < this.nExceptionTotalCount) {
      this.nQueuePageNo++;
      this.loadExceptionQueue();
    }
  }

  nQueuePagePrev(): void {
    if (this.nQueuePageNo > 1) {
      this.nQueuePageNo--;
      this.loadExceptionQueue();
    }
  }

  onQueueFilterChanged(): void {
    this.nQueuePageNo = 1;
    this.loadExceptionQueue();
  }

  add3BManualRow(): void {
    this.a3BManualRows.push({
      TableNo: '4D',
      Description: '',
      TaxableValue: 0,
      Igst: 0,
      Cgst: 0,
      Sgst: 0,
      Cess: 0,
      ItcAvailable: null,
      ItcReversed: null,
      ItcNet: null,
      PaidCash: null,
      PaidCredit: null,
    });
  }

  remove3BManualRow(nIndex: number): void {
    this.a3BManualRows.splice(nIndex, 1);
  }

  fill3BFromSummary(): void {
    this.a3BManualRows = (this.aGstr3BSummaryRows || []).map((oRow: any) => ({
      TableNo: oRow.TableNo || '',
      Description: oRow.Description || '',
      TaxableValue: Number(oRow.TaxableValue || 0),
      Igst: Number(oRow.Igst || 0),
      Cgst: Number(oRow.Cgst || 0),
      Sgst: Number(oRow.Sgst || 0),
      Cess: Number(oRow.Cess || 0),
      ItcAvailable: oRow.ItcAvailable === null || oRow.ItcAvailable === undefined ? null : Number(oRow.ItcAvailable),
      ItcReversed: oRow.ItcReversed === null || oRow.ItcReversed === undefined ? null : Number(oRow.ItcReversed),
      ItcNet: oRow.ItcNet === null || oRow.ItcNet === undefined ? null : Number(oRow.ItcNet),
      PaidCash: oRow.PaidCash === null || oRow.PaidCash === undefined ? null : Number(oRow.PaidCash),
      PaidCredit: oRow.PaidCredit === null || oRow.PaidCredit === undefined ? null : Number(oRow.PaidCredit),
    }));
    this.sStatusMsg = 'Current 3B rows copied to the manual editor. Change them and save.';
  }

  save3BManual(): void {
    if (this.a3BManualRows.length === 0) {
      this.showError('Add at least one GSTR-3B row before saving.');
      return;
    }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconGstr3BManual',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        Rows: JSON.stringify(this.a3BManualRows),
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'GSTR-3B manual save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'GSTR-3B manual entry saved.';
        oGbThis.a3BManualRows = [];
        oGbThis.loadGstr3BSummary();
        oGbThis.loadImports();
        oGbThis.loadDashboard();
      },
    );
  }

  loadPeriodStatus(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconPeriodStatus',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) return;
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.sPeriodStatus = oPackets['Status'] || 'DRAFT';
        oGbThis.oPeriod = oGbThis.parseJson(oPackets['Period'], {});
        oGbThis.sPeriodRemarks = oGbThis.oPeriod?.Remarks || '';
      },
    );
  }

  setPeriodStatus(sStatus: string): void {
    if (sStatus === 'DRAFT' && !this.sPeriodReason) {
      this.showError('Enter a reopen reason before moving the period back to draft.');
      return;
    }
    if ((sStatus === 'APPROVED' || sStatus === 'LOCKED') &&
        !window.confirm(`Move ${this.sReturnPeriod} to ${sStatus.replace('_', ' ')}?`)) {
      return;
    }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconPeriodStatus',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        Status: sStatus,
        Reason: this.sPeriodReason,
        Remarks: this.sPeriodRemarks,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Period status save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Period status saved.';
        oGbThis.sPeriodReason = '';
        oGbThis.loadPeriodStatus();
      },
    );
  }

  loadVendors(): void {
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconVendorSummary',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
      },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load vendor summary.');
          return;
        }
        oGbThis.aVendorRows = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Rows'], []);
      },
    );
  }

  onVendorSelectionChanged(): void {
    const aSelected = this.vendorGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    this.sVendorStatus = oRow?.FollowupStatus || 'NOT_STARTED';
    this.sVendorNote = oRow?.FollowupNote || '';
    this.sVendorLastContact = oRow?.LastContactOn || '';
    this.sVendorContactName = oRow?.ContactName || '';
    this.sVendorEmailTo = oRow?.EmailTo || '';
    this.sVendorEmailCc = oRow?.EmailCc || '';
    this.oEmailPreview = null;
  }

  saveVendorContact(): void {
    const aSelected = this.vendorGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) { this.showError('Select a supplier row first.'); return; }
    if (!this.sVendorEmailTo || !this.sVendorEmailTo.trim()) { this.showError('Enter the supplier email address.'); return; }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconVendorContact',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        SupplierGstin: oRow.SupplierGstin || '',
        SupplierName: oRow.SupplierName || '',
        ContactName: this.sVendorContactName || '',
        EmailTo: this.sVendorEmailTo || '',
        EmailCc: this.sVendorEmailCc || '',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) { oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to save email contact.'); return; }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Vendor email contact saved.';
        oGbThis.loadVendors();
      },
    );
  }

  previewMissing2BEmail(): void {
    const aSelected = this.vendorGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) { this.showError('Select a supplier row first.'); return; }
    if (!this.sVendorEmailTo || !this.sVendorEmailTo.trim()) { this.showError('Enter the supplier email address.'); return; }
    this.clearMessages();
    this.lEmailBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'previewGstReconMissing2BEmail',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
        SupplierGstin: oRow.SupplierGstin || '',
        EmailTo: this.sVendorEmailTo || '',
        EmailCc: this.sVendorEmailCc || '',
      },
      false,
      (oApiResponse: any) => {
        oGbThis.lEmailBusy = false;
        if (oApiResponse?.Result !== 1) { oGbThis.oEmailPreview = null; oGbThis.showError(oApiResponse?.ErrorMsg || 'Email preview failed.'); return; }
        oGbThis.oEmailPreview = oApiResponse.DataOutPackets || {};
        oGbThis.sStatusMsg = oGbThis.oEmailPreview.StatusMsg || 'Email preview ready.';
      },
    );
  }

  sendMissing2BEmail(): void {
    const aSelected = this.vendorGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) { this.showError('Select a supplier row first.'); return; }
    if (!this.oEmailPreview) { this.showError('Preview the email before sending.'); return; }
    this.clearMessages();
    this.lEmailBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'sendGstReconMissing2BEmail',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
        SupplierGstin: oRow.SupplierGstin || '',
        EmailTo: this.sVendorEmailTo || '',
        EmailCc: this.sVendorEmailCc || '',
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lEmailBusy = false;
        if (oApiResponse?.Result !== 1) { oGbThis.showError(oApiResponse?.ErrorMsg || 'Email send failed.'); return; }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Email processed.';
        oGbThis.oEmailPreview = null;
        oGbThis.loadVendors();
      },
    );
  }

  saveVendorFollowup(): void {
    const aSelected = this.vendorGrid?.api?.getSelectedRows() || [];
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) {
      this.showError('Select a supplier row first.');
      return;
    }
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconVendorFollowup',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        SupplierGstin: oRow.SupplierGstin || '',
        SupplierName: oRow.SupplierName || '',
        FollowupStatus: this.sVendorStatus,
        Note: this.sVendorNote,
        LastContactOn: this.sVendorLastContact,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Vendor follow-up save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Vendor follow-up saved.';
        oGbThis.loadVendors();
      },
    );
  }

  // ------------------------------------------------------------------
  // Decisions / export
  // ------------------------------------------------------------------
  onWorkbenchSelectionChanged(): void {
    this.aSelectedWorkbenchRows = this.workbenchGrid?.api?.getSelectedRows() || [];
    if (this.aSelectedWorkbenchRows.length === 0) { this.setSelectedAi(null); return; }
    const oRow: any = this.aSelectedWorkbenchRows[0];
    this.setSelectedAi(oRow);
    this.sReviewReason = oRow.ReasonCode || '';
    this.sReviewNote = oRow.Remarks || '';
    this.sReopenReason = '';
    this.aMatchCandidates = [];
    this.aMatchHistory = [];
  }

  onPurchaseSelectionChanged(): void {
    const aSelected = this.purchaseGrid?.api?.getSelectedRows() || [];
    if (aSelected.length === 0) { this.setSelectedAi(null); return; }
    const oRow: any = aSelected[0];
    this.setSelectedAi(oRow);
    this.sReviewReason = oRow.ReasonCode || '';
    this.sReviewNote = oRow.Remarks || '';
    this.sReopenReason = '';
    this.aMatchCandidates = [];
    this.aMatchHistory = [];
  }

  onSalesRowClicked(oEvent: any): void {
    this.openDrawerForRow(oEvent?.data, 'sales', -1);
  }

  onPurchaseRowClicked(oEvent: any): void {
    this.openDrawerForRow(oEvent?.data, 'purchase', -1);
  }

  onExceptionRowClicked(oEvent: any): void {
    this.openDrawerForRow(oEvent?.data, 'exceptions', Number(oEvent?.rowIndex ?? -1));
  }

  openDrawerForRow(oRow: any, sContext: string, nIndex: number): void {
    if (!oRow) return;
    this.oDrawerRow = oRow;
    this.sDrawerContext = sContext;
    this.nDrawerIndex = nIndex;
    this.sDrawerReason = oRow.ReasonCode || '';
    this.sDrawerNote = oRow.Remarks || '';
    this.sDrawerReopenReason = '';
    this.aDrawerCandidates = [];
    this.aDrawerHistory = [];
    this.lDrawerOpen = true;
  }

  closeDrawer(): void {
    this.lDrawerOpen = false;
    this.oDrawerRow = null;
    this.sDrawerContext = '';
    this.nDrawerIndex = -1;
    this.aDrawerCandidates = [];
    this.aDrawerHistory = [];
  }

  loadDrawerHistory(): void {
    if (!this.oDrawerRow) return;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconMatchHistory',
      { CompanyRowId: this.getCompanyRowId(), MatchRowId: String(this.oDrawerRow.MatchRowId) },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load history.');
          return;
        }
        oGbThis.aDrawerHistory = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Rows'], []);
      },
    );
  }

  findDrawerCandidates(): void {
    if (!this.oDrawerRow) return;
    this.lDrawerCandidatesBusy = true;
    this.aDrawerCandidates = [];
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconMatchCandidates',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowId: String(this.oDrawerRow.MatchRowId),
        SearchText: '',
      },
      false,
      (oApiResponse: any) => {
        oGbThis.lDrawerCandidatesBusy = false;
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Candidate search failed.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aDrawerCandidates = oGbThis.parseJson(oPackets['Candidates'], []);
        if (oGbThis.aDrawerCandidates.length === 0) {
          oGbThis.showError('No candidates found for this row.');
        }
      },
    );
  }

  linkDrawerCandidate(oCandidate: any): void {
    if (!this.oDrawerRow || !oCandidate?.CandidateRowId) return;
    this.linkCandidateToDrawer(Number(oCandidate.CandidateRowId));
  }

  linkSuggestedCandidate(): void {
    if (!this.oDrawerRow?.SuggestedCandidateRowId) return;
    this.linkCandidateToDrawer(Number(this.oDrawerRow.SuggestedCandidateRowId));
  }

  private linkCandidateToDrawer(nCandidateRowId: number): void {
    if (!this.oDrawerRow) return;
    this.clearMessages();
    this.lDrawerBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconManualMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchRowId: String(this.oDrawerRow.MatchRowId),
        CandidateRowId: String(nCandidateRowId),
        ReasonCode: this.sDrawerReason || 'MANUAL_MATCH',
        Note: this.sDrawerNote,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lDrawerBusy = false;
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Manual match failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Documents linked.';
        oGbThis.closeDrawer();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
        if (oGbThis.sActiveTab === 'exceptions') oGbThis.loadExceptionQueue();
      },
    );
  }

  drawerPrev(): void {
    if (this.sDrawerContext !== 'exceptions' || this.nDrawerIndex <= 0) return;
    const nIndex = this.nDrawerIndex - 1;
    this.openDrawerForRow(this.aExceptionRows[nIndex], 'exceptions', nIndex);
  }

  drawerNext(): void {
    if (this.sDrawerContext !== 'exceptions') return;
    if (this.nDrawerIndex < 0 || this.nDrawerIndex >= this.aExceptionRows.length - 1) return;
    const nIndex = this.nDrawerIndex + 1;
    this.openDrawerForRow(this.aExceptionRows[nIndex], 'exceptions', nIndex);
  }

  getDrawerTitle(): string {
    return this.sDrawerContext === 'sales' ? 'Sales invoice detail'
      : this.sDrawerContext === 'purchase' ? 'Purchase ITC detail'
      : 'Open item detail';
  }

  saveDrawerDecision(sActionStatus: string): void {
    if (!this.oDrawerRow) return;
    if (sActionStatus === 'REOPENED' && !this.sDrawerReopenReason.trim()) {
      this.showError('Enter a reopen reason before reopening the row.');
      return;
    }
    this.clearMessages();
    this.lDrawerBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchRowIds: String(this.oDrawerRow.MatchRowId),
        ActionStatus: sActionStatus,
        ReasonCode: this.sDrawerReason,
        Note: this.sDrawerNote,
        ReopenReason: this.sDrawerReopenReason,
        Remarks: this.sDrawerNote || `Marked ${sActionStatus} from detail panel.`,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lDrawerBusy = false;
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oGbThis.closeDrawer();
        oGbThis.workbenchGrid?.api?.deselectAll();
        oGbThis.purchaseGrid?.api?.deselectAll();
        oGbThis.exceptionGrid?.api?.deselectAll();
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
        if (oGbThis.sActiveTab === 'exceptions') oGbThis.loadExceptionQueue();
      },
    );
  }

  saveDecision(sActionStatus: string): void {
    this.saveDecisionForRows(
      this.workbenchGrid?.api?.getSelectedRows() || [],
      sActionStatus,
      'GST reconciliation workbench',
    );
  }

  saveItcDecision(sActionStatus: string): void {
    this.saveDecisionForRows(
      this.itcControlGrid?.api?.getSelectedRows() || [],
      sActionStatus,
      'GSTR-2B vs 3B ITC control',
    );
  }

  private saveDecisionForRows(aSelected: any[], sActionStatus: string, sSource: string): void {
    if (aSelected.length === 0) {
      this.showError('Select at least one row.');
      return;
    }
    if (sActionStatus === 'REOPENED' && !this.sReopenReason.trim()) {
      this.showError('Enter a reopen reason before reopening the selected row(s).');
      return;
    }
    const sRowIds = aSelected.map((oRow: any) => oRow.MatchRowId).join(',');
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconDecision',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchRowIds: sRowIds,
        ActionStatus: sActionStatus,
        ReasonCode: this.sReviewReason,
        Note: this.sReviewNote,
        ReopenReason: this.sReopenReason,
        Remarks: this.sReviewNote || `Marked ${sActionStatus} from ${sSource}.`,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Decision save failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Decision saved.';
        oGbThis.workbenchGrid?.api?.deselectAll();
        oGbThis.purchaseGrid?.api?.deselectAll();
        oGbThis.itcControlGrid?.api?.deselectAll();
        oGbThis.exceptionGrid?.api?.deselectAll();
        oGbThis.aSelectedWorkbenchRows = [];
        oGbThis.sReopenReason = '';
        oGbThis.setSelectedAi(null);
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadGstr3BSummary();
        oGbThis.loadDashboard();
        if (oGbThis.sActiveTab === 'exceptions') oGbThis.loadExceptionQueue();
      },
    );
  }

  findCandidates(): void {
    const aSelected = this.sActiveTab === 'gstr2b'
      ? (this.purchaseGrid?.api?.getSelectedRows() || [])
      : (this.workbenchGrid?.api?.getSelectedRows() || []);
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) {
      this.showError(this.sActiveTab === 'gstr2b'
        ? 'Select a GSTR-2B workbench row first.'
        : 'Select a GSTR-1 workbench row first.');
      return;
    }
    if (oRow.BookRowId && oRow.PortalDocRowId) {
      this.showError('This row is already linked on both sides. Unlink the manual match instead.');
      return;
    }
    this.clearMessages();
    this.lCandidateBusy = true;
    this.aMatchCandidates = [];
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconMatchCandidates',
      {
        CompanyRowId: this.getCompanyRowId(),
        MatchRowId: String(oRow.MatchRowId),
        SearchText: this.sCandidateSearch,
      },
      false,
      (oApiResponse: any) => {
        oGbThis.lCandidateBusy = false;
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Candidate search failed.');
          return;
        }
        const oPackets = oApiResponse.DataOutPackets || {};
        oGbThis.aMatchCandidates = oGbThis.parseJson(oPackets['Candidates'], []);
        oGbThis.sCandidateSide = oPackets['Side'] || '';
        oGbThis.nCandidateMatchRowId = Number(oPackets['MatchRowId'] || 0);
        oGbThis.sStatusMsg = oGbThis.aMatchCandidates.length > 0
          ? `${oGbThis.aMatchCandidates.length} candidate(s) found. Select one and click Link Selected Candidate.`
          : 'No candidates found. Change the search text or check the period.';
      },
    );
  }

  linkCandidate(): void {
    const aSelected = (this.sActiveTab === 'gstr2b'
      ? this.purchaseCandidateGrid?.api?.getSelectedRows()
      : this.candidateGrid?.api?.getSelectedRows()) || [];
    if (aSelected.length === 0 || !this.nCandidateMatchRowId) {
      this.showError('Select a candidate row first.');
      return;
    }
    this.clearMessages();
    this.lMatchBusy = true;
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'saveGstReconManualMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchRowId: String(this.nCandidateMatchRowId),
        CandidateRowId: String(aSelected[0].CandidateRowId),
        ReasonCode: this.sReviewReason || 'MANUAL_MATCH',
        Note: this.sReviewNote,
      },
      true,
      (oApiResponse: any) => {
        oGbThis.lMatchBusy = false;
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Manual match failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Documents manually matched.';
        oGbThis.aMatchCandidates = [];
        oGbThis.nCandidateMatchRowId = 0;
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  unlinkManualMatch(): void {
    const aSelected = this.sActiveTab === 'gstr2b'
      ? (this.purchaseGrid?.api?.getSelectedRows() || [])
      : (this.workbenchGrid?.api?.getSelectedRows() || []);
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) {
      this.showError('Select a workbench row first.');
      return;
    }
    if (!window.confirm('Remove the manual link and return this row to the unmatched bucket?')) return;
    this.clearMessages();
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'removeGstReconManualMatch',
      {
        CompanyRowId: this.getCompanyRowId(),
        ReturnPeriod: this.sReturnPeriod,
        Gstin: this.sOurGstin,
        MatchRowId: String(oRow.MatchRowId),
        Reason: this.sReviewReason || 'MANUAL_UNLINKED',
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unlink failed.');
          return;
        }
        oGbThis.sStatusMsg = oApiResponse.DataOutPackets?.StatusMsg || 'Manual link removed.';
        oGbThis.loadWorkbench();
        oGbThis.loadPurchaseWorkbench();
        oGbThis.loadDashboard();
      },
    );
  }

  loadMatchHistory(): void {
    const aSelected = this.sActiveTab === 'gstr2b'
      ? (this.purchaseGrid?.api?.getSelectedRows() || [])
      : (this.workbenchGrid?.api?.getSelectedRows() || []);
    const oRow: any = aSelected.length > 0 ? aSelected[0] : null;
    if (!oRow) {
      this.showError('Select a workbench row first.');
      return;
    }
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'getGstReconMatchHistory',
      { CompanyRowId: this.getCompanyRowId(), MatchRowId: String(oRow.MatchRowId) },
      false,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Unable to load match history.');
          return;
        }
        oGbThis.aMatchHistory = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Rows'], []);
        oGbThis.sStatusMsg = oGbThis.aMatchHistory.length > 0
          ? 'Match history loaded.'
          : 'No history has been recorded for this row yet.';
      },
    );
  }

  exportCsv(): void {
    this.exportWorkbenchCsv(
      'BOOK_VS_GSTR1',
      this.sMatchStatus,
      this.sActionStatus,
      this.sExceptionTypeFilter,
      this.aWorkbenchColumnDefs,
      `gst-reconciliation-${this.sReturnPeriod}.csv`,
    );
  }

  private exportWorkbenchCsv(sScope: string, sMatchStatus: string, sActionStatus: string,
    sExceptionType: string, aColumnDefs: ColDef[], sFileName: string): void {
    this.clearMessages();
    this.sStatusMsg = 'Building the full export from the server. This can take a few seconds for large periods.';
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'exportGstReconWorkbench',
      {
        CompanyRowId: this.getCompanyRowId(),
        Gstin: this.sOurGstin,
        ReturnPeriod: this.sReturnPeriod,
        MatchScope: sScope,
        MatchStatus: sMatchStatus,
        ActionStatus: sActionStatus,
        ExceptionType: sExceptionType,
      },
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result !== 1) {
          oGbThis.showError(oApiResponse?.ErrorMsg || 'Full export failed.');
          return;
        }
        const aRows = oGbThis.parseJson(oApiResponse.DataOutPackets?.['Rows'], []);
        if (aRows.length === 0) {
          oGbThis.showError('There is nothing to export for these filters.');
          return;
        }
        const aColumns = aColumnDefs.map((c: any) => c.field);
        const aHeader = aColumnDefs.map((c: any) => c.headerName);
        const aLines = [aHeader.join(',')];
        aRows.forEach((oRow: any) => {
          aLines.push(aColumns.map((sField: string) => oGbThis.csvValue(oRow[sField])).join(','));
        });
        const oBlob = new Blob([aLines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
        const sUrl = URL.createObjectURL(oBlob);
        const oLink = document.createElement('a');
        oLink.href = sUrl;
        oLink.download = sFileName;
        oLink.click();
        URL.revokeObjectURL(sUrl);
        oGbThis.sStatusMsg = `Exported ${aRows.length} row(s) from the server.`;
      },
    );
  }

  savePurchaseDecision(sActionStatus: string): void {
    const aSelected = this.purchaseGrid?.api?.getSelectedRows() || [];
    if (aSelected.length === 0) {
      this.showError('Select at least one GSTR-2B row.');
      return;
    }
    this.saveDecisionForRows(aSelected, sActionStatus, 'GSTR-2B workbench');
  }

  exportPurchaseCsv(): void {
    this.exportWorkbenchCsv(
      'BOOK_VS_GSTR2B',
      this.sPurchaseMatchStatus,
      this.sPurchaseActionStatus,
      this.sPurchaseExceptionTypeFilter,
      this.aPurchaseColumnDefs,
      `gstr2b-reconciliation-${this.sReturnPeriod}.csv`,
    );
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------
  getCompanyRowId(): string {
    try {
      const oSession: any = JSON.parse(localStorage.getItem('LegacySessionData') || '{}');
      return oSession?.LoginAccount?.Code || '';
    } catch {
      return '';
    }
  }

  parseJson(sValue: any, oDefault: any): any {
    if (sValue === null || sValue === undefined || sValue === '') return oDefault;
    if (typeof sValue !== 'string') return sValue;
    try {
      return JSON.parse(sValue);
    } catch {
      return oDefault;
    }
  }

  csvValue(oValue: any): string {
    if (oValue === null || oValue === undefined) return '';
    const sValue = String(oValue);
    return '"' + sValue.replace(/"/g, '""') + '"';
  }

  toLocalDateString(dDate: Date): string {
    const nYear = dDate.getFullYear();
    const nMonth = ('0' + (dDate.getMonth() + 1)).slice(-2);
    const nDay = ('0' + dDate.getDate()).slice(-2);
    return `${nYear}-${nMonth}-${nDay}`;
  }

  toPeriod(dDate: Date): string {
    const nYear = dDate.getFullYear();
    const nMonth = ('0' + (dDate.getMonth() + 1)).slice(-2);
    return `${nYear}-${nMonth}`;
  }

  showError(sMessage: string): void {
    this.sErrorMsg = sMessage;
    this.sStatusMsg = '';
  }

  clearMessages(): void {
    this.sErrorMsg = '';
    this.sStatusMsg = '';
    this.clearContextAction();
  }

  formatAmount(oValue: any): string {
    if (oValue === null || oValue === undefined || oValue === '') return '0.00';
    const nValue = Number(oValue);
    return isNaN(nValue) ? String(oValue) : nValue.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  previousPage(): void {
    if (this.sPageNo > 1) {
      this.sPageNo--;
      this.loadWorkbench();
    }
  }

  nextPage(): void {
    if (this.sPageNo * this.sPageSize < this.nTotalCount) {
      this.sPageNo++;
      this.loadWorkbench();
    }
  }

  previousPurchasePage(): void {
    if (this.sPurchasePageNo > 1) {
      this.sPurchasePageNo--;
      this.loadPurchaseWorkbench();
    }
  }

  nextPurchasePage(): void {
    if (this.sPurchasePageNo * this.sPurchasePageSize < this.nPurchaseTotalCount) {
      this.sPurchasePageNo++;
      this.loadPurchaseWorkbench();
    }
  }
}
