import { Injectable } from '@angular/core';
import { LocalStorageService } from './localstorage.service';

/**
 * Route path (under /domain, lower-case) -> the component name registered in TBL_COMPONENT_MASTER.
 * Mirrors `data.componentName` in domain-routing.module.ts (page-access.service.spec.ts fails if they drift apart).
 */
export const PAGE_COMPONENT_BY_PATH: Readonly<Record<string, string>> = {
  'cnlist': 'CnlistPage', 'cnentry': 'CnentryPage',
  'short-gclist': 'ShortGCListPage', 'short-gcentry': 'ShortGCentryPage',
  'indentlist': 'IndentListPage', 'indententry': 'IndenentrytPage',
  'larlist': 'LARviewlistPage', 'larentry': 'LARentrypagePage',
  'lhslist': 'LhslistPage', 'lhsentry': 'LhsentryPage',
  'lhs-approval-list': 'LhsApprovalListPage', 'lhs-approval-entry': 'LhsApprovalEntryPage',
  'gdmlist': 'GdmviewlistPage', 'gdmentry': 'GdmentryPage',
  'deliverylist': 'DeliveryentryviewlistPage', 'deliveryentry': 'DeliveryentryPage',
  'drslist': 'DrslistPage', 'drsentry': 'DrsentryPage',
  'podupload': 'PoduploadPage',
  'settlementlist': 'SettlementlistPage', 'settlemententry': 'SettlemententryPage',
  'party': 'PartyPage', 'vehicle': 'VehiclePage',
  'parkdispatch': 'ParkdispatchPage', 'lrprint': 'LrprintPage',
};

export interface ComponentListEntry { headId: number; head: string; names: string[]; descriptions: string[]; positions: string[]; }

/**
 * Which pages the signed-in user may open. Same source as the web app: the login response puts the user's
 * role-mapped components in session.CustomData.ComponentList (rwf_sp_getLoginSessionData:
 * TBL_COMPONENT_MASTER x TBL_COMPONENT_ROLE_MAPPING x TBL_USER_ROLE_MAPPING), one entry per nav head with
 * comma separated ComponentNames. Matching is case-insensitive, like the web DomainGuard.
 */
@Injectable({ providedIn: 'root' })
export class PageAccessService {
  private rawSession: string | null | undefined;
  private allowed = new Set<string>();
  private rawEntries: string | null | undefined;
  private parsedEntries: ComponentListEntry[] = [];

  constructor(private storage: LocalStorageService) {}

  /** True when there is a signed-in session at all. */
  get hasSession(): boolean { return !!this.storage.getRawSessionData(); }

  /** Components the user may open (lower-case). Re-parsed only when the stored session changes. */
  allowedComponents(): ReadonlySet<string> {
    const raw = this.storage.getRawSessionData();
    if (raw === this.rawSession) return this.allowed;
    this.rawSession = raw;
    this.allowed = PageAccessService.parseAllowed(raw);
    return this.allowed;
  }

  /** An empty or unknown component name is not access-controlled (the web treats '' and 'n' the same way). */
  isAllowed(componentName?: string | null): boolean {
    const name = (componentName ?? '').trim().toLowerCase();
    if (!name || name === 'n') return true;
    return this.allowedComponents().has(name);
  }

  /** Access for an app URL such as '/domain/CNList?x=1'. URLs that are not controlled pages are allowed. */
  isUrlAllowed(url?: string | null): boolean {
    const component = PageAccessService.componentForUrl(url);
    return component ? this.isAllowed(component) : true;
  }

  /** True when the user has no mobile page at all (nothing mapped to their role). */
  hasNoPages(): boolean {
    return !Object.values(PAGE_COMPONENT_BY_PATH).some(name => this.isAllowed(name));
  }

  static componentForUrl(url?: string | null): string | undefined {
    const path = (url ?? '').split(/[?#]/)[0].replace(/^\/+/, '').replace(/^domain\//i, '').replace(/\/+$/, '').toLowerCase();
    return PAGE_COMPONENT_BY_PATH[path];
  }

  /** One ComponentList entry per nav head, with the comma separated columns split into aligned arrays. */
  static parseEntries(rawSession: string | null | undefined): ComponentListEntry[] {
    if (!rawSession) return [];
    const split = (v: unknown): string[] => Array.isArray(v) ? v.map(x => String(x).trim()) : typeof v === 'string' ? v.split(',').map(x => x.trim()) : [];
    try {
      const list = JSON.parse(rawSession)?.CustomData?.ComponentList;
      const entries: any[] = typeof list === 'string' ? JSON.parse(list || '[]') : Array.isArray(list) ? list : [];
      return entries.map(e => ({
        headId: Number(e?.NavManuHead) || 0, head: String(e?.ParentComponentName ?? '').trim(),
        names: split(e?.ComponentNames), descriptions: split(e?.ComponentDescriptions), positions: split(e?.position),
      }));
    } catch { return []; } // unreadable session or list: nothing is allowed (fail closed, as on the web)
  }

  static parseAllowed(rawSession: string | null | undefined): Set<string> {
    const allowed = new Set<string>();
    PageAccessService.parseEntries(rawSession).forEach(e => e.names.forEach(n => { if (n) allowed.add(n.toLowerCase()); }));
    return allowed;
  }

  /** ComponentList entries of the current session (re-parsed only when the stored session changes). */
  entries(): readonly ComponentListEntry[] {
    const raw = this.storage.getRawSessionData();
    if (raw !== this.rawEntries) { this.rawEntries = raw; this.parsedEntries = PageAccessService.parseEntries(raw); }
    return this.parsedEntries;
  }
}
