import { Component, OnInit } from '@angular/core';
import {
  BranchPerformanceFilters,
  BranchPerformanceGroup,
  BranchPerformanceKpi,
  BranchPerformanceMetricKey,
  BranchPerformanceRow,
  BranchPerformanceTargetSummary
} from './branch-performance.models';
import { BranchPerformanceService } from './branch-performance.service';

interface MetricOption {
  key: BranchPerformanceMetricKey;
  label: string;
  format: 'number' | 'decimal' | 'amount';
}

type ChartSortKey = 'valueDesc' | 'valueAsc' | 'labelAsc' | 'labelDesc';
type MonthSortKey = ChartSortKey | 'monthAsc' | 'monthDesc';

type TextFilterKey =
  | 'fromControlingBranch'
  | 'fromBranch'
  | 'toControlingBranch'
  | 'toBranch'
  | 'consignor'
  | 'consignee'
  | 'payType'
  | 'lrType';

interface FilterOption {
  key: TextFilterKey;
  label: string;
  values: string[];
}

interface SortOption<T extends string> {
  key: T;
  label: string;
}

@Component({
  selector: 'app-branch-performance-dashboard',
  templateUrl: './branch-performance-dashboard.component.html',
  styleUrls: ['./branch-performance-dashboard.component.css']
})
export class BranchPerformanceDashboardComponent implements OnInit {
  loading = true;
  error = '';
  allRows: BranchPerformanceRow[] = [];
  rows: BranchPerformanceRow[] = [];
  kpis: BranchPerformanceKpi[] = [];
  targetSummary: BranchPerformanceTargetSummary = this.emptyTargetSummary();
  fromControlingBranchRows: BranchPerformanceGroup[] = [];
  fromBranchRows: BranchPerformanceGroup[] = [];
  toControlingBranchRows: BranchPerformanceGroup[] = [];
  toBranchRows: BranchPerformanceGroup[] = [];
  payTypeRows: BranchPerformanceGroup[] = [];
  monthRows: BranchPerformanceGroup[] = [];
  filterOptionGroups: FilterOption[] = [];
  loaded = false;

  readonly chartSortOptions: SortOption<ChartSortKey>[] = [
    { key: 'valueDesc', label: 'Value High-Low' },
    { key: 'valueAsc', label: 'Value Low-High' },
    { key: 'labelAsc', label: 'Name A-Z' },
    { key: 'labelDesc', label: 'Name Z-A' }
  ];

  readonly monthSortOptions: SortOption<MonthSortKey>[] = [
    { key: 'monthAsc', label: 'Month Old-New' },
    { key: 'monthDesc', label: 'Month New-Old' },
    { key: 'valueDesc', label: 'Value High-Low' },
    { key: 'valueAsc', label: 'Value Low-High' }
  ];

  readonly metricOptions: MetricOption[] = [
    { key: 'totalAmount', label: 'Total Amount', format: 'amount' },
    { key: 'recordCount', label: 'Total Record', format: 'number' },
    { key: 'totalQuantity', label: 'Total Quantity', format: 'number' },
    { key: 'totalWeight', label: 'Total Weight', format: 'number' },
    { key: 'ratePerQuantity', label: 'Rate Per Quantity', format: 'decimal' },
    { key: 'weightPerQuantity', label: 'Weight Per Qty', format: 'decimal' },
    { key: 'ratePerKg', label: 'Rate Per Kg', format: 'decimal' }
  ];

  chartSorts: {
    fromControlingBranch: ChartSortKey;
    fromBranch: ChartSortKey;
    toControlingBranch: ChartSortKey;
    toBranch: ChartSortKey;
    payType: ChartSortKey;
    month: MonthSortKey;
  } = {
    fromControlingBranch: 'valueDesc',
    fromBranch: 'valueDesc',
    toControlingBranch: 'valueDesc',
    toBranch: 'valueDesc',
    payType: 'valueDesc',
    month: 'monthAsc'
  };

  filters: BranchPerformanceFilters = {
    fromDate: this.inputDate(new Date(new Date().getFullYear(), new Date().getMonth(), 1)),
    toDate: this.inputDate(new Date()),
    fromControlingBranch: [],
    fromBranch: [],
    toControlingBranch: [],
    toBranch: [],
    consignor: [],
    consignee: [],
    payType: [],
    lrType: [],
    selectedMetric: 'totalAmount',
    toBranchMode: 'toBranch'
  };

  constructor(private readonly branchPerformanceService: BranchPerformanceService) {}

  ngOnInit(): void {
    this.filterOptionGroups = this.buildFilterOptions();
    this.kpis = this.buildKpis([]);
    this.loadRows();
  }

