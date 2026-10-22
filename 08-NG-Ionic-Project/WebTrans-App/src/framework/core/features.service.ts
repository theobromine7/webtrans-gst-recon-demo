import { Injectable, Pipe, PipeTransform  } from '@angular/core'; 
import { LoadingController, ToastController } from '@ionic/angular';
import { Toast } from '@capacitor/toast';
import * as XLSX from 'xlsx';
import { saveAs } from 'file-saver-es';
import { Filesystem, Directory, FilesystemEncoding } from '@capacitor/filesystem';
import { Capacitor } from '@capacitor/core';
import { AlertController } from '@ionic/angular';
import { Platform } from '@ionic/angular';
import { App } from '@capacitor/app';


@Injectable({
  providedIn: 'root'
})

export class featuresService {
  private loading: HTMLIonLoadingElement | null = null;
  constructor( private platform: Platform , private alertController: AlertController, private toastController: ToastController,) {}

  // toast messages 
  async presentToast(message: string, duration: 'short' | 'long' = 'long', position: 'top' | 'bottom' | 'center' = 'center') {
      console.log('Toast triggered: ', message);
      if (Capacitor.getPlatform() === 'web') {
        const toast = await this.toastController.create({
          message,
          duration:  3000,
          position: 'bottom'
        });
        await toast.present();
       
      } else {
      await Toast.show({
        text: message,
        duration: duration,  // Use "short" or "long"
        position: position,  // Valid positions: "top", "bottom", or "center"
      });
    }
  }
  async presentErrorToast(
      message: string,
      duration: 'short' | 'long' = 'long',
      position: 'top' | 'bottom' | 'center' = 'center'
    ) {
      console.log('Error Toast triggered: ', message);
    
      const formattedMessage = `⚠️ ${message}`; // Add a red cross emoji for native styling
    
      if (Capacitor.getPlatform() === 'web') {
        const toast = await this.toastController.create({
          message: message,
          duration: 3000,
          color: 'danger',
          position: 'bottom',
         
        });
        await toast.present();
      } else {
        await Toast.show({
          text: formattedMessage, // Use formatted message with emoji
          duration: duration,
          position: position,
        });
      }
  }
  async presentSuccessToast(
      message: string,
      duration: 'short' | 'long' = 'long',
      position: 'top' | 'bottom' | 'center' = 'center'
    ) {
      console.log('Success Toast triggered: ', message);
    
      const formattedMessage = `✅ ${message}`; // Add a check mark for native styling
    
      if (Capacitor.getPlatform() === 'web') {
        const toast = await this.toastController.create({
          message: message,
          duration: 3000,
          color: 'success',
          position: 'bottom',
          
        });
        await toast.present();
      } else {
        await Toast.show({
          text: formattedMessage, // Use formatted message with emoji
          duration: duration,
          position: position,
        });
      }
  }
  // end 

  // development  in process for alert 
  async presentAutoCloseAlert(message: string) {
  const alert = await this.alertController.create({
    message,
    cssClass: 'custom-alert', // Optional: Add CSS class if needed
    backdropDismiss: true   // Dismiss on backdrop tap
  });

  await alert.present();

  // Auto-close after 3 seconds
  setTimeout(() => {
    alert.dismiss();
  }, 2000);
  }
  ////end 

