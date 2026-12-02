// import { Component } from '@angular/core';
// import { Preferences } from '@capacitor/preferences';
// import { IonApp, IonRouterOutlet } from '@ionic/angular';
// import { LocalStorageService } from 'src/framework/core/localstorage.service';


// let sGbComponentId = 'APP_SERVICES';   
// let oGlobalData: any = {};
// let oThis: any = {}
// let sLegacySessionId: string = '';   
// let lGotWebtransParms: boolean = false;

// @Component({
//   selector: 'app-root',
//   templateUrl: 'app.component.html',
//   standalone: true,
//   imports: [IonApp, IonRouterOutlet],
 
// })
// export class AppComponent {


  
//   public static isGlobalDataValueSet(sGlobalMainKey: string, sGlobalSubKey?: string): any {
//     let lRetValue: boolean = false;

//     lRetValue = (Object.keys(oGlobalData).indexOf(sGlobalMainKey) > -1) ? true : false;
//     return  lRetValue;
//   }

//   public static getGlobalDataValue(sGlobalMainKey: string, sGlobalSubKey?: string): any {
//     let oRetValue: any = {};
//     if (sGlobalSubKey) {
//       oRetValue = oGlobalData[sGlobalMainKey][sGlobalSubKey];
//       delete oGlobalData[sGlobalMainKey][sGlobalSubKey];
//     } else {
//       oRetValue = oGlobalData[sGlobalMainKey];
//       delete oGlobalData[sGlobalMainKey]
//     }
//     return oRetValue;
//   }

//   public static setGlobalDataValue(sGlobalMainKey: string, oDataValue: any): void {
//     oGlobalData[sGlobalMainKey] = oDataValue;
//   }


//   constructor(private oLocalStorageService: LocalStorageService) 
//   { this.initializeApp();
//   }
//   async initializeApp() {
//     //await this.oLocalStorageService.clearOldCacheIfVersionChanged();
//   }
// }
import { Component } from '@angular/core';
import { Router } from '@angular/router';
import { Preferences } from '@capacitor/preferences';
import { IonApp, IonRouterOutlet } from '@ionic/angular';
import { Platform } from '@ionic/angular';
import { App } from '@capacitor/app';
import { Capacitor } from '@capacitor/core';
import { Toast } from '@capacitor/toast';
import { environment } from 'src/environments/environment';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { BranchSwitcherComponent } from './components/branch-switcher/branch-switcher.component';
import { SidebarComponent } from './sidebar/sidebar.component';
import { ThemeService } from 'src/framework/core/theme.service';
import { AppDatePickerService } from './shared/app-date-picker.service';
import { BrandSplashComponent } from './shared/brand-splash.component';
import { UpdateRequiredComponent } from './shared/update-required.component';
import { AppUpdateService } from 'src/framework/core/app-update.service';
import { CnScanProcessingComponent } from './domain/operations/CN/cn-scan/cn-scan-processing.component';
import { AiLauncherComponent } from './shared/ai/ai-launcher.component';
import { AiShellService } from 'src/framework/ai/ai-shell.service';


let sGbComponentId = 'APP_SERVICES';
let oGlobalData: any = {};
let oThis: any = {}
let sLegacySessionId: string = '';   
let lGotWebtransParms: boolean = false;

@Component({
  selector: 'app-root',
  templateUrl: 'app.component.html',
  standalone: true,
  imports: [IonApp, IonRouterOutlet, BranchSwitcherComponent, SidebarComponent, BrandSplashComponent, UpdateRequiredComponent, CnScanProcessingComponent, AiLauncherComponent],
 
})
export class AppComponent {


  
  public static isGlobalDataValueSet(sGlobalMainKey: string, sGlobalSubKey?: string): any {
    let lRetValue: boolean = false;

    lRetValue = (Object.keys(oGlobalData).indexOf(sGlobalMainKey) > -1) ? true : false;
    return  lRetValue;
  }

