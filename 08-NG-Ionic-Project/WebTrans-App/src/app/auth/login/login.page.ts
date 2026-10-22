import { Component, OnInit, ViewContainerRef, inject } from '@angular/core';
import { LocalStorageService } from '../../../framework/core/localstorage.service'; 
import { CommonModule } from '@angular/common';
import { FormsModule, NgForm } from '@angular/forms';
import { IonContent, IonInput, IonButton, IonIcon, IonToggle, IonInputPasswordToggle } from '@ionic/angular';
import { LookupFieldComponent, LookupItem } from 'src/app/shared/lookup-field.component';
import { RestApiService } from 'src/services/api.service';  // Import the service
import { RouterModule, Router, ActivatedRoute } from '@angular/router';
import { featuresService } from '../../../framework/core/features.service';
import { CUSTOM_ELEMENTS_SCHEMA } from '@angular/core';


//import { Storage } from '@ionic/storage-angular';

// for ionic icons //
import { addIcons } from 'ionicons';
import { clipboardOutline, cubeOutline, powerOutline, logOutOutline, eyeOffOutline, eyeOutline, locationOutline, calendarOutline, arrowBackOutline, chevronDownOutline, personOutline, lockClosedOutline, arrowForward } from 'ionicons/icons';
import { environment } from 'src/environments/environment';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { ClientLogoComponent } from 'src/app/shared/client-logo.component';
import { MsgType } from '../../../framework/core/core-models';

// add ion manually which are not getting added auto
addIcons({
  'cube-outline': cubeOutline,
  'clipboard-outline': clipboardOutline
});
// for ionic icons //

let sGbComponentId = 'LGT_Auth';
let oGlobalData: any = {};
let oGbThis: any = null;
let sLegacySessionId: string = '';
let lGotWebtransParms: boolean = false;
let ManageMsgPanel: any = {};

//let sGbComponentId = 'LOGIN_COMPONENT'; 
@Component({
  selector: 'app-login',
  templateUrl: './login.page.html',
  styleUrls: ['./login.page.scss'],
  standalone: true,
  imports: [IonContent, IonInput, IonButton, IonIcon, IonToggle, IonInputPasswordToggle,
    CommonModule, FormsModule, RouterModule, LookupFieldComponent, ClientLogoComponent],
  schemas: [CUSTOM_ELEMENTS_SCHEMA],
})
export class LoginPage implements OnInit {

  currentValue = 'javascript';

  onIonChange(event: CustomEvent) {
    this.currentValue = event.detail.value;
  }

  onDidDismiss(event: CustomEvent) {
    console.log('didDismiss', JSON.stringify(event.detail));
  }

  readonly config = inject(ClientConfigService);
  private vsn = environment.version;
  version: string = this.vsn;
  get url(): string { return this.config.apiUrl; }
  selectedCategory: string = '';  
  username: string = '';
  password: string = '';
  showError: boolean = false;
  loginError: string = '';
  isLoggedIn: boolean = false;
  showPassword: boolean = false;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';  
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; 
   branchList: any[] = [];
  DepartmentList: any[] = [];
  CompanyList: any[] = [];
  FinancialYearList: any[] = [];
  selectedBranch: string | null = null;
  selectedDepartment: string | null = null;
  selectedCompany: string | null = null;
  selectedFinancialYear: string | null = null;
  isBranchPickerOpen: boolean = false;
  branchSearchText: string = '';
  oUserEntity: any = {};
  savePassword: boolean = false;
  isLoading: boolean = false;

  constructor(private featuresService: featuresService, private oRestApiService: RestApiService,  
     private viewContainerRef: ViewContainerRef , private router: Router, private oActivatedRoute: ActivatedRoute, private oLocalStorageService: LocalStorageService) {
    addIcons({arrowBackOutline,calendarOutline,locationOutline,logOutOutline,powerOutline,eyeOffOutline,eyeOutline,chevronDownOutline, personOutline, lockClosedOutline, arrowForward}); 
  }
  ngOnInit(): void {
    oGbThis = this;
    const savedCredentials = this.oLocalStorageService.getData('SavedLoginCredentials');
    if (savedCredentials) {
      try {
        const credentials = JSON.parse(savedCredentials);
        this.username = credentials.username || '';
        this.password = credentials.password || '';
        this.savePassword = !!(this.username && this.password);
      } catch {
        this.oLocalStorageService.removeData('SavedLoginCredentials');
      }
    }
    /* "Switch branch" in the sidebar routes here with step=workspace. The user
       is already signed in, so skip the credentials step and re-open the
       workspace picker from the lists the login response left in the session. */
    const wantsWorkspaceStep =
      this.oActivatedRoute.snapshot.queryParamMap.get('step') === 'workspace';
    if (wantsWorkspaceStep && this.restoreWorkspaceStep()) { return; }

    ManageMsgPanel.showScreenMessage(MsgType.Info,  'Please Enter User Name & Password ', 'head');

  }

