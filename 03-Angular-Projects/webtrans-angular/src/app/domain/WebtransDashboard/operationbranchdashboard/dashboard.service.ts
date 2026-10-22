import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { catchError, EMPTY, forkJoin, map, merge, mergeMap, Observable, of, throwError, timeout, TimeoutError } from 'rxjs';
import { LocalStorageService } from '../../../framework/core/localstorage.service';
import { UtilityService } from '../../../framework/core/utility.service';
import {
  AgingBucketMetric,
  BranchDashboardFilter,
  BranchDashboardResponse,
  BranchDrilldownRequest,
  BranchOption,
  DashboardKpi,
  GodownStockRow,
  LeaderboardGroup,
  LeaderboardRow,
  LrDetailRow,
  OperationalAlert,
  OperationTile,
  ParkedManifestRow,
  ArrivalForecastRow,
  TrendMetric
} from './branch-operations.models';
import { RestApiService } from '../../../framework/core/restapi.service';

const sGbComponentId = 'LGT_TOOLS';

// The dashboard SPs can run away on branches with a lot of historical data
// (unbounded stock scans, correlated subqueries). Without a client-side cap,
// a slow/hung call leaves the page spinning indefinitely with no feedback.
// This bounds every SP call so the UI always resolves to data or a clear error.
const SP_TIMEOUT_MS = 45000;

type StoredProcedureValue = string | number | boolean | null;
type StoredProcedureRow = Record<string, StoredProcedureValue>;
type StoredProcedureResultSets = StoredProcedureRow[][];

interface UiFlowOutputWrap {
  result?: number;
  Result?: number;
  errorMsg?: string;
  ErrorMsg?: string;
  oDataOutPackets?: Record<string, unknown>;
  dataOutPackets?: Record<string, unknown>;
  DataOutPackets?: Record<string, unknown>;
}

interface ParkDispatchSnapshot {
  arrivals: ArrivalForecastRow[];
  parkedManifests: ParkedManifestRow[];
}

@Injectable({ providedIn: 'root' })
export class DashboardService {

  constructor(
    private readonly http: HttpClient,
    private readonly localStorageService: LocalStorageService,
    private readonly restApiService: RestApiService
  ) {}

  getDashboard(filter: BranchDashboardFilter): Observable<BranchDashboardResponse> {
    return this.executeStoredProcedure(
      'dbo.USP_TMS_BRANCH_OPERATIONS_DASHBOARD',
      this.dashboardParameters(filter),
      14,
      filter
    ).pipe(
      map((resultSets) => this.mapDashboard(filter, resultSets)),
      mergeMap((dashboard) => merge(
        of(dashboard),
        this.getParkDispatchSnapshot(dashboard.selectedBranches, filter).pipe(
          map((parkDispatch) => this.applyParkDispatch(dashboard, parkDispatch)),
          catchError(() => EMPTY)
        )
      ))
    );
  }

  getDrilldown(filter: BranchDashboardFilter, drilldown: string | BranchDrilldownRequest): Observable<LrDetailRow[]> {
    const request = typeof drilldown === 'string' ? { drilldownType: drilldown } : drilldown;
    return this.executeStoredProcedure(
      'dbo.USP_TMS_BRANCH_OPERATIONS_DRILLDOWN',
      {
        DrilldownType: request.drilldownType,
        ...this.dashboardParameters(filter),
        StockBranchRowId: request.branchRowId ?? null,
        StockStatus: this.nullable(request.stockStatus),
        PaymentType: this.nullable(request.paymentType),
        AgingBucket: this.nullable(request.agingBucket ?? filter.agingBucket)
      },
      1,
      filter
    ).pipe(map((resultSets) => this.set(resultSets, 0).map((row) => this.mapLrDetail(row))));
  }

