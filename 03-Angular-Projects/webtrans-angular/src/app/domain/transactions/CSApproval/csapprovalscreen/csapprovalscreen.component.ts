import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
let sGbLegacySessionId:string = '';

let sGbComponentId = 'LGT_TOOLS';   // Receipt Entry and View list both
let oGbThis: any = null;


@Component({
  selector: 'app-csapprovalscreen',
  templateUrl: './csapprovalscreen.component.html',
  styleUrls: ['./csapprovalscreen.component.css']
})
export class CsapprovalscreenComponent implements OnInit {

  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('Bank', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar

  ) { }
  Fromdate: any = '';
  Todate: any = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenReceiptList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfReceiptEntriedLoaded: number = 0;
  nComboSetupStage: number = 0;

  oReceiptList: any[] = [{}];
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oEditReceiptDetails: any = {
    RowId: -1,
    InvoiceNo: '',
    TotalAmount: 0,
    TDS: 0,
    Deduction: 0,
    DoorDeliveryAmount: 0,
    HamaliAmount: 0,
    TotalReceivedAmount: 0,
    ModeofReceiptCode: '-1',
    ModeofReceipt: '',
    ChequeTransactionNo: '',
    ChequeTransactionDate: '',
    BankLedgerCode: '-1',
    Bank: { Code: '-1', Text: '' }
  };
  recSearchText: string = '';
  lIsRevertingInvalidSelection: boolean = false;
  lCsApprovalEligibilityCheckInProgress: boolean = false;
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 300,
  };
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

    this.Todate = formatDate(today);
    this.Fromdate = formatDate(sevenDaysAgo);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
    sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getListData()
    oGbThis.getCsApprovalPageData();
  }

  onClickTab(oEvent: any) {
    let lReloadReceiptViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenReceiptViewList') && (!oGbThis.lIsShowOpenReceiptList)) {
      lReloadReceiptViewList = true;
    } else if ((oEvent.target.id !== 'OpenReceiptViewList') && (oGbThis.lIsShowOpenReceiptList)) {
      lReloadReceiptViewList = true;
    }

    oGbThis.lIsShowOpenReceiptList = (oEvent.target.id === 'OpenReceiptViewList') ? true : false;
    if (lReloadReceiptViewList) {
      oGbThis.oReceiptList = [];
      oGbThis.getListData();
    }
  }


  onSearchClick(): void {
    console.log("Search button clicked. Filtering data...");
    oGbThis.getListData();
  }
 
  onSearchInputChange() {
    oGbThis.getListData();

  }


  getListData(): void {
    let lReadyToCallApi = false, sContext = 'executesp',
      oInputParms: any = {
        FromDate: oGbThis.Fromdate ,
        ToDate: oGbThis.Todate,
        "sUmbrellaSearchText": `%${oGbThis.recSearchText}%`,
        // "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText + "%", 
        "lIsShowOpenCashMemoList": oGbThis.lIsShowOpenReceiptList.toString()
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getCashMemoList_For_Approve",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    console.log("oDataInPackets", oDataInPackets)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;
      const excludeFields = ['RowId', 'ModeofReceiptCode', 'BankLedgerCode'];
      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key)).map((key) => {

          const isDate = oGbThis.isDateColumn(key);
           //         // Make InvoiceNo clickable
           if (key === 'InvoiceNo') {
            return {
              headerName: oGbThis.formatHeaderName(key),
              field: key,
              pinned: 'left',
              width: 140,
              minWidth: 140,
              maxWidth: 170,
              cellRenderer: (params: any) => `<span style="color: blue; cursor: pointer;">${params.value}</span>`,
              onCellClicked: (params: any) => {
                oGbThis.onClickGoToCashInvEntry(params.data.RowId);
              }
            };
          }
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,

            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined,
          };
        });
  
      // oGbThis.columnDefs = [
      //   {
      //     headerName: '',
      //     field: 'isSelected',
      //     checkboxSelection: true,
      //     headerCheckboxSelection: true,
      //     headerCheckboxSelectionFilteredOnly: false
      //   ,  width: 20,
      //     minWidth: 20,
      //     pinned: 'left',
          
      //     sortable: false,
      //     filter: false
      //   },
      //   ...dynamicCols,
      // ];
      oGbThis.columnDefs = [];

