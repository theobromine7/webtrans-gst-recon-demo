import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges, ChangeDetectorRef, NgZone, Input } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
let sGbLegacySessionId: string = '';
interface LrSummaryRecord {
  GCCount: number,
  Quantity: number,
  Weight: number,
  Amount: number
}

interface Summary {
  payType: string;
  dktCount: number;
  quantity: number;
  weight: number;
  amount: number;
}

let oGbThis: any = null;
let sGbEntityRowId: string = '';
let sGbComponentId: string = 'LGT_BRVASULI'
let oGbLhsTransferEnableDisableDataMatrix: any = {};
let ManageLhsEntityState: any = {};
let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
// let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
@Component({
  selector: 'app-lhs-transfer-entry',
  templateUrl: './lhs-transfer-entry.component.html',
  styleUrls: ['./lhs-transfer-entry.component.css']
})




export class LhsTransferEntryComponent implements OnInit {

  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  advbal:any;
  balval:any;
onPartyNameChange(index:number,name:string) {
  oGbThis.oDataEntity.branchVasuliDetails[index].PartyName=name;
  console.log(oGbThis.oDataEntity.branchVasuliDetails[index],"cehck this");

}
sUxMsg: any;
closetrip($event: Event) {
throw new Error('Method not implemented.');
}
@Input() isModal:boolean
aSkipChargesInDisplay: string[] = ['FREIGHT'];
  oSummary: Summary[];

  isSubmitting: boolean;
  editingindex: null;
  nAdvanceActiveRecord: any;
  nLhsAdvanceActiveRecord: number = 0;
  oGdmSummary: any = { "TBB": {}, "TO_PAY": {}, "PAID": {}, "TOTAL": {} };
  invokeApplyContractApiService() {
    throw new Error('Method not implemented.');
  }
  onClickRemovedGdmNo(record:any,index:number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index,oGbThis.oDataEntity.branchVasuliScreenDetails);
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index,oGbThis.oDataEntity.branchVasuliDetails);
    oGbThis.ManageGdmSummary.refreshGdmSummaryData();
   
  }
  sActiveDataTab: string = 'MainEntry';
  
  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }
  ngDoCheck() {
    if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {
      oGbThis.sExtendedAdvanceDivClass = (oGbThis.oDataEntity.branchVasuliAdvances.length > 0) ? '' : 'lhs-advance-display-off';
      oGbThis.doRefreshOfLhsCascadingData();
    }
  }
   oAdvanceActiveFormData:any;
   onRemoveAdv(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.branchVasuliAdvances
    );
  
   
  }
  
  onEditAdvance(rec:any ,index: number) {
    oGbThis.oAdvanceActiveFormData=oGbThis.oDataEntity.branchVasuliAdvances[index];
  
    oGbThis.oComboDialogService.autoPopulateComboTexts(
      oGbThis.oAdvanceActiveFormData,
      'BankName',
      'BankName'
    );
  }
  