  private getParkDispatchSnapshot(
    selectedBranches: BranchOption[],
    filter: BranchDashboardFilter
  ): Observable<ParkDispatchSnapshot> {
    const branchRowIds = (selectedBranches.length > 0
      ? selectedBranches.map((branch) => branch.rowId)
      : [filter.loginBranchRowId || 268436206]
    ).filter((rowId, index, rowIds) => rowId > 0 && rowIds.indexOf(rowId) === index);

    if (branchRowIds.length === 0) {
      return of({ arrivals: [], parkedManifests: [] });
    }

    const calls = branchRowIds.map((branchRowId) => this.executeStoredProcedure(
      'dbo.lgt_sp_geParktDispachLHS',
      {
        LoginBranchID: branchRowId,
        sUmbrellaSearchText: this.parkDispatchSearch(filter.search),
        sLhsSearchDate: ''
      },
      2,
      filter
    ));

    return forkJoin(calls).pipe(
      map((resultSets) => {
        const arrivals = resultSets.flatMap((sets) => this.set(sets, 0).map((row) => this.mapParkDispatchArrival(row)));
        const parkedManifests = resultSets.flatMap((sets) => this.set(sets, 1).map((row) => this.mapParkDispatchManifest(row)));

        return {
          arrivals: this.uniqueRows(arrivals, (row) => this.rowKey(row.rowId, row.manifestNo))
            .sort((left, right) => this.dateTicks(left.eta) - this.dateTicks(right.eta))
            .slice(0, 150),
          parkedManifests: this.uniqueRows(parkedManifests, (row) => this.rowKey(row.rowId, row.manifestId))
            .sort((left, right) => this.dateTicks(right.parkedSince) - this.dateTicks(left.parkedSince))
            .slice(0, 150)
        };
      })
    );
  }

  private executeStoredProcedure(
    spName: string,
    parameters: Record<string, string | number | null>,
    resultSetCount: number,
    filter: BranchDashboardFilter
  ): Observable<StoredProcedureResultSets> {
    let sContext = 'executesp';
    const oApiInputWrap = {
      ComponentId: sGbComponentId,
      FlowContext: sContext,
      DataInPackets: {
        ProcedureName: spName,
        Parms: this.toProcedureParms(parameters),
        SendSessionData: 'False'
      },
      CoreSessionData: {
        LegacySessionId: this.getLegacySessionId(),
        NewSessionId: '',
        SecurityToken: '',
        UniqueDataSubmitId: ''
      },
      LogisticSessionData: this.getSessionData(filter)
    };

    const sWebApiUrl = this.restApiService.getapiurl();
    return this.http.post<UiFlowOutputWrap>(sWebApiUrl, oApiInputWrap).pipe(
      timeout(SP_TIMEOUT_MS),
      map((response) => {
        const result = response.result ?? response.Result ?? -1;
        const packets = response.oDataOutPackets ?? response.dataOutPackets ?? response.DataOutPackets ?? {};
        if (result < 0) {
          throw new Error(response.errorMsg ?? response.ErrorMsg ?? 'Stored procedure execution failed.');
        }

        return this.readResultSets(packets, resultSetCount);
      }),
      catchError((err) => throwError(() => err instanceof TimeoutError
        ? new Error(`${spName} did not respond within ${SP_TIMEOUT_MS / 1000}s.`)
        : err))
    );
  }

  private dashboardParameters(filter: BranchDashboardFilter): Record<string, string | number | null> {
    const sessionData = this.localStorageService.getSessionData();
    return {
      LoginUserId: this.loginUserId(sessionData, filter.loginUserId),
      LoginBranchRowId: this.loginBranchRowId(sessionData, filter.loginBranchRowId),
      BranchRowIds: filter.branchRowIds.length ? filter.branchRowIds.join(',') : null,
      FromDate: filter.fromDate,
      ToDate: filter.toDate,
      Customer: this.nullable(filter.customer),
      BillingParty: this.nullable(filter.billingParty),
      Status: this.nullable(filter.status),
      AgingBucket: this.nullable(filter.agingBucket),
      Search: this.nullable(filter.search)
    };
  }

  private mapDashboard(
    filter: BranchDashboardFilter,
    resultSets: StoredProcedureResultSets
  ): BranchDashboardResponse {
    return {
      businessDate: this.toIsoDate(filter.toDate),
      lastRefreshUtc: new Date().toISOString(),
      authorizedBranches: this.set(resultSets, 0).map((row) => this.mapBranch(row)),
      selectedBranches: this.set(resultSets, 1).map((row) => this.mapBranch(row)),
      kpis: this.set(resultSets, 2).map((row) => this.mapKpi(row)),
      godownStock: this.set(resultSets, 3).map((row) => this.mapGodownStock(row)),
      aging: this.set(resultSets, 4).map((row) => this.mapAging(row)),
      trends: this.set(resultSets, 5).map((row) => this.mapTrend(row)),
      arrivals: this.set(resultSets, 6).map((row) => this.mapArrival(row)),
      parkedManifests: this.set(resultSets, 7).map((row) => this.mapParkedManifest(row)),
      hubOperations: this.set(resultSets, 8).map((row) => this.mapOperationTile(row)),
      lastMileOperations: this.set(resultSets, 9).map((row) => this.mapOperationTile(row)),
      podOperations: this.set(resultSets, 10).map((row) => this.mapOperationTile(row)),
      billingReadiness: this.set(resultSets, 11).map((row) => this.mapOperationTile(row)),
      alerts: this.set(resultSets, 12).map((row) => this.mapAlert(row)),
      leaderboards: this.mapLeaderboards(this.set(resultSets, 13))
    };
  }

