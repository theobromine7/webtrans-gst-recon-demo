import { Component, Inject, OnInit, Renderer2 } from '@angular/core';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { MatDialogRef, MAT_DIALOG_DATA, MatDialog } from '@angular/material/dialog';
import { DisplayFile, InputFile } from '../../framework/core/core-models';
import { HttpClient } from '@angular/common/http';
import { ActivatedRoute, Router } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';

const sGbComponentId = 'LGT_TOOLS';
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-mime-viewer',
  templateUrl: './mime-viewer.component.html',
  styleUrls: ['./mime-viewer.component.css']
})
export class MimeViewerComponent implements OnInit {
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sUxMsgMode_head: string = '';
  sUxMsgHead: string = '';
  filesToDisplay: DisplayFile[] = [];
  isAdmin: boolean = false;

  constructor(
    public dialogRef: MatDialogRef<MimeViewerComponent>,
    @Inject(MAT_DIALOG_DATA) public data: { files: InputFile[] },
    private sanitizer: DomSanitizer,
    private http: HttpClient,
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
    this.isAdmin = this.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';

    this.filesToDisplay = this.data.files.map(file => this.processFile(file));
  }

  closepage(): void {
    this.dialogRef.close();
  }

  private processFile(file: InputFile): DisplayFile {
    const mimeType = this.getMimeType(file.fileType);
    const sanitizedBase64 = file.base64.replace(/\s/g, '');
    const dataUrl = `data:${mimeType};base64,${sanitizedBase64}`;
    let safeUrl: SafeResourceUrl;

    if (mimeType === 'application/pdf' || mimeType.startsWith('image/')) {
      safeUrl = this.createBlobUrl(sanitizedBase64, mimeType);
    } else {
      // Fallback: Use data URL for download or link
      safeUrl = this.sanitizer.bypassSecurityTrustResourceUrl(dataUrl);
    }

    return {
      DOC: file.DOC,
      fileName: file.fileName,
      mimeType,
      safeUrl,
      base64: sanitizedBase64,
      isImage: mimeType.startsWith('image/'),
      isPdf: mimeType === 'application/pdf'
    };
  }

  private createBlobUrl(base64: string, mimeType: string): SafeResourceUrl {
    const byteCharacters = atob(base64);
    const byteNumbers = Array.from(byteCharacters, char => char.charCodeAt(0));
    const byteArray = new Uint8Array(byteNumbers);
    const blob = new Blob([byteArray], { type: mimeType });
    const url = URL.createObjectURL(blob);
    return this.sanitizer.bypassSecurityTrustResourceUrl(url);
  }

  openPdfInNewTab(base64: string): void {
    const byteCharacters = atob(base64);
    const byteNumbers = Array.from(byteCharacters, c => c.charCodeAt(0));
    const byteArray = new Uint8Array(byteNumbers);
    const blob = new Blob([byteArray], { type: 'application/pdf' });
    const blobUrl = URL.createObjectURL(blob);
    window.open(blobUrl, '_blank');
  }


  async deletePOD(file: { fileName: string; DOC: string }): Promise<void> {

    const oDataInPackets = {
      FName: file.fileName,
      DOC: file.DOC
    };

    const sContext = "DeletePOD";

    const requestPayload = {
      ComponentId: "LGT_LR",
      FlowContext: sContext,
      DataInPackets: oDataInPackets,
    };

    console.log("Delete Payload:", requestPayload);

    this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result < 0) {
        console.error("API Error:", oApiResponse.ErrorMsg);
        ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.DataOutPackets["StatusMsg"], 'head');
      } else {
        
        this.oComboDialogService.openInfoDialog('Delete', 'FIle deleted successfully:', oApiResponse.ErrorMsg, ['ok'])
          .afterClosed().subscribe(() => {
            console.log("✅ All files uploaded successfully:", oApiResponse.DataOutPackets);
            ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.ErrorMsg, 'head');
            this.filesToDisplay = this.filesToDisplay.filter(f => f.fileName !== file.fileName);
          });
      }

    });
  }


  private getMimeType(extensionOrMime: string): string {
    if (!extensionOrMime) return 'application/octet-stream';

    const cleaned = extensionOrMime.trim().toLowerCase().replace(/^\./, '');

    // If input is already a MIME type
    if (cleaned.includes('/')) return cleaned;

    switch (cleaned) {
      // PDF
      case 'pdf': return 'application/pdf';

      // Images
      case 'jpeg':
      case 'jpg':
      case 'jfif':
      case 'pjpeg':
      case 'pjp': return 'image/jpeg';
      case 'png': return 'image/png';
      case 'gif': return 'image/gif';
      case 'bmp': return 'image/bmp';
      case 'webp': return 'image/webp';
      case 'svg': return 'image/svg+xml';
      case 'ico':
      case 'cur': return 'image/x-icon';
      case 'tif':
      case 'tiff': return 'image/tiff';

      // Office Documents
      // case 'doc': return 'application/msword';
      // case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      // case 'xls': return 'application/vnd.ms-excel';
      // case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      // case 'ppt': return 'application/vnd.ms-powerpoint';
      // case 'pptx': return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';

      // Text & CSV
      // case 'txt': return 'text/plain';
      // case 'csv': return 'text/csv';

      // Compressed
      // case 'zip': return 'application/zip';
      // case 'rar': return 'application/vnd.rar';
      // case '7z': return 'application/x-7z-compressed';

      default: return 'application/octet-stream';
    }
  }

   ////// disable matrix ///// 
   processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    if (this.isAdmin) {
      lRetValue = false;
    }
    else {
      lRetValue = true;
    }
    return lRetValue;
  }
}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    this.sUxMsgMode_head = sMsgType;
    this.sUxMsgHead = sMsg;
  }
}
