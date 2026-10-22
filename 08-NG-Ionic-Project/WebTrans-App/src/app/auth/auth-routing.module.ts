import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { LoginPage } from './login/login.page';
import { SignupPage } from './signup/signup.page';
import { AuthComponent } from './auth.component';
import { registeredGuard } from './registered.guard';
import { DomainComponent } from '../domain/domain.component';

const routes: Routes = [
  {
    path: '',
    component: AuthComponent,
    children: [{
      path: '',
      redirectTo: 'login',
      pathMatch: 'full',
    },
    {
      path: 'login',
      component: LoginPage,
      canActivate: [registeredGuard],
      data: { returnUrl: window.location.pathname },
    },
    {
      // Reachable while registered too: that is the "change registration" path.
      path: 'register',
      loadComponent: () => import('./register/register.page').then(m => m.RegisterPage),
    },
    {
      path: 'signup',
      component: SignupPage,
    },
      ],
    },
  ];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class AuthRoutingModule {}
