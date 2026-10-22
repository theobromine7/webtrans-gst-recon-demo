import {OperationDialogService} from 'src/app/shared/operation-dialog.service';
import { Injectable, ElementRef, QueryList, TemplateRef, Renderer2 } from '@angular/core';
import { RestApiService } from '../../services/api.service';
import { MatDialog, MatDialogRef, MatDialogConfig, MAT_DIALOG_DATA } from '@angular/material/dialog';
import { ModalDialogComponent } from './modal-dialog.component';
import { ComboDialogConfig, DialogModes, SearchDataMode, SearchDataResult, ComboDialogModelService, SearchDataSpec } from './combo-dialog-model';
import { ManageClientData } from '../core/manageclientdata.service';
import { KeyUpCodes } from '../core/core-models';
import { UtilityService } from '../core/utility.service';

declare var kendo: any;
declare var $: any;

const sWaitMsgTmpl: string = 'Please wait ... while loading data from server ...';
const COMBO_DIALOG_CLASS:string = 'combo-dialog-label';
const DIALOG_ONLY_CLASS:string = 'dialog-only-icon';
const SEARCH_ICON_CLASS:string = 'fa fa-search search-icon';
const sComponentId: string = 'SYS_COMBO_DIALOGS';
const COMBO_DIALOG_DATA_EXCEPTION_API_ERROR: number = -10;

var manageApiCalls: any = {
  lIsApiCallActive: false,
  callComboApi: function(oComboWidget: any, oComboDialogConfig: ComboDialogConfig, oThis: any) {
    if (!manageApiCalls.lIsApiCallActive) {
      //console.log('dispatching call to API .. ' + oComboDialogConfig.UserSearchText + ',' + manageApiCalls.lIsApiCallActive);
      manageApiCalls.lIsApiCallActive = true;
      oThis.getComboServerData(oComboWidget, oComboDialogConfig);
    } else {
      //console.log('ignoring call to API .. ' + oComboDialogConfig.UserSearchText  + ',' + manageApiCalls.lIsApiCallActive);
    }
  }
};

@Injectable({
  providedIn: 'root'
})

export class ComboDialogService {
  constructor(
    private oMatDialog: MatDialog,
    private oRestApiService: RestApiService,
    private oManageClientData: ManageClientData,
    private operationDialogs: OperationDialogService
  ) {}

  public autoPopulateComboTexts(oDataRecord: any, sDataFields:string, sHtmlControlIds:string): void {
    let aDataFields: string[] = sDataFields.split(','), aControlIds: string[] = sHtmlControlIds.split(','), nIndex: number = 0;

    aControlIds.forEach(sControlId => {
      this.setComboText(sControlId, oDataRecord?.[aDataFields[nIndex]]?.Text ?? '');
      nIndex++;
    });
  }

  public clearComboTexts(sHtmlControlIds:string): void {
    let aControlIds: string[] = sHtmlControlIds.split(','), nIndex: number = 0;
    aControlIds.forEach(sControlId => {
      this.setComboText(sControlId, '');
    });
  }

  private setComboText(controlId: string, text: string): void {
    if (typeof kendo !== 'undefined' && typeof $ !== 'undefined') {
      const widget = kendo.widgetInstance($('#' + controlId));
      if (widget) { widget.text(text); return; }
    }
    // Ionic fields use Angular binding; native legacy inputs can still be populated.
    if (typeof document === 'undefined') return;
    const control = document.getElementById(controlId) as HTMLInputElement | null;
    if (control && 'value' in control) control.value = text;
  }

  public enableOrDisableComboInputs(sComboControlIdList: string, lEnableOrDisable: boolean): void {
    // Angular/native pages do not load the legacy jQuery/Kendo runtime.
    if (typeof $ === 'undefined') {
      if (typeof document === 'undefined') return;
      for (const id of sComboControlIdList.split(',').map(id => id.trim())) {
        document.querySelectorAll<HTMLInputElement>('input,select,textarea,button').forEach(control => {
          if (control.id === id) control.disabled = !lEnableOrDisable;
        });
        document.querySelectorAll<HTMLLabelElement>('label').forEach(label => {
          if (label.id === id + '_label' || label.htmlFor === id) {
            label.style.pointerEvents = lEnableOrDisable ? 'auto' : 'none';
            label.style.opacity = lEnableOrDisable ? '1' : '0.5';
          }
        });
      }
      return;
    }
    let aComboControlIdList: string[] = sComboControlIdList.split(',');

    aComboControlIdList.forEach(sControlId => {
      let oComboControl: any = $("#"+sControlId).data("kendoMultiColumnComboBox");

      if (oComboControl) { oComboControl.enable(lEnableOrDisable); }

      if (lEnableOrDisable) {
        $('label#'+sControlId+'_label').css('pointer-events','auto');
        $('label#'+sControlId+'_label').css('opacity','1.0');
      } else {
        $('label#'+sControlId+'_label').css('pointer-events','none');
        $('label#'+sControlId+'_label').css('opacity','0.5');
      }
    });
  }

