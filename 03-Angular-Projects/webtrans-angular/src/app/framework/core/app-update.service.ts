import { Injectable, NgZone } from '@angular/core';

/**
 * Tells the user when a new build has been deployed and reloads on OK.
 *
 * Replaces the ServiceWorker (SwUpdate) prompt, which does not work while the
 * site is sub-hosted under the main domain (e.g. /NIRMAL/NG, /SHREE/NG).
 * Every production build gives the main bundle a new hash (main.<hash>.js), so
 * the index.html currently deployed at this client's base href is fetched and
 * its main bundle compared with the one this tab is running.
 */
@Injectable({
  providedIn: 'root'
})
export class AppUpdateService {
  private readonly nCheckIntervalMs: number = 5 * 60 * 1000;
  private readonly nMinGapBetweenChecksMs: number = 60 * 1000;
  private readonly oMainBundleRegex: RegExp = /main\.[0-9a-f]+\.js/i;
  private sRunningMainBundle: string | null = null;
  private nLastCheckAt: number = 0;
  private lStarted: boolean = false;
  private lPromptOpen: boolean = false;

  constructor(private ngZone: NgZone) {}

  public startChecking(): void {
    if (this.lStarted) {
      return;
    }

    this.sRunningMainBundle = this.getRunningMainBundle();
    // Dev server (ng serve) has no hashed bundle: nothing to compare.
    if (!this.sRunningMainBundle) {
      return;
    }

    this.lStarted = true;

    this.ngZone.runOutsideAngular(() => {
      window.setInterval(() => this.checkForUpdate(), this.nCheckIntervalMs);

      document.addEventListener('visibilitychange', () => {
        if (document.visibilityState === 'visible') {
          this.checkForUpdate();
        }
      });
    });
  }

  public async checkForUpdate(): Promise<void> {
    const nNow: number = new Date().getTime();
    if (this.lPromptOpen || (nNow - this.nLastCheckAt) < this.nMinGapBetweenChecksMs) {
      return;
    }
    this.nLastCheckAt = nNow;

    let sDeployedMainBundle: string | null = null;
    try {
      // The base href root serves this client's index.html (e.g. /NIRMAL/NG/).
      const oBaseUrl: URL = new URL(document.baseURI);
      const sIndexUrl: string = oBaseUrl.origin + oBaseUrl.pathname + '?v=' + nNow;
      const oResponse: Response = await fetch(sIndexUrl, { cache: 'no-store' });
      if (!oResponse.ok) {
        return;
      }
      sDeployedMainBundle = (await oResponse.text()).match(this.oMainBundleRegex)?.[0] || null;
    } catch {
      // Offline or server restarting: try again on the next check.
      return;
    }

    if (!sDeployedMainBundle || sDeployedMainBundle === this.sRunningMainBundle) {
      return;
    }

    this.lPromptOpen = true;
    if (confirm('A new version of WebTrans is available. Click OK to reload and get the latest update.')) {
      window.location.reload();
      return;
    }
    // Cancelled: ask again on a later check.
    this.lPromptOpen = false;
  }

  private getRunningMainBundle(): string | null {
    const aScripts: HTMLScriptElement[] = Array.from(document.querySelectorAll('script[src]'));

    for (const oScript of aScripts) {
      const sMatch: string | undefined = (oScript.getAttribute('src') || '').match(this.oMainBundleRegex)?.[0];
      if (sMatch) {
        return sMatch;
      }
    }

    return null;
  }
}