  private applyParkDispatch(
    dashboard: BranchDashboardResponse,
    parkDispatch: ParkDispatchSnapshot
  ): BranchDashboardResponse {
    const parkedWeight = parkDispatch.parkedManifests.reduce((sum, row) => sum + (row.currentLoad || row.weight), 0);

    return {
      ...dashboard,
      arrivals: parkDispatch.arrivals,
      parkedManifests: parkDispatch.parkedManifests,
      kpis: dashboard.kpis.map((kpi) => {
        if (kpi.id === 'parked-manifests') {
          return {
            ...kpi,
            subtitle: 'Park dispatch parked LHS/GDM',
            count: parkDispatch.parkedManifests.length,
            weight: parkedWeight,
            packages: parkDispatch.parkedManifests.reduce((sum, row) => sum + row.lrCount, 0),
            tone: parkDispatch.parkedManifests.length > 0 ? 'watch' : 'good'
          };
        }

        return kpi;
      })
    };
  }

  private mapBranch(row: StoredProcedureRow): BranchOption {
    return {
      rowId: this.number(row, 'RowId'),
      code: this.text(row, 'Code'),
      name: this.text(row, 'Name'),
      isHomeBranch: this.bool(row, 'IsHomeBranch'),
      isSelectable: this.bool(row, 'IsSelectable')
    };
  }

  private mapKpi(row: StoredProcedureRow): DashboardKpi {
    return {
      id: this.text(row, 'Id'),
      title: this.text(row, 'Title'),
      subtitle: this.text(row, 'Subtitle'),
      count: this.number(row, 'Count'),
      weight: this.number(row, 'Weight'),
      packages: this.number(row, 'Packages'),
      changePercent: this.number(row, 'ChangePercent'),
      trend: this.text(row, 'Trend'),
      tone: this.text(row, 'Tone') as DashboardKpi['tone'],
      drilldownType: this.text(row, 'DrilldownType')
    };
  }

  private mapGodownStock(row: StoredProcedureRow): GodownStockRow {
    return {
      branchRowId: this.number(row, 'BranchRowId'),
      branchCode: this.text(row, 'BranchCode'),
      branchName: this.text(row, 'BranchName'),
      status: this.text(row, 'Status') as GodownStockRow['status'],
      paymentType: this.text(row, 'PaymentType') as GodownStockRow['paymentType'],
      lrCount: this.number(row, 'LrCount'),
      weight: this.number(row, 'Weight'),
      quantity: this.number(row, 'Quantity'),
      amount: this.firstNumber(row, ['Amount', 'Value', 'Revenue'])
    };
  }

  private mapAging(row: StoredProcedureRow): AgingBucketMetric {
    return {
      bucket: this.text(row, 'Bucket'),
      arrivalPending: this.number(row, 'ArrivalPending'),
      deliveryPending: this.number(row, 'DeliveryPending'),
      podPending: this.number(row, 'PodPending'),
      billingPending: this.number(row, 'BillingPending'),
      hubConnectionPending: this.number(row, 'HubConnectionPending'),
      bookingStock: this.firstNumber(row, ['BookingStock', 'Booking', 'ArrivalPending']),
      crossingStock: this.firstNumber(row, ['CrossingStock', 'Crossing', 'HubConnectionPending']),
      unloadedStock: this.firstNumber(row, ['UnloadedStock', 'Unloaded', 'DeliveryPending']),
      returnedStock: this.firstNumber(row, ['ReturnedStock', 'Returned', 'PodPending'])
    };
  }

