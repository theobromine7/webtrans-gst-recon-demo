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
let oGbThis: any;
let sGbEntityRowId: string = '';
@Component({
  selector: 'app-billsubmissionentry',
  templateUrl: './billsubmissionentry.component.html',
  styleUrls: ['./billsubmissionentry.component.css']
})
export class BillsubmissionentryComponent implements OnInit {

  editingindex: number;
  addDetail() {



    if (this.editingindex == null) {

      console.log(oGbThis.billsubmissiondetailemptyrecord, 'ooo');
      oGbThis.oDataEntity.BillSubmissionDetails.push({ ...oGbThis.billsubmissiondetailemptyrecord });

    }

    else
      oGbThis.oDataEntity.BillSubmissionDetails[oGbThis.editingindex] = { ...oGbThis.billsubmissiondetailemptyrecord };
    console.log(JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord)), "yo");
    oGbThis.billsubmissiondetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
    oGbThis.oComboDialogService.clearComboTexts('ChallenNo');

    this.editingindex = null;

  }
  editDetail(rec: any, index: number) {
    this.editingindex = index;
    oGbThis.billsubmissiondetailemptyrecord = { ...rec };
    console.log(oGbThis.billsubmissiondetailemptyrecord, "yo inside edit");
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.billsubmissiondetailemptyrecord, 'BillToChallenHeadSales,SenderContact,ReceiverContact', 'ChallenNo,Sender,Receiver');

  }
  removeDetail(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.BillSubmissionDetails)

  }
  onCheckboxChange(event: Event): void {
    const isChecked = (event.target as HTMLInputElement).checked;
    this.oDataEntity.BillSubmissionHead.IsSubmitted = isChecked ? 1 : 0;
  }
  sUxMsg: any;
  isSubmitting: any;
  entityRowId: string;
  legacySessionId: any;
  oDataEntity: any;

  nComboSetupStage: number = 0;
  billsubmissiondetailemptyrecord: any;
  onSubmitForm(oEvent: any): void {
    // if (this.isSubmitting) {
    //   return;
    // }
    const invalidField = "";
    // if (invalidField !== "") {
    //   console.log(invalidField);
    //   ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
    //   this.isSubmitting = false;
    //   return;
    // }
    this.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_BILLSUB', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
        } else {
          console.log("datapass", oApiResponse)
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);


          this.oRouter.navigate(['BillSubmissionlist'], {
            queryParams: {
              LegacySessionId: oGbThis.sGbLegacySessionId,

              message: 'Successful addition!',
            },
            queryParamsHandling: 'merge',
          });
        }
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }
  onClickBackToBillSubmissionList($event: any) {
    throw new Error('Method not implemented.');
  }
  lPageDataLoaded: Promise<boolean>;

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

  @ViewChildren('ChallenNo,Sender,Receiver,BillParty', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  ngOnInit(): void {
    oGbThis = this;
    if (oGbThis.entityRowId != null && oGbThis.legacySessionId != null) {
      sGbEntityRowId = this.entityRowId;
      oGbThis.sGbLegacySessionId = this.legacySessionId;


      // Pre-fill tripId and vehicleNo for new entries
      //   if (!this.oDataEntity) this.oDataEntity = {};
      //   if (!this.oDataEntity.TripId2TripHead) {
      //     this.oDataEntity.TripId2TripHead = { Code: null, Text: '' };
      // }
      //   // Assuming you pass vehicleNo as Input to modaloData
      //   this.oDataEntity.TripId2TripHead.Code=this.tripid;
      //   this.oDataEntity.TripId2TripHead.Text=this.triptext;

      console.log('next target', sGbEntityRowId);
      oGbThis.getEntryPageData();
    }
    // Fallback: Read from query params if not coming from modal
    else {
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        sGbEntityRowId = params['EntityRowId'] || '-1';
        oGbThis.sGbLegacySessionId = params['LegacySessionId'] || '';

        // Pre-fill tripId if needed


        oGbThis.getEntryPageData();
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
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectChallenNo': case 'SelectChallenNoCombo':
        if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectChallenNoCombo')) {
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        }


        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectSender':
        break;
      case 'SelectReceiver':
        break;
      case 'SelectBillFromBr':
        break;
      case 'SelectBillToBr':
        break;
      case 'SelectPodParty':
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
    // console.log(this.podsubmissiondetailemptyrecord,"yo");
    switch (sSearchDataConfigId) {
      case 'SelectChallenNo': case 'SelectChallenNoCombo':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        aSelectedRecords.forEach(oSelectedRecord => {

          oGbThis.billsubmissiondetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
          oGbThis.billsubmissiondetailemptyrecord.RowId = UtilityService.getRandomRowId();

          oGbThis.billsubmissiondetailemptyrecord.BillToChallenHeadSales.Code = oSelectedRecord.Code;
          oGbThis.billsubmissiondetailemptyrecord.BillToChallenHeadSales.Text = oSelectedRecord.Text;
          oGbThis.addDetail();
          sComboTargetId = 'ChallenNo';
        })

        break;
      case 'SelectSender':
        oGbThis.oDataEntity.BillSubmissionHead.SubmittedSender.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillSubmissionHead.SubmittedReceiver.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDataEntity.BillSubmissionHead.SubmittedReceiver.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillSubmissionHead.SubmittedReceiver.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;
      case 'SelectBillFromBr':
        oGbThis.oDataEntity.BillSubmissionHead.BillFromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillsubmissionHead.BillFromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillFromBranch';
        break;
      case 'SelectBillToBr':
        oGbThis.oDataEntity.BillSubmissionHead.BillToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillSubmissionHead.BillFromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillToBranch';
        break;
      case 'SelectPodParty':
        oGbThis.oDataEntity.BillSubmissionHead.Party.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillSubmissionHead.Party.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillParty';
        break;


      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }


  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    console.log('getBillSubmissionEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);
    
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_BILLSUB', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log(oGbThis.oDataEntity, "test");


      oGbThis.sDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["BillSubmissionDetailEmptyRecord"]);
      oGbThis.billsubmissiondetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

      console.log(oGbThis.billsubmissiondetailemptyrecord)


      if (sGbEntityRowId == '-1') {

        // oGbThis.oDataEntity.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.CreateDate= oGbThis.Currentdatetime;







      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
        // oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;


      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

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


}
