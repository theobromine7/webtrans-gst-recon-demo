import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from '../../../framework/core/localstorage.service';
import { UtilityService } from '../../../framework/core/utility.service';
import { FinanceDashboardService } from './finance-dashboard.service';
import {
  BranchOption,
  FinanceChartPoint,
  FinanceCustomerOption,
  FinanceDashboardFilter,
  FinanceDashboardResponse,
  FinanceDrilldownRow,
  FinanceMetricCard,
  FinanceTopListRow
} from './finance-dashboard.models';

interface ChartPanel  { id: string; title: string; subtitle: string; }
interface TopListPanel { id: string; title: string; subtitle: string; }

@Component({
  selector: 'app-finance-dashboard',
  templateUrl: './finance-dashboard.component.html',
  styleUrls: ['./finance-dashboard.component.css']
})
export class FinanceDashboardComponent implements OnInit {

  // -- Public state ----------------------------------------------------
  dashboard: FinanceDashboardResponse | null = null;
  loading    = true;
  error      = '';
  branchDropdownOpen = false;
  drawerOpen    = false;
  drawerLoading = false;
  drawerTitle   = '';
  drawerCardType = '';
  drawerRows: FinanceDrilldownRow[] = [];
  drawerTotalRecords = 0;
  drawerPageIndex = 1;
  drawerPageSize = 100;
  branchSearch = '';
  customerLookupOpen = false;
  customerLookupLoading = false;
  customerOptions: FinanceCustomerOption[] = [];
  deferredLoading = false;
  readonly showCostControl = false;

  readonly chartPanels: ChartPanel[] = [
    { id: 'revenue-by-payment', title: 'Revenue',         subtitle: 'Payment-type split' },
    { id: 'outstanding-aging',  title: 'Outstanding',     subtitle: 'Receivable aging' },
    { id: 'payable-aging',      title: 'Payable',         subtitle: 'Vendor aging' },
    { id: 'costing',            title: 'Costing',         subtitle: 'Revenue against cost' },
    { id: 'vehicle-expense',    title: 'Vehicle Expense', subtitle: 'Actual against standard' }
  ];

  readonly topListPanels: TopListPanel[] = [
    { id: 'overdue-customers',        title: 'Overdue Customers',        subtitle: 'Top 10 by outstanding' },
    { id: 'overdue-vendors',          title: 'Overdue Vendors',          subtitle: 'Top 10 by payable' }
  ];

  filter: FinanceDashboardFilter = {
    loginUserId: 'U1001',
    loginBranchRowId: 268436349,
    branchRowIds: [],
    customerSearch: ''
  };

  // -- Icon maps (static, zero allocations at runtime) -----------------
  private static readonly FINANCE_ICON_MAP: Record<string, string> = {
    'total-revenue':               'mdi-currency-inr',
    'billed-revenue':              'mdi-receipt-text-outline',
    'pending-billing':             'mdi-file-alert-outline',
    'credit-cs':                   'mdi-file-clock-outline',
    'revenue-paid':                'mdi-cash-check',
    'revenue-topay':               'mdi-cash-clock',
    'revenue-tbb':                 'mdi-bank-check',
    'total-outstanding':           'mdi-chart-timeline-variant',
    'receivable-30':               'mdi-calendar-clock',
    'receivable-60':               'mdi-calendar-alert',
    'receivable-90':               'mdi-calendar-alert',
    'receivable-90-plus':          'mdi-calendar-remove',
    'pending-final-approval':      'mdi-file-document-alert-outline',
    'credit-outstanding':          'mdi-credit-card-clock-outline',
    'cash-bank-outstanding':       'mdi-bank-transfer',
    'other-receipt-outstanding':   'mdi-receipt-clock-outline',
    'overdue-outstanding':         'mdi-clock-alert-outline',
    'collection-rate':             'mdi-percent-outline',
    'recovery-efficiency':         'mdi-trending-up',
    'total-payable':               'mdi-bank-transfer-out',
    'total-payable-overdue':       'mdi-alert-circle-outline',
    'fastag-balance':              'mdi-highway',
    'diesel-balance':              'mdi-fuel',
    'cost-per-kg':                 'mdi-weight-kilogram',
    'gross-margin':                'mdi-scale-balance',
    'fuel-expense':                'mdi-fuel',
    'delivery-rate':               'mdi-truck-check-outline',
    'on-time-delivery':            'mdi-timer-check-outline',
    'vehicle-expense-performance': 'mdi-speedometer',
    'total-idle-time':             'mdi-timer-pause-outline',
    'avg-mileage':                 'mdi-road-variant',
  };
  private static readonly SECTION_ICON_MAP: Record<string, string> = {
    'Billing':             'mdi-receipt-text-outline',
    'Recovery':            'mdi-cash-refund',
    'Payable':             'mdi-bank-transfer-out',
    'Costing':             'mdi-chart-bar',
    'KPI':                 'mdi-speedometer',
    'Vehicle':             'mdi-truck-outline',
  };

