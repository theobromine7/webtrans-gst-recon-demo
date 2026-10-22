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
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';

let sGbComponentId = 'LGT_VEHICLETAT';
let oGbThis: any = null;
@Component({
  selector: 'app-vechile-tat',
  templateUrl: './vechile-tat.component.html',
  styleUrls: ['./vechile-tat.component.css']
})
export class VechileTatComponent implements OnInit {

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

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oLocalStorageService: LocalStorageService) {
  }

  lIsShowVechileTATList: boolean = true;
  sUmbrellaSearchText: string = '';
  nNoOfVechileTATEntriedLoaded: number = 0;
  searchText: string = '';
  filteredDocketTATEntries: any[] = [];
  oVechileDocketTATList: any[] = [{}];
  sGbEntityRowId: string = '-1';
  sGbLegacySessionId: string = '';
  DktFlag: number = 0;
  selectedType: string = '';

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getVechileTATListData();
  }

  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    if (oGbThis.lIsShowVechileTATList) {
      $('#OpenVechileTATViewList').removeClass('add-pointer');
      $('#ClosedVechileTATViewList').addClass('add-pointer');
    } else {
      $('#OpenVechileTATViewList').addClass('add-pointer');
      $('#ClosedVechileTATViewList').removeClass('add-pointer');
    }
  }

  onClickGoToVechileEntry(sEntityRowId: any) {
    let sRoutePath: string = "VcEntry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: oGbThis.sGbLegacySessionId,
        EntityRowId: sEntityRowId,
      },
      queryParamsHandling: null
    }
    );
  }

  onSearchVechileDocketchanges() {
    if (oGbThis.searchText && oGbThis.searchText.trim().length >= 3) {
      oGbThis.getVechileTATListData();
    }
  }

  onSearchVechileTATEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getVechileTATListData();
  }

  getVechileTATListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let lReadyToCallApi = false, sContext = 'executesp',
      oInputParms: any = {
        sUmbrellaSearchText: `%${oGbThis.searchText}%`
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getVehicletatList",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      }

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        const result = oApiResponse.oDataOutPackets.Result1 || [];
        oGbThis.rowData = result;
        console.log("result", result)
        if (!result.length) return;

        const excludeFields = ['RowId', 'url'];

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
            onCellClicked: (params) => oGbThis.onClickGoToVechileEntry(params.data?.RowId),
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

  exportTableData() {
    try {
      console.log('Starting exportTableData function');
      if (!this.oVechileDocketTATList) {
        alert('No data available to export');
        console.warn('Export failed: No data to export');
        return;
        // throw new Error('No data available to export');
      }
      console.log('Data to export:', this.oVechileDocketTATList);


      const headers = Object.keys(this.oVechileDocketTATList[0]);
      console.log('Table headers:', headers);
      if (headers.length === 0) {
        alert('Error: No table headers found');
        console.warn('Export failed: No headers in data');
        return;
      }


      let csvContent = headers.join(',') + '\n';
      console.log('CSV headers:', csvContent);


      this.oVechileDocketTATList.forEach(row => {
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
        link.setAttribute('download', 'Vechiletable-data.csv'); // Set filename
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

  handleExportVehicleList(): void {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'VehicleList');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }
}
