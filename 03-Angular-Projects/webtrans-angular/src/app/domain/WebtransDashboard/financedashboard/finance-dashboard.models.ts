export interface FinanceDashboardFilter {
  loginUserId: string;
  loginBranchRowId: number;
  branchRowIds: number[];
  customerSearch: string;
  customerRowId?: number | null;
}

export interface FinanceCustomerOption {
  rowId: number;
  name: string;
}

export interface BranchOption {
  rowId: number;
  code: string;
  name: string;
  isHomeBranch: boolean;
  isSelectable: boolean;
}

export interface FinanceDashboardResponse {
  businessDate: string;
  lastRefreshUtc: string;
  authorizedBranches: BranchOption[];
  selectedBranches: BranchOption[];
  billingSummary: FinanceMetricCard[];
  recoverySummary: FinanceMetricCard[];
  payableSummary: FinanceMetricCard[];
  costingSummary: FinanceMetricCard[];
  kpiSummary: FinanceMetricCard[];
  vehiclePerformanceSummary: FinanceMetricCard[];
  chartsData: FinanceChartPoint[];
  topLists: FinanceTopListRow[];
  agingBuckets: FinanceAgingBucket[];
  notes: string[];
}

export interface FinanceMetricCard {
  section: string;
  id: string;
  title: string;
  subtitle: string;
  primaryValue: number;
  secondaryValue: number;
  secondaryLabel: string;
  unit: 'currency' | 'decimal' | 'percent' | 'hours' | string;
  tone: 'good' | 'watch' | 'critical' | 'neutral' | string;
  trendPercent: number;
  drilldownType: string;
}

export interface FinanceChartPoint {
  chartId: string;
  label: string;
  series: string;
  amount: number;
  countValue: number;
  sortOrder: number;
}

export interface FinanceTopListRow {
  listId: string;
  rankNo: number;
  name: string;
  amount: number;
  countValue: number;
  auxiliaryAmount: number;
  auxiliaryLabel: string;
  tone: 'good' | 'watch' | 'critical' | 'neutral' | string;
  drilldownType: string;
}

export interface FinanceAgingBucket {
  bucket: string;
  receivableAmount: number;
  payableAmount: number;
  customerCount: number;
  vendorCount: number;
  sortOrder: number;
}

export interface FinanceDrilldownRow {
  rowId: number;
  entityType: string;
  lrNo: string;
  fromBranch: string;
  toBranch: string;
  currentBranch: string;
  billingBranch: string;
  consignor: string;
  consignee: string;
  billNo: string;
  tripNo: string;
  customer: string;
  vendor: string;
  branch: string;
  amount: number;
  status: string;
  pendingDays: number;
  overdueDays: number;
  createdDate: string | null;
  submittedDate: string | null;
  podStatus: string;
  vehicle: string;
  route: string;
  paymentType: string;
  billingStatus: string;
  lrType?: string;
  loadCategory?: string;
  appBooking?: string;
  receiptMode?: string;
  challanType?: string;
  totalAmount?: number;
  balanceAmount?: number;
  receivedAmount?: number;
  challanCustomerRowId?: number;
  superBillingPartyRowId?: number;
  superBillingParty?: string;
  challanCreatedByBranchName?: string;
  code?: number;
  referenceId?: string;
  referenceAmount?: number;
  paydAmount?: number;
  balance?: number;
  referenceDate?: string | null;
  voucherId?: number;
  voucherNo?: string;
  amountTypeRowId?: number;
  amountType?: string;
  partyRowId?: number;
  parentReferenceRowId?: number;
  docType?: string;
  partyType?: string;
  caseId?: string;
  caseCreateDate?: string | null;
  creditPeriod?: number;
  challanCount?: number;
  reserv2?: string;
  recoveryBranchRowId?: number;
  recoveryBranchName?: string;
  dueDay?: number;
  billSubmissionDate?: string | null;
  billSubmissionNo?: string;
  gcNo?: string;
  lrCreateDate?: string | null;
  billingParty?: string;
  billingStation?: string;
  deliveryType?: string;
  payType?: string;
  lrStatus?: string;
  larNo?: string;
  larDate?: string | null;
  lrTotalAmount?: number;
  drsNo?: string;
  drsDate?: string | null;
  setNo?: string;
  setDate?: string | null;
  lrStatusText?: string;
}
