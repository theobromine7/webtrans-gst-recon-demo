import { Component, ChangeDetectionStrategy, OnInit } from '@angular/core';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { ActivatedRoute, Router } from '@angular/router';
import { UtilityService } from '../../../framework/core/utility.service';
import {
  BranchDashboardFilter,
  BranchDashboardResponse,
  BranchDrilldownRequest,
  BranchOption,
  DashboardKpi,
  GodownStockRow,
  LrDetailRow,
  OperationTile,
  ParkedManifestRow,
  TrendMetric,
  TrendMetricKey
} from './operation-dashboard.models';
import { OperationDashboardService } from './operation-dashboard.service';

interface GodownPaymentSummary {
  paymentType: string;
  lrCount: number;
  weight: number;
  quantity: number;
  amount: number;
}

interface GodownStatusSummary {
  status: string;
  lrCount: number;
  weight: number;
  quantity: number;
  amount: number;
  payments: GodownPaymentSummary[];
}

interface GodownBranchSummary {
  rowId: number;
  branchCode: string;
  branchName: string;
  statuses: GodownStatusSummary[];
}

@Component({
  selector: 'app-operation-dashboard',
  templateUrl: './operation-dashboard.component.html',
  styleUrls: ['./operation-dashboard.component.css'],
  changeDetection: ChangeDetectionStrategy.Default
})
export class OperationDashboardComponent implements OnInit {
  dashboard: BranchDashboardResponse | null = null;
  loading = true;
  error = '';
  selectedTrendMetric: TrendMetricKey = 'lrCount';
  drawerOpen = false;
  drawerLoading = false;
  drawerTitle = '';
  drawerRows: LrDetailRow[] = [];
  drawerTotalRecords = 0;
  drawerPageIndex = 1;
  drawerPageSize = 100;
  drawerGroupByCustomer = false;
  drawerDrilldownType = '';
  private drawerRequest: BranchDrilldownRequest | null = null;
  branchDropdownOpen = false;
  branchSearch = '';
  controllingDropdownOpen = false;
  controllingSearch = '';
  entryDialogOpen = false;
  entryDialogTitle = '';
  entryDialogUrl: SafeResourceUrl | null = null;

  filter: BranchDashboardFilter = {
    loginUserId: 'U1001',
    loginBranchRowId: 268436206,
    controllingBranchRowId: null,
    branchRowIds: [],
    fromDate: this.toInputDate(new Date()),
    toDate: this.toInputDate(new Date()),
    customer: '',
    billingParty: '',
    status: '',
    agingBucket: '',
    search: ''
  };

  // -- Static constants (built once, never re-allocated) ---------------------

  private static readonly KPI_ICON_MAP: Record<string, string> = {
    'expected-arrivals':  'mdi-truck-delivery-outline',
    'pending-hub': 'mdi-transit-connection-variant',
    'pending-last-mile': 'mdi-map-marker-radius-outline',
    'pending-pod':        'mdi-file-document-check-outline',
    'credit-cs':          'mdi-file-clock-outline',
    'out-for-delivery':   'mdi-truck-fast-outline',
    'returned-lr':        'mdi-arrow-u-left-top',
    'outbound-pending-collection': 'mdi-package-variant-plus',
    'outbound-crossing': 'mdi-swap-horizontal',
    'outbound-pending-hub': 'mdi-transit-connection-variant',
    'outbound-in-transit': 'mdi-truck-outline',
    'outbound-out-for-delivery': 'mdi-truck-fast-outline',
    'outbound-pending-last-mile': 'mdi-map-marker-radius-outline',
    'outbound-pending-pod': 'mdi-file-document-check-outline',
    // Service KPIs (non-hero)
    'delivery-rate':         'mdi-truck-check-outline',
    'on-time-delivery':      'mdi-timer-check-outline',
    'lr-booked':             'mdi-truck-fast-outline',
    'lr-delivered':          'mdi-check-decagram-outline',
    'drs-settlement-rate':   'mdi-file-check-outline',
    'pod-completion-rate':   'mdi-file-document-check-outline',
    'hub-connection-rate':   'mdi-transit-connection-variant',
    'billing-readiness-rate':'mdi-receipt-text-check-outline',
  };

