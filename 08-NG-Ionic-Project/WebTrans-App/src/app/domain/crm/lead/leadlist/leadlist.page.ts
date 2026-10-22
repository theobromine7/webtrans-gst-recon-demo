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
import { ChangeDetectorRef } from '@angular/core';

const sGbComponentId = 'LGT_LEAD';
@Component({
  selector: 'app-leadlist',
  templateUrl: './leadlist.page.html',
  styleUrls: ['./leadlist.page.scss'],
  standalone: true,
  imports: [IonCard, IonCardContent, IonCardTitle, IonIcon, ComponentsModule,  CommonModule, FormsModule]
})
export class LeadlistPage implements OnInit {

  private routerSubscription: Subscription | undefined;
  LoginBranch: ObjectReference | null = null;
  searchText: string = '';
  Username: string = '';
 
  oData: any[] = [];
  Untapped: string ='';
  Won: string ='';
  Hot: string ='';
  Warm: string ='';
  Cold: string ='';

  status:string='';
  fromDate: string = ''; 
  toDate: string = '';    
  selectedTab: string = 'lead';

  isLoading: boolean = false;
  item = {
   //icon: 'search-outline',
   //image: 'assets/imgs/sad.png',
   color: 'light',
   title: 'No results found',
   // subTitle: 'No results found'
 };
 
  constructor(  private cdr: ChangeDetectorRef,private featuresService: featuresService,private apiService: RestApiService, private router: Router,private route: ActivatedRoute,private oLocalStorageService: LocalStorageService) 
  {
      addIcons({addCircleOutline,searchOutline,closeCircleOutline}); 
    }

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
    const today = new Date().toISOString().split('T')[0];
    this.fromDate = today;
    this.toDate = today;
    
  
  this.getData();
  this.isLoading = false;
  }
  onSearchInput(event: any): void {
    this.searchText = event.target.value;
  }


  clearSearch() {
    this.searchText = '';
    this.getData();
    this.cdr.detectChanges();
  }

  onBoxClick(label: string): void {
    this.status = label;
    this.getData(); // Call getData with the clicked label
  }
  refreshLeadData() {
    this.status='';
    this.getData();
  }


 async getData(): Promise<void> {

    const searchParams = {
      sUmbrellaSearchText: this.searchText,
      Lead_Status: this.status,
      LoginBranch: this.LoginBranch?.Code,
      FilterValue1: '',
      FilterValue2: '',
      CallType: 'GET_HEAD_DATA',
    };
  
    
    const oDataInPackets = { ViewListSearchParms: JSON.stringify(searchParams) };
    this.isLoading = true;
    this.oData = [];
    let sContext = 'GetViewList';
          this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
          console.log('API Response:', oApiResponse);
  
          if (oApiResponse && oApiResponse.oDataOutPackets) {
            // Parse ViewList and assign to oData
            if (
              oApiResponse.oDataOutPackets &&
              oApiResponse.oDataOutPackets.ViewList !== 'No Data Found' &&
              Array.isArray(oApiResponse.oDataOutPackets.Count) &&
              oApiResponse.oDataOutPackets.Count.length > 0
            ) {
              try {
                this.oData = JSON.parse(oApiResponse.oDataOutPackets.ViewList);
                console.log('oData:', this.oData);
              } catch (error) {
                console.error('Error parsing ViewList:', error);
              }
            } else {
              console.log('No valid data found in oDataOutPackets.');
            }

            // Extract Count values and assign them to respective variables
            if (oApiResponse.oDataOutPackets?.Count?.length > 0) {
              const countData = oApiResponse.oDataOutPackets.Count[0]; // Access first object in Count array
              this.Untapped = countData.Untapped?.toString() || '0';
              this.Won = countData.Won?.toString() || '0';
              this.Hot = countData.Hot?.toString() || '0';
              this.Warm = countData.Warm?.toString() || '0';
              this.Cold = countData.Cold?.toString() || '0';
             // this.Prospect = countData.Prospect?.toString() || '0';

              // console.log('New:', this.New);
              // console.log('Qualified:', this.Qualified);
              // console.log('Prospect:', this.Prospect);
              // console.log('Negotiation:', this.Negotiation);
              // console.log('Closed:', this.Closed);
            } else {
              console.log('Count data is missing');
            }
          } else {
            alert(oApiResponse?.ErrorMsg || 'Unknown error occurred');
          }
          this.isLoading = false;
        },
        // (error) => {
        //   console.error('API Error:', error);
        //   alert('Failed to fetch data from the server. Please try again later.');
        //   this.isLoading = false;
        // }
      );
  }
  
  onRowClick(item: any): void {
    //console.log('Row clicked:', item);
    this.isLoading = true;
    this.router.navigate(['/domain/lead'], {
      queryParams: { EntityRowId: item.RowId },
    });
    this.isLoading = false;
  }
  
  oClickAddnew(){
    this.isLoading = true;
    this.router.navigate(['/domain/lead']);
    this.isLoading = false;
  }



  ngOnDestroy() {
    if (this.routerSubscription) {
      this.routerSubscription.unsubscribe();
    }
  }
 

}
