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


let sGbComponentId = 'LGT_PURCHASE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let sGbImageSize: number = 0
@Component({
  selector: 'app-purchase-entry',
  templateUrl: './purchase-entry.component.html',
  styleUrls: ['./purchase-entry.component.css']
})
export class PurchaseEntryComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private dialog: MatDialog) { }
  @ViewChildren('BankName,Vendor,CostCenter,TDSNature,Hsn_no,Category_name,CN', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('ImageAttach') ImageAttach: ElementRef;
  oDataEntity: any = {};
  sDetailEmpty: any = {};
  oAdditionalchargeDetailEmptyRecord: any = {};
  sAdditionalchargeDetailEmptyRecord: string = '';
  sApiCallContext: string = "";

  sApiOutput: string = 'API JSON output text';
  lPageDataLoaded: Promise<boolean>;
  lPageDataLoadCompleted: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sActiveDataTab: string = 'MainEntry';
  nComboSetupStage: number = 0;
  oAppVariables: any = {};
  oAppDataLists: any = {};
  nAdditionalchargeDetailActiveRecord: number = 0;
  oDetailActiveFormData: any = {};
  selectedConsignor: string = '';
  selectedConsignee: string = '';
  additionalChargesList: any[] = [];
  dateValue: string = '';
  //amount: number = 0;
  tds: number = 0;
  oListUploadImageEmptyRecord: any = {};
  oUploadImageEmptyRecord: any = {};
  Submissonshortslides = [];
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.getEntryPageData();
    });

    console.log("oLogisticSessionData", oGbThis.oLogisticSessionData)
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "PurchaseEntry";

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

  getFilteredStatusTypes() {
    return oGbThis.oAppDataLists.OBJECT_STATUS.filter(option => option.Text !== 'obsolete');
  }


  getEntryPageData(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsgDetail: string = '';
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "ITEM_NATURE,GEN_UNITS,OBJECT_STATUS",
        "EntityRowId": sGbEntityRowId
      };

    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log("The DropDown List:-", oGbThis.oAppDataLists);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      if (sGbEntityRowId == '-1') {
        ManageMsgPanel.showScreenMessage('info', "Please enter page data to create new part entry", oGbThis);
        oGbThis.oDataEntity.PurchaseMasterModel.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.PurchaseMasterModel.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      } else {
        oGbThis.oDataEntity.PurchaseMasterModel.UpdatedUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        ManageMsgPanel.showScreenMessage('info', "Existing Data Load on Page", oGbThis);
      }

      console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      oGbThis.lPageDataLoadCompleted = true;
    });
  }
  isSubmitting: boolean = false;
  // onSubmitPurchaseForm(oEvent: any): void {
  //   if (oGbThis.isSubmitting) {
  //     return;
  //   }

  //   oGbThis.isSubmitting = true;
  //   // let sUserEntryPurchaseEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
  //   //   oDataInPackets: any = { "saveEntityGraph": sUserEntryPurchaseEntityGraph },
  //   //   oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
  //   //   lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PurchaseMasterModel)

  //   const sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
  //   const oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph };
  //   const sContext = 'saveEntityGraph';
  //   const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PurchaseMasterModel);

  //   const operationMessage = lIsNewDataEntity ? "Purchase added successfully!" : "Purchase updated successfully!";

  //   const invalidField = oGbThis.Managepresavevalidation();
  //   if (invalidField !== "") {
  //     ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
  //     this.isSubmitting = false;
  //     return;
  //   }

  //   if (confirm("Are you sure you want to Save Item Purchase Entry?")) {
  //     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
  //       if (oApiResponse.Result < 0) {
  //          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
  //       } else {
  //         //oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
  //          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
  //         oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
  //         //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
  //         let sRoutePath: string = '/PurchaseEntry';
  //         oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
  //           .afterClosed().subscribe(() => {
  //             if (sGbEntityRowId === '-1') {
  //               oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                 oGbThis.oRouter.navigate(
  //                   [sRoutePath], {
  //                   queryParams:
  //                   {
  //                     EntityRowId: sGbEntityRowId,
  //                     LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId
  //                   },
  //                   queryParamsHandling: null
  //                 }
  //                 );
  //               });
  //             }
  //             else {
  //               oGbThis.oActivatedRoute.queryParams.subscribe(params => {
  //                 let updatedQueryParams = { EntityRowId: sGbEntityRowId, LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId }; // Overwrite with new EntityRowId
  //                 oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
  //               });
  //             }
  //           });
  //       }
  //       oGbThis.isSubmitting = false;
  //     });
  //   } else {
  //     oGbThis.isSubmitting = false;
  //   }

  // }




  onSubmitPurchaseForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
    const sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.PurchaseMasterModel
      );
    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${invalidField}.`,
        'head'
      );
      this.isSubmitting = false;
      return;
    }

    if (!confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = false;
      return;
    }
    // ✅ SINGLE API CALL ONLY
    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_PURCHASE',
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        // 🔴 BACKEND ERROR HANDLING
        if (
          oApiResponse.Result < 0 ||
          oApiResponse?.DataOutPackets?.IsValid === 0
        ) {

          const backendMsg =
            oApiResponse?.DataOutPackets?.Message ||
            oApiResponse?.ErrorMsg ||
            oApiResponse?.DataOutPackets?.StatusMsg ||
            'Validation failed while saving purchase.';

          ManageMsgPanel.showScreenMessage('Error', backendMsg, oGbThis);

          console.error(backendMsg);
          this.isSubmitting = false;
          return;
        }

        // ✅ SUCCESS FLOW
        oGbThis.oComboDialogService
          .openInfoDialog(
            lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
            lIsNewDataEntity
              ? 'Entry Saved Successfully'
              : 'Entry Updated Successfully',
            oApiResponse.DataOutPackets["StatusMsg"],
            ['ok']
          )
          .afterClosed()
          .subscribe(() => {

            console.log("datapass", oApiResponse);

            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets['DataEntity']
            );

            const statusMessage =
              oApiResponse.DataOutPackets.StatusMsg;

            const updatedrowid =
              oApiResponse.DataOutPackets.DocRowId;

            if (sGbEntityRowId == '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
            }

            console.log('Data saved successfully:', oApiResponse.DataOutPackets);

            ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
          });

        this.isSubmitting = false;
      }
    );
  }
  onClickBackToPurchaseViewList(oEvent: any) {
    let sRoutePath: string = "Purchaseviewlist";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  onApplistDropchange(dp: string) {
    switch (dp) {


      case 'ITEM_NATURE':
        const ITEM_NATURE = oGbThis.oAppDataLists.ITEM_NATURE.find(
          (option) => option.Code === oGbThis.oDataEntity.PurchaseMasterModel.ItemNature.Code
        );
        if (ITEM_NATURE) {
          oGbThis.oDataEntity.PurchaseMasterModel.ItemNature.Text = ITEM_NATURE.Text;
        }

        console.log('ITEM Type ', oGbThis.oDataEntity.PurchaseMasterModel.ItemNature.Code, oGbThis.oDataEntity.PurchaseMasterModel.ItemNature.Text);

        break;
      case 'GEN_UNITS':
        const GEN_UNITS = oGbThis.oAppDataLists.GEN_UNITS.find(
          (option) => option.Code === oGbThis.oDataEntity.PurchaseMasterModel.Unit.Code
        );
        if (GEN_UNITS) {
          oGbThis.oDataEntity.PurchaseMasterModel.Unit.Text = GEN_UNITS.Text;
        }

        console.log('unit Type ', oGbThis.oDataEntity.PurchaseMasterModel.Unit.Code, oGbThis.oDataEntity.PurchaseMasterModel.Unit.Text);

        break;
      // case 'CONTRACT_TYPES':
      // const CONTRACT_TYPES = oGbThis.oAppDataLists.CONTRACT_TYPES.find(
      //   (option) => option.Code === oGbThis.oDataEntity.PurchaseMasterModel.Category_type.Code
      // );
      // if (CONTRACT_TYPES) {
      //   oGbThis.oDataEntity.PurchaseMasterModel.Category_type.Text = CONTRACT_TYPES.Text;
      // }
      // console.log('Category Type ', oGbThis.oDataEntity.PurchaseMasterModel.Category_type.Code, oGbThis.oDataEntity.PurchaseMasterModel.Category_type.Text);

      // break;

      default:
    }
  }
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PurchaseMasterModel)) {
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
        // const excludeCodes = (oGbThis.oDataEntity.partMaster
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

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectHSNforItemMaster':
        oGbThis.oDataEntity.PurchaseMasterModel.Hsn.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PurchaseMasterModel.Hsn.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Hsn_no';
        break;
      case 'SelecCategoryForItemMaster':
        oGbThis.oDataEntity.PurchaseMasterModel.ItemCategory.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PurchaseMasterModel.ItemCategory.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Category_name';
        //   break;
        // case 'SelectCityforCityZoneUser':
        //   aSelectedRecords.forEach(oSelectedRecord => {
        //     let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCityZoneDetailEmptyRecord));
        //     oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

        //     oNewDetailEmptyRecord.City.Code = oSelectedRecord.Code;
        //     oNewDetailEmptyRecord.City.Text = oSelectedRecord.Text;

        //     oGbThis.oDataEntity.CityZoneDetail.push(oNewDetailEmptyRecord);
        //     //console.log("Details", oGbThis.oDataEntity.branch);
        //     //console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        //   })
        //   sComboTargetId = 'btnaddbranch';
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    // oGbThis.addDebugInfo(sShowInDebug);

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



  Managepresavevalidation(): string {
    const PurchaseMasterModel = oGbThis.oDataEntity.PurchaseMasterModel;

    let missingFields: string[] = [];

    // Required validations
    if (PurchaseMasterModel.ItemNature.Code === "-1") {
      missingFields.push("Item Nature");
    }

    if (PurchaseMasterModel.Unit.Code === "-1") {
      missingFields.push("Unit");
    }

    if (!PurchaseMasterModel.ItemName || PurchaseMasterModel.ItemName.trim() === "") {
      missingFields.push("Item name");
    }

    if (!PurchaseMasterModel.Part_Number || PurchaseMasterModel.Part_Number.trim() === "") {
      missingFields.push("Part Number");
    }

    if (PurchaseMasterModel.ItemCategory.Code === "-1") {
      missingFields.push("Category Name");
    }

    // If required fields missing → return first
    if (missingFields.length > 0) {
      return `Please enter data for (${missingFields.join(", ")}).`;
    }

    // Special Character Validations (AFTER required check)

    const itemNameError = this.validateSpecialCharacters(
      PurchaseMasterModel.ItemName,
      "Item Name"
    );

    if (itemNameError) {
      return itemNameError;
    }

    const partNumberError = this.validateSpecialCharacters(
      PurchaseMasterModel.Part_Number,
      "Part Number"
    );

    if (partNumberError) {
      return partNumberError;
    }

    return "";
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

