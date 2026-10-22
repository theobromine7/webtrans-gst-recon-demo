import { Component, EventEmitter, Input, OnDestroy, OnInit, Output } from '@angular/core';
import { Router, NavigationEnd } from '@angular/router';
import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { LocalStorageService } from '../../framework/core/localstorage.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { SIDEBAR_STRUCTURE } from './sidebar.config';
import { GlobalDomainUtilityService } from '../../domain/global/global-domain-utility.service';
import { IntegratedNavService } from 'src/app/Components/integrated/integrated-nav.service';

@Component({
  selector: 'app-sidebar',
  templateUrl: './sidebar.component.html',
  styleUrls: ['./sidebar.component.css'],
})
export class SidebarComponent implements OnInit, OnDestroy {
  @Input() isSidebarCollapsed: boolean = true;
  @Output() navigate = new EventEmitter<void>();

  oLogisticSessionData: LogisticSessionData = null;

  menuItems: any[] = [];
  filteredMenuItems: any[] = [];
  searchText = '';
  activeMenuId: string | null = null;
  private routerSubscription: Subscription;
  private readonly preloadedIconPaths = new Set<string>();
  private readonly onStorageChanged = (event: StorageEvent): void => {
    if (event.key === 'LegacySessionData' || event.key === this.oLocalStorageService.getSessionChangedKey()) {
      this.loadSidebarMenu();
    }
  };
  private readonly onLocalStorageChanged = (event: Event): void => {
    const storageEvent = event as CustomEvent;
    const key = storageEvent.detail?.key;
    if (!key || key === 'LegacySessionData') {
      this.loadSidebarMenu();
    }
  };

  constructor(
    private oRouter: Router,
    private oLocalStorageService: LocalStorageService,
    private integratedNav: IntegratedNavService,
  ) {}

  ngOnInit(): void {
    this.activeMenuId = localStorage.getItem('WebtransActiveSidebarMenuId');
    this.loadSidebarMenu();
    window.addEventListener('storage', this.onStorageChanged);
    window.addEventListener('WebtransLocalStorageChanged', this.onLocalStorageChanged);

    this.routerSubscription = this.oRouter.events
      .pipe(filter((e) => e instanceof NavigationEnd))
      .subscribe(() => this.loadSidebarMenu());
  }

  ngOnDestroy(): void {
    window.removeEventListener('storage', this.onStorageChanged);
    window.removeEventListener('WebtransLocalStorageChanged', this.onLocalStorageChanged);
    this.routerSubscription?.unsubscribe();
  }

  onNavigate(): void {
    // NavigationEnd subscription is already set up in ngOnInit.
    // Avoid creating duplicate subscriptions on each click.
    return;
  }

  /*      MAIN SIDEBAR BUILD LOGIC     */
  loadSidebarMenu(): void {
    this.oLogisticSessionData = this.oLocalStorageService.getSessionData();
    if (!this.oLogisticSessionData?.CustomData) return;

    let componentList: any[] = [];
    try {
      componentList = JSON.parse(
        this.oLogisticSessionData.CustomData.ComponentList,
      );
    } catch {
      return;
    }

    /* Component > Label Map */
    const componentDescriptionMap: Record<string, string> = {};
    componentList.forEach((item) => {
      const names = item.ComponentNames?.split(',') || [];
      const descs = item.ComponentDescriptions?.split(',') || [];

      names.forEach((name: string, i: number) => {
        componentDescriptionMap[name.trim()] =
          descs[i]?.trim() || name.replace('Component', '');
      });
    });
 
    /* Component > Route Map */
    const componentRouteMap: Record<string, string> = {};
    GlobalDomainUtilityService.extractRoutesFromRouter(
      this.oRouter.config,
      componentRouteMap,
    );

    // Get all routes for components, then filter for SideBar=true here
    this.menuItems = SIDEBAR_STRUCTURE.map((header) => {
      const match = componentList.find(
        (c) => c.ParentComponentName === header.id,
      );

      if (!match) return null;

      const names = match.ComponentNames?.split(',') || [];
      const positionsArr = (match.position?.split(',') || []).map((p: string) => {
        const n = parseInt((p || '').trim(), 10);
        return Number.isFinite(n) ? n : 0;
      });

      const children = names
        .map((componentName: string, idx: number) => {
          const comp = componentName.trim();
          const route = componentRouteMap[comp];

          // Find the route definition in the router config for this component
          let foundRoute = findRouteByComponentName(
            this.oRouter.config,
            comp,
          );
          if (!route || !foundRoute?.data?.['SideBar']) return null;

          // Check for integrated route
          const pos = positionsArr[idx] || 0;

          if (
            foundRoute?.data?.integrated === true &&
            foundRoute?.data?.SRC
          ) {
            return {
              component: comp,
              label: componentDescriptionMap[comp],
              route: {
                R_path: route,
                type: 'integrated',
                src: foundRoute.data.SRC,
              },
              position: pos,
              origIndex: idx,
            };
          }

          return {
            component: comp,
            label: componentDescriptionMap[comp],
            route: route,
            position: pos,
            origIndex: idx,
          };
        })
        .filter(Boolean) as any[];

      // Sort by provided position per header: non-zero positions ascending,
      // zeros are placed last while preserving original order among zeros.
      children.sort((a: any, b: any) => {
        const pa = a.position || 0;
        const pb = b.position || 0;
        const na = pa === 0 ? Number.MAX_SAFE_INTEGER : pa;
        const nb = pb === 0 ? Number.MAX_SAFE_INTEGER : pb;
        if (na === nb) return (a.origIndex ?? 0) - (b.origIndex ?? 0);
        return na - nb;
      });

      // Only return header if it has children
      if (children.length === 0) return null;

      return {
        ...header,
        children: children,
      };
    }).filter(Boolean);

    this.filteredMenuItems = [...this.menuItems];
    this.preloadMenuIcons();
    this.syncActiveMenuWithCurrentRoute();

    // If a search is active, reapply it so the filtered view persists
    // after navigation (searchText remains in the input).
    if (this.searchText && this.searchText.trim()) {
      this.filterMenu();
    }

    // Helper to find route by componentName in router config
    function findRouteByComponentName(
      routes: any[],
      componentName: string,
    ): any {
      for (const route of routes) {
        if (route.data?.['componentName'] === componentName) return route;
        if (route.children?.length) {
          const found = findRouteByComponentName(route.children, componentName);
          if (found) return found;
        }
        const lazyRoutes = (route as any)._loadedConfig?.routes;
        if (lazyRoutes?.length) {
          const found = findRouteByComponentName(lazyRoutes, componentName);
          if (found) return found;
        }
      }
      return null;
    }
  }

