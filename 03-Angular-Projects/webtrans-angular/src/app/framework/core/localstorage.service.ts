import { Injectable, NgZone } from '@angular/core';
import {
  LogisticSessionData,
  ObjectReference,
  CoreSessionData,
  CoreSessionService,
} from 'src/app/framework/core/core-models';

/**
 * Keys that belong to the logged in session. Pages that still call
 * localStorage.getItem/setItem/removeItem directly with these keys (sidebar, topbar,
 * menu-model, legacy-navigation utils, dashboards, integrated nav ...) are
 * transparently redirected to sessionStorage, so they read the same session as
 * this service without any change in those files.
 */
const aSessionStorageKeys: string[] = [
  'LegacySessionData',
  'LegacySessionId',
  'LegacySessionLastActivityAt',
  'LegacySessionExpired',
  'LegacySessionChanged',
  'WebtransActiveSidebarMenuId',
  'integratedSrc',
  'integratedSessionId',
];

const oNativeStorage = {
  getItem: Storage.prototype.getItem,
  setItem: Storage.prototype.setItem,
  removeItem: Storage.prototype.removeItem,
};

(function redirectSessionKeysToSessionStorage(): void {
  const oProto: any = Storage.prototype;
  if (oProto.lWebtransSessionRedirect) {
    return;
  }
  oProto.lWebtransSessionRedirect = true;

  const getTarget = (oStorage: Storage, sKey: string): Storage => {
    try {
      if (
        oStorage === window.localStorage &&
        aSessionStorageKeys.indexOf(String(sKey)) > -1
      ) {
        return window.sessionStorage;
      }
    } catch {
      // Storage access blocked: fall through to the storage that was called.
    }
    return oStorage;
  };

  oProto.getItem = function (sKey: string): string | null {
    return oNativeStorage.getItem.call(getTarget(this, sKey), sKey);
  };
  oProto.setItem = function (sKey: string, sValue: string): void {
    oNativeStorage.setItem.call(getTarget(this, sKey), sKey, sValue);
  };
  oProto.removeItem = function (sKey: string): void {
    oNativeStorage.removeItem.call(getTarget(this, sKey), sKey);
  };
})();

/**
 * Session storage for the logged in user.
 *
 * Data is kept in sessionStorage (not localStorage) so that clients hosted on the
 * same domain (e.g. /NIRMAL/NG and /SHREE/NG) never read each other's session.
 * Tabs of the SAME client are kept in sync through a BroadcastChannel whose name
 * is scoped to the client's base href, so multi-tab login, logout, session updates
 * and the idle timeout keep working exactly as they did with localStorage.
 */
@Injectable({
  providedIn: 'root',
})
export class LocalStorageService {
  private readonly sSessionChangedKey: string = 'LegacySessionChanged';
  private readonly sClientScopeKey: string = 'WebtransClientScope';
  private readonly sTabStatePrefix: string = 'APP_STATE_';
  private readonly sTabId: string = `${new Date().getTime()}_${Math.random().toString(36).substring(2)}`;
  private readonly oStorage: Storage = sessionStorage;
  private readonly sClientScope: string = this.resolveClientScope();
  private readonly oChannel: BroadcastChannel | null = this.createChannel();
  private readonly aChannelHandlers: Array<(oMessage: any) => void> = [];

  constructor(private ngZone: NgZone) {
    this.removeOldLocalStorageSession();
    this.resetStorageIfClientChanged();

    if (this.oChannel) {
      this.oChannel.onmessage = (oEvent: MessageEvent) => {
        this.ngZone.run(() => this.handleChannelMessage(oEvent.data));
      };
    }
  }

  public getSessionData(): LogisticSessionData {
    const sSessionData: string = this.getData('LegacySessionData');

    if (
      !sSessionData ||
      !sSessionData.trim() ||
      sSessionData === 'null' ||
      sSessionData === 'undefined'
    ) {
      return null;
    }

    try {
      return JSON.parse(sSessionData);
    } catch {
      return null;
    }
  }

