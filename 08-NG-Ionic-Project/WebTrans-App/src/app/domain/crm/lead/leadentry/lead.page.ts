import { Component, OnInit, AfterViewInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, NavigationEnd , RouterModule } from '@angular/router';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons,
   IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList, 
   IonText, IonImg ,IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment } from '@ionic/angular';
import { RestApiService } from 'src/services/api.service';
import { arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
   pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
   cloudUploadOutline, addOutline, call, settings } from 'ionicons/icons';

import { addIcons } from 'ionicons';
import { ObjectReference } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { featuresService } from 'src/framework/core/features.service';
import { FileViewerModalComponent } from 'src/app/components/filedisplaypage/file-viewer-modal.component';


const sGbComponentId = 'LGT_LEAD';
let oGbThis: any = null;
let sGbEntityRowId:string = '';

@Component({
  selector: 'app-lead',
  templateUrl: './lead.page.html',
  styleUrls: ['./lead.page.scss'],
  standalone: true,
  providers: [ModalController],
  imports: [IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon,
    IonButton, IonContent, IonHeader, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule]
})

export class LeadPage implements OnInit {
  selectedRecord: any = null;
  attachedFiles: { name: string; content: string }[] = []; 
  isEditModalOpen: boolean = false;
  isActivityEdit: boolean = false;
  record: any;
  SelectedLeadProspectrecord: any= null;
  isEnabled: boolean = false;
  isModalVisible: boolean = false;
  Username: string = '';
  LoginBranch: ObjectReference | null = null;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false); 
  isLoading: boolean = false;
  oLeadDataEntity: any = {};
  oLeadActivityEntity: any = {}; 
  oLeadOrgnizationEntity: any = {}; 
  showAttachments: boolean = false;
  oAppVariables: any = {}; 
  oAppDataLists: any = {};
  selectedTab: string = '';
  isOrganizationModalVisible = false;
   
  constructor(private modalController: ModalController,private featuresService: featuresService,private apiService: RestApiService,private oActivatedRoute: ActivatedRoute, private router: Router,private oLocalStorageService: LocalStorageService) {
    addIcons({businessOutline,addCircleOutline,call,settings,cloudUploadOutline,trashOutline,addOutline,add,attach,calendarOutline,heart,cubeOutline,pieChartOutline,calendar,searchOutline,downloadOutline,locationOutline,receiptOutline,personCircleOutline,wallet});
  }
  selectedBusinessVerticals: string[] = [];
  // Class properties to hold filtered suggestions
  filteredSalesPersons: ObjectReference[] = [];
  filteredOrganizations: ObjectReference[] = [];

  // General method to handle input changes
  onInputChange(event: any, callType: string,fieldType: string) {
  const input = event.target.value.toLowerCase();
  if (input && input.trim().length >= 3) {
    const sContext = 'GetPageDropdownLists';
    const searchParams = {
      "sUmbrellaSearchText": input,
      "CallType": callType // Pass the CallType dynamically
    };
    const oDataInPackets: any = { "ListSearchParms": JSON.stringify(searchParams) };
    oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
      console.log('API Response:', oApiResponse);

      if (oApiResponse && oApiResponse.DataOutPackets && oApiResponse.DataOutPackets.ViewList) {
        const suggestions = JSON.parse(oApiResponse.DataOutPackets.ViewList) as ObjectReference[];
        
        // Set the appropriate filtered list based on CallType
        if (fieldType === 'SalesPerson') {
          oGbThis.filteredSalesPersons = suggestions;
          
        } 
        if (fieldType === 'Organization') {
          oGbThis.filteredOrganizations = suggestions;
          oGbThis.getAddressForOrganization(suggestions);
        } 
       
      } else {
       
        oGbThis.clearFilteredLists(callType); // Clear appropriate filtered list if no data
      }
    });
  } else {
    oGbThis.clearFilteredLists(callType); // Clear appropriate filtered list if input is less than 3 characters
  }
  }
  getAddressForOrganization(filteredOrganizations: ObjectReference[]): void {
    if (!filteredOrganizations || filteredOrganizations.length === 0) {
     // console.error('No salesperson data provided');
      return;
    }
  
    const sContext = 'GetPageDropdownLists';
    const searchParams = {
      "sUmbrellaSearchText": filteredOrganizations[0].Code, 
      "CallType": 'GetOrganizationAddress'
    };
    const oDataInPackets: any = { "ListSearchParms": JSON.stringify(searchParams) };
  
    // this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe(
    //   (oApiResponse: any) => {
      this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
        if (
          oApiResponse &&
          oApiResponse.DataOutPackets &&
          oApiResponse.DataOutPackets.ViewList
        ) {
          try {
            const OrgDetails = JSON.parse(oApiResponse.DataOutPackets.ViewList);
            if (OrgDetails && OrgDetails.length > 0) {
              // Assuming the address is a property in the first item
              this.oLeadDataEntity.leadMaster.ContactAddress = OrgDetails[0].Text || '';
              this.oLeadDataEntity.leadMaster.City = OrgDetails[0].Code || '';
              this.oLeadDataEntity.leadMaster.TypeOfCompany = OrgDetails[0].RefCode || '';
              this.oLeadDataEntity.leadMaster.TypeOfCompany_Text = OrgDetails[0].RefText || '';
            } else {
              console.warn('No address found for the orgnization');
              this.oLeadDataEntity.leadMaster.ContactAddress = '';
              this.oLeadDataEntity.leadMaster.City = '';
              this.oLeadDataEntity.leadMaster.TypeOfCompany ='';
              this.oLeadDataEntity.leadMaster.TypeOfCompany_Text ='';
            }
          } catch (error) {
            console.error('Error parsing salesperson details:', error);
            this.oLeadDataEntity.leadMaster.ContactAddress= '';
            this.oLeadDataEntity.leadMaster.City = '';
            this.oLeadDataEntity.leadMaster.TypeOfCompany ='';
            this.oLeadDataEntity.leadMaster.TypeOfCompany_Text ='';
          }
        } else {
          console.warn('Invalid API response format');
          this.oLeadDataEntity.leadMaster.ContactAddress = '';
          this.oLeadDataEntity.leadMaster.City = '';
          this.oLeadDataEntity.leadMaster.TypeOfCompany ='';
          this.oLeadDataEntity.leadMaster.TypeOfCompany_Text ='';
        }
      },
      // (error) => {
      //   console.error('API call failed:', error);
      //   this.oLeadDataEntity.leadMaster.ContactAddress = '';
      //   this.oLeadDataEntity.leadMaster.City = '';
      //   this.oLeadDataEntity.leadMaster.TypeOfCompany ='';
      //   this.oLeadDataEntity.leadMaster.TypeOfCompany_Text ='';
      // }
    );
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
    oGbThis.oLeadDataEntity.leadMaster.Salesperson_Code=suggestion.Code
    oGbThis.oLeadDataEntity.leadMaster.Salesperson_Text=suggestion.Text
    oGbThis.filteredSalesPersons = [];
  }
  if (field === 'Organization') {
    oGbThis.oLeadDataEntity.leadMaster.Organization_Code=suggestion.Code
    oGbThis.oLeadDataEntity.leadMaster.Organization_Text=suggestion.Text
    oGbThis.filteredOrganizations = [];
  }
 
  }
  onEditRecord(record: any): void {
    oGbThis.selectedRecord = { ...record }; 
    if (oGbThis.selectedRecord.VisitDate) {
      oGbThis.selectedRecord.VisitDate = new Date(oGbThis.selectedRecord.VisitDate).toISOString();
    }
    oGbThis.isActivityEdit = true;
    oGbThis.isModalVisible=true;
    oGbThis.oLeadActivityEntity=oGbThis.selectedRecord 
    if(record.RowId>0)
    {
      oGbThis.oLeadActivityEntity.DataState.DBAction= 2
    }
  }
  // Method to close the edit modal
  closeEditModal(): void {
    oGbThis.isModalVisible=false;
    oGbThis.selectedRecord = null; 
  }
  openModal() {
    oGbThis.isModalVisible = true;
    oGbThis.isActivityEdit = false;
    oGbThis.isEnabled = false;
    oGbThis.oLeadActivityEntity = {
      VisitDate: new Date().toISOString(),
      VisitTime: new Date().toTimeString().slice(0, 5),
      DataState: { DBAction: 0 }, // Default state
    };
  }
  closeModal() {
    oGbThis.isModalVisible = false;
  }
  validateNumber(event: KeyboardEvent) {
    const charCode = event.charCode;
    // Only allow numeric input (0-9)
    if (charCode < 48 || charCode > 57) {
        event.preventDefault();
    }
  }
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
       // console.log('Entity Row ID:', sGbEntityRowId);
      }); 
     
     oGbThis.getLeadEntryPageData();
     this.isLoading = false;
  }
  getLeadEntryPageData(): void {  
    this.isLoading = true;      
    let lReadyToCallApi = false, sContext = 'getLeadEntryPageData';
    let oDataInPackets:any = { 
            "AppVariableNames":"",
            "AppListRefNames": "LEAD_OPS_STATUS,LEAD_SERVICES,LEAD_BUSSINESS_VERTICLE,LEAD_VISIT_TYPE,TYPE_OF_COMPANY,LEAD_SOURCE",
            "EntityRowId": sGbEntityRowId
          };
         
    oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
    oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
     
      oGbThis.oLeadActivityEntity = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oLeadOrgnizationEntity = JSON.parse(oApiResponse.DataOutPackets["OrganizationEmptyRecord"]);
      oGbThis.sDebugInfo = JSON.stringify(oGbThis.oAppVariables);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oLeadDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      
      if (sGbEntityRowId && sGbEntityRowId.length>0) {
       
        if(oApiResponse?.DataOutPackets?.["Files"] != 'No Folder or Files Found')
        { const files = JSON.parse(oApiResponse?.DataOutPackets?.["Files"]);
            // Map files to attachedFiles
            this.attachedFiles = files.map((file: any) => ({
              name: file.FName,
              content: file.Bytes
          }));
        }
      }

      if (!oGbThis.oLeadDataEntity.activityDetails) {
        oGbThis.oLeadDataEntity.activityDetails = [];  
      }
      
      if (sGbEntityRowId && sGbEntityRowId.length>0) {
        const businessVerticals =oGbThis.oLeadDataEntity?.leadMaster?.BusinessVertical;
        if (businessVerticals && businessVerticals.length > 0) {
          oGbThis.selectedBusinessVerticals = businessVerticals.split(','); 
        } else {
          oGbThis.selectedBusinessVerticals = []; 
        }
      } else{
        oGbThis.oLeadDataEntity.leadMaster.LeadDate = new Date().toISOString();
        oGbThis.oLeadDataEntity.leadMaster.ExpectedClosureDate = new Date().toISOString();
        oGbThis.oLeadActivityEntity.VisitDate = new Date().toISOString();
        const currentDate = new Date(oGbThis.oLeadActivityEntity.VisitDate);
       oGbThis.oLeadActivityEntity.VisitTime = currentDate.toTimeString().slice(0, 5); // HH:mm
      }
      if (sGbEntityRowId && sGbEntityRowId.length>0) {
        this.isEnabled = false; // Enable if condition is met
      } else {
        this.isEnabled = true; 
        this.oLeadDataEntity.leadMaster.Status = this.oAppDataLists.LEAD_OPS_STATUS.find(
          (status:any) => status.Text === 'Un-tapped')?.Code;
      }
    
    })
    this.isLoading = false;
  }
  ngAfterViewInit() {
  }
  isValid(form: any): boolean {
    return form.valid;
  }
  onDateChange(event: any, fieldName: string): void {
    const selectedDate = new Date(event.detail.value);
    selectedDate.setHours(0, 0, 0, 0); // Normalize selected date to midnight
    const today = new Date();
    today.setHours(0, 0, 0, 0); // Normalize today's date to midnight
  
    if (fieldName === 'ExpectedClosureDate') {
      if ((!sGbEntityRowId || sGbEntityRowId.length === 0) && selectedDate < today) {
        // Validation: If no row ID and selected date is in the past
        alert('Expected Closure Date should not be less than today.');
        this.oLeadDataEntity.leadMaster[fieldName] = null; // Reset the date
        return;
      }
    } else if (selectedDate > today) {
      // Generic validation for other fields
      const alertMessage = `${fieldName} cannot be a future date.`;
      alert(alertMessage); // Show alert for invalid future date
      this.oLeadDataEntity.leadMaster[fieldName] = null; // Reset the date
      return;
    }
  
    // If validation passes, set the valid date
    this.oLeadDataEntity.leadMaster[fieldName] = selectedDate;
  }
  onVisitDateChange(event: any) {
   
    this.oLeadActivityEntity.VisitDate = event.detail.value;
    const selectedDate = new Date(event.detail.value);
    const today = new Date();
    today.setHours(0, 0, 0, 0); // Set today's date to midnight for comparison

    // Check if the selected date is in the future
    if (selectedDate > today) {
      alert("VisitDate cannot be a future date."); // Alert for invalid date
      this.oLeadActivityEntity.VisitDate = null; // Reset the date or set it to a valid value
    } else {
      this.oLeadActivityEntity.VisitDate = selectedDate; // Set the valid date
    }
  }
  limitInputLength(event: any): void {
    const input = event.target.value;
    const maxLength = 12;
  
    if (input.length > maxLength) {
      event.target.value = input.slice(0, maxLength);
    }
  }
  async onSubmit(form: any) {
    this.isLoading = true;
    console.log('LeadForm submitted:', oGbThis.oLeadDataEntity);
    oGbThis.oLeadDataEntity.leadMaster.Salesperson_Code=oGbThis.UserCode
    oGbThis.oLeadDataEntity.leadMaster.Salesperson_Text=oGbThis.Username
    // Call IsValid and wait for its result
    const isValid = await this.IsLeadValid(oGbThis.oLeadDataEntity.leadMaster);
    if (isValid) {
      oGbThis.oLeadDataEntity.activityDetails.forEach((activity: any) => {
        activity.LeadNumber = oGbThis.oLeadDataEntity?.leadMaster?.LeadNumber;
      });
      if (oGbThis.oLeadDataEntity.leadMaster.DataState.DBAction >= 1)
      {
       oGbThis.oLeadDataEntity.leadMaster.DataState.DBAction = 2;
      }
      // Perform your form submission here
      let sUserEntryLrEntityGraph: string = JSON.stringify(oGbThis.oLeadDataEntity),
        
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
          oGbThis.oLeadDataEntity={};
          oGbThis.router.navigate(['/domain/home']);
        } else {
          alert(oApiResponse.ErrorMsg);
          this.isLoading = false;
        }
        
      });
    } 
  }
  async IsLeadValid(form: any): Promise<boolean> {
    console.log('Validating Lead:', oGbThis.oLeadDataEntity.leadMaster);
  
    // Pre-validation checks
    // if (!oGbThis.oLeadDataEntity?.leadMaster.LeadNumber) {
    //   alert('LeadNumber is missing or invalid.');
    //   return false;
    // }
    // else 
    if (!oGbThis.oLeadDataEntity?.leadMaster.LeadDate) {
      alert('Please Enter Lead Date.');
      return false;
    }
    // Validate Creation Date
    const selectedDate = new Date(oGbThis.oLeadDataEntity?.leadMaster.LeadDate);
    const today = new Date();
    today.setHours(0, 0, 0, 0); // Set today's date to midnight for comparison
    selectedDate.setHours(0, 0, 0, 0);
  
    if (selectedDate > today) {
      alert('LeadDate cannot be a future date.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.Source) {
      alert('Please Select Source.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.Organization_Code) {
      alert('Please Enter Organization.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.Salesperson_Code) {
      alert('Please Enter Salesperson.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.City) {
      alert('Please Enter City.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.ContactAddress) {
      alert('Please Enter Address.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.Status) {
      alert('Please Select Status.');
      return false; // Exit early
    }
    else if (!oGbThis.oLeadDataEntity?.leadMaster.TypeOfCompany) {
      alert('Please Select Company Type');
      return false; // Exit early
    }
    else if (!oGbThis.selectedBusinessVerticals || oGbThis.selectedBusinessVerticals.length === 0) {
      alert('Please Select Business Vertical.');
      return false; // Exit early
    }
    // else if (!oGbThis.oLeadDataEntity.activityDetails || oGbThis.oLeadDataEntity.activityDetails.length === 0) {
    //   alert('Please add activity,activity is missing or invalid.');
    //   return false; // Exit early
    // }
  
    // If all checks pass, resolve with true
    return true;
  }
  async IsValid(form: any): Promise<boolean> {
    console.log('Validating LeadActivityNo:', this.oLeadActivityEntity);
  
    // Pre-validation checks
    // if (!this.oLeadActivityEntity?.ActivityNumber) {
    //   alert('Activity No is missing or invalid.');
    //   return false;
    //  }
    // else 
    if (!this.oLeadActivityEntity?.ContactMobileNumber) {
      alert('Please Enter Mobile Number.');
      return false; // Exit early
    }
    else if (!this.oLeadActivityEntity?.VisitDate) {
      alert('Please Enter Visit Date.');
      return false;
    }
    // Validate Creation Date
    const selectedDate = new Date(this.oLeadActivityEntity?.VisitDate);
    const today = new Date();
    today.setHours(0, 0, 0, 0); // Set today's date to midnight for comparison
    selectedDate.setHours(0, 0, 0, 0);
  
    if (selectedDate > today) {
      alert('Visit Date cannot be a future date.');
      return false; // Exit early
    }
    else if (!this.oLeadActivityEntity?.VisitPurpose) {
      alert('Please Enter Nature Of Visit.');
      return false; // Exit early
    }
    else if (!this.oLeadActivityEntity?.ContactPersonName) {
      alert('Please Enter Contact Person.');
      return false; // Exit early
    }
    // If all checks pass, resolve with true
    return true;
  }
  async onActivitySubmit(form: any): Promise<void> {
    try {
      this.isLoading = true;
  
      // Assign salesperson details
      oGbThis.oLeadActivityEntity.Salesperson_Code = oGbThis.UserCode;
      oGbThis.oLeadActivityEntity.Salesperson_Text = oGbThis.Username;
  
      const isValid = await this.IsValid(oGbThis.oLeadActivityEntity);
      if (isValid) {
        // Check if the record already exists
        const existingIndex = oGbThis.oLeadDataEntity.activityDetails.findIndex(
          (item: any) => item.ActivityNumber === oGbThis.oLeadActivityEntity.ActivityNumber
        );
  
        if (existingIndex !== -1) {
          // Update the existing record
          oGbThis.oLeadDataEntity.activityDetails[existingIndex] = {
            ...oGbThis.oLeadDataEntity.activityDetails[existingIndex],
            ...oGbThis.oLeadActivityEntity
          };
        } else {
          // Create a deep clone of oLeadActivityEntity to avoid reference issues
          const newActivity = { ...oGbThis.oLeadActivityEntity };
          if (!newActivity.ActivityNumber) {
            // Assign srno based on the current length of activityDetails
            newActivity.ActivityNumber = `ACT${oGbThis.oLeadDataEntity.activityDetails.length + 1}`;
          }
          // Set DBAction if required
          if (newActivity.DataState && newActivity.DataState.DBAction >= 1) {
            newActivity.DataState.DBAction = 2;
          }
  
          // Push the new activity to the array
          oGbThis.oLeadDataEntity.activityDetails.push(newActivity);
        }
  
        // Reset the form/entity without affecting the added activities
        this.isLoading = false;
        oGbThis.oLeadActivityEntity = {}; // This won't affect the array
        oGbThis.closeModal();
      }
    } catch (error) {
      this.isLoading = false;
      alert('An unexpected error occurred. Please try again later.');
    }
  }
  updateBusinessVerticals(event: any): void {
  this.oLeadDataEntity.leadMaster.BusinessVertical = this.selectedBusinessVerticals.join(',');
  }
  onCancel() {
    if (sGbEntityRowId && sGbEntityRowId.length>0) {
      this.isEnabled = false; // Enable if condition is met
    } else {
      this.isEnabled = true; 
    }
    oGbThis.isModalVisible = false;
  }
  triggerFileUpload() {
    const fileInput = document.getElementById('fileInput') as HTMLInputElement;
    fileInput.click();
  }
  // Handle file selection for multiple files
  onFilesSelected(event: Event) {
    const inputElement = event.target as HTMLInputElement;

    if (inputElement.files && inputElement.files.length > 0) {
      Array.from(inputElement.files).forEach((file) => {
        this.readFileAndUpload(file);
      });
    }
  }
  // Read and upload file
  readFileAndUpload(file: File) {
    const reader = new FileReader();

    reader.onload = () => {
      const base64Content = reader.result?.toString().split(',')[1]; // Extract Base64 content
      const fileData = {
        name: file.name,
        content: base64Content || '',
      };

      this.attachedFiles.push(fileData); // Add the file to the array
      this.uploadFile(file); // Upload the file to the server
    };

    reader.readAsDataURL(file); // Read the file as Base64
  }
  // Upload file to the server
  uploadFile(selectedFile: File) {
    if (!selectedFile) {
      alert('No file selected');
      return;
    }

    const reader = new FileReader();

    reader.onload = () => {
      const base64File = reader.result?.toString().split(',')[1]; // Extract Base64 content
      const formData = {
        FileName: selectedFile.name,
        FileData: base64File,
        LeadNo: oGbThis.oLeadDataEntity?.leadMaster?.LeadNumber, // Replace with your actual data
      };

      const oDataInPackets: any = { FileData: JSON.stringify(formData) }; // Wrap formData in JSON string
      const sContext = 'saveFileUpload';

      oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
          console.log('API Response:', oApiResponse);
          this.isLoading = false;

          if (oApiResponse.Result > 0) {
            alert('File uploaded successfully');
          } else {
            console.error('Upload failed');
            alert('File upload failed');
          }
        },
        // (error) => {
        //   this.isLoading = false;
        //   console.error('API Error:', error);
        //   alert('File upload failed due to an error');
        // }
      );
    };

    // Read the file as Base64
    reader.readAsDataURL(selectedFile);
  }
  // Display file content when the name is clicked
  async displayFileContent(file: { name: string; content: string }) {
    const modal = await this.modalController.create({
      component: FileViewerModalComponent,
      componentProps: { file },
      cssClass: 'custom-modal'
    });
    await modal.present();
  }
  deleteFile(index: number, file: { name: string; content: string }): void {
    
    const sContext = 'DeleteUploadedFile'; 
    const deleteData = {
      fileName: file.name,
      fileContent: file.content,
      LeadNo: oGbThis.oLeadDataEntity?.leadMaster?.LeadNumber,
    };
    const oDataInPackets: any = { FileData: JSON.stringify(deleteData) };
    oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {

        console.log('delete', oApiResponse)
        if (oApiResponse && oApiResponse.Result > 0) {
          this.attachedFiles.splice(index, 1);
          const message = oApiResponse.ErrorMsg
          this.featuresService.presentSuccessToast(message, 'long', 'bottom');
          console.log('File deleted successfully');
        } else {
          const message = oApiResponse.ErrorMsg
          this.featuresService.presentErrorToast(message, 'long', 'center');
          console.warn('Failed to delete the file');
        }
      },
      // (error) => {
      //   console.error('Error deleting file:', error);
      // }
    );
  }
  // Helper function to convert Base64 to Blob
  base64ToBlob(base64: string, mimeType: string) {
    const byteCharacters = atob(base64);
    const byteNumbers = Array.from(byteCharacters).map(char => char.charCodeAt(0));
    const byteArray = new Uint8Array(byteNumbers);
    return new Blob([byteArray], { type: mimeType });
  }
  addNewOrganization() {
    if (this.oLeadDataEntity.leadMaster.Organization_Text.trim()) {
        const newOrganization = {
            Text: this.oLeadDataEntity.leadMaster.Organization_Text
        };
        // Add the new organization to the filtered list
        //this.filteredOrganizations.push(newOrganization);
        console.log('New Organization Added:', newOrganization);
    } else {
        alert('Please enter an organization name before adding.');
    }
  }
  async OrganizationValidation(form: any): Promise<boolean> {
 
  // Pre-validation checks for required fields
  if (!this.oLeadOrgnizationEntity?.Name?.trim()) {
      alert('Please enter the Organization Name.');
      return false;
  }
  else if (!this.oLeadOrgnizationEntity?.Type?.Code) {
      alert('Please select the Organization Type.');
      return false;
  }
 else if (!this.oLeadOrgnizationEntity?.Division?.trim()) {
      alert('Please enter the Division.');
      return false;
  }
 else if (!this.oLeadOrgnizationEntity?.Location?.trim()) {
      alert('Please enter the Location.');
      return false;
  }
 else if (!this.oLeadOrgnizationEntity?.City?.trim()) {
      alert('Please enter the City.');
      return false;
  }
 else if (!this.oLeadOrgnizationEntity?.CityAddress?.trim()) {
      alert('Please enter the City Address.');
      return false;
  }

  return true;
  }
  openOrganizationModal() {
  this.isOrganizationModalVisible = true;
  }
  closeOrganizationModal() {
  this.isOrganizationModalVisible = false;
  }
  async onOrganizationSubmit(form: any) {
  try {
      this.isLoading = true;

      // Assign the Salesperson Code
      this.oLeadOrgnizationEntity.SalespersonCode = oGbThis.UserCode;

      // Validate the form before submission
      const isValid = await this.OrganizationValidation(form);
      
      if (!isValid) {
          this.isLoading = false;
          alert('Please fill all required fields correctly.');
          return;
      }

      // Prepare data for submission
      const sUserEntryLrEntityGraph = JSON.stringify(this.oLeadOrgnizationEntity);
      const oDataInPackets = { saveOrganizationEntityGraph: sUserEntryLrEntityGraph };
      const sContext = "saveOrganizationEntityGraph";

      // Call the API service for submission
      oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
                  console.log('API Response:', oApiResponse);
                  
                  if (oApiResponse.Result > 0) {
                      this.isLoading = false;
                      oGbThis.oLeadOrgnizationEntity = JSON.parse(oApiResponse.DataOutPackets["OrganizationRecord"]);
                      oGbThis.oLeadDataEntity.leadMaster.Organization_Code= oGbThis.oLeadOrgnizationEntity.Code
                      oGbThis.oLeadDataEntity.leadMaster.Organization_Text= oGbThis.oLeadOrgnizationEntity.Name
                      oGbThis.oLeadDataEntity.leadMaster.ContactAddress = oGbThis.oLeadOrgnizationEntity.CityAddress;
                      oGbThis.oLeadDataEntity.leadMaster.City =oGbThis.oLeadOrgnizationEntity.City;
                      // Show success message
                      if (oApiResponse.DataOutPackets?.StatusMsg) {
                          this.featuresService.presentSuccessToast(oApiResponse.DataOutPackets.StatusMsg, 'long', 'bottom');
                      }
                     else if (oApiResponse.ErrorMsg.includes('Violation of UNIQUE KEY constraint')) {
                        this.featuresService.presentErrorToast('Error: The combination of values you are trying to insert already exists. Please check the data and try again.','long', 'center');
                      } 
                       else {
                          this.featuresService.presentErrorToast(oApiResponse.ErrorMsg || 'Unknown error occurred.', 'long', 'center');
                      }

                      // Reset form and close modal
                      this.oLeadOrgnizationEntity = {};
                      this.closeOrganizationModal();
                  } else {
                      alert(oApiResponse.ErrorMsg);
                      this.isLoading = false;
                  }
              },
              
          );

  } catch (error) {
      // Catch any unexpected errors
      console.error('Unexpected Error:', error);
      this.featuresService.presentErrorToast('An unexpected error occurred.', 'long', 'center');
      this.isLoading = false;
  }
  }
  async onAddProspectClick() {
    try {
      // Call the getProspectByLeadId method with the Lead Row ID
      const isValidLead = await this.getProspectByLeadId(oGbThis.oLeadDataEntity.leadMaster.LeadNumber);
      
      if (isValidLead) {
        // If valid, navigate to the route with query parameters
        this.router.navigate(['/domain/prospect'], { queryParams: { LeadEntityRowId:oGbThis.oLeadDataEntity.leadMaster.RowId} });
      } else {
        // Show an alert if the lead already has a prospect
        this.featuresService.presentSuccessToast('This Lead already has a Prospect.', 'long', 'bottom');
        // this.router.navigate(['/domain/home'], { 
        //   queryParams: { 
        //     LeadNumber: oGbThis.oLeadDataEntity.leadMaster.LeadNumber, 
        //     ProspectId: oGbThis.SelectedLeadProspectrecord[0].Code 
        //   } 
        // });
        this.router.navigate(['/domain/prospect'], { 
          queryParams: { EntityRowId: oGbThis.SelectedLeadProspectrecord[0].Code},
          // queryParams: { 
          //   LeadNumber: oGbThis.oLeadDataEntity.leadMaster.LeadNumber, 
          //   ProspectId: oGbThis.SelectedLeadProspectrecord[0].Code 
          // } 
        });
        //alert('This Lead already has a Prospect.');
      }
    } catch (error) {
      console.error('Error while validating lead:', error);
      alert('An error occurred while validating the lead.');
    }
  }
  private getProspectByLeadId(LeadNum: string): Promise<boolean> {
    this.isLoading = true;   
  
    // API Context and Parameters
    const sContext = 'GetPageDropdownLists';
    const searchParams = {
      "FilterValue1": LeadNum, 
      "CallType": 'Validate_LeadProspect'
    };
    const oDataInPackets: any = { "ListSearchParms": JSON.stringify(searchParams) };
  
    return new Promise((resolve, reject) => {
      oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
          console.log('API Response:', oApiResponse);
  
          if (oApiResponse?.DataOutPackets?.ViewList) {
            oGbThis.SelectedLeadProspectrecord = JSON.parse(oApiResponse.DataOutPackets.ViewList);
  
            if (oGbThis.SelectedLeadProspectrecord.length === 0) {
              // If no data is returned, the lead is considered valid
              resolve(true);
            } else {
              // If a record exists, the lead already has a prospect
              resolve(false);
            }
          } else {
            // Handle case where ViewList is not returned
            console.warn('ViewList not returned in response');
            resolve(false);
          }
        },
        (error: any) => {
          console.error('API call failed:', error);
          this.isLoading = false;
          reject(error); // Reject promise for API errors
        }
      );
    });
  }
 
}
