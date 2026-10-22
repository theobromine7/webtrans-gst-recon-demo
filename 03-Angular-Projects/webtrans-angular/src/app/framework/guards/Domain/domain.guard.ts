
import { Injectable } from '@angular/core';
import { CanActivate, CanActivateChild, ActivatedRouteSnapshot, RouterStateSnapshot, Router } from '@angular/router';
import { LocalStorageService } from '../../core/localstorage.service';
import { LogisticSessionData } from '../../core/core-models';
import { environment } from 'src/environments/environment';

@Injectable({ providedIn: 'root' })
export class DomainGuard implements CanActivate, CanActivateChild {
  constructor(
    private router: Router,
    private oLocalStorageService: LocalStorageService
  ) { }

  canActivate(route: ActivatedRouteSnapshot, state: RouterStateSnapshot): boolean {
    if (environment.IsIntegrated) {
      return true;
    }

    //const session: LogisticSessionData = this.storage.getSessionData();
    let session: any = this.getValidSessionData();
    const isAnonymous = route.data?.['anonymous'] === true;
    const bypass = route.data?.['bypass'] === true;
    const componentName = route.data?.['componentName']?.toLowerCase() || '';

    // 1. No session
    if (!session) {
      if (isAnonymous) return true;
      //if (session.CustomData.IsIntegrated)return true;
      this.router.navigate(['/auth/login']);
      return false;
    }

    if (!this.oLocalStorageService.isSessionSelectionComplete(session)) {
      this.router.navigate(['/auth/login']);
      return false;
    }

    // 2. Session exists: allow bypassed routes
    if (bypass) {
      return true;
    }

    if (!componentName || componentName === 'n') return true;
    // 3. Check ComponentList
    try {
      const componentList = JSON.parse(session.CustomData?.ComponentList || '[]');
      const allowed = new Set<string>();

      for (const entry of componentList) {
        const names = entry.ComponentNames;
        if (Array.isArray(names)) {
          names.forEach(n => allowed.add(n.trim().toLowerCase()));
        } else if (typeof names === 'string') {
          names.split(',').forEach(n => allowed.add(n.trim().toLowerCase()));
        }
      }


      if (!allowed.has(componentName)) {
        this.router.navigate(['/App/error'], { queryParams: this.getErrorQueryParams(session, componentName) });
        return false;
      }

    } catch (err) {
      this.router.navigate(['/App/error'], { queryParams: this.getErrorQueryParams(session, componentName) });
      return false;
    }

    return true;
  }

  canActivateChild(route: ActivatedRouteSnapshot, state: RouterStateSnapshot): boolean {
    return this.canActivate(route, state);
  }

  isComponentAllowed(componentName: string): boolean {
    if (environment.IsIntegrated) {
      return true;
    }

    const Clist: LogisticSessionData = this.getValidSessionData();
    if (!Clist) {
      return false;
    }

    const componentList = JSON.parse(Clist.CustomData?.ComponentList || '[]');
    const allowed = new Set<string>();
    for (const entry of componentList) {
      const names = entry.ComponentNames;
      if (Array.isArray(names)) {
        names.forEach(n => allowed.add(n.trim()));
      } else if (typeof names === 'string') {
        names.split(',').forEach(n => allowed.add(n.trim()));
      }
    }

    return allowed.has(componentName);
  }

  private getValidSessionData(): any {
    return this.oLocalStorageService.getSessionData();
  }

  private getErrorQueryParams(session: any, componentName: string): any {
    const sLegacySessionId: string = session?.LegacySessionId || this.oLocalStorageService.getData('LegacySessionId') || '';
    const oQueryParams: any = {
      error: 'unauthorized',
      component: componentName
    };

    if (sLegacySessionId) {
      oQueryParams.LegacySessionId = sLegacySessionId;
    }

    return oQueryParams;
  }
}
