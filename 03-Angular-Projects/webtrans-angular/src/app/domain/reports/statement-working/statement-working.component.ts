import { Component, OnInit } from '@angular/core';
import { ActivatedRoute } from '@angular/router';

interface StatementRow {
  key: string;
  label: string;
  kind: 'section' | 'input' | 'total' | 'formula';
  formula?: string;
}

interface SavedWorksheet {
  companyName: string;
  period: string;
  amounts: { [key: string]: number };
}

@Component({
  selector: 'app-statement-working',
  templateUrl: './statement-working.component.html',
  styleUrls: ['./statement-working.component.css']
})
export class StatementWorkingComponent implements OnInit {
  statementType = 'cash-flow';
  title = 'Cash Flow';
  description = 'Indirect-method working sheet for operating, investing and financing cash movements.';
  companyName = '';
  period = '';
  amounts: { [key: string]: number } = {};
  rows: StatementRow[] = [];
  saveMessage = '';
  readonly storageKeyPrefix = 'webtrans.statement-working.';

  constructor(private activatedRoute: ActivatedRoute) {}

  ngOnInit(): void {
    this.statementType = this.activatedRoute.snapshot.data['statementType'] === 'fund-flow'
      ? 'fund-flow'
      : 'cash-flow';
    this.configureWorksheet();
    this.loadWorksheet();
  }

  get storageKey(): string {
    return this.storageKeyPrefix + this.statementType;
  }

  get isFundFlow(): boolean {
    return this.statementType === 'fund-flow';
  }

  get headlineAmount(): number {
    return this.isFundFlow ? this.value('workingCapitalIncrease') : this.value('closingCash');
  }

  get headlineLabel(): string {
    return this.isFundFlow ? 'Increase in working capital' : 'Closing cash and cash equivalents';
  }

