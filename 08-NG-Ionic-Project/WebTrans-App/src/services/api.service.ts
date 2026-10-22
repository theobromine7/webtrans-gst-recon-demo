// import { Injectable } from '@angular/core';
// import { HttpClient, HttpHeaders } from '@angular/common/http';
// //import { Http } from '@capacitor-community/http';  // Native Capacitor HTTP
// import { Observable, from, throwError } from 'rxjs';
// import { catchError, retry } from 'rxjs/operators';
// import { environment } from 'src/environments/environment';
// import { Platform } from '@ionic/angular';
// import { LocalStorageService } from '../framework/core/localstorage.service';
// import { WaitDialogService } from 'src/framework/dialogs/wait-dialog.service';

// @Injectable({
//   providedIn: 'root',
  
// })

// export class RestApiService {
//   private apiUrl = environment.apiUrl; // API URL from environment

//   constructor(
//     private platform: Platform,
//     private Http: HttpClient,    
//     private oWaitDialogService:WaitDialogService,
//     private oLocalStorageService: LocalStorageService
//   ) {}

//   // Http Options for web requests
//   httpOptions = {
//     headers: new HttpHeaders({
//       'Content-Type': 'application/json',
//     }),
//   };

//   // Error handling
//   handleError(error: any) {
//     console.error('Error:', error); // Log the complete error for debugging
//     let errorMessage = '';
//     if (error.error instanceof ErrorEvent) {
//       errorMessage = error.error.message;
//     } else {
//       errorMessage = `Error Code: ${error.status}\nMessage: ${error.message}`;
//     }
//     window.alert(errorMessage);
//     return throwError(() => errorMessage);
//   }

 
//   // Method for web API requests using Angular's HttpClient
//   private Post(url: string, data: any): Observable<any> {
//     return this.Http
//       .post<any>(url, data, this.httpOptions)
//       .pipe(retry(1), catchError((err) => this.handleError(err)));
//   }


//   public getPostApiResponse(sComponentId: string, sContext: string, oDataInPackets: any, lShowWaitDlg: boolean, oCompleteCallBack: any, oOptions?: any) {
//     let oThis: any = this, oWaitDlgRef: any = {};

//     if (lShowWaitDlg) { oWaitDlgRef = oThis.oWaitDialogService.openWaitDialog(); }
//     oThis.getPostApiResponse1(sComponentId, sContext, oDataInPackets, oThis).subscribe((oApiResponse: any) => {
//       let oNewResponse: any = {};
//       if (lShowWaitDlg) {
//         oThis.oWaitDialogService.closeModalDialog(oWaitDlgRef);
//       }
//       oCompleteCallBack(oApiResponse);
//     });
//   }

  
//   getPostApiResponse1(sComponent: string, sContext: string, oDataInPackets: any, oCompRef: any): Observable<any> {
//     const sWebApiUrl = `${this.apiUrl}/api/UiFlowDispatcher/Main`;
//     const oApiInputWrap = {
//       ComponentId: sComponent,
//       FlowContext: sContext,
//       DataInPackets: oDataInPackets,
//     };
//     console.log('API URL:', sWebApiUrl);
//     console.log('oApiInputWrap:', oApiInputWrap);
//      return this.Post(sWebApiUrl, oApiInputWrap);
//   }


// }

import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
//import { Http } from '@capacitor-community/http';  // Native Capacitor HTTP
import { Observable, from, throwError } from 'rxjs';
import { catchError, retry } from 'rxjs/operators';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { Platform } from '@ionic/angular';
import { LocalStorageService } from '../framework/core/localstorage.service';
import { WaitDialogService } from 'src/framework/dialogs/wait-dialog.service';
import { featuresService } from 'src/framework/core/features.service';
import { CoreSessionData, CoreSessionService, LogisticSessionData } from 'src/framework/core/core-models';

@Injectable({
  providedIn: 'root',
  
})

export class RestApiService {
  constructor(
    private oClientConfig: ClientConfigService,
    private platform: Platform,
    private Http: HttpClient,    
    private oWaitDialogService:WaitDialogService,
    private oFeaturesService: featuresService,
    private oLocalStorageService: LocalStorageService
  ) {}

