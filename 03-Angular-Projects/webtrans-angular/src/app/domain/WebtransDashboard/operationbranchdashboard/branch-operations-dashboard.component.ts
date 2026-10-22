import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { UtilityService } from '../../../framework/core/utility.service';
import {
  BranchOption,
  BranchDashboardFilter,
  BranchDashboardResponse,
  BranchDrilldownRequest,
  DashboardKpi,
  GodownStockRow,
  LrDetailRow,
  ParkedManifestRow,
  TrendMetric,
  TrendMetricKey
} from './branch-operations.models';
import { DashboardService } from './dashboard.service';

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
  selector: 'app-branch-operations-dashboard',
  templateUrl: './branch-operations-dashboard.component.html',
  styleUrls: ['./branch-operations-dashboard.component.css']
})
export class BranchOperationsDashboardComponent implements OnInit {
  dashboard: BranchDashboardResponse | null = null;
  loading = true;
  error = '';
  selectedTrendMetric: TrendMetricKey = 'lrCount';
  drawerOpen = false;
  drawerLoading = false;
  drawerTitle = '';
  drawerRows: LrDetailRow[] = [];
  branchDropdownOpen = false;
  branchSearch = '';

  filter: BranchDashboardFilter = {
    loginUserId: 'U1001',
    loginBranchRowId: 268436206,
    branchRowIds: [],
    fromDate: this.toInputDate(new Date()),
    toDate: this.toInputDate(new Date()),
    customer: '',
    billingParty: '',
    status: '',
    agingBucket: '',
    search: ''
  };

  // -- Godown summary memoisation ---------------------------------------------
  // godownBranchSummaries()/singleBranchGodownStatuses() used to be recomputed
  // (nested filter/reduce over dashboard.godownStock) on every change-detection
  // cycle because they're called directly from the template. When godownStock
  // is large this repeated work is enough to make the tab feel unresponsive.
  // Cache them by dashboard reference, same pattern as OperationDashboardComponent.
  private _lastGodownDashboard: BranchDashboardResponse | null | undefined;
  private _singleBranchGodownStatusesCache: GodownStatusSummary[] = [];
  private _godownBranchSummariesCache: GodownBranchSummary[] = [];
  private _godownTotalsCache = new WeakMap<GodownStatusSummary[], GodownPaymentSummary>();
  private _godownPaymentTotalsCache = new WeakMap<GodownStatusSummary[], GodownPaymentSummary[]>();

  constructor(
    private readonly dashboardService: DashboardService,
    private readonly activatedRoute?: ActivatedRoute,
    private readonly router?: Router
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
        if (this.filter.branchRowIds.length === 0) {
          this.filter.branchRowIds = dashboard.selectedBranches.map((branch) => branch.rowId);
        }
        this.loading = false;
      },
      error: (err) => {
        this.loading = false;
        this.error = err?.message
          || 'Unable to load branch operations dashboard. Check the API process and branch access.';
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
    if (!this.branchDropdownOpen) {
      this.branchSearch = '';
    }
  }

  filteredBranches(): BranchOption[] {
    const branches = this.dashboard?.authorizedBranches ?? [];
    const search = this.branchSearch.trim().toLowerCase();
    if (!search) {
      return branches;
    }

    return branches.filter((branch) => branch.name.toLowerCase().includes(search));
  }

  trackBranch(_: number, branch: BranchOption): number {
    return branch.rowId;
  }

  branchSelected(rowId: number): boolean {
    return this.filter.branchRowIds.includes(rowId);
  }

  branchSelectionDisabled(branch: BranchOption): boolean {
    return this.loading
      || !branch.isSelectable
      || (this.dashboard?.authorizedBranches.length ?? 0) <= 1;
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
    if (!this.router) {
      return '';
    }

    const routeUrl = this.router.serializeUrl(this.router.createUrlTree(['LrEntry'], {
      queryParams: {
        LegacySessionId: this.activatedRoute?.snapshot.queryParams['LegacySessionId'] ?? UtilityService.getLegacySessionIdFromUrl(),
        EntityRowId: String(row.rowId)
      },
      queryParamsHandling: null
    }));

    return typeof window === 'undefined'
      ? routeUrl
      : new URL(routeUrl, window.location.origin).toString();
  };

  godownBranchSummaries(): GodownBranchSummary[] {
    this.ensureGodownCache();
    return this._godownBranchSummariesCache;
  }

