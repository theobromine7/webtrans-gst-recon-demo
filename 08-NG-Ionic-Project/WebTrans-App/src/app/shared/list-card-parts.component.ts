import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, Component, EventEmitter, Input, Output } from '@angular/core';
import { IonIcon } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { documentTextOutline, printOutline } from 'ionicons/icons';

/**
 * The print action on a list card: same label, icon and size on every list.
 * It stops the click from also opening the card.
 */
@Component({
  selector: 'app-list-sticker-button',
  standalone: true,
  imports: [IonIcon],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <button type="button" class="list-sticker" [attr.aria-label]="ariaLabel" (click)="onClick($event)"
      (keydown.enter)="$event.stopPropagation()">
      <ion-icon name="print-outline" aria-hidden="true"></ion-icon>{{ label }}
    </button>
  `,
  styles: [`
    :host { display:inline-flex; }
    .list-sticker {
      height:30px; padding:0 10px; display:inline-flex; align-items:center; gap:5px;
      border:1px solid rgba(var(--ion-color-primary-rgb), .28); border-radius:10px;
      background:rgba(var(--ion-color-primary-rgb), .08); color:var(--ion-color-primary);
      font:inherit; font-size:12px; font-weight:700; line-height:1; white-space:nowrap; cursor:pointer;
    }
    .list-sticker ion-icon { font-size:15px; }
    .list-sticker:active { filter:brightness(.95); }
    .list-sticker:focus-visible { outline:2px solid var(--ion-color-primary); outline-offset:1px; }
  `],
})
export class ListStickerButtonComponent {
  @Input() label = 'Sticker';
  @Input() ariaLabel = 'Print sticker';
  @Output() pressed = new EventEmitter<void>();

  constructor() { addIcons({ printOutline }); }

  onClick(event: Event): void {
    event.stopPropagation();
    this.pressed.emit();
  }
}

/** Empty / error state shown in the list area. */
@Component({
  selector: 'app-list-empty',
  standalone: true,
  imports: [CommonModule, IonIcon],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="empty-state" [attr.role]="error ? 'alert' : null">
      <div class="empty-icon"><ion-icon [name]="icon" aria-hidden="true"></ion-icon></div>
      <h3>{{ title }}</h3>
      <p *ngIf="message">{{ message }}</p>
    </div>
  `,
})
export class ListEmptyStateComponent {
  @Input() icon = 'document-text-outline';
  @Input() title = 'Nothing found';
  @Input() message = 'Try a different search term or switch tabs.';
  @Input() error = false;

  constructor() { addIcons({ documentTextOutline }); }
}
