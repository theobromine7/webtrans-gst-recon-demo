import { CommonModule } from '@angular/common';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
// import {
//   IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons,
//   IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
//   IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
// } from '@ionic/angular';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  flagOutline, cameraOutline, folderOpenOutline, closeOutline,
  personOutline,
  carOutline,
  callOutline
} from 'ionicons/icons';
import {
  IonContent, IonHeader, IonModal, IonDatetimeButton, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonItem, IonDatetime, IonIcon,
  IonToggle, IonLabel, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol, IonRefresher, IonRefresherContent
} from '@ionic/angular';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { UtilityService } from 'src/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType } from 'src/framework/core/core-models';
//import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { merge } from 'jquery';
import { DatePipe } from '@angular/common';
import { ChangeDetectionStrategy } from '@angular/core';
import { MatButtonToggleModule } from '@angular/material/button-toggle';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { AlertController } from '@ionic/angular';
import { featuresService } from 'src/framework/core/features.service';
import { ColDef } from 'ag-grid-community';
import { HttpClient } from '@angular/common/http';
import { MatDialog } from '@angular/material/dialog';
import { MimeViewerPage } from '../../../../components/mime-viewer/mime-viewer.page';
import { AgGridAngular } from 'ag-grid-angular';
import { ActionSheetController } from '@ionic/angular';
import { Camera, CameraResultType, CameraSource } from '@capacitor/camera';
let oGbThis: any = null;
const sGbComponentId = 'LGT_TOOLS';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-podupload',
  templateUrl: './podupload.page.html',
  styleUrls: ['./podupload.page.scss'],
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    RouterModule, IonLabel, IonModal, IonDatetimeButton,
    IonContent, IonHeader, IonRefresher, IonRefresherContent, IonTitle, IonToolbar, IonButtons, IonItem, IonDatetime, IonBackButton, IonButton, IonIcon,
    IonToggle, IonCard, IonCardContent, IonCardTitle, IonGrid, IonRow, IonCol
  ]
})
export class PoduploadPage implements OnInit {
  // oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLogisticSessionData: LogisticSessionData | null = null;

  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;
  @ViewChildren('fileInput') fileInputs!: QueryList<ElementRef>;
  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 120,
  };
  //agGrid
  isAdmin: boolean = false;
  sUxMsgMode_head: string = ''; sUxMsgMode_bulk: string = '';
  sUxMsgHead: string = ''; sUxMsgbulk: string = '';
  isSubmitting: boolean = false;
  selectedTab: 'PENDING' | 'RESOLVED' = 'PENDING';
  selectedFiles: File[] = [];
  FromDate: string = '';
  ToDate: string = '';
  dynamicColumns: string[] = [];
  paginatedData: any[] = [];
  isCardView: boolean = false;
  searchTerm: string = '';


  constructor(private http: HttpClient,
    private actionSheetCtrl: ActionSheetController,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    public dialog: MatDialog,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) {
    addIcons({ briefcaseOutline, cameraOutline, folderOpenOutline, closeOutline, callOutline, personOutline, carOutline, businessOutline, flagOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });

  }

  ngOnInit1(): void {
    oGbThis = this;
    oGbThis.isAdmin = oGbThis.oLogisticSessionData.LoginUserAccessClass?.Text === 'Admin';

    const today = new Date();
    const sevenDaysAgo = new Date(today);
    sevenDaysAgo.setDate(today.getDate() - 7);
    oGbThis.FromDate = sevenDaysAgo.toISOString().split('T')[0]; // Format: YYYY-MM-DD
    oGbThis.ToDate = today.toISOString().split('T')[0];
    oGbThis.getList();
    const sLoadMsg = "Please Select File to Upload";

    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  async ngOnInit(): Promise<void> {
    oGbThis = this;

    const sessionData = await oGbThis.oLocalStorageService.getSessionData();

    if (!sessionData) {
      console.error('Session missing');
      return;
    }

    oGbThis.oLogisticSessionData = sessionData;

    oGbThis.isAdmin =
      oGbThis.oLogisticSessionData?.LoginUserAccessClass?.Text === 'Admin';

    const today = new Date();
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(today.getDate() - 7);

    oGbThis.FromDate = sevenDaysAgo.toISOString().split('T')[0];
    oGbThis.ToDate = today.toISOString().split('T')[0];

    oGbThis.getList();

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      "Please Select File to Upload",
      'head'
    );
  }
  ////// bulk start //////
  isBulkModalOpen: boolean = false;
  // onOpenBulkPODModel() {
  //   const display = `Select files to upload.`
  //   ManageMsgPanel.showScreenMessage(MsgType.Info, display, 'bulk');
  // }
  onOpenBulkPODModel() {

    const display = `Select files to upload.`;

    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      display,
      'bulk'
    );

    this.isBulkModalOpen = true;
  }
  closeBulkModal() {
    this.isBulkModalOpen = false;
  }
  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = Array.from(input.files);
    }
  }
  async onUploadBulkPOD(): Promise<void> {
    if (!oGbThis.selectedFiles.length) {
      ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
      return;
    }
    oGbThis.handleFileUpload(oGbThis.selectedFiles, '');
  }
  toggleView(event: any) {
    this.isCardView = event.detail.checked;
    console.log("View switched:", this.isCardView ? 'Table View' : 'Card View');
  }
  public async refreshData(event: any) {
    await oGbThis.getLhsListData();
    event.target.complete(); // Complete the refresh event
  }
  ///// bulk end /////

  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getList();
  }
  formatCellValue(value: any): any {
    if (value === null || value === undefined) {
      return '';
    }

    // ✅ Handle object (IMPORTANT)
    if (typeof value === 'object') {
      return value.Text || value.Code || '';
    }

    return value;
  }
  getList1(): void {

    let sContext = 'executesp',
      oInputParms: any = {
        opr: 'list',
        Doc: '',
        TAB: oGbThis.selectedTab,
        Frm: oGbThis.FromDate,
        To: oGbThis.ToDate,
        LoginUser: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        Loginbr: oGbThis.oLogisticSessionData.LoginBranch?.Code || '%'
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_POD_Master",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('datainpackets:', oDataInPackets);
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {

      const result = oApiResponse.oDataOutPackets.Result1 || [];
      oGbThis.rowData = result;
      console.log("result", result)
      if (!result.length) return;

      const excludeFields = [''];

      const dynamicCols: ColDef[] = Object.keys(result[0]).filter(key => !excludeFields.includes(key)).map((key) => {
        const isDate = oGbThis.isDateColumn(key);

        return {
          headerName: oGbThis.formatHeaderName(key),
          field: key,
          valueFormatter: isDate
            ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
            : undefined,
        };
      });
      oGbThis.columnDefs = [
        {
          headerName: 'Actions',
          cellRenderer: oGbThis.actionCellRenderer.bind(this),
          minWidth: 200,
          colId: 'actions',
          suppressSizeToFit: true
        },
        ...dynamicCols,

      ];

      // Auto-size columns
      setTimeout(() => {
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map((col: any) => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);


    }
    );
  }
  getList(): void {

    let sContext = 'executesp',
      oInputParms: any = {
        opr: 'list',
        Doc: '',
        TAB: oGbThis.selectedTab,
        Frm: oGbThis.FromDate,
        To: oGbThis.ToDate,
        LoginUser: oGbThis.oLogisticSessionData.LoginUser?.Code || '%',
        Loginbr: oGbThis.oLogisticSessionData.LoginBranch?.Code || '%',
        sUmbrellaSearchText: `%${this.searchTerm}%`,

      },
      oDataInPackets: any = {
        ProcedureName: "lgt_sp_POD_Master",
        Parms: JSON.stringify(oInputParms),
        SendSessionData: "False"
      };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const result = oApiResponse.oDataOutPackets.Result1 || [];

        oGbThis.rowData = result;
        console.log("result", result)

        if (!result.length) return;

        // ✅ SAME AS LHS
        oGbThis.dynamicColumns = Object.keys(result[0])
          .filter(key => key !== 'row_id'); // exclude if needed

        // ✅ BUILD COLUMN DEFS FROM dynamicColumns
        oGbThis.buildColumnDefs();
      }
    );
  }
  buildColumnDefs(): void {

    const dynamicCols: ColDef[] = this.dynamicColumns.map((key) => {
      const isDate = this.isDateColumn(key);

      return {
        headerName: this.formatHeaderName(key),
        field: key,
        valueFormatter: isDate
          ? (params) => this.oRafaiOrmWrapper.formatDisplayDate(params.value)
          : undefined,
      };
    });

    this.columnDefs = [
      {
        headerName: 'Actions',
        cellRenderer: this.actionCellRenderer.bind(this),
        minWidth: 200,
        colId: 'actions',
        suppressSizeToFit: true
      },
      ...dynamicCols
    ];

    // Auto size
    setTimeout(() => {
      const allCols = this.agGrid.columnApi
        .getAllColumns()
        ?.map(col => col.getColId()) || [];

      this.agGrid.columnApi.autoSizeColumns(allCols, false);
    }, 200);
  }

  async openUploadOptions(row: any) {

    const actionSheet = await this.actionSheetCtrl.create({
      cssClass: 'upload-action-sheet',
      buttons: [

        {
          text: 'Camera',
          icon: 'camera-outline',
          cssClass: 'camera-btn',
          handler: () => this.openCamera(row)
        },

        {
          text: 'Files',
          icon: 'folder-open-outline',
          cssClass: 'file-btn',
          handler: () => this.openFilePicker(row)
        },

        {
          text: 'Cancel',
          role: 'cancel',
          icon: 'close-outline',
          cssClass: 'cancel-btn centered-cancel'
        }

      ]
    });

    await actionSheet.present();
  }
  async openCamera(row: any) {

    try {

      const image = await Camera.getPhoto({
        quality: 80,
        allowEditing: false,
        resultType: CameraResultType.Uri,
        source: CameraSource.Camera
      });

      if (!image.webPath) return;

      const response = await fetch(image.webPath);
      const blob = await response.blob();

      const file = new File(
        [blob],
        `camera_${Date.now()}.jpeg`,
        { type: 'image/jpeg' }
      );

      this.handleFileUpload([file], row);

    } catch (error) {

      console.error('Camera error', error);

    }
  }
  openFilePicker(row: any) {

    const fileInput = this.fileInputs.first;

    if (fileInput) {
      fileInput.nativeElement.click();
    }

  }
  onRowFileSelected(event: any, row: any) {
    const files = Array.from(event.target.files);

    if (!files.length) return;

    oGbThis.handleFileUpload(files, row);
  }
  actionCellRenderer(params: any): HTMLElement {
    const container = document.createElement('div');
    const podStatus = params.data?.['Is POD Uploaded'];

    const fileInput = document.createElement('input');
    fileInput.type = 'file';
    fileInput.multiple = true;
    fileInput.accept = '.pdf,image/*';
    fileInput.style.marginRight = '5px';
    fileInput.addEventListener('change', (event: any) => {
      const files = Array.from(event.target.files);
      console.log('Selected files:', files);
      oGbThis.handleFileUpload(files, params.data);
    });
    container.appendChild(fileInput);

    if (podStatus === 'TRUE') {
      const btn = document.createElement('button');
      btn.className = 'btn-sm btn-outline-primary';
      btn.textContent = 'Show POD';
      btn.addEventListener('click', () => {
        oGbThis.showPOD(params.data);
      });
      container.appendChild(btn);
    }

    return container;
  }
  async handleFileUpload(files: File[], rowData: any): Promise<void> {
    if (!files || !files.length) return;

    this.isSubmitting = true;
    try {
      const docNo = rowData?.['CN ID'] || 'BULK_UPLOAD';
      const result = await this.oRafaiMimetypeHandlar.uploadPods(files, docNo);

      if (!result.success) {
        console.error("Upload error:", result.message);
        ManageMsgPanel.showScreenMessage(MsgType.Error, result.message, 'head');
      } else {
        this.oComboDialogService.openInfoDialog('Save', 'Save Status', result.message, ['ok'])
          .afterClosed().subscribe(() => {
            console.log("✅ Files uploaded:", result.message);
            ManageMsgPanel.showScreenMessage(MsgType.Info, result.message, 'head');
            this.getList();
            // reset file input
            this.selectedFiles = [];
            if (this.fileInputBulk) {
              this.fileInputBulk.nativeElement.value = '';
            }
            this.closeBulkModal();
          });
      }

    } catch (err) {
      console.error("Unexpected upload error:", err);
      ManageMsgPanel.showScreenMessage(MsgType.Error, "Unexpected upload error", 'head');
    } finally {
      this.isSubmitting = false;
    }
  }
  showPOD(rowData: any) {
    const docNumber = rowData?.['CN ID'];
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.GetPods(docNumber)
      .then((result: any) => {
        if (!result.success) {
          // Show error from service
          ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewerPage, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          oGbThis.getList();
        });
      })
      .catch((error: any) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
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
  handleExportTable() {
    oGbThis.oRafaiMimetypeHandlar.exportToCSV(oGbThis.rowData, 'PendindForPOD');
  }

}
ManageMsgPanel = {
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