  /** Rebuilds step 2 from the cached session. False when nothing is cached. */
  private restoreWorkspaceStep(): boolean {
    const session: any = this.oLocalStorageService.getSessionData();
    const customData = session?.CustomData;
    if (!session || !customData) { return false; }

    const asList = (raw: any): any[] => {
      if (Array.isArray(raw)) { return raw; }
      try { return typeof raw === 'string' ? JSON.parse(raw) : []; }
      catch { return []; }
    };

    this.CompanyList = asList(customData['Company']);
    this.DepartmentList = asList(customData['Departments']);
    this.branchList = asList(customData['Branches']);
    this.FinancialYearList = asList(customData['FinancialYear']);

    if (!this.branchList.length) { return false; }

    // Preselect what the session is currently working in.
    this.username = session.LoginUser?.Text || this.username;
    this.selectedCompany = session.LoginAccount?.Code ?? null;
    this.selectedDepartment = session.LoginDept?.Code ?? null;
    this.selectedBranch = session.LoginBranch?.Code ?? null;
    this.selectedFinancialYear =
      session.FinancialYearObj?.Code ??
      this.FinancialYearList.find((f: any) => f.Text === session.FinancialYear)?.Code ??
      null;

    this.isLoggedIn = true;
    this.sUxMsgHead = '';
    this.sUxMsgMode_head = '';
    return true;
  }
  // async ngOnInit() {
  //   // Retrieve stored credentials if they exist
  //   const lsValue = await this.oLocalStorageService.getStorage('UserDataEntity');
  //   if (lsValue) {
  //     const oUserDataEntity = JSON.parse(lsValue);
  //     this.username = oUserDataEntity.LoginId || '';
  //     this.password = oUserDataEntity.Password || '';
      
  //     if (oUserDataEntity && oUserDataEntity.UserCode) {
  //       this.router.navigate(['/domain'], { replaceUrl: true });
  //     }
  //   }
  // }


  // Method to handle when an option is selected
onUserTypeSelect(event: any) {
  this.selectedCategory = event.detail.value;
  const container = document.querySelector('#container');
  container?.classList.add('show-user-form');
}

selectUserType(value: string): void {
  this.selectedCategory = value; // Update the model
  this.onUserTypeSelect({ detail: { value } }); // Manually trigger the ionChange event
}
// Method to handle when selection is canceled (user clicks outside)
onSelectCancel() {
  // Ensure no backdrop issues by resetting focus
  const activeElement = document.activeElement as HTMLElement;
  activeElement?.blur();
}
  
  goBackToUserType() {
    this.selectedCategory = "";
    const container = document.querySelector('#container');
    container?.classList.remove('show-user-form');
  }
  
