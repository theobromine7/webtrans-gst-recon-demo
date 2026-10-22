import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_RFQ';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let sGbIndentRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-rfq-entry',
  templateUrl: './rfq-entry.component.html',
  styleUrls: ['./rfq-entry.component.css']
})
export class RFQEntryComponent implements OnInit {

  orders: any[] = [];
  fullscreenTable = false;
  public tableHeaders: string[] = [];

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
  ) { }

  @ViewChildren('BranchId,FromCity,ToCity,btnSelectRfqDetailBtnAdd,VehicleType,ServiceType,IndentHead', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;


  /* Each page will have these data sets by sure just change 'oGdmDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  oIndendInfo: any = {};
  // oDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oEntryDetailEmptyRecord: any = {};
  //oVendorEmailEmptyRecord: any = {};
  //oChargesEmptyEmptyRecord : any = {};
  oTransporterInfo: any = {};
  sDebugInfo: string = '';
  sUxMsg: string = 'User validation, information messages will appear here';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';

  ngOnInit(): void {

    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] ? params['EntityRowId'] : "-1";
      sGbIndentRowId = params['RowId'] ? params['RowId'] : "-1";

      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getEntryPageData();

    });


  }
  isApproveAccess: boolean = false;

  checkApproveAccess(loginUserRowId: number): void {
    const rfqControl = oGbThis.oAppVariables?.RFQ_APPROVE_CONTROL;

    if (rfqControl) {
      const controlIds = rfqControl.split(',').map(id => id.trim());
      this.isApproveAccess = controlIds.includes(oGbThis.oLogisticSessionData.LoginUser.Code.toString());
    } else {
      this.isApproveAccess = false;
    }
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "RFQ_APPROVE_CONTROL",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId,
      "IndentRowId": sGbIndentRowId,

    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      // oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      // let rfqEntries = oGbThis.oDataEntity.rfqEntry || [];

      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      if (!Array.isArray(oGbThis.oDataEntity.rfqEntry)) {
        oGbThis.oDataEntity.rfqEntry = [];
      }
      let rfqEntries = oGbThis.oDataEntity.rfqEntry;

      console.log("oAppVariables", oGbThis.oAppVariables);
      oGbThis.checkApproveAccess();
      let totalApprovedAmount = rfqEntries
        .filter((entry: any) => entry.OpsStatus?.Text === "Approved")
        .reduce((sum: number, entry: any) => sum + (entry.TotalAmount || 0), 0);
      oGbThis.oDataEntity.rfqHead.VendorPaymentCharges = totalApprovedAmount;

      // if( (oGbThis.oDataEntity.rfqHead.CustomerBillingBaseFreight >0 || oGbThis.oDataEntity.rfqHead.FuelSurcharges) &&  oGbThis.oDataEntity.rfqHead.VendorPaymentCharges )
      //    {
      //     oGbThis.oDataEntity.rfqHead.ProfitInINR = (oGbThis.oDataEntity.rfqHead.CustomerBillingBaseFreight +  oGbThis.oDataEntity.rfqHead.FuelSurcharges ) -  oGbThis.oDataEntity.rfqHead.VendorPaymentCharges
      //    }
      let baseFreight = oGbThis.oDataEntity.rfqHead.CustomerBillingBaseFreight || 0;
      let fuelSurcharge = oGbThis.oDataEntity.rfqHead.FuelSurcharges || 0;
      let vendorCharges = oGbThis.oDataEntity.rfqHead.VendorPaymentCharges || 0;

      let revenue = baseFreight + fuelSurcharge;

      if ((revenue > 0) && vendorCharges > 0) {
        let profit = revenue - vendorCharges;
        oGbThis.oDataEntity.rfqHead.ProfitInINR = profit;
        oGbThis.oDataEntity.rfqHead.ProfitPercentage = (profit / revenue) * 100;
      }

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["EntryDetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      oGbThis.oEntryDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["EntryDetailEmptyRecord"]);
      console.log("Data", oGbThis.oDataEntity.rfqHead.rfqround);
      console.log("oEntryDetailEmptyRecord", oGbThis.oEntryDetailEmptyRecord);

      if (sGbEntityRowId === '-1') {
        oGbThis.getIndendInfoForRFQ();
      }
      else {
        oGbThis.lPageDataLoaded = Promise.resolve(true);

      }

      //oGbThis.oVendorEmailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["VendorEmailEmptyRecord"]);
      // oGbThis.oChargesEmptyEmptyRecord  = JSON.parse(oApiResponse.DataOutPackets["ChargesEmptyEmptyRecord"]);

      lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.rfqHead);
      sLoadMsg = (lIsNewEntity) ? "Please enter data to create new  RFQ entry" : "Existing  RFQ data record loaded on page";
     // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);

      //oGbThis.setupEnableDisableDataMatrix();
    });
  }

  getHeaders(rfqEntry: any[]): string[] {
    if (rfqEntry && rfqEntry.length > 0) {
      return this.flattenObject(rfqEntry[0]).map(header => {
        const parts = header.split('.');
        if (parts[0] !== 'DataState') {
          return parts[0];
        }
        return null;
      }).filter(header => header !== null);
    }
    return [];

  }
  // onClickGoToEntry(oEvent: any, sEntityRowId:any) {
  //   let sRoutePath: string = "App/rfq-entry";   

  //   oGbThis.oRouter.navigate([sRoutePath], { queryParams:
  //     { EntityRowId: sEntityRowId },
  //     queryParamsHandling :null}
  //   );
  // }
  onClickGoToEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "rfq-entry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  flattenObject(obj: any, parentKey: string = '', result: string[] = []): string[] {
    for (let key in obj) {
      const newKey = parentKey ? `${parentKey}.${key}` : key;
      if (typeof obj[key] === 'object' && obj[key] !== null) {
        this.flattenObject(obj[key], newKey, result);
      } else {
        result.push(newKey);
      }
    }
    return result;
  }
  getNestedValue(row: any, path: string): any {
    const fullPath = `${JSON.parse(JSON.stringify(path))}`;
    let result = JSON.parse(JSON.stringify(row));
    if (result && result[fullPath] != null && result[fullPath] != undefined && result[fullPath].Text == undefined) {
      result = result[fullPath];
    } else if (result && result[fullPath] != null && result[fullPath] != undefined && result[fullPath].Text != undefined) {
      result = result[fullPath].Text;
    }
    else {
      return '';
    }
    return result;
  }

  getTransporterData(): void {

    if (oGbThis.oTransporterInfo != undefined) {
      let lReadyToCallApi = false, sContext = 'executesp';
      //sGbComponentId='LGT_TOOLS';
      const oParams = {
        sOpr: 'TRANSPORTER',
        nCreatedBranchId: -1,
        sCondition: '',
        sCondition1: ''
      };

      let oDataInPackets: any = {
        "ProcedureName": "lgt_USP_RFQ_Operation",
        "SendSessionData": "False",
        "Parms": JSON.stringify(oParams)
      };
      oGbThis.oRestApiService.getPostApiResponse('LGT_TOOLS', sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result > 0) {
          oGbThis.oTransporterInfo = oApiResponse.oDataOutPackets.Result1;
          oGbThis.lIsProcessEnterKey = true;
        }
        else { console.error("getTransporterData", oApiResponse.ErrorMsg); }
      });
    }

  }

  pushTransportersToRfqEntry() {
    const oTransporter = JSON.parse(JSON.stringify(oGbThis.oTransporterInfo));
    Object.values(oTransporter).forEach((row: any) => {
      if (row.Checks) {
        const isDuplicate = oGbThis.oDataEntity.rfqEntry.some(entry => entry.BusCust.Code == row.row_id && entry.round == (oGbThis.oDataEntity.rfqHead?.rfqround));

        if (!isDuplicate) {
          const ED = JSON.parse(JSON.stringify(oGbThis.oEntryDetailEmptyRecord));  // Create a fresh Temp object
          ED.BusCust.Text = row.Transporter;
          ED.BusCust.Code = row.row_id;
          ED.VendorEmail = row.Email;
          ED.round = 0;
          ED.OpsStatus.Code = oGbThis.oDataEntity.rfqh;
          ED.OpsStatus.Text = 'Initiated';

          oGbThis.oDataEntity.rfqEntry.push(ED);
        }
      }

    });
  }
  // onRemoveRFQDetail(index: number): void {
  //   const confirmation = window.confirm('Are you sure you want to delete this record?');
  //   if (confirmation) {
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.rfqEntry);

  //   }
  // }
  onRemoveRFQDetail(index: number): void {
    const selectedRow = oGbThis.oDataEntity.rfqEntry[index];

    if (selectedRow.DataState?.DBAction !== 0) {
      alert("You can't delete this record because it is already saved.");
      return;
    }

    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.rfqEntry);
    }
  }

  getIndendInfoForRFQ(): void {
    let lReadyToCallApi = false, sContext = 'getIndendInfoForRFQ';
    let oDataInPackets: any = {
      "EntityRowId": sGbIndentRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oIndendInfo = JSON.parse(oApiResponse.DataOutPackets["IndendEntity"]);
      console.log('oGbThis.oIndendInfo.IndentHead', oGbThis.oIndendInfo.IndentHead)
      oGbThis.oDataEntity.rfqHead.IndentHead = oGbThis.oIndendInfo.IndentHead;
      oGbThis.oDataEntity.rfqHead.FromCity = oGbThis.oIndendInfo.FromCity;
      oGbThis.oDataEntity.rfqHead.ToCity = oGbThis.oIndendInfo.ToCity;
      oGbThis.oDataEntity.rfqHead.VehicleType = oGbThis.oIndendInfo.VehicleType;
      oGbThis.oDataEntity.rfqHead.ServiceType = oGbThis.oIndendInfo.ServiceType;
      oGbThis.oDataEntity.rfqHead.cargodiamention = oGbThis.oIndendInfo.cargodiamention;
      oGbThis.oDataEntity.rfqHead.cargoweight = oGbThis.oIndendInfo.cargoweight;

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      //oGbThis.setupEnableDisableDataMatrix();
    });
  }
  onClickGoToViewLIst() {
    oGbThis.oRouter.navigate("/rfq-list");
  }

  onClickGoToRfqNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "rfq-entry";
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }

      );
    });
  }
  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    // Set the IsSaveAndMail flag based on button clicked
    if (this.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.rfqHead)

    const invalidField = oGbThis.ManagePresaveValidations();
    if (invalidField !== "") {
      //ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
       oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, oGbThis);
      
      this.isSubmitting = false;

      return;
    }

    else if (confirm("Are you sure you want to Save Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          const statusMessage = oApiResponse.ErrorMsg;
         // ManageMsgPanel.showScreenMessage('error', statusMessage, oGbThis);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
         
        }


        else {
          console.log("datapass", oApiResponse)
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                oGbThis.onClickGoToRfqNewEntry(oEvent, '-1');
              }
              else { oGbThis.onClickGoToRfqNewEntry(oEvent, updatedrowid); }
              if (lIsNewDataEntity) {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);



              } else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
              }
            });
        }
        this.isSubmitting = false;
      });
    } else {
      if (oGbThis.oDataEntity.rfqHead.IsSaveAndMail == 1) {
        oGbThis.oDataEntity.rfqHead.rfqround = parseInt(oGbThis.oDataEntity.rfqHead.rfqround, 10) - 1;
      }
      this.isSubmitting = false;
    }
  }



  ManagePresaveValidations(): string {
    let msg = "";
    let consolidatedMessage = "";


    let nCount: number = oGbThis.oDataEntity.rfqEntry.filter(S => parseInt(S.round) == parseInt(oGbThis.oDataEntity.rfqHead.rfqround) - 1).length

    const latesr = oGbThis.oDataEntity.rfqHead.rfqround
    if (oGbThis.oDataEntity.rfqHead.IsSaveAndMail == 1 && nCount <= 0) {
      msg = 'Please Add the Next Round Transporter';
      oGbThis.oDataEntity.rfqHead.rfqround = latesr - 1;
      oGbThis.oDataEntity.rfqHead.IsSaveAndMail = 0;
    }
    //!oGbThis.oDataEntity.lhsHead?.VehicleType.Text || oGbThis.oDataEntity.lhsHead?.VehicleType.Text === '-1'
    // if (!oGbThis.oDataEntity.rfqHead?.IndentHead?.Text || oGbThis.oDataEntity.rfqHead?.IndentHead?.Code === '-1') {
    //   consolidatedMessage += "Indent Head, ";
    //   msg += "Please enter Indent Head. ";
    // }
    if (!oGbThis.oDataEntity.rfqHead.rfqdate) {
      return 'Please enter RFQ Date';
    }



    if (consolidatedMessage !== "") {
      consolidatedMessage = "Please select or enter (" + consolidatedMessage.trim().replace(/,\s*$/, "") + "). ";
    }

    return consolidatedMessage || msg.trim();
  }
  isSubmitting1: boolean = false;

  SaveAndMail(oEvent: any) {

    oGbThis.oDataEntity.rfqHead.IsSaveAndMail = 1;
    oGbThis.oDataEntity.rfqHead.rfqround = parseInt(oGbThis.oDataEntity.rfqHead.rfqround, 10) + 1;

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.rfqHead);
    oGbThis.SaveEntity(oEvent);

    this.isSubmitting1 = false;
  }
  // SaveAndMail(oEvent: any) {

  //   oGbThis.oDataEntity.rfqHead.IsSaveAndMail = 1;
  //   const invalidField = oGbThis.ManagePresaveValidations();
  //   if (invalidField !== "") {
  //     ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
  //     this.isSubmitting = false;
  //     return;
  //   }
  //   else{
  //   oGbThis.oDataEntity.rfqHead.rfqround = parseInt(oGbThis.oDataEntity.rfqHead.rfqround, 10) + 1;
  //   oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.rfqHead);
  //   oGbThis.SaveEntity(oEvent);
  //   }

  // }






  onApproveClick(row: any, operation: string) {
    const isConfirmed = window.confirm(
      `Are you sure you want to ${operation.toLowerCase()} this record?`
    );

    if (!isConfirmed) {
      return;
    }

    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp';

    // Get cancel reason if operation is Cancel
    let cancelReason = '';
    if (operation === 'Cancel') {
      const reasonElement: any = document.getElementById('Reason');
      if (reasonElement) {
        cancelReason = reasonElement.value;
      }
    }

    let oInputParms: any = {
      opr: operation,
      RowIdHead: sGbEntityRowId,
      RowIdDetail: row || 0,
      ApproveBy: oGbThis.oLogisticSessionData.LoginUser.Code
    };

    if (operation === 'Cancel') {
      oInputParms.remark = cancelReason;
    }
    const modal = document.getElementById('CancelReason');

    if (modal) {
      const modalCloseButton = modal.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
      if (modalCloseButton) {
        modalCloseButton.click();
      }
    }
    // const modal = document.getElementById('CancelReason');
    // if (modal) {
    //   modal.classList.remove('show');             // Remove Bootstrap's "show" class
    //   modal.style.display = 'none';               // Hide the modal
    //   document.body.classList.remove('modal-open'); // Remove the body class
    //   const backdrop = document.querySelector('.modal-backdrop');
    //   if (backdrop) {
    //     backdrop.remove();                        // Remove the modal backdrop
    //   }
    // }


    let oDataInPackets: any = {
      ProcedureName: 'lgt_sp_Approve_Cancel_RFQ',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    console.log('datainpackets:', oDataInPackets);

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse) {
          console.log('DataOutPackets:', oApiResponse.oDataOutPackets);


          oGbThis.onClickGoToRfqNewEntry(null, sGbEntityRowId);
        }
      }
    );
  }

  onApproveChange(selectedRow: any) {
    // Loop through all rows and uncheck other radio buttons
    oGbThis.oDataEntity.rfqEntry.forEach(row => {
      if (row !== selectedRow) {
        row.ApproveStatus = 0;
      }
      else {
        row.ApproveStatus = 1;

      }
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(row);
    });


  }

  isCheckBoxHide(Row: any): boolean {
    return true;//parseInt(Row.round) == parseInt(oGbThis.oDataEntity.rfqHead.rfqround);
  }



  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.rfqHead);

  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "rfq-list";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  //-----------------Combo Code Start-------------------------------------------------------------------------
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


  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.rfqHead)) {
      sLoadMsg = "Please enter data to create new  RFQ entry";

    }
    else {
      sLoadMsg = "Selected RFQ record is open, data can be modified and saved";
    }
    // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
    oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);

  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectBranch':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectRfqDetailBtnAdd':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForRfq();
        break;
      case 'SelectFromCityForRfq':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToCityForRfq':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectIndentForRFQ':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonVehicleType':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectServiceTypeForRFQ':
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
      
      case 'SelectFromCityForRfq':
        oGbThis.oDataEntity.rfqHead.FromCity.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.rfqHead.FromCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromCity';
        break;
      case 'SelectToCityForRfq':
        oGbThis.oDataEntity.rfqHead.ToCity.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.rfqHead.ToCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToCity';
        break;
      case 'SelectRfqDetailBtnAdd':
        aSelectedRecords.forEach(oSelectedRecord => {

          let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));

          oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewDetailEmptyRecord.BusCust.Code = oSelectedRecord.Code;
          oNewDetailEmptyRecord.BusCust.Text = oSelectedRecord.Text;
          oNewDetailEmptyRecord.VendorEmail = oSelectedRecord.Email;
          oNewDetailEmptyRecord.round = oGbThis.oDataEntity.rfqHead.rfqround;
          oNewDetailEmptyRecord.OpsStatus.Code = 0;
          oNewDetailEmptyRecord.OpsStatus.Text = 'Initiated';
          oNewDetailEmptyRecord.SubmitStatus.Code = '-1';
          oNewDetailEmptyRecord.SubmitStatus.Text = '';

          oGbThis.oDataEntity.rfqEntry.push(oNewDetailEmptyRecord);

        });
        sComboTargetId = 'btnSelectRfqDetailBtnAdd';
        break;

      case 'SelectCommonVehicleType':
        oGbThis.oDataEntity.rfqHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.rfqHead.VehicleType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleType';
        break;

      case 'SelectServiceTypeForRFQ':
        oGbThis.oDataEntity.rfqHead.ServiceType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.rfqHead.ServiceType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ServiceType';
        break;

      case 'SelectIndentForRFQ':
        oGbThis.oDataEntity.rfqHead.IndentHead.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.rfqHead.IndentHead.Text = aSelectedRecords[0].Text;
        // sComboTargetId = 'IndentHead';
        sGbIndentRowId = aSelectedRecords[0].Code;

        oGbThis.oIndendInfo = aSelectedRecords[0];
        oGbThis.oDataEntity.rfqHead.FromCity.Code = aSelectedRecords[0].FromCity_Code;
        oGbThis.oDataEntity.rfqHead.FromCity.Text = aSelectedRecords[0].FromCity_Text;
        oGbThis.oDataEntity.rfqHead.ToCity.Code = aSelectedRecords[0].ToCity_Code;
        oGbThis.oDataEntity.rfqHead.ToCity.Text = aSelectedRecords[0].ToCity_Text;
        oGbThis.oDataEntity.rfqHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        oGbThis.oDataEntity.rfqHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;
        oGbThis.oDataEntity.rfqHead.ServiceType.Code = aSelectedRecords[0].ServiceType_Code;
        oGbThis.oDataEntity.rfqHead.ServiceType.Text = aSelectedRecords[0].ServiceType_Text;

        oGbThis.oDataEntity.rfqHead.cargodiamention = aSelectedRecords[0].cargo_diamention;
        oGbThis.oDataEntity.rfqHead.cargoweight = aSelectedRecords[0].cargo_weight;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.rfqHead.VehicleType.Text);
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.rfqHead, 'ServiceType,VehicleType,ToCity,FromCity', 'ServiceType,VehicleType,ToCity,FromCity');

        sComboTargetId = 'IndentHead';
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }
  //-----------------Combo Code END-------------------------------------------------------------------------

  getExcludeRowIdsForRfq(): string {
    let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.rfqEntry),
      arfqRowIds: string[] = [],
      srfqRowIds: string = "";

    aLhsDetails.forEach(function (oLhsDetail: any) {
      if (oLhsDetail?.BusCust?.Code) {
        arfqRowIds.push(oLhsDetail.BusCust.Code);
      }
    });
    srfqRowIds = arfqRowIds.join();

    return srfqRowIds;
  }

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';
    if (oGbThis.oDataEntity.rfqHead?.RfqStatus.Text === "Approved" || oGbThis.oDataEntity.rfqHead?.RfqStatus.Text === "Cancelled") {
      lRetValue = true;
    } else {
      switch (sControlId) {
        case 'ExpectedCollectionDate':

          lRetValue = sGbEntityRowId != '-1'
          break;

        default:
      }
    }
    return lRetValue;
  }
  ManageLhsEntityState = {
    reloadAllComboData: function () {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.rfqHead,
        'SelectServiceTypeForRFQ,SelectCommonVehicleType', 'SelectServiceTypeForRFQ,SelectCommonVehicleType');
    },
    isLockGdmSelectionFields() {
      // let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.rfqEntry),
      //   lRetValue: boolean = ((aLhsDetails.length > 0) || (oGbThis.oDataEntity.lhsHead.rfqHead)) ? true : false;
      // return lRetValue;
    }
  };

 
}



// ManageMsgPanel = {
//   showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
//     oComponentRefObj.sUxMsgMode = sMsgType;
//     oComponentRefObj.sUxMsg = sMsg;

//     $('p.msg-panel').attr('data-xtype', sMsgType);

//     if (sMsgType === 'error') {
//       $('p.msg-panel i').addClass("fa fa-times-circle");

//     } else if (sMsgType === 'info') {
//       $('p.msg-panel i').addClass("fa fa-info-circle");
//     }
//   }
// }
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