adveditindex:number;
  onAddNewAdvance(event :any) {

    let oNewAdvance = JSON.parse(
      JSON.stringify(oGbThis.oEmptyRecords['BranchVasuliAdvance'])
    );
  
    
   
    oGbThis.oAdvanceActiveFormData = oNewAdvance;
    oGbThis.oDataEntity.branchVasuliAdvances.push(oGbThis.oAdvanceActiveFormData );
  
    oGbThis.oComboDialogService.clearComboTexts(
      'BankName'
    );
  }
  
 
  // onAdvanceRowClick(nAdvanceRowNo: number) {
  //   oGbThis.nLhsAdvanceActiveRecord = nAdvanceRowNo;
  //   oGbThis.oAdvanceActiveFormData = oGbThis.oDataEntity.branchVasuliAdvances[nAdvanceRowNo];
  //   console.log(oGbThis.oAdvanceActiveFormData,"check");

  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  // }
  // onAdvanceNewClick(oEvent: any) {
  //   let oAdvanceRecord: any = JSON.parse(JSON.stringify(oGbThis.oEmptyRecords["BranchVasuliAdvance"])),
  //     nNoOfAdvanceRecords: number = 0, nNewRecordIndex: number = 0;

  //   /* This display new record in advance grid controls via Angular two way binding */
  //   oGbThis.oDataEntity.branchVasuliAdvances.push(oAdvanceRecord);

  //   nNoOfAdvanceRecords = oGbThis.oDataEntity.branchVasuliAdvances.length;
  //   nNewRecordIndex = nNoOfAdvanceRecords - 1;
  //   oGbThis.nLhsAdvanceActiveRecord = nNewRecordIndex;
  //   oGbThis.oDataEntity.branchVasuliAdvances[nNewRecordIndex].AdvanceIndexNo = nNewRecordIndex;

  //   // /* This display new data in advance form controls via Angular two way binding */
  //   oGbThis.oAdvanceActiveFormData = oGbThis.oDataEntity.branchVasuliAdvances[nNewRecordIndex];
  //   console.log(oGbThis.oAdvanceActiveFormData, "tst insied");
  //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData, 'PayableAtBranch,BankName', 'PayableAtBranch,BankName');
  // }

  sExtendedAdvanceDivClass: string = 'lhs-advance-display-off';
 
  isChargeInputDisabled(arg0: string): string | boolean {
    //throw new Error('Method not implemented.');
    return false;
  }
  isStockTransferChargeInputDisabled(arg0: string) {
    //throw new Error('Method not implemented.');
  }
  oAppDataLists: any;
  processStockTransferEnableDisableDataMatrix(arg0: string): string | boolean {
    // throw new Error('Method not implemented.');
    return true;
  }

  oDataEntity: any;
  onFormChangeEvent(oEvent: any) {
    let sTargetId: string = oEvent.target.id, oTargetObject: HTMLElement = oEvent.target as HTMLElement,
         sFormId: string = undefined, lIsKendoJqCombobox: boolean = (oEvent.target.role === 'combobox') ? true : false;
       let oPayModeAppElment: any = {}, sPayModeAppElmentCode: string = '';
   
       /* Get form id of form control changed by user from div elegement attribute set in HTML page */
       if (typeof (sTargetId) === 'string') {
         sFormId = $(oTargetObject).closest("div[data-x-formid^='id']").attr('data-x-formid');
         if (sFormId) { sFormId = sFormId.split(':')[1]; }
         oGbThis.setupDbActionFlags(sTargetId, sFormId);
       }
       //console.log(`target id, form id, target name, targer role, Is Kendo Jq Combobox '${sTargetId}', ${sFormId}, ${oEvent.target.name}, ${lIsKendoJqCombobox}`);    
   
       /* Dropdown paymode element Angular two way data binding linked to code, so text has to be manually updated as it is diplayed in grid column */
       if (sTargetId === 'PayMode') {
         sPayModeAppElmentCode = oGbThis.oAdvanceActiveFormData.PayMode.Code;
         oPayModeAppElment = UtilityService.getAppDropdownListElementByCode(
           oGbThis.oAppDataLists,
           'BILL_RECEIPT_TYPES',
           sPayModeAppElmentCode
         );
   console.log( oGbThis.oAdvanceActiveFormData,"twest");
         oGbThis.oAdvanceActiveFormData.PayMode.Text = oPayModeAppElment.Text;
       }
  }
  
  setupDbActionFlags(sTargetId: string, sFormId: string): void {
    let oDataRecord: any = {}, nChargeIndexNo: number = 0, nDbAction: number = 0;
    if ((sFormId === undefined) || (sFormId === null)) { return; }

    switch (sFormId) {
      case 'lhsTransferHead':
        oDataRecord = oGbThis.oDataEntity.branchVasuliHead;
        break;

      case 'lhsTransferCharges':
        
      nChargeIndexNo = parseInt(sTargetId.match(/-?(\d+)/)[1])-1;

        console.log(nChargeIndexNo,"true");
        oDataRecord = oGbThis.oDataEntity.branchVasuliCharges[nChargeIndexNo];
        break;

      case 'lhsTransferAdvances':
        oDataRecord = oGbThis.oAdvanceActiveFormData;
        break;
    }

    nDbAction = oDataRecord.DataState.DBAction;
    
    //console.log(`Current DB action flag for this data record is  ${sFormId} = ${nDbAction}`);
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oDataRecord);
    nDbAction = oDataRecord.DataState.DBAction;
    //console.log(`Post DB action flag for this data record is  ${sFormId} = ${nDbAction}`);
  }
  lPageDataLoaded: Promise<boolean>;

  Print(arg0: string) {
    throw new Error('Method not implemented.');
  }
  onClickBackToViewList($event: any) {
    let sRoutePath: string = "Lhstransferlist";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
  getNewEntityGraph($event: any) {
    //throw new Error('Method not implemented.');
  }
  EntryInvokeSaveApi($event: any) {

    let invalidField = "";
    invalidField=oGbThis.ManagePreSaveValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    this.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.branchVasuliHead);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
        } else {
         
            console.log("datapass", oApiResponse);
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            console.log(statusMessage,"let's see");
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          
            oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
                if (sGbEntityRowId == '-1') {
                  ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
  
                  oGbThis.onClickGoToNewEntry('-1');
                }
                else {
                  ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
  
                  oGbThis.onClickGoToNewEntry(updatedrowid);
                }
              });
            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          }
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }
  getNonDeletedbranchVasuliDetails(recs :any)

