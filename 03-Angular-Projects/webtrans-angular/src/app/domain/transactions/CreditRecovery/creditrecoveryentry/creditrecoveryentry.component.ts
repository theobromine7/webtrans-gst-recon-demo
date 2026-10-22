//import { Component, OnInit } from '@angular/core';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';

import { ObjectReference, LogisticSessionData, MsgType, EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';
import { event } from 'jquery';
import { HttpClient } from '@angular/common/http';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
//import { UxMsgService } from 'src/app/framework/core/uxmsg.service/';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
let sGbComponentId = 'LGT_DRS';   // Drs Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId:string = '';
let sGbEntityRowId: string = '';


let ManageDrsTypeState: any = {};
let ManageDrsGcDataActions: any = {};
let ManageDrsSummary: any = {};
let ManageDrsClientValidations: any = {};
let oGbDrsEnableDisableDataMatrix: any = {};
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-creditrecoveryentry',
  templateUrl: './creditrecoveryentry.component.html',
  styleUrls: ['./creditrecoveryentry.component.css']
})
export class CreditrecoveryentryComponent implements OnInit {

  transformedData: any[] = [];
  oPendingList: any[] = [{}];
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  FMdate: any = '';
  Submissiondate: any = '';
  Remark: any = '';
  FMinvoiceno: any = '';
  Location_Text: string = '';
  Currentdatetime: string = '';

  Location_Code: number = 0;
  MovementType = { "Code": "-1", "Text": "" };
  TransportMode = { "Code": "-1", "Text": "" };
  ServiceType = { "Code": "-1", "Text": "" };
  TarrifType = { "Code": "-1", "Text": "" };
  BillingType = { "Code": "-1", "Text": "" };
  // ProvisionMonth = { "Code": "-1", "Text": "" };
  ProvisionYear = { "Code": "-1", "Text": "" };
  Vehicle_Text: string = '';
  Vehicle_Code: number = 0;
  LhsNo: string = '';
  LrNo: string = '';
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  message: string | null = null;
  searchTerm: string = '';
  //sGbLegacySessionId: string = '';
  sRouteSearchText: string = '';
  nNoOfRoutesLoaded: number = 0;
  oFbtList: any[] = [];
  searchText: string = '';
  sGbEntityRowId: string = '';
  sDebugInfo: string = '';
  nComboSetupStage = 0;
  lIsProcessEnterKey: boolean = true;
  public tableHeaders: string[] = [];
  public tableHeaders2: string[] = [];
  tblheader: string[] = [];
  totalAmount: number = 0;
  totalAmounts: number = 0;
  advnceamount: number = 0;
  groupedInvoices: any[] = [];
  transformedDetails: any[] = []
  constructor(
    private http: HttpClient,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oUxMsgService: UxMsgService,
    
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData, private sanitizer: DomSanitizer,
    private oLocalStorageService: LocalStorageService
  ) { }


  tableData = [
    {
      row_id: '',
      isSelected: false,
    },

  ];

  selectedRows: any[] = [];


  oData: any[] = [{}];
  @ViewChildren('Transporter,Location,Buisness,Vehicle,AssignPerson2Contact,btnselectchallenfordetail', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', {read: ElementRef}) menuElement: QueryList<ElementRef>;
  sticky: boolean = false;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  toDate: string = '';
  chargeHeadKeys: any = [];
  chargeAmountHeadKeys: any = [];
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  DetailEmptyRecord: any;
  sDetailEmpty: any = {};
  totalChargesAmount: number = 0;
  balanceAmount: number = 0;
  advanceAmount: number = 0;
  ngOnInit(): void {
    oGbThis = this;
    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);

    // Format as 'yyyy-MM-dd'
    const formatDate = (date: Date): string => {
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0'); // months are 0-indexed
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    };

    this.toDate = formatDate(today);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.getEntryPageData();
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    // oGbThis.calculateTotalCharges();
    // oGbThis.calculateBalanceAmount();
    // oGbThis.calculateAdvanceAmount();

  }
  ngAfterViewInit(): void {



  }


  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_CREDIT_RECOVERY_PRINT_URL",
      "AppListRefNames": "BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId || "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_CREDITRECOVERY', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      console.log("SD", oGbThis.oLogisticSessionData);
      //oGbThis.chargeHeadKeys=[];

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("oAppDataLists", oGbThis.oAppDataLists);

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      oGbThis.sadvanceDetailEmpty = oApiResponse.DataOutPackets["AdvanceEmptyRecord"];
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
     