  public setComboValueOnDialogClose(oDialogCloseHelperInfo: any, aRetDataRecords: any[]) {

    //console.log(JSON.stringify(oDialogCloseHelperInfo) + ',' + aRetDataRecords.length);

    if ( (oDialogCloseHelperInfo.setComboTextValue) && (aRetDataRecords.length > 0) ) {
      this.setComboText(oDialogCloseHelperInfo.coreElementId, aRetDataRecords[0].Text);
    }
  }

  public subscribeComboDialogs(aComboBoxes:  QueryList<ElementRef>, oFilterCallBack: any, oCallCloseBack: any, oRenderer: Renderer2,
      oComboDoneCallBack: any, oResetValueHandler: any) {
    let oThis: any = this, oDataInputs: any = {}, aAllConfigKeys: string[] = [];
    let aClientConfigs: any = {}, aServerConfigs: any = {};  // These are collections of combo configs, hence prefix as 'a'

    //console.log((new Date()).getTime() + ' subscribeComboDialogs() 02: setup started within combo service code');

    try {
      //console.log('subscribeComboDialogs() flow 01 : Got #Controls on page: ' + aComboBoxes.length);

      aComboBoxes.forEach( function(oElement: ElementRef) {
        let oComboDialogConfig: ComboDialogConfig = oThis.getComboDialogConfigData(oElement.nativeElement, true);
        oThis.addComboMarkups(oElement, oComboDialogConfig, oRenderer, 0);  // element context

        // Populate configuration data and save to client level config list (collection key = config id)
        oComboDialogConfig.FilterHandler = oFilterCallBack;
        oComboDialogConfig.CloseHandler = oCallCloseBack;
        oComboDialogConfig.ResetValueHandler =  oResetValueHandler;
        aClientConfigs[oComboDialogConfig.Id] = oComboDialogConfig;
      });
      oThis.addComboMarkups(null, null, null, 1);  // global context

      aAllConfigKeys = Object.keys(aClientConfigs);
      oDataInputs = {"ConfigIdList": aAllConfigKeys.join()}

      //console.log('subscribeComboDialogs() flow 02 : All client side config ids key list for controls on page : ' + aAllConfigKeys.join());

      oThis.oRestApiService.getPostApiResponse(sComponentId, "Get_SearchDataConfigurations", oDataInputs, true, function(oApiResponse: any) {
        aServerConfigs = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataConfigurations"]);
        aAllConfigKeys = Object.keys(aServerConfigs);

        //console.log('subscribeComboDialogs() flow 03 : All server side config ids key list got from API : ' + aAllConfigKeys);

        aAllConfigKeys.forEach( function(sConfigKey: string) {
          let oServerConfig: ComboDialogConfig = aServerConfigs[sConfigKey],
              oClientConfig: ComboDialogConfig = aClientConfigs[oServerConfig.Id],
              oEffectiveConfig: ComboDialogConfig = ComboDialogModelService.mergeClientConfigAndServerConfig(oServerConfig,oClientConfig);

          //console.log('*** calling setupComboDialogBehaviors() on config id-mode: ' + sConfigKey + ',' + oEffectiveConfig.ComboDialogMode + ',' + oEffectiveConfig.IsDualSetup + ',' + oEffectiveConfig.Title);

          if (oEffectiveConfig.IsActiveInstance) {
            oThis.setupComboDialogBehaviors(oEffectiveConfig);
          }
        });
        if (oComboDoneCallBack) { oComboDoneCallBack(); }
        //console.log((new Date()).getTime() + ' subscribeComboDialogs() 04: setup completed within combo service code');
      });
    } catch (oError: any) {
      console.log('subscribeComboDialogs() 99 Error occured: ' + oError.message);
    }
  }

