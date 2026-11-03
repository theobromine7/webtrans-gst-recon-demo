import { Directive, ElementRef, OnDestroy, OnInit } from '@angular/core';

/**
 * Teleports the host element to <body> while it is in the DOM, and removes it again on destroy.
 *
 * Why: our custom sheets (.modal-overlay / .modal-popup) are position:fixed but are rendered with
 * *ngIf INSIDE the page, below .cn-entry-container — an overflow-y:auto scroller that also sets
 * -webkit-overflow-scrolling: touch. On iOS WKWebView a touch-scroller becomes the containing block
 * for position:fixed descendants, so the sheet is measured from the SCROLLED content instead of the
 * viewport: it opens at the scroll offset and its backdrop covers only the scrolled region. Desktop
 * and Android ignore that quirk, so fixed resolves to the viewport there and the bug never shows.
 *
 * Moving the node to <body> — which has no transformed or scrolling ancestor — makes fixed resolve
 * to the viewport on iOS too. It is a visual no-op on Android/web (fixed already pointed at the
 * viewport). All bindings, event handlers, global styles and emulated component styles travel with
 * the node, and none of the sheet CSS depends on a .cn-entry-container / ion-content ancestor, so the
 * move is safe.
 *
 * Note on cleanup: Angular's view destruction removes a node via its *current* parentNode, so after
 * the move it still detaches correctly; removing it here as well is defensive and guarded.
 */
@Directive({
  selector: '[appBodyPortal]',
  standalone: true,
})
export class BodyPortalDirective implements OnInit, OnDestroy {
  constructor(private readonly el: ElementRef<HTMLElement>) {}

  ngOnInit(): void {
    document.body.appendChild(this.el.nativeElement);
  }

  ngOnDestroy(): void {
    this.el.nativeElement.remove();
  }
}
