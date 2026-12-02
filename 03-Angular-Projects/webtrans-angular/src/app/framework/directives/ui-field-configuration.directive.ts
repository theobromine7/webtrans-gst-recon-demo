import {
  AfterViewInit,
  Directive,
  ElementRef,
  Input,
  NgZone,
  OnChanges,
  OnDestroy,
  SimpleChanges,
} from '@angular/core';

export interface UiFieldConfiguration {
  FieldKey: string;
  LabelText?: string | null;
  IsActive: boolean;
  IsRequired?: boolean | number | string;
}

/**
 * Applies database-owned labels and visibility to controls under one entry page.
 * Existing id/name values are the stable keys; a data-ui-field-key can be used only
 * when a composite control or section does not already expose one.
 */
@Directive({
  selector: '[appUiFieldConfiguration]',
})
export class UiFieldConfigurationDirective implements AfterViewInit, OnChanges, OnDestroy {
  @Input('appUiFieldConfiguration') configurations: UiFieldConfiguration[] = [];

  private observer?: MutationObserver;
  private viewReady = false;

  constructor(
    private elementRef: ElementRef<HTMLElement>,
    private ngZone: NgZone,
  ) { }

  ngAfterViewInit(): void {
    this.viewReady = true;
    this.applyConfiguration();

    this.ngZone.runOutsideAngular(() => {
      this.observer = new MutationObserver(() => this.applyConfiguration());
      this.observer.observe(this.elementRef.nativeElement, {
        childList: true,
        subtree: true,
      });
    });
  }

  ngOnChanges(_changes: SimpleChanges): void {
    if (this.viewReady) {
      this.applyConfiguration();
    }
  }

  ngOnDestroy(): void {
    this.observer?.disconnect();
  }

  private applyConfiguration(): void {
    const host = this.elementRef.nativeElement;
    const configByKey = new Map<string, UiFieldConfiguration>();

    (this.configurations || []).forEach((configuration) => {
      const key = (configuration?.FieldKey || '').trim().toLowerCase();
      if (key) {
        configByKey.set(key, configuration);
      }
    });

    if (configByKey.size === 0) {
      return;
    }

    const configuredElements = host.querySelectorAll<HTMLElement>('[data-ui-field-key], [id], [name]');
    configuredElements.forEach((element) => {
      const keys = [
        element.getAttribute('data-ui-field-key'),
        element.id,
        element.getAttribute('name'),
      ].filter((key): key is string => !!key);

      const configuration = keys
        .map((key) => configByKey.get(key.trim().toLowerCase()))
        .find((item) => !!item);

      if (!configuration) {
        return;
      }

      this.findFieldContainer(element).hidden = configuration.IsActive === false;

      const labelText = (configuration.LabelText || '').trim();
      const labels = this.findLabels(host, element, keys);
      const isRequired = this.isRequired(configuration.IsRequired);
      this.applyRequiredStateToContainer(element, isRequired);
      labels.forEach((label) => {
        if (labelText) { this.replaceLabelText(label, labelText); }
        this.applyRequiredMarker(label, isRequired);
      });
      this.applyRequiredAttribute(element, isRequired);
    });
  }

  private findFieldContainer(element: HTMLElement): HTMLElement {
    const explicitContainer = element.closest<HTMLElement>('[data-ui-field-container]');
    if (explicitContainer) {
      return explicitContainer;
    }

    const fieldGroup = element.closest<HTMLElement>(
      '.form-group, .lhs-header-field, .light-highlight-box, .form-check',
    );
    if (!fieldGroup) {
      return element;
    }

    const parent = fieldGroup.parentElement;
    const isBootstrapColumn = !!parent && Array.from(parent.classList)
      .some((className) => className === 'col' || className.startsWith('col-'));

    return isBootstrapColumn ? parent! : fieldGroup;
  }

  private findLabels(host: HTMLElement, element: HTMLElement, keys: string[]): HTMLLabelElement[] {
    const labels = Array.from(host.querySelectorAll<HTMLLabelElement>('label'));
    const normalizedKeys = keys.map((key) => key.toLowerCase());
    const linkedLabels = labels.filter((label) =>
      normalizedKeys.includes((label.getAttribute('for') || '').toLowerCase()),
    );

    if (linkedLabels.length > 0) {
      return linkedLabels;
    }

    const wrappingLabel = element.closest<HTMLLabelElement>('label');
    if (wrappingLabel) {
      return [wrappingLabel];
    }

    const fieldGroup = element.closest<HTMLElement>(
      '.form-group, .lhs-header-field, .light-highlight-box, .form-check',
    );
    const nearestLabel = fieldGroup?.querySelector<HTMLLabelElement>('label');
    return nearestLabel ? [nearestLabel] : [];
  }

  private replaceLabelText(label: HTMLLabelElement, labelText: string): void {
    const textNodes = Array.from(label.childNodes).filter((node) => node.nodeType === Node.TEXT_NODE);
    if (textNodes.length > 0) {
      textNodes[0].textContent = labelText;
      textNodes.slice(1).forEach((node) => node.textContent = '');
      return;
    }

    const marker = label.querySelector('.star');
    label.insertBefore(document.createTextNode(labelText), marker || null);
  }

  private applyRequiredMarker(label: HTMLLabelElement, isRequired: boolean): void {
    label.classList.toggle('ui-field-optional', !isRequired);
    const markers = Array.from(label.querySelectorAll<HTMLElement>('.star'));
    if (!isRequired) {
      markers.forEach((marker) => marker.remove());
      return;
    }

    if (markers.length === 0) {
      const marker = document.createElement('span');
      marker.className = 'star';
      marker.textContent = '*';
      label.appendChild(marker);
      markers.push(marker);
    }

    // Inline styling also covers markers created after Angular's emulated CSS attributes are applied.
    markers.forEach((marker) => {
      marker.style.color = '#dc3545';
      marker.style.fontWeight = '700';
      marker.style.marginLeft = '2px';
    });
  }

  private applyRequiredStateToContainer(element: HTMLElement, isRequired: boolean): void {
    const fieldGroup = element.closest<HTMLElement>(
      '.form-group, .lhs-header-field, .light-highlight-box, .form-check, [data-ui-field-container]',
    );
    if (!fieldGroup) { return; }

    fieldGroup.classList.toggle('ui-field-optional', !isRequired);
    if (!isRequired) {
      fieldGroup.querySelectorAll<HTMLElement>('.star').forEach((marker) => marker.remove());
    }
  }

  private applyRequiredAttribute(element: HTMLElement, isRequired: boolean): void {
    if (element instanceof HTMLInputElement ||
        element instanceof HTMLSelectElement ||
        element instanceof HTMLTextAreaElement) {
      element.required = isRequired;
      element.setAttribute('aria-required', isRequired ? 'true' : 'false');
    }
  }

  private isRequired(value: unknown): boolean {
    return value === true || value === 1 || String(value).trim().toLowerCase() === 'true';
  }
}

