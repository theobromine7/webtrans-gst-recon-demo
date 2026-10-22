import { Component, EventEmitter, Input, Output } from '@angular/core';
import { LrDetailRow } from '../operation-dashboard.models';

interface CustomerGroup {
  customer: string;
  rows: LrDetailRow[];
  packages: number;
  weight: number;
}

type LrColumnKey =
  'lrNo' | 'lrDate' | 'currentStatus' | 'podStatus' | 'billingCustomer' | 'consignor' | 'consignee' |
  'origin' | 'destination' | 'currentBranch' | 'billNo' | 'billDate' | 'manifestNo' | 'gdmDate' |
  'gdmToBranch' | 'drsNo' | 'drsDate' | 'billingStatus' | 'weight' | 'packages' | 'aging' | 'slaStatus' |
  'arrivalStatus' | 'deliveryStatus' | 'deliveryDate' | 'currentMilestone' | 'paymentType' | 'collectionType' | 'deliveryType';

interface LrColumnDef {
  key: LrColumnKey;
  label: string;
  type?: 'date' | 'datetime' | 'number' | 'status' | 'pod' | 'lrLink';
}

interface LrColumnProfile {
  minWidth: number;
  columns: LrColumnDef[];
}

@Component({
  selector: 'app-operation-drilldown-drawer',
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
          <label class="group-toggle" *ngIf="!loading && rows.length">
            <input type="checkbox" [checked]="groupByCustomer" (change)="toggleGroupByCustomer($event)" />
            <span>Group by customer</span>
          </label>
          <div class="pager-size" *ngIf="!loading && rows.length">
            <span>Rows</span>
            <select [value]="pageSize" (change)="changePageSize($event)">
              <option *ngFor="let size of pageSizes" [value]="size" [selected]="size === pageSize">{{ size }}</option>
            </select>
          </div>
          <button type="button" (click)="exportRequested.emit()" [disabled]="loading || rows.length === 0">Export CSV</button>
          <button type="button" class="close" (click)="closed.emit()" aria-label="Close drilldown">Close</button>
        </div>
      </header>

      <div class="lr-wrap">
        <div *ngIf="loading" class="loading-row">Loading LR records...</div>
        <div *ngIf="!loading && rows.length === 0" class="loading-row">No LR records found for this selection.</div>

        <nav class="pager" *ngIf="!groupByCustomer && !loading && totalRecordCount() > pageSize">
          <button type="button" (click)="goToPage(1)" [disabled]="pageIndex === 1">First</button>
          <button type="button" (click)="goToPage(pageIndex - 1)" [disabled]="pageIndex === 1">Prev</button>
          <span>Page <b>{{ pageIndex }}</b> of <b>{{ pageCount() }}</b></span>
          <button type="button" (click)="goToPage(pageIndex + 1)" [disabled]="pageIndex === pageCount()">Next</button>
          <button type="button" (click)="goToPage(pageCount())" [disabled]="pageIndex === pageCount()">Last</button>
        </nav>

        <ng-container *ngIf="groupByCustomer; else flatRows">
          <section class="customer-group" *ngFor="let group of customerGroups(); trackBy: trackCustomerGroup">
            <header class="customer-group-head">
              <div>
                <span>Customer</span>
                <strong>{{ group.customer }}</strong>
              </div>
              <div class="group-stats">
                <b>{{ group.rows.length | number }} LR</b>
                <b>{{ group.packages | number }} pkg</b>
                <b>{{ group.weight | number:'1.0-0' }} kg</b>
              </div>
            </header>
            <section class="summary-grid">
              <span><i>LR Count</i>{{ group.rows.length | number }}</span>
              <span><i>Packages</i>{{ group.packages | number }}</span>
              <span><i>Weight</i>{{ group.weight | number:'1.0-0' }}</span>
            </section>
          </section>
        </ng-container>

        <ng-template #flatRows>
          <div class="arrival-table detail-table" [style.--detail-table-width.px]="columnProfile().minWidth">
            <table>
              <thead>
                <tr>
                  <th *ngFor="let column of displayColumns()">{{ column.label }}</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let row of visibleRows(); trackBy: trackLrRow">
                  <td *ngFor="let column of displayColumns()">
                    <ng-container [ngSwitch]="column.type">
                      <ng-container *ngSwitchCase="'lrLink'">
                        <a *ngIf="row.lrNo && lrEntryHref(row) as lrHref; else noLinkedLr" [href]="lrHref" target="_blank" rel="noopener">{{ row.lrNo }}</a>
                        <ng-template #noLinkedLr>{{ row.lrNo || '-' }}</ng-template>
                      </ng-container>
                      <b *ngSwitchCase="'status'" [class.is-critical]="criticalStatus(columnValue(row, column))">{{ columnValue(row, column) || '-' }}</b>
                      <strong *ngSwitchCase="'pod'" class="pod-pill" [class.uploaded]="podUploaded(row)">{{ columnValue(row, column) || '-' }}</strong>
                      <ng-container *ngSwitchDefault>{{ formattedColumnValue(row, column) }}</ng-container>
                    </ng-container>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </ng-template>

        <ng-template #lrRowTemplate let-row>
          <article class="lr-row">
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
              <span *ngIf="row.billNo"><i>Bill No</i>{{ row.billNo }}</span>
              <span *ngIf="row.billDate"><i>Bill Date</i>{{ row.billDate | date:'dd MMM yyyy HH:mm' }}</span>
              <span *ngIf="row.manifestNo"><i>GDM</i>{{ row.manifestNo }}</span>
              <span *ngIf="row.gdmDate"><i>GDM Date</i>{{ row.gdmDate | date:'dd MMM yyyy HH:mm' }}</span>
              <span *ngIf="row.gdmToBranch"><i>GDM To</i>{{ row.gdmToBranch }}</span>
              <span *ngIf="row.drsNo"><i>DRS</i>{{ row.drsNo }}</span>
              <span *ngIf="row.drsDate"><i>DRS Date</i>{{ row.drsDate | date:'dd MMM yyyy HH:mm' }}</span>
              <span *ngIf="row.currentStatus"><i>Status</i>{{ row.currentStatus }}</span>
              <span *ngIf="row.podStatus"><i>POD</i>{{ row.podStatus }}</span>
              <span *ngIf="row.billingStatus"><i>Billing</i>{{ row.billingStatus }}</span>
              <span><i>Weight</i>{{ row.weight | number:'1.0-0' }}</span>
              <span><i>Pkg</i>{{ row.packages | number }}</span>
              <span *ngIf="row.aging"><i>Aging</i>{{ row.aging }}</span>
              <span *ngIf="row.slaStatus"><i>SLA</i><b [class.is-critical]="row.slaStatus === 'Breached'">{{ row.slaStatus }}</b></span>
            </section>
          </article>
        </ng-template>
      </div>
    </aside>
  `,
  styles: [`
    .drawer-backdrop{position:fixed;inset:0;z-index:2000;background:rgba(2,66,130,.48);backdrop-filter:blur(2px)}.drawer{position:fixed;top:0;right:0;bottom:0;z-index:2001;display:grid;grid-template-rows:auto minmax(0,1fr);width:min(1240px,96vw);background:#fff;box-shadow:-24px 0 70px rgba(0,103,217,.28)}header{display:flex;justify-content:space-between;gap:14px;align-items:flex-start;padding:14px 16px;border-bottom:1px solid var(--ops-border,#d3e4f8);background:var(--ops-primary,#0067d9);color:#fff}header span{color:#eaf4ff;font-size:11px;font-weight:900;text-transform:uppercase}h2{margin:2px 0;color:#fff;font-size:21px;line-height:1.15;letter-spacing:0}small{color:#eaf4ff;font-weight:800}.drawer-actions{display:flex;align-items:center;gap:8px;flex-wrap:wrap;justify-content:flex-end}.group-toggle{display:inline-flex;align-items:center;gap:7px;min-height:34px;padding:0 10px;border:1px solid rgba(255,255,255,.32);border-radius:8px;background:rgba(255,255,255,.12);color:#fff;font-size:12px;font-weight:900;cursor:pointer}.group-toggle input{accent-color:#07dae7}.group-toggle span{color:#fff;font-size:12px;text-transform:none;letter-spacing:0}.pager-size{display:inline-flex;align-items:center;gap:6px;min-height:34px;padding:0 8px;border:1px solid rgba(255,255,255,.32);border-radius:8px;background:rgba(255,255,255,.12)}.pager-size span{font-size:10px}.pager-size select{height:24px;border:0;border-radius:6px;padding:0 6px;color:var(--ops-primary,#0067d9);font-weight:900}button{min-height:34px;padding:0 12px;border:1px solid var(--ops-accent,#07dae7);border-radius:8px;background:rgba(255,255,255,.2);color:#fff;font-weight:900;cursor:pointer}.close{border-color:rgba(255,255,255,.32);background:rgba(255,255,255,.12);color:#fff}button:disabled{cursor:not-allowed;opacity:.58}a{color:var(--ops-primary,#0067d9);font-weight:900;text-decoration:underline;text-underline-offset:3px}a:hover{color:var(--ops-primary-dark,#024282)}.lr-wrap{overflow:auto;background:#f7fbff;padding:12px;display:grid;gap:10px;align-content:start}.pager{position:sticky;top:-12px;z-index:2;display:flex;align-items:center;justify-content:flex-end;gap:8px;padding:8px;border:1px solid #d3e4f8;border-radius:8px;background:rgba(255,255,255,.96);box-shadow:0 8px 18px rgba(0,103,217,.08)}.pager button{min-height:28px;padding:0 10px;border-color:#cfe1f5;background:#f7fbff;color:var(--ops-primary,#0067d9)}.pager span{color:var(--ops-muted,#5c6670);font-size:12px;font-weight:900}.pager b{padding:0 4px;background:transparent}.loading-row{display:grid;place-items:center;min-height:160px;color:var(--ops-muted,#5c6670);font-weight:900;text-align:center}.arrival-table{overflow:auto;border:1px solid #d3e4f8;border-radius:8px;background:#fff;box-shadow:0 10px 28px rgba(0,103,217,.08)}.arrival-table table{width:100%;min-width:var(--detail-table-width,1220px);border-collapse:separate;border-spacing:0}.arrival-table th,.arrival-table td{padding:7px 9px;border-right:1px solid #e1edf9;border-bottom:1px solid #e1edf9;text-align:left;white-space:nowrap;color:var(--ops-text,#232323);font-size:12px}.arrival-table th{position:sticky;top:0;background:#eef7ff;color:var(--ops-primary,#0067d9);font-size:11px;font-weight:900}.arrival-table td:first-child,.arrival-table th:first-child{position:sticky;left:0;background:#fff;font-weight:900}.arrival-table th:first-child{background:#eef7ff}.customer-group{display:grid;gap:8px;padding:10px;border:1px solid #cfe1f5;border-radius:8px;background:#eef7ff}.customer-group-head{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:8px 10px;border:1px solid #d3e4f8;border-radius:7px;background:#fff}.customer-group-head div:first-child{display:grid;gap:2px;min-width:0}.customer-group-head span{color:var(--ops-muted,#5c6670);font-size:10px;font-weight:900;letter-spacing:.05em;text-transform:uppercase}.customer-group-head strong{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--ops-text,#232323);font-size:14px;font-weight:900}.group-stats,.summary-grid{display:flex;align-items:center;justify-content:flex-end;gap:6px;flex-wrap:wrap}.summary-grid{justify-content:flex-start}.summary-grid span{display:inline-flex;align-items:center;gap:6px;padding:7px 9px;border:1px solid #d3e4f8;border-radius:7px;background:#fff;color:var(--ops-text,#232323);font-size:13px;font-weight:900}.summary-grid i{color:var(--ops-muted,#5c6670);font-size:10px;font-style:normal;font-weight:900;text-transform:uppercase}.lr-row{display:grid;grid-template-columns:142px 178px minmax(190px,.9fr) minmax(220px,1.1fr) minmax(330px,1.45fr);gap:10px;align-items:stretch;padding:10px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;box-shadow:0 10px 28px rgba(0,103,217,.08)}.lr-row section{min-width:0}.lr-panel,.customer-panel,.party-panel{display:grid;align-content:center;gap:4px}.party-panel{grid-template-columns:minmax(0,1fr);gap:8px}.party-panel div{min-width:0}.lr-panel strong,.customer-panel strong,.branch-flow strong,.party-panel strong{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--ops-text,#232323);font-size:13px}.lr-no-link{font-size:15px}.lr-panel small{color:var(--ops-muted,#5c6670);font-size:12px}.eyebrow,.branch-flow span{color:var(--ops-muted,#5c6670);font-size:10px;font-weight:900;letter-spacing:.04em;text-transform:uppercase}.status-panel{display:grid;align-content:center;gap:7px}.status-chip{display:inline-flex;align-items:center;gap:6px;min-width:0}.status-chip i,.ops-meta-panel i{display:inline-flex;align-items:center;min-height:18px;padding:0 5px;border-radius:5px;background:#e0f2fe;color:#075985;font-size:10px;font-style:normal;font-weight:900}.status-chip.pod i{background:#ffedd5;color:#9a3412}b{display:inline-flex;padding:4px 8px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9)}.is-critical{background:var(--ops-danger-soft,#fff1f2);color:var(--ops-danger-dark,#be123c)}.pod-pill{display:inline-flex;padding:4px 8px;border-radius:999px;background:#fff7ed;color:#9a3412;font-size:12px;font-weight:900}.pod-pill.uploaded{background:#ecfdf5;color:#047857}.branch-flow{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.branch-flow div{display:grid;align-content:center;gap:4px;min-width:0;padding:8px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff}.branch-flow div:nth-child(3){border-color:#bfe7ff;background:#f0f9ff}.ops-meta-panel{grid-column:1/-1;display:flex;gap:7px;flex-wrap:wrap;min-width:0}.ops-meta-panel span{display:inline-flex;align-items:center;gap:5px;max-width:100%;padding:5px 7px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff;color:var(--ops-text,#232323);font-size:12px;font-weight:800}.ops-meta-panel b{padding:2px 6px;font-size:11px}@media(max-width:1120px){.lr-row{grid-template-columns:1fr 1fr}.branch-flow{grid-column:1/-1}.party-panel{grid-template-columns:repeat(2,minmax(0,1fr));grid-column:1/-1}}@media(max-width:720px){header{flex-direction:column}.drawer-actions{width:100%;justify-content:flex-start}.drawer-actions button,.drawer-actions .group-toggle{flex:1}.pager{justify-content:flex-start;flex-wrap:wrap}.customer-group-head{align-items:flex-start;flex-direction:column}.group-stats{justify-content:flex-start}.lr-row{grid-template-columns:1fr}.branch-flow,.party-panel{grid-template-columns:1fr;grid-column:auto}}
  `]
})
export class OperationDrilldownDrawerComponent {
  private readonly commonLeadColumns: LrColumnDef[] = [
    { key: 'lrNo', label: 'LR No', type: 'lrLink' },
    { key: 'lrDate', label: 'LR Date', type: 'date' }
  ];

  private readonly lrTypeColumns: LrColumnDef[] = [
    { key: 'paymentType', label: 'Payment Type' },
    { key: 'collectionType', label: 'Collection Type' },
    { key: 'deliveryType', label: 'Delivery Type' }
  ];

  private readonly profiles: Record<string, LrColumnProfile> = {
    booking: {
      minWidth: 1960,
      columns: [
        ...this.commonLeadColumns,
        { key: 'currentStatus', label: 'Booking Status', type: 'status' },
        ...this.lrTypeColumns,
        { key: 'origin', label: 'Booking Branch' },
        { key: 'destination', label: 'Delivery Branch' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'consignor', label: 'Consignor' },
        { key: 'consignee', label: 'Consignee' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'aging', label: 'Pending Since' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    },
    collection: {
      minWidth: 1620,
      columns: [
        ...this.commonLeadColumns,
        { key: 'currentStatus', label: 'Collection Status', type: 'status' },
        ...this.lrTypeColumns,
        { key: 'origin', label: 'From Branch' },
        { key: 'destination', label: 'Delivery Branch' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'consignor', label: 'Consignor' },
        { key: 'consignee', label: 'Consignee' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'aging', label: 'Collection Aging' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    },
    movement: {
      minWidth: 1860,
      columns: [
        ...this.commonLeadColumns,
        { key: 'currentStatus', label: 'LR Stage', type: 'status' },
        ...this.lrTypeColumns,
        { key: 'manifestNo', label: 'GDM No' },
        { key: 'gdmDate', label: 'GDM Date', type: 'datetime' },
        { key: 'gdmToBranch', label: 'GDM To Branch' },
        { key: 'origin', label: 'From Branch' },
        { key: 'destination', label: 'LR To Branch' },
        { key: 'currentBranch', label: 'Current Branch' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'aging', label: 'Transit Aging' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    },
    delivery: {
      minWidth: 1960,
      columns: [
        ...this.commonLeadColumns,
        { key: 'deliveryStatus', label: 'Delivery Status', type: 'status' },
        { key: 'deliveryDate', label: 'Delivery Date', type: 'datetime' },
        ...this.lrTypeColumns,
        { key: 'drsNo', label: 'DRS No' },
        { key: 'drsDate', label: 'DRS Date', type: 'datetime' },
        { key: 'currentBranch', label: 'Delivery Branch' },
        { key: 'destination', label: 'LR To Branch' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'consignee', label: 'Consignee' },
        { key: 'manifestNo', label: 'GDM No' },
        { key: 'gdmDate', label: 'GDM Date', type: 'datetime' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'aging', label: 'Delivery Aging' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    },
    pod: {
      minWidth: 1940,
      columns: [
        ...this.commonLeadColumns,
        { key: 'podStatus', label: 'POD Status', type: 'pod' },
        { key: 'deliveryStatus', label: 'Delivery Status', type: 'status' },
        { key: 'deliveryDate', label: 'Delivery Date', type: 'datetime' },
        ...this.lrTypeColumns,
        { key: 'drsNo', label: 'DRS No' },
        { key: 'drsDate', label: 'DRS Date', type: 'datetime' },
        { key: 'currentBranch', label: 'Delivered Branch' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'consignor', label: 'Consignor' },
        { key: 'consignee', label: 'Consignee' },
        { key: 'manifestNo', label: 'GDM No' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'aging', label: 'POD Aging' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    },
    billing: {
      minWidth: 1840,
      columns: [
        ...this.commonLeadColumns,
        { key: 'billNo', label: 'Cash Invoice / Bill No' },
        { key: 'billDate', label: 'Bill Date', type: 'datetime' },
        { key: 'billingStatus', label: 'Billing Status', type: 'status' },
        ...this.lrTypeColumns,
        { key: 'podStatus', label: 'POD Status', type: 'pod' },
        { key: 'currentStatus', label: 'LR Status', type: 'status' },
        { key: 'deliveryDate', label: 'Delivery Date', type: 'datetime' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'origin', label: 'From Branch' },
        { key: 'destination', label: 'To Branch' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'aging', label: 'Billing Aging' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    },
    default: {
      minWidth: 2080,
      columns: [
        ...this.commonLeadColumns,
        { key: 'currentStatus', label: 'Current Status', type: 'status' },
        { key: 'currentMilestone', label: 'Milestone' },
        ...this.lrTypeColumns,
        { key: 'origin', label: 'From Branch' },
        { key: 'destination', label: 'To Branch' },
        { key: 'currentBranch', label: 'Current Branch' },
        { key: 'billingCustomer', label: 'Billing Customer' },
        { key: 'consignor', label: 'Consignor' },
        { key: 'consignee', label: 'Consignee' },
        { key: 'manifestNo', label: 'GDM No' },
        { key: 'drsNo', label: 'DRS No' },
        { key: 'podStatus', label: 'POD', type: 'pod' },
        { key: 'deliveryDate', label: 'Delivery Date', type: 'datetime' },
        { key: 'billingStatus', label: 'Billing', type: 'status' },
        { key: 'weight', label: 'Weight', type: 'number' },
        { key: 'packages', label: 'Packages', type: 'number' },
        { key: 'aging', label: 'Aging' },
        { key: 'slaStatus', label: 'SLA', type: 'status' }
      ]
    }
  };

  readonly pageSizes = [50, 100, 250, 500];
  @Input() groupByCustomer = false;
  @Input() pageSize = 100;
  @Input() pageIndex = 1;
  @Input() totalRecords = 0;
  @Input() open = false;
  @Input() loading = false;
  @Input() title = '';
  @Input() drilldownType = '';
  @Input() rows: LrDetailRow[] = [];
  @Input() lrEntryUrlBuilder: ((row: LrDetailRow) => string) | null = null;
  @Output() closed = new EventEmitter<void>();
  @Output() exportRequested = new EventEmitter<void>();
  @Output() pageChanged = new EventEmitter<{ pageIndex: number; pageSize: number }>();
  @Output() groupByCustomerChanged = new EventEmitter<boolean>();

  lrEntryHref(row: LrDetailRow): string {
    return this.lrEntryUrlBuilder?.(row) ?? '';
  }

  criticalStatus(status: string): boolean {
    return /pending|breach|returned|delay|risk/i.test(status || '');
  }

  podUploaded(row: LrDetailRow): boolean {
    return /upload|yes|created/i.test(row.podStatus || '');
  }

  toggleGroupByCustomer(event: Event): void {
    this.groupByCustomerChanged.emit((event.target as HTMLInputElement).checked);
  }

  visibleRows(): LrDetailRow[] {
    return this.rows;
  }

  displayColumns(): LrColumnDef[] {
    return this.columnProfile().columns;
  }

  columnProfile(): LrColumnProfile {
    const type = (this.drilldownType || '').toLowerCase();
    const titleText = (this.title || '').toLowerCase();
    if (type.includes('billing') || type.includes('credit-cs') || /bill|invoice|cash/.test(titleText)) {
      return this.profiles['billing'];
    }
    if (type.includes('pod') || titleText.includes('pod')) {
      return this.profiles['pod'];
    }
    if (type.includes('last-mile') || type.includes('delivery') || type.includes('out-for-delivery') || /drs|delivery|settlement/.test(titleText)) {
      return this.profiles['delivery'];
    }
    if (type.includes('arrival') || type.includes('hub') || type.includes('in-transit') || type.includes('manifest') || /gdm|lhs|arrival|transit|hub/.test(titleText)) {
      return this.profiles['movement'];
    }
    if (type.includes('collection') || titleText.includes('collection')) {
      return this.profiles['collection'];
    }
    if (type.includes('booked') || titleText.includes('booked')) {
      return this.profiles['booking'];
    }
    return this.profiles['default'];
  }

  columnValue(row: LrDetailRow, column: LrColumnDef): string {
    switch (column.key) {
      case 'billingCustomer':
        return row.customer || row.billingParty || '';
      case 'weight':
      case 'packages':
        return String(Number(row[column.key] || 0));
      default:
        return String(row[column.key] || '');
    }
  }

  formattedColumnValue(row: LrDetailRow, column: LrColumnDef): string {
    const value = this.columnValue(row, column);
    if (!value) {
      return '-';
    }
    if (column.type === 'date' || column.type === 'datetime') {
      return this.formatDate(value, column.type === 'datetime');
    }
    if (column.type === 'number') {
      return this.formatNumber(value);
    }
    return value;
  }

  private formatNumber(value: string): string {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed.toLocaleString('en-IN', { maximumFractionDigits: 0 }) : value;
  }

  private formatDate(value: string, includeTime: boolean): string {
    const parsed = new Date(value);
    if (Number.isNaN(parsed.getTime())) {
      return value || '-';
    }
    const options: Intl.DateTimeFormatOptions = includeTime
      ? { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit', hour12: false }
      : { day: '2-digit', month: 'short', year: 'numeric' };
    return new Intl.DateTimeFormat('en-GB', options).format(parsed).replace(',', '');
  }

  customerGroups(): CustomerGroup[] {
    const groupMap = new Map<string, CustomerGroup>();
    this.visibleRows().forEach((row) => {
      const customer = (row.customer || row.billingParty || 'Unassigned').trim() || 'Unassigned';
      const group = groupMap.get(customer) ?? { customer, rows: [], packages: 0, weight: 0 };
      group.rows.push(row);
      group.packages += Number(row.packages || 0);
      group.weight += Number(row.weight || 0);
      groupMap.set(customer, group);
    });

    return Array.from(groupMap.values()).sort((left, right) => {
      const countDiff = right.rows.length - left.rows.length;
      return countDiff || left.customer.localeCompare(right.customer);
    });
  }

  trackCustomerGroup(_: number, group: CustomerGroup): string {
    return group.customer;
  }

  trackLrRow(_: number, row: LrDetailRow): number | string {
    return row.rowId || row.lrNo || _;
  }

  displayedRowsMessage(): string {
    const total = this.totalRecordCount();
    if (total === 0) {
      return '0 records loaded';
    }
    if (this.groupByCustomer) {
      return `Summarized ${total} records into ${this.customerGroups().length} customers`;
    }
    const start = (this.pageIndex - 1) * this.pageSize + 1;
    const end = Math.min(start + this.rows.length - 1, total);
    return `Showing ${start}-${end} of ${total} records`;
  }

  pageCount(): number {
    return Math.max(1, Math.ceil(this.totalRecordCount() / this.pageSize));
  }

  totalRecordCount(): number {
    return this.totalRecords || this.rows.length;
  }

  goToPage(page: number): void {
    const nextPage = Math.min(Math.max(1, page), this.pageCount());
    if (nextPage !== this.pageIndex) {
      this.pageChanged.emit({ pageIndex: nextPage, pageSize: this.pageSize });
    }
  }

  changePageSize(event: Event): void {
    const size = Number((event.target as HTMLSelectElement).value);
    this.pageChanged.emit({
      pageIndex: 1,
      pageSize: this.pageSizes.includes(size) ? size : 100
    });
  }
}
