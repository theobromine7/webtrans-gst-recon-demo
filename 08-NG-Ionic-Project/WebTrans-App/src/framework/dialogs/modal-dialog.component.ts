import { Inject, Component, OnInit, AfterViewInit, ViewChild, ElementRef, Renderer2 } from '@angular/core';
import { MatDialog, MatDialogRef, MatDialogConfig, MAT_DIALOG_DATA, MatDialogModule } from '@angular/material/dialog';
import { DialogModes, SearchDataMode } from './combo-dialog-model';
import { Subject } from 'rxjs';
import { ManageClientData } from '../core/manageclientdata.service';
import { ComboDialogService } from '../dialogs/combo-dialog.service';
import { DomSanitizer, SafeHtml } from '@angular/platform-browser';
//import { join } from 'path';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { DataTablesModule } from 'angular-datatables';

// angular-datatables 18 does not re-export ADTSettings from its package root,
// and its exports map blocks the deep 'src/models/settings' path under
// moduleResolution: bundler. The field is only ever an options bag.

let oThis: any = null;
let sComponentId = 'Manage_SearchData';
let oDlgSelfReference: any = {};


@Component({
  selector: 'app-modal-dialog',
  standalone: true,   // 👈 make it standalone
  imports: [
    CommonModule,
    FormsModule,
    MatDialogModule,
    DataTablesModule    // 👈 import here directly
  ],
  templateUrl: './modal-dialog.component.html',
  styleUrls: ['./modal-dialog.component.css']
})

export class ModalDialogComponent implements OnInit {
  constructor(
    @Inject(MAT_DIALOG_DATA) public data: {
      DlgMode: DialogModes, DlgData: any, DlgFilterCallBack: any, DlgCloseCallBack: any
    },
    private dialogRef: MatDialogRef<ModalDialogComponent>, 
    private oMatDialog: MatDialog,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oComboDialogService: ComboDialogService,
    private oAnyElement: ElementRef,
    private oSanitizer: DomSanitizer
  ){}

  @ViewChild('tblSearchData', { read: ElementRef }) oTblSearchData!: ElementRef;

  // These are used in 'style expressions' in HTML to hide/display dynamic contents
  lCrossIcon: boolean = false;
  lTitle: boolean = false;
  lActionButtons: boolean = false;
  lInfoConfirm: boolean = false;
  lWait: boolean = false;
  lCustom: boolean = false;

  lSearchData: boolean = false;
  nSearchDataStage: number = -1;
  oSelectedRecords: any = {}

  aSearchDataList: any[] = [];
  lSeedDataLoaded!: Promise<boolean>;
	// oDtOptions: DataTables.Settings = {};
oDtOptions: any = {};
	oDtTrigger: Subject<any> = new Subject<any>();
  oDataTableApi: any = {};
  lIsMultiSelectSearchDialog: boolean = false;
  sDebugText: string = '';

  public static setSelfReference(oDlgMatReference: any) {
    oThis.oDlgSelfReference = oDlgMatReference;
  }

  doDialogSetup() {
    try {
      //console.log("Dialog Flow 02 : enterd into doDialogSetup()");

      if (oThis.data.DlgMode === DialogModes.WaitDialog) {
        oThis.configureAsWaitDialog();

      } else if (oThis.data.DlgMode === DialogModes.InfoDialog) {
        oThis.configureAsInfoDialog();

      } else if (oThis.data.DlgMode === DialogModes.ConfirmDialog) {
        oThis.configureAsConfirmDialog();

      } else if (oThis.data.DlgMode === DialogModes.SearchDataDialog) {
        oThis.configureAsSearchDataDialog();

      } else if (oThis.data.DlgMode === DialogModes.CustomDialog) {
        oThis.configureAsCustomDialog();

		  } else {
        window.alert('Error dialog mode is not recognized');
      }
      //console.log("Dialog Flow 04 : done with setting flags");
    } catch (oError: any) {
      console.log("Dialog Flow 99 Exception " + oError.message);
    }
  }

	configureAsWaitDialog(): void {
    oThis.lWait = true;

    oThis.lCrossIcon = false;
    oThis.lTitle = false;
    oThis.lActionButtons = false;
	}

	configureAsInfoDialog(): void {
    oThis.lInfoConfirm = true;

    oThis.lCrossIcon = true;
    oThis.lTitle = true;
    oThis.data.DlgData.dialogActions = ["Ok"];
    oThis.lActionButtons = true;
	}

	configureAsConfirmDialog(): void {
    oThis.lInfoConfirm = true;

    oThis.lCrossIcon = true;
    oThis.lTitle = true;
    oThis.lActionButtons = true;
	}

	configureAsSearchDataDialog(): void {
    oThis.lTitle = true;
    oThis.lCrossIcon = true;      // initially off once data loaded it will be on
    oThis.lActionButtons = true;  // initially off once data loaded it will be on
    oThis.lSearchData = true;
    oThis.lWait = false;
    oThis.nSearchDataStage = 1;
	}
 
	configureAsCustomDialog(): void {
	}

