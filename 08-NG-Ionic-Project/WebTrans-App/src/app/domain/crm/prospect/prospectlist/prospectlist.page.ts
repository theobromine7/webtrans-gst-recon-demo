import { Component, OnDestroy, OnInit } from '@angular/core';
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
import { ComponentsModule } from "../../../../components/components.module";


const sGbComponentId = 'LGT_PROSPECT';
@Component({
  selector: 'app-prospectlist',
  templateUrl: './prospectlist.page.html',
  styleUrls: ['./prospectlist.page.scss'],
  standalone: true,
  imports: [IonCardTitle, IonIcon, IonCardContent, IonCard, ComponentsModule, CommonModule, FormsModule]
})
export class ProspectlistPage implements OnInit {

  private routerSubscription: Subscription | undefined;
  LoginBranch: ObjectReference | null = null;
  searchText: string = '';
  Username: string = '';
 
  oData: any[] = [];
  fromDate: string = ''; 
  toDate: string = '';    
  tableHeaders: string[] = []; // Initialize as an empty array
  lIsProcessEnterKey: boolean = false; // Initialize to a default value
  nNoOfLrEntriedLoaded: number = 0; // Initialize to a default value
  selectedTab: string = 'lead';

  isLoading: boolean = false;
  item = {
   //icon: 'search-outline',
   //image: 'assets/imgs/sad.png',
   color: 'light',
   title: 'No results found',
   // subTitle: 'No results found'
 };
  constructor(private oActivatedRoute: ActivatedRoute,private featuresService: featuresService,private apiService: RestApiService, private router: Router,private oLocalStorageService: LocalStorageService) {
      addIcons({searchOutline,closeCircleOutline}); }

  async ngOnInit() {
    this.isLoading = true;
    const lsValue = await this.oLocalStorageService.getStorage('UserDataEntity');
    if (lsValue) {
      const oUserDataEntity = JSON.parse(lsValue);
      this.Username = oUserDataEntity.LoginId || '';
      this.LoginBranch = {
        Code: oUserDataEntity.BranchCode || '',
        Text: oUserDataEntity.BranchName || ''
      };
    }
    this.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      this.searchText = params['LeadNumber'];
    }); 
    const today = new Date().toISOString().split('T')[0];
    this.fromDate = today;
    this.toDate = today;

  // Initial data fetch on component load
  this.getData();
  this.isLoading = false;
  }

  refreshProspectData() {
    this.getData();
  }
  getData(): void {

    let lReadyToCallApi = false, sContext = 'GetViewList';
    
    const searchParams = {
      "sUmbrellaSearchText": this.searchText,
      "LoginBranch": this.LoginBranch?.Code,
      "FilterValue1": this.fromDate,
      "FilterValue2": this.toDate,
      "CallType":'GET_HEAD_DATA'
    };
    // Create the data packet to send to the API
    let oDataInPackets: any = { "ViewListSearchParms": JSON.stringify(searchParams) };
    this.isLoading=true;
    // Updated method call with 4 arguments
    this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
          console.log('API Response:', oApiResponse);
          if (oApiResponse && oApiResponse.DataOutPackets && oApiResponse.DataOutPackets.ViewList) {
            this.oData = JSON.parse(oApiResponse.DataOutPackets.ViewList);
           
            this.isLoading=false;
          } else {
            alert(oApiResponse.ErrorMsg);
            this.isLoading=false;
          }
       
    });
  }
  
  onRowClick(item: any): void {
   // console.log('Row clicked:', item);
   this.isLoading = true;
    this.router.navigate(['/domain/prospect'], {
      queryParams: { EntityRowId: item.RowId },
    });
    this.isLoading = false;
  }

  searchId() {
    this.getData();
  }
  onSearchInput(event: any): void {
    this.searchText = event.target.value;
  }
  clearSearch() {
    this.searchText = '';
    this.router.navigate([], { queryParams: {} }); 
    this.searchId();
  }
  
  cancel_Clicked() {
    this.searchText = ''; // Clear the search text
    this.getData(); // Optionally reload entries
    
  }
  ngOnDestroy() {
    if (this.routerSubscription) {
      this.routerSubscription.unsubscribe();
    }
  }
 
  public async refreshData(event: any) {
    await this.getData(); // Call getData to refresh the data
  
    // Complete the refresher after data is fetched
    event.target.complete();
  }


}
