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
import { ObjectReference, MsgType, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';


let sGbComponentId = 'LGT_PART';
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
  selector: 'app-part-entry',
  templateUrl: './part-entry.component.html',
  styleUrls: ['./part-entry.component.css']
})
export class PartEntryComponent implements OnInit {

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
    , private cdr: ChangeDetectorRef, private zone: NgZone
  ) { }
  @ViewChildren('ToBranch,FromBranch,Category_name,Hsn_no', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();

  }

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
      oGbThis.getPartEntryPageData();
    });

  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "PartEntry";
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
  onClickGoToPartList(oEvent: any) {
    let sRoutePath: string = "Partviewlist";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }

  
  getFilteredStatusTypes() {
    return oGbThis.oAppDataLists.OBJECT_STATUS.filter(option => option.Text !== 'obsolete');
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partMaster)) {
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
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectHSNforItemMaster':
        oGbThis.oDataEntity.partMaster.hsn = oEmptyFk;
        sFieldName = 'Hsn_no';
        break;
      case 'SelecCategoryForItemMaster':
        oGbThis.oDataEntity.partMaster.ItemCategory = oEmptyFk;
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
        oGbThis.oDataEntity.partMaster.hsn.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partMaster.hsn.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Hsn_no';
        break;
      // case 'SelectCustomerForCityZoneDetail':
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Code = aSelectedRecords[0].Code;
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'City';
      //   break;
      case 'SelecCategoryForItemMaster':

        oGbThis.oDataEntity.partMaster.ItemCategory.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partMaster.ItemCategory.Text = aSelectedRecords[0].Text;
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
  getPartEntryPageData(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "OBJECT_STATUS,ITEM_NATURE,CONTRACT_TYPES",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_PART', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("DropdownList", oGbThis.oAppDataLists);
      console.log("DataEntity", oGbThis.oDataEntity);

      if (sGbEntityRowId == '-1') {
        ManageMsgPanel.showScreenMessage('info', "Please enter page data to create new part entry", oGbThis);

      }
      else {
        ManageMsgPanel.showScreenMessage('info', "Existing Data Load on Page", oGbThis);

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // if (oGbThis.oDataEntity?.partMaster?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partMaster);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter page data to create new part entry" : "Existing part data loaded on page";

      //   } 
      const defaultOption = oGbThis.oAppDataLists.ITEM_NATURE.find(option => option.Text === 'Active');
      const defaultOptions = oGbThis.oAppDataLists.CONTRACT_TYPES.find(option => option.Text === 'Active');
      if (defaultOption) {
        oGbThis.oDataEntity.partMaster.item_nature.Code = defaultOption.Code;
        oGbThis.oDataEntity.partMaster.Category_type.Code = defaultOptions.Code;
      }
      //   else if(oGbThis.oDataEntity?.partMaster?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partMaster);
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


      case 'ITEM_NATURE':
        const ITEM_NATURE = oGbThis.oAppDataLists.ITEM_NATURE.find(
          (option) => option.Code === oGbThis.oDataEntity.partMaster.ItemNature.Code
        );
        if (ITEM_NATURE) {
          oGbThis.oDataEntity.partMaster.item_nature.Text = ITEM_NATURE.Text;
        }
        console.log('ITEM Type ', oGbThis.oDataEntity.partMaster.ItemNature.Code, oGbThis.oDataEntity.partMaster.ItemNature.Text);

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
  onSubmitPartForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    const sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partMaster);

    const operationMessage = lIsNewDataEntity ? "Part added successfully!" : "Part updated successfully!";

    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      // ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      this.isSubmitting = false;
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_PART',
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
              'Validation failed while saving part.';

            ManageMsgPanel.showScreenMessage('error', backendMsg, oGbThis);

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
  Managepresavevalidation(): string {
    const partMaster = oGbThis.oDataEntity.partMaster;


    let missingFields: string[] = [];



    // // Validate Item name
    if (!partMaster.Item_name || partMaster.Item_name.trim() === "") {
      missingFields.push("Product Name");
    }
    else {
      const regex = /^[a-zA-Z0-9 &_~']+$/;

      if (!regex.test(partMaster.Item_name)) {
        return "Product Name can contain only letters, numbers and special characters (_ & %).";
      }
    }
    // Validate Category type


    // // Prepare final message
    if (missingFields.length > 0) {
      return `Please enter data for (${missingFields.join(", ")}).`;
    }

    return "";
  }
  onSubmit() {
    const success = true;

    if (success) {
      this.oRouter.navigate(['Partviewlist'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.partMaster?.RowId || '-1',

        },
        queryParamsHandling: 'merge',
      });
    } else {
      this.oRouter.navigate(['Partviewlist'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.partMaster?.RowId || '-1',
          message: 'Part Not Added!',
        },
        queryParamsHandling: 'merge',
      });
    }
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