  loadRows(): void {
    this.loading = true;
    this.error = '';
    this.branchPerformanceService.getRows(this.filters.fromDate, this.filters.toDate).subscribe({
      next: (rows) => {
        this.allRows = rows;
        this.filterOptionGroups = this.buildFilterOptions();
        this.loaded = true;
        this.loading = false;
        this.applyFilters();
      },
      error: (error) => {
        this.allRows = [];
        this.rows = [];
        this.filterOptionGroups = this.buildFilterOptions();
        this.kpis = this.buildKpis([]);
        this.targetSummary = this.emptyTargetSummary();
        this.fromControlingBranchRows = [];
        this.fromBranchRows = [];
        this.toControlingBranchRows = [];
        this.toBranchRows = [];
        this.payTypeRows = [];
        this.monthRows = [];
        this.loaded = true;
        this.loading = false;
        this.error = this.errorMessage(error);
      }
    });
  }

  applyFilters(): void {
    this.rows = this.allRows.filter((row) => this.matchesFilters(row));
    this.kpis = this.buildKpis(this.rows);
    this.targetSummary = this.buildTargetSummary(this.rows);
    this.fromControlingBranchRows = this.groupRows(this.rows, 'fromControlingBranch', this.chartSorts.fromControlingBranch);
    this.fromBranchRows = this.groupRows(this.rows, 'fromBranch', this.chartSorts.fromBranch);
    this.toControlingBranchRows = this.groupRows(this.rows, 'toControlingBranch', this.chartSorts.toControlingBranch);
    this.toBranchRows = this.groupRows(this.rows, this.filters.toBranchMode, this.chartSorts.toBranch);
    this.payTypeRows = this.groupRows(this.rows, 'payType', this.chartSorts.payType);
    this.monthRows = this.groupRowsByMonth(this.rows);
  }

  resetFilters(): void {
    this.filters = {
      ...this.filters,
      fromControlingBranch: [],
      fromBranch: [],
      toControlingBranch: [],
      toBranch: [],
      consignor: [],
      consignee: [],
      payType: [],
      lrType: [],
      selectedMetric: 'totalAmount',
      toBranchMode: 'toBranch'
    };
    this.applyFilters();
  }

  getFilter(key: TextFilterKey): string[] {
    return this.filters[key];
  }

  setFilter(key: TextFilterKey, value: string[] | string): void {
    this.filters[key] = this.normalizeSelection(value);
    this.applyFilters();
  }

  clearFilter(key: TextFilterKey): void {
    this.filters[key] = [];
    this.applyFilters();
  }

  toggleChartFilter(key: TextFilterKey, value: string): void {
    const selectedValues = this.filters[key];
    this.filters[key] = this.isChartFilterSelected(key, value)
      ? selectedValues.filter((selectedValue) => !this.sameFilterValue(selectedValue, value))
      : [...selectedValues, value];
    this.applyFilters();
  }

  isChartFilterSelected(key: TextFilterKey, value: string): boolean {
    return this.filters[key].some((selectedValue) => this.sameFilterValue(selectedValue, value));
  }

  selectedMetric(): MetricOption {
    return this.metricOptions.find((metric) => metric.key === this.filters.selectedMetric) ?? this.metricOptions[0];
  }

  metricValue(row: BranchPerformanceGroup): number {
    return this.valueFromTotals(
      row.totalAmount,
      row.totalQuantity,
      row.totalWeight,
      row.recordCount,
      this.filters.selectedMetric
    );
  }

  maxMetricValue(rows: BranchPerformanceGroup[]): number {
    return Math.max(...rows.map((row) => this.metricValue(row)), 1);
  }

  barWidth(row: BranchPerformanceGroup, rows: BranchPerformanceGroup[]): number {
    return Math.max(4, (this.metricValue(row) / this.maxMetricValue(rows)) * 100);
  }

  payTypeGradient(): string {
    const total = this.payTypeRows.reduce((sum, row) => sum + Math.max(this.metricValue(row), 0), 0);
    if (total <= 0) {
      return 'conic-gradient(#d9f7ef 0 100%)';
    }

    const colors = ['#0aa1dd', '#38d28c', '#f8c630', '#f45b69', '#7c63ff', '#0e7490'];
    let cursor = 0;
    const parts = this.payTypeRows.map((row, index) => {
      const start = cursor;
      cursor += (Math.max(this.metricValue(row), 0) / total) * 100;
      return `${colors[index % colors.length]} ${start}% ${cursor}%`;
    });

    return `conic-gradient(${parts.join(', ')})`;
  }

