import { CommonModule } from '@angular/common';
import { Component, Input, computed, inject, signal } from '@angular/core';
import { IonIcon } from '@ionic/angular';
import { addIcons } from 'ionicons';
import {
  gridOutline, barChartOutline, downloadOutline, documentTextOutline, gitCompareOutline,
} from 'ionicons/icons';
import { saveAs } from 'file-saver';
import { AiResultData } from 'src/framework/ai/chat/ai-chat.model';
import { featuresService } from 'src/framework/core/features.service';

type ResultView = 'table' | 'chart';

/**
 * Renders a tool's tabular result under an assistant answer: a Table / Chart toggle, a
 * self-contained SVG bar chart (no chart-lib dependency, themes with the chat), and export
 * to Excel (reusing the app's featuresService) or CSV. Columns are whatever the tool returned.
 */
@Component({
  selector: 'app-ai-result',
  standalone: true,
  imports: [CommonModule, IonIcon],
  template: `
  <div class="air" *ngIf="rows().length">
    <div class="air-head">
      <div class="air-title">
        <ion-icon name="git-compare-outline"></ion-icon>
        <span>{{ data.title || 'Result' }}</span>
        <span class="air-count">{{ data.rowCount ?? rows().length }} {{ (data.rowCount ?? rows().length) === 1 ? 'row' : 'rows' }}<ng-container *ngIf="data.truncated"> · showing {{ rows().length }}</ng-container></span>
      </div>
      <div class="air-tools">
        <div class="air-seg">
          <button type="button" [class.on]="view() === 'table'" (click)="view.set('table')" title="Table">
            <ion-icon name="grid-outline"></ion-icon>
          </button>
          <button type="button" [class.on]="view() === 'chart'" (click)="view.set('chart')" [disabled]="!canChart()" title="Chart">
            <ion-icon name="bar-chart-outline"></ion-icon>
          </button>
        </div>
        <button type="button" class="air-exp" (click)="exportExcel()" title="Download Excel">
          <ion-icon name="download-outline"></ion-icon> Excel
        </button>
        <button type="button" class="air-exp ghost" (click)="exportCsv()" title="Download CSV">
          <ion-icon name="document-text-outline"></ion-icon> CSV
        </button>
      </div>
    </div>

    <!-- Table -->
    <div class="air-table-wrap" *ngIf="view() === 'table'">
      <table class="air-table">
        <thead>
          <tr><th *ngFor="let c of columns()" [class.num]="isNumericCol(c)">{{ pretty(c) }}</th></tr>
        </thead>
        <tbody>
          <tr *ngFor="let r of rows()">
            <td *ngFor="let c of columns()" [class.num]="isNumericCol(c)">{{ fmt(r[c], c) }}</td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Chart (horizontal bars) -->
    <div class="air-chart" *ngIf="view() === 'chart' && canChart()">
      <div class="air-chart-ctl">
        <label>Measure</label>
        <select [value]="valueCol()" (change)="valueCol.set($any($event.target).value)">
          <option *ngFor="let c of numericCols()" [value]="c">{{ pretty(c) }}</option>
        </select>
      </div>
      <div class="air-bars">
        <div class="air-bar-row" *ngFor="let b of bars()">
          <span class="air-bar-label" [title]="b.label">{{ b.label }}</span>
          <div class="air-bar-track">
            <div class="air-bar-fill" [style.width.%]="b.pct" [class.neg]="b.value < 0"></div>
          </div>
          <span class="air-bar-val">{{ fmt(b.value, valueCol()) }}</span>
        </div>
      </div>
    </div>
  </div>
  `,
  styles: [`
    .air { margin-top: 12px; border: 1px solid var(--ai-border, #27314b); border-radius: 14px;
      background: var(--ai-surface, #141b2e); overflow: hidden; }
    .air-head { display: flex; align-items: center; justify-content: space-between; gap: 8px;
      padding: 10px 12px; border-bottom: 1px solid var(--ai-border, #27314b); flex-wrap: wrap; }
    .air-title { display: flex; align-items: center; gap: 7px; font-size: 13px; font-weight: 600;
      color: var(--ai-text, #e8ecf7); }
    .air-title ion-icon { font-size: 15px; color: var(--ai-accent, #5b86ff); }
    .air-count { font-size: 11px; font-weight: 500; color: var(--ai-muted, #8f99b3); margin-left: 2px; }
    .air-tools { display: flex; align-items: center; gap: 6px; }
    .air-seg { display: inline-flex; border: 1px solid var(--ai-border, #27314b); border-radius: 9px; overflow: hidden; }
    .air-seg button { border: none; background: transparent; color: var(--ai-muted, #8f99b3);
      width: 32px; height: 28px; display: grid; place-items: center; font-size: 15px; cursor: pointer; }
    .air-seg button.on { background: var(--ai-accent-soft, rgba(91,134,255,.16)); color: var(--ai-accent, #5b86ff); }
    .air-seg button:disabled { opacity: .35; cursor: default; }
    .air-exp { display: inline-flex; align-items: center; gap: 5px; border: 1px solid var(--ai-border, #27314b);
      background: transparent; color: var(--ai-text-dim, #c3cbe0); border-radius: 9px; padding: 5px 9px;
      font-size: 12px; font-weight: 600; cursor: pointer; }
    .air-exp ion-icon { font-size: 14px; }
    .air-exp:hover { border-color: var(--ai-accent, #5b86ff); color: var(--ai-text, #e8ecf7); }
    .air-exp.ghost { color: var(--ai-muted, #8f99b3); }

    .air-table-wrap { overflow-x: auto; max-height: 340px; overflow-y: auto; }
    .air-table { border-collapse: collapse; width: 100%; font-size: 12.5px; white-space: nowrap; }
    .air-table th, .air-table td { padding: 7px 11px; border-bottom: 1px solid var(--ai-border, #27314b); text-align: left; }
    .air-table th { position: sticky; top: 0; background: var(--ai-surface-2, #1b2339);
      color: var(--ai-text-dim, #c3cbe0); font-weight: 600; z-index: 1; }
    .air-table td { color: var(--ai-text, #e8ecf7); }
    .air-table td.num, .air-table th.num { text-align: right; font-variant-numeric: tabular-nums; }
    .air-table tbody tr:hover td { background: rgba(91,134,255,.06); }

    .air-chart { padding: 12px; }
    .air-chart-ctl { display: flex; align-items: center; gap: 8px; margin-bottom: 10px; font-size: 12px; color: var(--ai-muted,#8f99b3); }
    .air-chart-ctl select { background: var(--ai-field, #10172a); color: var(--ai-text, #e8ecf7);
      border: 1px solid var(--ai-border, #27314b); border-radius: 8px; padding: 4px 8px; font-size: 12px; }
    .air-bars { display: flex; flex-direction: column; gap: 7px; max-height: 320px; overflow-y: auto; }
    .air-bar-row { display: grid; grid-template-columns: 34% 1fr auto; align-items: center; gap: 9px; }
    .air-bar-label { font-size: 12px; color: var(--ai-text-dim, #c3cbe0); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
    .air-bar-track { background: var(--ai-field, #10172a); border-radius: 6px; height: 16px; overflow: hidden; }
    .air-bar-fill { height: 100%; border-radius: 6px; min-width: 2px;
      background: linear-gradient(90deg, #2a5ee0, #5b86ff); transition: width .35s ease; }
    .air-bar-fill.neg { background: linear-gradient(90deg, #e5484d, #f08a8d); }
    .air-bar-val { font-size: 12px; font-variant-numeric: tabular-nums; color: var(--ai-text, #e8ecf7); text-align: right; }
  `],
})
export class AiResultComponent {
  private readonly features = inject(featuresService);

