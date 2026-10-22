import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, Optional, Inject } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { MAT_DIALOG_DATA, MatDialogRef, MatDialog, MatDialogConfig } from '@angular/material/dialog';
import { LedgersEntryComponent } from '../../Ledger/ledgers-entry/ledgers-entry.component';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_PARTY_MASTER';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-route-utility-entry',
  templateUrl: './route-utility-entry.component.html',
  styleUrls: ['./route-utility-entry.component.css']
})
export class RouteUtilityEntryComponent implements OnInit {

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public dialog: MatDialog,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar) { }

  @ViewChildren('Party,Route', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  P_party: ObjectReference = { "Code": "-1", "Text": "" };
  oDataEntity: any = {};
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  Currentdatetime: string = '';

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = params['EntityRowId'];
    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getPMEntryPageData();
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

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectPartyForRoute':
        break;
      case 'SelecLocalRouteParty':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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
      case 'SelectPartyForRoute':
        oGbThis.P_party.Code = aSelectedRecords[0].Code;
        oGbThis.P_party.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Party';
        break;
      case 'SelecLocalRouteParty':
        oGbThis.oDataEntity.partyMaster.LocalRoute.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.LocalRoute.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Route';
        break;
      default:
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectPartyForRoute':
        oGbThis.P_party = oEmptyFk;
        sFieldName = 'Party';
        break;
      case 'SelecLocalRouteParty':
        oGbThis.oDataEntity.partyMaster.LocalRoute = oEmptyFk;
        sFieldName = 'Route';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  getPMEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "ACCOUNT_TYPES,OBJECT_STATUS,CUST_BUSSINESS_TYPE,CONTRACTTYPEPARTY,CURRENCY,INSURANCE_BY,DELIVERY_TYPE,ITEM_LIST,CUST_ENTITY,CONTACT_ROLES,DRIVER_DOCTYPE",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse('LGT_PARTY_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.P_party.Text = oGbThis.oDataEntity.partyMaster.CustName;
      oGbThis.P_party.Code = oGbThis.oDataEntity.partyMaster.RowId;
      oGbThis.oDataEntity.partyMaster.LocalRoute.Text = oGbThis.oDataEntity.partyMaster.LocalRoute.Text;
      oGbThis.oDataEntity.partyMaster.LocalRoute.Code = oGbThis.oDataEntity.partyMaster.LocalRoute.Code;
      oGbThis.oDataEntity.partyMaster.CustName = oGbThis.P_party.Text;
      oGbThis.oDataEntity.partyMaster.RowId = oGbThis.P_party.Code;
      oGbThis.oDataEntity.partyMaster.LocalRoute.Text = oGbThis.oDataEntity.partyMaster.LocalRoute.Text;
      oGbThis.oDataEntity.partyMaster.LocalRoute.Code = oGbThis.oDataEntity.partyMaster.LocalRoute.Code;
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });

  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "routeutilitylist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  onClickGoToRouteUtilityEntry(sEntityRowId: any) {
    let sRoutePath: string = "routeutilityentry";
    oGbThis.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams: {
            LegacySessionId: sGbLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        });
      });
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partyMaster)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  isSubmitting: boolean = false;
  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIP;
   
    // Only PartyMaster should be updated
    oGbThis.oDataEntity.partyMaster.DataState.DBAction = 2;

    // All child entities should remain Read
    oGbThis.oDataEntity.partyAddress?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.busCustDept?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.partyBelongsToCusts?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.salesexecutive?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.contact?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.holiday?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.billingcycle?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.weeklyoff?.forEach((x: any) => x.DataState.DBAction = 1);
    oGbThis.oDataEntity.partyDocuments?.forEach((x: any) => x.DataState.DBAction = 1);
    let sUserEntryPartyEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryPartyEntityGraph },
      sContext = "saveEntityGraph";

    const validationResult = oGbThis.validateForm();
    if (validationResult) {
      if (validationResult.type === 'required') {
        ManageMsgPanel.showScreenMessage(MsgType.Error,`Please select ${validationResult.message}.`,oGbThis);
      } else {
        ManageMsgPanel.showScreenMessage(MsgType.Error,validationResult.message,oGbThis);
      }
      this.isSubmitting = false;
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse.ErrorMsg || oApiResponse.DataOutPackets?.StatusMsg || 'Duplicate Party Name or Code Found. Please enter unique values.',
            oGbThis
          );
          oGbThis.isSubmitting = false;
          return;
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          let sRoutePath: string = "routeutilitylist";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                  }
                  );
                });
              } else
                if (sGbEntityRowId === '-1') {
                  oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                    oGbThis.oRouter.navigate(
                      [sRoutePath], {
                      queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                    }
                    );
                  });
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

  validateForm(): { type: 'required' | 'invalid', message: string } | null {
    const partyName = oGbThis.P_party;
    const routeName = oGbThis.oDataEntity.partyMaster.LocalRoute;

    if (!partyName || !partyName.Code ||  partyName.Code.toString() === '-1') {
      return { type: 'required', message: 'Party Name' };
    }

    if (!routeName || !routeName.Code || routeName.Code.toString() === '-1') {
      return { type: 'required', message: 'Route' };
    }
    return null;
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