{
  const ret: any[] = [];
  
  if (!recs || !recs.length) return ret;

  for (const rec of recs) {
    if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) {
      ret.push(rec);
    }
  }

  return ret;

}  ManagePreSaveValidation(): string {

    let err = "";
    const h = oGbThis.oDataEntity.branchVasuliHead;
    const arr=oGbThis.getNonDeletedbranchVasuliDetails(oGbThis.oDataEntity.branchVasuliDetails);

    // if(arr.length()==0)
    //   err+="Please link at least one LR";
    

    // ---- BASIC VALIDATIONS ----
    if (!h.VasuliNo || h.VasuliNo.toString().trim() === "") {
        err += "Crossing Challen No is required.\n";
    }

    if (!h.DriverName || !h.DriverName.Text) {
        err += "Driver Name is required.\n";
    }

    if (!h.Vehicle || !h.Vehicle.Text) {
        err += "Vehicle is required.\n";
    }

    if (!h.FromArea || !h.FromArea.Text) {
        err += "From Area is required.\n";
    }

    if (!h.ToArea || !h.ToArea.Text) {
        err += "To Area is required.\n";
    }

    if (h.FromArea?.Text && h.ToArea?.Text && h.FromArea.Text === h.ToArea.Text) {
        err += "From Area and To Area cannot be the same.\n";
    }

    if (!h.VehicleType) {
        err += "Vehicle Type is required.\n";
    }

    if (!h.DriverMobileNo || h.DriverMobileNo.toString().trim() === "") {
        err += "Driver Mobile No is required.\n";
    }

    const freight = oGbThis.oDataEntity.branchVasuliCharges
    .find(c => c.ChargeHead?.Text?.toUpperCase() === 'FREIGHT');


console.log(freight.Amount,"see");
    // Get ADVANCE charge entry
    const advance = oGbThis.oDataEntity.branchVasuliCharges
        .find(c => c.ChargeHead?.Text?.toUpperCase() === 'ADVANCE');

       console.log(advance.Amount,"see a");
    // Validation
    if (advance.Amount> freight.Amount) {
        err += "Advance cannot be greater than Freight.\n";
    }

    

    // return trimmed combined error string
    return err.trim();
}
doRefreshOfLhsCascadingData(): void {
  let aLhsCharges: any[] = oGbThis.oDataEntity.branchVasuliCharges, aLhsAdvances: any[] = oGbThis.oDataEntity.branchVasuliAdvances,
    dBaseExpense: number = 0, dTotalExpense: number = 0, dTotalAdvance: number = 0, dBalanceLhsAmount: number = 0, dTdsAmount: number = 0,
    dLhsWeight: number = 0, dGstSumAmount: number = 0,
    aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.branchVasuliScreenDetails);

  /* Get base LHS expense (A), exclude Adv, Bal, Tds and GST charges */
  // aLhsCharges.forEach(function (oLhsCharge: any, nIndex: number) {
  //   if ((oGbThis.aSkipChargesInDisplay.indexOf(oLhsCharge.ChargeCode) < 0) && (!ManageGstCalc.isGstChargeHead(oLhsCharge.ChargeCode))) {
  //     dBaseExpense = dBaseExpense + oLhsCharge.Amount;
  //   }
  // });

  /* Get sum of advance charges and get TDS over base expense */
  aLhsAdvances.forEach(function (oLhsAdvance: any, nIndex: number) {
    dTotalAdvance = dTotalAdvance + oLhsAdvance.Amount;
  });
 // dTdsAmount = dBaseExpense * (oGbThis.oLhsDataEntity.lhsHead.TdsPercentage / 100);

  /* apply GST charges over (A), check get sum by return and update charges by reference */
  //dGstSumAmount = ManageGstCalc.applyGstCharges(aLhsCharges, dBaseExpense);

  /* Get total expense B = A + GST charges and get balance */
  oGbThis.oDataEntity.branchVasuliCharges[6].Amount=oGbThis.oDataEntity.branchVasuliCharges[1].Amount-oGbThis.oDataEntity.branchVasuliCharges[2].Amount;
  dTotalExpense = dBaseExpense + dGstSumAmount;
  dBalanceLhsAmount = dTotalExpense - dTotalAdvance - dTdsAmount;

  oGbThis.oDataEntity.branchVasuliHead.TdsAmount = dTdsAmount;
  oGbThis.oDataEntity.branchVasuliHead.TotalAdvance = dTotalAdvance;
  oGbThis.oDataEntity.branchVasuliHead.TotalExpense = dTotalExpense;
 
  oGbThis.oDataEntity.branchVasuliHead.BalanceAmount = dBalanceLhsAmount;
  console.log(oGbThis.oDataEntity.branchVasuliCharges,"check adv ind");

  console.log(aLhsDetails,"is it there");
  /* Refresh all LHS weight so user can see it in UI, though API has loop to sum it before save too */
  aLhsDetails.forEach(function (oLhsDetail: any, nIndex: number) {
    dLhsWeight = dLhsWeight + parseFloat(oLhsDetail.LrWeight)||0;
    console.log(oLhsDetail,"check this");
  });
  oGbThis.oDataEntity.branchVasuliHead.LhsWeight = dLhsWeight;

  //console.log('dTdsAmount, oGbThis.oLhsDataEntity.lhsHead.TdsPercentage ' + oGbThis.oLhsDataEntity.lhsHead.TdsPercentage + ' , ' + dTdsAmount);
}
 

  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "Lhstransferentry";
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
  processEnableDisableDataMatrix(arg0: string) {
    // throw new Error('Method not implemented.');
  }
  nComboSetupStage: number = 0;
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
    private cdr: ChangeDetectorRef,
    public ngZone: NgZone
  ) { }
  @ViewChildren('BankName,Agent,SelectCommonBankName,FromCity,DestinationCity,DriverName,btnSelectLrListAvailableForLhsTransfer,Sender,VehicleId,ToArea,FromArea', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';

      // Pre-fill tripId if needed


      oGbThis.getEntryPageData();
    });

  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.branchVasuliHead)) {
      sLoadMsg = "Please enter data to create new OTC entry";
    } else
      sLoadMsg = "Selected Record open for editing";
    // } else if (oGbThis.oDataEntity.lhsHead.IsDisableModify) {
    //   sLoadMsg = "Selected LHS entry is loaded as closed, data can NOT be modified and saved";
    // } else if (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify) {
    //   sLoadMsg = "Selected LHS entry loaded as open, data can be modified and saved";
    // }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {



      case 'SelectLhsVehicleWithVendorTds':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(" oSessionData.LoginBranch.Code", oSessionData.LoginBranch.Code,)
        break;

      case 'SelectCommonBankName':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectDriverForLhsTransfer':
        break;

      case 'SelectLrListAvailableForLhs':

      //case 'SelectLrListAvailableForLhsCombo':
        // if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectLrListAvailableForLhsCombo')) {
        //   oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        // }
        //oSearchDataSpec.CustomSearchParms['sLhsLoadType'] = 'REGULAR_GDM';
        const selectedLrRowIds = oGbThis.getNonDeletedbranchVasuliDetails(oGbThis.oDataEntity.branchVasuliDetails)
    .filter(d => d.LrHead && d.LrHead.Code)
    .map(d => d.LrHead.Code)
    .join(',');
    
        oSearchDataSpec.CustomSearchParms['sCurrBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.ExcludeRowIds= selectedLrRowIds;
        // oSearchDataSpec.CustomSearchParms['sVehicleRowId'] = oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code;
        //oSearchDataSpec.CustomSearchParms['sVehicleVendor'] = oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code;
        //oSearchDataSpec.ExcludeRowIds = ManageLhsGdmDataActions.getExistingGdmGcRowIds();
        break;
      case 'SelectSender':
        break;
      case 'SelectVehicleForLhsTransfer':
        break;
      case 'SelectFromCity':
        break;
      case 'SelectToCity':
        break;
        case 'SelectAgentForLhsTransfer':
          break;
   


      case 'SelectDriverMasterNameForLhs':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oDataEntity.grnHead.Supplier.Code;
        break;
      default:

    }
    return oSearchDataSpec;
  }
  addDetail(): void {

    if (oGbThis.editingindex == null) {

      console.log(oGbThis.DetailEmptyRecord, 'ooo');
      oGbThis.oDataEntity.branchVasuliScreenDetails.push({ ...oGbThis.DetailEmptyRecord });
      oGbThis.oDataEntity.branchVasuliDetails.push({...oGbThis.sDetailEmptyRecord});

    }

    else {
      oGbThis.oDataEntity.branchVasuliDetails[oGbThis.editingindex] = { ...oGbThis.sDetailEmptyRecord };
      oGbThis.oDataEntity.branchVasuliSceenDetails[oGbThis.editingindex] = {...oGbThis.DetailEmptyRecord};
      //console.log(JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord)), "yo");
      oGbThis.DetailEmptyRecord = oGbThis.oEmptyRecords["BranchVasuliScreenDetail"];
      oGbThis.sDetailEmptyRecord = oGbThis.oEmptyRecords["BranchVasuliDetail"];
      // oGbThis.oComboDialogService.clearComboTexts('btnSelectLrListAvailableForLhsTransfer');

      oGbThis.editingindex = null;
    }

  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false, lCallGstApi: boolean = false;
    let sComboTargetId: string = 'Dummy';

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;

      case 'SelectLrListAvailableForLhs': case 'SelectLrListAvailableForLhsCombo':
        aSelectedRecords.forEach(oSelectedRecord => {
         
          oGbThis.DetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oEmptyRecords['BranchVasuliScreenDetail']));
          oGbThis.sDetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oEmptyRecords['BranchVasuliDetail']));
          //console.log(oGbThis.DetailEmptyRecord, "check");
          oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
