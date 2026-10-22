import { NgModule } from '@angular/core';
import { PreloadAllModules, RouterModule, Routes } from '@angular/router';
 

const routes: Routes = [
  // {
  //   path: ':path',
  //   redirectTo: 'App/:path',
  //   pathMatch: 'full'
  // },
  

  { path: '', redirectTo: 'auth/login', pathMatch: 'full' },
  {
    path: 'auth',
    loadChildren: () => import('./Auth/auth-routing.module').then(m => m.AuthRoutingModule),

  },
  {
    path: 'App',
    loadChildren: () => import('./domain/domain-routing.module').then(m => m.DomainRoutingModule),

  },
  { path: '**', redirectTo: 'App' }, //// Wildcard route

];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})

// @NgModule({
//   imports: [RouterModule.forRoot(routes, {
//     preloadingStrategy: PreloadAllModules,
//     scrollPositionRestoration: 'enabled',
//     relativeLinkResolution: 'legacy',
//   })],
//   exports: [RouterModule]
// })
export class AppRoutingModule { }