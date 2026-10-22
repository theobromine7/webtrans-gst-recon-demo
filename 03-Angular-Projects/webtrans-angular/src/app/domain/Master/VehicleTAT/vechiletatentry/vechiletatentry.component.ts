import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChildren } from '@angular/core';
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
let sGbComponentId = 'LGT_VEHICLETAT';
let ManageMsgPanel: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-vechiletatentry',
  templateUrl: './vechiletatentry.component.html',
  styleUrls: ['./vechiletatentry.component.css']
})

export class VechiletatentryComponent implements OnInit {

  constructor(private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }

  @ViewChildren('FromBranch,ToBranch,FromCity,ToCity,Customer,VehicleType', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oVehicleDataEntity: any = {};
  oAppDataLists: any = {};
  oAppVariables: any = {};
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lPageDataLoaded: Promise<boolean>;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  selectedType: string = '';
  DktFlag: string = '';
  isEditing: boolean = false;
  isAddNew: boolean = false;
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
      oGbThis.getVechileEntryPageData();
    });
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    oGbThis = this;

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }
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
    oGbThis.validateForm();
  }
  //Radio Buttons Code End

  onClickBackToVechileTATViewList(oEvent: any) {
    let sRoutePath: string = "vehicleList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  getVechileEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getVehicleEntryPageData';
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
      oGbThis.oVehicleDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      if (oGbThis.oVehicleDataEntity && oGbThis.oVehicleDataEntity.Dktflag !== undefined) {
        oGbThis.DktFlag = oGbThis.oVehicleDataEntity.Dktflag.toString();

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

      console.log("oLogisticSessionData", oGbThis.oLogisticSessionData);

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oVehicleDataEntity);
      sLoadMsg = lIsNewEntity ? "Please enter data to create new  entry" : "Existing viewlist loaded on page";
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

  onClickGoToVechileEntry(sEntityRowId: any) {
    let sRoutePath: string = "VcEntry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: sEntityRowId,
      },
      queryParamsHandling: null
    }
    );
  }


  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oVehicleDataEntity)) {
      sLoadMsg = "Please enter data to create new DocketTAT entry";
    } else if (oGbThis.oVehicleDataEntity.IsDisableModify) {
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
      case 'SelectFromCityForVehicleTat':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToCityForVehicleTat':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] =  oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromCustomerForVehicleTat':
        break;
      case 'SelectVehicleTypeForVehicleTat':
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
        oGbThis.oVehicleDataEntity.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oVehicleDataEntity.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';
        break;
      case 'SelectToBranchForRoute':
        oGbThis.oVehicleDataEntity.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oVehicleDataEntity.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectFromCityForVehicleTat':
        oGbThis.oVehicleDataEntity.FromCity.Code = aSelectedRecords[0].Code;
        oGbThis.oVehicleDataEntity.FromCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromCity';
        break;
      case 'SelectToCityForVehicleTat':
        oGbThis.oVehicleDataEntity.ToCity.Code = aSelectedRecords[0].Code;
        oGbThis.oVehicleDataEntity.ToCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToCity';
        break;
      case 'SelectVehicleTypeForVehicleTat':
        oGbThis.oVehicleDataEntity.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oVehicleDataEntity.VehicleType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleType';
        break;
      case 'SelectFromCustomerForVehicleTat':
        oGbThis.oVehicleDataEntity.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oVehicleDataEntity.Customer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        break;
      default:
    }
  }

  //Edit Code on EntryPage Start
  onClickGoToDocketEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "VcEntry";
    const currentRoute = this.oRouter.url;
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
        {
          EntityRowId: sEntityRowId,
          LegacySessionId: sGbLegacySessionId
        },
        queryParamsHandling: null
      }

      );
    });
  }
  //Edit Code on EntryPage End


  //Save Method Start
  isSubmitting: boolean = false;
  vehicleTATEntrySave(oEvent: any): void {

    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    oGbThis.oVehicleDataEntity.DktFlag = String(oGbThis.DktFlag);
    console.log("Inside_SAVE_oLogisticSessionData", oGbThis.oLogisticSessionData);


    let sVehicleEntryEntityGraph: string = JSON.stringify(oGbThis.oVehicleDataEntity),
      oDataInPackets: any = { DataEntity: sVehicleEntryEntityGraph },
      oDataSaveInfo: any = {}, sContext = 'saveVehicleEntityGraph',
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oVehicleDataEntity);

    let sValidationsFailedMsg: string = "";
    sValidationsFailedMsg = oGbThis.ManagePresaveValidations();

    if (sValidationsFailedMsg) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, sValidationsFailedMsg, 'head');
      return;
    }

    if (confirm("Are you sure you want to Save Vehicle TAT Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        } else {
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          let sRoutePath: string = '/VcEntry';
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

  ManagePresaveValidations(): string {

    console.log('DktFlag:', oGbThis.DktFlag, 'Selected Type:', oGbThis.selectedType);

    let msg = "";
    let consolidatedMessage = "";

    // if (oGbThis.isEditContext) {
    //   if (!oGbThis.selectedType || oGbThis.selectedType === '') {
    //     return "Please select a type (BranchToBranch, CityToCity, or KmTokm).";
    //   }
    //   return "";
    // }

    if (!oGbThis.selectedType || oGbThis.selectedType === '') {
      msg = "Please select a type (BranchToBranch, CityToCity, or KmTokm).";
      return msg;
    } else {
      oGbThis.sUxMsg = "Please enter data to create new DocketTAT entry";
    }

    if (oGbThis.selectedType === 'BranchToBranch' && oGbThis.DktFlag === "0") {
      if (!oGbThis.oVehicleDataEntity.FromBranch.Text || oGbThis.oVehicleDataEntity.FromBranch.Text === '') {
        consolidatedMessage += "From Branch, ";
        msg += "Please select From Branch. ";
      }
      if (!oGbThis.oVehicleDataEntity.ToBranch.Text || oGbThis.oVehicleDataEntity.ToBranch.Text === '') {
        consolidatedMessage += "To Branch, ";
        msg += "Please select To Branch. ";
      }
    } else if (oGbThis.selectedType === 'CityToCity' && oGbThis.DktFlag === "1") {
      if (!oGbThis.oVehicleDataEntity.FromCity.Text || oGbThis.oVehicleDataEntity.FromCity.Text.trim() === '' || !oGbThis.oVehicleDataEntity.FromCity) {
        consolidatedMessage += "From City, ";
        msg += "Please select From City, ";
      }
      if (!oGbThis.oVehicleDataEntity.ToCity.Text || oGbThis.oVehicleDataEntity.ToCity.Text.trim() === '' || !oGbThis.oVehicleDataEntity.ToCity) {
        consolidatedMessage += "To City, ";
        msg += "To City, ";
      }
    } else if (oGbThis.selectedType === 'kmTokm' && oGbThis.DktFlag === "2") {
      if (!oGbThis.oVehicleDataEntity.FromKM || oGbThis.oVehicleDataEntity.FromKM === undefined || oGbThis.oVehicleDataEntity.FromKM === null || oGbThis.oVehicleDataEntity.FromKM <= 0) {
        consolidatedMessage += "From Km, ";
        msg += "Please enter valid From KM. ";
      }
      if (!oGbThis.oVehicleDataEntity.ToKM || oGbThis.oVehicleDataEntity.ToKM === undefined || oGbThis.oVehicleDataEntity.ToKM === null || oGbThis.oVehicleDataEntity.ToKM <= 0) {
        consolidatedMessage += "To Km, ";
        msg += "Please enter valid To KM. ";
      }
      // New Validation: FromKM must be less than ToKM
      const fromKM = oGbThis.oVehicleDataEntity.FromKM;
      const toKM = oGbThis.oVehicleDataEntity.ToKM;
      if (fromKM && toKM && fromKM > 0 && toKM > 0 && fromKM >= toKM) {
        consolidatedMessage += "From KM should be less than To KM, ";
      }
    }

    if (!oGbThis.oVehicleDataEntity.Customer.Text || oGbThis.oVehicleDataEntity.Customer.Text === '') {
      consolidatedMessage += "Customer Name, ";
      msg += "Customer Name,";
    }
    if (oGbThis.oVehicleDataEntity.TatDaysInternal === 0 || !oGbThis.oVehicleDataEntity.TatDaysInternal) {
      consolidatedMessage += "TAT Days Internal, ";
      // msg += "TATDays Internal,";
    }
    if (oGbThis.oVehicleDataEntity.TatDaysCustomer === 0 || !oGbThis.oVehicleDataEntity.TatDaysCustomer) {
      consolidatedMessage += "TAT Days Customer, ";
      // msg += "TATDays Customer,";
    }
    if (!oGbThis.oVehicleDataEntity.VehicleType.Text || oGbThis.oVehicleDataEntity.VehicleType.Text === '') {
      consolidatedMessage += "VehicleType";
      // msg += "VehicleType";
    }
    //  else {
    //   if (consolidatedMessage !== "") {
    //     consolidatedMessage = "Please select (" + consolidatedMessage.trimEnd().replace(/,\s*$/, ")");
    //   }
    // }

    // if (msg.trim() === "") {
    //   return consolidatedMessage;
    // }
    return consolidatedMessage;
  }

  validateForm(): void {
    //let msg: string = '';
    if (!oGbThis.selectedType || oGbThis.selectedType === '') {
      oGbThis.sUxMsg = "Please select a type (BranchToBranch, CityToCity, or KmTokm).";
      // return msg;
    } else {
      oGbThis.sUxMsg = "Please enter data to create new DocketTAT entry";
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