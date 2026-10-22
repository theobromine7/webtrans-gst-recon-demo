import { Injectable, NgZone } from '@angular/core';
import { Router } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

@Injectable({
  providedIn: 'root'
})
export class SessionManagementService {
  private readonly nSessionTimeoutMs: number = 60 * 60 * 1000;
  private readonly nActivityUpdateThrottleMs: number = 30 * 1000;
  private readonly nTimeoutCheckMs: number = 60 * 1000;
  private readonly sLastActivityKey: string = 'LegacySessionLastActivityAt';
  private readonly sSessionExpiredKey: string = 'LegacySessionExpired';
  private lInitialized: boolean = false;
  private nLastLocalActivityWriteAt: number = 0;
  private nTimeoutHandle: any = null;

  constructor(
    private oLocalStorageService: LocalStorageService,
    private router: Router,
    private ngZone: NgZone
  ) {}

  public async initialize(): Promise<void> {
    if (this.lInitialized) {
      return;
    }

    this.lInitialized = true;
    // New tab: pick up the session from another open tab of this client before routing starts.
    await this.oLocalStorageService.restoreSessionFromOtherTabs();
    this.recordActivity(true);
    this.registerBrowserActivityListeners();

    this.oLocalStorageService.onOtherTabMessage((oMessage: any) => {
      this.handleOtherTabMessage(oMessage);
    });

    this.ngZone.runOutsideAngular(() => {
      this.nTimeoutHandle = window.setInterval(() => {
        this.expireSessionIfInactive();
      }, this.nTimeoutCheckMs);
    });
  }

  public recordApiActivity(): void {
    this.recordActivity(true);
  }

  public getSessionExpiredKey(): string {
    return this.sSessionExpiredKey;
  }

  private registerBrowserActivityListeners(): void {
    const aEvents: string[] = ['click', 'keydown', 'mousemove', 'mousedown', 'scroll', 'touchstart'];

    this.ngZone.runOutsideAngular(() => {
      aEvents.forEach((sEventName: string) => {
        window.addEventListener(sEventName, () => this.recordActivity(false), { passive: true });
      });
    });
  }

  private recordActivity(lForceWrite: boolean): void {
    if (!this.hasActiveSession()) {
      return;
    }

    const nNow: number = new Date().getTime();
    if (!lForceWrite && (nNow - this.nLastLocalActivityWriteAt) < this.nActivityUpdateThrottleMs) {
      return;
    }

    this.nLastLocalActivityWriteAt = nNow;
    this.oLocalStorageService.saveData(this.sLastActivityKey, nNow.toString());
  }

  private handleOtherTabMessage(oMessage: any): void {
    if (oMessage.Type === 'SessionChanged') {
      this.reloadWithLatestSession(oMessage.Value);
      return;
    }

    if (oMessage.Type === 'Clear' || (oMessage.Type === 'Save' && oMessage.Key === this.sSessionExpiredKey)) {
      this.handleSessionExpired();
    }
  }

  private reloadWithLatestSession(sChangeData: string | null): void {
    if (this.oLocalStorageService.isCurrentTabSessionChange(sChangeData)) {
      return;
    }

    const sSessionData: string = this.oLocalStorageService.getData('LegacySessionData');
    if (!sSessionData) {
      return;
    }

    let oSessionData: any = {};
    try {
      oSessionData = JSON.parse(sSessionData);
    } catch {
      console.error('Invalid LegacySessionData received from another tab.');
      return;
    }

    const sLegacySessionId: string = oSessionData?.LegacySessionId || this.oLocalStorageService.getData('LegacySessionId');
    if (!sLegacySessionId) {
      return;
    }

    this.oLocalStorageService.saveData('LegacySessionId', sLegacySessionId);
    this.oLocalStorageService.saveData(sLegacySessionId, sSessionData);

    this.ngZone.run(() => {
      this.router.navigate(['/App/home'], {
        queryParams: { LegacySessionId: sLegacySessionId },
        replaceUrl: true
      });
    });
  }

  private expireSessionIfInactive(): void {
    if (!this.hasActiveSession()) {
      return;
    }

    const nLastActivityAt: number = Number(this.oLocalStorageService.getData(this.sLastActivityKey) || '0');
    if (!nLastActivityAt) {
      this.recordActivity(true);
      return;
    }

    const nNow: number = new Date().getTime();
    if ((nNow - nLastActivityAt) < this.nSessionTimeoutMs) {
      return;
    }

    this.expireSession('SessionTimeout');
  }

  private expireSession(sReason: string): void {
    this.oLocalStorageService.clearData();
    this.oLocalStorageService.saveData(this.sSessionExpiredKey, JSON.stringify({
      Reason: sReason,
      ExpiredAt: new Date().toISOString()
    }));
    this.redirectToLogin();
  }

  private handleSessionExpired(): void {
    this.oLocalStorageService.clearData(false);
    this.redirectToLogin();
  }

  private redirectToLogin(): void {
    const sBaseHref: string = document.getElementsByTagName('base')[0]?.getAttribute('href') || '/';
    window.location.href = window.location.origin + sBaseHref;
  }

  private hasActiveSession(): boolean {
    return !!this.oLocalStorageService.getData('LegacySessionData');
  }
}
