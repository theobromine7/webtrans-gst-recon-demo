import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, Optional, Inject } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';


let sGbComponentId = 'LGT_AREA_MASTER';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-area-entry',
  templateUrl: './area-entry.component.html',
  styleUrls: ['./area-entry.component.css']
})
export class AreaEntryComponent implements OnInit {
  isEditMode: boolean = false;
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    @Optional() public dialogRef?: MatDialogRef<AreaEntryComponent>,
    @Optional() @Inject(MAT_DIALOG_DATA) public data?: any
  ) {

  }
  @ViewChildren('partyMasterArea,partyMasterCityArea', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  AddressEmptyRecord: any = {};
  oDataEntity: any = {};
  oDataEntityWithNewEntryData: any = {};
  DeptDetailRecord: any = {};
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //citytext: string = '';
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  isModal: boolean = false;



  ngOnInit(): void {
    oGbThis = this;
    this.isModal = this.data?.isModal === true;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
  }
  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new entry";
    } else {
      sLoadMsg = "Selected Area Master is open, loaded data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, oGbThis);
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectDistrictForParty_MasterBilling':
        break;
      case 'SelectFromCity':
        break;
      default:
    }
    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    console.log("API Response for Combo-Box:", aSelectedRecords);

    if (!aSelectedRecords || aSelectedRecords.length === 0) {
      console.warn("No records selected.");
      return;
    }
    switch (sSearchDataConfigId) {

      case 'SelectDistrictForParty_MasterBilling':
        oGbThis.oDataEntity.District.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.District.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'partyMasterArea';
        break
      case 'SelectFromCity':
        oGbThis.oDataEntity.City.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.City.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'partyMasterCityArea';
        break
    }
  }
  onFormChangeEvent(oEvent: any) {
  }
  onCloseClickArea(): void {
    if (this.isModal && this.dialogRef) {
      this.dialogRef.close();
    } else {
      this.oRouter.navigate(['/App/area-list']);
    }
  }

  onClickGoToAreaList(oEvent: any) {
    let sRoutePath: string = "area-list";
    oGbThis.oRouter.navigate([sRoutePath],
      {
        queryParams:
        {
          LegacySessionId: sGbLegacySessionId
        },
        queryParamsHandling: null
      }
    );
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);

      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);

      // lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.AreaDataMaster);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });

  }
  isSubmitting: boolean = false;

  // SaveEntity(oEvent: any): void {
  //       if (oGbThis.isSubmitting) {
  //  return;
  //       }
  //       oGbThis.isSubmitting = true;
  //       let sUserEntryPartyEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
  //         oDataInPackets: any = { DataEntity: sUserEntryPartyEntityGraph },
  //         sContext = "saveEntityGraphForArea";

  //       const invalidField = oGbThis.validateForm();
  //       if (invalidField) {
  //         oGbThis.isSubmitting = false;
  //         ManageMsgPanel.showScreenMessage('Error', `Please select ${invalidField}`);
  //  return;
  //       }
  //          if (confirm('Are you sure you want to Save Entry?')) {

  //         // Check if at least one record is not marked as delete (DBAction !== 3)
  //             oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
  //               console.log(oApiResponse.Result)
  //               console.log(oApiResponse.ErrorMsg)
  //               console.log(oApiResponse)
  //               if (oApiResponse.Result < 0) {
  //             console.error(oApiResponse.ErrorMsg);
  //             ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.DataOutPackets["StatusMsg"] + '' + oApiResponse.ErrorMsg, 'head');
  //              ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
  //         } else {
  //             console.log("datapass", oApiResponse);
  //             oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

  //             console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  //             ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"]);
  //             let sRoutePath: string = "/App/area-entry";
  //             oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
  //               .afterClosed().subscribe(() => {
  //                 if (sGbEntityRowId > '0') {
  //                   sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
  //                   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                     oGbThis.oRouter.navigate(
  //                       [sRoutePath], {
  //                       queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
  //                       }

  //                     );
  //                 });
  //                 } else
  //                   if (sGbEntityRowId === '-1') {
  //                     oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //                       oGbThis.oRouter.navigate(
  //                         [sRoutePath], {
  //                         queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
  //                       }
  //                       );
  //                     });
  //                   }
  //               });
  //             console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  //           }
  //           oGbThis.isSubmitting = false;
  //         });
  //       }
  //       else {
  //         oGbThis.isSubmitting = false;
  //       }
  //     }





  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph },
      sContext = "saveEntityGraphForArea";
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`);
      return;
    }
    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage(MsgType.Error, 'Area Id Already Exit ', oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
          //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"]);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          oGbThis.oDataEntityWithNewEntryData = JSON.parse(oApiResponse.DataOutPackets['DataEntityWithNewEntryData']);
          const createdAreaName = oGbThis.oDataEntityWithNewEntryData?.name;
          const createdAreaRowId = oGbThis.oDataEntityWithNewEntryData?.RowId;

          console.log("Created Area Name:", createdAreaName);
          console.log("Created Area RowId:", createdAreaRowId);
          if (oGbThis.isModal && oGbThis.dialogRef) {

            oGbThis.oComboDialogService
              .openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed()
              .subscribe(() => {

                oGbThis.dialogRef.close({
                  fieldToUpdate: oGbThis.data?.fieldToUpdate,
                  Area_Code: createdAreaRowId,
                  Area_Text: createdAreaName
                });

              });

            oGbThis.isSubmitting = false;

            return;
          }


          let sRoutePath: string = "/App/area-entry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];

              } else if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                  }
                  );
                });
              } else {
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null });
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }
  }

  validateForm(): string | null {

    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.name, name: 'area name' },
      { textValue: oGbThis.oDataEntity?.pincode, name: 'pincode' },
      { textValue: oGbThis.oDataEntity?.District?.Text, codeValue: oGbThis.DeviceType?.Code, name: 'District' },
      { textValue: oGbThis.oDataEntity?.City?.Text, codeValue: oGbThis.DeviceType?.Code, name: 'City' },
    ];


    const requiredField = [];
    // Check required fields
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;
      // Check for empty or invalid text fields
      if (textValue === null || textValue === undefined || textValue.trim() === '') {
        return name; // Return the first invalid text field name
      }
      //validation for pincode 
      if (typeof name === 'string' && name.toLowerCase() === 'pincode') {
        const pincodeStr = (textValue ?? '').toString().trim();
        if (!/^\d{6}$/.test(pincodeStr)) {
          return 'Pincode must be a 6-digit number';
        }
      }
      // Check for invalid code fields (e.g., -1 or 0)
      if (codeValue !== null && (codeValue === -1 || codeValue === 0)) {
        return name; // Return the first invalid code field name
      }
    }



    // Validate each required field
    for (const field of requiredField) {
      const { value, name, isNumeric, minValue } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        return name;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0))) {
        return name;
      }


    }

    // If all validations pass, return null
    return null;
  }
  onClickGoToAreaEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "App/area-entry";
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};