import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router'; 
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType, ObjectReference } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';

let sGbComponentId = 'LGT_CHARGE_HEAD';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-chargeentry',
  templateUrl: './chargeentry.component.html',
  styleUrls: ['./chargeentry.component.css']
})
export class ChargeentryComponent implements OnInit {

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
  

    @ViewChildren('ChargeIncomeLedger,ChargeExpensesLedger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

    sUxMsg: string = '';
    sUxMsgMode: string = ''; 
    oDataEntity: any = {};
    oAppVariables: any = {};
    oAppDataLists: any = {};
    Currentdatetime: string = '';
    DetailEmptyRecord: any = {};
    sDebugInfo: string = '';
    lPageDataLoaded: Promise<boolean>;
    nComboSetupStage: number = 0;
    oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
    RoundingAmount: any = {};
    displayDateString: string = '';
  
  
    ngOnInit(): void {
  
      oGbThis = this;
      oGbThis.oDataEntity = oGbThis.oDataEntity || {};
  
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        sGbEntityRowId = params['EntityRowId'] || '-1';
        sGbLegacySessionId = params['LegacySessionId'] || '';
      });
      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData(null); 
  
      console.log('oLocalIP', oGbThis.oLocalIP)
    }

     ngAfterViewChecked() {
        if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
          console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
          oGbThis.nComboSetupStage = 1;
          oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
            oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
            oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
        }
      }


        comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
          let oPageFkFieldsKeys: any = {};
          let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
      
          switch (sSearchDataConfigId) {
            case 'SelectChargeHeadForIncomeLedger':
              oGbThis.oDataEntity.chargeHead.ChargeIncomeLedger = oEmptyFk;
              sFieldName = 'ChargeIncomeLedger';
              break;
            case 'SelectChargeHeadForExpensesLedger':
              oGbThis.oDataEntity.chargeHead.ChargeExpensesLedger = oEmptyFk;
              sFieldName = 'ChargeExpensesLedger';
              break; 
           
      
            default:
          }
      
      
          return oPageFkFieldsKeys;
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
        ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
      }
    
    
      comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
        let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    
        switch (oSearchDataSpec.ConfigId) {
          case 'SelectChargeHeadForIncomeLedger':
            break;
            case 'SelectChargeHeadForExpensesLedger':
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
    
          case 'SelectChargeHeadForIncomeLedger':
            oGbThis.oDataEntity.chargeHead.ChargeIncomeLedger.Code = aSelectedRecords[0].Code;
            oGbThis.oDataEntity.chargeHead.ChargeIncomeLedger.Text = aSelectedRecords[0].Text;
            sComboTargetId = 'ChargeIncomeLedger';
            break;
    
            case 'SelectChargeHeadForExpensesLedger':
              oGbThis.oDataEntity.chargeHead.ChargeExpensesLedger.Code = aSelectedRecords[0].Code;
              oGbThis.oDataEntity.chargeHead.ChargeExpensesLedger.Text = aSelectedRecords[0].Text;
              sComboTargetId = 'ChargeExpensesLedger';
              break;
    
          default:
        }
      }
  
    getEntryPageData(oEvent: any): void {
  
      let sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "",
        "EntityRowId": sGbEntityRowId
      };
      console.log("EntityRowId", sGbEntityRowId); 
  
      oGbThis.oRestApiService.getPostApiResponse('LGT_CHARGE_HEAD', sContext, oDataInPackets, true, function (oApiResponse: any) {
  
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');
  
    
        console.log("Currentdatetime", oGbThis.Currentdatetime);
  
        oGbThis.lPageDataLoaded = Promise.resolve(true);
  
  
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.chargeHead)) {
          ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
        }
        else {
          ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);
  
        }
  
      });
    }

    validateSpecialCharacters(value: string | undefined, fieldName: string): string | null {

      if (!value) {
        return null;
      }
    
      // Base allowed chars: letters, numbers, _ & %
      let allowedRegex = /^[a-zA-Z0-9_&% ]+$/;
      let invalidCharRegex = /[^a-zA-Z0-9_&% ]/g;
    
      // 🔹 Charge Code: allow @ but NO spaces
      if (fieldName === 'Charge Code') {
        if (/\s/.test(value)) {
          return 'Charge Code should not contain space';
        }
    
        allowedRegex = /^[a-zA-Z0-9_&%@]+$/;
        invalidCharRegex = /[^a-zA-Z0-9_&%@]/g;
      }
    
      // 🔹 Title: spaces allowed, @ NOT allowed (default regex applies)
    
      if (!allowedRegex.test(value)) {
        const invalidChars = value.match(invalidCharRegex) || [];
        const uniqueChars = [...new Set(invalidChars)].join(' ');
        return `${fieldName} contains invalid character(s): (${uniqueChars})`;
      }
    
      return null;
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
  
        const validationResult = oGbThis.validateForm();

        if (validationResult) {
          if (validationResult.type === 'required') {
            ManageMsgPanel.showScreenMessage(
              'error',
              `Please select ${validationResult.message}.`,
              oGbThis
            );
          } else {
            ManageMsgPanel.showScreenMessage(
              'error',
              validationResult.message,
              oGbThis
            );
          }
    
          oGbThis.isSubmitting = false;
          return;
        }
      if (confirm('Are you sure you want to Save Entry?')) {
  
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

        //    oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
          } else {
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity'] || '{}');
            const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];
  
            oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
                if (sGbEntityRowId === '-1') {
                  oGbThis.onClickGoToNewEntry(oEvent, '-1');
                }
                else {
                  oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
                }
              });
          }
          oGbThis.isSubmitting = false;
        });
      }
      else {
        oGbThis.isSubmitting = false;
      }
    }
    onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
      let sRoutePath: string = "ChargeEntry";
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
      let sRoutePath: string = "ChargeList";
      oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
      );
    }
  
    onApplistDropchange(dp: string) {
      switch (dp) {
        case '':
  
          break;
  
        case '':
  
          break;
      }
    }
  
    validateForm(): { type: 'required' | 'invalid'; message: string } | undefined {

      const requiredFields = [
        { textValue: oGbThis.oDataEntity?.chargeHead?.Title, codeValue: oGbThis.oDataEntity?.chargeHead?.Title, name: 'Title' },
        { textValue: oGbThis.oDataEntity?.chargeHead?.ChargeCode, codeValue: oGbThis.oDataEntity?.chargeHead?.ChargeCode, name: 'Charge Code' },
        { textValue: oGbThis.oDataEntity?.chargeHead?.ChargeIncomeLedger?.Text, codeValue: oGbThis.oDataEntity?.chargeHead?.IncomeLedger?.Code, name: 'Charge Income Ledger' },
        { textValue: oGbThis.oDataEntity?.chargeHead?.ChargeExpensesLedger?.Text, codeValue: oGbThis.oDataEntity?.chargeHead?.ExpensesLedger?.Code, name: 'Charge Expenses Ledger' },
      ];
    
      for (const field of requiredFields) {
        const { textValue, codeValue, name } = field;
    
        if (textValue === null || textValue.trim() === '' || textValue.trim() === 'Please select') {
          return { type: 'required', message: `${name}` };
        }
    
        if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === '-1')) {
          return { type: 'invalid', message: `${name}` };
        }
      }


      const titleSpecialCharError = this.validateSpecialCharacters(
        oGbThis.oDataEntity?.chargeHead?.Title,
        'Title'
      );
      
      if (titleSpecialCharError) {
        return { type: 'invalid', message: titleSpecialCharError };
      }
      
      const chargeCodeSpecialCharError = this.validateSpecialCharacters(
        oGbThis.oDataEntity?.chargeHead?.ChargeCode,
        'Charge Code'
      );
      
      if (chargeCodeSpecialCharError) {
        return { type: 'invalid', message: chargeCodeSpecialCharError };
      }
      
    
      return undefined;
    }
    
  
  
    onFormChangeEvent(oEvent: any) {
      let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    }
  }
  
  ManageMsgPanel = {
    showScreenMessage: function (sMsgType: string, sMsg: string,  page: string): void {
      if (page === 'advance') {
        oGbThis.sUxMsgModeAD = sMsgType;
        oGbThis.sUxMsgAD = sMsg;
       
      } else {
        oGbThis.sUxMsgMode = sMsgType;
        oGbThis.sUxMsg = sMsg;
      }
    }
  };