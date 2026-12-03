import { Injectable } from '@angular/core';
import { DomSanitizer, SafeHtml } from '@angular/platform-browser';
import { RestApiService } from 'src/app/framework/core/restapi.service';

export interface PrintConfiguration {
  RowID?: number;
  ComponentID: string;
  ComponentName: string;
  HTMLTemplate: string;
  SPUsed: string;
  IsActive: boolean;
  BranchRowID?: number | null;
  ClientName: string;
  VersionNo?: number;
  PublishedVersionNo?: number | null;
  IsDraft?: boolean;
  PublishedDate?: string;
  [key: string]: any;
}

export interface PrintProcedureParameter {
  Position: number;
  Name: string;
  SqlName: string;
  DataType: string;
  MaxLength: number;
  Precision: number;
  Scale: number;
  IsOutput: boolean;
  HasDefault: boolean;
  DefaultValue: any;
  IsTableType: boolean;
}

export interface PrintResultColumn {
  Name: string;
  DataType: string;
  Position: number;
}

export interface PrintResultSetSchema {
  Name: string;
  Index: number;
  RowCount: number;
  ReturnedRowCount: number;
  Columns: PrintResultColumn[];
}

export interface PrintTemplateVersion {
  VersionRowID: number;
  RowID: number;
  VersionNo: number;
  HTMLTemplate: string;
  SPUsed: string;
  IsPublished: boolean;
  ChangeSummary: string;
  CreatedBy: number;
  CreatedDate: string;
  [key: string]: any;
}

@Injectable({ providedIn: 'root' })
export class PrintEngineService {
  private readonly componentId = 'LGT_PRINT';

  constructor(private api: RestApiService, private sanitizer: DomSanitizer) {}

  getPrintDocument(componentID: string, parameters: any, branchRowID?: any, clientName?: string): Promise<any> {
    return this.call('getPrintDocument', {
      ComponentID: componentID,
      BranchRowID: branchRowID == null ? '' : String(branchRowID),
      ClientName: (clientName || 'STANDARD').trim().toUpperCase(),
      Parameters: JSON.stringify(parameters || {})
    });
  }

  getProcedureMetadata(spUsed: string): Promise<PrintProcedureParameter[]> {
    return this.call('getPrintProcedureMetadata', { SPUsed: spUsed })
      .then(response => this.asArray(this.packetValue(response, 'Parameters')));
  }

  inspectProcedure(spUsed: string, parameters: any): Promise<any> {
    return this.call('inspectPrintProcedure', {
      SPUsed: spUsed,
      Parameters: JSON.stringify(parameters || {})
    });
  }

  getConfigurationList(componentID = ''): Promise<any[]> {
    return this.call('getPrintConfigurationList', { ComponentID: componentID })
      .then(response => this.packet(response, 'Result1'));
  }

  getConfiguration(rowID: number): Promise<PrintConfiguration | null> {
    return this.call('getPrintConfiguration', { RowID: String(rowID) })
      .then(response => this.packet(response, 'Result1')[0] || null);
  }

  getConfigurationVersions(rowID: number): Promise<PrintTemplateVersion[]> {
    return this.call('getPrintConfigurationVersions', { RowID: String(rowID) })
      .then(response => this.packet(response, 'Result1'));
  }

  saveConfiguration(configuration: PrintConfiguration, publish = true, changeSummary = ''): Promise<PrintConfiguration | null> {
    const packet: any = {
      RowID: configuration.RowID ? String(configuration.RowID) : '',
      ComponentID: configuration.ComponentID,
      ComponentName: configuration.ComponentName,
      HTMLTemplate: this.sanitizeTemplate(configuration.HTMLTemplate),
      SPUsed: configuration.SPUsed,
      IsActive: configuration.IsActive ? '1' : '0',
      BranchRowID: configuration.BranchRowID == null ? '' : String(configuration.BranchRowID),
      ClientName: configuration.ClientName.trim().toUpperCase(),
      Publish: publish ? '1' : '0',
      ChangeSummary: changeSummary
    };
    return this.call('savePrintConfiguration', packet)
      .then(response => this.packet(response, 'Result1')[0] || null);
  }

  publishConfiguration(rowID: number, isActive: boolean, changeSummary = ''): Promise<PrintConfiguration | null> {
    return this.call('publishPrintConfiguration', {
      RowID: String(rowID),
      IsActive: isActive ? '1' : '0',
      ChangeSummary: changeSummary
    }).then(response => this.packet(response, 'Result1')[0] || null);
  }

  duplicateConfiguration(rowID: number, clientName: string, componentName = ''): Promise<PrintConfiguration | null> {
    return this.call('duplicatePrintConfiguration', {
      RowID: String(rowID), ClientName: clientName.trim().toUpperCase(), ComponentName: componentName
    }).then(response => this.packet(response, 'Result1')[0] || null);
  }

  restoreConfigurationVersion(rowID: number, versionNo: number): Promise<PrintConfiguration | null> {
    return this.call('restorePrintConfigurationVersion', {
      RowID: String(rowID), VersionNo: String(versionNo)
    }).then(response => this.packet(response, 'Result1')[0] || null);
  }

