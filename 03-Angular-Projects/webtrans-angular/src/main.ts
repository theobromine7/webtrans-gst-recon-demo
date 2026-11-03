import { enableProdMode } from '@angular/core';
import { platformBrowserDynamic } from '@angular/platform-browser-dynamic';

import { loadRuntimeConfig } from './app/runtime-config';
import { environment } from './environments/environment';

if (environment.production) {
  enableProdMode();
}

loadRuntimeConfig(environment.production)
  .then(() => import('./app/app.module'))
  .then(({ AppModule }) => platformBrowserDynamic().bootstrapModule(AppModule))
  .catch((err) => console.error(err));