  payTypeShare(row: BranchPerformanceGroup): number {
    const total = this.payTypeRows.reduce((sum, item) => sum + Math.max(this.metricValue(item), 0), 0);
    return total > 0 ? (Math.max(this.metricValue(row), 0) / total) * 100 : 0;
  }

  formatValue(value: number, format: 'number' | 'decimal' | 'amount' = this.selectedMetric().format): string {
    if (format === 'decimal') {
      return value.toLocaleString('en-IN', { maximumFractionDigits: 2 });
    }

    return value.toLocaleString('en-IN', { maximumFractionDigits: 0 });
  }

  formatPercent(value: number): string {
    return `${value.toLocaleString('en-IN', { maximumFractionDigits: 2 })}%`;
  }

  formatSignedPercent(value: number): string {
    const prefix = value > 0 ? '+' : '';
    return `${prefix}${this.formatPercent(value)}`;
  }

  targetProgressWidth(): number {
    return Math.min(Math.max(this.targetSummary.targetAchievementRate, 0), 100);
  }

  targetStatusLabel(): string {
    if (this.targetSummary.targetAmount <= 0) {
      return 'Target pending';
    }
    if (this.targetSummary.targetAchievementRate >= 100) {
      return 'Target achieved';
    }
    if (this.targetSummary.targetAchievementRate >= 75) {
      return 'On track';
    }
    return 'Needs focus';
  }

  targetStatusClass(): string {
    if (this.targetSummary.targetAmount <= 0) {
      return 'target-status pending';
    }
    if (this.targetSummary.targetAchievementRate >= 100) {
      return 'target-status achieved';
    }
    if (this.targetSummary.targetAchievementRate >= 75) {
      return 'target-status on-track';
    }
    return 'target-status behind';
  }

  targetVsPreviousPercent(): number {
    return this.targetSummary.previousMonthProgress > 0
      ? ((this.targetSummary.currentMonthProgress - this.targetSummary.previousMonthProgress) / this.targetSummary.previousMonthProgress) * 100
      : 0;
  }

  exportCsv(): void {
    const rows = [
      [
        'LrNo',
        'Lr Date',
        'From Controling Branch',
        'From Branch',
        'To Controling Branch',
        'To Branch',
        'Consignor',
        'Consignee',
        'PayType',
        'Lr_Type',
        'TotalQty',
        'TotalWeight',
        'TotalAmount'
      ],
      ...this.rows.map((row) => [
        row.lrNo,
        row.lrDate,
        row.fromControlingBranch,
        row.fromBranch,
        row.toControlingBranch,
        row.toBranch,
        row.consignor,
        row.consignee,
        row.payType,
        row.lrType,
        String(row.totalQuantity),
        String(row.totalWeight),
        String(row.totalAmount)
      ])
    ];
    this.downloadCsv('branch-performance-dashboard.csv', rows);
  }

  printDashboard(): void {
    window.print();
  }

  private buildFilterOptions(): FilterOption[] {
    return [
      { key: 'fromControlingBranch', label: 'From Controling Branch', values: this.uniqueValues('fromControlingBranch') },
      { key: 'fromBranch', label: 'From Branch', values: this.uniqueValues('fromBranch') },
      { key: 'toControlingBranch', label: 'To Controling Branch', values: this.uniqueValues('toControlingBranch') },
      { key: 'toBranch', label: 'To Branch', values: this.uniqueValues('toBranch') },
      { key: 'consignor', label: 'Consignor', values: this.uniqueValues('consignor') },
      { key: 'consignee', label: 'Consignee', values: this.uniqueValues('consignee') },
      { key: 'payType', label: 'PayType', values: this.uniqueValues('payType') },
      { key: 'lrType', label: 'Lr_Type', values: this.uniqueValues('lrType') }
    ];
  }

  private errorMessage(error: unknown): string {
    const status = (error as { status?: number })?.status;
    if (status === 0 || status === 504) {
      return 'Unable to reach the generic tools API. Please make sure LogisticsUI is running and /api is proxied to it.';
    }

    return 'Unable to load Branch Performance Dashboard data from Sp_TabluBranchPerformanceReport.';
  }

  private matchesFilters(row: BranchPerformanceRow): boolean {
    return this.matches(row.fromControlingBranch, this.filters.fromControlingBranch)
      && this.matches(row.fromBranch, this.filters.fromBranch)
      && this.matches(row.toControlingBranch, this.filters.toControlingBranch)
      && this.matches(row.toBranch, this.filters.toBranch)
      && this.matches(row.consignor, this.filters.consignor)
      && this.matches(row.consignee, this.filters.consignee)
      && this.matches(row.payType, this.filters.payType)
      && this.matches(row.lrType, this.filters.lrType);
  }

