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
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
let sGbComponentId = 'LGT_CREDIT';
let oGbThis: any = null;
let sGbEntityRowId: string = '';

interface ObjectReference {
  Code: string;
  Text: string;
}

interface LhsAdvanceModel {
  AdvanceIndexNo: number;
  lhsRowId: number;
  Amount: number;

  PayMode: ObjectReference;
  PayDate: any;

  PayableAtBranch: ObjectReference;

  ChequeOrTransactionId: string;
  ChequeOrTransactionDate: any;

  BankName: ObjectReference;

  Remark: string;
}
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-lhsadvanceentry',
  templateUrl: './lhsadvanceentry.component.html',
  styleUrls: ['./lhsadvanceentry.component.css']
})
export class LhsadvanceentryComponent implements OnInit {

  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,TouchingBranch,BalancePayableAtBranch,PayableAtBranch,btnSelectGdmListAvailableForLhs,BankName,DriverMaster', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }
  lPageDataLoaded: Promise<boolean>;

  columnDefs: ColDef[] = [];
  rowData: any[] = [];

  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 180
  };
  // columnDefs: ColDef[] = [];
  //   rowData: any[] = [];
  //   defaultColDef: ColDef = {
  //     floatingFilter: true,
  //     resizable: true,
  //     sortable: true,
  //     filter: true,
  //     minWidth: 295,
  //   };
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenCreditInvoiceList: boolean = true;
  sUmbrellaSearchText: string = '';
  oCreditInvoiceList: any[] = [{}];
  oAdvanceList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  lIsProcessEnterKey: boolean = true;
  nComboSetupStage: number = 0;
  nNoOfCreditInvoiceEntriedLoaded: number = 0;
  party: ObjectReference = { "Code": "-1", "Text": "" };
  mode: ObjectReference = { "Code": "-1", "Text": "" };
  fromDate: string = '';
  toDate: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsga: string = '';
  sUxMsgModea: string = '';
  showFreightEdit: boolean = false;

  NewFreight: number = 0;
  NewTotalAmount: number = 0;
  NewPendingAmount: number = 0;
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
    this.fromDate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
         sGbEntityRowId = params['EntityRowId'];
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.nGbEntityRowId = sGbEntityRowId
      oGbThis.sLhsSearchText=oGbThis.nGbEntityRowId;
     // oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getCreditEntryPageData();
     oGbThis.grtLhsNoafterSearch();
    oGbThis.getEmptyAdvance();
    console.log("LHS NO:",oGbThis.sLhsSearchText);
  }
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
  grtLhsNoafterSearch(lIsShowOpenList: boolean = true): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sContext = 'executesp';
    if (oGbThis.sLhsSearchText == '') {
      alert('Please Select Lhpv No First')
      oGbThis.onClickBackToLhsAdvanceViewList();
      return;
    }
    const oInputParms: any = {
      sUmbrellaSearchText: oGbThis.sLhsSearchText || '%',

      nLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
      nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_getLhsNo_Advance_entry',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    console.log('SP Params:', oInputParms);

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const data = oApiResponse?.oDataOutPackets?.Result1 || [];
  const result2 = oApiResponse?.oDataOutPackets?.Result2 || [];

        if (data.length > 0) {
          this.oSelectedLhs = data[0];
          // prefill current freight
          this.NewFreight = this.oSelectedLhs.FREIGHTAMOUNT || 0;

          // reset calculations
          this.NewTotalAmount = this.oSelectedLhs.TotalAmount || 0;
          this.NewPendingAmount = this.oSelectedLhs.PendingAmount || 0;
          ManageMsgPanel.showScreenMessage('info', 'Existing LHPV NO Data Loaded On Page  .', oGbThis);
this.oAdvanceList = result2;
        } else {
          this.oSelectedLhs = null;
          alert('No LHS Found');
        }

      }
    );
  }

  onModeChange(selectedCode: string) {


    // check text of selected mode
    const selectedMode = this.oAppDataLists.BILL_RECEIPT_TYPES.find(
      (x: any) => x.Code === selectedCode
    )?.Text;

    if (selectedMode) {
      // Clear cheque-related fields
      this.oAdvanceActiveFormData.PayMode.Text = selectedMode;
      this.oAdvanceActiveFormData.PayMode.Code = selectedCode;
      console.log(" this.oAdvanceActiveFormData.BankName", this.oAdvanceActiveFormData.BankName);

    }
  }
  closeModal() {
  this.showFreightEdit = false;
}
  onClickChangeFreight() {
    this.showFreightEdit = true;
    // if(this.showFreightEdit){
    //   this.showFreightEdit=false
    // }
    // else{
    //   this.showFreightEdit=true;
    // }
    

    // prefill current freight
    this.NewFreight = this.oSelectedLhs.FREIGHTAMOUNT || 0;

    // reset calculations
    this.NewTotalAmount = this.oSelectedLhs.TotalAmount || 0;
    this.NewPendingAmount = this.oSelectedLhs.PendingAmount || 0;
  }
  onFreightChange() {

    const existingFreight = this.oSelectedLhs.FREIGHTAMOUNT || 0;
    const existingTotal = this.oSelectedLhs.TotalAmount || 0;
    const existingPending = this.oSelectedLhs.PendingAmount || 0;

    // ✅ New Total Amount
    this.NewTotalAmount =
      (existingTotal - existingFreight) + (this.NewFreight || 0);

    // ✅ New Pending Amount
    this.NewPendingAmount =
      existingPending + (this.NewTotalAmount - existingTotal);
  }
  processPaymentModeEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    //const isFinal = oGbThis.oDataEntity?.paymentReceiptHead?.IsFinal;

    const receiptTypeText = oGbThis.oAdvanceActiveFormData.PayMode?.Text;
    const isCashOrCredit = receiptTypeText === 'Cash' || receiptTypeText === 'Credit';



    if (isCashOrCredit) {
      switch (sControlId) {
        case 'BankName':
        case 'ChequeOrTransactionId':
        case 'BankName':
        case 'BankName':
          lRetValue = true;
          break;
        default:
          lRetValue = false;
          break;
      }
    }


    if (sControlId === 'BankName') {
      oGbThis.oComboDialogService.enableOrDisableComboInputs(
        'BankName',
        !lRetValue
      );
    }
    if (sControlId === 'Party') {
      oGbThis.oComboDialogService.enableOrDisableComboInputs(
        'Party',
        !lRetValue   // true = enable , false = disable
      );
    }
    return lRetValue;
  }
  
  sLhsSearchText: string = '';

 
  oSelectedLhs: any = null;

  
  oAdvanceActiveFormData: LhsAdvanceModel = this.getEmptyAdvance();

 
  lhsAdvanceList: LhsAdvanceModel[] = [];

  nAdvanceIndex = 0;

 

  getEmptyAdvance(): LhsAdvanceModel {
  return {
    AdvanceIndexNo: -1,
    lhsRowId: -1,
    Amount: 0,

    PayMode: { Code: '-1', Text: '' },

    PayDate: { EntryValue: '' },

    PayableAtBranch: {
      Code: this.oLogisticSessionData.LoginBranch.Code,
      Text: this.oLogisticSessionData.LoginBranch.Text
    },

    ChequeOrTransactionId: '',

    ChequeOrTransactionDate: { EntryValue: '' },

    BankName: { Code: '-1', Text: '' },

    Remark: ''
  };
}


  onSearchLhs() {

    if (!this.sLhsSearchText) {
      alert('Enter LHS No');
      return;
    }

    const oInput = {
      sLhsNo: this.sLhsSearchText
    };

    const oData = {
      ProcedureName: 'lgt_sp_getLhsNo_Advance_entry',
      Parms: JSON.stringify(oInput)
    };

    this.oRestApiService.getPostApiResponse(
      'LGT_TOOLS',
      'executesp',
      oData,
      true,
      (res: any) => {

        const data = res?.oDataOutPackets?.Result1 || [];

        if (data.length > 0) {
          this.oSelectedLhs = data[0];   // 🔥 important
        } else {
          this.oSelectedLhs = null;
          alert('No LHS Found');
        }

      }
    );
  }



  onAddAdvance() {

    if (!this.oSelectedLhs) {
      ManageMsgPanel.showScreenMessage('error', 'Search LHS first.', oGbThis);
      return;
    }

    
    const invalidField = this.ManageAdvanceValidation();

    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      return;
    }
    ManageMsgPanel.showScreenMessage('info', 'Existing LHPV NO Data Loaded On Page  .', oGbThis);

    let obj = JSON.parse(JSON.stringify(this.oAdvanceActiveFormData));

    obj.AdvanceIndexNo = this.nAdvanceIndex++;
    obj.lhsRowId = this.oSelectedLhs.RowId;

    let mode = this.oAppDataLists.BILL_RECEIPT_TYPES
      .find((x: any) => x.Code == obj.PayMode.Code);

    if (mode) obj.PayMode.Text = mode.Text;

    this.lhsAdvanceList.push(obj);
    //   $("input[name='PayableAtBranch_input']").val('');
    // $("input[name='PayableAtBranch_input']")
    //   .parent()
    //   .find(".k-clear-value")
    //   .addClass('k-hidden');

       $("input[name='BankName_input']").val('');
    $("input[name='BankName_input']")
      .parent()
      .find(".k-clear-value")
      .addClass('k-hidden');

    this.oAdvanceActiveFormData = this.getEmptyAdvance();
 this.oAdvanceActiveFormData.PayableAtBranch.Code = this.oLogisticSessionData.LoginBranch.Code;
 this.oAdvanceActiveFormData.PayableAtBranch.Text = this.oLogisticSessionData.LoginBranch.Text;
 

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oAdvanceActiveFormData,  'PayableAtBranch', 'PayableAtBranch');
 
  }
  ManageAdvanceValidationForFreight(): string {

    if (this.lhsAdvanceList.length === 0 && this.NewFreight === this.oSelectedLhs.FREIGHTAMOUNT) {
      return 'No changes to save';
    }
    if (this.NewPendingAmount !== undefined && this.NewPendingAmount < 0) {
      const absPending = Math.abs(this.NewPendingAmount || 0);
      const newFreight = Number(this.NewFreight || 0);

      const requiredFreight = newFreight + absPending;

      return `Please Update Freight >= ${requiredFreight}`;
    }


    const existingAdvanceTotal = this.lhsAdvanceList
      .reduce((sum: number, x: any) => sum + (Number(x.Amount) || 0), 0);


    const currentAmount = Number(this.oAdvanceActiveFormData.Amount) || 0;

    const totalAdvanceAfterAdd = existingAdvanceTotal + currentAmount;

    const allowedTotal = Number(this.NewPendingAmount || 0);

    if (allowedTotal < existingAdvanceTotal) {
      return 'Advance amount cannot exceed New Pending Amount';
    }

    return '';
  }
  ManageAdvanceValidation(): string {

    if (!this.oAdvanceActiveFormData.Amount || this.oAdvanceActiveFormData.Amount <= 0) {
      return 'Amount must be greater than 0';
    }

    if (!this.oAdvanceActiveFormData.PayMode || this.oAdvanceActiveFormData.PayMode.Code === '-1') {
      return 'Mode of Payment is required';
    }

    if (!this.oAdvanceActiveFormData.PayableAtBranch || this.oAdvanceActiveFormData.PayableAtBranch.Code === '-1') {
      return 'Payable At Branch is required';
    }

    // ✅ Pay Date validation
    if (!this.oAdvanceActiveFormData.PayDate
      || !this.oAdvanceActiveFormData.PayDate.EntryValue) {
      return 'Pay Date is required';
    }
      const receiptMode = oGbThis.oAdvanceActiveFormData.PayMode.Text?.trim()?.toUpperCase();
     if (receiptMode === "CHEQUE" || receiptMode === "RTGS" || receiptMode === "NEFT" || receiptMode === "PHONE_PAY") 
 {

      if (
        !oGbThis.oAdvanceActiveFormData.BankName.Code ||
        oGbThis.oAdvanceActiveFormData.BankName.Code === '-1' ||
        oGbThis.oAdvanceActiveFormData.BankName.Code === ''
      ) {
       return 'Please Select Bank Ledger';

      }
    
      if (!oGbThis.oAdvanceActiveFormData.ChequeOrTransactionId || oGbThis.oAdvanceActiveFormData.ChequeOrTransactionId.trim() === '') {
               return 'Please Select Transaction ID'

      }
       if(!this.oAdvanceActiveFormData.ChequeOrTransactionDate
      || !this.oAdvanceActiveFormData.ChequeOrTransactionDate.EntryValue)
        {
        //msg += "Transaction Date,";
       return 'Please Select Transaction Date';

      }


    }

    return '';
  }

  onRemoveAdv(index: number) {
    this.lhsAdvanceList =
      this.lhsAdvanceList.filter(x => x.AdvanceIndexNo !== index);
  }

  formatHeaderName(key: string): string {
    return key.replace(/([A-Z])/g, ' $1').trim();
  }
  onSaveAdvance() {

    const invalidFieldf = this.ManageAdvanceValidationForFreight();

    if (invalidFieldf !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidFieldf}.`, oGbThis);
      return;
    }
    ManageMsgPanel.showScreenMessage('info', 'Existing LHPV NO Data Loaded On Page  .', oGbThis);

    const lhs = this.oSelectedLhs;

    let payload: any[] = [];

    if (this.lhsAdvanceList.length > 0) {

      payload = this.lhsAdvanceList.map(x => ({
        lhs_advance2lhs_head: x.lhsRowId,
        amount: x.Amount,
        pay_mode2app_list_elm: x.PayMode.Code,
        pay_date: x.PayDate.EntryValue,
        payable_at2branch: x.PayableAtBranch.Code,
        cheque_or_trans_id: x.ChequeOrTransactionId,
        cheque_or_trans_date: x.ChequeOrTransactionDate.EntryValue,
        bank_name2ledger: x.BankName.Code,
        remark: x.Remark,

      
        lhsrowid: lhs.RowId,
        existingfreight: lhs.FREIGHTAMOUNT || 0,
        newfreight: this.NewFreight || lhs.FREIGHTAMOUNT || 0,
        existingtotalamount: lhs.TotalAmount || 0,
        newtotalamount: this.NewTotalAmount || lhs.TotalAmount || 0,
        pendingamount: lhs.PendingAmount || 0,
        newpendingamount: this.NewPendingAmount || lhs.PendingAmount || 0,
        MainReferenceRowid: lhs.MainReferenceRowid || 0,
        advancerefid: lhs.AdvanceReferenceRowId || 0,
        advvoucherdetailrowid: lhs.AdvanceDetailRowId || 0,
        advvmasterrowid: lhs.AdvanceVmasterRowId || 0
      }));

    }

    else {

      payload.push({


        lhs_advance2lhs_head: lhs.RowId,
        amount: 0,
        pay_mode2app_list_elm: 0,
        pay_date: null,
        payable_at2branch: 0,
        cheque_or_trans_id: null,
        cheque_or_trans_date: null,
        bank_name2ledger: 0,
        remark: 'Freight Update Only',


        lhsrowid: lhs.RowId,
        existingfreight: lhs.FREIGHTAMOUNT || 0,
        newfreight: this.NewFreight || lhs.FREIGHTAMOUNT || 0,
        existingtotalamount: lhs.TotalAmount || 0,
        newtotalamount: this.NewTotalAmount || lhs.TotalAmount || 0,
        pendingamount: lhs.PendingAmount || 0,
        newpendingamount: this.NewPendingAmount || lhs.PendingAmount || 0,
        MainReferenceRowid: lhs.MainReferenceRowid || 0,
        advancerefid: lhs.AdvanceReferenceRowId || 0,
        advvoucherdetailrowid: lhs.AdvanceDetailRowId || 0,
        advvmasterrowid: lhs.AdvanceVmasterRowId || 0
      });

    }

    console.log('FINAL PAYLOAD Test Tejas:', payload);

    this.saveAdvanceToServer(payload);
  }


saveAdvanceToServer(payload: any[]) {

  const oInputParms: any = {
    AdvanceJson: JSON.stringify(payload),
    nLoginUser: this.oLogisticSessionData.LoginUser.Code,
    nLoginBranch: this.oLogisticSessionData.LoginBranch.Code
  };

  const oDataInPackets: any = {
    ProcedureName: 'lgt_sp_saveLhsAdvance_entry',
    Parms: JSON.stringify(oInputParms),
    SendSessionData: 'False'
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp_status',
    oDataInPackets,
    true,

    (res: any) => {

      console.log("SP Response:", res);

      // 🔥 ALWAYS show SP message ONLY
      ManageMsgPanel.showScreenMessage(
        res.Result === 1 ? 'success' : 'error',
        res.ErrorMsg,
        this
      );

    
      if (res.Result === 1) {
        this.lhsAdvanceList = [];
        // alert(`Existing LHPV NO ($sLhsSearchText) Advance Saved Succesfully `)
        // this.onClickBackToLhsFleetViewList();
    //     alert(`Existing LHPV No (${this.sLhsSearchText}) advance saved successfully.`);
    // this.onClickBackToLhsFleetViewList();
      oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', `Existing LHPV No (${this.sLhsSearchText}) advance saved successfully.`, ['ok'])
            .afterClosed().subscribe(() => {
             
                ManageMsgPanel.showScreenMessage('info', `Existing LHPV No: ${this.sLhsSearchText} Advance Entry saved Succesfully.`, oGbThis);

                this.onClickBackToLhsFleetViewList();
              
             
            });
      }
    },

    (error: any) => {

     
      ManageMsgPanel.showScreenMessage(
        'error',
        'Unable to connect to server',
        this
      );
    }
  );
}
  saveAdvanceToServer1(payload: any[]) {

    const sGbComponentId = 'LGT_TOOLS';
    const sContext = 'executesp';

    const oInputParms: any = {
      AdvanceJson: JSON.stringify(payload),
      nLoginUser: 1,
      nLoginBranch: this.oLogisticSessionData.LoginBranch.Code
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_saveLhsAdvance_entry',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };
    console.log("oDataInPackets", oDataInPackets);
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (res: any) => {
        alert('Saved Successfully');
        this.lhsAdvanceList = [];
      }
    );
  }
saveAdvanceToServer3(payload: any[]) {

  const oInputParms: any = {
    AdvanceJson: JSON.stringify(payload),
    nLoginUser: 1,
    nLoginBranch: this.oLogisticSessionData.LoginBranch.Code
  };

  const oDataInPackets: any = {
    ProcedureName: 'lgt_sp_saveLhsAdvance_entry',
    Parms: JSON.stringify(oInputParms),
    SendSessionData: 'False'
  };

  this.oRestApiService.getPostApiResponse(
    'LGT_TOOLS',
    'executesp_status',
    oDataInPackets,
    true,

    (res: any) => {
      console.log("Final Response:", res);

      if (res.Result === 1) {
        alert(res.ErrorMsg || 'Saved Successfully');
        this.lhsAdvanceList = [];
        oGbThis.onClickBackToLhsFleetViewList();

      } else {
        alert(res.ErrorMsg); 
         oGbThis.onClickBackToLhsFleetViewList();

      }
    },

    (error: any) => {
      alert('Server error occurred');
              oGbThis.onClickBackToLhsFleetViewList();

    }
  );
}
  saveAdvanceToServer2(payload: any[]) {

    const sGbComponentId = 'LGT_TOOLS';
    const sContext = 'executesp';

    const oInputParms: any = {
      AdvanceJson: JSON.stringify(payload),
      nLoginUser: 1,
      nLoginBranch: this.oLogisticSessionData.LoginBranch.Code
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_saveLhsAdvance_entry',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    console.log("oDataInPackets", oDataInPackets);

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,

      (res: any) => {
        console.log("SP Raw Response:", res);

        let result: any = null;

        // ✅ Correct path based on your API response
        if (
          res &&
          res.oDataOutPackets &&
          res.oDataOutPackets.Result1 &&
          res.oDataOutPackets.Result1.length > 0
        ) {
          result = res.oDataOutPackets.Result1[0];
        } else {
          alert('Unexpected response format from server');
          return;
        }

        console.log("Processed Result:", result);

        const status = result.Status;
        const message = result.Message || 'No message';

        if (status == 1) {
          // ✅ SUCCESS
          alert(message);
          this.lhsAdvanceList = [];

        } else {
          // ❌ ERROR (your case will come here)
          alert(message);
        }
      },
      (error: any) => {
        console.error("API Error:", error);
        alert('Server error occurred. Please try again.');
      }
    );
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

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
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    console.log("oSessionData", oSessionData)

    switch (oSearchDataSpec.ConfigId) {


      case 'SelectCreditInvoicePartyList':
        //oSearchDataSpec.UserSearchText =  oSearchDataSpec.UserSearchText + '%';    
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log(oSessionData.LoginBranch.Code);
        break;
      case 'SelectGdmToBranch': case 'SelectBranchForAdvance':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonBankName':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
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


      case 'SelectBranchForAdvance':
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.PayableAtBranch.Text = aSelectedRecords[0].Text;
        break;
      case 'SelectCommonBankName':
        oGbThis.oAdvanceActiveFormData.BankName.Code = aSelectedRecords[0].Code;
        oGbThis.oAdvanceActiveFormData.BankName.Text = aSelectedRecords[0].Text;
        break;

      case 'SelectGcListAvailableforCreditInvoice':

        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    oGbThis.addDebugInfo(sShowInDebug);
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectCreditInvoicePartyList':
        oGbThis.party = oEmptyFk;
        sFieldName = 'CustomerName';
        break

      default:
    }
    return oPageFkFieldsKeys;
  }

  onSearchCreditInvoiceEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.grtLhsNoafterSearch();
  }
  //
    onClickBackToLhsAdvanceViewList() {
    let sRoutePath: string = "LhsAdvanceList";
   
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
         { LegacySessionId: oGbThis.sGbLegacySessionId },
        queryParamsHandling: null
      }

      );
    });
  }
  onClickBackToLhsFleetViewList() {
   
    let sRoutePath: string = "LhsAdvance";
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: this.sLhsSearchText },
        queryParamsHandling: null
      }

      );
    });
  }
  getCreditEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "JWF_GST_STATE_COMPARE,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_INVOICE_PRINT_URL,LGT_LR_PAGE_URL",
      "AppListRefNames": "BILL_RECEIPT_TYPES,LR_BILLING_STATUS,TRANSPORT_MODE",
      "EntityRowId": '-1'
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      console.log("PrintPath", oGbThis.oAppVariables);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      //  if (!this.oSelectedLhs) {
          ManageMsgPanel.showScreenMessage('info', 'Existing LHPV NO Data Loaded On Page  .', oGbThis);

      // }
      oGbThis.processPaymentModeEnableDisableDataMatrix();

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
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