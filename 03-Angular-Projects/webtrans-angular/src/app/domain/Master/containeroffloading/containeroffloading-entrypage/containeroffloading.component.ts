import { Component, OnInit, Renderer2, ElementRef, ViewChild, ViewChildren, QueryList, Input, Output, EventEmitter } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { ColDef, CellClickedEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_CONTAINER_OFFLOADING';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let oGbVehicleEnableDisableDataMatrix: any = {};
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-containeroffloading',
  templateUrl: './containeroffloading.component.html',
  styleUrls: ['./containeroffloading.component.css']
})
export class ContaineroffloadingComponent implements OnInit {

  @Input() lInModal: boolean = false;
  @Input() nEntityRowId: number = -1;
  sAttachmentBaseUrl: string = '';
  @Output() onSaved = new EventEmitter<void>();
  @Output() onClosed = new EventEmitter<void>();
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChildren('LrNo', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  oDataEntity: any = {};
  oLrGridDetailEmptyRecord: any = {};
  sLrGridDetailEmptyRecord: string = '';
  sDataEntityEmpty: string = '';
  lPageDataLoaded: Promise<boolean>;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  // Head
  sDocNo: string = '';
  sSelectedFileName: string = '';
  sDocTypeCode: string = '1';
  Currentdatetime: string = '';
  sRemarks: string = '';
  aDocumentTypes: any[] = [
    { Code: '1', Text: 'LR Copy' },
    { Code: '2', Text: 'GST Certificate' },
    { Code: '3', Text: 'Container Deposit Proof' },
    { Code: '4', Text: 'Other' }
  ];

  // Uploaded Documents list
  aUploadedDocs: any[] = [];
  selectedFiles: File[] = [];
  isSubmitting: boolean = false;
  editingIndex: number = -1;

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
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      sGbEntityRowId = oGbThis.lInModal ? String(oGbThis.nEntityRowId) : (params['EntityRowId'] ?? '-1');
      oGbThis.sGbEntityRowId = sGbEntityRowId;
    });
    // oGbThis.setEntityRowIdInUrl();
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();
    oGbThis.sDocNo = oGbThis.generateDocNo();
  }

  // ngOnDestroy(): void {
  //   oGbThis.removeEntityRowIdFromUrl();
  // }

  // removeEntityRowIdFromUrl(): void {
  //   const sUrl: string = oGbThis.oRouter.url || '';

  //   if (!/containeroffloadingviewlist/i.test(sUrl) || !/[?&]EntityRowId=/i.test(sUrl)) {
  //     return;
  //   }

  //   oGbThis.oRouter.navigate([], {
  //     relativeTo: oGbThis.oActivatedRoute,
  //     queryParams: { EntityRowId: null },                    
  //     queryParamsHandling: 'merge',                          
  //     replaceUrl: true                                       
  //   });
  // }

  // setEntityRowIdInUrl(): void {
  //   const sCurrent = oGbThis.oActivatedRoute.snapshot.queryParams['EntityRowId'];
  //   if (sCurrent !== undefined && sCurrent !== null && sCurrent !== '') {
  //     return;                                                // URL already has it (e.g. editing an entry)
  //   }
  //   oGbThis.oRouter.navigate([], {
  //     relativeTo: oGbThis.oActivatedRoute,
  //     queryParams: { EntityRowId: '-1' },
  //     queryParamsHandling: 'merge',                          // keeps LegacySessionId
  //     replaceUrl: true                                       // no extra browser-history entry
  //   });
  // }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);

      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      if (!oGbThis.oDataEntity.ContainerAttachments) {
        oGbThis.oDataEntity.ContainerAttachments = [];
      }
      oGbThis.oLrGridDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sLrGridDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      console.log("LrGridEmptyRecord", oGbThis.oLrGridDetailEmptyRecord);
      if (sGbEntityRowId == '-1') {
        oGbThis.oDataEntity.ContainerHead.CreateDt = oGbThis.Currentdatetime;
      }

      if (oGbThis.isEditMode) {
        oGbThis.loadEditModeData();
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });

  }


  async onEditDocument(index: number, oDoc: any): Promise<void> {
    if (!oDoc || oGbThis.isLoading) {
      return;
    }

    if (!oDoc.ImageName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'ImageName is missing for this document.',
        'head'
      );
      return;
    }

    oGbThis.isLoading = true;

    try {
      oGbThis.editingIndex = index;
      oGbThis.sSelectedFileName = oDoc.FileName;
      oGbThis.selectedFiles = [];

      // Fetch the exact saved document using its ImageName.
      const result = await oGbThis.oRafaiMimetypeHandlar.Getimg(
        oDoc.ImageName
      );

      if (!result || !result.success || !result.files?.length) {
        throw new Error(
          result?.errorMsg || 'Saved document was not found.'
        );
      }

      // Match the exact file returned by media storage.
      const sExpectedFileName =
        `${oDoc.ImageName}.${oDoc.FileExt || 'pdf'}`.toLowerCase();

      const oStoredFile = result.files.find((file: any) =>
        String(file.FName || '').trim().toLowerCase() ===
        sExpectedFileName
      );

      if (!oStoredFile?.Bytes) {
        throw new Error(
          `File ${sExpectedFileName} was not returned by media storage.`
        );
      }

      const sBase64 = String(oStoredFile.Bytes)
        .replace(/^data:application\/pdf;base64,/i, '')
        .replace(/\s/g, '');

      const sBinary = atob(sBase64);
      const aBytes = new Uint8Array(sBinary.length);

      for (let i = 0; i < sBinary.length; i++) {
        aBytes[i] = sBinary.charCodeAt(i);
      }

      // Attach the retrieved PDF to the existing document object.
      oDoc.oFile = new File(
        [aBytes],
        oDoc.FileName || sExpectedFileName,
        { type: 'application/pdf' }
      );

      oDoc.IsExisting = true;

      console.log('Retrieved saved Container Offloading PDF:', {
        DOC: oDoc.ImageName,
        Attachmentid: oDoc.Attachmentid,
        ImageName: oDoc.ImageName,
        FileName: oDoc.FileName,
        FileSize: oDoc.oFile.size
      });

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Saved document retrieved successfully.',
        'head'
      );

    } catch (error: any) {
      console.error('Container document retrieval failed:', error);

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        error?.message || 'Failed to retrieve saved document.',
        'head'
      );
    } finally {
      oGbThis.isLoading = false;
    }
  }


  // ---------- WhatsApp : send to selected LR rows ----------

  async sendSelectedLrWhatsApp(): Promise<void> {

    if (oGbThis.isLoading || oGbThis.isSubmitting) {
      return;
    }

    const aSelectedRows: any[] = oGbThis.getSelectedRows();

    if (!aSelectedRows || aSelectedRows.length === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Please select at least one LR from the grid.',
        'detail'
      );
      return;
    }

    const aDocs: any[] = oGbThis.aUploadedDocs || [];

    if (aDocs.length === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Please upload at least one PDF document before sending.',
        'head'
      );
      return;
    }

    if (aDocs.length > oGbThis.nMaxFiles) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        `A maximum of ${oGbThis.nMaxFiles} documents is allowed.`,
        'head'
      );
      return;
    }

    // Build a unique recipient list from the selected grid rows.
    const aRecipients: any[] = [];
    const aSeenLrNumbers = new Set<string>();

    for (const oRow of aSelectedRows) {

      const sLrNo = oGbThis.getRowLrNo(oRow);
      const sMobile = oGbThis.getRowMobile(oRow);

      if (!sLrNo) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'LR No was not found in one of the selected rows.',
          'detail'
        );
        return;
      }

      if (!sMobile) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          `Driver mobile number is missing for LR No ${sLrNo}.`,
          'detail'
        );
        return;
      }

      const sUniqueLrNo = sLrNo.trim().toLowerCase();

      if (aSeenLrNumbers.has(sUniqueLrNo)) {
        continue;
      }

      aSeenLrNumbers.add(sUniqueLrNo);

      aRecipients.push({
        LrNo: sLrNo,
        MobileNo: sMobile
      });
    }

    if (aRecipients.length === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'No valid LR recipients were found.',
        'detail'
      );
      return;
    }

    // Exactly one selected LR: use the existing single-send flow.
    if (aRecipients.length === 1) {

      const oRecipient = aRecipients[0];

      if (!confirm(
        `Send ${aDocs.length} document(s) to ${oRecipient.MobileNo} for LR No ${oRecipient.LrNo}?`
      )) {
        return;
      }

      oGbThis.sendLrWhatsApp(
        oRecipient.LrNo,
        oRecipient.MobileNo,
        aDocs
      );

      return;
    }

    // More than one selected LR: use the new bulk-send flow.
    if (!confirm(
      `Send ${aDocs.length} document(s) to ${aRecipients.length} selected LR recipients? Each driver will receive a separate WhatsApp message.`
    )) {
      return;
    }

    await oGbThis.sendBulkLrWhatsApp(aRecipients, aDocs);
  }


  // ---------- WhatsApp : bulk send API ----------

  async sendBulkLrWhatsApp(aRecipients: any[], aDocs: any[]): Promise<void> {

    if (oGbThis.isLoading || oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isLoading = true;

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      `Preparing PDF documents for ${aRecipients.length} selected LR recipients...`,
      'detail'
    );

    try {

      // Read all common PDFs once.
      const aFiles = await oGbThis.prepareWhatsAppFiles(aDocs);

      const sAttachmentId =
        oGbThis.oDataEntity?.ContainerHead?.Attachmentid ||
        aDocs[0]?.Attachmentid ||
        '';

      const oDataInPackets: any = {
        DocNo: oGbThis.sDocNo,
        Attachmentid: sAttachmentId,
        Message: '',
        Recipients: JSON.stringify(aRecipients),
        Files: JSON.stringify(aFiles)
      };

      console.log('Bulk WhatsApp request:', {
        DocNo: oDataInPackets.DocNo,
        Attachmentid: oDataInPackets.Attachmentid,
        Recipients: aRecipients,
        Files: aFiles.map((oFile: any) => ({
          FileName: oFile.FileName,
          Base64Length: oFile.FileBase64.length
        }))
      });

      oGbThis.oRestApiService.getPostApiResponse('LGT_CONTAINER_OFFLOADING', 'sendBulkLrWhatsApp', oDataInPackets, true,

        (oApiResponse: any) => {

          console.log('sendBulkLrWhatsApp response:', oApiResponse);

          oGbThis.isLoading = false;

          if (oApiResponse && oApiResponse.Result === 1) {

            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              oApiResponse.DataOutPackets?.Message ||
              'Bulk WhatsApp processing completed.',
              'detail'
            );

          } else {

            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              oApiResponse?.ErrorMsg ||
              oApiResponse?.DataOutPackets?.Message ||
              'Unable to process bulk WhatsApp messages.',
              'detail'
            );
          }
        },

        {
          errorCallback: (oError: any) => {

            oGbThis.isLoading = false;

            console.error('Bulk WhatsApp API failed:', oError);

            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              `Bulk WhatsApp send failed: ${oGbThis.getErrorText(oError)}`,
              'detail'
            );
          }
        }
      );

    } catch (error: any) {

      oGbThis.isLoading = false;

      console.error('Bulk WhatsApp document preparation failed:', error);

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        error?.message ||
        'Unable to prepare PDF documents for bulk WhatsApp sending.',
        'detail'
      );
    }
  }


  async prepareWhatsAppFiles(aDocs: any[]): Promise<any[]> {

    if (!Array.isArray(aDocs) || aDocs.length === 0) {
      throw new Error('At least one PDF document is required.');
    }

    const aFiles: any[] = [];

    for (const oDoc of aDocs) {

      let sFileBase64 = oDoc.FileBase64 || '';

      // Newly uploaded PDF: use its existing File object.
      if (!sFileBase64 && oDoc.oFile instanceof File) {

        const oFileData =
          await oGbThis.readFileAsBase64(oDoc.oFile);

        sFileBase64 = oFileData.FileBase64;
      }

      // Saved PDF in edit mode: retrieve using the existing media handler.
      if (!sFileBase64 && oDoc.ImageName) {

        const oResult =
          await oGbThis.oRafaiMimetypeHandlar.Getimg(
            oDoc.ImageName
          );

        if (!oResult || !oResult.success || !oResult.files?.length) {
          throw new Error(
            oResult?.errorMsg ||
            `Unable to retrieve saved PDF ${oDoc.FileName}.`
          );
        }

        const sExpectedFileName =
          `${oDoc.ImageName}.${oDoc.FileExt || 'pdf'}`.toLowerCase();

        const oStoredFile = oResult.files.find((oFile: any) =>
          String(oFile.FName || '').trim().toLowerCase() ===
          sExpectedFileName
        );

        if (!oStoredFile || !oStoredFile.Bytes) {
          throw new Error(
            `PDF content was not returned for ${sExpectedFileName}.`
          );
        }

        sFileBase64 = String(oStoredFile.Bytes);
      }

      if (!sFileBase64) {
        throw new Error(
          `PDF content is unavailable for ${oDoc.FileName || oDoc.ImageName}.`
        );
      }

      const sFileName =
        oDoc.FileName ||
        `${oDoc.ImageName}.${oDoc.FileExt || 'pdf'}`;

      if (!sFileName.toLowerCase().endsWith('.pdf')) {
        throw new Error(`${sFileName} is not a PDF file.`);
      }

      aFiles.push({
        FileName: sFileName,
        FileBase64: String(sFileBase64)
          .replace(/^data:[^;]+;base64,/i, '')
          .replace(/\s/g, '')
      });
    }

    return aFiles;
  }


  cancelEditDocument(): void {
    oGbThis.editingIndex = -1;
    oGbThis.selectedFiles = [];

    const nDocs = oGbThis.aUploadedDocs.length;

    oGbThis.sSelectedFileName =
      nDocs > 0
        ? oGbThis.aUploadedDocs[nDocs - 1].FileName
        : '';

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      'Attachment edit cancelled.',
      'head'
    );
  }

  loadEditModeData(): void {
    const oHead = oGbThis.oDataEntity.ContainerHead;

    if (oHead.ValidityUpto) {
      oHead.ValidityUpto = String(oHead.ValidityUpto).substring(0, 10);
    }

    oGbThis.sDocNo = 'OFL-' + oHead.RowId;

    // Load previously uploaded attachments in edit mode.
    oGbThis.aUploadedDocs = (oGbThis.oDataEntity.ContainerAttachments || [])
      .filter((oAtt: any) =>
        oAtt.DataState?.DBAction !== 3 &&
        !!oAtt.ImageName
      )
      .map((oAtt: any) => {

        const sImageName = String(oAtt.ImageName || '').trim();

        const sExtension = String(oAtt.ImageExtension || 'pdf')
          .replace(/^\./, '')
          .toLowerCase();

        // Original name saved in the database; falls back to the stored name for old rows without one.
        const sOriginalName =
          String(oAtt.FileName || '').trim() || `${sImageName}.${sExtension}`;

        return {
          RowId: oAtt.RowId,
          Attachmentid: oAtt.Attachmentid,
          DataState: oAtt.DataState,
          DocNo: oGbThis.sDocNo,
          FileName: sOriginalName,
          OriginalFileName: sOriginalName,
          FileExt: sExtension,
          FileSize: 0,
          ImageName: sImageName,
          oFile: null,
          IsExisting: true
        };
      });

    const nDocs: number = oGbThis.aUploadedDocs.length;

    oGbThis.sSelectedFileName =
      nDocs > 0
        ? oGbThis.aUploadedDocs[nDocs - 1].FileName
        : '';

    // No attachment should be in replacement mode when the page loads.
    oGbThis.editingIndex = -1;
    oGbThis.selectedFiles = [];

    oGbThis.rowData = (oGbThis.oDataEntity.ContainerDocuments || []).map(
      (oDoc: any) => ({
        RowId: oDoc.LrId?.Code,
        LR_No: oDoc.LrId?.Text ?? oDoc.LrId?.Code,
        Container_No: oDoc.ContainerNo ?? '',
        Driver_Mobile_No: oDoc.DriverMobileNo ?? ''
      })
    );

    oGbThis.setLrGridColumns([
      'LR_No',
      'Container_No',
      'Driver_Mobile_No'
    ]);

    console.log('Edit mode attachments:', oGbThis.aUploadedDocs);
    console.log('Edit mode loaded:', oGbThis.oDataEntity);
  }


  setLrGridColumns(aKeys: string[]): void {
    const dynamicCols: ColDef[] = aKeys.map((key) => ({
      headerName: oGbThis.formatHeaderName(key),
      field: key
    }));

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
  }

  markOrRemove(sListName: string, fnMatch: (oRecord: any) => boolean): void {
    const aList: any[] = oGbThis.oDataEntity[sListName] || [];
    oGbThis.oDataEntity[sListName] = aList.filter((oRecord: any) => {
      if (!fnMatch(oRecord)) {
        return true;
      }
      if (oRecord.RowId > 0) {
        oGbThis.oRafaiOrmWrapper.markDataRecordAsDeleted(oRecord);
        return true;
      }
      return false;
    });
  }

  // ---------- Upload : validates, then uploads through the Employee Master flow ----------

  onFileSelected(oEvent: any): void {
    const oInput = oEvent?.target as HTMLInputElement;
    const oFile: File | undefined = oInput?.files?.[0];

    if (!oFile) {
      return;
    }

    const sExt = (oFile.name.split('.').pop() || '').toLowerCase();

    if (!oGbThis.aAllowedExtensions.includes(sExt)) {
      oGbThis.rejectFile(
        oInput,
        `Unsupported file type. Allowed: ${oGbThis.aAllowedExtensions.join(', ')}.`
      );
      return;
    }

    if (oFile.size > oGbThis.nMaxFileSizeMB * 1024 * 1024) {
      oGbThis.rejectFile(
        oInput,
        `File is too large. Maximum allowed size is ${oGbThis.nMaxFileSizeMB} MB.`
      );
      return;
    }

    if (oFile.size === 0) {
      oGbThis.rejectFile(oInput, 'The selected file is empty.');
      return;
    }

    // Apply the maximum count only when adding a new document.
    if (
      oGbThis.editingIndex < 0 &&
      oGbThis.aUploadedDocs.length >= oGbThis.nMaxFiles
    ) {
      oGbThis.rejectFile(
        oInput,
        `A maximum of ${oGbThis.nMaxFiles} documents is allowed.`
      );
      return;
    }

    // During replacement, exclude the currently selected document.
    const lAlreadyUploaded = oGbThis.aUploadedDocs.some(
      (oDoc: any, i: number) =>
        i !== oGbThis.editingIndex &&
        oDoc.FileName === oFile.name &&
        oDoc.FileSize === oFile.size
    );

    if (lAlreadyUploaded) {
      oGbThis.rejectFile(
        oInput,
        `File ${oFile.name} is already uploaded.`
      );
      return;
    }

    oGbThis.selectedFiles = [oFile];
    oInput.value = '';

    oGbThis.onUploadBulkPOD();
  }


  async onUploadBulkPOD(): Promise<void> {
    await oGbThis.handleFileUpload(oGbThis.selectedFiles);
  }

  async handleFileUpload(files: File[]): Promise<void> {
    if (!files || files.length === 0 || oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    const nEditingIndex: number = oGbThis.editingIndex;
    try {
      if (!oGbThis.oDataEntity.ContainerHead) { oGbThis.oDataEntity.ContainerHead = {}; }
      if (!oGbThis.oDataEntity.ContainerAttachments) { oGbThis.oDataEntity.ContainerAttachments = []; }

      // Attachment id of this entry: created once, then reused for every file
      let attachmentId: string = oGbThis.oDataEntity.ContainerHead.Attachmentid;
      if (!attachmentId) {
        attachmentId = oGbThis.generateAttachmentId();
        oGbThis.oDataEntity.ContainerHead.Attachmentid = attachmentId;
      }

      const uploadCount: number = oGbThis.getNextUploadCount();

      // Rename: <attachmentId>_<n>.<ext>
      const aImageNames: string[] = [];
      const aExtensions: string[] = [];
      const renamedFiles: File[] = files.map((file: File, i: number) => {
        const extension = (file.name.split('.').pop() || '').toLowerCase();
        const sImageName = `${attachmentId}_${uploadCount + i}`;
        aImageNames.push(sImageName);
        aExtensions.push(extension);
        return new File([file], `${sImageName}.${extension}`, {
          type: file.type,
          lastModified: file.lastModified,
        });
      });

      ManageMsgPanel.showScreenMessage(MsgType.Info, 'Uploading file ...', 'head');

      const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(renamedFiles, 'BULK_UPLOAD');
      if (!result.success) {
        ManageMsgPanel.showScreenMessage(MsgType.Error, result.message, 'head');
        return;
      }

      // Upload succeeded: only now add the records

      // Upload succeeded. Now update the attachment records.

      const oOldDoc =
        nEditingIndex >= 0
          ? oGbThis.aUploadedDocs[nEditingIndex]
          : null;

      // If replacing an existing attachment, mark its old database
      // record as deleted so the ORM can process the change.
      if (oOldDoc) {

        const oOldAttachment = (
          oGbThis.oDataEntity.ContainerAttachments || []
        ).find(
          (oAtt: any) => oAtt.ImageName === oOldDoc.ImageName
        );

        if (oOldAttachment) {
          if (Number(oOldAttachment.RowId) > 0) {

            // Keep the record in ContainerAttachments with deleted state
            // so the existing save process can persist the deletion.
            oGbThis.oRafaiOrmWrapper.markDataRecordAsDeleted(
              oOldAttachment
            );

          } else {

            // Unsaved attachment: it can simply be removed.
            oGbThis.oDataEntity.ContainerAttachments =
              oGbThis.oDataEntity.ContainerAttachments.filter(
                (oAtt: any) => oAtt !== oOldAttachment
              );
          }
        }
      }

      // Create the new attachment record.
      files.forEach((oOriginal: File, i: number) => {

        const oNewAttachment = {
          RowId: -Math.floor(Math.random() * 1000000),
          Attachmentid: attachmentId,
          ImageName: aImageNames[i],
          ImageExtension: aExtensions[i],
          FileName: oOriginal.name,
          ParentRowId: -1,
          DataState: { DBAction: 0 }
        };

        oGbThis.oDataEntity.ContainerAttachments.push(oNewAttachment);

        const oDocType = oGbThis.aDocumentTypes.find(
          (oType: any) => oType.Code === oGbThis.sDocTypeCode
        );

        const oNewDoc = {
          DocumentType: {
            Code: oGbThis.sDocTypeCode,
            Text: oDocType ? oDocType.Text : ''
          },
          DocNo: oGbThis.sDocNo,
          IssueDate: new Date(),

          // Show the actual stored filename in the attachment table.
          FileName: oOriginal.name,

          OriginalFileName: oOriginal.name,
          FileExt: aExtensions[i],
          FileSize: oOriginal.size,
          ImageName: aImageNames[i],
          Attachmentid: attachmentId,
          oFile: oOriginal,
          IsExisting: false
        };

        if (nEditingIndex >= 0 && i === 0) {

          // Replace the selected item instead of adding another row.
          oGbThis.aUploadedDocs[nEditingIndex] = oNewDoc;

        } else {

          // Normal new upload.
          oGbThis.aUploadedDocs = [
            ...oGbThis.aUploadedDocs,
            oNewDoc
          ];
        }

        oGbThis.sSelectedFileName = oNewDoc.FileName;
      });

      // Reset replacement mode after successful upload.
      oGbThis.editingIndex = -1;
      oGbThis.selectedFiles = [];

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        nEditingIndex >= 0
          ? 'Document replaced successfully.'
          : `File ${files[0].name} uploaded successfully.`,
        'head'
      );

    } catch (err) {
      console.error('Unexpected upload error:', err);
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Unexpected upload error', 'head');
    } finally {
      oGbThis.isSubmitting = false;
    }
  }

  // Next file number for this entry (max existing + 1), same logic as the reference
  getNextUploadCount(): number {
    const docs: any[] = oGbThis.oDataEntity?.ContainerAttachments || [];
    if (!docs.length) {
      return 1;
    }
    let max = 0;
    docs.forEach((d: any) => {
      if (d.ImageName) {
        const idx = Number(d.ImageName.split('_').pop());
        if (!isNaN(idx)) {
          max = Math.max(max, idx);
        }
      }
    });
    return max + 1;
  }

  // 32-character id used in the server file names
  generateAttachmentId(): string {
    const oCrypto: any = (window as any).crypto;
    if (oCrypto && oCrypto.randomUUID) {
      return oCrypto.randomUUID().replace(/-/g, '');
    }
    return Date.now().toString(16) + Math.random().toString(16).slice(2, 14).padEnd(12, '0');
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
        oGbThis.oLrGridDetailEmptyRecord.LrId.Code = aSelectedRecords[0].Code;
        oGbThis.oLrGridDetailEmptyRecord.LrId.Text = aSelectedRecords[0].Text;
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


  // Adds one ContainerDocuments record per LR row returned by the SP (same pattern as onNewClick).
  addLrToContainerDocuments(aSpRows: any[]): boolean {
    const oLrId = oGbThis.oLrGridDetailEmptyRecord?.LrId;
    if (!oLrId || !oLrId.Code || oLrId.Code === '-1') {
      ManageMsgPanel.showScreenMessage('Warning', 'Please select the LR No from the list.', 'detail');
      return false;
    }
    if (!oGbThis.oDataEntity.ContainerDocuments) {
      oGbThis.oDataEntity.ContainerDocuments = [];
    }

    (aSpRows || []).forEach((oSpRow: any) => {
      const oDetailCopy = JSON.parse(JSON.stringify(oGbThis.oLrGridDetailEmptyRecord));

      if (!oDetailCopy.RowId || oDetailCopy.RowId === 0) {
        oDetailCopy.RowId = -Math.floor(Math.random() * 1000000);
      }

      // LrId from the SP row (RowId / LR_No); keeps the combo value when the SP gives nothing
      const sLrRowId = oGbThis.getSpValue(oSpRow, 'RowId');
      const sLrNoText = oGbThis.getSpValue(oSpRow, 'LrNo');
      if (oDetailCopy.LrId) {
        if (sLrRowId !== null) { oDetailCopy.LrId.Code = sLrRowId; }
        if (sLrNoText !== null) { oDetailCopy.LrId.Text = sLrNoText; }
      }

      oDetailCopy.ContainerNo = oGbThis.getSpValue(oSpRow, 'ContainerNo');
      oDetailCopy.DriverMobileNo = oGbThis.getSpValue(oSpRow, 'DriverMobileNo');

      oDetailCopy.ParentRowId = -1;
      oDetailCopy.DataState = { DBAction: 0, Filtered: false, Valid: true };
      oGbThis.oDataEntity.ContainerDocuments.push(oDetailCopy);
    });

    console.log('ContainerDocuments:', oGbThis.oDataEntity.ContainerDocuments);

    // fresh empty record for the next LR
    oGbThis.oLrGridDetailEmptyRecord = JSON.parse(oGbThis.sLrGridDetailEmptyRecord);
    return true;
  }

  rejectFile(oInput: HTMLInputElement, sMsg: string): void {
    oInput.value = '';
    ManageMsgPanel.showScreenMessage(MsgType.Error, sMsg, 'head');
  }


  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryPartEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryPartEntityGraph },
      sContext = "saveEntityGraph";

    const validationResult = oGbThis.validateForm();

    if (validationResult) {
      if (validationResult.type === 'required') {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select ${validationResult.message}.`,
          'head'
        );
      } else {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          validationResult.message,
          'head'
        );
      }
      oGbThis.isSubmitting = false;
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              oGbThis.onSaved.emit();                                      // CHANGED (router block removed)
              oGbThis.resetPage();
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      },
        {
          errorCallback: (oError: any) => {
            oGbThis.isSubmitting = false;
            ManageMsgPanel.showScreenMessage(MsgType.Error, `Save failed: ${oGbThis.getErrorText(oError)}`, 'head');
          }
        });
    } else {
      oGbThis.isSubmitting = false;
    }
  }

  // Returns null when valid, else { type: 'required' | 'invalid', message }
  validateForm(): { type: string, message: string } | null {
    const sValidity = oGbThis.oDataEntity?.ContainerHead?.ValidityUpto;
    if (!sValidity) {
      return { type: 'required', message: 'Validity Upto date' };
    }
    const dToday = new Date();
    dToday.setHours(0, 0, 0, 0);
    if (new Date(String(sValidity).substring(0, 10) + 'T00:00:00') < dToday) {
      return { type: 'invalid', message: 'Validity Upto cannot be earlier than today.' };
    }
    if (!oGbThis.aUploadedDocs.length) {
      return { type: 'invalid', message: 'Please upload at least one file.' };
    }
    const aAttachments: any[] = (oGbThis.oDataEntity?.ContainerAttachments || []).filter((oAtt: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oAtt));
    if (aAttachments.length !== oGbThis.aUploadedDocs.length) {
      return { type: 'invalid', message: 'Document upload is not complete. Please upload the file again.' };
    }
    if (!oGbThis.rowData.length) {
      return { type: 'invalid', message: 'Please search and add at least one LR No in the grid.' };
    }
    return null;
  }

  // Back to a fresh entry after a successful save
  resetPage(): void {
    oGbThis.sDocNo = oGbThis.generateDocNo();
    oGbThis.sValidityUpto = '';
    oGbThis.sRemarks = '';
    oGbThis.sSelectedFileName = '';
    oGbThis.aUploadedDocs = [];
    oGbThis.rowData = [];
    oGbThis.oDataEntity = {};
    oGbThis.oLrEntry.LrNo = { Code: '-1', Text: null };
    if (oGbThis.nComboSetupStage > 0) {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLrGridDetailEmptyRecord.LrId, 'LrNo', 'LrNo');
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please upload a file to create new Container Offloading entry', 'head');
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please select LR No and click Search to load the details', 'detail');
  }

  // ---------- Uploaded Documents : view / remove ----------
  openDocument(oDoc: any): void {
    if (!oDoc) {
      return;
    }
    if (oDoc.oFile) {
      const sUrl = URL.createObjectURL(oDoc.oFile);
      window.open(sUrl, '_blank');
      setTimeout(() => URL.revokeObjectURL(sUrl), 60000);
      return;
    }
    if (oGbThis.sAttachmentBaseUrl && oDoc.ImageName) {
      window.open(`${oGbThis.sAttachmentBaseUrl}/${oDoc.ImageName}.${oDoc.FileExt}`, '_blank');
      return;
    }
    ManageMsgPanel.showScreenMessage('Warning', 'This saved document cannot be previewed yet.', 'head');
  }

  onRemoveDocument(nIndex: number): void {

    const oDoc = oGbThis.aUploadedDocs[nIndex];

    if (!oDoc) {
      return;
    }

    if (!confirm(`Are you sure you want to remove ${oDoc.FileName}?`)) {
      return;
    }

    if (!oDoc.ImageName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Invalid document or file name',
        'head'
      );
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(
      'BULK_UPLOAD',
      oDoc.ImageName
    ).then((result) => {

      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
        return;
      }

      const aContainerAttachments =
        oGbThis.oDataEntity.ContainerAttachments || [];

      const nAttachmentIndex = aContainerAttachments.findIndex(
        (oAtt: any) => oAtt.ImageName === oDoc.ImageName
      );

      if (nAttachmentIndex !== -1) {
        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
          nAttachmentIndex,
          aContainerAttachments
        );
      }

      oGbThis.aUploadedDocs = oGbThis.aUploadedDocs.filter(
        (oItem: any, i: number) => i !== nIndex
      );

      oGbThis.oDataEntity.ContainerAttachments =
        aContainerAttachments.filter(
          (oAtt: any) => oAtt.ImageName !== oDoc.ImageName
        );

      const nCount = oGbThis.aUploadedDocs.length;

      oGbThis.sSelectedFileName =
        nCount > 0
          ? oGbThis.aUploadedDocs[nCount - 1].FileName
          : '';

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        result.message || `File ${oDoc.FileName} removed successfully.`,
        'head'
      );

    }).catch((error) => {

      console.error('Unexpected error while deleting Container Offloading attachment:', error);

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Failed to delete file',
        'head'
      );

    });
  }

  // ---------- Search / Clear ----------
  onSearchLrEntries(oEvent: any) {
    this.getLrData();
  }

  onClickClear(oEvent: any) {
    oGbThis.rowData = [];
    oGbThis.markOrRemove('ContainerDocuments', () => true);
    oGbThis.oLrGridDetailEmptyRecord = JSON.parse(oGbThis.sLrGridDetailEmptyRecord);
    oGbThis.oLrEntry.LrNo = { Code: '-1', Text: null };
    if (oGbThis.nComboSetupStage > 0) {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLrEntry, 'LrNo', 'LrNo');
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Please select LR No and click Search to load the details', 'detail');
  }

  // ---------- Fetch grid data from SP (selected LR is added to the grid) ----------
  getLrData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sLrNo = (oGbThis.oLrGridDetailEmptyRecord.LrId.Text || '').trim();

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
          if (!oGbThis.addLrToContainerDocuments(aNewRows)) {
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

    const aDocs: any[] = oGbThis.aUploadedDocs || [];

    if (!aDocs.length) {
      ManageMsgPanel.showScreenMessage(
        'Warning',
        'Please upload a file before sending.',
        'head'
      );
      return;
    }

    if (aDocs.length > oGbThis.nMaxFiles) {
      ManageMsgPanel.showScreenMessage(
        'Warning',
        `A maximum of ${oGbThis.nMaxFiles} documents is allowed.`,
        'head'
      );
      return;
    }

    const nTotal = aDocs.reduce(
      (t: number, d: any) => t + (Number(d.FileSize) || 0),
      0
    );

    if (nTotal > oGbThis.nMaxTotalSizeMB * 1024 * 1024) {
      ManageMsgPanel.showScreenMessage(
        'Warning',
        `Total size of documents must be ${oGbThis.nMaxTotalSizeMB} MB or smaller.`,
        'head'
      );
      return;
    }

    const sLrNo = oGbThis.getRowLrNo(oRow);
    const sMobile = oGbThis.getRowMobile(oRow);

    if (!sLrNo) {
      ManageMsgPanel.showScreenMessage(
        'Warning',
        'LR No was not found in the selected row.',
        'detail'
      );
      return;
    }

    if (!sMobile) {
      ManageMsgPanel.showScreenMessage(
        'Warning',
        `Mobile number is not available for LR No ${sLrNo}.`,
        'detail'
      );
      return;
    }

    if (!confirm(
      `Send ${aDocs.length} document(s) as one WhatsApp message to ${sMobile} for LR No ${sLrNo}?`
    )) {
      return;
    }

    oGbThis.sendLrWhatsApp(sLrNo, sMobile, aDocs);
  }


  // ---------- WhatsApp : read files, call API ----------






  async sendLrWhatsApp(
    sLrNo: string,
    sMobile: string,
    aDocs: any[]
  ): Promise<void> {

    if (!Array.isArray(aDocs) || aDocs.length === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Please upload a file before sending.',
        'detail'
      );
      return;
    }

    if (oGbThis.isLoading) {
      return;
    }

    oGbThis.isLoading = true;

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      `Sending WhatsApp message for LR No ${sLrNo} ...`,
      'detail'
    );

    try {

      // Prepare actual PDF content for the backend WaFile model.
      const aFiles = await Promise.all(
        aDocs.map(async (oDoc: any) => {

          let sFileBase64 = oDoc.FileBase64;

          // Newly uploaded documents may not have FileBase64 yet.
          if (!sFileBase64 && oDoc.oFile instanceof File) {
            const oFileData =
              await oGbThis.readFileAsBase64(oDoc.oFile);

            sFileBase64 = oFileData.FileBase64;
          }

          if (!sFileBase64) {
            throw new Error(
              `PDF content is unavailable for ${oDoc.FileName}. Please retrieve the document again.`
            );
          }

          const sFileName =
            oDoc.FileName ||
            `${oDoc.ImageName}.${oDoc.FileExt || 'pdf'}`;

          if (!sFileName.toLowerCase().endsWith('.pdf')) {
            throw new Error(
              `${sFileName} is not a PDF file.`
            );
          }

          return {
            FileName: sFileName,
            FileBase64: String(sFileBase64)
              .replace(/^data:[^;]+;base64,/i, '')
              .replace(/\s/g, '')
          };
        })
      );

      const oDataInPackets: any = {
        LrNo: sLrNo,
        MobileNo: sMobile,
        Message: '',
        DocNo: oGbThis.sDocNo,
        Attachmentid: aDocs[0].Attachmentid,

        // Actual file content, not only attachment metadata.
        Files: JSON.stringify(aFiles)
      };

      console.log('WhatsApp request:', {
        LrNo: sLrNo,
        MobileNo: sMobile,
        DocNo: oGbThis.sDocNo,
        Attachmentid: aDocs[0].Attachmentid,
        Files: aFiles.map((f: any) => ({
          FileName: f.FileName,
          Base64Length: f.FileBase64.length
        }))
      });

      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_CONTAINER_OFFLOADING',
        'sendLrWhatsApp',
        oDataInPackets,
        true,

        (oApiResponse: any) => {

          console.log('sendLrWhatsApp response:', oApiResponse);

          oGbThis.isLoading = false;

          if (oApiResponse && oApiResponse.Result === 1) {

            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              `WhatsApp message sent successfully to ${sMobile} for LR No ${sLrNo}.`,
              'detail'
            );

          } else {

            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              oApiResponse?.ErrorMsg ||
              oApiResponse?.DataOutPackets?.Message ||
              'Unable to send the WhatsApp message.',
              'detail'
            );
          }
        },

        {
          errorCallback: (oError: any) => {

            oGbThis.isLoading = false;

            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              `WhatsApp send failed: ${oGbThis.getErrorText(oError)}`,
              'detail'
            );
          }
        }
      );

    } catch (error: any) {

      oGbThis.isLoading = false;

      console.error('WhatsApp document preparation failed:', error);

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        error?.message || 'Unable to prepare PDF documents for WhatsApp.',
        'detail'
      );
    }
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

  // Reads a value from an SP row by column name, ignoring case and underscores:
  // 'DriverMobileNo' matches Driver_Mobile_No, 'ContainerNo' matches Container_No, 'LrNo' matches LR_No.
  getSpValue(oRow: any, sName: string): string | null {
    const fnNorm = (s: string) => String(s).replace(/_/g, '').toLowerCase();
    const sKey = Object.keys(oRow || {}).find(k => fnNorm(k) === fnNorm(sName));
    if (!sKey) { return null; }
    const oVal = oRow[sKey];
    if (oVal === null || oVal === undefined) { return null; }
    const sVal = String(oVal).trim();
    return sVal === '' ? null : sVal;
  }

  // Mobile of a grid row: first column whose name contains "mobile" (same rule used to place the Send column).
  // If the cell holds several numbers (comma / semicolon / slash), the first one is used.
  // Mobile number of the LHS Driver for the respective LR.
  getRowMobile(oRow: any): string {

    if (!oRow) {
      return '';
    }

    // First priority: exact SP column name.
    const sDriverMobileKey = Object.keys(oRow).find(
      k => k.toLowerCase().replace(/_/g, '') === 'drivermobileno'
    );

    if (!sDriverMobileKey) {
      return '';
    }

    return String(oRow[sDriverMobileKey] ?? '').trim();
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