  closeDialog(sDialogId: string, sButtonText: string) : void {
    let oCallBack: any = oThis.data.DlgCloseCallBack, aRetDataRecords: any[] = [],
      aIgnoreDataSelection: string[] = ['Cancel', 'CrossClose'];
    let oDialogLocalRef: any = this.oManageClientData.getGlobalDataValue(oThis.data.DlgData.DlgSelfReference);

    if (oThis.data.DlgData.dialogMode === DialogModes.SearchDataDialog) {
      if (aIgnoreDataSelection.indexOf(sButtonText) < 0) {
        oThis.aSearchDataList.forEach( function(oDataRecord: any) {
          if (oThis.oSelectedRecords[oDataRecord.Code]) {
            aRetDataRecords.push(oDataRecord);
          }
        });
      }

      //console.log('Selected button, no of selected records at close are = ' + sButtonText + ' , ' + aRetDataRecords.length);

      if (oCallBack) {
        oThis.oComboDialogService.setComboValueOnDialogClose(oThis.data.DlgData.DialogCloseHelperInfo, aRetDataRecords);
        oCallBack(oThis.data.DlgData.searchDataConfig.Id, sButtonText, aRetDataRecords, SearchDataMode.Dialog);

      }
    } else if ((oThis.data.DlgData.dialogMode === DialogModes.ConfirmDialog) && (oCallBack)) {
      oCallBack(sDialogId,sButtonText);
    }
    //oDialogLocalRef.close();
    this.dialogRef.close();

  }

  loadDataList(aDataList: any[]): void {
    oThis.aSearchDataList.splice(0,0);
    aDataList.forEach( function(oData, nIndex) {
      oThis.aSearchDataList.push(oData);
    });

    this.oDtTrigger.next(0);
  }

	setupDataTable(aColumns: any[]): void {
    let lIsMultiSelect: boolean = oThis.data.DlgData.searchDataConfig.IsMultiSelect, 
      sDisabledProp: string = (lIsMultiSelect) ? '' : ' disabled',
      sSelectAllTmpl: string = '<div class="inline-checkbox-div" style="width: 80px !important;"><input id="Rwf-Dlg-Select-All" type="checkbox"{0}>&nbsp;Select All</div>',
      sActualHtml: string = sSelectAllTmpl.replace("{0}",sDisabledProp);
    
    let aLocalColumns: any[] = [
      {
        title: sActualHtml,
        render: function (oData: any, oType: any, oFullData: any) {
          let sCheckboxId = 'check-{0}'.replace('{0}',oFullData.Code);
          let sCheckTmpl = "<input id='{0}' type='checkbox' style='display: none;'><label for'{0}' style='padding-left: 7px; color: #ffb100;'>&nbsp;</label>";

          //console.log(oFullData.Text + ',' + ( (oThis.oSelectedRecords[oFullData.Code]) ? 'Selected' : 'Not Selected'));

          return sCheckTmpl.replace('{0}',sCheckboxId);
        }
      }
    ];

    aColumns.forEach( function(oData: any) {
      aLocalColumns.push(oData);
    });
    
    /* Pradeep 2-Dec-2024 multi column search added for second column onwards as 1st column is selection flag, no business data */
    if (aColumns.length > 1) {
      aColumns.forEach( function(oData: any, nIndex: number) {
        let nInputElement: number = nIndex+1,
          sHtmlTmpl: string = "<br><input class='form-control' style='background-color: #f2f2f2; width: 100% !important;' #column-filter-{0} id=column-filter-{0} type='text'>";
        let sInputHtml:string = sHtmlTmpl.replace('{0}', nInputElement.toString()).replace('{0}', nInputElement.toString());
        oData.title = oData.title + sInputHtml;
      });
    }

    oThis.oDtOptions = {
      data: oThis.aSearchDataList,
      columns: aLocalColumns,
			scrollX: true,
			scrollCollapse: true,
			scrollY: '280px',
			autoWidth: false,
      paging: (oThis.lIsMultiSelectSearchDialog ? false : true),
			lengthMenu: [ 200, 100, 50 ],
			order: [[ 1, 'asc' ]],
      ordering: false,
			orderClasses: false,
			destroy: true,
			processing: true,
      initComplete: function () {
        $('input[id^="column-filter"]').keyup(function(oEvent) {
          let sTargetId: string = oEvent.target.id, nTargetColumnIndex: number = parseInt( sTargetId.split("-")[2] ), 
              oColumn: any = null, nScanColumnNo: number = -1;
          const val = $('#'+sTargetId).val();
          const sSearchText: string = (val !== undefined && val !== null) ? val.toString() : '';
          oThis.oDataTableApi.columns(nTargetColumnIndex).search(sSearchText).draw();
          //oThis.oDataTableApi.columns.adjust();
        });  
        //oThis.oDataTableApi.columns.adjust();
      },
      drawCallback: function( oSettings: any ) {        
        if (oThis.nSearchDataStage < 2) {
          let oDataTableApi: any = new $.fn.dataTable.Api( oSettings );
          oThis.oDataTableApi = oDataTableApi;  

          $('#Rwf-Dlg-Select-All').on('click', function() {
            let lSelectAllChecked: boolean = ( $(this).prop('checked') === true ? true : false);
            oThis.handleSelectAllClickMain(lSelectAllChecked);
          });
          oThis.nSearchDataStage = 2;     // Select all click event setup, do not repeat again        
        }        
      }
		};
	}
  