  private matches(value: string, selectedValues: string[]): boolean {
    if (selectedValues.length === 0) {
      return true;
    }

    const label = this.displayLabel(value);
    return selectedValues.some((selectedValue) => this.sameFilterValue(selectedValue, label));
  }

  private buildKpis(rows: BranchPerformanceRow[]): BranchPerformanceKpi[] {
    const totals = this.totals(rows);
    return [
      { title: 'Total Record', value: totals.recordCount, format: 'number', tone: 'green' },
      { title: 'Total Quantity', value: totals.totalQuantity, format: 'number', tone: 'blue' },
      { title: 'Total Weight', value: totals.totalWeight, format: 'number', tone: 'cyan' },
      { title: 'Total Amount', value: totals.totalAmount, format: 'amount', tone: 'blue' },
      {
        title: 'Rate Per Quantity',
        value: this.safeDivide(totals.totalAmount, totals.totalQuantity),
        format: 'decimal',
        tone: 'green'
      },
      {
        title: 'Weight Per Qty',
        value: this.safeDivide(totals.totalWeight, totals.totalQuantity),
        format: 'decimal',
        tone: 'cyan'
      },
      {
        title: 'Rate Per Kg',
        value: this.safeDivide(totals.totalAmount, totals.totalWeight),
        format: 'decimal',
        tone: 'violet'
      }
    ];
  }

  private buildTargetSummary(rows: BranchPerformanceRow[]): BranchPerformanceTargetSummary {
    const maxDate = rows
      .map((row) => this.dateTicks(row.lrDate))
      .filter((ticks) => ticks > 0)
      .sort((left, right) => right - left)[0];

    if (!maxDate) {
      return this.emptyTargetSummary();
    }

    const anchor = new Date(maxDate);
    const currentMonthProgress = this.amountForMonth(rows, anchor.getFullYear(), anchor.getMonth());
    const previous = new Date(anchor.getFullYear(), anchor.getMonth() - 1, 1);
    const previousMonthProgress = this.amountForMonth(rows, previous.getFullYear(), previous.getMonth());
    const targetMonth = new Date(anchor.getFullYear() - 1, anchor.getMonth(), 1);
    const targetAmount = this.amountForMonth(rows, targetMonth.getFullYear(), targetMonth.getMonth());
    const shortfallToTarget = Math.max(targetAmount - currentMonthProgress, 0);
    const targetAchievementRate = targetAmount > 0 ? (currentMonthProgress / targetAmount) * 100 : 0;
    const daysInMonth = new Date(anchor.getFullYear(), anchor.getMonth() + 1, 0).getDate();
    const remainingDays = Math.max(daysInMonth - anchor.getDate(), 1);

    return {
      targetAmount,
      currentMonthProgress,
      previousMonthProgress,
      shortfallToTarget,
      targetAchievementRate,
      remainingTargetRate: shortfallToTarget / remainingDays,
      previousMonthTotalAmount: previousMonthProgress
    };
  }

  private groupRows(
    rows: BranchPerformanceRow[],
    key: 'fromControlingBranch' | 'fromBranch' | 'toControlingBranch' | 'toBranch' | 'consignor' | 'consignee' | 'payType',
    sortKey: ChartSortKey
  ): BranchPerformanceGroup[] {
    const groups = new Map<string, BranchPerformanceRow[]>();
    for (const row of rows) {
      const label = this.displayLabel(String(row[key] || ''));
      groups.set(label, [...(groups.get(label) ?? []), row]);
    }

    return this.sortGroups(
      Array.from(groups.entries()).map(([label, groupRows]) => this.toGroup(label, groupRows)),
      sortKey
    );
  }

  private groupRowsByMonth(rows: BranchPerformanceRow[]): BranchPerformanceGroup[] {
    const groups = new Map<string, BranchPerformanceRow[]>();
    for (const row of rows) {
      const date = new Date(row.lrDate);
      if (Number.isNaN(date.getTime())) {
        continue;
      }

      const key = `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}`;
      groups.set(key, [...(groups.get(key) ?? []), row]);
    }

    const entries = Array.from(groups.entries());
    if (this.chartSorts.month === 'monthAsc' || this.chartSorts.month === 'monthDesc') {
      return entries
        .sort(([left], [right]) => this.chartSorts.month === 'monthAsc' ? left.localeCompare(right) : right.localeCompare(left))
        .map(([key, groupRows]) => this.toMonthGroup(key, groupRows));
    }

    return this.sortGroups(
      entries.map(([key, groupRows]) => this.toMonthGroup(key, groupRows)),
      this.chartSorts.month
    );
  }

