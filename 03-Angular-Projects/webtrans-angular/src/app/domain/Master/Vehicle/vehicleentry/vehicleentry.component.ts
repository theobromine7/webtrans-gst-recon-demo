import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { MatDialog } from '@angular/material/dialog';
import { DomSanitizer } from '@angular/platform-browser';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';


let sGbComponentId = 'LGT_VEHICLE';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageMsgPanel: any = {};
let ManageMsgPanelDoc: any = {};


@Component({
  selector: 'app-vehicleentry',
  templateUrl: './vehicleentry.component.html',
  styleUrls: ['./vehicleentry.component.css']
})
export class VehicleentryComponent implements OnInit {

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oUxMsgService: UxMsgService,
    private sanitizer: DomSanitizer,
    private dialog: MatDialog) { }

  @ViewChildren('VendorVehicle,VehicleType,VehicleOwner,VehicleDriver,VehicleLedger,CostCenter,VehicleRegisterState,PartNO,BankName2Bank,Branch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;

  @ViewChild('fileInput') fileInput!: ElementRef; oDataEntity: any = {};
  oDetailEmptyRecord: any = {};
  selectedFiles: File[] = [];

  oAppVariables: any = {};
  oAppDataLists: any = {};
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  editingIndex: number | null = null;
  editingIndexAcc: number | null = null;
  editingIndexEmi: number | null = null;
  isEditEmi: boolean = false;
  yearMonthValue: string = ''; // format: YYYY-MM
  showEmiEntryRow: boolean = false;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgMode_head: string = ''; sUxMsgMode_bulk: string = '';
  sUxMsgHead: string = ''; sUxMsgbulk: string = '';
  sActiveDataTab: string = 'Optional';
  selectedDocType: string = '';
  selectedFile: File | null = null;
  sDetailEmpty: string;
  sAccessoriesEmpty: string;
  sEmiEmpty: string;
  DetailEmptyRecord: any;
  AccessoriesEmptyRecord: any;
  EmiEmptyRecord: any;
    Currentdatetime: string = '';


  // object to hold paths temporarily before saving
  documentPaths: any = {
    AdharPath: '',
    RCPath: '',
    InsurancePath: ''
  };
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbEntityRowId = oParams['EntityRowId'];
      sGbLegacySessionId = oParams['LegacySessionId'];
      oGbThis.getEntryPageData();

    });
        oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
  getEmiYearMonth(emi: any): string {
    if (!emi?.Year || !emi?.Month) return '';

    const date = new Date(emi.Year, emi.Month - 1, 1);
    return date.toLocaleString('en-US', {
      month: 'short',
      year: 'numeric'
    });
  }

  getEntryPageData(): void {
    let sContext = 'getEntryPageData',
      oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "NATURE,VEHICLE_DOCUMENT_TYPE,STATUS,ENGINE_TYPE,VEHICLE_ACCESSORIES,VEHICLE_EMI",
        "EntityRowId": sGbEntityRowId
      };

    oGbThis.sApiOutput = JSON.stringify(oDataInPackets);
    oGbThis.sDebugInfo = "Session data loaded from in-built app component session data loader:" + "\n" + JSON.stringify(oGbThis.oLogisticSessionData);
    oGbThis.sApiCallContext = sContext;

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      const oVehicle: any = oGbThis.oDataEntity.vehicleMasterDataModel;
      oVehicle.Driver = oVehicle.Driver || { Code: '-1', Text: '' };
      oVehicle.VehicleLedger = oVehicle.VehicleLedger || { Code: '-1', Text: '' };
      if (!oVehicle.Driver.Text && oVehicle.DriverName) {
        oVehicle.Driver.Text = oVehicle.DriverName;
      }
      // oGbThis.oDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      //oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      console.log("The DetailEmptyRecord is:-", oGbThis.DetailEmptyRecord);


      oGbThis.sAccessoriesEmpty = oApiResponse.DataOutPackets["AccessoriesEmptyRecord"];
      oGbThis.AccessoriesEmptyRecord = JSON.parse(oGbThis.sAccessoriesEmpty);
      oGbThis.AccessoriesEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      console.log("The AccessoriesEmptyRecord is:-", oGbThis.AccessoriesEmptyRecord);


      oGbThis.sEmiEmpty = oApiResponse.DataOutPackets["EmiEmptyRecord"];
      oGbThis.EmiEmptyRecord = JSON.parse(oGbThis.sEmiEmpty);
      oGbThis.EmiEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      console.log("The AccessoriesEmptyRecord is:-", oGbThis.EmiEmptyRecord);

            oGbThis.oDataEntity.vehicleMasterDataModel.CreatedDateDisplay =
  formatAuditDateForDisplay(oGbThis.oDataEntity.vehicleMasterDataModel.CreateDate);
