import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonInput, IonItem, IonCol, IonButton, IonRow, IonCardContent, IonCard, IonButtons, IonBackButton, IonList, IonLabel, IonDatetimeButton, IonModal, IonDatetime, IonIcon } from '@ionic/angular';
import { ObjectReference } from 'src/framework/core/core-models';
import { RestApiService } from 'src/services/api.service';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { add, addCircleOutline, businessOutline, calendar, calendarOutline, cubeOutline, downloadOutline, heart, locationOutline, personCircleOutline, pieChartOutline, receiptOutline, searchOutline } from 'ionicons/icons';
import { addIcons } from 'ionicons';
import { featuresService } from 'src/framework/core/features.service';
const sGbComponentId = 'LGT_SCHEDULAR';
let oGbThis: any = null;
let sGbEntityRowId:string = '';
@Component({
  selector: 'app-schedular',
  templateUrl: './schedular.page.html',
  styleUrls: ['./schedular.page.scss'],
  standalone: true,
  imports: [IonIcon, IonDatetime, IonModal, IonDatetimeButton, IonLabel, IonList, IonBackButton, IonButtons, IonCard, IonCardContent, IonButton, IonItem, IonInput, IonContent, IonHeader, IonTitle, IonToolbar, CommonModule, FormsModule]
})
export class SchedularPage implements OnInit {
  oSchedularDataEntity: any = {};
  Username: string = '';
  LoginBranch: ObjectReference | null = null;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false); 
  isLoading: boolean = false; 
  constructor(private featuresService: featuresService,private apiService: RestApiService,private oActivatedRoute: ActivatedRoute, private router: Router,private oLocalStorageService: LocalStorageService) {
    addIcons({businessOutline,calendarOutline,add,heart,cubeOutline,pieChartOutline,calendar,searchOutline,downloadOutline,addCircleOutline,locationOutline,receiptOutline,personCircleOutline});
  }
  filteredSalesPersons: ObjectReference[] = [];
  filteredOrganizations: ObjectReference[] = [];

  async ngOnInit() {

    oGbThis = this;
    this.isLoading = true;
      const lsValue = await this.oLocalStorageService.getStorage('UserDataEntity');
      if (lsValue) {
        const oUserDataEntity = JSON.parse(lsValue);
        oGbThis.UserCode = oUserDataEntity.UserCode || '';
        oGbThis.Username = oUserDataEntity.LoginId || '';
        oGbThis.LoginBranch = {
          Code: oUserDataEntity.BranchCode || '',
          Text: oUserDataEntity.BranchName || ''
        };
       
      }
     
      this.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
        sGbEntityRowId = params['EntityRowId'];
       
      }); 
     
     oGbThis.getScheduleEntryPageData();
     this.isLoading = false;
  }
  onInputChange(event: any, callType: string,fieldType: string) {
    const input = event.target.value.toLowerCase();
    if (input && input.trim().length >= 3) {
      const sContext = 'GetPageDropdownLists';
      const searchParams = {
        "sUmbrellaSearchText": input,
        "CallType": callType // Pass the CallType dynamically
      };
      const oDataInPackets: any = { "ListSearchParms": JSON.stringify(searchParams) };
      this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
  
        if (oApiResponse && oApiResponse.DataOutPackets && oApiResponse.DataOutPackets.ViewList) {
          const suggestions = JSON.parse(oApiResponse.DataOutPackets.ViewList) as ObjectReference[];
          
          // Set the appropriate filtered list based on CallType
          if (fieldType === 'SalesPerson') {
            oGbThis.filteredSalesPersons = suggestions;
          } 
          if (fieldType === 'Organization') {
            oGbThis.filteredOrganizations = suggestions;
          } 
         
        } else {
         
          oGbThis.clearFilteredLists(callType); // Clear appropriate filtered list if no data
        }
      });
    } else {
      oGbThis.clearFilteredLists(callType); // Clear appropriate filtered list if input is less than 3 characters
    }
  }

  // Clear filtered lists based on CallType
clearFilteredLists(fieldType: string) {
  if (fieldType === 'SalesPerson') {
    oGbThis.filteredSalesPersons = [];
  } 
  if (fieldType === 'Organization') {
    oGbThis.filteredOrganizations = [];
  } 
  
}

