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
      ClientName: (clientName || 'DEFAULT').trim().toUpperCase(),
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

  saveConfiguration(configuration: PrintConfiguration): Promise<PrintConfiguration | null> {
    const packet: any = {
      RowID: configuration.RowID ? String(configuration.RowID) : '',
      ComponentID: configuration.ComponentID,
      ComponentName: configuration.ComponentName,
      HTMLTemplate: configuration.HTMLTemplate,
      SPUsed: configuration.SPUsed,
      IsActive: configuration.IsActive ? '1' : '0',
      BranchRowID: configuration.BranchRowID == null ? '' : String(configuration.BranchRowID),
      ClientName: configuration.ClientName.trim().toUpperCase()
    };
    return this.call('savePrintConfiguration', packet)
      .then(response => this.packet(response, 'Result1')[0] || null);
  }

  responseContext(response: any): any {
    const packets = response?.oDataOutPackets || response?.DataOutPackets || {};
    const context: any = { now: new Date().toLocaleString() };
    Object.keys(packets).forEach(key => {
      if (/^Result\d+$/.test(key)) context[key] = this.asArray(packets[key]);
    });
    const first = context.Result1?.[0] || {};
    return { ...context, ...first };
  }

  configurationFromResponse(response: any): PrintConfiguration | null {
    const packets = response?.oDataOutPackets || response?.DataOutPackets || {};
    const value = packets.Configuration;
    if (!value) return null;
    return typeof value === 'string' ? JSON.parse(value) : value;
  }

  render(template: string, context: any): string {
    return this.sanitizeDocument(this.renderInternal(template, context));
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

  safeHtml(html: string): SafeHtml {
    return this.sanitizer.bypassSecurityTrustHtml(this.sanitizeDocument(html));
  }

  private renderBlock(body: string, item: any, root: any): string {
    const scoped = { ...root, ...(item || {}), this: item };
    return this.renderInternal(body, scoped);
  }

  private sanitizeDocument(html: string): string {
    const parser = new DOMParser();
    const documentValue = parser.parseFromString(html, 'text/html');
    documentValue.querySelectorAll('script, iframe, object, embed, base').forEach(node => node.remove());
    documentValue.querySelectorAll('*').forEach(element => {
      Array.from(element.attributes).forEach(attribute => {
        const name = attribute.name.toLowerCase();
        const value = attribute.value.trim().toLowerCase();
        if (name.startsWith('on') || ((name === 'href' || name === 'src') && value.startsWith('javascript:')))
          element.removeAttribute(attribute.name);
      });
    });
    return '<!doctype html>\n' + documentValue.documentElement.outerHTML;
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
      const key = Object.keys(current).find(candidate => candidate.toLowerCase() === part.toLowerCase());
      return key == null ? undefined : current[key];
    }, source);
  }

  private packet(response: any, key: string): any[] {
    const packets = response?.oDataOutPackets || response?.DataOutPackets || {};
    return this.asArray(packets[key]);
  }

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
      (response: any) => response?.Result < 0 ? reject(new Error(response.ErrorMsg || 'Print request failed.')) : resolve(response)
    ));
  }
}
