import { ChangeDetectionStrategy, Component, inject, signal } from '@angular/core';
import { ClientConfigService } from 'src/framework/core/client-config.service';

/**
 * The registered client's logo, sized by its parent box (object-fit: contain keeps any aspect
 * ratio). A logo that fails to load drops to the bundled WebTrans mark.
 */
@Component({
  selector: 'app-client-logo',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `<img [src]="failedSrc() === config.logoSrc() ? config.fallbackLogo : config.logoSrc()"
    [alt]="config.clientName() || 'WebTrans'" (error)="onError()" />`,
  styles: [`
    :host { display: block; width: 100%; height: 100%; min-height: 0; min-width: 0; }
    img { display: block; width: 100%; height: 100%; object-fit: contain; }
  `],
})
export class ClientLogoComponent {
  readonly config = inject(ClientConfigService);
  readonly failedSrc = signal('');
  onError(): void { this.failedSrc.set(this.config.logoSrc()); }
}