  public isLoginGodownEnabled(oSessionData: any): boolean {
    const customData = oSessionData?.CustomData ?? {};
    // Older sessions have no explicit switch: presence of the SP list enables it.
    const flag = customData.LoginGodownEnabled;
    return flag === undefined
      ? customData.Godowns !== undefined
      : flag === true || flag === 1 || flag === '1' || flag === 'true';
  }

  public isSessionSelectionComplete(
    oSessionData: any = this.getSessionData(),
  ): boolean {
    if (!oSessionData) {
      return false;
    }

    if (
      oSessionData.IsSessionSelectionComplete === false ||
      oSessionData.IsSessionSelectionComplete === 'false'
    ) {
      return false;
    }

    const hasValidCode = (oValue: any): boolean => {
      const sCode = String(oValue?.Code ?? '').trim();
      return (
        !!sCode &&
        sCode !== '-1' &&
        sCode !== '0' &&
        sCode.toLowerCase() !== 'null' &&
        sCode.toLowerCase() !== 'undefined'
      );
    };

    return (
      hasValidCode(oSessionData.LoginAccount) &&
      hasValidCode(oSessionData.LoginDept) &&
      hasValidCode(oSessionData.LoginBranch) &&
      hasValidCode(oSessionData.FinancialYearObj) &&
      (!this.isLoginGodownEnabled(oSessionData) ||
        hasValidCode(oSessionData.LoginGodown))
    );
  }

  public getSessionData1(): LogisticSessionData {
    let oEmptyObjectReference: ObjectReference = { Code: '-1', Text: '' },
      sAngularFrameUrl: string = window.location.href,
      sLegacySessionId: string = '',
      oLocalSessionData: any = {};

    let oRetValue: LogisticSessionData = {
      CoreSessionData: CoreSessionService.getDefaultValue(),
      LoginBranch: oLocalSessionData.LoginBranch,
      LoginAccount: oEmptyObjectReference,
      LoginDept: oEmptyObjectReference,
      LoginUser: oEmptyObjectReference,
      LoginUserAccessClass: oEmptyObjectReference,
      LoginGodown: oEmptyObjectReference,
      FinancialYear: '',
      CustomData: {},
    };

    try {
      sLegacySessionId = sAngularFrameUrl
        .split('?')[1]
        .split('&')[0]
        .split('=')[1];
      oLocalSessionData = JSON.parse(this.getData(sLegacySessionId));
    } catch {
      console.log('getSessionData() Error in parse of legacy session id');
    }

    oRetValue.CoreSessionData.LegacySessionId =
      oLocalSessionData.LegacySessionId;
    oRetValue.LoginBranch = oLocalSessionData.LoginBranch;
    oRetValue.LoginAccount = oLocalSessionData.LoginAccount;
    oRetValue.LoginDept = oLocalSessionData.LoginDept;
    oRetValue.LoginUser = oLocalSessionData.LoginUser;
    oRetValue.LoginUserAccessClass = oLocalSessionData.LoginUserAccessClass;
    oRetValue.LoginGodown = oLocalSessionData.LoginGodown;
    oRetValue.FinancialYear = oLocalSessionData.LoginGodown;
    oRetValue.CustomData = oLocalSessionData.CustomData;

    //console.log("\n from LocalStorageService service " + JSON.stringify(oRetValue) + "\n");
    return oRetValue;
  }

  public saveData(sKey: string, sValue: string) {
    this.oStorage.setItem(sKey, sValue);
    this.postChannelMessage({ Type: 'Save', Key: sKey, Value: sValue });
    this.dispatchLocalChange(sKey);
  }

