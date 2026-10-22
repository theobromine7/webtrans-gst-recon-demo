import { Routes } from '@angular/router';
import { provideRouter } from '@angular/router';
import { registeredGuard } from './auth/registered.guard';

export const routes: Routes = [
  {
    path: '',
    canActivate: [registeredGuard],
    loadChildren: () => import('./auth/auth-routing.module').then(m => m.AuthRoutingModule),
  },
  {
    path: 'auth',
    loadChildren: () => import('./auth/auth-routing.module').then(m => m.AuthRoutingModule),
  },
  {
    path: 'domain',
    canActivate: [registeredGuard],
    loadChildren: () => import('./domain/domain-routing.module').then(m => m.DomainRoutingModule),
  },
  // {
  //   path: '**',
  //   loadChildren: () => import('./errors/errors-routing.module').then(m => m.ErrorRoutingModule),
  // },
  { path: '', redirectTo: '/auth/login', pathMatch: 'full' },
  { path: '**', redirectTo: '/auth/login' },
  {
    path: 'indentlist',
    loadComponent: () => import('./domain/operations/Indent/indentlist/indentlist.page').then(m => m.IndentlistPage)
  },
  {
    path: 'indenentryt',
    loadComponent: () => import('./domain/operations/Indent/indenentry/indenentryt.page').then(m => m.IndenentrytPage)
  },
  {
    path: 'cnlist',
    loadComponent: () => import('./domain/operations/CN/cnlist/cnlist.page').then(m => m.CnlistPage)
  },
  {
    path: 'cnentry',
    loadComponent: () => import('./domain/operations/CN/cnentry/cnentry.page').then(m => m.CnentryPage)
  },
  {
    path: 'vehicle',
    loadComponent: () => import('./domain/Masters/vehicle/vehicle.page').then(m => m.VehiclePage)
  },
  {
    path: 'lhslist',
    loadComponent: () => import('./domain/operations/LHS/lhslist/lhslist.page').then(m => m.LhslistPage)
  },
  {
    path: 'lhsentry',
    loadComponent: () => import('./domain/operations/LHS/lhsentry/lhsentry.page').then(m => m.LhsentryPage)
  },
  {
    path: 'gdmviewlist',
    loadComponent: () => import('./domain/operations/GDM/gdmviewlist/gdmviewlist.page').then(m => m.GdmviewlistPage)
  },

  {
    path: 'gdmentry',
    loadComponent: () => import('./domain/operations/GDM/gdmentry/gdmentry.page').then(m => m.GdmentryPage)
  },
  {
    path: 'settlemententry',
    loadComponent: () => import('./domain/operations/Settlement/settlemententry/settlemententry.page').then(m => m.SettlemententryPage)
  },
  {
    path: 'settlementlist',
    loadComponent: () => import('./domain/operations/Settlement/settlementlist/settlementlist.page').then(m => m.SettlementlistPage)
  },
  {
    path: 'podupload',
    loadComponent: () => import('./domain/operations/Pod/podupload/podupload.page').then(m => m.PoduploadPage)
  },
  {
    path: 'larviewlist',
    loadComponent: () => import('./domain/operations/LAR/larviewlist/larviewlist.page').then(m => m.LARviewlistPage)
  },
  {
    path: 'larentrypage',
    loadComponent: () => import('./domain/operations/LAR/larentrypage/larentrypage.page').then(m => m.LARentrypagePage)
  },
  {
    path: 'party',
    loadComponent: () => import('./domain/Masters/party/party.page').then(m => m.PartyPage)
  },
  {
    path: 'deliveryentryviewlist',
    loadComponent: () => import('./domain/operations/DeliveryEntry/deliveryentryviewlist/deliveryentryviewlist.page').then(m => m.DeliveryentryviewlistPage)
  },
  {
    path: 'deliveryentry',
    loadComponent: () => import('./domain/operations/DeliveryEntry/deliveryentry/deliveryentry.page').then(m => m.DeliveryentryPage)
  },
  {
    path: 'short-gcentry',
    loadComponent: () => import('./domain/operations/ShortGC/short-gcentry/short-gcentry.page').then(m => m.ShortGCentryPage)
  },
  {
    path: 'short-gclist',
    loadComponent: () => import('./domain/operations/ShortGC/short-gclist/short-gclist.page').then(m => m.ShortGCListPage)
  },
  {
    path: 'mime-viewer',
    loadComponent: () => import('./components/mime-viewer/mime-viewer.page').then(m => m.MimeViewerPage)
  },

];

export const appRouting = provideRouter(routes);
