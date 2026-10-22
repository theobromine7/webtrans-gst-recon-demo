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
let sGbComponentId = 'LGT_CITYZONE';
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-cityentry',
  templateUrl: './cityentry.component.html',
  styleUrls: ['./cityentry.component.css']
})
export class CityentryComponent implements OnInit {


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
  @ViewChildren('Customer,City, btnaddbranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oDataEntity: any = {};
  oCityZoneDetailEmptyRecord: any = {};
  sCityZoneDetailEmptyRecord: string = '';
  sDetailEmpty: any = {};
  nSelectedCustomerRowId: number = 0;
  oCityZoneDetail: any = {};
  sApiCallContext: string = "";
  lPageDataLoaded: Promise<boolean>;
  lPageDataLoadCompleted: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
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
    console.log('Submitted');
    event.preventDefault();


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

  onClickGoToCityZoneEntry(sEntityRowId: any) {
    let sRoutePath: string = "cityentry";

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
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "cityentry";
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
  onAddCityDetail(): void {

    oGbThis.isAddingCity = true;
    oGbThis.oCityZoneDetailEmptyRecord = JSON.parse(oGbThis.sCityZoneDetailEmptyRecord);
    oGbThis.comboDialogCloseCallBack('SelectCityforCityZoneUser');

  }
  onRemoveCityDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.CityZoneDetail)
  }



  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CityZoneHead)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, oGbThis);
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
      case 'SelectCityforCityZoneUser':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        //oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.oDataEntity.CtyZoneDetail[].City.Code || '-1';
        oSearchDataSpec.CustomSearchParms = oSearchDataSpec.CustomSearchParms || {};
        oSearchDataSpec.CustomSearchParms['CustomerRowId'] =
          oGbThis.nSelectedCustomerRowId || '-1';
          const stateCodesStr: string = oGbThis.oDataEntity.CityZoneDetail
          .filter(rd => rd?.City?.Code)
          .map(rd => rd.City.Code)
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
        oGbThis.oDataEntity.CityZoneHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.CityZoneHead.Customer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        //oGbThis.oDataEntity.CityZoneDetail = [];

        oGbThis.nSelectedCustomerRowId = aSelectedRecords[0].Code;


        console.log("customerROW",oGbThis.nSelectedCustomerRowId )
        break;
      // case 'SelectCustomerForCityZoneDetail':
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Code = aSelectedRecords[0].Code;
      //   oGbThis.oCityZoneDetailEmptyRecord.City.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'City';
      //   break;
      case 'SelectCityforCityZoneUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oCityZoneDetailEmptyRecord));
          oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

          oNewDetailEmptyRecord.City.Code = oSelectedRecord.Code;
          oNewDetailEmptyRecord.City.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.CityZoneDetail.push(oNewDetailEmptyRecord);

        })
        sComboTargetId = 'btnaddbranch';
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
  getExcludeRowIdsForBran(): string {
    let aDeptDetails: any[] =
      oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
        oGbThis.oDataEntity.CityZoneDetail
      );
  
    let aStateRowIds: string[] = [];
  
    aDeptDetails.forEach((oDeptDetail: any) => {
      if (oDeptDetail?.City?.Code) {
        aStateRowIds.push(oDeptDetail.City.Code);
      }
    });
  
    return aStateRowIds.join(',');
  }
  getFilteredDepartmentDetails() {
    return oGbThis.oDataEntity.CityZoneDetail[0]?.City.filter(
      (udepartment) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(udepartment)
    );
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "cityviewlist";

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

      if (oGbThis.oDataEntity?.CityZoneHead?.Customer?.Code) {
        oGbThis.nSelectedCustomerRowId =
          oGbThis.oDataEntity.CityZoneHead.Customer.Code;
      
        console.log(
          'Edit mode CustomerRowId:',
          oGbThis.nSelectedCustomerRowId
        );
      }
      
      oGbThis.oCityZoneDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sCityZoneDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oCityZoneDetailEmptyRecord)) {
        sLoadMsgDetail = "Please enter data to create new City Zone Detail entry";
      } else if (oGbThis.oDataEntity.oCityZoneDetailEmptyRecord.IsDisableModify) {
        sLoadMsgDetail = "Selected City Zone Detail entry loaded as open, data can be modified and saved";
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsgDetail, 'detail');
      console.log("DetailEmptyRecord", oGbThis.oCityZoneDetailEmptyRecord);
      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.CityZoneHead.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.CityZoneHead.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      } else {
        oGbThis.oDataEntity.CityZoneHead.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.CityZoneHead.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      }
      oGbThis.lPageDataLoadCompleted = true;
    });
  }
  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.CityZoneDetail);
    }
  }

  isSubmitting: boolean = false;
  CityZoneEntrySave(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;

        const sUserEntryCityZoneEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
        const oDataInPackets: any = { DataEntity: sUserEntryCityZoneEntityGraph };
        const sContext = 'saveEntityGraph';
        const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.CityZoneHead);
      
        const operationMessage = lIsNewDataEntity ? "city added successfully!" : "city updated successfully!";

        const invalidField = oGbThis.Managepresavevalidation();
        if (invalidField !== "") {
          ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
          this.isSubmitting = false;
          return;
        }

    if (confirm("Are you sure you want to Save CityZone Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          // ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        } else {
          //oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
          //ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = '/cityentry';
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
                oGbThis.oDataEntity.CityZoneHead.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.CityZoneHead.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.CityZoneHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.CityZoneHead.UpdatedDate);
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }

  }
 
  Managepresavevalidation(): string {
    const cityMasterModel = oGbThis.oDataEntity.CityZoneHead;

  
    let missingFields: string[] = [];
  // Validate Item Nature


       // Validate Item name
       if (!cityMasterModel.Tittle || cityMasterModel.Tittle.trim() === "") {
        missingFields.push(" Tittle ");
      }


    // if (!cityMasterModel.Part_Number || cityMasterModel.Part_Number.trim() === "") {
    //   missingFields.push("Part Number ");
    // }

    // Validate Category type
    if ( cityMasterModel.Customer.Code === "-1") {
      missingFields.push("Customer Name");
    }


    if (
      !Array.isArray(oGbThis.oDataEntity.CityZoneDetail) ||
      oGbThis.oDataEntity.CityZoneDetail.length === 0
  ) {
      return 'please select City';
  }

    // // Prepare final message
    if (missingFields.length > 0) {
      return `Please enter data for (${missingFields.join(", ")}).`;
    }
  
  
    return "";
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