  private addComboMarkups(oElement: ElementRef, oComboDialogConfig: ComboDialogConfig, oRenderer: Renderer2, nContext: number) {
    let oThis: any = this;

    // Context=0 gets called in loop for each element
    if (nContext === 0) {
      if (oComboDialogConfig.IsComboAndDialog) {
        let oIconElem: ElementRef = oRenderer.createElement('i');
        oRenderer.insertBefore(oElement.nativeElement, oIconElem, oElement.nativeElement.childNodes[0]);
        //oRenderer.appendChild(oElement.nativeElement, oIconElem);
      }

    // Context=1 called at end/outside loop to globally assign css to all combo labels
    } else if ((nContext === 1)) {
      $('label.combo-dialog-label i').addClass(SEARCH_ICON_CLASS);
    }
  }


/*    This function gets called from subscribe method call and click event both ways
      lCalledFromSubscribe = true means called from subscribe method else if
      lCalledFromSubscribe = undefined means called from user click event */
  private getComboDialogConfigData(oElement: HTMLElement, lCalledFromSubscribe?: boolean): ComboDialogConfig {
    let sClassName:string = '', oEffectiveElement: HTMLElement = oElement,
      oRetValue: ComboDialogConfig = ComboDialogModelService.getDefaultValue();

    try {
      // means called from clicked event - complicated case, user click target icon or label
      sClassName = $(oEffectiveElement).attr('class')!;

      if ( (lCalledFromSubscribe) && (sClassName.indexOf(DIALOG_ONLY_CLASS) > -1) ) {
        oRetValue.IsComboAndDialog = false;
        oEffectiveElement = oElement;

      } else if ( (lCalledFromSubscribe) && (sClassName.indexOf(COMBO_DIALOG_CLASS) > -1) ) {
        oRetValue.IsComboAndDialog = true;
        oEffectiveElement = oElement;

      } else if ( (!lCalledFromSubscribe) && (sClassName.indexOf(DIALOG_ONLY_CLASS) > -1) ) {
        oRetValue.IsComboAndDialog = false;
        oEffectiveElement = oElement;

      } else if (!lCalledFromSubscribe) {
        oRetValue.IsComboAndDialog = true;
        oEffectiveElement = (oElement.tagName.toLowerCase() === 'i') ? $(oElement).parent()[0] : oElement;
      }

      if (oRetValue.IsComboAndDialog) {
        oRetValue.CoreElementId = $(oEffectiveElement).attr('for')!;
        oRetValue.Id = $('#' + oRetValue.CoreElementId ).attr('data-xcombo')!;
      } else {
        oRetValue.CoreElementId = $(oEffectiveElement).attr('id')!;
        oRetValue.Id = $(oEffectiveElement).attr('data-xcombo')!;
      }
    } catch (oError: any) {
      console.log('Error occured: ' + oError.message);
    }

    return oRetValue;
  }

