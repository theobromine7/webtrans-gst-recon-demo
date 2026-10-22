// import { Component, OnInit } from '@angular/core';

// @Component({
//   selector: 'app-fuel-rate-entry',
//   templateUrl: './fuel-rate-entry.component.html',
//   styleUrls: ['./fuel-rate-entry.component.css']
// })
// export class FuelRateEntryComponent implements OnInit {

//   constructor() { }

//   ngOnInit(): void {
//   }

// }


import { ChangeDetectorRef, Component, ElementRef,Input, HostListener, NgZone, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
let sGbComponentId = 'LGT_FUEL_RATE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';


let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};

@Component({
  selector: 'app-fuel-rate-entry',
  templateUrl: './fuel-rate-entry.component.html',
  styleUrls: ['./fuel-rate-entry.component.css']
})
export class FuelRateEntryComponent implements OnInit {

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

  @ViewChildren('Vendor,Vehicle,Driver', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oAppDataLists: any = {};

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;
  oDataEntity: any = {};
  yearMonthValue: string = ''; // format: YYYY-MM
  YearMonth: string = ''; // format: YYYY-MM

  ngOnInit(): void {
    oGbThis = this;
    console.log("check");
    if (oGbThis.entityRowId!=null && oGbThis.legacySessionId!=null) {
      sGbEntityRowId = oGbThis.entityRowId;
      oGbThis.sGbLegacySessionId = oGbThis.legacySessionId;     
 
      console.log('next target',sGbEntityRowId);
      oGbThis.getEntryPageData();
  } 
  else
  {
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId']

      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getEntryPageData();
    
    });

  }
}

// onYearMonthChange(): void {
//   if (!oGbThis.YearMonth) {
//     oGbThis.oDataEntity.fuelRateDataModel.Year = null;
//     oGbThis.oDataEntity.fuelRateDataModel.Month = null;
//     return;
//   }

//   const parts = oGbThis.YearMonth.split('-');

//   oGbThis.oDataEntity.fuelRateDataModel.Year = Number(parts[0]);   // YYYY
//   oGbThis.oDataEntity.fuelRateDataModel.Month = Number(parts[1]);  // MM
// }

onYearMonthChange(event: any): void {
  oGbThis.YearMonth = event.target.value;

  console.log('Selected Year-Month:', oGbThis.YearMonth);

  // Example: split Year & Month
  if (oGbThis.YearMonth) {
     const parts = oGbThis.YearMonth.split('-');
   oGbThis.oDataEntity.fuelRateDataModel.Year = Number(parts[0]);   // YYYY
   oGbThis.oDataEntity.fuelRateDataModel.Month = Number(parts[1]);  // MM

  }
}

populateEditData(data: any): void {

  this.oDataEntity.fuelRateDataModel = data;

  const year = data.Year;
  const month = data.Month;

  if (year && month) {
    // month must be 2 digits
    this.YearMonth = `${year}-${month.toString().padStart(2, '0')}`;
  }
}