  // Function to toggle password visibility
  
/* ---- workspace selection -------------------------------------------------
   All four lists arrive as {Code, Text} in the login response, so each field
   is an <app-lookup-field> in fixed-options mode: same search sheet, same
   selection behaviour as every other lookup in the app. */

private textFor(list: any[], code: any): string {
  return list?.find((o: any) => String(o.Code) === String(code))?.Text || '';
}

get selectedCompanyText(): string { return this.textFor(this.CompanyList, this.selectedCompany); }
get selectedDepartmentText(): string { return this.textFor(this.DepartmentList, this.selectedDepartment); }
get selectedBranchText(): string { return this.textFor(this.branchList, this.selectedBranch); }
get selectedFinancialYearText(): string { return this.textFor(this.FinancialYearList, this.selectedFinancialYear); }

get initials(): string {
  const parts = (this.username || '').trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return '—';
  const first = parts[0][0] || '';
  const last = parts.length > 1 ? parts[parts.length - 1][0] : '';
  return (first + last).toUpperCase();
}

onCompanyPicked(item: LookupItem): void {
  this.selectedCompany = item.Code;
  this.sUxMsgHead = '';
}

onDepartmentPicked(item: LookupItem): void {
  this.selectedDepartment = item.Code;
  this.sUxMsgHead = '';
}

onBranchPicked(item: LookupItem): void {
  this.selectedBranch = item.Code;
  this.sUxMsgHead = '';
}

onFinancialYearPicked(item: LookupItem): void {
  this.selectedFinancialYear = item.Code;
  this.sUxMsgHead = '';
}

/** Back to step 1 without losing the typed user id. */
backToLogin(): void {
  this.isLoggedIn = false;
  this.sUxMsgHead = '';
  this.sUxMsgMode_head = '';
}

login(): void {
    if (!this.username || !this.password) {
      this.showError = true;
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please Enter User Cridentials.', 'head');
      return;
    }

    

    this.sUxMsgHead = '';
    this.sUxMsgMode_head = '';

    let lReadyToCallApi = false, sContext = 'login';
    let oDataInPackets: any = {
      username: oGbThis.username,
      password: oGbThis.password
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result === -1) {
        ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        oGbThis.showError = true;
        this.isLoggedIn = false;
      } else {
        if (oGbThis.savePassword) {
          oGbThis.oLocalStorageService.saveData('SavedLoginCredentials', {
            username: oGbThis.username,
            password: oGbThis.password
          });
        } else {
          oGbThis.oLocalStorageService.removeData('SavedLoginCredentials');
        }
        let sOldData: string = oGbThis.oLocalStorageService.getData("LegacySessionData");

        const config = oApiResponse.DataOutPackets['Configuration'];

        if (config) {
          try {
            const configObj = JSON.parse(config);
            // Store session data
            //const sessionData = configObj.SessionData || {};
            oGbThis.oLocalStorageService.saveData("LegacySessionData", config);

            const customData = configObj.CustomData;
            const branchesRaw = customData["Branches"];
            const departments = customData["Departments"];
            const companies = customData["Company"];
            const financialyear = customData["FinancialYear"];

            try {
              const branches = JSON.parse(branchesRaw);
              const Department = JSON.parse(departments);
              const Company = JSON.parse(companies);
              const FinancialYear = JSON.parse(financialyear);
              oGbThis.branchList = branches;
              oGbThis.DepartmentList = Department;
              oGbThis.CompanyList = Company;
              oGbThis.FinancialYearList = FinancialYear;
              
              // Initialize defaults dynamically based on list length
              oGbThis.initializeDefaultSelections();
            } catch (e) {
              console.error("Error parsing dropdown data from API response", e);
            }


            const defaultCompany = oGbThis.CompanyList.find((c:any) => c.Text === 'BATCOTRANS LOGISTICS PVT LTD.');
            const defaultDepartment = oGbThis.DepartmentList.find((d: any) => d.Text === 'Sales');

            if (defaultCompany) {
              oGbThis.selectedCompany = defaultCompany.Code;
            }
            if (defaultDepartment) {
              oGbThis.selectedDepartment = defaultDepartment.Code;
            }

            // // Store component data
            // const componentData = configObj.NavConfig || [];
            // oGbThis.oLocalStorageService.saveData("ComponentData", JSON.stringify(componentData));
          } catch (error) {
            console.error("Error parsing config data:", error);
          }
        }

        oGbThis.lSessionDataLoaded = Promise.resolve(true);
        console.log("Session Data", oApiResponse.DataOutPackets['LegacySessionData']);

        let sNewData: string = oGbThis.oLocalStorageService.getData("LegacySessionData");
        console.log('Session Data After Fetch:', sNewData);
        if (sNewData) {
          this.isLoggedIn = true;
          // oGbThis.router.nav('/App/', { replaceUrl: true });
          //oGbThis.router.navigate(['/App/home'], { replaceUrl: true });
        } else {
          console.error("Session data not found, login failed.");
        }
        //oGbThis.router.navigate(['/App/home'], { replaceUrl: true });
      }
    });
  }
  validateDropdowns(): string | null {
    const requiredFields = [
      { codeValue: this.selectedCompany, list: this.CompanyList, name: 'Company' },
      { codeValue: this.selectedDepartment, list: this.DepartmentList, name: 'Department' },
      { codeValue: this.selectedBranch, list: this.branchList, name: 'Branch' },
      { codeValue: this.selectedFinancialYear, list: this.FinancialYearList, name: 'Financial Year' }
    ];

    for (const field of requiredFields) {
      const { codeValue, list, name } = field;

      const isMissing = codeValue === null || codeValue === undefined || codeValue === '' || codeValue === '-1' || codeValue === '0';
      const isTextMissing = !list?.find(item => String(item.Code) === String(codeValue))?.Text;

      if (isMissing || isTextMissing) {
        return name;
      }
    }

    return null;
  }
