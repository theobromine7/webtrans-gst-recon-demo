import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { Router } from '@angular/router';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';


let oGbThis: any = null;
let sGbComponentId = 'LGT_DOCKETTAT';
let ManageGdmTypeState: any = {};
let ManageMsgPanel: any = {};
let ManageLinkLhsNo: any = {};
let ManageGdmGcDataActions: any = {};
let ManageDocketClientValidations: any = {};
let oGbDocketEnableDisableDataMatrix: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-docket-tat',
  templateUrl: './docket-tat.component.html',
  styleUrls: ['./docket-tat.component.css']
})
export class DocketTATComponent implements OnInit {

  constructor(private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,

  ) { }

  @ViewChildren('FromBranch,ToBranch,FromCity,ToCity,Customer', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oDocketDataEntity: any = {};
  oAppDataLists: any = {};
  oAppVariables: any = {};
  isInvalidTime: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  nComboSetupStage: number = 0;
  lPageDataLoaded: Promise<boolean>;
  lIsShowOpenDocketToggle: boolean = true;
  oDocketTATList: any[] = [{}];
  selectedType: string = '';
  DktFlag: string = '';
  isEditing: boolean = false;
  isAddNew: boolean = false;
  currentDktFlag: string | null = null;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';

  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
      oGbThis.getDocketEntryPageData();
    });
  }

  ngAfterViewInit() {
    console.log('ngAfterViewInit selectedType:', oGbThis.selectedType);
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;

      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }

  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectFromCustomerForDocketTat':
        oGbThis.oDocketDataEntity.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;

      case 'SelectFromBranchForRoute':
        oGbThis.oDocketDataEntity.FromBranch = oEmptyFk;
        sFieldName = 'FromBranch';
        break;

      case 'SelectToBranchForRoute':
        oGbThis.oDocketDataEntity.ToBranch = oEmptyFk;
        sFieldName = 'ToBranch';
        break;

      case 'SelectFromCityForDocketTat':
        oGbThis.oDocketDataEntity.FromCity = oEmptyFk;
        sFieldName = 'FromCity';
        break;

      case 'SelectToCityForDocketTat':
        oGbThis.oDocketDataEntity.ToCity = oEmptyFk;
        sFieldName = 'ToCity';
        break;

      default:
    }
    return oPageFkFieldsKeys;
  }

  //Radio Buttons Code Starts
  onRadioSelect(selectedType: string): void {
    if (oGbThis.selectedType === 'BranchToBranch') {
      oGbThis.DktFlag = "0";
    } else if (oGbThis.selectedType === 'CityToCity') {
      oGbThis.DktFlag = "1";
    } else if (oGbThis.selectedType === 'kmTokm') {
      oGbThis.DktFlag = "2";
    }
    console.log('Selected Type:', oGbThis.selectedType, 'DktFlag:', oGbThis.DktFlag);
    // oGbThis.nComboSetupStage = 0; 
    oGbThis.ManagePresaveValidations();
  }
  //Radio Buttons Code End

  onClickBackToDocketViewList(oEvent: any) {
    let sRoutePath: string = "DockettatList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );
  }

  getDocketEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getDocketEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    console.log(oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDocketDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log(oGbThis.oDocketDataEntity.CutOffTime);

      console.log("oDocketDataEntity",oGbThis.oDocketDataEntity);


      

      if (sGbEntityRowId === '-1') {
        oGbThis.oDocketDataEntity.CreatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDocketDataEntity.CreatedDate);
      }

      if (oGbThis.oDocketDataEntity && oGbThis.oDocketDataEntity.CutOffTime) {
        console.log('CutOffTime before validation:', oGbThis.oDocketDataEntity.CutOffTime);
        if (typeof oGbThis.oDocketDataEntity.CutOffTime === 'string' && oGbThis.oDocketDataEntity.CutOffTime.length >= 5) {
          oGbThis.oDocketDataEntity.CutOffTime = oGbThis.oDocketDataEntity.CutOffTime.substring(0, 5);
          console.log('CutOffTime after substring:', oGbThis.oDocketDataEntity.CutOffTime);
        } else {
          console.error('Invalid CutOffTime format:', oGbThis.oDocketDataEntity.CutOffTime);
          oGbThis.oDocketDataEntity.CutOffTime = '';
        }
      } else {
        console.log('CutOffTime is null or undefined');
      }

      if (oGbThis.oDocketDataEntity && oGbThis.oDocketDataEntity.DktFlag !== undefined) {
        oGbThis.DktFlag = oGbThis.oDocketDataEntity.DktFlag.toString();
        console.log('Backend DktFlag:', oGbThis.DktFlag);

        console.log('EntityRowId:', sGbEntityRowId);
        if (sGbEntityRowId === "-1") {
          console.log('Add New Mode: Resetting selectedType');
          oGbThis.selectedType = 'BranchToBranch';
          console.log('EntityRowId is -1, resetting selectedType:', oGbThis.selectedType);
          oGbThis.isAddNew = true;
        } else {
          oGbThis.isAddNew = false;

          switch (oGbThis.DktFlag) {
            case "0":
              oGbThis.selectedType = 'BranchToBranch';
              console.log('selectedType:', oGbThis.selectedType);
              break;
            case "1":
              oGbThis.selectedType = 'CityToCity';
              console.log('selectedType:', oGbThis.selectedType);
              break;
            case "2":
              oGbThis.selectedType = 'kmTokm';
              console.log('selectedType:', oGbThis.selectedType);
              break;
            default:
              oGbThis.selectedType = '';
              break;
          }
        }
      } else {
        oGbThis.DktFlag = null;
        oGbThis.selectedType = null;
      }
      console.log('IsAddnew', oGbThis.isAddNew, sGbEntityRowId)
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDocketDataEntity);
      sLoadMsg = (lIsNewEntity) ? "Please enter DocketTAT data to create new DocketTAT entry" : "Existing DocketTAT data loaded on page";
      ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    });
  }

  isRadioDisabled(type: string): boolean {

    // In Add New mode → nothing disabled
    if (oGbThis.isAddNew) {
      return false;
    }

    // In Edit mode → disable all except selected one
    return oGbThis.selectedType !== type;
  }

  //Combo Boxes Code Start 
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDocketDataEntity)) {
      sLoadMsg = "Please enter data to create new DocketTAT entry";
    } else if (oGbThis.oDocketDataEntity.IsDisableModify) {
      sLoadMsg = "Selected DocketTAT is Link to DocketTAT or closed, loaded data cannot be modified and saved";
    } else {
      sLoadMsg = "Selected DocketTAT is open, loaded data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromBranchForRoute':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToBranchForRoute':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromCityForDocketTat':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToCityForDocketTat':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] =  oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromCustomerForDocketTat':
        break;
      // case 'SelectGcListAvailableForDocketTAT': case 'SelectGcListAvailableForDocketTATCombo':
      //   oSearchDataSpec.CustomSearchParms['sGdmToBranchRowId'] = oGbThis.oDocketDataEntity.docketTAT.FromBranch.Code;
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
        oGbThis.oDocketDataEntity.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDocketDataEntity.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForRoute':
        oGbThis.oDocketDataEntity.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDocketDataEntity.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectFromCityForDocketTat':
        oGbThis.oDocketDataEntity.FromCity.Code = aSelectedRecords[0].Code;
        oGbThis.oDocketDataEntity.FromCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromCity';
        break;
      case 'SelectToCityForDocketTat':
        oGbThis.oDocketDataEntity.ToCity.Code = aSelectedRecords[0].Code;
        oGbThis.oDocketDataEntity.ToCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToCity';
        break;
      case 'SelectFromCustomerForDocketTat':
        oGbThis.oDocketDataEntity.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDocketDataEntity.Customer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        break;

      default:
    }
  }
  //Combo Boxes Code End

  //Edit Code on EntryPage Start
  onClickGoToDocketEntry(sEntityRowId: any) {
    console.log('Initial selectedType:', oGbThis.selectedType);
    let sRoutePath: string = "DockettatEntry";

    oGbThis.isAddNew = sEntityRowId === "-1";
    oGbThis.isEditing = !oGbThis.isAddNew;
    oGbThis.selectedType = '';
    console.log('After reset selectedType:', oGbThis.selectedType);
    const currentRoute = this.oRouter.url;
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      console.log('Route navigation completed. Current selectedType:', oGbThis.selectedType);
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
        {
          EntityRowId: sEntityRowId,
          LegacySessionId: sGbLegacySessionId,
        },
        queryParamsHandling: null
      }
      );
    });
  }
  //Edit Code on EntryPage End

  //Save Form Logic Start 
  isSubmitting: boolean = false;
  docketTATEntrySave(oEvent: any): void {

    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    oGbThis.oDocketDataEntity.DktFlag = String(oGbThis.DktFlag);

    let sDocketEntryEntityGraph: string = JSON.stringify(oGbThis.oDocketDataEntity),
      oDataInPackets: any = { DataEntity: sDocketEntryEntityGraph },
      oDataSaveInfo: any = {}, sContext = 'saveDocketEntityGraph',
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDocketDataEntity);

    let sValidationsFailedMsg: string = "";
    sValidationsFailedMsg = oGbThis.ManagePresaveValidations();

    if (sValidationsFailedMsg) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, sValidationsFailedMsg, 'head');
      return;
    }

    if (confirm("Are you sure you want to Save Docket Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        } else {
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          let sRoutePath: string = '/DockettatEntry';
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams:
                    {
                      EntityRowId: sGbEntityRowId,
                      LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId,
                      DktFlag: oGbThis.DktFlag
                    },
                    queryParamsHandling: null
                  }
                  )
                })
              } else {
                oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                  let updatedQueryParams = { EntityRowId: sGbEntityRowId, LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId }; // Overwrite with new EntityRowId
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
                });
              }
            })
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }
  }
  //Save Form Ended 

  // PreSaveValidation Code Start
  ManagePresaveValidations(): string {
    console.log('DktFlag:', oGbThis.DktFlag, 'Selected Type:', oGbThis.selectedType);

    let msg = "";
    let consolidatedMessage = "";

    // 1. Basic Type Selection Check
    if (!oGbThis.selectedType || oGbThis.selectedType === '') {
      return "Please select a type (BranchToBranch, CityToCity, or KmTokm).";
    }

    // 2. Branch To Branch Validations
    if (oGbThis.selectedType === 'BranchToBranch' && oGbThis.DktFlag === "0") {
      const fromBranch = oGbThis.oDocketDataEntity.FromBranch;
      const toBranch = oGbThis.oDocketDataEntity.ToBranch;

      if (!fromBranch.Text || fromBranch.Text === '') consolidatedMessage += "From Branch, ";
      if (!toBranch.Text || toBranch.Text === '') consolidatedMessage += "To Branch, ";

      if (fromBranch.Code && toBranch.Code && fromBranch.Code !== '-1' && fromBranch.Code === toBranch.Code) {
        msg += "From Branch and To Branch Can not be the same. ";
      }
    }

    // 3. City To City Validations
    else if (oGbThis.selectedType === 'CityToCity' && oGbThis.DktFlag === "1") {
      const fromCity = oGbThis.oDocketDataEntity.FromCity;
      const toCity = oGbThis.oDocketDataEntity.ToCity;

      if (!fromCity.Text || fromCity.Text === '') consolidatedMessage += "From City, ";
      if (!toCity.Text || toCity.Text === '') consolidatedMessage += "To City, ";

      if (fromCity.Code && toCity.Code && fromCity.Code !== '-1' && fromCity.Code === toCity.Code) {
        msg += "From City and To City Can not be the same. ";
      }
    }

    // 4. KM To KM Validations
    else if (oGbThis.selectedType === 'kmTokm' && oGbThis.DktFlag === "2") {
      const fromKM = oGbThis.oDocketDataEntity.FromKM;
      const toKM = oGbThis.oDocketDataEntity.ToKM;

      if (fromKM === undefined || fromKM === null || fromKM === '') consolidatedMessage += "From Km, ";
      if (toKM === undefined || toKM === null || toKM === '') consolidatedMessage += "To Km, ";

      if (fromKM !== null && toKM !== null && Number(fromKM) >= Number(toKM)) {
        msg += "From KM should be less than To KM. ";
      }
    }

    // 5. TAT Days Negative & Zero Validations
    const tatInternal = Number(oGbThis.oDocketDataEntity.TatDaysInternal);
    const tatCustomer = Number(oGbThis.oDocketDataEntity.TatDaysCustomer);

    // Internal TAT Validation
    if (!oGbThis.oDocketDataEntity.TatDaysInternal || tatInternal === 0) {
      consolidatedMessage += "TAT Days Internal, ";
    } else if (tatInternal < 0) {
      msg += "TAT Days Internal cannot be negative. ";
    }

    // Customer TAT Validation
    if (!oGbThis.oDocketDataEntity.TatDaysCustomer || tatCustomer === 0) {
      consolidatedMessage += "TAT Days Customer, ";
    } else if (tatCustomer < 0) {
      msg += "TAT Days Customer cannot be negative. ";
    }

    // 6. Formatting the final message
    let finalMsg = "";
    if (consolidatedMessage !== "") {
      finalMsg = "Please select (" + consolidatedMessage.trim().replace(/,\s*$/, ") ");
    }

    if (msg !== "") {
      finalMsg += msg;
    }

    return finalMsg.trim();
  }

}
// PreSaveValidation Code End

// Displaying Message Code Starts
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
// Displaying Message Code Starts