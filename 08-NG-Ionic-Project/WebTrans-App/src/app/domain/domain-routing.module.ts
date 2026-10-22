import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { DomainComponent } from './domain.component';
//import { DomainGuard } from 'src/framework/guards/Domain/domain.guard';
import { pageAccessGuard } from 'src/framework/guards/page-access.guard';

export const domainRoutes: Routes = [
  {
    path: '',
    component: DomainComponent,
    // Every page below needs its componentName in the user's session ComponentList (Home is bypassed).
    canActivateChild: [pageAccessGuard],
    children: [
      {
        path: '',
        redirectTo: 'home',
        pathMatch: 'full',
      },
      // {
      //   path: 'home',
      //   component: HomePage,
      //   data: { returnUrl: window.location.pathname },
      // },
      {
        path: 'home',
        loadComponent: () => import('./home/home.page').then((m) => m.HomePage),
        //canActivate: [DomainGuard],
        data: { componentName: 'HomeComponent', bypass: true, title: 'Home' },
      },
      // {
      //   path: 'cnlist',
      //   loadComponent: () =>
      //     import('./operations/CN/cnlist/cnlist.page').then(
      //       (m) => m.CNlistPage
      //     ),
      //  // canActivate: [DomainGuard],
      //   data: { componentName: 'CNlistPage', bypass: false, title: 'CN List' },
      // },
      // {
      //   path: 'cnentry',
      //   loadComponent: () =>
      //     import('./operations/CN/cnentry/cnentry.page').then(
      //       (m) => m.CNEntryPage
      //     ),
      //   //canActivate: [DomainGuard],
      //   data: {
      //     componentName: 'CNEntryPage',
      //     bypass: false,
      //     title: 'CN Entry',
      //   },
      // },

      {
        path: 'IndentEntry',
        loadComponent: () =>
          import('./operations/Indent/indenentry/indenentryt.page').then(
            (m) => m.IndenentrytPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'IndenentrytPage',
          bypass: false,
          title: 'Indent Entry',
        },
      },
      {
        path: 'IndentList',
        loadComponent: () =>
          import('./operations/Indent/indentlist/indentlist.page').then(
            (m) => m.IndentlistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'clipboard-outline', related: ['IndentEntry'],
          componentName: 'IndentListPage',
          bypass: false,
          title: 'Indent List',
        },
      },
      {
        path: 'lrprint',
        loadComponent: () =>
          import('./operations/LRPrint/lrprint/lrprint.page').then(
            (m) => m.LrprintPage
          ),
        data: {
          SideBar: true, icon: 'print-outline',
          componentName: 'LrprintPage',
          bypass: false,
          title: 'LR Print',
        },
      },
      {
        path: 'LarList',
        loadComponent: () =>
          import('./operations/LAR/larviewlist/larviewlist.page').then(

            (m) => m.LARviewlistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'log-in-outline', related: ['LAREntry'],
          componentName: 'LARviewlistPage',
          bypass: false,
          title: 'Lar List',
        },
      },
      {
        path: 'LAREntry',
        loadComponent: () =>
          import('./operations/LAR/larentrypage/larentrypage.page').then(
            (m) => m.LARentrypagePage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'LARentrypagePage',
          bypass: false,
          title: 'Lar Entry',
        },
      },
      {
        path: 'Party',
        loadComponent: () =>
          import('./Masters/party/party.page').then(
            (m) => m.PartyPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'people-outline',
          componentName: 'PartyPage',
          bypass: false,
          title: 'Party',
        },
      },
      {
        path: 'DeliveryEntry',
        loadComponent: () =>
          import('./operations/DeliveryEntry/deliveryentry/deliveryentry.page').then(
            (m) => m.DeliveryentryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'DeliveryentryPage',
          bypass: false,
          title: 'Delivery Entry',
        },
      },
      {
        path: 'DeliveryList',
        loadComponent: () =>
          import('./operations/DeliveryEntry/deliveryentryviewlist/deliveryentryviewlist.page').then(
            (m) => m.DeliveryentryviewlistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'checkmark-done-outline', related: ['DeliveryEntry'],
          componentName: 'DeliveryentryviewlistPage',
          bypass: false,
          title: 'Delivery List',
        },
      },
      {
        path: 'short-gclist',
        loadComponent: () =>
          import('./operations/ShortGC/short-gclist/short-gclist.page').then(
            (m) => m.ShortGCListPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'cube-outline', related: ['short-gcentry'],
          componentName: 'ShortGCListPage',
          bypass: false,
          title: 'Short GC List',
        },
      },
      {
        path: 'short-gcentry',
        loadComponent: () =>
          import('./operations/ShortGC/short-gcentry/short-gcentry.page').then(
            (m) => m.ShortGCentryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'ShortGCentryPage',
          bypass: false,
          title: 'Short GC Entry',
        },
      },
      {
        path: 'CNEntry',
        loadComponent: () =>
          import('./operations/CN/cnentry/cnentry.page').then(
            (m) => m.CnentryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'CnentryPage',
          bypass: false,
          title: 'CN Entry',
        },
      },
      {
        path: 'CNList',
        loadComponent: () =>
          import('./operations/CN/cnlist/cnlist.page').then(
            (m) => m.CnlistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'document-text-outline', related: ['CNEntry'],
          componentName: 'CnlistPage',
          bypass: false,
          title: 'CN List',
        },
      },

      {
        path: 'lhslist',
        loadComponent: () =>
          import('./operations/LHS/lhslist/lhslist.page').then(
            (m) => m.LhslistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'git-branch-outline', related: ['lhsentry'],
          componentName: 'LhslistPage',
          bypass: false,
          title: 'LHS List',
        },
      },
      {
        path: 'lhsentry',
        loadComponent: () =>
          import('./operations/LHS/lhsentry/lhsentry.page').then(
            (m) => m.LhsentryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'LhsentryPage',
          bypass: false,
          title: 'LHS Entry',
        },
      },
      {
        path: 'lhs-approval-list',
        loadComponent: () => import('./operations/LhsApproval/lhs-approval-list/lhs-approval-list.page').then(m => m.LhsApprovalListPage),
        data: {
          SideBar: true, icon: 'swap-horizontal-outline', related: ['lhs-approval-entry'], componentName: 'LhsApprovalListPage', bypass: false, title: 'LHS List' },
      },
      {
        path: 'lhs-approval-entry',
        loadComponent: () => import('./operations/LhsApproval/lhs-approval-entry/lhs-approval-entry.page').then(m => m.LhsApprovalEntryPage),
        data: { componentName: 'LhsApprovalEntryPage', bypass: false, title: 'LHS Entry' },
      },
      {
        path: 'GDMList',
        loadComponent: () =>
          import('./operations/GDM/gdmviewlist/gdmviewlist.page').then(
            (m) => m.GdmviewlistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'layers-outline', related: ['GDMEntry'],
          componentName: 'GdmviewlistPage',
          bypass: false,
          title: 'GDM List',
        },
      },
      {
        path: 'GDMEntry',
        loadComponent: () =>
          import('./operations/GDM/gdmentry/gdmentry.page').then(
            (m) => m.GdmentryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'GdmentryPage',
          bypass: false,
          title: 'GDM Entry',
        },
      },

      {
        path: 'Vehicle',
        loadComponent: () =>
          import('./Masters/vehicle/vehicle.page').then(
            (m) => m.VehiclePage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'bus-outline',
          componentName: 'VehiclePage',
          bypass: false,
          title: 'Vehicle',
        },
      },

      {
        path: 'DRSList',
        loadComponent: () =>
          import('./operations/DRS/drslist/drslist.page').then(
            (m) => m.DrslistPage
          ),
        data: {
          SideBar: true, icon: 'trail-sign-outline', related: ['DRSEntry'],
          componentName: 'DrslistPage',
          bypass: false,
          title: 'DRS List',
        },
      },
      {
        path: 'DRSEntry',
        loadComponent: () =>
          import('./operations/DRS/drsentry/drsentry.page').then(
            (m) => m.DrsentryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'DrsentryPage',
          bypass: false,
          title: 'DRS Entry',
        },
      },
      {
        path: 'podupload',
        loadComponent: () =>
          import('./operations/Pod/podupload/podupload.page').then(
            (m) => m.PoduploadPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'cloud-upload-outline',
          componentName: 'PoduploadPage',
          bypass: false,
          title: 'POD Upload',
        },
      },
      {
        path: 'SettlementList',
        loadComponent: () =>
          import('./operations/Settlement/settlementlist/settlementlist.page').then(
            (m) => m.SettlementlistPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'cash-outline', related: ['SettlementEntry'],
          componentName: 'SettlementlistPage',
          bypass: false,
          title: 'Settlement List',
        },
      },
      {
        path: 'SettlementEntry',
        loadComponent: () =>
          import('./operations/Settlement/settlemententry/settlemententry.page').then(
            (m) => m.SettlemententryPage
          ),
        // canActivate: [DomainGuard],
        data: {
          componentName: 'SettlemententryPage',
          bypass: false,
          title: 'Settlement Entry',
        },
      },
      {
        path: 'ParkDispatch',
        loadComponent: () =>
          import('./operations/parkdispatch/parkdispatch.page').then(
            (m) => m.ParkdispatchPage
          ),
        // canActivate: [DomainGuard],
        data: {
          SideBar: true, icon: 'construct-outline',
          componentName: 'ParkdispatchPage',
          bypass: false,
          title: 'Park Dispatch',
        },
      },
    ],
  },
];

@NgModule({
  imports: [RouterModule.forChild(domainRoutes)],
  exports: [RouterModule],
})
export class DomainRoutingModule { }
