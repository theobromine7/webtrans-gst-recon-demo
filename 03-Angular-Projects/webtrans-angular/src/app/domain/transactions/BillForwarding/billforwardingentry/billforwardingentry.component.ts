import { Component, ElementRef, Input, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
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
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';

let ManageMsgPanel: any = {};
let cloned: boolean;
let oGbThis: any;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-billforwardingentry',
  templateUrl: './billforwardingentry.component.html',
  styleUrls: ['./billforwardingentry.component.css']
})
export class BillforwardingentryComponent implements OnInit {
  @ViewChildren('ChallenNo,Sender,Receiver,BillToBranch,BillFromBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  lPageDataLoaded: Promise<boolean>;
  sUxMsg: any;
  isSubmitting: any;
  oDataEntity: any;
  oClonedDataEntity: any

  entityRowId: string = null;
  legacySessionId: any = null;
  sDetailEmptyRecord: any;
  nComboSetupStage: number = 0;
  billforwardeddetailemptyrecord: any;
  lIsRecordLocked: boolean = false;
  oAppDataLists: any = {};
  
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private cd: ChangeDetectorRef
  ) { }
  ngOnInit(): void {
    oGbThis = this;

    console.log('sessiondata', oGbThis.oLogisticSessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getEntryPageData();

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

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DOCUMENT_SENT':
        const DOCUMENT_SENT = oGbThis.oAppDataLists.DOCUMENT_SENT.find(
          (option) => option.Code === oGbThis.oDataEntity.BillForwardedHead?.TransportMode.Code
        );
        if (DOCUMENT_SENT) {
          oGbThis.oDataEntity.BillForwardedHead.TransportMode.Text = DOCUMENT_SENT.Text;
        }
        console.log('Transport Mode', oGbThis.oDataEntity.BillForwardedHead?.TransportMode.Code, oGbThis.oDataEntity.BillForwardedHead.TransportMode.Text);
        break;

      default:
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.BillForwardedHead)) {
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
      case 'SelectChallenNo': case 'SelectChallenNoCombo':
        if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectChallenNoCombo')) {
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        }

        oSearchDataSpec.CustomSearchParms = oSearchDataSpec.CustomSearchParms || {};


