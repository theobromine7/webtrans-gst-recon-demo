import { BUILD_VERSION } from './version';

export const environment = {
  localApiBaseUrl: '',
  production: true,
  // Single source of truth for the web bundle id, injected at build time by
  // scripts/gen-version.mjs (package.json version + build timestamp + git sha).
  version: BUILD_VERSION,
  // Full URL of POST /api/v1/registrations/resolve. Used only by the register screen.
  registrationApiUrl: 'http://www.webtransmobileapp.in/IONIC/api/v1/registrations/resolve',
  // POST /api/v1/app/update-check on the same registry host: MAJOR (mandatory) / MINOR (optional) updates.
  updateCheckUrl: 'http://www.webtransmobileapp.in/IONIC/api/v1/app/update-check'
};
