import { Component, OnDestroy, OnInit, ViewChild } from '@angular/core';
import { ModalController } from '@ionic/angular';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonIcon, IonInput, IonCardContent, IonCardTitle, IonCard, IonButton, IonButtons, IonBackButton, IonRow, IonGrid, IonCol, IonRefresher, IonRefresherContent, IonLabel, IonCardHeader, IonTabBar, IonTabButton, IonTabs, IonSegment, IonSegmentButton } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { briefcaseOutline, businessOutline, calendarOutline, personCircleOutline, qrCodeOutline , arrowForward, searchOutline, closeCircleOutline, addCircleOutline, locationOutline, cubeOutline, pieChartOutline, documentTextOutline, arrowBackOutline, addOutline, call, settings, person } from 'ionicons/icons';
import { RestApiService } from 'src/services/api.service';
import { ActivatedRoute, NavigationEnd, Router , RouterModule } from '@angular/router';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { ObjectReference } from 'src/framework/core/core-models';
import { ActivitylistPage } from "../activity/activitylist/activitylist.page";
import { LeadlistPage } from "../lead/leadlist/leadlist.page";
import { SchedulartlistPage } from "../schedular/schedulartlist/schedulartlist.page";
import { ProspectlistPage } from "../prospect/prospectlist/prospectlist.page";
import { AlertpagePage } from 'src/app/components/alertpage/alertpage.page';


//const sGbComponentId = '';
addIcons({
 'search-outline': searchOutline,
  'qr-code-outline': qrCodeOutline,
  'calendar-outline': calendarOutline,
  'person-circle-outline': personCircleOutline,
  'briefcase-outline': briefcaseOutline,
  'close-circle-outline':closeCircleOutline
});

@Component({
  selector: 'app-dashboard',
  templateUrl: './dashboard.page.html',
  styleUrls: ['./dashboard.page.scss'],
  standalone: true,
  providers: [ModalController],
  imports: [IonSegmentButton, IonSegment, RouterModule, IonLabel, IonRefresher, IonRefresherContent,  IonContent, CommonModule, FormsModule, ActivitylistPage, 
    SchedulartlistPage, ActivitylistPage, ProspectlistPage, LeadlistPage, SchedulartlistPage, ProspectlistPage]
})
export class DashboardPage implements OnInit {
  private routerSubscription: Subscription | undefined;
  LoginBranch: ObjectReference | null = null;
  searchText: string = '';
  Username: string = '';
  usercode : string ='';
   LeadNumber:string = '';
  sProspectRowId:string = '';
  Alert = {
    //icon: 'search-outline',
    //image: 'assets/imgs/sad.png',
    color: 'light',
    title: 'No results found',
    // subTitle: 'No results found'
  };
  oData: any[] = [];
  fromDate: string = ''; 
  toDate: string = '';    
  tableHeaders: string[] = []; // Initialize as an empty array
  lIsProcessEnterKey: boolean = false; // Initialize to a default value
  nNoOfLrEntriedLoaded: number = 0; // Initialize to a default value
  selectedTab: string = 'lead';
  isLoading: boolean = false;
  @ViewChild(LeadlistPage) leadListPage: LeadlistPage | undefined;
  @ViewChild(ProspectlistPage) prospectListPage: ProspectlistPage | undefined;
  @ViewChild(ActivitylistPage) activityListPage: ActivitylistPage | undefined;
  @ViewChild(SchedulartlistPage) schedularListPage: SchedulartlistPage | undefined;

  constructor(private oActivatedRoute: ActivatedRoute,private modalController: ModalController,private featuresService: featuresService,private apiService: RestApiService, private router: Router,private oLocalStorageService: LocalStorageService) {
      addIcons({searchOutline,closeCircleOutline,calendarOutline,addCircleOutline,person,call,settings}); }

      async ngOnInit() {
        const lsValue = await this.oLocalStorageService.getStorage('UserDataEntity');
        if (lsValue) {
          const oUserDataEntity = JSON.parse(lsValue);
          this.Username = oUserDataEntity.LoginId || '';
          this.usercode = oUserDataEntity.UserCode || '';
          this.LoginBranch = {
            Code: oUserDataEntity.BranchCode || '',
            Text: oUserDataEntity.BranchName || ''
          };
        }
        this.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
          this.LeadNumber = params['LeadNumber'];
          this.sProspectRowId = params['ProspectId'];
          if (this.LeadNumber && this.sProspectRowId) {
            // Set the selected tab to 'Prospect'
            this.selectedTab = 'prospect'; 
            if (this.prospectListPage) {
              this.prospectListPage.refreshProspectData(); 
            }
        }
         });
      
        const today = new Date().toISOString().split('T')[0];
        this.fromDate = today;
        this.toDate = today;
         this.getScheduledAlert();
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
      
        this.apiService.getPostApiResponse('LGT_SCHEDULAR', sContext, oDataInPackets, true,(oApiResponse: any) => {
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
      
      
 onDestroy() {
    if (this.routerSubscription) {
      this.routerSubscription.unsubscribe();
    }
  }

  public async refreshData(event: any) {
    // Trigger refresh based on selected tab
    switch (this.selectedTab) {
      case 'lead':
        if (this.leadListPage) {
          this.leadListPage.refreshLeadData(); // Calling the method from LeadlistPage
        }
        break;
      case 'prospect':
        if (this.prospectListPage) {
          this.prospectListPage.refreshProspectData(); // Calling the method from ProspectlistPage
        }
        break;
      case 'activity':
        if (this.activityListPage) {
          this.activityListPage.refreshActivityData(); // Calling the method from ActivitylistPage
        }
        break;
      case 'schedular':
        if (this.schedularListPage) {
          this.schedularListPage.refreshSchedularData(); // Calling the method from SchedulartlistPage
        }
        break;
      default:
        break;
    }
    // Complete the refresher action
    event.target.complete();
  }
  
}