  public publishSessionChanged(
    sLegacySessionId: string,
    sReason: string = 'SessionUpdated',
  ) {
    const oChangeInfo: any = {
      LegacySessionId: sLegacySessionId,
      Reason: sReason,
      SourceTabId: this.getTabId(),
      ChangedAt: new Date().toISOString(),
    };
    const sChangeInfo: string = JSON.stringify(oChangeInfo);

    this.oStorage.setItem(this.sSessionChangedKey, sChangeInfo);
    this.postChannelMessage({
      Type: 'SessionChanged',
      Key: this.sSessionChangedKey,
      Value: sChangeInfo,
    });
  }

  public getSessionChangedKey(): string {
    return this.sSessionChangedKey;
  }

  public isCurrentTabSessionChange(sChangeData: string | null): boolean {
    if (!sChangeData) {
      return false;
    }

    try {
      const oChangeInfo: any = JSON.parse(sChangeData);
      return oChangeInfo?.SourceTabId === this.getTabId();
    } catch {
      return false;
    }
  }

  private getTabId(): string {
    return this.sTabId;
  }

  public getData(sKey: string) {
    return this.oStorage.getItem(sKey);
  }
  public setData(sKey: string, sValue: string): void {
    this.oStorage.setItem(sKey, sValue);
    this.postChannelMessage({ Type: 'Set', Key: sKey });
    this.dispatchLocalChange(sKey);
  }
  public removeData(sKey: string) {
    this.oStorage.removeItem(sKey);
    this.postChannelMessage({ Type: 'Remove', Key: sKey });
    this.dispatchLocalChange(sKey);
  }

  /**
   * Clears this client's session. By default the other open tabs of the same
   * client are told to clear too (logout everywhere, like localStorage.clear()
   * used to do). Pass false when reacting to a clear received from another tab.
   */
  public clearData(lNotifyOtherTabs: boolean = true) {
    this.oStorage.clear();
    this.oStorage.setItem(this.sClientScopeKey, this.sClientScope);

    if (lNotifyOtherTabs) {
      this.postChannelMessage({ Type: 'Clear' });
    }
    this.dispatchLocalChange(null);
  }

  /**
   * Subscribes to session sync messages coming from the other tabs of this client.
   * Messages: { Type: 'Save' | 'Remove' | 'Clear' | 'SessionChanged', Key?, Value? }.
   * Save/Remove/Clear are already applied to this tab's storage before handlers run.
   */
  public onOtherTabMessage(oHandler: (oMessage: any) => void): void {
    this.aChannelHandlers.push(oHandler);
  }

  /**
   * A new tab starts with an empty sessionStorage. If another tab of the same
   * client is already logged in, copy its session into this tab so the user
   * stays logged in (same behaviour as the old shared localStorage).
   */
  public restoreSessionFromOtherTabs(nTimeoutMs: number = 500): Promise<void> {
    if (!this.oChannel || this.getData('LegacySessionData')) {
      return Promise.resolve();
    }

    return new Promise<void>((resolve) => {
      let lDone: boolean = false;
      const finish = () => {
        if (lDone) {
          return;
        }
        lDone = true;
        this.aChannelHandlers.splice(
          this.aChannelHandlers.indexOf(onSnapshot),
          1,
        );
        window.clearTimeout(nTimeoutHandle);
        resolve();
      };

      const onSnapshot = (oMessage: any) => {
        if (
          oMessage?.Type !== 'SessionSnapshot' ||
          oMessage.TargetTabId !== this.getTabId()
        ) {
          return;
        }

        if (!this.getData('LegacySessionData')) {
          Object.keys(oMessage.Data || {}).forEach((sKey: string) => {
            this.oStorage.setItem(sKey, oMessage.Data[sKey]);
          });
          this.dispatchLocalChange(null);
        }
        finish();
      };

      const nTimeoutHandle: number = window.setTimeout(finish, nTimeoutMs);
      this.aChannelHandlers.push(onSnapshot);
      this.postChannelMessage({ Type: 'SessionRequest' });
    });
  }

