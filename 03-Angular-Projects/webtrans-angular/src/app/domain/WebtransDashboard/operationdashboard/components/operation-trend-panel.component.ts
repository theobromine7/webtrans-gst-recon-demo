import { Component, EventEmitter, Input, Output } from '@angular/core';
import { TrendMetric, TrendMetricKey } from '../operation-dashboard.models';

@Component({
  selector: 'app-operation-trend-panel',
  template: `
    <section class="trend-panel">
      <div class="panel-heading">
        <div>
          <span>5 day LR trend</span>
          <strong>{{ metricLabel() }}</strong>
        </div>
        <div class="segmented">
          <button type="button" [class.is-active]="selectedMetric === 'lrCount'" (click)="setMetric('lrCount')">Count</button>
          <button type="button" [class.is-active]="selectedMetric === 'weight'" (click)="setMetric('weight')">Weight</button>
          <button type="button" [class.is-active]="selectedMetric === 'packages'" (click)="setMetric('packages')">Packages</button>
        </div>
      </div>

      <div class="combo-chart" *ngIf="trends.length">
        <svg viewBox="0 0 100 100" preserveAspectRatio="none" role="img">
          <line x1="0" y1="90" x2="100" y2="90" class="axis-line"></line>
          <polyline [attr.points]="linePoints()" class="trend-line"></polyline>
        </svg>
        <button
          type="button"
          class="bar"
          *ngFor="let trend of trends"
          [style.height.%]="barHeight(trend)"
          (click)="dateSelected.emit(trend)"
        >
          <span>{{ formatValue(metricValue(trend)) }}</span>
        </button>
      </div>

      <div class="date-axis">
        <span *ngFor="let trend of trends">{{ trend.dateLabel }}</span>
      </div>
    </section>
  `,
  styles: [`
    .trend-panel{min-width:0;padding:18px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;box-shadow:0 14px 32px rgba(0,103,217,.08)}.panel-heading{display:flex;justify-content:space-between;gap:14px;align-items:flex-start;margin-bottom:18px;padding-bottom:12px;border-bottom:1px solid var(--ops-border,#d3e4f8)}.panel-heading div:first-child{display:grid;gap:4px}.panel-heading span{color:var(--ops-primary-dark,#024282);font-size:12px;font-weight:900;text-transform:uppercase}.panel-heading strong{color:var(--ops-text,#232323);font-size:18px}.segmented{display:flex;gap:4px;padding:4px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:var(--ops-primary-soft,#edf5ff)}.segmented button{min-height:34px;padding:0 11px;border:0;border-radius:7px;background:transparent;color:var(--ops-muted,#5c6670);font-weight:900;cursor:pointer}.segmented button.is-active{background:var(--ops-primary,#0067d9);color:#fff;box-shadow:0 8px 16px rgba(0,103,217,.18)}.combo-chart{position:relative;display:grid;grid-template-columns:repeat(5,minmax(0,1fr));align-items:end;gap:16px;height:260px;padding:26px 12px 0;background:linear-gradient(180deg,#ffffff 0%,var(--ops-primary-soft,#edf5ff) 100%);border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;overflow:hidden}.combo-chart svg{position:absolute;inset:0;width:100%;height:100%;pointer-events:none}.axis-line{stroke:#d3e4f8;stroke-width:1}.trend-line{fill:none;stroke:var(--ops-primary,#0067d9);stroke-width:2.6;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 2px 3px rgba(0,103,217,.18))}.bar{position:relative;z-index:1;display:flex;align-items:flex-start;justify-content:center;min-height:14%;border:0;border-radius:8px 8px 0 0;background:var(--ops-primary,#0067d9);color:#fff;font-size:12px;font-weight:900;cursor:pointer;box-shadow:0 -1px 0 rgba(255,255,255,.8) inset}.bar:hover{background:var(--ops-primary-hover,#3183d5);color:#fff}.bar span{margin-top:-21px;padding:2px 6px;border-radius:999px;background:#ffffff;box-shadow:0 5px 12px rgba(0,103,217,.1);white-space:nowrap;color:var(--ops-text,#232323)}.date-axis{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:16px;margin-top:9px;color:var(--ops-muted,#5c6670);font-size:12px;font-weight:900;text-align:center}@media(max-width:760px){.panel-heading{flex-direction:column}.segmented{width:100%}.segmented button{flex:1}.combo-chart{gap:8px}}
  `]
})
export class OperationTrendPanelComponent {
  @Input() trends: TrendMetric[] = [];
  @Input() selectedMetric: TrendMetricKey = 'lrCount';
  @Output() metricChange = new EventEmitter<TrendMetricKey>();
  @Output() dateSelected = new EventEmitter<TrendMetric>();

  setMetric(metric: TrendMetricKey): void {
    this.metricChange.emit(metric);
  }

  metricValue(trend: TrendMetric): number {
    return Number(trend[this.selectedMetric]);
  }

  barHeight(trend: TrendMetric): number {
    const max = Math.max(...this.trends.map((item) => this.metricValue(item)), 1);
    return Math.max(14, (this.metricValue(trend) / max) * 82);
  }

  linePoints(): string {
    const max = Math.max(...this.trends.map((item) => this.metricValue(item)), 1);
    return this.trends.map((trend, index) => {
      const x = this.trends.length === 1 ? 50 : 8 + (index / (this.trends.length - 1)) * 84;
      const y = 88 - (this.metricValue(trend) / max) * 72;
      return `${x.toFixed(2)},${y.toFixed(2)}`;
    }).join(' ');
  }

  metricLabel(): string {
    if (this.selectedMetric === 'weight') {
      return 'Weight movement';
    }
    if (this.selectedMetric === 'packages') {
      return 'Package movement';
    }
    return 'LR count movement';
  }

  formatValue(value: number): string {
    return value.toLocaleString('en-IN', { maximumFractionDigits: 0 });
  }
}
