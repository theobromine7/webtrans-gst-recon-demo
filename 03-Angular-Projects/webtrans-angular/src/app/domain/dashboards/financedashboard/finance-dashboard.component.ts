import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { UtilityService } from '../../../framework/core/utility.service';
import { FinanceDashboardService } from './finance-dashboard.service';
import {
  BranchOption,
  FinanceChartPoint,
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
  branchSearch = '';

  readonly chartPanels: ChartPanel[] = [
    { id: 'revenue-by-payment', title: 'Revenue',         subtitle: 'Payment-type split' },
    { id: 'outstanding-aging',  title: 'Outstanding',     subtitle: 'Receivable aging' },
    { id: 'payable-aging',      title: 'Payable',         subtitle: 'Vendor aging' },
    { id: 'costing',            title: 'Costing',         subtitle: 'Revenue against cost' },
    { id: 'vehicle-expense',    title: 'Vehicle Expense', subtitle: 'Actual against standard' }
  ];

  readonly topListPanels: TopListPanel[] = [
    { id: 'overdue-customers',        title: 'Overdue Customers',        subtitle: 'Top 10 by outstanding' },
    { id: 'overdue-vendors',          title: 'Overdue Vendors',          subtitle: 'Top 10 by payable' },
    { id: 'loss-customers',           title: 'Loss-Making Customers',    subtitle: 'Cost above revenue' },
    { id: 'loss-branches',            title: 'Loss-Making Branches',     subtitle: 'Cost above revenue' },
    { id: 'underperforming-vehicles', title: 'Underperforming Vehicles', subtitle: 'Mileage below standard' }
  ];

  filter: FinanceDashboardFilter = {
    loginUserId: 'U1001',
    loginBranchRowId: 268436206,
    branchRowIds: []
  };

  // -- Icon maps (static, zero allocations at runtime) -----------------
  private static readonly FINANCE_ICON_MAP: Record<string, string> = {
    'total-revenue':               'mdi-currency-inr',
    'billed-revenue':              'mdi-receipt-text-outline',
    'unbilled-lr':                 'mdi-file-alert-outline',
    'credit-cs':                   'mdi-file-clock-outline',
    'revenue-paid':                'mdi-cash-check',
    'revenue-topay':               'mdi-cash-clock',
    'revenue-tbb':                 'mdi-bank-check',
    'total-outstanding':           'mdi-chart-timeline-variant',
    'overdue-outstanding':         'mdi-clock-alert-outline',
    'collection-rate':             'mdi-percent-outline',
    'recovery-efficiency':         'mdi-trending-up',
    'total-payable':               'mdi-bank-transfer-out',
    'total-payable-overdue':       'mdi-alert-circle-outline',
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
    'Vehicle Performance': 'mdi-truck-outline',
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

  constructor(
    private readonly financeDashboardService: FinanceDashboardService,
    private readonly activatedRoute: ActivatedRoute,
    private readonly router: Router
  ) {}

  ngOnInit(): void { this.loadDashboard(); }

  // -- Data loading ----------------------------------------------------
  loadDashboard(): void {
    this.loading = true;
    this.error   = '';
    this.financeDashboardService.getDashboard(this.filter).subscribe({
      next: (dashboard) => {
        this.dashboard = dashboard;
        if (this.filter.branchRowIds.length === 0) {
          this.filter.branchRowIds = dashboard.selectedBranches.map((b) => b.rowId);
        }
        this.loading = false;
      },
      error: () => {
        this.loading = false;
        this.error = 'Unable to load finance dashboard. Check API availability, stored procedures, and branch access.';
      }
    });
  }

  // -- Branch controls -------------------------------------------------
  toggleBranch(rowId: number): void {
    if ((this.dashboard?.authorizedBranches.length ?? 0) <= 1 || this.loading) { return; }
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

  // -- Cache invalidation (O(1) guard; full rebuild only on new reference) --
  private _ensureCache(): void {
    if (this.dashboard === this._lastDashboard) { return; }
    this._lastDashboard = this.dashboard;
    const d = this.dashboard;

    this._allCardsCache = d ? [
      ...d.billingSummary, ...d.recoverySummary, ...d.payableSummary,
      ...d.costingSummary, ...d.vehiclePerformanceSummary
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

  chartUnit(panelId: string): string {
    return (panelId === 'revenue-by-payment' || panelId.includes('aging')
         || panelId === 'costing' || panelId === 'vehicle-expense')
      ? 'currency' : 'decimal';
  }

  // -- Drilldown -------------------------------------------------------
  openCard(card: FinanceMetricCard): void {
    this.loadDrilldown(card.drilldownType, `${card.section} / ${card.title}`);
  }
  openTopList(row: FinanceTopListRow): void { this.loadDrilldown(row.drilldownType, row.name); }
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
    if (this.drawerCardType === 'unbilled' || this.drawerCardType === 'credit-cs') {
      const isCreditCs = this.drawerCardType === 'credit-cs';
      const rows = [
        ['LR No', ...(isCreditCs ? ['Challan No'] : []),
         'LR Date', 'Status', 'POD Status', 'Billing Customer',
         'Consignor', 'Consignee', 'From Branch', 'To Branch', 'Current Branch', 'Billing Branch'],
        ...this.drawerRows.map((row) => [
          row.lrNo, ...(isCreditCs ? [row.billNo] : []), row.createdDate ?? '', row.status, row.podStatus,
          row.customer, row.consignor, row.consignee, row.fromBranch || row.branch,
          row.toBranch, row.currentBranch, row.billingBranch
        ])
      ];
      this.downloadCsv(isCreditCs ? 'finance-dashboard-credit-cs.csv' : 'finance-dashboard-unbilled-lr.csv', rows);
      return;
    }
    const rows = [
      ['LR No','Consignor','Consignee','Bill No','Trip No','Customer','Vendor',
       'From Branch','To Branch','Current Branch','Amount','Status',
       'Pending Days','Overdue Days','Created Date','Submitted Date',
       'POD Status','Vehicle','Route','Payment Type','Billing Status'],
      ...this.drawerRows.map((row) => [
        row.lrNo, row.consignor, row.consignee, row.billNo, row.tripNo, row.customer, row.vendor,
        row.fromBranch || row.branch, row.toBranch, row.currentBranch, String(row.amount),
        row.status, String(row.pendingDays), String(row.overdueDays),
        row.createdDate ?? '', row.submittedDate ?? '',
        row.podStatus, row.vehicle, row.route, row.paymentType, row.billingStatus
      ])
    ];
    this.downloadCsv('finance-dashboard-drilldown.csv', rows);
  }

  // -- Private helpers -------------------------------------------------
  private loadDrilldown(cardType: string, title: string): void {
    this.drawerOpen    = true;
    this.drawerLoading = true;
    this.drawerTitle   = title;
    this.drawerCardType = cardType;
    this.drawerRows    = [];
    this.financeDashboardService.getDrilldown(this.filter, cardType).subscribe({
      next: (rows) => { this.drawerRows = rows; this.drawerLoading = false; },
      error: () => {
        this.drawerLoading = false;
        this.error = 'Unable to load finance drill-down records for this selection.';
      }
    });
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
    if (point.chartId === 'payable-aging')   { return 'total-payable'; }
    if (point.chartId === 'vehicle-expense') { return 'vehicle-expense-performance'; }
    if (point.chartId === 'costing')         { return 'cost-per-kg'; }
    return 'total-outstanding';
  }

  private downloadCsv(filename: string, rows: string[][]): void {
    if (typeof document === 'undefined') { return; }
    const csv = rows.map((row) => row.map((cell) => `"${cell.replace(/"/g, '""')}"`).join(',')).join('\n');
    const url  = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8;' }));
    const a    = document.createElement('a');
    a.href = url; a.download = filename; a.click();
    URL.revokeObjectURL(url);
  }
}
