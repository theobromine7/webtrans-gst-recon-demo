import {
  AfterViewInit,
  Directive,
  ElementRef,
  HostListener,
  NgZone,
  OnDestroy,
  Renderer2,
} from '@angular/core';

@Directive({
  selector: 'select.form-select, select.form-control',
})
export class StyledSelectDirective implements AfterViewInit, OnDestroy {
  private panel: HTMLElement | null = null;
  private optionsContainer: HTMLElement | null = null;
  private removeResize: (() => void) | null = null;
  private removeScroll: (() => void) | null = null;
  private removePanelListeners: Array<() => void> = [];
  private removeCapturedListeners: Array<() => void> = [];
  private pendingSelectedIndexes = new Set<number>();
  private searchRenderTimer: number | null = null;

  constructor(
    private elementRef: ElementRef<HTMLSelectElement>,
    private renderer: Renderer2,
    private ngZone: NgZone
  ) {}

  ngAfterViewInit(): void {
    this.renderer.addClass(this.elementRef.nativeElement, 'webtrans-styled-select');
  }

  ngOnDestroy(): void {
    this.closePanel();
  }

  @HostListener('mousedown', ['$event'])
  onMouseDown(event: MouseEvent): void {
    const selectElement = this.elementRef.nativeElement;

    if (selectElement.disabled) {
      return;
    }

    event.preventDefault();
    event.stopPropagation();
    selectElement.focus();
    this.togglePanel();
  }

  @HostListener('keydown', ['$event'])
  onKeyDown(event: KeyboardEvent): void {
    if (this.elementRef.nativeElement.disabled) {
      return;
    }

    if (event.key === 'Enter' || event.key === ' ' || event.key === 'ArrowDown') {
      event.preventDefault();
      this.openPanel();
      return;
    }

    if (event.key === 'Escape') {
      this.closePanel();
    }
  }

  private togglePanel(): void {
    this.panel ? this.closePanel() : this.openPanel();
  }

  private openPanel(): void {
    const selectElement = this.elementRef.nativeElement;

    if (this.panel || selectElement.options.length === 0) {
      return;
    }

    this.closeOtherPanels();
    this.pendingSelectedIndexes = this.getSelectedIndexes();

    const panel = this.renderer.createElement('div') as HTMLElement;
    this.renderer.addClass(panel, 'webtrans-select-panel');
    this.renderer.setAttribute(panel, 'role', 'listbox');

    if (selectElement.multiple) {
      this.renderer.addClass(panel, 'is-multi');
      this.renderer.setAttribute(panel, 'aria-multiselectable', 'true');
    }

    this.appendToolbar(panel);
    this.appendOptions(panel);

    if (selectElement.multiple) {
      this.appendFooter(panel);
    }

    this.renderer.appendChild(document.body, panel);
    this.panel = panel;
    this.positionPanel();
    this.bindCloseEvents();

    const selectedOption = panel.querySelector('.webtrans-select-option.is-selected');
    if (selectedOption) {
      selectedOption.scrollIntoView({ block: 'nearest' });
    }
  }

  private appendToolbar(panel: HTMLElement): void {
    const toolbar = this.renderer.createElement('div') as HTMLElement;
    const searchInput = this.renderer.createElement('input') as HTMLInputElement;
    const clearButton = this.renderer.createElement('button') as HTMLButtonElement;

    this.renderer.addClass(toolbar, 'webtrans-select-toolbar');
    this.renderer.addClass(searchInput, 'webtrans-select-search');
    this.renderer.setAttribute(searchInput, 'type', 'text');
    this.renderer.setAttribute(searchInput, 'placeholder', 'Search');
    this.renderer.setAttribute(searchInput, 'autocomplete', 'off');

    this.renderer.addClass(clearButton, 'webtrans-select-clear');
    this.renderer.setAttribute(clearButton, 'type', 'button');
    this.renderer.setProperty(clearButton, 'textContent', 'Clear');

    this.removePanelListeners.push(this.renderer.listen(searchInput, 'input', () => {
      this.scheduleRenderOptions(searchInput.value);
    }));

    this.removePanelListeners.push(this.renderer.listen(clearButton, 'click', (event: MouseEvent) => {
      event.preventDefault();
      event.stopPropagation();
      this.clearSelection();
    }));

    this.renderer.appendChild(toolbar, searchInput);
    this.renderer.appendChild(toolbar, clearButton);
    this.renderer.appendChild(panel, toolbar);

    window.setTimeout(() => searchInput.focus());
  }

