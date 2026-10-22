import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList, ViewChild } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_CUSTOMER_TICKET';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};

// CONFIRM: route paths must match the app routing module
const sGbEntryRoute: string = '/customerticketentry';
const sGbListRoute: string = '/customerticketlist';

// Max attachment size (file is stored in the VARCHAR(MAX) column as a JSON string). CONFIRM
const nGbMaxAttachmentBytes: number = 5 * 1024 * 1024;

@Component({
  selector: 'app-customer-ticket-entry',
  templateUrl: './customer-ticket-entry.component.html',
  styleUrls: ['./customer-ticket-entry.component.css']
})
export class CustomerTicketEntryComponent implements OnInit {

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oLocalStorageService: LocalStorageService) { }

  @ViewChildren('Customer', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('commentTextarea', { static: false }) commentTextarea?: ElementRef<HTMLTextAreaElement>;
  sUxMsgHead: string = '';
  sUxMsgMode_head: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  oDataEntity: any = {};
  oAppDataLists: any = {};
  oCommentEmptyRecord: any = {};
  isSubmitting: boolean = false;
  oAttachment: any = null; // { FileName, FileType, Data(data URL) } parsed from customerticket.Attachment
  ticketComments: any[] = [];
  newCommentText: string = '';
  isCommentEditMode: boolean = false;
  selectedCommentRowId: number | null = null;

  // Read-only values for the top info bar (ticket_id + audit info).
  // Refreshed only when the record is loaded or after a successful save, so a rejected save
  // (e.g. pre-save validation) never shows a Modified By / Date that was not actually saved.
  oAuditInfo: any = { TicketId: '', CreatedBy: '', CreatedDate: '', ModifiedBy: '', ModifiedDate: '' };

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
    });

    oGbThis.getEntryPageData();
  }

  /**
   * Helper function to safely parse JSON strings or return objects without throwing SyntaxErrors.
   */
  parseJsonSafe(value: any, defaultValue: any = {}): any {
    if (value === null || value === undefined || value === '' || value === 'undefined') {
      return defaultValue;
    }
    if (typeof value === 'object') {
      return value;
    }
    try {
      return JSON.parse(value);
    } catch (e) {
      console.warn('parseJsonSafe caught error for value:', value, e);
      return defaultValue;
    }
  }

   getEntryPageData(oEvent: any): void {

    let sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "CUSTOMER_TICKET_CATEGORY,CUSTOMER_TICKET_STATUS",
      "EntityRowId": sGbEntityRowId
    };
    console.log("EntityRowId", sGbEntityRowId);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"] || '{}');
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"] || '{}');
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"] || '{}');
      const sCommentEmptyRecord = oApiResponse.DataOutPackets["CommentEmptyRecord"];
      if (sCommentEmptyRecord) {
        oGbThis.oCommentEmptyRecord = JSON.parse(sCommentEmptyRecord);
      } else {
        oGbThis.oCommentEmptyRecord = {
          RowId: -1,
          ParentRowId: -1,
          CommentText: '',
          DataState: { DBAction: 0 }
        };
        console.warn('CommentEmptyRecord was not returned. Rebuild and restart the API.');
      }

      oGbThis.normalizeTicketComments();
      console.log("AppDataLists Data", oGbThis.oAppDataLists);

      // Top info bar: Ticket ID + Created / Modified info
      oGbThis.loadAuditInfo();

      // EDIT MODE CHECK
    


      oGbThis.lPageDataLoaded = Promise.resolve(true);


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.customerticket)) {
        ManageMsgPanel.showScreenMessage('info', 'Please enter data to create new entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Selected record is open, data can be modified and saved', oGbThis);

      }

    });
  } 

   onDescriptionInput(oEvent?: any): void {
    const textarea = (oEvent?.target as HTMLTextAreaElement) || oGbThis.descriptionTextarea?.nativeElement;
    if (textarea) {
      textarea.style.height = 'auto';
      oGbThis.resizeCommentTextarea(textarea);
    }
  }

  // New ticket starts with the first status of the CUSTOMER_TICKET_STATUS list. CONFIRM
  setDefaultStatus(): void {
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    if (!oTicket) return;
    const aStatusList: any[] = oGbThis.oAppDataLists?.CUSTOMER_TICKET_STATUS || [];
    const isCreate = oGbThis.oRafaiOrmWrapper?.isDataRecordMarkedAsCreate
      ? oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oTicket)
      : (sGbEntityRowId === '-1');

    if (isCreate && !oGbThis.isCodeSelected(oTicket.Status) && aStatusList.length > 0) {
      oTicket.Status = { Code: aStatusList[0].Code, Text: aStatusList[0].Text };
    }
  }

  //Combo Boxes
  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls && oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack,
        oGbThis.comboDialogResetValueCallBack
      );
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    const isCreate = (oTicket && oGbThis.oRafaiOrmWrapper?.isDataRecordMarkedAsCreate)
      ? oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oTicket)
      : (sGbEntityRowId === '-1');

    if (isCreate) {
      sLoadMsg = "Please enter data to create new Customer Ticket entry";
    } else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForCRM_Ticket':
        if (oGbThis.oDataEntity?.customerticket) {
          oGbThis.oDataEntity.customerticket.Customer = oEmptyFk;
        }
        break;
      default:
    }
    return oPageFkFieldsKeys;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerForCRM_Ticket':
        oSearchDataSpec.CustomSearchParms['nLoginUserRowId'] =
          oGbThis.oLogisticSessionData?.LoginUser?.Code || '';
        break;
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lDataSelected: boolean = (aSelectedRecords && aSelectedRecords.length > 0);
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {
      case 'SelectCustomerForCRM_Ticket':
        if (!oGbThis.oDataEntity.customerticket) {
          oGbThis.oDataEntity.customerticket = {};
        }
        if (!oGbThis.oDataEntity.customerticket.Customer) {
          oGbThis.oDataEntity.customerticket.Customer = { Code: "-1", Text: "" };
        }
        oGbThis.oDataEntity.customerticket.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.customerticket.Customer.Text = aSelectedRecords[0].Text;
        break;
      default:
    }
  }

  onApplistDropchange(sListName: string) {
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    if (!oTicket) return;
    let oField: any = null;
    switch (sListName) {
      case 'CUSTOMER_TICKET_CATEGORY':
        oField = oTicket.Category;
        break;
      case 'CUSTOMER_TICKET_STATUS':
        oField = oTicket.Status;
        break;
      default:
    }
    if (oField && oGbThis.oAppDataLists && oGbThis.oAppDataLists[sListName]) {
      const oOption = (oGbThis.oAppDataLists[sListName] || []).find(
        (option: any) => String(option.Code) === String(oField.Code)
      );
      if (oOption) {
        oField.Text = oOption.Text;
      }
    }
  }

  isCodeSelected(oRef: any): boolean {
    const sCode = String(oRef?.Code ?? '').trim();
    return sCode !== '' && sCode !== '-1' && sCode !== '0';
  }

  normalizeTicketComments(): void {
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    const oRawComments = oGbThis.oDataEntity?.Comments
      || oTicket?.Comments
      || oGbThis.oDataEntity?.CustomerTicketComments
      || [];
    if (Array.isArray(oRawComments)) {
      oGbThis.ticketComments = oRawComments.map((oComment: any, nIndex: number) => ({
        ...oComment,
        RowId: oComment?.RowId ?? -1,
        ParentRowId: oTicket?.RowId ?? oComment?.ParentRowId ?? -1,
        CommentText: oComment?.CommentText || oComment?.Text || oComment?.Comment || oComment?.comment_text || '',
        CreatedByText: oComment?.CreatedByText || oComment?.CreatedBy?.Text || oComment?.CreatedByCode || oComment?.CreatedByName || '',
        CreatedDate: oComment?.CreatedDate || oComment?.created_date || new Date().toISOString(),
        DataState: oComment?.DataState || { DBAction: oComment?.RowId > 0 ? 2 : 0 },
        IsEditing: false
      }));
    } else {
      oGbThis.ticketComments = [];
    }
    if (oGbThis.oDataEntity) {
      oGbThis.oDataEntity.Comments = oGbThis.ticketComments;
    }
  }

  addComment(): void {
    const sCommentText = (oGbThis.newCommentText || '').trim();
    if (!sCommentText) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Please enter a comment before saving it.', 'head');
      return;
    }

    const oNewComment: any = JSON.parse(JSON.stringify(oGbThis.oCommentEmptyRecord));
    oNewComment.RowId = UtilityService.getRandomRowId();
    oNewComment.ParentRowId = oGbThis.oDataEntity?.customerticket?.RowId ?? -1;
    oNewComment.CommentText = sCommentText;
    oNewComment.CreatedBy = {
      Code: oGbThis.oLogisticSessionData?.LoginUser?.Code || '',
      Text: oGbThis.oLogisticSessionData?.LoginUser?.Text || ''
    };
    oNewComment.CreatedByText = oGbThis.oLogisticSessionData?.LoginUser?.Text
      || oGbThis.oLogisticSessionData?.LoginUser?.Code
      || '';
    oNewComment.CreatedDate = new Date().toISOString();
    oNewComment.IsEditing = false;
    oGbThis.ticketComments.push(oNewComment);

    if (oGbThis.oDataEntity) {
      oGbThis.oDataEntity.Comments = oGbThis.ticketComments;
    }

    oGbThis.newCommentText = '';
    oGbThis.adjustCommentTextarea();
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Comment added successfully.', 'head');
  }

  getVisibleTicketComments(): any[] {
    return oGbThis.ticketComments.filter(
      (oComment: any) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oComment)
    );
  }

  canManageComment(oComment: any): boolean {
    const sLoginUserRowId = String(oGbThis.oLogisticSessionData?.LoginUser?.Code ?? '').trim();
    if (!sLoginUserRowId) {
      return false;
    }
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oComment)) {
      return true;
    }
    return String(oComment?.CreatedBy?.Code ?? '').trim() === sLoginUserRowId;
  }

  editComment(oComment: any): void {
    if (!oGbThis.canManageComment(oComment)) {
      return;
    }
    oGbThis.isCommentEditMode = true;
    oGbThis.selectedCommentRowId = oComment.RowId;
    oGbThis.newCommentText = oComment.CommentText || '';
    oGbThis.adjustCommentTextarea();
    if (oGbThis.commentTextarea?.nativeElement) {
      oGbThis.commentTextarea.nativeElement.focus();
      oGbThis.commentTextarea.nativeElement.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }
  }

  updateComment(): void {
    if (!oGbThis.isCommentEditMode || oGbThis.selectedCommentRowId === null) {
      return;
    }
    const oComment = oGbThis.ticketComments.find(
      (c: any) => c.RowId === oGbThis.selectedCommentRowId
    );
    if (!oComment) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Selected comment not found.', 'head');
      oGbThis.cancelCommentEdit();
      return;
    }
    if (!oGbThis.canManageComment(oComment)) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'You are not authorized to edit this comment.', 'head');
      oGbThis.cancelCommentEdit();
      return;
    }
    const sCommentText = (oGbThis.newCommentText || '').trim();
    if (!sCommentText) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Comment text cannot be empty.', 'head');
      return;
    }
    oComment.CommentText = sCommentText;
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oComment);
    if (oGbThis.oDataEntity) {
      oGbThis.oDataEntity.Comments = oGbThis.ticketComments;
    }
    oGbThis.isCommentEditMode = false;
    oGbThis.selectedCommentRowId = null;
    oGbThis.newCommentText = '';
    oGbThis.adjustCommentTextarea();
    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Comment updated successfully.', 'head');
  }

  saveCommentEdit(oComment?: any): void {
    if (oComment && oComment !== oGbThis && oComment.CommentText !== undefined) {
      if (!oGbThis.canManageComment(oComment)) {
        oGbThis.cancelCommentEdit(oComment);
        return;
      }
      const sCommentText = String(oComment.CommentText || '').trim();
      if (!sCommentText) {
        ManageMsgPanel.showScreenMessage(MsgType.Error, 'Comment text cannot be empty.', 'head');
        return;
      }
      oComment.CommentText = sCommentText;
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oComment);
      oComment.IsEditing = false;
      delete oComment.OriginalCommentText;
      if (oGbThis.oDataEntity) {
        oGbThis.oDataEntity.Comments = oGbThis.ticketComments;
      }
      return;
    }
    oGbThis.updateComment();
  }

  cancelCommentEdit(oComment?: any): void {
    if (oComment && oComment.OriginalCommentText !== undefined) {
      oComment.CommentText = oComment.OriginalCommentText;
      oComment.IsEditing = false;
      delete oComment.OriginalCommentText;
    }
    oGbThis.isCommentEditMode = false;
    oGbThis.selectedCommentRowId = null;
    oGbThis.newCommentText = '';
    oGbThis.adjustCommentTextarea();
  }

  deleteComment(oComment: any): void {
    if (!oGbThis.canManageComment(oComment)) {
      return;
    }
    if (oGbThis.selectedCommentRowId === oComment.RowId) {
      oGbThis.cancelCommentEdit();
    }
    const nIndex = oGbThis.ticketComments.indexOf(oComment);
    if (nIndex < 0 || nIndex >= oGbThis.ticketComments.length) {
      return;
    }
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nIndex, oGbThis.ticketComments);
    if (oGbThis.oDataEntity) {
      oGbThis.oDataEntity.Comments = oGbThis.ticketComments;
    }
  }

  saveComment(): void {
    if (oGbThis.isCommentEditMode) {
      oGbThis.updateComment();
    } else {
      oGbThis.addComment();
    }
  }

  onCommentInput(oEvent?: any): void {
    const textarea = (oEvent?.target as HTMLTextAreaElement) || oGbThis.commentTextarea?.nativeElement;
    if (textarea) {
      textarea.style.height = 'auto';
      oGbThis.resizeCommentTextarea(textarea);
    }
  }

  adjustCommentTextarea(): void {
    setTimeout(() => {
      if (oGbThis.commentTextarea?.nativeElement) {
        const textarea = oGbThis.commentTextarea.nativeElement;
        textarea.style.height = 'auto';
        oGbThis.resizeCommentTextarea(textarea);
      }
    });
  }

  resizeCommentTextarea(textarea?: HTMLTextAreaElement | null): void {
    if (!textarea) {
      return;
    }
    const nMinHeight = 180;
    const nMaxHeight = 480;
    const nScrollHeight = textarea.scrollHeight;
    if (nScrollHeight >= nMaxHeight) {
      textarea.style.height = `${nMaxHeight}px`;
      textarea.style.overflowY = 'auto';
    } else if (nScrollHeight <= nMinHeight) {
      textarea.style.height = `${nMinHeight}px`;
      textarea.style.overflowY = 'hidden';
    } else {
      textarea.style.height = `${nScrollHeight}px`;
      textarea.style.overflowY = 'hidden';
    }
  }

  formatCommentDate(oValue: any): string {
    const sValue = String(oValue ?? '').trim();
    if (!sValue || sValue.indexOf('0001-01-01') === 0 || sValue.indexOf('1900-01-01') === 0) {
      return 'Just now';
    }
    return oGbThis.oRafaiOrmWrapper?.formatDisplayDate ? oGbThis.oRafaiOrmWrapper.formatDisplayDate(oValue) : sValue;
  }

  validateForm(): string | null {
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    if (!oTicket) {
      return 'No ticket data found to save.';
    }

    if (!oTicket?.Title || String(oTicket.Title).trim() === '') {
      return 'Please enter Title.';
    }
    if (!oGbThis.isCodeSelected(oTicket.Customer)) {
      return 'Please select Customer.';
    }
    if (!oGbThis.isCodeSelected(oTicket.Category)) {
      return 'Please select Category.';
    }
    if (!oGbThis.isCodeSelected(oTicket.Status)) {
      return 'Please select Status.';
    }
    if (!oTicket.Description || String(oTicket.Description).trim() === '') {
      return 'Please enter Description.';
    }
    return null;
  }

  // Created* fields are stamped for new tickets, Modified* fields for existing tickets
  setAuditFields(): void {
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    if (!oTicket) return;

    const oLoginUser: any = {
      Code: oGbThis.oLogisticSessionData?.LoginUser?.Code,
      Text: oGbThis.oLogisticSessionData?.LoginUser?.Text
    };
    const sCurrentDateTime: string = oGbThis.oRafaiOrmWrapper?.formatInputDateTime
      ? oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date())
      : new Date().toISOString();

    const isCreate = oGbThis.oRafaiOrmWrapper?.isDataRecordMarkedAsCreate
      ? oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oTicket)
      : (sGbEntityRowId === '-1');

    if (isCreate) {
      oTicket.CreatedBy = oLoginUser;
      oTicket.CreatedDate = sCurrentDateTime;
    } else {
      oTicket.ModifiedBy = oLoginUser;
      oTicket.ModifiedDate = sCurrentDateTime;
    }
  }

  onSubmitTicketForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    const sInvalidMsg = oGbThis.validateForm();
    if (sInvalidMsg) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, sInvalidMsg, 'head');
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.isSubmitting = true;
      oGbThis.setAuditFields();
      if (oGbThis.oDataEntity) {
        oGbThis.oDataEntity.Comments = oGbThis.ticketComments;
      }
      const lWasNewTicket = oGbThis.oRafaiOrmWrapper?.isDataRecordMarkedAsCreate
        ? oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity?.customerticket)
        : sGbEntityRowId === '-1';

      let sTicketEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
        oDataInPackets: any = { DataEntity: sTicketEntityGraph },
        sContext = "saveEntityGraph";

      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (!oApiResponse || oApiResponse.Result < 0) {
          const saveError = oApiResponse?.ErrorMsg
            || oApiResponse?.DataOutPackets?.StatusMsg
            || 'Unable to save the customer ticket.';
          console.error('Customer Ticket save failed:', saveError, oApiResponse);
          ManageMsgPanel.showScreenMessage(MsgType.Error, saveError, 'head');
        } else {
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets?.["StatusMsg"] || 'Saved successfully', 'head');
          const rawDataEntity = oApiResponse.DataOutPackets?.['DataEntity'] || oApiResponse.DataOutPackets?.['EntityData'];
          oGbThis.oDataEntity = oGbThis.parseJsonSafe(rawDataEntity, oGbThis.oDataEntity);

          if (!oGbThis.oDataEntity.customerticket && oGbThis.oDataEntity.CustomerTicket) {
            oGbThis.oDataEntity.customerticket = oGbThis.oDataEntity.CustomerTicket;
          }
          const oTicket = oGbThis.oDataEntity.customerticket;
          if (oTicket) {
            oTicket.Customer = oTicket.Customer || { Code: '-1', Text: '' };
            oTicket.Category = oTicket.Category || { Code: '-1', Text: '' };
            oTicket.Status = oTicket.Status || { Code: '-1', Text: '' };
          }

          if (lWasNewTicket) {
            oGbThis.ticketComments = [];
            oGbThis.newCommentText = '';
            oGbThis.isCommentEditMode = false;
            oGbThis.selectedCommentRowId = null;
            oGbThis.adjustCommentTextarea();
          }
          oGbThis.normalizeTicketComments();
          oGbThis.loadAttachment();
          oGbThis.loadAuditInfo();
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets?.["StatusMsg"] || 'Saved successfully', ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                // New entry saved -> reload a blank entry form
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sGbEntryRoute], {
                    queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                  }
                  );
                });
              } else {
                sGbEntityRowId = oApiResponse.DataOutPackets?.["DocRowId"] || sGbEntityRowId;
              }
            });
        }
        oGbThis.isSubmitting = false;
      });
    }
  }

  /* ================= TICKET ID / AUDIT INFO (top info bar, read-only) ================= */
  // Ticket ID comes from ticket_id (TicketId), never from row_id (RowId).
  // New (unsaved) records show blanks; saved records show the values returned by the entity SP.
  loadAuditInfo(): void {
    const oTicket: any = oGbThis.oDataEntity?.customerticket;
    oGbThis.oAuditInfo = { TicketId: '', CreatedBy: '', CreatedDate: '', ModifiedBy: '', ModifiedDate: '' };
    if (!oTicket) {
      return;
    }

    const isCreate = oGbThis.oRafaiOrmWrapper?.isDataRecordMarkedAsCreate
      ? oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oTicket)
      : (sGbEntityRowId === '-1');
    if (isCreate) {
      return;
    }

    oGbThis.oAuditInfo = {
      TicketId: oTicket.TicketId || '',
      CreatedBy: oTicket.CreatedBy?.Text || '',
      CreatedDate: oGbThis.formatAuditDate(oTicket.CreatedDate),
      ModifiedBy: oTicket.ModifiedBy?.Text || '',
      ModifiedDate: oGbThis.formatAuditDate(oTicket.ModifiedDate)
    };
  }

  // Same display formatter the ticket list uses for its date columns
  formatAuditDate(oValue: any): string {
    const sValue: string = String(oValue ?? '').trim();
    // empty / .NET default (0001-01-01) / SQL default (1900-01-01) dates mean "not set"
    if (sValue === '' || sValue.indexOf('0001-01-01') === 0 || sValue.indexOf('1900-01-01') === 0) {
      return '';
    }
    const sFormatted = oGbThis.oRafaiOrmWrapper?.formatDisplayDate
      ? oGbThis.oRafaiOrmWrapper.formatDisplayDate(oValue)
      : sValue;
    return sFormatted || '';
  }

  /* ================= ATTACHMENT ================= */
  loadAttachment(): void {
    oGbThis.oAttachment = null;
    const sAttachment: any = oGbThis.oDataEntity?.customerticket?.Attachment;
    if (sAttachment) {
      if (typeof sAttachment === 'object') {
        oGbThis.oAttachment = sAttachment;
      } else {
        try {
          oGbThis.oAttachment = JSON.parse(sAttachment);
        } catch (oError) {
          console.error('Invalid attachment data', oError);
        }
      }
    }
  }

  onAttachmentClick(oEvent: any): void {
    // allows re-selecting the same file after removing it
    oEvent.target.value = '';
  }

  onAttachmentSelected(oEvent: any): void {
    const oFile: File = oEvent.target.files && oEvent.target.files[0];
    if (!oFile) {
      return;
    }
    if (oFile.size > nGbMaxAttachmentBytes) {
      oEvent.target.value = '';
      ManageMsgPanel.showScreenMessage(MsgType.Error,
        'Attachment size must not exceed ' + (nGbMaxAttachmentBytes / (1024 * 1024)) + ' MB.', 'head');
      return;
    }
    const oReader = new FileReader();
    oReader.onload = () => {
      oGbThis.oAttachment = { FileName: oFile.name, FileType: oFile.type, Data: String(oReader.result) };
      if (oGbThis.oDataEntity?.customerticket) {
        oGbThis.oDataEntity.customerticket.Attachment = JSON.stringify(oGbThis.oAttachment);
      }
    };
    oReader.onerror = () => {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Unable to read the selected file.', 'head');
    };
    oReader.readAsDataURL(oFile);
  }

  onRemoveAttachment(): void {
    if (window.confirm('Are you sure you want to remove the attachment?')) {
      oGbThis.oAttachment = null;
      if (oGbThis.oDataEntity?.customerticket) {
        oGbThis.oDataEntity.customerticket.Attachment = '';
      }
    }
  }

  onDownloadAttachment(): void {
    if (!oGbThis.oAttachment?.Data) {
      return;
    }
    const oLink = document.createElement('a');
    oLink.href = oGbThis.oAttachment.Data;
    oLink.download = oGbThis.oAttachment.FileName || 'attachment';
    oLink.click();
  }

  onClickGoToViewList(): void {
    this.oRouter.navigate(
      [sGbListRoute],
      {
        queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
      }
    );
  }

  onClickGoToTicketEntry(oEvent: any, sEntityRowId: any) {
    // Navigate to a temporary route, then back to the entry route
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sGbEntryRoute], {
        queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
      }
      );
    });
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (oGbThis) {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};