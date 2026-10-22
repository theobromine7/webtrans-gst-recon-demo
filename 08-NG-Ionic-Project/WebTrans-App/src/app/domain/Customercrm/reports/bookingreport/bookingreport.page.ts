import { Component, OnInit, Renderer2 } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonInput, IonIcon, IonCard, IonCardTitle, IonCardContent, IonDatetimeButton, IonModal, IonDatetime, IonButtons, IonBackButton, IonCol, IonRow, IonGrid, IonItem, IonButton } from '@ionic/angular';
import { RestApiService } from 'src/services/api.service';
import { ActivatedRoute, Router } from '@angular/router';
import { arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline, pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline } from 'ionicons/icons';
import { addIcons } from 'ionicons';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { featuresService } from 'src/framework/core/features.service';
import { ObjectReference } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
@Component({
  selector: 'app-bookingreport',
  templateUrl: './bookingreport.page.html',
  styleUrls: ['./bookingreport.page.scss'],
  standalone: true,
  imports: [IonGrid, IonRow, IonCol, IonBackButton, IonButtons, IonDatetime, IonModal, IonDatetimeButton, IonCardContent, IonCardTitle, IonCard, IonIcon, IonContent, IonHeader, IonTitle, IonToolbar, CommonModule, FormsModule, ComponentsModule]
})
export class BookingreportPage implements OnInit {

  oData: any[] = [];
  fromDate: string = ''; 
  toDate: string = '';    
  Username: string = '';
  usercode : string ='';
  LoginBranch: ObjectReference | null = null;
  recordCount: number = 0;
  total_billamt: number =0;
  isLoading: boolean = false;
   item = {
    //icon: 'search-outline',
    //image: 'assets/imgs/sad.png',
    color: 'light',
    title: 'No results found',
    // subTitle: 'No results found'
  };

  constructor(private apiService: RestApiService, private router: Router,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private featuresService: featuresService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    //private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    //private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) {
    addIcons({businessOutline,searchOutline,downloadOutline,calendarOutline,locationOutline,addCircleOutline,receiptOutline,personCircleOutline,cubeOutline,pieChartOutline,wallet});
   }

 async ngOnInit() {
  this.isLoading = true;
    oGbThis=this;
    const lsValue = await this.oLocalStorageService.getStorage('UserDataEntity');
    if (lsValue) {
      const oUserDataEntity = JSON.parse(lsValue);
      this.Username = oUserDataEntity.LoginId || '';
     this.usercode = oUserDataEntity.UserCode || '';
      oGbThis.LoginBranch = {
        Code: oUserDataEntity.BranchCode || '',
        Text: oUserDataEntity.BranchName || ''
      };
    }
    const today = new Date().toISOString().split('T')[0];
    this.fromDate = today;
    this.toDate = today;

    oGbThis.getData(); 
    this.isLoading = false;
  }
  onStartDateChange(event: any) {
    this.fromDate = event.detail.value as string || '';
    //this.fromDateModal?.dismiss(); // Safely close the modal after date selection
  }

  onEndDateChange(event: any) {
    this.toDate = event.detail.value as string || '';
   // this.toDateModal?.dismiss(); // Safely close the modal after date selection
  }

  async getData(): Promise<void> {
    this.oData = []; 
    this.recordCount = 0;
    this.isLoading = true;
    let sContext = 'executesp',     
      oInputParms: any = {
        "fromdt": this.fromDate,
        "todt": this.toDate,
        "custcd": this.usercode,
        // "fromdt":"2023-11-01",
        // "todt": "2023-11-10",
        //"custcd":"P001080"
      },

      oDataInPackets: any = { 
        "ProcedureName":"GetBookingReport",
        "Parms": JSON.stringify(oInputParms),
       };

       this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
      if (oApiResponse.Result==1){
      console.log("Report Data",oApiResponse.oDataOutPackets.Result1);
      this.oData = oApiResponse.oDataOutPackets.Result1;
      this.recordCount = this.oData.length;
      // this.total_billamt = this.oData.reduce((sum, record) => {
       
      //   return sum + (record.total_billamt || 0); 
      // }, 0);
      this.isLoading = false;
      }
      else{
        this.isLoading = false;
        console.error("Error",oApiResponse.ErrorMsg);
        alert(oApiResponse.ErrorMsg);
      }
      
    });

  }

  download() {
    this.featuresService.exportExcel(this.oData, 'BookingReport');
   
  }
  navigateToTracking(dockno: string) {
    this.router.navigate(['/domain/tracking'], { queryParams: { docNo: dockno } });
  }
}
