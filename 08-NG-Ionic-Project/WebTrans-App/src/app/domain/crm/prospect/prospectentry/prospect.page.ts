import { Component, OnInit, AfterViewInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, NavigationEnd , RouterModule } from '@angular/router';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList, IonText, IonImg ,IonSelect, IonSelectOption  } from '@ionic/angular';
import { RestApiService } from 'src/services/api.service';
import { arrowForward,briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline, pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, closeCircleOutline } from 'ionicons/icons';

import { addIcons } from 'ionicons';
import { ObjectReference } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { featuresService } from 'src/framework/core/features.service';

const sGbComponentId = 'LGT_PROSPECT';
let oGbThis: any = null;
let sGbEntityRowId:string = '';
let sGbLeadEntityRowId:string = '';
addIcons({
  'search-outline': searchOutline,
   'qr-code-outline': qrCodeOutline,
   'calendar-outline': calendarOutline,
   'person-circle-outline': personCircleOutline,
   'briefcase-outline': briefcaseOutline,
   'close-circle-outline':closeCircleOutline
 });

@Component({
  selector: 'app-prospect',
  templateUrl: './prospect.page.html',
  styleUrls: ['./prospect.page.scss'],
  standalone: true,
  imports: [RouterModule,
    IonInput,
    IonLabel,
    IonDatetime,
    IonDatetimeButton,
    IonModal,
    IonButtons,
    IonItem,
    IonList,
    IonBackButton,
    IonButtons,
    IonButton,
    IonIcon,
    IonCardContent,
    IonCard,
    IonCardHeader,
    IonCardTitle,
    IonContent,
    IonHeader,
    IonTitle,
    IonToolbar,
    CommonModule,
    FormsModule]
})
export class ProspectPage implements OnInit {
  record: any;
  IsTSPVisible: boolean = false;
  IsCHAVisible: boolean = false;
  IsCLVisible: boolean = false;
  isEnabled: boolean = false;
  Username: string = '';
  isLoading: boolean = false;
  LoginBranch: ObjectReference | null = null;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false); 
   /* Each page will have these 3 data by sure just change 'oProspectDataEntity' to 'o<componentid>DataEntity' */
   oProspectDataEntity: any = {};
   oLeadDataEntity: any = {};
   oProspectDetailDataEntity: any = {};
   oProspectDetailTSPDataEntity: any = {};
   oProspectDetailCLDataEntity: any = {};
   oProspectDetailCHADataEntity: any = {};
   oAppVariables: any = {}; 
   oAppDataLists: any = {};
   selectedBUSSINESS_VERTICLE: any = {};
   filteredTSPLeadServices: any[] = [];
   filteredCLLeadServices: any[] = [];
   filteredCHALeadServices: any[] = [];
  constructor(private featuresService: featuresService,private apiService: RestApiService,private oActivatedRoute: ActivatedRoute, private router: Router,private oLocalStorageService: LocalStorageService) {
    addIcons({addCircleOutline,closeCircleOutline,businessOutline,calendarOutline,add,heart,cubeOutline,pieChartOutline,calendar,searchOutline,downloadOutline,locationOutline,receiptOutline,personCircleOutline,wallet});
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
        sGbLeadEntityRowId = params['LeadEntityRowId'];
        sGbEntityRowId = params['EntityRowId'];
      }); 
     
     oGbThis.getProspectEntryPageData();
     oGbThis.isLoading= false;
  }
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
    this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,(oApiResponse: any) => {
      console.log('API Response:', oApiResponse);

      if (oApiResponse && oApiResponse.DataOutPackets && oApiResponse.DataOutPackets.ViewList) {
        const suggestions = JSON.parse(oApiResponse.DataOutPackets.ViewList) as ObjectReference[];
        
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
 
  if (fieldType === 'Organization') {
    oGbThis.filteredOrganizations = [];
  } 
  
}

// Handle selection of a suggestion
selectSuggestion(suggestion: ObjectReference, field: string) {
  
  if (field === 'Organization') {
    oGbThis.oLeadDataEntity.leadMaster.Organization_Code=suggestion.Code
    oGbThis.oLeadDataEntity.leadMaster.Organization_Text=suggestion.Text
    oGbThis.filteredOrganizations = [];
  }
 
}
onDateChange(event: any, fieldName: string) {
  const selectedDate = new Date(event.detail.value);
  selectedDate.setHours(0, 0, 0, 0);
  const today = new Date();
  today.setHours(0, 0, 0, 0); // Set today's date to midnight for comparison

  // Check if the selected date is in the future
  if (selectedDate > today) {
    alert(`${fieldName} cannot be a future date.`); // Dynamic alert message based on the field name
    this.oProspectDataEntity.prospect[fieldName] = null; // Reset the date or set it to a valid value
  } else {
    this.oProspectDataEntity.prospect[fieldName] = selectedDate; // Set the valid date
  }
}
getProspectEntryPageData(): void {
  let lReadyToCallApi = false, sContext = 'getProspectEntryPageData';
  let oDataInPackets: any = { 
      "AppVariableNames": "",
      "AppListRefNames": "LEAD_SERVICES,LEAD_BUSSINESS_VERTICLE,UNIT_TYPE",
      "EntityRowId": sGbEntityRowId,
      "LeadEntityRowId": sGbLeadEntityRowId
  };

  oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe((oApiResponse: any) => {
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oProspectDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oLeadDataEntity = JSON.parse(oApiResponse.DataOutPackets["LeadDataEntity"]);
      oGbThis.sDebugInfo = JSON.stringify(oGbThis.oAppVariables);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oProspectDetailDataEntity = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oProspectDetailTSPDataEntity = JSON.parse(oApiResponse.DataOutPackets["ProspectDetailTSPEmptyRecord"]);
      oGbThis.oProspectDetailCLDataEntity = JSON.parse(oApiResponse.DataOutPackets["ProspectDetailCLEmptyRecord"]);
      oGbThis.oProspectDetailCHADataEntity = JSON.parse(oApiResponse.DataOutPackets["ProspectDetailCHAEmptyRecord"]);

      console.log('DataEntity', oGbThis.oProspectDataEntity);
      if (oGbThis.oAppDataLists?.LEAD_SERVICES) {
        oGbThis.filteredTSPLeadServices = oGbThis.oAppDataLists.LEAD_SERVICES.filter((type: any)=> type.RefText === '14');
        oGbThis.filteredCLLeadServices = oGbThis.oAppDataLists.LEAD_SERVICES.filter((type: any)=> type.RefText === '15');
        oGbThis.filteredCHALeadServices = oGbThis.oAppDataLists.LEAD_SERVICES.filter((type: any)=> type.RefText === '16');
      }
     
      const isProspectData = sGbEntityRowId && sGbEntityRowId.length > 0;
      const dataSource = isProspectData
          ? oGbThis.oProspectDataEntity.prospect
          : oGbThis.oLeadDataEntity.leadMaster;

      // Mapping properties
      const organizationCode = isProspectData ? dataSource.OrganizationCode : dataSource.Organization_Code;
      oGbThis.oProspectDataEntity.prospect.ProspectDate = isProspectData? oGbThis.oProspectDataEntity.prospect.ProspectDate: new Date().toISOString();
      oGbThis.oProspectDataEntity.prospect.LeadNumber = dataSource.LeadNumber;
      oGbThis.oProspectDataEntity.prospect.Organization_Text = dataSource.Organization_Text;
      oGbThis.oProspectDataEntity.prospect.OrganizationCode = organizationCode;
      oGbThis.oProspectDataEntity.prospect.SalespersonCode = oGbThis.UserCode;

      // Handling business verticals
      const businessVerticals = isProspectData ? dataSource.businessverticalCode : dataSource.BusinessVertical;

      oGbThis.selectedBusinessVerticals = businessVerticals && businessVerticals.length > 0
          ? businessVerticals.split(','): [];

      oGbThis.selectedBUSSINESS_VERTICLE = this.oAppDataLists.LEAD_BUSSINESS_VERTICLE.filter((type: any) =>
          oGbThis.selectedBusinessVerticals.includes(type.Code));

      if (oGbThis.selectedBUSSINESS_VERTICLE) {
          this.IsTSPVisible = false;
          this.IsCHAVisible = false;
          this.IsCLVisible = false;

          oGbThis.selectedBUSSINESS_VERTICLE.forEach((type: any) => {
              if (type.Code === '14') {
                  this.IsTSPVisible = true;
                 
                  if (!Array.isArray(oGbThis.oProspectDetailTSPDataEntity)) {
                    oGbThis.oProspectDetailTSPDataEntity = [];
                  }
                  // Filter and push filtered details to oGbThis.oProspectDetailCHADataEntity
                  if ((sGbLeadEntityRowId && sGbLeadEntityRowId.length > 0) || (sGbEntityRowId && sGbEntityRowId.length > 0)) {
                    const chaDetails = oGbThis.oProspectDataEntity.prospectDetail.filter((detail: any) => detail.businessverticalCode === Number(type.Code));
                    console.log('Filtered TSP Details:', chaDetails);
                    
                    if (chaDetails.length > 0) {
                      oGbThis.oProspectDetailTSPDataEntity = [...chaDetails]; // Assign the filtered details directly
                  }
                }
              } else if (type.Code === '16') {
                  this.IsCHAVisible = true;
                  
                  if (!Array.isArray(oGbThis.oProspectDetailCHADataEntity)) {
                      oGbThis.oProspectDetailCHADataEntity = [];
                  }
                  // oGbThis.oProspectDetailCHADataEntity.push({
                  //     businessverticalCode: type.Code,
                  //     Type: '', Type_Text: '', Unit: '', Unit_Text: '',
                  //     Quantity: 0, BuyRate: 0, SaleRate: 0, Cost: 0
                  // });

                  // Filter and push filtered details to oGbThis.oProspectDetailCHADataEntity
                  if ((sGbLeadEntityRowId && sGbLeadEntityRowId.length > 0) || (sGbEntityRowId && sGbEntityRowId.length > 0)) {
                      const chaDetails = oGbThis.oProspectDataEntity.prospectDetail.filter((detail: any) => detail.businessverticalCode === Number(type.Code));
                      console.log('Filtered CHA Details:', chaDetails);
                      // chaDetails.forEach((chaDetail: any) => {
                      //     oGbThis.oProspectDetailCHADataEntity.push({
                      //         ...chaDetail
                      //     });
                      // });
                      if (chaDetails.length > 0) {
                        oGbThis.oProspectDetailCHADataEntity = [...chaDetails]; // Assign the filtered details directly
                    }
                  }
              } else if (type.Code === '15') {
                  this.IsCLVisible = true;
                 
                  if (!Array.isArray(oGbThis.oProspectDetailCLDataEntity)) {
                      oGbThis.oProspectDetailCLDataEntity = [];
                  }
                  // oGbThis.oProspectDetailCLDataEntity.push({
                  //     businessverticalCode: type.Code, Type: '', Type_Text: '', Unit: '', Unit_Text: '',
                  //     Quantity: 0, Rate: 0, Cost: 0
                  // });

                  // Filter and push filtered details to oGbThis.oProspectDetailCLDataEntity
                  if ((sGbLeadEntityRowId && sGbLeadEntityRowId.length > 0) || (sGbEntityRowId && sGbEntityRowId.length > 0)) {
                      const clDetails = oGbThis.oProspectDataEntity.prospectDetail.filter((detail: any) => detail.businessverticalCode === Number(type.Code));
                      console.log('Filtered CL Details:', clDetails);
                      // clDetails.forEach((clDetail: any) => {
                      //     oGbThis.oProspectDetailCLDataEntity.push({
                      //         ...clDetail
                      //     });
                      // });
                      if (clDetails.length > 0) {
                        oGbThis.oProspectDetailCLDataEntity = [...clDetails]; // Assign the filtered details directly
                    }
                  }
              }
          });
      }
  });
}

onAddProspectDetailCHA() {
  let newItem: any;

  // Find the selected business vertical type for "Prospect Detail CHA"
  oGbThis.selectedBUSSINESS_VERTICLE.forEach((type: any) => {
    if (type.Code === '16') {
      newItem = {
        businessverticalCode: type.Code,
        Type: '',
        Type_Text: '',
        Unit: '',
        Unit_Text: '',
        Quantity: 0,
        BuyRate: 0,
        SaleRate: 0,
        Cost: 0,
      };
    }
  });

  // Ensure there is a valid newItem before proceeding
  if (!newItem) return;

  // Add the new item to the list without affecting existing rows
  this.oProspectDetailCHADataEntity.push(newItem);
}
calculateGrandTotal(): number {
  // Check if the entity is an array and handle undefined/null cases
  if (!Array.isArray(this.oProspectDetailCHADataEntity)) {
    return 0;
  }

  // Safely calculate the total
  return this.oProspectDetailCHADataEntity.reduce((total: number, item: any) => {
    const cost = item?.Cost && !isNaN(item.Cost) ? item.Cost : 0; // Ensure valid cost
    return total + cost;
  }, 0);
}

calculateCLGrandTotal(): number {
  if (!Array.isArray(this.oProspectDetailCLDataEntity)) {
    return 0;
  }
  return this.oProspectDetailCLDataEntity.reduce((total: number, item: any) => {
    // Ensure item.Cost is a valid number before adding it to the total
    const cost = item.Cost && !isNaN(item.Cost) ? item.Cost : 0;
    return total + cost;
  }, 0);
}
calculateTSPGrandTotal(): number {
  if (!Array.isArray(this.oProspectDetailTSPDataEntity)) {
    return 0;
  }
  return this.oProspectDetailTSPDataEntity.reduce((total: number, item: any) => {
    // Ensure item.Cost is a valid number before adding it to the total
    const cost = item.Cost && !isNaN(item.Cost) ? item.Cost : 0;
    return total + cost;
  }, 0);
}

calculateOverallGrandTotal(): number {
  const chaTotal = this.calculateGrandTotal();
  const clTotal = this.calculateCLGrandTotal();
  const tspTotal = this.calculateTSPGrandTotal();

  // Update the GrandTotal property dynamically
  this.oProspectDataEntity.prospect.GrandTotal = chaTotal + clTotal + tspTotal;

  return this.oProspectDataEntity.prospect.GrandTotal;
}

  onRemoveItem(index: number, item: any) {
    const matchedItemIndex = oGbThis.oProspectDataEntity.prospectDetail.findIndex(
      (detailItem: any) => detailItem.RowId=== item.RowId
    );
    if (matchedItemIndex !== -1) {
      oGbThis.oProspectDataEntity.prospectDetail[matchedItemIndex].DataState.
      DBAction= 2;
    }
    oGbThis.oProspectDetailCHADataEntity.splice(index, 1); // Remove one item at the specified index
    this.featuresService.presentSuccessToast('Item removed successfully', 'long', 'bottom');
  }
  
  onAddProspectDataCL() {
    let newItem: any;
  
    // Find the selected business vertical type for "Prospect Detail CL"
    oGbThis.selectedBUSSINESS_VERTICLE.forEach((type: any) => {
      if (type.Code === '15') {
        newItem = {
          businessverticalCode: type.Code,
          Type: '',
          Type_Text: '',
          Unit: '',
          Unit_Text: '',
          Quantity: 0,
          BuyRate: 0,
          SaleRate: 0,
          Cost: 0,
        };
      }
    });
  
    // Ensure there is a valid newItem before proceeding
    if (!newItem) return;
  
    // Add the new item to the list without affecting existing rows
    this.oProspectDetailCLDataEntity.push(newItem);
  }
  onAddProspectDataTSP() {
    let newItem: any;
  
    // Find the selected business vertical type for "Prospect Detail TSP"
    oGbThis.selectedBUSSINESS_VERTICLE.forEach((type: any) => {
      if (type.Code === '14') {
        newItem = {
          businessverticalCode: type.Code,
          Type: '',
          Type_Text: '',
          Cost: 0,
        };
      }
    });
  
    // Ensure there is a valid newItem before proceeding
    if (!newItem) {
      return;
    }
  
    
    // Add the new item to the array
    this.oProspectDetailTSPDataEntity.push(newItem);
  
  }
  
  onRemovePospectDataCL(index: number, item: any) {
    const matchedItemIndex = oGbThis.oProspectDataEntity.prospectDetail.findIndex(
      (detailItem: any) => detailItem.RowId=== item.RowId
    );
    if (matchedItemIndex !== -1) {
      oGbThis.oProspectDataEntity.prospectDetail[matchedItemIndex].DataState.
      DBAction= 2;
    }
    oGbThis.oProspectDetailCLDataEntity.splice(index, 1); // Remove one item at the specified index
    this.featuresService.presentSuccessToast('Item removed successfully', 'long', 'bottom');
  }
  onRemoveProspectDataTSP(index: number, item: any) {
    const matchedItemIndex = oGbThis.oProspectDataEntity.prospectDetail.findIndex(
      (detailItem: any) => detailItem.RowId=== item.RowId
    );
    if (matchedItemIndex !== -1) {
      oGbThis.oProspectDataEntity.prospectDetail[matchedItemIndex].DataState.
      DBAction= 2;
    }
    oGbThis.oProspectDetailTSPDataEntity.splice(index, 1); // Remove one item at the specified index
    this.featuresService.presentSuccessToast('Item removed successfully', 'long', 'bottom');
  }


  ngAfterViewInit() {
  }

  isValid(form: any): boolean {
    return form.valid;
  }
  async onSubmit(form: any) {
    console.log('Form submitted:', oGbThis.oProspectDataEntity);

    try {
        oGbThis.isLoading = true;
        oGbThis.oProspectDataEntity.prospect.SalespersonCode=oGbThis.UserCode
        
        // Validate the data
        const isValid = await this.IsValid(oGbThis.oProspectDataEntity);

        if (isValid) {
            // Ensure `prospectDetail` array is initialized
            oGbThis.oProspectDataEntity.prospectDetail = oGbThis.oProspectDataEntity.prospectDetail || [];

            // Combine data from both entities into the `prospectdetail` array
            const prospectdetail = [
              ...(Array.isArray(oGbThis.oProspectDetailTSPDataEntity) ? oGbThis.oProspectDetailTSPDataEntity : []),
              ...(Array.isArray(oGbThis.oProspectDetailCHADataEntity) ? oGbThis.oProspectDetailCHADataEntity : []),
              ...(Array.isArray(oGbThis.oProspectDetailCLDataEntity) ? oGbThis.oProspectDetailCLDataEntity : []),
            ];

            console.log('prospectdetail:', prospectdetail);

            // Create a set to track processed RowIds
            const processedRowIds = new Set<number>();

            // Process `prospectdetail` records
            prospectdetail.forEach((chaItem: any) => {
                const rowId = Number(chaItem.RowId);
                const matchedItemIndex = oGbThis.oProspectDataEntity.prospectDetail.findIndex(
                    (detailItem: any) => detailItem.RowId === rowId
                );

                if (matchedItemIndex !== -1) {
                    // Update matching record and set DBAction = 2
                    const existingItem = oGbThis.oProspectDataEntity.prospectDetail[matchedItemIndex];
                    oGbThis.oProspectDataEntity.prospectDetail[matchedItemIndex] = {
                        ...existingItem,
                        ...chaItem,
                        DataState: {
                            ...existingItem.DataState,
                            DBAction: 2,
                        },
                    };
                } else {
                    // Add new record with DBAction = 0
                    oGbThis.oProspectDataEntity.prospectDetail.push({
                        ...chaItem,
                        businessverticalCode:
                            chaItem.businessverticalCode || oGbThis.oProspectDataEntity?.prospect?.LeadNumber,
                        DataState: { DBAction: 0 }, // Mark as new
                    });
                }

                // Mark this RowId as processed
                processedRowIds.add(rowId);
            });

            // Handle unmatched records in `prospectDetail`
            oGbThis.oProspectDataEntity.prospectDetail = oGbThis.oProspectDataEntity.prospectDetail.map(
                (detailItem: any) => {
                    const rowId = Number(detailItem.RowId);
                    if (!processedRowIds.has(rowId)) {
                        // Mark unmatched record with DBAction = 3
                        return {
                            ...detailItem,
                            DataState: {
                                ...detailItem.DataState,
                                DBAction: 3,
                            },
                        };
                    }
                    return detailItem; // Leave matched/processed records as is
                }
            );

            // Update DBAction property if applicable
            if (oGbThis.oProspectDataEntity.prospect?.DataState?.DBAction >= 1) {
                oGbThis.oProspectDataEntity.prospect.DataState.DBAction = 2;
            }

            // Prepare data for submission
            const sUserEntryLrEntityGraph: string = JSON.stringify(oGbThis.oProspectDataEntity);
            const oDataInPackets: any = { saveEntityGraph: sUserEntryLrEntityGraph };
            const sContext = "saveEntityGraph";

            // Make API call
            oGbThis.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets).subscribe(
                (oApiResponse: any) => {
                    console.log('API Response:', oApiResponse);

                    // Handle successful response
                    if (oApiResponse.Result > 0) {
                        oGbThis.isLoading = false;

                        if (oApiResponse.DataOutPackets?.StatusMsg) {
                            this.featuresService.presentSuccessToast(
                                oApiResponse.DataOutPackets.StatusMsg,
                                'long',
                                'bottom'
                            );
                        } else {
                            this.featuresService.presentErrorToast(
                                oApiResponse.ErrorMsg || 'Unknown error occurred.',
                                'long',
                                'center'
                            );
                        }

                        // Reset data entity and navigate to the home page
                        oGbThis.oProspectDataEntity = {};
                        oGbThis.router.navigate(['/domain/home'], { replaceUrl: true });
                    } else {
                        // Handle failure response
                        this.featuresService.presentErrorToast(
                            oApiResponse.ErrorMsg || 'Submission failed.',
                            'long',
                            'center'
                        );
                        oGbThis.isLoading = false;
                    }
                },
                (error: any) => {
                    // Handle API errors
                    console.error('API Error:', error);
                    alert('An error occurred while submitting the form. Please try again.');
                    oGbThis.isLoading = false;
                }
            );
        }
    } catch (error) {
        // Handle unexpected errors
        console.error('Error in form submission:', error);
        alert('An unexpected error occurred. Please try again.');
        oGbThis.isLoading = false;
    }
}