  private mapTrend(row: StoredProcedureRow): TrendMetric {
    return {
      businessDate: this.text(row, 'BusinessDate'),
      dateLabel: this.text(row, 'DateLabel'),
      lrCount: this.number(row, 'LrCount'),
      weight: this.number(row, 'Weight'),
      packages: this.number(row, 'Packages')
    };
  }

  private mapArrival(row: StoredProcedureRow): ArrivalForecastRow {
    return {
      rowId: this.number(row, 'RowId'),
      manifestNo: this.firstText(row, ['ManifestNo', 'lHSNo']),
      vehicleNo: this.firstText(row, ['VehicleNo', 'RTONo']),
      vehicleType: this.text(row, 'VehicleType'),
      capacity: this.number(row, 'Capacity'),
      originBranch: this.firstText(row, ['OriginBranch', 'FromBranch_Text']),
      destinationBranch: this.firstText(row, ['DestinationBranch', 'ToBranch_Text']),
      currentBranch: this.firstText(row, ['CurrentBranch', 'CurrentBranch_Text']),
      eta: this.firstText(row, ['Eta', 'create_dt']),
      delayStatus: this.firstText(row, ['DelayStatus', 'LHSStatus_Text']),
      gdmIds: this.text(row, 'GDMIds'),
      lrCount: this.gdmCount(row),
      weight: this.firstNumber(row, ['Weight', 'CurrentLoad']),
      packages: this.number(row, 'Packages'),
      unloadSpace: this.number(row, 'UnloadSpace'),
      currentLoad: this.number(row, 'CurrentLoad')
    };
  }

  private mapParkDispatchArrival(row: StoredProcedureRow): ArrivalForecastRow {
    return this.mapArrival(row);
  }

  private mapParkedManifest(row: StoredProcedureRow): ParkedManifestRow {
    const parkedSince = this.firstText(row, ['ParkedSince', 'create_dt']);
    return {
      rowId: this.number(row, 'RowId'),
      manifestId: this.firstText(row, ['ManifestId', 'lHSNo']),
      manifestDate: this.firstText(row, ['ManifestDate', 'create_dt']),
      vehicleNo: this.firstText(row, ['VehicleNo', 'RTONo']),
      vehicleType: this.text(row, 'VehicleType'),
      capacity: this.number(row, 'Capacity'),
      driverName: this.text(row, 'DriverName'),
      driverMobile: this.firstText(row, ['DriverMobile', 'DriverContact']),
      fromBranch: this.firstText(row, ['FromBranch', 'FromBranch_Text']),
      toBranch: this.firstText(row, ['ToBranch', 'ToBranch_Text']),
      currentBranch: this.firstText(row, ['CurrentBranch', 'CurrentBranch_Text']),
      gdmIds: this.text(row, 'GDMIds'),
      lrCount: this.gdmCount(row),
      weight: this.firstNumber(row, ['Weight', 'CurrentLoad']),
      packages: this.number(row, 'Packages'),
      unloadSpace: this.number(row, 'UnloadSpace'),
      currentLoad: this.number(row, 'CurrentLoad'),
      currentStatus: this.firstText(row, ['CurrentStatus', 'LHSStatus_Text']),
      parkedSince,
      aging: this.text(row, 'Aging') || this.ageLabel(parkedSince),
      priority: (this.text(row, 'Priority') || this.priority(parkedSince)) as ParkedManifestRow['priority']
    };
  }

  private mapParkDispatchManifest(row: StoredProcedureRow): ParkedManifestRow {
    return this.mapParkedManifest(row);
  }

  private mapOperationTile(row: StoredProcedureRow): OperationTile {
    return {
      label: this.text(row, 'Label'),
      count: this.number(row, 'Count'),
      weight: this.number(row, 'Weight'),
      packages: this.number(row, 'Packages'),
      tone: this.text(row, 'Tone') as OperationTile['tone'],
      drilldownType: this.text(row, 'DrilldownType')
    };
  }

  private mapAlert(row: StoredProcedureRow): OperationalAlert {
    return {
      severity: this.text(row, 'Severity') as OperationalAlert['severity'],
      title: this.text(row, 'Title'),
      message: this.text(row, 'Message'),
      count: this.number(row, 'Count'),
      ageLabel: this.text(row, 'AgeLabel'),
      drilldownType: this.text(row, 'DrilldownType')
    };
  }