  private setupComboDialogBehaviors(oComboDialogConfig: ComboDialogConfig): void {
    let oDataSource: any = new kendo.data.DataSource({ data: [] }),
      aColumns: any[] = [], oThis: any = this,
      sPlaceHolderText: string = 'Enter {0} characters'.replace('{0}', oComboDialogConfig.UserSearchTextMinSize.toString());

    let sNameOfElement:string = oComboDialogConfig.CoreElementId +'_input', sQryExpr: string = 'input[name={0}]'.replace('{0}', sNameOfElement);

    oComboDialogConfig.DataViewColumns.forEach( function(oCoumnInfo: any) {
      let nWidth: number = (!oCoumnInfo.width) ? 60 : oCoumnInfo.width;
      aColumns.push(
        {title : oCoumnInfo.title, field: oCoumnInfo.data, width: nWidth  }
        );
    });

    /* Do combo setup if configuration matches conditions */
    if ( (oComboDialogConfig.IsComboAndDialog) && (oComboDialogConfig.ComboDialogMode == 0) ) {
      $("#"+oComboDialogConfig.CoreElementId).kendoMultiColumnComboBox({
        filter: "startswith",
        placeholder: sPlaceHolderText,
        dataTextField: "Text",
        dataValueField: "Code",
        height: 200,
        size: "none",
        footerTemplate: 'Total #: instance.dataSource.total() # items found / fetched',
        clearButton: false,
        columns: aColumns,
        dataSource: oDataSource,
        filtering: function (oEvent: any) {
          oThis.handleComboFilter(oEvent, oComboDialogConfig);
        },
        close: function(oEvent: any) {
          let oDataRecord: any = this.dataItem();

          if (oDataRecord !== undefined) {
            oComboDialogConfig.CloseHandler(oComboDialogConfig.Id, '', [oDataRecord], SearchDataMode.Combo);
          } else {
            oComboDialogConfig.CloseHandler(oComboDialogConfig.Id, '', [], SearchDataMode.Combo);
          }
        },
        /*
        select: function(oEvent: any) {
          oComboDialogConfig.CloseHandler(oComboDialogConfig.Id, '', [oEvent.dataItem], SearchDataMode.Combo);
          console.log(' value ' + kendo.widgetInstance($("#"+oComboDialogConfig.CoreElementId)).text());
        }
        */
      }).data("kendoMultiColumnComboBox");

      /* Pradeep 26-Nov-2024 : ASAP Combo instance created, attach key up event to trap del key press to clear text and UI cached data */
      $(sQryExpr).keyup(function(oEvent: { target: { name: string; }; which: KeyUpCodes; }) {
        let sTargetName:string = oEvent.target.name,
          sTargetQryExpr: string = 'input[name={0}]'.replace('{0}', sTargetName), sTargetId: string = sTargetName.replace('_input',''),
          oTargetWidgetInstance: any = kendo.widgetInstance($("#"+sTargetId)), oEmptyDataSource: any = new kendo.data.DataSource({ data: [] });

        if (oEvent.which === KeyUpCodes.Del) {
          //console.log("[From Framework Code]: In combo input box user has pressed Delete key. Field name '" + sTargetId +
          //      "', Original value before del key is pressed '" + $(sTargetQryExpr).val() + "'");
          oTargetWidgetInstance.text("");
          oTargetWidgetInstance.dataSource = oEmptyDataSource;
          if (oComboDialogConfig.ResetValueHandler) {
            oComboDialogConfig.ResetValueHandler(oComboDialogConfig.Id, oComboDialogConfig.CoreElementId);
          }
        }
      });
    }

    /* Do Dialog setup by checking proper conditions, make copy as needed */
    if ((oComboDialogConfig.IsComboAndDialog) && (oComboDialogConfig.ComboDialogMode == 0) && (oComboDialogConfig.IsDualSetup == false)) {
      let oClonedConfig: ComboDialogConfig = ComboDialogModelService.getCloneConfiguration(oComboDialogConfig);
      oClonedConfig.ComboDialogMode = 1;

      $("#"+oComboDialogConfig.CoreElementId).on('click', function(oEvent: any) {
        oThis.promoteComboDialog(oEvent, oClonedConfig);
      });
    } else if (oComboDialogConfig.ComboDialogMode == 1) {
      $("#"+oComboDialogConfig.CoreElementId).on('click', function(oEvent: any) {
        oThis.promoteComboDialog(oEvent, oComboDialogConfig);
      });
    }
  }

  private handleComboFilter(oEvent: any, oComboDialogConfig: ComboDialogConfig): void {
    let sUserSearchText:string = oEvent.filter.value, oThis: any = this,
      aDataItems: any = oEvent.sender.dataSource.data(), lFound: boolean = false;

		if (sUserSearchText.length >= oComboDialogConfig.UserSearchTextMinSize) {
			let sText: string = sUserSearchText.toLowerCase();

      lFound = aDataItems.some(function (oDataRecord: any) {
				return oDataRecord.Text.toLowerCase().startsWith(sText);
			});

      if (lFound) {
        oThis.removeExcludeRowIdsFromCachedData(oEvent.sender, oComboDialogConfig,aDataItems);
      } else {
        oComboDialogConfig.UserSearchText = sUserSearchText;
        manageApiCalls.callComboApi(oEvent.sender, oComboDialogConfig, oThis);
      }
		}
  }

