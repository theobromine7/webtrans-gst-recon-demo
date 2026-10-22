import { Component, OnInit, ViewChild } from '@angular/core';
import { RouterModule, Router, ActivatedRoute } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { IonHeader, IonToolbar, IonTitle, IonContent, IonList, IonMenu, IonItem, IonToggle, IonListHeader, IonIcon, IonButtons, IonButton, IonLabel } from "@ionic/angular";
import { LocalStorageService } from './../../../framework/core/localstorage.service';
import { LogisticSessionData, ObjectReference } from 'src/framework/core/core-models';
import { ModalController } from '@ionic/angular';
import { featuresService } from 'src/framework/core/features.service';
import { CommonModule } from '@angular/common';
//import { Storage } from '@ionic/storage-angular';

// for ionic icons //
import { addIcons } from 'ionicons';
import { clipboardOutline, cubeOutline, powerOutline, logOutOutline, businessOutline } from 'ionicons/icons';
import { RestApiService } from 'src/services/api.service';
import { AlertpagePage } from 'src/app/components/alertpage/alertpage.page';

// add ion manually which are not getting added auto
addIcons({
  'cube-outline': cubeOutline,
  'clipboard-outline': clipboardOutline
});
// for ionic icons //


@Component({
  selector: 'app-sidebar',
  templateUrl: './sidebar.component.html',
  styleUrls: ['./sidebar.component.scss'],
  standalone: true,
  providers: [ModalController],
  imports: [IonButton, IonButtons, IonIcon, FormsModule, IonToggle, IonItem, IonMenu, IonList, IonContent, IonToolbar, IonHeader, RouterModule, CommonModule]
})
export class SidebarComponent implements OnInit {
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  paletteToggle = false;
  username: string = '';
  userType: string = '';
  usercode: string = '';
  LoginBranch: ObjectReference | null = null;

  @ViewChild(AlertpagePage) AlertpagePage: AlertpagePage | undefined;

  constructor(
    private oActivatedRoute: ActivatedRoute,
     private modalController: ModalController,
      private featuresService: featuresService,
       private apiService: RestApiService,
       private router: Router,
       private oLocalStorageService: LocalStorageService
     ) {
    addIcons({ businessOutline, powerOutline, logOutOutline });
  }

  async ngOnInit() {
    const lsValue = await this.oLocalStorageService.getSessionData();
    if (lsValue) {
      // const oUserDataEntity = JSON.parse(lsValue);
      // this.username = oUserDataEntity.LoginId || '';
      // this.usercode = oUserDataEntity.UserCode || '';
      // this.userType =oUserDataEntity.UserType;
      // this.LoginBranch = {
      //   Code: oUserDataEntity.BranchCode || '',
      //   Text: oUserDataEntity.BranchName || ''
      // };
    }


    const isDarkMode = await this.oLocalStorageService.getDarkModePreference();
    this.initializeDarkPalette(isDarkMode);


    const prefersDark = window.matchMedia('(prefers-color-scheme: dark)');
    prefersDark.addEventListener('change', (mediaQuery) => {
      this.initializeDarkPalette(mediaQuery.matches);

      const focusedElement = document.activeElement as HTMLElement;
      if (focusedElement?.closest('ion-menu') && focusedElement.hasAttribute('aria-hidden')) {
        focusedElement.blur(); // Remove focus from hidden element
        const mainContent = document.getElementById('main-content');
        if (mainContent) {
          mainContent.focus(); // Refocus on main content
        }
      }
    });
  }

  handleMenuClose() {
    const mainContent = document.getElementById('main-content');
    if (mainContent) {
      mainContent.focus(); // Refocus on main content when the menu is closed
    }
  }

  async openModal(pageType: string, data?: any) {
    let modal;
    const modalOptions = {
      cssClass: 'custom-modal',
      componentProps: {
        model: data  // Pass the dynamic data to the modal
      }
    };

    if (pageType === 'alert') {
      modal = await this.modalController.create({
        component: AlertpagePage,
        ...modalOptions,
      });
    }

    if (modal) {
      await modal.present();
    }
  }

  getScheduledAlert(): void {
    const sContext = 'executesp';
    const oInputParms: any = {
      "sp_code": this.usercode
    };
    const oDataInPackets: any = {
      "ProcedureName": "GetSchedularAlertData",
      "Parms": JSON.stringify(oInputParms),
    };

    //this.apiService.getPostApiResponse('LGT_SCHEDULAR', sContext, oDataInPackets, true).subscribe((oApiResponse: any) => {
    this.apiService.getPostApiResponse('LGT_SCHEDULAR', sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result === 1) {
        if (oApiResponse && oApiResponse.oDataOutPackets) {
          const result1 = oApiResponse.oDataOutPackets?.Result1;

          if (Array.isArray(result1) && result1.length > 0) {
            // Map the alerts if Result1 contains data
            const alerts = result1.map((item: any) => ({
              icon: 'calendar-outline', // Example icon, adjust as needed
              color: 'primary',         // Example color, adjust as needed
              title: item.Organization_Text,
              subTitle: item.Salesperson_Text,
              organizationText: item.Organization_Text,
              scheduledDate: new Date(item.sch_datetime).toLocaleString(), // Format as needed
              remark: item.remark
            }));

            this.openModal('alert', alerts); // Pass the formatted alerts to the modal
          } else {
            // Handle the case where Result1 is empty
            console.log('No alerts to display.');
          }
        } else {
          console.error('Error: Missing or invalid data in oDataOutPackets.');
        }
      } else {
        alert(oApiResponse.ErrorMsg);
        console.error(oApiResponse.ErrorMsg);
      }
    });
  }
  //#region dark mode
  initializeDarkPalette(isDark: boolean) {
    this.paletteToggle = isDark;
    this.toggleDarkPalette(isDark);
  }

  toggleChange(ev: any) {
    this.toggleDarkPalette(ev.detail.checked);
  }

  toggleDarkPalette(shouldAdd: boolean) {
    document.documentElement.classList.toggle('ion-palette-dark', shouldAdd);
    this.oLocalStorageService.setDarkModePreference(shouldAdd);
  }
  //#endregion

  async logout() {
    // Clear all stored data (username, password, dark mode preference)
    await this.oLocalStorageService.clearData();
    //await this.oLocalStorageService.removeData('darkMode');
    this.router.navigate(['/auth'], { replaceUrl: true });  // Navigate to login page
    //this.router.navigateByUrl('/login', { replaceUrl: true });
  }
  isVisibleToUser(type: string): boolean {
    // Check if the current userType matches the given type
    //console.log('user',type)
    return this.userType === type;
  }
}
