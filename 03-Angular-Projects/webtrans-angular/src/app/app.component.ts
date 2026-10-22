import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, NavigationStart, ParamMap, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { AppUpdateService } from 'src/app/framework/core/app-update.service';
import { timeout } from 'rxjs/operators';

let sGbComponentId = 'APP_SERVICES';   
let oGlobalData: any = {};
let oThis: any = {}
let sLegacySessionId: string = '';   
let lGotWebtransParms: boolean = false;

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css']
})

export class AppComponent implements OnInit {

  isSessionLoaded: boolean = false;

  oWebtransUrlParams: any = {};
  lSessionDataLoaded: Promise<boolean>;

  constructor(
    private oRestApiService: RestApiService,
    private oRoute: ActivatedRoute,
    private oLocalStorageService: LocalStorageService,
    private router: Router,
    private oAppUpdateService: AppUpdateService
  ) {
    this.router.events.subscribe(ev => {
      if (ev instanceof NavigationStart) {
  
        const url = ev.url;
  
        // IF route starts with /App → OK
        if (url.startsWith('/App')) return;
  
        // IF route starts with /auth → OK
        if (url.startsWith('/auth')) return;
  
        // IF root '/' → OK (because you redirect to auth/login)
        if (url === '/') return;
  
        // OTHERWISE => User tried /dashboard, /home, etc
        // Convert → /App/<original>
        const clean = url.startsWith('/') ? url.substring(1) : url;
        this.router.navigateByUrl('/App/' + clean, { replaceUrl: true });
  
      }
    });
  }
 
  //title = 'webtrans-angular' + (new Date()).toISOString();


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
  
  // ngOnInit(): void {
  //   let oThis: any = this;

  //   console.log("App Component ngOnInit() 01 " + new Date() + "," + lGotWebtransParms);
  //   oThis.oAppUpdateService.startChecking();
  //   oThis.oRoute.queryParams.subscribe(oGetParams => {
  //     const sUrlLegacySessionId: string = (oGetParams['LegacySessionId'] || '').trim();

  //     if (sUrlLegacySessionId && (!lGotWebtransParms)) {
  //       sLegacySessionId = sUrlLegacySessionId; 
  //       lGotWebtransParms = true;
  //       console.log("App Component ngOnInit() 02 " + new Date() + "," + lGotWebtransParms + ", '" + sLegacySessionId + "'");
  //       oThis.oLocalStorageService.saveData("LegacySessionId",sLegacySessionId);
       
  //       AppComponent.getWebtransSessionData(oGetParams, oThis, sLegacySessionId);
  //     }
	// 	});

    

	// }
  
  ngOnInit(): void {
    let oThis: any = this;

    console.log("App Component ngOnInit() 01 " + new Date() + "," + lGotWebtransParms);

    this.oAppUpdateService.startChecking();
    // The LegacySessionId passed in the url is loaded by loadWebtransSessionFromUrl()
    // in APP_INITIALIZER, before the first component reads the session.
	}

  /**
   * Called from APP_INITIALIZER, before routing starts. When the page is opened with
   * ?LegacySessionId=... (e.g. from the legacy app) the session is fetched and stored
   * first, so every component already finds it in its ngOnInit. This is required with
   * sessionStorage, because a newly opened tab/window starts with an empty storage.
   */
  public static loadWebtransSessionFromUrl(oRestApiService: RestApiService, oLocalStorageService: LocalStorageService): Promise<void> {
    const oWebtransUrlParams: any = {};
    new URLSearchParams(window.location.search).forEach((sValue: string, sKey: string) => {
      oWebtransUrlParams[sKey] = sValue;
    });

    const sUrlLegacySessionId: string = (oWebtransUrlParams['LegacySessionId'] || '').trim();
    if (!sUrlLegacySessionId) {
      return Promise.resolve();
    }

    sLegacySessionId = sUrlLegacySessionId;
    lGotWebtransParms = true;
    oLocalStorageService.saveData("LegacySessionId", sLegacySessionId);
    console.log("App Component loadWebtransSessionFromUrl() 01 " + new Date() + ", '" + sLegacySessionId + "'");

    return new Promise<void>((resolve) => {
      oRestApiService.getPostApiResponse2(sGbComponentId, 'getLegacyLoginSessionData', oWebtransUrlParams, null)
        .pipe(timeout(15000))
        .subscribe({
          next: (oApiResponse: any) => {
            const sSessionData: string = oApiResponse?.DataOutPackets?.['LegacySessionData'];
            if (sSessionData) {
              oLocalStorageService.saveData("LegacySessionData", sSessionData);
              oLocalStorageService.saveData(sLegacySessionId, sSessionData);
            }
            resolve();
          },
          error: (oError: any) => {
            // Never block the app from starting; components still get the id from the url.
            console.error("App Component loadWebtransSessionFromUrl() failed", oError);
            resolve();
          }
        });
    });
  }


  public static getWebtransSessionData(oWebtransUrlParams: any, oComponentRef: any, sLegacySessionId: string): void {
    let sOldData: string = oComponentRef.oLocalStorageService.getData("LegacySessionData");
    
    console.log("App Component getWebtransSessionData() 01 " + new Date() + "," + lGotWebtransParms + ", '" + sLegacySessionId + "'" + ' , ' +  sOldData);

    oComponentRef.oRestApiService.getPostApiResponse(sGbComponentId,'getLegacyLoginSessionData', oWebtransUrlParams, false, function(oApiResponse: any) {

      oComponentRef.oLocalStorageService.saveData("LegacySessionData",oApiResponse.DataOutPackets['LegacySessionData']);
      oComponentRef.oLocalStorageService.saveData(oWebtransUrlParams['LegacySessionId'],oApiResponse.DataOutPackets['LegacySessionData']);
      oComponentRef.lSessionDataLoaded = Promise.resolve(true);
    });
  }

  // ngOnInit(): void {
  //   let oThis = this;
  
  //   oThis.oRoute.queryParams.subscribe(oGetParams => {
  
  //     if (Object.keys(oGetParams).length === 0 || !oGetParams['LegacySessionId']) {
  //       // No session parameter → user is accessing /auth/login or normal routes
  //       this.isSessionLoaded = true;
  //       return;
  //     }
  
  //     // Session parameter exists → block routing until API completes
  //     this.isSessionLoaded = false;
  
  //     sLegacySessionId = oGetParams['LegacySessionId'];
  //     lGotWebtransParms = true;
  
  //     oThis.oLocalStorageService.saveData("LegacySessionId", sLegacySessionId);
  
  //     AppComponent.getWebtransSessionData(oGetParams, oThis, sLegacySessionId)
  //       .then(() => {
  //         this.isSessionLoaded = true;
  //       });
  //   });
  // }
  
  // public static getWebtransSessionData(oWebtransUrlParams: any, oComponentRef: any, sLegacySessionId: string): Promise<void> {

  //   return new Promise(resolve => {
  
  //     oComponentRef.oRestApiService.getPostApiResponse(
  //       sGbComponentId,
  //       'getLegacyLoginSessionData',
  //       oWebtransUrlParams,
  //       false,
  //       function (oApiResponse: any) {
  
  //         oComponentRef.oLocalStorageService.saveData(
  //           "LegacySessionData",
  //           oApiResponse.DataOutPackets['LegacySessionData']
  //         );
  
  //         oComponentRef.oLocalStorageService.saveData(
  //           oWebtransUrlParams['LegacySessionId'],
  //           oApiResponse.DataOutPackets['LegacySessionData']
  //         );
  
  //         resolve();
  //       }
  //     );
  //   });
  // }
    
}
