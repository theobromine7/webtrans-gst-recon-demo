import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { RafaiMimetypeHandlar } from '../../../../framework/core/rafaiMimeTypeHandlar-service';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

let sGbComponentId = 'LGT_FRANCHISECONTRACT';
let oGbThis: any = null;

@Component({
  selector: 'app-franchisecontractlist',
  templateUrl: './franchisecontractlist.component.html',
  styleUrls: ['./franchisecontractlist.component.css']
})
export class FranchisecontractlistComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }

  sGbLegacySessionId: string = '';
  lPageDataLoaded: Promise<boolean>;
  sDebugInfo: string = '';
  sGbEntityRowId: string = '-1';
  lIsProcessEnterKey: boolean = true;
  lIsShowOpenSalesContractList: boolean = true;
  sUmbrellaSearchText: string = '';
  oFranchiseContractList: any[] = [{}];
  nNoOfSalesContractEntriedLoaded: number = 0;
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 300,
  };
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getFranchiseContractListData();
    console.log("Logistics Session Date:-", oGbThis.oLogisticSessionData);
  }

  onClickGoToFranchiseContractEntry(sEntityRowId: any) {
    let sRoutePath: string = "FranchiseContractEntry";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  handleExportFranchiseContractList(): void {
    const exportData = oGbThis.rowData.map(({ RowId, ...rest }) => rest);
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(exportData, 'FranchiseContractList');
  }

  onSearchFranchiseContractEntries() {
    if (oGbThis.sUmbrellaSearchText && oGbThis.sUmbrellaSearchText.trim().length >= 3) {
      oGbThis.getFranchiseContractListData();
    }
  }

  getFranchiseContractListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp';
    let oInputParms: any = {
      //  nLoginBranch: oGbThis.oLogisticSessionData.LoginBranch.Code,
      sUmbrellaSearchText: oGbThis.sUmbrellaSearchText && oGbThis.sUmbrellaSearchText.trim() !== '' ? oGbThis.sUmbrellaSearchText.trim() : '%'
    };

    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getFranchiseContractList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oGPSDeviceList = oApiResponse.oDataOutPackets.Result1;
      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;

      const excludeFields = ['RowId'];

      // const dynamicCols: ColDef[] = Object.keys(result[0])
      //   .filter(key => !excludeFields.includes(key))
      //   .map((key) => ({
      //     headerName: oGbThis.formatHeaderName(key),
      //     field: key,
      //     valueFormatter: (params) => oGbThis.formatIfDate(params.value),
      //   }));

      const dynamicCols: ColDef[] = Object.keys(result[0])
        .filter(key => !excludeFields.includes(key)).map((key) => {
          //const sampleValue = result[0][key];
          //const isDate = oGbThis.isDateTime(sampleValue);
          const isDate = oGbThis.isDateColumn(key);
          return {
            headerName: oGbThis.formatHeaderName(key),
            field: key,
            // flex: 1,
            // minWidth: 120,
            // resizable: true,
            // sortable: true,
            // filter: true,
            // floatingFilter: true,
            //hide: key.toLowerCase().includes('rowid') || key.toLowerCase().includes('url'),
            // valueGetter: isDate
            //   ? (params) => oGbThis.formatIfDate(params.data?.[key])
            //   : (params) => params.data?.[key]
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
          onCellClicked: (params) => oGbThis.onClickGoToFranchiseContractEntry(params.data?.RowId),
          sortable: false,
          filter: false,
        },
        ...dynamicCols,
      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

}