  private appendOptions(panel: HTMLElement): void {
    const optionsContainer = this.renderer.createElement('div') as HTMLElement;
    this.renderer.addClass(optionsContainer, 'webtrans-select-options');

    this.removePanelListeners.push(this.renderer.listen(optionsContainer, 'click', (event: MouseEvent) => {
      this.handleOptionContainerClick(event);
    }));

    this.renderer.appendChild(panel, optionsContainer);
    this.optionsContainer = optionsContainer;
    this.renderOptions('');
  }

  private appendFooter(panel: HTMLElement): void {
    const footer = this.renderer.createElement('div') as HTMLElement;
    const doneButton = this.renderer.createElement('button') as HTMLButtonElement;

    this.renderer.addClass(footer, 'webtrans-select-footer');
    this.renderer.addClass(doneButton, 'webtrans-select-done');
    this.renderer.setAttribute(doneButton, 'type', 'button');
    this.renderer.setProperty(doneButton, 'textContent', 'Done');

    this.removePanelListeners.push(this.renderer.listen(doneButton, 'click', (event: MouseEvent) => {
      event.preventDefault();
      event.stopPropagation();
      this.applyMultiSelection();
      this.closePanel();
    }));

    this.renderer.appendChild(footer, doneButton);
    this.renderer.appendChild(panel, footer);
  }

  private renderOptions(searchText: string): void {
    if (!this.optionsContainer) {
      return;
    }

    this.optionsContainer.innerHTML = '';

    const normalizedSearch = searchText.trim().toLowerCase();
    const fragment = document.createDocumentFragment();
    let visibleCount = 0;

    Array.from(this.elementRef.nativeElement.options).forEach((option, index) => {
      const optionText = (option.textContent || '').trim();

      if (normalizedSearch && !optionText.toLowerCase().includes(normalizedSearch)) {
        return;
      }

      visibleCount++;
      fragment.appendChild(this.createOptionElement(option, index, optionText));
    });

    if (visibleCount === 0) {
      const emptyState = this.renderer.createElement('div') as HTMLElement;
      this.renderer.addClass(emptyState, 'webtrans-select-empty');
      this.renderer.setProperty(emptyState, 'textContent', 'No options found');
      fragment.appendChild(emptyState);
    }

    this.optionsContainer.appendChild(fragment);
  }

  private createOptionElement(option: HTMLOptionElement, index: number, optionText: string): HTMLElement {
    const selectElement = this.elementRef.nativeElement;
    const item = this.renderer.createElement('button') as HTMLButtonElement;
    const check = this.renderer.createElement('span') as HTMLElement;
    const label = this.renderer.createElement('span') as HTMLElement;
    const isSelected = selectElement.multiple
      ? this.pendingSelectedIndexes.has(index)
      : index === selectElement.selectedIndex;

    this.renderer.addClass(item, 'webtrans-select-option');
    this.renderer.setAttribute(item, 'type', 'button');
    this.renderer.setAttribute(item, 'role', 'option');
    this.renderer.setAttribute(item, 'data-index', index.toString());
    this.renderer.setAttribute(item, 'aria-selected', isSelected ? 'true' : 'false');

    this.renderer.addClass(check, 'webtrans-select-check');
    this.renderer.setProperty(check, 'textContent', isSelected ? '✓' : '');
    this.renderer.addClass(label, 'webtrans-select-option-text');
    this.renderer.setProperty(label, 'textContent', optionText);

    if (option.disabled) {
      this.renderer.addClass(item, 'is-disabled');
      this.renderer.setAttribute(item, 'disabled', 'true');
    }

    if (isSelected) {
      this.renderer.addClass(item, 'is-selected');
    }

    this.renderer.appendChild(item, check);
    this.renderer.appendChild(item, label);

    return item;
  }

