import { Component, ElementRef, EventEmitter, Input, OnInit, Output, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
//import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ChangeDetectorRef, SimpleChanges } from '@angular/core';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';

//import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
let ManageMsgPanel: any = {};
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgMode_Advance = sMsgType;
      oGbThis.sUxMsgAdvance = sMsg;
    } else if (page === 'emptyrun') {
      oGbThis.sUxMsgMode_EmptyRun = sMsgType;
      oGbThis.sUxMsgEmptyRun = sMsg;
    } else {
      oGbThis.sUxMsgMode_Head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }

  }
};


let sGbComponentId = 'LGT_TOLL';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

@Component({
  selector: 'app-tolltaxdetailentry',
  templateUrl: './tolltax-detail-entry.component.html',
  styleUrls: ['./tolltax-detail-entry.component.css']
})

export class TolltaxdetailentryComponent implements OnInit {
  sUxMsgMode_Advance: string = ''; sUxMsgMode_Head: string = ''; sUxMsgMode_EmptyRun: string = '';
  sUxMsgAdvance: string = ''; sUxMsgHead: string = '';
  sUxMsgEmptyRun:string ='';
  onDocTypeChange(event: any) {
    const selectedCode = event.target.value;
  
    const selected = oGbThis.oAppDataLists.DOCUMENT_TYPE.find(
      x => x.Code === selectedCode
    );
  
    if (selected) {
      oGbThis.oDataEntity.DocType.Text = selected.Text;   // store text
    }
  }
  
