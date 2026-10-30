/**
 * Client-configurable CN page fields: defaults and mandatory rules.
 *
 * Both come from tbl_app_config_var through the normal getEntryPageData app-variable
 * load (rwf_sp_getAppVariables returns the names UPPERCASED):
 *
 *   CN_default_Val_mob     JSON object, field key -> default value. A string matches a
 *                          dropdown option by Code, then Text, then RefText (elm_ref) (case,
 *                          spaces, '_' and '-' ignored). Lookup fields (branch, party, vehicle) take
 *                          {"Code": "...", "Text": "..."}. Text / number fields take
 *                          the value itself. Applied to a new CN and a new item line.
 *                          Example:
 *                          {"PaymentType":"TBB","LrType":"SPECIALLOAD","CollectionType":"GODOWN",
 *                           "DeliveryType":"GODOWN","TransportMode":"SURFACE",
 *                           "PackingType":"Boxes","GeneralUnits":"KG"}
 *
 *   CN_mandatory_flds_mob  JSON array of field keys that must be filled to save, e.g.
 *                          ["ToBranch","PayableBy","Consignor",...,"ItemQty","ItemActualWeight"].
 *                          The same list drives the red * and the save check. The extra key
 *                          "ItemDetails" means "at least one item line"; leave it out for clients
 *                          that save a CN without items. "ManualCN" means the CN number must be
 *                          typed (pre-printed stationery): Is Manual CN is locked on, no auto-numbering.
 *   (CN_default_Val_mob may also set "IsManualCN": true to start a new CN in manual mode.)
 *
 * Missing or invalid CN_default_Val_mob means no defaults (the server's empty values).
 * Missing or invalid CN_mandatory_flds_mob means CN_FALLBACK_MANDATORY, the rules the
 * page had before this was configurable. Unknown keys are ignored.
 */

export const CN_DEFAULT_VAL_APPVAR = 'CN_default_Val_mob';
export const CN_MANDATORY_APPVAR = 'CN_mandatory_flds_mob';

export type CnFieldScope = 'head' | 'item';
export type CnFieldKind = 'ref' | 'text' | 'number' | 'flag';

export interface CnFieldDef {
  /** Property name on lrHead (head) or the detail record (item); also the config key. */
  key: string;
  /** Name used in validation messages. */
  label: string;
  scope: CnFieldScope;
  /** ref = {Code, Text} object; text / number = plain value; flag = true / false (defaults only). */
  kind: CnFieldKind;
  /** oAppDataLists list a ref field's options come from (dropdown fields only). */
  list?: string;
  /** Number fields: smallest valid value when mandatory. */
  min?: number;
}

