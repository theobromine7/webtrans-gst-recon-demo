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
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { LedgersEntryComponent } from '../../Ledger/ledgers-entry/ledgers-entry.component';

let sGbComponentId = 'LGT_EMPLOYEE';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let ManageMsgPanelDoc: any = {};

let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-empentry',
  templateUrl: './empentry.component.html',
  styleUrls: ['./empentry.component.css']
})

export class empentryComponent implements OnInit {
  editingIndex: number | null = null;
  DetailEmptyRecord: any;
  uploadedDocs: { name: string, path: string }[] = [];;
  selectedFiles: File[] = [];


  onFormChangeEvent($event: Event) {

  }
  fileUrl: any;
  currentFileName: string = "";
  openDocument(base64Data: string, fileName: string) {
    let ext = oGbThis.getFileExtension(fileName);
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

    oGbThis.fileUrl = oGbThis.sanitizer.bypassSecurityTrustResourceUrl(dataUrl);
    oGbThis.currentFileName = fileName;
    oGbThis.showModal = true;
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
      `<iframe src="${(oGbThis.fileUrl as any).changingThisBreaksApplicationSecurity}" 
                style="width:100%;height:100%;" frameborder="0"></iframe>`
    );
    printWindow!.document.close();
    printWindow!.focus();
    setTimeout(() => {
      printWindow!.print();
    }, 500);
  }

  closeModal() {
    oGbThis.showModal = false;
    oGbThis.fileUrl = null;
    oGbThis.currentFileName = "";
  }

  onRemoveDriverDocument(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.employeeDocuments)
  }
  // onEditDriverDocument(index: number, driDetail: any) {
  //   oGbThis.editingIndex = index;
  //   oGbThis.DetailEmptyRecord = { ...driDetail };
  // }
  onEditDriverDocument(index: number, empDetail: any) {

    this.editingIndex = index;

    // deep copy
    this.DetailEmptyRecord = JSON.parse(JSON.stringify(empDetail));

    // ✅ force same attachment id
    this.DetailEmptyRecord.Attachmentid =
      this.oDataEntity.employeeMasterModel.Attachmentid;

    // ✅ show existing file name (for UI only)
    this.currentFileName =
      this.DetailEmptyRecord.ImageName + '.' + this.DetailEmptyRecord.ImageExtension;

    // ✅ mark update
    if (this.DetailEmptyRecord.DataState) {
      this.DetailEmptyRecord.DataState.DBAction = 2;
    }

    // reset file selection
    this.selectedFiles = [];

    console.log("EDIT EMP DOC:", this.DetailEmptyRecord);
  }
  selectedDocType: string = '';
  selectedFile: File | null = null;
  uploadDocument() {
    let msg: string[] = [];

    if (
      !oGbThis.DetailEmptyRecord.DocType2AppList ||
      !oGbThis.DetailEmptyRecord.DocType2AppList.Code ||
      oGbThis.DetailEmptyRecord.DocType2AppList.Code === "-1"
    ) {
      console.log("1check", oGbThis.DetailEmptyRecord.DocType2AppList.Code);
      msg.push(" Document Type");
    }

    if (!oGbThis.DetailEmptyRecord.DocPath || oGbThis.DetailEmptyRecord.DocPath.trim() === "") {
      console.log(oGbThis.DetailEmptyRecord.DocPath, "check");
      console.log("2check", oGbThis.DetailEmptyRecord.DocType2AppList.Code);
      msg.push(" upload Document File");
    }

    if (msg.length > 0) {
      console.log("check", oGbThis.DetailEmptyRecord.DocType2AppList.Code);
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, oGbThis);
      return;
    }

    // oGbThis.oDataEntity.vehicleDocuments.push(oGbThis.DetailEmptyRecord);
    if (oGbThis.editingIndex != null) {
      // update existing record
      oGbThis.oDataEntity.employeeDocuments[oGbThis.editingIndex] = {
        ...oGbThis.DetailEmptyRecord
      };
      oGbThis.editingIndex = null; // reset edit mode
    } else {
      // add new record
      oGbThis.oDataEntity.employeeDocuments.push({ ...oGbThis.DetailEmptyRecord });
    }
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

    // oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    // oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
    console.log("Document added:", oGbThis.oDataEntity.employeeDocuments);

    oGbThis.refreshUploadedDocs();

    // Reset inputs
    oGbThis.selectedDocType = '';
    oGbThis.selectedFile = null;

    // Clear file input UI also
    if (oGbThis.fileInput) {
      oGbThis.fileInput.nativeElement.value = '';
    }
  }
  documentPaths: any = {
    AdharPath: '',
    DlPath: '',
    PanPath: ''
  };
  refreshUploadedDocs() {
    oGbThis.uploadedDocs = [];
    if (oGbThis.documentPaths.AdharPath) {
      oGbThis.uploadedDocs.push({ name: "Adhar", path: oGbThis.documentPaths.AdharPath });
    }
    if (oGbThis.documentPaths.RCPath) {
      oGbThis.uploadedDocs.push({ name: "DL", path: oGbThis.documentPaths.DlPath });
    }
    if (oGbThis.documentPaths.InsurancePath) {
      oGbThis.uploadedDocs.push({ name: "Pan", path: oGbThis.documentPaths.PanPath });
    }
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
        oNewDoc.FileExt = oGbThis.getFileExtension(file.name);

        oGbThis.DetailEmptyRecord = oNewDoc;
      };

      reader.readAsDataURL(file);
      oGbThis.selectedFile = file;
    }
  }
  getFileExtension(filename) {
    var ext = /^.+\.([^.]+)$/.exec(filename);
    return ext == null ? "" : ext[1];
  }
  onDocTypeChange(event: any) {
    const selectedCode = event.target.value;
    const selectedObj = oGbThis.oAppDataLists.DRIVER_DOCTYPE
      .find(x => x.Code === selectedCode);

    if (selectedObj) {
      oGbThis.DetailEmptyRecord.DocType2AppList.Text = selectedObj.Text;
    }
  }
  DRIVERstatus: any;


  onClickBackToEmployeeViewList(oEvent: any) {
    let sRoutePath: string = "emplist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );

  }


  selectedTab: string = 'basic';
  oDataEntity: any = {};
  // Driver object bound to the form inputs
  selectedDriver: any = {};
  showModal: boolean;
  driverdetail: any = {};


  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,

    private sanitizer: DomSanitizer,
    private dialog: MatDialog
  ) { }
  @ViewChildren('City,State,LicenseState,DriverArea,Country,Ledger', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;
  @ViewChild('fileInput') fileInput!: ElementRef; sUxMsg: string = '';
  sDetailEmpty: any = {};
  sUxMsgMode: string = '';
  AddressEmptyRecord: any = {};
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //citytext: string = '';
  sDebugInfo: string = '';
  // sUxMsg: string = '';
  // sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];

      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData();
    });
  }

  openLedgerEntry(fieldToUpdate: string): void {

    const dialogRef = this.dialog.open(LedgersEntryComponent, {
      width: '70vw',
      disableClose: true,
      data: {
        isModal: true,
        fieldToUpdate: fieldToUpdate,
        EntityRowId: '-1'   //  ALWAYS NEW
      }
    });

    dialogRef.afterClosed().subscribe(result => {

      if (!result) return;

      if (result.fieldToUpdate === 'Ledger') {

        this.oDataEntity.partyMaster.BusCustLedger.Code = String(result.Ledger_Code);
        this.oDataEntity.partyMaster.BusCustLedger.Text = result.Ledger_Text;

        this.oComboDialogService.autoPopulateComboTexts(
          this.oDataEntity.partyMaster,
          'BusCustLedger',
          'CustLedger'
        );
      }
    });
  }

  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;

      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }

  }
  
  getEntryPageData(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DRIVER_STATUS,SALARY_TYPE,DRIVER_DOCTYPE,EMPLOYEE_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse('LGT_EMPLOYEE', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Employee API Response:", oApiResponse);
      console.log("Employee DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      // Load app variables and dropdowns
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      console.log('RAW employeeMasterModel:', oGbThis.oDataEntity.employeeMasterModel);


console.log('RAW CreatedDate:', oGbThis.oDataEntity.employeeMasterModel.CreatedDate);
console.log('RAW UpdatedDate:', oGbThis.oDataEntity.employeeMasterModel.UpdatedDate);


      if (oGbThis.oDataEntity.employeeMasterModel.LeaveDate) {
        oGbThis.oDataEntity.employeeMasterModel.LeaveDate =
          oGbThis.oDataEntity.employeeMasterModel.LeaveDate.toString().substring(0, 10);
      }
      if (oGbThis.oDataEntity.employeeMasterModel.JoiningDate) {
        oGbThis.oDataEntity.employeeMasterModel.JoiningDate =
          oGbThis.oDataEntity.employeeMasterModel.JoiningDate.toString().substring(0, 10);
      }

oGbThis.oDataEntity.employeeMasterModel.CreatedDateDisplay =
  formatAuditDateForDisplay(oGbThis.oDataEntity.employeeMasterModel.CreatedDate);
oGbThis.oDataEntity.employeeMasterModel.UpdatedDateDisplay =
  formatAuditDateForDisplay(oGbThis.oDataEntity.employeeMasterModel.UpdatedDate);
  
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      //oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("oGbThis.oAppDataLists:", oGbThis.oAppDataLists);

      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.employeeMasterModel.Attachmentid =
          UtilityService.getRandomRowId();

        oGbThis.oDataEntity.employeeMasterModel.UploadImgCount = 1;

        console.log("Vehicle NEW Attachmentid",
          oGbThis.oDataEntity.employeeMasterModel.Attachmentid);
      }


      // ✅ EDIT VEHICLE
      if (sGbEntityRowId != '-1') {

        // if backend didn't send attachment id
        if (!oGbThis.oDataEntity.employeeMasterModel.Attachmentid) {

          if (oGbThis.oDataEntity.employeeDocuments?.length) {
            // take from existing image name
            const first = oGbThis.oDataEntity.employeeDocuments[0].ImageName;
            oGbThis.oDataEntity.employeeMasterModel.Attachmentid =
              first.split('_')[0];
          }
          else {
            // fallback
            // oGbThis.oDataEntity.employeeMasterModel.Attachmentid =
            //   oGbThis.oDataEntity.employeeMasterModel.RtoNumber;
            oGbThis.oDataEntity.employeeMasterModel.Attachmentid =
              UtilityService.getRandomRowId();
          }
        }

        // ✅ always fix counter
        const count = oGbThis.oDataEntity.employeeDocuments?.length || 0;
        oGbThis.oDataEntity.employeeMasterModel.UploadImgCount = count + 1;

        console.log("Vehicle EDIT Attachmentid",
          oGbThis.oDataEntity.employeeMasterModel.Attachmentid,
          "Next:", oGbThis.oDataEntity.employeeMasterModel.UploadImgCount);
      }
      // For detail child records (like license / bank / reference) — adapt accordingly

      console.log("Employee DataEntity", oGbThis.oDataEntity);
      console.log("Employee lists", oGbThis.oAppDataLists);
     


      if (!oGbThis.isEditMode) {
        // Status: Active (first option in DRIVER_STATUS)
        if (oGbThis.oAppDataLists.DRIVER_STATUS?.length > 0) {
          oGbThis.oDataEntity.employeeMasterModel.Status = {
            Code: oGbThis.oAppDataLists.DRIVER_STATUS[1].Code,
            Text: oGbThis.oAppDataLists.DRIVER_STATUS[1].Text
          };
        }

        // SalaryType: Monthly (first option in SALARY_TYPE)
        if (oGbThis.oAppDataLists.SALARY_TYPE?.length > 0) {
          oGbThis.oDataEntity.employeeMasterModel.SalaryType = {
            Code: oGbThis.oAppDataLists.SALARY_TYPE[3].Code,
            Text: oGbThis.oAppDataLists.SALARY_TYPE[3].Text
          };
        }
        console.log(oGbThis.oDataEntity.employeeMasterModel.Status.Code);
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DRIVER_STATUS':
        const DRIVER_STATUS = oGbThis.oAppDataLists.DRIVER_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.employeeMasterModel.Status.Code
        );
        if (DRIVER_STATUS) {
          oGbThis.oDataEntity.employeeMasterModel.Status.Text = DRIVER_STATUS.Text;
        }
        console.log('Status', oGbThis.oDataEntity.employeeMasterModel.Status.Code, oGbThis.oDataEntity.employeeMasterModel.Status.Text);
        break;
      case 'EMPLOYEE_TYPE':
        const EMPLOYEE_TYPE = oGbThis.oAppDataLists.EMPLOYEE_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.employeeMasterModel.Type.Code
        );
        if (EMPLOYEE_TYPE) {
          oGbThis.oDataEntity.employeeMasterModel.Type.Text = EMPLOYEE_TYPE.Text;
        }
        console.log('Type ', oGbThis.oDataEntity.employeeMasterModel.Type.Code, oGbThis.oDataEntity.employeeMasterModel.Type.Text);
        break;
      default:
        break;
    }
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

    // if (!oGbThis.selectedFiles.length && oGbThis.editingIndex == null) {
    //   ManageMsgPanelDoc.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
    //   return;
    // }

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
      if (msg.length > 0) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select: ${msg.join(", ")}`,
          oGbThis
        );
        return;
      }
    }

    // ✅ File validation: only if no existing file in edit mode
    // if ((!files || files.length === 0) && !this.DetailEmptyRecord.ImageName) {
    //   msg.push("upload Document File");
    // }

    if (msg.length > 0) {
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, this);
      return;
    }

    this.isSubmitting = true;

    try {
      const attachmentId = this.oDataEntity.employeeMasterModel.Attachmentid;
      if (!attachmentId) {
        ManageMsgPanelDoc.showScreenMessage(
          MsgType.Warning,
          "Attachment ID not found.",
          "head"
        );
        return;
      }

      //let UploadCount = this.oDataEntity.employeeMasterModel.UploadImgCount;
      let UploadCount = this.getNextUploadCount();

      // ✅ edit → keep same index count
      if (this.editingIndex != null) {
        UploadCount = this.oDataEntity.employeeDocuments[this.editingIndex]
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
          this.oDataEntity.employeeMasterModel.UploadImgCount += 1;
        }
      } else {
        lastExtension = this.DetailEmptyRecord.ImageExtension;
      }

      // ===============================
      // ✅ Update or Add row
      // ===============================
      if (this.editingIndex != null) {
        this.oDataEntity.employeeDocuments[this.editingIndex] = {
          ...this.oDataEntity.employeeDocuments[this.editingIndex],
          ...this.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          DataState: { DBAction: 2 },
        };
        this.editingIndex = null;
      } else {
        this.oDataEntity.employeeDocuments.push({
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
  private getNextUploadCount(): number {
    const docs = this.oDataEntity?.employeeDocuments || [];

    if (!docs.length) {
      return 1;
    }

    let max = 0;

    docs.forEach((d: any) => {
      if (d.ImageName) {
        const parts = d.ImageName.split('_');
        const idx = Number(parts[1]);
        if (!isNaN(idx)) {
          max = Math.max(max, idx);
        }
      }
    });

    return max + 1;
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


  // onRemoveAttachDoccuments(index: number, imgname: string): void {


  //   if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
  //     return;
  //   }


  //   oGbThis.deleteimg('', imgname);

  //   oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
  //     index,
  //     oGbThis.oDataEntity.employeeDocuments
  //   );
  // }
  onRemoveAttachDoccuments(index: number, imgname: string): void {


    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }


    oGbThis.deleteimg('', imgname);

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.employeeDocuments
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
  // isSubmitting: boolean = false;
  saveEmployee(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;

      const drv = oGbThis.oDataEntity.employeeMasterModel;

  if (sGbEntityRowId === '-1') {
    // NEW record — stamp CreatedBy/CreatedDate/CreatedIP once
    drv.CreatedBy = {
      Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      Text: oGbThis.oLogisticSessionData.LoginUser.Text
    };
    drv.CreatedDate = oGbThis.Currentdatetime;
    drv.CreatedIP = oGbThis.oLocalIP;
  } else {
    // EXISTING record — CreatedBy/CreatedDate must NOT change; only stamp Updated*
    drv.UpdatedBy = {
      Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      Text: oGbThis.oLogisticSessionData.LoginUser.Text
    };
    drv.UpdatedDate = oGbThis.Currentdatetime;
  drv.UpdatedIP = oGbThis.oLocalIP;
  }
    let sUserEntryEmployeeEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEmployeeEntityGraph },
      sContext = "saveEntityGraph";

    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }
    if (confirm('Are you sure you want to Save Employee Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          let msg: string = "";
          // If presave validation passed but save failed → uniqueness error
          if (invalidField === "") {
            // msg = "Employee No / PAN / Aadhaar / Badge / License number already exists.";
            ManageMsgPanel.showScreenMessage(MsgType.Error, (oApiResponse.DataOutPackets?.["StatusMsg"] || "") + " " + msg, 'head')
          }
          else {
            oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis); 
          };
        }
        else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId == '-1') {
                ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, 'head');
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              }
              else {
                ManageMsgPanel.showScreenMessage(MsgType.Info, statusMessage, 'head');
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      }
      );
    } else {
      oGbThis.isSubmitting = false;
    }


  }


  // onClickGoToNewEntry(sEntityRowId: any) {
  //   let sRoutePath: string = "empentry";
  //   oGbThis.oRouter.navigate(
  //     [sRoutePath], {
  //     queryParams:
  //       { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
  //     queryParamsHandling: null
  //   });
  // }


  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "empentry";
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


  Managepresavevalidation(): string {
    let msg = "";

    const drv = oGbThis.oDataEntity.employeeMasterModel;

    // --- Required Fields ---
    if (!drv?.Type || drv.Type.Code === '-1' || !drv.Type.Text?.trim()) {
      msg += "Designation,";
    }
    if (!drv.Name || drv.Name.trim() === "") {
      msg += "Name,";
    } else if (drv.Name.length > 100) {
      msg += "Name cannot exceed 100 characters.";
    }
    else {
      // Allow letters, numbers, space and these special characters: _ & %
      const regex = /^[a-zA-Z0-9 &_~']+$/;

      if (!regex.test(drv.Name)) {
        msg += "Name can contain only letters, numbers and special characters (_ & % ).";
      }
    }
    if (!drv?.Status || drv.Status.Code === '-1' || !drv.Status.Text?.trim()) {
      msg += "Status,";
    }
    if (drv?.Type?.Text?.trim().toLowerCase() === 'driver') {

      if (!drv?.Ledger || drv.Ledger.Code === '-1' || !drv.Ledger.Text?.trim()) {
        msg += "Ledger,";
      }

    }

    if (!drv.EmplNo || drv.EmplNo.trim() === "") {
      msg += "Employee No,";
    } else if (drv.EmplNo.length > 50) {
      msg += "Employee Number cannot exceed 50 characters. ";
    }
    else {
      // Allow letters, numbers, space and these special characters: _ & %
      const regex = /^[a-zA-Z0-9 &_~']+$/;

      if (!regex.test(drv.EmplNo)) {
        msg += "EmplNo Class can contain only letters, numbers and special characters (_ & % ).";
      }
    }

    if (!drv?.SalaryType || drv.SalaryType.Code === "-1" || !drv.SalaryType.Text?.trim()) {
      msg += "Salary Type,";
    }


    if (!drv.Mobile || !/^[0-9]{10}$/.test(drv.Mobile)) {
      msg += "10-digit Mobile number,";
    } else if (drv.Mobile.length > 15) {
      msg += "Mobile number cannot exceed 15 digits. ";
    }

    if (!drv.DlNo || drv.DlNo.trim() === "") {
      msg += "DL No,";
    } else if (drv.DlNo.length > 50) {
      msg += "DL No cannot exceed 50 characters. ";
    }
    else {
      // Allow letters, numbers, space and these special characters: _ & %
      const regex = /^[a-zA-Z0-9 &_~']+$/;

      if (!regex.test(drv.DlNo)) {
        msg += "DL can contain only letters, numbers and special characters (_ & % ).";
      }
    }

    if (!drv.LicenseClass || drv.LicenseClass.trim() === "") {
      msg += "License Class,";
    } else if (drv.LicenseClass.length > 20) {
      msg += "License Class cannot exceed 20 characters. ";
    }
    else {
      // Allow letters, numbers, space and these special characters: _ & %
      const regex = /^[a-zA-Z0-9 &_~']+$/;

      if (!regex.test(drv.LicenseClass)) {
        msg += "License Class can contain only letters, numbers and special characters (_ & % ).";
      }
    }

    if (!drv.LicenseState?.Text || drv.LicenseState.Text.trim() === "") {
      msg += "License State,";
    }


    if (drv.AreaPincode?.Text && (!drv.Address || drv.Address.trim() === "")) {
      msg += "Please enter Address when Area/PinCode is selected. ";
    } else if (drv.Address && drv.Address.length > 255) {
      msg += "Address cannot exceed 255 characters. ";
    }

    // --- Email ---
    if (!drv.Email || drv.Email.trim() === "") {
      msg += "Email.";
    } else if (!/^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,4}$/i.test(drv.Email)) {
      msg += "Please enter a valid Email. ";
    } else if (drv.Email.length > 100) {
      msg += "Email cannot exceed 100 characters. ";
    }

    // --- Optional Home Phone ---
    if (drv.HomePhone && !/^[0-9]{10}$/.test(drv.HomePhone)) {
      msg += "Please enter a valid 10-digit Home Phone number. ";
    } else if (drv.HomePhone && drv.HomePhone.length > 15) {
      msg += "Home Phone cannot exceed 15 digits. ";
    }

    // --- Other lengths for badge, PAN, Aadhaar ---
    if (drv.PanNo && drv.PanNo.length > 10) {
      msg += "PAN cannot exceed 10 characters. ";
    }
    if (drv.AadhaarNo && drv.AadhaarNo.length > 12) {
      msg += "Aadhaar cannot exceed 12 digits. ";
    }
    if (drv.BadgeNo && drv.BadgeNo.length > 20) {
      msg += "Badge Number cannot exceed 20 characters. ";
    }

    // --- If all frontend validations pass, show DB uniqueness errors if save fails ---
    if (msg.trim() === "") {
      // You can set a flag to show after server save failure
      // Example: msg = "Employee / PAN / Aadhaar / Badge / License number already exists.";
    }

    return msg.trim();
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.employeeMasterModel)) {
      sLoadMsg = "Please enter data to create new Employee entry";
    } else {
      sLoadMsg = "Selected Employee Record is open for update";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCityForDriver':
        // Add filters if needed
        break;
      case 'SelectStateForDriver':
        // Add filters if needed
        break;
      case 'SelectLicenseStateForDriver':
        // Example: filter license states if tied to session/branch
        break;
      case 'SelectAreaForEmployee':
        break;
      case 'SelectCountryForEmployee':
        break;
      default:
    }
    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], sComboTargetId: string = 'dummy', oSearchDataMode: SearchDataMode): void {
    let lDataSelected: boolean = (aSelectedRecords.length > 0);
    if (!lDataSelected) {
      return;
    }

    switch (sSearchDataConfigId) {
      case 'SelectCityForDriver':
        oGbThis.oDataEntity.employeeMasterModel.City.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.employeeMasterModel.City.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'City';
        break;

      case 'SelectStateForDriver':
        oGbThis.oDataEntity.employeeMasterModel.State.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.employeeMasterModel.State.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'State';
        break;

      case 'SelectLicenseStateForDriver':
        oGbThis.oDataEntity.employeeMasterModel.LicenseState.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.employeeMasterModel.LicenseState.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'LicenseState';
        break;
      //
      case 'SelectLedgerForParty_Master':
        oGbThis.oDataEntity.employeeMasterModel.Ledger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.employeeMasterModel.Ledger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Ledger';
        break;

      case 'SelectAreaForEmployee':
        oGbThis.oDataEntity.employeeMasterModel.AreaPincode.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.employeeMasterModel.AreaPincode.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.employeeMasterModel.City.Code = aSelectedRecords[0].city_Code;
        oGbThis.oDataEntity.employeeMasterModel.City.Text = aSelectedRecords[0].cityname_Text;

        oGbThis.oDataEntity.employeeMasterModel.State.Code = aSelectedRecords[0].state_Code;
        oGbThis.oDataEntity.employeeMasterModel.State.Text = aSelectedRecords[0].state_Text;

        oGbThis.oDataEntity.employeeMasterModel.Country.Code = aSelectedRecords[0].country_Code;
        oGbThis.oDataEntity.employeeMasterModel.Country.Text = aSelectedRecords[0].country_Text;
        sComboTargetId = 'DriverArea';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.employeeMasterModel, 'City,State,Country', 'City,State,Country');
        break;
      case 'SelectCountryForEmployee':
        oGbThis.oDataEntity.employeeMasterModel.Country.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.employeeMasterModel.Country.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Country';
        break;
      default:
    }
  }


  validateForm() {
    throw new Error('Method not implemented.');
  }

  // Initialize/reset driver object

  tabs: string[] = ['basic', 'group', 'contact', 'employment', 'bank', 'reference', 'Document'];
  // start with first tab

  toggleTab(tab: string) {
    this.selectedTab = tab;
  }

  goNextTab() {
    const index = this.tabs.indexOf(this.selectedTab);
    if (index < this.tabs.length - 1) {
      this.selectedTab = this.tabs[index + 1];
    }
  }

  goPrevTab() {
    const index = this.tabs.indexOf(this.selectedTab);
    if (index > 0) {
      this.selectedTab = this.tabs[index - 1];
    }
  }

  isFirstTab(): boolean {
    return this.selectedTab === this.tabs[0];
  }

  isLastTab(): boolean {
    return this.selectedTab === this.tabs[this.tabs.length - 1];
  }


  openModal() {
    this.showModal = true;
  }


}
// Local helper — tries common casing variants so it works regardless of backend mapping quirks
function formatAuditDateForDisplay(raw: any): string {
  if (!raw) return '';

  let s = raw.toString().trim();
  if (!s || s === '0001-01-01T00:00:00') return '';   // guard against .NET default DateTime

  s = s.replace(' ', 'T');
  s = s.replace(/(\.\d{3})\d+/, '$1');

  const d = new Date(s);
  if (isNaN(d.getTime())) return '';

  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  const yyyy = d.getFullYear();

  return `${dd}-${mm}-${yyyy}`;
}

// NEW — resolves the raw value across possible key-name variants before formatting
function getAuditDateDisplay(model: any, ...keys: string[]): string {
  for (const key of keys) {
    if (model && model[key]) {
      return formatAuditDateForDisplay(model[key]);
    }
  }
  return '';
}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelCN') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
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