  // Helper function to convert base64 string to Blob
  private base64ToBlob(base64: string, mimeType: string): Blob {
  const byteCharacters = atob(base64);
  const byteNumbers = Array.from(byteCharacters).map((char) => char.charCodeAt(0));
  const byteArray = new Uint8Array(byteNumbers);
  return new Blob([byteArray], { type: mimeType });
  }
  // Helper function to convert Blob to base64 string  
  private convertBlobToBase64(blob: Blob): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onerror = reject;
    reader.onload = () => {
      resolve(reader.result as string);
    };
    reader.readAsDataURL(blob);
  });
  }
  // end 

  // save file as excel 
  // async exportExcel(data: any[], fileName: string) {
  //   // Create a worksheet and workbook
  //   const worksheet = XLSX.utils.json_to_sheet(data);
  //   const workbook = XLSX.utils.book_new();
  //   XLSX.utils.book_append_sheet(workbook, worksheet, 'Sheet1');

  //   // Generate an Excel file as a Blob
  //   const excelBuffer: ArrayBuffer = XLSX.write(workbook, { bookType: 'xlsx', type: 'array' });
  //   const blob = new Blob([excelBuffer], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' });

  //   if (Capacitor.getPlatform() === 'web') {
  //     // For web, use FileSaver to save the file
  //     saveAs(blob, `${fileName}.xlsx`);
  //     this.presentSuccessToast(`${fileName}.xlsx downloaded successfully.`);
  //   } else {
  //     // For mobile, save the file to the filesystem
  //     // try {
  //     //   const base64Data = await this.convertBlobToBase64(blob);
  //     //   await Filesystem.writeFile({
  //     //     path: `${fileName}.xlsx`,
  //     //     data: base64Data,
  //     //     directory: Directory.Documents,
  //     //     recursive: true
  //     //   });
  //     //   this.presentSuccessToast(`${fileName}.xlsx downloaded successfully.`);
  //     // } catch (error) {
  //     //   console.error("Error saving file on mobile:", error);
  //     //   this.presentErrorToast("Error saving file on mobile.");
  //     // }
  //     try {
  //       const base64Data = await this.convertBlobToBase64(blob);
  //       const newFileName = await this.getUniqueFileName(fileName);
  //       await Filesystem.writeFile({
  //         path: `${newFileName}.xlsx`,
  //         data: base64Data,
  //         directory: Directory.Documents,
  //         recursive: true,
  //       });
  //       this.presentSuccessToast(`${newFileName}.xlsx downloaded successfully.`);
  //     } catch (error) {
  //       console.error("Error saving file on mobile:", error);
  //       this.presentErrorToast("Error saving file on mobile.");
  //     }
  //   }
  // }

  async exportExcel(data: any[], fileName: string) {
    // Format date fields similar to exportToCSV
    const formattedData: any[] = data.map(row => {
      const formattedRow: { [key: string]: any } = {};
  
      Object.entries(row).forEach(([key, value]) => {
        if (
          typeof value === 'string' &&
          /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?/.test(value)
        ) {
          const dateObj = new Date(value);
          const isDefaultDate =
            dateObj.getFullYear() <= 1901 ||
            value.startsWith('1900') ||
            value.startsWith('0001');
  
          if (isDefaultDate || isNaN(dateObj.getTime())) {
            formattedRow[key] = '';
          } else {
            const yyyy = dateObj.getFullYear();
            const mm = String(dateObj.getMonth() + 1).padStart(2, '0');
            const dd = String(dateObj.getDate()).padStart(2, '0');
            const hh = String(dateObj.getHours()).padStart(2, '0');
            const min = String(dateObj.getMinutes()).padStart(2, '0');
            const ss = String(dateObj.getSeconds()).padStart(2, '0');
            formattedRow[key] = `${yyyy}-${mm}-${dd} ${hh}:${min}:${ss}`;
          }
        } else {
          formattedRow[key] = value;
        }
      });
  
      return formattedRow;
    });
  
    // Create a worksheet and workbook
    const worksheet = XLSX.utils.json_to_sheet(formattedData);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'Sheet1');
  
    // Generate an Excel file as a Blob
    const excelBuffer: ArrayBuffer = XLSX.write(workbook, { bookType: 'xlsx', type: 'array' });
    const blob = new Blob([excelBuffer], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' });
  
    if (Capacitor.getPlatform() === 'web') {
      saveAs(blob, `${fileName}.xlsx`);
      this.presentSuccessToast(`${fileName}.xlsx downloaded successfully.`);
    } else {
      try {
        const base64Data = await this.convertBlobToBase64(blob);
        const newFileName = await this.getUniqueFileName(fileName);
        await Filesystem.writeFile({
          path: `${newFileName}.xlsx`,
          data: base64Data,
          directory: Directory.Documents,
          recursive: true,
        });
        this.presentSuccessToast(`${newFileName}.xlsx downloaded successfully.`);
      } catch (error) {
        console.error("Error saving file on mobile:", error);
        this.presentErrorToast("Error saving file on mobile.");
      }
    }
  }
  
  private async getUniqueFileName(fileName: string, extension: string = 'xlsx'): Promise<string> {
    let index = 0;
    let newFileName = fileName;
    let fileExists = await this.checkFileExists(newFileName, extension);
  
    // Loop to find a unique file name
    while (fileExists) {
      index += 1;
      newFileName = `${fileName}(${index})`;
      fileExists = await this.checkFileExists(newFileName, extension);
    }
  
    return newFileName;
  }
  private async checkFileExists(fileName: string, extension: string): Promise<boolean> {
    try {
      await Filesystem.stat({
        path: `${fileName}.${extension}`,
        directory: Directory.Documents,
      });
      return true; // File exists
    } catch (error) {
      return false; // File does not exist
    }
  }
  // end 

  // Save image to native filesystem (mobile) or download in browser
  async saveImageFile(fileName: string, base64Content: string) {
  const blob = this.base64ToBlob(base64Content, 'image/jpeg'); // Assuming JPEG image format

  if (Capacitor.getPlatform() === 'web') {
    // For web, use FileSaver to save the file
    saveAs(blob, fileName);
    this.presentSuccessToast(`${fileName} downloaded successfully.`);
  } else {
    // For mobile, save the image to the filesystem
    try {
      const base64Data = await this.convertBlobToBase64(blob);
      const newFileName = await this.getUniqueFileName(fileName);
      await Filesystem.writeFile({
        path: `${newFileName}.jpg`, // Save as JPG, adjust file extension accordingly
        data: base64Data,
        directory: Directory.Documents,
        recursive: true,
      });
      this.presentSuccessToast(`${newFileName}.jpg saved successfully.`);
    } catch (error) {
      console.error("Error saving image on mobile:", error);
      this.presentErrorToast("Error saving image on mobile.");
    }
  }
  }
  // end 
}

