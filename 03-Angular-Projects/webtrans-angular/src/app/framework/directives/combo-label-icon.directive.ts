import {
  AfterViewInit,
  Directive,
  ElementRef,
  NgZone,
  OnDestroy,
  Renderer2,
} from '@angular/core';

const SEARCH_ICON_CLASSES = ['fa', 'fa-search', 'search-icon'];

@Directive({
  selector: 'label.combo-dialog-label',
})
export class ComboLabelIconDirective implements AfterViewInit, OnDestroy {
  private retryTimers: number[] = [];

  constructor(
    private elementRef: ElementRef<HTMLLabelElement>,
    private renderer: Renderer2,
    private ngZone: NgZone
  ) {}

  ngAfterViewInit(): void {
    this.ngZone.runOutsideAngular(() => {
      [0, 100, 500].forEach((delay) => {
        const timerId = window.setTimeout(() => this.syncSearchIcon(), delay);
        this.retryTimers.push(timerId);
      });
    });
  }

  ngOnDestroy(): void {
    this.retryTimers.forEach((timerId) => window.clearTimeout(timerId));
    this.retryTimers = [];
  }

  private syncSearchIcon(): void {
    const label = this.elementRef.nativeElement;
    const targetId = label.getAttribute('for');
    const targetElement = targetId ? document.getElementById(targetId) : null;
    const shouldShowIcon = !!targetElement
      && targetElement.hasAttribute('data-xcombo')
      && targetElement.tagName.toLowerCase() !== 'select';

    const existingIcon = label.querySelector('i');

    if (!shouldShowIcon) {
      if (existingIcon) {
        this.renderer.removeChild(label, existingIcon);
      }

      return;
    }

    const icon = existingIcon || this.renderer.createElement('i');
    SEARCH_ICON_CLASSES.forEach((className) => this.renderer.addClass(icon, className));

    if (!existingIcon) {
      this.renderer.insertBefore(label, icon, label.firstChild);
    }
  }
}
