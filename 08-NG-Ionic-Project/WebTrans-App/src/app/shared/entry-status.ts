import type { EntryStatusColorKey } from './entry-header-card.component';

/**
 * Colour of a document status pill, from the status text itself (the same rule
 * on every entry page and list, so "Booking" or "Open" never depends on which
 * module shows it).
 */
export function statusColorKey(status: string | null | undefined): EntryStatusColorKey {
  const text = String(status || '').toLowerCase();
  if (!text) return 'neutral';
  if (/cancel|reject|fail|not ok/.test(text)) return 'danger';
  if (/deliver|complete|close|final|approve|success|settled/.test(text)) return 'success';
  if (/pending|hold|transit|await/.test(text)) return 'warning';
  return 'primary';
}

/**
 * Short GC shares the LR operational statuses with CN ("CN Initiated", ...);
 * on GC screens the document is a GC, so the module word is swapped.
 */
export function gcStatusText(status: string | null | undefined): string {
  return String(status || '').replace(/\bCN\b/g, 'GC');
}