  responseContext(response: any): any {
    const packets = response?.oDataOutPackets || response?.DataOutPackets || {};
    const context: any = { now: new Date().toLocaleString() };
    Object.keys(packets).forEach(key => {
      if (/^Result\d+$/.test(key)) {
        context[key] = this.asArray(packets[key]);
        const firstRow = context[key][0] || {};
        const keyColumn = Object.keys(firstRow).find(column => column.toLowerCase() === 'keyvalue');
        const configuredAlias = keyColumn ? String(firstRow[keyColumn] || '').trim() : '';
        const index = Number(key.replace(/\D/g, ''));
        const fallbackAlias = index >= 1 && index <= 26 ? String.fromCharCode(64 + index) : '';
        const alias = /^[A-Za-z][A-Za-z0-9_]{0,29}$/.test(configuredAlias) ? configuredAlias.toUpperCase() : fallbackAlias;
        if (alias) context[alias] = context[key];
      }
    });
    const first = context.A?.[0] || context.Result1?.[0] || {};
    return { ...context, ...first };
  }

  schemaFromResponse(response: any): PrintResultSetSchema[] {
    return this.asArray(this.packetValue(response, 'Schema')).map(value => ({
      ...value,
      Columns: this.asArray(value?.Columns),
      Index: Number(value?.Index || 0),
      RowCount: Number(value?.RowCount || 0),
      ReturnedRowCount: Number(value?.ReturnedRowCount || 0)
    }));
  }

  parametersFromResponse(response: any): PrintProcedureParameter[] {
    return this.asArray(this.packetValue(response, 'Parameters'));
  }

  configurationFromResponse(response: any): PrintConfiguration | null {
    const value = this.packetValue(response, 'Configuration');
    if (!value) return null;
    return typeof value === 'string' ? JSON.parse(value) : value;
  }

  packetValue(response: any, key: string): any {
    const packets = response?.oDataOutPackets || response?.DataOutPackets || {};
    const actualKey = Object.keys(packets).find(candidate => candidate.toLowerCase() === key.toLowerCase());
    if (!actualKey) return null;
    const value = packets[actualKey];
    if (typeof value !== 'string') return value;
    try { return JSON.parse(value); } catch { return value; }
  }

  render(template: string, context: any): string {
    return this.sanitizeTemplate(this.renderInternal(this.autoRepeatRows(template, context), context));
  }

