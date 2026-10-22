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
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
let sGbComponentId = 'LGT_CREDIT';
let oGbThis: any = null;

@Component({
  selector: 'app-credit-invoice-list',
  templateUrl: './CreditInvoiceList.component.html',
  styleUrls: ['./CreditInvoiceList.component.css']
})

export class CreditInvoiceListComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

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
  @ViewChildren('CustomerName', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenCreditInvoiceList: boolean = true;
  sUmbrellaSearchText: string = '';
  oCreditInvoiceList: any[] = [{}];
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
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getCreditEntryPageData();
    oGbThis.getCreditInvoiceListData();
  }

  // ngAfterViewChecked() {
  //   if (oGbThis.lIsShowOpenCreditInvoiceList) 
  //   {
  //       $('#OpenCreditInvoiceViewList').removeClass('add-pointer');
  //       $('#ClosedCreditInvoiceViewList').addClass('add-pointer');
  //   } 
  //   else {
  //       $('#OpenCreditInvoiceViewList').addClass('add-pointer');
  //       $('#ClosedCreditInvoiceViewList').removeClass('add-pointer');
  //   }        
  // }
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


      default:
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

      case 'SelectCreditInvoicePartyList':

        oGbThis.party.Code = aSelectedRecords[0].Code;
        oGbThis.party.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustomerName';
        break;
      case 'CustomerName':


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
  onClickTab(oEvent: any) {
    let lReloadCreditInvoiceViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenCreditInvoiceViewList') && (!oGbThis.lIsShowOpenCreditInvoiceList)) {
      lReloadCreditInvoiceViewList = true;
    } else if ((oEvent.target.id !== 'OpenCreditInvoiceViewList') && (oGbThis.lIsShowOpenCreditInvoiceList)) {
      lReloadCreditInvoiceViewList = true;
    }

    oGbThis.lIsShowOpenCreditInvoiceList = (oEvent.target.id === 'OpenCreditInvoiceViewList') ? true : false;
    if (lReloadCreditInvoiceViewList) {
      oGbThis.oCreditInvoiceList = [];
      oGbThis.getCreditInvoiceListData();
    }
  }

  onSearchCreditInvoiceEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getCreditInvoiceListData();
  }

  onClickGoToCreditInvoiceEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "CreditInvoiceEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }
  getCreditEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    //LGT_CASH_PRINT_URL
    let oDataInPackets: any = {
      "AppVariableNames": "JWF_GST_STATE_COMPARE,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_INVOICE_PRINT_URL,LGT_LR_PAGE_URL",
      "AppListRefNames": "LR_BILLING_STATUS,TRANSPORT_MODE",
      "EntityRowId": '-1'
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      console.log("PrintPath", oGbThis.oAppVariables);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oCreditInvoiceDataEntity = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDataEntity"]);
      oGbThis.oCreditInvoiceDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceDetailsEmptyRecord"]);
      oGbThis.oCreditInvoiceChargeDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceChargeDetailEmptyRecord"]);
      oGbThis.oLRDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LRDetailEmptyRecord"]);
      oGbThis.oAppLrDataLists = JSON.parse(oApiResponse.DataOutPackets["LRListDetailEmptyRecord"]);


      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  onClickPrintCreditInvoice(challanNo: string, docType: string): void {
    let sCreditInvoicePrintUrl: string = oGbThis.oAppVariables['LGT_INVOICE_PRINT_URL'];

    if (!docType) {
      docType = 'Credit_DOC'; // Default fallback
    }

    sCreditInvoicePrintUrl = sCreditInvoicePrintUrl
      .replace('{0}', challanNo)
      .replace('{1}', docType);

    oGbThis.addDebugInfo(sCreditInvoicePrintUrl);
    window.open(sCreditInvoicePrintUrl);
  }

  handleExportIndentList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.oCreditInvoiceList, 'Creditinvoince List');
  }
  getCreditInvoiceListData1(): void {
    let lReadyToCallApi = false, sContext = 'GetViewList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "TransportMode": oGbThis.mode.Code,
        "party": oGbThis.party.Code,
        "lIsShowOpenCreditInvoiceList": oGbThis.lIsShowOpenCreditInvoiceList.toString(),
        "fromDate": oGbThis.fromDate,  // make sure this is in yyyy-MM-dd format
        "toDate": oGbThis.toDate       // make sure this is in yyyy-MM-dd format
      },
      oDataInPackets: any = { "CreditInvoiceViewListSearchParms": JSON.stringify(oInputParms) };
    console.log("oInputParms", oInputParms)

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oCreditInvoiceList = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceList"]);
      console.log('oGbThis.oCreditInvoiceList:' + oGbThis.oCreditInvoiceList);
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfCreditInvoiceEntriedLoaded = oGbThis.oCreditInvoiceList.length;
      console.log('oGbThis.nNoOfCreditInvoiceEntriedLoaded:' + oGbThis.nNoOfCreditInvoiceEntriedLoaded);
    });

  }
  getCreditInvoiceListData(): void {

  let sContext = 'GetViewList',

    oInputParms: any = {
      "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
      "TransportMode": oGbThis.mode.Code,
      "party": oGbThis.party.Code,
      "lIsShowOpenCreditInvoiceList": oGbThis.lIsShowOpenCreditInvoiceList.toString(),
      "fromDate": oGbThis.fromDate,
      "toDate": oGbThis.toDate
    },

    oDataInPackets: any = {
      "CreditInvoiceViewListSearchParms": JSON.stringify(oInputParms)
    };

  oGbThis.oRestApiService.getPostApiResponse(
    sGbComponentId,
    sContext,
    oDataInPackets,
    true,
    function (oApiResponse: any) {

      const result = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceList"]) || [];
      oGbThis.oCreditInvoiceList = JSON.parse(oApiResponse.DataOutPackets["CreditInvoiceList"]);

      oGbThis.rowData = result;

      if (!result.length) return;

      const excludeFields = ['RowId','PrintPath'];

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key))
        .map(key => {

          const isDate = oGbThis.oRafaiOrmWrapper.isDateColumn(key);

          return {
            headerName: key.replace(/([a-z])([A-Z])/g, '$1 $2'),
            field: key,

            valueFormatter: isDate
              ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
              : undefined
          };

        });

      oGbThis.columnDefs = [

        {
          headerName: 'Action',
          field: 'action',
          pinned: 'left',
          width: 80,

          cellRenderer: () => `
              <span style="display:flex;gap:8px;cursor:pointer">
                <i class="mdi mdi-pencil text-primary" title="Edit"></i>
                <i class="mdi mdi-printer text-success" title="Print"></i>
              </span>
          `,

          onCellClicked: (params) => {

            const clicked = params.event.target;

            if (clicked.classList.contains('mdi-pencil')) {
              oGbThis.onClickGoToCreditInvoiceEntry(null, params.data.RowId);
            }

            if (clicked.classList.contains('mdi-printer')) {
              oGbThis.onClickPrintCreditInvoice(
                params.data.InvoiceNo,
                params.data.PrintPath
              );
            }

          },

          sortable: false,
          filter: false
        },

        ...dynamicCols

      ];

      setTimeout(() => {
        const allCols =
          oGbThis.agGrid.columnApi
            .getAllColumns()
            ?.map(col => col.getColId()) || [];

        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      oGbThis.nNoOfCreditInvoiceEntriedLoaded = result.length;

    });
}

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }



}
