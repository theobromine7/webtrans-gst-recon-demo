import { Component, HostListener, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from '../../framework/core/localstorage.service';
import { RestApiService } from '../../framework/core/restapi.service';
import { UtilityService } from '../../framework/core/utility.service';
import { authComponent } from '../auth.component';
import { AppComponent } from 'src/app/app.component';
import { MsgType } from '../../framework/core/core-models';

let sGbComponentId = 'LGT_Auth';
let oGlobalData: any = {};
let oGbThis: any = null;
let sLegacySessionId: string = '';
let lGotWebtransParms: boolean = false;
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-login',
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css'],
})
export class LoginComponent implements OnInit {
  username: string = '';
  password: string = '';
  showError: boolean = false;
  loginError: string = '';
  showPassword: boolean = false;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  isLoggedIn: boolean = false;
  
  branchList: any[] = [];
  DepartmentList: any[] = [];
  filteredDepartmentList: any[] = [];
  CompanyList: any[] = [];
  FinancialYearList: any[] = [];
  godownList: any[] = [];
  filteredGodownList: any[] = [];
  selectedGodown: string | null = null;
  godownDataAvailable: boolean = false;
  loginGodownEnabled: boolean = false;
  selectedBranch: string | null = null;
  selectedDepartment: string | null = null;
  selectedCompany: string | null = null;
  selectedFinancialYear: string | null = null;
  configSession: any;
  logoPath: string = 'assets/images/client-logo/logo_.png';
  @HostListener('document:keydown.enter', ['$event'])
  handleEnterKey(event: KeyboardEvent): void {
    if (!oGbThis.isLoggedIn) {
      oGbThis.login();
    }
  }

  constructor(
    private router: Router,
    private oRestApiService: RestApiService,
    private oRoute: ActivatedRoute,
    private oLocalStorageService: LocalStorageService,
    private utilityService: UtilityService
  ) { }
  oWebtransUrlParams: any = {};
  lSessionDataLoaded: Promise<boolean>;

  ngOnInit(): void {
    oGbThis = this;

    // Set logo path based on client code
    const clientCodeMeta = document.querySelector('meta[name="client-code"]') as HTMLMetaElement;
    const clientCode = clientCodeMeta?.content || '';
    oGbThis.logoPath = clientCode ? `assets/images/client-logo/logo_${clientCode}.png` : 'assets/images/client-logo/logo_.png';
  
    const sessionStr = oGbThis.oLocalStorageService.getData("LegacySessionData");
  
    if (sessionStr) {
      try {
        const session = JSON.parse(sessionStr);
        oGbThis.configSession = session;
  
        const customData = session?.CustomData ?? {};
        oGbThis.branchList = JSON.parse(customData.Branches ?? '[]');
        oGbThis.DepartmentList = JSON.parse(customData.Departments ?? '[]');
        oGbThis.FinancialYearList = JSON.parse(customData.FinancialYear ?? '[]');
        oGbThis.CompanyList = JSON.parse(customData.Company ?? '[]');
        oGbThis.godownDataAvailable = customData.Godowns !== undefined;
        oGbThis.loginGodownEnabled = oGbThis.oLocalStorageService.isLoginGodownEnabled(session);
        oGbThis.godownList = JSON.parse(customData.Godowns ?? '[]');
  
        // ✅ Pre-select from session (IF EXISTS)
        oGbThis.selectedCompany = session?.LoginAccount?.Code || '';
        oGbThis.selectedDepartment = session?.LoginDept?.Code || '';
        oGbThis.selectedBranch = session?.LoginBranch?.Code || '';
        oGbThis.selectedFinancialYear = session?.FinancialYearObj?.Code || '';
        oGbThis.selectedGodown = session?.LoginGodown?.Code || null;

        if (!oGbThis.oLocalStorageService.isSessionSelectionComplete(session)) {
          oGbThis.initializeDefaultSelections();
        }
        oGbThis.updateDepartmentOptions();
        oGbThis.updateGodownOptions();
  
        oGbThis.isLoggedIn = true;
        oGbThis.updateScreenMessage();
  
      } catch (err) {
        console.error("❌ Invalid LegacySessionData:", err);
      }
    } else {
      oGbThis.isLoggedIn = false;
      oGbThis.updateScreenMessage();
    }
  }
// Call this after login is successful
  updateScreenMessage(): void {
    if (!oGbThis.isLoggedIn) {
      ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please Enter User Name & Password', 'head');
    } else {
      ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please select all dropdown values.', 'head');
    }
  }