oGbThis.oDataEntity.vehicleMasterDataModel.UpdatedDateDisplay =
  formatAuditDateForDisplay(oGbThis.oDataEntity.vehicleMasterDataModel.UpdateDate);
      const defaultStatusType = oGbThis.oAppDataLists.STATUS.find(option => option.Text === 'Active');
      if (defaultStatusType) {
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleConditionStatus.Code = defaultStatusType.Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleConditionStatus.Text = defaultStatusType.Text;
      }

      // ✅ NEW VEHICLE
      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid =
          UtilityService.getRandomRowId();

        oGbThis.oDataEntity.vehicleMasterDataModel.UploadImgCount = 1;

        console.log("Vehicle NEW Attachmentid",
          oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid);
      }


      // ✅ EDIT VEHICLE
      if (sGbEntityRowId != '-1') {

        // if backend didn't send attachment id
        if (!oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid) {

          if (oGbThis.oDataEntity.vehicleDocuments?.length) {
            // take from existing image name
            const first = oGbThis.oDataEntity.vehicleDocuments[0].ImageName;
            oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid =
              first.split('_')[0];
          }
          else {
            // fallback
            // oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid =
            //   oGbThis.oDataEntity.vehicleMasterDataModel.RtoNumber;
            oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid =
              UtilityService.getRandomRowId();
          }
        }

        // ✅ always fix counter
        const count = oGbThis.oDataEntity.vehicleDocuments?.length || 0;
        oGbThis.oDataEntity.vehicleMasterDataModel.UploadImgCount = count + 1;

        console.log("Vehicle EDIT Attachmentid",
          oGbThis.oDataEntity.vehicleMasterDataModel.Attachmentid,
          "Next:", oGbThis.oDataEntity.vehicleMasterDataModel.UploadImgCount);
      }
      // // ===== Vehicle Accessories Empty Record =====
      // oGbThis.sAccessoriesEmpty = oApiResponse.DataOutPackets["AccessoriesEmptyRecord"];

      // // Use first accessory if exists, else use empty template
      // if (oGbThis.oDataEntity.vehicleMasterAccessories && oGbThis.oDataEntity.vehicleMasterAccessories.length > 0) {
      //   oGbThis.AccessoriesEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oDataEntity.vehicleMasterAccessories[0]));
      // } else {
      //   oGbThis.AccessoriesEmptyRecord = JSON.parse(oGbThis.sAccessoriesEmpty);
      // }

      // // Ensure unique RowId for empty record
      // oGbThis.AccessoriesEmptyRecord.RowId = UtilityService.getRandomRowId();

      // console.log("The oDataEntity is:-", oGbThis.oDataEntity);
      // console.log("The DetailEmptyRecord is:-", oGbThis.DetailEmptyRecord);
      // console.log("The AccessoriesEmptyRecord is:-", oGbThis.AccessoriesEmptyRecord);

      // if (sGbEntityRowId == '-1') {
      //   oGbThis.oDataEntity.additionalhead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      //   oGbThis.oDataEntity.additionalhead.CreatedByDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
      //   oGbThis.oDataEntity.additionalhead.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      //   oGbThis.oDataEntity.additionalhead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
      // } else {
      //   oGbThis.oDataEntity.additionalhead.UpdatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      // }

      oGbThis.lPageDataLoadCompleted = true;

      /* below is not functional is for debug */
      oGbThis.sApiOutput = JSON.stringify(oGbThis.DetailEmptyRecord);
      oGbThis.sDebugInfo = oGbThis.sDebugInfo + '\n' + JSON.stringify(oGbThis.oAppDataLists) + '\n\n' + JSON.stringify(oGbThis.DetailEmptyRecord);
    });
  }

  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;

    if (input.files && input.files.length > 0) {
      // ✅ keep only first selected file
      oGbThis.selectedFiles = [input.files[0]];
    }
  }
  async onUploadBulkPOD(): Promise<void> {
    // ✅ skip file check if editing and file already exists

    if (!oGbThis.selectedFiles.length && oGbThis.editingIndex == null) {
      ManageMsgPanelDoc.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
      return;
    }

    await oGbThis.handleFileUpload(oGbThis.selectedFiles);
  }

  isSubmitting: boolean = false;
  async handleFileUpload(files: File[]): Promise<void> {
    let msg: string[] = [];

    // ✅ Document Type validation remains same
    if (
      !this.DetailEmptyRecord.DocType2AppList ||
      !this.DetailEmptyRecord.DocType2AppList.Code ||
      this.DetailEmptyRecord.DocType2AppList.Code === "-1"
    ) {
      msg.push("Document Type");
    }

    // ✅ File validation: only if no existing file in edit mode
    if ((!files || files.length === 0) && !this.DetailEmptyRecord.ImageName) {
      msg.push("upload Document File");
    }

    if (msg.length > 0) {
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, this);
      return;
    }

    this.isSubmitting = true;

    try {
      const attachmentId = this.oDataEntity.vehicleMasterDataModel.Attachmentid;
      if (!attachmentId) {
        ManageMsgPanelDoc.showScreenMessage(
          MsgType.Warning,
          "Attachment ID not found.",
          "head"
        );
        return;
      }

      let UploadCount = this.oDataEntity.vehicleMasterDataModel.UploadImgCount;

      // ✅ edit → keep same index count
      if (this.editingIndex != null) {
        UploadCount = this.oDataEntity.vehicleDocuments[this.editingIndex]
          .ImageName.split("_")[1];
      }

      // ===============================
      // ✅ Prepare files only if user selected new files
      // ===============================
      let renamedFiles: File[] = [];
      let lastExtension = "";

      if (files && files.length > 0) {
        renamedFiles = files.map((file) => {
          const extension = file.name.split(".").pop() || "";
          lastExtension = extension;

          const newName = `${attachmentId}_${UploadCount}.${extension}`;
          return new File([file], newName, {
            type: file.type,
            lastModified: file.lastModified,
          });
        });

        // increase count only in add mode
        if (this.editingIndex == null) {
          this.oDataEntity.vehicleMasterDataModel.UploadImgCount += 1;
        }
      } else {
        lastExtension = this.DetailEmptyRecord.ImageExtension;
      }

      // ===============================
      // ✅ Update or Add row
      // ===============================
      if (this.editingIndex != null) {
        this.oDataEntity.vehicleDocuments[this.editingIndex] = {
          ...this.oDataEntity.vehicleDocuments[this.editingIndex],
          ...this.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          DataState: { DBAction: 2 },
        };
        this.editingIndex = null;
      } else {
        this.oDataEntity.vehicleDocuments.push({
          ...this.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          ParentRowId: -1,
          DataState: { DBAction: 0 },
        });
      }

      this.DetailEmptyRecord = JSON.parse(this.sDetailEmpty);

      // ===============================
      // ✅ Upload to server only if new files selected
      // ===============================
      if (renamedFiles.length > 0) {
        const result = await this.oRafaiMimetypeHandlar.uploadimg(
          renamedFiles,
          "BULK_UPLOAD"
        );

        if (!result.success) {
          ManageMsgPanelDoc.showScreenMessage(
            MsgType.Error,
            result.message,
            "head"
          );
          return;
        }

        this.oComboDialogService
          .openInfoDialog("Save", "Save Status", result.message, ["ok"])
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanelDoc.showScreenMessage(
              MsgType.Info,
              result.message,
              "head"
            );
            this.selectedFiles = [];
            if (this.fileInputBulk) {
              this.fileInputBulk.nativeElement.value = "";
            }

          });
      }
      this.currentFileName = '';
    } catch (err) {
      console.error("Unexpected upload error:", err);
      ManageMsgPanelDoc.showScreenMessage(
        MsgType.Error,
        "Unexpected upload error",
        "head"
      );
    } finally {
      this.isSubmitting = false;
    }
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {


    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }


    oGbThis.deleteimg('', imgname);

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.vehicleDocuments
    );
  }
  deleteimg(docNumber: string, fileName: string): void {
    docNumber = 'BULK_UPLOAD'
    if (!docNumber || !fileName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Invalid document or file name',
        'head'
      );
      return;
    }

    // Optional confirm
    if (!confirm(`Are you sure you want to delete ${fileName}?`)) {
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result) => {
      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
        return;
      }

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        result.message,
        'head'
      );

      // 🔁 Refresh POD list after delete
      // this.showPOD(docNumber);
    })
      .catch((error) => {
        console.error('Unexpected error in deleteimg:', error);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to delete file',
          'head'
        );
      });
  }

  onEditVehDocument(index: number, vehDetail: any) {

    this.editingIndex = index;

    // deep copy
    this.DetailEmptyRecord = JSON.parse(JSON.stringify(vehDetail));

    // ✅ force same attachment id
    this.DetailEmptyRecord.Attachmentid =
      this.oDataEntity.vehicleMasterDataModel.Attachmentid;

    // ✅ show existing file name (for UI only)
    this.currentFileName =
      this.DetailEmptyRecord.ImageName + '.' + this.DetailEmptyRecord.ImageExtension;

    // ✅ mark update
    if (this.DetailEmptyRecord.DataState) {
      this.DetailEmptyRecord.DataState.DBAction = 2;
    }

    // reset file selection
    this.selectedFiles = [];

    console.log("EDIT VEH DOC:", this.DetailEmptyRecord);
  }

  showPOD(rowData: string) {
    const docNumber = rowData;
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
      .then((result) => {
        if (!result.success) {
          // Show error from service
          ManageMsgPanelDoc.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewOtherimgComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          //  oGbThis.getList();
        });
      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanelDoc.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
      });
  }
  onToggleEmiRow(): void {
    if (+sGbEntityRowId > 1) {
      this.showEmiEntryRow = !this.showEmiEntryRow; // toggle
    }
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  }
  // comboDialogSetupDoneCallBack(): void {
  //   let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

  //   oGbThis.nComboSetupStage = 2;
  //   if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
  //     sLoadMsg = "Please enter data to create new Vehicle entry";
  //   } else {
  //     sLoadMsg = "Selected Vehicle entry loaded as open, data can be modified and saved";
  //   }
  //   ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  // }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.vehicleMasterDataModel)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectVendorForVehicle':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectVehicleTypeForVehicle':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectOwnerForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonBank':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] = oGbThis.oLogisticSessionData.LoginAccount.Code; break;

      case 'SelectCostCenterForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCreditInvoiceBillingStateList':
        oSearchDataSpec.UserSearchText = oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;

        break;
      case 'SelectLinkToBranchForVehicle':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'selectDriverForFuel':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      default:
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
    let lIgnoreEvent: boolean = false, lCallGstApi: boolean = false, sComboTargetId: string = 'Dummy';

    if ((aSelectedRecords.length < 1)) {
      sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
      lIgnoreEvent = true;
    }

    switch (sSearchDataConfigId) {
      case 'IgnoreEvent':
        break;
      case 'SelectVendorForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectVehicleTypeForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectOwnerForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'SelectCostCenterForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.CostCenter.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.CostCenter.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectCreditInvoiceBillingStateList':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleRegisterState.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleRegisterState.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;

        break;

      case 'SelectPartnoForAccessories':
        const rec = aSelectedRecords[0];
        oGbThis.AccessoriesEmptyRecord.PartNo.Code = aSelectedRecords[0].Code;
        oGbThis.AccessoriesEmptyRecord.PartNo.Text = aSelectedRecords[0].Text;
        oGbThis.AccessoriesEmptyRecord.PartName = rec.PartName;
        lCallGstApi = true;

        break;
      case 'SelectCommonBank':
        oGbThis.oDataEntity.vehicleMasterDataModel.BankName2Bank.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.BankName2Bank.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;

      case 'SelectLinkToBranchForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.Branch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.Branch.Text = aSelectedRecords[0].Text;
        lCallGstApi = true;
        break;
      case 'selectDriverForFuel':
        oGbThis.oDataEntity.vehicleMasterDataModel.Driver.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.Driver.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.vehicleMasterDataModel.DriverName = aSelectedRecords[0].Text || '';
        break;
      case 'SelectLedgerForParty_Master':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleLedger.Text = aSelectedRecords[0].Text;
        break;
      default:
    }
  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectVendorForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleVendorAccount = oEmptyFk;
        sFieldName = 'VendorVehicle';
        break;

      case 'SelectVehicleTypeForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleType = oEmptyFk;
        sFieldName = 'VehicleType';
        break;

      case 'SelectOwnerForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleOwnership = oEmptyFk;
        sFieldName = 'VehicleOwner';
        break;

      case 'SelectCostCenterForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.CostCenter = oEmptyFk;
        sFieldName = 'CostCenter';
        break;
      case 'SelectCreditInvoiceBillingStateList':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleRegisterState = oEmptyFk;
        sFieldName = 'VehicleRegisterState';
        break;

      case 'SelectPartnoForAccessories':
        oGbThis.AccessoriesEmptyRecord.PartNo = oEmptyFk;
        oGbThis.AccessoriesEmptyRecord.PartNo = '';
        oGbThis.AccessoriesEmptyRecord.PartName = '';

        sFieldName = 'PartNO';
        break;

      case 'SelectCommonBank':
        oGbThis.oDataEntity.vehicleMasterDataModel.BankName2Bank = oEmptyFk;
        sFieldName = 'BankName2Bank';
        break;
      case 'SelectLinkToBranchForVehicle':
        oGbThis.oDataEntity.vehicleMasterDataModel.Branch = oEmptyFk;
        sFieldName = 'LinkToBranch';
        break;
      case 'selectDriverForFuel':
        oGbThis.oDataEntity.vehicleMasterDataModel.Driver = oEmptyFk;
        oGbThis.oDataEntity.vehicleMasterDataModel.DriverName = '';
        sFieldName = 'VehicleDriver';
        break;
      case 'SelectLedgerForParty_Master':
        oGbThis.oDataEntity.vehicleMasterDataModel.VehicleLedger = oEmptyFk;
        sFieldName = 'VehicleLedger';
        break;

      default:
    }
    return oPageFkFieldsKeys;
  }
  // selectedDocType: string = '';
  // selectedFile: File | null = null;



  // list for showing in grid
  uploadedDocs: { name: string, path: string }[] = [];

  //  onFileSelected(event: any) {
  //    this.selectedFile = event.target.files[0];
  //    oGbThis.DetailEmptyRecord.DocPath =event.target.files[0]; 

  //  }
  onRemoveVehDocument(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.vehicleDocuments)


  }
  onRemoveVehAccessories(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.vehicleMasterAccessories)


  }
  onRemoveVehEmi(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.vehicleMasterEmi)


  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "VehicleEntry";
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
  onFileSelected(event: any) {
    if (event.target.files && event.target.files[0]) {
      const file = event.target.files[0];
      const reader = new FileReader();

      reader.onload = (event1: any) => {
        let base64String = event1.target.result.split(',')[1]; // remove "data:...;base64,"

        // create new record for vehicle document
        let oNewDoc: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
        oNewDoc.DocPath = base64String; // store as base64
        oNewDoc.FileName = file.name;
        oNewDoc.FileExt = this.getFileExtension(file.name);

        oGbThis.DetailEmptyRecord = oNewDoc;
      };

      reader.readAsDataURL(file);
      this.selectedFile = file;
    }
  }
  onDocTypeChange(event: any) {
    const selectedCode = event.target.value;
    const selectedObj = this.oAppDataLists.VEHICLE_DOCUMENT_TYPE
      .find(x => x.Code === selectedCode);

    if (selectedObj) {
      this.DetailEmptyRecord.DocType2AppList.Text = selectedObj.Text;
    }
  }
  onAccessoriesStatusChange(event: any) {
    const selectedCode = event.target.value;

    const selectedObj = this.oAppDataLists.VEHICLE_ACCESSORIES
      .find(x => x.Code === selectedCode);

    if (selectedObj) {
      // ensure object exists
      if (!this.AccessoriesEmptyRecord.Status) {
        this.AccessoriesEmptyRecord.Status = { Code: '', Text: '' };
      }

      this.AccessoriesEmptyRecord.Status.Code = selectedObj.Code;
      this.AccessoriesEmptyRecord.Status.Text = selectedObj.Text;
    }
  }
  onEmiStatusChange(event: any) {
    const selectedCode = event.target.value;

    const selectedObj = this.oAppDataLists.VEHICLE_EMI
      .find(x => x.Code === selectedCode);

    if (selectedObj) {
      // ensure object exists
      if (!this.EmiEmptyRecord.Status) {
        this.EmiEmptyRecord.Status = { Code: '', Text: '' };
      }

      this.EmiEmptyRecord.Status.Code = selectedObj.Code;
      this.EmiEmptyRecord.Status.Text = selectedObj.Text;
    }
  }
  getFileExtension(filename) {
    var ext = /^.+\.([^.]+)$/.exec(filename);
    return ext == null ? "" : ext[1];
  }
  // openDocument(base64Data: string, fileName: string) {
  //   let ext = this.getFileExtension(fileName);
  //   let dataUrl = "";

  //   if (ext === "pdf") {
  //     dataUrl = "data:application/pdf;base64," + base64Data;
  //   } else if (ext === "txt") {
  //     dataUrl = "data:text/plain;base64," + base64Data;
  //   } else if (ext === "xlsx" || ext === "xls") {
  //     dataUrl = "data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64," + base64Data;
  //   } else if (ext === "docx" || ext === "doc") {
  //     dataUrl = "data:application/msword;base64," + base64Data;
  //   } else if (ext === "csv") {
  //     dataUrl = "data:text/csv;base64," + base64Data;
  //   } else {
  //     dataUrl = "data:image/jpeg;base64," + base64Data;
  //   }

  //   const newTab = window.open();
  //   newTab!.document.body.innerHTML = `<iframe height="800px" width="100%" src="${dataUrl}"></iframe>`;
  // }
  showModal = false;
  fileUrl: any;
  currentFileName: string = "";

  openDocument(base64Data: string, fileName: string) {
    let ext = this.getFileExtension(fileName);
    let dataUrl = "";

    if (ext === "pdf") {
      dataUrl = "data:application/pdf;base64," + base64Data;
    } else if (ext === "txt") {
      dataUrl = "data:text/plain;base64," + base64Data;
    } else if (ext === "xlsx" || ext === "xls") {
      dataUrl = "data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64," + base64Data;
    } else if (ext === "docx" || ext === "doc") {
      dataUrl = "data:application/msword;base64," + base64Data;
    } else if (ext === "csv") {
      dataUrl = "data:text/csv;base64," + base64Data;
    } else {
      dataUrl = "data:image/jpeg;base64," + base64Data;
    }

    this.fileUrl = this.sanitizer.bypassSecurityTrustResourceUrl(dataUrl);
    this.currentFileName = fileName;
    this.showModal = true;
  }

  closeModal() {
    this.showModal = false;
    this.fileUrl = null;
    this.currentFileName = "";
  }

  downloadFile() {
    const link = document.createElement("a");
    link.href = (this.fileUrl as any).changingThisBreaksApplicationSecurity; // unwrap
    link.download = this.currentFileName;
    link.click();
  }

  printFile() {
    const printWindow = window.open("", "_blank");
    printWindow!.document.write(
      `<iframe src="${(this.fileUrl as any).changingThisBreaksApplicationSecurity}" 
                style="width:100%;height:100%;" frameborder="0"></iframe>`
    );
    printWindow!.document.close();
    printWindow!.focus();
    setTimeout(() => {
      printWindow!.print();
    }, 500);
  }


  // uploadDocument() {

  //   oGbThis.oDataEntity.vehicleDocuments.push(oGbThis.DetailEmptyRecord);

  //   oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
  //   oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

  //   console.log("Route detail added:", oGbThis.oDataEntity.vehicleDocuments);
  //   // Refresh grid
  //   this.refreshUploadedDocs();

  //   // Reset inputs
  //   this.selectedDocType = '';
  //   this.selectedFile = null;

  //   // Clear file input UI also
  //   if (this.fileInput) {
  //     this.fileInput.nativeElement.value = '';
  //   }
  // }
  uploadDocument() {
    let msg: string[] = [];

    if (
      !oGbThis.DetailEmptyRecord.DocType2AppList ||
      !oGbThis.DetailEmptyRecord.DocType2AppList.Code ||
      oGbThis.DetailEmptyRecord.DocType2AppList.Code === "-1"
    ) {
      msg.push(" Document Type");
    }

    if (!oGbThis.DetailEmptyRecord.DocPath || oGbThis.DetailEmptyRecord.DocPath.trim() === "") {
      msg.push(" upload Document File");
    }

    if (msg.length > 0) {
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, oGbThis);
      return;
    }

    // oGbThis.oDataEntity.vehicleDocuments.push(oGbThis.DetailEmptyRecord);
    if (this.editingIndex != null) {
      // update existing record
      this.oDataEntity.vehicleDocuments[this.editingIndex] = {
        ...this.DetailEmptyRecord
      };
      this.editingIndex = null; // reset edit mode
    } else {
      // add new record
      this.oDataEntity.vehicleDocuments.push({ ...this.DetailEmptyRecord });
    }
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

    console.log("Document added:", oGbThis.oDataEntity.vehicleDocuments);

    this.refreshUploadedDocs();

    // Reset inputs
    this.selectedDocType = '';
    this.selectedFile = null;

    // Clear file input UI also
    if (this.fileInput) {
      this.fileInput.nativeElement.value = '';
    }
  }
  onYearMonthChange(): void {
    if (!this.yearMonthValue) {
      this.EmiEmptyRecord.Year = null;
      this.EmiEmptyRecord.Month = null;
      return;
    }

    const parts = this.yearMonthValue.split('-');

    this.EmiEmptyRecord.Year = Number(parts[0]);   // YYYY
    this.EmiEmptyRecord.Month = Number(parts[1]);  // MM
  }

  // onEditVehDocument(index: number, vehDetail: any) {
  //   this.editingIndex = index;

  //   this.DetailEmptyRecord = { ...vehDetail };
  // }


  // onEditVehAccessories(index: number, vehAccessories: any) {
  //   this.editingIndexAcc = index;

  //   this.AccessoriesEmptyRecord = { ...vehAccessories };
  // }

  onEditVehAccessories(index: number, vehAccessories: any) {

    console.log('🔹 Editing Accessories:', vehAccessories);

    this.editingIndexAcc = index;
    this.showEmiEntryRow = true;

    // Clone record
    this.AccessoriesEmptyRecord = { ...vehAccessories };

    // Safety
    if (!this.AccessoriesEmptyRecord.PartNo) {
      this.AccessoriesEmptyRecord.PartNo = { Code: '-1', Text: '' };
    }

    // ✅ EXACT SAME LOGIC AS INDENT PART
    this.oComboDialogService.autoPopulateComboTexts(
      this.AccessoriesEmptyRecord,
      'PartNo',
      'PartNO'
    );

    // UX message (optional)
    if (this.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(this.AccessoriesEmptyRecord)) {
      this.oUxMsgService.showUxMessage(
        MsgType.Info,
        'Please enter accessories details',
        this
      );
    } else {
      this.oUxMsgService.showUxMessage(
        MsgType.Info,
        'Selected accessory record is open for edit',
        this
      );
    }

    console.log('✅ AccessoriesEmptyRecord after auto-populate:',
      this.AccessoriesEmptyRecord);
  }
  onEditvehEmi(index: number, vehEmi: any) {

    this.isEditEmi = true;
    this.editingIndexEmi = index;
    this.showEmiEntryRow = true;

    this.EmiEmptyRecord = { ...vehEmi };

    // ✅ FIX: Create YearMonth ONLY for UI
    if (vehEmi.Year && vehEmi.Month) {
      this.EmiEmptyRecord.YearMonth =
        `${vehEmi.Year}-${String(vehEmi.Month).padStart(2, '0')}`;
    }

    console.log('✅ EMI record after edit bind:', this.EmiEmptyRecord);
  }
  private extractYearMonth(emi: any): void {

    if (!emi.YearMonth) return;

    const [year, month] = emi.YearMonth.split('-');

    emi.Year = Number(year);
    emi.Month = Number(month);
  }



  refreshUploadedDocs() {
    this.uploadedDocs = [];
    if (this.documentPaths.AdharPath) {
      this.uploadedDocs.push({ name: "Adhar", path: this.documentPaths.AdharPath });
    }
    if (this.documentPaths.RCPath) {
      this.uploadedDocs.push({ name: "RC", path: this.documentPaths.RCPath });
    }
    if (this.documentPaths.InsurancePath) {
      this.uploadedDocs.push({ name: "Insurance", path: this.documentPaths.InsurancePath });
    }
  }


  // isSubmitting: boolean = false;

  // VehicleEntrySave(oEvent: any): void {
  //   if (this.isSubmitting) {
  //     return;
  //   }

  //   this.isSubmitting = true;

  //   const sUserEntryVehicleEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
  //   const oDataInPackets: any = { "saveEntityGraph": sUserEntryVehicleEntityGraph };
  //   const sContext = "saveEntityGraph";
  //   const lIsNewDataEntity: boolean =
  //     oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.vehicleMasterDataModel);

  //   const invalidField = oGbThis.Managepresavevalidation();
  //   if (invalidField !== "") {
  //     ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
  //     this.isSubmitting = false;
  //     return;
  //   }

  //   if (confirm('Are you sure you want to Save Entry?')) {
  //     oGbThis.oRestApiService.getPostApiResponse(
  //       sGbComponentId,
  //       sContext,
  //       oDataInPackets,
  //       true,
  //       (oApiResponse: any) => {
  //         oGbThis.oComboDialogService.openInfoDialog(
  //           lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
  //           lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
  //           oApiResponse.DataOutPackets["StatusMsg"],
  //           ['ok']
  //         ).afterClosed().subscribe(() => {
  //           if (oApiResponse.Result < 0) {
  //             console.error(oApiResponse.ErrorMsg);
  //             ManageMsgPanel.showScreenMessage('error',oApiResponse.ErrorMsg, oGbThis);

  //           } else {
  //             oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
  //             const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
  //             const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

  //             if (sGbEntityRowId == '-1') {
  //               oGbThis.onClickGoToNewEntry(oEvent, '-1');
  //             } else {
  //               oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
  //             }

  //             ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
  //           }

  //           this.isSubmitting = false;
  //         });
  //       }
  //     );
  //   } else {
  //     // Cancel → reset immediately
  //     this.isSubmitting = false;
  //   }
  // }

  // private prepareAccessoriesForSave(): void {

  //   const acc = this.AccessoriesEmptyRecord;
  //   if (!acc || !acc.PartNo) return;

  //   const partNoRef =
  //     typeof acc.PartNo === 'object'
  //       ? { Code: acc.PartNo.Code, Text: acc.PartNo.Text }
  //       : null;

  //   if (!partNoRef) return;

  //   if (!this.oDataEntity.vehicleMasterAccessories) {
  //     this.oDataEntity.vehicleMasterAccessories = [];
  //   }

  //   const vehicleRowId = this.oDataEntity.vehicleMasterDataModel?.RowId;
  //   if (!vehicleRowId) return;

  //   const isNewVehicle = oGbThis.sGbEntityRowId === '-1';

  //   // -----------------------------
  //   // NEW VEHICLE → CREATE ACCESSORY
  //   // -----------------------------
  //   if (isNewVehicle) {

  //     this.oDataEntity.vehicleMasterAccessories.push({
  //       RowId: 0,                        // 🔑 MUST be 0
  //       PartNo: partNoRef,
  //       PartName: acc.PartName || '',
  //       Remark: acc.Remark || '',
  //       IssueDate: acc.IssueDate || null,
  //       Status: acc.Status || null,
  //       ParentRowId: null,
  //       DataState: { DBAction: 0 }       // 🔑 CREATE
  //     });

  //   } 
  //   // -----------------------------
  //   // EDIT VEHICLE
  //   // -----------------------------
  //   else {

  //     let existing = this.oDataEntity.vehicleMasterAccessories[0];

  //     // -------- NEW ACCESSORY in EDIT MODE --------
  //     if (!existing || existing.RowId === 0) {

  //       existing = {
  //         RowId: 0,                      // 🔑 MUST be 0
  //         PartNo: partNoRef,
  //         PartName: acc.PartName || '',
  //         Remark: acc.Remark || '',
  //         IssueDate: acc.IssueDate || null,
  //         Status: acc.Status || null,
  //         ParentRowId: vehicleRowId,
  //         DataState: { DBAction: 0 }     // 🔑 CREATE
  //       };

  //       this.oDataEntity.vehicleMasterAccessories = [existing];
  //     }
  //     // -------- UPDATE EXISTING ACCESSORY --------
  //     else {

  //       existing.PartNo = partNoRef;
  //       existing.PartName = acc.PartName || '';
  //       existing.Remark = acc.Remark || '';
  //       existing.IssueDate = acc.IssueDate || null;
  //       existing.Status = acc.Status || null;
  //       existing.ParentRowId = vehicleRowId;
  //       existing.DataState = { DBAction: 2 }; // 🔑 EDIT
  //     }
  //   }

  //   console.log(
  //     'Prepared vehicleMasterAccessories:',
  //     this.oDataEntity.vehicleMasterAccessories
  //   );
  // }


  addOrUpdateAccessory(): void {

    const acc = this.AccessoriesEmptyRecord;

    // ---- validation ----
    if (!acc?.PartNo || acc.PartNo.Code === '-1') {
      ManageMsgPanel.showScreenMessage('error', 'Please select Part No', this);
      return;
    }

    if (!this.oDataEntity.vehicleMasterAccessories) {
      this.oDataEntity.vehicleMasterAccessories = [];
    }

    const vehicleRowId = this.oDataEntity.vehicleMasterDataModel?.RowId || null;

    // =========================
    // ✏️ EDIT MODE
    // =========================
    if (this.editingIndexAcc !== null) {

      const existing = this.oDataEntity.vehicleMasterAccessories[this.editingIndexAcc];

      this.oDataEntity.vehicleMasterAccessories[this.editingIndexAcc] = {
        ...existing,                       // keep RowId
        PartNo: acc.PartNo,
        PartName: acc.PartName || '',
        Remark: acc.Remark || '',
        IssueDate: acc.IssueDate || null,
        Status: acc.Status || null,
        ParentRowId: vehicleRowId,
        DataState: { DBAction: 2 }          // UPDATE
      };

      this.editingIndexAcc = null;
    }
    // =========================
    // ➕ ADD MODE
    // =========================
    else {

      this.oDataEntity.vehicleMasterAccessories.push({
        RowId: 0,                           // 🔑 important
        PartNo: acc.PartNo,
        PartName: acc.PartName || '',
        Remark: acc.Remark || '',
        IssueDate: acc.IssueDate || null,
        Status: acc.Status || null,
        ParentRowId: vehicleRowId,
        DataState: { DBAction: 0 }          // CREATE
      });
    }

    // ---- reset form ----
    this.AccessoriesEmptyRecord = JSON.parse(this.sAccessoriesEmpty);
    this.AccessoriesEmptyRecord.RowId = UtilityService.getRandomRowId();
    this.oComboDialogService.autoPopulateComboTexts(
      this.AccessoriesEmptyRecord,
      'PartNo',
      'PartNO'
    );
    console.log('Accessories list:', this.oDataEntity.vehicleMasterAccessories);
  }
  addOrUpdateVehEmi(): void {

    const emi = this.EmiEmptyRecord;
    this.extractYearMonth(emi);

    if (!emi.Year || !emi.Month) {
      ManageMsgPanel.showScreenMessage(
        'error',
        'Please select Year-Month',
        this
      );
      return;
    }
    // if (!emi?.Month || emi.Month.trim() === '') {
    //   ManageMsgPanel.showScreenMessage('error', 'Please enter Month', this);
    //   return;
    // }
    if (!emi?.Amount || emi.Amount <= 0) {
      ManageMsgPanel.showScreenMessage('error', 'Please enter valid Amount', this);
      return;
    }

    // if (!emi?.Status || emi.Status.Code === '-1') {
    //   ManageMsgPanel.showScreenMessage('error', 'Please select Status', this);
    //   return;
    // }

    if (!this.oDataEntity.vehicleMasterEmi) {
      this.oDataEntity.vehicleMasterEmi = [];
    }

    const vehicleRowId =
      this.oDataEntity.vehicleMasterDataModel?.RowId || null;

    // =========================
    // ✏️ EDIT MODE
    // =========================
    if (this.editingIndexEmi !== null) {

      const existing = this.oDataEntity.vehicleMasterEmi[this.editingIndexEmi];

      this.oDataEntity.vehicleMasterEmi[this.editingIndexEmi] = {
        ...existing,                     // keep RowId
        Year: emi.Year,
        Month: emi.Month,
        Amount: emi.Amount,
        IssueDate: emi.IssueDate || null,
        Status: emi.Status,
        ParentRowId: vehicleRowId,
        DataState: { DBAction: 2 }        // UPDATE
      };

      this.editingIndexEmi = null;
    }
    // =========================
    // ➕ ADD MODE
    // =========================
    else {

      this.oDataEntity.vehicleMasterEmi.push({
        RowId: 0,                         // 🔑 important for ORM
        Year: emi.Year,
        Month: emi.Month,
        Amount: emi.Amount,
        IssueDate: emi.IssueDate || null,
        Status: emi.Status,
        ParentRowId: vehicleRowId,
        DataState: { DBAction: 0 }        // CREATE
      });
    }

    // =========================
    // 🔄 RESET FORM
    // =========================
    this.EmiEmptyRecord = JSON.parse(this.sEmiEmpty);
    this.EmiEmptyRecord.RowId = UtilityService.getRandomRowId();

    this.oComboDialogService.autoPopulateComboTexts(
      this.EmiEmptyRecord,
      'Status',
      'Status'
    );

    console.log('Vehicle EMI list:', this.oDataEntity.vehicleMasterEmi);
  }

  //isSubmitting: boolean = false;

  VehicleEntrySave(oEvent: any): void {


    if (this.isSubmitting) {
      return;
    }

    this.isSubmitting = true;
    if (oGbThis.oDataEntity.vehicleMasterDataModel?.RtoNumber) {
      oGbThis.oDataEntity.vehicleMasterDataModel.RtoNumber =
        oGbThis.oDataEntity.vehicleMasterDataModel.RtoNumber.toUpperCase();
    }
    //this.prepareAccessoriesForSave();
    // if (sGbEntityRowId === '-1') {

    //   if (!oGbThis.oDataEntity.vehicleMasterAccessories) {
    //     oGbThis.oDataEntity.vehicleMasterAccessories = [];
    //   }

    //   oGbThis.oDataEntity.vehicleMasterAccessories.push({
    //     RowId: 0,                                  // 🔑 CREATE
    //     PartNo: oGbThis.AccessoriesEmptyRecord.PartNo,
    //     PartName: oGbThis.AccessoriesEmptyRecord.PartName || '',
    //     Remark: oGbThis.AccessoriesEmptyRecord.Remark || '',
    //     IssueDate: oGbThis.AccessoriesEmptyRecord.IssueDate || null,
    //     Status: oGbThis.AccessoriesEmptyRecord.Status || null,
    //     ParentRowId: null,                         // New vehicle
    //     DataState: { DBAction: 0 }                 // 🔑 CREATE
    //   });

    // }
      const drv = oGbThis.oDataEntity.vehicleMasterDataModel;
  drv.Driver = drv.Driver || { Code: '-1', Text: '' };
 // drv.VehicleLedger = drv.VehicleLedger || { Code: '-1', Text: '' };
  drv.DriverName = drv.Driver.Text || '';
  if (sGbEntityRowId === '-1') {
    drv.CreatedBy = {
      Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      Text: oGbThis.oLogisticSessionData.LoginUser.Text
    };
    drv.CreateDate = oGbThis.Currentdatetime;
    drv.CreatedIP = oGbThis.oLocalIP;
  } else {
    drv.UpdatedBy = {
      Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      Text: oGbThis.oLogisticSessionData.LoginUser.Text
    };
    drv.UpdateDate = oGbThis.Currentdatetime;
    drv.UpdatedIP = oGbThis.oLocalIP;
  }


    const sUserEntryVehicleEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { "saveEntityGraph": sUserEntryVehicleEntityGraph };
    const sContext = "saveEntityGraph";
    const lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.vehicleMasterDataModel);

    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }



    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {

          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
            this.isSubmitting = false;
            return;
          }

          oGbThis.oComboDialogService.openInfoDialog(
            lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
            lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
            oApiResponse.DataOutPackets["StatusMsg"],
            ['ok']
          ).afterClosed().subscribe(() => {
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

            if (sGbEntityRowId == '-1') {
              oGbThis.onClickGoToNewEntry(oEvent, '-1');
            } else {
              oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
            }

            ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
            this.isSubmitting = false;
          });
        }
      );
    } else {
      this.isSubmitting = false;
    }
  }


  // Managepresavevalidation(): string {
  //   let msg = "";

  //   const vehicleMasterDataModel = oGbThis.oDataEntity.vehicleMasterDataModel;

  //   if (vehicleMasterDataModel) {
  //     let rtoNumber = vehicleMasterDataModel.RtoNumber;

  //     if (!rtoNumber || rtoNumber.trim() === "") {
  //       msg += "Please enter vehicle number.\n";
  //     } else {
  //       // Convert to uppercase for validation
  //       rtoNumber = rtoNumber.toUpperCase();
  //       const vehicleNoPattern = /^[A-Z]{2}\d{1,2}[A-Z]{0,2}\d{1,4}$/;

  //       if (!vehicleNoPattern.test(rtoNumber)) {
  //         msg += "RTO No format is not correct.\n";
  //       }
  //     }
  //   } else {
  //     msg += "Vehicle master data is missing.\n";
  //   }

  //   return msg.trim();
  // }
  Managepresavevalidation(): string {
    let msg = "";

    const vehicleMasterDataModel = oGbThis.oDataEntity.vehicleMasterDataModel;

    if (vehicleMasterDataModel) {
      let rtoNumber = vehicleMasterDataModel.RtoNumber;
      if (!rtoNumber || rtoNumber.trim() === "") {
        msg += "Please enter vehicle number.\n";
      }
      // else {
      //   // Convert to uppercase for validation
      //   rtoNumber = rtoNumber.toUpperCase();
      //   const vehicleNoPattern = /^[A-Z]{2}\d{1,2}[A-Z]{0,2}\d{1,4}$/;
      //   if (!vehicleNoPattern.test(rtoNumber)) {
      //     msg += "Please enter a valid RTO Number (e.g. MH12NG4272).\n";
      //   }
      // }
      else {

        const validationMsg = UtilityService.validateVehicleNumber(rtoNumber);

        if (validationMsg) {
          msg += validationMsg + "\n";
        }
      }

      if (
        !vehicleMasterDataModel.VehicleVendorAccount ||
        !vehicleMasterDataModel.VehicleVendorAccount.Text ||
        vehicleMasterDataModel.VehicleVendorAccount.Text.trim() === ""
      ) {
        msg += "Please select Vendor.\n";
      }

      if (
        !vehicleMasterDataModel.VehicleType ||
        !vehicleMasterDataModel.VehicleType.Text ||
        vehicleMasterDataModel.VehicleType.Text.trim() === ""
      ) {
        msg += "Please select Vehicle Type.\n";
      }

      if (
        !vehicleMasterDataModel.VehicleOwnership ||
        !vehicleMasterDataModel.VehicleOwnership.Text ||
        vehicleMasterDataModel.VehicleOwnership.Text.trim() === ""
      ) {
        msg += "Please select Vehicle Owner.\n";
      }
      if (
        !vehicleMasterDataModel.VehicleOwnershipType ||
        (
          (
            vehicleMasterDataModel.VehicleOwnershipType.Code == null ||
            vehicleMasterDataModel.VehicleOwnershipType.Code == 0 ||
            vehicleMasterDataModel.VehicleOwnershipType.Code == -1   // handles '-1' and -1
          ) &&
          (
            !vehicleMasterDataModel.VehicleOwnershipType.Text ||
            vehicleMasterDataModel.VehicleOwnershipType.Text.trim() === ""
          )
        )
      ) {
        msg += "Please select Nature.\n";
      }

      if (
        vehicleMasterDataModel.LoanStartDate &&
        vehicleMasterDataModel.LoanEndDate
      ) {
        const startDate = new Date(vehicleMasterDataModel.LoanStartDate);
        const endDate = new Date(vehicleMasterDataModel.LoanEndDate);

        if (endDate < startDate) {
          msg += "Loan End Date cannot be less than Loan Start Date.\n";
        }
      }

      // Permit Date Validation
      if (
        vehicleMasterDataModel.PermitDate &&
        vehicleMasterDataModel.PermitValidTill
      ) {
        const permitDate = new Date(vehicleMasterDataModel.PermitDate);
        const permitValidTill = new Date(vehicleMasterDataModel.PermitValidTill);

        if (permitValidTill < permitDate) {
          msg += "Permit Valid Till Date cannot be less than Permit Date.\n";
        }
      }

      // Insurance Date Validation
      if (
        vehicleMasterDataModel.InsuranceFrom &&
        vehicleMasterDataModel.InsuranceTo
      ) {
        const insuranceFrom = new Date(vehicleMasterDataModel.InsuranceFrom);
        const insuranceTo = new Date(vehicleMasterDataModel.InsuranceTo);

        if (insuranceTo < insuranceFrom) {
          msg += "Insurance To Date cannot be less than Insurance From Date.\n";
        }
      }

    } else {
      msg += "Vehicle master data is missing.\n";
    }

    return msg.trim();
  }




  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }

  closeDatePicker(event: Event) {
    (event.target as HTMLInputElement).blur();
  }

  onClickBackToVehicleViewList(oEvent: any) {
    let sRoutePath: string = "VehicleList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass("fa fa-times-circle");

    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass("fa fa-info-circle");
    }
  }
}
ManageMsgPanelDoc = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'head') {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    } else
      if (page === 'bulk') {
        oGbThis.sUxMsgMode_bulk = sMsgType;
        oGbThis.sUxMsgbulk = sMsg;
      }

  }
};
function formatAuditDateForDisplay(raw: any): string {
  if (!raw) return '';

  let s = raw.toString().trim();
  if (!s || s === '0001-01-01T00:00:00') return '';

  s = s.replace(' ', 'T');
  s = s.replace(/(\.\d{3})\d+/, '$1');

  const d = new Date(s);
  if (isNaN(d.getTime())) return '';

  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  const yyyy = d.getFullYear();
  const hh = String(d.getHours()).padStart(2, '0');
  const min = String(d.getMinutes()).padStart(2, '0');

  return `${dd}/${mm}/${yyyy} ${hh}:${min}`;
}
