import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { ColDef, GridApi, GridReadyEvent, CellClickedEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';

let sGbComponentId = 'LGT_CONTAINER_OFFLOADING';
let oGbThis: any = null;
let sGbEntityRowId: string = '';
let oGbVehicleEnableDisableDataMatrix: any = {};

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

  onGridReady(oEvent: GridReadyEvent): void {
    this.oGridApi = oEvent.api;
  }

  onFileSelected(oEvent: any): void {
    const oInput = oEvent?.target as HTMLInputElement;
    const oFile: File | undefined = oInput?.files?.[0];

    // User cleared the file selection
    if (!oFile) {
      this.oSelectedFile = null;
      this.sSelectedFileName = '';
      this.rowData = [];
      this.clearMsg();
      return;
    }

    const sExt = (oFile.name.split('.').pop() || '').toLowerCase();
    if (!this.aAllowedExtensions.includes(sExt)) {
      this.rejectFile(oInput, `Unsupported file type. Allowed: ${this.aAllowedExtensions.join(', ')}.`);
      return;
    }
    if (oFile.size > this.nMaxFileSizeMB * 1024 * 1024) {
      this.rejectFile(oInput, `File is too large. Maximum allowed size is ${this.nMaxFileSizeMB} MB.`);
      return;
    }
    if (oFile.size === 0) {
      this.rejectFile(oInput, 'The selected file is empty.');
      return;
    }

    this.oSelectedFile = oFile;
    this.sSelectedFileName = oFile.name;

    if ((this.sLrNo || '').trim()) {
      this.getLrData();
    } else {
      this.showMsg('info', 'File selected. Enter the LR No and press Enter to load the details.');
    }
  }

  onSearchLrEntries(): void {
    this.getLrData();
  }

  // ---------- Fetch grid data from SP ----------
  getLrData(): void {
    const sLrNo = (this.sLrNo || '').trim();

    if (!this.oSelectedFile) {
      this.showMsg('warning', 'Please upload a document first.');
      return;
    }
    if (!sLrNo) {
      this.showMsg('warning', 'Please enter the LR No.');
      return;
    }
    if (this.isLoading) {
      return;
    }

    this.isLoading = true;
    this.clearMsg();
    const nRequestId = ++this.nRequestCounter;

    const oInputParms: any = { sLrNo: sLrNo };
    const oDataInPackets: any = {
      ProcedureName: this.sProcedureName,
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    this.oRestApiService.getPostApiResponse(
      this.sComponentId,
      'executesp',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        // Ignore stale responses
        if (nRequestId !== this.nRequestCounter) {
          return;
        }
        this.isLoading = false;

        if (!oApiResponse) {
          this.rowData = [];
          this.showMsg('danger', 'No response received from the server.');
          return;
        }

        const aResult: any[] = oApiResponse?.oDataOutPackets?.Result1 || [];
        this.rowData = aResult.map(oRow => this.normalizeRow(oRow));

        if (!this.rowData.length) {
          this.showMsg('warning', `No record found for LR No ${sLrNo}.`);
        } else {
          this.showMsg('success', `${this.rowData.length} record(s) loaded for LR No ${sLrNo}.`);
        }
      },
      {
        errorCallback: (oError: any) => {
          if (nRequestId !== this.nRequestCounter) {
            return;
          }
          this.isLoading = false;
          this.rowData = [];
          this.showMsg('danger', `Could not load LR details: ${this.getErrorText(oError)}`);
        }
      }
    );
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
    console.log('Send clicked for row:', oRow, 'File:', this.oSelectedFile?.name);
    this.showMsg('info', `Send clicked for LR No ${oRow.LrNo}.`);
  }

  // Helper for the upcoming bulk-send step
  getSelectedRows(): any[] {
    return this.oGridApi ? this.oGridApi.getSelectedRows() : [];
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