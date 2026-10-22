import { Component, OnInit,ViewChild , Renderer2 } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import {IonRow, IonHeader, IonModal, IonCol, IonCard, IonCardContent, IonCardTitle, IonIcon, IonDatetime, IonDatetimeButton, IonContent, IonTitle, IonBackButton, IonToolbar, IonButtons, IonSpinner, IonItem, IonList } from '@ionic/angular';
import { ActivatedRoute, Router } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { addIcons } from 'ionicons';
import { arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline, pieChartOutline, qrCodeOutline, wallet, searchOutline, downloadOutline } from 'ionicons/icons';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { featuresService } from 'src/framework/core/features.service';
import { ObjectReference } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";



let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
@Component({
  selector: 'app-billingreport',
  templateUrl: './billingreport.page.html',
  styleUrls: ['./billingreport.page.scss'],
  standalone: true,
  imports: [IonButtons, IonToolbar, IonBackButton, IonTitle, IonContent, IonDatetimeButton, IonDatetime, IonIcon, IonCardTitle, IonCardContent, IonCard, IonCol, IonModal, IonHeader, CommonModule, FormsModule, IonRow, ComponentsModule]
})
export class BillingreportPage implements OnInit {
  LoginBranch: ObjectReference | null = null;
  Username: string = '';
  usercode : string ='';
  oData: any[] = [];
  fromDate: string = ''; 
  toDate: string = '';   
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

  //  @ViewChild('fromDateModal') fromDateModal?: IonModal; // Made optional
  // @ViewChild('toDateModal') toDateModal?: IonModal; // Made optional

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
    addIcons({businessOutline,searchOutline,downloadOutline,calendarOutline,});
   }
   
  async ngOnInit() {
    this.isLoading = true;
    //setTimeout(async () => {
    oGbThis=this;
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
    const today = new Date().toISOString().split('T')[0];
    this.fromDate = today;
    this.toDate = today;
    
    oGbThis.getData(); 
    this.isLoading = false;
  //}, 3000);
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
   // setTimeout(async () => {
    this.oData = []; 
    this.recordCount = 0;
    this.total_billamt = 0;
   this.isLoading = true;
    let  sContext = 'executesp',
      oInputParms: any = {
        "fromdt": this.fromDate,
        "todt": this.toDate,
        "custcd": this.usercode,
        // "fromdt":"2023-11-01",
        // "todt": "2023-11-10",
        //"custcd":"G598001"
      },
      oDataInPackets: any = { 
        "ProcedureName":"GetBillDetails",
        "Parms": JSON.stringify(oInputParms),
       };
       this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
      if (oApiResponse.Result==1){

      console.log("Report Data",oApiResponse.oDataOutPackets.Result1);
      this.oData = oApiResponse.oDataOutPackets.Result1;
      this.recordCount = this.oData.length;
      this.total_billamt = this.oData.reduce((sum, record) => {
       
        return sum + (record.Bill_Amount || 0); 
      }, 0);
      this.isLoading = false;
      }
      else{
        this.isLoading = false;
        console.error("Error",oApiResponse.ErrorMsg);
      }
   
    //      oGbThis.nNoOfGdmEntriedLoaded = oGbThis.oStockList.length;
    });
    // }, 3000);
  }

  download() {
    // Call the Excel export function
      this.featuresService.exportExcel(this.oData, 'BillingReport');
   
  }
}


