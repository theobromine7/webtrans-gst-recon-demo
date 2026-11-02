import { Component, EventEmitter, Input, OnInit, Output, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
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
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { MatDialog } from '@angular/material/dialog';

let sGbComponentId = 'LGT_ADDITIONALCHARGES';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let sGbImageSize: number = 0
let sGbMediaURL: string = 'http://37.27.143.246:8998/';
let sGbMediaComponentId = 'LGT_MEDIA';

@Component({
  selector: 'app-additional-charges-entry',
  templateUrl: './additional-charges-entry.component.html',
  styleUrls: ['./additional-charges-entry.component.css']
})
export class AdditionalChargesEntryComponent implements OnInit {
  @Input() entityRowId: string = null;
  @Input() legacySessionId: string = null;
  @Input() tripid: number = null;
  @Input() triptext: string = null;
  @Input() tripRowId: number | string = null;
  @Input() tripNo: string = null;
  @Input() isModal: boolean = false;
  @Output() close = new EventEmitter<void>();

  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private dialog: MatDialog,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  @ViewChildren('BankName,Vendor,CostCenter,TDSNature,ChargeHead,DocNo,CN', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('ImageAttach') ImageAttach: ElementRef;

  selectedFiles: File[] = [];
  oDataEntity: any = {};
  sDetailEmpty: any = {};
  sUxMsgMode_bulk: string = '';
  sUxMsgbulk: string = '';
  oAdditionalchargeDetailEmptyRecord: any = {};
  sAdditionalchargeDetailEmptyRecord: string = '';
  sApiCallContext: string = "";
  sApiOutput: string = 'API JSON output text';
  lPageDataLoaded: Promise<boolean>;
  lPageDataLoadCompleted: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sActiveDataTab: string = 'MainEntry';
  nComboSetupStage: number = 0;
  oAppVariables: any = {};
  oAppDataLists: any = {};
  nAdditionalchargeDetailActiveRecord: number = 0;
  oDetailActiveFormData: any = {};
  selectedConsignor: string = '';
  selectedConsignee: string = '';
  additionalChargesList: any[] = [];
  dateValue: string = '';
  //amount: number = 0;
  tds: number = 0;
  oListUploadImageEmptyRecord: any = {};
  oUploadImageEmptyRecord: any = {};
  Submissonshortslides = [];
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  AttachmentDetailEmptyRecord: any;
  sAttachmentDetailEmpty: string;
  isEditMode: boolean = false;


  ngOnInit(): void {
    oGbThis = this;
    if (oGbThis.isModal) {
      sGbEntityRowId = oGbThis.entityRowId || '-1';
      sGbLegacySessionId = oGbThis.legacySessionId || '';
      oGbThis.isEditMode = sGbEntityRowId !== '-1';
      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData();
    } else {
      oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
        sGbEntityRowId = oParams['EntityRowId'];
        sGbLegacySessionId = oParams['LegacySessionId'];
        if (sGbEntityRowId === '-1') {
          this.isEditMode = false; // NEW mode
        } else {
          this.isEditMode = true;  // EDIT mode
        }
        oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
        oGbThis.getEntryPageData();
      });
    }

    console.log("oLogisticSessionData", oGbThis.oLogisticSessionData)
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  getEntryPageData(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsgDetail: string = '';
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "MediaApiUrl,LarImageUploadsize",
        "AppListRefNames": "BILL_RECEIPT_TYPES,DOC_TYPE,PO_STATUS",
        "EntityRowId": sGbEntityRowId
      };
    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      console.log("The DropDown List:-", oGbThis.oAppDataLists);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oAdditionalchargeDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.initializeNestedObjects();
      oGbThis.applyModalDefaults();
      oGbThis.sAdditionalchargeDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.sAttachmentDetailEmpty = oApiResponse.DataOutPackets["AttachmentDetailEmptyRecord"];
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      console.log(" oGbThis.AttachmentDetailEmptyRecord", oGbThis.AttachmentDetailEmptyRecord);
      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.additionalhead.Attachmentid = UtilityService.getRandomRowId();
        console.log(" oGbThis.oDataEntity.additionalhead.Attachmentid", oGbThis.oDataEntity.additionalhead.Attachmentid)
      }
      if ((!oGbThis.oDataEntity.additionalChargesAttachment ||
        oGbThis.oDataEntity.additionalChargesAttachment.length === 0) && sGbEntityRowId != '-1') {
        oGbThis.oDataEntity.additionalhead.Attachmentid = oGbThis.oDataEntity.additionalhead.DocNo;
        console.log(" oGbThis.oDataEntity.additionalhead.Attachmentid", oGbThis.oDataEntity.additionalhead.Attachmentid)
      }
      //oGbThis.nComboSetupStage = 2;
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oAdditionalchargeDetailEmptyRecord)) {
        sLoadMsgDetail = "Please enter data to create new Additional Charge Detail entry";
      } else if (oGbThis.oDataEntity.additionalDetail.IsDisableModify) {
        sLoadMsgDetail = "Selected Additional Charge Detail entry loaded as open, data can be modified and saved";
      }
      if (sGbEntityRowId == '-1') {
        const fullDateTimeBIll = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.additionalhead.DocDate);
        oGbThis.oDataEntity.additionalhead.DocDate = fullDateTimeBIll.split('T')[0];
      }
      else {
        const fullDateTimeBIll = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.additionalhead.DocDate);
        oGbThis.oDataEntity.additionalhead.DocDate = fullDateTimeBIll.split('T')[0];
      }
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsgDetail, 'detail');
      console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oAdditionalchargeDetailEmptyRecord);
      oGbThis.oListUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SubmissionListUploadImageEmptyRecord"]);
      oGbThis.oListUploadImageRecord = JSON.parse(oApiResponse.DataOutPackets["SubmissionListUploadImageEmptyRecord"]);
      oGbThis.oUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SubmissionUploadImageEmptyRecord"]);
      sGbMediaURL = oGbThis.oAppVariables['MEDIAAPIURL'];
      sGbImageSize = parseInt(oGbThis.oAppVariables['LARIMAGEUPLOADSIZE']);
      // if (oGbThis.oDataEntity?.additionalhead?.DocDate) {
      //   oGbThis.oDataEntity.additionalhead.DocDate = oGbThis.oDataEntity.additionalhead.DocDate.substring(0, 10);
      // }
      if (oGbThis.oDataEntity?.additionalhead?.TransactionDate) {
        oGbThis.oDataEntity.additionalhead.TransactionDate = oGbThis.oDataEntity.additionalhead.TransactionDate.substring(0, 10);
      }

      if (sGbEntityRowId == '-1') {
        const defaultOptionnormal = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(option => option.Text === 'Cash');
        if (defaultOptionnormal) {
          oGbThis.oDataEntity.additionalhead.PaymentMode.Code = defaultOptionnormal.Code;
          oGbThis.oDataEntity.additionalhead.PaymentMode.Text = defaultOptionnormal.Text;
        }
      }
      if (sGbEntityRowId == '-1') {  // Only for new entry
        const defaultOption = oGbThis.oAppDataLists.PO_STATUS.find(
          option => option.Text === 'Initiated'
        );
        if (defaultOption) {
          oGbThis.oDataEntity.additionalhead.Status.Code = defaultOption.Code;
          oGbThis.oDataEntity.additionalhead.Status.Text = defaultOption.Text;
        }
      }
      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.additionalhead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oGbThis.oDataEntity.additionalhead.CreatedByDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.additionalhead.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.additionalhead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.additionalhead.CreatedForYear.Code = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.additionalhead.CreatedForYear.Text = oGbThis.oLogisticSessionData.FinancialYearObj.Text;
      }

      else {
        oGbThis.oDataEntity.additionalhead.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.additionalhead.CreatedForYear.Code = oGbThis.oLogisticSessionData.FinancialYearObj.Code;
        oGbThis.oDataEntity.additionalhead.CreatedForYear.Text = oGbThis.oLogisticSessionData.FinancialYearObj.Text;
      }

      oGbThis.lPageDataLoadCompleted = true;

      setTimeout(() => oGbThis.syncPaymentModeDependentControls(), 0);
      oGbThis.processIsFinalEnableDisableDataMatrix();
      oGbThis.calculateTDSAndTotal();
    });
  }

  checkDuplicateAddFreight(): boolean {
    const details = oGbThis.oDataEntity.additionalDetail;

    const firstIndex = details.findIndex(
      (x: any) => x.ChargeHead?.Text?.toUpperCase() === "ADD FREIGHT"
    );

    if (firstIndex === -1) {
      return null;
    }


    const duplicateIndex = details.findIndex(
      (x: any, index: number) =>
        x.ChargeHead?.Text?.toUpperCase() === "ADD FREIGHT" && index !== firstIndex
    );

    if (duplicateIndex !== -1) {
      const duplicateDocNo =
        details[duplicateIndex]?.CN?.Text ||
        details[duplicateIndex]?.CN?.Code ||
        details[duplicateIndex]?.DocNo ||
        null;

      return duplicateDocNo;
    }

    return null;
  }


  isSubmitting: boolean = false;
  isApprovedAction = false;
  additionalchargeEntrySave(oEvent: any, status?: string): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    if (status === 'Approved') {
      const approveConfirm = confirm('Are you sure you want to Approve This Entry?');
      if (!approveConfirm) {
        this.isSubmitting = false;
        return; // stop if user clicks Cancel
      }
      // Set Approved status
        this.isApprovedAction = true;

      oGbThis.oDataEntity.additionalhead.Status.Code = 999539051;
      oGbThis.oDataEntity.additionalhead.Status.Text = 'Approved';
      oGbThis.oDataEntity.additionalhead.IsFinal = 1; // AUTO FINAL SAVE
    }
    oGbThis.applyModalDefaults();
    let sUserEntryAdditionalChargeEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "saveEntityGraph": sUserEntryAdditionalChargeEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.additionalhead)


    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${invalidField}. `, 'head');
      return;
    }
    // if (!oGbThis.oDataEntity.additionalDetail || oGbThis.oDataEntity.additionalDetail.length === 0) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(MsgType.Error, 'Please select at least one record in the Detail.', 'head');
    //   return;
    // }
    const duplicateDocNo = oGbThis.checkDuplicateAddFreight();

    if (duplicateDocNo) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `ADD FREIGHT already exists for this document (Doc No: ${duplicateDocNo}).`,
        "head"
      );
      return;
    }

    if (oGbThis.isApprovedAction ||confirm("Are you sure you want to Save AdditionalCharge Entry?")) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        if (oApiResponse.Result < 0) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse.DataOutPackets?.StatusMsg || 'An error occurred. Please try again.',
            'head'
          );
        } else {
          //oGbThis.oComboDialogService.openInfoDialog('gdm-save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);

          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = '/AdditionalEntry';
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (oGbThis.isModal) {
                oGbThis.close.emit();
                return;
              }

              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams:
                    {
                      LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId,
                      EntityRowId: sGbEntityRowId,
                    },
                    queryParamsHandling: null
                  }
                  );
                });
              }
              else {
                oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                  let updatedQueryParams = { LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId,  EntityRowId: sGbEntityRowId, }; // Overwrite with new EntityRowId
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
                });
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }

  }

  onClickBackToAdditionalChargeViewList(oEvent: any) {
    let sRoutePath: string = "AdditionalList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false, lCallGstApi: boolean = false, sComboTargetId: string = 'Dummy';

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;

      case 'SelectBankForBill':
        oGbThis.oDataEntity.additionalhead.BankName.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.additionalhead.BankName.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectVehicleorVendor':
        const oSelectedVendor: any = aSelectedRecords[0];
        const lVendorHasTdsNature: boolean = Number(oSelectedVendor.TDSNature_Code) > 0 &&
          !!(oSelectedVendor.TDSNature_Text || '').trim();
        oGbThis.oDataEntity.additionalhead.Vendor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.additionalhead.Vendor.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.additionalhead.IsTdsApplicable = lVendorHasTdsNature ? 1 : 0;
        oGbThis.oDataEntity.additionalhead.TDSNature.Code = lVendorHasTdsNature
          ? oSelectedVendor.TDSNature_Code : '-1';
        oGbThis.oDataEntity.additionalhead.TDSNature.Text = lVendorHasTdsNature
          ? oSelectedVendor.TDSNature_Text : '';
        oGbThis.oDataEntity.additionalhead.TdsPercentage = lVendorHasTdsNature
          ? (Number(oSelectedVendor.TdsPercentage) || 0) : 0;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.additionalhead, 'TDSNature', 'TDSNature');
        oGbThis.calculateTDSAndTotal();
        // Log the values to console
        console.log('Selected Vendor & TDS Details:', oGbThis.oDataEntity.additionalhead);
        lCallGstApi = true;
        break;
      case 'SelectCostCenterAdditionalcharge':
        oGbThis.oAdditionalchargeDetailEmptyRecord.CostCenter.Code = aSelectedRecords[0].Code;
        oGbThis.oAdditionalchargeDetailEmptyRecord.CostCenter.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectChargehead':
        oGbThis.oAdditionalchargeDetailEmptyRecord.ChargeHead.Code = aSelectedRecords[0].Code;
        oGbThis.oAdditionalchargeDetailEmptyRecord.ChargeHead.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectDocNo':
        oGbThis.oAdditionalchargeDetailEmptyRecord.DocNo.Code = aSelectedRecords[0].Code;
        oGbThis.oAdditionalchargeDetailEmptyRecord.DocNo.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectCNNO':
        const selectedCN = aSelectedRecords[0];
        oGbThis.oAdditionalchargeDetailEmptyRecord.CN.Code = selectedCN.Code;
        oGbThis.oAdditionalchargeDetailEmptyRecord.CN.Text = selectedCN.Text;
        oGbThis.oAdditionalchargeDetailEmptyRecord.Consignor = selectedCN.Consignor || '';
        oGbThis.oAdditionalchargeDetailEmptyRecord.Consignee = selectedCN.Consignee || '';
        lCallGstApi = true;
        break;
      case 'SelectTDSNature':
        oGbThis.oDataEntity.additionalhead.TDSNature.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.additionalhead.TDSNature.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.additionalhead.TdsPercentage = aSelectedRecords[0].TdsPercentage;
        oGbThis.oDataEntity.additionalhead.IsTdsApplicable = Number(aSelectedRecords[0].Code) > 0 ? 1 : 0;
        oGbThis.calculateTDSAndTotal();
        lCallGstApi = true;
        break;
      default:
    }
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code;
        break;
      case 'SelectVehicleorVendor':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectCostCenterAdditionalcharge':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectChargehead':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      case 'SelectDocNo':
        oSearchDataSpec.CustomSearchParms['nLoginBranch'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sDocType'] = oGbThis.oAdditionalchargeDetailEmptyRecord.DocType.Text || '';
        oSearchDataSpec.UmbrellaSearchText = '%%';
        console.log("The Search Data is :-", oSearchDataSpec);
        oSearchDataSpec.UserSearchText = '%';
        break;
      case 'SelectCNNO':
        oSearchDataSpec.CustomSearchParms['nLoginBranch'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['sDocType'] = oGbThis.oAdditionalchargeDetailEmptyRecord.DocType.Text || '';
        oSearchDataSpec.UmbrellaSearchText = '%%';
        oSearchDataSpec.UserSearchText = '%';
        oSearchDataSpec.CustomSearchParms['nSelectedLHSRowId'] = oGbThis.oAdditionalchargeDetailEmptyRecord.DocNo.Code || '';
        break;
      default:
    }
    return oSearchDataSpec;
  }

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.additionalhead)) {
      sLoadMsg = "Please enter data to create new Additional Charge entry";
    } else if (oGbThis.oDataEntity.additionalhead.IsDisableModify) {
      sLoadMsg = "Selected Additional Charge entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Additional Charge entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
    oGbThis.syncPaymentModeDependentControls();
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DOC_TYPE':
        const docTypeOption = oGbThis.oAppDataLists.DOC_TYPE.find(
          (option) => String(option.Code) === String(oGbThis.oAdditionalchargeDetailEmptyRecord.DocType.Code)
        );
        if (docTypeOption) {
          oGbThis.oAdditionalchargeDetailEmptyRecord.DocType.Text = docTypeOption.Text;
        }
        console.log('package type', oGbThis.oAdditionalchargeDetailEmptyRecord.DocType.Code, oGbThis.oAdditionalchargeDetailEmptyRecord.DocType.Text);
        break;
      // case 'PAYMENT_MODE':
      //   const PAYMENT_MODE = oGbThis.oAppDataLists.PAYMENT_MODE.find(
      //     (option) => option.Code === oGbThis.oDataEntity.additionalhead?.PaymentMode.Code
      //   );
      //   if (PAYMENT_MODE) {
      //     oGbThis.oDataEntity.additionalhead.PaymentMode.Text = PAYMENT_MODE.Text;
      //   }
      //   console.log('package type', oGbThis.oDataEntity.additionalhead?.PaymentMode.Code, oGbThis.oDataEntity.additionalhead.PaymentMode.Text);
      //   break;

      case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => String(option.Code) === String(oGbThis.oDataEntity.additionalhead.PaymentMode.Code)
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.additionalhead.PaymentMode.Text = BILL_RECEIPT_TYPES.Text;
        }
        console.log('Mode', oGbThis.oDataEntity.additionalhead.PaymentMode.Code, oGbThis.oDataEntity.additionalhead?.PaymentMode.Text);
        break;
    }
  }

  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }
  onEditDetail(RowId: number): void {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.additionalDetail.find(
      (record, index) => record.RowId === RowId || index === RowId
    );
    if (recordToEdit) {
      // ✅ Deep copy to prevent immediate mutation
      oGbThis.oAdditionalchargeDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      // ✅ Preserve RowId explicitly
      oGbThis.oAdditionalchargeDetailEmptyRecord.RowId = recordToEdit.RowId;
      // ✅ 🔥 IMPORTANT: Always sync TDS from HEADER (not detail)
      oGbThis.oAdditionalchargeDetailEmptyRecord.TdsPercentage =
        oGbThis.oDataEntity.additionalhead.TdsPercentage || 0;
      // ✅ Populate combo texts
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oAdditionalchargeDetailEmptyRecord,
        'DocNo',
        'DocNo'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oAdditionalchargeDetailEmptyRecord,
        'CN',
        'CN'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oAdditionalchargeDetailEmptyRecord,
        'ChargeHead',
        'ChargeHead'
      );
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oAdditionalchargeDetailEmptyRecord,
        'CostCenter',
        'CostCenter'
      );

      // ✅ Determine message based on IsDisableModify
      if ('IsDisableModify' in recordToEdit && recordToEdit.IsDisableModify) {
        sLoadMsg = "Selected Additional Charge Detail entry is loaded as closed, data can NOT be modified and saved";
      } else {
        sLoadMsg = "Selected Additional Charge Detail entry loaded as open, data can be modified and saved";
      }

      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    } else {
      console.error('Record not found with RowId:', RowId);
    }

    // oGbThis.calculateHeadAmount();
    // oGbThis.calculateTDSAndTotal();
    if (!recordToEdit) {
      oGbThis.calculateHeadAmount();
      oGbThis.calculateTDSAndTotal();
    }


  }

  onNewClick(oEvent: any) {
    const invalidField = oGbThis.validateDetailRecord();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'detail');
      return;
    }
    const existingIndex = oGbThis.oDataEntity.additionalDetail.findIndex(
      (record) => record.RowId === oGbThis.oAdditionalchargeDetailEmptyRecord.RowId
    );
    if (existingIndex === -1) {
      // ✅ Deep copy to push as new record
      const newRecord = JSON.parse(JSON.stringify(oGbThis.oAdditionalchargeDetailEmptyRecord));
      newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.additionalDetail.length + 1;
      oGbThis.oDataEntity.additionalDetail.push(newRecord);
    } else {
      // ✅ Update existing record
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oAdditionalchargeDetailEmptyRecord);
      oGbThis.oDataEntity.additionalDetail[existingIndex] = JSON.parse(
        JSON.stringify(oGbThis.oAdditionalchargeDetailEmptyRecord)
      );
    }
    // ✅ Reset empty record and clear inputs
    oGbThis.oAdditionalchargeDetailEmptyRecord = JSON.parse(oGbThis.sAdditionalchargeDetailEmptyRecord);
    $("input[name='DocNo_input']").val('');
    $("input[name='DocNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
    $("input[name='CN_input']").val('');
    $("input[name='CN_input']").parent().find(".k-clear-value").addClass('k-hidden');
    $("input[name='ChargeHead_input']").val('');
    $("input[name='ChargeHead_input']").parent().find(".k-clear-value").addClass('k-hidden');
    oGbThis.calculateHeadAmount();
    oGbThis.calculateTDSAndTotal();
  }



  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.additionalDetail);
    oGbThis.calculateHeadAmount();
  }
  onCNChange(selectedCN: any): void {
    if (selectedCN) {
      console.log("Selected CN:", selectedCN);
      oGbThis.DetailEmptyRecord.CN.Code = selectedCN.Code;
      oGbThis.DetailEmptyRecord.CN.Text = selectedCN.Text;
      oGbThis.selectedConsignor = selectedCN.Consignor || '';
      oGbThis.selectedConsignee = selectedCN.Consignee || '';
    }
  }

  // calculateTDSAndTotal(): void {
  //   const amount = Number(oGbThis.oDataEntity.additionalhead.HeadAmount) || 0;
  //   const tdsText = oGbThis.oDataEntity.additionalhead.TDSNature?.Text || '';
  //   const roundingAmount = Number(oGbThis.oDataEntity.additionalhead.RoundingAmount) || 0;

  //   const match = tdsText.match(/(\d+(?:\.\d+)?)\s*%/);
  //   const tdsPercentage = match ? parseFloat(match[1]) : 0;

  //   const tdsAmount = (amount * tdsPercentage) / 100;
  //   const baseTotal = amount - tdsAmount;
  //   const total = baseTotal + roundingAmount;

  //   oGbThis.oDataEntity.additionalhead.TDSAmount = parseFloat(tdsAmount.toFixed(2));
  //   oGbThis.oDataEntity.additionalhead.Total = parseFloat(total.toFixed(2));

  //   oGbThis.calculateGrandTotal();
  // }

  calculateTDSAndTotal(): void {
    const amount = Number(oGbThis.oDataEntity.additionalhead.HeadAmount) || 0;
    const tdsPercentage = Number(oGbThis.oDataEntity.additionalhead.TdsPercentage) || 0; // Use numeric tax rate directly
    const roundingAmount = Number(oGbThis.oDataEntity.additionalhead.RoundingAmount) || 0;

    const tdsAmount = (amount * tdsPercentage) / 100;
    const baseTotal = amount - tdsAmount;
    const total = baseTotal + roundingAmount;

    oGbThis.oDataEntity.additionalhead.TDSAmount = parseFloat(tdsAmount.toFixed(2));
    oGbThis.oDataEntity.additionalhead.Total = parseFloat(total.toFixed(2));

    oGbThis.calculateGrandTotal();
  }

  calculateGrandTotal(): void {
    const total = Number(oGbThis.oDataEntity.additionalhead.Total) || 0;
    const roundingAmount = Number(oGbThis.oDataEntity.additionalhead.RoundingAmount) || 0;

    const grandTotal = total + roundingAmount;

    oGbThis.oDataEntity.additionalhead.Grandtotal = parseFloat(grandTotal.toFixed(2));
  }

  // formatDetailAmount() {
  //   let v = oGbThis.oAdditionalchargeDetailEmptyRecord.DetailAmount;
  //   if (v === null || v === undefined || v === "") return;


  //   const n = typeof v === "string"
  //     ? parseFloat(v.replace(/,/g, ""))
  //     : v;

  //   if (isNaN(n)) {
  //     oGbThis.oAdditionalchargeDetailEmptyRecord.DetailAmount = "";
  //     return;
  //   }


  //   oGbThis.oAdditionalchargeDetailEmptyRecord.DetailAmount =
  //     n.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  // }

  onSelectImage(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oListUploadImageEmptyRecord.length = 0;
        var l = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();

          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url1.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // }; 

          reader.onload = (event1: any) => {
            console.log(event1.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(event.target.files[l].name);
            //alert(event.target.files[l].name);
            let oNewSubmissionUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oUploadImageEmptyRecord));
            oNewSubmissionUploadImageEmptyRecord.title = event.target.files[l].name;
            oNewSubmissionUploadImageEmptyRecord.ImageData = event1.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewSubmissionUploadImageEmptyRecord.ImgType = "SubmissionHead";
            oNewSubmissionUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();


            oNewSubmissionUploadImageEmptyRecord.RootFolderName = "submission";

            oGbThis.oListUploadImageEmptyRecord.push(oNewSubmissionUploadImageEmptyRecord);
            oGbThis.url1.push(oNewSubmissionUploadImageEmptyRecord);
            l++;

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url1 = [];
      }
      //event.target.value=null;
    }
  }

  UploadSubImage() {

    // console.log(this.ImageAttach.nativeElement.files);
    // this.ImageAttach.nativeElement.value = "";
    // this.url1=[];
    // console.log(this.ImageAttach.nativeElement.files);


    console.log(this.ImageAttach.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oListUploadImageEmptyRecord)
    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oListUploadImageRecord.length = 0;
      oGbThis.oListUploadImageEmptyRecord = oGbThis.oListUploadImageRecord;
      oGbThis.ImageAttach.nativeElement.value = "";
      oGbThis.url1 = [];

      oGbThis.GetUploadImageData('SubmissionHead', oGbThis.oFolderId.toString());


    });
  }

  openImagePDF(Base64Data, fname) {
    let ext = oGbThis.getFileExtension(fname);
    let sanitizedUrl = Base64Data.toString().replace('SafeValue must use [property]=binding: ', '').replace(' (see https://g.co/ng/security#xss)', '');

    const newTab = window.open();
    if (ext.toLowerCase() == 'pdf') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'txt') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'xlsx') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'docx') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'csv') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else {
      newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
    }
  }

  DeleteUploadImageData(imgname): void {

    let lReadyToCallApi = false, sContext = 'DeleteUploadImage';
    let oDataInPackets: any = {
      "FolderID": oGbThis.oFolderId,
      "ImageType": "SubmissionHead",
      "ImageName": imgname,
      "RootFolderName": "submission"
    };
    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity);
      oGbThis.GetUploadImageData('SubmissionHead', oGbThis.oFolderId.toString());

      // oGbThis.Submissonshortslides=[];

    });
  }

  downloadFile(Base64Data, fname) {
    const linkSource = Base64Data.toString().replace('SafeValue must use [property]=binding: ', '').replace(' (see https://g.co/ng/security#xss)', '');
    const downloadLink = document.createElement('a');

    const fileName = `${fname}`;
    let ext = oGbThis.getFileExtension(fname);
    downloadLink.href = linkSource;
    downloadLink.download = fileName;
    downloadLink.click();
  }

  isTdsNatureRequired(): boolean {
    const oHead: any = oGbThis.oDataEntity?.additionalhead;
    if (!oHead) { return false; }

    const nTdsNatureCode: number = Number(oHead.TDSNature?.Code);
    return Number(oHead.IsTdsApplicable || 0) === 1 ||
      Number(oHead.TdsPercentage || 0) > 0 ||
      (!isNaN(nTdsNatureCode) && nTdsNatureCode > 0);
  }

  validateForm(): string {
    let msg = '';
    const requiredFields: any[] = [
      { textValue: oGbThis.oDataEntity?.additionalhead?.DocDate, name: 'Date' },
      { textValue: oGbThis.oDataEntity?.additionalhead?.Vendor.Text, codeValue: oGbThis.oDataEntity?.additionalhead?.Vendor.Code, name: 'Vendor' },
      // { textValue: oGbThis.oDataEntity?.additionalhead?.Remark, name: 'Remark' }
    ];
    if (oGbThis.isTdsNatureRequired()) {
      requiredFields.push({
        textValue: oGbThis.oDataEntity?.additionalhead?.TDSNature.Text,
        codeValue: oGbThis.oDataEntity?.additionalhead?.TDSNature.Code,
        name: 'TDS Nature'
      });
    }
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;
      // Check for empty or invalid text fields
      const value = (textValue?.Text ?? textValue ?? '').toString();
      if (value.trim() === '' || value.trim() === 'Please select') {
        return name; // Return the first invalid text field name
      }
      // Check for invalid code fields (e.g., -1 or 0)
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name; // Return the first invalid code field name
      }
    }
    const docDate = oGbThis.oDataEntity?.additionalhead?.DocDate;
    if (docDate) {
      const currentDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      const selectedDate = new Date(docDate);
      const today = new Date(currentDate);
      // Remove time part
      selectedDate.setHours(0, 0, 0, 0);
      today.setHours(0, 0, 0, 0);
      if (selectedDate > today) {
        return 'Doc Date cannot be a future date';
      }
    }
    const paymentModeCode = oGbThis.oDataEntity?.additionalhead?.PaymentMode?.Code;
    const paymentModes = ['268435633', '168435634', '168435635', '168436108', '168435636'];
    if (paymentModes.includes(paymentModeCode)) {
      const errors: string[] = [];
      const bankLedgerCode = oGbThis.oDataEntity?.additionalhead?.BankName?.Code;
      const transactionDate = oGbThis.oDataEntity?.additionalhead?.TransactionDate;
      const transactionNumber = oGbThis.oDataEntity?.additionalhead?.Transactionref;
      if (!bankLedgerCode || bankLedgerCode === '-1') {
        errors.push('Bank Ledger');
      }
      if (!transactionDate) {
        errors.push('Transaction Date');
      }
      if (!transactionNumber || transactionNumber.trim() === '') {
        errors.push('Transaction Number');
      }
      if (errors.length) {
        return errors.join(', ');
      }
    }
    // ✅ Validate at least one Additional Charge Detail exists
    const additionalDetails = oGbThis.oDataEntity.additionalDetail;
    const activeAdditionalDetails = Array.isArray(additionalDetails)
      ? additionalDetails.filter(d => d.DataState?.DBAction !== 3)
      : [];
    if (!Array.isArray(activeAdditionalDetails) || activeAdditionalDetails.length === 0) {
      return 'At least one Additional Charge Detail entry is required';
    }
    const roundingAmount = oGbThis.oDataEntity?.additionalhead?.RoundingAmount || 0;
    const headAmount = oGbThis.oDataEntity?.additionalhead?.HeadAmount || 0;

    if (roundingAmount > headAmount) {
      return 'Rounding Amount cannot be greater than  Total';
    }
    return null;

  }
  validateDetailRecord(): string {
    const record = oGbThis.oAdditionalchargeDetailEmptyRecord;
    const requiredFields = [
      { value: record?.DocType?.Text, name: 'DocumentType' },
      { value: record?.DocNo?.Text, name: 'DocumentNo' },
      // { value: record?.CN?.Text, name: 'CNNumber' },
      { value: record?.ChargeHead?.Text, name: 'ChargeHead' },
    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { value, name } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      }
    }
    // ✅ Conditional validation for CN Number
    if (record?.AddtoBill) {
      const cnValue = record?.CN?.Text;
      if (
        cnValue === null ||
        cnValue === undefined ||
        (typeof cnValue === 'string' && cnValue.trim() === '')
      ) {
        consolidatedMessage += `CNNumber, `;
      }
    }
    // ✅ Addtocustbill validation ONLY when AddtoBill is checked
    if (record?.AddtoBill) {
      const addToBillValue = record?.Addtocustbill;

      if (
        addToBillValue === null ||
        addToBillValue === undefined ||
        addToBillValue === '' ||
        Number(addToBillValue) <= 0
      ) {
        consolidatedMessage += `AddToCustBill, `;
      }
    }

    // ✅ Detail Amount validation (mandatory)
    const detailAmount = record?.DetailAmount;
    if (
      detailAmount === null ||
      detailAmount === undefined ||
      detailAmount === '' ||
      Number(detailAmount) <= 0
    ) {
      consolidatedMessage += `Amount, `;
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }
    // ✅ Show message for next entry
    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      'Please enter data to create new Additional Charge Detail entry',
      'detail'
    );

    console.log('🔄 Grid refreshed');
    return consolidatedMessage || null;


  }

  initializeNestedObjects(): void {
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oDataEntity.additionalhead = oGbThis.oDataEntity.additionalhead || {};
    if (!oGbThis.oDataEntity.additionalhead.TripHead) {
      oGbThis.oDataEntity.additionalhead.TripHead = { Code: '-1', Text: '' };
    }

    const o = oGbThis.oAdditionalchargeDetailEmptyRecord;
    if (!o.DocType || o.DocType.Text == null || o.DocType.Code == null) {
      o.DocType = {
        Code: o.DocType?.Code ?? '',
        Text: o.DocType?.Text ?? ''
      };
    }
  }

  applyModalDefaults(): void {
    const sTripRowId = (oGbThis.tripRowId ?? oGbThis.tripid ?? '').toString();
    if (!oGbThis.isModal || !sTripRowId) {
      return;
    }

    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oDataEntity.additionalhead = oGbThis.oDataEntity.additionalhead || {};
    const oExistingTripHead = oGbThis.oDataEntity.additionalhead.TripHead;
    if (
      sGbEntityRowId !== '-1' &&
      oExistingTripHead?.Code &&
      oExistingTripHead.Code !== '-1'
    ) {
      return;
    }

    oGbThis.oDataEntity.additionalhead.TripHead = {
      Code: sTripRowId,
      Text: oGbThis.tripNo || oGbThis.triptext || '',
    };
  }

  // onClickGoToAdditionlaChargeEntry(sEntityRowId: any) {
  //   let sRoutePath: string = "AdditionalEntry";
  //   oGbThis.oRouter.navigate([sRoutePath], {
  //     queryParams:
  //       { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
  //     queryParamsHandling: null
  //   }
  //   );
  // }
  onClickGoToAdditionlaChargeEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "AdditionalEntry";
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
  processadditionalchargesEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';
    const isEditMode = oGbThis.oDataEntity.additionalhead.RowId > -1;
    const isNewMode = oGbThis.oDataEntity.additionalhead.RowId == -1;
    if (!oGbThis.oDataEntity.additionalhead.IsLrEntryEditable) {
      lRetValue = true;
    } else {
      switch (sControlId) {
        case 'Date':
          lRetValue = true;
          break;

        default:
      }
    }
    return lRetValue;
  }





  onFilesSelectedmulti(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = Array.from(input.files);
    }
  }
  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;

    if (input.files && input.files.length > 0) {
      // ✅ keep only first selected file
      oGbThis.selectedFiles = [input.files[0]];
    }
  }

  async onUploadBulkPOD(): Promise<void> {
    if (!oGbThis.selectedFiles.length) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
      return;
    }

    oGbThis.handleFileUpload(oGbThis.selectedFiles, '');
  }
  isuploadSubmitting: boolean = false;


  async handleFileUpload(files: File[], rowData: any): Promise<void> {
    if (!files || !files.length) return;
    let lastExtension = '';   // ✅ declare outside

    oGbThis.isuploadSubmitting = true;

    try {
      const docNo = 'BULK_UPLOAD';
      const attachmentId = oGbThis.oDataEntity?.additionalhead?.Attachmentid;
      const UploadCount = oGbThis.oDataEntity?.additionalhead?.UploadImgCount;

      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Attachment ID not found.',
          'head'
        );
        return;
      }

      // ✅ Rename files
      const renamedFiles: File[] = files.map((file, index) => {
        // const extension = file.name.split('.').pop();
        const extension = file.name.split('.').pop() || '';
        lastExtension = extension
        const newName = `${attachmentId}_${UploadCount}.${extension}`;
        return new File([file], newName, {
          type: file.type,
          lastModified: file.lastModified
        });
      });
      oGbThis.oDataEntity.additionalhead.UploadImgCount = oGbThis.oDataEntity.additionalhead.UploadImgCount + 1;
      // ===============================
      // ✅ Attachment Detail Entry
      // ===============================
      // const attachmentRecord = JSON.parse(this.sAttachmentDetailEmpty);

      oGbThis.AttachmentDetailEmptyRecord.Attachmentid = oGbThis.oDataEntity?.additionalhead.Attachmentid;
      oGbThis.AttachmentDetailEmptyRecord.ImageName = `${attachmentId}_${UploadCount}`;
      oGbThis.AttachmentDetailEmptyRecord.ImageExtension = lastExtension;
      // oGbThis.AttachmentDetailEmptyRecord.LinkedDate = new Date();
      oGbThis.AttachmentDetailEmptyRecord.ParentRowId = -1;
      oGbThis.AttachmentDetailEmptyRecord.DataState.DBAction = 0; // INSERT

      oGbThis.oDataEntity.additionalChargesAttachment.push(oGbThis.AttachmentDetailEmptyRecord);
      oGbThis.AttachmentDetailEmptyRecord = JSON.parse(oGbThis.sAttachmentDetailEmpty);
      // ✅ Upload RENAMED files
      const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(
        renamedFiles,
        docNo
      );

      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
      } else {
        oGbThis.oComboDialogService
          .openInfoDialog('Save', 'Save Status', 'Document Uploaded Succesfully', ['ok'])
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              result.message,
              'head'
            );

            // reset
            oGbThis.selectedFiles = [];
            if (oGbThis.fileInputBulk) {
              oGbThis.fileInputBulk.nativeElement.value = '';
            }
          });
      }
    } catch (err) {
      console.error('Unexpected upload error:', err);
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Unexpected upload error',
        'head'
      );
    } finally {
      oGbThis.isuploadSubmitting = false;
    }
  }


  showPOD(rowData: string) {
    const docNumber = rowData;
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
      .then((result) => {
        if (!result.success) {
          // Show error from service
          ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewOtherimgComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          oGbThis.getList();
        });
      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
      });
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {
    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }
    oGbThis.deleteimg('', imgname);
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index, oGbThis.oDataEntity.additionalChargesAttachment
    );
  }

  deleteimg(docNumber: string, fileName: string): void {
    docNumber = 'BULK_UPLOAD'
    if (!docNumber || !fileName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Invalid document or file name',
        'head'
      );
      return;
    }

    // Optional confirm
    if (!confirm(`Are you sure you want to delete ${fileName}?`)) {
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result) => {
      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
        return;
      }

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        result.message,
        'head'
      );

      // 🔁 Refresh POD list after delete
      // this.showPOD(docNumber);
    })
      .catch((error) => {
        console.error('Unexpected error in deleteimg:', error);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to delete file',
          'head'
        );
      });
  }



  calculateHeadAmount(): void {
    let total = 0;

    if (oGbThis.oDataEntity?.additionalDetail?.length) {
      oGbThis.oDataEntity.additionalDetail.forEach((item: any) => {
        if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(item)) {
          total += Number(item.DetailAmount) || 0;
        }
      });
    }

    oGbThis.oDataEntity.additionalhead.HeadAmount = total;

    // After updating head amount → recalc totals
    oGbThis.calculateTDSAndTotal();
  }


  processIsFinalEnableDisableDataMatrix(sControlId: string): boolean {
    const nIsDisable = Number(oGbThis.oDataEntity?.additionalhead?.IsDisable);
    // console.log('Disable flag:', nIsDisable);
    return nIsDisable === 1;
  }
  onModeChange(selectedCode: string) {
    oGbThis.oDataEntity.additionalhead.PaymentMode.Code = selectedCode;
    this.onApplistDropchange('BILL_RECEIPT_TYPES');

    const selectedMode = (
      this.oDataEntity?.additionalhead?.PaymentMode?.Text || ''
    ).toString().trim().toUpperCase();
    const lDisableBankFields = selectedMode === 'CASH' || selectedMode === 'CREDIT';

    if (lDisableBankFields) {
      this.oDataEntity.additionalhead.TransactionDate = null;
      this.oDataEntity.additionalhead.Transactionref = '';
      this.oDataEntity.additionalhead.BankName = { Code: '-1', Text: '' };
      oGbThis.oComboDialogService.clearComboTexts('BankName');
    }

    setTimeout(() => oGbThis.syncPaymentModeDependentControls(), 0);
  }

  syncPaymentModeDependentControls(): void {
    const lDisableBankFields = oGbThis.isCashOrCreditPaymentMode();
    oGbThis.oComboDialogService.enableOrDisableComboInputs(
      'BankName',
      !lDisableBankFields
    );
  }

  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    if (oGbThis.isCashOrCreditPaymentMode()) {
      switch (sControlId) {
        case 'BankName':
        case 'Transactionref':
        case 'TransactionDate':
          lRetValue = true;
          break;
        default:
          lRetValue = false;
          break;
      }
    }
    return lRetValue;
  }

  private isCashOrCreditPaymentMode(): boolean {
    const receiptTypeText = (
      oGbThis.oDataEntity?.additionalhead?.PaymentMode?.Text || ''
    ).toString().trim().toUpperCase();

    return receiptTypeText === 'CASH' || receiptTypeText === 'CREDIT';
  }


  onAddToBillChange(): void {
    if (!this.oAdditionalchargeDetailEmptyRecord.AddtoBill) {

      // Clear Remark
      this.oAdditionalchargeDetailEmptyRecord.Addtocustbill = '';

      // ✅ Reset full CN object (IMPORTANT)
      this.oAdditionalchargeDetailEmptyRecord.CN = { Text: '' };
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
