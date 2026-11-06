import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChildren, Optional, Inject } from '@angular/core';
import { Router } from '@angular/router';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';

let oGbThis: any = null;
let sGbComponentId = 'LGT_LEDGERS';
let ManageMsgPanel: any = {};
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-ledgers-entry',
  templateUrl: './ledgers-entry.component.html',
  styleUrls: ['./ledgers-entry.component.css']
})
export class LedgersEntryComponent implements OnInit {

  constructor(private oRouter: Router,
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    @Optional() public dialogRef?: MatDialogRef<LedgersEntryComponent>,
    @Optional() @Inject(MAT_DIALOG_DATA) public data?: any
  ) { this.isModal = this.data?.isModal === true; }

  @ViewChildren('Ledgers2Maingroup,CostCategory,btnDepartment', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oLedgersDataEntity: any = {};
  oDataEntityWithNewEntryData: any = {};
  sLed2CategoryEmptyRecord: string = '';
  oLed2CategoryEmptyRecord: any = {};
  //sDepartmentEmptyRecord: string = '';
  oDepartmentEmptyRecord: any = {};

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
  Currentdatetime: string = '';
  isModal: boolean = false;

  ngOnInit(): void {

    oGbThis = this;

    if (this.data && this.data.isModal) {
      this.isModal = true;
      sGbEntityRowId = String(this.data?.EntityRowId ?? '-1');
    } else {
      this.oActivatedRoute.queryParams.subscribe(params => {
        sGbLegacySessionId = params['LegacySessionId'];
        sGbEntityRowId = params['EntityRowId'] || '-1';
      });
    }

    oGbThis.Currentdatetime =
      oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    oGbThis.getLedgersEntryPageData();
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

  onClickBackToLedgersViewList(oEvent: any) {
    let sRoutePath: string = "LedgersList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  onCloseClickLedger(): void {
    if (this.isModal && this.dialogRef) {
      this.dialogRef.close();
    } else {
      this.oRouter.navigate(['/App/LedgersList']);
    }
  }


  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLedgersDataEntity.ledgersDataModel)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
    //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    console.log("comboDialog Filter called!", oSearchDataSpec.ConfigId);


    switch (oSearchDataSpec.ConfigId) {

      case 'SelectMainGroupForLedgers':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCostCategoryforLedgers':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectDepartmentforLedgers':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsFor();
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

      case 'SelectMainGroupForLedgers':
        oGbThis.oLedgersDataEntity.ledgersDataModel.Ledgers2Maingroup.Code = aSelectedRecords[0].Code;
        oGbThis.oLedgersDataEntity.ledgersDataModel.Ledgers2Maingroup.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Ledgers2Maingroup';
        break;

      case 'SelectCostCategoryforLedgers':
        // ledgers2CostCategory is a single object (see LedgersEntity model), not a list —
        // indexing it with [0] gave undefined and threw "Cannot read properties of undefined (reading 'CostCategory')".
        oGbThis.oLedgersDataEntity.ledgers2CostCategory.CostCategory.Code = aSelectedRecords[0].Code;
        oGbThis.oLedgersDataEntity.ledgers2CostCategory.CostCategory.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CostCategory';
        break;

      case 'SelectDepartmentforLedgers':

        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDepartmentRecord: any = JSON.parse(JSON.stringify(oGbThis.oDepartmentEmptyRecord));
          oNewDepartmentRecord.RowId = UtilityService.getRandomRowId();

          oNewDepartmentRecord.Department.Code = oSelectedRecord.Code;
          oNewDepartmentRecord.Department.Text = oSelectedRecord.Text;

          oGbThis.oLedgersDataEntity.ledgersDepartment.push(oNewDepartmentRecord);
        });

        sComboTargetId = 'btnDepartment';
        break;