  public static getGlobalDataValue(sGlobalMainKey: string, sGlobalSubKey?: string): any {
    let oRetValue: any = {};
    if (sGlobalSubKey) {
      oRetValue = oGlobalData[sGlobalMainKey][sGlobalSubKey];
      delete oGlobalData[sGlobalMainKey][sGlobalSubKey];
    } else {
      oRetValue = oGlobalData[sGlobalMainKey];
      delete oGlobalData[sGlobalMainKey]
    }
    return oRetValue;
  }

  public static setGlobalDataValue(sGlobalMainKey: string, oDataValue: any): void {
    oGlobalData[sGlobalMainKey] = oDataValue;
  }


  constructor(
    private oLocalStorageService: LocalStorageService,
    private oThemeService: ThemeService,
    private appDatePicker: AppDatePickerService,
    private platform: Platform,
    private router: Router,
    private appUpdate: AppUpdateService,
    private aiShell: AiShellService,
  ) {
    this.initializeApp();
  }

  /** Timestamp of the last "root" Back press, for the press-Back-again-to-exit guard. */
  private lastBackPressAt = 0;

  async initializeApp() {
    // Palette first, so no screen paints in the wrong theme.
    this.oThemeService.init();
    this.appDatePicker.start();

    await this.platform.ready();

    // One-line record of exactly which bundle is running. If the web id here is not the one you
    // just built, WKWebView is running a stale www (usually: `cap sync`/`cap copy` was not run
    // before the native build), not the latest code.
    void this.logBuildInfo();

    // Single Capacitor native listener — handles Android hardware/swipe back.
    // Using window.history.back() keeps Angular Router in sync with the browser
    // history stack. Two listeners (Platform + Capacitor) caused double-navigation
    // which corrupted the history so repeated back presses stopped working.
    App.addListener('backButton', ({ canGoBack }) => {
      // A mandatory update covers the app: back only leaves it.
      if (this.appUpdate.required()) {
        App.exitApp();
        return;
      }
      // The AI chat is a full-screen overlay (not a route): Back must close IT first, not navigate
      // the page behind it or exit the app.
      if (this.aiShell.open()) {
        this.aiShell.close();
        return;
      }
      if (canGoBack) {
        window.history.back();
        return;
      }
      // At the app root: require a second Back within 2s to exit (standard Android behaviour).
      const now = Date.now();
      if (now - this.lastBackPressAt < 2000) {
        App.exitApp();
      } else {
        this.lastBackPressAt = now;
        void Toast.show({ text: 'Press back again to exit', duration: 'short', position: 'bottom' }).catch(() => undefined);
      }
    });

    const restoreAuthenticatedRoute = () => {
      const session = this.oLocalStorageService.getSessionData();
      const isOnLogin = this.router.url === '/' || this.router.url.startsWith('/auth');
      const requestedPath = window.location.pathname.toLowerCase();
      const hasExplicitDomainRoute = requestedPath.includes('/domain/');
      // "Switch branch" sends a signed-in user to /auth/login?step=workspace on
      // purpose; bouncing them to home would make the menu item do nothing.
      const isWorkspaceStep = this.router.url.includes('step=workspace');
      if (session && isOnLogin && !hasExplicitDomainRoute && !isWorkspaceStep) {
        void this.router.navigate(['/domain/home'], { replaceUrl: true });
      }
    };

    // MAJOR (mandatory) / MINOR (optional) update check; never blocks start-up on the network.
    void this.appUpdate.start();

    restoreAuthenticatedRoute();
    App.addListener('appStateChange', ({ isActive }) => {
      if (isActive) {
        restoreAuthenticatedRoute();
      }
    });
  }

  /** Logs the web bundle id (environment.version) and, on a device, the native app version/build. */
  private async logBuildInfo(): Promise<void> {
    const web = environment.version;
    if (Capacitor.isNativePlatform()) {
      try {
        const info = await App.getInfo();
        console.info(`[build] web ${web} · native ${info.version} (${info.build}) · ${Capacitor.getPlatform()}`);
        return;
      } catch { /* App.getInfo unavailable: fall through to the web-only line */ }
    }
    console.info(`[build] web ${web} · ${Capacitor.getPlatform()}`);
  }
}
