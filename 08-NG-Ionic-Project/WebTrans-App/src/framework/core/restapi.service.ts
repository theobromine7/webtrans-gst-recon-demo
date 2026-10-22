// import { Injectable } from '@angular/core';
// import { HttpClient, HttpHeaders } from '@angular/common/http';
// import { Observable, throwError } from 'rxjs';
// import { retry, catchError } from 'rxjs/operators';
// import { WaitDialogService } from '../dialogs/wait-dialog.service';
// import { UtilityService } from '../core/utility.service';
// import { LocalStorageService } from '../core/localstorage.service';
// import { LogisticSessionData, CoreSessionData, CoreSessionService } from '../core/core-models';

// let oGbThis: any = {};

// @Injectable({
//   providedIn: 'root'
// })

// export class RestApiService {
//   constructor(
//     private http: HttpClient,
//     private oWaitDialogService: WaitDialogService,
//     private oLocalStorageService: LocalStorageService
//   ) { }

//   ngOnInit(): void {
//     oGbThis = this;

//   }

//   // Http Options
//   httpOptions = {
//     headers: new HttpHeaders({
//       'Content-Type': 'application/json',
//     }),
//   };

//   public getPostApiResponse(sComponentId: string, sContext: string, oDataInPackets: any,
//     lShowWaitDlg: boolean, oCompleteCallBack: any, oOptions?: any) {
//     let oThis: any = this, oWaitDlgRef: any = {};

//     if (lShowWaitDlg) { oWaitDlgRef = oThis.oWaitDialogService.openWaitDialog(); }
//     oThis.getPostApiResponse2(sComponentId, sContext, oDataInPackets, oThis).subscribe((oApiResponse: any) => {
//       let oNewResponse: any = {};
//       if (lShowWaitDlg) {
//         oThis.oWaitDialogService.closeModalDialog(oWaitDlgRef);
//       }
//       oCompleteCallBack(oApiResponse);
//     });
//   }

//   getPostApiResponse2(sComponent: string, sContext: string, oDataInPackets: any, oCompRef: any): Observable<any> {
//     let sWebApiUrl: string = "/api/UiFlowDispatcher/Main";
//     let oSessionData: any = {}, oCoreSessionData: CoreSessionData = CoreSessionService.getDefaultValue();
//     let oApiInputWrap: any = {
//       "ComponentId": sComponent,
//       "FlowContext": sContext,
//       "DataInPackets": oDataInPackets,
//       "CoreSessionData": {},
//       "LogisticSessionData": {}
//     };

//     /* Read session legacy id get parameter safe way so error is not thrown  */

//     try {
//       let oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

//       //oCoreSessionData.LegacySessionId = UtilityService.getLegacySessionIdFromUrl();

//       oApiInputWrap.CoreSessionData = oCoreSessionData;
//       oApiInputWrap.LogisticSessionData = oLogisticSessionData;
//       console.log('oApiInputWrap', oApiInputWrap);
//     } catch (error) {
//       //console.log("getPostApiResponse2() could not get client side copy of session data " + error.message);
//     }
//     console.log("API URL: ", sWebApiUrl);
//     console.log("CoreSessionData: ", oApiInputWrap.CoreSessionData);
//     //sWebApiUrl='http://localhost:5271'+sWebApiUrl;
//     return this.http
//       .post<any>(sWebApiUrl, oApiInputWrap)
//       .pipe(retry(1), catchError(this.handleError));
//   }

//   handleError(error: any) {
//     let errorMessage = '';
//     if (error.error instanceof ErrorEvent) {
//       errorMessage = error.error.message;
//     } else {
//       errorMessage = `Error Code: ${error.status}\nMessage: ${error.message}`;
//     }
//     window.alert(errorMessage);
//     return throwError(() => {
//       return errorMessage;
//     });
//   }
// }