      default:
    }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  comboDialogResetValueCallBack1(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {

      case 'SelectMainGroupForLedgers':
        oGbThis.oLedgersDataEntity.ledgersDataModel.Ledgers2Maingroup = oEmptyFk;
        sFieldName = 'Ledgers2Maingroup';
        break;
      case 'SelectCostCategoryforLedgers':
        oGbThis.oLedgersDataEntity.ledgers2CostCategory.CostCategory = oEmptyFk;
        sFieldName = 'CostCategory';
        break;
      // case 'SelectDepartmentforLedgers':
      //   oGbThis.oLedgersDataEntity.ledgersDepartment.Department = oEmptyFk;
      //   sFieldName = 'btnDepartment';
      //   break;


      default:
    }

    return oPageFkFieldsKeys;
  }

  getExcludeRowIdsFor(): string {

    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLedgersDataEntity.ledgersDepartment),

      aLedgersRowIds: string[] = [],
      sLedgersRowIds: string = "";

    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.Department?.Code) {
        aLedgersRowIds.push(oDeptDetail.Department.Code);
      }
    });

    // Optional: filter out rowIds if they meet a specific deletion condition
    // Example: exclude rowIds that are to be deleted (you can modify this logic)
    // aLhsRowIds = aLhsRowIds.filter(id => !idsToDelete.includes(id));

    sLedgersRowIds = aLedgersRowIds.join(',');

    return sLedgersRowIds;
  }
  getLedgersEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getLedgersEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "OBJECT_STATUS,OPEN_BAL",
      "EntityRowId": String(sGbEntityRowId)
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["LedgersDataEntity"]);

      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oLedgersDataEntity = JSON.parse(oApiResponse.DataOutPackets["LedgersDataEntity"]);
      //oGbThis.sLed2CategoryEmptyRecord = oApiResponse.DataOutPackets["ledgers2CostCategoryEmptyRecord"];
      //oGbThis.oLed2CategoryEmptyRecord = JSON.parse(oGbThis.sLed2CategoryEmptyRecord);
      oGbThis.sDepartmentEmptyRecord = oApiResponse.DataOutPackets["departmentEmptyRecord"];
      oGbThis.oDepartmentEmptyRecord = JSON.parse(oGbThis.sDepartmentEmptyRecord);
      console.log('oLedgersDataEntity:', oGbThis.oLedgersDataEntity);
      console.log('AppList:', oGbThis.oAppDataLists);
      console.log('EntityRowId:', sGbEntityRowId);

      const now = new Date();
      const yyyy = now.getFullYear();
      const mm = String(now.getMonth() + 1).padStart(2, '0');
      const dd = String(now.getDate()).padStart(2, '0');
      const HH = String(now.getHours()).padStart(2, '0');
      const MM = String(now.getMinutes()).padStart(2, '0');

      // If EffectiveDate is empty, set current date-time in proper datetime-local format
      if (!oGbThis.oLedgersDataEntity.ledgersDataModel.EffectiveDate) {
        oGbThis.oLedgersDataEntity.ledgersDataModel.EffectiveDate =
          `${yyyy}-${mm}-${dd}T${HH}:${MM}`;
      } else {
        // convert API format "2025-11-20T00:00:00" → "2025-11-20T00:00"
        const dt = oGbThis.oLedgersDataEntity.ledgersDataModel.EffectiveDate;
        oGbThis.oLedgersDataEntity.ledgersDataModel.EffectiveDate =
          dt.substring(0, 16); // yyyy-MM-ddTHH:mm
      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      console.log("oLogisticSessionData.LoginAccount.Code", oGbThis.oLogisticSessionData.LoginAccount.Code);
      oGbThis.oLedgersDataEntity.ledgersDataModel.Ledger2BusAcc.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;

      if (sGbEntityRowId == '-1') {

        oGbThis.oLedgersDataEntity.ledgersDataModel.CreateUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oLedgersDataEntity.ledgersDataModel.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oLedgersDataEntity.ledgersDataModel.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oLedgersDataEntity.ledgersDataModel.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;

        const defaultOption = oGbThis.oAppDataLists.OBJECT_STATUS.find(option => option.Text === 'Active');
        if (defaultOption) {
          oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Code = defaultOption.Code;
        }

        if (!oGbThis.oLedgersDataEntity.ledgersDepartment ||
          oGbThis.oLedgersDataEntity.ledgersDepartment.length === 0) {

          // create one empty child record
          let defaultDept = JSON.parse(JSON.stringify(oGbThis.oDepartmentEmptyRecord));
          oGbThis.oLedgersDataEntity.ledgersDepartment = [defaultDept];
        }

        // Now safely update first record
        oGbThis.oLedgersDataEntity.ledgersDepartment[0].Department.Code =
          oGbThis.oLogisticSessionData.LoginDept.Code;

        oGbThis.oLedgersDataEntity.ledgersDepartment[0].Department.Text =
          oGbThis.oLogisticSessionData.LoginDept.Text;


        // const defaultOption = oGbThis.oAppDataLists.OPEN_BAL.find(option => option.Text === 'cr.');
        // if (defaultOption) {
        //   oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Code = defaultOption.Code;
        // }

      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.repairReceiveHead);
        oGbThis.oLedgersDataEntity.ledgersDataModel.ModifyUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oLedgersDataEntity.ledgersDataModel.ModifyDate = oGbThis.Currentdatetime;
        oGbThis.oLedgersDataEntity.ledgersDataModel.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oLedgersDataEntity.ledgersDataModel.UpdatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;

      }
      oGbThis.lPageDataLoadCompleted = true;

    });
  }

  onFormChangeEvent(oEvent: any) {
  }
  GoToLedgersEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "LedgersEntry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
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
  //Edit Code on EntryPage End

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'OBJECT_STATUS':
        const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option) => option.Code === oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Code
        );
        if (OBJECT_STATUS) {
          oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Text = OBJECT_STATUS.Text;
        }
        console.log('Status', oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Code, oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Text);

        oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Code = -1;
        oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Text = '';
        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLed2CategoryEmptyRecord, 'AssignTo', 'AssignTo');

        break;

      case 'OPEN_BAL':
        const OPEN_BAL = oGbThis.oAppDataLists.OPEN_BAL.find(
          (option) => option.Code === oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Code
        );
        if (OPEN_BAL) {
          oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Text = OPEN_BAL.Text;
        }
        console.log('OPEN_BAL', oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Code, oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Text);

        oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Code = -1;
        oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Text = '';
        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLed2CategoryEmptyRecord, 'AssignTo', 'AssignTo');

        break;

    }
  }

  getFilteredDepartmentDetails() {
    return oGbThis.oLedgersDataEntity.ledgersDepartment[0]?.Department.filter(
      (udepartment) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(udepartment)
    );
  }
  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oLedgersDataEntity.ledgersDepartment);
    }
  }

  processEnableDisableDataMatrix(sControlId: string): boolean {

    let lRetValue = false;

    switch (sControlId) {

      // disable when checkbox is NOT checked

      case 'CostCategory':
        if (!oGbThis.oLedgersDataEntity.ledgersDataModel.CostCenterApplicable) {
          lRetValue = true
        }
        break;
      default:

        break;
    }

    return lRetValue;
  }



  isSubmitting: boolean = false;
  SaveLedgersEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
    // oGbThis.oDataEntity.repairReceiveHeadCreatedIP = oGbThis.oLocalIP;
    // oGbThis.oDataEntity.repairReceiveHeadUpdatedIP = oGbThis.oLocalIP;
    console.log("Open Balance before", oGbThis.oLedgersDataEntity.ledgersDataModel.OpenBalance);

    //  Read amount + CR/DR selection
    let amount = Number(oGbThis.oLedgersDataEntity.ledgersDataModel.OpenBalance);
    let openBalType = oGbThis.oLedgersDataEntity.ledgersDataModel.LedgersObjType2AppElm.Text; // DR / CR

    //  Convert to negative if CR
    if (openBalType === 'cr.') {
      amount = amount * -1;
    }
    else {
      amount = amount * 1;
    }
    // Assign back before saving
    oGbThis.oLedgersDataEntity.ledgersDataModel.OpenBalance = amount;
    console.log("Open Balance after", oGbThis.oLedgersDataEntity.ledgersDataModel.OpenBalance);

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oLedgersDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveLedgersEntityGraph";

    console.log("sUserEntryEntityGraph", sUserEntryEntityGraph);

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      //ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}`,'head');
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}`, 'head');
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        } else {
          console.log("datapass", oApiResponse);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"]);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          oGbThis.oDataEntityWithNewEntryData = JSON.parse(oApiResponse.DataOutPackets['DataEntityWithNewEntryData']);
          const createdAreaName = oGbThis.oDataEntityWithNewEntryData.ledgersDataModel.Ledger;
          const createdAreaRowId = oGbThis.oDataEntityWithNewEntryData.ledgersDataModel.RowId;
          console.log("Created Area Name:", createdAreaName);
          console.log("Created Area RowId:", createdAreaRowId);

          console.log("Is Modal:", oGbThis.isModal);
          console.log("DialogRef:", oGbThis.dialogRef);
          console.log("Injected Data:", oGbThis.data);
          if (oGbThis.isModal && oGbThis.dialogRef) {
            console.log("Inside Modal Close Block");
            oGbThis.dialogRef.close({
              fieldToUpdate: oGbThis.data?.fieldToUpdate,
              Ledger_Code: createdAreaRowId,
              Ledger_Text: createdAreaName
            });
            oGbThis.isSubmitting = false;
            return;
          }
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          let sRoutePath: string = "/LedgersEntry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = String(oApiResponse.DataOutPackets["DocRowId"]);
              } else if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId },
                  }
                  );
                });
              } else {
                oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }, queryParamsHandling: null });
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }
    else {
      oGbThis.isSubmitting = false;
    }
  }

  ManagePresaveValidations(): string {

    let msg = "";
    let consolidatedMessage = "";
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

  validateForm(): string {

    let requiredFields: any[] = [];

    if (oGbThis.isModal) {

      //  Validation when opened from Party page (Modal)
      requiredFields = [
        { value: oGbThis.oLedgersDataEntity.ledgersDataModel.Ledger, name: 'Ledger' },
        { value: oGbThis.oLedgersDataEntity.ledgersDataModel.Ledgers2Maingroup.Text, name: 'Under Group' }
      ];

     } else {

      //  Full page validation
      requiredFields = [
        { value: oGbThis.oLedgersDataEntity.ledgersDataModel.Ledger, name: 'Ledger' },
        { value: oGbThis.oLedgersDataEntity.ledgersDataModel.Ledgers2Maingroup.Text, name: 'Under Group' },
        { value: oGbThis.oLedgersDataEntity.ledgersDataModel.EffectiveDate, name: 'Effective Date' },
        { value: oGbThis.oLedgersDataEntity.ledgersDataModel.Status.Code, name: 'Status' },
        {
          value: oGbThis.oRafaiOrmWrapper
            .getNonDeletedDataRecords(oGbThis.oLedgersDataEntity.ledgersDepartment)
            .length > 0 ? 'valid' : null,
          name: 'Department'
        }
      ];
    }

    let messages = requiredFields.reduce((msg, field) => {
      if (!field.value || field.value === '-1' || field.value === 0) {
        msg += `${field.name}, `;
      }
      return msg;
    }, '');

    // ✅ Special Character Validation (Only for Ledger)
    const ledgerValue = oGbThis.oLedgersDataEntity.ledgersDataModel.Ledger;

    if (ledgerValue && !/^[a-zA-Z0-9 ,&~_.]+$/.test(ledgerValue)) {
      messages += `Ledger should not contain special characters, `;
    }

    messages = messages.replace(/,\s*$/, '');

    return messages ? `Valid or required fields (${messages})` : '';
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