  @Output() recordAdded = new EventEmitter<any>();
  @Output() close = new EventEmitter<void>();
  @Input() entityRowId: string=null;
  @Input() legacySessionId: string =null;
  @Input() tripid:number=null;
  @Input() triptext:string=null;
  @Input() vehicleNo:string=null;
  @Input() vehicleId:string=null;
  @Input() isModal:boolean=false;
  @Input() importedDataEntity:any=null;
 
 
  
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private cd:ChangeDetectorRef
  ) { }
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;



  aReportingBranches: ObjectReference[] = [];


  lIsGcAddingWithScanner: boolean = false;
  sScannedGcNo: string = '';


  DetailEmptyRecord: any;
  sDetailEmpty: string;

  sFilterGcBy: string = "";
  sSearchGcInGdmTable: string = "";
  oGdmDataEntity: any = {};
  oGdmDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oRouteDetail: any = {};

  lIsGdmTypeDisabled: boolean = false;
  lIsBankPaymentMode: boolean = false;
  oDataEntity: any = {};

  @ViewChildren('DocumentNumber,DocType,LhsId,VehicleId,Place,BankName',{ read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  
  
  ngOnInit(): void {
    oGbThis = this;

    // Priority: Inputs passed from parent modal
    if (oGbThis.entityRowId!=null && oGbThis.legacySessionId!=null) {
        sGbEntityRowId = oGbThis.entityRowId;
        oGbThis.sGbLegacySessionId = oGbThis.legacySessionId;

console.log('Input Trip Id', oGbThis.tripid);
        // Pre-fill tripId and vehicleNo for new entries
      //   if (!this.oDataEntity) this.oDataEntity = {};
      //   if (!this.oDataEntity.TripId2TripHead) {
      //     this.oDataEntity.TripId2TripHead = { Code: null, Text: '' };
      // }
      //   // Assuming you pass vehicleNo as Input to modaloData
      //   this.oDataEntity.TripId2TripHead.Code=this.tripid;
      //   this.oDataEntity.TripId2TripHead.Text=this.triptext;
   
        console.log('next target',sGbEntityRowId);
        oGbThis.getTollTaxDetailEntryPageData();
    } 
    // Fallback: Read from query params if not coming from modal
    else {
        oGbThis.oActivatedRoute.queryParams.subscribe(params => {
            sGbEntityRowId = params['EntityRowId'] || '-1';
            oGbThis.sGbLegacySessionId = params['LegacySessionId'] || '';
            
            // Pre-fill tripId if needed
            if (!this.oDataEntity) this.oDataEntity = {};
            this.oDataEntity.trip_id = sGbEntityRowId;

            oGbThis.getTollTaxDetailEntryPageData();
        });
    }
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

  GoToEntry(sEntityRowId: any) {
    let sRoutePath: string = "Tolltaxdetailentry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  onApplistDropchange(dp: string) {
    switch (dp) {

      case 'BILL_RECEIPT_TYPES':
      case 'PAYMENT_MODE':
        oGbThis.onPaymentModeChange(oGbThis.oDataEntity?.PaymentMode?.Code);
        break;
    }
  }

  onPaymentModeChange(sSelectedCode: any): void {
    oGbThis.ensureTollTaxReferenceObjects();
    oGbThis.oDataEntity.PaymentMode.Code = (sSelectedCode ?? '-1').toString();
    oGbThis.syncPaymentModeText();
    oGbThis.lIsBankPaymentMode = oGbThis.isPaymentModeBankRequired();

    if (!oGbThis.isPaymentModeBankRequired()) {
      oGbThis.oDataEntity.BankName = { Code: '-1', Text: '' };
      oGbThis.oDataEntity.TransactionId = '';
      oGbThis.oDataEntity.TransactionDate = '';
    }
  }

  private syncPaymentModeText(): void {
    oGbThis.ensureTollTaxReferenceObjects();
    const sPaymentModeCode = (oGbThis.oDataEntity?.PaymentMode?.Code ?? '').toString().trim();
    const sPaymentModeText = (oGbThis.oDataEntity?.PaymentMode?.Text ?? '').toString().trim().toUpperCase();
    const oSelectedPaymentMode = oGbThis.resolvePaymentModeOption(sPaymentModeCode, sPaymentModeText);

    if (oSelectedPaymentMode) {
      oGbThis.oDataEntity.PaymentMode.Code = oGbThis.getOptionCode(oSelectedPaymentMode);
      oGbThis.oDataEntity.PaymentMode.Text = oGbThis.getOptionText(oSelectedPaymentMode);
    } else if (oGbThis.isMissingComboCode(oGbThis.oDataEntity.PaymentMode)) {
      oGbThis.oDataEntity.PaymentMode.Text = '';
    }
  }

  isBankPaymentMode(): boolean {
    return oGbThis.isPaymentModeBankRequired();
  }

  isPaymentModeBankRequired(): boolean {
    const sPaymentModeText = oGbThis.getResolvedPaymentModeText().toLowerCase();

    return (
      !!sPaymentModeText &&
      sPaymentModeText !== 'please select' &&
      sPaymentModeText !== 'cash' &&
      sPaymentModeText !== 'credit'
    );
  }

  getPaymentModeText(): string {
    return oGbThis.getResolvedPaymentModeText();
  }

  private updatePaymentModeVisibility(): void {
    oGbThis.lIsBankPaymentMode = oGbThis.isPaymentModeBankRequired();
  }

  private getResolvedPaymentModeText(): string {
    const sPaymentModeCode = (oGbThis.oDataEntity?.PaymentMode?.Code ?? '').toString().trim();
    const sPaymentModeText = (oGbThis.oDataEntity?.PaymentMode?.Text ?? '').toString().trim().toUpperCase();
    const oSelectedPaymentMode = oGbThis.resolvePaymentModeOption(sPaymentModeCode, sPaymentModeText);

    return (
      oGbThis.getOptionText(oSelectedPaymentMode) ||
      oGbThis.oDataEntity?.PaymentMode?.Text ||
      ''
    ).toString().trim().toUpperCase();
  }

private resolvePaymentModeOption(sPaymentModeCode: string, sPaymentModeText: string): any {
  const aOptions = oGbThis.getPaymentModeOptions();
  const lHasValidCode = !!sPaymentModeCode && sPaymentModeCode !== '-1' && sPaymentModeCode !== '0';

  if (lHasValidCode) {
    return aOptions.find((option) => oGbThis.getOptionCode(option) === sPaymentModeCode);
  }

  if (sPaymentModeText && sPaymentModeText !== 'PLEASE SELECT') {
    return aOptions.find((option) => oGbThis.getOptionText(option).toUpperCase() === sPaymentModeText);
  }

  return undefined;
}

  getPaymentModeOptions(): any[] {
    return oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || oGbThis.oAppDataLists?.PAYMENT_MODE || [];
  }

  getOptionCode(oOption: any): string {
    return (oOption?.Code ?? oOption?.code ?? oOption?.row_id ?? oOption?.RowId ?? '').toString();
  }

  getOptionText(oOption: any): string {
    return (oOption?.Text ?? oOption?.text ?? oOption?.RefText ?? oOption?.refText ?? oOption?.name ?? oOption?.Name ?? oOption?.elm_ref ?? '').toString();
  }

  isCashPaymentMode(): boolean {
    return oGbThis.getPaymentModeText() === 'CASH';
  }

  isCreditPaymentMode(): boolean {
    return oGbThis.getPaymentModeText() === 'CREDIT';
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
    oGbThis.setupModalComboTexts();
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectLHSForTollTax':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
        case 'SelectTripWithVehicle':
          break;
          case 'SelectDocumentType':
            console.log(oGbThis.oDataEntity.DocType.Text,"check");
            oSearchDataSpec.CustomSearchParms['DocType']=oGbThis.oDataEntity.DocType.Text;
           oSearchDataSpec.CustomSearchParms['rtoNo'] = oGbThis.oDataEntity.Vehicle2VehicleMaster.Text || '';
           // FASTag is being added against this Trip Closing entry, so only
           // offer its DOC-tab documents.
           oSearchDataSpec.CustomSearchParms['TripId'] = String(oGbThis.tripid ?? '-1');

            break;
            case 'SelectDocumentNumber':
              break;
      // case 'SelectToBranchForRoute':
      // ////  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      //   case 'SelectVisitingBranchToSite':
      //    // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //     break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectLHSForTollTax':
        oGbThis.oDataEntity.LhsId2LhsHead.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.LhsId2LhsHead.Text = aSelectedRecords[0].Text;
        if(oGbThis.oDataEntity.DocType.Text=='LHS')
        {
        oGbThis.oDataEntity.DocNo.Code=aSelectedRecords[0].Code;
        oGbThis.oDataEntity.DocNo.Text=aSelectedRecords[0].Text;
        }
        sComboTargetId = 'LhsId';
        break;
         case 'SelectDocumentType':
        
          oGbThis.oDataEntity.DocNo.Code=aSelectedRecords[0].Code;
          
          oGbThis.oDataEntity.DocNo.Text=aSelectedRecords[0].DocNo;
          oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity,'DocNo','DocumentNumber');
          console.log(oGbThis.oDataEntity.DocNo.Text,'check')
sComboTargetId='DocumentNumber';
            break;
            // case 'SelectDocumentNumber':
            //   oGbThis.oDataEntity.DocNo.Code=aSelectedRecords[0].Code;
            //   oGbThis.oDataEntity.DocNo.Text=aSelectedRecords[0].Text;
            //   break;
        case 'SelectTripWithVehicle':
          // Map Trip fields
          oGbThis.oDataEntity.TripId2TripHead.Code = aSelectedRecords[0].TripId;        // TripId from SP
          oGbThis.oDataEntity.TripId2TripHead.Text = aSelectedRecords[0].TripCodeText;  // TripCodeText from SP
        oGbThis.oDataEntity.ParentRowId=oGbThis.oDataEntity.TripId2TripHead.Code;
          // Map Vehicle fields
          oGbThis.oDataEntity.Vehicle2VehicleMaster.Code = aSelectedRecords[0].row_id;    // SP 'row_id' → VehicleId
          oGbThis.oDataEntity.Vehicle2VehicleMaster.Text = aSelectedRecords[0].Text;
          sComboTargetId='VehicleId'; // SP 'VehicleNo' → VehicleText
          break;

  case 'SelectPlaceForToll':
    oGbThis.oDataEntity.Place.Code=aSelectedRecords[0].Code;
    oGbThis.oDataEntity.Place.Text=aSelectedRecords[0].Text;
    sComboTargetId='Place';
    break;
  case 'SelectCommonBankName':
    oGbThis.ensureTollTaxReferenceObjects();
    oGbThis.oDataEntity.BankName.Code = aSelectedRecords[0].Code;
    oGbThis.oDataEntity.BankName.Text = aSelectedRecords[0].Text;
    sComboTargetId = 'BankName';
    break;
      //   case 'SelectToBranchForRoute':
      //     oGbThis.oDataEntity.routeMaster.ToBranch.Code = aSelectedRecords[0].Code;
      //     oGbThis.oDataEntity.routeMaster.ToBranch.Text = aSelectedRecords[0].Text;
      //     sComboTargetId = 'ToBranch';
      //     break;
      //     case 'SelectVisitingBranchToSite':
      //       oGbThis.DetailEmptyRecord.VisitingBranchToSite.Code = aSelectedRecords[0].Code;
      //       oGbThis.DetailEmptyRecord.VisitingBranchToSite.Text = aSelectedRecords[0].Text;
      //       sComboTargetId = 'VisitingBranchToSite';
      //       break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }


  }
  onClickBackToTollTaxDetailViewList(oEvent: any) {
    if (oGbThis.isModal === true) {
      oGbThis.close.emit();
      return;
    }

    let sRoutePath: string = "Tolltaxdetaillist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );

  }

  onClickCancel(oEvent: any) {
    if (oGbThis.isModal === true) {
      oGbThis.close.emit();
      return;
    }

    oGbThis.onClickBackToTollTaxDetailViewList(oEvent);
  }

  private applyModalDefaults(): void {
    if (!oGbThis.oDataEntity) {
      oGbThis.oDataEntity = {};
    }

    oGbThis.ensureTollTaxReferenceObjects();

    if (oGbThis.importedDataEntity) {
      oGbThis.oDataEntity = {
        ...oGbThis.oDataEntity,
        ...JSON.parse(JSON.stringify(oGbThis.importedDataEntity)),
      };
    }

    if (oGbThis.isModal === true) {
      oGbThis.oDataEntity.TripId2TripHead.Code = oGbThis.tripid;
      oGbThis.oDataEntity.TripId2TripHead.Text = oGbThis.triptext;
      oGbThis.oDataEntity.Vehicle2VehicleMaster.Code = oGbThis.vehicleId;
      oGbThis.oDataEntity.Vehicle2VehicleMaster.Text = oGbThis.vehicleNo;
      oGbThis.oDataEntity.ParentRowId = oGbThis.tripid;
    }

    oGbThis.normalizeComboReferenceFields();
  }

  private ensureTollTaxReferenceObjects(): void {
    if (!oGbThis.oDataEntity) {
      oGbThis.oDataEntity = {};
    }

    ['TripId2TripHead', 'Vehicle2VehicleMaster', 'LhsId2LhsHead', 'DocType', 'DocNo', 'Place', 'PaymentMode', 'BankName'].forEach(
      (sFieldName: string) => {
        if (!oGbThis.oDataEntity[sFieldName] || typeof oGbThis.oDataEntity[sFieldName] !== 'object') {
          oGbThis.oDataEntity[sFieldName] = { Code: '-1', Text: '' };
        }
      },
    );
  }

  private normalizeComboReferenceFields(): void {
    if (!oGbThis.oDataEntity) {
      return;
    }

    oGbThis.normalizePaymentFieldAliases();

    ['TripId2TripHead', 'Vehicle2VehicleMaster', 'LhsId2LhsHead', 'DocType', 'DocNo', 'Place', 'PaymentMode', 'BankName'].forEach(
      (sFieldName: string) => {
        const oValue = oGbThis.oDataEntity[sFieldName];

        if (!oValue || typeof oValue !== 'object') {
          oGbThis.oDataEntity[sFieldName] = {
            Code: '-1',
            Text: oValue || '',
          };
          return;
        }

        oGbThis.oDataEntity[sFieldName] = {
          Code: oValue.Code ?? '-1',
          Text: oValue.Text ?? '',
        };
      },
    );

    oGbThis.syncDocTypeCodeFromDropdown();
    oGbThis.syncPaymentModeText();
    oGbThis.updatePaymentModeVisibility();
    oGbThis.normalizeDateFields();
  }

  private normalizePaymentFieldAliases(): void {
    const oEntity = oGbThis.oDataEntity;

    if (!oEntity.PaymentMode && oEntity.PayMode) {
      oEntity.PaymentMode = oEntity.PayMode;
    }

    if (!oEntity.BankName && oEntity.BankLedger) {
      oEntity.BankName = oEntity.BankLedger;
    }

    if (!oEntity.TransactionId && oEntity.ChequeOrTransactionId) {
      oEntity.TransactionId = oEntity.ChequeOrTransactionId;
    }

    if (!oEntity.TransactionDate && oEntity.ChequeOrTransactionDate) {
      oEntity.TransactionDate = oEntity.ChequeOrTransactionDate;
    }
  }

  setComboText(sFieldName: string, sText: any): void {
    if (!oGbThis.oDataEntity[sFieldName]) {
      oGbThis.oDataEntity[sFieldName] = { Code: '-1', Text: '' };
    }
    oGbThis.oDataEntity[sFieldName].Text = sText ?? '';
  }

  setComboCode(sFieldName: string, sCode: any): void {
    if (!oGbThis.oDataEntity[sFieldName]) {
      oGbThis.oDataEntity[sFieldName] = { Code: '-1', Text: '' };
    }
    oGbThis.oDataEntity[sFieldName].Code = sCode ?? '-1';
  }

  private normalizeDateFields(): void {
    ['FastagDate', 'TransactionDate'].forEach((sDateField: string) => {
      if (!oGbThis.oDataEntity?.[sDateField]) {
        return;
      }

      const sDateValue = oGbThis.oDataEntity[sDateField].toString();
      if (sDateValue.includes('T')) {
        oGbThis.oDataEntity[sDateField] = sDateValue.split('T')[0];
      } else if (sDateValue.includes(' ')) {
        oGbThis.oDataEntity[sDateField] = sDateValue.split(' ')[0];
      }
    });
  }

  private syncDocTypeCodeFromDropdown(): void {
    const aDocTypes: any[] = oGbThis.oAppDataLists?.DOCUMENT_TYPE || [];
    const oDocType = oGbThis.oDataEntity?.DocType;

    if (!oDocType || !aDocTypes.length) {
      return;
    }

    const sCurrentCode = (oDocType.Code ?? '').toString();
    const sCurrentText = (oDocType.Text ?? '').toString().trim().toUpperCase();

    const oMatchedDocType = aDocTypes.find((oOption: any) => {
      const sOptionCode = (oOption.Code ?? '').toString();
      const sOptionText = (oOption.Text ?? '').toString().trim().toUpperCase();

      return (
        (sCurrentCode && sOptionCode === sCurrentCode) ||
        (sCurrentText && sOptionText === sCurrentText)
      );
    });

    if (oMatchedDocType) {
      oGbThis.oDataEntity.DocType.Code = oMatchedDocType.Code;
      oGbThis.oDataEntity.DocType.Text = oMatchedDocType.Text;
    }
  }

  private setupModalComboTexts(): void {
    setTimeout(() => {
      try {
        oGbThis.normalizeComboReferenceFields();
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity,
          'Place,DocNo,BankName',
          'Place,DocumentNumber,BankName',
        );
      } catch (oError) {
        console.log('TollTax modal combo setup skipped: ', oError);
      }
    }, 300);
  }

  getTollTaxDetailEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    console.log('getTollTaxDetailEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DOCUMENT_TYPE,PAYMENT_MODE,BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_TOLL', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
console.log("check",oApiResponse);
      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching toll tax", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.applyModalDefaults();


      
      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.CreateDate= oGbThis.Currentdatetime;
  
       
        oGbThis.oDataEntity.TripId2TripHead.Code=oGbThis.tripid;
        oGbThis.oDataEntity.TripId2TripHead.Text=oGbThis.triptext;
        oGbThis.oDataEntity.Vehicle2VehicleMaster.Code=oGbThis.vehicleId;
        oGbThis.oDataEntity.Vehicle2VehicleMaster.Text=oGbThis.vehicleNo;
        oGbThis.oDataEntity.ParentRowId=oGbThis.tripid;


       

      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
        oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;
        if(oGbThis.oDataEntity.DocType.Text==='LHS')
        {
          oGbThis.oDataEntity.LhsId2LhsHead.Code=oGbThis.oDataEntity.DocNo.Code;
          oGbThis.oDataEntity.LhsId2LhsHead.Text=oGbThis.oDataEntity.DocNo.Text;
          console.log("2 c");
        }
        

      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.setupModalComboTexts();

      if (oGbThis.oDataEntity?.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
        sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";

      }
      else if (oGbThis.oDataEntity?.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.routeMaster);
        sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";

      }
      else {
        sLoadMsg = "Route data not found or incomplete.";
      }

      sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";
    });
  }
 
  
  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
       return;
     }
    const invalidField = oGbThis.ManagePresaveValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'head');
      oGbThis.isSubmitting = false;
      return;
    }
    // if (oGbThis.isModal === true) {
    //   console.log("Modal mode → returning record to parent instead of saving to DB");
  
    //   // Just send the record to the parent page
    //   oGbThis.recordAdded.emit(oGbThis.oDataEntity);
  
    //   // Close modal
    //   oGbThis.close.emit();
  
    //   return;   // 🔥 important: STOP HERE, DO NOT SAVE
    // }
    this.isSubmitting = true;
    let sUserEntryTollTaxDetailEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

      oDataInPackets: any = { DataEntity: sUserEntryTollTaxDetailEntityGraph },
      sContext = 'saveEntityGraph';
console.log(sUserEntryTollTaxDetailEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_TOLL', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
                 console.error(oApiResponse.ErrorMsg);
                // oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
                   ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
               } else {
                console.log("datapass", oApiResponse);
                oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
                oGbThis.normalizeComboReferenceFields();
                const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
                console.log(statusMessage,"let's see");
                const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
                console.log('Data saved successfully:', oApiResponse.DataOutPackets);
              
                oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
                  .afterClosed().subscribe(() => {
                    if (sGbEntityRowId == '-1') {
                      ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, 'head');
                    if(oGbThis.isModal!=true)
                      oGbThis.onClickGoToNewEntry('-1');
                    else
                    oGbThis.GotoCalledPage(oGbThis.tripid);
                    }
                    else {
                      ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, 'head');
      
                      if(oGbThis.isModal!=true)
                        oGbThis.onClickGoToNewEntry(updatedrowid);
                      else
                      oGbThis.GotoCalledPage(oGbThis.tripid);
                      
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
  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "Tolltaxdetailentry";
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
  GotoCalledPage(rowid: any) {
    oGbThis.oRouter.navigate(['/App/Tripclosingentry'], {
      queryParams: {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: rowid
      }
    }).then(() => {
      window.location.reload();
    });
  }
  ManagePresaveValidation(): string {
    let msg = "";
  
    const toll = this.oDataEntity;
    oGbThis.ensureTollTaxReferenceObjects();
    oGbThis.syncPaymentModeText();
   
  
    console.log(this.oDataEntity);
    if (!toll.Vehicle2VehicleMaster.Text?.trim()) {
      msg += "Please select Vehicle. ";
    }
 if(oGbThis.isModal==false)
 {
    if (!toll.LhsId2LhsHead?.Text || toll.LhsId2LhsHead.Text.trim() === "") {
      msg += "Please select LHS Id. ";
    }
  }
  
    // Trip is read-only but still should be validated if required
    if (!toll.TripId2TripHead?.Text || toll.TripId2TripHead.Text.trim() === "") {
      msg += "Trip Id is missing. ";
    }
  
    if (!toll.FastagDate || toll.FastagDate.toString().trim() === "") {
      msg += "Please enter Fastag Date. ";
    }
  
    if (!toll.Amount || isNaN(toll.Amount) || toll.Amount <= 0) {
      msg += "Please enter a valid Amount greater than 0. ";
    }
  
    if (!toll.Place?.Text || toll.Place.Text.trim() === "") {
      msg += "Please enter Place. ";
    }

    // Payment Mode / Bank / Transaction fields only exist on the modal view
    // (opened from Trip Closing). The standalone page does not render them, so
    // validating them there produced phantom "Please select Payment Mode / Bank
    // Name / Transaction Id / Transaction Date" errors for fields the user can't see.
    if (oGbThis.isModal === true) {
      if (oGbThis.isMissingComboCode(toll.PaymentMode)) {
        msg += "Please select Payment Mode. ";
      }

      const sPaymentModeText = oGbThis.getResolvedPaymentModeText().toLowerCase();
      if (sPaymentModeText !== 'cash' && sPaymentModeText !== 'credit') {
        if (oGbThis.isMissingComboCode(toll.BankName)) {
          msg += "Please select Bank Name. ";
        }

        if (!oGbThis.getTransactionIdValue()) {
          msg += "Please enter Transaction Id/Cheque. ";
        }

        if (!oGbThis.getTransactionDateValue()) {
          msg += "Please select Transaction Date. ";
        }
      }
    }


    
    return msg.trim();
  }

  private isMissingCombo(oCombo: any): boolean {
    const sCode = (oCombo?.Code ?? '').toString().trim();
    const sText = (oCombo?.Text ?? '').toString().trim();
    return !sText || !sCode || sCode === '-1' || sCode === '0';
  }

  private isMissingComboCode(oCombo: any): boolean {
    const sCode = (oCombo?.Code ?? '').toString().trim();
    return !sCode || sCode === '-1' || sCode === '0' || sCode.toLowerCase() === 'null' || sCode.toLowerCase() === 'undefined';
  }

  private getTransactionIdValue(): string {
    return (oGbThis.oDataEntity?.TransactionId ?? '').toString().trim();
  }

  private getTransactionDateValue(): string {
    return (oGbThis.oDataEntity?.TransactionDate ?? '').toString().trim();
  }

}
