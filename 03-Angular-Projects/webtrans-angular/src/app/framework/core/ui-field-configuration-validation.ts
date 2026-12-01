export interface RequiredUiFieldValidationResult {
  FieldKey: string;
  LabelText: string;
}

export function isConfiguredFieldActive(configuration: any): boolean {
  if (!configuration) { return true; }
  const value = configuration.IsActive;
  return !(value === false || value === 0 || String(value).toLowerCase() === 'false');
}

export function isConfiguredFieldRequired(configuration: any, fallback = false): boolean {
  if (!configuration || configuration.IsRequired === undefined || configuration.IsRequired === null) {
    return fallback;
  }
  const value = configuration.IsRequired;
  return value === true || value === 1 || String(value).toLowerCase() === 'true';
}

export function findUiFieldConfiguration(configurations: any[], fieldKey: string): any | undefined {
  const normalizedKey = String(fieldKey || '').trim().toLowerCase();
  return (configurations || []).find((configuration: any) =>
    String(configuration?.FieldKey || '').trim().toLowerCase() === normalizedKey
  );
}

export function getConfiguredFieldLabel(configurations: any[], fieldKey: string, fallbackLabel: string): string {
  const configuration = findUiFieldConfiguration(configurations, fieldKey);
  return String(configuration?.LabelText || '').trim() || fallbackLabel;
}

/**
 * Validates every active, required field rendered inside the header container.
 * Header properties are resolved case-insensitively. Object references use Code,
 * scalar strings/numbers use their own value, and controls whose UI key differs
 * from the entity property fall back to their rendered DOM value.
 */
export function validateConfiguredRequiredHeaderFields(
  configurations: any[],
  headerEntity: any,
  headerContainerId = 'MainEntry',
  excludedFieldKeys: string[] = [],
): RequiredUiFieldValidationResult | null {
  const headerContainer = document.getElementById(headerContainerId);
  if (!headerContainer) { return null; }
  const excludedKeys = new Set(
    (excludedFieldKeys || []).map((key) => String(key || '').trim().toLowerCase()),
  );

  for (const configuration of configurations || []) {
    if (!isConfiguredFieldActive(configuration) || !isConfiguredFieldRequired(configuration)) {
      continue;
    }

    const fieldKey = String(configuration?.FieldKey || '').trim();
    if (!fieldKey) { continue; }
    if (excludedKeys.has(fieldKey.toLowerCase())) { continue; }

    const element = findConfiguredElement(headerContainer, fieldKey);
    // This validator is deliberately header-only. Detail/tab fields are validated elsewhere.
    if (!element) { continue; }
    if (isDisabledFormElement(element)) { continue; }

    const property = findEntityProperty(headerEntity, fieldKey);
    const isMissing = property.found
      ? isMissingEntityValue(property.value)
      : isMissingElementValue(element);

    if (isMissing) {
      return {
        FieldKey: fieldKey,
        LabelText: String(configuration?.LabelText || '').trim() || fieldKey,
      };
    }
  }
  return null;
}

function findConfiguredElement(container: HTMLElement, fieldKey: string): HTMLElement | null {
  const normalizedKey = fieldKey.toLowerCase();
  const elements = Array.from(
    container.querySelectorAll<HTMLElement>('[data-ui-field-key], [id], [name]'),
  );
  return elements.find((element) => {
    const keys = [
      element.getAttribute('data-ui-field-key'),
      element.id,
      element.getAttribute('name'),
    ];
    return keys.some((key) => String(key || '').trim().toLowerCase() === normalizedKey);
  }) || null;
}

function findEntityProperty(entity: any, fieldKey: string): { found: boolean; value: any } {
  if (!entity || typeof entity !== 'object') { return { found: false, value: undefined }; }
  const propertyName = Object.keys(entity).find((key) => key.toLowerCase() === fieldKey.toLowerCase());
  return propertyName
    ? { found: true, value: entity[propertyName] }
    : { found: false, value: undefined };
}

function isMissingEntityValue(value: any): boolean {
  if (value === null || value === undefined) { return true; }
  if (typeof value === 'object' && !Array.isArray(value)) {
    if ('Code' in value) { return isMissingReferenceCode(value.Code); }
    if ('code' in value) { return isMissingReferenceCode(value.code); }
  }
  if (typeof value === 'number') { return Number.isNaN(value); }
  if (typeof value === 'boolean') { return !value; }
  if (typeof value === 'string') {
    const normalized = value.trim().toLowerCase();
    return normalized === '' || normalized === '-1' || normalized === 'please select';
  }
  return false;
}

function isMissingReferenceCode(value: any): boolean {
  if (value === null || value === undefined) { return true; }
  const normalized = String(value).trim().toLowerCase();
  return normalized === '' || normalized === '-1' || normalized === '0' || normalized === 'please select';
}

function isMissingElementValue(element: HTMLElement): boolean {
  if (element instanceof HTMLInputElement) {
    if (element.type === 'checkbox' || element.type === 'radio') { return !element.checked; }
    const normalized = element.value.trim().toLowerCase();
    return normalized === '' || normalized === '-1' || normalized === 'please select';
  }
  if (element instanceof HTMLSelectElement || element instanceof HTMLTextAreaElement) {
    const normalized = element.value.trim().toLowerCase();
    return normalized === '' || normalized === '-1' || normalized === '0' || normalized === 'please select';
  }
  return false;
}

function isDisabledFormElement(element: HTMLElement): boolean {
  return (element instanceof HTMLInputElement ||
          element instanceof HTMLSelectElement ||
          element instanceof HTMLTextAreaElement ||
          element instanceof HTMLButtonElement) && element.disabled;
}