  @Input({ required: true }) data!: AiResultData;

  readonly view = signal<ResultView>('table');
  readonly valueCol = signal<string>('');

  constructor() {
    addIcons({ gridOutline, barChartOutline, downloadOutline, documentTextOutline, gitCompareOutline });
  }

  readonly columns = computed(() => this.data?.columns ?? []);
  readonly rows = computed(() => this.data?.rows ?? []);

  private readonly numericColSet = computed(() => {
    const set = new Set<string>();
    for (const c of this.columns()) {
      const vals = this.rows().map((r) => r[c]).filter((v) => v !== null && v !== undefined && v !== '');
      if (vals.length && vals.every((v) => typeof v === 'number' || (typeof v === 'string' && v.trim() !== '' && isFinite(Number(v))))) {
        set.add(c);
      }
    }
    return set;
  });

  readonly numericCols = computed(() => this.columns().filter((c) => this.numericColSet().has(c)));
  readonly canChart = computed(() => this.numericCols().length > 0 && this.labelCol() != null);

  isNumericCol(c: string): boolean { return this.numericColSet().has(c); }

  /** First non-numeric column is the category/label; else the first column. */
  readonly labelCol = computed<string | null>(() => {
    const nonNum = this.columns().find((c) => !this.numericColSet().has(c));
    return nonNum ?? this.columns()[0] ?? null;
  });

  private readonly effValueCol = computed(() => {
    const picked = this.valueCol();
    const nums = this.numericCols();
    return picked && nums.includes(picked) ? picked : (nums[0] ?? '');
  });

  readonly bars = computed(() => {
    const label = this.labelCol();
    const val = this.effValueCol();
    if (!label || !val) return [] as { label: string; value: number; pct: number }[];
    const items = this.rows().slice(0, 25).map((r) => ({
      label: String(r[label] ?? '—'),
      value: Number(r[val] ?? 0) || 0,
    }));
    const max = Math.max(1, ...items.map((i) => Math.abs(i.value)));
    return items.map((i) => ({ ...i, pct: Math.round((Math.abs(i.value) / max) * 100) }));
  });

  pretty(col: string): string {
    return col.replace(/[_\-]+/g, ' ').replace(/\b\w/g, (m) => m.toUpperCase());
  }

  fmt(v: any, col: string): string {
    if (v === null || v === undefined || v === '') return '—';
    if (this.isNumericCol(col) && (typeof v === 'number' || isFinite(Number(v)))) {
      const n = Number(v);
      return Number.isInteger(n) ? n.toLocaleString('en-IN') : n.toLocaleString('en-IN', { maximumFractionDigits: 2 });
    }
    return String(v);
  }

  async exportExcel(): Promise<void> {
    try { await this.features.exportExcel(this.rows(), this.fileName()); }
    catch { void this.features.presentErrorToast?.('Could not export'); }
  }

  exportCsv(): void {
    const cols = this.columns();
    const esc = (v: any) => {
      const s = v === null || v === undefined ? '' : String(v);
      return /[",\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
    };
    const lines = [cols.map((c) => esc(this.pretty(c))).join(',')];
    for (const r of this.rows()) lines.push(cols.map((c) => esc(r[c])).join(','));
    const blob = new Blob(['﻿' + lines.join('\n')], { type: 'text/csv;charset=utf-8;' });
    saveAs(blob, `${this.fileName()}.csv`);
  }

  private fileName(): string {
    const base = (this.data?.title || 'WebTrans-AI').replace(/[^\w]+/g, '_');
    const stamp = new Date().toISOString().slice(0, 10);
    return `${base}_${stamp}`;
  }
}
