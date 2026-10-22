import { formatAppDate, formatAppDateTime, parseAppDate } from './date-time';

describe('app date-time standard', () => {
  it('formats API wall-clock values (no offset) as local time, unchanged', () => {
    // Newtonsoft sends SQL datetime without an offset; it must not shift by 5.5 h.
    expect(formatAppDateTime('2026-10-04T10:34:00')).toBe('04/10/2026 10:34 AM');
    expect(formatAppDateTime('2026-10-04T22:05:59.123')).toBe('04/10/2026 10:05 PM');
    expect(formatAppDateTime('2026-10-04 00:30')).toBe('04/10/2026 12:30 AM');
  });

  it('converts a value that carries an offset to local time, once', () => {
    const value = '2026-10-04T05:04:00Z';
    const expected = new Date(value); // the browser's own conversion
    const pad = (n: number) => String(n).padStart(2, '0');
    const h = expected.getHours();
    expect(formatAppDateTime(value)).toBe(
      `${pad(expected.getDate())}/${pad(expected.getMonth() + 1)}/${expected.getFullYear()} ${pad(h % 12 || 12)}:${pad(expected.getMinutes())} ${h >= 12 ? 'PM' : 'AM'}`);
  });

  it('shows no fake 12:00 AM when the source has no time', () => {
    expect(formatAppDateTime('2026-09-27T00:00:00')).toBe('27/09/2026');
    expect(formatAppDateTime('2026-09-27')).toBe('27/09/2026');
    expect(formatAppDateTime('27-09-2026 12:00 AM')).toBe('27/09/2026');
  });

  it('reads the day-first forms the app displays and posts', () => {
    expect(formatAppDateTime('04-10-2026 02:35 PM')).toBe('04/10/2026 02:35 PM');
    expect(formatAppDateTime('04/10/2026')).toBe('04/10/2026');
    expect(formatAppDate('2026-10-04T15:20:00')).toBe('04/10/2026');
  });

  it('never shows Invalid Date / NaN: empty, placeholder and garbage are "-"', () => {
    for (const value of [null, undefined, '', '   ', 'abc', '13/13/2026', '1900-01-01T00:00:00', 'NaN']) {
      expect(formatAppDateTime(value)).withContext(String(value)).toBe('-');
    }
    expect(parseAppDate('2026-02-30')).not.toBeNull(); // JS rolls over; still a real date, not NaN
  });

  it('refuses ambiguous month-first strings instead of guessing', () => {
    expect(parseAppDate('10/22/2026')).toBeNull();
  });
});
