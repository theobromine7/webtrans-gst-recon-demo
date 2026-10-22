import { Component, OnInit, Inject, Renderer2, Optional } from '@angular/core';
import { MatDialogRef, MAT_DIALOG_DATA } from '@angular/material/dialog';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';

import jsPDF from 'jspdf';
import html2canvas from 'html2canvas';
import { ActivatedRoute, Router } from '@angular/router';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

@Component({
  selector: 'app-voucher-popup',
  templateUrl: './voucher-popup.component.html',
  styleUrls: ['./voucher-popup.component.css']
})
export class VoucherPopupComponent implements OnInit {

 lPageDataLoaded!: Promise<boolean>;

  voucherData: any = {};
  voucherDetails: any[] = [];
  voucherRef: any[] = [];

  totalDebit: number = 0;
  totalCredit: number = 0;
  formattedDate: string = '';
  isDialogMode = false;

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  constructor(
    public oRestApiService: RestApiService,
    private oLocalStorageService: LocalStorageService,
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,

    @Optional() public dialogRef?: MatDialogRef<VoucherPopupComponent>,
    @Optional() @Inject(MAT_DIALOG_DATA) public data?: any
  ) {
    this.oLogisticSessionData = this.oLocalStorageService.getSessionData();
  }

  ngOnInit(): void {

    oGbThis = this;

    // CASE 1: Opened from Dialog
    if (this.data && this.data.ID) {

      console.log('Opened via Dialog');

      sGbEntityRowId = this.data.ID;
      this.isDialogMode = true;

      this.getVoucherPrintData();
    }

    // CASE 2: Opened from URL
    else {

      console.log('Opened via URL');

      oGbThis.oActivatedRoute.queryParams.subscribe(params => {

        console.log('Received query params:', params);

        sGbEntityRowId = params['EntityRowId'];
        sGbLegacySessionId = params['LegacySessionId'];

        this.getVoucherPrintData();
      });
    }
  }

  /* GET DATA */

  getVoucherPrintData(): void {

    const sGbComponentId = 'LGT_TOOLS';

    const oInputParms: any = {
      nEntityRowId: sGbEntityRowId 
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_getVoucherEntityGraph',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    oGbThis.oRestApiService.getPostApiResponse(
      sGbComponentId,
      'executesp',
      oDataInPackets,
      false,
      (oApiResponse: any) => {

        if (oApiResponse?.Result > 0) {

          oGbThis.voucherData = oApiResponse.oDataOutPackets?.Result1?.[0] || {};
          oGbThis.voucherDetails = oApiResponse.oDataOutPackets?.Result2 || [];
          oGbThis.voucherRef = oApiResponse.oDataOutPackets?.Result3 || [];

          console.log('Voucher Data:', oGbThis.voucherData);
          console.log('Voucher Details:', oGbThis.voucherDetails);
          console.log('Voucher References:', oGbThis.voucherRef);

          if (oGbThis.voucherData?.vch_date) {

            const dateObj = new Date(oGbThis.voucherData.vch_date);
            oGbThis.formattedDate = oGbThis.formatCustomDate(dateObj);
          }

          oGbThis.voucherDetails.forEach((vd: any) => {

            vd.references = oGbThis.voucherRef
              .filter((ref: any) => ref.ref_vch_no2voucherdetail === vd.row_id)
              .map((ref: any) => {

                const suffix = ref.AmtType2AppElm_Text === 'Credit' ? 'Cr' : 'Dr';

                return {
                  ...ref,
                  displayRefNo: ref.referenceid || '-',
                  displayMemoNo: ref.referenceid || '-',
                  formattedRefDate: ref.referencedate
                    ? oGbThis.formatCustomDate(new Date(ref.referencedate))
                    : '-',
                  referenceAmountDisplay: (ref.amount || 0) + ' ' + suffix
                };
              });
          });

          oGbThis.calculateTotals();
        }

        oGbThis.lPageDataLoaded = Promise.resolve(true);
      }
    );
  }

  /* HELPERS */

  formatCustomDate(date: Date): string {

    if (!date || isNaN(date.getTime())) return '-';

    const dd = ('0' + date.getDate()).slice(-2);
    const mm = ('0' + (date.getMonth() + 1)).slice(-2);
    const yyyy = date.getFullYear();

    return `${dd}/${mm}/${yyyy}`;
  }

  calculateTotals(): void {

    oGbThis.totalDebit = oGbThis.voucherDetails
      .filter((x: any) => x.AmountType_Text === 'Debit')
      .reduce((sum: number, x: any) => sum + (Number(x.amount) || 0), 0);

    oGbThis.totalCredit = oGbThis.voucherDetails
      .filter((x: any) => x.AmountType_Text === 'Credit')
      .reduce((sum: number, x: any) => sum + (Number(x.amount) || 0), 0);
  }

  /* AMOUNT WORDS */

  convertNumberToWords(amount: number): string {

    if (!amount || amount === 0) return 'ZERO ONLY';

    const ones = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
      'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen',
      'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];

    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    const convertBelowThousand = (num: number): string => {

      let str = '';

      if (num >= 100) {
        str += ones[Math.floor(num / 100)] + ' Hundred ';
        num %= 100;
      }

      if (num >= 20) {
        str += tens[Math.floor(num / 10)] + ' ';
        num %= 10;
      }

      if (num > 0) {
        str += ones[num] + ' ';
      }

      return str;
    };

    let integerPart = Math.floor(amount);
    let words = '';

    if (integerPart >= 100000) {
      words += convertBelowThousand(Math.floor(integerPart / 100000)) + 'Lakh ';
      integerPart %= 100000;
    }

    if (integerPart >= 1000) {
      words += convertBelowThousand(Math.floor(integerPart / 1000)) + 'Thousand ';
      integerPart %= 1000;
    }

    words += convertBelowThousand(integerPart);

    return words.trim().toUpperCase() + ' ONLY';
  }

  /* PRINT */

  printPage(): void {
    this.generateDocument('print');
  }

  /* DOWNLOAD */

  downloadPDF(): void {
    this.generateDocument('download');
  }

  /* COMMON GENERATOR */

  private generateDocument(action: 'print' | 'download'): void {

    const element = document.querySelector('.print-area') as HTMLElement;
    const toolbar = document.querySelector('.ts-toolbar') as HTMLElement;

    if (!element) return;

    if (toolbar) toolbar.style.display = 'none';

    html2canvas(element, {
      scale: 2,
      useCORS: true,
      backgroundColor: '#ffffff'
    }).then(canvas => {

      const pdf = new jsPDF('p', 'mm', 'a4');

      const imgWidth = 210;
      const imgHeight = (canvas.height * imgWidth) / canvas.width;

      const imgData = canvas.toDataURL('image/png');

      pdf.addImage(imgData, 'PNG', 0, 0, imgWidth, imgHeight);

      if (action === 'print') {

        pdf.autoPrint();

        const blobUrl: string = pdf.output('bloburl').toString();

        const iframe = document.createElement('iframe');
        iframe.style.display = 'none';
        iframe.src = blobUrl;

        document.body.appendChild(iframe);
      } else {

        pdf.save(`Voucher_${sGbEntityRowId}.pdf`);
      }

      if (toolbar) toolbar.style.display = 'flex';

    }).catch(err => {

      console.error("Capture failed", err);

      if (toolbar) toolbar.style.display = 'flex';
    });
  }

  /* CLOSE */

  closepage(): void {

    if (this.dialogRef) {
      this.dialogRef.close();
    } else {
      window.close();
    }
  }
}