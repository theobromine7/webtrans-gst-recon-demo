// `ng build` replaces this file with environment.prod.ts in production.
// The client's service URL is NOT configured here: it comes from the registration lookup
// and is stored on the device (see ClientConfigService).
import { BUILD_VERSION } from './version';

export const environment = {
  production: false,
  // Single source of truth for the web bundle id, injected at build time by
  // scripts/gen-version.mjs (package.json version + build timestamp + git sha).
  version: BUILD_VERSION,
  // Local API disabled: localApiBaseUrl: '/local-api/',
  // Use the hosted serviceUrl saved by client registration, including on localhost.
  localApiBaseUrl: '',
  // Full URL of POST /api/v1/registrations/resolve. Used only by the register screen.
  // Hosted registration endpoint, reached through the ng serve proxy (proxy.conf.json: /IONIC -> webtransmobileapp.in)
  // so the browser does not hit CORS. Must stay relative here; environment.prod.ts (the APK) uses the absolute URL.
  // Business requests use the registered client's serviceUrl.
  registrationApiUrl: '/IONIC/api/v1/registrations/resolve',
  // POST /api/v1/app/update-check on the same registry host: MAJOR (mandatory) / MINOR (optional) updates.
  updateCheckUrl: '/IONIC/api/v1/app/update-check'
};
