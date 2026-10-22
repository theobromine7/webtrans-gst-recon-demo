import { Injectable } from '@angular/core';
import { map, Observable } from 'rxjs';
import { LocalStorageService } from '../../../framework/core/localstorage.service';
import { RestApiService } from '../../../framework/core/restapi.service';
import {
  BranchOption,
  FinanceAgingBucket,
  FinanceChartPoint,
  FinanceCustomerOption,
  FinanceDashboardFilter,
  FinanceDashboardResponse,
  FinanceDrilldownRow,
  FinanceMetricCard,
  FinanceTopListRow
} from './finance-dashboard.models';

const sGbComponentId = 'LGT_TOOLS';

type StoredProcedureRow = Record<string, string | number | boolean | object | null>;
type StoredProcedureResultSets = StoredProcedureRow[][];

interface FinanceDashboardLoadOptions {
  includeRecovery?: boolean;
  includePayable?: boolean;
}

@Injectable({ providedIn: 'root' })
export class FinanceDashboardService {
  constructor(
    private readonly restApiService: RestApiService,
    private readonly localStorageService: LocalStorageService
  ) {}

  getDashboard(filter: FinanceDashboardFilter, options: FinanceDashboardLoadOptions = {}): Observable<FinanceDashboardResponse> {
    return this.executeStoredProcedure(
      'dbo.lgt_sp_finance_dashboard_getSummary',
      this.dashboardParameters(filter, options),
      12,
      filter
    ).pipe(map((resultSets) => this.mapDashboard(filter, resultSets)));
  }

  getDrilldown(
    filter: FinanceDashboardFilter,
    cardType: string,
    overrides: Record<string, string | number | null> = {}
  ): Observable<FinanceDrilldownRow[]> {
    return this.executeStoredProcedure(
      'dbo.lgt_sp_finance_dashboard_getDrilldown',
      { CardType: cardType, ...this.dashboardParameters(filter, {}, false), ...overrides },
      1,
      filter
    ).pipe(map((resultSets) => this.set(resultSets, 0).map((row) => this.mapDrilldownRow(row))));
  }

  getCustomerLookup(search: string): Observable<FinanceCustomerOption[]> {
    return this.executeStoredProcedure(
      'dbo.lgt_sp_finance_dashboard_customer_lookup',
      { Search: search?.trim() || null, Top: 25 },
      1,
      { loginUserId: 'U1001', loginBranchRowId: 268436349, branchRowIds: [], customerSearch: '' }
    ).pipe(map((resultSets) => this.set(resultSets, 0).map((row) => this.mapCustomerOption(row))));
  }