initializeDefaultSelections(): void {
    // Auto-select Company if only one exists
    if (oGbThis.CompanyList?.length === 1) {
      oGbThis.selectedCompany = oGbThis.CompanyList[0].Code;
    }

    // Auto-select Department if only one exists
    if (oGbThis.DepartmentList?.length === 1) {
      oGbThis.selectedDepartment = oGbThis.DepartmentList[0].Code;
    }

    // Auto-select Branch if only one exists
    if (oGbThis.branchList?.length === 1) {
      oGbThis.selectedBranch = oGbThis.branchList[0].Code;
    }

    // Select current financial year (format: 'YYYY-YYYY')
    if (oGbThis.FinancialYearList?.length > 0) {
      const currentYear = new Date().getFullYear();
      const currentYearFormat = `${currentYear}-${currentYear + 1}`;
      
      const currentFY = oGbThis.FinancialYearList.find((fy: any) => 
        fy.Text && fy.Text.includes(currentYearFormat)
      );
      
      if (currentFY) {
        oGbThis.selectedFinancialYear = currentFY.Code;
      } else {
        // Fallback: Select first financial year if current year not found
        oGbThis.selectedFinancialYear = oGbThis.FinancialYearList[0].Code;
      }
    }
  }

   onSubmitDetails(): void {

    this.sUxMsgHead = '';

    const missingField = this.validateDropdowns();
    if (missingField) {
      this.sUxMsgMode_head = 'Error';
      this.sUxMsgHead = `Please select ${missingField}`;
      return;
    }
    const sessionStr = oGbThis.oLocalStorageService.getData("LegacySessionData");
    if (!sessionStr) {
      console.error("LegacySessionData not found in local storage.");
      return;
    }

    const session = JSON.parse(sessionStr);

    session.LoginAccount = {
      Code: oGbThis.selectedCompany,
      Text: oGbThis.CompanyList.find((c: any) => c.Code === oGbThis.selectedCompany)?.Text || ''
    };

    session.LoginDept = {
      Code: oGbThis.selectedDepartment,
      Text: oGbThis.DepartmentList.find((d: any) => d.Code === oGbThis.selectedDepartment)?.Text || ''
    };

    session.LoginBranch = {
      Code: oGbThis.selectedBranch,
      Text: oGbThis.branchList.find((b: any) => b.Code === oGbThis.selectedBranch)?.Text || ''
    };

    session.FinancialYearObj = {
      Code: oGbThis.selectedFinancialYear,
      Text: oGbThis.FinancialYearList.find((f: any) => f.Code === oGbThis.selectedFinancialYear)?.Text || ''
    };

    session.FinancialYear = session.FinancialYearObj.Text;

    oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(session));

    let lReadyToCallApi = false, sContext = 'SaveLegacySession';
    let oDataInPackets: any = {
      legacySessionId: session.LegacySessionId,
      CompanyCode: oGbThis.selectedCompany,
      CompanyText: oGbThis.CompanyList.find((c: any) => c.Code === oGbThis.selectedCompany)?.Text || '',
      BranchCode: oGbThis.selectedBranch,
      BranchText: oGbThis.branchList.find((b: any) => b.Code === oGbThis.selectedBranch)?.Text || '',
      DepartmentCode: oGbThis.selectedDepartment,
      DepartmentText: oGbThis.DepartmentList.find((d: any) => d.Code === oGbThis.selectedDepartment)?.Text || '',
      FinancialYearCode: oGbThis.selectedFinancialYear,
      FinancialYearText: oGbThis.FinancialYearList.find((f: any) => f.Code === oGbThis.selectedFinancialYear)?.Text || ''
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result === 1) {
        console.log('Session inserted into DB after dropdown selection.');
        oGbThis.router.navigate(['/domain'], { replaceUrl: true });
      } else {
        console.error('Error saving session to DB:', oApiResponse.ErrorMsg);
      }
    });

    console.log("Updated LegacySessionData:", session);
    oGbThis.router.navigate(['/domain'], { replaceUrl: true });
  }
