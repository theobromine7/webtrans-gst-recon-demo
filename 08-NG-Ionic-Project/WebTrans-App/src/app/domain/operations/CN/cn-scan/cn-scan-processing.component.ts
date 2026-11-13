import { CommonModule } from '@angular/common';
import { Component, computed, effect, inject } from '@angular/core';
import { CnScanService } from './cn-scan.service';
import { CN_SCAN_STAGES } from './cn-scan.model';

/**
 * Full-screen AI processing overlay for the Scan-to-Create CN flow. Mounted once at
 * app root so it survives the Home -> CN Entry navigation. It is purely a view over
 * CnScanService's stage signals: Home drives capture/extract, CN Entry drives
 * mapping/dependents/completing, and each step advances on a real pipeline event
 * (never a timer or fake percentage). On failure it shows a Retry / Cancel state.
 *
 * While it is visible it locks the page behind it (body gets `cn-scan-active`, see
 * global.scss) so a swipe can't scroll the dashboard or trigger its pull-to-refresh.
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

  /** 0-100 for the progress bar; the active step counts as half-complete. */
  readonly progress = computed(() => {
    const ai = this.activeIndex();
    if (ai < 0 || !this.stages.length) { return 0; }
    return Math.round(((ai + 0.5) / this.stages.length) * 100);
  });
  readonly activeLabel = computed(() => this.stages[this.activeIndex()]?.label || 'Reading your document');
  readonly activeSub = computed(() => this.stages[this.activeIndex()]?.sub || 'AI is extracting the details…');
  /** "Step 2 of 5" meta shown beside the percentage. */
  readonly stepOf = computed(() => {
    const ai = this.activeIndex();
    return ai < 0 ? '' : `Step ${ai + 1} of ${this.stages.length}`;
  });

  /** Right-hand pill text for each row: Done / Live / Queued (next up) / Pending. */
  statusText(i: number): string {
    const ai = this.activeIndex();
    if (i < ai) { return 'Done'; }
    if (i === ai) { return 'Live'; }
    if (i === ai + 1) { return 'Queued'; }
    return 'Pending';
  }

  constructor() {
    // Lock the dashboard behind the overlay: no background scroll, no pull-to-refresh.
    effect(() => {
      const on = this.visible();
      try { document.body.classList.toggle('cn-scan-active', on); } catch { /* SSR / no DOM */ }
    });
  }

  statusOf(i: number): 'done' | 'active' | 'pending' {
    const ai = this.activeIndex();
    if (i < ai) { return 'done'; }
    if (i === ai) { return 'active'; }
    return 'pending';
  }

  /** Swallow scroll/pull gestures that land on the overlay (belt-and-braces with touch-action:none). */
  blockTouch(ev: TouchEvent): void { try { ev.preventDefault(); } catch { /* passive */ } }

  retry(): void { this.svc.retry(); }
  close(): void { this.svc.clearStage(); }
}
