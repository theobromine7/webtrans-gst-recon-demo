import { ChangeDetectorRef, Component, ElementRef, HostListener, NgZone, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
//import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
//import { UtilityService } from 'src/app/framework/core/utility.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';


let sGbComponentId = 'LGT_COSTCENTER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbGdmEnableDisableDataMatrix: any = {};

let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};

const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-cost-center-entry',
  templateUrl: './cost-center-entry.component.html',
  styleUrls: ['./cost-center-entry.component.css']
})
export class CostCenterEntryComponent implements OnInit {


  isEditMode: boolean = false;
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
    , private cdr: ChangeDetectorRef, private zone: NgZone
  ) { }
  @ViewChildren('ToBranch,FromBranch,Category_name', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();

  }

  aReportingBranches: ObjectReference[] = [];


  lIsGcAddingWithScanner: boolean = false;
  sScannedGcNo: string = '';


  DetailEmptyRecord: any;
  sDetailEmpty: string;
  opartEmptyRecord: any = {};
  sFilterGcBy: string = "";
  sSearchGcInGdmTable: string = "";
  oGdmDataEntity: any = {};
  oGdmDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};

  oRouteDetail: any = {};

  lIsGdmTypeDisabled: boolean = false;
  oDataEntity: any = {};


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId']

      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getCostcenterEntryPageData();
    });

  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "CostCenterEntry";
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
  onClickGoToCostCenterList(oEvent: any) {
    let sRoutePath: string = "CostCenterViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }

  ngAfterViewChecked() {
    oGbThis = this;

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CostCentermaster)) {
      sLoadMsg = "Please enter data to create new  Cost Center   entry";
    } else if (oGbThis.oDataEntity.CostCentermaster.IsDisableModify) {
      sLoadMsg = "Selected Cost Center entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Cost Center Charge entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');

  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      // case 'SelectCustomerForCityZoneDetail':
      //   //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      case 'SelecCategoryForCostCenter':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;

        //oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.oDataEntity.CtyZoneDetail[].City.Code || '-1';
        // Collect all city codes from CtyZoneDetail array
        // const excludeCodes = (oGbThis.oDataEntity.CostCentermaster
        //   || [])
        //   .map(detail => detail.HSN_CODE?.Code)          // take each City.Code
        //   .filter(Code => Code)                      // remove null/undefined/empty
        //   .join(',');                                // join into CSV string

        // Set into custom search params, fallback to '-1' if no codes found
        //oSearchDataSpec.CustomSearchParms['ExcludeCode'] = excludeCodes || '-1';
        // console.log("ExcludeCode", excludeCodes)
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code; @
        //oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code; 
        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForBran();
        break;
      default:
    }

    return oSearchDataSpec;
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelecCategoryForCostCenter':
        oGbThis.oDataEntity.CostCentermaster.CostCategory = oEmptyFk;
        sFieldName = 'Category_name';
        break;

      default:
    }
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelecCategoryForCostCenter':
        oGbThis.oDataEntity.CostCentermaster.CostCategory.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.CostCentermaster.CostCategory.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Category_name';
        break;
      // case 'SelectCustomerForCityZoneDetail':
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Code = aSelectedRecords[0].Code;
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'City';
      //   break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  onFormChangeEvent(oEvent: any) {
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  getCostcenterEntryPageData(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_COSTCENTER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("DropdownList", oGbThis.oAppDataLists);

      if (sGbEntityRowId == '-1') {
        ManageMsgPanel.showScreenMessage('info', "Please enter page data to create new Cost Center entry", oGbThis);

      }
      else {
        ManageMsgPanel.showScreenMessage('info', "Existing Data Load on Page", oGbThis);

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // if (oGbThis.oDataEntity?.CostCentermaster?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CostCentermaster);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter page data to create new part entry" : "Existing part data loaded on page";

      //   } 

      //   else if(oGbThis.oDataEntity?.CostCentermaster?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.CostCentermaster);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter part data to create new Route entry" : "Existing Part data loaded on page";

      //   }
      // else {
      //     sLoadMsg = "Part data not found or incomplete.";
      // }

      //sLoadMsg = (lIsNewEntity) ? "Please enter Part data to create new Part entry" : "Existing Part data loaded on page";
    });
  }
  // onApplistDropchange(dp: string) {
  //   switch (dp) {


  //     // case 'ITEM_NATURE':
  //     //   const ITEM_NATURE = oGbThis.oAppDataLists.ITEM_NATURE.find(
  //     //     (option) => option.Code === oGbThis.oDataEntity.CostCentermaster.ItemNature.Code
  //     //   );
  //     //   if (ITEM_NATURE) {
  //     //     oGbThis.oDataEntity.CostCentermaster.item_nature.Text = ITEM_NATURE.Text;
  //     //   }
  //     //   console.log('ITEM Type ', oGbThis.oDataEntity.CostCentermaster.ItemNature.Code, oGbThis.oDataEntity.CostCentermaster.ItemNature.Text);

  //     //   break;


  //     default:
  //   }
  // }
  // processcnEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = false,
  //     lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

  //   switch (sControlId) {
  //     case 'Gst':
  //       if (!oGbThis.oDataEntity.partyMaster.IsGstApplicable) {
  //         lRetValue = true;
  //       }
  //       break;
  //     case 'PartyType':
  //       if (this.isEditMode) {
  //         lRetValue = true;
  //       }
  //       break;
  //     default:
  //   }
  //   return lRetValue;
  // }


  isSubmitting: boolean = false;
  onSubmitCostForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    const sUserEntryCostEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryCostEntityGraph };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CostCentermaster);

    const operationMessage = lIsNewDataEntity ? "Cost Center added successfully!" : "Cost Center updated successfully!";

    const validationResult = oGbThis.Managepresavevalidation();

    if (validationResult) {
      if (validationResult.type === 'required') {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select ${validationResult.message}.`,
          oGbThis
        );
      } else {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          validationResult.message,
          oGbThis
        );
      }

      oGbThis.isSubmitting = false;
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_COSTCENTER',
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          //  BACKEND ERROR CHECK FIRST
          if (oApiResponse.Result < 0 || oApiResponse?.DataOutPackets?.IsValid === 0) {

            const backendMsg =
              oApiResponse?.DataOutPackets?.Message ||
              oApiResponse?.ErrorMsg ||
              oApiResponse?.DataOutPackets?.StatusMsg ||
              'Validation failed while saving Cost Center.';

            ManageMsgPanel.showScreenMessage(MsgType.Error, backendMsg, oGbThis);

            console.error(backendMsg);

            this.isSubmitting = false;
            return;
          }

          // SUCCESS FLOW ONLY IF NO ERROR
          oGbThis.oComboDialogService.openInfoDialog(
            lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
            lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
            oApiResponse.DataOutPackets["StatusMsg"],
            ['ok']
          ).afterClosed().subscribe(() => {

            console.log("datapass", oApiResponse);

            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

            if (sGbEntityRowId == '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
            }

            ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

          });

          this.isSubmitting = false;
        }
      );

    } else {
      this.isSubmitting = false;
    }
  }
  validateSpecialCharacters(value: string | undefined, fieldName: string): string | null {

    if (!value) {
      return null;
    }

    // Base allowed chars: letters, numbers, _ & %
    let allowedRegex = /^[a-zA-Z0-9_&% ]+$/;
    let invalidCharRegex = /[^a-zA-Z0-9_&% ]/g;


    //  Title: spaces allowed, @ NOT allowed (default regex applies)

    if (!allowedRegex.test(value)) {
      const invalidChars = value.match(invalidCharRegex) || [];
      const uniqueChars = [...new Set(invalidChars)].join(' ');
      return `${fieldName} contains invalid character(s): (${uniqueChars})`;
    }

    return null;
  }

  validateForm(): { type: 'required' | 'invalid'; message: string } | undefined {

    const requiredFields = [
      {
        textValue: oGbThis.oDataEntity?.CostCentermaster?.Name,
        codeValue: oGbThis.oDataEntity?.CostCentermaster?.Name,
        name: 'Name'
      },
      {
        textValue: oGbThis.oDataEntity?.CostCentermaster?.CostCategory?.Text,
        codeValue: oGbThis.oDataEntity?.CostCentermaster?.CostCategory?.Code,
        name: 'Cost Category'
      }
    ];

    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      const value = (textValue ?? '').toString();

      // Required validation
      if (!value || value.trim() === '' || value.trim() === 'Please select') {
        return { type: 'required', message: name };
      }

      // Invalid code validation
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === '-1')) {
        return { type: 'invalid', message: name };
      }
    }

    // Special character validation for Name
    const nameSpecialCharError = this.validateSpecialCharacters(
      oGbThis.oDataEntity?.CostCentermaster?.Name,
      'Name'
    );

    if (nameSpecialCharError) {
      return { type: 'invalid', message: nameSpecialCharError };
    }

    return undefined;
  }

  onSubmit() {
    const success = true;

    if (success) {
      this.oRouter.navigate(['CostCenterViewList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.CostCentermaster?.RowId || '-1',

        },
        queryParamsHandling: 'merge',
      });
    } else {
      this.oRouter.navigate(['CostCenterViewList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.CostCentermaster?.RowId || '-1',
          message: 'cost Not Added!',
        },
        queryParamsHandling: 'merge',
      });
    }
  }
  Managepresavevalidation(): { type: 'required' | 'invalid'; message: string } | undefined {

    const requiredFields = [
      {
        textValue: oGbThis.oDataEntity?.CostCentermaster?.Name,
        name: 'Name'
      },
      {
        textValue: oGbThis.oDataEntity?.CostCentermaster?.CostCategory?.Text,
        codeValue: oGbThis.oDataEntity?.CostCentermaster?.CostCategory?.Code,
        name: 'Cost Category'
      }
    ];

    for (const field of requiredFields) {

      const value = (field.textValue ?? '').toString();

      if (value.trim() === '' || value.trim() === 'Please select') {
        return { type: 'required', message: field.name };
      }

      if (field.codeValue !== undefined && (field.codeValue === -1 || field.codeValue === 0 || field.codeValue === '-1')) {
        return { type: 'invalid', message: field.name };
      }
    }

    const nameSpecialCharError = this.validateSpecialCharacters(
      oGbThis.oDataEntity?.CostCentermaster?.Name,
      'Name'
    );

    if (nameSpecialCharError) {
      return { type: 'invalid', message: nameSpecialCharError };
    }

    return undefined;
  }


}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'Cancel') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};