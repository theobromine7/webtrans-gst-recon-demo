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
let sGbComponentId = 'LGT_USERROLE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-roleentry',
  templateUrl: './roleentry.component.html',
  styleUrls: ['./roleentry.component.css']
})
export class RoleentryComponent implements OnInit {
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }
@ViewChildren('btnaddcomponent', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgHead: string = '';
  sUxMsgMode_head: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  lDirectPrintNewUser: boolean = true;
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsUserTypeDisabled: boolean = false;
  filteredDeviceTypes: any[] = []; 
  DetailEmptyRecord: any = {};
  oUserDetailEmptyRecord: any = {};
  oComponentDetailEmptyRecord:any={};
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
    sGbLegacySessionId = params['LegacySessionId'],
    sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    if (sGbEntityRowId === '-1') {

    }
    oGbThis.getEntryPageData();
}
getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "USER_ROLE",
        "EntityRowId": sGbEntityRowId
    };
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        
        oGbThis.sDetailComEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
        oGbThis.ComDetailEmptyRecord = JSON.parse(oGbThis.sDetailComEmpty);
        console.log("DetailEmptyRecord", oGbThis.ComDetailEmptyRecord);
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        console.log('oDataEntity',oGbThis.oDataEntity);
        
         oGbThis.oDataEntity.userrole.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
         oGbThis.oDataEntity.userrole.CreatedDate = new Date();
         oGbThis.oDataEntity.userrole.CreatedUserIP = oGbThis.oLocalIP;
        if (sGbEntityRowId == '-1'){

        }
        else{
          oGbThis.oDataEntity.userrole.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.userrole.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
          oGbThis.oDataEntity.userrole.UpdatedIP = oGbThis.oLocalIP;
          oGbThis.oDataEntity.userrole.Updateddate = oGbThis.Currentdatetime;
        }
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        oGbThis.oDataEntity.userrole.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.userrole.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.userrole.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.userrole.CreatedDate = oGbThis.Currentdatetime;

       // console.log('oDataEntity', oGbThis.oDataEntity);
        console.log("Data", oGbThis.oDataEntity);
      });

}
ngAfterViewInit() {
   console.log('from ngAfterViewInit()');
}


    //Combo Boxes
ngAfterViewChecked() {
      oGbThis = this;
      if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
        console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
        oGbThis.nComboSetupStage = 1;
       oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
      oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
                  
      }
    }
comboDialogSetupDoneCallBack(): void {
      let sLoadMsg: string = '';
      oGbThis.nComboSetupStage = 2;
      $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
      $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.userrole)) {
        sLoadMsg = "Please enter data to create new User entry";
  
      } else {
        sLoadMsg = "Selected record is open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, oGbThis);
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.userrole)) {
        sLoadMsg = "Please enter data to create new indent entry";
      } else if (oGbThis.oDataEntity.IsDisableModify) {
        sLoadMsg = "Selected User is Link to User or closed, loaded data cannot be modified and saved";
      } else {
        sLoadMsg = "Selected User is open, loaded data can be modified and saved";
      }
    }
  getExcludeRowIdsForLhs(): string {
      let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.compoRolemapping),
        aLhsRowIds: string[] = [],
        sLhsRowIds: string = "";

      aLhsDetails.forEach(function (oLhsDetail: any) {
        const sCode = String(oLhsDetail?.Component?.Code ?? '').trim();
        if (sCode && sCode !== '-1' && sCode !== '0') {
          aLhsRowIds.push(sCode);
        }
      });
      sLhsRowIds = aLhsRowIds.join();

      return sLhsRowIds;
    }
comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
      let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
      switch (oSearchDataSpec.ConfigId) {
        case 'SelectComponentForUserRole':
          // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
          oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForLhs();
          // lgt_sp_SelectComponent already excludes by exact row id. The framework's
          // post-filter matches ids as substrings of the CSV, so id 29 is dropped by "2229".
          oSearchDataSpec.ProcessExcludeRowIds = false;
          break;
  
      }
      return oSearchDataSpec;
    }




comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
      let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
      let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';
  
      if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
      switch (sSearchDataConfigId) {
        case 'SelectComponentForUserRole':
          aSelectedRecords.forEach(oSelectedRecord => {
          let oComponentDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.ComDetailEmptyRecord));
          oComponentDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oComponentDetailEmptyRecord.Component.Code= oSelectedRecord.Code;
          oComponentDetailEmptyRecord.Component.Text= oSelectedRecord.Text;
          oComponentDetailEmptyRecord.Description= oSelectedRecord.description;
          oGbThis.oDataEntity.compoRolemapping.push(oComponentDetailEmptyRecord);
        console.log("Details",oGbThis.oDataEntity.compoRolemapping);
        console.log("Selectedrecord",oGbThis.oDataEntity.aSelectedRecords);
        })
         sComboTargetId = 'btnaddcomponent';
        break;
      default:
      }
    }
addDebugInfo(sDebugText: string) {
      oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
    }
addInvoice(): void {
      const modalCloseButton = document.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
      if (modalCloseButton) {
        modalCloseButton.click();
      }
       console.log('Updated selectedRows:', this.selectedRows);
      if (Array.isArray(oGbThis.oDataEntity.userrole)) {
        oGbThis.oDataEntity.LrDetails.forEach((record) => {
          // Use the provided function to check if the record is marked as deleted
          if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
            console.log('Skipping deleted record:', record);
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
                  console.error(oApiResponse.ErrorMsg);
                  ManageMsgPanel.showScreenMessage(MsgType.Error, 'Role Already Exit ', oGbThis);
                } else {
                  console.log("datapass", oApiResponse);
                  //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                  //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
                  ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"]);
                  oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

                  let sRoutePath: string = "/roleviewlist";
                  oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
                  .afterClosed().subscribe(() => {
                  if (sGbEntityRowId > '0') {
                    sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
                   
                  } else if (sGbEntityRowId === '-1') {
                    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                      oGbThis.oRouter.navigate(
                        [sRoutePath], {
                        queryParams: { EntityRowId: sGbEntityRowId , LegacySessionId: sGbLegacySessionId}, queryParamsHandling: null
                      }
                      );
                    });
                  } else {
                    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null });
                  }
                });
                  console.log('Data saved successfully:', oApiResponse.DataOutPackets);
                }
                oGbThis.isSubmitting = false;
              });
            } else {
              oGbThis.isSubmitting = false;
            }


  }

validateForm(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.userrole?.UserRole, name: 'Role' },
      { textValue: oGbThis.oDataEntity?.userrole?.Title, name: 'Discription' },
  
    ];
    // Check required fields
    for (const field of requiredFields) {
      const { textValue, name } = field;
    // Check for empty or invalid text fields
      if (textValue === null || textValue.trim() === '') {
        return name; // Return the first invalid text field name
      }

     
    }
    const requiredField = [
     
    ];
    // Validate each required field
    for (const field of requiredField) {
      const { value, name, isNumeric, minValue, maxValue } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        return name;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0))&& (isNaN(value) || value > (maxValue || 0))) {
        return name;
      }
    }
// If all validations pass, return null
    return null;
  }

onClickGoToUserEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "roleentry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sGbEntityRowId , LegacySessionId: sGbLegacySessionId}, queryParamsHandling: null
      }
      );
    });
  }
  onClickGoToViewList(): void {
    this.oRouter.navigate(
      ['/roleviewlist'],
      {
        queryParams: { EntityRowId: sGbEntityRowId , LegacySessionId: sGbLegacySessionId}, queryParamsHandling: null
      }
    );
  }
getFilteredComponentDetails() {
    return oGbThis.oDataEntity.compoRolemapping.filter(
      (ucomponent) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(ucomponent)
    );
  }

onRemoveComponentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
      if (confirmation) {
        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.compoRolemapping);
      }}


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
