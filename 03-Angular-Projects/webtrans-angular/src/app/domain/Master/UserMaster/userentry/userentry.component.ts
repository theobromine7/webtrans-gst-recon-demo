import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType, ObjectDateTime } from 'src/app/framework/core/core-models';


let sGbComponentId = 'LGT_USER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbUserEnableDisableDataMatrix: any = {};
let ManageUserTypeState: any = {};
let ManageUserGcDataActions: any = {};
let ManageUserSummary: any = {};
let ManageUserClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};

@Component({
  selector: 'app-userentry',
  templateUrl: './userentry.component.html',
  styleUrls: ['./userentry.component.css']
})
export class UserentryComponent implements OnInit {
   @HostListener('paste', ['$event'])
    onPaste(event: ClipboardEvent) {
      const input = event.target as HTMLInputElement;
      const clipboardData = event.clipboardData?.getData('text');
      if (!input || !clipboardData) return;
  
      const isDateInput = input.type === 'date';
      const isDatetimeInput = input.type === 'datetime-local';
      if (!isDateInput && !isDatetimeInput) return;
  
      const rawText = clipboardData.trim();
      const parsedDate = this.oRafaiOrmWrapper.parseDateString(rawText);
      if (!parsedDate) return;
  
      // Use shared formatter
      let formattedValue = '';
      if (isDateInput) {
        formattedValue = parsedDate.toISOString().slice(0, 10); // YYYY-MM-DD 
      } else if (isDatetimeInput) {
        formattedValue = this.oRafaiOrmWrapper.formatDateForDatetimeLocal(parsedDate); // ✅ USE IT HERE
      }
  
      event.preventDefault();
      input.value = formattedValue;
      input.dispatchEvent(new Event('input', { bubbles: true }));
    }
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }
  @ViewChildren('Party,btnSelectforuserrole,btnSelectforlocation,btnaddbranch,btnadddepartment', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgHead: string = '';
  sUxMsgMode_head: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData|null = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  lDirectPrintNewUser: boolean = true;
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsUserTypeDisabled: boolean = false;
  filteredDeviceTypes: any[] = [];
  DetailEmptyRecord: any = {};
  oUserDetailEmptyRecord: any = {};
  oUserLocationList: any[] = [{}];
  oBranchList: any[] = [{}];
  branch: any[] = [{}];
  location: any[] = [{}];
  CustomerNameCode_Code;

  public tableHeaders: string[] = [];
  public tableHeaders2: string[] = [];
  tblheader: string[] = [];
  totalAmount: number = 0;
  tableData = [
    {
      row_id: '',
      isSelected: false,
    },
  ];
  selectedRows: any[] = [];
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    if (sGbEntityRowId === '-1') {

    }
    oGbThis.getEntryPageData();
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "AllConrForGodownBranchwise,ADDRESS_COMPARE,ActWt_cond_chk,Arco_STAX_cond,AutoWeight,BII_RECEIPTDATELOCK,CFT_BASE_FT_OR_INCH,COD_Amount,Chargedwt_cond_chk,Chk_Party_CreditPeriod,Clear_lr_Party_flds,Cntr_toBranch,ContractRateCompare,DelAtDisabled,FOV_Branch,FOV_value,GCPayableCond,GC_payable_by_Cond,GcPayableByEnable,IS_DATA_ACCESS_APPL,InvValue_cond_chk,Inv_No_cmp,Inv_Value_cmp,IsRouteComp,Jumping_Lr,LRChargesAmount,LR_INVNO_LENGTH,LR_INVNo_Duplicate,LR_InvNo_Val,LR_SP,LrUpdate,MAX_ITEM_IN_LR,MAX_SEARCH_PAGE_ROWS,MENUXML,Manually_Del_At,ODASALESCONTRACTKMWISE,ODC_BRANCH,PAIDLRSERTAXFORBATCO,PARTYWISE,PartyContractUnit,PreventDoublePrint,ReverseCollDel,SERIES_LENGTH,SaleCntrODA,ScheduledDateLog,Service_tax,TBBHide_cond_chk,Tolerance,Tolerance_Enable,UPDATE_LR_SP,consgmt_contract_unitwise,default_contract_chrge,hideTBBrateFromLR,lr_CFT_default_value,lr_cc_attach,lr_fov_Self_value,lr_fov_Transporter_value,lr_self,removepostback,sale_freight_0_applicable,shedule_date_masterwise,JWF-LR-SAVE-QUEUE,JWF-LR-PAGE-TYPE,JWF-LRDTLS-CUSTOM-ITEMDESC,JWF-LRDTLS-CUSTOM-ONKAR,JWF-LRDTLS-CUSTOM-CHIRAG,JWF-MANUAL-PINCODE,GST_EFFECTIVE_DATE,E_WAY_BILL_SAME_STATE,E_WAY_BILL,JWF-SHOW-PARKED-VEHICLES,JWF-CANCEL-GC-ENTRY-ENABLED,MALL,MODERN TRADE,CHECKEWAYBINNNO,JWF_COMPARE_EWAYBILL_GST,JWF_LR_GENERATE_EWAYBILLNO",
      "AppListRefNames": "USER_ROLE",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log(oGbThis.oDataEntity);
      oGbThis.sDetailLocEmpty = oApiResponse.DataOutPackets["LocationEmptyRecord"];
      oGbThis.LocDetailEmptyRecord = JSON.parse(oGbThis.sDetailLocEmpty);

      oGbThis.sDetailBrnEmpty = oApiResponse.DataOutPackets["BranchEmptyRecord"];
      oGbThis.BrnDetailEmptyRecord = JSON.parse(oGbThis.sDetailBrnEmpty);

      oGbThis.sDetailDeptEmpty = oApiResponse.DataOutPackets["DepartmentEmptyRecord"];
      oGbThis.DeptDetailEmptyRecord = JSON.parse(oGbThis.sDetailDeptEmpty);

      oGbThis.sDetailUserRole = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.UserRoleEmptyRecord = JSON.parse(oGbThis.sDetailUserRole);


      //console.log("DetailEmptyRecord", oGbThis.oUserDetailEmptyRecord);


      if (sGbEntityRowId == '-1'){

      }
      else{
        oGbThis.oDataEntity.user.UpdatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.user.UpdatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.user.UpdateDate = oGbThis.Currentdatetime;

      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.oDataEntity.user.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.user.CreatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.user.CreateDate =oGbThis.Currentdatetime;
      oGbThis.oDataEntity.user.LastLoginDate=oGbThis.Currentdatetime;



      // console.log('oDataEntity', oGbThis.oDataEntity);
      // console.log("Data", oGbThis.oDataEntity);
    });
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }
  //Combo Boxes
  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
     // console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  getExcludeRowIdsForUser(): string {
    let aUserDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.userRolemapping),
      aUserRowIds: string[] = [],
      sUserRowIds: string = "";

      aUserDetails.forEach(function (oUserDetail: any) {
      if (oUserDetail?.UserRoleRowId?.Code) {
        aUserRowIds.push(oUserDetail.UserRoleRowId.Code);
      }
    });
    sUserRowIds = aUserRowIds.join();

    return sUserRowIds;
  }
  getExcludeRowIdsForLoc(): string {
    let aLocDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.location),
      aLocRowIds: string[] = [],
      sLocRowIds: string = "";

      aLocDetails.forEach(function (oLocDetail: any) {
      if (oLocDetail?.UserLocation?.Code) {
        aLocRowIds.push(oLocDetail.UserLocation.Code);
      }
    });
    sLocRowIds = aLocRowIds.join();

    return sLocRowIds;
  }
  getExcludeRowIdsForBran(): string {
    let aBranDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.branch),
      aBranRowIds: string[] = [],
      sBranRowIds: string = "";

      aBranDetails.forEach(function (oBranDetail: any) {
      if (oBranDetail?.UserBranch?.Code) {
        aBranRowIds.push(oBranDetail.UserBranch.Code);
      }
    });
    sBranRowIds = aBranRowIds.join();

    return sBranRowIds;
  }
  getExcludeRowIdsForDept(): string {
    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.department),
      aDeptRowIds: string[] = [],
      sDeptRowIds: string = "";

      aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.UserDepartment?.Code) {
        aDeptRowIds.push(oDeptDetail.UserDepartment.Code);
      }
    });
    sDeptRowIds = aDeptRowIds.join();

    return sDeptRowIds;
  }
  // getExcludeRowIds(): string {
  //   let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.userRolemapping),
  //       aLocDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.location),
  //       aBranchDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.branch),
  //       aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.department),


  //       aLhsRowIds: string[] = [],
  //       sLhsRowIds: string = "";
  
  //   // Add UserRoleRowId.Code from userRolemapping
  //   aLhsDetails.forEach(function (oLhsDetail: any) {
  //     if (oLhsDetail?.UserRoleRowId?.Code) {
  //       aLhsRowIds.push(oLhsDetail.UserRoleRowId.Code);
  //     }
  //   });
  
  //   // Add UserRoleRowId.Code from location details
  //   aLocDetails.forEach(function (oLocDetail: any) {
  //     if (oLocDetail?.UserLocation?.Code) {
  //       aLhsRowIds.push(oLocDetail.UserLocation.Code);
  //     }
  //   });
  //   aBranchDetails.forEach(function (oBranchDetail: any) {
  //     if (oBranchDetail?.UserBranch?.Code) {
  //       aLhsRowIds.push(oBranchDetail.UserBranch.Code);
  //     }
  //   });
  //   aDeptDetails.forEach(function (oDeptDetail: any) {
  //     if (oDeptDetail?.UserDepartment?.Code) {
  //       aLhsRowIds.push(oDeptDetail.UserDepartment.Code);
  //     }
  //   });

    

  
  //   // Optional: filter out rowIds if they meet a specific deletion condition
  //   // Example: exclude rowIds that are to be deleted (you can modify this logic)
  //   // aLhsRowIds = aLhsRowIds.filter(id => !idsToDelete.includes(id));
  
  //   sLhsRowIds = aLhsRowIds.join(',');
  
  //   return sLhsRowIds;
  // }
  
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.user)) {
      sLoadMsg = "Please enter data to create new User entry";

    } else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, oGbThis);
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.user)) {
      sLoadMsg = "Please enter data to create new indent entry";
    } else if (oGbThis.oDataEntity.IsDisableModify) {
      sLoadMsg = "Selected User is Link to User or closed, loaded data cannot be modified and saved";
    } else {
      sLoadMsg = "Selected User is open, loaded data can be modified and saved";
    }
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectUserRoleForMaster':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code; @
        //oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code; 
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForUser();
        break;
        case 'SelectLocationForUser':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code; @
        //oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code; 
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForLoc();
        break;
        case 'SelectBranchForUser':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code; @
        //oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code; 
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForBran();
        break;
        case 'SelectDepartmentForUser':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code; @
        //oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code; 
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForDept();   
        break;
    }
    return oSearchDataSpec;
  }

  
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectLocationForUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oLocationDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.LocDetailEmptyRecord));
          oLocationDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

           oLocationDetailEmptyRecord.UserLocation.Code = oSelectedRecord.Code;
           oLocationDetailEmptyRecord.UserLocation.Text = oSelectedRecord.Text;

          //  oLocationDetailEmptyRecord.CustomerName.CustomerNameCode = oSelectedRecord.Code;
          //  oLocationDetailEmptyRecord.CustomerName.CustomerNameText = oSelectedRecord.Text;
        

          oGbThis.oDataEntity.location.push(oLocationDetailEmptyRecord);
          //console.log("Details", oGbThis.oDataEntity.location);
          //console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnSelectforlocation';
        break;
      case 'SelectBranchForUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.BrnDetailEmptyRecord));
          oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

          oNewDetailEmptyRecord.UserBranch.Code = oSelectedRecord.Code;
          oNewDetailEmptyRecord.UserBranch.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.branch.push(oNewDetailEmptyRecord);
          //console.log("Details", oGbThis.oDataEntity.branch);
          //console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnaddbranch';
        break;

        case 'SelectDepartmentForUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDeptDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.DeptDetailEmptyRecord));
          oNewDeptDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

          oNewDeptDetailEmptyRecord.UserDepartment.Code = oSelectedRecord.Code;
          oNewDeptDetailEmptyRecord.UserDepartment.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.department.push(oNewDeptDetailEmptyRecord);
          //console.log("Details", oGbThis.oDataEntity.department);
         // console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnadddepartment';
        break;

        case 'SelectUserRoleForMaster':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewUserRoleEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.UserRoleEmptyRecord));
          oNewUserRoleEmptyRecord.RowId = UtilityService.getRandomRowId();

          oNewUserRoleEmptyRecord.UserRoleRowId.Code = oSelectedRecord.Code;
          oNewUserRoleEmptyRecord.UserRoleRowId.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.userRolemapping.push(oNewUserRoleEmptyRecord);
         // console.log("Details", oGbThis.oDataEntity.userRolemapping);
          //console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnSelectforuserrole';
        break;

       case 'SelectPartyForUser':
        oGbThis.oDataEntity.user.Party.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.user.Party.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Party';
        break;
      default:
    }
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'USER_ROLE':
        const USER_ROLE = oGbThis.oAppDataLists.USER_ROLE.find(
          (option) => option.Code === oGbThis.oDataEntity.user.UserToUserRole.Code
        );
        if (USER_ROLE) {
          oGbThis.oDataEntity.user.UserToUserRole.Text = USER_ROLE.Text;
        }
       // console.log('package type', oGbThis.oDataEntity.user.UserToUserRole.Code, oGbThis.oDataEntity.user.UserToUserRole.Text);
        break;
      default:
    }
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  addInvoice(): void {
    // Filter selected rows from oData
    const modalCloseButton = document.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
    if (modalCloseButton) {
      modalCloseButton.click();
    }
    //console.log('Updated selectedRows:', this.selectedRows);
    if (Array.isArray(oGbThis.oDataEntity.user)) {
      oGbThis.oDataEntity.LrDetails.forEach((record) => {
        // Use the provided function to check if the record is marked as deleted
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
         // console.log('Skipping deleted record:', record);
          return;
        }
      });
    }

  }

  addRows(newRows: any[]): void {
    newRows.forEach((row) => {
      this.tableData.push({ ...row, isSelected: false });
    });
  }
  isSubmitting: boolean = false;
  onSubmitUserForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph },
      sContext = "saveEntityGraph";
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`);
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
    
          oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
            if (oApiResponse.Result < 0) {
             // console.error(oApiResponse.ErrorMsg);
              ManageMsgPanel.showScreenMessage(MsgType.Error, 'Login Id Already Exit ', oGbThis);
            } else {
             // console.log("datapass", oApiResponse);
              //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
              //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
              ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"]);
              oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
              let sRoutePath: string = "/userentry";
              oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
               
              } else if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                  }
                  );
                });
              } else {
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null });
              }
            });
             // console.log('Data saved successfully:', oApiResponse.DataOutPackets);
            }
            oGbThis.isSubmitting = false;
          });
        } else {
          oGbThis.isSubmitting = false;
        }
  }
  validateForm(): string | null {
    const passwordPattern = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$/;
    const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$/;
    const mobilePattern = /^[0-9]{10}$/; // Only digits, exactly 10 characters
    // const requiredFields = [
    //   { textValue: oGbThis.oDataEntity?.user?.LoginId, name: 'Login ID' },
    //   { textValue: oGbThis.oDataEntity?.user?.Password, name: 'Password' },
    //   { textValue: oGbThis.oDataEntity?.user?.Retypepassword, name: 'Retype Password' },
    //   //{ textValue: oGbThis.oDataEntity?.user?.UserToUserRole?.Text, codeValue: oGbThis.oDataEntity?.user?.UserToUserRole?.Code, name: 'User role' },
    //   { textValue: oGbThis.oDataEntity?.user?.FirstName, name: 'FirstName' },
    //   { textValue: oGbThis.oDataEntity?.user?.LastName, name: 'LastName' },
    //   { textValue: oGbThis.oDataEntity?.user?.Email, name: 'Email' },
    // ];
    // Check required fields
    // for (const field of requiredFields) {
    //   const { textValue, codeValue, name } = field;

    //   // Check for empty or invalid text fields
    //   if (textValue === null || textValue.trim() === '') {
    //     return name; // Return the first invalid text field name
    //   }

    //   // Check for invalid code fields (e.g., -1 or 0)
    //   if (codeValue !== null && (codeValue === -1 || codeValue === 0)) {
    //     return name; // Return the first invalid code field name
    //   }
    // }
    const requiredField = [
      { value: oGbThis.oDataEntity?.user?.LoginId, name: 'LoginId'},
      { value: oGbThis.oDataEntity?.user?.Password, name: 'Password' },
      { value: oGbThis.oDataEntity?.user?.Retypepassword, name: 'Retype Password' },
      { value: oGbThis.oDataEntity?.user?.FirstName, name: 'FirstName' },
      { value: oGbThis.oDataEntity?.user?.LastName, name: 'LastName' },
      { value: oGbThis.oDataEntity?.user?.Email, name: 'Email' },
      { value: oGbThis.oDataEntity?.user?.MobileNumber, name: 'MobileNumber', isNumeric: true, minValue: 10, maxValue: 10 },
    ];
    // Validate each required field
    for (const field of requiredField) {
      const { value, name, isNumeric, minValue, maxValue } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        return name;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0)) && (isNaN(value) || value > (maxValue || 0))) {
        return name;
      }
    }
     // Validate password
     const password = oGbThis.oDataEntity?.user?.Password;
     const retypePassword = oGbThis.oDataEntity?.user?.Retypepassword;
     if (password && !passwordPattern.test(password)) {
       return 'Invalid Password: Must be 8 characters long, include uppercase, lowercase, a number, and a special character';
     }
 
     if (password && retypePassword && password !== retypePassword) {
       return 'Passwords do not match';
     }
    // Validate email format
    const email = oGbThis.oDataEntity?.user?.Email;

    if (email && !emailPattern.test(email)) {
      return 'valid Email';
    }
   

    // Validate mobile number
    const mobileNumber = oGbThis.oDataEntity?.user?.MobileNumber;

    if (mobileNumber && !mobilePattern.test(mobileNumber)) {
      return 'Invalid Mobile Number';
    }
    // If all validations pass, return null
    return null;
  }
 
  onClickGoToViewList(): void {
    this.oRouter.navigate(
      ['/userlist'],
      {
        queryParams: { EntityRowId: sGbEntityRowId , LegacySessionId: sGbLegacySessionId}, queryParamsHandling: null
      }
    );
  }





  validateMobileInput(event: KeyboardEvent) {
    const inputChar = String.fromCharCode(event.keyCode);
    if (!/^\d$/.test(inputChar)) {
      event.preventDefault(); // Prevent non-numeric input
    }
  }

  limitMobileInput() {
    if (oGbThis.oDataEntity.user.MobileNumber) {
      oGbThis.oDataEntity.user.MobileNumber = oGbThis.oDataEntity.user.MobileNumber.replace(/\D/g, '').slice(0, 10);
    }
  }
 onClickGoToUserEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "userentry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  getFilteredLocationDetails() {
    return oGbThis.oDataEntity.location.filter(
      (CUSTlocation) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(CUSTlocation)
    );
  }

  onRemoveLocationDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.location);
    }
  }
  getFilteredbranchDetails() {
    return oGbThis.oDataEntity.branch.filter(
      (ubranch) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(ubranch)
    );
  }

  onRemoveBranchDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.branch);
    }
  }

getFilteredDepartmentDetails() {
    return oGbThis.oDataEntity.department.filter(
      (udepartment) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(udepartment)
    );
  }

  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.department);
    }
  }


  getFilteredUserRoleDetails() {
    return oGbThis.oDataEntity.userRolemapping.filter(
      (userrole) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(userrole)
    );
  }

  onRemoveUserRoleDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.userRolemapping);
    }
  }

  processEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';
      if(sGbEntityRowId > '-1'){
        lRetValue=true;
      }
    return lRetValue;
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