  handleSelectAllClickMain(lSelectAllCheckBoxState: boolean) {
    let aFilteredRowIds: string[] = [], sRowIdFromDom: string = '';    
    oThis.sDebugText = '[Start Select All UI Refresh : ' + new Date().getMilliseconds() + ']';
    oThis.oDataTableApi.rows({search:'applied'}).data().each(function(oDataRecord: any) {
      aFilteredRowIds.push(oDataRecord.Code);
    });   
    
    oThis.oSelectedRecords = {};
    aFilteredRowIds.forEach (function(sRowIdFromData: string) {
      sRowIdFromDom = $('#check-' + sRowIdFromData).attr('id') ?? '';      
      if (sRowIdFromDom) {
        $('#' + sRowIdFromDom).prop('checked', lSelectAllCheckBoxState);
        if (lSelectAllCheckBoxState) {
          $('#' + sRowIdFromDom).next().html('&#9609;');
        } else {
          $('#' + sRowIdFromDom).next().html('&nbsp;');
        }
      }
      if (lSelectAllCheckBoxState) {
        oThis.oSelectedRecords[sRowIdFromData] = true;
      }
    });
    oThis.sDebugText = oThis.sDebugText + ' [End of Select All UI Refresh : ' + new Date().getMilliseconds() + ']';
  }

  hoverIn(oEvent: any) {
    let oTarget: HTMLElement = oEvent.target as HTMLElement;
    $(oTarget).closest('tr').css('background-color','#80ccff');
    $(oTarget).closest('tr').css('cursor','pointer');
  }

  hoverOut(oEvent: any) {
    let oTarget: HTMLElement = oEvent.target as HTMLElement;
    $(oTarget).closest('tr').css('background-color','white');
  }

  ngOnInit(): void {
    let aColumns: any[] = [];

	  oThis = this;
    oThis.doDialogSetup();
    if (oThis.data.DlgMode === DialogModes.SearchDataDialog) {
      oThis.lIsMultiSelectSearchDialog = oThis.data.DlgData.searchDataConfig.IsMultiSelect;
      aColumns = oThis.data.DlgData.searchDataConfig.DataViewColumns;
      oThis.setupDataTable(aColumns);
    }
  }

  ngAfterViewInit() {
    var getProperRowId = function(sCheckBoxId: string | undefined, sUndefined: string): string {
      let sRetValue: string = (sCheckBoxId) ? sCheckBoxId! : '';
      let aStrParts: string[] = (sRetValue.length < 1, [], sRetValue.split('-'));

      sRetValue = (aStrParts.length < 1) ? sUndefined : aStrParts[1];

      return sRetValue;
    }

    var handleDataRowClicks = function(oEvent: any): void {
      let oTarget: HTMLElement = oEvent.target as HTMLElement, sTagName: string = oTarget.tagName;
      let oClickedCheckbox: any = {}, sClickedCheckBoxId: string, lCheckBoxToggle: boolean = false, 
        lOtherRecordSelected: boolean = false, lIsValidClick: boolean = false;

      lIsValidClick = ((sTagName === 'TD') || (sTagName === 'LABEL')) ? true : false;
      
      if (lIsValidClick) {
        oClickedCheckbox = $(oTarget).closest('tr').find('input:checkbox');
        sClickedCheckBoxId = getProperRowId( $(oClickedCheckbox).attr('id'), 'anykey');
        lCheckBoxToggle = $(oClickedCheckbox).prop('checked') ? false : true;
        lOtherRecordSelected = (
            ( Object.keys(oThis.oSelectedRecords).length > 0 ) &&
            ( !oThis.oSelectedRecords[sClickedCheckBoxId] )
          ) ? true : false;

        if ( (lOtherRecordSelected) && (!oThis.data.DlgData.searchDataConfig.IsMultiSelect) ) {
          window.alert('Other record is selected, kindly unselect it and reselect this record');
        } else {
          $(oClickedCheckbox).prop('checked',lCheckBoxToggle);

          if (lCheckBoxToggle) {
            oThis.oSelectedRecords[sClickedCheckBoxId] = true;
            $(oClickedCheckbox).next().html('&#9609;');
          } else {
            $(oClickedCheckbox).next().html('&nbsp;');
            delete oThis.oSelectedRecords[sClickedCheckBoxId];
          }
        }
      }
    }

    if (oThis.data.DlgMode === DialogModes.SearchDataDialog) {
      oThis.oRenderer.listen(oThis.oTblSearchData.nativeElement, 'click', (oEvent: any) => {
        handleDataRowClicks(oEvent);
      });
      oThis.loadDataList(oThis.data.DlgData.searchDataConfig.SearchDataResult.resultDataRows)
    }
  }
}
