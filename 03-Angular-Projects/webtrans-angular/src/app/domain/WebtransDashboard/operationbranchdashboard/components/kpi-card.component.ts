import { Component, EventEmitter, Input, Output } from '@angular/core';
import { DashboardKpi } from '../branch-operations.models';

@Component({
  selector: 'app-kpi-card',
  template: `
    <button
      type="button"
      class="kpi-card"
      [class.good]="kpi.tone === 'good'"
      [class.watch]="kpi.tone === 'watch'"
      [class.critical]="kpi.tone === 'critical'"
      (click)="drilldown.emit(kpi)"
    >
      <span class="kpi-title"><i></i>{{ kpi.title }}</span>
      <strong>{{ kpi.count | number }}</strong>
      <small>{{ kpi.subtitle }}</small>
      <div class="kpi-meta">
        <b><span>Weight</span>{{ kpi.weight | number:'1.0-0' }} kg</b>
        <b><span>Pkg</span>{{ kpi.packages | number }}</b>
      </div>
    </button>
  `,
  styles: [`
    .kpi-card{position:relative;display:grid;gap:9px;align-content:space-between;min-height:150px;width:100%;min-width:0;padding:15px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;text-align:left;box-shadow:0 14px 32px rgba(0,103,217,.08);cursor:pointer;overflow:hidden;transition:transform .16s ease,border-color .16s ease,box-shadow .16s ease}.kpi-card::before{content:"";position:absolute;inset:0 0 auto;height:4px;background:#7b8794}.kpi-card::after{content:"";position:absolute;right:-24px;top:-28px;width:78px;height:78px;border:16px solid rgba(0,103,217,.08);border-radius:50%;pointer-events:none}.kpi-card:hover{transform:translateY(-2px);border-color:var(--ops-border-strong,#8fbdf0);box-shadow:0 18px 42px rgba(0,103,217,.13)}.kpi-card.good::before{background:var(--ops-primary,#0067d9)}.kpi-card.good::after{border-color:rgba(0,103,217,.12)}.kpi-card.watch::before{background:var(--ops-warning,#ff9c07)}.kpi-card.watch::after{border-color:rgba(255,156,7,.14)}.kpi-card.critical::before{background:var(--ops-danger,#dc3545)}.kpi-card.critical::after{border-color:rgba(220,53,69,.12)}.kpi-title{display:flex;align-items:center;gap:7px;min-width:0;color:var(--ops-muted,#5c6670);font-size:11px;font-weight:900;letter-spacing:0;text-transform:uppercase}.kpi-title i{flex:0 0 auto;width:8px;height:8px;border-radius:50%;background:#7b8794;box-shadow:0 0 0 4px rgba(123,135,148,.12)}.good .kpi-title i{background:var(--ops-primary,#0067d9);box-shadow:0 0 0 4px rgba(0,103,217,.13)}.watch .kpi-title i{background:var(--ops-warning,#ff9c07);box-shadow:0 0 0 4px rgba(255,156,7,.15)}.critical .kpi-title i{background:var(--ops-danger,#dc3545);box-shadow:0 0 0 4px rgba(220,53,69,.13)}.kpi-card strong{font-size:34px;line-height:.95;color:var(--ops-text,#232323);letter-spacing:0}.kpi-card small{min-height:31px;color:var(--ops-muted,#5c6670);font-size:12px;font-weight:800;line-height:1.35}.kpi-meta{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:7px;min-width:0}.kpi-meta b{display:grid;gap:2px;min-width:0;overflow:hidden;padding:7px 6px;border-radius:7px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-text,#232323);font-size:11px;font-weight:900;text-align:center;text-overflow:ellipsis;white-space:nowrap}.kpi-meta b span{color:var(--ops-muted,#5c6670);font-size:9px;font-weight:900;text-transform:uppercase}.kpi-meta b:last-child{color:var(--ops-primary,#0067d9)}
  `]
})
export class KpiCardComponent {
  @Input() kpi!: DashboardKpi;
  @Output() drilldown = new EventEmitter<DashboardKpi>();
}
