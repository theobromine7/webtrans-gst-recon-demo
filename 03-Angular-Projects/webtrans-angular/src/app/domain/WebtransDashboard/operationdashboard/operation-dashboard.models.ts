export interface BranchDashboardFilter {
  loginUserId: string;
  loginBranchRowId: number;
  controllingBranchRowId: number | null;
  branchRowIds: number[];
  fromDate: string;
  toDate: string;
  customer: string;
  billingParty: string;
  status: string;
  agingBucket: string;
  search: string;
}

export interface BranchDrilldownRequest {
  drilldownType: string;
  stockStatus?: string;
  paymentType?: string;
  deliveryTypeGroup?: string;
  branchRowId?: number;
  agingBucket?: string;
  pageNumber?: number;
  pageSize?: number;
  exportAll?: boolean;
}

export interface BranchOption {
  rowId: number;
  code: string;
  name: string;
  isHomeBranch: boolean;
  isSelectable: boolean;
  isControllingBranch: boolean;
  controllingBranchRowId: number;
}

export interface BranchDashboardResponse {
  businessDate: string;
  lastRefreshUtc: string;
  authorizedBranches: BranchOption[];
  selectedBranches: BranchOption[];
  kpis: DashboardKpi[];
  godownStock: GodownStockRow[];
  aging: AgingBucketMetric[];
  trends: TrendMetric[];
  arrivals: ArrivalForecastRow[];
  parkedManifests: ParkedManifestRow[];
  hubOperations: OperationTile[];
  lastMileOperations: OperationTile[];
  podOperations: OperationTile[];
  billingReadiness: OperationTile[];
  alerts: OperationalAlert[];
  leaderboards: LeaderboardGroup[];
}

export interface DashboardKpi {
  id: string;
  title: string;
  subtitle: string;
  count: number;
  weight: number;
  packages: number;
  changePercent: number;
  trend: string;
  tone: 'good' | 'watch' | 'critical' | 'neutral';
  drilldownType: string;
}

export interface GodownStockRow {
  branchRowId: number;
  branchCode: string;
  branchName: string;
  status: 'Booking' | 'Crossing' | 'Unloaded' | 'Returned';
  paymentType: 'Paid' | 'Topay' | 'TBB';
  lrCount: number;
  weight: number;
  quantity: number;
  amount: number;
}

export interface AgingBucketMetric {
  bucket: string;
  bookingStock: number;
  crossingStock: number;
  unloadedStock: number;
  returnedStock: number;
  totalStock: number;
  arrivalPending: number;
  deliveryPending: number;
  podPending: number;
  billingPending: number;
  hubConnectionPending: number;
}

export interface TrendMetric {
  businessDate: string;
  dateLabel: string;
  lrCount: number;
  weight: number;
  packages: number;
}

export interface ArrivalForecastRow {
  rowId: number;
  gdmRowId: number;
  gdmNo: string;
  lhsRowId: number;
  lhsNo: string;
  manifestNo: string;
  vehicleNo: string;
  vehicleType: string;
  capacity: number;
  originBranch: string;
  destinationBranch: string;
  currentBranch: string;
  eta: string;
  delayStatus: string;
  gdmIds: string;
  lrCount: number;
  weight: number;
  packages: number;
  unloadSpace: number;
  currentLoad: number;
}

export interface ParkedManifestRow {
  rowId: number;
  manifestId: string;
  manifestDate: string;
  vehicleNo: string;
  vehicleType: string;
  capacity: number;
  driverName: string;
  driverMobile: string;
  fromBranch: string;
  toBranch: string;
  currentBranch: string;
  gdmIds: string;
  lrCount: number;
  weight: number;
  packages: number;
  unloadSpace: number;
  currentLoad: number;
  currentStatus: string;
  parkedSince: string;
  aging: string;
  priority: 'Green' | 'Amber' | 'Red';
}

export interface OperationTile {
  label: string;
  count: number;
  weight: number;
  packages: number;
  tone: 'good' | 'watch' | 'critical' | 'neutral';
  drilldownType: string;
}

export interface OperationalAlert {
  severity: 'Critical' | 'Warning' | 'Info';
  title: string;
  message: string;
  count: number;
  ageLabel: string;
  drilldownType: string;
}

export interface LeaderboardGroup {
  title: string;
  rows: LeaderboardRow[];
}

export interface LeaderboardRow {
  name: string;
  lrCount: number;
  revenue: number;
  weight: number;
  tone: 'good' | 'watch' | 'critical' | 'neutral';
}

export interface LrDetailRow {
  rowId: number;
  lrNo: string;
  lrDate: string;
  billNo: string;
  billDate: string;
  customer: string;
  consignor: string;
  consignee: string;
  billingParty: string;
  origin: string;
  destination: string;
  currentBranch: string;
  currentStatus: string;
  currentMilestone: string;
  paymentType: string;
  collectionType: string;
  deliveryType: string;
  manifestNo: string;
  gdmDate: string;
  gdmToBranch: string;
  drsNo: string;
  drsDate: string;
  arrivalStatus: string;
  deliveryStatus: string;
  deliveryDate: string;
  podStatus: string;
  billingStatus: string;
  weight: number;
  packages: number;
  aging: string;
  slaStatus: string;
  totalRecords?: number;
}

export type TrendMetricKey = 'lrCount' | 'weight' | 'packages';
