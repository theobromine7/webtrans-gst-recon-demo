import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { ClientConfigService } from 'src/framework/core/client-config.service';

/** Unregistered devices can only see the register screen. */
export const registeredGuard: CanActivateFn = () =>
  inject(ClientConfigService).isRegistered() ? true : inject(Router).parseUrl('/auth/register');