  private removeExcludeRowIdsFromCachedData(oComboWidget: any, oComboDialogConfig: ComboDialogConfig, aCachedData: any): void {
    let oSearchDataSpec: SearchDataSpec =
      {
        ConfigId: oComboDialogConfig.Id,
        ComboDialogMode: oComboDialogConfig.ComboDialogMode,
        UserSearchText:  oComboDialogConfig.UserSearchText,
        UmbrellaSearchText: '',
        ExcludeRowIds: '',
        ProcessExcludeRowIds: true,
        CustomSearchParms: {}
      }, aExcludeRowIds: string[] = [], oRemoveDataItem: any = {}, nRemoveDataItem: number = -1;

    oSearchDataSpec = oComboDialogConfig.FilterHandler(oSearchDataSpec);
    aExcludeRowIds = (oSearchDataSpec.ExcludeRowIds.trim().length < 1) ? [] : oSearchDataSpec.ExcludeRowIds.split(',');
    if (aExcludeRowIds.length > 0) {
      for (let i = 0; i < aCachedData.length; i++) {
        if ( aExcludeRowIds.indexOf(aCachedData[i].Code) > -1 ) {
          oRemoveDataItem = aCachedData[i];
          nRemoveDataItem = i;
          break;
        }
      }
      if (nRemoveDataItem > -1) {
        oComboWidget.dataSource.remove(oRemoveDataItem);
      }
    }
  }