  /* ===========================================================
     SEARCH FILTER
     =========================================================== */
  filterMenu(): void {
    const search = this.searchText.toLowerCase();

    this.filteredMenuItems = this.menuItems
      .map((menu) => {
        const children = menu.children.filter((child: any) =>
          child.label.toLowerCase().includes(search),
        );

        if (menu.label.toLowerCase().includes(search) || children.length) {
          return { ...menu, children };
        }
        return null;
      })
      .filter(Boolean);
  }

  clearSearch(): void {
    if (!this.searchText) return;
    this.searchText = '';
    this.filteredMenuItems = [...this.menuItems];
  }

  toggleMenu(menuId: string): void {
    this.activeMenuId = this.activeMenuId === menuId ? null : menuId;
    if (this.activeMenuId) {
      localStorage.setItem('WebtransActiveSidebarMenuId', this.activeMenuId);
    } else {
      localStorage.removeItem('WebtransActiveSidebarMenuId');
    }
  }

  isMenuSelected(menu: any): boolean {
    if (!menu?.children?.length) {
      return this.activeMenuId === menu?.id;
    }

    return this.activeMenuId === menu.id || menu.children.some((child: any) => {
      if (!child?.route || typeof child.route === 'object') {
        return false;
      }

      return this.oRouter.isActive(child.route, {
        paths: 'exact',
        queryParams: 'ignored',
        fragment: 'ignored',
        matrixParams: 'ignored',
      });
    });
  }

  isChildSelected(child: any): boolean {
    if (!child?.route || typeof child.route === 'object') {
      return false;
    }

    return this.isRouteActive(child.route);
  }

  private syncActiveMenuWithCurrentRoute(): void {
    const activeMenu = this.menuItems.find((menu: any) =>
      menu.children?.some((child: any) => child?.route && typeof child.route !== 'object' && this.isRouteActive(child.route))
    );

    if (activeMenu) {
      this.activeMenuId = activeMenu.id;
      localStorage.setItem('WebtransActiveSidebarMenuId', this.activeMenuId);
    }
  }

  private isRouteActive(route: string): boolean {
    const currentPath = this.oRouter.url.split('?')[0].replace(/\/+$/, '').toLowerCase();
    const routePath = route.replace(/^\/+|\/+$/g, '').toLowerCase();

    return currentPath === `/${routePath}` || currentPath === `/app/${routePath}`;
  }

  Navigate(route: any): void {
    if (!route) return;

    const raw = localStorage.getItem('LegacySessionData');
    const sessionId = raw ? JSON.parse(raw)?.LegacySessionId : null;

    // If route is an integrated object, navigate to the integrated component with src and sessionId as data (state)
    if ( route && typeof route === 'object' && route.type === 'integrated' && route.src ) {
      this.integratedNav.setData(route.src, sessionId);
      this.oRouter.navigate([route.R_path], {
        queryParams: { LegacySessionId: sessionId },
      });
    } else if (route) {
      this.oRouter.navigate([route], {
        queryParams: { LegacySessionId: sessionId },
      });
    }

    this.navigate.emit();
  }

  onIconError(event: Event, fallbackSrc?: string): void {
    const imageElement = event.target as HTMLImageElement;
    if (fallbackSrc && imageElement.src.indexOf(fallbackSrc) < 0) {
      imageElement.src = fallbackSrc;
      return;
    }

    imageElement.style.visibility = 'hidden';
  }

  private preloadMenuIcons(): void {
    this.menuItems.forEach((menu: any) => {
      this.preloadImage(menu.icon);
      this.preloadImage(menu.iconLight);
    });
  }

  private preloadImage(src: string): void {
    if (!src || this.preloadedIconPaths.has(src)) return;

    this.preloadedIconPaths.add(src);
    const image = new Image();
    image.src = src;
  }
}