/** Every field the CN page renders that a client may default or make mandatory. */
export const CN_FIELDS: readonly CnFieldDef[] = [
  { key: 'ToBranch', label: 'To Branch', scope: 'head', kind: 'ref' },
  { key: 'PayableBy', label: 'Payable By', scope: 'head', kind: 'ref', list: 'GC_PAYABLE_BY' },
  { key: 'Consignor', label: 'Consignor', scope: 'head', kind: 'ref' },
  { key: 'CollectionArea', label: 'From Location', scope: 'head', kind: 'ref' },
  { key: 'Consignee', label: 'Consignee', scope: 'head', kind: 'ref' },
  { key: 'DeliveryArea', label: 'To Location', scope: 'head', kind: 'ref' },
  { key: 'Customer', label: 'Billing Party', scope: 'head', kind: 'ref' },
  { key: 'VehicleNo', label: 'Vehicle No', scope: 'head', kind: 'ref' },
  { key: 'VehicleType', label: 'Vehicle Type', scope: 'head', kind: 'ref' },
  { key: 'LrType', label: 'GC Type', scope: 'head', kind: 'ref', list: 'LR_TYPES' },
  { key: 'CollectionType', label: 'Collection Type', scope: 'head', kind: 'ref', list: 'COLLECTION_TYPE' },
  { key: 'DeliveryType', label: 'Delivery Type', scope: 'head', kind: 'ref', list: 'DELIVERY_TYPE' },
  { key: 'PaymentType', label: 'Billing Type', scope: 'head', kind: 'ref', list: 'LR_PAYMENT_TYPES' },
  { key: 'TransportMode', label: 'Transport Mode', scope: 'head', kind: 'ref', list: 'TRANSPORT_MODE' },
  { key: 'EwayBillNumber', label: 'Eway Bill No', scope: 'head', kind: 'text' },
  { key: 'IsManualCN', label: 'Is Manual CN', scope: 'head', kind: 'flag' },
  { key: 'PartNo', label: 'Part No', scope: 'item', kind: 'text' },
  { key: 'ItemDescription', label: 'Item Description', scope: 'item', kind: 'text' },
  { key: 'PackingType', label: 'Packing Type', scope: 'item', kind: 'ref', list: 'PACKAGING_TYPES' },
  { key: 'GeneralUnits', label: 'Units', scope: 'item', kind: 'ref', list: 'GEN_UNITS' },
  { key: 'ItemQty', label: 'Item Qty', scope: 'item', kind: 'number', min: 1 },
  { key: 'ItemActualWeight', label: 'Weight', scope: 'item', kind: 'number', min: 1 },
  { key: 'ItemChargedWeight', label: 'Charged Weight', scope: 'item', kind: 'number', min: 1 },
  { key: 'InvoiceNo', label: 'Invoice No', scope: 'item', kind: 'text' },
  { key: 'InvoiceAmount', label: 'Invoice Value', scope: 'item', kind: 'number', min: 1 },
];

/** Mandatory key that is not a field: the CN needs at least one item line. */
export const CN_ITEM_DETAILS_KEY = 'ItemDetails';
/** Mandatory key that is not a field: the CN number must be typed (no auto-numbering). */
export const CN_MANUAL_CN_KEY = 'ManualCN';
const CN_MANDATORY_EXTRA_KEYS = [CN_ITEM_DETAILS_KEY, CN_MANUAL_CN_KEY];

/** Mandatory fields when CN_mandatory_flds_mob is missing or invalid: exactly the
 *  fields the page marked and checked on save before this became configurable. */
export const CN_FALLBACK_MANDATORY: readonly string[] = [
  CN_ITEM_DETAILS_KEY,
  'ToBranch', 'PayableBy', 'Consignor', 'CollectionArea', 'Consignee', 'DeliveryArea', 'Customer',
  'LrType', 'CollectionType', 'DeliveryType', 'PaymentType', 'TransportMode',
  'PartNo', 'ItemDescription', 'PackingType', 'GeneralUnits', 'ItemQty', 'ItemActualWeight',
];

const FIELD_BY_KEY = new Map(CN_FIELDS.map(f => [f.key.toLowerCase(), f]));

export function cnField(key: string): CnFieldDef | undefined {
  return FIELD_BY_KEY.get(String(key || '').toLowerCase());
}

/** Reads one app variable by its configured name (the API returns names upper-cased). */
export function readAppVar(appVariables: any, name: string): string {
  if (!appVariables) { return ''; }
  const value = appVariables[name.toUpperCase()] ?? appVariables[name];
  return value === null || value === undefined ? '' : String(value).trim();
}

function parseJson(raw: string, appVarName: string): unknown {
  if (!raw) { return null; }
  try {
    return JSON.parse(raw);
  } catch {
    console.warn(`${appVarName} is not valid JSON; ignored.`, raw);
    return null;
  }
}

/** CN_default_Val_mob as key -> raw value, keys normalised to the registry spelling. */
export function parseCnDefaults(appVariables: any): Map<string, unknown> {
  const parsed = parseJson(readAppVar(appVariables, CN_DEFAULT_VAL_APPVAR), CN_DEFAULT_VAL_APPVAR);
  const result = new Map<string, unknown>();
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
    if (parsed !== null) { console.warn(`${CN_DEFAULT_VAL_APPVAR} must be a JSON object; ignored.`); }
    return result;
  }
  for (const [key, value] of Object.entries(parsed as Record<string, unknown>)) {
    const field = cnField(key);
    if (!field) { console.warn(`${CN_DEFAULT_VAL_APPVAR}: unknown CN field '${key}'; ignored.`); continue; }
    if (value === null || value === undefined || value === '') { continue; }
    result.set(field.key, value);
  }
  return result;
}