  private mapLeaderboards(rows: StoredProcedureRow[]): LeaderboardGroup[] {
    const groups = new Map<string, LeaderboardRow[]>();
    for (const row of rows) {
      const title = this.text(row, 'Title');
      if (!title) {
        continue;
      }

      const groupRows = groups.get(title) ?? [];
      groupRows.push({
        name: this.text(row, 'Name'),
        lrCount: this.number(row, 'LrCount'),
        revenue: this.number(row, 'Revenue'),
        weight: this.number(row, 'Weight'),
        tone: this.text(row, 'Tone') as LeaderboardRow['tone']
      });
      groups.set(title, groupRows);
    }

    return Array.from(groups.entries()).map(([title, rows]) => ({ title, rows }));
  }

  private mapLrDetail(row: StoredProcedureRow): LrDetailRow {
    return {
      rowId: this.number(row, 'RowId'),
      lrNo: this.text(row, 'LrNo'),
      lrDate: this.text(row, 'LrDate'),
      customer: this.text(row, 'Customer'),
      consignor: this.text(row, 'Consignor'),
      consignee: this.text(row, 'Consignee'),
      billingParty: this.text(row, 'BillingParty'),
      origin: this.text(row, 'Origin'),
      destination: this.text(row, 'Destination'),
      currentBranch: this.text(row, 'CurrentBranch'),
      currentStatus: this.text(row, 'CurrentStatus'),
      currentMilestone: this.text(row, 'CurrentMilestone'),
      manifestNo: this.text(row, 'ManifestNo'),
      drsNo: this.text(row, 'DrsNo'),
      arrivalStatus: this.text(row, 'ArrivalStatus'),
      deliveryStatus: this.text(row, 'DeliveryStatus'),
      podStatus: this.text(row, 'PodStatus'),
      billingStatus: this.text(row, 'BillingStatus'),
      weight: this.number(row, 'Weight'),
      packages: this.number(row, 'Packages'),
      aging: this.text(row, 'Aging'),
      slaStatus: this.text(row, 'SlaStatus')
    };
  }

  private getSessionData(filter: BranchDashboardFilter): any {
    const sessionData = this.localStorageService.getSessionData();
    if (sessionData) {
      return sessionData;
    }

    return {
      LoginBranch: { Code: String(filter.loginBranchRowId || 268436206), Text: 'BRA' },
      LoginAccount: { Code: '268435457', Text: 'FCL' },
      LoginDept: { Code: '268435547', Text: 'Operation' },
      LoginUser: { Code: filter.loginUserId || 'U1001', Text: filter.loginUserId || 'U1001' }
    };
  }

  private getLegacySessionId(): string {
    const sessionData: any = this.localStorageService.getSessionData();
    return UtilityService.getLegacySessionIdFromUrl()
      || this.localStorageService.getData('LegacySessionId')
      || sessionData?.LegacySessionId
      || '';
  }

  private loginUserId(sessionData: any, fallback: string): string {
    return String(sessionData?.LoginUser?.Code || sessionData?.LoginUser?.Text || fallback || 'U1001');
  }

  private loginBranchRowId(sessionData: any, fallback: number): number {
    const rowId = Number(sessionData?.LoginBranch?.Code || fallback || 268436206);
    return Number.isFinite(rowId) && rowId > 0 ? rowId : 268436206;
  }

  private toProcedureParms(parameters: Record<string, string | number | null>): string {
    const normalized: Record<string, string> = {};
    Object.keys(parameters).forEach((key) => {
      const value = parameters[key];
      normalized[key] = value === null || value === undefined ? '' : String(value);
    });

    return JSON.stringify(normalized);
  }

  private readResultSets(packets: Record<string, unknown>, resultSetCount: number): StoredProcedureResultSets {
    const resultSetsPacket = packets['ResultSets'] ?? packets['resultSets'];
    if (resultSetsPacket) {
      return Array.isArray(resultSetsPacket)
        ? resultSetsPacket as StoredProcedureResultSets
        : JSON.parse(String(resultSetsPacket)) as StoredProcedureResultSets;
    }

    const resultSets: StoredProcedureResultSets = [];
    for (let index = 1; index <= resultSetCount; index++) {
      resultSets.push(this.readRows(packets[`Result${index}`] ?? packets[`result${index}`] ?? packets[`Table${index - 1}`] ?? packets[`Table${index}`]));
    }

    if (resultSets.some((rows) => rows.length > 0)) {
      return resultSets;
    }

    return Object.keys(packets)
      .filter((key) => /^Table\d+$/i.test(key))
      .sort((left, right) => Number(left.replace(/\D/g, '')) - Number(right.replace(/\D/g, '')))
      .map((key) => this.readRows(packets[key]));
  }

