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

let sGbComponentId = 'LGT_SET';   // Settlement Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-settlement-list',
  templateUrl: './SettlementList.component.html',
  styleUrls: ['./SettlementList.component.css']
})
export class SettlementListComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router, 
    public oRestApiService: RestApiService, 
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  sGbLegacySessionId:string = '';
  sGbEntityRowId:string = '-1';
  lIsShowOpenSettlementList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfSettlementEntriedLoaded: number = 0;
  nTotalSettlementEntries: number = 0;
  nPageNumber: number = 1;
  nPageSize: number = 100;
  nTotalPages: number = 1;
  lIsLoadingSettlementList: boolean = false;
  lShowFilters: boolean = false;
  sFilterError: string = '';
  oSettlementList: any[] = [];
  oSettlementFilters: any = {
    FromDate: '',
    ToDate: '',
    SettlementNo: '',
    DrsNo: '',
    LrNo: '',
    CsNo: '',
    SettlementType: 0,
    PaymentMode: '',
    Godown: '',
    PartyOrSupervisor: '',
    TransactionNo: ''
  };

  ngOnInit(): void {
    oGbThis = this;

    const oToday = new Date();
    const nFinancialYearStart = oToday.getMonth() >= 3 ? oToday.getFullYear() : oToday.getFullYear() - 1;
    const oFromDate = new Date(nFinancialYearStart, 3, 1);
    oGbThis.oSettlementFilters.FromDate = oGbThis.toLocalDateValue(oFromDate);
    oGbThis.oSettlementFilters.ToDate = oGbThis.toLocalDateValue(oToday);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getSettlementListData()
        let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    
    console.log("Branch",oGbThis.oLogisticSessionData.LoginUser.Text )
  }

  ngAfterViewChecked() {
         
  }

  toLocalDateValue(oDate: Date): string {
    const nMonth = oDate.getMonth() + 1;
    const nDay = oDate.getDate();
    return `${oDate.getFullYear()}-${nMonth < 10 ? '0' + nMonth : nMonth}-${nDay < 10 ? '0' + nDay : nDay}`;
  }



  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.nPageNumber = 1;
    oGbThis.getSettlementListData();
  }

  onApplyFilters(): void {
    if (oGbThis.oSettlementFilters.FromDate && oGbThis.oSettlementFilters.ToDate &&
      oGbThis.oSettlementFilters.FromDate > oGbThis.oSettlementFilters.ToDate) {
      oGbThis.sFilterError = 'From Date cannot be greater than To Date.';
      return;
    }

    oGbThis.sFilterError = '';
    oGbThis.nPageNumber = 1;
    oGbThis.getSettlementListData();
  }

  onResetFilters(): void {
    oGbThis.sUmbrellaSearchText = '';
    oGbThis.oSettlementFilters = {
      FromDate: '', ToDate: '', SettlementNo: '', DrsNo: '', LrNo: '', CsNo: '',
      SettlementType: 0, PaymentMode: '', Godown: '', PartyOrSupervisor: '', TransactionNo: ''
    };
    oGbThis.sFilterError = '';
    oGbThis.nPageNumber = 1;
    oGbThis.getSettlementListData();
  }

  onPageSizeChange(): void {
    oGbThis.nPageNumber = 1;
    oGbThis.getSettlementListData();
  }

  onPageChange(nNewPage: number): void {
    if (nNewPage < 1 || nNewPage > oGbThis.nTotalPages || nNewPage === oGbThis.nPageNumber) return;
    oGbThis.nPageNumber = nNewPage;
    oGbThis.getSettlementListData();
  }

  trackSettlementRow(nIndex: number, oRow: any): any {
    return oRow && oRow.RowId ? oRow.RowId : nIndex;
  }

  onClickGoToSettlementEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "SettlementEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }

getSettlementListData(): void {        
  let lReadyToCallApi = false, sContext = 'GetSettlementList', 
    oInputParms: any = { 
      "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
      "lIsShowOpenSetList": oGbThis.lIsShowOpenSettlementList.toString(),
      "FromDate": oGbThis.oSettlementFilters.FromDate,
      "ToDate": oGbThis.oSettlementFilters.ToDate,
      "SettlementNo": oGbThis.oSettlementFilters.SettlementNo,
      "DrsNo": oGbThis.oSettlementFilters.DrsNo,
      "LrNo": oGbThis.oSettlementFilters.LrNo,
      "CsNo": oGbThis.oSettlementFilters.CsNo,
      "SettlementType": oGbThis.oSettlementFilters.SettlementType.toString(),
      "PaymentMode": oGbThis.oSettlementFilters.PaymentMode,
      "Godown": oGbThis.oSettlementFilters.Godown,
      "PartyOrSupervisor": oGbThis.oSettlementFilters.PartyOrSupervisor,
      "TransactionNo": oGbThis.oSettlementFilters.TransactionNo,
      "PageNumber": oGbThis.nPageNumber.toString(),
      "PageSize": oGbThis.nPageSize.toString()
    },  
    oDataInPackets: any = { "SettlementViewListSearchParms" : JSON.stringify(oInputParms) };

  oGbThis.lIsLoadingSettlementList = true;
  oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
    oGbThis.oSettlementList = JSON.parse(oApiResponse.DataOutPackets["SettlementList"] || '[]');
    oGbThis.lIsProcessEnterKey = true;
    oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oSettlementList.length;
    oGbThis.nTotalSettlementEntries = oGbThis.oSettlementList.length > 0
      ? Number(oGbThis.oSettlementList[0].TotalMatched) || oGbThis.oSettlementList.length
      : 0;
    oGbThis.nTotalPages = Math.max(1, Math.ceil(oGbThis.nTotalSettlementEntries / oGbThis.nPageSize));
    oGbThis.lIsLoadingSettlementList = false;
  });
}


onClickTab(oEvent: any) {
  let lReloadViewList: boolean = false, sClickedTabId: string = oEvent.target.id;     

  if ( (sClickedTabId === 'OpenViewList') && (!oGbThis.lIsShowOpenSettlementList) ) {
    lReloadViewList = true;
  } else if ( (sClickedTabId !== 'OpenViewList') && (oGbThis.lIsShowOpenSettlementList) ) {
    lReloadViewList = true;
  }

  oGbThis.lIsShowOpenSettlementList = (oEvent.target.id === 'OpenViewList') ? true : false;    
  if (lReloadViewList) {
    oGbThis.oSettlementList = [];
    oGbThis.nPageNumber = 1;
    oGbThis.getSettlementListData();
  }
}

addDebugInfo(sDebugText: string) {      
  oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
}
}