/** CN_mandatory_flds_mob as a set of registry keys; the fallback list when not usable. */
export function parseCnMandatory(appVariables: any): Set<string> {
  const raw = readAppVar(appVariables, CN_MANDATORY_APPVAR);
  const parsed = parseJson(raw, CN_MANDATORY_APPVAR);
  if (!Array.isArray(parsed)) {
    if (raw) { console.warn(`${CN_MANDATORY_APPVAR} must be a JSON array of field keys; using the built-in list.`); }
    return new Set(CN_FALLBACK_MANDATORY);
  }
  const keys = new Set<string>();
  for (const key of parsed) {
    const field = cnField(String(key));
    const extra = CN_MANDATORY_EXTRA_KEYS.find(k => k.toLowerCase() === String(key).toLowerCase());
    if (extra) { keys.add(extra); }
    else if (field) { keys.add(field.key); } else { console.warn(`${CN_MANDATORY_APPVAR}: unknown CN field '${key}'; ignored.`); }
  }
  return keys;
}

const normalizeText = (value: unknown) => String(value ?? '').replace(/[\s_-]+/g, '').toUpperCase();

/**
 * Turns a configured default into the value to store on the field, or undefined when
 * it cannot be resolved (option not in this database's list, wrong shape).
 */
export function resolveCnDefault(field: CnFieldDef, value: unknown, lists: any): unknown {
  if (field.kind === 'flag') {
    return value === true || value === 1 || ['1', 'true', 'y', 'yes'].includes(String(value).trim().toLowerCase());
  }
  if (field.kind === 'number') {
    const n = Number(value);
    return Number.isFinite(n) ? n : undefined;
  }
  if (field.kind === 'text') {
    return typeof value === 'object' ? undefined : String(value);
  }
  // ref: dropdown fields resolve against their option list so Code and Text always match.
  const wanted: any = typeof value === 'object' && value !== null ? value : { Code: value, Text: value };
  if (field.list) {
    const options: any[] = lists?.[field.list] || [];
    const byCode = wanted.Code !== undefined && wanted.Code !== null && wanted.Code !== ''
      ? options.find(o => String(o.Code) === String(wanted.Code)) : undefined;
    // Then the option's Text (what the page always matched on), then its RefText
    // (tbl_app_list_elm.elm_ref, e.g. "GODOWN_DELIVERY") for a value no Text matches.
    const label = normalizeText(wanted.Text ?? wanted.Code);
    const option = byCode
      ?? options.find(o => normalizeText(o.Text) === label)
      ?? options.find(o => o.RefText && normalizeText(o.RefText) === label);
    return option ? { Code: option.Code, Text: option.Text } : undefined;
  }
  // Lookup fields (branch, party, vehicle) have no option list here: both parts are required.
  if (typeof value !== 'object' || value === null || !wanted.Code || !wanted.Text) { return undefined; }
  return { Code: wanted.Code, Text: wanted.Text };
}

/** True when a mandatory field has no usable value. */
export function isCnFieldEmpty(field: CnFieldDef, value: any): boolean {
  if (field.kind === 'flag') { return false; }
  if (field.kind === 'ref') {
    const text = value?.Text;
    const code = value?.Code;
    if (text === null || text === undefined || String(text).trim() === '' || String(text).trim() === 'Please select') { return true; }
    // Same rule validateForm always used: text is required, a code of -1 / 0 means "not picked".
    return code === -1 || code === 0 || code === '-1';
  }
  if (value === null || value === undefined || String(value).trim() === '' || String(value).trim() === '-1') { return true; }
  if (field.kind === 'number') {
    const n = Number(value);
    return !Number.isFinite(n) || n < (field.min ?? 0);
  }
  return false;
}
