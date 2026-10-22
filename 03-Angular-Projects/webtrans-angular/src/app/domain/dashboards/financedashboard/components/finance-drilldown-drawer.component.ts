import { Component, EventEmitter, Input, Output } from '@angular/core';
import { FinanceDrilldownRow } from '../finance-dashboard.models';

@Component({
  selector: 'app-finance-drilldown-drawer',
  template: `
    <div class="drawer-backdrop" *ngIf="open" (click)="closed.emit()"></div>
    <aside class="drawer" *ngIf="open">
      <header>
        <div>
          <span>Finance drill-down</span>
          <h2>{{ title }}</h2>
          <small>{{ loading ? 'Loading records...' : displayedRowsMessage() }}</small>
        </div>
        <div class="drawer-actions">
          <button type="button" (click)="exportRequested.emit()" [disabled]="loading || rows.length === 0">Export CSV</button>
          <button type="button" class="close" (click)="closed.emit()" aria-label="Close drilldown">Close</button>
        </div>
      </header>

      <div class="unbilled-wrap" *ngIf="useLrDetailLayout(); else standardTable">
        <div *ngIf="loading" class="loading-row">Loading LR records...</div>
        <div *ngIf="!loading && rows.length === 0" class="loading-row">No LR records found for this selection.</div>

        <article class="unbilled-row" [class.without-billing]="!showBillingBranchPanel()" [class.with-challan]="showChallanPanel()" *ngFor="let row of visibleRows()">
          <section class="lr-panel">
            <span class="eyebrow">LR</span>
            <a *ngIf="row.lrNo && documentHref(row, 'lr') as lrHref; else noUnbilledLr" data-document-type="lr" [href]="lrHref" target="_blank" rel="noopener" (click)="navigateDocument($event, row, 'lr')">{{ row.lrNo }}</a>
            <ng-template #noUnbilledLr><strong>{{ row.lrNo || '-' }}</strong></ng-template>
            <small>{{ row.createdDate ? (row.createdDate | date:'dd MMM yyyy') : '-' }}</small>
            <small class="lr-amount">INR {{ row.amount | number:'1.0-0' }}</small>
          </section>

          <section class="challan-panel" *ngIf="showChallanPanel()">
            <span class="eyebrow">Challan</span>
            <strong>{{ row.billNo || '-' }}</strong>
          </section>

          <section class="status-panel">
            <span class="status-chip ops">
              <i>Status</i>
              <b [class.is-critical]="criticalStatus(row.status)">{{ row.status || '-' }}</b>
            </span>
            <span class="status-chip pod">
              <i>POD</i>
              <strong class="pod-pill" [class.uploaded]="podUploaded(row)">{{ row.podStatus || '-' }}</strong>
            </span>
          </section>

          <section class="customer-panel">
            <span class="eyebrow">Billing customer</span>
            <strong>{{ row.customer || '-' }}</strong>
          </section>

          <section class="party-panel">
            <div>
              <span class="eyebrow">Consignor</span>
              <strong>{{ row.consignor || '-' }}</strong>
            </div>
            <div>
              <span class="eyebrow">Consignee</span>
              <strong>{{ row.consignee || '-' }}</strong>
            </div>
          </section>

          <section class="branch-flow">
            <div>
              <span>From</span>
              <strong>{{ row.fromBranch || row.branch || '-' }}</strong>
            </div>
            <div>
              <span>To</span>
              <strong>{{ row.toBranch || '-' }}</strong>
            </div>
            <div>
              <span>Current</span>
              <strong>{{ row.currentBranch || '-' }}</strong>
            </div>
          </section>

          <section class="billing-panel" *ngIf="showBillingBranchPanel()">
            <span class="eyebrow">Billing branch</span>
            <strong>{{ row.billingBranch || '-' }}</strong>
          </section>
        </article>
      </div>

      <ng-template #standardTable>
      <div class="record-wrap">
        <div *ngIf="loading" class="loading-row">Loading drill-down records...</div>
        <div *ngIf="!loading && rows.length === 0" class="loading-row">No records found for this selection.</div>

        <article class="record-card" *ngFor="let row of visibleRows()">
          <section class="record-id-panel">
            <span class="eyebrow">{{ row.entityType || 'Record' }}</span>
            <ng-container [ngSwitch]="row.entityType">
              <a *ngSwitchCase="'LR'" data-document-type="lr" [href]="documentHref(row, 'lr')" target="_blank" rel="noopener" (click)="navigateDocument($event, row, 'lr')">{{ row.lrNo || primaryTitle(row) }}</a>
              <a *ngSwitchCase="'Bill'" data-document-type="bill" [href]="documentHref(row, 'bill')" target="_blank" rel="noopener">{{ row.billNo || primaryTitle(row) }}</a>
              <a *ngSwitchCase="'Trip'" data-document-type="trip" [href]="documentHref(row, 'trip')" target="_blank" rel="noopener">{{ row.tripNo || primaryTitle(row) }}</a>
              <strong *ngSwitchDefault>{{ primaryTitle(row) }}</strong>
            </ng-container>
            <small>{{ row.createdDate ? (row.createdDate | date:'dd MMM yyyy') : '-' }}</small>
          </section>

          <section class="record-status-panel">
            <span class="amount-label">Amount</span>
            <strong>{{ row.amount | number:'1.2-2' }}</strong>
            <span class="status-chip ops">
              <i>Status</i>
              <b [class.is-critical]="criticalStatus(row.status)">{{ row.status || '-' }}</b>
            </span>
            <span class="status-chip pod" *ngIf="row.entityType === 'LR'">
              <i>POD</i>
              <span class="pod-pill" [class.uploaded]="podUploaded(row)">{{ row.podStatus || '-' }}</span>
            </span>
          </section>

          <section class="record-party-panel">
            <div *ngIf="row.customer">
              <span class="eyebrow">Customer</span>
              <strong>{{ row.customer }}</strong>
            </div>
            <div *ngIf="row.vendor">
              <span class="eyebrow">Vendor</span>
              <strong>{{ row.vendor }}</strong>
            </div>
            <div *ngIf="row.consignor">
              <span class="eyebrow">Consignor</span>
              <strong>{{ row.consignor }}</strong>
            </div>
            <div *ngIf="row.consignee">
              <span class="eyebrow">Consignee</span>
              <strong>{{ row.consignee }}</strong>
            </div>
            <div *ngIf="!row.customer && !row.vendor && !row.consignor && !row.consignee">
              <span class="eyebrow">Name</span>
              <strong>{{ primaryTitle(row) }}</strong>
            </div>
          </section>

          <section class="record-location-panel">
            <div *ngIf="row.branch">
              <span>Branch</span>
              <strong>{{ row.branch }}</strong>
            </div>
            <div *ngIf="row.vehicle">
              <span>Vehicle</span>
              <strong>{{ row.vehicle }}</strong>
            </div>
            <div *ngIf="row.route">
              <span>Route</span>
              <strong>{{ row.route }}</strong>
            </div>
            <div *ngIf="!row.branch && !row.vehicle && !row.route">
              <span>Scope</span>
              <strong>{{ row.entityType || '-' }}</strong>
            </div>
          </section>

          <section class="record-meta-panel">
            <span *ngIf="row.billNo"><i>Bill</i>{{ row.billNo }}</span>
            <span *ngIf="row.tripNo"><i>Trip</i>{{ row.tripNo }}</span>
            <span *ngIf="row.paymentType"><i>Payment</i>{{ row.paymentType }}</span>
            <span *ngIf="row.billingStatus"><i>Billing</i>{{ row.billingStatus }}</span>
            <span><i>Pending</i>{{ row.pendingDays | number }} d</span>
            <span><i>Overdue</i>{{ row.overdueDays | number }} d</span>
            <span *ngIf="row.submittedDate"><i>Submitted</i>{{ row.submittedDate | date:'dd MMM yyyy' }}</span>
          </section>
        </article>
      </div>
      </ng-template>
    </aside>
  `,
  styles: [`
    .drawer-backdrop{position:fixed;inset:0;z-index:2000;background:rgba(2,66,130,.48);backdrop-filter:blur(2px)}.drawer{position:fixed;top:0;right:0;bottom:0;z-index:2001;display:grid;grid-template-rows:auto minmax(0,1fr);width:min(1240px,96vw);background:#fff;box-shadow:-24px 0 70px rgba(0,103,217,.28)}header{display:flex;justify-content:space-between;gap:14px;align-items:flex-start;padding:14px 16px;border-bottom:1px solid var(--ops-border,#d3e4f8);background:var(--ops-primary,#0067d9);color:#fff}header span{color:#eaf4ff;font-size:11px;font-weight:900;text-transform:uppercase}h2{margin:2px 0;color:#fff;font-size:21px;line-height:1.15;letter-spacing:0}small{color:#eaf4ff;font-weight:800}.drawer-actions{display:flex;gap:8px}button{min-height:34px;padding:0 12px;border:1px solid var(--ops-accent,#07dae7);border-radius:8px;background:rgba(255,255,255,.2);color:#fff;font-weight:900;cursor:pointer}.close{border-color:rgba(255,255,255,.32);background:rgba(255,255,255,.12);color:#fff}button:disabled{cursor:not-allowed;opacity:.58}a{color:var(--ops-primary,#0067d9);font-weight:900;text-decoration:underline;text-underline-offset:3px}a:hover{color:var(--ops-primary-dark,#024282)}.loading-row{display:grid;place-items:center;min-height:160px;color:var(--ops-muted,#5c6670);font-weight:900;text-align:center}b{display:inline-flex;padding:4px 8px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9)}.is-critical{background:var(--ops-danger-soft,#fff1f2);color:var(--ops-danger-dark,#be123c)}.unbilled-wrap,.record-wrap{overflow:auto;background:#f7fbff;padding:12px;display:grid;gap:10px;align-content:start}.unbilled-row,.record-card{display:grid;gap:10px;align-items:stretch;padding:10px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;box-shadow:0 10px 28px rgba(0,103,217,.08)}.unbilled-row{grid-template-columns:142px 178px minmax(190px,.9fr) minmax(220px,1.1fr) minmax(330px,1.45fr) minmax(150px,.75fr)}.unbilled-row.without-billing{grid-template-columns:142px 178px minmax(190px,.9fr) minmax(220px,1.1fr) minmax(360px,1.7fr)}.unbilled-row.with-challan{grid-template-columns:132px 122px 150px minmax(170px,.8fr) minmax(200px,.95fr) minmax(290px,1.3fr) minmax(130px,.65fr)}.record-card{grid-template-columns:150px 160px minmax(220px,1fr) minmax(260px,1.15fr);grid-template-areas:"id status party location" "meta meta meta meta"}.unbilled-row section,.record-card section{min-width:0}.lr-panel,.challan-panel,.customer-panel,.billing-panel,.party-panel,.record-id-panel,.record-status-panel,.record-party-panel,.record-location-panel{display:grid;align-content:center;gap:4px}.record-id-panel{grid-area:id}.record-status-panel{grid-area:status}.record-party-panel{grid-area:party;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px}.record-location-panel{grid-area:location;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.record-meta-panel{grid-area:meta;display:flex;gap:7px;flex-wrap:wrap;min-width:0}.party-panel{grid-template-columns:minmax(0,1fr);gap:8px}.party-panel div,.record-party-panel div,.record-location-panel div{min-width:0}.record-location-panel div{display:grid;align-content:center;gap:4px;padding:8px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff}.lr-panel strong,.challan-panel strong,.customer-panel strong,.billing-panel strong,.branch-flow strong,.party-panel strong,.record-id-panel strong,.record-party-panel strong,.record-location-panel strong{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--ops-text,#232323);font-size:13px}.record-id-panel a,.lr-panel a{font-size:15px}.record-id-panel small,.lr-panel small{color:var(--ops-muted,#5c6670);font-size:12px}.lr-panel .lr-amount{display:inline-flex;align-items:center;width:max-content;padding:3px 7px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9);font-size:11px;font-weight:900}.eyebrow,.branch-flow span,.record-location-panel span,.amount-label{color:var(--ops-muted,#5c6670);font-size:10px;font-weight:900;letter-spacing:.04em;text-transform:uppercase}.record-status-panel>strong{font-size:18px;color:var(--ops-text,#232323)}.status-panel{display:grid;align-content:center;gap:7px}.status-chip{display:inline-flex;align-items:center;gap:6px;min-width:0}.status-chip i,.record-meta-panel i{display:inline-flex;align-items:center;min-height:18px;padding:0 5px;border-radius:5px;background:#e0f2fe;color:#075985;font-size:10px;font-style:normal;font-weight:900}.status-chip.pod i{background:#ffedd5;color:#9a3412}.pod-pill{display:inline-flex;padding:4px 8px;border-radius:999px;background:#fff7ed;color:#9a3412;font-size:12px;font-weight:900}.pod-pill.uploaded{background:#ecfdf5;color:#047857}.branch-flow{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.branch-flow div{display:grid;align-content:center;gap:4px;min-width:0;padding:8px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff}.branch-flow div:nth-child(3),.record-location-panel div:first-child{border-color:#bfe7ff;background:#f0f9ff}.record-meta-panel span{display:inline-flex;align-items:center;gap:5px;max-width:100%;padding:5px 7px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff;color:var(--ops-text,#232323);font-size:12px;font-weight:800}@media(max-width:1120px){.unbilled-row,.unbilled-row.without-billing,.unbilled-row.with-challan,.record-card{grid-template-columns:1fr 1fr}.record-card{grid-template-areas:"id status" "party location" "meta meta"}.branch-flow{grid-column:1/-1}.party-panel{grid-template-columns:repeat(2,minmax(0,1fr));grid-column:1/-1}}@media(max-width:720px){header{flex-direction:column}.drawer-actions{width:100%}.drawer-actions button{flex:1}.unbilled-row,.unbilled-row.without-billing,.unbilled-row.with-challan,.record-card{grid-template-columns:1fr}.record-card{grid-template-areas:"id" "status" "party" "location" "meta"}.branch-flow,.party-panel,.record-party-panel,.record-location-panel{grid-template-columns:1fr;grid-column:auto}}
  `]
})
export class FinanceDrilldownDrawerComponent {
  private readonly maxVisibleRows = 500;