  private static readonly TODAY_ID_SET = new Set(['lr-booked', 'lr-delivered']);

  private static readonly HERO_IDS: readonly string[] = [
    'expected-arrivals', 'pending-hub', 'pending-last-mile',
    'pending-pod', 'out-for-delivery', 'returned-lr',
    'outbound-pending-collection', 'outbound-crossing', 'outbound-in-transit',
    'outbound-pending-hub', 'outbound-out-for-delivery', 'outbound-pending-last-mile', 'outbound-pending-pod',
  ];

  private static readonly HERO_ID_SET = new Set(OperationDashboardComponent.HERO_IDS);
  private static readonly INBOUND_PIPELINE_IDS: readonly string[] = [
    'expected-arrivals', 'pending-hub', 'pending-last-mile',
    'returned-lr', 'out-for-delivery', 'pending-pod'
  ];
  private static readonly OUTBOUND_PIPELINE_IDS: readonly string[] = [
    'outbound-pending-collection', 'outbound-crossing', 'outbound-pending-hub', 'outbound-in-transit',
    'outbound-pending-last-mile', 'outbound-out-for-delivery', 'outbound-pending-pod'
  ];

  // -- Reusable number formatters (created once per component instance) ------

  private readonly _numFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 0 });
  private readonly _currFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 0 });

  // -- Memoisation state -----------------------------------------------------

  private _lastDashboard: BranchDashboardResponse | null | undefined;

  // Cached derived values -- rebuilt only when dashboard reference changes
  private _kpiMap = new Map<string, DashboardKpi>();
  private _heroKpisCache: DashboardKpi[] = [];
  private _inboundPipelineCache: DashboardKpi[] = [];
  private _outboundPipelineCache: DashboardKpi[] = [];
  private _todayKpisCache: DashboardKpi[] = [];
  private _attentionCache: DashboardKpi[] = [];
  private _lanesCache: { title: string; subtitle: string; tiles: OperationTile[] }[] = [];
  private _serviceKpisCache: DashboardKpi[] = [];
  private _parkedCache: ParkedManifestRow[] = [];
  private _busiestTrendCache: TrendMetric | null = null;

  constructor(
    private readonly dashboardService: OperationDashboardService,
    private readonly activatedRoute: ActivatedRoute,
    private readonly router: Router,
    private readonly sanitizer: DomSanitizer
  ) {}

  ngOnInit(): void {
    this.loadDashboard();
  }

  loadDashboard(): void {
    this.loading = true;
    this.error = '';
    this.dashboardService.getDashboard(this.filter).subscribe({
      next: (dashboard) => {
        this.dashboard = dashboard;
        if (!this.filter.controllingBranchRowId) {
          const homeBranch = dashboard.authorizedBranches.find((branch) => branch.isHomeBranch && !branch.isControllingBranch);
          this.filter.controllingBranchRowId = homeBranch?.controllingBranchRowId || dashboard.authorizedBranches.find((branch) => branch.isControllingBranch)?.rowId || null;
        }
        if (this.filter.branchRowIds.length === 0) {
          this.filter.branchRowIds = dashboard.selectedBranches.filter((branch) => !branch.isControllingBranch).map((branch) => branch.rowId);
        }
        this.loading = false;
      },
      error: () => {
        this.loading = false;
        this.error = 'Unable to load operation dashboard. Check the API process and branch access.';
      }
    });
  }

  toggleBranch(rowId: number): void {
    const branches = this.dashboard?.authorizedBranches ?? [];
    if (branches.length <= 1 || this.loading) {
      return;
    }

    const selected = new Set(this.filter.branchRowIds);
    if (selected.has(rowId)) {
      if (selected.size === 1) {
        return;
      }
      selected.delete(rowId);
    } else {
      selected.add(rowId);
    }

    this.filter.branchRowIds = [...selected];
    this.branchDropdownOpen = true;
    this.loadDashboard();
  }

  toggleBranchDropdown(): void {
    this.branchDropdownOpen = !this.branchDropdownOpen;
    this.controllingDropdownOpen = false;
    if (!this.branchDropdownOpen) {
      this.branchSearch = '';
    }
  }

  filteredBranches(): BranchOption[] {
    const branches = this.selectableBranches();
    const search = this.branchSearch.trim().toLowerCase();
    return search ? branches.filter((branch) => `${branch.name} ${branch.code}`.toLowerCase().includes(search)) : branches;
  }

  toggleControllingDropdown(): void {
    this.controllingDropdownOpen = !this.controllingDropdownOpen;
    this.branchDropdownOpen = false;
    if (!this.controllingDropdownOpen) {
      this.controllingSearch = '';
    }
  }

  filteredControllingBranches(): BranchOption[] {
    const branches = this.controllingBranches();
    const search = this.controllingSearch.trim().toLowerCase();
    return search ? branches.filter((branch) => `${branch.name} ${branch.code}`.toLowerCase().includes(search)) : branches;
  }

  controllingBranchLabel(): string {
    const branches = this.dashboard?.authorizedBranches ?? [];
    const selected = branches.find((branch) => branch.isControllingBranch && branch.rowId === this.filter.controllingBranchRowId);
    return selected?.name || 'All controlling';
  }

  selectControllingBranch(rowId: number): void {
    if (this.loading || this.filter.controllingBranchRowId === rowId) {
      this.controllingDropdownOpen = false;
      return;
    }

    this.filter.controllingBranchRowId = rowId;
    this.filter.branchRowIds = [];
    this.controllingDropdownOpen = false;
    this.controllingSearch = '';
    this.loadDashboard();
  }

  controllingBranches(): BranchOption[] {
    return (this.dashboard?.authorizedBranches ?? []).filter((branch) => branch.isControllingBranch);
  }

  selectedControllingCount(): number {
    return this.filter.controllingBranchRowId ? 1 : this.controllingBranches().length;
  }

  allControllingBranchesSelected(): boolean {
    return !this.filter.controllingBranchRowId && this.controllingBranches().length > 0;
  }

  selectAllControllingBranches(): void {
    if (this.loading) { return; }
    this.filter.controllingBranchRowId = null;
    this.filter.branchRowIds = [];
    this.controllingDropdownOpen = true;
    this.loadDashboard();
  }

  clearControllingBranchSelection(): void {
    if (this.loading) { return; }
    const homeBranch = (this.dashboard?.authorizedBranches ?? []).find((branch) => branch.isHomeBranch && !branch.isControllingBranch);
    const first = homeBranch?.controllingBranchRowId
      ? this.controllingBranches().find((branch) => branch.rowId === homeBranch.controllingBranchRowId)
      : this.controllingBranches()[0];
    if (!first) { return; }
    this.filter.controllingBranchRowId = first.rowId;
    this.filter.branchRowIds = [];
    this.controllingDropdownOpen = true;
    this.loadDashboard();
  }

  trackBranch(_: number, branch: BranchOption): number {
    return branch.rowId;
  }

  branchSelected(rowId: number): boolean {
    return this.filter.branchRowIds.includes(rowId);
  }

  branchSelectionDisabled(branch: BranchOption): boolean {
    return this.loading
      || branch.isControllingBranch
      || !branch.isSelectable
      || this.filteredBranches().length <= 1;
  }

  selectableBranches(): BranchOption[] {
    return (this.dashboard?.authorizedBranches ?? [])
      .filter((branch) => !branch.isControllingBranch && branch.isSelectable)
      .filter((branch) => !this.filter.controllingBranchRowId || branch.controllingBranchRowId === this.filter.controllingBranchRowId);
  }

  allBranchesSelected(): boolean {
    const selectable = this.selectableBranches();
    return selectable.length > 0 && selectable.every((branch) => this.filter.branchRowIds.includes(branch.rowId));
  }

  selectAllBranches(): void {
    if (this.loading) { return; }
    const all = this.selectableBranches().map((branch) => branch.rowId);
    if (all.length === 0) { return; }
    this.filter.branchRowIds = all;
    this.branchDropdownOpen = true;
    this.loadDashboard();
  }

  clearBranchSelection(): void {
    if (this.loading) { return; }
    const first = this.selectableBranches()[0];
    if (!first) { return; }
    this.filter.branchRowIds = [first.rowId];
    this.branchDropdownOpen = true;
    this.loadDashboard();
  }

  openKpi(kpi: DashboardKpi): void {
    this.loadDrilldown(kpi.drilldownType, kpi.title);
  }

  openTrendDate(trend: TrendMetric): void {
    this.loadDrilldown('trend-date', `LR details for ${trend.dateLabel}`);
  }

  openManifest(manifest: ParkedManifestRow): void {
    this.loadDrilldown('parked-manifests', `LAR Arrival Entry / ${manifest.manifestId}`);
  }

  openGodownDrilldown(
    stockStatus?: string,
    paymentType?: string,
    branch?: { rowId: number; name?: string; branchName?: string }
  ): void {
    const titleParts = [
      branch?.name ?? branch?.branchName ?? this.selectedBranchLabel(),
      stockStatus ?? 'Total stock',
      paymentType
    ].filter(Boolean);

    this.loadDrilldown({
      drilldownType: 'godown-stock',
      stockStatus,
      paymentType,
      branchRowId: branch?.rowId
    }, titleParts.join(' / '));
  }

  lrEntryUrl = (row: LrDetailRow): string => {
    const routeUrl = this.router.serializeUrl(this.router.createUrlTree(['/App', 'JwfLrEntry_C'], {
      queryParams: {
        LegacySessionId: this.activatedRoute.snapshot.queryParams['LegacySessionId'] ?? UtilityService.getLegacySessionIdFromUrl(),
        EntityRowId: String(row.rowId)
      },
      queryParamsHandling: null
    }));

    return typeof window === 'undefined'
      ? routeUrl
      : new URL(routeUrl, window.location.origin).toString();
  };

  openArrivalDocument(event: Event, routeName: 'GdmEntry' | 'LhsEntry', rowId: number, docNo: string): void {
    event.preventDefault();
    event.stopPropagation();
    if (!rowId) {
      return;
    }

    const routeUrl = this.router.serializeUrl(this.router.createUrlTree(['/App', routeName], {
      queryParams: {
        LegacySessionId: this.activatedRoute.snapshot.queryParams['LegacySessionId'] ?? UtilityService.getLegacySessionIdFromUrl(),
        EntityRowId: String(rowId)
      },
      queryParamsHandling: null
    }));

    const fullUrl = typeof window === 'undefined'
      ? routeUrl
      : new URL(routeUrl, window.location.origin).toString();

    this.entryDialogTitle = `${routeName === 'GdmEntry' ? 'GDM' : 'LHS'} / ${docNo || rowId}`;
    this.entryDialogUrl = this.sanitizer.bypassSecurityTrustResourceUrl(fullUrl);
    this.entryDialogOpen = true;
  }

  closeEntryDialog(): void {
    this.entryDialogOpen = false;
    this.entryDialogTitle = '';
    this.entryDialogUrl = null;
  }

  godownBranchSummaries(): GodownBranchSummary[] {
    const selectedBranches = this.dashboard?.selectedBranches ?? [];
    return selectedBranches.map((branch) => ({
      rowId: branch.rowId,
      branchCode: branch.code,
      branchName: branch.name,
      statuses: this.godownStatusSummaries(
        (this.dashboard?.godownStock ?? []).filter((row) => row.branchRowId === branch.rowId)
      )
    }));
  }

  singleBranchGodownStatuses(): GodownStatusSummary[] {
    return this.godownStatusSummaries(this.dashboard?.godownStock ?? []);
  }

  godownTotals(rows: GodownStatusSummary[]): GodownPaymentSummary {
    return rows.reduce((total, row) => ({
      paymentType: 'Total',
      lrCount: total.lrCount + row.lrCount,
      weight: total.weight + row.weight,
      quantity: total.quantity + row.quantity,
      amount: total.amount + row.amount
    }), { paymentType: 'Total', lrCount: 0, weight: 0, quantity: 0, amount: 0 });
  }

  godownPaymentTotals(rows: GodownStatusSummary[]): GodownPaymentSummary[] {
    const paymentTypes = ['Paid', 'Topay', 'TBB'];
    return paymentTypes.map((paymentType) => {
      const payments = rows.flatMap((row) => row.payments)
        .filter((payment) => payment.paymentType === paymentType);
      return {
        paymentType,
        lrCount: payments.reduce((sum, payment) => sum + payment.lrCount, 0),
        weight: payments.reduce((sum, payment) => sum + payment.weight, 0),
        quantity: payments.reduce((sum, payment) => sum + payment.quantity, 0),
        amount: payments.reduce((sum, payment) => sum + payment.amount, 0)
      };
    });
  }

  private godownStatusSummaries(rows: GodownStockRow[]): GodownStatusSummary[] {
    const statusOrder = ['Booking', 'Crossing', 'Unloaded', 'Returned'];
    const paymentOrder = ['Paid', 'Topay', 'TBB'];

    return statusOrder.map((status) => {
      const statusRows = rows.filter((row) => row.status === status);
      const payments = paymentOrder.map((paymentType) => {
        const paymentRows = statusRows.filter((row) => row.paymentType === paymentType);
        return {
          paymentType,
          lrCount: paymentRows.reduce((sum, row) => sum + row.lrCount, 0),
          weight: paymentRows.reduce((sum, row) => sum + row.weight, 0),
          quantity: paymentRows.reduce((sum, row) => sum + row.quantity, 0),
          amount: paymentRows.reduce((sum, row) => sum + row.amount, 0)
        };
      });

      return {
        status,
        lrCount: payments.reduce((sum, row) => sum + row.lrCount, 0),
        weight: payments.reduce((sum, row) => sum + row.weight, 0),
        quantity: payments.reduce((sum, row) => sum + row.quantity, 0),
        amount: payments.reduce((sum, row) => sum + row.amount, 0),
        payments
      };
    });
  }

  selectedBranchLabel(): string {
    const branches = this.dashboard?.selectedBranches ?? [];
    if (branches.length === 0) {
      return 'Login branch';
    }
    return branches.length === 1 ? branches[0].name : `${branches.length} selected branches`;
  }

  formatDate(value: string): string {
    return new Date(value).toLocaleDateString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric'
    });
  }

  formatDateTime(value: string): string {
    const date = new Date(value);
    if (Number.isNaN(date.getTime()) || date.getFullYear() <= 1) {
      return '-';
    }

    return date.toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      hour: '2-digit',
      minute: '2-digit'
    });
  }

  formatArrivalAge(value: string): string {
    const date = new Date(value);
    if (Number.isNaN(date.getTime()) || date.getFullYear() <= 1) {
      return '-';
    }

    const ageHours = Math.max(0, Math.floor((Date.now() - date.getTime()) / 36e5));
    return `${ageHours}h`;
  }

  totalAging(metric: keyof BranchDashboardResponse['aging'][number]): number {
    return (this.dashboard?.aging ?? [])
      .reduce((total, bucket) => total + Number(bucket[metric]), 0);
  }

  maxAgingValue(): number {
    const values = (this.dashboard?.aging ?? []).flatMap((bucket) => [
      bucket.arrivalPending,
      bucket.deliveryPending,
      bucket.podPending,
      bucket.billingPending,
      bucket.hubConnectionPending
    ]);
    return Math.max(...values, 1);
  }

  agingHeat(value: number): number {
    return Math.max(18, Math.min(100, (value / this.maxAgingValue()) * 100));
  }

  exportDashboard(): void {
    if (!this.dashboard) {
      return;
    }

    const rows = [
      ['Metric', 'Count', 'Weight', 'Packages'],
      ...this.dashboard.kpis.map((kpi) => [
        kpi.title,
        String(kpi.count),
        String(kpi.weight),
        String(kpi.packages)
      ])
    ];
    this.downloadCsv('operation-dashboard.csv', rows);
  }

  exportDrawer(): void {
    if (!this.drawerRequest) {
      this.downloadCsv('operation-dashboard-drilldown.csv', this.buildDrawerCsvRows(this.drawerRows));
      return;
    }

    this.dashboardService.getDrilldown(this.filter, {
      ...this.drawerRequest,
      pageNumber: 1,
      pageSize: this.drawerTotalRecords || this.drawerPageSize,
      exportAll: true
    }).subscribe({
      next: (rows) => this.downloadCsv('operation-dashboard-drilldown.csv', this.buildDrawerCsvRows(rows)),
      error: () => {
        this.error = 'Unable to export all drill-down records for this selection.';
      }
    });
  }

  private buildDrawerCsvRows(sourceRows: LrDetailRow[]): string[][] {
    const rows = [
      ['LR No', 'LR Date', 'Payment Type', 'Collection Type', 'Delivery Type', 'Bill No', 'Bill Date', 'Status', 'Delivery Date', 'POD Status', 'Billing Customer', 'Consignor', 'Consignee', 'From Branch', 'To Branch', 'Current Branch', 'GDM No', 'GDM Date', 'GDM To Branch', 'DRS No', 'DRS Date Time', 'Status', 'POD', 'Billing', 'Weight', 'Packages', 'Aging', 'SLA'],
      ...sourceRows.map((row) => [
        row.lrNo,
        this.formatCsvDate(row.lrDate),
        row.paymentType,
        row.collectionType,
        row.deliveryType,
        row.billNo,
        this.formatCsvDate(row.billDate),
        row.currentStatus,
        this.formatCsvDate(row.deliveryDate),
        row.podStatus,
        row.customer,
        row.consignor,
        row.consignee,
        row.origin,
        row.destination,
        row.currentBranch,
        row.manifestNo,
        this.formatCsvDate(row.gdmDate),
        row.gdmToBranch,
        row.drsNo,
        this.formatCsvDate(row.drsDate),
        row.currentStatus,
        row.podStatus,
        row.billingStatus,
        String(row.weight),
        String(row.packages),
        row.aging,
        row.slaStatus
      ])
    ];
    return rows;
  }

  loadDrilldown(drilldown: string | BranchDrilldownRequest, title: string, pageIndex = 1, pageSize = this.drawerPageSize): void {
    const request = typeof drilldown === 'string' ? { drilldownType: drilldown } : drilldown;
    const normalizedPageIndex = Math.max(1, Number(pageIndex) || 1);
    const normalizedPageSize = this.normalizeDrawerPageSize(pageSize);
    this.drawerOpen = true;
    this.drawerLoading = true;
    this.drawerTitle = title;
    this.drawerRequest = request;
    this.drawerDrilldownType = request.drilldownType;
    this.drawerPageIndex = normalizedPageIndex;
    this.drawerPageSize = normalizedPageSize;
    this.drawerGroupByCustomer = false;
    this.drawerRows = [];
    this.dashboardService.getDrilldown(this.filter, {
      ...request,
      pageNumber: normalizedPageIndex,
      pageSize: normalizedPageSize
    }).subscribe({
      next: (rows) => {
        this.drawerRows = rows;
        this.drawerTotalRecords = rows[0]?.totalRecords ?? rows.length;
        this.drawerLoading = false;
      },
      error: () => {
        this.drawerLoading = false;
        this.error = 'Unable to load drill-down records for this selection.';
      }
    });
  }

  onDrawerPageChange(page: any): void {
    if (!this.drawerRequest) {
      return;
    }

    this.loadDrilldown(this.drawerRequest, this.drawerTitle, Number(page.pageIndex || 1), this.normalizeDrawerPageSize(page.pageSize || this.drawerPageSize));
  }

  onDrawerGroupByCustomerChange(grouped: boolean): void {
    this.drawerGroupByCustomer = grouped;
    if (!this.drawerRequest) {
      return;
    }

    if (!grouped) {
      this.loadDrilldown(this.drawerRequest, this.drawerTitle, 1, this.drawerPageSize);
      return;
    }

    this.drawerLoading = true;
    this.dashboardService.getDrilldown(this.filter, {
      ...this.drawerRequest,
      pageNumber: 1,
      pageSize: this.drawerTotalRecords || 5000,
      exportAll: true
    }).subscribe({
      next: (rows) => {
        this.drawerRows = rows;
        this.drawerTotalRecords = rows.length;
        this.drawerPageIndex = 1;
        this.drawerLoading = false;
      },
      error: () => {
        this.drawerLoading = false;
        this.error = 'Unable to summarize drill-down records by customer.';
      }
    });
  }

  private normalizeDrawerPageSize(pageSize: number | string | null | undefined): number {
    const size = Number(pageSize);
    return [50, 100, 250, 500].includes(size) ? size : 100;
  }

  private downloadCsv(filename: string, rows: string[][]): void {
    if (typeof document === 'undefined') {
      return;
    }

    const csv = rows
      .map((row) => row.map((cell) => `"${this.formatCsvCell(cell).replace(/"/g, '""')}"`).join(','))
      .join('\n');
    const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8;' }));
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.download = filename;
    anchor.click();
    URL.revokeObjectURL(url);
  }

  private formatCsvCell(value: string): string {
    return this.formatCsvDate(value) || String(value || '');
  }

  private formatCsvDate(value: string): string {
    const text = String(value || '').trim();
    const match = /^(\d{4})-(\d{2})-(\d{2})(?:[T\s](\d{2}):(\d{2})(?::\d{2}(?:\.\d+)?)?)?$/.exec(text);
    if (!match) {
      return '';
    }

    const dateText = `${match[3]}/${match[2]}/${match[1]}`;
    if (!match[4] || (match[4] === '00' && match[5] === '00')) {
      return dateText;
    }

    return `${dateText} ${match[4]}:${match[5]}`;
  }

  private toInputDate(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  // -- Cache rebuild ---------------------------------------------------------

  /**
   * Called at the top of every public accessor.
   * The reference check is O(1) on every CD cycle.
   * The full rebuild only runs when dashboard is replaced (after each API call).
   */
  private _ensureCache(): void {
    if (this.dashboard === this._lastDashboard) { return; }
    this._lastDashboard = this.dashboard;

    const kpis = this.dashboard?.kpis ?? [];

    // O(n) one-time map build -- replaces repeated O(n) linear scans
    this._kpiMap = new Map(kpis.map((k) => [k.id, k]));

    this._heroKpisCache = OperationDashboardComponent.HERO_IDS
      .map((id) => this._kpiMap.get(id))
      .filter((k): k is DashboardKpi => !!k);

    this._inboundPipelineCache = OperationDashboardComponent.INBOUND_PIPELINE_IDS
      .map((id) => this._kpiMap.get(id))
      .filter((k): k is DashboardKpi => !!k);

    this._outboundPipelineCache = OperationDashboardComponent.OUTBOUND_PIPELINE_IDS
      .map((id) => this._kpiMap.get(id))
      .filter((k): k is DashboardKpi => !!k);

    this._todayKpisCache = ['lr-booked', 'lr-delivered']
      .map((id) => this._kpiMap.get(id))
      .filter((k): k is DashboardKpi => !!k);

    const heroSet    = OperationDashboardComponent.HERO_ID_SET;
    const todaySet   = OperationDashboardComponent.TODAY_ID_SET;
    const attentionOrder = new Map<string, number>([
      ['pending-billing', 0],
      ['credit-cs', 1],
    ]);

    this._attentionCache = kpis
      .filter((k) => ['watch', 'critical'].includes(k.tone) && !heroSet.has(k.id))
      .sort((a, b) => {
        const orderA = attentionOrder.get(a.id) ?? 99;
        const orderB = attentionOrder.get(b.id) ?? 99;
        if (orderA !== orderB) { return orderA - orderB; }
        return b.count - a.count;
      })
      .slice(0, 6);

    // Non-hero, non-today KPIs -- service performance metrics (delivery rate, on-time, etc.)
    this._serviceKpisCache = kpis
      .filter((k) => !heroSet.has(k.id) && !todaySet.has(k.id))
      .sort((a, b) => a.title.localeCompare(b.title));

    const d = this.dashboard;
    this._lanesCache = [
      { title: 'Hub movement', subtitle: 'Connection and crossing readiness', tiles: d?.hubOperations ?? [] },
      { title: 'Last mile', subtitle: 'Delivery execution and handover', tiles: d?.lastMileOperations ?? [] },
      { title: 'POD control', subtitle: 'Proof and exception closure', tiles: d?.podOperations ?? [] },
      { title: 'Billing readiness', subtitle: 'Operational blockers before billing', tiles: d?.billingReadiness ?? [] },
    ].filter((lane) => lane.tiles.length > 0);

    this._parkedCache = (this.dashboard?.parkedManifests ?? [])
      .filter((m) => m.priority !== 'Green')
      .slice(0, 5);

    const trends = this.dashboard?.trends ?? [];
    this._busiestTrendCache = trends.length === 0
      ? null
      : trends.reduce((max, t) => t.lrCount > max.lrCount ? t : max, trends[0]);
  }

  // -- Public accessors (template-facing) ------------------------------------

  heroKpis(): DashboardKpi[] {
    this._ensureCache();
    return this._heroKpisCache;
  }

  inboundPipelineKpis(): DashboardKpi[] {
    this._ensureCache();
    return this._inboundPipelineCache;
  }

  outboundPipelineKpis(): DashboardKpi[] {
    this._ensureCache();
    return this._outboundPipelineCache;
  }

  todayKpis(): DashboardKpi[] {
    this._ensureCache();
    return this._todayKpisCache;
  }

  /** O(1) map lookup instead of O(n) array scan */
  kpiById(id: string): DashboardKpi | null {
    this._ensureCache();
    return this._kpiMap.get(id) ?? null;
  }

  attentionKpis(): DashboardKpi[] {
    this._ensureCache();
    return this._attentionCache;
  }

  busiestTrend(): TrendMetric | null {
    this._ensureCache();
    return this._busiestTrendCache;
  }

  serviceKpis(): DashboardKpi[] {
    this._ensureCache();
    return this._serviceKpisCache;
  }

  parkedCritical(): ParkedManifestRow[] {
    this._ensureCache();
    return this._parkedCache;
  }

  operationLanes(): { title: string; subtitle: string; tiles: OperationTile[] }[] {
    this._ensureCache();
    return this._lanesCache;
  }

  totalLaneCount(tiles: OperationTile[]): number {
    return tiles.reduce((sum, tile) => sum + Number(tile.count || 0), 0);
  }

  totalKpiCount(kpis: DashboardKpi[]): number {
    return kpis.reduce((sum, kpi) => sum + Number(kpi.count || 0), 0);
  }

  totalKpiWeight(kpis: DashboardKpi[]): number {
    return kpis.reduce((sum, kpi) => sum + Number(kpi.weight || 0), 0);
  }

  totalKpiPackages(kpis: DashboardKpi[]): number {
    return kpis.reduce((sum, kpi) => sum + Number(kpi.packages || 0), 0);
  }

  kpiSubtitle(kpi: DashboardKpi): string {
    return String(kpi.subtitle || '').split('|')[0] || '';
  }

  kpiBreakdown(kpi: DashboardKpi): { label: string; value: string }[] {
    return String(kpi.subtitle || '')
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

  openKpiBreakdown(event: Event, kpi: DashboardKpi, item: { label: string; value: string }): void {
    event.preventDefault();
    event.stopPropagation();

    const label = item.label.toLowerCase();
    const deliveryTypeGroup = label.includes('godown') ? 'Godown' : (label.includes('drs') || label.includes('door')) ? 'DRS' : '';
    const stockStatus = label.includes('booking') ? 'Booking' : label.includes('crossing') ? 'Crossing' : '';
    if (!deliveryTypeGroup && !stockStatus) {
      this.openKpi(kpi);
      return;
    }

    this.loadDrilldown({
      drilldownType: kpi.drilldownType,
      deliveryTypeGroup,
      stockStatus
    }, `${kpi.title} / ${item.label}`);
  }

  setTrendMetric(metric: TrendMetricKey): void {
    this.selectedTrendMetric = metric;
  }

  openTrendPoint(trend: TrendMetric): void {
    this.openTrendDate(trend);
  }

  openGodownAging(bucket: string, status: string, count: number): void {
    if (!count) { return; }
    this.loadDrilldown(
      { drilldownType: 'godown-stock', stockStatus: status, agingBucket: bucket },
      `Godown stock aging / ${bucket} / ${status}`
    );
  }

  // -- Formatters (reuse pre-allocated Intl instances) -----------------------

  formatCompact(value: number): string {
    return this._numFmt.format(Number(value || 0));
  }

  formatCurrency(value: number): string {
    return `INR ${this._currFmt.format(Number(value || 0))}`;
  }

  // -- Icon helper (O(1) static map lookup) ----------------------------------

  kpiIconClass(kpi: DashboardKpi): string {
    return OperationDashboardComponent.KPI_ICON_MAP[kpi.id] ?? 'mdi-cube-outline';
  }
}
