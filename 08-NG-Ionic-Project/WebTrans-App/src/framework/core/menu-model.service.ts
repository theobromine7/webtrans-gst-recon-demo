import { Injectable } from '@angular/core';
import { Route } from '@angular/router';
import { domainRoutes } from 'src/app/domain/domain-routing.module';
import { PageAccessService } from './page-access.service';

export interface MenuLink {
  component: string; label: string; route: string; icon: string; relatedRoutes: string[]; position: number; origIndex: number;
}
export interface MenuGroup { key: string; label: string; items: MenuLink[]; }

/**
 * Single source of truth for the permitted menu, like the web MenuModelService. The sidebar and the Home tiles
 * both render from buildGroups(), so a page can never show in one and be missing from the other.
 *
 *   group  = one ComponentList entry (nav head); "Mobile Booking" is shown as "Booking"; groups follow the head row id
 *   label  = the component's description in TBL_COMPONENT_MASTER (falls back to the route title)
 *   order  = position ascending, 0 / empty last, then original order
 *   pages  = only routes flagged `data.SideBar` (lists and single pages, not entry pages) the user is mapped to
 */
@Injectable({ providedIn: 'root' })
export class MenuModelService {
  private cache?: { entries: unknown; groups: MenuGroup[] };
  private routesByComponent?: Map<string, Route>;

  constructor(private access: PageAccessService) {}

  /** Same array instance until the session changes, so templates can bind to it cheaply. */
  buildGroups(): MenuGroup[] {
    const entries = this.access.entries();
    if (this.cache?.entries === entries) return this.cache.groups;
    const groups = [...entries].sort((a, b) => a.headId - b.headId).map(entry => {
      const items: MenuLink[] = [];
      entry.names.forEach((name, origIndex) => {
        const route = name ? this.routeFor(name) : undefined;
        if (!route?.data?.['SideBar'] || !route.path) return;
        const position = parseInt(entry.positions[origIndex] ?? '', 10);
        items.push({
          component: name, origIndex, position: Number.isFinite(position) ? position : 0,
          label: entry.descriptions[origIndex] || String(route.data['title'] ?? name).replace(/\s*List$/i, ''),
          route: '/domain/' + route.path, icon: String(route.data['icon'] ?? 'document-text-outline'),
          relatedRoutes: ((route.data['related'] as string[] | undefined) ?? []).map(r => '/domain/' + r),
        });
      });
      const rank = (p: number) => p === 0 ? Number.MAX_SAFE_INTEGER : p;
      items.sort((a, b) => rank(a.position) - rank(b.position) || a.origIndex - b.origIndex);
      return { key: entry.head || String(entry.headId), label: (entry.head || 'Other').replace(/^Mobile\s+/i, ''), items };
    }).filter(group => group.items.length > 0);
    this.cache = { entries, groups };
    return groups;
  }

  /** The permitted menu entry for a route URL such as '/domain/CNList?x=1' (entry pages resolve to their list). */
  linkForUrl(url?: string | null): MenuLink | undefined {
    const path = (url ?? '').split(/[?#]/)[0].replace(/\/+$/, '').toLowerCase();
    return this.buildGroups().flatMap(g => g.items).find(i => i.route.toLowerCase() === path);
  }

  private routeFor(componentName: string): Route | undefined {
    if (!this.routesByComponent) {
      this.routesByComponent = new Map();
      for (const r of domainRoutes[0].children ?? []) {
        const name = r.data?.['componentName'] as string | undefined;
        if (name) this.routesByComponent.set(name.toLowerCase(), r);
      }
    }
    return this.routesByComponent.get(componentName.toLowerCase());
  }
}
