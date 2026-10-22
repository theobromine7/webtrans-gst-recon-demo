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
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_COSTCATEGORY';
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
  selector: 'app-cost-categoryr-entry',
  templateUrl: './cost-categoryr-entry.component.html',
  styleUrls: ['./cost-categoryr-entry.component.css']
})
export class CostCategoryrEntryComponent implements OnInit {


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
      oGbThis.getPartEntryPageData();
    });

  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {

    let sRoutePath: string = "CostCategoryEntry";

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
  onClickGoToCategoryList(oEvent: any) {
    let sRoutePath: string = "CostCategoryViewList";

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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CostCategorymodel)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }

  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      // case 'SelectCustomerForCityZoneDetail':
      //   //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      case '':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case '':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';

        break;
      default:
    }

    return oSearchDataSpec;
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {

      default:
    }
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {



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
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_COSTCATEGORY', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("DropdownList", oGbThis.oAppDataLists);

      if (sGbEntityRowId == '-1') {
        ManageMsgPanel.showScreenMessage('info', "Please enter page data to create new Category entry", oGbThis);

      }
      else {
        ManageMsgPanel.showScreenMessage('info', "Existing Data Load on Page", oGbThis);

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // if (oGbThis.oDataEntity?.CostCategorymodel?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CostCategorymodel);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter page data to create new part entry" : "Existing part data loaded on page";

      //   } 

      //   else if(oGbThis.oDataEntity?.CostCategorymodel?.DataState) {
      //     lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.CostCategorymodel);
      //     sLoadMsg = (lIsNewEntity) ? "Please enter part data to create new Route entry" : "Existing Part data loaded on page";

      //   }
      // else {
      //     sLoadMsg = "Part data not found or incomplete.";
      // }

      // sLoadMsg = (lIsNewEntity) ? "Please enter Part data to create new Part entry" : "Existing Part data loaded on page";
    });
  }




  isSubmitting: boolean = false;
  onSubmitCategoryForm(oEvent: any): void {

    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.CostCategorymodel
      );

    const operationMessage = lIsNewDataEntity
      ? "Category added successfully!"
      : "Category updated successfully!";

    // Validation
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

    if (confirm("Are you sure you want to Save Entry?")) {

      oGbThis.oRestApiService.getPostApiResponse(
        "LGT_COSTCATEGORY",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          if (oApiResponse.Result < 0) {

            console.error(oApiResponse.ErrorMsg);
            ManageMsgPanel.showScreenMessage(
              "error",
              oApiResponse.ErrorMsg,
              oGbThis
            );

          } else {

            console.log("datapass", oApiResponse);

            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets["DataEntity"] || "{}"
            );

            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

            oGbThis.oComboDialogService
              .openInfoDialog(
                lIsNewDataEntity ? "Save Entry" : "Update Entry",
                lIsNewDataEntity
                  ? "Entry Saved Successfully"
                  : "Entry Updated Successfully",
                statusMessage,
                ["ok"]
              )
              .afterClosed()
              .subscribe(() => {

                if (sGbEntityRowId === "-1") {
                  oGbThis.onClickGoToNewEntry(oEvent, "-1");
                } else {
                  oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
                }

                ManageMsgPanel.showScreenMessage(
                  "info",
                  statusMessage,
                  oGbThis
                );
              });
          }

          oGbThis.isSubmitting = false;
        }
      );

    } else {
      oGbThis.isSubmitting = false;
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

  Managepresavevalidation(): { type: 'required' | 'invalid'; message: string } | undefined {

    const requiredFields = [
      {
        textValue: oGbThis.oDataEntity?.CostCategorymodel?.Category,
        codeValue: oGbThis.oDataEntity?.CostCategorymodel?.Category,
        name: 'Category Name'
      }
    ];

    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      if (!textValue || textValue.trim() === '' || textValue.trim() === 'Please select') {
        return { type: 'required', message: name };
      }

      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === '-1')) {
        return { type: 'invalid', message: name };
      }
    }

    // Special character validation
    const categorySpecialCharError = this.validateSpecialCharacters(
      oGbThis.oDataEntity?.CostCategorymodel?.Category,
      'Category Name'
    );

    if (categorySpecialCharError) {
      return { type: 'invalid', message: categorySpecialCharError };
    }

    return undefined;
  }
  onSubmit() {
    const success = true;

    if (success) {
      this.oRouter.navigate(['CostCategoryViewList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.CostCategorymodel?.RowId || '-1',

        },
        queryParamsHandling: 'merge',
      });
    } else {
      this.oRouter.navigate(['CostCategoryViewList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.CostCategorymodel?.RowId || '-1',
          message: 'Category Not Added!',
        },
        queryParamsHandling: 'merge',
      });
    }
  }

}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass("fa fa-times-circle");

    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass("fa fa-info-circle");
    }
  }
}
