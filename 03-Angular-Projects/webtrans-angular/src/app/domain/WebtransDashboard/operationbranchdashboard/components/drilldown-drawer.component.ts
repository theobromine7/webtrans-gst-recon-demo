import { Component, EventEmitter, Input, Output } from '@angular/core';
import { LrDetailRow } from '../branch-operations.models';

@Component({
  selector: 'app-drilldown-drawer',
  template: `
    <div class="drawer-backdrop" *ngIf="open" (click)="closed.emit()"></div>
    <aside class="drawer" *ngIf="open">
      <header>
        <div>
          <span>LR drill-down</span>
          <h2>{{ title }}</h2>
          <small>{{ loading ? 'Loading records...' : displayedRowsMessage() }}</small>
        </div>
        <div class="drawer-actions">
          <button type="button" (click)="exportRequested.emit()" [disabled]="loading || rows.length === 0">Export CSV</button>
          <button type="button" class="close" (click)="closed.emit()" aria-label="Close drilldown">Close</button>
        </div>
      </header>

      <div class="lr-wrap">
        <div *ngIf="loading" class="loading-row">Loading LR records...</div>
        <div *ngIf="!loading && rows.length === 0" class="loading-row">No LR records found for this selection.</div>

        <article class="lr-row" *ngFor="let row of visibleRows()">
          <section class="lr-panel">
            <span class="eyebrow">LR</span>
            <a *ngIf="row.lrNo && lrEntryHref(row) as lrHref; else noLr" class="lr-no-link" [href]="lrHref" target="_blank" rel="noopener">{{ row.lrNo }}</a>
            <ng-template #noLr><strong>{{ row.lrNo || '-' }}</strong></ng-template>
            <small>{{ row.lrDate ? (row.lrDate | date:'dd MMM yyyy') : '-' }}</small>
          </section>

          <section class="status-panel">
            <span class="status-chip ops">
              <i>Status</i>
              <b [class.is-critical]="criticalStatus(row.currentStatus)">{{ row.currentStatus || '-' }}</b>
            </span>
            <span class="status-chip pod">
              <i>POD</i>
              <strong class="pod-pill" [class.uploaded]="podUploaded(row)">{{ row.podStatus || '-' }}</strong>
            </span>
          </section>

          <section class="customer-panel">
            <span class="eyebrow">Billing customer</span>
            <strong>{{ row.customer || row.billingParty || '-' }}</strong>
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
              <strong>{{ row.origin || '-' }}</strong>
            </div>
            <div>
              <span>To</span>
              <strong>{{ row.destination || '-' }}</strong>
            </div>
            <div>
              <span>Current</span>
              <strong>{{ row.currentBranch || '-' }}</strong>
            </div>
          </section>

          <section class="ops-meta-panel">
            <span *ngIf="row.manifestNo"><i>Manifest</i>{{ row.manifestNo }}</span>
            <span *ngIf="row.drsNo"><i>DRS</i>{{ row.drsNo }}</span>
            <span *ngIf="row.currentStatus"><i>Status</i>{{ row.currentStatus }}</span>
            <span *ngIf="row.podStatus"><i>POD</i>{{ row.podStatus }}</span>
            <span *ngIf="row.billingStatus"><i>Billing</i>{{ row.billingStatus }}</span>
            <span><i>Weight</i>{{ row.weight | number:'1.0-0' }}</span>
            <span><i>Pkg</i>{{ row.packages | number }}</span>
            <span *ngIf="row.aging"><i>Aging</i>{{ row.aging }}</span>
            <span *ngIf="row.slaStatus"><i>SLA</i><b [class.is-critical]="row.slaStatus === 'Breached'">{{ row.slaStatus }}</b></span>
          </section>
        </article>
      </div>
    </aside>
  `,
  styles: [`
    .drawer-backdrop{position:fixed;inset:0;z-index:2000;background:rgba(2,66,130,.48);backdrop-filter:blur(2px)}.drawer{position:fixed;top:0;right:0;bottom:0;z-index:2001;display:grid;grid-template-rows:auto minmax(0,1fr);width:min(1240px,96vw);background:#fff;box-shadow:-24px 0 70px rgba(0,103,217,.28)}header{display:flex;justify-content:space-between;gap:14px;align-items:flex-start;padding:14px 16px;border-bottom:1px solid var(--ops-border,#d3e4f8);background:var(--ops-primary,#0067d9);color:#fff}header span{color:#eaf4ff;font-size:11px;font-weight:900;text-transform:uppercase}h2{margin:2px 0;color:#fff;font-size:21px;line-height:1.15;letter-spacing:0}small{color:#eaf4ff;font-weight:800}.drawer-actions{display:flex;gap:8px}button{min-height:34px;padding:0 12px;border:1px solid var(--ops-accent,#07dae7);border-radius:8px;background:rgba(255,255,255,.2);color:#fff;font-weight:900;cursor:pointer}.close{border-color:rgba(255,255,255,.32);background:rgba(255,255,255,.12);color:#fff}button:disabled{cursor:not-allowed;opacity:.58}a{color:var(--ops-primary,#0067d9);font-weight:900;text-decoration:underline;text-underline-offset:3px}a:hover{color:var(--ops-primary-dark,#024282)}.lr-wrap{overflow:auto;background:#f7fbff;padding:12px;display:grid;gap:10px;align-content:start}.loading-row{display:grid;place-items:center;min-height:160px;color:var(--ops-muted,#5c6670);font-weight:900;text-align:center}.lr-row{display:grid;grid-template-columns:142px 178px minmax(190px,.9fr) minmax(220px,1.1fr) minmax(330px,1.45fr);gap:10px;align-items:stretch;padding:10px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;box-shadow:0 10px 28px rgba(0,103,217,.08)}.lr-row section{min-width:0}.lr-panel,.customer-panel,.party-panel{display:grid;align-content:center;gap:4px}.party-panel{grid-template-columns:minmax(0,1fr);gap:8px}.party-panel div{min-width:0}.lr-panel strong,.customer-panel strong,.branch-flow strong,.party-panel strong{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--ops-text,#232323);font-size:13px}.lr-no-link{font-size:15px}.lr-panel small{color:var(--ops-muted,#5c6670);font-size:12px}.eyebrow,.branch-flow span{color:var(--ops-muted,#5c6670);font-size:10px;font-weight:900;letter-spacing:.04em;text-transform:uppercase}.status-panel{display:grid;align-content:center;gap:7px}.status-chip{display:inline-flex;align-items:center;gap:6px;min-width:0}.status-chip i,.ops-meta-panel i{display:inline-flex;align-items:center;min-height:18px;padding:0 5px;border-radius:5px;background:#e0f2fe;color:#075985;font-size:10px;font-style:normal;font-weight:900}.status-chip.pod i{background:#ffedd5;color:#9a3412}b{display:inline-flex;padding:4px 8px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9)}.is-critical{background:var(--ops-danger-soft,#fff1f2);color:var(--ops-danger-dark,#be123c)}.pod-pill{display:inline-flex;padding:4px 8px;border-radius:999px;background:#fff7ed;color:#9a3412;font-size:12px;font-weight:900}.pod-pill.uploaded{background:#ecfdf5;color:#047857}.branch-flow{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.branch-flow div{display:grid;align-content:center;gap:4px;min-width:0;padding:8px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff}.branch-flow div:nth-child(3){border-color:#bfe7ff;background:#f0f9ff}.ops-meta-panel{grid-column:1/-1;display:flex;gap:7px;flex-wrap:wrap;min-width:0}.ops-meta-panel span{display:inline-flex;align-items:center;gap:5px;max-width:100%;padding:5px 7px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff;color:var(--ops-text,#232323);font-size:12px;font-weight:800}.ops-meta-panel b{padding:2px 6px;font-size:11px}@media(max-width:1120px){.lr-row{grid-template-columns:1fr 1fr}.branch-flow{grid-column:1/-1}.party-panel{grid-template-columns:repeat(2,minmax(0,1fr));grid-column:1/-1}}@media(max-width:720px){header{flex-direction:column}.drawer-actions{width:100%}.drawer-actions button{flex:1}.lr-row{grid-template-columns:1fr}.branch-flow,.party-panel{grid-template-columns:1fr;grid-column:auto}}
  `]
})
export class DrilldownDrawerComponent {
  private readonly maxVisibleRows = 500;

  @Input() open = false;
  @Input() loading = false;
  @Input() title = '';
  @Input() rows: LrDetailRow[] = [];
  @Input() lrEntryUrlBuilder: ((row: LrDetailRow) => string) | null = null;
  @Output() closed = new EventEmitter<void>();
  @Output() exportRequested = new EventEmitter<void>();

  lrEntryHref(row: LrDetailRow): string {
    return this.lrEntryUrlBuilder?.(row) ?? '';
  }

  criticalStatus(status: string): boolean {
    return /pending|breach|returned|delay|risk/i.test(status || '');
  }

  podUploaded(row: LrDetailRow): boolean {
    return /upload|yes|created/i.test(row.podStatus || '');
  }

  visibleRows(): LrDetailRow[] {
    return this.rows.slice(0, this.maxVisibleRows);
  }

  displayedRowsMessage(): string {
    if (this.rows.length > this.maxVisibleRows) {
      return `Showing first ${this.maxVisibleRows} of ${this.rows.length} records`;
    }
    return `${this.rows.length} records loaded`;
  }
}
