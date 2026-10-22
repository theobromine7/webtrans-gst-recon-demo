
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

let sGbComponentId = 'LGT_PRE_CNTR';   // Pre Cntr Entry and View list both
let oGbThis: any = null;

@Component({
  selector: 'app-pre-contract-view-list',
  templateUrl: './pre-contract-view-list.component.html',
  styleUrls: ['./pre-contract-view-list.component.css']
})

export class PreContractViewListComponent implements OnInit {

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

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenPreCntrList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfPreCntrEntriedLoaded: number = 0;
  oPreCntrList: any[] = [{}];
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.getPreCntrListData()
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowOpenPreCntrList) {
      $('#OpenPreCntrViewList').removeClass('add-pointer');
      $('#ClosedPreCntrViewList').addClass('add-pointer');
    } else {
      $('#OpenPreCntrViewList').addClass('add-pointer');
      $('#ClosedPreCntrViewList').removeClass('add-pointer');
    }
  }

  onClickTab(oEvent: any) {
    let lReloadPreCntrViewList: boolean = false, sClickedTabId: string = oEvent.target.id;

    if ((sClickedTabId === 'OpenPreCntrViewList') && (!oGbThis.lIsShowOpenPreCntrList)) {
      lReloadPreCntrViewList = true;
    } else if ((oEvent.target.id !== 'OpenPreCntrViewList') && (oGbThis.lIsShowOpenPreCntrList)) {
      lReloadPreCntrViewList = true;
    }

    oGbThis.lIsShowOpenPreCntrList = (oEvent.target.id === 'OpenPreCntrViewList') ? true : false;
    if (lReloadPreCntrViewList) {
      oGbThis.oPreCntrList = [];
      oGbThis.getPreCntrListData();
    }
  }

  onSearchPreCntrEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getPreCntrListData();
  }

  onClickGoToPreCntrEntry(oEvent: any, sEntityRowId: any) {
    const sRawSessionData = this.oLocalStorageService.getData("LegacySessionData");
    const oSessionData = sRawSessionData ? JSON.parse(sRawSessionData) : {};
    const sGbLegacySessionId = oSessionData.LegacySessionId ?? 'fursungi';
    let sRoutePath: string = "PreCntrEntry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  getPreCntrListData(): void {
    let lReadyToCallApi = false, sContext = 'GetPreCntrList',
      oInputParms: any = {
        "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText,
        "lIsShowOpenPreCntrList": oGbThis.lIsShowOpenPreCntrList.toString()
      },
      oDataInPackets: any = { "PreCntrViewListSearchParms": JSON.stringify(oInputParms) };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      oGbThis.oPreCntrList = JSON.parse(oApiResponse.DataOutPackets["PreCntrList"]);
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfPreCntrEntriedLoaded = oGbThis.oPreCntrList.length;
    });

  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }
}
