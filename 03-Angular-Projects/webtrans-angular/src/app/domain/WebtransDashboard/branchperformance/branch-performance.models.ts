export type BranchPerformanceMetricKey =
  | 'recordCount'
  | 'totalQuantity'
  | 'totalWeight'
  | 'totalAmount'
  | 'ratePerQuantity'
  | 'weightPerQuantity'
  | 'ratePerKg';

export interface BranchPerformanceRow {
  lrNo: string;
  lrDate: string;
  fromBranch: string;
  toBranch: string;
  fromControlingBranch: string;
  toControlingBranch: string;
  consignor: string;
  consignee: string;
  payType: string;
  lrType: string;
  lrStatus: string;
  companyName: string;
  department: string;
  billingBranch: string;
  billingParty: string;
  totalQuantity: number;
  totalWeight: number;
  totalAmount: number;
  invoiceValue: number;
}

export interface BranchPerformanceFilters {
  fromDate: string;
  toDate: string;
  fromControlingBranch: string[];
  fromBranch: string[];
  toControlingBranch: string[];
  toBranch: string[];
  consignor: string[];
  consignee: string[];
  payType: string[];
  lrType: string[];
  selectedMetric: BranchPerformanceMetricKey;
  toBranchMode: 'toBranch' | 'consignor' | 'consignee';
}

export interface BranchPerformanceKpi {
  title: string;
  value: number;
  format: 'number' | 'decimal' | 'amount';
  tone: 'green' | 'blue' | 'cyan' | 'violet';
}

export interface BranchPerformanceGroup {
  label: string;
  value: number;
  totalAmount: number;
  totalQuantity: number;
  totalWeight: number;
  recordCount: number;
}

export interface BranchPerformanceTargetSummary {
  targetAmount: number;
  currentMonthProgress: number;
  previousMonthProgress: number;
  shortfallToTarget: number;
  targetAchievementRate: number;
  remainingTargetRate: number;
  previousMonthTotalAmount: number;
}
