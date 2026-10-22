import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable, throwError } from 'rxjs';
import { retry, catchError } from 'rxjs/operators';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { SessionManagementService } from 'src/app/framework/core/session-management.service';
import {
  LogisticSessionData,
  CoreSessionData,
  CoreSessionService,
} from 'src/app/framework/core/core-models';

let oGbThis: any = {};

@Injectable({
  providedIn: 'root',
})
export class RestApiService {
  constructor(
    private http: HttpClient,
    private oWaitDialogService: WaitDialogService,
    private oLocalStorageService: LocalStorageService,
    private oSessionManagementService: SessionManagementService,
  ) {}

  ngOnInit(): void {
    oGbThis = this;
  }

  // Http Options
  httpOptions = {
    headers: new HttpHeaders({
      'Content-Type': 'application/json',
    }),
  };

  public getPostApiResponse(
    sComponentId: string,
    sContext: string,
    oDataInPackets: any,
    lShowWaitDlg: boolean,
    oCompleteCallBack: any,
    oOptions?: any,
  ) {
    let oThis: any = this,
      oWaitDlgRef: any = {};

    if (lShowWaitDlg) {
      oWaitDlgRef = oThis.oWaitDialogService.openWaitDialog();
    }
    oThis
      .getPostApiResponse2(sComponentId, sContext, oDataInPackets, oThis)
      .subscribe((oApiResponse: any) => {
        let oNewResponse: any = {};
        if (lShowWaitDlg) {
          oThis.oWaitDialogService.closeModalDialog(oWaitDlgRef);
        }
        oThis.publishSessionChangeAfterSave(sContext, oApiResponse);
        oCompleteCallBack(oApiResponse);
      });
  }

  private publishSessionChangeAfterSave(sContext: string, oApiResponse: any): void {
    if (sContext !== 'SaveLegacySession' || oApiResponse?.Result !== 1) {
      return;
    }

    const sSessionData: string = this.oLocalStorageService.getData('LegacySessionData');
    let sLegacySessionId: string = this.oLocalStorageService.getData('LegacySessionId') || '';

    try {
      sLegacySessionId = JSON.parse(sSessionData)?.LegacySessionId || sLegacySessionId;
    } catch {
      // Keep the stored LegacySessionId fallback.
    }

    this.oLocalStorageService.publishSessionChanged(sLegacySessionId, 'SaveLegacySession');
  }

  getPostApiResponse2(
    sComponent: string,
    sContext: string,
    oDataInPackets: any,
    oCompRef: any,
  ): Observable<any> {
    this.oSessionManagementService.recordApiActivity();

    let sWebStdApiUrl: string = 'api/UiFlowDispatcher/Main',
      sWebApiUrl: string = '';
    let sMergedDotNetCoreVirtualPath: string = '';

    let oSessionData: any = {},
      oCoreSessionData: CoreSessionData = CoreSessionService.getDefaultValue();
    let oLogisticSessionData: any = this.oLocalStorageService.getSessionData();
    oCoreSessionData.LegacySessionId = UtilityService.getLegacySessionIdFromUrl() || (oLogisticSessionData ? oLogisticSessionData.LegacySessionId : '') || '';
    if (oLogisticSessionData) {
      oCoreSessionData.NewSessionId = oLogisticSessionData.NewSessionId || '';
      oCoreSessionData.SecurityToken = oLogisticSessionData.SecurityToken || '';
      oCoreSessionData.UniqueDataSubmitId =
        oLogisticSessionData.UniqueDataSubmitId || '';
    }

    const oApiInputWrap = {
      ComponentId: sComponent,
      FlowContext: sContext,
      DataInPackets: oDataInPackets,
      CoreSessionData: oCoreSessionData,
      LogisticSessionData: oLogisticSessionData ?? {},
    };
    /* Read session legacy id get parameter safe way so error is not thrown */

    try {
      sMergedDotNetCoreVirtualPath = $(
        "meta[property='MergedDotNetCoreVirtualPath']",
      ).attr('content');
      if (sMergedDotNetCoreVirtualPath.length < 1) {
        sWebApiUrl = '/{0}'.replace('{0}', sWebStdApiUrl);
      } else {
        sWebApiUrl = '/{0}/{1}'
          .replace('{0}', sMergedDotNetCoreVirtualPath)
          .replace('{1}', sWebStdApiUrl);
      }

      console.log(
        "Effective Dot.Net core REST API url using property 'MergedDotNetCoreVirtualPath' from index.html '" +
          sWebApiUrl +
          "'",
      );
    } catch (error) {
      console.log(
        'getPostApiResponse2() could not get client side copy of session data ' +
          error.message,
      );
    }

    //console.log ("API URL: ",sWebApiUrl);
    //console.log ("Post body: " + JSON.stringify(oApiInputWrap));
    return this.http
      .post<any>(sWebApiUrl, oApiInputWrap)
      .pipe(retry(1), catchError(this.handleError));
  }

