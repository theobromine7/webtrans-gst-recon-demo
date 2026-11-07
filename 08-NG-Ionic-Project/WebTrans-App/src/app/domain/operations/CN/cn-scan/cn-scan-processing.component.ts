import { CommonModule } from '@angular/common';
import { Component, computed, inject } from '@angular/core';
import { CnScanService } from './cn-scan.service';
import { CN_SCAN_STAGES } from './cn-scan.model';

/**
 * Full-screen AI processing overlay for the Scan-to-Create CN flow. Mounted once at
 * app root so it survives the Home -> CN Entry navigation. It is purely a view over
 * CnScanService's stage signals: Home drives capture/extract, CN Entry drives
 * mapping/dependents/completing, and each step advances on a real pipeline event
 * (never a timer or fake percentage). On failure it shows a Retry / Cancel state.
 */
@Component({
  selector: 'app-cn-scan-processing',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './cn-scan-processing.component.html',
  styleUrls: ['./cn-scan-processing.component.scss'],
})
export class CnScanProcessingComponent {
  private readonly svc = inject(CnScanService);

  readonly stages = CN_SCAN_STAGES;
  readonly stage = this.svc.stage;
  readonly error = this.svc.stageError;
  readonly image = this.svc.stageImage;

  readonly visible = computed(() => this.stage() !== null);
  private readonly activeIndex = computed(() => {
    const s = this.stage();
    return s ? this.stages.findIndex(x => x.key === s) : -1;
  });

  statusOf(i: number): 'done' | 'active' | 'pending' {
    const ai = this.activeIndex();
    if (i < ai) { return 'done'; }
    if (i === ai) { return 'active'; }
    return 'pending';
  }

  retry(): void { this.svc.retry(); }
  close(): void { this.svc.clearStage(); }
}