// ✅ Add checkbox column only if condition is true
if (oGbThis.lIsShowOpenReceiptList) {
  oGbThis.columnDefs.push({
    headerName: '',
    field: 'isSelected',
    checkboxSelection: true,
    headerCheckboxSelection: true,
    headerCheckboxSelectionFilteredOnly: false,
    width: 48,
    minWidth: 48,
    maxWidth: 48,
    pinned: 'left',
    sortable: false,
    filter: false,
    suppressSizeToFit: true,
    cellClass: 'cs-action-cell'
  });

  oGbThis.columnDefs.push({
    headerName: '',
    field: 'EditReceipt',
    width: 48,
    minWidth: 48,
    maxWidth: 48,
    pinned: 'left',
    sortable: false,
    filter: false,
    suppressSizeToFit: true,
    cellClass: 'cs-action-cell',
    cellRenderer: () => '<i class="mdi mdi-pencil-box text-primary action-icon-table add-pointer" title="Edit receipt details"></i>',
    onCellClicked: (params: any) => {
      oGbThis.openReceiptEditModal(params.data);
    }
  });
}

// ✅ Add dynamic columns after checkbox column (if added)
oGbThis.columnDefs.push(...dynamicCols);

    
   
    
      
      // oGbThis.defaultColDef = {
      //   resizable: true,
      //   sortable: true,
      //   filter: true,
      //   flex: 1,
      // };
      
       

      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()
          ?.map(col => col.getColId())
          .filter(colId => !['isSelected', 'EditReceipt', 'InvoiceNo'].includes(colId)) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });



  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenReceiptList) {
      $('#OpenReceiptViewList').removeClass('add-pointer');
      $('#ClosedReceiptViewList').addClass('add-pointer');
    } else {
      $('#OpenReceiptViewList').addClass('add-pointer');
      $('#ClosedReceiptViewList').removeClass('add-pointer');
    }

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCommonBank':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['paymode'] = oGbThis.oEditReceiptDetails.ModeofReceiptCode;
        break;
      default:
        break;
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    if (aSelectedRecords.length < 1) {
      return;
    }

    switch (sSearchDataConfigId) {
      case 'SelectCommonBank':
        oGbThis.oEditReceiptDetails.BankLedgerCode = aSelectedRecords[0].Code;
        oGbThis.oEditReceiptDetails.Bank.Code = aSelectedRecords[0].Code;
        oGbThis.oEditReceiptDetails.Bank.Text = aSelectedRecords[0].Text;
        break;
      default:
        break;
    }
  }

  getCsApprovalPageData(): void {
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "BILL_RECEIPT_TYPES",
      "EntityRowId": "-1"
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_CashMemo', 'getCashEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
    });
  }