IsValid(form: any): boolean {
  console.log('Validating docket:', oGbThis.oProspectDataEntity);

  // Pre-validation checks
  if (!oGbThis.oProspectDataEntity.prospect.LeadNumber) {
      alert('Lead No is missing or invalid.');
      return false;
  }
 else if (!oGbThis.oProspectDataEntity.prospect.OrganizationCode) {
      alert('Select Organization is missing or invalid.');
      return false;
  }
 else if (!oGbThis.oProspectDataEntity.prospect.BusinessPotential) {
      alert('Potential is missing or invalid.');
      return false;
  }
 else if (!oGbThis.oProspectDataEntity.prospect.ExpectedAnnualRevenue) {
      alert('ExpectedRevenue is missing or invalid.');
      return false;
  }
 else if (!oGbThis.oProspectDataEntity.prospect.ProfitMarginPercentage) {
      alert('Margin Percent is missing or invalid.');
      return false;
  }

  // Visibility and length checks
 else if (this.IsTSPVisible && oGbThis.oProspectDetailTSPDataEntity.length <= 0) {
      alert('Please Enter TSP data.');
      return false;
  }
 else if (this.IsCLVisible && oGbThis.oProspectDetailCLDataEntity.length <= 0) {
      alert('Please Enter CL data.');
      return false;
  }
 else if (this.IsCHAVisible && oGbThis.oProspectDetailCHADataEntity.length <= 0) {
      alert('Please Enter CHA data.');
      return false;
  }

  return true;
}
  calculateAmount1(item: any): void {
    const buyRate = parseFloat(item.BuyRate) || 0; // Ensure BuyRate is parsed as a number
    const saleRate = parseFloat(item.SaleRate) || 0; // Ensure SaleRate is parsed as a number
  
    // Validate that Buy Rate is less than Sale Rate
    if (buyRate<saleRate) {
      alert('Buy Rate should be less than Sale Rate.');
      return; // Exit if validation fails
    }
  
    // If validation passes, calculate the cost
    item.Cost = buyRate * saleRate;
  }
  onTypeChange(item: any) {
    const selectedType = this.oAppDataLists.LEAD_SERVICES.find((type: any) => type.Code === item.Type);
    if (selectedType) {
      item.Type = selectedType.Code; // Assign Value
      item.Type_Text = selectedType.Text; // Assign Display Text
    }
  }
  onUnitChange(item: any) {
    const selectedUnit = this.oAppDataLists.UNIT_TYPE.find((unit:any )=> unit.Code === item.Unit);
    if (selectedUnit) {
      item.Unit = selectedUnit.Code; // Assign Value
      item.Unit_Text = selectedUnit.Text; // Assign Display Text
    }
  }
  
  // Method to calculate Amount dynamically
  calculateAmount(item: any): void {
    const rate = parseFloat(item.Rate) || 0;
    const quantity = parseFloat(item.Quantity) || 0;
    item.Cost = rate * quantity;
  }
  calculateTSPAmount(item: any) {
    item.Amount = (item.Rate || 0) * (item.Quantity || 0);
  }
  
  calculateGrandTotalTSP(): number {
    return this.oProspectDataEntity.prospect.TSPDetails.reduce((total: number, item: any) => total + (item.Amount || 0), 0);
  }
  
  
  
  onRemoveTSPData(index: number, item: any) {
    // Logic to remove the selected TSP detail entry
    this.oProspectDataEntity.prospect.TSPDetails.splice(index, 1);
  }

  
  CalculateGrandTotal()
  {
      var clGrandTotal =this.oProspectDataEntity.prospect.TSPDetails.reduce((total: number, item: any) => total + (item.Amount || 0), 0);
      var chaGrandTotal = this.oProspectDataEntity.prospect.TSPDetails.reduce((total: number, item: any) => total + (item.Amount || 0), 0);
      return clGrandTotal + chaGrandTotal;
  } 
 
}