closeDatePicker(event: Event) {
  (event.target as HTMLInputElement).blur();
}
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {

    let sRoutePath: string = "FuelRateEntry";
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
  onClickGoToList(oEvent: any) {
    let sRoutePath: string = "FuelRateList";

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
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.fuelRateDataModel)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      // case 'SelectVehicleFuel':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectCommonVehicleVendor':
      //   //   oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectVehicledriverFuel':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      // case 'SelectVehicleFuel':
      //   oGbThis.oDataEntity.fuelRateDataModel.Vehicle.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.fuelRateDataModel.Vehicle.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'Vehicle';
      //   break;
      // case 'SelectCommonVehicleVendor':
      //   oGbThis.oDataEntity.fuelRateDataModel.Vendor.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.fuelRateDataModel.Vendor.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'Vendor';
      //   break;
      // case 'SelectVehicledriverFuel':
      //   oGbThis.oDataEntity.fuelRateDataModel.Driver.Code = aSelectedRecords[0].Code;
      //   oGbThis.oDataEntity.fuelRateDataModel.Driver.Text = aSelectedRecords[0].Text;
      //   sComboTargetId = 'Driver';
      //   break;
      default:
    }


    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  onFormChangeEvent(oEvent: any) {
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "NATURE,BILL_RECEIPT_TYPES,VEHICLE_FUEL_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_FUEL_RATE', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oDataEntity:", oGbThis.oDataEntity)
      // oGbThis.sDetailEmpty =oApiResponse.DataOutPackets["DetailEmptyRecord"];
      // oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      //   oGbThis.DetailEmptyRecord.RowId =  UtilityService.getRandomRowId();
     

        oGbThis.getFuelRateById(sGbEntityRowId, (oDataEntity: any) => {
      
          oGbThis.populateEditData(oDataEntity);
      
        });
      
      

      oGbThis.lPageDataLoaded = Promise.resolve(true);

    if(sGbEntityRowId=='-1'){
    console.log("oGbThis.oLogisticSessionData",oGbThis.oLogisticSessionData);
      oGbThis.oDataEntity.fuelRateDataModel.CreateBranch2Branch.Code=oGbThis.oLogisticSessionData.LoginBranch.Code;
      oGbThis.oDataEntity.fuelRateDataModel.CreateBranch2Branch.Text=oGbThis.oLogisticSessionData.LoginBranch.Text;
      oGbThis.oDataEntity.fuelRateDataModel.CreateUser.Code=oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.fuelRateDataModel.CreateUser.Text=oGbThis.oLogisticSessionData.LoginUser.Text;

    }
    else{
      oGbThis.oDataEntity.fuelRateDataModel.UpdateBranch2Branch.Code=oGbThis.oLogisticSessionData.LoginBranch.Code;
      oGbThis.oDataEntity.fuelRateDataModel.UpdateBranch2Branch.Text=oGbThis.oLogisticSessionData.LoginBranch.Text;      
      oGbThis.oDataEntity.fuelRateDataModel.ModifyUser.Code=oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.fuelRateDataModel.ModifyUser.Text=oGbThis.oLogisticSessionData.LoginUser.Text;

    }

      sLoadMsg = (lIsNewEntity) ? "Please enter Fuel data to create new Fuel entry" : "Existing Fuel data loaded on page";
    });
  }
  isSubmitting: boolean = false;

  onSubmitRouteForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    const sUserEntryRouteEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryRouteEntityGraph };
    const sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.fuelRateDataModel);


    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    if(sGbEntityRowId=='-1'){
      ManageMsgPanel.showScreenMessage('info', 'Ready To Save', oGbThis);

    }else{    ManageMsgPanel.showScreenMessage('info', 'Ready To Update', oGbThis);
    }

    console.log("sUserEntryRouteEntityGraph", sUserEntryRouteEntityGraph)
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_FUEL_RATE', sContext, oDataInPackets, true, (oApiResponse: any) => {
        oGbThis.oComboDialogService.openInfoDialog(
          lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
          lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
          oApiResponse.DataOutPackets["StatusMsg"],
          ['ok']
        ).afterClosed().subscribe(() => {
          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
          } else {
            console.log("datapass", oApiResponse)
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

            // confirm(statusMessage);

            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
            if (sGbEntityRowId == '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            }
            else { oGbThis.onClickGoToNewEntry(oEvent, updatedrowid); }

            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
            if (lIsNewDataEntity) {
              ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
              // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);

            } else {
              ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            }
            //oGbThis.onClickGoToLhsList();
          }
        });
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }

  Managepresavevalidation(): string {
    let msg = "";

    const fuel = oGbThis.oDataEntity.fuelRateDataModel;

    // Fuel Type
    if (!fuel.FuelType?.Code || fuel.FuelType.Code === "-1") {
      msg += "Please select Fuel Type. ";
    } 
    // Rate
    if (fuel.Rate == null || fuel.Rate <= 0) {
      msg += "Please enter Price per Liter. ";
    } 
    if (!oGbThis.YearMonth) {
      msg += "Please select Year/Month. ";
    }
    

    return msg.trim();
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