oGbThis.sDetailEmptyRecord.RowId=UtilityService.getRandomRowId();
oGbThis.sDetailEmptyRecord.LrHead.Code = oSelectedRecord.Code;
          oGbThis.sDetailEmptyRecord.LrHead.Text = oSelectedRecord.Text;
          oGbThis.DetailEmptyRecord.LrHead.Code = oSelectedRecord.Code;
          oGbThis.DetailEmptyRecord.LrHead.Text = oSelectedRecord.Text;
          oGbThis.DetailEmptyRecord.ConsignorName=oSelectedRecord.ConsignorName;
          oGbThis.DetailEmptyRecord.ConsigneeName=oSelectedRecord.ConsigneeName;
          oGbThis.DetailEmptyRecord.PartyName=oSelectedRecord.ConsigneeName;

          oGbThis.DetailEmptyRecord.Amount=oSelectedRecord.GrandTotal;
          oGbThis.DetailEmptyRecord.LrFromBranch_Text=oSelectedRecord.LrFromBranch_Text;
          oGbThis.DetailEmptyRecord.LrToBranch_Text=oSelectedRecord.LrToBranch_Text;
          oGbThis.DetailEmptyRecord.PayType=oSelectedRecord.PayType;
          oGbThis.DetailEmptyRecord.LrQuantity=oSelectedRecord.LrQuantity;
          oGbThis.DetailEmptyRecord.LrWeight=oSelectedRecord.LrWeight;
          oGbThis.sDetailEmptyRecord.PrevOpsStat.Code=oSelectedRecord.LrStatusCode;
          oGbThis.sDetailEmptyRecord.PrevOpsStat.Text=oSelectedRecord.LrStatus;
          console.log(oSelectedRecord.GrandTotal);

          oGbThis.addDetail();


        })
       oGbThis.ManageGdmSummary.refreshGdmSummaryData();

        break;
        case 'SelectAgentForLhsTransfer':
          oGbThis.oDataEntity.branchVasuliHead.Agent.Text=aSelectedRecords[0].Text;
          oGbThis.oDataEntity.branchVasuliHead.Agent.Code=aSelectedRecords[0].Code;
          break;
      case 'SelectFromArea':

        oGbThis.oDataEntity.branchVasuliHead.FromArea.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.branchVasuliHead.FromArea.Code = aSelectedRecords[0].Code;
        break;
      case 'SelectToArea':
        oGbThis.oDataEntity.branchVasuliHead.ToArea.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.branchVasuliHead.ToArea.Code = aSelectedRecords[0].Code;
        break;
        case 'SelectCommonBankName':
        oGbThis.oAdvanceActiveFormData.BankName.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.BankName.Text = aSelectedRecords[0].Text;
        break;



      case 'SelectVehicleForLhsTransfer':
        // Map Trip fields

        // Map Vehicle fields
        oGbThis.oDataEntity.branchVasuliHead.Vehicle.Code = aSelectedRecords[0].Code;    // SP 'row_id' → VehicleId
        oGbThis.oDataEntity.branchVasuliHead.Vehicle.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.branchVasuliHead.VehicleType = aSelectedRecords[0].Type;
        sComboTargetId = 'VehicleId'; // SP 'VehicleNo' → VehicleText
        break;
      case 'SelectDriverForLhsTransfer':
        // Map Trip fields

        // Map Vehicle fields
        oGbThis.oDataEntity.branchVasuliHead.DriverName.Code = aSelectedRecords[0].Code;    // SP 'row_id' → VehicleId
        oGbThis.oDataEntity.branchVasuliHead.DriverName.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'DriverName'; // SP 'VehicleNo' → VehicleText
        break;
      case 'SelectSender':
        sComboTargetId = 'Sender';
        break;

      case 'SelectGdmToBranch':
        oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.FinalBranch.Text = aSelectedRecords[0].Text;

        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Text = aSelectedRecords[0].Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 'BalancePayableAtBranch', 'BalancePayableAtBranch');

        oGbThis.manageLhsRoutesData();
        break;

      case 'SelectGenericNonLoginBranch2':
        oGbThis.oTouchingBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oTouchingBranch.Text = aSelectedRecords[0].Text;
        // ManageAddManualRoutes.addNewTouchingBranchToRoutes();
        break;

      case 'SelectGenericNonLoginBranch1':
        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.BalancePayableAtBranch.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectGenericNonLoginBranch':
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectGdmToCity':
        oGbThis.oLhsDataEntity.lhsHead.DestinationCity.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.DestinationCity.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectLhsVehicleWithVendorTds':
        oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleRtoNo.Text = aSelectedRecords[0].Text;

        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;

        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code = aSelectedRecords[0].VehicleVendor_Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Text = aSelectedRecords[0].VehicleVendor_Text;

        oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Code = aSelectedRecords[0].VehicleNature_Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleNature.Text = aSelectedRecords[0].VehicleNature_Text;

        oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle = (aSelectedRecords[0].VehicleNature_Text === 'ATTACHED') ? true : false;
        //console.log('Is attached vehicle ' + oGbThis.oLhsDataEntity.lhsHead.IsAttachedVehicle);
        //console.log("Vendor Is Attached vehicle / TDS % = " + ((aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0));
        oGbThis.oLhsDataEntity.lhsHead.TdsPercentage = (aSelectedRecords[0].TdsPercentage) ? parseFloat(aSelectedRecords[0].TdsPercentage) : 0.0;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 'VehicleVendor,VehicleType', 'VehicleVendor,VehicleType');
        lCallGstApi = true;
        break;

      case 'SelectCommonVehicleVendor':
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleVendor.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectCommonVehicleType':
        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.VehicleType.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonOtherVendor':
        oGbThis.oLhsDataEntity.lhsHead.PetrolPumpVendor.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.PetrolPumpVendor.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectCommonBankName':
        oGbThis.oAdvanceActiveFormData.BankName.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.BankName.Text = aSelectedRecords[0].Text;
        break;



      case 'SelectDriverMasterNameForLhs':
        oGbThis.oLhsDataEntity.lhsHead.DriverMaster.Code = aSelectedRecords[0].Code;
        oGbThis.oLhsDataEntity.lhsHead.DriverMaster.Text = aSelectedRecords[0].Text;

        // ✅ Assign VehicleCellNo directly (normal input)
        oGbThis.oLhsDataEntity.lhsHead.DriverCellNo = aSelectedRecords[0].DriverCellNo;
        oGbThis.oLhsDataEntity.lhsHead.VehicleCellNo = aSelectedRecords[0].VehicleCellNo;


        console.log('DriverMaster Selected Data:', oGbThis.oLhsDataEntity.lhsHead);

        // sShowInDebug = JSON.stringify(oGbThis.oGdmDataEntity.gdmHead.DriverMaster);
        // sComboTargetId = 'DriverMaster';
        break;
      default:
    }

    // if (lCallGstApi) {
    //   ManageGstCalc.getGstCalculationData(1, (aSelectedRecords[0].IsGstApplicable === '1' ? true : false));
    // }
  }
  setupLhsTransferEnableDisableDataMatrix(): void {
      oGbLhsTransferEnableDisableDataMatrix = {
        "LhsType": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockGdmSelectionFields()"),
        "BalancePayableAtBranch": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockSelectionFields()"),

        "FinalBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
        // "VehicleRtoNo" : new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
        //"VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "(oGbThis.oLhsDataEntity.lhsHead.IsDisableModify === true && !oGbThis.IsAdmin()) ? true : false"),
        //"VehicleRtoNo": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),

        "VehicleRtoNo": new EnableDisableEntry(ControlType.Html, "!(oGbThis.oLhsDataEntity.lhsHead.RowId < 1 || (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment)) || oGbThis.oLhsDataEntity.lhsHead.IsDisableModify"),
        "DestinationCity": new EnableDisableEntry(ControlType.TelrikJqCombo, "sLhsType === 'FTL_GDM' ? false : true"),
        "DemandAmount": new EnableDisableEntry(ControlType.Html, "ManageDemandProcess.isDemandDisabled()"),
        "btnSelectGdmListAvailableForLhs": new EnableDisableEntry(ControlType.Html, "ManageLhsGdmDataActions.canGdmsAddedToLhs(0)"),
        // "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html,"oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment === true ? true : (!oGbThis.IsAdmin())"),
        "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html, "!(oGbThis.oLhsDataEntity.lhsHead.RowId < 1 || (oGbThis.IsAdmin() && !oGbThis.oLhsDataEntity.lhsHead.IsDisableModifyPayment)) || oGbThis.oLhsDataEntity.lhsHead.IsDisableModify"),

        "btnApplyPurchaseContract": new EnableDisableEntry(ControlType.Html, "ManageLhsApplyContract.isApplyButtonDisabled() "),
        "ChequeOrTransactionId": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
        "ChequeOrTransactionDate": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
        "BankName": new EnableDisableEntry(ControlType.TelrikJqCombo, "sPayModeRefText === 'CASH' ? true : false"),
        "DirectPrintNewLhs": new EnableDisableEntry(ControlType.Html, "!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)"),
        "PetrolPumpVendor": new EnableDisableEntry(ControlType.TelrikJqCombo, "!ManagePetrolPumpVendor.isInputDisabled()"),
        "TouchingBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageAddManualRoutes.isInputDisabled()"),
        "btnPrint": new EnableDisableEntry(ControlType.Html, "oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)")
      };
    }

  processLhsTransferEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbLhsTransferEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sLhsType: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
    // if (sControlId === 'DestinationCity') {
    //   sLhsType = UtilityService.getAppDropdownListElementByCode(oGbThis.oAppDataLists,
    //     'GDM_TYPE',
    //     oGbThis.oLhsDataEntity.lhsHead.LoadType.Code
    //   ).RefText;
    // }

    /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */
    if ((oGbThis.oDataEntity.branchVasuliAdvances.length > 0) && (aNonCashAdvanceFields.indexOf(sControlId) > -1)) {
     
      sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
        oGbThis.oAppDataLists,
        'BILL_RECEIPT_TYPES',
        oGbThis.oAdvanceActiveFormData.PayMode.Code
      ).RefText;
    }
    // console.log(sPayModeRefText,"check");

    try {
      if (oSpecification) {
        lRetValue = eval(oSpecification.Condition);
        // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
        if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
          lTelrikEnableState = (lRetValue) ? false : true;
          oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
        }
        //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
      }
    } catch (oError) {
      console.log('sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oError.message);
    }
    return lRetValue;
  }

  oEmptyRecords: any = {};
  getEntryPageData(): void {
    let oDataInPackets: any = {
      "AppVariableNames": "IsRouteComp,vech_owner_mkt_min_frt,MaxWeight,PurchaseCntrOnPartyArea,Mkt_Fr_percent_ratio,vech_market_percentage,APPLY_CONTRACTLHS_LAR,LGT_LHS_PRINT_URL,CHARGESEDIT",
      "AppListRefNames": "LR_PAYMENT_TYPES,GDM_TYPE,LHS_STATUS,LHS_ROUTE_STATUS,LHS_DEMAND_STATUS,VEHICLE_OWNER_TYPE,BILL_RECEIPT_TYPES,CHALLEN_TYPE,CHALLAN_DOC_TYPE",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.oRestApiService.getPostApiResponse('LGT_BRVASULI', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);

      oGbThis.oEmptyRecords["BranchVasuliAdvance"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets.EmptyRecords).BranchVasuliAdvance);
      oGbThis.oEmptyRecords["BranchVasuliCharge"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets.EmptyRecords).BranchVasuliCharge);
      oGbThis.oEmptyRecords["BranchVasuliDetail"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets.EmptyRecords).BranchVasuliDetail);
      oGbThis.oEmptyRecords["BranchVasuliScreenDetail"] = JSON.parse(JSON.parse(oApiResponse.DataOutPackets.EmptyRecords).BranchVasuliScreenDetail);
      console.log(oGbThis.oEmptyRecords);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    

      console.log(oGbThis.oDataEntity,"fetching");
      if (sGbEntityRowId === "-1") {
        oGbThis.oDataEntity.branchVasuliHead.VasuliNo =
          Math.floor(Math.random() * 1_000_000_000) + 1;
      oGbThis.oDataEntity.branchVasuliHead.FromBranch.Code=oGbThis.oLogisticSessionData.LoginBranch.Code;
      oGbThis.oDataEntity.branchVasuliHead.FromBranch.Text=oGbThis.oLogisticSessionData.LoginBranch.Text;
      
        lIsNewEntity = true;
        console.log("New (cloned) entity ready for editing");
      }
     
      console.log(oGbThis.oDataEntity.branchVasuliCharges, "yo");
    oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.lPageDataLoadCompleted = true;
      if (oGbThis.oDataEntity.branchVasuliAdvances.length < 1) {
        oGbThis.oAdvanceActiveFormData = oGbThis.oEmptyRecords["BranchVasuliAdvance"];
      } else {
        oGbThis.oAdvanceActiveFormData = oGbThis.oDataEntity.branchVasuliAdvances[0];
      }


      oGbThis.setupLhsTransferEnableDisableDataMatrix();
     
      oGbThis.ManageGdmSummary.setupPayTypeRowIdValues(oGbThis.oAppDataLists["LR_PAYMENT_TYPES"]);
      oGbThis.ManageGdmSummary.refreshGdmSummaryData();



    });
  }

  ManageGdmSummary = {
    PayTypeRowIdValues: {
      "TBB": "0", "TO_PAY": "0", "PAID": "0"
    },
    setupPayTypeRowIdValues: function (aPayTypeDropdown: any[]): void {
      aPayTypeDropdown.forEach(oDropDownElement => {
        oGbThis.ManageGdmSummary.PayTypeRowIdValues[oDropDownElement.RefText] = oDropDownElement.Code;
      });
      //oGbThis.sDebugInfo = JSON.stringify(ManageGdmSummary.PayTypeRowIdValues);
    },
    refreshGdmSummaryData: function (): void {
      let sTmplSummaaryData: string = JSON.stringify({ GCCount: 0, Weight: 0, Quantity: 0, Amount: 0 }),
        aDetailsRecords: any[] = oGbThis.oDataEntity.branchVasuliScreenDetails
        ;
        console.log(aDetailsRecords,"check refresh");
      let dWeight: number = 0.0, dQuantity: number = 0.0, dAmount: number = 0.0;
      let sRowIdList: string = '';
  
      oGbThis.ManageGdmSummary.calculateGdmSummary(aDetailsRecords);
      oGbThis.oGdmSummary["TOTAL"]["GCCount"] = aDetailsRecords.length;
      oGbThis.oGdmSummary["TOTAL"]["Weight"] = 0.0;
      oGbThis.oGdmSummary["TOTAL"]["Quantity"] = 0.0;
      oGbThis.oGdmSummary["TOTAL"]["Amount"] = 0.0;
  
      oGbThis.oGdmSummary["TBB"]["GCCount"] = 0;
      oGbThis.oGdmSummary["TBB"]["Weight"] = 0.0;
      oGbThis.oGdmSummary["TBB"]["Quantity"] = 0.0;
      oGbThis.oGdmSummary["TBB"]["Amount"] = 0.0;
  
      oGbThis.oGdmSummary["TO_PAY"]["GCCount"] = 0;
      oGbThis.oGdmSummary["TO_PAY"]["Weight"] = 0.0;
      oGbThis.oGdmSummary["TO_PAY"]["Quantity"] = 0.0;
      oGbThis.oGdmSummary["TO_PAY"]["Amount"] = 0.0;
  
      oGbThis.oGdmSummary["PAID"]["GCCount"] = 0;
      oGbThis.oGdmSummary["PAID"]["Weight"] = 0.0;
      oGbThis.oGdmSummary["PAID"]["Quantity"] = 0.0;
      oGbThis.oGdmSummary["PAID"]["Amount"] = 0.0;
  
      aDetailsRecords.forEach(oGdmDetailRow => {
        dWeight   = parseFloat(oGdmDetailRow.LrWeight)   || 0;
        dQuantity = parseFloat(oGdmDetailRow.LrQuantity) || 0;
        dAmount   = parseFloat(oGdmDetailRow.Amount)     || 0;
        
        
        
 
        console.log(dAmount,"check");
        if(!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow))
        {
          
  
        oGbThis.oGdmSummary["TOTAL"]["Weight"] = oGbThis.oGdmSummary["TOTAL"]["Weight"] + dWeight;
        oGbThis.oGdmSummary["TOTAL"]["Quantity"] = oGbThis.oGdmSummary["TOTAL"]["Quantity"] + dQuantity;
        oGbThis.oGdmSummary["TOTAL"]["Amount"] = oGbThis.oGdmSummary["TOTAL"]["Amount"] + dAmount;
  
        if (oGdmDetailRow.PayType.Code === oGbThis.ManageGdmSummary.PayTypeRowIdValues["TBB"]) {
          oGbThis.oGdmSummary["TBB"]["GCCount"] = oGbThis.oGdmSummary["TBB"]["GCCount"] + 1;
          oGbThis.oGdmSummary["TBB"]["Weight"] = oGbThis.oGdmSummary["TBB"]["Weight"] + dWeight;
          oGbThis.oGdmSummary["TBB"]["Quantity"] = oGbThis.oGdmSummary["TBB"]["Quantity"] + dQuantity;
          oGbThis.oGdmSummary["TBB"]["Amount"] = oGbThis.oGdmSummary["TBB"]["Amount"] + dAmount;
          
  
        } else if (oGdmDetailRow.PayType.Code ===oGbThis.ManageGdmSummary.PayTypeRowIdValues["TO_PAY"]) {
          oGbThis.oGdmSummary["TO_PAY"]["GCCount"] = oGbThis.oGdmSummary["TO_PAY"]["GCCount"] + 1;
          oGbThis.oGdmSummary["TO_PAY"]["Weight"] = oGbThis.oGdmSummary["TO_PAY"]["Weight"] + dWeight;
          oGbThis.oGdmSummary["TO_PAY"]["Quantity"] = oGbThis.oGdmSummary["TO_PAY"]["Quantity"] + dQuantity;
          oGbThis.oGdmSummary["TO_PAY"]["Amount"] = oGbThis.oGdmSummary["TO_PAY"]["Amount"] + dAmount;
  
        } else if (oGdmDetailRow.PayType.Code === oGbThis.ManageGdmSummary.PayTypeRowIdValues["PAID"]) {
          oGbThis.oGdmSummary["PAID"]["GCCount"] = oGbThis.oGdmSummary["PAID"]["GCCount"] + 1;
          oGbThis.oGdmSummary["PAID"]["Weight"] = oGbThis.oGdmSummary["PAID"]["Weight"] + dWeight;
          oGbThis.oGdmSummary["PAID"]["Quantity"] = oGbThis.oGdmSummary["PAID"]["Quantity"] + dQuantity;
          oGbThis.oGdmSummary["PAID"]["Amount"] = oGbThis.oGdmSummary["PAID"]["Amount"] + dAmount;
        }
        sRowIdList = sRowIdList + ',' + oGdmDetailRow.PayType.Code;
      }});
      //oGbThis.sDebugInfo = JSON.stringify(oGbThis.oGdmSummary) + '[' + sRowIdList + ']';      
    },
    calculateGdmSummary: function (details: any[]): Summary[] {

      const summaryMap = details.reduce((acc, detail) => {
    
        // ❗ Skip deleted rows
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(detail)) {
          return acc;
        }
    
        const payType = detail.PayType;
        if (!acc[payType]) {
          acc[payType] = {
            payType: payType,
            dktCount: 0,
            quantity: 0,
            weight: 0,
            amount: 0
          };
        }
    
        acc[payType].dktCount += 1;
        acc[payType].quantity += Number(detail.LrQuantity || 0);
        acc[payType].weight += Number(detail.LrWeight || 0);
        acc[payType].amount += Number(detail.Amount || 0);
    
        return acc;
    
      }, {});
    
      oGbThis.oSummary = Object.values(summaryMap);
      return oGbThis.oSummary;
    },
    
  }
  // ManageGdmGcDataActions = {
  //   isVehicleNoLocked: function (): boolean {
  //     let lRetValue: boolean = false,
  //       lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
  //       oDropDownElementGdmLoading: any = UtilityService.getAppDropdownListElementByRefText(oGbThis.oAppDataLists, 'GDM_OPS_STATUS', 'LOADING'),
  //       lGdmTypeAndToBranchSelected: boolean =
  //         ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') && (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1')) ? true : false;
  
  //     if (lIsNewDataEntity) {
  //       lRetValue = (lGdmTypeAndToBranchSelected) ? false : true;
  //     } else {
  //       lRetValue = (oGbThis.oGdmDataEntity.gdmHead.GdmStatus.Code === oDropDownElementGdmLoading.Code) ? false : true;
  //     }
  //     //console.log('ManageGdmGcDataActions.isVehicleNoLocked Loading Element ' + JSON.stringify(oDropDownElementGdmLoading) + ' , ' + lRetValue);
  //     return lRetValue;
  //   },
  //   reloadAllComboData: function () {
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oGdmDataEntity.gdmHead, 'ToBranch,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType', 'ToBranch,VehicleRtoNo,Loader,Supervisor,VehicleVendor,VehicleType');
  //   },
  //   isAllowGcsToAddInNewMode: function (): boolean {
  //     let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oGdmDataEntity.gdmHead),
  //       lGdmTypeAndToBranchSelected: boolean =
  //         ((oGbThis.oGdmDataEntity.gdmHead.GdmType.Code !== '-1') && (oGbThis.oGdmDataEntity.gdmHead.ToBranch.Code !== '-1')) ? true : false;
  
  //     if (!lGdmTypeAndToBranchSelected) {
  //       oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Add GCs Check', 'Cannot add GC in new GDM without both GDM type and to branch selected', [' Ok ']);
  //     }
  //     return lGdmTypeAndToBranchSelected;
  //   },
  //   getNoOfGcsInGdm: function (): number {
  //     let aGdmDetails: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();
  //     return aGdmDetails.length;
  //   },
  //   getNonDeletedGdmDetails: function (): any[] {
  //     let aGdmDetailsRecords: any[] = [];
  
  //     oGbThis.oGdmDataEntity.gdmScreenDetail.forEach(oGdmDetailRow => {
  //       if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oGdmDetailRow)) {
  //         aGdmDetailsRecords.push(oGdmDetailRow);
  //       }
  //     });
  
  //     return aGdmDetailsRecords;
  //   },
  //   getExistingGdmGcRowIds: function (): string {
  //     let aRetValue: string[] = [], aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();
  
  //     aGdmDetailsRecords.forEach(oGdmDetailRow => {
  //       aRetValue.push(oGdmDetailRow.DispatchedLr.Code);
  //     });
  
  //     return aRetValue.join();
  //   },
  //   isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
  //     let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Text,
  //       aGdmDetailsRecords: any[] = ManageGdmGcDataActions.getNonDeletedGdmDetails();
  
  //     lRetValue = aGdmDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
  //       let lFound = (oDataRecord.DispatchedLr.Text === sLrId) ? true : false;
  //       console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
  //       return lFound;
  //     });
  
  //     return lRetValue;
  //   },
  //   addSelectedGcsToGdmEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
  //     let lIsGcNoAlreadyExists: boolean = false, lAddSelectedGcs: boolean = true,
  //       sDuplicateMsg: string = "Gc No '{0}' already added to GDM, cannot add again";
  
  //     // Pradeep 04-05-2024 Fix for incorrect if statements code flow a) data selected - donot add GC  
  //     if (aSelectedGcRecords.length < 1) {
  //       lAddSelectedGcs = false;
  
  //       // b) if duplicate GC selected (only possible in combo control) then do not add GC 
  //     } else if ((oSearchDataMode === SearchDataMode.Combo) && (aSelectedGcRecords.length === 1)) {
  //       lIsGcNoAlreadyExists = ManageGdmGcDataActions.isGcNoAlreadyExists(aSelectedGcRecords[0]);
  //       //console.log('addSelectedGcsToGdmEntity() 01 Search results for LR id duplicate ' + aSelectedGcRecords[0].Text + ',' + lIsGcNoAlreadyExists);
  //       if (lIsGcNoAlreadyExists) {
  //         sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedGcRecords[0].Text);
  //         oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
  //         lAddSelectedGcs = false;
  //       }
  //     }
  
  //     // c) Add GC - it means selected data has more then zero GC selected and same GC do not exit in details table
  //     if (lAddSelectedGcs) {
  //       aSelectedGcRecords.forEach(oSelectedLr => {
  //         let oNewGdmDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oGdmDetailEmptyRecord));
  
  //         oNewGdmDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  //         oNewGdmDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
  //         oNewGdmDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
  //         oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
  //         oNewGdmDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
  //         oNewGdmDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
  //         oNewGdmDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
  //         oNewGdmDetailEmptyRecord.LrQuantity = oSelectedLr.LrOrginalQuantity;
  //         oNewGdmDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
  //         oNewGdmDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
  //         oNewGdmDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
  //         oNewGdmDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsignor;
  //         oNewGdmDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
  //         oNewGdmDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
  //         oNewGdmDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
  //         oNewGdmDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
  //         oNewGdmDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
  //         oNewGdmDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
  //         oNewGdmDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
  //         oNewGdmDetailEmptyRecord.DirectDelivery = false;
  
  //         oGbThis.oGdmDataEntity.gdmScreenDetail.push(oNewGdmDetailEmptyRecord);
  //         ManageControllingBranchFilter.resetControllingBranchFilter();
  //       });
  //       oGbThis.oGdmDataEntity.gdmHead.SingleGcNoToAdd = JSON.parse('{ "Code": "-1", "Text": "" }');
  //       oGbThis.oComboDialogService.clearComboTexts("SingleGcNoToAdd");
  
  //       oGbThis.ManageGdmSummary.refreshGdmSummaryData();
  //       ManageGdmTypeState.manageGdmTypeState('new GCs added');
  //     }
  
  //     //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
  //     return;
  //   },
  //   removeSelectedGcFromGdmEntity: function (sTargetId: string): void {
  //     let nGdmDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
  //       nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nGdmDtlRowId, oGbThis.oGdmDataEntity.gdmScreenDetail);
  
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oGdmDataEntity.gdmScreenDetail);
  //     oGbThis.ManageGdmSummary.refreshGdmSummaryData();
  //   }
  // }
 
}
ManageLhsEntityState = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead,
      'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch', 'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch');
  },
  isLockGdmSelectionFields() {
    let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLhsDataEntity.lhsDetails),
      lRetValue: boolean = ((aLhsDetails.length > 0) || (oGbThis.oLhsDataEntity.lhsHead.IsDisableModify)) ? true : false;
    return lRetValue;
  }
};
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

  