  // -- Reusable Intl formatters (created once, used for every format call) --
  private readonly _numFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 0 });
  private readonly _decFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 2 });
  private readonly _pctFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 1 });

  // -- Memoization cache fields ----------------------------------------
  private _lastDashboard: FinanceDashboardResponse | null | undefined;
  private _allCardsCache: FinanceMetricCard[] = [];
  private _allCardsMap   = new Map<string, FinanceMetricCard>();
  private _chartRowsCache = new Map<string, FinanceChartPoint[]>();
  private _chartMaxCache  = new Map<string, number>();
  private _topRowsCache   = new Map<string, FinanceTopListRow[]>();
  private _agingMaxCache  = 1;
  private customerLookupTimer: ReturnType<typeof setTimeout> | null = null;
  private dashboardLoadSeq = 0;
  private branchSelectionTouched = false;

  constructor(
    private readonly financeDashboardService: FinanceDashboardService,
    private readonly activatedRoute: ActivatedRoute,
    private readonly router: Router,
    private readonly localStorageService: LocalStorageService
  ) {}

  ngOnInit(): void { this.loadDashboard(); }

  // -- Data loading ----------------------------------------------------
  loadDashboard(): void {
    this.syncLoginBranchSelection();
    const loadSeq = ++this.dashboardLoadSeq;
    this.loading = true;
    this.deferredLoading = false;
    this.error   = '';
    this.financeDashboardService.getDashboard(this.filter, { includeRecovery: false, includePayable: false }).subscribe({
      next: (dashboard) => {
        if (loadSeq !== this.dashboardLoadSeq) { return; }
        this.dashboard = dashboard;
        if (this.filter.branchRowIds.length === 0) {
          this.filter.branchRowIds = dashboard.selectedBranches.map((b) => b.rowId);
        }
        this.loading = false;
        this.loadDeferredDashboard(loadSeq);
      },
      error: () => {
        if (loadSeq !== this.dashboardLoadSeq) { return; }
        this.loading = false;
        this.error = 'Unable to load finance dashboard. Check API availability, stored procedures, and branch access.';
      }
    });
  }

  private loadDeferredDashboard(loadSeq: number): void {
    this.syncLoginBranchSelection();
    this.deferredLoading = true;
    this.financeDashboardService.getDashboard(this.filter, { includeRecovery: true, includePayable: true }).subscribe({
      next: (dashboard) => {
        if (loadSeq !== this.dashboardLoadSeq) { return; }
        this.dashboard = dashboard;
        this.deferredLoading = false;
      },
      error: () => {
        if (loadSeq !== this.dashboardLoadSeq) { return; }
        this.deferredLoading = false;
      }
    });
  }

  // -- Branch controls -------------------------------------------------
  toggleBranch(rowId: number): void {
    if ((this.dashboard?.authorizedBranches.length ?? 0) <= 1 || this.loading) { return; }
    this.branchSelectionTouched = true;
    const selected = new Set(this.filter.branchRowIds);
    if (selected.has(rowId)) {
      if (selected.size === 1) { return; }
      selected.delete(rowId);
    } else {
      selected.add(rowId);
    }
    this.filter.branchRowIds = [...selected];
    this.branchDropdownOpen  = true;
    this.loadDashboard();
  }

  branchSelected(rowId: number): boolean {
    return this.filter.branchRowIds.includes(rowId);
  }

  branchSelectionDisabled(branch: BranchOption): boolean {
    return this.loading || !branch.isSelectable || (this.dashboard?.authorizedBranches.length ?? 0) <= 1;
  }

  filteredBranches(): BranchOption[] {
    const search   = this.branchSearch.trim().toLowerCase();
    const branches = this.dashboard?.authorizedBranches ?? [];
    return !search ? branches : branches.filter((b) => `${b.name} ${b.code}`.toLowerCase().includes(search));
  }

  selectedBranchLabel(): string {
    const branches = this.dashboard?.selectedBranches ?? [];
    if (branches.length === 0) { return 'Login branch'; }
    return branches.length === 1 ? branches[0].name : `${branches.length} branches selected`;
  }

  // -- Branch select-all / clear-all -----------------------------------
  selectableBranches(): BranchOption[] {
    return (this.dashboard?.authorizedBranches ?? []).filter((b) => b.isSelectable);
  }

  allBranchesSelected(): boolean {
    const selectable = this.selectableBranches();
    return selectable.length > 0 && selectable.every((b) => this.filter.branchRowIds.includes(b.rowId));
  }

  selectAllBranches(): void {
    if (this.loading) { return; }
    const all = this.selectableBranches().map((b) => b.rowId);
    if (all.length === 0) { return; }
    this.branchSelectionTouched = true;
    this.filter.branchRowIds = all;
    this.loadDashboard();
  }

  clearBranchSelection(): void {
    if (this.loading) { return; }
    const first = this.selectableBranches()[0];
    if (!first) { return; }
    this.branchSelectionTouched = true;
    this.filter.branchRowIds = [first.rowId];
    this.loadDashboard();
  }

  private syncLoginBranchSelection(): void {
    if (this.branchSelectionTouched) { return; }

    const sessionData: any = this.localStorageService.getSessionData();
    const loginBranchRowId = Number(sessionData?.LoginBranch?.Code || 0);
    if (!Number.isFinite(loginBranchRowId) || loginBranchRowId <= 0) { return; }

    this.filter.loginBranchRowId = loginBranchRowId;
    if (this.filter.branchRowIds.length === 0 || this.filter.branchRowIds.length === 1) {
      this.filter.branchRowIds = [loginBranchRowId];
    }
  }

  // -- Customer filter -------------------------------------------------
  applyCustomerFilter(): void {
    if (!this.filter.customerSearch.trim()) {
      this.clearCustomerFilter();
      return;
    }

    this.customerLookupOpen = false;
    this.loadDashboard();
  }

  onCustomerSearchChange(): void {
    this.filter.customerRowId = null;
    const term = this.filter.customerSearch.trim();
    if (this.customerLookupTimer) {
      clearTimeout(this.customerLookupTimer);
    }

    if (term.length < 2) {
      this.customerOptions = [];
      this.customerLookupOpen = false;
      return;
    }

    this.customerLookupTimer = setTimeout(() => this.loadCustomerLookup(term), 250);
  }

  openCustomerLookup(): void {
    const term = this.filter.customerSearch.trim();
    if (term.length >= 2 && this.customerOptions.length > 0) {
      this.customerLookupOpen = true;
      return;
    }
    if (term.length >= 2) {
      this.loadCustomerLookup(term);
    }
  }

  selectCustomer(option: FinanceCustomerOption): void {
    this.filter.customerRowId = option.rowId;
    this.filter.customerSearch = option.name;
    this.customerLookupOpen = false;
    this.customerOptions = [];
    this.loadDashboard();
  }

  clearCustomerFilter(): void {
    this.filter.customerSearch = '';
    this.filter.customerRowId = null;
    this.customerOptions = [];
    this.customerLookupOpen = false;
    this.loadDashboard();
  }

  trackCustomerOption(_: number, option: FinanceCustomerOption): number {
    return option.rowId;
  }

  private loadCustomerLookup(term: string): void {
    this.customerLookupLoading = true;
    this.customerLookupOpen = true;
    this.financeDashboardService.getCustomerLookup(term).subscribe({
      next: (options) => {
        if (this.filter.customerSearch.trim() !== term) {
          this.customerLookupLoading = false;
          return;
        }
        this.customerOptions = options.filter((option) => option.rowId > 0 && option.name.length > 0);
        this.customerLookupLoading = false;
      },
      error: () => {
        this.customerOptions = [];
        this.customerLookupLoading = false;
      }
    });
  }

  // -- Cache invalidation (O(1) guard; full rebuild only on new reference) --
  private _ensureCache(): void {
    if (this.dashboard === this._lastDashboard) { return; }
    this._lastDashboard = this.dashboard;
    const d = this.dashboard;

    this._allCardsCache = d ? [
      ...d.billingSummary, ...d.recoverySummary, ...d.payableSummary,
      ...(this.showCostControl ? d.costingSummary : [])
    ] : [];
    this._allCardsMap = new Map(this._allCardsCache.map((c) => [c.id, c]));

    this._chartRowsCache.clear();
    this._chartMaxCache.clear();
    for (const panel of this.chartPanels) {
      const rows = (d?.chartsData ?? [])
        .filter((p) => p.chartId === panel.id)
        .sort((a, b) => a.sortOrder - b.sortOrder || a.label.localeCompare(b.label));
      this._chartRowsCache.set(panel.id, rows);
      this._chartMaxCache.set(panel.id, Math.max(...rows.map((r) => Number(r.amount || 0)), 1));
    }

    this._topRowsCache.clear();
    for (const panel of this.topListPanels) {
      this._topRowsCache.set(panel.id,
        (d?.topLists ?? [])
          .filter((r) => r.listId === panel.id)
          .sort((a, b) => a.rankNo - b.rankNo)
      );
    }

    const aging = (d?.agingBuckets ?? []).flatMap((b) => [b.receivableAmount, b.payableAmount]);
    this._agingMaxCache = Math.max(...aging, 1);
  }

  // -- Memoized data accessors (all O(1) after first call per dashboard) --
  allCards(): FinanceMetricCard[]   { this._ensureCache(); return this._allCardsCache; }
  cardById(id: string): FinanceMetricCard | null { this._ensureCache(); return this._allCardsMap.get(id) ?? null; }
  chartRows(chartId: string): FinanceChartPoint[] { this._ensureCache(); return this._chartRowsCache.get(chartId) ?? []; }
  topRows(listId: string): FinanceTopListRow[]    { this._ensureCache(); return this._topRowsCache.get(listId) ?? []; }
  recoverySummaryCards(): FinanceMetricCard[] {
    return (this.dashboard?.recoverySummary ?? []).filter((card) => card.id !== 'top-overdue-customers');
  }

  keyMetricCards(): FinanceMetricCard[] {
    this._ensureCache();
    return ['total-revenue', 'total-outstanding', 'total-payable', 'fastag-balance', 'diesel-balance']
      .map((id) => this._allCardsMap.get(id))
      .filter((card): card is FinanceMetricCard => !!card);
  }

  barHeight(point: FinanceChartPoint, chartId: string): number {
    this._ensureCache();
    return Math.max(9, Math.min(100, (Number(point.amount || 0) / (this._chartMaxCache.get(chartId) ?? 1)) * 100));
  }
  agingWidth(value: number): number {
    this._ensureCache();
    return Math.max(6, Math.min(100, (Number(value || 0) / this._agingMaxCache) * 100));
  }

  sectionTotal(cards: FinanceMetricCard[]): number {
    return cards.reduce((total, c) => total + Number(c.primaryValue || 0), 0);
  }

  // -- View helpers ----------------------------------------------------
  cardIconClass(card: FinanceMetricCard): string {
    return FinanceDashboardComponent.FINANCE_ICON_MAP[card.id]
        ?? FinanceDashboardComponent.SECTION_ICON_MAP[card.section]
        ?? 'mdi-chart-box-outline';
  }

  trendClass(card: FinanceMetricCard): string {
    return card.trendPercent >= 0 ? 'trend-up' : 'trend-dn';
  }

  cardSubtitle(card: FinanceMetricCard): string {
    return String(card.subtitle || '').split('|')[0] || '';
  }

  cardBreakdown(card: FinanceMetricCard): { label: string; value: string }[] {
    return String(card.subtitle || '')
      .split('|')
      .slice(1)
      .map((part) => {
        const pieces = part.split(':');
        return {
          label: (pieces[0] || '').trim(),
          value: pieces.slice(1).join(':').trim()
        };
      })
      .filter((item) => item.label && item.value);
  }

  chartUnit(panelId: string): string {
    return (panelId === 'revenue-by-payment' || panelId.includes('aging')
         || panelId === 'costing' || panelId === 'vehicle-expense')
      ? 'currency' : 'decimal';
  }

  // -- Drilldown -------------------------------------------------------
  openCard(card: FinanceMetricCard): void {
    this.loadDrilldown(card.drilldownType, `${card.section} / ${card.title}`);
  }
  openCardBreakdown(event: Event, card: FinanceMetricCard, item: { label: string; value: string }): void {
    event.preventDefault();
    event.stopPropagation();

    const label = item.label.toLowerCase();
    if (card.id === 'pending-final-approval') {
      this.loadDrilldown(card.drilldownType, `${card.section} / ${card.title} / ${item.label}`, { ReceiptMode: item.label });
      return;
    }
    if (card.id === 'total-revenue') {
      this.loadDrilldown(card.drilldownType, `${card.section} / ${card.title} / ${item.label}`, { LrType: item.label });
      return;
    }

    const paymentType = label.includes('topay/paid') ? 'ToPay/Paid' : label.includes('tbb') ? 'CR Bill' : '';
    if (!paymentType) {
      this.openCard(card);
      return;
    }

    this.loadDrilldown(card.drilldownType, `${card.section} / ${card.title} / ${item.label}`, { PaymentType: paymentType });
  }
  openTopList(row: FinanceTopListRow): void {
    this.loadDrilldown(row.drilldownType, row.name, this.drilldownContextForTopRow(row));
  }
  openTopListPanel(panel: TopListPanel): void {
    this.loadDrilldown(this.drilldownTypeForTopPanel(panel.id), panel.title);
  }
  openAgingBucket(bucket: string, side: 'receivable' | 'payable'): void {
    const label = side === 'receivable' ? 'Receivable' : 'Payable';
    this.loadDrilldown(this.agingCardType(side, bucket), `${label} Aging / ${bucket}`);
  }
  openChartPoint(point: FinanceChartPoint): void {
    this.loadDrilldown(this.cardTypeForChartPoint(point), `${point.series} / ${point.label}`);
  }

  documentUrl = (row: FinanceDrilldownRow, documentType: 'lr' | 'bill' | 'trip'): string => {
    const routeName = documentType === 'lr' ? 'JwfLrEntry_C' : documentType === 'bill' ? 'BillEntry' : 'TripClosing';
    if (documentType !== 'lr' && !this.routeExists(routeName)) { return ''; }
    const docNo = documentType === 'lr' ? row.lrNo : documentType === 'bill' ? row.billNo : row.tripNo;
    const queryParams: Record<string, string> = { LegacySessionId: this.currentLegacySessionId() };
    if (documentType === 'lr') { queryParams['EntityRowId'] = String(row.rowId); } else { queryParams['DocNo'] = docNo; }
    const routeUrl = this.router.serializeUrl(
      this.router.createUrlTree(['/App', routeName], { queryParams, queryParamsHandling: null })
    );
    return typeof window === 'undefined' ? routeUrl : new URL(routeUrl, window.location.origin).toString();
  };

  navigateDocument(event: { row: FinanceDrilldownRow; documentType: 'lr' | 'bill' | 'trip' }): void {
    if (event.documentType !== 'lr' || event.row.rowId <= 0) { return; }
    const url = this.documentUrl(event.row, event.documentType);
    if (url && typeof window !== 'undefined') { window.open(url, '_blank', 'noopener'); }
  }

  // -- Formatting (Intl reuse — no per-call toLocaleString allocation) -
  formatMetric(card: FinanceMetricCard): string { return this.formatByUnit(card.primaryValue, card.unit); }

  formatByUnit(value: number, unit: string): string {
    const n = Number(value || 0);
    if (unit === 'currency') { return 'INR ' + this._numFmt.format(n); }
    if (unit === 'percent')  { return this._pctFmt.format(n) + '%'; }
    if (unit === 'hours')    { return this._numFmt.format(n) + ' h'; }
    return this._decFmt.format(n);
  }

  formatDate(value: string): string {
    return new Date(value).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
  }

  formatDateTime(value: string): string {
    return new Date(value).toLocaleString('en-IN', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' });
  }

  // -- Export ----------------------------------------------------------
  exportDashboard(): void {
    if (!this.dashboard) { return; }
    const rows = [
      ['Section', 'Metric', 'Value', 'Unit', 'Secondary Value', 'Secondary Label'],
      ...this.allCards().map((c) => [c.section, c.title, String(c.primaryValue), c.unit, String(c.secondaryValue), c.secondaryLabel])
    ];
    this.downloadCsv('finance-dashboard.csv', rows);
  }

  exportDrawer(): void {
    if (this.drawerCardType === 'today-topay-paid-recovery') {
      const headers = ['GcNo', 'lr_create_date', 'from_branch', 'to_branch', 'currunt_branch', 'consignee', 'consignor',
        'billing_party', 'billing_station', 'delivery_type', 'lr_type', 'pay_type', 'lr_status', 'lar_no', 'lar_date',
        'lr_total_amount', 'drsno', 'drsdate', 'setno', 'setdate', 'LRStatus'];
      const rows = [
        headers,
        ...this.drawerRows.map((row) => [
          row.gcNo || row.lrNo,
          this.formatCsvDate(row.lrCreateDate ?? row.createdDate ?? ''),
          row.fromBranch,
          row.toBranch,
          row.currentBranch,
          row.consignee,
          row.consignor,
          row.billingParty ?? row.customer,
          row.billingStation ?? '',
          row.deliveryType ?? '',
          row.lrType ?? '',
          row.payType ?? row.paymentType,
          row.lrStatus ?? '',
          row.larNo ?? '',
          this.formatCsvDate(row.larDate ?? ''),
          String(row.lrTotalAmount ?? row.amount ?? ''),
          row.drsNo ?? '',
          this.formatCsvDate(row.drsDate ?? ''),
          row.setNo ?? '',
          this.formatCsvDate(row.setDate ?? ''),
          row.lrStatusText ?? row.status
        ])
      ];
      this.downloadCsv('finance-dashboard-topay-paid-pending.csv', rows);
      return;
    }

    if (this.drawerCardType === 'pending-billing' || this.drawerCardType === 'credit-cs') {
      const isCreditCs = this.drawerCardType === 'credit-cs';
      const rows = [
        ['LR No', ...(isCreditCs ? ['Challan No'] : []),
         'LR Date', 'Status', 'POD Status', 'LR Type', 'Load Category', 'App Booking', 'Billing Customer',
        'Consignor', 'Consignee', 'From Branch', 'To Branch', 'Current Branch', 'Billing Branch'],
        ...this.drawerRows.map((row) => [
          row.lrNo, ...(isCreditCs ? [row.billNo] : []), this.formatCsvDate(row.createdDate ?? ''), row.status, row.podStatus,
          row.lrType ?? '', row.loadCategory ?? '', row.appBooking ?? '', row.customer, row.consignor, row.consignee, row.fromBranch || row.branch,
          row.toBranch, row.currentBranch, row.billingBranch
        ])
      ];
      this.downloadCsv(isCreditCs ? 'finance-dashboard-credit-cs.csv' : 'finance-dashboard-pending-billing.csv', rows);
      return;
    }
    const rows = [
      ['LR No','Consignor','Consignee','Bill No','Trip No','Customer','Vendor',
       'From Branch','To Branch','Current Branch','Amount','Status',
       'Pending Days','Overdue Days','Created Date','Submitted Date',
       'POD Status','Vehicle','Route','Payment Type','Billing Status','LR Type','Load Category','App Booking',
       'row_id','BillNo','Create_dt','total_amount','balance_amount',
       'chal_for2bus_cust','Customer','superbillParty_rowid','superbillParty_Text',
       'Chal_createdby_branch_BRANCH_NAME','ChalType','Receipt Mode','Received Amount',
       'Code','Referenceid','Reference Amount','PaydAmount','Balance','referencedate',
       'VoucherId','VoucherNo','amt_type2app_elm','AmountType','party2Buscust',
       'parent_ref2Reference','DocType','PartyType','CaseId','CaseCreateDate',
       'credit_period','Challan_Count','reserv2','bc_recoverybranch2branch',
       'district_name','dueday','BillSubmissionDate','BillSubmissionNo'],
      ...this.drawerRows.map((row) => [
        row.lrNo, row.consignor, row.consignee, row.billNo, row.tripNo, row.customer, row.vendor,
        row.fromBranch || row.branch, row.toBranch, row.currentBranch, String(row.amount),
        row.status, String(row.pendingDays), String(row.overdueDays),
        this.formatCsvDate(row.createdDate ?? ''), this.formatCsvDate(row.submittedDate ?? ''),
        row.podStatus, row.vehicle, row.route, row.paymentType, row.billingStatus, row.lrType ?? '', row.loadCategory ?? '', row.appBooking ?? '',
        String(row.rowId || ''), row.billNo, row.createdDate ?? '', String(row.totalAmount || ''),
        String(row.balanceAmount || row.amount || ''), String(row.challanCustomerRowId || ''),
        row.customer, String(row.superBillingPartyRowId || ''), row.superBillingParty ?? '',
        row.challanCreatedByBranchName ?? row.billingBranch, row.challanType ?? '',
        row.receiptMode ?? '', String(row.receivedAmount ?? ''),
        String(row.code || ''), row.referenceId ?? '', String(row.referenceAmount || ''),
        String(row.paydAmount ?? ''), String(row.balance || ''), row.referenceDate ?? '',
        String(row.voucherId || ''), row.voucherNo ?? '', String(row.amountTypeRowId || ''),
        row.amountType ?? '', String(row.partyRowId || ''), String(row.parentReferenceRowId || ''),
        row.docType ?? '', row.partyType ?? '', row.caseId ?? '', row.caseCreateDate ?? '',
        String(row.creditPeriod ?? ''), String(row.challanCount ?? ''), row.reserv2 ?? '',
        String(row.recoveryBranchRowId ?? ''), row.recoveryBranchName ?? '', String(row.dueDay ?? ''),
        row.billSubmissionDate ?? '', row.billSubmissionNo ?? ''
      ])
    ];
    this.downloadCsv('finance-dashboard-drilldown.csv', rows);
  }

  // -- Private helpers -------------------------------------------------
  private loadDrilldown(cardType: string, title: string, overrides: Record<string, string | number | null> = {}): void {
    this.drawerOpen    = true;
    this.drawerLoading = true;
    this.drawerTitle   = title;
    this.drawerCardType = cardType;
    this.drawerRows    = [];
    this.drawerTotalRecords = 0;
    this.drawerPageIndex = 1;
    this.financeDashboardService.getDrilldown(this.filter, cardType, overrides).subscribe({
      next: (rows) => {
        this.drawerRows = rows;
        this.drawerTotalRecords = rows.length;
        this.drawerLoading = false;
      },
      error: () => {
        this.drawerLoading = false;
        this.error = 'Unable to load finance drill-down records for this selection.';
      }
    });
  }

  onDrawerPageChange(page: any): void {
    this.drawerPageIndex = Number(page.pageIndex || 1);
    this.drawerPageSize = Number(page.pageSize || this.drawerPageSize);
  }

  private currentLegacySessionId(): string {
    return this.activatedRoute.snapshot.queryParams['LegacySessionId'] ?? UtilityService.getLegacySessionIdFromUrl();
  }

  private routeExists(routeName: string, routes = this.router.config): boolean {
    return routes.some((r) => r.path === routeName || this.routeExists(routeName, r.children ?? []));
  }

  private cardTypeForChartPoint(point: FinanceChartPoint): string {
    if (point.chartId === 'revenue-by-payment') {
      return point.label === 'Paid' ? 'revenue-paid' : point.label === 'To-Pay' ? 'revenue-topay' : 'revenue-tbb';
    }
    if (point.chartId === 'outstanding-aging') { return this.agingCardType('receivable', point.label); }
    if (point.chartId === 'payable-aging')     { return this.agingCardType('payable', point.label); }
    if (point.chartId === 'vehicle-expense') { return 'vehicle-expense-performance'; }
    if (point.chartId === 'costing')         { return 'cost-per-kg'; }
    return 'total-outstanding';
  }

  private agingCardType(side: 'receivable' | 'payable', bucket: string): string {
    const suffix = bucket === '1-30' ? '30'
      : bucket === '31-60' ? '60'
      : bucket === '61-90' ? '90'
      : '90-plus';
    return `${side}-${suffix}`;
  }

  private drilldownTypeForTopPanel(listId: string): string {
    switch (listId) {
      case 'overdue-vendors': return 'top-overdue-payments';
      case 'loss-customers': return 'loss-customers';
      case 'loss-branches': return 'loss-branches';
      default: return 'top-overdue-customers';
    }
  }

  private drilldownContextForTopRow(row: FinanceTopListRow): Record<string, string | number | null> {
    switch (row.listId) {
      case 'overdue-vendors':
        return { Vendor: row.name, Search: null };
      case 'overdue-customers':
      case 'loss-customers':
        return { Customer: row.name, Search: null };
      case 'loss-branches':
        return { Search: row.name };
      default:
        return {};
    }
  }

  private downloadCsv(filename: string, rows: string[][]): void {
    if (typeof document === 'undefined') { return; }
    const csv = rows.map((row) => row.map((cell) => `"${this.formatCsvCell(cell).replace(/"/g, '""')}"`).join(',')).join('\n');
    const url  = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8;' }));
    const a    = document.createElement('a');
    a.href = url; a.download = filename; a.click();
    URL.revokeObjectURL(url);
  }

  private formatCsvCell(value: string): string {
    return this.formatCsvDate(value) || String(value || '');
  }

  private formatCsvDate(value: string): string {
    const text = String(value || '').trim();
    const match = /^(\d{4})-(\d{2})-(\d{2})(?:[T\s]00:00:00(?:\.000(?:0000)?)?)?$/.exec(text);
    if (!match) {
      return '';
    }

    return `${match[3]}/${match[2]}/${match[1]}`;
  }
}