login1(): void {
  if (!this.username || !this.password) {
    this.showError = true;
    ManageMsgPanel.showScreenMessage(MsgType.Warning,  'Please Enter User Cridentials.', 'head');
    return;
  }
  let lReadyToCallApi = false, sContext = 'login';
  let oDataInPackets: any = {
    username: oGbThis.username,
    password: oGbThis.password
  };

  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
    if (oApiResponse.Result === -1) {
       ManageMsgPanel.showScreenMessage(MsgType.Error,  oApiResponse.ErrorMsg, 'head');
      oGbThis.showError = true;
    } else {
      let sOldData: string = oGbThis.oLocalStorageService.getData("LegacySessionData");

    const config = oApiResponse.DataOutPackets['Configuration'];

    if (config) {
      try {
        const configObj = JSON.parse(config);
        // Store session data
        //const sessionData = configObj.SessionData || {};
        oGbThis.oLocalStorageService.saveData("LegacySessionData", config);

        // // Store component data
        // const componentData = configObj.NavConfig || [];
        // oGbThis.oLocalStorageService.saveData("ComponentData", JSON.stringify(componentData));
      }  catch (error) {
        console.error("Error parsing config data:", error);
      }
    }
      oGbThis.lSessionDataLoaded = Promise.resolve(true);
      console.log("Session Data", oApiResponse.DataOutPackets['LegacySessionData']);

      let sNewData: string = oGbThis.oLocalStorageService.getData("LegacySessionData");
      console.log('Session Data After Fetch:', sNewData);
       this.router.navigate(['/domain']);
        if (sNewData) {
          // oGbThis.router.nav('/App/', { replaceUrl: true });
           this.router.navigate(['/domain'],{ replaceUrl: true });
          // oGbThis.router.navigate(['/App/home'] , { replaceUrl: true });
        } else {
          console.error("Session data not found, login failed.");
        }
    }
  });
  
}
// async login(LoginForm: NgForm): Promise<void> {
//   // await this.featuresService.showLoading();
//  // this.isLoading = true;
// //  const sUserEntity = JSON.stringify({
// //   ...LoginForm.value,
// //   Usertype: this.selectedCategory // Add the selected user type to the form data
// // });
//   let sUserEntity: string = JSON.stringify(LoginForm.value);
//   let oDataInPackets: any = { 
//     "Get_UserInfo": sUserEntity,
//   };
//   let sContext: string = "Get_UserInfo";
//   // Show loading screen
    

//   // this.apiService.getPostApiResponse(sLoginComponentId, sContext, oDataInPackets)
//   //   .subscribe(
//   //     async (oApiResponse: any) => {
//         this.apiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, async (oApiResponse: any) => {
        
//         const flag = oApiResponse.DataOutPackets["Flag"];
//         const oUserDataEntity = JSON.parse(oApiResponse.DataOutPackets["UserDataEntity"]);
//         //this.isLoading = false;
//         if (flag === "1") {
//              await this.oLocalStorageService.setStorage('UserDataEntity', JSON.stringify(oUserDataEntity));
//          // Hide loading screen after task
//           // await this.featuresService.hideLoading();     
//           this.router.navigateByUrl('/domain', { replaceUrl: true }).then(() => {
//             window.location.reload();
//           });
//           // this.router.navigateByUrl('/domain', { skipLocationChange: true }).then(() => {
//           //   this.router.navigate(['/domain']);
//           // });
//           //this.router.navigate(['/domain'], { replaceUrl: true });
//           this.featuresService.presentSuccessToast('Login successful', 'long', 'bottom');
          
//         } else {
//           //this.isLoading = false;
//           const message = oApiResponse.DataOutPackets["Message"] ; //|| "Authentication failed. Please check your login details."
//           this.featuresService.presentErrorToast(message, 'long', 'center');
//          // alert(message);
        
//         }
//       },
//       async (error: any) => {
//         //this.isLoading = false;
//            this.featuresService.presentErrorToast('Failed to login. Please try again.');
//           // await this.featuresService.presentAutoCloseAlert('Failed to login. Please try again.');
//       }
//     );
// }

  
}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
