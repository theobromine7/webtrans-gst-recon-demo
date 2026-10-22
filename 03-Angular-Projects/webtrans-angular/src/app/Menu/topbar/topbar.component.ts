import { Component, EventEmitter, OnDestroy, OnInit, Output } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { RestApiService } from '../../framework/core/restapi.service';
import { LocalStorageService } from '../../framework/core/localstorage.service';
import { UtilityService } from '../../framework/core/utility.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';
import { profileComponent } from 'src/app/Auth/Profile/profile.component';
import { IntegratedNavService } from 'src/app/Components/integrated/integrated-nav.service';
import { environment } from 'src/environments/environment';

let oGbThis: any = null;

@Component({
  selector: 'app-topbar',
  templateUrl: './topbar.component.html',
  styleUrls: ['./topbar.component.css'],
})
export class TopbarComponent implements OnInit, OnDestroy {
  logoPath: string = 'assets/images/client-logo/logo_.png';
  readonly defaultLogoPath: string = 'assets/images/client-logo/logo_.png';
  readonly userIconPath: string = 'assets/images/icons/user.png';
  oLogisticSessionData: LogisticSessionData = null;
  oLocalIP: any = null;
  @Output() toggleSidebar = new EventEmitter<void>();

  // Application Config Variable
  appConfigVariable: string | null = null;
  oAppVariables: any = {};
  private appConfigLoadPromise: Promise<string> | null = null;

  private readonly onLocalStorageChanged = (event: Event): void => {
    const storageEvent = event as CustomEvent;
    const key = storageEvent.detail?.key;
    if (!key || key === 'LegacySessionData' || key === 'LGT_IS_CALL_OLD_TRACKING_PAGE') {
      oGbThis.refreshSessionData();
      oGbThis.loadCachedAppConfigVariable();
    }
  };

  private readonly onStorageChanged = (event: StorageEvent): void => {
    if (event.key === 'LegacySessionData' || event.key === 'LGT_IS_CALL_OLD_TRACKING_PAGE' || event.key === oGbThis.oLocalStorageService.getSessionChangedKey()) {
      oGbThis.refreshSessionData();
      oGbThis.loadCachedAppConfigVariable();
    }
  };

  constructor(
    private router: Router,
    private oRestApiService: RestApiService,
    private oRoute: ActivatedRoute,
    private oLocalStorageService: LocalStorageService,
    private utilityService: UtilityService,
    public dialog: MatDialog,
    private oRouter: Router,
    private integratedNav: IntegratedNavService,
  ) {}

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oLocalIP = oGbThis.oLocalStorageService.getData('LocalIp');
    oGbThis.refreshSessionData();
    oGbThis.loadAppConfigVariable();