getReceiptModeOptionsForApproval(): any[] {
  return (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).filter((oOption: any) => {
    const sModeText = ((oOption.RefText || oOption.Text || '') as string).trim().toUpperCase();
    return sModeText !== 'CASH' && sModeText !== 'CREDIT';
  });
}

  openReceiptEditModal(oRowData: any): void {
    if (!oGbThis.lIsShowOpenReceiptList) {
      return;
    }

    oGbThis.oEditReceiptDetails = {
      RowId: oRowData.RowId,
      InvoiceNo: oRowData.InvoiceNo || '',
      TotalAmount: oGbThis.toReceiptNumber(oRowData.TotalAmount),
      TDS: oGbThis.toReceiptNumber(oRowData.TDS),
      Deduction: oGbThis.toReceiptNumber(oRowData.Deduction),
      DoorDeliveryAmount: oGbThis.toReceiptNumber(oRowData.DoorDeliveryAmount || oRowData.ddr_amount),
      HamaliAmount: oGbThis.toReceiptNumber(oRowData.HamaliAmount || oRowData.hamali_amount),
      TotalReceivedAmount: oGbThis.toReceiptNumber(oRowData.TotalReceivedAmount || oRowData.Total_Received_Amount),
      ModeofReceiptCode: (oRowData.ModeofReceiptCode || '-1').toString(),
      ModeofReceipt: oRowData.ModeofReceipt || '',
      ChequeTransactionNo: oRowData.ChequeTransactionNo || oRowData.TransactionId || oRowData.TransactionNo || '',
      ChequeTransactionDate: oGbThis.normalizeDateForInput(oRowData.ChequeTransactionDate || oRowData.TransactionDate),
      BankLedgerCode: (oRowData.BankLedgerCode || '-1').toString(),
      Bank: {
        Code: (oRowData.BankLedgerCode || '-1').toString(),
        Text: oRowData.BankLedger || ''
      }
      
    };
      oGbThis.calculateEditReceiptReceivedAmount();
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oEditReceiptDetails, 'Bank', 'Bank');

    ($('#CsApprovalReceiptEditModal') as any).modal('show');
  }

  toReceiptNumber(oValue: any): number {
    const nValue = Number(oValue?.toString().replace(/,/g, ''));
    return isNaN(nValue) ? 0 : nValue;
  }

  calculateEditReceiptReceivedAmount(): void {
    const nTotalAmount = oGbThis.toReceiptNumber(oGbThis.oEditReceiptDetails.TotalAmount);
    const nTds = oGbThis.toReceiptNumber(oGbThis.oEditReceiptDetails.TDS);
    const nDeduction = oGbThis.toReceiptNumber(oGbThis.oEditReceiptDetails.Deduction);
    oGbThis.oEditReceiptDetails.TDS = nTds;
    oGbThis.oEditReceiptDetails.Deduction = nDeduction;
    oGbThis.oEditReceiptDetails.TotalReceivedAmount = Number((nTotalAmount - (nTds + nDeduction)).toFixed(2));
  }

  onEditModeOfReceiptChange(selectedCode: string): void {
    const selectedObj = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).find(x => x.Code.toString() === selectedCode.toString());
    oGbThis.oEditReceiptDetails.ModeofReceipt = selectedObj ? selectedObj.Text : '';

    if (!oGbThis.isEditReceiptNonCash()) {
      oGbThis.oEditReceiptDetails.ChequeTransactionNo = '';
      oGbThis.oEditReceiptDetails.ChequeTransactionDate = '';
      oGbThis.oEditReceiptDetails.BankLedgerCode = '-1';
      oGbThis.oEditReceiptDetails.Bank = { Code: '-1', Text: '' };
      $("input[name='Bank_input']").val('');
      $("input[name='Bank_input']").parent().find(".k-clear-value").addClass('k-hidden');
    }
  }

  isEditReceiptNonCash(): boolean {
    const selectedObj = (oGbThis.oAppDataLists.BILL_RECEIPT_TYPES || []).find(x =>
      x.Code?.toString() === oGbThis.oEditReceiptDetails.ModeofReceiptCode?.toString()
    );
    const sModeText = ((selectedObj?.RefText || selectedObj?.Text || '') as string).toUpperCase();
    return sModeText !== 'CASH' && sModeText !== 'CREDIT';
  }

  saveReceiptDetails(): void {
    if (!oGbThis.oEditReceiptDetails.ModeofReceiptCode || oGbThis.oEditReceiptDetails.ModeofReceiptCode == '-1') {
      alert('Please select Mode of Receipt.');
      return;
    }

    if (oGbThis.isEditReceiptNonCash()) {
      if (!oGbThis.oEditReceiptDetails.BankLedgerCode || oGbThis.oEditReceiptDetails.BankLedgerCode == '-1') {
        alert('Please select Bank Ledger.');
        return;
      }
      if (!oGbThis.oEditReceiptDetails.ChequeTransactionDate) {
        alert('Please enter Cheque/Transaction Date.');
        return;
      }
      if (!oGbThis.oEditReceiptDetails.ChequeTransactionNo) {
        alert('Please enter Cheque/Transaction No.');
        return;
      }
    }

    oGbThis.calculateEditReceiptReceivedAmount();
    if (oGbThis.oEditReceiptDetails.TotalReceivedAmount < 0) {
      alert('TDS and Deduction should not be greater than Total Amount.');
      return;
    }

    let oUpdateParms = {
      RowId: oGbThis.oEditReceiptDetails.RowId.toString(),
      ModeofReceiptCode: oGbThis.oEditReceiptDetails.ModeofReceiptCode.toString(),
      ChequeTransactionNo: oGbThis.oEditReceiptDetails.ChequeTransactionNo || '',
      ChequeTransactionDate: oGbThis.oEditReceiptDetails.ChequeTransactionDate || '',
      BankLedgerCode: oGbThis.oEditReceiptDetails.BankLedgerCode || '-1',
      TDS: oGbThis.oEditReceiptDetails.TDS.toString(),
      Deduction: oGbThis.oEditReceiptDetails.Deduction.toString(),
      DoorDeliveryAmount: oGbThis.oEditReceiptDetails.DoorDeliveryAmount.toString(),
      HamaliAmount: oGbThis.oEditReceiptDetails.HamaliAmount.toString(),
      TotalReceivedAmount: oGbThis.oEditReceiptDetails.TotalReceivedAmount.toString()
    };

    let oDataInPackets: any = {
      "UpdateParms": JSON.stringify(oUpdateParms),
      "SendSessionData": "true"
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_CashMemo', 'updateCsApprovalReceiptDetails', oDataInPackets, true, function (oApiResponse: any) {
      if (oApiResponse.Result > 0) {
        let oUpdatedReceipt = JSON.parse(oApiResponse.DataOutPackets["UpdatedReceiptDetails"]);
        let oGridRow = oGbThis.rowData.find((x: any) => x.RowId == oUpdatedReceipt.RowId);
        if (oGridRow) {
          Object.assign(oGridRow, oUpdatedReceipt);
          oGridRow.TransactionId = oUpdatedReceipt.ChequeTransactionNo;
          oGridRow.TransactionDate = oUpdatedReceipt.ChequeTransactionDate;
          oGridRow.Total_Received_Amount = oUpdatedReceipt.TotalReceivedAmount;
          oGbThis.agGrid.api.applyTransaction({ update: [oGridRow] });
        }
        ($('#CsApprovalReceiptEditModal') as any).modal('hide');
        alert(oApiResponse.DataOutPackets.Message || 'Receipt details updated successfully.');
        oGbThis.getListData();
      } else {
        alert(oApiResponse.ErrorMsg || 'Error while updating receipt details.');
      }
    });
  }

  onClickNewEntry() {
    // let sRoutePath: string = "DrsEntryCommon";
    let sRoutePath: string ="CsApproval";

    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId},
        queryParamsHandling: null
      }

      );
    });
  }
  normalizeDateForInput(oValue: any): string {
    if (!oValue) {
      return '';
    }

    if (typeof oValue === 'string' && /^\d{4}-\d{2}-\d{2}/.test(oValue)) {
      return oValue.substring(0, 10);
    }

    if (typeof oValue === 'string' && /^\d{2}\/\d{2}\/\d{4}$/.test(oValue)) {
      const aDateParts = oValue.split('/');
      return `${aDateParts[2]}-${aDateParts[1]}-${aDateParts[0]}`;
    }

    const oDate = new Date(oValue);
    if (isNaN(oDate.getTime())) {
      return '';
    }
    return new Date(oDate.getTime() - oDate.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
  }

  
  Onsavepagerefresh() {
    let sRoutePath: string = "CsApproval";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
          queryParams:
            { LegacySessionId: sGbLegacySessionId },
          queryParamsHandling: null
        }
    
      );
    });
  }
  onClickGoToCashInvEntry1(sEntityRowId:any) {
    let sRoutePath: string = "CashMemoEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }

  onClickGoToCashInvEntry(sEntityRowId: any) {
  let sRoutePath: string = "CashMemoEntry";

  const url = this.oRouter.serializeUrl(
    this.oRouter.createUrlTree([sRoutePath], {
      queryParams: {
        LegacySessionId: sGbLegacySessionId,
        EntityRowId: sEntityRowId
      },
      queryParamsHandling: null
    })
  );

  window.open(this.toHostedAppUrl(url), '_blank', 'noopener,noreferrer');
}
toHostedAppUrl(serializedUrl: string): string {
  const normalizedUrl = serializedUrl.startsWith('/') ? serializedUrl : `/${serializedUrl}`;
  const appBaseMatch = window.location.pathname.match(/^(.*)\/App(?:\/|$)/i);
  const deploymentBase = appBaseMatch ? appBaseMatch[1] : '';

  if (deploymentBase && !normalizedUrl.toLowerCase().startsWith(`${deploymentBase.toLowerCase()}/`)) {
    return `${window.location.origin}${deploymentBase}${normalizedUrl}`;
  }

  return `${window.location.origin}${normalizedUrl}`;
}

  onCsApprovalSelectionChanged(): void {
    if (oGbThis.lIsRevertingInvalidSelection || !oGbThis.lIsShowOpenReceiptList) {
      return;
    }

    const selectedRowIds = oGbThis.agGrid.api.getSelectedRows().map((row: any) => Number(row.RowId));
    if (selectedRowIds.length > 0) {
      oGbThis.validateCsApprovalEligibility(selectedRowIds, () => { });
    }
  }

  validateCsApprovalEligibility(selectedRowIds: number[], onEligible: () => void): void {
    if (oGbThis.lCsApprovalEligibilityCheckInProgress) {
      return;
    }

    oGbThis.lCsApprovalEligibilityCheckInProgress = true;
    const oDataInPackets = {
      SelectedIds: JSON.stringify(selectedRowIds),
      SendSessionData: "true"
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_CashMemo', 'checkCsApprovalEligibility', oDataInPackets, true, (oApiResponse: any) => {
      oGbThis.lCsApprovalEligibilityCheckInProgress = false;
      const oDataOutPackets = oApiResponse.DataOutPackets || oApiResponse.oDataOutPackets || {};
      const invalidRowIds = JSON.parse(oDataOutPackets.InvalidRowIds || '[]').map((rowId: any) => Number(rowId));

      if (oApiResponse.Result > 0 && invalidRowIds.length === 0) {
        onEligible();
        return;
      }

      if (invalidRowIds.length > 0) {
        oGbThis.lIsRevertingInvalidSelection = true;
        oGbThis.agGrid.api.forEachNode((oNode: any) => {
          if (oNode.isSelected() && invalidRowIds.includes(Number(oNode.data?.RowId))) {
            oNode.setSelected(false);
          }
        });
        oGbThis.lIsRevertingInvalidSelection = false;

        alert(oDataOutPackets.Message || 'This CS has already been settled by Cash/Credit or changed in another session. It has been removed from approval. Please refresh the list.');
        oGbThis.getListData();
        return;
      }

      alert(oApiResponse.ErrorMsg || 'Unable to recheck the current CS settlement status. Please refresh the CS Approval list and try again.');
    });
  }

  onClickApprove(): void {
    const selectedRowIds = this.agGrid.api.getSelectedRows().map((row: any) => Number(row.RowId));
    if (!selectedRowIds.length) {
      alert("Please select at least one record to approve.");
      return;
    }

    // Recheck at the final action as well. The server repeats this check inside
    // the posting transaction, so another browser tab cannot post a stale CS.
    oGbThis.validateCsApprovalEligibility(selectedRowIds, () => {
      const oDataInPackets = {
        ProcedureName: "postsavecsapprove",
        SelectedIds: JSON.stringify(selectedRowIds),
        SendSessionData: "true"
      };

      oGbThis.oRestApiService.getPostApiResponse('LGT_CashMemo', 'postsavecsapprove', oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result > 0) {
          alert(oApiResponse.DataOutPackets.Message || "Records approved successfully.");
          oGbThis.Onsavepagerefresh();
        } else {
          alert(oApiResponse.ErrorMsg || "Approval was not completed. Please refresh the CS Approval list.");
          oGbThis.getListData();
        }
      });
    });
  }
  
  formatHeaderName(key: string): string {
    const oHeaderMap: any = {
      ModeofReceipt: 'Mode of Receipt',
      ChequeTransactionNo: 'Cheque/Transaction No.',
      ChequeTransactionDate: 'Cheque/Transaction Date',
      TransactionId: 'Cheque/Transaction No.',
      TransactionDate: 'Cheque/Transaction Date',
      BankLedger: 'Bank Ledger'
    };
    if (oHeaderMap[key]) {
      return oHeaderMap[key];
    }
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  handleExportList(): void {
    if (oGbThis.lIsShowOpenReceiptList) {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'Open Approve');
    }
    else{
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'Closed Approve');

    }
  }
}
