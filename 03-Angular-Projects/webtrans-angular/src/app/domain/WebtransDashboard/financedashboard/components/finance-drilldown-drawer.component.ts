import { Component, EventEmitter, Input, Output } from '@angular/core';
import { FinanceDrilldownRow } from '../finance-dashboard.models';

interface FinanceCustomerGroup {
  customer: string;
  rows: FinanceDrilldownRow[];
  amount: number;
  totalAmount: number;
  balanceAmount: number;
  receivedAmount: number;
  paidAmount: number;
  referenceAmount: number;
  packages: number;
  pendingDays: number;
  overdueDays: number;
  challanCount: number;
}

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
          <label class="group-toggle" *ngIf="!loading && rows.length">
            <input type="checkbox" [(ngModel)]="groupByCustomer" />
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

      <ng-container *ngIf="useTopayPaidPendingLayout(); else standardDrilldownLayouts">
        <div class="sp-grid-wrap">
          <div *ngIf="loading" class="loading-row">Loading ToPay/Paid records...</div>
          <div *ngIf="!loading && rows.length === 0" class="loading-row">No ToPay/Paid records found for this selection.</div>

          <nav class="pager" *ngIf="showPager() && !groupByCustomer">
            <button type="button" (click)="goToPage(1)" [disabled]="pageIndex === 1">First</button>
            <button type="button" (click)="goToPage(pageIndex - 1)" [disabled]="pageIndex === 1">Prev</button>
            <span>Page <b>{{ pageIndex }}</b> of <b>{{ pageCount() }}</b></span>
            <button type="button" (click)="goToPage(pageIndex + 1)" [disabled]="pageIndex === pageCount()">Next</button>
            <button type="button" (click)="goToPage(pageCount())" [disabled]="pageIndex === pageCount()">Last</button>
          </nav>

          <section class="customer-group" *ngFor="let group of customerGroups(); trackBy: trackCustomerGroup" [hidden]="!groupByCustomer">
            <header class="customer-group-head">
              <div>
                <span>Customer</span>
                <strong>{{ group.customer }}</strong>
              </div>
              <div class="group-stats">
                <b>{{ group.rows.length | number }} records</b>
                <b *ngIf="group.amount">{{ group.amount | number:'1.2-2' }}</b>
              </div>
            </header>
            <section class="summary-grid">
              <span><i>Records</i>{{ group.rows.length | number }}</span>
              <span *ngIf="group.amount"><i>Amount</i>{{ group.amount | number:'1.2-2' }}</span>
            </section>
          </section>

          <div class="sp-table" [hidden]="groupByCustomer">
            <table>
              <thead>
                <tr>
                  <th *ngFor="let column of topayPaidPendingColumns">{{ column.label }}</th>
                </tr>
              </thead>
              <tbody>
                <tr *ngFor="let row of visibleRows(); trackBy: trackDrilldownRow">
                  <td *ngFor="let column of topayPaidPendingColumns">{{ topayPaidPendingValue(row, column.key) }}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </ng-container>

      <ng-template #standardDrilldownLayouts>
      <div class="unbilled-wrap" *ngIf="useLrDetailLayout(); else standardTable">
        <div *ngIf="loading" class="loading-row">Loading LR records...</div>
        <div *ngIf="!loading && rows.length === 0" class="loading-row">No LR records found for this selection.</div>

        <nav class="pager" *ngIf="showPager() && !groupByCustomer">
          <button type="button" (click)="goToPage(1)" [disabled]="pageIndex === 1">First</button>
          <button type="button" (click)="goToPage(pageIndex - 1)" [disabled]="pageIndex === 1">Prev</button>
          <span>Page <b>{{ pageIndex }}</b> of <b>{{ pageCount() }}</b></span>
          <button type="button" (click)="goToPage(pageIndex + 1)" [disabled]="pageIndex === pageCount()">Next</button>
          <button type="button" (click)="goToPage(pageCount())" [disabled]="pageIndex === pageCount()">Last</button>
        </nav>

        <section class="customer-group" *ngFor="let group of customerGroups(); trackBy: trackCustomerGroup" [hidden]="!groupByCustomer">
          <header class="customer-group-head">
            <div>
              <span>Customer</span>
              <strong>{{ group.customer }}</strong>
            </div>
            <div class="group-stats">
              <b>{{ group.rows.length | number }} records</b>
              <b *ngIf="group.amount">{{ group.amount | number:'1.2-2' }}</b>
            </div>
          </header>
          <section class="summary-grid">
            <span><i>Records</i>{{ group.rows.length | number }}</span>
            <span *ngIf="group.amount"><i>Amount</i>{{ group.amount | number:'1.2-2' }}</span>
            <span *ngIf="group.totalAmount"><i>Total</i>{{ group.totalAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.balanceAmount"><i>Balance</i>{{ group.balanceAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.receivedAmount"><i>Received</i>{{ group.receivedAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.paidAmount"><i>Paid</i>{{ group.paidAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.referenceAmount"><i>Reference</i>{{ group.referenceAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.packages"><i>Packages</i>{{ group.packages | number }}</span>
            <span *ngIf="group.challanCount"><i>OCT Count</i>{{ group.challanCount | number }}</span>
            <span *ngIf="group.pendingDays"><i>Pending Days</i>{{ group.pendingDays | number }}</span>
            <span *ngIf="group.overdueDays"><i>Overdue Days</i>{{ group.overdueDays | number }}</span>
          </section>
        </section>

        <article class="unbilled-row" [hidden]="groupByCustomer" [class.without-billing]="!showBillingBranchPanel()" [class.with-challan]="showChallanPanel()" *ngFor="let row of visibleRows(); trackBy: trackDrilldownRow">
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

        <nav class="pager" *ngIf="showPager() && !groupByCustomer">
          <button type="button" (click)="goToPage(1)" [disabled]="pageIndex === 1">First</button>
          <button type="button" (click)="goToPage(pageIndex - 1)" [disabled]="pageIndex === 1">Prev</button>
          <span>Page <b>{{ pageIndex }}</b> of <b>{{ pageCount() }}</b></span>
          <button type="button" (click)="goToPage(pageIndex + 1)" [disabled]="pageIndex === pageCount()">Next</button>
          <button type="button" (click)="goToPage(pageCount())" [disabled]="pageIndex === pageCount()">Last</button>
        </nav>

        <section class="customer-group" *ngFor="let group of customerGroups(); trackBy: trackCustomerGroup" [hidden]="!groupByCustomer">
          <header class="customer-group-head">
            <div>
              <span>Customer</span>
              <strong>{{ group.customer }}</strong>
            </div>
            <div class="group-stats">
              <b>{{ group.rows.length | number }} records</b>
              <b *ngIf="group.amount">{{ group.amount | number:'1.2-2' }}</b>
            </div>
          </header>
          <section class="summary-grid">
            <span><i>Records</i>{{ group.rows.length | number }}</span>
            <span *ngIf="group.amount"><i>Amount</i>{{ group.amount | number:'1.2-2' }}</span>
            <span *ngIf="group.totalAmount"><i>Total</i>{{ group.totalAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.balanceAmount"><i>Balance</i>{{ group.balanceAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.receivedAmount"><i>Received</i>{{ group.receivedAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.paidAmount"><i>Paid</i>{{ group.paidAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.referenceAmount"><i>Reference</i>{{ group.referenceAmount | number:'1.2-2' }}</span>
            <span *ngIf="group.packages"><i>Packages</i>{{ group.packages | number }}</span>
            <span *ngIf="group.challanCount"><i>OCT Count</i>{{ group.challanCount | number }}</span>
            <span *ngIf="group.pendingDays"><i>Pending Days</i>{{ group.pendingDays | number }}</span>
            <span *ngIf="group.overdueDays"><i>Overdue Days</i>{{ group.overdueDays | number }}</span>
          </section>
        </section>

        <article class="record-card" [hidden]="groupByCustomer" *ngFor="let row of visibleRows(); trackBy: trackDrilldownRow">
          <section class="record-id-panel">
            <span class="eyebrow">{{ primaryLabel(row) }}</span>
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
            <div *ngIf="row.entityType === 'LR' && row.consignor">
              <span class="eyebrow">Consignor</span>
              <strong>{{ row.consignor }}</strong>
            </div>
            <div *ngIf="row.entityType === 'LR' && row.consignee">
              <span class="eyebrow">Consignee</span>
              <strong>{{ row.consignee }}</strong>
            </div>
            <div *ngIf="!row.customer && !row.vendor && (row.entityType !== 'LR' || (!row.consignor && !row.consignee))">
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
            <span *ngIf="showLrNoMeta(row)"><i>LrNo</i>{{ row.lrNo }}</span>
            <span *ngIf="showBillMeta(row)"><i>Bill</i>{{ row.billNo }}</span>
            <span *ngIf="row.referenceId"><i>Referenceid</i>{{ row.referenceId }}</span>
            <span *ngIf="row.tripNo"><i>Trip</i>{{ row.tripNo }}</span>
            <span *ngIf="row.voucherNo"><i>VoucherNo</i>{{ row.voucherNo }}</span>
            <span *ngIf="row.docType"><i>DocType</i>{{ row.docType }}</span>
            <span *ngIf="row.partyType"><i>PartyType</i>{{ row.partyType }}</span>
            <span *ngIf="row.amountType"><i>AmountType</i>{{ row.amountType }}</span>
            <span *ngIf="row.caseId"><i>CaseId</i>{{ row.caseId }}</span>
            <span *ngIf="row.challanCount !== undefined"><i>OCT Count</i>{{ row.challanCount }}</span>
            <span *ngIf="row.reserv2"><i>reserv2</i>{{ row.reserv2 }}</span>
            <span *ngIf="row.billSubmissionNo"><i>Submission</i>{{ row.billSubmissionNo }}</span>
            <span *ngIf="row.billSubmissionDate"><i>Submitted</i>{{ row.billSubmissionDate | date:'dd MMM yyyy' }}</span>
            <span *ngIf="row.creditPeriod !== undefined"><i>Credit</i>{{ row.creditPeriod }} d</span>
            <span *ngIf="row.dueDay !== undefined"><i>dueday</i>{{ row.dueDay }} d</span>
            <span *ngIf="row.recoveryBranchName"><i>Recovery Branch</i>{{ row.recoveryBranchName }}</span>
            <span *ngIf="row.paymentType"><i>Payment</i>{{ row.paymentType }}</span>
            <span *ngIf="row.lrType"><i>LR Type</i>{{ row.lrType }}</span>
            <span *ngIf="row.loadCategory"><i>Load</i>{{ row.loadCategory }}</span>
            <span *ngIf="row.appBooking"><i>Booking</i>{{ row.appBooking }}</span>
            <span *ngIf="row.receiptMode"><i>Receipt</i>{{ row.receiptMode }}</span>
            <span *ngIf="row.challanType"><i>Challan</i>{{ row.challanType }}</span>
            <span *ngIf="row.referenceAmount"><i>Ref Amount</i>{{ row.referenceAmount | number:'1.2-2' }}</span>
            <span *ngIf="row.paydAmount !== undefined"><i>Paid</i>{{ row.paydAmount | number:'1.2-2' }}</span>
            <span *ngIf="row.balance"><i>Balance</i>{{ row.balance | number:'1.2-2' }}</span>
            <span *ngIf="row.challanCustomerRowId"><i>Party RowId</i>{{ row.challanCustomerRowId }}</span>
            <span *ngIf="row.partyRowId"><i>party2Buscust</i>{{ row.partyRowId }}</span>
            <span *ngIf="row.superBillingParty"><i>Super Billing</i>{{ row.superBillingParty }}</span>
            <span *ngIf="row.superBillingPartyRowId"><i>Super RowId</i>{{ row.superBillingPartyRowId }}</span>
            <span *ngIf="row.challanCreatedByBranchName"><i>Challan Branch</i>{{ row.challanCreatedByBranchName }}</span>
            <span *ngIf="row.totalAmount"><i>Total</i>{{ row.totalAmount | number:'1.2-2' }}</span>
            <span *ngIf="row.balanceAmount"><i>Balance</i>{{ row.balanceAmount | number:'1.2-2' }}</span>
            <span *ngIf="row.receivedAmount !== undefined"><i>Received</i>{{ row.receivedAmount | number:'1.2-2' }}</span>
            <span *ngIf="row.billingStatus"><i>Billing</i>{{ row.billingStatus }}</span>
            <span><i>Pending</i>{{ row.pendingDays | number }} d</span>
            <span><i>Overdue</i>{{ row.overdueDays | number }} d</span>
            <span *ngIf="row.submittedDate"><i>Submitted</i>{{ row.submittedDate | date:'dd MMM yyyy' }}</span>
          </section>
        </article>
      </div>
      </ng-template>
      </ng-template>
    </aside>
  `,
  styles: [`
    .drawer-backdrop{position:fixed;inset:0;z-index:2000;background:rgba(2,66,130,.48);backdrop-filter:blur(2px)}.drawer{position:fixed;top:0;right:0;bottom:0;z-index:2001;display:grid;grid-template-rows:auto minmax(0,1fr);width:min(1240px,96vw);background:#fff;box-shadow:-24px 0 70px rgba(0,103,217,.28)}header{display:flex;justify-content:space-between;gap:14px;align-items:flex-start;padding:14px 16px;border-bottom:1px solid var(--ops-border,#d3e4f8);background:var(--ops-primary,#0067d9);color:#fff}header span{color:#eaf4ff;font-size:11px;font-weight:900;text-transform:uppercase}h2{margin:2px 0;color:#fff;font-size:21px;line-height:1.15;letter-spacing:0}small{color:#eaf4ff;font-weight:800}.drawer-actions{display:flex;align-items:center;gap:8px;flex-wrap:wrap;justify-content:flex-end}.group-toggle{display:inline-flex;align-items:center;gap:7px;min-height:34px;padding:0 10px;border:1px solid rgba(255,255,255,.32);border-radius:8px;background:rgba(255,255,255,.12);color:#fff;font-size:12px;font-weight:900;cursor:pointer}.group-toggle input{accent-color:#07dae7}.group-toggle span{color:#fff;font-size:12px;text-transform:none;letter-spacing:0}.pager-size{display:inline-flex;align-items:center;gap:6px;min-height:34px;padding:0 8px;border:1px solid rgba(255,255,255,.32);border-radius:8px;background:rgba(255,255,255,.12)}.pager-size span{font-size:10px}.pager-size select{height:24px;border:0;border-radius:6px;padding:0 6px;color:var(--ops-primary,#0067d9);font-weight:900}button{min-height:34px;padding:0 12px;border:1px solid var(--ops-accent,#07dae7);border-radius:8px;background:rgba(255,255,255,.2);color:#fff;font-weight:900;cursor:pointer}.close{border-color:rgba(255,255,255,.32);background:rgba(255,255,255,.12);color:#fff}button:disabled{cursor:not-allowed;opacity:.58}a{color:var(--ops-primary,#0067d9);font-weight:900;text-decoration:underline;text-underline-offset:3px}a:hover{color:var(--ops-primary-dark,#024282)}.loading-row{display:grid;place-items:center;min-height:160px;color:var(--ops-muted,#5c6670);font-weight:900;text-align:center}.pager{position:sticky;top:-12px;z-index:2;display:flex;align-items:center;justify-content:flex-end;gap:8px;padding:8px;border:1px solid #d3e4f8;border-radius:8px;background:rgba(255,255,255,.96);box-shadow:0 8px 18px rgba(0,103,217,.08)}.pager button{min-height:28px;padding:0 10px;border-color:#cfe1f5;background:#f7fbff;color:var(--ops-primary,#0067d9)}.pager span{color:var(--ops-muted,#5c6670);font-size:12px;font-weight:900}.pager b{padding:0 4px;background:transparent}b{display:inline-flex;padding:4px 8px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9)}.is-critical{background:var(--ops-danger-soft,#fff1f2);color:var(--ops-danger-dark,#be123c)}.unbilled-wrap,.record-wrap,.sp-grid-wrap{overflow:auto;background:#f7fbff;padding:12px;display:grid;gap:10px;align-content:start}.sp-table{overflow:auto;border:1px solid #d3e4f8;border-radius:8px;background:#fff;box-shadow:0 10px 28px rgba(0,103,217,.08)}.sp-table table{width:100%;min-width:1900px;border-collapse:separate;border-spacing:0}.sp-table th,.sp-table td{padding:8px 10px;border-right:1px solid #e1edf9;border-bottom:1px solid #e1edf9;text-align:left;white-space:nowrap;font-size:12px;color:var(--ops-text,#232323)}.sp-table th{position:sticky;top:0;z-index:1;background:#eef7ff;color:var(--ops-primary,#0067d9);font-size:11px;font-weight:900;text-transform:none}.sp-table td:first-child,.sp-table th:first-child{position:sticky;left:0;z-index:2;background:#fff;font-weight:900}.sp-table th:first-child{z-index:3;background:#eef7ff}.customer-group{display:grid;gap:8px;padding:10px;border:1px solid #cfe1f5;border-radius:8px;background:#eef7ff}.customer-group-head{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:8px 10px;border:1px solid #d3e4f8;border-radius:7px;background:#fff}.customer-group-head div:first-child{display:grid;gap:2px;min-width:0}.customer-group-head span{color:var(--ops-muted,#5c6670);font-size:10px;font-weight:900;letter-spacing:.05em;text-transform:uppercase}.customer-group-head strong{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--ops-text,#232323);font-size:14px;font-weight:900}.group-stats,.summary-grid{display:flex;align-items:center;justify-content:flex-end;gap:6px;flex-wrap:wrap}.summary-grid{justify-content:flex-start}.summary-grid span{display:inline-flex;align-items:center;gap:6px;padding:7px 9px;border:1px solid #d3e4f8;border-radius:7px;background:#fff;color:var(--ops-text,#232323);font-size:13px;font-weight:900}.summary-grid i{color:var(--ops-muted,#5c6670);font-size:10px;font-style:normal;font-weight:900;text-transform:uppercase}.unbilled-row,.record-card{display:grid;gap:10px;align-items:stretch;padding:10px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;box-shadow:0 10px 28px rgba(0,103,217,.08)}.unbilled-row{grid-template-columns:142px 178px minmax(190px,.9fr) minmax(220px,1.1fr) minmax(330px,1.45fr) minmax(150px,.75fr)}.unbilled-row.without-billing{grid-template-columns:142px 178px minmax(190px,.9fr) minmax(220px,1.1fr) minmax(360px,1.7fr)}.unbilled-row.with-challan{grid-template-columns:132px 122px 150px minmax(170px,.8fr) minmax(200px,.95fr) minmax(290px,1.3fr) minmax(130px,.65fr)}.record-card{grid-template-columns:150px 160px minmax(220px,1fr) minmax(260px,1.15fr);grid-template-areas:"id status party location" "meta meta meta meta"}.unbilled-row section,.record-card section{min-width:0}.lr-panel,.challan-panel,.customer-panel,.billing-panel,.party-panel,.record-id-panel,.record-status-panel,.record-party-panel,.record-location-panel{display:grid;align-content:center;gap:4px}.record-id-panel{grid-area:id}.record-status-panel{grid-area:status}.record-party-panel{grid-area:party;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px}.record-location-panel{grid-area:location;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.record-meta-panel{grid-area:meta;display:flex;gap:7px;flex-wrap:wrap;min-width:0}.party-panel{grid-template-columns:minmax(0,1fr);gap:8px}.party-panel div,.record-party-panel div,.record-location-panel div{min-width:0}.record-location-panel div{display:grid;align-content:center;gap:4px;padding:8px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff}.lr-panel strong,.challan-panel strong,.customer-panel strong,.billing-panel strong,.branch-flow strong,.party-panel strong,.record-id-panel strong,.record-party-panel strong,.record-location-panel strong{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--ops-text,#232323);font-size:13px}.record-id-panel a,.lr-panel a{font-size:15px}.record-id-panel small,.lr-panel small{color:var(--ops-muted,#5c6670);font-size:12px}.lr-panel .lr-amount{display:inline-flex;align-items:center;width:max-content;padding:3px 7px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9);font-size:11px;font-weight:900}.eyebrow,.branch-flow span,.record-location-panel span,.amount-label{color:var(--ops-muted,#5c6670);font-size:10px;font-weight:900;letter-spacing:.04em;text-transform:uppercase}.record-status-panel>strong{font-size:18px;color:var(--ops-text,#232323)}.status-panel{display:grid;align-content:center;gap:7px}.status-chip{display:inline-flex;align-items:center;gap:6px;min-width:0}.status-chip i,.record-meta-panel i{display:inline-flex;align-items:center;min-height:18px;padding:0 5px;border-radius:5px;background:#e0f2fe;color:#075985;font-size:10px;font-style:normal;font-weight:900}.status-chip.pod i{background:#ffedd5;color:#9a3412}.pod-pill{display:inline-flex;padding:4px 8px;border-radius:999px;background:#fff7ed;color:#9a3412;font-size:12px;font-weight:900}.pod-pill.uploaded{background:#ecfdf5;color:#047857}.branch-flow{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.branch-flow div{display:grid;align-content:center;gap:4px;min-width:0;padding:8px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff}.branch-flow div:nth-child(3),.record-location-panel div:first-child{border-color:#bfe7ff;background:#f0f9ff}.record-meta-panel span{display:inline-flex;align-items:center;gap:5px;max-width:100%;padding:5px 7px;border:1px solid #e1edf9;border-radius:7px;background:#fbfdff;color:var(--ops-text,#232323);font-size:12px;font-weight:800}@media(max-width:1120px){.unbilled-row,.unbilled-row.without-billing,.unbilled-row.with-challan,.record-card{grid-template-columns:1fr 1fr}.record-card{grid-template-areas:"id status" "party location" "meta meta"}.branch-flow{grid-column:1/-1}.party-panel{grid-template-columns:repeat(2,minmax(0,1fr));grid-column:1/-1}}@media(max-width:720px){header{flex-direction:column}.drawer-actions{width:100%;justify-content:flex-start}.drawer-actions button,.drawer-actions .group-toggle{flex:1}.pager{justify-content:flex-start;flex-wrap:wrap}.customer-group-head{align-items:flex-start;flex-direction:column}.group-stats{justify-content:flex-start}.unbilled-row,.unbilled-row.without-billing,.unbilled-row.with-challan,.record-card{grid-template-columns:1fr}.record-card{grid-template-areas:"id" "status" "party" "location" "meta"}.branch-flow,.party-panel,.record-party-panel,.record-location-panel{grid-template-columns:1fr;grid-column:auto}}
  `]
})
export class FinanceDrilldownDrawerComponent {
  readonly pageSizes = [50, 100, 250, 500];
  readonly topayPaidPendingColumns: Array<{ key: keyof FinanceDrilldownRow | 'spLrStatus'; label: string }> = [
    { key: 'gcNo', label: 'GcNo' },
    { key: 'lrCreateDate', label: 'lr_create_date' },
    { key: 'fromBranch', label: 'from_branch' },
    { key: 'toBranch', label: 'to_branch' },
    { key: 'currentBranch', label: 'currunt_branch' },
    { key: 'consignee', label: 'consignee' },
    { key: 'consignor', label: 'consignor' },
    { key: 'billingParty', label: 'billing_party' },
    { key: 'billingStation', label: 'billing_station' },
    { key: 'deliveryType', label: 'delivery_type' },
    { key: 'lrType', label: 'lr_type' },
    { key: 'payType', label: 'pay_type' },
    { key: 'lrStatus', label: 'lr_status' },
    { key: 'larNo', label: 'lar_no' },
    { key: 'larDate', label: 'lar_date' },
    { key: 'lrTotalAmount', label: 'lr_total_amount' },
    { key: 'drsNo', label: 'drsno' },
    { key: 'drsDate', label: 'drsdate' },
    { key: 'setNo', label: 'setno' },
    { key: 'setDate', label: 'setdate' },
    { key: 'lrStatusText', label: 'LRStatus' }
  ];
  groupByCustomer = false;

  @Input() pageSize = 100;
  @Input() pageIndex = 1;
  @Input() totalRecords = 0;
  @Input() open = false;
  @Input() loading = false;
  @Input() title = '';
  @Input() cardType = '';
  @Input() rows: FinanceDrilldownRow[] = [];
  @Input() documentUrlBuilder: ((row: FinanceDrilldownRow, documentType: 'lr' | 'bill' | 'trip') => string) | null = null;
  @Output() closed = new EventEmitter<void>();
  @Output() exportRequested = new EventEmitter<void>();
  @Output() pageChanged = new EventEmitter<{ pageIndex: number; pageSize: number }>();
  @Output() documentNavigateRequested = new EventEmitter<{ row: FinanceDrilldownRow; documentType: 'lr' | 'bill' | 'trip' }>();

  documentHref(row: FinanceDrilldownRow, documentType: 'lr' | 'bill' | 'trip'): string {
    return this.documentUrlBuilder?.(row, documentType) ?? '';
  }

  criticalStatus(status: string): boolean {
    return /over|pending|breach|under/i.test(status);
  }

  primaryTitle(row: FinanceDrilldownRow): string {
    if (row.entityType === 'Challan' && row.billNo) {
      return row.billNo;
    }
    return row.lrNo
      || row.billNo
      || row.tripNo
      || row.customer
      || row.vendor
      || row.branch
      || row.entityType
      || '-';
  }

  primaryLabel(row: FinanceDrilldownRow): string {
    if (row.entityType === 'Challan' && row.billNo) {
      return 'Bill';
    }
    return row.entityType || 'Record';
  }

  showLrNoMeta(row: FinanceDrilldownRow): boolean {
    return !!row.lrNo && row.entityType !== 'LR';
  }

  showBillMeta(row: FinanceDrilldownRow): boolean {
    return !!row.billNo && !(row.entityType === 'Challan' && !!row.billNo);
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
    return this.cardType === 'pending-billing' || this.cardType === 'credit-cs' || this.hasLrRows();
  }

  useTopayPaidPendingLayout(): boolean {
    return this.cardType === 'today-topay-paid-recovery';
  }

  topayPaidPendingValue(row: FinanceDrilldownRow, key: keyof FinanceDrilldownRow | 'spLrStatus'): string | number {
    if (key === 'spLrStatus') {
      return row.lrStatusText || '-';
    }
    const value = row[key];
    if (value === null || value === undefined || value === '') {
      return '-';
    }
    return value as string | number;
  }

  isUnbilledDrilldown(): boolean {
    return this.cardType === 'pending-billing';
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
    const start = (this.pageIndex - 1) * this.pageSize;
    return this.rows.slice(start, start + this.pageSize);
  }

  private customerKey(row: FinanceDrilldownRow): string {
    return (row.customer || row.vendor || row.consignor || row.consignee || 'Unassigned').trim() || 'Unassigned';
  }

  customerGroups(): FinanceCustomerGroup[] {
    const groupMap = new Map<string, FinanceCustomerGroup>();
    this.rows.forEach((row) => {
      const customer = this.customerKey(row);
      const group = groupMap.get(customer) ?? {
        customer,
        rows: [],
        amount: 0,
        totalAmount: 0,
        balanceAmount: 0,
        receivedAmount: 0,
        paidAmount: 0,
        referenceAmount: 0,
        packages: 0,
        pendingDays: 0,
        overdueDays: 0,
        challanCount: 0
      };
      group.rows.push(row);
      group.amount += Number(row.amount || 0);
      group.totalAmount += Number(row.totalAmount || 0);
      group.balanceAmount += Number(row.balanceAmount || row.balance || 0);
      group.receivedAmount += Number(row.receivedAmount || 0);
      group.paidAmount += Number(row.paydAmount || 0);
      group.referenceAmount += Number(row.referenceAmount || 0);
      group.packages += Number((row as any).packages || 0);
      group.pendingDays += Number(row.pendingDays || 0);
      group.overdueDays += Number(row.overdueDays || 0);
      group.challanCount += Number(row.challanCount || 0);
      groupMap.set(customer, group);
    });

    return Array.from(groupMap.values()).sort((left, right) => {
      const amountDiff = right.amount - left.amount;
      return amountDiff || left.customer.localeCompare(right.customer);
    });
  }

  trackCustomerGroup(_: number, group: FinanceCustomerGroup): string {
    return group.customer;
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
    const end = Math.min(start + this.visibleRows().length - 1, total);
    return `Showing ${start}-${end} of ${total} records`;
  }

  pageCount(): number {
    return Math.max(1, Math.ceil(this.totalRecordCount() / this.pageSize));
  }

  totalRecordCount(): number {
    return this.totalRecords || this.rows.length;
  }

  showPager(): boolean {
    return !this.loading && this.totalRecordCount() > this.pageSize;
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

  trackDrilldownRow(index: number, row: FinanceDrilldownRow): number | string {
    return row.rowId || row.lrNo || row.billNo || row.tripNo || `${row.entityType}-${index}`;
  }
}
