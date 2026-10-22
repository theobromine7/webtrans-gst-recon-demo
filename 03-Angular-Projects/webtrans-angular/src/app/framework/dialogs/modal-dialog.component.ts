import { Inject, Component, OnInit, AfterViewInit, ViewChild, ElementRef, Renderer2 } from '@angular/core';
import { MatDialog, MatDialogRef, MatDialogConfig, MAT_DIALOG_DATA } from '@angular/material/dialog';
import { DialogModes, SearchDataMode } from './combo-dialog-model';
import { ManageClientData } from '../core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { DomSanitizer, SafeHtml } from '@angular/platform-browser';
import { ColDef, GridApi, GridReadyEvent, RowDoubleClickedEvent, SelectionChangedEvent } from 'ag-grid-community';
//import { join } from 'path';

let oThis: any = null;
let sComponentId = 'Manage_SearchData';
let oDlgSelfReference: any = {};

@Component({
  selector: 'app-modal-dialog',
  templateUrl: './modal-dialog.component.html',
  styleUrls: ['./modal-dialog.component.css']
})

export class ModalDialogComponent implements OnInit {
  constructor(
    @Inject(MAT_DIALOG_DATA) public data: {
      DlgMode: DialogModes, DlgData: any, DlgFilterCallBack: any, DlgCloseCallBack: any
    },
    private oMatDialog: MatDialog,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oComboDialogService: ComboDialogService,
    private oAnyElement: ElementRef,
    private oSanitizer: DomSanitizer
  ){}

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
  lSeedDataLoaded: Promise<boolean>;
  aAgColumnDefs: ColDef[] = [];
  oAgDefaultColDef: ColDef = {
    sortable: true,
    filter: true,
    floatingFilter: true,
    resizable: true,
    minWidth: 120,
    flex: 1
  };
  oAgGridApi: GridApi | null = null;
  sAgRowSelection: 'single' | 'multiple' = 'single';
  nAgPaginationPageSize: number = 200;
  aAgPaginationPageSizes: number[] = [200, 100, 50];
  sAgQuickFilterText: string = '';
  nFilteredRecordCount: number = 0;
  getAgRowNodeId = function(oDataRecord: any): string {
    return oDataRecord.Code;
  };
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
        aRetDataRecords = oThis.getSelectedSearchDataRecords();
      }

      //console.log('Selected button, no of selected records at close are = ' + sButtonText + ' , ' + aRetDataRecords.length);

      if (oCallBack) {
        oThis.oComboDialogService.setComboValueOnDialogClose(oThis.data.DlgData.DialogCloseHelperInfo, aRetDataRecords);
        oCallBack(oThis.data.DlgData.searchDataConfig.Id, sButtonText, aRetDataRecords, SearchDataMode.Dialog);

      }
    } else if ((oThis.data.DlgData.dialogMode === DialogModes.ConfirmDialog) && (oCallBack)) {
      oCallBack(sDialogId,sButtonText);
    }
    oDialogLocalRef.close();
  }

  loadDataList(aDataList: any[]): void {
    oThis.aSearchDataList.splice(0, oThis.aSearchDataList.length);
    aDataList.forEach( function(oData, nIndex) {
      oThis.aSearchDataList.push(oData);
    });

    oThis.nFilteredRecordCount = oThis.aSearchDataList.length;
  }

	setupAgGrid(aColumns: any[]): void {
    let lIsMultiSelect: boolean = oThis.data.DlgData.searchDataConfig.IsMultiSelect,
      aEffectiveColumns: any[] = (aColumns && aColumns.length > 0) ? aColumns : [{ title: 'Description', data: 'Text', width: 260 }];

    oThis.sAgRowSelection = lIsMultiSelect ? 'multiple' : 'single';
    oThis.aAgColumnDefs = aEffectiveColumns.map(function(oColumnInfo: any, nIndex: number): ColDef {
      let nWidth: number = (!oColumnInfo.width) ? 180 : Number(oColumnInfo.width);

      return {
        headerName: oColumnInfo.title,
        field: oColumnInfo.data,
        width: nWidth,
        minWidth: Math.max(120, Math.min(nWidth, 180)),
        checkboxSelection: nIndex === 0,
        headerCheckboxSelection: (nIndex === 0) && lIsMultiSelect,
        headerCheckboxSelectionFilteredOnly: true,
        filter: 'agTextColumnFilter',
        sortable: true,
        resizable: true
      };
    });
	}

  onAgGridReady(oEvent: GridReadyEvent): void {
    oThis.oAgGridApi = oEvent.api;
    oThis.refreshAgGridCounts();
    setTimeout(function() {
      if (oThis.oAgGridApi) {
        oThis.oAgGridApi.sizeColumnsToFit();
      }
    }, 0);
  }

  onAgSelectionChanged(oEvent?: SelectionChangedEvent): void {
    let aSelectedRows: any[] = oThis.oAgGridApi ? oThis.oAgGridApi.getSelectedRows() : [];
    oThis.oSelectedRecords = {};

    aSelectedRows.forEach(function(oDataRecord: any) {
      if (oDataRecord && oDataRecord.Code) {
        oThis.oSelectedRecords[oDataRecord.Code] = true;
      }
    });
  }

  onAgQuickFilterChanged(sSearchText: string): void {
    oThis.sAgQuickFilterText = sSearchText;
    if (oThis.oAgGridApi) {
      oThis.oAgGridApi.setQuickFilter(sSearchText);
      oThis.refreshAgGridCounts();
    }
  }

  onAgPageSizeChanged(nPageSize: number): void {
    oThis.nAgPaginationPageSize = Number(nPageSize);
    if (oThis.oAgGridApi) {
      oThis.oAgGridApi.paginationSetPageSize(oThis.nAgPaginationPageSize);
    }
  }

  onAgFilterChanged(): void {
    oThis.refreshAgGridCounts();
  }

  onAgRowDoubleClicked(oEvent: RowDoubleClickedEvent): void {
    if (!oThis.lIsMultiSelectSearchDialog && oEvent.node) {
      oEvent.node.setSelected(true, true);
      oThis.closeDialog(oThis.data.DlgData.id, 'Select');
    }
  }

  refreshAgGridCounts(): void {
    oThis.nFilteredRecordCount = oThis.oAgGridApi ? oThis.oAgGridApi.getDisplayedRowCount() : oThis.aSearchDataList.length;
  }

  getSelectedSearchDataRecords(): any[] {
    if (oThis.oAgGridApi) {
      return oThis.oAgGridApi.getSelectedRows();
    }

    return oThis.aSearchDataList.filter(function(oDataRecord: any) {
      return oThis.oSelectedRecords[oDataRecord.Code];
    });
  }

  ngOnInit(): void {
    let aColumns: any[] = [];

	  oThis = this;
    oThis.doDialogSetup();
    if (oThis.data.DlgMode === DialogModes.SearchDataDialog) {
      oThis.lIsMultiSelectSearchDialog = oThis.data.DlgData.searchDataConfig.IsMultiSelect;
      aColumns = oThis.data.DlgData.searchDataConfig.DataViewColumns;
      oThis.setupAgGrid(aColumns);
      oThis.loadDataList(oThis.data.DlgData.searchDataConfig.SearchDataResult.resultDataRows)
    }
  }

  ngAfterViewInit() {
  }
}