  private toMonthGroup(key: string, groupRows: BranchPerformanceRow[]): BranchPerformanceGroup {
    const [year, month] = key.split('-').map(Number);
    return this.toGroup(new Date(year, month - 1, 1).toLocaleDateString('en-IN', {
      month: 'long',
      year: 'numeric'
    }), groupRows);
  }

  private sortGroups(groups: BranchPerformanceGroup[], sortKey: ChartSortKey): BranchPerformanceGroup[] {
    return [...groups].sort((left, right) => {
      const labelComparison = left.label.localeCompare(right.label);
      switch (sortKey) {
        case 'valueAsc':
          return this.metricValue(left) - this.metricValue(right) || labelComparison;
        case 'labelAsc':
          return labelComparison;
        case 'labelDesc':
          return right.label.localeCompare(left.label);
        case 'valueDesc':
        default:
          return this.metricValue(right) - this.metricValue(left) || labelComparison;
      }
    });
  }

  private toGroup(label: string, rows: BranchPerformanceRow[]): BranchPerformanceGroup {
    const totals = this.totals(rows);
    return {
      label,
      value: this.valueFromTotals(
        totals.totalAmount,
        totals.totalQuantity,
        totals.totalWeight,
        totals.recordCount,
        this.filters.selectedMetric
      ),
      totalAmount: totals.totalAmount,
      totalQuantity: totals.totalQuantity,
      totalWeight: totals.totalWeight,
      recordCount: totals.recordCount
    };
  }

  private totals(rows: BranchPerformanceRow[]): {
    totalAmount: number;
    totalQuantity: number;
    totalWeight: number;
    recordCount: number;
  } {
    return {
      totalAmount: rows.reduce((sum, row) => sum + row.totalAmount, 0),
      totalQuantity: rows.reduce((sum, row) => sum + row.totalQuantity, 0),
      totalWeight: rows.reduce((sum, row) => sum + row.totalWeight, 0),
      recordCount: new Set(rows.map((row) => row.lrNo).filter(Boolean)).size
    };
  }

  private valueFromTotals(
    totalAmount: number,
    totalQuantity: number,
    totalWeight: number,
    recordCount: number,
    metric: BranchPerformanceMetricKey
  ): number {
    switch (metric) {
      case 'recordCount':
        return recordCount;
      case 'totalQuantity':
        return totalQuantity;
      case 'totalWeight':
        return totalWeight;
      case 'ratePerQuantity':
        return this.safeDivide(totalAmount, totalQuantity);
      case 'weightPerQuantity':
        return this.safeDivide(totalWeight, totalQuantity);
      case 'ratePerKg':
        return this.safeDivide(totalAmount, totalWeight);
      case 'totalAmount':
      default:
        return totalAmount;
    }
  }

  private amountForMonth(rows: BranchPerformanceRow[], year: number, month: number): number {
    return rows
      .filter((row) => {
        const date = new Date(row.lrDate);
        return !Number.isNaN(date.getTime()) && date.getFullYear() === year && date.getMonth() === month;
      })
      .reduce((sum, row) => sum + row.totalAmount, 0);
  }

  private uniqueValues(key: keyof BranchPerformanceRow): string[] {
    return Array.from(new Set(this.allRows.map((row) => this.displayLabel(String(row[key] || '')))))
      .sort((left, right) => left.localeCompare(right))
      .slice(0, 80);
  }

  private normalizeSelection(value: string[] | string): string[] {
    const values = Array.isArray(value) ? value : [value];
    return values.map((item) => String(item || '').trim()).filter(Boolean);
  }

  private sameFilterValue(left: string, right: string): boolean {
    return left.trim().toLowerCase() === right.trim().toLowerCase();
  }

  private displayLabel(value: string): string {
    return value.trim() || 'Blank';
  }

  private safeDivide(numerator: number, denominator: number): number {
    return denominator === 0 ? 0 : numerator / denominator;
  }

  private dateTicks(value: string): number {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? 0 : parsed.getTime();
  }

  private inputDate(date: Date): string {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  private emptyTargetSummary(): BranchPerformanceTargetSummary {
    return {
      targetAmount: 0,
      currentMonthProgress: 0,
      previousMonthProgress: 0,
      shortfallToTarget: 0,
      targetAchievementRate: 0,
      remainingTargetRate: 0,
      previousMonthTotalAmount: 0
    };
  }

  private downloadCsv(filename: string, rows: string[][]): void {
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
}