  singleBranchGodownStatuses(): GodownStatusSummary[] {
    this.ensureGodownCache();
    return this._singleBranchGodownStatusesCache;
  }

  godownTotals(rows: GodownStatusSummary[]): GodownPaymentSummary {
    const cached = this._godownTotalsCache.get(rows);
    if (cached) {
      return cached;
    }

    const total = rows.reduce((sum, row) => ({
      paymentType: 'Total',
      lrCount: sum.lrCount + row.lrCount,
      weight: sum.weight + row.weight,
      quantity: sum.quantity + row.quantity,
      amount: sum.amount + row.amount
    }), { paymentType: 'Total', lrCount: 0, weight: 0, quantity: 0, amount: 0 });

    this._godownTotalsCache.set(rows, total);
    return total;
  }

  godownPaymentTotals(rows: GodownStatusSummary[]): GodownPaymentSummary[] {
    const cached = this._godownPaymentTotalsCache.get(rows);
    if (cached) {
      return cached;
    }

    const paymentTypes = ['Paid', 'Topay', 'TBB'];
    const totals = paymentTypes.map((paymentType) => {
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

    this._godownPaymentTotalsCache.set(rows, totals);
    return totals;
  }

  private ensureGodownCache(): void {
    if (this.dashboard === this._lastGodownDashboard) {
      return;
    }
    this._lastGodownDashboard = this.dashboard;

    this._singleBranchGodownStatusesCache = this.godownStatusSummaries(this.dashboard?.godownStock ?? []);

    const selectedBranches = this.dashboard?.selectedBranches ?? [];
    const godownStock = this.dashboard?.godownStock ?? [];
    this._godownBranchSummariesCache = selectedBranches.map((branch) => ({
      rowId: branch.rowId,
      branchCode: branch.code,
      branchName: branch.name,
      statuses: this.godownStatusSummaries(
        godownStock.filter((row) => row.branchRowId === branch.rowId)
      )
    }));

    this._godownTotalsCache = new WeakMap<GodownStatusSummary[], GodownPaymentSummary>();
    this._godownPaymentTotalsCache = new WeakMap<GodownStatusSummary[], GodownPaymentSummary[]>();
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

  formatNumber(value: number): string {
    return value.toLocaleString('en-IN', { maximumFractionDigits: 0 });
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
      bucket.hubConnectionPending,
      bucket.bookingStock,
      bucket.crossingStock,
      bucket.unloadedStock,
      bucket.returnedStock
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
    this.downloadCsv('branch-operations-dashboard.csv', rows);
  }

  exportDrawer(): void {
    const rows = [
      ['LR No', 'LR Date', 'Status', 'POD Status', 'Billing Customer', 'Consignor', 'Consignee', 'From Branch', 'To Branch', 'Current Branch', 'Manifest', 'DRS No', 'Status', 'POD', 'Billing', 'Weight', 'Packages', 'Aging', 'SLA'],
      ...this.drawerRows.map((row) => [
        row.lrNo,
        row.lrDate,
        row.currentStatus,
        row.podStatus,
        row.customer,
        row.consignor,
        row.consignee,
        row.origin,
        row.destination,
        row.currentBranch,
        row.manifestNo,
        row.drsNo,
        row.currentStatus,
        row.podStatus,
        row.billingStatus,
        String(row.weight),
        String(row.packages),
        row.aging,
        row.slaStatus
      ])
    ];
    this.downloadCsv('branch-operations-drilldown.csv', rows);
  }

  loadDrilldown(drilldown: string | BranchDrilldownRequest, title: string): void {
    this.drawerOpen = true;
    this.drawerLoading = true;
    this.drawerTitle = title;
    this.drawerRows = [];
    this.dashboardService.getDrilldown(this.filter, drilldown).subscribe({
      next: (rows) => {
        this.drawerRows = rows;
        this.drawerLoading = false;
      },
      error: () => {
        this.drawerLoading = false;
        this.error = 'Unable to load drill-down records for this selection.';
      }
    });
  }

  private downloadCsv(filename: string, rows: string[][]): void {
    if (typeof document === 'undefined') {
      return;
    }

    const csv = rows
      .map((row) => row.map((cell) => `"${cell.replace(/"/g, '""')}"`).join(','))
      .join('\n');
    const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8;' }));
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.download = filename;
    anchor.click();
    URL.revokeObjectURL(url);
  }

  private toInputDate(value: Date): string {
    return value.toISOString().slice(0, 10);
  }
}
