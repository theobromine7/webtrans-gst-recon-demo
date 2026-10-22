import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
import { Router } from '@angular/router';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from '../../../framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_DOCKETTAT'; 
let oGbThis: any = null;


@Component({
  selector: 'app-dockettatviewlist',
  templateUrl: './dockettatviewlist.component.html',
  styleUrls: ['./dockettatviewlist.component.css']
})
export class DockettatviewlistComponent implements OnInit {
 @ViewChild('agGrid') agGrid!: AgGridAngular;
  //agGrid
   columnDefs: ColDef[] = [];
   rowData: any[] = [];
   defaultColDef: ColDef = {
     floatingFilter: true,
     resizable: true,
     sortable: true,
     filter: true,
     // minWidth: 450,
   };
   //agGrid

  constructor( private oActivatedRoute: ActivatedRoute,
    private oRouter: Router, 
    public oRestApiService: RestApiService, 
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oLocalStorageService: LocalStorageService) { }


  lIsShowdocketTATList: boolean = true;
  lIsProcessEnterKey: boolean = true;
  nNoOfDocketEntriedLoaded: number = 0;
  sUmbrellaSearchText: string = '';
  oDocketTATList: any[] = [{}];
  filteredDocketTATEntries: any[] = [];
  searchText: string = '';
  sGbEntityRowId:string = '-1';
  sGbLegacySessionId:string = '';
  DktFlag: number = 0 ;
  isAddNew: boolean = false;
  selectedType: string = '';
  currentEditingDktFlag: any = '';
  lPageDataLoaded: Promise<boolean>;
  fromdate: string = '';
  todate: string = '';
  
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
     oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getDocketTATListData();
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowVechileTATList) {
      $('#OpenDocketTATViewList').removeClass('add-pointer');
      $('#ClosedDocketTATViewList').addClass('add-pointer');
    } else {
      $('#OpenDocketTATViewList').addClass('add-pointer');
      $('#ClosedDocketTATViewList').removeClass('add-pointer');
    }
  }
  
  onClickGoToDocketEntry(sEntityRowId: any) {
    let sRoutePath: string = "DockettatEntry";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, 
        EntityRowId: sEntityRowId,
      },
        queryParamsHandling :null}
    );
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  onSearchDocketchanges() {
    if (oGbThis.searchText && oGbThis.searchText.trim().length >= 3) {
      oGbThis.getDocketTATListData();
    }
  }

  onSearchDocketEntries(oEvent: any) {
    oGbThis.getDocketTATListData();
  }


  onSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getDocketTATListData(false);
  }

  getDocketTATListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let lReadyToCallApi = false, sContext = 'executesp',
      oInputParms: any = {
        sUmbrellaSearchText: `%${this.searchText}%`
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getDocketTatList",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      }
      console.log("Input Parameters:",oInputParms);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        const result = oApiResponse.oDataOutPackets.Result1 || [];
        oGbThis.rowData = result;
        console.log("result", result)
        if (!result.length) return;
  
        const excludeFields = ['RowId','url'];

        const dynamicCols: ColDef[] = Object.keys(result[0])
                  .filter(key => !excludeFields.includes(key)).map((key) => {
                    //const sampleValue = result[0][key];
                    //const isDate = oGbThis.isDateTime(sampleValue);
                    const isDate = oGbThis.isDateColumn(key);
                    return {
                      headerName: oGbThis.formatHeaderName(key),
                      field: key,
                      filter: 'agTextColumnFilter',
                      filterParams: {
                        textCustomComparator: (filter, value, filterText) => {
                          if (!value || !filterText) return false;
                          const terms = filterText.split(',').map(s => s.trim().toLowerCase());
                          return terms.includes(value.toString().toLowerCase());
                        },
                      },
                      valueFormatter: isDate
                        ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
                        : undefined,
                    };
                  });

                  oGbThis.columnDefs = [
                    {
                      headerName: 'Action',
                      field: 'edit',
                      width: 20,
                      minWidth: 20,
                      pinned: 'left',
                      cellRenderer: () => `
                                                  <span style="cursor: pointer;">
                                                    <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
                                                  </span>`,
                      onCellClicked: (params) => oGbThis.onClickGoToDocketEntry(params.data?.RowId),
                      sortable: false,
                      filter: false,
                    },
                    ...dynamicCols,
                  ];

                  setTimeout(() => {
                    const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
                    oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
                  }, 200);
      });

  }

  exportTableData(): void {
    try {
      console.log('Starting exportTableData function');
      if (!this.oDocketTATList) {
        alert('No data available to export');
        console.warn('Export failed: No data to export');
        return;
        // throw new Error('No data available to export');
      }
      console.log('Data to export:', this.oDocketTATList);

      
      const headers = Object.keys(this.oDocketTATList[0]);
      console.log('Table headers:', headers);
      if (headers.length === 0) {
        alert('Error: No table headers found');
        console.warn('Export failed: No headers in data');
        return;
      }

     
      let csvContent = headers.join(',') + '\n';
      console.log('CSV headers:', csvContent);

      
      this.oDocketTATList.forEach(row => {
        const rowData = headers.map(header => {
          const value = row[header];
          console.log(`Processing row: ${JSON.stringify(row)}, Value for "${header}":`, value);
          return value !== null && value !== undefined ? `"${value}"` : '';
        });
        csvContent += rowData.join(',') + '\n'; 
      });
      console.log('Final CSV content:', csvContent);

      
      const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
      console.log('Blob created:', blob);

      
      const link = document.createElement('a');
      if (link.download !== undefined) {
        const url = URL.createObjectURL(blob);
        link.setAttribute('href', url);
        link.setAttribute('download', 'Dockettable-data.csv'); // Set filename
        link.style.visibility = 'hidden';

        
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);

        
        console.log('Table data successfully exported as CSV');
      } else {
        throw new Error('Browser does not support the download attribute');
      }

    } catch (error) {

    }
  }

  handleExportDocketList(): void {
      oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'DocketList');
  }
 
}