        oSearchDataSpec.CustomSearchParms['LoginBranch'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        const selectedIds = oGbThis.getSelectedChallenIds();
        oSearchDataSpec.CustomSearchParms['ExcludeChallen'] = selectedIds;
        console.log('LoginBranch:', oGbThis.oLogisticSessionData.LoginBranch.Code);
        break;
      case 'SelectSender':
        break;
      case 'SelectReceiver':
        break;
      case 'SelectBillFromBr':
        oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        console.log(oGbThis.oLogisticSessionData.LoginUser.Code, 'login user')
        break;
      case 'SelectBillToBr':
        oSearchDataSpec.CustomSearchParms['LoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        console.log(oGbThis.oLogisticSessionData.LoginUser.Code, 'login user')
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
    let selectedDates: string[] = [];

    aSelectedRecords.forEach(oSelectedRecord => {
      selectedDates.push(oSelectedRecord.LrCreatedDate);
    });

    console.log(selectedDates);

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    // console.log(this.podforwardeddetailemptyrecord,"yo");
    switch (sSearchDataConfigId) {
      case 'SelectChallenNo': case 'SelectChallenNoCombo':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        aSelectedRecords.forEach(oSelectedRecord => {

          oGbThis.billforwardeddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
          oGbThis.billforwardeddetailemptyrecord.RowId = UtilityService.getRandomRowId();

          oGbThis.billforwardeddetailemptyrecord.BillToChallenHeadSales.Code = oSelectedRecord.Code;
          oGbThis.billforwardeddetailemptyrecord.BillToChallenHeadSales.Text = oSelectedRecord.Text;

          oGbThis.billforwardeddetailemptyrecord.InvoiceDate = oSelectedRecord.InvoiceDate;

          oGbThis.billforwardeddetailemptyrecord.BillingParty.Code = oSelectedRecord.BillingParty_Code;
          oGbThis.billforwardeddetailemptyrecord.BillingParty.Text = oSelectedRecord.BillingParty_Text;

          oGbThis.billforwardeddetailemptyrecord.InvoiceValue = oSelectedRecord.InvoiceValue;

          oGbThis.billforwardeddetailemptyrecord.LrCreatedDate = oSelectedRecord.LrCreatedDate;

          oGbThis.addDetail();
          sComboTargetId = 'ChallenNo';
        })

        break;
      case 'SelectSender':
        oGbThis.oDataEntity.BillForwardedHead.SenderContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.SenderContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDataEntity.BillForwardedHead.ReceiverContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.ReceiverContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;
      case 'SelectBillFromBr':
        oGbThis.oDataEntity.BillForwardedHead.BillFromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.BillFromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillFromBranch';
        break;
      case 'SelectBillToBr':
        oGbThis.oDataEntity.BillForwardedHead.BillToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.BillToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillToBranch';
        break;


      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }


  }
  getSelectedChallenIds(): string {
    let ids: string[] = [];

    oGbThis.oDataEntity.BillForwardedDetails
      .filter(d => d?.BillToChallenHeadSales?.Code)
      .forEach(d => {
        ids.push(d.BillToChallenHeadSales.Code);
      });

    return ids.join(',');
  }
  refreshSelectedLrRowIds(): void {
    const ids: string[] = [];

    for (let i = 0; i < oGbThis.oDataEntity.BillForwardedDetail.length; i++) {
      const row = oGbThis.oDataEntity.BillForwardedDetail[i];

      if (
        row &&
        row.BillToChallenHeadSales &&
        row.BillToChallenHeadSales.Code
      ) {
        ids.push(row.BillToChallenHeadSales.Code.toString());
      }
    }

    oGbThis.selectedLrRowIds = ids.join(',');
    console.log('selectedLrRowIds updated:', oGbThis.selectedLrRowIds);
  }

  onSubmitForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    const invalidField = oGbThis.ManagePreSaveValidation();
    if (invalidField !== "") {
      console.log(invalidField);
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      oGbThis.isSubmitting = false;
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);


    let oDataInPackets: any = { DataEntity: sUserEntryEntityGraph }

    let sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_BILLFWD', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          console.log(statusMessage, "let's see");
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          let sRoutePath: string = "BillForwardingentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];

              } else
                if (sGbEntityRowId === '-1') {
                  oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                    oGbThis.oRouter.navigate(
                      [sRoutePath], {
                      queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
                    }
                    );
                  });
                }
                else {
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null });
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
  //   onClickGoToNewEntry(sEntityRowId: any) {
  //   // let sRoutePath: string = "/App/lhs-entry";   
  //   let sRoutePath: string = "";
  //   // let sRoutePath: string = "PreCntrEntry";
  //   this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //     this.oRouter.navigate(
  //       [sRoutePath], {
  //       queryParams:
  //         { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
  //       queryParamsHandling: null
  //     }

  //     );
  //   });
  // }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "BillForwardingentry";
    // Navigate to a temporary route, then back to the original route
    oGbThis.oRouter.navigateByUrl('/', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    });
  }
  onClickBackToBillForwardingList(oEvent: any) {
    let sRoutePath: string = "BillForwardinglist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );

  }


  editingindex: number;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  addDetail() {



    if (oGbThis.editingindex == null) {

      console.log(oGbThis.billforwardeddetailemptyrecord, 'ooo');
      if (oGbThis.billforwardeddetailemptyrecord.BillToChallenHeadSales.Code != -1)
        oGbThis.oDataEntity.BillForwardedDetails.push({ ...oGbThis.billforwardeddetailemptyrecord });

    }

    else
      oGbThis.oDataEntity.BillForwardedDetails[oGbThis.editingindex] = { ...oGbThis.billforwardeddetailemptyrecord };
    console.log(JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord)), "yo");
    oGbThis.billforwardeddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
    oGbThis.oComboDialogService.clearComboTexts('ChallenNo');

    this.editingindex = null;

  }
  editDetail(rec: any, index: number) {
    this.editingindex = index;
    oGbThis.billforwardeddetailemptyrecord = { ...rec };
    console.log(oGbThis.billforwardeddetailemptyrecord, "yo inside edit");
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.billforwardeddetailemptyrecord, 'BillToChallenHeadSales,SenderContact,ReceiverContact', 'ChallenNo,Sender,Receiver');

  }
  removeDetail(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.BillForwardedDetails)

  }
  onCheckboxChange(event: Event): void {
    const isChecked = (event.target as HTMLInputElement).checked;
    this.oDataEntity.BillForwardedHead.Forwarded = isChecked ? 1 : 0;
  }

  ManagePreSaveValidation(): string {

    let msg = "";

    const head = oGbThis.oDataEntity.BillForwardedHead;

    // --- Required Checks ---

    if (!head.StartDate) {
      msg += "\n● Forwarded Date is required.";
    }

    if (!head.BillFromBranch || !head.BillFromBranch.Text) {
      msg += "\n● Bill From Branch must be selected.";
    }

    if (!head.BillToBranch || !head.BillToBranch.Text) {
      msg += "\n● Bill To Branch must be selected.";
    }
    if (head.BillToBranch.Text == head.BillFromBranch.Text) {

      if (head.BillToBranch.Text != null)
        msg += "\n● Bill To and From Branch cannot be same.";
    }

    // --- Validate LR child entries ---
    if (
      !oGbThis.oDataEntity.BillForwardedDetails ||
      oGbThis.oDataEntity.BillForwardedDetails.length === 0
    ) {
      msg += "\n● At least one Challen entry is required.";
    }
    else {
      // loop through entries
      oGbThis.oDataEntity.BillForwardedDetails.forEach((detail, i) => {

        if (!detail.BillToChallenHeadSales || !detail.BillToChallenHeadSales.Text) {
          msg += `\n● Challen No missing in entry #${i + 1}.`;
        }

        // other checks as required...
      });
    }
    // ✅ STEP: Validate Forwarded Date > Max Challan Date

    let maxDate: Date | null = null;

    oGbThis.oDataEntity.BillForwardedDetails.forEach((detail) => {
      if (detail.LrCreatedDate) {

        // convert dd-mm-yyyy → Date
        const parts = detail.LrCreatedDate.split('-');
        const challanDate = new Date(+parts[2], +parts[1] - 1, +parts[0]);

        if (!maxDate || challanDate > maxDate) {
          maxDate = challanDate;
        }
      }
    });

    if (maxDate && head.StartDate) {
      const forwardedDate = new Date(head.StartDate);

      if (forwardedDate <= maxDate) {
        msg += `\n● Forwarded Date must be greater than  Challen Date (${maxDate.toLocaleDateString('en-GB')}).`;
      }
    }
    return msg.trim();
  }



  // --- CLONE BUTTON HANDLER ---

  // --- ENTRY PAGE DATA FETCHER ---

  formatDateForInput(dateValue: any): string {
    if (!dateValue) return null;

    const date = new Date(dateValue);

    const year = date.getFullYear();
    const month = ('0' + (date.getMonth() + 1)).slice(-2);
    const day = ('0' + date.getDate()).slice(-2);

    return `${year}-${month}-${day}`;
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false;
    console.log('getTollTaxDetailEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DOCUMENT_SENT",
      "EntityRowId": sGbEntityRowId
    };

    console.log("getEntryPageData called with", sGbEntityRowId, typeof sGbEntityRowId);

    //  Prepare API input packet
    // const oDataInPackets = {
    //   AppVariableNames: "",
    //   AppListRefNames: "",
    //   EntityRowId: sGbEntityRowId,
    //   iLoginUserRowId: oGbThis.oLogisticSessionData.LoginUser?.Code || 0,

    // };


    // 🧠 If we're in 'clone' mode, set up environment


    // 🌐 Fetch base entry page data (dropdowns, templates, etc.)
    oGbThis.oRestApiService.getPostApiResponse(
      "LGT_BILLFWD",
      "getEntryPageData",
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        // --- API RESPONSE HANDLER ---
        console.log("Fetched data:", oApiResponse);

        // Parse common structures
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

        const head = oGbThis.oDataEntity.BillForwardedHead;

        oGbThis.lIsRecordLocked =
          head?.Forwarded == 1 || head?.Forwarded == true;

        const sDetailRecord =
          oApiResponse?.DataOutPackets?.["BillForwardedDetailEmptyRecord"];

        if (sDetailRecord) {
          oGbThis.sDetailEmptyRecord = JSON.parse(sDetailRecord);

          oGbThis.billforwardeddetailemptyrecord =
            JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
        }
        else {
          console.error('BillForwardedDetailEmptyRecord not found');

          oGbThis.sDetailEmptyRecord = {
            BillToChallenHeadSales: {
              Code: -1,
              Text: ''
            },
            Remarks: ''
          };

          oGbThis.billforwardeddetailemptyrecord =
            JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
        }
        oGbThis.BillForwardedDetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

        console.log(oGbThis.BillForwardedDetailEmptyRecord)

        // after data fetch
        oGbThis.originalForwarded = !!oGbThis.oDataEntity?.BillForwardedHead?.Forwarded;


        if (oGbThis.oDataEntity.BillForwardedHead?.StartDate) {
          oGbThis.oDataEntity.BillForwardedHead.StartDate =
            oGbThis.oDataEntity.BillForwardedHead.StartDate.split('T')[0];
        }


        if (sGbEntityRowId !== '-1') {

          if (head.StartDate) {
            head.StartDate = oGbThis.formatDateForInput(head.StartDate);
          }

          if (head.ReceivedEntryDate) {
            head.ReceivedEntryDate = oGbThis.formatDateForInput(head.ReceivedEntryDate);
          }

        } else {

          head.StartDate = null;
          head.ReceivedEntryDate = null;
        }
        // oGbThis.oDataEntity.BillForwardedHead.CreatedBranch.text = oGbThis.oLogisticSessionData.LoginBranch.code;
        // oGbThis.oDataEntity.BillForwardedHead.CreatedBranch.text = oGbThis.oLogisticSessionData.LoginBranch.code;
        console.log(oGbThis.oDataEntity.BillForwardedHead.StartDate);
        console.log(oGbThis.oDataEntity.BillForwardedHead.ReceivedEntryDate);

        // Parse empty record for details
        // oGbThis.sDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["BillForwardedDetailEmptyRecord"]);
        // oGbThis.billforwardeddetailemptyrecord = JSON.parse(
        //   JSON.stringify(oGbThis.sDetailEmptyRecord)
        // );

        //  Mark page as loaded
        oGbThis.lPageDataLoaded = Promise.resolve(true);

        //  Optional: handle user messages or create/update state
        // let lIsNewEntity = false;
        // if (sGbEntityRowId === "-1") {
        //   oGbThis.oDataEntity.BillForwardedHead.BillFwdNumber =
        //     Math.floor(Math.random() * 1_000_000_000) + 1;

        //   lIsNewEntity = true;

        // }

      }
    );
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

