import { CommonModule } from '@angular/common';
import { Component, EventEmitter, HostBinding, Input, OnDestroy, OnInit, Output } from '@angular/core';
import { Router } from '@angular/router';
import { IonFabButton, IonIcon } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { add } from 'ionicons/icons';

@Component({
  selector: 'app-list-create-fab',
  standalone: true,
  imports: [CommonModule, IonFabButton, IonIcon],
  template: `
    <ion-fab-button *ngIf="allowed" class="fab-accent" type="button"
      [attr.aria-label]="label" (click)="openEntry()">
      <ion-icon name="add" aria-hidden="true"></ion-icon>
    </ion-fab-button>
  `,
  styleUrls: ['./list-create-fab.component.scss']
})
export class ListCreateFabComponent implements OnInit, OnDestroy {
  @Input() route = '';
  @Input() queryParams: Record<string, unknown> = { EntityRowId: -1 };
  @Input() label = 'New entry';
  @Input() allowed = true;
  /** Bind when a page opens a new entry its own way (e.g. a fresh scan-draft id); the route is then not used. */
  @Output() create = new EventEmitter<void>();
  @HostBinding('class.keyboard-open') keyboardOpen = false;

  private readonly viewportChanged = () => this.updateKeyboardState();

  constructor(private readonly router: Router) { addIcons({ add }); }

  ngOnInit(): void {
    globalThis.visualViewport?.addEventListener('resize', this.viewportChanged);
    this.updateKeyboardState();
  }

  ngOnDestroy(): void {
    globalThis.visualViewport?.removeEventListener('resize', this.viewportChanged);
  }

  openEntry(): void {
    if (!this.allowed) return;
    if (this.create.observed) { this.create.emit(); return; }
    if (!this.route) return;
    void this.router.navigate([this.route], { queryParams: this.queryParams });
  }

  private updateKeyboardState(): void {
    const viewport = globalThis.visualViewport;
    this.keyboardOpen = !!viewport && globalThis.innerHeight - viewport.height > 120;
  }
}