    const clientCodeMeta = document.querySelector('meta[name="client-code"]') as HTMLMetaElement;
    const clientCode = clientCodeMeta?.content || '';
    oGbThis.logoPath = clientCode ? `assets/images/client-logo/logo_${clientCode}.png` : oGbThis.defaultLogoPath;
    oGbThis.preloadImage(oGbThis.logoPath);
    oGbThis.preloadImage(oGbThis.userIconPath);
    window.addEventListener('storage', oGbThis.onStorageChanged);
    window.addEventListener('WebtransLocalStorageChanged', oGbThis.onLocalStorageChanged);
  }

  ngOnDestroy(): void {
    window.removeEventListener('storage', oGbThis.onStorageChanged);
    window.removeEventListener('WebtransLocalStorageChanged', oGbThis.onLocalStorageChanged);
  }

  /**
   * Fetches LGT_IS_CALL_OLD_TRACKING_PAGE via the standard LGT_TOOLS getEntryPageData pattern
   */
  public loadAppConfigVariable(): Promise<string> {
    oGbThis.loadCachedAppConfigVariable();

    const sContext = 'getEntryPageData';
    const oDataInPackets: any = {
      'AppListRefNames': '',
      'AppVariableNames': 'LGT_IS_CALL_OLD_TRACKING_PAGE',
      'EntityRowId': '-1',
    };

    oGbThis.appConfigLoadPromise = new Promise<string>((resolve) => {
      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_TOOLS',
        sContext,
        oDataInPackets,
        false,
        (oApiResponse: any) => {
          try {
            const rawVars = oApiResponse?.DataOutPackets?.['AppVariables'];
            if (rawVars) {
              oGbThis.oAppVariables = typeof rawVars === 'string' ? JSON.parse(rawVars) : rawVars;
              const val = oGbThis.oAppVariables?.['LGT_IS_CALL_OLD_TRACKING_PAGE'];
              if (val !== undefined && val !== null) {
                oGbThis.appConfigVariable = String(val).trim();
                oGbThis.oLocalStorageService.saveData('LGT_IS_CALL_OLD_TRACKING_PAGE', String(oGbThis.appConfigVariable));
              }
            }
          } catch (e) {
            console.error('Failed to parse AppVariables for TopbarComponent:', e);
          }
          resolve(String(oGbThis.appConfigVariable ?? '0'));
        }
      );
    });

    return oGbThis.appConfigLoadPromise;
  }

  /**
   * Reads cached variable from LocalStorageService or session CustomData
   */
  private loadCachedAppConfigVariable(): void {
    oGbThis.appConfigVariable = null;

    const cached = oGbThis.oLocalStorageService.getData('LGT_IS_CALL_OLD_TRACKING_PAGE');
    if (cached !== null && cached !== undefined && cached !== '') {
      const normalizedCached = String(cached).trim();
      if (normalizedCached !== '') {
        oGbThis.appConfigVariable = normalizedCached;
        return;
      }
    }

    const sessionVal = oGbThis.oLogisticSessionData?.CustomData?.['LGT_IS_CALL_OLD_TRACKING_PAGE'];
    if (sessionVal !== null && sessionVal !== undefined && sessionVal !== '') {
      oGbThis.appConfigVariable = String(sessionVal).trim();
    }
  }

  /**
   * Resolves active legacy session ID with fallback null-safety
   */
  private getLegacySessionId(): string {
    const rawData = localStorage.getItem('LegacySessionData');
    if (rawData) {
      try {
        const sessionData = JSON.parse(rawData);
        if (sessionData?.LegacySessionId) {
          return sessionData.LegacySessionId;
        }
        if (sessionData?.CoreSessionData?.LegacySessionId) {
          return sessionData.CoreSessionData.LegacySessionId;
        }
      } catch {
        // Ignore JSON parse errors
      }
    }

    const sessionData: any = oGbThis.oLocalStorageService.getSessionData();
    if (sessionData?.LegacySessionId) {
      return sessionData.LegacySessionId;
    }
    if (sessionData?.CoreSessionData?.LegacySessionId) {
      return sessionData.CoreSessionData.LegacySessionId;
    }

    return oGbThis.oLocalStorageService.getData('LegacySessionId') || '';
  }

  /**
   * Navigates to the OLD integrated tracking page (tracking_lrNew.aspx)
   */
  private navigateToOldTrackingPage(): void {
    const sessionId = oGbThis.getLegacySessionId();
    oGbThis.integratedNav.setData(environment.CTS_tracking_lrNew, sessionId);
    oGbThis.oRouter.navigate(['tracking_lrNew'], {
      queryParams: {
        LegacySessionId: sessionId,
      },
    });
  }

  /**
   * Navigates to the NEW tracking page ('/Tracking')
   */
  private navigateToNewTrackingPage(): void {
    const sessionId = oGbThis.getLegacySessionId();
    oGbThis.oRouter.navigate(['/Tracking'], {
      queryParams: {
        LegacySessionId: sessionId,
      },
    });
  }

  /**
   * Truck icon click event handler
   */
  async onClickGoToTrackingEntry(): Promise<void> {
    // Complete null-safety check: if not yet loaded in memory, try cache or wait for pending call
    if (oGbThis.appConfigVariable === null || oGbThis.appConfigVariable === undefined || oGbThis.appConfigVariable === '') {
      oGbThis.loadCachedAppConfigVariable();

      if ((oGbThis.appConfigVariable === null || oGbThis.appConfigVariable === undefined || oGbThis.appConfigVariable === '') && oGbThis.appConfigLoadPromise) {
        try {
          await Promise.race([
            oGbThis.appConfigLoadPromise,
            new Promise((res) => setTimeout(res, 1000)),
          ]);
        } catch {
          // Fallback
        }
      }
    }

    // Conditional routing logic
    if (String(oGbThis.appConfigVariable ?? '').trim() === '1') {
      oGbThis.navigateToOldTrackingPage();
    } else {
      oGbThis.navigateToNewTrackingPage();
    }
  }

  openProfile(): void {
    const dialogConfig = new MatDialogConfig();
    dialogConfig.data = { title: 'Popup Title' };
    const dialogRef = oGbThis.dialog.open(profileComponent, dialogConfig);
    dialogRef.afterClosed().subscribe((result: any) => {
      if (result?.passwordChanged) {
        oGbThis.logout(true);
      }
    });
  }

  // Emit sidebar toggle event
  onToggleSidebar() {
    oGbThis.toggleSidebar.emit();
  }

  navigateTo(route: string): void {
    const rawData = localStorage.getItem('LegacySessionData');
    const sessionData = rawData ? JSON.parse(rawData) : {};
    const sessionId = sessionData?.LegacySessionId ?? 'fursungi';

    oGbThis.oRouter.navigate([route], {
      queryParams: { LegacySessionId: sessionId },
    });
  }

  redirectToLogin(event: MouseEvent): void {
    event.stopPropagation(); // Prevent dropdown toggle
    oGbThis.router.navigate(['/auth/LoginCategory']);
  }

  onLogoClick(): void {
    oGbThis.toggleSidebar.emit();
  }

  onLogoError(): void {
    if (oGbThis.logoPath !== oGbThis.defaultLogoPath) {
      oGbThis.logoPath = oGbThis.defaultLogoPath;
      oGbThis.preloadImage(oGbThis.logoPath);
    }
  }

  private refreshSessionData(): void {
    oGbThis.oLogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
  }

  private preloadImage(src: string): void {
    if (!src) return;
    const image = new Image();
    image.src = src;
  }

  logout(skipConfirm: boolean = false) {
    if (skipConfirm || confirm('Are you sure you want to log out?')) {
      oGbThis.oLocalStorageService.clearData();

      const baseHref =
        document.getElementsByTagName('base')[0]?.getAttribute('href') || '/';

      window.location.href = window.location.origin + baseHref;
    }
  }
}