  private readRows(packet: unknown): StoredProcedureRow[] {
    if (Array.isArray(packet)) {
      return packet as StoredProcedureRow[];
    }
    if (typeof packet === 'string' && packet.trim().length > 0) {
      return JSON.parse(packet) as StoredProcedureRow[];
    }
    return [];
  }

  private set(resultSets: StoredProcedureResultSets, index: number): StoredProcedureRow[] {
    return resultSets[index] ?? [];
  }

  private text(row: StoredProcedureRow, key: string): string {
    const value = this.value(row, key);
    return value === null || value === undefined ? '' : String(value);
  }

  private firstText(row: StoredProcedureRow, keys: string[]): string {
    for (const key of keys) {
      const value = this.text(row, key);
      if (value.trim().length > 0) {
        return value;
      }
    }

    return '';
  }

  private number(row: StoredProcedureRow, key: string): number {
    const value = this.value(row, key);
    const parsed = typeof value === 'number' ? value : Number(value ?? 0);
    return Number.isFinite(parsed) ? parsed : 0;
  }

  private firstNumber(row: StoredProcedureRow, keys: string[]): number {
    for (const key of keys) {
      const value = this.number(row, key);
      if (value !== 0) {
        return value;
      }
    }

    return 0;
  }

  private bool(row: StoredProcedureRow, key: string): boolean {
    const value = this.value(row, key);
    if (typeof value === 'boolean') {
      return value;
    }
    if (typeof value === 'number') {
      return value !== 0;
    }
    return ['true', '1', 'yes'].includes(String(value ?? '').toLowerCase());
  }

  private value(row: StoredProcedureRow, key: string): StoredProcedureValue | undefined {
    if (key in row) {
      return row[key];
    }

    const matchingKey = Object.keys(row).find((candidate) => candidate.toLowerCase() === key.toLowerCase());
    return matchingKey ? row[matchingKey] : undefined;
  }

  private gdmCount(row: StoredProcedureRow): number {
    const gdmIds = this.text(row, 'GDMIds');
    if (!gdmIds) {
      return this.number(row, 'LrCount');
    }

    return gdmIds.split(',').map((value) => value.trim()).filter(Boolean).length;
  }

  private nullable(value: string | number | null | undefined): string | number | null {
    if (typeof value === 'number') {
      return value;
    }

    return value && value.trim().length > 0 ? value : null;
  }

  private parkDispatchSearch(search: string | null | undefined): string {
    const normalized = (search ?? '').trim();
    return normalized.length === 0 ? '%' : `%${normalized.slice(0, 28)}%`;
  }

  private toIsoDate(value: string): string {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? new Date().toISOString() : parsed.toISOString();
  }

  private dateTicks(value: string): number {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? 0 : parsed.getTime();
  }

  private ageLabel(value: string): string {
    const ticks = this.dateTicks(value);
    if (!ticks) {
      return '';
    }

    const ageMs = Date.now() - ticks;
    const ageHours = Math.max(0, Math.floor(ageMs / 36e5));
    if (ageHours >= 24) {
      return `${Math.floor(ageHours / 24)}d ${ageHours % 24}h`;
    }

    return `${ageHours}h`;
  }

  private priority(value: string): 'Green' | 'Amber' | 'Red' {
    const ticks = this.dateTicks(value);
    if (!ticks) {
      return 'Green';
    }

    const ageHours = (Date.now() - ticks) / 36e5;
    return ageHours >= 24 ? 'Red' : ageHours >= 8 ? 'Amber' : 'Green';
  }

  private uniqueRows<T>(rows: T[], keySelector: (row: T) => string): T[] {
    const seen = new Set<string>();
    return rows.filter((row) => {
      const key = keySelector(row);
      if (seen.has(key)) {
        return false;
      }

      seen.add(key);
      return true;
    });
  }

  private rowKey(rowId: number, fallback: string): string {
    return rowId > 0 ? String(rowId) : fallback;
  }
}
