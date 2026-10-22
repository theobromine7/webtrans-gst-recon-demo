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

let sGbComponentId = 'LGT_STATIONRY_MASTER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-stationry-master-entry',
  templateUrl: './stationry-master-entry.component.html',
  styleUrls: ['./stationry-master-entry.component.css']
})
export class StationryMasterEntryComponent implements OnInit {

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
    
  
      @ViewChildren('StationryBranch,PartyName', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  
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
              case 'SelectBranchForStationryMaster':
                oGbThis.oDataEntity.stationry.Branch = oEmptyFk;  
                sFieldName = 'StationryBranch';
                break;

                case 'SelectPartyForStationryMaster':
                  oGbThis.oDataEntity.stationry.PartyName = oEmptyFk;
                  sFieldName = 'PartyName';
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
            case 'SelectBranchForStationryMaster':
              break;

              case 'SelectPartyForStationryMaster':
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
      
            case 'SelectBranchForStationryMaster':
              oGbThis.oDataEntity.stationry.Branch.Code = aSelectedRecords[0].Code;
              oGbThis.oDataEntity.stationry.Branch.Text = aSelectedRecords[0].Text;
              sComboTargetId = 'StationryBranch';
              break;

              case 'SelectPartyForStationryMaster':
                oGbThis.oDataEntity.stationry.PartyName.Code = aSelectedRecords[0].Code;
                oGbThis.oDataEntity.stationry.PartyName.Text = aSelectedRecords[0].Text;
                sComboTargetId = 'PartyName';
                break;
      
      
            default:
          }
        }
    
      getEntryPageData(oEvent: any): void {
    
        let sContext = 'getEntryPageData';
        let oDataInPackets: any = {
          "AppVariableNames": "",
          "AppListRefNames": "STATIONARY_TYPES,DOCUMENT_TYPE",
          "EntityRowId": sGbEntityRowId
        };
        console.log("EntityRowId", sGbEntityRowId); 
    
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
    
          oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
          oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');
    

          if (oGbThis.oDataEntity.stationry?.EffectiveDate) {
            const date = new Date(oGbThis.oDataEntity.stationry.EffectiveDate);
            oGbThis.oDataEntity.stationry.EffectiveDate =
              date.toISOString().split('T')[0]; 
          }
          
      
          console.log("oDataEntity", oGbThis.oDataEntity);
          console.log("oAppDataLists", oGbThis.oAppDataLists);
    
          oGbThis.lPageDataLoaded = Promise.resolve(true);
    
    
          if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.stationry)) {
            ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
          }
          else {
            ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);
    
          }
    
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
          oGbThis.isSubmitting = false;
          ManageMsgPanel.showScreenMessage('error', `Please select ${invalidField}.`, 'head');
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
        let sRoutePath: string = "stationry_master_entry";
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
        let sRoutePath: string = "stationry_master_list";
        oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
        );
      }
    
      onApplistDropchange(dp: string) {
        switch (dp) {

          case 'STATIONARY_TYPES':
        const STATIONARY_TYPES = oGbThis.oAppDataLists.STATIONARY_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.stationry?.NumberingScheme.Code
        );
        if (STATIONARY_TYPES) { 
          oGbThis.oDataEntity.stationry.NumberingScheme.Text = STATIONARY_TYPES.Text;
        }
        console.log('Numbering Scheme', oGbThis.oDataEntity.stationry?.NumberingScheme.Code, oGbThis.oDataEntity.stationry.NumberingScheme.Text);
        break;
    
          case 'DOCUMENT_TYPE':
            const DOCUMENT_TYPE = oGbThis.oAppDataLists.DOCUMENT_TYPE.find(
              (option) => option.Code === oGbThis.oDataEntity.stationry?.DocType.Code
            );
            if (DOCUMENT_TYPE) {
              oGbThis.oDataEntity.stationry.DocType.Text = DOCUMENT_TYPE.Text;
            }
            console.log('Doc Type', oGbThis.oDataEntity.stationry?.DocType.Code, oGbThis.oDataEntity.stationry.DocType.Text);
            break;
        }
      }
    
      validateForm(): string | null {
        
        const requiredFields = [
          { textValue: oGbThis.oDataEntity?.stationry?.Branch?.Text, codeValue: oGbThis.oDataEntity?.stationry?.Branch?.Code, name: 'Branch' },
          { textValue: oGbThis.oDataEntity?.stationry?.NumberingScheme?.Text, codeValue: oGbThis.oDataEntity?.stationry?.NumberingScheme?.Code, name: 'Numbering Scheme' },
          { textValue: oGbThis.oDataEntity?.stationry?.DocType?.Text, codeValue: oGbThis.oDataEntity?.stationry?.DocType?.Code, name: 'Document Type' },

          // { textValue: oGbThis.oDataEntity?.stationry?.StationryAlfaCode, name: 'Stationry Alfa Code' },
          // { textValue: oGbThis.oDataEntity?.stationry?.StartNumber, name: 'Start Number' },
          // { textValue: oGbThis.oDataEntity?.stationry?.EndNumber, name: 'End Number' },
         // { textValue: oGbThis.oDataEntity?.stationry?.EffectiveDate, name: 'Effective Date' },
    
    
        ];
    
        for (const field of requiredFields) {
          const { textValue, codeValue, name } = field;
    
          if (textValue === undefined || textValue === null || textValue === '' || textValue === 'Please select' || textValue?.trim() === '') {
            return name;
          }
    
          if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
            return name;
          }
        }
        
        return null;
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