  private handleOptionContainerClick(event: MouseEvent): void {
    event.preventDefault();
    event.stopPropagation();

    const target = event.target as Element;
    const item = target.closest('.webtrans-select-option') as HTMLElement | null;

    if (!item || item.classList.contains('is-disabled')) {
      return;
    }

    const index = Number(item.getAttribute('data-index'));

    if (!Number.isFinite(index)) {
      return;
    }

    if (this.elementRef.nativeElement.multiple) {
      this.toggleMultiOption(index);
    } else {
      this.selectOption(index);
    }
  }

  private scheduleRenderOptions(searchText: string): void {
    if (this.searchRenderTimer !== null) {
      window.clearTimeout(this.searchRenderTimer);
    }

    this.searchRenderTimer = window.setTimeout(() => {
      this.searchRenderTimer = null;
      this.renderOptions(searchText);
    }, 80);
  }

  private toggleMultiOption(index: number): void {
    if (this.pendingSelectedIndexes.has(index)) {
      this.pendingSelectedIndexes.delete(index);
    } else {
      this.pendingSelectedIndexes.add(index);
    }

    this.updateRenderedOption(index);
  }

  private updateRenderedOption(index: number): void {
    const optionElement = this.optionsContainer?.querySelector(`[data-index="${index}"]`) as HTMLElement | null;

    if (!optionElement) {
      return;
    }

    const isSelected = this.pendingSelectedIndexes.has(index);
    const check = optionElement.querySelector('.webtrans-select-check');

    optionElement.classList.toggle('is-selected', isSelected);
    optionElement.setAttribute('aria-selected', isSelected ? 'true' : 'false');

    if (check) {
      check.textContent = isSelected ? '✓' : '';
    }
  }

  private clearSelection(): void {
    const selectElement = this.elementRef.nativeElement;

    if (selectElement.multiple) {
      this.pendingSelectedIndexes.clear();
      this.applyMultiSelection();
      this.renderOptions((this.panel?.querySelector('.webtrans-select-search') as HTMLInputElement | null)?.value || '');
      return;
    }

    const placeholderIndex = Array.from(selectElement.options).findIndex((option) => {
      const text = (option.textContent || '').trim().toLowerCase();
      return option.value === '' || text === 'please select' || text === 'select';
    });

    selectElement.selectedIndex = placeholderIndex > -1 ? placeholderIndex : -1;
    this.dispatchSelectEvents();
    this.closePanel();
  }

  private applyMultiSelection(): void {
    const selectElement = this.elementRef.nativeElement;

    Array.from(selectElement.options).forEach((option, index) => {
      option.selected = this.pendingSelectedIndexes.has(index);
    });

    this.dispatchSelectEvents();
  }

  private positionPanel(): void {
    if (!this.panel) {
      return;
    }

    const selectElement = this.elementRef.nativeElement;
    const rect = selectElement.getBoundingClientRect();
    const viewportSpaceBelow = window.innerHeight - rect.bottom - 8;
    const viewportSpaceAbove = rect.top - 8;
    const maxHeight = Math.min(260, Math.max(168, viewportSpaceBelow));
    const openAbove = viewportSpaceBelow < 168 && viewportSpaceAbove > viewportSpaceBelow;

    this.renderer.setStyle(this.panel, 'left', `${rect.left + window.scrollX}px`);
    this.renderer.setStyle(this.panel, 'width', `${Math.max(rect.width, 220)}px`);
    this.renderer.setStyle(this.panel, 'max-height', `${openAbove ? Math.min(260, viewportSpaceAbove) : maxHeight}px`);
    this.renderer.setStyle(this.panel, 'top', openAbove
      ? `${rect.top + window.scrollY - this.panel.offsetHeight - 4}px`
      : `${rect.bottom + window.scrollY + 4}px`);
  }

  private selectOption(index: number): void {
    this.elementRef.nativeElement.selectedIndex = index;
    this.dispatchSelectEvents();
    this.closePanel();
  }