  togglePassword(): void {
    oGbThis.showPassword = !oGbThis.showPassword;
  }

  updateDepartmentOptions(): void {
    const allowedCompany = this.CompanyList.some(company =>
      String(company.Code) === String(this.selectedCompany)
    );
    this.filteredDepartmentList = allowedCompany ? this.DepartmentList.filter(department =>
      department.CompanyCode === undefined || String(department.CompanyCode) === String(this.selectedCompany)
    ) : [];
    const selected = this.filteredDepartmentList.find(department =>
      String(department.Code) === String(this.selectedDepartment)
    );
    this.selectedDepartment = selected ? selected.Code :
      (this.filteredDepartmentList.length === 1 ? this.filteredDepartmentList[0].Code : null);
  }

  onCompanyChange(): void {
    this.selectedDepartment = null;
    this.updateDepartmentOptions();
    this.sUxMsgHead = '';
  }

  updateGodownOptions(): void {
    if (!this.loginGodownEnabled) {
      this.filteredGodownList = [];
      this.selectedGodown = null;
      return;
    }
    this.filteredGodownList = this.godownList.filter(godown =>
      String(godown.BranchCode) === String(this.selectedBranch)
    );
    const selected = this.filteredGodownList.find(godown =>
      String(godown.Code) === String(this.selectedGodown)
    );
    this.selectedGodown = selected ? selected.Code :
      (this.filteredGodownList.length === 1 ? this.filteredGodownList[0].Code : null);
  }

  restartLogin(): void {
    this.oLocalStorageService.removeData('LegacySessionData');
    this.isLoggedIn = false;
    this.password = '';
    this.selectedCompany = null;
    this.selectedDepartment = null;
    this.selectedBranch = null;
    this.selectedFinancialYear = null;
    this.selectedGodown = null;
    this.godownList = [];
    this.filteredDepartmentList = [];
    this.filteredGodownList = [];
    this.godownDataAvailable = false;
    this.loginGodownEnabled = false;
    this.updateScreenMessage();
  }

  onBranchChange(): void {
    this.selectedGodown = null;
    this.updateGodownOptions();
    this.sUxMsgHead = '';
  }

