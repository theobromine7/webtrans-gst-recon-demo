import { Component, Input, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, EventEmitter, Output } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ChangeDetectorRef } from '@angular/core';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType, ObjectDateTime } from 'src/app/framework/core/core-models';
import { Modal } from 'bootstrap';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { PurchaseOrderComponent } from '../../PurchaseOrder/purchase-orderEntry/purchase-orderEntry.component';
// import { GeneralStateService } from 'src/app/framework/core/general-state.service';
import { GeneralStateService } from 'src/app/framework/core/general-state-service.service';
import { RequisitionPrintComponent } from 'src/app/Components/Print/requisition-print/requisition-print.component';
// import { RequisitionPrintComponentComponent } from 'src/app/Components/Print/requisition-print-component/requisition-print-component.component';
//import Swal from 'sweetalert2';
let sGbComponentId = 'LGT_Requisition'
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let sGbEntityJobCardRowId: string = '-1';
let ManageMsgPanel: any = {};
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };
@Component({
  selector: 'app-part-requisition-entry',
  templateUrl: './part-requisition-entry.component.html',
  styleUrls: ['./part-requisition-entry.component.css']
})
export class PartRequisitionEntryComponent implements OnInit {

  @Output() recordAdded = new EventEmitter<any>();
  @Output() close = new EventEmitter<void>();
  @Input() entityRowId: string = null;
  @Input() legacySessionId: string = null;
  // @Input() tripid: number = -1;
  @Input() jobNumber: number = -1;
  @Input() jobCardRowId: number = -1;
  @Input() triptext: string = null;
  @Input() vehicleNo: string = null;
  @Input() vehicleId: string = null;
  @Input() isModal: boolean = false;
  @ViewChildren('JobCardNo,PoNumber,VehicleNo,PartNo,JobCard', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsgMode_detail: string = ''; sUxMsgMode_partdetail: string = ''; sUxMsgMode_parthead: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgPartDetail: string = ''; sUxMsgPartHead: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  isAdmin: boolean = false;
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  /* Each page will have these data sets by sure just change 'oDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  poNumber: string = '-1';
  oRequisionDetailEmptyRecord: any = {};
  sRequisionDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  addToPOList: any[] = [];
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private cdr: ChangeDetectorRef,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private ogeneralStateService: GeneralStateService,
    public dialog: MatDialog) { }
  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    if (this.isModal) {

      sGbEntityRowId = this.entityRowId || '-1';
      sGbLegacySessionId = this.legacySessionId || '';

      oGbThis.fromManageAsset = false;

    } else {
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        sGbEntityRowId = params['EntityRowId'],
          sGbLegacySessionId = params['LegacySessionId'],
          sGbEntityJobCardRowId = params['EntityJobCardRowId'];
        oGbThis.poNumber = params['PoNumber'];
      });
    }
    oGbThis.isAdmin = oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    // if (sGbEntityRowId) {
    //    if (sGbEntityJobCardRowId === '-1') {
    //     sGbEntityRowId = sGbEntityRowId;
    //     oGbThis.getEntryPageData();
    //   } else {
    //     // Case where EntityIndentRowId exists and is not -1
    //     oGbThis.getEntryPageDataJobCardForRequisition();
    //   }
    // }
    // else 
    if (sGbEntityRowId) {
      // Case where EntityRowId is present
      oGbThis.getEntryPageData();
    } else {
      console.error("No valid identifiers found in query parameters.");
    }
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "REQUISION_STATUS,PARTS_REQUIRED,PO_STATUS,REQUISITION_STOCK_STATUS",
      "EntityRowId": sGbEntityRowId
      //"flag": "1"
    };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oRequisionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["RequisionDetailEmptyRecord"]);
      oGbThis.sRequisionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["RequisionDetailEmptyRecord"]);
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oRequisionDetailEmptyRecord);
      if (oGbThis.poNumber) {
        oGbThis.oDataEntity.Requisition.PoNumber = oGbThis.poNumber;
        //console.log('poNumber', oGbThis.poNumber)
      }
      if (sGbEntityRowId === '-1') {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.Requisition.RequisitionDate);
        oGbThis.oDataEntity.Requisition.RequisitionDate = fullDateTime.split('T')[0];
        oGbThis.oDataEntity.Requisition.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.Requisition.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.Requisition.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        if (
          oGbThis.jobCardRowId &&
          Number(oGbThis.jobCardRowId) > 0 &&
          oGbThis.jobNumber
        ) {
          oGbThis.oDataEntity.Requisition.JobCard = {
            Code: String(oGbThis.jobCardRowId),
            Text: String(oGbThis.jobNumber)
          };

          console.log(
            'Default Job Card:',
            oGbThis.oDataEntity.Requisition.JobCard
          );
        }
        const defaultREQUISION_OPSSTATUS = oGbThis.oAppDataLists.REQUISION_STATUS.find(option => option.Text === 'Requested');
        if (defaultREQUISION_OPSSTATUS) {
          oGbThis.oDataEntity.Requisition.ReqStatusId.Code = defaultREQUISION_OPSSTATUS.Code;
          oGbThis.oDataEntity.Requisition.ReqStatusId.Text = defaultREQUISION_OPSSTATUS.Text;
        }
      }
      else {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.Requisition.RequisitionDate);
        oGbThis.oDataEntity.Requisition.RequisitionDate = fullDateTime.split('T')[0];
        oGbThis.oDataEntity.Requisition.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.Requisition.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.Requisition.UpdatedDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.Requisition?.UpdatedDate))?.split('T')[0];
        oGbThis.oDataEntity.Requisition.ApprovedDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.Requisition?.ApprovedDate))?.split('T')[0];
        oGbThis.setActionButtonsOnEditLoad();
        //uncomment this
        oGbThis.GetPartImages(oGbThis.oDataEntity.RequisitionDetails);
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }
  async GetPartImages(requisitionDetails: any[]): Promise<void> {
    if (!Array.isArray(requisitionDetails) || requisitionDetails.length === 0) {
      return;
    }
    for (const row of requisitionDetails) {
      // ✅ Skip deleted part rows
      if (row?.DataState?.DBAction === 3) {
        row.ImagePaths = [];
        continue;
      }
      // const partNo = row?.PartNo?.Text;
      const attachmentId = row?.Attachmentid;
      if (!attachmentId) {
        row.ImagePaths = [];
        continue;
      }
      try {
        // ⚠️ API already returns files for this DOC
        const result = await oGbThis.oRafaiMimetypeHandlar.Getimg(attachmentId);
        if (result.success) {
          row.ImagePaths = (result.files || []).filter((img: any) => {
            if (img?.DataState?.DBAction === 3) {
              return false;
            }
            const fileName = (img.FName || '').toString();
            // 🔥 EXACT MATCH with save rule
            return fileName.startsWith(`${attachmentId}_`);
          });
          console.log('Images for row1:', row.ImagePaths);
        } else {
          row.ImagePaths = [];
          console.error(`Failed to load images for ${attachmentId}`, result.errorMsg);
        }
      } catch (error) {
        row.ImagePaths = [];
        console.error(`Error loading images for ${attachmentId}`, error);
      }
    }
  }
  isRequisitionClosed(): boolean {
    return this.oDataEntity?.Requisition?.ReqStatusId?.Text === 'Close' || this.oDataEntity?.Requisition?.ReqStatusId?.Text === 'Approved';
  }
  onApproveClick(event: any): void {
    const defaultREQUISION_OPSSTATUS = oGbThis.oAppDataLists.REQUISION_STATUS.find(option => option.Text === 'Approved');
    if (defaultREQUISION_OPSSTATUS) {
      oGbThis.oDataEntity.Requisition.ReqStatusId.Code = defaultREQUISION_OPSSTATUS.Code;
      oGbThis.oDataEntity.Requisition.ReqStatusId.Text = defaultREQUISION_OPSSTATUS.Text;
      oGbThis.oDataEntity.Requisition.RequisionStatus.Code = defaultREQUISION_OPSSTATUS.Code;
      oGbThis.oDataEntity.Requisition.RequisionStatus.Text = defaultREQUISION_OPSSTATUS.Text;
    }
    oGbThis.oDataEntity.Requisition.ApprovedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.Requisition.ApprovedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
    const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.oDataEntity.Requisition.ApprovedDate = fullDateTime.split('T')[0];
    this.onSubmitRequisitionForm(event, 'APPROVE');
  }
  isApproved(): boolean {
    return this.oDataEntity?.Requisition?.ReqStatusId?.Text === 'Approved';
  }

  setActionButtonsOnEditLoad(): void {
    const details = this.oDataEntity?.RequisitionDetails || [];
    details.forEach((row: any) => {
      const status = row?.ReqDetailStatus?.Text;
      const reqQty = Number(row?.Quantity) || 0;
      // const reqQty = Number(row?.IssueQuantity) || 0;
      const stockQty = Number(row?.AvailableQty) || 0;
      const outOfStock = oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS?.find(x => x.Text === 'Out of Stock');
      if (
        !row.ReqDetailStockStatus?.Code ||
        row.ReqDetailStockStatus.Code === '-1'
      ) {
        row.ReqDetailStockStatus = {
          Code: outOfStock?.Code,
          Text: 'Out of Stock'
        };
      }
      // Reset defaults
      row.ActionCode = '';
      row.ActionText = '';
      // Skip Issued rows
      if (status === 'Issued') return;
      // Determine if Add to PO is allowed for this row
      const canShowAddToPO = !row.IsAddedToPO && (status === 'Initiated' || status === 'Requested');
      const isWithoutJobCard =
        !this.oDataEntity?.Requisition?.JobCardNo?.Code ||
        this.oDataEntity?.Requisition?.JobCardNo?.Code === '-1';
      if (canShowAddToPO) {
        // WITHOUT JOBCARD -> Always Add To PO
        row.ActionCode = 'ADD_TO_PO';
        row.ActionText = 'ADD_TO_PO';
      }
      else if (stockQty >= reqQty && reqQty > 0) {
        row.ActionCode = 'ISSUE';
        row.ActionText = 'ISSUE';
      }
      else if (canShowAddToPO) {
        row.ActionCode = 'ADD_TO_PO';
        row.ActionText = 'ADD_TO_PO';
      }
    });
  }
  getEntryPageDataJobCardForRequisition(): void {
    let lReadyToCallApi = false, sContext = 'getEntityGraph_jobcard_for_requisition';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "REQUISION_STATUS,PO_STATUS,REQUISITION_STOCK_STATUS,PARTS_REQUIRED",
      "EntityRowId": sGbEntityJobCardRowId
      //"flag": "1"
    };
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oRequisionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["RequisionDetailEmptyRecord"]);
      oGbThis.sRequisionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["RequisionDetailEmptyRecord"]);
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oRequisionDetailEmptyRecord);
      if (sGbEntityRowId === '-1') {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.Requisition.CreatedDate);
        oGbThis.oDataEntity.Requisition.CreatedDate = fullDateTime.split('T')[0];
        oGbThis.oDataEntity.Requisition.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.Requisition.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.Requisition.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        const defaultREQUISION_OPSSTATUS = oGbThis.oAppDataLists.REQUISION_STATUS.find(option => option.Text === 'Approval Pending');
        if (defaultREQUISION_OPSSTATUS) {
          oGbThis.oDataEntity.Requisition.ReqStatusId.Code = defaultREQUISION_OPSSTATUS.Code;
          oGbThis.oDataEntity.Requisition.ReqStatusId.Text = defaultREQUISION_OPSSTATUS.Text;
        }
      }

      // const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.Requisition.CreatedDate);
      // oGbThis.oDataEntity.Requisition.CreatedDate = fullDateTime.split('T')[0];
      // oGbThis.oDataEntity.Requisition.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      //   oGbThis.oDataEntity.Requisition.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      //   oGbThis.oDataEntity.Requisition.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;

      //   const defaultREQUISION_OPSSTATUS = oGbThis.oAppDataLists.REQUISION_STATUS.find(option => option.Text === 'Approval Pending');
      //   if (defaultREQUISION_OPSSTATUS) {
      //     oGbThis.oDataEntity.Requisition.ReqStatusId.Code = defaultREQUISION_OPSSTATUS.Code;
      //     oGbThis.oDataEntity.Requisition.ReqStatusId.Text = defaultREQUISION_OPSSTATUS.Text;
      //   }

      // oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(oGbThis.oDataEntity.Requisition);
      // oGbThis.oDataEntity.oRequisionDetailEmptyRecord.forEach(element => {
      //   oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(element);
      // });
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }


  ngOnDestroy() {

  }


  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  onRequisitionPrintClick(): void {
    if (!sGbEntityRowId || sGbEntityRowId === '-1') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Please save the entry before printing the Requisition.',
        'head'
      );
      return;
    }
    oGbThis.openRequisitionPrint(sGbEntityRowId);
  }
  openRequisitionPrint(id: string): void {
    if (!id || id === '') return;
    const dialogConfig = new MatDialogConfig();
    dialogConfig.width = '80vw';
    dialogConfig.autoFocus = false;
    dialogConfig.panelClass = 'custom-dialog-container';
    dialogConfig.data = { ID: id };
    this.dialog.open(RequisitionPrintComponent, dialogConfig);
  }
  isAddToPOVisible(item: any): boolean {
    const hasPO = item.PoNumber && item.PoNumber.Code > 0;
    return item.ActionText === 'ADD_TO_PO'
      && !item.IsAddedToPO
      && !hasPO
      && !this.isNewMode;
  }
  isAssetCategoryVisible(detail: any): boolean {
    //console.log("Detail",detail);
    return detail?.ItemNature?.Text !== 'Goods' && (detail?.ReqDetailStockStatus?.Text).toLowerCase() == 'in stock' && detail?.ParentRowId > 0;
  }
  InventoryItemList: any[] = [];
  SelectedInventoryItems: any[] = [];
  sItemSearchText: string = '';
  selectedDetailRow: any = null;
  saveSelectedItems1(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        "nVehicleRowid": oGbThis.oDataEntity.Requisition.VehicleNo.Code,
        "nInventoryRowid": oGbThis.oDataEntity.Requisition.VehicleNo.Code,
        "nCategoryRowid": oGbThis.oDataEntity.Requisition.VehicleNo.Code,
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_postsave_selectedrecord",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    console.log('oInputParms:', oInputParms);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse) {
          console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
          this.InventoryItemList = oApiResponse.oDataOutPackets.Result1 || [];
        } else {
          console.error('No API response received');
        }
      }
    );
  }
  saveSelectedItems(): void {
    const aSelectedItems = this.getSelectedItems();
    if (!aSelectedItems || aSelectedItems.length === 0) {
      console.error('No items selected');
      return;
    }
    const sInventoryRowIds = aSelectedItems.map((x: any) => x.InventoryCode).join(',');
    const nCategoryRowid = aSelectedItems[0].CategoryName_Code;
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        "nVehicleRowid": oGbThis.oDataEntity.Requisition.VehicleNo.Code,
        "nInventoryRowid": sInventoryRowIds,
        "nCategoryRowid": nCategoryRowid,
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_postsave_selectedrecord",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "true"
      };
    console.log('oInputParms:', oInputParms);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse) {
          console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
          alert('Asset Allocation Saved successfully for selected item');
          this.closeAllModals();
        } else {
          console.error('No API response received');
          alert('Could not save asset allocation. Please try again.');
        }
      }
    );
  }

  closeAllModals(): void {
    document.querySelectorAll('.modal.show').forEach((modalEl: any) => {
      const instance = (window as any).bootstrap?.Modal?.getInstance(modalEl)
        ?? (window as any).bootstrap?.Modal?.getOrCreateInstance(modalEl);
      instance?.hide();
    });
    document.querySelectorAll('.modal-backdrop').forEach((el) => el.remove());
    document.body.classList.remove('modal-open');
    document.body.style.removeProperty('overflow');
    document.body.style.removeProperty('padding-right');
  }

  getInventoryItemsData(oDetailsList: any): void {
    console.log("oDetailsList", oDetailsList)
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        "nRowId": oDetailsList?.ItemDescription,
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getItemList_for_requesation",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('oInputParms:', oInputParms);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse) {
          console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
          //const result = oApiResponse.oDataOutPackets.Result1;
          this.InventoryItemList = oApiResponse.oDataOutPackets.Result1 || [];

          this.InventoryItemList.forEach((x: any) => {
            x.IsSelected = false;
          });

          this.openItemsubtypeEntryModal(oDetailsList);

        } else {
          console.error('No API response received');
        }
      }
    );
  }


  openItemsubtypeEntryModal(oDetailsList: any): void {
    this.selectedDetailRow = oDetailsList;
    // ✅ Reset all selections first
    this.InventoryItemList.forEach((x: any) => x.IsSelected = false);
    // ✅ Re-select previously assigned items
    if (this.selectedDetailRow?.AssignedItems) {
      const assignedIds = this.selectedDetailRow.AssignedItems
        .split(',')
        .map((x: string) => x.trim());
      this.InventoryItemList.forEach((item: any) => {
        item.IsSelected = assignedIds.includes(item.row_id.toString());

      });
    }
    const modalEl = document.getElementById('AssetSubTypeModal');
    const modal = new (window as any).bootstrap.Modal(modalEl);
    modal.show();
  }
  selectedInventoryTab: string = 'available';
  getSelectedItems() {
    return this.InventoryItemList.filter(x => x.IsSelected);
  }

  toggleAllItems(event: any): void {
    const isChecked = event.target.checked;
    this.InventoryItemList.forEach((x: any) => {
      x.IsSelected = isChecked;
    });
  }
  getFilteredInventoryItems1(): any[] {
    if (!this.sItemSearchText) {
      return this.InventoryItemList;
    }
    const searchText = this.sItemSearchText.toLowerCase();
    return this.InventoryItemList.filter((x: any) =>
      (x.item_name || '').toLowerCase().includes(searchText) ||
      (x.item_code || '').toLowerCase().includes(searchText)
    );
  }
  getFilteredInventoryItems(): any[] {
    if (!this.sItemSearchText || this.sItemSearchText.trim() === '') {
      return this.InventoryItemList;
    }
    const searchText = this.sItemSearchText.trim().toLowerCase();
    return this.InventoryItemList.filter((item: any) =>
      (item.ITEM_NAME || '').toString().toLowerCase().includes(searchText) ||
      (item.Part_no || '').toString().toLowerCase().includes(searchText) ||
      (item.SerialNo || '').toString().toLowerCase().includes(searchText) ||
      (item.ModelNo || '').toString().toLowerCase().includes(searchText) ||
      (item.CategoryName_Text || '').toString().toLowerCase().includes(searchText)
    );
  }
  onClickGeneratePO() {
    if (!this.addToPOList || this.addToPOList.length === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please add at least one part item before generating PO.`,
        'partdetail'
      );
      return;
    }
    oGbThis.ogeneralStateService.set('PO_ITEMS', oGbThis.addToPOList);
    //const po_rowid=oGbThis.oDataEntity?.Requisition?.PoNumber?.Code??'-1'
    // const po_rowid=oGbThis.oDataEntity?.RequisitionDetails?.PoNumber?.Code??'-1'
    oGbThis.onClickGoToPurchaseOrder('-1');
  }

  onClickAddPartItems() {

    const invalidField = oGbThis.ValidationsForPartDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'partdetail');
      return;
    }

    // Default status
    oGbThis.oRequisionDetailEmptyRecord.ReqDetailStatus = {
      Code: oGbThis.oAppDataLists.PARTS_REQUIRED.find(x => x.Text === 'Initiated')?.Code,
      Text: 'Initiated'
    };

    // ================================
    // 🔹 ADD / UPDATE RECORD
    // ================================
    const existingIndex = oGbThis.oDataEntity.RequisitionDetails.findIndex(
      record => record.RowId === oGbThis.oRequisionDetailEmptyRecord.RowId
    );

    // if (existingIndex === -1) {

    //   const newRecord = { ...oGbThis.oRequisionDetailEmptyRecord };

    //   newRecord.RowId = newRecord.RowId || (oGbThis.oDataEntity.RequisitionDetails.length + 1);
    //   if (sGbEntityRowId !== '-1') {
    //     // Update parent row reference
    //     newRecord.JobCardRowId = oGbThis.oDataEntity?.JobCardHead?.RowId;
    //     newRecord.ParentRowId = oGbThis.oDataEntity?.Requisition?.RowId;
    //   }
    //   // 🔥 ENSURE ISSUE QTY EXISTS
    //   newRecord.IssueQuantity = Number(newRecord.IssueQuantity) || 0;

    //   // 🔥 CALL RECALCULATION HERE
    //   oGbThis.recalculateAmount(newRecord);

    //   oGbThis.oDataEntity.RequisitionDetails.push(newRecord);
    //   console.log('oGbThis.oDataEntity.RequisitionDetails', oGbThis.oDataEntity.RequisitionDetails);
    // }

    if (existingIndex === -1) {

      const newRecord = { ...oGbThis.oRequisionDetailEmptyRecord };

      newRecord.RowId = newRecord.RowId || (oGbThis.oDataEntity.RequisitionDetails.length + 1);

      // Generate unique Attachment ID for this part
      newRecord.Attachmentid = this.generateAttachmentId();

      if (sGbEntityRowId !== '-1') {
        newRecord.JobCardRowId = oGbThis.oDataEntity?.JobCardHead?.RowId;
        newRecord.ParentRowId = oGbThis.oDataEntity?.Requisition?.RowId;
      }

      newRecord.IssueQuantity = Number(newRecord.IssueQuantity) || 0;
      oGbThis.recalculateAmount(newRecord);

      oGbThis.oDataEntity.RequisitionDetails.push(newRecord);
    } else {

      // 🔥 ENSURE ISSUE QTY EXISTS
      oGbThis.oRequisionDetailEmptyRecord.IssueQuantity =
        Number(oGbThis.oRequisionDetailEmptyRecord.IssueQuantity) || 0;

      // 🔥 CALL RECALCULATION HERE
      oGbThis.recalculateAmount(oGbThis.oRequisionDetailEmptyRecord);

      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(
        oGbThis.oRequisionDetailEmptyRecord
      );

      oGbThis.oDataEntity.RequisitionDetails[existingIndex] = {
        ...oGbThis.oRequisionDetailEmptyRecord
      };
    }

    // ================================
    // 🔹 UI RESET
    // ================================
    oGbThis.ispartEditMode = false;
    oGbThis.oRequisionDetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.sRequisionDetailEmptyRecord));

    oGbThis.oRequisionDetailEmptyRecord.ReqDetailStatus = { Code: '-1', Text: '' };

    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oRequisionDetailEmptyRecord, 'PartNo', 'PartNo');

    oGbThis.selectedPartImageFile = null;

    ManageMsgPanel.showScreenMessage(MsgType.Info, 'Part added successfully', 'partdetail');
  }

  onClickIssue(oDetailsList: any): void {
    try {
      if (!oDetailsList) { return; }
      const isWithoutJobCard =
        !this.oDataEntity?.Requisition?.JobCardNo?.Code ||
        this.oDataEntity?.Requisition?.JobCardNo?.Code === '-1';
      if (isWithoutJobCard) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Purchase Order is mandatory for Requisition without Job Card.',
          'partdetail'
        );
        return;
      }
      const reqQty = Number(oDetailsList.Quantity) || 0;
      const stockQty = Number(oDetailsList.AvailableQty) || 0;
      if (reqQty <= 0) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Requested quantity must be greater than zero.',
          'partdetail'
        );
        return;
      }
      if (stockQty <= 0) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          'Stock not available. Please add to PO.',
          'partdetail'
        );
        return;
      }
      // Issue qty (full or partial)
      const issueQty = Math.min(reqQty, stockQty);
      oDetailsList.IssueQuantity = issueQty;
      // STATUS & STOCK STATUS
      if (issueQty === reqQty) {
        // Full issue
        oDetailsList.ReqDetailStatus = {
          Code: oGbThis.oAppDataLists.PARTS_REQUIRED.find(x => x.Text === 'IssueInitiated')?.Code,
          Text: 'IssueInitiated'
        };
        oDetailsList.ReqDetailStockStatus = {
          Code: oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS.find(x => x.Text === 'In Stock')?.Code,
          Text: 'In Stock'
        };
        oDetailsList.ActionCode = 'ISSUE';
        oDetailsList.ActionText = '';
      }
      else {
        // Partial issue
        oDetailsList.ReqDetailStockStatus = {
          Code: oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS.find(x => x.Text === 'Low Stock')?.Code,
          Text: 'Low Stock'
        };
        oDetailsList.ReqDetailStatus = {
          Code: oGbThis.oAppDataLists.PARTS_REQUIRED.find(x => x.Text === 'Ordered')?.Code,
          Text: 'Ordered'
        };
        oDetailsList.ActionCode = 'ADD_TO_PO';
        oDetailsList.ActionText = 'ADD_TO_PO';
      }
      // Amount recalculation
      oDetailsList.Amount = issueQty * (Number(oDetailsList.Rate) || 0);
      // Mark record updated
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oDetailsList);
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        `Issued ${issueQty} parts successfully.`,
        'partdetail'
      );

    } catch (ex: any) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        ex.message || 'Error while issuing part.',
        'partdetail'
      );
    }
  }


  isIssueQtyDisabled(item: any): boolean {
    const isEditMode = !!this.oDataEntity?.Requisition?.RowId;
    const isIssued = item?.ReqDetailStatus?.Text === 'Issued';
    const isOutOfStock = item?.ReqDetailStockStatus?.Text === 'Out of Stock';
    // Disable only in these cases
    return ((isEditMode && isIssued) || isOutOfStock);
  }

  isActionDisabledByStatus(row: any, action: 'edit' | 'delete'): boolean {
    const status = row?.ReqDetailStatus?.Text;
    const parentRowId = this.oDataEntity?.Requisition?.ParentRowId;
    // console.log(parentRowId);
    // if (parentRowId && parentRowId !== 0) {
    //   if (action === 'edit') {

    //     return true;
    //   }
    //   if (action === 'delete') {
    //     return true;
    //   }
    // }

    // 🔒 Child requisition → always disabled
    if (parentRowId && parentRowId !== 0) {
      return true;
    }
    // 🔒 Issued items in main requisition → disabled
    if (status === 'Issued' || status === 'Ordered') {
      return true;
    }
    // ✅ Otherwise allowed
    return false;
  }

  onClickAddToPO(oDetailsList: any): void {
    try {
      if (!oDetailsList) { return; }
      const reqQty = Number(oDetailsList.Quantity) || 0;
      const issuedQty = Number(oDetailsList.IssueQuantity) || 0;
      const stockQty = Number(oDetailsList.AvailableQty) || 0;
      // const pendingQty = Math.max(reqQty - issuedQty, 0);
      const isWithoutJobCard =
        !this.oDataEntity?.Requisition?.JobCardNo?.Code ||
        this.oDataEntity?.Requisition?.JobCardNo?.Code === '-1';

      const pendingQty = isWithoutJobCard
        ? reqQty
        : Math.max(reqQty - issuedQty, 0);
      oDetailsList.ReqDetailStockStatus = oDetailsList.ReqDetailStockStatus?.Code
        ? oDetailsList.ReqDetailStockStatus
        : {
          Code: oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS
            ?.find(x => x.Text === 'Out of Stock')?.Code,
          Text: 'Out of Stock'
        };

      if (stockQty >= issuedQty && stockQty > 0) {

        oDetailsList.ActionCode = '';
        oDetailsList.ActionText = '';

        oDetailsList.ReqDetailStatus = {
          Code: oGbThis.oAppDataLists.PARTS_REQUIRED.find(x => x.Text === 'IssueInitiated')?.Code,
          Text: 'IssueInitiated'
        };

        // Add to PO list also
        oDetailsList.IsAddedToPO = true;
        oDetailsList.PendingQty = pendingQty;

        const exists = oGbThis.addToPOList.some(
          x => x.RowId === oDetailsList.RowId
        );

        if (!exists) {
          oGbThis.addToPOList.push(oDetailsList);
        }

        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oDetailsList);
        return;

      }

      // ==================================================
      // 🔸 ADD TO PO (PARTIAL / ZERO ISSUE)
      // ==================================================

      // Mark as added to PO
      oDetailsList.IsAddedToPO = true;
      oDetailsList.PendingQty = pendingQty;

      // Hide Add to PO button
      oDetailsList.ActionCode = 'ADD_TO_PO';
      oDetailsList.ActionText = '';   // 👈 hides button

      // STATUS → ORDERED
      oDetailsList.ReqDetailStatus = {
        Code: oGbThis.oAppDataLists.PARTS_REQUIRED.find(x => x.Text === 'Requested')?.Code,
        Text: 'Requested'
      };

      // STOCK STATUS
      // oDetailsList.ReqDetailStockStatus = {
      //   Code: issuedQty > 0
      //     ? oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS
      //         .find(x => x.Text === 'Low Stock')?.Code
      //     : oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS
      //         .find(x => x.Text === 'Out of Stock')?.Code,
      //   Text: issuedQty > 0 ? 'Low Stock' : 'Out of Stock'
      // };

      // ==================================================
      // 🔹 AVOID DUPLICATE ADD
      // ==================================================
      // const exists = oGbThis.addToPOList.some(
      //   x => x.PartNo?.Code === oDetailsList.PartNo?.Code
      // );
      const exists = oGbThis.addToPOList.some(
        x => x.Row_Id === oDetailsList.Row_Id &&
          x.PartNo?.Code === oDetailsList.PartNo?.Code
      );

      if (!exists) {
        oGbThis.addToPOList.push(oDetailsList);
      }



      // Mark record updated
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oDetailsList);

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        `Pending ${pendingQty} qty added to Purchase Order.`,
        'partdetail'
      );

      console.log('AddToPO List:', oGbThis.addToPOList);
      //console.log('RequisitionDetails List:', this.oDataEntity?.RequisitionDetails);

    } catch (ex: any) {

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        ex.message || 'Error while adding to PO.',
        'partdetail'
      );
    }
  }
  hasAddToPOItems(): boolean {
    return this.oDataEntity?.RequisitionDetails?.some(
      x => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x) && x.IsAddedToPO
    );
  }
  removeFromPO(item: any): void {

    if (!item) {
      return;
    }

    // 🔄 REMOVE FROM PO STATE
    item.IsAddedToPO = false;

    // 🔄 RESTORE ACTION so button shows again
    item.ActionCode = 'ADD_TO_PO';
    item.ActionText = 'ADD_TO_PO';

    // 🔄 RESET STATUS (optional but recommended)
    item.ReqDetailStatus = {
      Code: this.oAppDataLists.PARTS_REQUIRED
        .find(x => x.Text === 'Pending')?.Code,
      Text: 'Pending'
    };

    item.ReqDetailStockStatus = {
      Code: this.oAppDataLists.REQUISITION_STOCK_STATUS
        .find(x => x.Text === 'Out of Stock')?.Code,
      Text: 'Out of Stock'
    };

    // 🔄 REMOVE FROM addToPOList (if you maintain one)
    this.addToPOList = this.addToPOList.filter(
      x => x.PartNo?.Code !== item.PartNo?.Code
    );

    // 🔄 MARK UPDATED
    this.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
  }



  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oJobCardDetailsEmptyRecord)) {
      sLoadMsg = "Please enter part details";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oJobCardDetailsEmptyRecord = [];
    oGbThis.oJobCardDetailsEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oJobCardDetailsEmptyRecord));
    oGbThis.oJobCardDetailsEmptyRecord.JobType = { Code: '-1', Text: '' };
    oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
    oGbThis.oJobCardDetailsEmptyRecord.ServiceRepaireResonType = { Code: '-1', Text: '' };
  }


  deletepartdetailrecord(index: number) {

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.RequisitionDetails);

  }


  generateAttachmentId(): string {
    return 'ATT_' + Date.now() + '_' + Math.floor(Math.random() * 1000000);
  }

  /*
  *** Section 2 - All combo and dialogs on page to be setup  ***
*/

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.Requisition)) {
      sLoadMsg = "Please enter data to create new entry";
    } else {
      sLoadMsg = "Selected Requisition  entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVehiclesForJobCard':
        // oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Code;
        break;

      case 'SelectRequisitionPoNumber':
        //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        break;
      case 'SelectJobCardNo':
        //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        break;

      case 'SelectPartsForRequisition':
        //  oSearchDataSpec.CustomSearchParms['@sUserSearchText'] = '%';
        // oSearchDataSpec.CustomSearchParms['@sUmbrellaSearchText'] = '%%';
        break;

      case 'SelectJobCardForAssetRepair':
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        // oSearchDataSpec.CustomSearchParms['sSelectedAppListElm'] = oGbThis.oDetailEmptyRecord.IssueDetToAppList.Code || '';  // or appropriate value

        break;

      default:
    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {

      case 'SelectVehiclesForJobCard':
        oGbThis.oDataEntity.Requisition.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.Requisition.VehicleNo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleNo';
        break;

      case 'SelectRequisitionPoNumber':
        oGbThis.oDataEntity.Requisition.PoNumber = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'PoNumber';
        break;
      case 'SelectJobCardNo':
        oGbThis.oDataEntity.Requisition.JobCardNo = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'JobCardNo';
        break;
      case 'SelectPartsForRequisition':
        oGbThis.oRequisionDetailEmptyRecord.PartNo.Code = aSelectedRecords[0].Code;
        //oGbThis.oRequisionDetailEmptyRecord.PartNo.Text = aSelectedRecords[0].Text;
        oGbThis.oRequisionDetailEmptyRecord.PartNo.Text = aSelectedRecords[0].Text;
        oGbThis.oRequisionDetailEmptyRecord.ItemDescription = aSelectedRecords[0].part_name;
        oGbThis.oRequisionDetailEmptyRecord.ItemNature.Code = aSelectedRecords[0].ITEM_NATURE_Code;
        oGbThis.oRequisionDetailEmptyRecord.ItemNature.Text = aSelectedRecords[0].ITEM_NATURE_Text;
        oGbThis.oRequisionDetailEmptyRecord.UnitId.Code = aSelectedRecords[0].UnitCode;
        oGbThis.oRequisionDetailEmptyRecord.UnitId.Text = aSelectedRecords[0].UnitText;
        oGbThis.oRequisionDetailEmptyRecord.Rate = aSelectedRecords[0].rate;
        // oGbThis.oRequisionDetailEmptyRecord.Quantity = aSelectedRecords[0].quantity;
        oGbThis.oRequisionDetailEmptyRecord.AvailableQty = aSelectedRecords[0].quantity;
        oGbThis.oRequisionDetailEmptyRecord.ReqDetailStockStatus.Code = aSelectedRecords[0].ReqDetailStockStatus_Code;
        oGbThis.oRequisionDetailEmptyRecord.ReqDetailStockStatus.Text = aSelectedRecords[0].ReqDetailStockStatus_Text;
        sComboTargetId = 'PartNo';
        break;

      case 'SelectJobCardForAssetRepair':
        oGbThis.oDataEntity.Requisition.JobCard.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.Requisition.JobCard.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'JobCard';
        break;

      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {

      case 'SelectJobCardNo':
        oGbThis.oDataEntity.Requisition.JobCardNo = oEmptyFk;
        sFieldName = 'JobCardNo';
        break;

      case 'SelectVehiclesForJobCard':
        oGbThis.oDataEntity.Requisition.VehicleNo = oEmptyFk;
        sFieldName = 'VehicleNo';
        break;
      case 'SelectPartsForRequisition':
        oGbThis.oRequisionDetailEmptyRecord.PartNo = oEmptyFk;
        oGbThis.oRequisionDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'PartNo';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }


  getStockClass(status: string): string {
    switch (status) {
      case 'In Stock': return 'stock-green';
      case 'Low Stock': return 'stock-yellow';
      case 'Out of Stock': return 'stock-red';
      default: return '';
    }
  }


  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null;
    const serviceHead = oGbThis.oDataEntity?.Requisition;

    const isEditMode = serviceHead?.RowId > -1;
    const isNewMode = serviceHead?.RowId === -1;

    return lRetValue;
  }

  onClickGoToRequisition(sEntityRowId: any) {

    let sRoutePath: string = "partrequisitionentry";

    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
  onClickGoToPurchaseOrder(sEntityRowId: any) {
    let sRoutePath: string = "purchase-orderEntry";
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId, ReqNo: oGbThis.oDataEntity.Requisition.RequisitionNo, From: 'Requisition' },
        // { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
  isSubmitting: boolean = false;
  onSubmitRequisitionForm(oEvent: any, saveMode: 'NORMAL' | 'APPROVE'): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    //  oGbThis.oDataEntity.Requisition.LabourCharges = oGbThis.oLogisticSessionData.LoginUser.Code;
    //  oGbThis.oDataEntity.Requisition.PartsCharges = oGbThis.oLogisticSessionData.LoginUser.Text;
    // oGbThis.oDataEntity.Requisition.TotalCharges = oGbThis.oLogisticSessionData.LoginUser.Text;
    //oGbThis.oDataEntity.Requisition.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.Requisition.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.Requisition.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
    oGbThis.oDataEntity.Requisition.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
    // 🔥 SET STATUS BEFORE SAVE
    // console.log('RequisitionDetails:', oGbThis.oDataEntity.RequisitionDetails);
    // 🔥 ADD THIS BLOCK HERE
    oGbThis.oDataEntity.RequisitionDetails.forEach(item => {
      oGbThis.recalculateAmount(item);
    });
    // console.log('RequisitionDetails:', oGbThis.oDataEntity.RequisitionDetails);
    oGbThis.setRequisitionStatusBeforeSave(saveMode);
    // const invalidField = oGbThis.validateForm();
    // if (invalidField) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
    //   return;
    // }
    const partdetailInvalid = oGbThis.validatePartDetailsOnSave();
    if (partdetailInvalid) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${partdetailInvalid}.`,
        'head'
      );
      return;
    }
    console.log('oGbThis.oDataEntity', oGbThis.oDataEntity);
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    oGbThis.SaveUploadImages(oGbThis.oDataEntity.RequisitionDetails);
    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
          //oGbThis.UxMsgServices.showUxMessage( 'error', oApiResponse.DataOutPackets["StatusMsg"], oGbThis)
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
          oGbThis.isSubmitting = false;
        } else {
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          // sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          let sRoutePath: string = "/partrequisitionentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            // .afterClosed().subscribe(() => {
            //   if (sGbEntityRowId === '-1') {
            //     ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            //     oGbThis.onClickGoToNewEntry('-1');
            //   }
            //   else {
            //     ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            //     oGbThis.onClickGoToNewEntry(updatedrowid);
            //     // oGbThis.oActivatedRoute.queryParams.subscribe(params => {
            //     //   // ✅overriding / update the parameter correctly
            //     //   //let updatedQueryParams = {...params, EntityRowId: sGbEntityRowId };// Update the EntityRowId dynamically
            //     //   let updatedQueryParams = { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }; // Overwrite with new EntityRowId
            //     //   oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging)
            //     // });
            //     oGbThis.oDataEntity.Requisition.UpduserIP = oGbThis.oLocalIP;
            //     oGbThis.oDataEntity.Requisition.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
            //     oGbThis.oDataEntity.Requisition.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
            //     oGbThis.oDataEntity.Requisition.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.Requisition.UpdatedDate);
            //   }
            // });

            .afterClosed().subscribe(() => {
              // Modal mode
              if (oGbThis.isModal) {
                console.log('Part Requisition saved from modal');
                console.log('Saved Part Requisition RowId:', updatedrowid);

                oGbThis.recordAdded.emit({
                  entityRowId: updatedrowid
                });

                oGbThis.close.emit();
                oGbThis.isSubmitting = false;
                return;
              }

              // Existing logic
              if (sGbEntityRowId === '-1') {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                oGbThis.onClickGoToNewEntry('-1');
              } else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                oGbThis.onClickGoToNewEntry(updatedrowid);

                oGbThis.oDataEntity.Requisition.UpduserIP = oGbThis.oLocalIP;
                oGbThis.oDataEntity.Requisition.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.Requisition.UpdatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.Requisition.UpdatedDate =
                  oGbThis.oRafaiOrmWrapper.formatInputDateTime(
                    oGbThis.oDataEntity.Requisition.UpdatedDate
                  );
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }
  }


  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";
    let sRoutePath: string = "partrequisitionentry";
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
  validateForm(): string | null {

    if (oGbThis.oDataEntity.Requisition.PoNumber == null) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'PoNumber is required.',
        'head'
      );
      return 'PoNumber';
    }
    if (oGbThis.oDataEntity.Requisition.POStatusId.Code == null) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'POStatusId is required.',
        'head'
      );
      return 'POStatusId';
    }


    return null; // ✅ All validations passed
  }

  private setRequisitionStatusBeforeSave(saveMode: 'NORMAL' | 'APPROVE'): void {

    const details = this.oDataEntity?.RequisitionDetails || [];

    const activeRows = details.filter(
      d => d?.DataState?.DBAction !== 3
    );


    // 🔴 APPROVE FLOW
    if (saveMode == 'APPROVE') {

      const approved = this.oAppDataLists.REQUISION_STATUS
        .find(x => x.Text === 'Approved');

      if (approved) {
        this.oDataEntity.Requisition.ReqStatusId.Code = approved.Code;
        this.oDataEntity.Requisition.ReqStatusId.Text = approved.Text;
      }

      return;
    }
    // 🔴 Any Add to PO / Ordered
    const hasOrdered = activeRows.some(
      d => d.ReqDetailStatus?.Text === 'Ordered'
    );

    // 🟢 All Issued
    const allIssued = activeRows.length > 0 &&
      activeRows.every(d => d.ReqDetailStatus?.Text === 'IssueInitiated');

    if (hasOrdered) {

      const ordered = this.oAppDataLists.REQUISION_STATUS
        .find(x => x.Text === 'Ordered');

      if (ordered) {
        this.oDataEntity.Requisition.ReqStatusId.Code = ordered.Code;
        this.oDataEntity.Requisition.ReqStatusId.Text = ordered.Text;
      }

    } else if (allIssued) {

      const issued = this.oAppDataLists.REQUISION_STATUS.find(x => x.Text === 'Issued');

      if (issued) {
        this.oDataEntity.Requisition.ReqStatusId.Code = issued.Code;
        this.oDataEntity.Requisition.ReqStatusId.Text = issued.Text;
      }

    }
  }

  validatePartDetailsOnSave(): string | null {

    const details = oGbThis.oDataEntity.RequisitionDetails || [];
    const isNewMode = String(sGbEntityRowId) === '-1';

    // ✅ Only non-deleted rows
    const activeRows = details.filter(d => d?.DataState?.DBAction !== 3);

    if (activeRows.length === 0) {
      return 'At least one Part Detail required';
    }

    let allIssued = true;

    for (let i = 0; i < activeRows.length; i++) {

      const row = activeRows[i];
      const stockStatus = row?.ReqDetailStockStatus?.Text;

      // ------------------------------
      // Part No Validation
      // ------------------------------
      if (!row?.PartNo?.Code || row.PartNo.Code <= 0) {
        return `Part No (Row ${i + 1})`;
      }

      // ------------------------------
      // Quantity Validation
      // Skip if Requested OR Ordered
      // ------------------------------
      if (
        row?.ReqDetailStatus?.Text !== 'Requested' &&
        row?.ReqDetailStatus?.Text !== 'Ordered'
      ) {
        if (!isNewMode) {
          if (!row?.Quantity || row.Quantity <= 0) {
            return `Quantity (Row ${i + 1})`;
          }
        }
      }

      // ------------------------------
      // Issue Quantity Validation
      // Skip if Out Of Stock
      // ------------------------------
      // if (!isNewMode && stockStatus !== 'Out of Stock') {

      //   if (!row?.IssueQuantity || row.IssueQuantity <= 0) {
      //     return `Issue Quantity (Row ${i + 1})`;
      //   }
      // }

      // ------------------------------
      // Check if All Issued
      // ------------------------------
      if (row?.ReqDetailStatus?.Text !== 'Issued') {
        allIssued = false;
      }
    }

    return null;
  }



  ValidationsForPartDetails(): string | null {
    const requiredFields = [
      { value: oGbThis.oRequisionDetailEmptyRecord?.PartNo?.Text, name: 'PartNo' },
      //{ value: oGbThis.oRequisionDetailEmptyRecord?.ItemDescription, name: 'Description' },
      { value: oGbThis.oRequisionDetailEmptyRecord?.Quantity, name: 'Quantity' },
      //{ value: oGbThis.oRequisionDetailEmptyRecord?.IssueQuantity, name: 'Issue Quantity' },
      // { value: oGbThis.oRequisionDetailEmptyRecord?.Rate, name: 'Rate' },
      // { value: oGbThis.oRequisionDetailEmptyRecord?.ReqDetailStatus?.Code, name: 'Status' },


    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { value, name } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      }
    }

    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }
    // // 2️⃣ Duplicate Part Validation
    // const selectedPartCode = oGbThis.oRequisionDetailEmptyRecord?.PartNo?.Code;
    // const currentRowId = oGbThis.oRequisionDetailEmptyRecord?.RowId;

    // // 🔥 Show duplicate message ONLY when NOT in edit mode
    // const isEditMode = !!currentRowId;

    // if (!isEditMode) {
    //   const isDuplicate = oGbThis.oDataEntity.RequisitionDetails?.some(
    //     (x: any) =>
    //       x.PartNo?.Code === selectedPartCode &&
    //       x.DataState?.DBAction !== 3   // ignore deleted rows
    //   );

    //   if (isDuplicate) {
    //     return 'This part is already added. Please update the quantity instead.';
    //   }
    // }
    return consolidatedMessage || null;
  }
  get isNewMode(): boolean {
    return (sGbEntityJobCardRowId == null || String(sGbEntityJobCardRowId) === '-1')
      && String(sGbEntityRowId) === '-1';
  }


  onIssueQtyInput(event: any, item: any) {

    const reqQty = Number(item.Quantity) || 0;
    let qty = Number(event.target.value) || 0;

    // 🔥 If greater than requested → auto-correct immediately
    if (qty > reqQty) {
      qty = reqQty;
      event.target.value = reqQty;   // instantly update UI
    }

    // Prevent negative
    if (qty < 0) {
      qty = 0;
      event.target.value = 0;
    }

    item.IssueQuantity = qty;

    this.recalculateAmount(item);
  }



  recalculateAmount(item: any) {

    const rate = Number(item.Rate) || 0;
    const availQty = Number(item.AvailableQty) || 0;
    let qty = Number(item.IssueQuantity) || 0;
    const reqQty = Number(item.Quantity) || 0;

    // 🔹 Prevent Issue Qty > Requested Qty
    if (qty > reqQty) {
      item.IssueQuantity = reqQty;
      qty = reqQty;
    }

    // 🔹 Calculate Amount
    item.Amount = +(qty * rate).toFixed(2);
    // 🔴 STOP RESETTING STATUS
    if (item.IsAddedToPO === true) {
      return;
    }
    // 🔹 Reset Actions
    item.ActionText = '';
    item.ActionCode = '';

    const isNewMode =
      sGbEntityRowId === '-1' &&
      (!sGbEntityJobCardRowId || String(sGbEntityJobCardRowId) === '-1');

    const headHasPO =
      !!oGbThis.oDataEntity?.Requisition?.PoNumber?.Text?.trim();

    const headHasJobcard =
      oGbThis.oDataEntity?.Requisition?.JobCardNo?.Code &&
      oGbThis.oDataEntity?.Requisition?.JobCardNo?.Code !== '-1';

    const canAddToPO = item.IsAddedToPO !== true;

    // 🔹 Stock Status
    const statusText = availQty <= 0 ? 'Out of Stock'
      : qty > availQty ? 'Low Stock' : 'In Stock';

    const statusObj =
      oGbThis.oAppDataLists.REQUISITION_STOCK_STATUS
        ?.find(x => x.Text === statusText);

    item.ReqDetailStockStatus = statusObj
      ? { Code: statusObj.Code, Text: statusObj.Text }
      : null;

    // 🔹 Qty <= 0 → Initiated
    if (qty <= 0) {

      const initiated = oGbThis.oAppDataLists.PARTS_REQUIRED
        ?.find(x => x.Text === 'Initiated');

      item.ReqDetailStatus = initiated
        ? { Code: initiated.Code, Text: initiated.Text }
        : null;

      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
      return;
    }

    // =====================================================
    // 🔥 MAIN LOGIC FIXED
    // =====================================================

    // ✅ 1. ISSUE (TOP PRIORITY)
    if (qty <= availQty) {

      const issue =
        oGbThis.oAppDataLists.PARTS_REQUIRED
          ?.find(x => x.Text === 'IssueInitiated');

      item.ActionText = 'ISSUE';
      item.ActionCode = 'ISSUE';

      item.ReqDetailStatus = issue
        ? { Code: issue.Code, Text: issue.Text }
        : null;
    }

    // ✅ 2. REQUESTED / ADD TO PO
    else if (qty > availQty) {

      const requested =
        oGbThis.oAppDataLists.PARTS_REQUIRED
          ?.find(x => x.Text === 'Requested');

      item.ReqDetailStatus = requested
        ? { Code: requested.Code, Text: requested.Text }
        : null;

      if (!isNewMode && canAddToPO) {
        item.ActionText = 'ADD_TO_PO';
        item.ActionCode = 'ADD_TO_PO';
      }
    }

    // ✅ 3. ORDERED (LOWEST PRIORITY 🔥 FIX)
    if (
      headHasPO &&
      item.IsAddedToPO === true &&
      qty > availQty   // 🔥 IMPORTANT CONDITION
    ) {

      const ordered =
        oGbThis.oAppDataLists.PARTS_REQUIRED
          ?.find(x => x.Text === 'Ordered');

      item.ActionText = '';
      item.ActionCode = '';

      item.ReqDetailStatus = ordered
        ? { Code: ordered.Code, Text: ordered.Text }
        : null;
    }

    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(item);
  }
  ispartEditMode: boolean = false;
  PartEditRecord(RowId: number) {
    let sLoadMsg = '';

    const recordToEdit = oGbThis.oDataEntity.RequisitionDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (!recordToEdit) {
      console.error('Record not found with RowId:', RowId);
      return;
    }

    // ✅ Deep copy
    oGbThis.oRequisionDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));

    // ✅ Ensure structure
    if (!oGbThis.oRequisionDetailEmptyRecord.PartNo) {
      oGbThis.oRequisionDetailEmptyRecord.PartNo = { Code: '', Text: '' };
    }

    oGbThis.ispartEditMode = true;

    setTimeout(() => {
      oGbThis.oComboDialogService.autoPopulateComboTexts(
        oGbThis.oRequisionDetailEmptyRecord,
        'PartNo',
        'PartNo'
      );
    });

    if (
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oRequisionDetailEmptyRecord
      )
    ) {
      sLoadMsg = 'Please enter PartNo';
    } else {
      sLoadMsg = 'Selected record is open, data can be modified';
    }

    ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
  }

  async SaveUploadImages(RequisitionDetails: any[]): Promise<any[]> {

    if (!this.selectedPartImageFiles?.length || !RequisitionDetails?.length) {
      return [];
    }

    const uploadedImages: any[] = [];

    for (let rowIndex = 0; rowIndex < RequisitionDetails.length; rowIndex++) {

      const detail = RequisitionDetails[rowIndex];

      if (!detail?.PartNo?.Text) {
        continue;
      }

      // const partNo = detail.PartNo.Text;
      const attachmentId = detail?.Attachmentid;
      // Rename files for this row
      // const renamedFiles = this.selectedPartImageFiles.map((file, fileIndex) => {
      //   const ext = file.name.split('.').pop();
      //   const newName = `${partNo}_${fileIndex + 1}.${ext}`;

      //   return new File([file], newName, {
      //     type: file.type,
      //     lastModified: file.lastModified
      //   });
      // });
      const files = detail.SelectedPartImageFiles;

      if (!files?.length) {
        continue;
      }

      const renamedFiles = files.map((file: File, index: number) => {
        const ext = file.name.split('.').pop();

        return new File(
          [file],
          `${attachmentId}_${index + 1}.${ext}`,
          {
            type: file.type,
            lastModified: file.lastModified
          }
        );
      });
      // Upload
      const result = await this.oRafaiMimetypeHandlar.uploadimg(
        renamedFiles,
        attachmentId
      );

      if (!result?.success) {
        throw new Error(`Upload failed for   ${attachmentId}`);
      }


    }

    return uploadedImages;
  }
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.Requisition);
  }

  // openImagePreview(base64: string) {
  //   const win = window.open();
  //   win?.document.write(`<img src="${base64}" style="width:100%">`);
  // }
  openImagePreview(img: any): void {
    if (!img) return;

    // Use Bytes
    let src = '';
    if (typeof img === 'string') {
      // Old code where ImagePaths was just string
      src = img;
    } else if (img.Bytes) {
      src = img.Bytes.startsWith('data:image')
        ? img.Bytes
        : `data:image/${img.FileType?.replace('.', '') || 'png'};base64,${img.Bytes}`;
    }

    if (!src) return;

    const win = window.open();
    if (!win) return;

    win.document.write(`
      <html>
        <head>
          <title>${img.FName || 'Image'}</title>
          <style>
            body { margin: 0; background: #000; display: flex; justify-content: center; align-items: center; }
            img { max-width: 100%; max-height: 100vh; }
          </style>
        </head>
        <body>
          <img src="${src}" />
        </body>
      </html>
    `);

    win.document.close();
  }



  selectedPartImageFiles: File[] = [];
  onPartImageSelected(event: any) {
    const files: FileList = event.target.files;
    if (!files || files.length === 0) return;

    this.selectedPartImageFiles = Array.from(files);
    oGbThis.oRequisionDetailEmptyRecord.SelectedPartImageFiles = [
      ...this.selectedPartImageFiles
    ];
    oGbThis.oRequisionDetailEmptyRecord.ImagePaths = [];

    Array.from(files).forEach((file: File, index) => {
      const reader = new FileReader();

      reader.onload = () => {
        const base64 = reader.result?.toString().split(',')[1]; // remove prefix
        oGbThis.oRequisionDetailEmptyRecord.ImagePaths.push({
          FName: file.name,
          FileType: '.' + file.name.split('.').pop(),
          Bytes: base64,
          DataState: { DBAction: 1 } // mark as new image
        });
      };

      reader.readAsDataURL(file);
    });
  }


  clearSelectedImages(input?: any) {
    oGbThis.selectedPartImageFiles = [];

    if (oGbThis.fileInput) {
      oGbThis.fileInput.nativeElement.value = '';
    }
  }


  onApplistDropchange(dp: string) {
    switch (dp) {


      case 'JOBCARD_OPSSTATUS':
        const JOBCARD_STATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.Requisition.OperationalStatus?.Code
        );

        if (JOBCARD_STATUS) {
          oGbThis.oDataEntity.Requisition.OperationalStatus.Text =
            JOBCARD_STATUS.Text;
        }
        break;

      default:
    }
  }
  ondatechangeValidation(df: string) {
    switch (df) {
      case 'ExpectedCollectionDate':
        const inputElement = document.getElementById('ExpectedCollectionDate') as HTMLInputElement;

        // Check if input is cleared
        if (!inputElement || !inputElement.value) {
          oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
          return; // Exit function if cleared
        }

        // Format the selected date
        const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.ExpectedCollectionDate);

        if (sGbEntityRowId === '-1') {
          if (selectedDateTime < oGbThis.Currentdatetime) {
            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              'Expected Collection Date must be (<=) to the current date and time.',
              'head'
            );
            // Reset invalid value
            oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
            if (inputElement) {
              inputElement.value = '';
            }
          } else {
            (inputElement as HTMLInputElement).blur();
            ManageMsgPanel.showScreenMessage(MsgType.Info, 'Expected Collection Date is valid', 'head');
          }
        }
        break;

      default:
        break;
    }
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }


  onIssueQtyChange(item: any) {

    if (item.IssueQuantity > item.Quantity) {
      item.IssueQuantity = item.Quantity;

      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Issue Qty cannot be greater than Qty',
        'head'
      );
      return;
    }

    if (item.IssueQuantity < 0) {
      item.IssueQuantity = 0;
      return;
    }

    const qty = Number(item.IssueQuantity) || 0;
    const rate = Number(item.Rate) || 0;
    item.Amount = +(qty * rate).toFixed(2);
    // ✅ VALUE IS VALID → CLEAR MESSAGE
    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      `Issued ${item.IssueQuantity}.`,
      'partdetail'
    );

    item.isIssueQtyEdited = true;
  }

  onNewModeChangeIssueQty() {

    // ✅ NEW MODE ONLY
    if (sGbEntityJobCardRowId === '-1' && sGbEntityRowId === '-1') {

      // ⭐ Always sync IssueQty with Qty
      oGbThis.oRequisionDetailEmptyRecord.IssueQuantity =
        oGbThis.oRequisionDetailEmptyRecord.Quantity;

      // ❗ Safety validation (edge case)
      if (oGbThis.oRequisionDetailEmptyRecord.IssueQuantity >
        oGbThis.oRequisionDetailEmptyRecord.Quantity) {

        oGbThis.oRequisionDetailEmptyRecord.IssueQuantity =
          oGbThis.oRequisionDetailEmptyRecord.Quantity;

        oGbThis.oRequisionDetailEmptyRecord.IsAddedToPO = false;
        oGbThis.oRequisionDetailEmptyRecord.ADD_TO_PO = "";

        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Issue Qty cannot be greater than Qty',
          'head'
        );
        return;
      }
    }
  }


  onClickGoToRequisitionList(oEvent: any) {
    let sRoutePath: string = "partrequisitionlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }


}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {

    oGbThis.sUxMsgMode_head = sMsgType;
    oGbThis.sUxMsgHead = sMsg;

  }
};