// Handle selection of a suggestion
selectSuggestion(suggestion: ObjectReference, field: string) {
  if (field === 'SalesPerson') {
    oGbThis.oSchedularDataEntity.Salesperson_Code=suggestion.Code
    oGbThis.oSchedularDataEntity.Salesperson_Text=suggestion.Text
    oGbThis.filteredSalesPersons = [];
  }
  if (field === 'Organization') {
    oGbThis.oSchedularDataEntity.Organization_Code=suggestion.Code
    oGbThis.oSchedularDataEntity.Organization_Text=suggestion.Text
    oGbThis.filteredOrganizations = [];
  }
 
}
getScheduleEntryPageData(): void {  
    this.isLoading = true;      
    let lReadyToCallApi = false, sContext = 'getSchedularEntryPageData';
    let oDataInPackets:any = { 
            "AppVariableNames":"",
            "AppListRefNames": "",
            "EntityRowId": sGbEntityRowId
          };
         
    oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
    oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.sDebugInfo = JSON.stringify(oGbThis.oAppVariables);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oSchedularDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      
      console.log('DataEntity',oGbThis.oSchedularDataEntity)
      if (sGbEntityRowId && sGbEntityRowId.length>0) {
        // const scheduleDate = oGbThis.oSchedularDataEntity.ScheduleDate 
        // ? new Date(oGbThis.oSchedularDataEntity.ScheduleDate).toISOString().split('T')[0] 
        // : new Date().toISOString().split('T')[0]; 
        const scheduleDate = oGbThis.oSchedularDataEntity.ScheduleDate 
        ? oGbThis.oSchedularDataEntity.ScheduleDate.split('T')[0] 
        : new Date().toISOString().split('T')[0]; 
    
    // Ensure the time is valid, defaulting to '00:00' if invalid
    const scheduleTime = oGbThis.oSchedularDataEntity.ScheduleTime || '00:00'; 

    // Combine date and time with null checks handled
    oGbThis.oSchedularDataEntity.ScheduleDate = `${scheduleDate}T${scheduleTime}:00`;
      } else{
        const currentDate = new Date();
       const scheduleDate = currentDate.toISOString().split('T')[0];
       oGbThis.oSchedularDataEntity.ScheduleTime= currentDate.toTimeString().slice(0, 5); 
       oGbThis.oSchedularDataEntity.ScheduleDate = `${scheduleDate}T${ oGbThis.oSchedularDataEntity.ScheduleTime}:00`;
      }
      
    })
    this.isLoading = false;
  }

  

  isValid(form: any): boolean {
    return form.valid;
  }
  

  onScheduleDateChange(event: any) {
    this.oSchedularDataEntity.ScheduleDate= event.detail.value;
    const selectedDate = new Date(event.detail.value);
    this.oSchedularDataEntity.ScheduleDate = selectedDate; 
    this.oSchedularDataEntity.ScheduleTime =selectedDate.toTimeString().slice(0, 5);; 
  }
  
  async IsValid(form: any): Promise<boolean> {
    // Pre-validation checks
    if (!this.oSchedularDataEntity.Organization_Code) {
      alert('Please Enter Organization.');
      return false; // Exit early
    }
     if (!this.oSchedularDataEntity.ScheduleDate) {
      alert('Please Enter ScheduleDate.');
      return false; // Exit early
    }
    if (!this.oSchedularDataEntity.Remarks) {
      alert('Please Enter Remarks.');
      return false; // Exit early
    }
    
    // If all checks pass, resolve with true
    return true;
  }
  
  async onSubmit(form: any): Promise<void> {
    try {
      this.isLoading = true;
      oGbThis.oSchedularDataEntity.Salesperson_Code=oGbThis.UserCode
      oGbThis.oSchedularDataEntity.Salesperson_Text=oGbThis.Username 
      const isValid = await this.IsValid(oGbThis.oSchedularDataEntity);
      if (isValid) {
       
        if (oGbThis.oSchedularDataEntity.DataState.DBAction >= 1)
        {
         oGbThis.oSchedularDataEntity.DataState.DBAction = 2;
        }
        // Perform your form submission here
        let sUserEntryLrEntityGraph: string = JSON.stringify(oGbThis.oSchedularDataEntity),
          
        oDataInPackets: any = { "saveEntityGraph": sUserEntryLrEntityGraph },
            oDataSaveInfo: any = {},
            sContext = "saveEntityGraph";
            oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
          console.log('API Response:', oApiResponse);
          if (oApiResponse.Result>0) {
            this.isLoading = false;
           // alert('Record Saved Sucessfully...');
            if (oApiResponse && oApiResponse.DataOutPackets.StatusMsg) {
              this.featuresService.presentSuccessToast(oApiResponse.DataOutPackets.StatusMsg, 'long', 'bottom');
            } else {
              this.featuresService.presentErrorToast(oApiResponse.ErrorMsg || 'Unknown error occurred.', 'long', 'center');
              this.isLoading=false;
            }
            oGbThis.oSchedularDataEntity={};
            oGbThis.router.navigate(['/domain/home']);
          } else {
            this.featuresService.presentErrorToast(oApiResponse.ErrorMsg , 'long', 'center');
            this.isLoading = false;
          }
          
        });
      } 
      
    } catch (error) {
      this.isLoading = false;
      alert('An unexpected error occurred. Please try again later.');
    }
  }
}
