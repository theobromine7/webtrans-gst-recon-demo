import { Component, OnInit, AfterViewInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, NavigationEnd , RouterModule } from '@angular/router';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon,
   IonButtons, IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, 
   IonModal, IonList, IonText, IonImg, IonSelectOption, IonSelect } from '@ionic/angular';
import { RestApiService } from 'src/services/api.service';
import { arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline, pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add } from 'ionicons/icons';

import { addIcons } from 'ionicons';
import { ObjectReference } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { featuresService } from 'src/framework/core/features.service';

const sGbComponentId = 'LGT_ACTIVITY';
let oGbThis: any = null;
let sGbEntityRowId:string = '';
@Component({
  selector: 'app-activity',
  templateUrl: './activity.page.html',
  styleUrls: ['./activity.page.scss'],
  standalone: true,
  imports: [ IonSelect, IonSelectOption,IonText,IonIcon, IonList, RouterModule, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonButton, IonContent, IonHeader, IonTitle, IonDatetimeButton, IonDatetime,
    IonModal, IonToolbar, CommonModule, FormsModule]
})
export class ActivityPage implements OnInit {
  record: any;
  selectedRecord: any = null;
  isEditModalOpen: boolean = false;
  isActivityEdit: boolean = false;
  isEnabled: boolean = false;
  isLoading: boolean = false;
  Username: string = '';
  LoginBranch: ObjectReference | null = null;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false); 
  
   /* Each page will have these 3 data by sure just change  to 'o<componentid>DataEntity' */
   oActivityDataEntity: any = {};
   oAppVariables: any = {}; 
   oAppDataLists: any = {};
  
   // Class properties to hold filtered suggestions
   filteredSalesPersons: ObjectReference[] = [];
   filteredOrganizations: ObjectReference[] = [];

  constructor(private featuresService: featuresService,private apiService: RestApiService,private oActivatedRoute: ActivatedRoute, private router: Router,private oLocalStorageService: LocalStorageService) {
    addIcons({businessOutline,calendarOutline,add,heart,cubeOutline,pieChartOutline,calendar,searchOutline,downloadOutline,addCircleOutline,locationOutline,receiptOutline,personCircleOutline,wallet});
  }
 

editmode(record: any) {
 
  this.router.navigate(['/domain/leadactivitydetails'], { queryParams:
    { EntityRowId: record.RowId },
    queryParamsHandling :null}
  );
  }
 
validateNumber(event: KeyboardEvent) {
  const charCode = event.charCode;
  // Only allow numeric input (0-9)
  if (charCode < 48 || charCode > 57) {
      event.preventDefault();
  }
}
  
onVisitDateChange(event: any) {
   
  this.oActivityDataEntity.VisitDate = event.detail.value;
  const selectedDate = new Date(event.detail.value);
  const today = new Date();
  today.setHours(0, 0, 0, 0); // Set today's date to midnight for comparison

  // Check if the selected date is in the future
  if (selectedDate > today) {
    alert("VisitDate cannot be a future date."); // Alert for invalid date
    this.oActivityDataEntity.VisitDate = null; // Reset the date or set it to a valid value
  } else {
    this.oActivityDataEntity.VisitDate = selectedDate; // Set the valid date
  }
}


// Handle selection of a suggestion
selectSuggestion(suggestion: ObjectReference, field: string) {
  if (field === 'SalesPerson') {
    oGbThis.oActivityDataEntity.Salesperson_Code=suggestion.Code
    oGbThis.oActivityDataEntity.Salesperson_Text=suggestion.Text
    oGbThis.filteredSalesPersons = [];
  }
  if (field === 'Organization') {
    oGbThis.oActivityDataEntity.Organization_Code=suggestion.Code
    oGbThis.oActivityDataEntity.Organization_Text=suggestion.Text
    oGbThis.filteredOrganizations = [];
  }
}

