import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { Router } from '@angular/router';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
let sGbComponentId = 'LGT_DISTANCE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbGdmEnableDisableDataMatrix: any = {};
let ManageMsgPanel: any = {};
let ManageDistanceClientValidations: any = {};
let ManageDistanceTypeState: any = {};
let ManageDistanceGcDataActions: any = {};

declare var bootstrap: any;
@Component({
  selector: 'app-distanceentry',
  templateUrl: './distanceentry.component.html',
  styleUrls: ['./distanceentry.component.css']
})
export class DistanceentryComponent implements OnInit {
  constructor(
    private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  @ViewChildren('FromBranch,ToBranch,FromBranchArea,ToArea,FromPincode,ToPincode ', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  sflag: string = '0';
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  oDataEntity: any = {};
  DetailEmptyRecord: any = {};
  // nFormChangeEvent :any={};
  selectedType: string = '';
  ngOnInit(): void {
    oGbThis = this;
    this.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId'];
      //sflag = params['flag'];
      this.sflag = params['flag'] === 'branchToBranch'
        ? '0'
        : params['flag'] === 'branchToArea'
          ? '1'
          : params['flag'] === 'pincodeToPincode'
            ? '2'
            : this.sflag;
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getEntryPageData();
    });
  }
  ///combo//
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }


  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new Distace entry";
    } else if (oGbThis.oDataEntity.IsDisableModify) {
      sLoadMsg = "Selected Distance is Link to Distance or closed, loaded data cannot be modified and saved";
    } else {
      sLoadMsg = "Selected Distance is open, loaded data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);

  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromBranchForRoute':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToBranchForRoute':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromBranchForB2A':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToAreaForB2A':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromPincodeP2P':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToPincodeP2P':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.dBranchToBranch.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.dBranchToBranch.FromBranch.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForRoute':
        oGbThis.oDataEntity.dBranchToBranch.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.dBranchToBranch.ToBranch.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectFromBranchForB2A':
        oGbThis.oDataEntity.dBranchToArea.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.dBranchToArea.FromBranch.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'FromBranchArea';
        break;
      case 'SelectToAreaForB2A':
        oGbThis.oDataEntity.dBranchToArea.ToArea.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.dBranchToArea.ToArea.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'ToArea';
        break;
      case 'SelectFromPincodeP2P':
        oGbThis.oDataEntity.dPincodeToPincode.FromPincode.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.dPincodeToPincode.FromPincode.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'FromPincode';
        break;
      case 'SelectToPincodeP2P':
        oGbThis.oDataEntity.dPincodeToPincode.ToPincode.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.dPincodeToPincode.ToPincode.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'ToPincode';
        break;
      default:
    }
  }

  //combo end//
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.dBranchToBranch.FromBranch = oEmptyFk;
        sFieldName = 'FromBranch';
        break;

      case 'SelectToBranchForRoute':
        oGbThis.oDataEntity.dBranchToBranch.ToBranch = oEmptyFk;
        sFieldName = 'ToBranch';
        break;

      case 'SelectFromBranchForB2A':
        oGbThis.oDataEntity.dBranchToArea.FromBranch = oEmptyFk;
        sFieldName = 'FromBranchArea';
        break;

      case 'SelectToAreaForB2A':
        oGbThis.oDataEntity.dBranchToArea.ToArea = oEmptyFk;
        sFieldName = 'ToArea';
        break;

      case 'SelectFromPincodeP2P':
        oGbThis.oDataEntity.dPincodeToPincode.FromPincode = oEmptyFk;
        sFieldName = 'FromPincode';
        break;
      case 'SelectToPincodeP2P':
        oGbThis.oDataEntity.dPincodeToPincode.ToPincode = oEmptyFk;
        sFieldName = 'ToPincode';
        break;
      default:
    }


    return oPageFkFieldsKeys;
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId,
      "flag": this.sflag.toString()
    };
    console.log(oDataInPackets)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
      sLoadMsg = (lIsNewEntity) ? "Please enter distance data to create new distance entry" : "Existing Distance data loaded on page";
      ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    });
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "distanceviewlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams: {
        LegacySessionId: sGbLegacySessionId,
        flag: oGbThis.selectedType
      },
      queryParamsHandling: null
    });
  }




  DistanceEntrySave(oEvent: any): void {
    let sUserEntryDistanceEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryDistanceEntityGraph, "flag": this.sflag.toString() },
      sContext = "saveEntityGraphMain",
      lIsNewDataEntity: boolean;
    lIsNewDataEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
    let sValidationsFailedMsg: string = "";
    sValidationsFailedMsg = this.ManagePresaveValidations();
    if (sValidationsFailedMsg != "") {
      ManageMsgPanel.showScreenMessage('error', sValidationsFailedMsg, oGbThis);
      return;
    }
    if (confirm('Are you sure you want to Save Entity?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext,
        oDataInPackets, true, (oApiResponse: any) => {
          console.log('API Response:', oApiResponse);
          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
            return;
          }
          // ✅ Decide message based on create/update mode
          const sMsg = lIsNewDataEntity ? 'Data Saved Successfully' : 'Data Updated Successfully';
          ManageMsgPanel.showScreenMessage('info', sMsg, oGbThis);
          // ✅ Update local entity data
          if (oApiResponse.DataOutPackets["DataEntity"]) {
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
          }
          // ✅ Show info dialog with correct message
          oGbThis.oComboDialogService
          // .openInfoDialog('Save', 'Save Status', sMsg, ['ok'])
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', sMsg, ['ok'], {
          }).afterClosed().subscribe(() => {
            const sRoutePath = '/distanceentry';
            const sDocRowId = oApiResponse.DataOutPackets["DocRowId"] || '-1';
            if (lIsNewDataEntity) {
              // ✅ Refresh only for new records
              oGbThis.oRouter.navigateByUrl('/distanceviewlist', { skipLocationChange: true }).then(() => {
                oGbThis.oRouter.navigate(
                  [sRoutePath],
                  {
                    queryParams: { EntityRowId: sDocRowId },
                    queryParamsHandling: null
                  }
                );
              });
            } else {
              // ✅ Edit mode — no refresh
              console.log('Data updated successfully. Staying on the same page.');
            }
          });
        }
      );
    }
  }


  ManagePresaveValidations(): string {
    let msg = "";

    if (oGbThis.sflag == 0) {

      if (oGbThis.oDataEntity.dBranchToBranch.FromBranch.Code == -1) {
        msg = "Please select (From Branch";
      }

      if (oGbThis.oDataEntity.dBranchToBranch.ToBranch.Code == -1) {
        msg += ", To Branch";
      }

      //  From Branch and To Branch cannot be same
      if (
        oGbThis.oDataEntity.dBranchToBranch.FromBranch.Code != -1 &&
        oGbThis.oDataEntity.dBranchToBranch.ToBranch.Code != -1 &&
        oGbThis.oDataEntity.dBranchToBranch.FromBranch.Code ==
        oGbThis.oDataEntity.dBranchToBranch.ToBranch.Code
      ) {
        msg += " From Branch and To Branch cannot be the same";
      }

      let distance = oGbThis.oDataEntity.dBranchToBranch.Distance;

      if (isNaN(distance)) {
        msg += ", Distance must be numeric)";
      }
      else if (distance < 0) {
        msg += ", Distance cannot be negative)";
      }
      else if (distance === 0) {
        msg += ", Distance must be greater than 0)";
      }
    }


    else if (oGbThis.sflag == 1) {
      if (oGbThis.oDataEntity.dBranchToArea.FromBranch.Code == -1) {
        msg = "Please select (From Branch";
      }
      if (oGbThis.oDataEntity.dBranchToArea.ToArea.Code == -1) {
        msg = msg + ",To Area";
      }

      let distance = oGbThis.oDataEntity.dBranchToArea.Distance;

      if (isNaN(distance)) {
        msg += ",Distance must be numeric)";
      }
      else if (distance < 0) {
        msg += ",Distance cannot be negative)";
      }
      else if (distance === 0) {
        msg += ",Distance must be greater than 0)";
      }
    }

    else if (oGbThis.sflag == 2) {
      if (oGbThis.oDataEntity.dPincodeToPincode.FromPincode.Code == -1) {
        msg = "Please select (From Pincode";
      }
      if (oGbThis.oDataEntity.dPincodeToPincode.ToPincode.Code == -1) {
        msg = msg + ",To Pincode";
      }

      let distance = oGbThis.oDataEntity.dPincodeToPincode.Distance;

      if (isNaN(distance)) {
        msg += ",Distance must be numeric)";
      }
      else if (distance < 0) {
        msg += ",Distance cannot be negative)";
      }
      else if (distance === 0) {
        msg += ",Distance must be greater than 0)";
      }
    }

    return msg;
  }


  //Get the modal target based on the selected tab
  getModalTarget(): string {
    switch (this.selectedType) {
      case 'branchToBranch':
        return '#ADDBranchToBranch';
      case 'branchToArea':
        return '#ADDBranchToArea';
      case 'pincodeToPincode':
        return '#ADDPincodeToPincode';
      default:
        return '';
    }
  }

  onClickGoToDistanceEntry(oEvent: any, sEntityRowId: any) {
    const sRoutePath = '/distanceentry';

    const flagName =
      this.sflag === '0' ? 'branchToBranch' :
        this.sflag === '1' ? 'branchToArea' :
          this.sflag === '2' ? 'pincodeToPincode' :
            'branchToBranch';

    // 🔁 Force component refresh
    this.oRouter.navigateByUrl('/distanceviewlist', { skipLocationChange: true })
      .then(() => {
        this.oRouter.navigate([sRoutePath], {
          queryParams: {
            LegacySessionId: sGbLegacySessionId,
            EntityRowId: '-1',
            flag: flagName
          },
          queryParamsHandling: null
        });
      });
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