  /**
   * Initialize default values for dropdowns:
   * - Single item lists: Auto-select
   * - Multiple item lists: Don't set (user will select)
   * - Financial Year: Always select current year format (e.g., '2025-2026')
   */
  initializeDefaultSelections(): void {
    // Auto-select Company if only one exists
    if (oGbThis.CompanyList?.length === 1) {
      oGbThis.selectedCompany = oGbThis.CompanyList[0].Code;
    }

    // Departments must come from the selected company's legacy mapping.
    oGbThis.updateDepartmentOptions();

    // Auto-select Branch if only one exists
    if (oGbThis.branchList?.length === 1) {
      oGbThis.selectedBranch = oGbThis.branchList[0].Code;
    }

    // Select current financial year (format: 'YYYY-YYYY')
    if (oGbThis.FinancialYearList?.length > 0) {
      const currentYear = new Date().getFullYear();
      const currentYearFormat = `${currentYear}-${currentYear + 1}`;
      
      const currentFY = oGbThis.FinancialYearList.find(fy => 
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

  login(): void {
    if (!oGbThis.username || !oGbThis.password) {
      oGbThis.showError = true;
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please Enter User Cridentials.', 'head');
      return;
    }

    

    oGbThis.sUxMsgHead = '';
    oGbThis.sUxMsgMode_head = '';

    let lReadyToCallApi = false, sContext = 'login';
    let oDataInPackets: any = {
      username: oGbThis.username,
      password: oGbThis.password
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result === -1) {
        ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        oGbThis.showError = true;
        oGbThis.isLoggedIn = false;
      } else {
        let sOldData: string = oGbThis.oLocalStorageService.getData("LegacySessionData");

        const config = oApiResponse.DataOutPackets['Configuration'];

        if (config) {
          try {
            const configObj = JSON.parse(config);
            configObj.IsSessionSelectionComplete = false;
            oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(configObj));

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
              oGbThis.godownDataAvailable = customData.Godowns !== undefined;
              oGbThis.loginGodownEnabled = oGbThis.oLocalStorageService.isLoginGodownEnabled(configObj);
              oGbThis.godownList = JSON.parse(customData.Godowns ?? '[]');
              oGbThis.selectedGodown = null;
              
              // Initialize defaults dynamically based on list length
              oGbThis.initializeDefaultSelections();
              oGbThis.updateGodownOptions();
            } catch (e) {
              console.error("Error parsing dropdown data from API response", e);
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
          oGbThis.isLoggedIn = true;
          oGbThis.updateScreenMessage();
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
      { codeValue: oGbThis.selectedCompany, list: oGbThis.CompanyList, name: 'Company' },
      { codeValue: oGbThis.selectedDepartment, list: oGbThis.filteredDepartmentList, name: 'Department' },
      { codeValue: oGbThis.selectedBranch, list: oGbThis.branchList, name: 'Branch' },
      ...(oGbThis.loginGodownEnabled ? [{ codeValue: oGbThis.selectedGodown, list: oGbThis.filteredGodownList, name: 'Godown' }] : []),
      { codeValue: oGbThis.selectedFinancialYear, list: oGbThis.FinancialYearList, name: 'Financial Year' }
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


  onSubmitDetails(): void {

    oGbThis.sUxMsgHead = '';

    const missingField = oGbThis.validateDropdowns();
    if (missingField) {
      oGbThis.sUxMsgMode_head = 'Error';
      oGbThis.sUxMsgHead = `Please select ${missingField}`;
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
      Text: oGbThis.CompanyList.find(c => c.Code === oGbThis.selectedCompany)?.Text || ''
    };

    session.LoginDept = {
      Code: oGbThis.selectedDepartment,
      Text: oGbThis.filteredDepartmentList.find(d => d.Code === oGbThis.selectedDepartment)?.Text || ''
    };

    session.LoginBranch = {
      Code: oGbThis.selectedBranch,
      Text: oGbThis.branchList.find(b => b.Code === oGbThis.selectedBranch)?.Text || ''
    };

    session.FinancialYearObj = {
      Code: oGbThis.selectedFinancialYear,
      Text: oGbThis.FinancialYearList.find(f => f.Code === oGbThis.selectedFinancialYear)?.Text || ''
    };

    session.LoginGodown = {
      Code: oGbThis.selectedGodown,
      Text: oGbThis.filteredGodownList.find(g => String(g.Code) === String(oGbThis.selectedGodown))?.Text || ''
    };

    if (!oGbThis.loginGodownEnabled) session.LoginGodown = { Code: '-1', Text: '' };
    session.FinancialYear = session.FinancialYearObj.Text;
    session.IsSessionSelectionComplete = false;

    oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(session));

    let lReadyToCallApi = false, sContext = 'SaveLegacySession';
    let oDataInPackets: any = {
      legacySessionId: session.LegacySessionId,
      CompanyCode: oGbThis.selectedCompany,
      CompanyText: oGbThis.CompanyList.find(c => c.Code === oGbThis.selectedCompany)?.Text || '',
      BranchCode: oGbThis.selectedBranch,
      BranchText: oGbThis.branchList.find(b => b.Code === oGbThis.selectedBranch)?.Text || '',
      GodownCode: session.LoginGodown.Code,
      GodownText: session.LoginGodown.Text,
      DepartmentCode: oGbThis.selectedDepartment,
      DepartmentText: oGbThis.filteredDepartmentList.find(d => d.Code === oGbThis.selectedDepartment)?.Text || '',
      FinancialYearCode: oGbThis.selectedFinancialYear,
      FinancialYearText: oGbThis.FinancialYearList.find(f => f.Code === oGbThis.selectedFinancialYear)?.Text || ''
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result === 1) {
        let savedSession: any;
        try {
          savedSession = JSON.parse(oApiResponse.DataOutPackets?.UpdatedSession || '{}');
        } catch {
          savedSession = {};
        }
        if (oGbThis.loginGodownEnabled && String(savedSession.LoginGodown?.Code) !== String(session.LoginGodown.Code)) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, 'Godown selection was not saved. Please contact your administrator.', 'head');
          return;
        }
        savedSession.IsSessionSelectionComplete = true;
        if (!oGbThis.oLocalStorageService.isSessionSelectionComplete(savedSession)) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, 'Login selections were not saved. Please sign in again.', 'head');
          return;
        }
        oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(savedSession));
        console.log('Session inserted into DB after dropdown selection.');
        oGbThis.router.navigate(['/App/home'], { replaceUrl: true });
      } else {
        ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg || 'Unable to save session. Please try again.', 'head');
        console.error('Error saving session to DB:', oApiResponse.ErrorMsg);
      }
    });

    console.log("Updated LegacySessionData:", session);
  }

   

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
