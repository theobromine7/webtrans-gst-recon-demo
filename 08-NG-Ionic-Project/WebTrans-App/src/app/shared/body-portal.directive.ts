import { Directive, ElementRef, OnDestroy, OnInit } from '@angular/core';

/**
 * Teleports the host element up to <ion-app> while it is in the DOM, and removes it again on destroy.
 *
 * Why move it at all: our custom sheets (.modal-overlay / .modal-popup) are position:fixed but are
 * rendered with *ngIf INSIDE the page, below .cn-entry-container — an overflow-y:auto scroller that
 * also sets -webkit-overflow-scrolling: touch. On iOS WKWebView a touch-scroller becomes the
 * containing block for position:fixed descendants, so the sheet is measured from the SCROLLED content
 * instead of the viewport: it opens at the scroll offset and its backdrop covers only the scrolled
 * region. Desktop and Android ignore that quirk, so fixed resolves to the viewport there anyway.
 *
 * Why <ion-app> and not <body>: <ion-app> is a direct, viewport-sized, non-scrolled child of the
 * document (position:absolute; inset:0; contain:size layout style; z-index:0), so moving the sheet
 * there still escapes the scroll container and fixes the iOS containing-block bug. Crucially,
 * `contain: layout` + a z-index make <ion-app> its own STACKING CONTEXT, and Ionic renders every
 * overlay (the lookup/select sheets opened from app-lookup-field via ModalController) INSIDE <ion-app>
 * at z-index ~20000. Portaling to <body> put the sheet OUTSIDE that context at z-index 9999, so it
 * painted above the whole ion-app subtree and those dropdowns opened *behind* it. Staying inside
 * <ion-app> keeps the sheet below Ionic's overlays (9999 < 20000), so dropdowns open above it again.
 *
 * Fallback to <body> if there is no <ion-app> (e.g. isolated unit test host). All bindings, event
 * handlers, global styles and emulated component styles travel with the node, and none of the sheet
 * CSS depends on a .cn-entry-container / ion-content ancestor, so the move is safe.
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
    const host = this.el.nativeElement;
    const target = host.closest('ion-app') ?? document.querySelector('ion-app') ?? document.body;
    target.appendChild(host);
  }

  ngOnDestroy(): void {
    this.el.nativeElement.remove();
  }
}