  configureWorksheet(): void {
    if (this.isFundFlow) {
      this.title = 'Fund Flow';
      this.description = 'Management working sheet showing sources, applications and the movement in working capital.';
      this.rows = [
        { key: 'sources', label: 'SOURCES OF FUNDS', kind: 'section' },
        { key: 'fundsFromOperations', label: 'Funds from operations', kind: 'input' },
        { key: 'capitalIssued', label: 'Share capital issued', kind: 'input' },
        { key: 'longTermBorrowings', label: 'Long-term borrowings raised', kind: 'input' },
        { key: 'assetDisposals', label: 'Sale of fixed assets / investments', kind: 'input' },
        { key: 'otherSources', label: 'Other sources', kind: 'input' },
        { key: 'totalSources', label: 'Total sources of funds', kind: 'total', formula: 'totalSources' },
        { key: 'applications', label: 'APPLICATIONS OF FUNDS', kind: 'section' },
        { key: 'fixedAssetPurchases', label: 'Purchase of fixed assets', kind: 'input' },
        { key: 'investmentsMade', label: 'Investments made', kind: 'input' },
        { key: 'longTermLoans', label: 'Long-term loans / advances', kind: 'input' },
        { key: 'borrowingsRepaid', label: 'Long-term borrowings repaid', kind: 'input' },
        { key: 'dividendsAndTax', label: 'Dividends and tax paid', kind: 'input' },
        { key: 'otherApplications', label: 'Other applications', kind: 'input' },
        { key: 'totalApplications', label: 'Total applications of funds', kind: 'total', formula: 'totalApplications' },
        { key: 'workingCapitalIncrease', label: 'Increase / (decrease) in working capital', kind: 'total', formula: 'workingCapitalIncrease' },
        { key: 'workingCapital', label: 'WORKING CAPITAL RECONCILIATION', kind: 'section' },
        { key: 'openingCurrentAssets', label: 'Opening current assets', kind: 'input' },
        { key: 'openingCurrentLiabilities', label: 'Opening current liabilities', kind: 'input' },
        { key: 'openingWorkingCapital', label: 'Opening working capital', kind: 'formula', formula: 'openingWorkingCapital' },
        { key: 'closingCurrentAssets', label: 'Closing current assets', kind: 'input' },
        { key: 'closingCurrentLiabilities', label: 'Closing current liabilities', kind: 'input' },
        { key: 'closingWorkingCapital', label: 'Closing working capital', kind: 'formula', formula: 'closingWorkingCapital' },
        { key: 'scheduleWorkingCapitalIncrease', label: 'Increase / (decrease) per working capital schedule', kind: 'formula', formula: 'scheduleWorkingCapitalIncrease' },
        { key: 'reconciliationDifference', label: 'Reconciliation difference', kind: 'total', formula: 'reconciliationDifference' }
      ];
      return;
    }

    this.title = 'Cash Flow';
    this.description = 'Indirect-method working sheet for operating, investing and financing cash movements.';
    this.rows = [
      { key: 'operating', label: 'CASH FLOWS FROM OPERATING ACTIVITIES', kind: 'section' },
      { key: 'profitBeforeTax', label: 'Profit / (loss) before tax', kind: 'input' },
      { key: 'depreciation', label: 'Depreciation and amortisation', kind: 'input' },
      { key: 'financeCosts', label: 'Finance costs', kind: 'input' },
      { key: 'interestIncome', label: 'Interest income', kind: 'input' },
      { key: 'gainOnDisposal', label: 'Gain / (loss) on disposal of assets', kind: 'input' },
      { key: 'otherNonCash', label: 'Other non-cash adjustments', kind: 'input' },
      { key: 'receivablesChange', label: 'Change in trade receivables', kind: 'input' },
      { key: 'inventoryChange', label: 'Change in inventories', kind: 'input' },
      { key: 'otherCurrentAssetsChange', label: 'Change in other current assets', kind: 'input' },
      { key: 'payablesChange', label: 'Change in trade payables', kind: 'input' },
      { key: 'otherCurrentLiabilitiesChange', label: 'Change in other current liabilities', kind: 'input' },
      { key: 'cashGenerated', label: 'Cash generated from operations', kind: 'total', formula: 'cashGenerated' },
      { key: 'taxPaid', label: 'Income tax paid', kind: 'input' },
      { key: 'netOperatingCash', label: 'Net cash from / (used in) operating activities', kind: 'total', formula: 'netOperatingCash' },
      { key: 'investing', label: 'CASH FLOWS FROM INVESTING ACTIVITIES', kind: 'section' },
      { key: 'fixedAssetPurchase', label: 'Purchase of property, plant and equipment', kind: 'input' },
      { key: 'assetSaleProceeds', label: 'Proceeds from sale of assets', kind: 'input' },
      { key: 'investmentPurchase', label: 'Purchase of investments', kind: 'input' },
      { key: 'investmentSale', label: 'Proceeds from sale / maturity of investments', kind: 'input' },
      { key: 'interestReceived', label: 'Interest received', kind: 'input' },
      { key: 'netInvestingCash', label: 'Net cash from / (used in) investing activities', kind: 'total', formula: 'netInvestingCash' },
      { key: 'financing', label: 'CASH FLOWS FROM FINANCING ACTIVITIES', kind: 'section' },
      { key: 'capitalProceeds', label: 'Proceeds from share capital', kind: 'input' },
      { key: 'borrowingsRaised', label: 'Proceeds from borrowings', kind: 'input' },
      { key: 'borrowingsRepaid', label: 'Repayment of borrowings', kind: 'input' },
      { key: 'dividendsPaid', label: 'Dividends paid', kind: 'input' },
      { key: 'financeCostsPaid', label: 'Finance costs paid', kind: 'input' },
      { key: 'netFinancingCash', label: 'Net cash from / (used in) financing activities', kind: 'total', formula: 'netFinancingCash' },
      { key: 'netChange', label: 'Net increase / (decrease) in cash', kind: 'total', formula: 'netChange' },
      { key: 'openingCash', label: 'Opening cash and cash equivalents', kind: 'input' },
      { key: 'closingCash', label: 'Closing cash and cash equivalents', kind: 'total', formula: 'closingCash' }
    ];
  }