// General method to handle input changes
onInputChange(event: any, callType: string,fieldType: string) {
  const input = event.target.value.toLowerCase();

  

  if (input && input.trim().length >= 3) {
    const sContext = 'GetAppDropdownVal';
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
          //oGbThis.getAddressForSalesperson(suggestions);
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
  async ngOnInit() {
    oGbThis = this;
    oGbThis.isLoading= true;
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
       // console.log('Entity Row ID:', sGbEntityRowId);
      });
     
     oGbThis.getAvtivityEntryPageData();
     oGbThis.isLoading= false;
  }


  getAvtivityEntryPageData(): void {        
    let lReadyToCallApi = false, sContext = 'getActivityEntryPageData';
    let oDataInPackets:any = { 
            "AppVariableNames":"",
            "AppListRefNames": "LEAD_OPS_STATUS,LEAD_SERVICES,LEAD_BUSSINESS_VERTICLE,LEAD_VISIT_TYPE",
            "EntityRowId": sGbEntityRowId
          };
          //this.featuresService.showLoading();
          this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
    //oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
     // this.featuresService.hideLoading();
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.sDebugInfo = JSON.stringify(oGbThis.oAppVariables);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oActivityDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log('DataOutPackets',oGbThis.oActivityDataEntity)
      oGbThis.oActivityDataEntity.VisitDate = new Date().toISOString();
        const currentDate = new Date(oGbThis.oActivityDataEntity.VisitDate);
       oGbThis.oActivityDataEntity.VisitTime = currentDate.toTimeString().slice(0, 5); 
      if (sGbEntityRowId && sGbEntityRowId.length>0) {
        this.isEnabled = false; // Enable if condition is met
      } else {
        this.isEnabled = true; // Disable otherwise
      }
    })
  }

  ngAfterViewInit() {
   
  }

  
  limitInputLength(event: any): void {
    const input = event.target.value;
    const maxLength = 12;
  
    if (input.length > maxLength) {
      event.target.value = input.slice(0, maxLength);
    }
  }

 
  async onActivitySubmit(form: any): Promise<void> { 
   
    try {

      oGbThis.isLoading= true;
      const isValid = await this.IsValid(oGbThis.oActivityDataEntity);
     
      if (isValid) {
        if (oGbThis.oActivityDataEntity.DataState.DBAction >= 1)
        {
         oGbThis.oActivityDataEntity.DataState.DBAction = 2;
        }
        this.oActivityDataEntity.Salesperson_Code =  oGbThis.UserCode
        // Perform your form submission here
        let sUserActivityEntityGraph: string = JSON.stringify(oGbThis.oActivityDataEntity),
          
        oDataInPackets: any = { "saveEntityGraph": sUserActivityEntityGraph },
            oDataSaveInfo: any = {},
            sContext = "saveEntityGraph";
            oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
            console.log('API Response:', oApiResponse);
          if (oApiResponse.Result>0) {
            oGbThis.isLoading= false;
           // alert('Record Saved Sucessfully...');
            if (oApiResponse && oApiResponse.DataOutPackets.StatusMsg) {
              this.featuresService.presentSuccessToast(oApiResponse.DataOutPackets.StatusMsg, 'long', 'bottom');
              alert(oApiResponse.DataOutPackets.StatusMsg);
            } else {
              alert(oApiResponse.ErrorMsg);
              this.featuresService.presentErrorToast(oApiResponse.ErrorMsg, 'long', 'center');
            }
            oGbThis.oSchedularDataEntity={};
            oGbThis.router.navigate(['/domain/home']);
          } else {
            oGbThis.isLoading= false;
            alert(oApiResponse.ErrorMsg);
            this.featuresService.presentErrorToast(oApiResponse.ErrorMsg, 'long', 'center'); 
          }
          
        });
      }
      
    } catch (error) {
      oGbThis.isLoading=false;
      alert('An unexpected error occurred. Please try again later.');
    }
  }
  async IsValid(form: any): Promise<boolean> {
   
    if (!oGbThis.oActivityDataEntity?.Organization_Code) {
      alert('Please select Organization.');
      return false; // Exit early
    }
    else if (!oGbThis.oActivityDataEntity?.ContactMobileNumber) {
      alert('Please Enter MobileNumber.');
      return false; // Exit early
    }
    else if (oGbThis.oActivityDataEntity.ContactMobileNumber.length < 10) {
      alert('Mobile Number must be at least 10 digits.');
      return false; // Exit early if mobile number is less than 10 digits
    }
    else if (!oGbThis.oActivityDataEntity?.VisitDate) {
      alert('Please select Visit Date.');
      return false;
    }
    // Validate Creation Date
    const selectedDate = new Date(oGbThis.oActivityDataEntity?.VisitDate);
    const today = new Date();
    today.setHours(0, 0, 0, 0); // Set today's date to midnight for comparison
    selectedDate.setHours(0, 0, 0, 0);
  
    if (selectedDate > today) {
      alert('Visit Date cannot be a future date.');
      return false; // Exit early
    }
    else if (!oGbThis.oActivityDataEntity?.VisitPurpose) {
      alert('Please select Nature Of Visit.');
      return false; // Exit early
    }
    else if (!oGbThis.oActivityDataEntity?.ContactPersonName) {
      alert('Please Enter Contact Person.');
      return false; // Exit early
    }
    else if (!oGbThis.oActivityDataEntity?.ContactDesignation) {
      alert('Please Enter Designation.');
      return false; // Exit early
    }
    else if (!oGbThis.oActivityDataEntity?.ContactEmail) {
      alert('Please Enter Email.');
      return false; // Exit early
    }
    else if (!oGbThis.oActivityDataEntity?.VisitExpenses) {
      alert('Please Enter Expenses.');
      return false; // Exit early
    }
    // If all checks pass, resolve with true
    return true;
  }

}