  private handleChannelMessage(oMessage: any): void {
    if (!oMessage || oMessage.SourceTabId === this.getTabId()) {
      return;
    }

    switch (oMessage.Type) {
      case 'Save':
        this.oStorage.setItem(oMessage.Key, oMessage.Value);
        this.dispatchLocalChange(oMessage.Key);
        break;
      case 'Remove':
        this.oStorage.removeItem(oMessage.Key);
        this.dispatchLocalChange(oMessage.Key);
        break;
      case 'Clear':
        this.clearData(false);
        break;
      case 'SessionChanged':
        this.oStorage.setItem(oMessage.Key, oMessage.Value);
        break;
      case 'SessionRequest':
        if (this.getData('LegacySessionData')) {
          this.postChannelMessage({
            Type: 'SessionSnapshot',
            TargetTabId: oMessage.SourceTabId,
            Data: this.getSharedSnapshot(),
          });
        }
        return;
    }

    this.aChannelHandlers.slice().forEach((oHandler) => oHandler(oMessage));
  }

  private getSharedSnapshot(): any {
    const oSnapshot: any = {};

    for (let i = 0; i < this.oStorage.length; i++) {
      const sKey: string = this.oStorage.key(i);
      // Page-to-page state of GeneralStateService stays per tab.
      if (sKey && !sKey.startsWith(this.sTabStatePrefix)) {
        oSnapshot[sKey] = this.oStorage.getItem(sKey);
      }
    }

    return oSnapshot;
  }

  private postChannelMessage(oMessage: any): void {
    if (!this.oChannel) {
      return;
    }

    try {
      this.oChannel.postMessage({ ...oMessage, SourceTabId: this.getTabId() });
    } catch (oError) {
      console.error(
        'LocalStorageService: unable to sync session with other tabs.',
        oError,
      );
    }
  }

  private dispatchLocalChange(sKey: string | null): void {
    window.dispatchEvent(
      new CustomEvent('WebtransLocalStorageChanged', {
        detail: { key: sKey },
      }),
    );
  }

  /**
   * Client identity = the app's base href path (e.g. "/nirmal/ng/"), which is
   * different for every client hosted on the domain.
   */
  private resolveClientScope(): string {
    const sBaseHref: string =
      document.getElementsByTagName('base')[0]?.getAttribute('href') || '/';

    try {
      return new URL(sBaseHref, window.location.origin).pathname.toLowerCase();
    } catch {
      return sBaseHref.toLowerCase();
    }
  }

  private createChannel(): BroadcastChannel | null {
    if (typeof BroadcastChannel === 'undefined') {
      return null;
    }

    return new BroadcastChannel('WebtransSession:' + this.sClientScope);
  }

  /**
   * sessionStorage is shared by every page of the origin opened in the same tab,
   * so if this tab was previously used for another client, drop that client's data.
   */
  private resetStorageIfClientChanged(): void {
    const sStoredScope: string | null = this.oStorage.getItem(
      this.sClientScopeKey,
    );

    if (sStoredScope !== null && sStoredScope !== this.sClientScope) {
      this.oStorage.clear();
    }

    this.oStorage.setItem(this.sClientScopeKey, this.sClientScope);
  }

  /**
   * Earlier builds kept the session in localStorage, shared by every client on the
   * domain. Remove it so a stale session (and its token) is not left behind.
   */
  private removeOldLocalStorageSession(): void {
    try {
      // Native calls: the redirect above would otherwise send these to sessionStorage.
      const sOldLegacySessionId: string | null = oNativeStorage.getItem.call(
        localStorage,
        'LegacySessionId',
      );
      if (sOldLegacySessionId) {
        oNativeStorage.removeItem.call(localStorage, sOldLegacySessionId);
      }

      aSessionStorageKeys.forEach((sKey: string) =>
        oNativeStorage.removeItem.call(localStorage, sKey),
      );
    } catch {
      // localStorage unavailable: nothing to clean up.
    }
  }
}
