export interface Vehicle { vehicleId: number; vehicleNo: string; vehicleType: string; branch: string; ownership: string; }
export interface Trip { tripId: number; tripNo: string; vehicleId: number; reportDate: string; status: 'Open' | 'Closed'; from?: string | null; to?: string | null; totalKm: number | null; loadedKm: number | null; emptyKm: number | null; }
export interface Entry { entryId: string; tripId: number; kind: 'Freight' | 'LR' | 'Expense' | 'Advance'; category: string; document: string; docType?: 'LHS' | 'DRS' | 'FIRSTMILE' | 'TRIP' | string; amount: number | null; quantity: number | null; sourceTable: string; sourceRowId: number; approval: string; note: string; }
export interface ReportData { vehicles: Vehicle[]; trips: Trip[]; entries: Entry[]; asOfUtc: string; warnings: string[]; }
export interface Filters { from: string; to: string; basis: 'Freight' | 'LR'; status: string; search: string; branch: string; docType?: string; vehicleNo?: string; vehicleType?: string; }
export interface Totals { trips: number; revenue: number | null; cost: number | null; fuel: number; toll: number; other: number; advances: number; contribution: number | null; margin: number | null; km: number | null; costPerKm: number | null; revenuePerKm: number | null; emptyPercent: number | null; missingRevenue: number; issues: string[]; }
export interface VehicleRow extends Vehicle, Totals {}
export const ratio = (a: number | null, b: number | null): number | null => a !== null && b !== null && b > 0 ? a / b : null;
const amountNumber = (value: any): number => {
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  if (typeof value === 'string' && value.trim() !== '' && Number.isFinite(Number(value))) return Number(value);
  if (Array.isArray(value)) return value.reduce((sum, item) => sum + amountNumber(item), 0);
  if (value && typeof value === 'object') return amountNumber(value.amount ?? value.total_amount ?? value.value ?? value.total ?? value.result);
  return 0;
};
export function totals(trips: Trip[], entries: Entry[], basis: Filters['basis']): Totals {
  const ids = new Set(trips.map(t => t.tripId));
  const selected = entries.filter(e => ids.has(e.tripId));
  // Revenue rule: use freight first; use LR grand total only for a trip
  // that has no freight row. This keeps the fallback at trip grain.
  const revenueEntries = trips.flatMap(trip => {
    const tripEntries = selected.filter(e => e.tripId === trip.tripId);
    const freight = tripEntries.filter(e => e.kind === 'Freight');
    if (basis === 'LR') return tripEntries.filter(e => e.kind === 'LR');
    return freight.length ? freight : tripEntries.filter(e => e.kind === 'LR');
  });
  const costs = selected.filter(e => e.kind === 'Expense');
  const sum = (rows: Entry[]) => rows.reduce((a, e) => a + amountNumber(e.amount), 0);
  const missingRevenue = trips.filter(t => !revenueEntries.some(e => e.tripId === t.tripId) || revenueEntries.some(e => e.tripId === t.tripId && e.amount === null)).length;
  // Show the available fleet revenue total even when a few trips are missing
  // revenue; contribution/margin remain guarded below until the data is complete.
  const revenue = sum(revenueEntries);
  const cost = costs.some(e => e.amount === null) ? null : sum(costs);
  const km = trips.length && trips.every(t => t.totalKm !== null && t.totalKm >= 0) ? trips.reduce((a,t) => a + t.totalKm!, 0) : null;
  const empty = trips.length && trips.every(t => t.emptyKm !== null && t.emptyKm >= 0 && t.totalKm !== null && t.emptyKm <= t.totalKm) ? trips.reduce((a,t) => a + t.emptyKm!, 0) : null;
  const contribution = !missingRevenue && revenue !== null && cost !== null ? revenue-cost : null;
  const fuel = sum(costs.filter(e => e.category === 'Fuel'));
  const toll = sum(costs.filter(e => e.category === 'Toll / FASTag'));
  const issues: string[] = [];
  if (missingRevenue) issues.push(`${missingRevenue} trip(s) missing selected revenue`);
  if (trips.length && km === null) issues.push('Distance unavailable or invalid');
  if (trips.some(t => t.status === 'Open')) issues.push('Open trips: provisional');
  if (costs.some(e => !['Approved', 'Posted', 'Paid'].includes(e.approval))) issues.push('Expense approval needs review');
  if (cost === null) issues.push('Expense amount missing');
  if (trips.some(t => !costs.some(e => e.tripId === t.tripId))) issues.push('Trip with no recorded expenses');
  if (costs.some(e => e.sourceTable === 'TBL_TRIP_EXPENSE_DETAILS' && /fuel|diesel|toll|fastag/i.test(e.category))) issues.push('Possible fuel/toll overlap: inspect receipts');
  if (selected.some(e => /differs|Conflicting/.test(e.note))) issues.push('Source linkage conflict');
  return { trips: trips.length, revenue, cost, fuel, toll, other: sum(costs)-fuel-toll, advances: sum(selected.filter(e => e.kind === 'Advance')), contribution, margin: ratio(contribution,revenue), km, costPerKm: ratio(cost,km), revenuePerKm: ratio(revenue,km), emptyPercent: ratio(empty,km), missingRevenue, issues };
}
export function vehicleRows(data: ReportData, filters: Filters): VehicleRow[] {
  return data.vehicles.filter(v => ['own','owned','company'].includes(v.ownership.toLowerCase().trim()))
    .filter(v => (!filters.branch || v.branch === filters.branch) && `${v.vehicleNo} ${v.vehicleType}`.toLowerCase().includes(filters.search.toLowerCase()))
    .filter(v => !filters.vehicleNo || v.vehicleNo === filters.vehicleNo)
    .filter(v => !filters.vehicleType || v.vehicleType === filters.vehicleType)
    .filter(v => !filters.docType || data.entries.some(e => e.docType === filters.docType && data.trips.some(t => t.vehicleId === v.vehicleId && t.tripId === e.tripId)))
    .map(v => ({...v, ...totals(data.trips.filter(t => t.vehicleId === v.vehicleId && t.reportDate >= filters.from && t.reportDate <= filters.to && (!filters.status || t.status === filters.status)), data.entries, filters.basis)}));
}
export function csvCell(value: unknown): string {
  let text = value === null || value === undefined ? '' : String(value);
  if (/^[=+@\-\t\r]/.test(text) && typeof value !== 'number') text = "'" + text;
  return '"' + text.replace(/"/g,'""') + '"';
}
