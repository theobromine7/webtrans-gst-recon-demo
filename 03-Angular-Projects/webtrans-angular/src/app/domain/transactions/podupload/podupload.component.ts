import { HttpClient } from '@angular/common/http';
import { Component, OnInit, Renderer2, ViewChild, ViewChildren, ElementRef, QueryList } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { UtilityService } from 'src/app/framework/core/utility.service';

import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';

import { MatDialog } from '@angular/material/dialog';
import { MimeViewerComponent } from 'src/app/Components/mime-viewer/mime-viewer.component';


let oGbThis: any = null;
const sGbComponentId = 'LGT_TOOLS';
let ManageMsgPanel: any = {};


@Component({
  selector: 'app-podupload',
  templateUrl: './podupload.component.html',
  styleUrls: ['./podupload.component.css']
})
export class PoduploadComponent implements OnInit {
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  @ViewChild('fileInputBulk') fileInputBulk!: ElementRef<HTMLInputElement>;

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
  searchTerm: string = '';


  constructor(private http: HttpClient,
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
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.isAdmin = oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';

    const today = new Date();
    const sevenDaysAgo = new Date(today);
    sevenDaysAgo.setDate(today.getDate() - 7);
    oGbThis.FromDate = sevenDaysAgo.toISOString().split('T')[0]; // Format: YYYY-MM-DD
    oGbThis.ToDate = today.toISOString().split('T')[0];
    oGbThis.getList();
    const sLoadMsg = "Please Select File to Upload";

    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  ////// bulk start //////
  onOpenBulkPODModel() {
    const display = `Select files to upload.`
    ManageMsgPanel.showScreenMessage(MsgType.Info, display, 'bulk');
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
  ///// bulk end /////

  onTabChange(tab: string): void {
    oGbThis.selectedTab = tab;
    oGbThis.getList();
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
        Loginbr : oGbThis.oLogisticSessionData.LoginBranch?.Code || '%',
        sUmbrellaSearchText: `%${this.searchTerm}%`,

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
        const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
        oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);
      }, 200);


    }
    );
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

     
      const sourcePage = 'PODUploadPage';     //   new code added for pod auto entry
      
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
      .then((result) => {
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

        const dialogRef = oGbThis.dialog.open(MimeViewerComponent, {
          width: '90%',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          oGbThis.getList();
        });
      })
      .catch((error) => {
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
