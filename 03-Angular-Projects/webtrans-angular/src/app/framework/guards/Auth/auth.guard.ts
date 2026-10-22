import { Injectable } from '@angular/core';
import { CanActivate, ActivatedRouteSnapshot, RouterStateSnapshot } from '@angular/router';
import { Router } from '@angular/router';
import { LocalStorageService } from '../../core/localstorage.service';
import { LogisticSessionData } from '../../core/core-models';

@Injectable({ providedIn: 'root' })
export class AuthGuard implements CanActivate {
  constructor(private router: Router, private oLocalStorageService: LocalStorageService) {}

  async canActivate(route: ActivatedRouteSnapshot, state: RouterStateSnapshot): Promise<boolean> {
    //const session: LogisticSessionData = this.oLocalStorageService.getSessionData();
    let session: any = this.oLocalStorageService.getSessionData();
    const isAnonymous = route.data?.['anonymous'] === true;

    // ❌ No session
    if (!session) {
      if (isAnonymous) {
        return true;
      } else {
        await this.router.navigate(['/auth/login']);
        return false;
      }
    }

    // ✅ Has session, prevent login access
    if (state.url.includes('/auth/login')) {
      if (!this.oLocalStorageService.isSessionSelectionComplete(session)) {
        return true;
      }

      await this.router.navigate(['/App/home']);
      return false;
    }

    return true;
  }
}
