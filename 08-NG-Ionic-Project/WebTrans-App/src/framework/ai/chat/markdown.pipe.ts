import { Pipe, PipeTransform, SecurityContext, inject } from '@angular/core';
import { DomSanitizer, SafeHtml } from '@angular/platform-browser';

/**
 * Minimal, dependency-free Markdown -> safe HTML for assistant messages.
 *
 * The app has no markdown library, so this covers exactly what the assistant uses:
 * headings, bold/italic, inline code, fenced code blocks, ordered/unordered lists,
 * tables, blockquotes, links and paragraphs. ALL input is HTML-escaped first, so no
 * raw HTML from the model can execute; the result is then run through Angular's
 * sanitizer as a second line of defence before it is trusted for [innerHTML].
 */
@Pipe({ name: 'aiMarkdown', standalone: true })
export class AiMarkdownPipe implements PipeTransform {
  private readonly sanitizer = inject(DomSanitizer);

  transform(value: string | null | undefined): SafeHtml {
    const html = render(String(value ?? ''));
    const safe = this.sanitizer.sanitize(SecurityContext.HTML, html) ?? '';
    return this.sanitizer.bypassSecurityTrustHtml(safe);
  }
}

function escapeHtml(s: string): string {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

/** Inline spans: code, bold, italic, links. Operates on already-escaped text. */
function inline(text: string): string {
  // inline code first so its contents are not further transformed
  const codeSlots: string[] = [];
  let out = text.replace(/`([^`]+)`/g, (_m, c) => {
    codeSlots.push(`<code>${c}</code>`);
    return `\u0000${codeSlots.length - 1}\u0000`;
  });
  // links [text](url) - only http(s)/mailto
  out = out.replace(/\[([^\]]+)\]\((https?:\/\/[^\s)]+|mailto:[^\s)]+)\)/g,
    (_m, label, url) => `<a href="${url}" target="_blank" rel="noopener noreferrer">${label}</a>`);
  // bold then italic
  out = out.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
  out = out.replace(/__([^_]+)__/g, '<strong>$1</strong>');
  out = out.replace(/(^|[^*])\*([^*\n]+)\*/g, '$1<em>$2</em>');
  out = out.replace(/(^|[^_])_([^_\n]+)_/g, '$1<em>$2</em>');
  // restore code slots
  out = out.replace(/\u0000(\d+)\u0000/g, (_m, i) => codeSlots[Number(i)] ?? '');
  return out;
}

function renderTable(lines: string[]): string {
  const row = (line: string) => line.replace(/^\||\|$/g, '').split('|').map((c) => c.trim());
  const header = row(lines[0]);
  const body = lines.slice(2).map(row);
  const th = header.map((c) => `<th>${inline(c)}</th>`).join('');
  const trs = body.map((cells) => `<tr>${cells.map((c) => `<td>${inline(c)}</td>`).join('')}</tr>`).join('');
  return `<div class="ai-md-table"><table><thead><tr>${th}</tr></thead><tbody>${trs}</tbody></table></div>`;
}

function render(src: string): string {
  const escaped = escapeHtml(src.replace(/\r\n/g, '\n'));
  const lines = escaped.split('\n');
  const html: string[] = [];
  let i = 0;

  const isTableSep = (s: string) => /^\s*\|?[\s:-]*-[\s:|-]*\|?\s*$/.test(s) && s.includes('-');

  while (i < lines.length) {
    const line = lines[i];

    // fenced code block
    const fence = line.match(/^\s*```(\w+)?\s*$/);
    if (fence) {
      const lang = fence[1] ? ` data-lang="${fence[1]}"` : '';
      const buf: string[] = [];
      i++;
      while (i < lines.length && !/^\s*```\s*$/.test(lines[i])) { buf.push(lines[i]); i++; }
      i++; // closing fence
      html.push(`<pre class="ai-md-code"${lang}><code>${buf.join('\n')}</code></pre>`);
      continue;
    }

    // table (header + separator + rows)
    if (line.includes('|') && i + 1 < lines.length && isTableSep(lines[i + 1])) {
      const tbl: string[] = [line, lines[i + 1]];
      i += 2;
      while (i < lines.length && lines[i].includes('|') && lines[i].trim() !== '') { tbl.push(lines[i]); i++; }
      html.push(renderTable(tbl));
      continue;
    }

    // heading
    const h = line.match(/^(#{1,4})\s+(.*)$/);
    if (h) { html.push(`<h${h[1].length} class="ai-md-h">${inline(h[2])}</h${h[1].length}>`); i++; continue; }

    // blockquote
    if (/^\s*>\s?/.test(line)) {
      const buf: string[] = [];
      while (i < lines.length && /^\s*>\s?/.test(lines[i])) { buf.push(lines[i].replace(/^\s*>\s?/, '')); i++; }
      html.push(`<blockquote class="ai-md-quote">${inline(buf.join(' '))}</blockquote>`);
      continue;
    }

    // unordered list
    if (/^\s*[-*+]\s+/.test(line)) {
      const buf: string[] = [];
      while (i < lines.length && /^\s*[-*+]\s+/.test(lines[i])) { buf.push(lines[i].replace(/^\s*[-*+]\s+/, '')); i++; }
      html.push(`<ul class="ai-md-list">${buf.map((b) => `<li>${inline(b)}</li>`).join('')}</ul>`);
      continue;
    }

    // ordered list
    if (/^\s*\d+\.\s+/.test(line)) {
      const buf: string[] = [];
      while (i < lines.length && /^\s*\d+\.\s+/.test(lines[i])) { buf.push(lines[i].replace(/^\s*\d+\.\s+/, '')); i++; }
      html.push(`<ol class="ai-md-list">${buf.map((b) => `<li>${inline(b)}</li>`).join('')}</ol>`);
      continue;
    }

    // blank line
    if (line.trim() === '') { i++; continue; }

    // paragraph (consume following non-structural lines)
    const para: string[] = [line];
    i++;
    while (
      i < lines.length &&
      lines[i].trim() !== '' &&
      !/^\s*```/.test(lines[i]) &&
      !/^(#{1,4})\s+/.test(lines[i]) &&
      !/^\s*[-*+]\s+/.test(lines[i]) &&
      !/^\s*\d+\.\s+/.test(lines[i]) &&
      !/^\s*>\s?/.test(lines[i]) &&
      !(lines[i].includes('|') && i + 1 < lines.length && isTableSep(lines[i + 1]))
    ) { para.push(lines[i]); i++; }
    html.push(`<p class="ai-md-p">${inline(para.join('<br>'))}</p>`);
  }

  return html.join('\n');
}
