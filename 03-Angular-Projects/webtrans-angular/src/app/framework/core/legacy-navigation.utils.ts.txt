// utils/legacy-navigation.utils.ts

import { Router } from '@angular/router';

/**
 * Builds a corrected absolute URL for any legacy route,
 * automatically injecting the LegacySessionId from the component
 * property or localStorage fallback, and prepending <base href>.
 *
 * @param router             - The Angular Router instance
 * @param routePath          - Route segments, e.g. ['/App', 'GodownStock']
 * @param componentSessionId - Session ID from the component (sGbLegacySessionId)
 * @param extraParams        - Any additional query params
 * @returns                  - Fully qualified corrected URL string
 */
export function buildLegacyUrl(
  router: Router,
  routePath: string[],
  componentSessionId?: string,
  extraParams: Record<string, string> = {}
): string {
  const rawData = localStorage.getItem('LegacySessionData');
  const sessionData = rawData ? JSON.parse(rawData) : {};
  const sessionId = componentSessionId || sessionData?.LegacySessionId || '';

  let url = router.serializeUrl(
    router.createUrlTree(routePath, {
      queryParams: {
        LegacySessionId: sessionId,
        ...extraParams
      }
    })
  );

  const baseHref =
    document.getElementsByTagName('base')[0]?.getAttribute('href') || '/';
  const normalizedBase = baseHref.endsWith('/')
    ? baseHref.slice(0, -1)
    : baseHref;

  if (normalizedBase && !url.startsWith(normalizedBase)) {
    url = normalizedBase + (url.startsWith('/') ? '' : '/') + url;
  }

  return url;
}