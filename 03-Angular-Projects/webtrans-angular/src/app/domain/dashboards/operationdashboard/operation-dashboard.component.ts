import { Component, ChangeDetectionStrategy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import {
  BranchDashboardResponse,
  DashboardKpi,
  OperationTile,
  ParkedManifestRow,
  TrendMetric,
  TrendMetricKey
} from '../operationbranchdashboard/branch-operations.models';
import { BranchOperationsDashboardComponent } from '../operationbranchdashboard/branch-operations-dashboard.component';
import { DashboardService } from '../operationbranchdashboard/dashboard.service';

@Component({
  selector: 'app-operation-dashboard',
  templateUrl: './operation-dashboard.component.html',
  styleUrls: ['./operation-dashboard.component.css'],
  changeDetection: ChangeDetectionStrategy.Default
})
export class OperationDashboardComponent extends BranchOperationsDashboardComponent {

  // -- Static constants (built once, never re-allocated) ---------------------

  private static readonly KPI_ICON_MAP: Record<string, string> = {
    'expected-arrivals':  'mdi-truck-delivery-outline',
    'pending-hub':        'mdi-warehouse',
    'pending-last-mile':  'mdi-map-marker-radius-outline',
    'pending-pod':        'mdi-file-document-check-outline',
    'credit-cs':          'mdi-file-clock-outline',
    'out-for-delivery':   'mdi-truck-fast-outline',
    'returned-lr':        'mdi-arrow-u-left-top',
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
  ];

  private static readonly HERO_ID_SET = new Set(OperationDashboardComponent.HERO_IDS);

  // -- Reusable number formatters (created once per component instance) ------

  private readonly _numFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 0 });
  private readonly _currFmt = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 0 });

  // -- Memoisation state -----------------------------------------------------

  private _lastDashboard: BranchDashboardResponse | null | undefined;

  // Cached derived values -- rebuilt only when dashboard reference changes
  private _kpiMap = new Map<string, DashboardKpi>();
  private _heroKpisCache: DashboardKpi[] = [];
  private _todayKpisCache: DashboardKpi[] = [];
  private _attentionCache: DashboardKpi[] = [];
  private _lanesCache: { title: string; subtitle: string; tiles: OperationTile[] }[] = [];
  private _serviceKpisCache: DashboardKpi[] = [];
  private _parkedCache: ParkedManifestRow[] = [];
  private _busiestTrendCache: TrendMetric | null = null;

  constructor(
    dashboardService: DashboardService,
    activatedRoute: ActivatedRoute,
    router: Router
  ) {
    super(dashboardService, activatedRoute, router);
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