  @Input() open = false;
  @Input() loading = false;
  @Input() title = '';
  @Input() cardType = '';
  @Input() rows: FinanceDrilldownRow[] = [];
  @Input() documentUrlBuilder: ((row: FinanceDrilldownRow, documentType: 'lr' | 'bill' | 'trip') => string) | null = null;
  @Output() closed = new EventEmitter<void>();
  @Output() exportRequested = new EventEmitter<void>();
  @Output() documentNavigateRequested = new EventEmitter<{ row: FinanceDrilldownRow; documentType: 'lr' | 'bill' | 'trip' }>();

  documentHref(row: FinanceDrilldownRow, documentType: 'lr' | 'bill' | 'trip'): string {
    return this.documentUrlBuilder?.(row, documentType) ?? '';
  }

  criticalStatus(status: string): boolean {
    return /over|pending|breach|under/i.test(status);
  }

  primaryTitle(row: FinanceDrilldownRow): string {
    return row.lrNo
      || row.billNo
      || row.tripNo
      || row.customer
      || row.vendor
      || row.branch
      || row.entityType
      || '-';
  }

  navigateDocument(event: Event, row: FinanceDrilldownRow, documentType: 'lr' | 'bill' | 'trip'): void {
    if (documentType !== 'lr') {
      return;
    }

    const href = this.documentHref(row, documentType);
    if (href && typeof window !== 'undefined') {
      event.preventDefault();
      window.open(href, '_blank', 'noopener');
      return;
    }

    event.preventDefault();
    this.documentNavigateRequested.emit({ row, documentType });
  }

  hasLrRows(): boolean {
    return this.rows.some((row) => row.entityType === 'LR');
  }

  tableColumnCount(): number {
    return this.hasLrRows() ? 19 : 17;
  }

  useLrDetailLayout(): boolean {
    return this.cardType === 'unbilled' || this.cardType === 'credit-cs' || this.hasLrRows();
  }

  isUnbilledDrilldown(): boolean {
    return this.cardType === 'unbilled';
  }

  isCreditCsDrilldown(): boolean {
    return this.cardType === 'credit-cs';
  }

  showBillingBranchPanel(): boolean {
    return this.isUnbilledDrilldown() || this.isCreditCsDrilldown();
  }

  showChallanPanel(): boolean {
    return this.isCreditCsDrilldown();
  }

  podUploaded(row: FinanceDrilldownRow): boolean {
    return /upload|yes|created/i.test(row.podStatus || '');
  }

  visibleRows(): FinanceDrilldownRow[] {
    return this.rows.slice(0, this.maxVisibleRows);
  }

  displayedRowsMessage(): string {
    if (this.rows.length > this.maxVisibleRows) {
      return `Showing first ${this.maxVisibleRows} of ${this.rows.length} records`;
    }
    return `${this.rows.length} records loaded`;
  }
}
