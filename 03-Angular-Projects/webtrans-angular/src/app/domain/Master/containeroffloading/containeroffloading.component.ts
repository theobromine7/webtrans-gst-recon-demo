import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { ColDef, GridApi, GridReadyEvent, CellClickedEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { MsgType } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_CONTAINER_OFFLOADING';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-containeroffloading',
  templateUrl: './containeroffloading.component.html',
  styleUrls: ['./containeroffloading.component.css']
})
export class ContaineroffloadingComponent implements OnInit {

  @ViewChild('agGrid') agGrid!: AgGridAngular;
  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';

  sLrNo: string = '';
  oSelectedFile: File | null = null;
  sSelectedFileName: string = '';
  isLoading: boolean = false;
  nRequestCounter: number = 0;

  sProcedureName: string = 'lgt_sp_getLrDocumentData'; // <-- your SP name
  nMaxFileSizeMB: number = 10;
  aAllowedExtensions: string[] = ['pdf', 'xlsx', 'xls', 'doc', 'docx', 'jpg', 'jpeg', 'png'];

  sDebugInfo: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';

  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 140,
  };
  //agGrid


  constructor(
    private oActivatedRoute: ActivatedRoute,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
  }


  onFileSelected(oEvent: any): void {
    const oInput = oEvent?.target as HTMLInputElement;
    const oFile: File | undefined = oInput?.files?.[0];

    // User cleared the file selection
    if (!oFile) {
      oGbThis.oSelectedFile = null;
      oGbThis.sSelectedFileName = '';
      oGbThis.rowData = [];
      ManageMsgPanel.showScreenMessage(MsgType.Info, '', 'head');
      return;
    }

    const sExt = (oFile.name.split('.').pop() || '').toLowerCase();
    if (!oGbThis.aAllowedExtensions.includes(sExt)) {
      oGbThis.rejectFile(oInput, `Unsupported file type. Allowed: ${oGbThis.aAllowedExtensions.join(', ')}.`);
      return;
    }
    if (oFile.size > oGbThis.nMaxFileSizeMB * 1024 * 1024) {
      oGbThis.rejectFile(oInput, `File is too large. Maximum allowed size is ${oGbThis.nMaxFileSizeMB} MB.`);
      return;
    }
    if (oFile.size === 0) {
      oGbThis.rejectFile(oInput, 'The selected file is empty.');
      return;
    }

    oGbThis.oSelectedFile = oFile;
    oGbThis.sSelectedFileName = oFile.name;

    if ((oGbThis.sLrNo || '').trim()) {
      oGbThis.getLrData();
    } else {
      ManageMsgPanel.showScreenMessage(MsgType.Info, 'File selected. Enter the LR No and press Enter to load the details.', 'head');
    }
  }

  onSearchLrEntries(): void {
    oGbThis.getLrData();
  }
  // ---------- Fetch grid data from SP ----------
  getLrData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sLrNo = (oGbThis.sLrNo || '').trim();

    if (!oGbThis.oSelectedFile) {
      ManageMsgPanel.showScreenMessage('Warning', 'Please upload a document first.', 'head');
      return;
    }
    if (!sLrNo) {
      ManageMsgPanel.showScreenMessage('Warning', 'Please enter the LR No.', 'head');
      return;
    }
    if (oGbThis.isLoading) {
      return;
    }

    oGbThis.isLoading = true;
    ManageMsgPanel.showScreenMessage(MsgType.Info, '', 'head');

    let sContext = 'executesp',
      oInputParms: any = {
        sLrNo: sLrNo
      },
      oDataInPackets: any = {
        "ProcedureName": oGbThis.sProcedureName,
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('datainpackets:', oDataInPackets);
    this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        oGbThis.isLoading = false;
        if (oApiResponse) {
          const result = oApiResponse.oDataOutPackets.Result1 || [];
          oGbThis.rowData = result;
          console.log("result", result)
          if (!result.length) {
            ManageMsgPanel.showScreenMessage('Warning', `No record found for LR No ${sLrNo}.`, 'head');
            return;
          }
          ManageMsgPanel.showScreenMessage(MsgType.Info, `${result.length} record(s) loaded for LR No ${sLrNo}.`, 'head');

          const excludeFields = ['RowId', 'URL'];

          const dynamicCols: ColDef[] = Object.keys(result[0]).filter(key => !excludeFields.includes(key)).map((key) => {
            const sampleValue = result[0][key];
            const isDate = this.isDateTime(sampleValue);

            return {
              headerName: this.formatHeaderName(key),
              field: key,
              valueGetter: isDate
                ? (params) => this.formatIfDate(params.data?.[key])
                : (params) => params.data?.[key]
            };
          });

          // Send button column - placed just beside the Driver Mobile No column
          const oSendCol: ColDef = {
            headerName: 'Send',
            field: 'send',
            width: 110,
            minWidth: 110,
            maxWidth: 110,
            sortable: false,
            filter: false,
            floatingFilter: false,
            resizable: false,
            cellRenderer: () =>
              `<button type="button" class="btn btn-primary btn-sm send-btn" title="Send">Send</button>`,
            onCellClicked: (params: CellClickedEvent) => oGbThis.onClickSend(params)
          };
          const nMobileIdx = dynamicCols.findIndex(col => /mobile/i.test(col.field || ''));
          if (nMobileIdx >= 0) {
            dynamicCols.splice(nMobileIdx + 1, 0, oSendCol);
          } else {
            dynamicCols.push(oSendCol);
          }

          oGbThis.columnDefs = [
            {
              headerName: 'Select',
              field: 'select',
              width: 90,
              minWidth: 90,
              maxWidth: 90,
              pinned: 'left',
              checkboxSelection: true,
              headerCheckboxSelection: true,
              sortable: false,
              filter: false,
              floatingFilter: false,
              resizable: false,
            },
            ...dynamicCols,
          ];

          // Auto-size data columns (Select and Send keep their fixed width)
          setTimeout(() => {
            const dataCols = dynamicCols
              .filter(col => col.field !== 'send')
              .map(col => col.field as string);
            oGbThis.agGrid.columnApi.autoSizeColumns(dataCols, false);
          }, 200);

        } else {
          oGbThis.rowData = [];
          ManageMsgPanel.showScreenMessage(MsgType.Error, 'No response received from the server.', 'head');
          console.error('No API response received');
        }
      },
      {
        errorCallback: (oError: any) => {
          oGbThis.isLoading = false;
          oGbThis.rowData = [];
          ManageMsgPanel.showScreenMessage(MsgType.Error, `Could not load LR details: ${oGbThis.getErrorText(oError)}`, 'head');
        }
      }
    );
  }

  rejectFile(oInput: HTMLInputElement, sMsg: string): void {
    oInput.value = '';
    oGbThis.oSelectedFile = null;
    oGbThis.sSelectedFileName = '';
    oGbThis.rowData = [];
    ManageMsgPanel.showScreenMessage(MsgType.Error, sMsg, 'head');
  }

  private normalizeRow(oRow: any): any {
    return {
      ...oRow,
      RowId: oRow?.RowId ?? oRow?.rowid ?? oRow?.row_id ?? null,
      LrNo: oRow?.LrNo ?? oRow?.lr_no ?? oRow?.Lr_No ?? '',
      Date: oRow?.Date ?? oRow?.creation_dt ?? oRow?.Creation_Dt ?? '',
      ContainerNo: oRow?.ContainerNo ?? oRow?.container_no ?? oRow?.Container_No ?? '',
      DriverMobileNo: oRow?.DriverMobileNo ?? oRow?.Driver_Mobile_No ?? oRow?.driver_mobile_no ?? ''
    };
  }

  // ---------- Send button ----------
  onClickSend(oParams: CellClickedEvent): void {
    const oTarget = oParams?.event?.target as HTMLElement | null;
    if (!oTarget || !oTarget.closest('.send-btn')) {
      return;
    }
    const oRow = oParams.data;
    if (!oRow) {
      return;
    }
    // TODO: Send functionality will be added in the next step.
    console.log('Send clicked for row:', oRow, 'File:', oGbThis.oSelectedFile?.name);
    ManageMsgPanel.showScreenMessage(MsgType.Info, `Send clicked for row ${oRow.LR_No ?? oRow.LrNo ?? ''}.`, 'head');
  }

  formatHeaderName(key: string): string {
    return key.replace(/_/g, ' ').replace(/([a-z])([A-Z])/g, '$1 $2');
  }

  formatIfDate(value: any): string {
    if (!value) return value;
    return this.isDateTime(value) ? this.oRafaiOrmWrapper.formatDisplayDate(value) : value;
  }

  isDateTime(value: any): boolean {
    if (typeof value !== 'string') return false;
    const isoDateRegex = /^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}(:\d{2})?)?$/;
    const altDateRegex = /^\d{2}\/\d{2}\/\d{4}$/;
    return (isoDateRegex.test(value) || altDateRegex.test(value)) && !isNaN(Date.parse(value));
  }

  // Helper for the upcoming bulk-send step
  getSelectedRows(): any[] {
    return oGbThis.agGrid?.api ? oGbThis.agGrid.api.getSelectedRows() : [];
  }

}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};