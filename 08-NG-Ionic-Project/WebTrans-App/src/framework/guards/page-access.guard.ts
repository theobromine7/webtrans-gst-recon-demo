import { inject } from '@angular/core';
import { CanActivateChildFn, Router } from '@angular/router';
import { ToastController } from '@ionic/angular';
import { PageAccessService } from '../core/page-access.service';

/**
 * Same rule as the web DomainGuard, applied to every page under /domain: no session -> login; routes flagged
 * `bypass` (Home) always open; otherwise `data.componentName` must be in the user's session ComponentList.
 * A refused page sends the user home with a short message instead of an error screen.
 */
export const pageAccessGuard: CanActivateChildFn = (route) => {
  const access = inject(PageAccessService);
  const router = inject(Router);
  if (!access.hasSession) return router.parseUrl('/auth/login');
  if (route.data?.['bypass'] === true) return true;
  const component = route.data?.['componentName'] as string | undefined;
  if (access.isAllowed(component)) return true;

  const title = (route.data?.['title'] as string | undefined) || 'this page';
  void inject(ToastController).create({
    message: `You don't have access to ${title}. Ask your administrator to assign it to your role.`,
    duration: 3500, position: 'bottom', color: 'warning',
  }).then(t => t.present());
  return router.parseUrl('/domain/home');
};
