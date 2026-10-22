//import { Component, OnInit } from '@angular/core';
import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from '../../framework/core/localstorage.service';
import { RestApiService } from '../../framework/core/restapi.service';
import { UtilityService } from '../../framework/core/utility.service';
import { MatDialogRef } from '@angular/material/dialog';
import { authComponent } from '../auth.component';
import { AppComponent } from 'src/app/app.component';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, CoreSessionData, CoreSessionService } from 'src/app/framework/core/core-models';
import { Modal } from 'bootstrap';

let sGbComponentId = 'LGT_Auth';
let oGlobalData: any = {};
let oGbThis: any = null;
let sLegacySessionId: string = '';
let lGotWebtransParms: boolean = false;

@Component({
  selector: 'app-profile',
  templateUrl: './profile.component.html',
  styleUrls: ['./profile.component.css']
})
export class profileComponent implements OnInit {
  //showPasswordGrid: boolean = true;
  lPageDataLoaded: Promise<boolean>;
  oldPassword: string = '';
  newPassword: string = '';
  confirmPassword: string = '';
  showError: boolean = false;
  showSuccess: boolean = false;
  errorMessage: string = '';
  showPasswordGrid = true;
  passwordDisabled: boolean = true;

  firstName = '';
  lastName = '';
  showChangePasswordPopup = false;
  gmail = '';
  contactNumber = '';

  constructor(
    private router: Router,
     private oRestApiService: RestApiService,
     private oRoute: ActivatedRoute,
     private oLocalStorageService: LocalStorageService,
     private utilityService: UtilityService,
     public dialogRef: MatDialogRef<profileComponent>
 ) {}
   oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

   oDataEntity: any = {};
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.getEntryPageData();
  }
  
  // togglePasswordGrid() {
  //   //this.showPasswordGrid = !this.showPasswordGrid;
  //   this.passwordDisabled = !this.passwordDisabled;
  //   if(this.passwordDisabled==false)
  //   {
  //     this.oldPassword = '';
  //     this.newPassword = '';
  //     this.confirmPassword = '';
  //   }
  // }

  closepage(): void {
    this.dialogRef.close();
  }

  togglePasswordGrid() {
    this.passwordDisabled = !this.passwordDisabled; // Toggle between enable/disable
    if (this.passwordDisabled) {
      // If disabled, clear the input fields
      this.oldPassword = '';
      this.newPassword = '';
      this.confirmPassword = '';
    }
  }

  togglePasswordPopup() {
    this.showChangePasswordPopup = false;
  }
  
  changePassword(): void {
    if (this.newPassword !== this.confirmPassword) {
      this.showError = true;
      this.errorMessage = 'New Password & Confirm Password do not match!';
      return;
    }

    let sContext = 'changepassword';
    let oDataInPackets: any = {
      userid:oGbThis.oLogisticSessionData.LoginUser.Text,
      oldpassword: this.oldPassword,
      newpassword: this.newPassword,
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result === -1) {
        this.showError = true;
        this.errorMessage = oApiResponse.Message || 'Failed to change password!';
      } else {
        this.showSuccess = true;
        this.showError = false;
        // Optional: Redirect to login after 2 sec
        setTimeout(() => {
          this.router.navigateByUrl('/login');
        }, 2000);
      }
    });
  }
    getEntryPageData(): void {
      let lReadyToCallApi = false, sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "MOVEMENT_TYPE,TRANSPORT_MODE,LR_TYPES,TARRIF_TYPE,LR_PAYMENT_TYPES,MONTH,YEAR",
        "EntityRowId": oGbThis.oLogisticSessionData.LoginUser.Code
      };
  
      oGbThis.oRestApiService.getPostApiResponse('LGT_USER', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';
  
        console.log("fetching", oApiResponse);
        console.log("SD", oGbThis.oLogisticSessionData);
  
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        console.log("DataEntity", oGbThis.oDataEntity);
  
        oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
        oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
        oGbThis.sadvanceDetailEmpty = oApiResponse.DataOutPackets["AdvanceEmptyRecord"];
        oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
       
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        oGbThis.lPageDataLoadCompleted = true;
      });
    }


}
