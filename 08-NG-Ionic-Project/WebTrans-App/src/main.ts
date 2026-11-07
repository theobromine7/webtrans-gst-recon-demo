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
import { addIcons } from 'ionicons';
import { arrowBackOutline } from 'ionicons/icons';
//import { DataTablesModule } from 'angular-datatables';

// ion-back-button defaults to a text label ("Back") in iOS mode and icon-only in md (Android), so the
// two platforms looked different. Register the arrow and make every back button an arrow with no text.
addIcons({ 'arrow-back-outline': arrowBackOutline });

bootstrapApplication(AppComponent, {
  providers: [
    { provide: RouteReuseStrategy, useClass: IonicRouteStrategy },
    // Ionic 9 removed IonicModule — provideIonicAngular() is the only setup.
    // backButtonText '' + an arrow icon make the back button identical on iOS and Android (arrow, no "Back" text).
    provideIonicAngular({ backButtonText: '', backButtonIcon: 'arrow-back-outline' }),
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

