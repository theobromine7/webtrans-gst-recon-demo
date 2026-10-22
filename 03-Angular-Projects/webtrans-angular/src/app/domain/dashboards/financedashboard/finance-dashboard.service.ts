import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { map, Observable } from 'rxjs';
import { LocalStorageService } from '../../../framework/core/localstorage.service';
import { UtilityService } from '../../../framework/core/utility.service';
import {
  BranchOption,
  FinanceAgingBucket,
  FinanceChartPoint,
  FinanceDashboardFilter,
  FinanceDashboardResponse,
  FinanceDrilldownRow,
  FinanceMetricCard,
  FinanceTopListRow
} from './finance-dashboard.models';

const sGbComponentId = 'LGT_TOOLS';

type StoredProcedureRow = Record<string, string | number | boolean | null>;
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

@Injectable({ providedIn: 'root' })
export class FinanceDashboardService {
  private readonly sWebStdApiUrl = '/api/UiFlowDispatcher/Main';

  constructor(
    private readonly http: HttpClient,
    private readonly localStorageService: LocalStorageService
  ) {}

  getDashboard(filter: FinanceDashboardFilter): Observable<FinanceDashboardResponse> {
    return this.executeStoredProcedure(
      'dbo.lgt_sp_finance_dashboard_getSummary',
      this.dashboardParameters(filter),
      12,
      filter
    ).pipe(map((resultSets) => this.mapDashboard(filter, resultSets)));
  }

  getDrilldown(filter: FinanceDashboardFilter, cardType: string): Observable<FinanceDrilldownRow[]> {
    return this.executeStoredProcedure(
      'dbo.lgt_sp_finance_dashboard_getDrilldown',
      { CardType: cardType, ...this.dashboardParameters(filter) },
      1,
      filter
    ).pipe(map((resultSets) => this.set(resultSets, 0).map((row) => this.mapDrilldownRow(row))));
  }

  private executeStoredProcedure(
    spName: string,
    parameters: Record<string, string | number | null>,
    resultSetCount: number,
    filter: FinanceDashboardFilter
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

    return this.http.post<UiFlowOutputWrap>(this.sWebStdApiUrl, oApiInputWrap).pipe(
      map((response) => {
        const result = response.result ?? response.Result ?? -1;
        const packets = response.oDataOutPackets ?? response.dataOutPackets ?? response.DataOutPackets ?? {};
        if (result < 0) {
          throw new Error(response.errorMsg ?? response.ErrorMsg ?? 'Stored procedure execution failed.');
        }

        return this.readResultSets(packets, resultSetCount);
      })
    );
  }

  private dashboardParameters(filter: FinanceDashboardFilter): Record<string, string | number | null> {
    const sessionData = this.localStorageService.getSessionData();
    return {
      LoginUserId: this.loginUserId(sessionData, filter.loginUserId),
      LoginBranchRowId: this.loginBranchRowId(sessionData, filter.loginBranchRowId),
      BranchRowIds: filter.branchRowIds.length ? filter.branchRowIds.join(',') : null
    };
  }

