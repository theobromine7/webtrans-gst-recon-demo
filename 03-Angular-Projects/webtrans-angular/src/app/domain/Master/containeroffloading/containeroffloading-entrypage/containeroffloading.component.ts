import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList, Input, Output, EventEmitter } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { ColDef, CellClickedEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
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

  @Input() lInModal: boolean = false;                 // true when shown inside the list's modal
  @Output() onSaved = new EventEmitter<void>();       // emit after a successful Save
  @Output() onClosed = new EventEmitter<void>();
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('LrNo', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';

  // Head
  sDocNo: string = '';
  sSelectedFileName: string = '';
  sDocTypeCode: string = '1';
  sRemarks: string = '';
  aDocumentTypes: any[] = [
    { Code: '1', Text: 'LR Copy' },
    { Code: '2', Text: 'GST Certificate' },
    { Code: '3', Text: 'Container Deposit Proof' },
    { Code: '4', Text: 'Other' }
  ];

  // Uploaded Documents list
  aUploadedDocs: any[] = [];

  // Detail - LR combo-box record
  oLrEntry: any = { LrNo: { Code: '-1', Text: null } };
  nComboSetupStage: number = 0;

  isLoading: boolean = false;
  sProcedureName: string = 'lgt_sp_getLrDocumentData';
  nMaxFileSizeMB: number = 5;
  nMaxTotalSizeMB: number = 15;
  nMaxFiles: number = 10;
  aAllowedExtensions: string[] = ['pdf'];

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
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.sDocNo = oGbThis.generateDocNo();
  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }



  // ---------- Sample Doc No (yyyyMMdd-HHmmss) ----------
  generateDocNo(): string {
    const dNow = new Date();
    const pad = (n: number) => ('0' + n).slice(-2);
    return 'OFL-' + dNow.getFullYear() + pad(dNow.getMonth() + 1) + pad(dNow.getDate()) +
      '-' + pad(dNow.getHours()) + pad(dNow.getMinutes()) + pad(dNow.getSeconds());
  }

  // ---------- Combo-box callbacks ----------
  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please upload a file to create new Container Offloading entry', 'head');
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please select LR No and click Search to load the details', 'detail');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectLrForOffloading':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        break;
      default:
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    if (!aSelectedRecords || aSelectedRecords.length === 0) {
      console.warn("No records selected.");
      return;
    }
    console.log("API Response for Combo-Box:", aSelectedRecords);
    switch (sSearchDataConfigId) {
      case 'SelectLrForOffloading':
        oGbThis.oLrEntry.LrNo.Code = aSelectedRecords[0].Code;
        oGbThis.oLrEntry.LrNo.Text = aSelectedRecords[0].Text;
        break;
      default:
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: any = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectLrForOffloading':
        oGbThis.oLrEntry.LrNo = oEmptyFk;
        sFieldName = 'LrNo';
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  // ---------- Upload : the selected file is added to the Uploaded Documents list ----------
  onFileSelected(oEvent: any): void {
    const oInput = oEvent?.target as HTMLInputElement;
    const oFile: File | undefined = oInput?.files?.[0];

    // File dialog cancelled - nothing to add
    if (!oFile) {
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
    const lAlreadyUploaded = oGbThis.aUploadedDocs.some(oDoc => oDoc.FileName === oFile.name && oDoc.FileSize === oFile.size);
    if (lAlreadyUploaded) {
      oGbThis.rejectFile(oInput, `File ${oFile.name} is already uploaded.`);
      return;
    }

    const oDocType = oGbThis.aDocumentTypes.find(oType => oType.Code === oGbThis.sDocTypeCode);
    const oNewDoc: any = {
      DocumentType: { Code: oGbThis.sDocTypeCode, Text: oDocType ? oDocType.Text : '' },
      DocNo: oGbThis.sDocNo,
      IssueDate: new Date(),
      Remarks: (oGbThis.sRemarks || '').trim(),
      FileName: oFile.name,
      FileExt: sExt,
      FileSize: oFile.size,
      oFile: oFile
    };
    oGbThis.aUploadedDocs = [...oGbThis.aUploadedDocs, oNewDoc];

    oGbThis.sSelectedFileName = oFile.name;
    oGbThis.sRemarks = '';
    oInput.value = '';   // allows the same file to be selected again after it is removed
    ManageMsgPanel.showScreenMessage(MsgType.Info, `File ${oFile.name} uploaded.`, 'head');
  }

  rejectFile(oInput: HTMLInputElement, sMsg: string): void {
    oInput.value = '';
    ManageMsgPanel.showScreenMessage(MsgType.Error, sMsg, 'head');
  }

  // ---------- Uploaded Documents : view / remove ----------
  openDocument(oDoc: any): void {
    if (!oDoc || !oDoc.oFile) {
      return;
    }
    const sUrl = URL.createObjectURL(oDoc.oFile);
    window.open(sUrl, '_blank');
    setTimeout(() => URL.revokeObjectURL(sUrl), 60000);
  }

  onRemoveDocument(nIndex: number): void {
    const oDoc = oGbThis.aUploadedDocs[nIndex];
    if (!oDoc) {
      return;
    }
    if (!confirm(`Are you sure you want to remove ${oDoc.FileName}?`)) {
      return;
    }
    oGbThis.aUploadedDocs = oGbThis.aUploadedDocs.filter((oItem, i) => i !== nIndex);
    const nCount = oGbThis.aUploadedDocs.length;
    oGbThis.sSelectedFileName = nCount > 0 ? oGbThis.aUploadedDocs[nCount - 1].FileName : '';
    ManageMsgPanel.showScreenMessage(MsgType.Info, `File ${oDoc.FileName} removed.`, 'head');
  }

  // ---------- Search / Clear ----------
  onSearchLrEntries(oEvent: any) {
    this.getLrData();
  }

  onClickClear(oEvent: any) {
    oGbThis.rowData = [];
    oGbThis.oLrEntry.LrNo = { Code: '-1', Text: null };
    if (oGbThis.nComboSetupStage > 0) {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLrEntry, 'LrNo', 'LrNo');
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please select LR No and click Search to load the details', 'detail');
  }

  // ---------- Fetch grid data from SP (selected LR is added to the grid) ----------
  getLrData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sLrNo = (oGbThis.oLrEntry?.LrNo?.Text || '').trim();

    if (!sLrNo) {
      ManageMsgPanel.showScreenMessage('Warning', 'Please select the LR No.', 'detail');
      return;
    }
    if (oGbThis.isLoading) {
      return;
    }

    oGbThis.isLoading = true;
    ManageMsgPanel.showScreenMessage(MsgType.Info, '', 'detail');

    let sContext = 'executesp',
      oInputParms: any = {
        sLrNos: sLrNo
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
          console.log("result", result)
          if (!result.length) {
            ManageMsgPanel.showScreenMessage('Warning', `No record found for LR No ${sLrNo}.`, 'detail');
            return;
          }

          // Add the fetched LR to the grid (an LR already in the grid is not added again)
          const aExistingRows: any[] = oGbThis.rowData || [];
          const sLrKey = Object.keys(result[0]).find(key => /^lr_?no$/i.test(key));
          let aNewRows: any[] = result;
          if (sLrKey) {
            const oExistingLr: any = {};
            aExistingRows.forEach(oRow => {
              oExistingLr[String(oRow[sLrKey]).trim().toLowerCase()] = true;
            });
            aNewRows = result.filter(oRow => !oExistingLr[String(oRow[sLrKey]).trim().toLowerCase()]);
          }
          if (!aNewRows.length) {
            ManageMsgPanel.showScreenMessage('Warning', `LR No ${sLrNo} is already added in the grid.`, 'detail');
            return;
          }
          oGbThis.rowData = [...aExistingRows, ...aNewRows];
          ManageMsgPanel.showScreenMessage(MsgType.Info, `LR No ${sLrNo} added. ${oGbThis.rowData.length} record(s) in the grid.`, 'detail');

          const excludeFields = ['RowId', 'URL'];

          const dynamicCols: ColDef[] = Object.keys(oGbThis.rowData[0]).filter(key => !excludeFields.includes(key)).map((key) => {
            const sampleValue = oGbThis.rowData[0][key];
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
          ManageMsgPanel.showScreenMessage(MsgType.Error, 'No response received from the server.', 'detail');
          console.error('No API response received');
        }
      },
      {
        errorCallback: (oError: any) => {
          oGbThis.isLoading = false;
          ManageMsgPanel.showScreenMessage(MsgType.Error, `Could not load LR details: ${oGbThis.getErrorText(oError)}`, 'detail');
        }
      }
    );
  }

  // ---------- Send button ----------
  onClickSend(oParams: CellClickedEvent): void {
    const oTarget = oParams?.event?.target as HTMLElement | null;
    if (!oTarget || !oTarget.closest('.send-btn')) {
      return;
    }
    const oRow = oParams.data;
    if (!oRow || oGbThis.isLoading) {
      return;
    }

    const aDocs: any[] = oGbThis.aUploadedDocs;
    if (!aDocs.length) {
      ManageMsgPanel.showScreenMessage('Warning', 'Please upload a file before sending.', 'head');
      return;
    }
    if (aDocs.length > oGbThis.nMaxFiles) {
      ManageMsgPanel.showScreenMessage('Warning', `A maximum of ${oGbThis.nMaxFiles} documents is allowed.`, 'head');
      return;
    }
    const nTotal = aDocs.reduce((t: number, d: any) => t + d.FileSize, 0);
    if (nTotal > oGbThis.nMaxTotalSizeMB * 1024 * 1024) {
      ManageMsgPanel.showScreenMessage('Warning', `Total size of documents must be ${oGbThis.nMaxTotalSizeMB} MB or smaller.`, 'head');
      return;
    }

    const sLrNo = oGbThis.getRowLrNo(oRow);
    const sMobile = oGbThis.getRowMobile(oRow);
    if (!sLrNo) {
      ManageMsgPanel.showScreenMessage('Warning', 'LR No was not found in the selected row.', 'detail');
      return;
    }
    if (!sMobile) {
      ManageMsgPanel.showScreenMessage('Warning', `Mobile number is not available for LR No ${sLrNo}.`, 'detail');
      return;
    }
    if (!confirm(`Send ${aDocs.length} document(s) as one WhatsApp message to ${sMobile} for LR No ${sLrNo}?`)) {
      return;
    }

    oGbThis.sendLrWhatsApp(sLrNo, sMobile, aDocs);
  }

  // ---------- WhatsApp : read files, call API ----------
  sendLrWhatsApp(sLrNo: string, sMobile: string, aDocs: any[]): void {
    oGbThis.isLoading = true;
    ManageMsgPanel.showScreenMessage(MsgType.Info, `Sending WhatsApp message for LR No ${sLrNo} ...`, 'detail');

    Promise.all(aDocs.map((oDoc: any) => oGbThis.readFileAsBase64(oDoc.oFile)))
      .then((aFiles: any[]) => {
        const sGbComponentId = 'LGT_CONTAINER_OFFLOADING';              // component whose API switch has case "sendLrWhatsApp"
        const sContext = 'sendLrWhatsApp';
        const oDataInPackets: any = {
          LrNo: sLrNo,
          MobileNo: sMobile,
          Message: '',                                // empty = API uses "LR <LrNo>" for template variable {{1}}
          Files: JSON.stringify(aFiles)
        };

        oGbThis.oRestApiService.getPostApiResponse(
          sGbComponentId, sContext, oDataInPackets, true,
          (oApiResponse: any) => {
            console.log('sendLrWhatsApp response:', oApiResponse);
            oGbThis.isLoading = false;
            // Result = 1 success, anything else (0 / -1) is a failure.
            if (oApiResponse && oApiResponse.Result === 1) {
              ManageMsgPanel.showScreenMessage(MsgType.Info,
                `WhatsApp message sent successfully to ${sMobile} for LR No ${sLrNo}.`, 'detail');
            } else {
              ManageMsgPanel.showScreenMessage(MsgType.Error,
                oApiResponse?.ErrorMsg ||
                oApiResponse?.DataOutPackets?.['Message'] ||
                'Unable to send the WhatsApp message.', 'detail');
            }
          },
          {
            errorCallback: (oError: any) => {
              oGbThis.isLoading = false;
              ManageMsgPanel.showScreenMessage(MsgType.Error,
                `WhatsApp send failed: ${oGbThis.getErrorText(oError)}`, 'detail');
            }
          }
        );
      })
      .catch(() => {
        oGbThis.isLoading = false;
        ManageMsgPanel.showScreenMessage(MsgType.Error, 'Unable to read the uploaded files.', 'detail');
      });
  }

  readFileAsBase64(oFile: File): Promise<any> {
    return new Promise((resolve, reject) => {
      const oReader = new FileReader();
      oReader.onload = () => resolve({
        FileName: oFile.name,
        FileBase64: String(oReader.result).split(',')[1]
      });
      oReader.onerror = () => reject();
      oReader.readAsDataURL(oFile);
    });
  }

  // LR No of a grid row (same key detection already used in getLrData)
  getRowLrNo(oRow: any): string {
    const sKey = Object.keys(oRow || {}).find(k => /^lr_?no$/i.test(k));
    return sKey ? String(oRow[sKey] ?? '').trim() : '';
  }

  // Mobile of a grid row: first column whose name contains "mobile" (same rule used to place the Send column).
  // If the cell holds several numbers (comma / semicolon / slash), the first one is used.
  getRowMobile(oRow: any): string {
    const sKey = Object.keys(oRow || {}).find(k => /mobile/i.test(k));
    if (!sKey) { return ''; }
    const aParts = String(oRow[sKey] ?? '').split(/[,;\/]/).map(s => s.trim()).filter(s => s);
    return aParts.length ? aParts[0] : '';
  }

  // ---------- Helpers ----------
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

  getErrorText(oError: any): string {
    if (!oError) {
      return 'Unknown error';
    }
    if (typeof oError === 'string') {
      return oError;
    }
    return oError?.message || oError?.statusText || 'Unknown error';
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