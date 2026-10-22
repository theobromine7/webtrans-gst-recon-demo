import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonHeader,IonButton,IonButtons, IonTitle, IonToolbar } from '@ionic/angular';
import { Component, Inject, OnInit, Renderer2 } from '@angular/core';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { MatDialogRef, MAT_DIALOG_DATA, MatDialog } from '@angular/material/dialog';
import { DisplayFile, InputFile } from '../../../framework/core/core-models';
import { HttpClient } from '@angular/common/http';
import { ActivatedRoute, Router } from '@angular/router';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { RafaiMimetypeHandlar } from 'src/framework/core/rafaiMimeTypeHandlar-service';
import { RestApiService } from 'src/services/api.service';
import { LogisticSessionData, MsgType } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { MatDialogModule } from '@angular/material/dialog';
const sGbComponentId = 'LGT_TOOLS';
let ManageMsgPanel: any = {};
@Component({
  selector: 'app-mime-viewer',
  templateUrl: './mime-viewer.page.html',
  styleUrls: ['./mime-viewer.page.scss'],
  standalone: true,
  imports: [IonContent,IonButton,IonButtons, IonHeader, IonTitle, IonToolbar, CommonModule, FormsModule,MatDialogModule]
})
export class MimeViewerPage implements OnInit {
//  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();

  sUxMsgMode_head: string = '';
  sUxMsgHead: string = '';
  filesToDisplay: DisplayFile[] = [];
  isAdmin: boolean = false;

  constructor(
    public dialogRef: MatDialogRef<MimeViewerPage>,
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

  // ngOnInit1(): void {
  //   this.isAdmin = this.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';

  //   this.filesToDisplay = this.data.files.map(file => this.processFile(file));
  // }
async ngOnInit(): Promise<void> {
  const sessionData = await this.oLocalStorageService.getSessionData();

  if (!sessionData) {
    console.error('Session missing');
    return;
  }

  this.oLogisticSessionData = sessionData;

  this.isAdmin =
    this.oLogisticSessionData?.LoginUserAccessClass?.Text === 'Admin';

  this.filesToDisplay = this.data.files.map(file =>
    this.processFile(file)
  );
}
  closepage(): void {
    this.dialogRef.close();
  }

  private processFile(file: InputFile): DisplayFile {
    const mimeType = this.oRafaiMimetypeHandlar.getMimeType(file.fileType);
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
    try {
      const result = await this.oRafaiMimetypeHandlar.deletePod(file.DOC, file.fileName);

      if (!result.success) {
        console.error("API Error:", result.message);
        ManageMsgPanel.showScreenMessage(MsgType.Error, result.message, 'head');
        return;
      }

      // success case → show info dialog
      this.oComboDialogService.openInfoDialog('Delete', 'File deleted successfully:', result.message, ['ok'])
        .afterClosed().subscribe(() => {
          console.log("✅ File deleted successfully:", result.message);
          ManageMsgPanel.showScreenMessage(MsgType.Info, result.message, 'head');
          this.filesToDisplay = this.filesToDisplay.filter(f => f.fileName !== file.fileName);
        });

    } catch (err) {
      console.error("Unexpected error deleting POD:", err);
      ManageMsgPanel.showScreenMessage(MsgType.Error, "Unexpected error deleting POD", 'head');
    }
  }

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
