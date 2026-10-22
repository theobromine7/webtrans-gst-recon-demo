import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { MatDialog } from '@angular/material/dialog';


let sGbComponentId = 'LGT_VEHICALTYPE';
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
  selector: 'app-vehical-type-entry',
  templateUrl: './vehical-type-entry.component.html',
  styleUrls: ['./vehical-type-entry.component.css']
})
export class VehicalTypeEntryComponent implements OnInit {

  isEditMode: boolean = false;
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService

  ) { }
  @ViewChildren('ToBranch,FromBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;


  aReportingBranches: ObjectReference[] = [];


  lIsGcAddingWithScanner: boolean = false;
  sScannedGcNo: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';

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
      oGbThis.getVehicalTypeEntryPageData();
    });

  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "VehicalTyppeEntry";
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
  onClickGoToVehicalTypeList(oEvent: any) {
    let sRoutePath: string = "VehicalTypeList";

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
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.VehicalType)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');


  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      // case 'SelectCustomerForCityZoneDetail':
      //   //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      case 'SelectHSNforItemMaster':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelecCategoryForItemMaster':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        //oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.oDataEntity.CtyZoneDetail[].City.Code || '-1';
        // Collect all city codes from CtyZoneDetail array
        // const excludeCodes = (oGbThis.oDataEntity.VehicalType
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
      case 'SelectHSNforItemMaster':
        oGbThis.oDataEntity.VehicalType.hsn = oEmptyFk;
        sFieldName = 'Hsn_no';
        break;
      case 'SelecCategoryForItemMaster':
        oGbThis.oDataEntity.VehicalType.ItemCategory = oEmptyFk;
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
      case 'SelectHSNforItemMaster':
        oGbThis.oDataEntity.VehicalType.hsn.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.VehicalType.hsn.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Hsn_no';
        break;
      // case 'SelectCustomerForCityZoneDetail':
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Code = aSelectedRecords[0].Code;
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'City';
      //   break;
      case 'SelecCategoryForItemMaster':

        oGbThis.oDataEntity.VehicalType.ItemCategory.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.VehicalType.ItemCategory.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Category_name';
        break;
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
  getVehicalTypeEntryPageData(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "OBJECT_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_VEHICALTYPE', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oDataEntity", oGbThis.oDataEntity);
      console.log("DropdownList", oGbThis.oAppDataLists);

     


     

      if (sGbEntityRowId == '-1') {
        //  ManageMsgPanel.showScreenMessage('info', "Please enter page data to create new VehicalType entry", oGbThis);
        ManageMsgPanel.showScreenMessage(MsgType.Info, "Please enter page data to create new VehicalType entry", 'head');

        const defaultOption = oGbThis.oAppDataLists.OBJECT_STATUS.find(option => option.Text === 'Active');

        console.log("code", defaultOption.Code);
        console.log("text", defaultOption.Text);

        if (defaultOption) {
          oGbThis.oDataEntity.VehicalType.Vehical_Status.Code = defaultOption.Code;
          oGbThis.oDataEntity.VehicalType.Vehical_Status.Text = defaultOption.Text;
        }
      }
      else {
        // ManageMsgPanel.showScreenMessage('info', "Existing Data Load on Page", oGbThis);
        ManageMsgPanel.showScreenMessage(MsgType.Info, "Existing Data Load on Page", 'head');


      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // if (oGbThis.oDataEntity?.VehicalType?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.VehicalType);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter page data to create new part entry" : "Existing part data loaded on page";

      //   } 

      //   else if(oGbThis.oDataEntity?.VehicalType?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.VehicalType);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter part data to create new Route entry" : "Existing Part data loaded on page";

      //   }
      // else {
      //     sLoadMsg = "Part data not found or incomplete.";
      // }

      //sLoadMsg = (lIsNewEntity) ? "Please enter Part data to create new Part entry" : "Existing Part data loaded on page";
    });
  }
  onApplistDropchange(dp: string) {
    switch (dp) {


      case 'OBJECT_STATUS':
        const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.VehicalType.Vehical_Status.Code
        );
        if (OBJECT_STATUS) {
          oGbThis.oDataEntity.VehicalType.Vehical_Status.Text = OBJECT_STATUS.Text;
        }
        console.log('ITEM Type ', oGbThis.oDataEntity.VehicalType.Vehical_Status.Code, oGbThis.oDataEntity.VehicalType.Vehical_Status.Text);

        break;


      default:
    }
  }
  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

    switch (sControlId) {
      case 'Gst':
        if (!oGbThis.oDataEntity.partyMaster.IsGstApplicable) {
          lRetValue = true;
        }
        break;
      case 'PartyType':
        if (this.isEditMode) {
          lRetValue = true;
        }
        break;
      default:
    }
    return lRetValue;
  }


  isSubmitting: boolean = false;
  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const validationResult = oGbThis.validateForm();

    if (validationResult) {
      if (validationResult.type === 'required') {
        // ManageMsgPanel.showScreenMessage( MsgType.Error,`Please select ${validationResult.message}.`,
        //   oGbThis
        // );
        ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${validationResult.message}.`, 'head');
        this.isSubmitting = false;
        return;

      } else {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          validationResult.message,
          oGbThis
        );
      }
      this.isSubmitting = false;
      return;
    }
    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_VEHICALTYPE',
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          //  BACKEND ERROR HANDLING (added)
          if (oApiResponse.Result < 0 || oApiResponse?.DataOutPackets?.IsValid === 0) {

            const backendMsg =
              oApiResponse?.DataOutPackets?.Message ||
              oApiResponse?.ErrorMsg ||
              'Validation failed while saving purchase.';

            ManageMsgPanel.showScreenMessage('Error', backendMsg, oGbThis);

            this.isSubmitting = false;
            return;
          }



          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

          oGbThis.oComboDialogService
            .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
            .afterClosed()
            .subscribe(() => {

              oGbThis.oDataEntity = JSON.parse(
                oApiResponse.DataOutPackets['DataEntity']
              );

              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              } else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }

              ManageMsgPanel.showScreenMessage(MsgType.Info
                , statusMessage, oGbThis);
            });
        }
      );
    }
    this.isSubmitting = false;
  }


  hasInvalidSpecialChar(value: string): boolean {
    const invalidCharRegex = /[!@#$%^*()+\-={}[\]|\\:;"<>.,?/`]/;
    return invalidCharRegex.test(value);
  }

  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }

    const allowedRegex = /^[a-zA-Z0-9 _&%]+$/;

    if (!allowedRegex.test(value)) {
      const invalidCharMatch = value.match(/[^a-zA-Z0-9 _&%]/);
      if (invalidCharMatch) {
        return `${fieldName} contains invalid character "${invalidCharMatch[0]}". Only ( _ & % ) this characters are allowed.`;
      }
    }

    return null;
  }


  validateForm(): { type: 'required' | 'invalid', message: string } | null {

    const VehicleType = oGbThis.oDataEntity?.VehicalType;


    if (!VehicleType?.type_id || VehicleType.type_id.trim() === '') {
      return { type: 'required', message: 'Vehicle Type' };
    }


    if (
      VehicleType.CarryCapacity === null ||
      VehicleType.CarryCapacity === undefined ||
      VehicleType.CarryCapacity === '' ||
      isNaN(Number(VehicleType.CarryCapacity))
    ) {
      return { type: 'required', message: 'Carry Capacity' };
    }


    if (
      !VehicleType?.Vehical_Status ||
      VehicleType.Vehical_Status.Code === '-1' ||
      !VehicleType.Vehical_Status.Text
    ) {
      return { type: 'required', message: 'Vehicle Status' };
    }


    const vehicleTypeCharError = this.validateSpecialCharacters(
      VehicleType.type_id,
      'Vehicle Type'
    );

    if (vehicleTypeCharError) {
      return { type: 'invalid', message: vehicleTypeCharError };
    }

    return null;
  }




}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelCN') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