  // A table row that uses {{C.field}} of a multi-row result set outside any {{#each}} is repeated once per row.
  private autoRepeatRows(template: string, context: any): string {
    const source = String(template || '').replace(/{{#each\s+[^\s}]+\s*}}\s*{{\/each}}/gi, '');
    const eachSpans: Array<[number, number]> = [];
    const eachPattern = /{{#each(?:Distinct)?\s[^}]*}}[\s\S]*?{{\/each(?:Distinct)?}}/gi;
    let match: RegExpExecArray | null;
    while ((match = eachPattern.exec(source))) eachSpans.push([match.index, match.index + match[0].length]);

    return source.replace(/<tr\b[^>]*>(?:(?!<\/tr>)[\s\S])*<\/tr>/gi, (row, offset: number) => {
      if (eachSpans.some(([start, end]) => offset >= start && offset < end)) return row;
      if (/<th\b/i.test(row) || /{{#each/i.test(row)) return row;
      const aliases = Array.from(new Set(Array.from(row.matchAll(/{{\s*([A-Za-z][A-Za-z0-9_]*)\.[^}\s]+\s*}}/g)).map(item => item[1])));
      const lengths = new Map<string, number>();
      aliases.forEach(name => {
        const key = Object.keys(context || {}).find(candidate => candidate.toLowerCase() === name.toLowerCase());
        if (key != null && Array.isArray(context[key]) && context[key].length !== 1) lengths.set(name, context[key].length);
      });
      if (!lengths.size) return row;
      const count = Math.max(...Array.from(lengths.values()));
      let output = '';
      // Each result set reads its own i-th row; sets with fewer rows render blank cells.
      for (let index = 0; index < count; index++) {
        output += row.replace(/{{\s*([A-Za-z][A-Za-z0-9_]*)\.([^}\s]+)\s*}}/g, (token, name, field) =>
          lengths.has(name) ? `{{${name}.${index}.${field}}}` : token);
      }
      return output;
    });
  }

  sanitizeTemplate(html: string): string {
    const parser = new DOMParser();
    const documentValue = parser.parseFromString(html || '', 'text/html');
    documentValue.querySelectorAll('script, iframe, object, embed, base, form, link, meta[http-equiv]').forEach(node => node.remove());
    documentValue.querySelectorAll('*').forEach(element => {
      Array.from(element.attributes).forEach(attribute => {
        const name = attribute.name.toLowerCase();
        const value = attribute.value.trim().toLowerCase();
        if (name.startsWith('on') || ((name === 'href' || name === 'src') && /^(javascript|vbscript|data:text\/html):/.test(value)))
          element.removeAttribute(attribute.name);
        if (name === 'style') element.setAttribute('style', this.sanitizeCss(attribute.value));
      });
    });
    documentValue.querySelectorAll('style').forEach(style => style.textContent = this.sanitizeCss(style.textContent || ''));
    return '<!doctype html>\n' + documentValue.documentElement.outerHTML;
  }

  safeHtml(html: string): SafeHtml {
    return this.sanitizer.bypassSecurityTrustHtml(this.sanitizeTemplate(html));
  }

  private renderInternal(template: string, context: any): string {
    let result = template || '';
    result = result.replace(/{{#eachDistinct\s+([^\s}]+)\s+["']([^"']+)["']\s*}}([\s\S]*?){{\/eachDistinct}}/gi,
      (_all, collectionPath, key, body) => this.distinct(this.value(context, collectionPath), key)
        .map(item => this.renderBlock(body, item, context)).join(''));
    result = result.replace(/{{#each\s+([^\s}]+)\s*}}([\s\S]*?){{\/each}}/gi,
      (_all, collectionPath, body) => this.asArray(this.value(context, collectionPath))
        .map(item => this.renderBlock(body, item, context)).join(''));

    result = result.replace(/{{sumDistinct\s+([^\s}]+)\s+["']([^"']+)["']\s+["']([^"']+)["']\s*}}/gi,
      (_all, path, key, field) => this.number(this.distinct(this.value(context, path), key)
        .reduce((sum, row) => sum + this.toNumber(this.value(row, field)), 0)));
    result = result.replace(/{{sumWhen\s+([^\s}]+)\s+["']([^"']+)["']\s+["']([^"']*)["']\s+["']([^"']+)["']\s*}}/gi,
      (_all, path, conditionField, conditionValue, valueField) => this.number(this.asArray(this.value(context, path))
        .filter(row => String(this.value(row, conditionField) ?? '').toUpperCase() === String(conditionValue).toUpperCase())
        .reduce((sum, row) => sum + this.toNumber(this.value(row, valueField)), 0)));
    result = result.replace(/{{date\s+([^\s}]+)\s*}}/gi,
      (_all, path) => this.escape(this.formatDate(this.value(context, path))));
    result = result.replace(/{{\s*([^#/{][^}]*)\s*}}/g,
      (_all, path) => this.escape(this.value(context, String(path).trim()) ?? ''));
    return result;
  }

  private sanitizeCss(css: string): string {
    return String(css || '')
      .replace(/@import[^;]+;?/gi, '')
      .replace(/expression\s*\([^)]*\)/gi, '')
      .replace(/url\s*\(\s*['"]?\s*(javascript|vbscript|data\s*:\s*text\/html)[^)]*\)/gi, 'none');
  }

  private renderBlock(body: string, item: any, root: any): string {
    const scoped = { ...root, ...(item || {}), this: item };
    return this.renderInternal(body, scoped);
  }

  private distinct(value: any, key: string): any[] {
    const seen = new Set<string>();
    return this.asArray(value).filter(item => {
      const id = String(this.value(item, key) ?? '');
      if (seen.has(id)) return false;
      seen.add(id);
      return true;
    });
  }

  private value(source: any, path: string): any {
    return String(path).split('.').reduce((current: any, part: string) => {
      if (current == null) return undefined;
      if (Array.isArray(current) && !/^\d+$/.test(part)) current = current[0];
      if (current == null) return undefined;
      const key = Object.keys(current).find(candidate => candidate.toLowerCase() === part.toLowerCase());
      return key == null ? undefined : current[key];
    }, source);
  }

  private packet(response: any, key: string): any[] { return this.asArray(this.packetValue(response, key)); }

  private asArray(value: any): any[] {
    if (Array.isArray(value)) return value;
    if (typeof value === 'string') {
      try { const parsed = JSON.parse(value); return Array.isArray(parsed) ? parsed : []; } catch { return []; }
    }
    return [];
  }

  private toNumber(value: any): number { const result = Number(value); return Number.isFinite(result) ? result : 0; }
  private number(value: number): string { return Number.isInteger(value) ? String(value) : value.toFixed(2); }
  private escape(value: any): string {
    return String(value ?? '').replace(/[&<>'"]/g, character => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;' }[character] as string));
  }
  private formatDate(value: any): string {
    if (!value) return '';
    const date = new Date(value);
    return Number.isNaN(date.getTime()) ? String(value) : date.toLocaleDateString('en-GB');
  }

  private call(context: string, packets: any): Promise<any> {
    return new Promise((resolve, reject) => this.api.getPostApiResponse(
      this.componentId, context, packets, true,
      (response: any) => response?.Result < 0
        ? reject(new Error(response.ErrorMsg || this.errorDetail(response) || 'Print request failed.'))
        : resolve(response)
    ));
  }

  private errorDetail(response: any): string {
    const packets = response?.oDataOutPackets || response?.DataOutPackets || {};
    const value = Object.keys(packets).map(key => packets[key]).find(item => typeof item === 'string');
    return value || '';
  }
}