  private executeStoredProcedure(
    spName: string,
    parameters: Record<string, string | number | null>,
    resultSetCount: number,
    filter: FinanceDashboardFilter
  ): Observable<StoredProcedureResultSets> {
    let sContext = 'executesp';
    const oDataInPackets = {
      ProcedureName: spName,
      Parms: this.toProcedureParms(parameters),
      SendSessionData: 'False'
    };

    return this.restApiService.getPostApiResponse2(sGbComponentId, sContext, oDataInPackets, this).pipe(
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

  private dashboardParameters(
    filter: FinanceDashboardFilter,
    options: FinanceDashboardLoadOptions = {},
    includeSummaryFlags = true
  ): Record<string, string | number | null> {
    const sessionData = this.localStorageService.getSessionData();
    const customerSearch = filter.customerSearch?.trim() || null;
    const includeRecovery = options.includeRecovery === false ? 0 : 1;
    const includePayable = options.includePayable === false ? 0 : 1;
    let parameters: Record<string, string | number | null> = {
      LoginUserId: this.loginUserId(sessionData, filter.loginUserId),
      LoginBranchRowId: this.loginBranchRowId(sessionData, filter.loginBranchRowId),
      BranchRowIds: filter.branchRowIds.length ? filter.branchRowIds.join(',') : null,
      Customer: customerSearch,
      CustomerRowId: filter.customerRowId ?? null,
      Search: null
    };

    if (includeSummaryFlags) {
      parameters = {
        ...parameters,
        IncludeRecovery: includeRecovery,
        IncludePayable: includePayable,
        IncludeCosting: 0,
        IncludeVehicle: 0
      };
    }

    return parameters;
  }

  private loginUserId(sessionData: any, fallback: string): string {
    return String(sessionData?.LoginUser?.Code || sessionData?.LoginUser?.Text || fallback || 'U1001');
  }

  private loginBranchRowId(sessionData: any, fallback: number): number {
    const rowId = Number(sessionData?.LoginBranch?.Code || fallback || 268436349);
    return Number.isFinite(rowId) && rowId > 0 ? rowId : 268436349;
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
      // RS order matches lgt_sp_finance_dashboard_getSummary:
      // 0=Billing, 1=Recovery, 2=Payable, 3=Costing, 4=KPI, 5=Vehicle,
      // 6=Charts, 7=TopLists, 8=Aging, 9=Notes, 10=AuthBranches, 11=SelectedBranches
      billingSummary: this.set(resultSets, 0)
        .map((row) => this.mapMetricCard(row))
        .filter((card) => card.id !== 'pending-bill-submission'),
      recoverySummary: this.set(resultSets, 1).map((row) => this.mapMetricCard(row)),
      payableSummary: this.set(resultSets, 2).map((row) => this.mapMetricCard(row)),
      costingSummary: this.set(resultSets, 3).map((row) => this.mapMetricCard(row)),
      kpiSummary: this.set(resultSets, 4).map((row) => this.mapMetricCard(row)),
      vehiclePerformanceSummary: this.set(resultSets, 5).map((row) => this.mapMetricCard(row)),
      chartsData: this.set(resultSets, 6).map((row) => this.mapChartPoint(row)),
      topLists: this.set(resultSets, 7).map((row) => this.mapTopListRow(row)),
      agingBuckets: this.set(resultSets, 8).map((row) => this.mapAgingBucket(row)),
      notes: this.set(resultSets, 9)
        .map((row) => this.text(row, 'Note'))
        .filter((note) => note.length > 0),
      authorizedBranches: this.set(resultSets, 10).map((row) => this.mapBranch(row)),
      selectedBranches: this.set(resultSets, 11).map((row) => this.mapBranch(row))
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

  private mapCustomerOption(row: StoredProcedureRow): FinanceCustomerOption {
    return {
      rowId: this.number(row, 'RowId'),
      name: this.text(row, 'Name')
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
      entityType: this.text(row, 'EntityType') || (this.text(row, 'GcNo') ? 'ToPayPaidPending' : ''),
      lrNo: this.text(row, 'LrNo') || this.text(row, 'GcNo'),
      fromBranch: this.text(row, 'FromBranch') || this.text(row, 'from_branch'),
      toBranch: this.text(row, 'ToBranch') || this.text(row, 'to_branch'),
      currentBranch: this.text(row, 'CurrentBranch') || this.text(row, 'currunt_branch'),
      billingBranch: this.text(row, 'BillingBranch'),
      consignor: this.text(row, 'Consignor') || this.text(row, 'consignor'),
      consignee: this.text(row, 'Consignee') || this.text(row, 'consignee'),
      billNo: this.text(row, 'BillNo'),
      tripNo: this.text(row, 'TripNo'),
      customer: this.text(row, 'Customer') || this.text(row, 'billing_party') || this.text(row, 'consignee'),
      vendor: this.text(row, 'Vendor'),
      branch: this.text(row, 'Branch'),
      amount: this.number(row, 'Amount') || this.number(row, 'lr_total_amount'),
      status: this.text(row, 'Status') || this.text(row, 'LRStatus') || this.text(row, 'lr_status'),
      pendingDays: this.number(row, 'PendingDays'),
      overdueDays: this.number(row, 'OverdueDays'),
      createdDate: this.nullableText(row, 'CreatedDate') || this.nullableText(row, 'lr_create_date'),
      submittedDate: this.nullableText(row, 'SubmittedDate'),
      podStatus: this.text(row, 'PodStatus'),
      vehicle: this.text(row, 'Vehicle'),
      route: this.text(row, 'Route'),
      paymentType: this.text(row, 'PaymentType') || this.text(row, 'pay_type'),
      billingStatus: this.text(row, 'BillingStatus'),
      lrType: this.text(row, 'LrType') || this.text(row, 'lr_type'),
      loadCategory: this.text(row, 'LoadCategory'),
      appBooking: this.text(row, 'AppBooking'),
      receiptMode: this.text(row, 'ReceiptMode'),
      challanType: this.text(row, 'ChallanType') || this.text(row, 'ChalType'),
      totalAmount: this.number(row, 'TotalAmount') || this.number(row, 'total_amount'),
      balanceAmount: this.number(row, 'BalanceAmount') || this.number(row, 'balance_amount'),
      receivedAmount: this.number(row, 'ReceivedAmount'),
      challanCustomerRowId: this.number(row, 'chal_for2bus_cust'),
      superBillingPartyRowId: this.number(row, 'SuperBillingPartyRowId') || this.number(row, 'superbillParty_rowid'),
      superBillingParty: this.text(row, 'SuperBillingParty') || this.text(row, 'superbillParty_Text'),
      challanCreatedByBranchName: this.text(row, 'Chal_createdby_branch_BRANCH_NAME'),
      code: this.number(row, 'Code'),
      referenceId: this.text(row, 'Referenceid') || this.text(row, 'ReferenceId'),
      referenceAmount: this.number(row, 'ReferenceAmount'),
      paydAmount: this.number(row, 'PaydAmount'),
      balance: this.number(row, 'Balance'),
      referenceDate: this.nullableText(row, 'referencedate'),
      voucherId: this.number(row, 'VoucherId'),
      voucherNo: this.text(row, 'VoucherNo'),
      amountTypeRowId: this.number(row, 'amt_type2app_elm'),
      amountType: this.text(row, 'AmountType'),
      partyRowId: this.number(row, 'party2Buscust'),
      parentReferenceRowId: this.number(row, 'parent_ref2Reference'),
      docType: this.text(row, 'DocType'),
      partyType: this.text(row, 'PartyType'),
      caseId: this.text(row, 'CaseId'),
      caseCreateDate: this.nullableText(row, 'CaseCreateDate') || this.nullableText(row, 'CreateDate'),
      creditPeriod: this.number(row, 'credit_period') || this.number(row, 'CreditPeriod'),
      challanCount: this.number(row, 'Challan_Count') || this.number(row, 'ChallanCount'),
      reserv2: this.text(row, 'reserv2') || this.text(row, 'Reserv2'),
      recoveryBranchRowId: this.number(row, 'bc_recoverybranch2branch') || this.number(row, 'RecoveryBranchRowId'),
      recoveryBranchName: this.text(row, 'district_name') || this.text(row, 'RecoveryBranchName'),
      dueDay: this.number(row, 'dueday') || this.number(row, 'DueDays'),
      billSubmissionDate: this.nullableText(row, 'BillSubmissionDate'),
      billSubmissionNo: this.text(row, 'BillSubmissionNo'),
      gcNo: this.text(row, 'GcNo'),
      lrCreateDate: this.nullableText(row, 'lr_create_date'),
      billingParty: this.text(row, 'billing_party'),
      billingStation: this.text(row, 'billing_station'),
      deliveryType: this.text(row, 'delivery_type'),
      payType: this.text(row, 'pay_type'),
      lrStatus: this.text(row, 'lr_status'),
      larNo: this.text(row, 'lar_no'),
      larDate: this.nullableText(row, 'lar_date'),
      lrTotalAmount: this.number(row, 'lr_total_amount'),
      drsNo: this.text(row, 'drsno'),
      drsDate: this.nullableText(row, 'drsdate'),
      setNo: this.text(row, 'setno'),
      setDate: this.nullableText(row, 'setdate'),
      lrStatusText: this.text(row, 'LRStatus')
    };
  }

  private set(resultSets: StoredProcedureResultSets, index: number): StoredProcedureRow[] {
    return resultSets[index] ?? [];
  }

  private text(row: StoredProcedureRow, key: string): string {
    const value = this.value(row, key);
    if (value === null || value === undefined || typeof value === 'object') {
      return '';
    }
    return String(value);
  }

  private nullableText(row: StoredProcedureRow, key: string): string | null {
    const value = this.text(row, key);
    return value.length === 0 ? null : value;
  }

  private number(row: StoredProcedureRow, key: string): number {
    const value = this.value(row, key);
    if (value === null || value === undefined || typeof value === 'object') {
      return 0;
    }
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

  private value(row: StoredProcedureRow, key: string): string | number | boolean | object | null | undefined {
    if (key in row) {
      return row[key];
    }

    const matchingKey = Object.keys(row).find((candidate) => candidate.toLowerCase() === key.toLowerCase());
    return matchingKey ? row[matchingKey] : undefined;
  }
}
