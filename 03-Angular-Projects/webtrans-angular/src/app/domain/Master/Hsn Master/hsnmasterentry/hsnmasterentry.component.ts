import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router'; 
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_HSN_MASTER';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-hsnmasterentry',
  templateUrl: './hsnmasterentry.component.html',
  styleUrls: ['./hsnmasterentry.component.css']
})
export class HsnmasterentryComponent implements OnInit {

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

  getEntryPageData(oEvent: any): void {

    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", sGbEntityRowId); 

    oGbThis.oRestApiService.getPostApiResponse('LGT_HSN_MASTER', sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');

      if (oGbThis.oDataEntity.hsnmaster?.CreateDate) {
        oGbThis.oDataEntity.hsnmaster.CreateDate = oGbThis.oDataEntity.hsnmaster.CreateDate.split('T')[0];
      }


      oGbThis.oDataEntity.hsnmaster.IsActive = true;
      
      console.log("Currentdatetime", oGbThis.Currentdatetime);

      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.hsnmaster)) {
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
        this.isSubmitting = false;
        return;
      }
    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_HSN_MASTER',
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
    
          this.isSubmitting = false;
    
          /* ===========================
           HANDLE API ERROR FIRST
             =========================== */
          if (oApiResponse.Result < 0 || oApiResponse.ErrorMsg) {
            const errorMsg =
              oApiResponse.ErrorMsg ||
              oApiResponse.DataOutPackets?.StatusMsg ||
              'Something went wrong while saving';
    
            ManageMsgPanel.showScreenMessage('error', errorMsg, oGbThis);
            return; // STOP further execution
          }
    
          /* ===========================
          SUCCESS FLOW ONLY
             =========================== */
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
    
          oGbThis.oComboDialogService
            .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
            .afterClosed()
            .subscribe(() => {
    
              oGbThis.oDataEntity = JSON.parse(
                oApiResponse.DataOutPackets['DataEntity']
              );
    
              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              } else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }
    
              ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            });
        }
        
      );
    }
    oGbThis.isSubmitting = false;
  }
  
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "hsnmasterentry";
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
    let sRoutePath: string = "hsnmasterlist";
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

  
  validateSpecialCharacters(value: string, fieldName: string): string | null {
    if (!value) {
      return null;
    }

    const allowedRegex = /^[a-zA-Z0-9 _&%]+$/;

    if (!allowedRegex.test(value)) {
      const invalidCharMatch = value.match(/[^a-zA-Z0-9 _&%]/);
      if (invalidCharMatch) {
        return `${fieldName} contains invalid character "${invalidCharMatch[0]}". Only ( _ & % ) this characters are allowed.`;
      }
    }

    return null;
  }

  validateForm(): { type: 'required' | 'invalid', message: string } | null {

    const hsnMaster = oGbThis.oDataEntity?.hsnmaster;
  
   
  
    if (!hsnMaster?.HsnNo || hsnMaster.HsnNo.trim() === '') {
      return { type: 'required', message: 'Hsn No' };
    }
  
  
    const textFields = [
      { value: hsnMaster?.HsnNo, fieldName: 'Hsn No' },
      { value: hsnMaster?.Remarks, fieldName: 'Remarks' }
    ];
  
    for (const field of textFields) {
      if (field.value !== null && field.value !== undefined && field.value !== '') {
        const errorMsg = this.validateSpecialCharacters(
          String(field.value),
          field.fieldName
        );
  
        if (errorMsg) {
          return { type: 'invalid', message: errorMsg };
        }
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