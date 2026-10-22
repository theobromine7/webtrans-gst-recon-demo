// import { bootstrapApplication } from '@angular/platform-browser';
// import { provideHttpClient } from '@angular/common/http';
// import { RouteReuseStrategy, provideRouter, withPreloading, PreloadAllModules } from '@angular/router';
// import { IonicRouteStrategy, provideIonicAngular } from '@ionic/angular';
// import { routes } from './app/app.routes';
// import { AppComponent } from './app/app.component';
// import { HttpClientModule } from '@angular/common/http';
// import { IonicStorageModule, Storage } from '@ionic/storage-angular';
// import { importProvidersFrom } from '@angular/core';
// import { IonicModule } from '@ionic/angular';
// import { provideAnimationsAsync } from '@angular/platform-browser/animations/async';
// //import { DataTablesModule } from 'angular-datatables';

// bootstrapApplication(AppComponent, {
//   providers: [
//     { provide: RouteReuseStrategy, useClass: IonicRouteStrategy },
//     provideIonicAngular(),
//     provideHttpClient(), 
//     importProvidersFrom(
//       IonicModule.forRoot(),
//       IonicStorageModule.forRoot(),   // ✅ storage setup here
//       //DataTablesModule
//     ),
//     provideRouter(routes, withPreloading(PreloadAllModules)), provideAnimationsAsync(),
    
//   ],
 
// });

import { bootstrapApplication } from '@angular/platform-browser';
import { provideHttpClient } from '@angular/common/http';
import { RouteReuseStrategy, provideRouter, withPreloading, PreloadAllModules } from '@angular/router';
import { IonicRouteStrategy, provideIonicAngular } from '@ionic/angular';
import { routes } from './app/app.routes';
import { AppComponent } from './app/app.component';
import { HttpClientModule } from '@angular/common/http';
import { IonicStorageModule, Storage } from '@ionic/storage-angular';
import { APP_INITIALIZER, importProvidersFrom } from '@angular/core';
import { ClientConfigService } from './framework/core/client-config.service';
import { provideAnimationsAsync } from '@angular/platform-browser/animations/async';
//import { DataTablesModule } from 'angular-datatables';

bootstrapApplication(AppComponent, {
  providers: [
    { provide: RouteReuseStrategy, useClass: IonicRouteStrategy },
    // Ionic 9 removed IonicModule — provideIonicAngular() is the only setup.
    provideIonicAngular(),
    provideHttpClient(),
    // Load the stored client registration before the first navigation so guards can read it synchronously.
    { provide: APP_INITIALIZER, multi: true, deps: [ClientConfigService], useFactory: (cfg: ClientConfigService) => () => cfg.init() },
    importProvidersFrom(
      IonicStorageModule.forRoot(),   // ✅ storage setup here
      //DataTablesModule
    ),
    provideRouter(routes, withPreloading(PreloadAllModules)), provideAnimationsAsync(),
    
  ],
 
});

