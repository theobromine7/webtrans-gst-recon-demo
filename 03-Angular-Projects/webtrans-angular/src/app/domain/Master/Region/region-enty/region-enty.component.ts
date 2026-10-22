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
import { MatDialog } from '@angular/material/dialog';


let oGbThis: any = null;
let sGbComponentId = 'LGT_REGION';
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-region-enty',
  templateUrl: './region-enty.component.html',
  styleUrls: ['./region-enty.component.css']
})
export class RegionEntyComponent implements OnInit {

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private dialog: MatDialog) { }
  @ViewChildren('Customer,City,btnaddStaate', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  nSelectedCustomerRowId: number = 0;

  oDataEntity: any = {};
  oregionDetailEmptyRecord: any = {};
  sRegionDetailEmptyRecord: string = '';
  sDetailEmpty: any = {};
  oRegionDetail: any = {};
  sApiCallContext: string = "";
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
  DetailEmptyRecord: any;
  oDetailActiveFormData: any = {};
  selectedConsignor: string = '';
  selectedConsignee: string = '';
  additionalChargesList: any[] = [];
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  isAddingCity: boolean;
  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {

  }

  ngOnInit(): void {
    oGbThis = this
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];

    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();


    console.log("oLogisticSessionData", oGbThis.oLogisticSessionData);
    console.log('oLocalIP', oGbThis.oLocalIP)
  }
  onClickGoToRegionEntry(sEntityRowId: any) {
    let sRoutePath: string = "RegionEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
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
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  getFilteredDepartmentDetails() {
    return oGbThis.oDataEntity.RegionDetail[0]?.State.filter(
      (udepartment) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(udepartment)
    );
  }

  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.RegionDetail);
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "RegionEntry";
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
  onAddRegionDetail(): void {

    oGbThis.isAddingCity = true;
    oGbThis.oregionDetailEmptyRecord = JSON.parse(oGbThis.sRegionDetailEmptyRecord);

  }
  onAddRegioDetail1(): void {

    oGbThis.isAddingCity = true;
    oGbThis.oregionDetailEmptyRecord = JSON.parse(oGbThis.sRegionDetailEmptyRecord);

    oGbThis.comboDialogCloseCallBack('SelectSatateForRegion_Master');

  }
  onRemoveRegionDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.RegionDetail)
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.RegionHead)) {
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
      case 'SelectCustomerForCityZoneDetail':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCustomerForCityZone':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectSatateForRegion_Master':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForBran();
        oSearchDataSpec.CustomSearchParms = oSearchDataSpec.CustomSearchParms || {};
        oSearchDataSpec.CustomSearchParms['CustomerRowId'] =
          oGbThis.nSelectedCustomerRowId || '-1';
        const stateCodesStr: string = oGbThis.oDataEntity.RegionDetail
          .filter(rd => rd?.State?.Code)
          .map(rd => rd.State.Code)
          .join(',');
        oSearchDataSpec.CustomSearchParms['Excludestate'] = stateCodesStr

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

      case 'SelectCustomerForCityZone':
        oGbThis.oDataEntity.RegionHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.RegionHead.Customer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        oGbThis.nSelectedCustomerRowId = aSelectedRecords[0].Code;
        console.log("customerROW", oGbThis.nSelectedCustomerRowId)
        break;

      case 'SelectCustomerForCityZoneDetail':
        oGbThis.oregionDetailEmptyRecord.City.Code = aSelectedRecords[0].Code;
        oGbThis.oregionDetailEmptyRecord.City.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'City';
        break;
      case 'SelectSatateForRegion_Master':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oregionDetailEmptyRecord));
          oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

          oNewDetailEmptyRecord.State.Code = oSelectedRecord.Code;
          oNewDetailEmptyRecord.State.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.RegionDetail.push(oNewDetailEmptyRecord);

        })


        sComboTargetId = 'btnaddStaate';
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

  // getExcludeRowIdsForBran(): string {
  //   let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.RegionDetail),
  //   aStateRowIds: string[] = [],
  //   LstateRowIds: string = "";

  // aDeptDetails.forEach(function (oDeptDetail: any) {
  //   if (oDeptDetail?.State?.Code) {
  //     aStateRowIds.push(oDeptDetail.State.Code);
  //   }
  // });

  //   return LstateRowIds;
  // }

  getExcludeRowIdsForBran(): string {
    let aDeptDetails: any[] =
      oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
        oGbThis.oDataEntity.RegionDetail
      );

    let aStateRowIds: string[] = [];

    aDeptDetails.forEach((oDeptDetail: any) => {
      if (oDeptDetail?.State?.Code) {
        aStateRowIds.push(oDeptDetail.State.Code);
      }
    });

    return aStateRowIds.join(',');
  }


  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "RegionViewList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  getEntryPageData(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsgDetail: string = '';
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "",
        "EntityRowId": sGbEntityRowId
      };

    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log("Drop Down Values:-", oGbThis.oAppDataLists);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("Data Entity:-", oGbThis.oDataEntity);
      if (oGbThis.oDataEntity?.RegionHead?.Customer?.Code) {
        oGbThis.nSelectedCustomerRowId =
          oGbThis.oDataEntity.RegionHead.Customer.Code;

        console.log(
          'Edit mode CustomerRowId:',
          oGbThis.nSelectedCustomerRowId
        );
      }

      oGbThis.oRegionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sRegionDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oRegionDetailEmptyRecord)) {
        sLoadMsgDetail = "Please enter data to create new City Zone Detail entry";
      } else if (oGbThis.oDataEntity.oRegionDetailEmptyRecord.IsDisableModify) {
        sLoadMsgDetail = "Selected City Zone Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsgDetail, 'detail');
      console.log("DetailEmptyRecord", oGbThis.oRegionDetailEmptyRecord);
      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.RegionHead.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.RegionHead.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      } else {
        oGbThis.oDataEntity.RegionHead.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.RegionHead.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      }
      oGbThis.lPageDataLoadCompleted = true;
    });
  }



  isSubmitting: boolean = false;
  RegionEntrySave(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;



    const sUserEntryRegionEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryRegionEntityGraph };
    const sContext = 'saveEntityGraph';

    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.RegionHead);

    const operationMessage = lIsNewDataEntity ? "Region added successfully!" : "Region updated successfully!";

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

    if (confirm("Are you sure you want to Save Region Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          // ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');

          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        } else {
          //oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
          //ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = '/RegionEntry';
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams:
                    {

                      LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId,
                      EntityRowId: sGbEntityRowId
                    },
                    queryParamsHandling: null
                  }
                  );
                });
              }
              else {
                oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                  let updatedQueryParams = { EntityRowId: sGbEntityRowId, LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId }; // Overwrite with new EntityRowId
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
                });
                oGbThis.oDataEntity.RegionHead.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.RegionHead.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.RegionHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.RegionHead.UpdatedDate);
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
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
      { textValue: oGbThis.oDataEntity?.RegionHead?.Title, codeValue: oGbThis.oDataEntity?.RegionHead?.Title, name: 'Title' }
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

    const titleSpecialCharError = this.validateSpecialCharacters(
      oGbThis.oDataEntity?.RegionHead?.Title,
      'Title'
    );

    if (titleSpecialCharError) {
      return { type: 'invalid', message: titleSpecialCharError };
    }

    //  Correct State Validation
    const activeStates = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
      oGbThis.oDataEntity.RegionDetail
    );

    if (!activeStates || activeStates.length === 0) {
      return { type: 'required', message: 'State' };
    }

    return undefined;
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