      if (sGbEntityRowId == '-1') {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new  entry', oGbThis);
        console.log("date",oGbThis.oDataEntity.creditRecoveryHead.CreateDate);
        const backendDate = new Date(oGbThis.oDataEntity.creditRecoveryHead.CreateDate);
        const local = new Date(backendDate.getTime() - backendDate.getTimezoneOffset() * 60000)
                         .toISOString()
                         .slice(0,16); // "yyyy-MM-ddTHH:mm"
      
        oGbThis.oDataEntity.creditRecoveryHead.RecoveryDate = local;      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Existing data loaded on page', oGbThis);

      }
    });
  }
calculateBalance(invoice: any) {
  const challen = invoice.ChallenAmount || 0;
  const rec = invoice.RecAmount || 0;

  if (rec > challen) {
    alert('Rec amount should be less than or equal to challen amount');

    
    invoice.RecAmount = 0;
    invoice.BalanceAmount = challen;

    return;
  }

  
  invoice.BalanceAmount = challen - rec;
}
  onClickGoToList(oEvent: any) {
    let sRoutePath: string = "CreditRecoveryList";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: sGbLegacySessionId },  queryParamsHandling :null}
    );
  
    
  }   
  onClickGoToNewEntry( sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "CreditRecoveryEntry";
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
  // onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
  //   // let sRoutePath: string = "/App/lhs-entry";   
  //   let sRoutePath: string = "/App/transporterinvoice";
  //   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //     oGbThis.oRouter.navigate(
  //       [sRoutePath], {
  //       queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
  //     }

  //     );
  //   });
  // }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
    comboDialogSetupDoneCallBack(): void {
      let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';
  
      oGbThis.nComboSetupStage = 2;
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.creditRecoveryHead)) {
        sLoadMsg = "Please enter data to create new  entry";
      } 
       else 
        {
        sLoadMsg = "Selected  entry loaded as open, data can be modified and saved";
      }
      oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
    }


  onSearchFBCEntries(oEvent: any) {
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'selectchallenfordetail':
        oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;

      oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds(); 
        break;
      //case 'SelectLhsToTransportInvoince':disablem
      case 'selectAssignToPerson':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;

        // oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds(); 
        break;

    }
    return oSearchDataSpec;
  }
  // processGdmEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = null, 
  //   //oSpecification: EnableDisableEntry = oGbGdmEnableDisableDataMatrix[sControlId],
  //     lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';
  
  //   if (oGbThis.oDataEntity.creditRecoveryHead.CreateDate === this.toDate || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text==="Admin") {
  //     lRetValue = false;
  //   }
  //   else {
  //     lRetValue = true;

  //   }
  //   return lRetValue;
  // }


  // Managepresavevalidation(): string {
  //   let msg = "";
  //   //const invoiceHead = oGbThis.oDataEntity.transInvoiceHead;
  //   // const invoiceDetails = oGbThis.oDataEntity.transInvoiceDetails;
  //   if (!oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact.Text || oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact.Code === '-1') {
  //     msg += "Please select Assignee. ";
  //   }

  //   return msg.trim();
  // }
  processGdmEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null;
  
    const createDate = new Date(oGbThis.oDataEntity.creditRecoveryHead.CreateDate);
    const createDateOnly = createDate.toISOString().split('T')[0]; // "2025-09-11"
  
    if (createDateOnly === this.toDate || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === "Admin") {
      lRetValue = false; 
    } else {
      lRetValue = true;  
    }
  
    return lRetValue;
  }
  
  Managepresavevalidation(): string {
    let msg = "";
  
    const creditRecoveryDetail = oGbThis.oDataEntity.creditRecoveryDetail;
  
    // Validate Assignee
    if (
      !oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact.Text ||
      oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact.Code === '-1'
    ) {
      msg += "Please select Assignee. ";
    }
  
    // Validate creditRecoveryDetail
    if (!creditRecoveryDetail || creditRecoveryDetail.length === 0) {
      msg += "Please add at least one challan in detail. ";
    } else {
      // Filter out records with DBAction = 3
      const validDetails = creditRecoveryDetail.filter(
        (d: any) => d.DataState && d.DataState.DBAction !== 3
      );
  
      if (validDetails.length === 0) {
        msg += "Please add at least one challan in detail. ";
      }
    }
  
    return msg.trim();
  }
  
  getExcludeRowIds(): string {
    let aTransportDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.creditRecoveryDetail),
      aTransportRowIds: string[] = [],
      sTransportRowIds: string = "";

    aTransportDetails.forEach(function (oDetails: any) {
      if (oDetails?.Callen2ChallenHeadSale?.Code) {
        aTransportRowIds.push(oDetails.Callen2ChallenHeadSale.Code);
      }
    });
    sTransportRowIds = aTransportRowIds.join();

    return sTransportRowIds;
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'selectAssignToPerson':
        oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact = oEmptyFk;
        sFieldName = 'AssignPerson2Contact';
        break;


      default:
    }


    return oPageFkFieldsKeys;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

      case 'selectAssignToPerson':
        oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.creditRecoveryHead.AssignPerson2Contact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AssignPerson2Contact';
        break;

      case 'selectchallenfordetail':
        aSelectedRecords.forEach(oSelectedRecord => {

          let oNewDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
          // oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

          oNewDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewDetailEmptyRecord.Callen2ChallenHeadSale.Code = oSelectedRecord.Code;
          oNewDetailEmptyRecord.Callen2ChallenHeadSale.Text = oSelectedRecord.Text;
          oNewDetailEmptyRecord.ChallenStatus = oSelectedRecord.ChallenStatus;
          oNewDetailEmptyRecord.ChallenAmount = oSelectedRecord.TotalAmount;
          oNewDetailEmptyRecord.BalanceAmount = oSelectedRecord.TotalAmount;
          //
          oNewDetailEmptyRecord.Customer = oSelectedRecord.Customer;
             oNewDetailEmptyRecord.LrNo.Code = oSelectedRecord.LRNumbersRowId;
          oNewDetailEmptyRecord.LrNo.Text = oSelectedRecord.LRNumbers;
          //LRNumbers
          oGbThis.oDataEntity.creditRecoveryDetail.push(oNewDetailEmptyRecord);
          console.log("Details", oGbThis.oDataEntity.creditRecoveryDetail);
        });
        sComboTargetId = 'btnselectchallenfordetail';
        break;
    }
  }
  editIndex: number | null = null;

  onRemoveCreditrecoveryDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.creditRecoveryDetail);
      if (this.editIndex === index) {
        this.editIndex = -1;
      } else if (this.editIndex > index) {
        this.editIndex--;
      }
    }
  }
  gdmPrint(sGdmId: string): void {
   
    console.log(sGdmId, 'RecoveryId ');
    let sGdmPrintUrl: string = oGbThis.oAppVariables['LGT_CREDIT_RECOVERY_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    sGdmPrintUrl = sGdmPrintUrl.replace('{0}', oGbThis.oDataEntity.creditRecoveryHead.RecoveryId).replace('{1}', oSessionData.LoginUser.Code);
    sGdmPrintUrl = sGdmPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    oGbThis.addDebugInfo(sGdmPrintUrl);
    window.open(sGdmPrintUrl);
  }
      addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.creditRecoveryHead);

    console.log("Updated creditRecoveryHead:", oGbThis.oDataEntity.creditRecoveryHead);
    console.log("Final transInvoiceDetails:", oGbThis.oDataEntity.transInvoiceDetails); // Debugging log
    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    else if (confirm('Are you sure you want to Save Entry?')) {
      console.log("Post Data", oDataInPackets);
      oGbThis.oRestApiService.getPostApiResponse('LGT_CREDITRECOVERY', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          ManageMsgPanel.showScreenMessage('error', statusMessage, oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          // alert(statusMessage);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry( '-1');
              }
              else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);

                oGbThis.onClickGoToNewEntry(updatedrowid);
              }
            });
        }
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgModeAD = sMsgType;
      oGbThis.sUxMsgAD = sMsg;

    } else {
      oGbThis.sUxMsgMode = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }
  }
};
