import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { AlertController } from '@ionic/angular';
import {
  IonBackButton,
  IonButton,
  IonButtons,
  IonCol,
  IonContent,
  IonGrid,
  IonHeader,
  IonIcon,
  IonInput,
  IonItem,
  IonLabel,
  IonNote,
  IonRow,
  IonTitle,
  IonToolbar,
} from '@ionic/angular';
import { addIcons } from 'ionicons';
import {
  barcodeOutline,
  bluetoothOutline,
  briefcaseOutline,
  businessOutline,
  cubeOutline,
  documentTextOutline,
  locationOutline,
  printOutline,
  refreshOutline,
  unlinkOutline,
} from 'ionicons/icons';
import { LogisticSessionData } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { TscPrinterService } from 'src/services/tsc-printer.service';

interface LrPrintForm {
  lrNo: string;
  origin: string;
  destination: string;
  noOfBox: number | null;
}

@Component({
  selector: 'app-lrprint',
  templateUrl: './lrprint.page.html',
  styleUrls: ['./lrprint.page.scss'],
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    RouterModule,
    IonBackButton,
    IonButton,
    IonButtons,
    IonCol,
    IonContent,
    IonGrid,
    IonHeader,
    IonIcon,
    IonInput,
    IonItem,
    IonLabel,
    IonNote,
    IonRow,
    IonTitle,
    IonToolbar,
  ],
})
export class LrprintPage implements OnInit {
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();

  stickerData: LrPrintForm = this.getEmptyStickerData();
  isPrinterBusy = false;
  readonly logoPath = 'assets/icon/rightwaylogo.png';

  constructor(
    private alertController: AlertController,
    private oLocalStorageService: LocalStorageService,
    public tscPrinterService: TscPrinterService,
  ) {
    addIcons({
      barcodeOutline,
      bluetoothOutline,
      briefcaseOutline,
      businessOutline,
      cubeOutline,
      documentTextOutline,
      locationOutline,
      printOutline,
      refreshOutline,
      unlinkOutline,
    });
  }

  async ngOnInit(): Promise<void> {
    const sessionData = await this.oLocalStorageService.getSessionData();
    if (sessionData) {
      this.oLogisticSessionData = sessionData;
    }
  }

  async connectPrinter(): Promise<void> {
    try {
      this.isPrinterBusy = true;
      const printerName = await this.tscPrinterService.connect();
      await this.showAlert('Connected', `Connected to: ${printerName}`);
    } catch (error: any) {
      await this.showAlert('Connection Failed', error?.message || 'Could not connect to printer.');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  async disconnectPrinter(): Promise<void> {
    try {
      this.isPrinterBusy = true;
      await this.tscPrinterService.disconnect();
      await this.showAlert('Disconnected', 'Printer disconnected.');
    } catch (error: any) {
      await this.showAlert('Disconnect Failed', error?.message || 'Could not disconnect printer.');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  async printSticker(): Promise<void> {
    if (!this.tscPrinterService.isConnected) {
      await this.showAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }

    const copies = this.previewCopies.length;
    try {
      this.isPrinterBusy = true;
      for (let i = 1; i <= copies; i++) {
        await this.tscPrinterService.printManualLabel(this.stickerData, i, copies);
      }
      await this.showAlert('Printed', `${copies} sticker(s) sent to printer.`);
    } catch (error: any) {
      await this.showAlert('Print Failed', error?.message || 'Could not print sticker(s).');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  async printSingleSticker(copyIndex: number): Promise<void> {
    if (!this.tscPrinterService.isConnected) {
      await this.showAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }

    try {
      this.isPrinterBusy = true;
      await this.tscPrinterService.printManualLabel(this.stickerData, copyIndex, this.previewCopies.length);
      await this.showAlert('Printed', `Sticker ${copyIndex}/${this.previewCopies.length} sent to printer.`);
    } catch (error: any) {
      await this.showAlert('Print Failed', error?.message || 'Could not print sticker.');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  async testPrint(): Promise<void> {
    if (!this.tscPrinterService.isConnected) {
      await this.showAlert('Printer Not Connected', 'Please connect the TSC Bluetooth printer first.');
      return;
    }

    try {
      this.isPrinterBusy = true;
      await this.tscPrinterService.testPrint();
      await this.showAlert('Test Printed', 'Test sticker sent to printer.');
    } catch (error: any) {
      await this.showAlert('Test Print Failed', error?.message || 'Could not send test print.');
    } finally {
      this.isPrinterBusy = false;
    }
  }

  printStickerAt(copyIndex: number): Promise<void> {
    return this.printSingleSticker(copyIndex);
  }

  printBrowserPreview(): void {
    window.print();
  }

  get previewCopies(): number[] {
    const copies = this.stickerData.noOfBox && this.stickerData.noOfBox > 0 ? this.stickerData.noOfBox : 1;
    return Array.from({ length: copies }, (_, i) => i + 1);
  }

  clearForm(): void {
    this.stickerData = this.getEmptyStickerData();
  }

  get generatedBarcode(): string {
    return this.stickerData.lrNo?.trim() || '';
  }

  private getEmptyStickerData(): LrPrintForm {
    return {
      lrNo: '',
      origin: '',
      destination: '',
      noOfBox: null,
    };
  }

  private async showAlert(header: string, message: string): Promise<void> {
    const alert = await this.alertController.create({
      header,
      message,
      buttons: ['OK'],
    });
    await alert.present();
  }
}
