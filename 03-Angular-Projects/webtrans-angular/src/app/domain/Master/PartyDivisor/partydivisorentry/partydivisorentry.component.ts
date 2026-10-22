import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_PARTY_DIVISOR';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-partydivisorentry',
  templateUrl: './partydivisorentry.component.html',
  styleUrls: ['./partydivisorentry.component.css']
})
export class PartydivisorentryComponent implements OnInit {

  isEditMode: boolean = false;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService
  ) { }

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};

  DetailEmptyRecord: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  RoundingAmount: any = {};


  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getEntryPageData();

    console.log('oLocalIP', oGbThis.oLocalIP)
  }

  getEntryPageData(oEvent: any): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "CORPORATE_CUSTOMER,TRANSPORT_MODE",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", oGbThis.sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse('LGT_PARTY_DIVISOR', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);


      oGbThis.lPageDataLoaded = Promise.resolve(true);


        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partydivisor)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      } else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);
      }

     // oGbThis.oUxMsgService.showUxMessage(MsgType.Info, sLoadMsg, oGbThis);
    });
  }

  isSubmitting: boolean = false;

  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    this.isSubmitting = true;

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

      const invalidField = oGbThis.validateForm();
      if (invalidField) {
        ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}.`, oGbThis);
        oGbThis.isSubmitting = false;
        return;
      }
  

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          let sRoutePath: string = "partydivisorentry";
          const updaterowid=oApiResponse.DataOutPackets["DocRowId"];
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');

              }
              else{
                oGbThis.onClickGoToNewEntry(oEvent, updaterowid);

                
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }
    else{
      oGbThis.isSubmitting = false;

    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "partydivisorentry";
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
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "partydivisorlist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'CORPORATE_CUSTOMER':
        const CORPORATE_CUSTOMER = oGbThis.oAppDataLists.CORPORATE_CUSTOMER.find(
          (option) => option.Code === oGbThis.oDataEntity.partydivisor.CustomerId.Code);

        if (CORPORATE_CUSTOMER) {
          oGbThis.oDataEntity.partydivisor.CustomerId.Text = CORPORATE_CUSTOMER.Text;
        }
        console.log('Corporate Customer', oGbThis.oDataEntity.partydivisor.CustomerId.Code,
          oGbThis.oDataEntity.partydivisor.CustomerId.Text);
        break;

      case 'TRANSPORT_MODE':
        const TRANSPORT_MODE = oGbThis.oAppDataLists.TRANSPORT_MODE.find(
          (option) => option.Code === oGbThis.oDataEntity.partydivisor.TransportMode.Code);

        if (TRANSPORT_MODE) {
          oGbThis.oDataEntity.partydivisor.TransportMode.Text = TRANSPORT_MODE.Text;
        }
        console.log('TRANSPORT MODE', oGbThis.oDataEntity.partydivisor.TransportMode.Code,
          oGbThis.oDataEntity.partydivisor.TransportMode.Text);
        break;
    }
  }

  validateForm(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.partydivisor?.CustomerId?.Text, codeValue: oGbThis.oDataEntity?.partydivisor?.CustomerId?.Code, name: 'Party Name' },
      { textValue: oGbThis.oDataEntity?.partydivisor?.TransportMode?.Text, codeValue: oGbThis.oDataEntity?.partydivisor?.TransportMode?.Code, name: 'Transport Mode' },
    ];

    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      if (textValue === null || textValue.trim() === '' || textValue.trim() === 'Please select') {
        return name;
      }

      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name;
      }
      if (oGbThis.oDataEntity?.partydivisor?.Divisor === null || oGbThis.oDataEntity?.partydivisor?.Divisor === '') {
        return 'Divisor';

      }
    }
    return null;
  }


  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: any): void {
    oGbThis.sUxMsgMode = sMsgType;
    oGbThis.sUxMsg = sMsg;
  }
};