  private getSessionData(filter: FinanceDashboardFilter): any {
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

  private mapDashboard(
    filter: FinanceDashboardFilter,
    resultSets: StoredProcedureResultSets
  ): FinanceDashboardResponse {
    return {
      businessDate: new Date().toISOString(),
      lastRefreshUtc: new Date().toISOString(),
      authorizedBranches: this.set(resultSets, 0).map((row) => this.mapBranch(row)),
      selectedBranches: this.set(resultSets, 1).map((row) => this.mapBranch(row)),
      billingSummary: this.set(resultSets, 2).map((row) => this.mapMetricCard(row)),
      recoverySummary: this.set(resultSets, 3).map((row) => this.mapMetricCard(row)),
      payableSummary: this.set(resultSets, 4).map((row) => this.mapMetricCard(row)),
      costingSummary: this.set(resultSets, 5).map((row) => this.mapMetricCard(row)),
      kpiSummary: this.set(resultSets, 6).map((row) => this.mapMetricCard(row)),
      vehiclePerformanceSummary: this.set(resultSets, 7).map((row) => this.mapMetricCard(row)),
      chartsData: this.set(resultSets, 8).map((row) => this.mapChartPoint(row)),
      topLists: this.set(resultSets, 9).map((row) => this.mapTopListRow(row)),
      agingBuckets: this.set(resultSets, 10).map((row) => this.mapAgingBucket(row)),
      notes: this.set(resultSets, 11)
        .map((row) => this.text(row, 'Note'))
        .filter((note) => note.length > 0)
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

  private mapMetricCard(row: StoredProcedureRow): FinanceMetricCard {
    return {
      section: this.text(row, 'Section'),
      id: this.text(row, 'Id'),
      title: this.text(row, 'Title'),
      subtitle: this.text(row, 'Subtitle'),
      primaryValue: this.number(row, 'PrimaryValue'),
      secondaryValue: this.number(row, 'SecondaryValue'),
      secondaryLabel: this.text(row, 'SecondaryLabel'),
      unit: this.text(row, 'Unit'),
      tone: this.text(row, 'Tone'),
      trendPercent: this.number(row, 'TrendPercent'),
      drilldownType: this.text(row, 'DrilldownType')
    };
  }

  private mapChartPoint(row: StoredProcedureRow): FinanceChartPoint {
    return {
      chartId: this.text(row, 'ChartId'),
      label: this.text(row, 'Label'),
      series: this.text(row, 'Series'),
      amount: this.number(row, 'Amount'),
      countValue: this.number(row, 'CountValue'),
      sortOrder: this.number(row, 'SortOrder')
    };
  }

  private mapTopListRow(row: StoredProcedureRow): FinanceTopListRow {
    return {
      listId: this.text(row, 'ListId'),
      rankNo: this.number(row, 'RankNo'),
      name: this.text(row, 'Name'),
      amount: this.number(row, 'Amount'),
      countValue: this.number(row, 'CountValue'),
      auxiliaryAmount: this.number(row, 'AuxiliaryAmount'),
      auxiliaryLabel: this.text(row, 'AuxiliaryLabel'),
      tone: this.text(row, 'Tone'),
      drilldownType: this.text(row, 'DrilldownType')
    };
  }

  private mapAgingBucket(row: StoredProcedureRow): FinanceAgingBucket {
    return {
      bucket: this.text(row, 'Bucket'),
      receivableAmount: this.number(row, 'ReceivableAmount'),
      payableAmount: this.number(row, 'PayableAmount'),
      customerCount: this.number(row, 'CustomerCount'),
      vendorCount: this.number(row, 'VendorCount'),
      sortOrder: this.number(row, 'SortOrder')
    };
  }

  private mapDrilldownRow(row: StoredProcedureRow): FinanceDrilldownRow {
    return {
      rowId: this.number(row, 'RowId'),
      entityType: this.text(row, 'EntityType'),
      lrNo: this.text(row, 'LrNo'),
      fromBranch: this.text(row, 'FromBranch'),
      toBranch: this.text(row, 'ToBranch'),
      currentBranch: this.text(row, 'CurrentBranch'),
      billingBranch: this.text(row, 'BillingBranch'),
      consignor: this.text(row, 'Consignor'),
      consignee: this.text(row, 'Consignee'),
      billNo: this.text(row, 'BillNo'),
      tripNo: this.text(row, 'TripNo'),
      customer: this.text(row, 'Customer'),
      vendor: this.text(row, 'Vendor'),
      branch: this.text(row, 'Branch'),
      amount: this.number(row, 'Amount'),
      status: this.text(row, 'Status'),
      pendingDays: this.number(row, 'PendingDays'),
      overdueDays: this.number(row, 'OverdueDays'),
      createdDate: this.nullableText(row, 'CreatedDate'),
      submittedDate: this.nullableText(row, 'SubmittedDate'),
      podStatus: this.text(row, 'PodStatus'),
      vehicle: this.text(row, 'Vehicle'),
      route: this.text(row, 'Route'),
      paymentType: this.text(row, 'PaymentType'),
      billingStatus: this.text(row, 'BillingStatus')
    };
  }

  private set(resultSets: StoredProcedureResultSets, index: number): StoredProcedureRow[] {
    return resultSets[index] ?? [];
  }

  private text(row: StoredProcedureRow, key: string): string {
    const value = this.value(row, key);
    return value === null || value === undefined ? '' : String(value);
  }

  private nullableText(row: StoredProcedureRow, key: string): string | null {
    const value = this.text(row, key);
    return value.length === 0 ? null : value;
  }

  private number(row: StoredProcedureRow, key: string): number {
    const value = this.value(row, key);
    const parsed = typeof value === 'number' ? value : Number(value ?? 0);
    return Number.isFinite(parsed) ? parsed : 0;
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

  private value(row: StoredProcedureRow, key: string): string | number | boolean | null | undefined {
    if (key in row) {
      return row[key];
    }

    const matchingKey = Object.keys(row).find((candidate) => candidate.toLowerCase() === key.toLowerCase());
    return matchingKey ? row[matchingKey] : undefined;
  }
}