  value(key: string): number {
    switch (key) {
      case 'totalSources':
        return this.sum(['fundsFromOperations', 'capitalIssued', 'longTermBorrowings', 'assetDisposals', 'otherSources']);
      case 'totalApplications':
        return this.sum(['fixedAssetPurchases', 'investmentsMade', 'longTermLoans', 'borrowingsRepaid', 'dividendsAndTax', 'otherApplications']);
      case 'workingCapitalIncrease':
        return this.value('totalSources') - this.value('totalApplications');
      case 'openingWorkingCapital':
        return this.value('openingCurrentAssets') - this.value('openingCurrentLiabilities');
      case 'closingWorkingCapital':
        return this.value('closingCurrentAssets') - this.value('closingCurrentLiabilities');
      case 'scheduleWorkingCapitalIncrease':
        return this.value('closingWorkingCapital') - this.value('openingWorkingCapital');
      case 'reconciliationDifference':
        return this.value('workingCapitalIncrease') - this.value('scheduleWorkingCapitalIncrease');
      case 'cashGenerated':
        return this.sum(['profitBeforeTax', 'depreciation', 'financeCosts', 'interestIncome', 'gainOnDisposal',
          'otherNonCash', 'receivablesChange', 'inventoryChange', 'otherCurrentAssetsChange',
          'payablesChange', 'otherCurrentLiabilitiesChange']);
      case 'netOperatingCash':
        return this.value('cashGenerated') + this.value('taxPaid');
      case 'netInvestingCash':
        return this.sum(['fixedAssetPurchase', 'assetSaleProceeds', 'investmentPurchase', 'investmentSale', 'interestReceived']);
      case 'netFinancingCash':
        return this.sum(['capitalProceeds', 'borrowingsRaised', 'borrowingsRepaid', 'dividendsPaid', 'financeCostsPaid']);
      case 'netChange':
        return this.value('netOperatingCash') + this.value('netInvestingCash') + this.value('netFinancingCash');
      case 'closingCash':
        return this.value('openingCash') + this.value('netChange');
      default:
        return this.amounts[key] || 0;
    }
  }

  onAmountChange(key: string, value: string | number): void {
    const parsedAmount = Number(value);
    this.amounts[key] = Number.isFinite(parsedAmount) ? parsedAmount : 0;
    this.saveWorksheet();
  }

  saveWorksheet(): void {
    try {
      const worksheet: SavedWorksheet = {
        companyName: this.companyName,
        period: this.period,
        amounts: this.amounts
      };
      window.localStorage.setItem(this.storageKey, JSON.stringify(worksheet));
      this.saveMessage = 'Saved in this browser';
    } catch (error) {
      this.saveMessage = 'Unable to save in this browser. Check browser storage settings.';
      console.error('Statement worksheet local save failed.', error);
    }
  }

  loadWorksheet(): void {
    try {
      const saved = window.localStorage.getItem(this.storageKey);
      if (!saved) {
        return;
      }
      const worksheet = JSON.parse(saved) as SavedWorksheet;
      this.companyName = worksheet.companyName || '';
      this.period = worksheet.period || '';
      this.amounts = worksheet.amounts || {};
      this.saveMessage = 'Loaded saved worksheet from this browser';
    } catch (error) {
      this.saveMessage = 'Saved worksheet could not be read. Use Clear worksheet to start again.';
      console.error('Statement worksheet local load failed.', error);
    }
  }

  clearWorksheet(): void {
    if (!window.confirm('Clear this worksheet and remove its saved values from this browser?')) {
      return;
    }
    try {
      window.localStorage.removeItem(this.storageKey);
      this.companyName = '';
      this.period = '';
      this.amounts = {};
      this.saveMessage = 'Worksheet cleared';
    } catch (error) {
      this.saveMessage = 'Unable to clear saved worksheet from this browser.';
      console.error('Statement worksheet local clear failed.', error);
    }
  }

  printWorksheet(): void {
    window.print();
  }

  exportCsv(): void {
    const lines = [
      [this.title, this.companyName, this.period].map(value => this.csvCell(value)).join(','),
      ['Particulars', 'Amount'].join(',')
    ];
    this.rows.forEach(row => {
      if (row.kind !== 'section') {
        lines.push([row.label, this.value(row.key).toFixed(2)].map(value => this.csvCell(value)).join(','));
      }
    });
    const blob = new Blob(['\ufeff' + lines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    link.href = URL.createObjectURL(blob);
    link.download = this.statementType + '-working.csv';
    link.click();
    URL.revokeObjectURL(link.href);
  }

  private sum(keys: string[]): number {
    return keys.reduce((total, key) => total + (Number(this.amounts[key]) || 0), 0);
  }

  private csvCell(value: string | number): string {
    return '"' + String(value).replace(/"/g, '""') + '"';
  }
}