  // Http Options for web requests
  httpOptions = {
    headers: new HttpHeaders({
      'Content-Type': 'application/json',
    }),
  };

  // Error handling
  handleError(error: any) {
    console.error('Error:', error); // Log the complete error for debugging
    let errorMessage = '';
    if (error.error instanceof ErrorEvent) {
      errorMessage = error.error.message;
    } else {
      errorMessage = `Error Code: ${error.status}\nMessage: ${error.message}`;
    }
    /* Was window.alert(): a blocking dialog on every failed request, fired
       from an unbound callback so `this` was undefined in here. A toast says
       the same thing without freezing the app. */
    void this.oFeaturesService.presentErrorToast(errorMessage);
    return throwError(() => errorMessage);
  }

 
  // Method for web API requests using Angular's HttpClient
  private Post(url: string, data: any, retryCount = 1): Observable<any> {
    return this.Http
      .post<any>(url, data, this.httpOptions)
      .pipe(retry(retryCount), catchError((err) => this.handleError(err)));
  }


  public getPostApiResponse(sComponentId: string, sContext: string, oDataInPackets: any, lShowWaitDlg: boolean, oCompleteCallBack: any, oOptions?: any) {
    let oThis: any = this, oWaitDlgRef: any = {};

    if (lShowWaitDlg) { oWaitDlgRef = oThis.oWaitDialogService.openWaitDialog(); }

    /* The wait overlay must be released on the error path too. It used to be
       closed only inside the success handler, so any failed request left it on
       screen for good and the app looked frozen. */
    const releaseWait = () => {
      if (lShowWaitDlg) { oThis.oWaitDialogService.closeModalDialog(oWaitDlgRef); }
    };

    oThis.getPostApiResponse1(sComponentId, sContext, oDataInPackets, oThis, oOptions).subscribe({
      next: (oApiResponse: any) => {
        releaseWait();
        oCompleteCallBack(oApiResponse);
      },
      error: (oError: any) => {
        releaseWait();
        /* Deliberately not invoking oCompleteCallBack here: most callbacks go
           straight to JSON.parse(DataOutPackets[...]) without checking Result,
           so handing them an error object would turn a failed request into a
           thrown exception. Callers keep today's behaviour (no callback). */
        console.error(`API ${sComponentId}/${sContext} failed:`, oError);
        oOptions?.onError?.(oError);
      },
    });
  }

  
  getPostApiResponse1(sComponent: string, sContext: string, oDataInPackets: any, oCompRef: any, oOptions?: any): Observable<any> {
    // Stored service URL ends with exactly one "/", so this equals the old `${apiUrl}/api/...`.
    const sServiceUrl = this.oClientConfig.apiUrl;
    if (!sServiceUrl) { return throwError(() => "This device is not registered to a client."); }
    const sWebApiUrl = `${sServiceUrl}api/UiFlowDispatcher/Main`;
    
    // Get the session data from local storage
    let oLogisticSessionData: any = this.oLocalStorageService.getSessionData();
    
    // Initialize CoreSessionData with default values
    let oCoreSessionData: CoreSessionData = CoreSessionService.getDefaultValue();
    
    // Populate CoreSessionData from LogisticSessionData
    if (oLogisticSessionData) {
      oCoreSessionData.LegacySessionId = oLogisticSessionData.LegacySessionId || '';
      oCoreSessionData.NewSessionId = oLogisticSessionData.NewSessionId || '';
      oCoreSessionData.SecurityToken = oLogisticSessionData.SecurityToken || '';
      oCoreSessionData.UniqueDataSubmitId = oLogisticSessionData.UniqueDataSubmitId || '';
    }
    
    const oApiInputWrap = {
      ComponentId: sComponent,
      FlowContext: sContext,
      DataInPackets: oDataInPackets,
      CoreSessionData: oCoreSessionData,
      LogisticSessionData: oLogisticSessionData ?? {}
    };
     
    console.log('API URL:', sWebApiUrl);
    console.log('oApiInputWrap:', oApiInputWrap);
    return this.Post(sWebApiUrl, oApiInputWrap, oOptions?.retryCount ?? 1);
  }


}