  public getPostApiMediaResponse(
    sApiURL: string,
    sComponentId: string,
    sContext: string,
    oDataInPackets: any,
    lShowWaitDlg: boolean,
    oCompleteCallBack: any,
    oOptions?: any,
  ) {
    let oThis: any = this,
      oWaitDlgRef: any = {};

    if (lShowWaitDlg) {
      oWaitDlgRef = oThis.oWaitDialogService.openWaitDialog();
    }
    oThis
      .getPostApiMediaResponse2(
        sComponentId,
        sContext,
        oDataInPackets,
        oThis,
        sApiURL,
      )
      .subscribe((oApiResponse: any) => {
        let oNewResponse: any = {};
        if (lShowWaitDlg) {
          oThis.oWaitDialogService.closeModalDialog(oWaitDlgRef);
        }
        oCompleteCallBack(oApiResponse);
      });
  }

  // oGbThis.ManageClientData.getGlobalDataValue('LegacySessionData')

  getPostApiMediaResponse2(
    sComponent: string,
    sContext: string,
    oDataInPackets: any,
    oCompRef: any,
    oApiURL: string,
  ): Observable<any> {
    this.oSessionManagementService.recordApiActivity();

    let sWebApiUrl: string = oApiURL.toString() + '/api/UiFlowDispatcher/Main';
    let oSessionData: any = {},
      oCoreSessionData: CoreSessionData = CoreSessionService.getDefaultValue();
    let oApiInputWrap: any = {
      ComponentId: sComponent,
      FlowContext: sContext,
      DataInPackets: oDataInPackets,
      CoreSessionData: {},
    };

    /* Read session data safe way so error is not thrown */
    try {
      let sStrSessionData: string =
        oCompRef.oLocalStorageService.getData('LegacySessionData');
      oSessionData = JSON.parse(sStrSessionData);
      //console.log('Retrieve of session data for restapi ' + sStrSessionData);
      oCoreSessionData.LegacySessionId = oSessionData.LegacySessionId;
      oCoreSessionData.LegacySessionId =
        oCompRef.oLocalStorageService.getData('LegacySessionId');
      oApiInputWrap.CoreSessionData = oCoreSessionData;
    } catch (error) {
      console.log(
        'getPostApiResponse2() could not get client side copy of session data ' +
          error.message,
      );
    }

    return this.http
      .post<any>(sWebApiUrl, oApiInputWrap)
      .pipe(retry(1), catchError(this.handleError));
  }

public getapiurl(): string {
  let sWebStdApiUrl: string = 'api/UiFlowDispatcher/Main',
    sWebApiUrl: string = '';
  let sMergedDotNetCoreVirtualPath: string = '';
  try {
    sMergedDotNetCoreVirtualPath = $(
      "meta[property='MergedDotNetCoreVirtualPath']",
    ).attr('content');
    if (sMergedDotNetCoreVirtualPath.length < 1) {
      sWebApiUrl = '/{0}'.replace('{0}', sWebStdApiUrl);
    } else {
      sWebApiUrl = '/{0}/{1}'
        .replace('{0}', sMergedDotNetCoreVirtualPath)
        .replace('{1}', sWebStdApiUrl);
    }

    console.log(
      "Effective Dot.Net core REST API url using property 'MergedDotNetCoreVirtualPath' from index.html '" +
        sWebApiUrl +
        "'",
    );
  } catch (error) {
    console.log(
      'getPostApiResponse2() could not get client side copy of session data ' +
        error.message,
    );
  }

  return sWebApiUrl; // ← added
}

  handleError(error: any) {
    let errorMessage = '';
    if (error.error instanceof ErrorEvent) {
      errorMessage = error.error.message;
    } else {
      errorMessage = `Error Code: ${error.status}\nMessage: ${error.message}`;
    }
    window.alert(errorMessage);
    return throwError(() => {
      return errorMessage;
    });
  }
}
