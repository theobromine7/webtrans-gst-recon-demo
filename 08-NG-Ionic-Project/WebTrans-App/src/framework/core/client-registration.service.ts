import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Capacitor, CapacitorHttp } from '@capacitor/core';
import { Observable, catchError, firstValueFrom, from, map, retry, throwError, timeout, timer } from 'rxjs';
import { environment } from 'src/environments/environment';
import { ClientConfigService, ClientRegistration, normaliseServiceUrl } from './client-config.service';

export type RegistrationErrorKind = 'empty' | 'network' | 'invalid' | 'inactive' | 'throttled' | 'server' | 'malformed';

export class RegistrationError extends Error {
  constructor(readonly kind: RegistrationErrorKind, message: string) { super(message); }
}

const MESSAGES: Record<RegistrationErrorKind, string> = {
  empty: 'Please enter your registration code.',
  network: 'Cannot reach the registration server. Check your connection and try again.',
  invalid: 'Invalid registration code.',
  inactive: 'This client is inactive. Please contact support.',
  throttled: 'Too many attempts. Please wait a minute and try again.',
  server: 'The registration server had a problem. Please try again later.',
  malformed: 'The registration response was incomplete. Please contact support.',
};

/**
 * Registration lookup. Uses HttpClient directly (not RestApiService) because that depends on
 * the service URL this call is trying to obtain, and shows the global wait overlay.
 */
@Injectable({ providedIn: 'root' })
export class ClientRegistrationService {
  private http = inject(HttpClient);
  private config = inject(ClientConfigService);

  /**
   * Resolves the code, then stores the registration. A different code than the stored one
   * calls resetForNewClient() first so nothing from the old client survives.
   */
  async register(rawCode: string, resetForNewClient: () => Promise<void>): Promise<ClientRegistration> {
    const code = (rawCode ?? '').trim();
    if (!code) throw new RegistrationError('empty', MESSAGES.empty);
    const body = await this.resolve(code);
    const serviceUrl = normaliseServiceUrl(body?.serviceUrl);
    if (!serviceUrl) throw new RegistrationError('malformed', MESSAGES.malformed);
    const clientCode = String(body.clientCode ?? code).trim();
    const previous = this.config.clientCode();
    if (previous && previous.toLowerCase() !== clientCode.toLowerCase()) await resetForNewClient();
    try {
      return await this.config.save({
        clientCode, clientName: body.clientName, serviceUrl, logoImage: body.logoUrl, iconUrl: body.iconUrl,
        podApiUrl: body.podApiUrl, googleDrivePodUrl: body.googleDrivePodUrl,
        latestApkVersion: body.latestAppVersion, isForceUpdate: body.forceUpdate,
      });
    } catch { throw new RegistrationError('malformed', MESSAGES.malformed); }
  }

  private async resolve(code: string): Promise<any> {
    const url = environment.registrationApiUrl;
    if (!url) throw new RegistrationError('server', MESSAGES.server);
    try {
      return await firstValueFrom(this.post(url, code).pipe(
        timeout(10000),
        // one retry, only for failures that can be transient; a wrong code is never retried
        retry({ count: 1, delay: (err) => this.isTransient(err) ? timer(400) : throwError(() => err) }),
      ));
    } catch (err) { throw this.classify(err); }
  }

  /**
   * In the Android app the WebView origin is http://localhost, so a browser-style call to another host is
   * subject to CORS. Native HTTP (CapacitorHttp) is not, so the APK does not depend on the server's CORS config.
   * In a browser (ng serve) the normal HttpClient is used, through the dev proxy.
   */
  private post(url: string, code: string): Observable<any> {
    if (!Capacitor.isNativePlatform()) return this.http.post<any>(url, { code });
    return from(CapacitorHttp.post({
      url, headers: { 'Content-Type': 'application/json' }, data: { code }, connectTimeout: 8000, readTimeout: 8000,
    })).pipe(
      map(res => {
        if (res.status >= 400) throw new HttpErrorResponse({ status: res.status, url });
        return typeof res.data === 'string' ? JSON.parse(res.data) : res.data;
      }),
      catchError(err => throwError(() => err instanceof HttpErrorResponse ? err : new HttpErrorResponse({ status: 0, url, error: err }))),
    );
  }

  private isTransient(err: unknown): boolean {
    return !(err instanceof HttpErrorResponse) || err.status === 0 || err.status >= 500;
  }

  private classify(err: unknown): RegistrationError {
    if (!(err instanceof HttpErrorResponse)) return new RegistrationError('network', MESSAGES.network); // timeout
    if (err.status === 0) return new RegistrationError('network', MESSAGES.network);
    if (err.status === 400 || err.status === 404) return new RegistrationError('invalid', MESSAGES.invalid);
    if (err.status === 403 || err.status === 410) return new RegistrationError('inactive', MESSAGES.inactive);
    if (err.status === 429) return new RegistrationError('throttled', MESSAGES.throttled);
    return new RegistrationError('server', MESSAGES.server);
  }
}