  private getComboServerData(oComboWidget: any, oComboDialogConfig: ComboDialogConfig): void {
    let oThis: any = this, oDataInputs: any = {}, lShowWaitMsg: boolean = false,
      oSearchDataSpec: SearchDataSpec =
      {
        ConfigId: oComboDialogConfig.Id,
        ComboDialogMode: oComboDialogConfig.ComboDialogMode,
        UserSearchText:  oComboDialogConfig.UserSearchText,
        UmbrellaSearchText: '',
        ExcludeRowIds: '',
        ProcessExcludeRowIds: true,
        CustomSearchParms: {}
      };
    oSearchDataSpec = oComboDialogConfig.FilterHandler(oSearchDataSpec);
    lShowWaitMsg = (oComboDialogConfig.ComboDialogMode === SearchDataMode.Combo) ? false : true;

    /* Sanitize component handlers return value (a) Rewrite key data again (b) manage like operator value '%' */
    oSearchDataSpec.ConfigId = oComboDialogConfig.Id;
    oSearchDataSpec.ComboDialogMode = oComboDialogConfig.ComboDialogMode;
    oSearchDataSpec.UserSearchText = (oSearchDataSpec.UserSearchText.indexOf('%') < 0) ? oSearchDataSpec.UserSearchText + '%' : oSearchDataSpec.UserSearchText;

    oDataInputs = {"SearchSpec":JSON.stringify(oSearchDataSpec)};

    oThis.oRestApiService.getPostApiResponse(sComponentId, "Get_SearchDataList",oDataInputs, lShowWaitMsg, function(oApiResponse: any) {
      let nApiResponseResult: number = oApiResponse.Result,
        oApiDataResult: any = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);
      var oNewDataSource = null;

      if (nApiResponseResult === COMBO_DIALOG_DATA_EXCEPTION_API_ERROR) {
        oNewDataSource =  new kendo.data.DataSource({ data: [] });
        oComboWidget.close();
        oThis.openInfoDialog('Combo-Data-Error', 'Data Search Error',oApiResponse.ErrorMsg, ['ok']);
      } else {
        oNewDataSource = new kendo.data.DataSource({ data: oApiDataResult.SearchDataResult.resultDataRows });
      }
      oComboWidget.setDataSource(oNewDataSource);
      manageApiCalls.lIsApiCallActive = false;
    }, {ShowWaitDlg: false});
  }

  private promoteComboDialog(oEvent: any, oComboDialogConfig: ComboDialogConfig): void {
    //console.log("promoteComboDialog: " + oEvent.target.tagName + ',' + oEvent.target.id);
    this.clickDialogEvent(oEvent, oComboDialogConfig.FilterHandler, oComboDialogConfig.CloseHandler,oComboDialogConfig);
  }

  private clickDialogEvent(oEvent: any, oFilterCallBack: any, oCloseCallBack: any, oComboDialogConfig: ComboDialogConfig): void {
    //console.log('clickDialogEvent() 01 '+ JSON.stringify(oComboDialogConfig));

    let oThis: any = this, oDataInputs: any = {},
      oSearchDataSpec: SearchDataSpec =
      {
        ConfigId: oComboDialogConfig.Id,
        ComboDialogMode: oComboDialogConfig.ComboDialogMode,
        UserSearchText:  (oComboDialogConfig.UserSearchText) ? oComboDialogConfig.UserSearchText: '',
        UmbrellaSearchText: '',
        ExcludeRowIds: '',
        ProcessExcludeRowIds: true,
        CustomSearchParms: {}
      };
    let oDialogCloseHelperInfo: any = {
      "coreElementId": oComboDialogConfig.CoreElementId,
      "setComboTextValue": ( (oComboDialogConfig.IsComboAndDialog) && (!oComboDialogConfig.IsMultiSelect) ? true : false )
    }

    oSearchDataSpec = oComboDialogConfig.FilterHandler(oSearchDataSpec);

    /* Sanitize component handlers return value (a) Rewrite key data again (b) manage like operator value '%' */
    oSearchDataSpec.ConfigId = oComboDialogConfig.Id;
    oSearchDataSpec.ComboDialogMode = oComboDialogConfig.ComboDialogMode;
    oSearchDataSpec.UserSearchText = (oSearchDataSpec.UserSearchText.indexOf('%') < 0) ? oSearchDataSpec.UserSearchText + '%' : oSearchDataSpec.UserSearchText;

    oDataInputs = {"SearchSpec":JSON.stringify(oSearchDataSpec)};

    oThis.oRestApiService.getPostApiResponse(sComponentId, "Get_SearchDataList", oDataInputs, true, function(oApiResponse: any) {
      //console.log("oComboDialogConfig info for close event: " + JSON.stringify(oDialogCloseHelperInfo));
      let nApiResponseResult: number = oApiResponse.Result,
        oApiDataResult: any = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);

      if (nApiResponseResult === COMBO_DIALOG_DATA_EXCEPTION_API_ERROR) {
        oThis.openInfoDialog('Dialog-Data-Error', 'Data Search Error',oApiResponse.ErrorMsg, ['ok']);
      } else {
        oThis.openSearchDataDialog(oApiDataResult, oFilterCallBack, oCloseCallBack,  oDialogCloseHelperInfo);
      }
    });
  }

  /* Pradeep - 21-07-2022
    Reminder on filter call back using multiple times during dialog / combo life cycle

    Filter call back already consumed for calling API above but later if we change as:
    a) Server side pagination and b) combo box

    Then it will get utilized again and again, hence it is sent to modal dialog (instance) data
    structure to utilize in future.
  */
  public openSearchDataDialog(oSearchResultData: any, oFilterCallBack: any, oCloseCallBack: any, oDialogCloseHelperInfo:any): any {
    let oThis: any = this;

    //console.log('openSearchDataDialog with config info ' + JSON.stringify(oDialogCloseHelperInfo));

    let oOptions: any = {
      DlgMode: DialogModes.SearchDataDialog,
      DlgData: {
        id: 'searchDataDlg',
        message: sWaitMsgTmpl,
        title: oSearchResultData.Title,
        dialogMode: DialogModes.SearchDataDialog,
        DialogCloseHelperInfo: oDialogCloseHelperInfo,
        searchDataConfig: oSearchResultData,
        dialogActions: ['Select', 'Cancel']
      },
      DlgFilterCallBack: oFilterCallBack,     // see commentrs not used down the line
      DlgCloseCallBack: oCloseCallBack,
    };

    return this.openModalDialog(oOptions);
  }

  public openWaitDialog(): any {
    let oOptions: any = {
      DlgMode: DialogModes.WaitDialog,
      DlgData: {
        id: 'waitDlg',
        message: sWaitMsgTmpl,
        title: '',
        dialogMode: DialogModes.WaitDialog,
        dialogActions: []
      }
    };

    return this.openModalDialog(oOptions);
  }

  public openInfoDialog(sId:string,sTitle:string,sMsg:string,oCallBack:any):any {
    return this.operationDialogs.open({header:sTitle,message:sMsg,buttons:['OK']});
  }
  public openConfirmDialog(sId:string,sTitle:string,sMsg:string,aActions:string[],oCallBack:any):any {
    return this.operationDialogs.open({header:sTitle,message:sMsg,buttons:aActions.map(text=>({text,role:/cancel|^no$|close/i.test(text.trim())?'cancel':undefined,handler:()=>{if(typeof oCallBack==='function')return oCallBack(sId,text);}}))});
  }

  private openModalDialog(oOptions: any): any {
    let oLocalRef: any = null, sUniqueToken: string = UtilityService.getUniqueToken(20);

    oOptions.DlgData.DlgSelfReference = sUniqueToken;
    oLocalRef = this.oMatDialog.open(ModalDialogComponent, { data: oOptions});
    this.oManageClientData.setGlobalDataValue(sUniqueToken,oLocalRef);

    return oLocalRef;
  }
}
