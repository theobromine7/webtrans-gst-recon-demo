import { CUSTOM_ELEMENTS_SCHEMA } from '@angular/core';
import { IonButton, IonGrid, IonIcon, IonRow, IonTitle } from '@ionic/angular';
import { CommonModule } from '@angular/common';
import { Component, Input } from '@angular/core';
import { ModalController } from '@ionic/angular';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { Filesystem, Directory, WriteFileResult } from '@capacitor/filesystem';
import { Share } from '@capacitor/share';
import { featuresService } from 'src/framework/core/features.service';

@Component({
  selector: 'app-file-viewer-modal',
  standalone: true,
  templateUrl: './file-viewer-modal.component.html',
  styleUrls: ['./file-viewer-modal.component.scss'],
  schemas: [CUSTOM_ELEMENTS_SCHEMA],
  imports: [CommonModule, IonButton, IonGrid, IonIcon, IonRow, IonTitle],
})
export class FileViewerModalComponent {
  @Input() file!: { name: string; content: string };
  fileUrl!: SafeResourceUrl;

  constructor(private modalController: ModalController, private sanitizer: DomSanitizer, private featuresService: featuresService) {}

  ngOnInit() {
    const mimeType = this.getMimeType(this.file.name);
    const blob = this.base64ToBlob(this.file.content, mimeType);
    const objectUrl = URL.createObjectURL(blob);
    this.fileUrl = this.sanitizer.bypassSecurityTrustResourceUrl(objectUrl);
  }

  getMimeType(fileName: string): string {
    const extension = fileName.split('.').pop()?.toLowerCase() || '';
    const mimeTypes: { [key: string]: string } = {
      pdf: 'application/pdf',
      doc: 'application/msword',
      docx: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      jpg: 'image/jpeg',
      png: 'image/png',
      txt: 'text/plain',
      xls: 'application/vnd.ms-excel',
      xlsx: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      ppt: 'application/vnd.ms-powerpoint',
      pptx: 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    };
    return mimeTypes[extension] || 'application/octet-stream';
  }

  isImage(fileName: string): boolean {
    return /\.(jpg|jpeg|png)$/i.test(fileName);
  }

  base64ToBlob(base64: string, mimeType: string): Blob {
    const byteCharacters = atob(base64);
    const byteNumbers = Array.from(byteCharacters).map((char) => char.charCodeAt(0));
    const byteArray = new Uint8Array(byteNumbers);
    return new Blob([byteArray], { type: mimeType });
  }

  async openExternally() {
    const mimeType = this.getMimeType(this.file.name);
    const blob = this.base64ToBlob(this.file.content, mimeType);
    const base64Data = await blob.arrayBuffer().then((buffer) => btoa(String.fromCharCode(...new Uint8Array(buffer))));

    const savedFile: WriteFileResult = await Filesystem.writeFile({
      path: this.file.name,
      data: base64Data,
      directory: Directory.Documents,
    });

    await Share.share({
      title: this.file.name,
      url: savedFile.uri,
      dialogTitle: 'Open file with',
    });
  }

//   downloadFile() {
//     const blob = this.base64ToBlob(this.file.content, this.getMimeType(this.file.name));
//     const link = document.createElement('a');
//     link.href = URL.createObjectURL(blob);
//     link.download = this.file.name;
//     link.click();
//   }
downloadFile() {
    this.featuresService.saveImageFile(this.file.name, this.file.content);
  }
  

  closeModal() {
    this.modalController.dismiss();
  }
}
