import { Pipe, PipeTransform } from '@angular/core';

/**
 * The app's one date/time display standard: DD/MM/YYYY hh:mm AM (12-hour).
 *
 * Time zone: the API (Newtonsoft defaults over SQL datetime) sends wall-clock
 * values without an offset, e.g. "2026-09-27T14:35:12". Those are read as the
 * user's local time, unchanged - converting them would shift IST times by 5.5
 * hours. Only a value that carries an explicit offset ("Z", "+05:30") is
 * converted, by the browser, to local time. This is the only place that
 * happens.
 *
 * No fake midnight: a value whose time part is exactly 00:00:00 has no real
 * time in the data (legacy rows, date-only columns), so only its date is shown
 * rather than "12:00 AM".
 *
 * Empty, null, "1900-01-01" placeholders and unparseable values show "-".
 */

export const DATE_PLACEHOLDER = '-';

export interface ParsedAppDate {
  date: Date;
  /** False when the source has no time component (date-only or exactly midnight). */
  hasTime: boolean;
}

const pad = (n: number) => String(n).padStart(2, '0');

function result(date: Date, hasTime: boolean): ParsedAppDate | null {
  if (Number.isNaN(date.getTime())) { return null; }
  // 01/01/1900 and earlier are the database's "no date" placeholders.
  if (date.getFullYear() <= 1900) { return null; }
  return { date, hasTime };
}

export function parseAppDate(value: unknown): ParsedAppDate | null {
  if (value === null || value === undefined || value === '') { return null; }
  if (value instanceof Date) {
    const hasTime = !!(value.getHours() || value.getMinutes() || value.getSeconds() || value.getMilliseconds());
    return result(new Date(value.getTime()), hasTime);
  }
  if (typeof value === 'number') { return result(new Date(value), true); }
  const raw = String(value).trim();
  if (!raw) { return null; }

  // ISO / SQL: 2026-09-27, 2026-09-27T14:35[:12[.123]][Z|+05:30]
  const iso = raw.match(/^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2})(?:\.(\d+))?)?)?\s*(Z|[+-]\d{2}:?\d{2})?$/i);
  if (iso) {
    const [, y, mo, d, h = '0', mi = '0', s = '0', , zone] = iso;
    const hasTime = !!(+h || +mi || +s);
    if (zone) { return result(new Date(raw.replace(' ', 'T')), hasTime); }
    return result(new Date(+y, +mo - 1, +d, +h, +mi, +s), hasTime);
  }

  // Day-first, as the app has displayed and posted it: 27-09-2026, 27/09/2026 02:35 PM
  const dayFirst = raw.match(/^(\d{1,2})[\/.-](\d{1,2})[\/.-](\d{4})(?:[ T]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(AM|PM)?)?$/i);
  if (dayFirst && +dayFirst[2] <= 12) {
    let hours = +(dayFirst[4] || 0);
    const meridiem = (dayFirst[7] || '').toUpperCase();
    if (meridiem === 'PM' && hours < 12) { hours += 12; }
    if (meridiem === 'AM' && hours === 12) { hours = 0; }
    const minutes = +(dayFirst[5] || 0), seconds = +(dayFirst[6] || 0);
    return result(new Date(+dayFirst[3], +dayFirst[2] - 1, +dayFirst[1], hours, minutes, seconds), !!(hours || minutes || seconds));
  }

  // Anything else only if it is unambiguous text ("Sep 27 2026 10:30"); a bare
  // "09/10/2026" would be read month-first by the browser, so it is refused.
  if (/[a-z]/i.test(raw)) {
    const date = new Date(raw);
    return result(date, !!(date.getHours() || date.getMinutes() || date.getSeconds()));
  }
  return null;
}

/** DD/MM/YYYY hh:mm AM, or DD/MM/YYYY when the value has no time; "-" when empty or invalid. */
export function formatAppDateTime(value: unknown, placeholder = DATE_PLACEHOLDER): string {
  const parsed = parseAppDate(value);
  if (!parsed) { return placeholder; }
  return parsed.hasTime ? `${formatDatePart(parsed.date)} ${formatTimePart(parsed.date)}` : formatDatePart(parsed.date);
}

/** DD/MM/YYYY for date-only fields (arrival, delivery, cheque dates); "-" when empty or invalid. */
export function formatAppDate(value: unknown, placeholder = DATE_PLACEHOLDER): string {
  const parsed = parseAppDate(value);
  return parsed ? formatDatePart(parsed.date) : placeholder;
}

function formatDatePart(date: Date): string {
  return `${pad(date.getDate())}/${pad(date.getMonth() + 1)}/${date.getFullYear()}`;
}

function formatTimePart(date: Date): string {
  const hours = date.getHours();
  return `${pad(hours % 12 || 12)}:${pad(date.getMinutes())} ${hours >= 12 ? 'PM' : 'AM'}`;
}

/** {{ value | appDateTime }} -> 04/10/2026 10:34 AM */
@Pipe({ name: 'appDateTime', standalone: true })
export class AppDateTimePipe implements PipeTransform {
  transform(value: unknown, placeholder?: string): string { return formatAppDateTime(value, placeholder); }
}

/** {{ value | appDate }} -> 04/10/2026 (date-only input fields) */
@Pipe({ name: 'appDate', standalone: true })
export class AppDatePipe implements PipeTransform {
  transform(value: unknown, placeholder?: string): string { return formatAppDate(value, placeholder); }
}
