import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { LoginComponent } from './Login/login.component';
import { AuthGuard } from '../framework/guards/Auth/auth.guard';
import { authComponent } from './auth.component';

const routes: Routes = [
  {
    path: '',
    component: authComponent,
    children: [{
      path: '',
      redirectTo: 'login',
      pathMatch: 'full',
    },
    {
      path: 'login',
      component: LoginComponent, 
      canActivate: [AuthGuard],
      data: { anonymous: true }
    },
    {
      path: 'LoginCategory',
      component: LoginComponent,
      data: { showConfigOnly: true }  // <- custom flag
    }
      // {
      //   path: 'signup',
      //   component: SignupPage,
      // },
      // {
      //   path: '**',
      //   redirectTo: 'auth',
      // },
    ],
  },
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class AuthRoutingModule { }