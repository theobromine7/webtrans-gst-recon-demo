import { Component, EventEmitter, Input, Output } from '@angular/core';
import { ParkedManifestRow } from '../branch-operations.models';

@Component({
  selector: 'app-parked-manifest-grid',
  template: `
    <section class="manifest-panel">
      <div class="panel-heading">
        <div>
          <span>Parked manifest</span>
          <strong>{{ manifests.length }} parked LHS from park dispatch</strong>
        </div>
      </div>

      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>LHS No</th>
              <th>Vehicle</th>
              <th>Driver</th>
              <th>Route</th>
              <th>Current branch</th>
              <th>GDM</th>
              <th>Current load</th>
              <th>Unload space</th>
              <th>Status</th>
              <th>Aging</th>
            </tr>
          </thead>
          <tbody>
            <tr *ngFor="let manifest of manifests">
              <th>
                <button type="button" (click)="manifestSelected.emit(manifest)">
                  {{ manifest.manifestId }}
                </button>
                <small>{{ manifest.manifestDate | date:'dd MMM' }}</small>
              </th>
              <td>
                <span>{{ manifest.vehicleNo }}</span>
                <small>{{ manifest.vehicleType }}</small>
              </td>
              <td>
                <span>{{ manifest.driverName }}</span>
                <small>{{ manifest.driverMobile }}</small>
              </td>
              <td>
                <span>{{ manifest.fromBranch }}</span>
                <small>{{ manifest.toBranch }}</small>
              </td>
              <td>{{ manifest.currentBranch }}</td>
              <td>{{ manifest.lrCount | number }}</td>
              <td>{{ (manifest.currentLoad || manifest.weight) | number:'1.0-0' }}</td>
              <td>{{ manifest.unloadSpace | number:'1.0-0' }}</td>
              <td>{{ manifest.currentStatus }}</td>
              <td><b [class]="manifest.priority.toLowerCase()">{{ manifest.aging }}</b></td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>
  `,
  styles: [`
    .manifest-panel{min-width:0;padding:18px;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px;background:#fff;box-shadow:0 14px 32px rgba(0,103,217,.08)}.panel-heading{margin-bottom:16px;padding-bottom:12px;border-bottom:1px solid var(--ops-border,#d3e4f8)}.panel-heading span{color:var(--ops-primary-dark,#024282);font-size:12px;font-weight:900;text-transform:uppercase}.panel-heading strong{display:block;margin-top:4px;color:var(--ops-text,#232323);font-size:18px}.table-wrap{overflow:auto;border:1px solid var(--ops-border,#d3e4f8);border-radius:8px}table{width:100%;border-collapse:collapse;font-size:13px}th,td{padding:11px 12px;border-bottom:1px solid var(--ops-border,#d3e4f8);text-align:left;vertical-align:top;white-space:nowrap}thead th{position:sticky;top:0;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-text,#232323);box-shadow:inset 0 -1px 0 var(--ops-border,#d3e4f8)}tbody tr:hover{background:#f8fbff}tbody th,td span{font-weight:900}small{display:block;margin-top:3px;color:var(--ops-muted,#5c6670);font-size:12px;font-weight:700}button{padding:0;border:0;background:transparent;color:var(--ops-primary,#0067d9);font:inherit;font-weight:900;text-decoration:underline;text-underline-offset:3px;cursor:pointer}b{display:inline-flex;min-width:48px;justify-content:center;padding:5px 8px;border-radius:999px;background:var(--ops-primary-soft,#edf5ff);color:var(--ops-primary,#0067d9)}.amber{background:var(--ops-warning-soft,#fff8dc);color:#996a09}.red{background:var(--ops-danger-soft,#fff1f2);color:var(--ops-danger-dark,#be123c)}
  `]
})
export class ParkedManifestGridComponent {
  @Input() manifests: ParkedManifestRow[] = [];
  @Output() manifestSelected = new EventEmitter<ParkedManifestRow>();
}