  private dispatchSelectEvents(): void {
    const selectElement = this.elementRef.nativeElement;
    selectElement.dispatchEvent(new Event('change', { bubbles: true }));
    selectElement.dispatchEvent(new Event('input', { bubbles: true }));
  }

  private closePanel(): void {
    if (this.panel) {
      this.renderer.removeChild(document.body, this.panel);
      this.panel = null;
    }

    this.optionsContainer = null;
    this.removePanelListeners.forEach((removeListener) => removeListener());
    this.removePanelListeners = [];

    if (this.removeResize) {
      this.removeResize();
      this.removeResize = null;
    }

    if (this.removeScroll) {
      this.removeScroll();
      this.removeScroll = null;
    }

    this.removeCapturedListeners.forEach((removeListener) => removeListener());
    this.removeCapturedListeners = [];

    if (this.searchRenderTimer !== null) {
      window.clearTimeout(this.searchRenderTimer);
      this.searchRenderTimer = null;
    }

    this.pendingSelectedIndexes.clear();
  }

  private closeOtherPanels(): void {
    document.querySelectorAll('.webtrans-select-panel').forEach((panel) => {
      panel.parentElement?.removeChild(panel);
    });
  }

  private bindCloseEvents(): void {
    this.ngZone.runOutsideAngular(() => {
      setTimeout(() => {
        this.addCapturedOutsideListener('mousedown');
        this.addCapturedOutsideListener('click');
        this.bindSidebarCloseEvents();
        this.bindPanelSidebarOverlapClose();
      });

      this.removeResize = this.renderer.listen('window', 'resize', () => {
        this.ngZone.run(() => this.closePanel());
      });

      this.removeScroll = this.renderer.listen('window', 'scroll', () => {
        this.ngZone.run(() => this.closePanel());
      });
    });
  }

  private addCapturedOutsideListener(eventName: string): void {
    const listener = (event: Event) => {
      if (!this.panel) {
        return;
      }

      const selectElement = this.elementRef.nativeElement;
      const target = event.target as Node;

      if (this.panel.contains(target) || selectElement.contains(target)) {
        return;
      }

      this.ngZone.run(() => this.closePanel());
    };

    document.addEventListener(eventName, listener, true);
    this.removeCapturedListeners.push(() => document.removeEventListener(eventName, listener, true));
  }

  private bindSidebarCloseEvents(): void {
    const sidebar = document.getElementById('sidebar');
    const toggleButton = document.querySelector('.navbar-toggler');
    const close = () => this.ngZone.run(() => this.closePanel());

    if (sidebar) {
      ['pointerenter', 'mouseenter', 'transitionstart'].forEach((eventName) => {
        sidebar.addEventListener(eventName, close, true);
        this.removeCapturedListeners.push(() => sidebar.removeEventListener(eventName, close, true));
      });
    }

    if (toggleButton) {
      toggleButton.addEventListener('click', close, true);
      this.removeCapturedListeners.push(() => toggleButton.removeEventListener('click', close, true));
    }
  }

  private bindPanelSidebarOverlapClose(): void {
    if (!this.panel) {
      return;
    }

    const panelElement = this.panel;
    const listener = (event: PointerEvent) => {
      const sidebar = document.getElementById('sidebar');

      if (!sidebar) {
        return;
      }

      const sidebarRect = sidebar.getBoundingClientRect();
      const overSidebarArea = event.clientX >= sidebarRect.left
        && event.clientX <= sidebarRect.right
        && event.clientY >= sidebarRect.top
        && event.clientY <= sidebarRect.bottom;

      if (overSidebarArea) {
        this.ngZone.run(() => this.closePanel());
      }
    };

    panelElement.addEventListener('pointermove', listener, { passive: true });
    this.removeCapturedListeners.push(() => panelElement.removeEventListener('pointermove', listener));
  }

  private getSelectedIndexes(): Set<number> {
    const selectedIndexes = new Set<number>();
    Array.from(this.elementRef.nativeElement.options).forEach((option, index) => {
      if (option.selected) {
        selectedIndexes.add(index);
      }
    });

    return selectedIndexes;
  }
}
