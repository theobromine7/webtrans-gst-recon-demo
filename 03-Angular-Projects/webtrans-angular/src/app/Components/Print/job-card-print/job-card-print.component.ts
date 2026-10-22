import { Component, OnInit, Renderer2, ViewChildren, ElementRef, QueryList, Inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { MatDialogRef } from '@angular/material/dialog';
import { MAT_DIALOG_DATA } from '@angular/material/dialog';


import jsPDF from 'jspdf';
import html2canvas from 'html2canvas';
import { Console } from 'console';

let oGbThis: any = null;
let sGbComponentId = 'LGT_TOOLS';

@Component({
  selector: 'app-job-card-print',
  templateUrl: './job-card-print.component.html',
  styleUrls: ['./job-card-print.component.css']
})
export class JobCardPrintComponent implements OnInit {
     oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lPageDataLoaded: Promise<boolean>;
  oData: any[] = [{}];
  oJobCardHead: any = {};
  oJobCardDetail: any = [{}];
  oServiceRepairOrder: any[] = [];

  printedBy: string = '';
  printedDateTime: string = '';
  oJobCardParts: any = [{}];

  constructor(@Inject(MAT_DIALOG_DATA) public data: any,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public dialogRef: MatDialogRef<JobCardPrintComponent>
  ) { }



  ngOnInit(): void {
    oGbThis = this;
    oGbThis.printedBy = this.oLogisticSessionData?.LoginUser?.Text || '';
    oGbThis.printedDateTime = new Date().toLocaleString();
    console.log("Dialog received ID:", oGbThis.data.ID);
    oGbThis.getJobCardPrintReportListData();
  }

  // downloadPDF(): void {
  //   const element = document.querySelector('.print-area') as HTMLElement;
  //   if (!element) return;

  //   html2canvas(element, {
  //     scale: 2, // higher scale = better quality
  //     useCORS: true
  //   }).then(canvas => {
  //     const imgData = canvas.toDataURL('image/png');
  //     const pdf = new jsPDF('p', 'mm', 'a4');

  //     const imgWidth = 210; // A4 width in mm
  //     const pageHeight = 295; // A4 height in mm
  //     const imgHeight = canvas.height * imgWidth / canvas.width;

  //     let heightLeft = imgHeight;
  //     let position = 0;

  //     pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
  //     heightLeft -= pageHeight;

  //     while (heightLeft > 0) {
  //       position = heightLeft - imgHeight;
  //       pdf.addPage();
  //       pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
  //       heightLeft -= pageHeight;
  //     }

  //     pdf.save(`JobCard_Print_${this.data.ID}.pdf`);
  //   });
  // }

   downloadPDF(): void {
    const element = document.querySelector('.jobcard-format') as HTMLElement;
    if (!element) return;

    html2canvas(element, {
      scale: 2,
      useCORS: true,
      scrollY: 0
    }).then(canvas => {

      const imgData = canvas.toDataURL('image/jpeg', 0.75);
      const pdf = new jsPDF('p', 'mm', 'a4');

      const pageWidth = 210;
      const pageHeight = 297;

      const imgWidth = pageWidth;
      const imgHeight = (canvas.height * imgWidth) / canvas.width;

      // // ✅ scale to fit inside A4
      // const ratio = Math.min(pageWidth / imgWidth, pageHeight / imgHeight);
      // const finalWidth = imgWidth * ratio;
      // const finalHeight = imgHeight * ratio;

      // // ✅ center image to remove white space feel
      // const x = (pageWidth - finalWidth) / 2;
      // const y = (pageHeight - finalHeight) / 2;

      // pdf.addImage(imgData, 'PNG', x, y, finalWidth, finalHeight);
      pdf.addImage(
        imgData,
        'PNG',
        0,
        0,
        210,
        297
      );

      pdf.save(`JobCard_Print_${this.data.ID}.pdf`);
    });
  }
  closepage(): void {
    oGbThis.dialogRef.close();
  }


  // printPage() {
  //   window.print();
  // }
  // printPage(): void {
  //   const printElement = document.querySelector('.print-area');
  //   if (!printElement) return;

  //   const newWindow = window.open('', '_blank', 'width=1000,height=900');

  //   newWindow?.document.write(`
  //     <html>
  //       <head>
  //         <title>Job Card</title>
  //         <style>

  //           @page {
  //             size: A4 portrait;
  //             margin: 12mm;
  //           }

  //           body {
  //             font-family: Arial, Helvetica, sans-serif;
  //             margin: 0;
  //             padding: 0;
  //           }

  //           .jobcard-container {
  //             width: 100%;
  //           }

  //           .title {
  //             text-align: center;
  //             font-size: 20px;
  //             font-weight: bold;
  //             margin-bottom: 15px;
  //           }

  //           table {
  //             width: 100%;
  //             border-collapse: collapse;
  //             margin-bottom: 15px;
  //             page-break-inside: auto;
  //           }

  //           thead {
  //             display: table-header-group;
  //           }

  //           tr {
  //             page-break-inside: avoid;
  //             page-break-after: auto;
  //           }

  //           th, td {
  //             border: 1px solid #000;
  //             padding: 6px;
  //             font-size: 12px;
  //             text-align: center;
  //             word-wrap: break-word;
  //           }

  //           td:first-child,
  //           th:first-child {
  //             text-align: center;
  //           }

  //           td:nth-child(2),
  //           td:nth-child(3) {
  //             text-align: left;
  //           }

  //           .total-row td {
  //             font-weight: bold;
  //           }

  //           .footer {
  //             margin-top: 40px;
  //             font-size: 13px;
  //           }

  //           .footer-row {
  //             display: flex;
  //             justify-content: space-between;
  //             margin-top: 30px;
  //           }

  //           .footer-col {
  //             width: 45%;
  //           }

  //           .no-print {
  //             display: none;
  //           }

  //         </style>
  //       </head>
  //       <body>
  //         ${printElement.outerHTML}
  //       </body>
  //     </html>
  //   `);

  //   newWindow?.document.close();
  //   newWindow?.focus();
  //   newWindow?.print();
  // }

 printPage(): void {

  const element = document.querySelector('.jobcard-format') as HTMLElement;

  if (!element) {
    return;
  }

  html2canvas(element, {
    scale: 2,
    useCORS: true,
    backgroundColor: '#ffffff',
    scrollY: 0,
    logging: false
  }).then(canvas => {

    const imgData = canvas.toDataURL('image/png');

    const pdf = new jsPDF({
      orientation: 'portrait',
      unit: 'mm',
      format: 'a4'
    });

    const pageWidth = 210;
    const pageHeight = 297;

    pdf.addImage(
      imgData,
      'PNG',
      0,
      0,
      pageWidth,
      pageHeight
    );

    const blobUrl = URL.createObjectURL(
      pdf.output('blob')
    );

    const iframe = document.createElement('iframe');

    iframe.style.position = 'fixed';
    iframe.style.width = '0';
    iframe.style.height = '0';
    iframe.style.border = '0';

    iframe.src = blobUrl;

    document.body.appendChild(iframe);

    iframe.onload = () => {

      setTimeout(() => {

        iframe.contentWindow?.focus();
        iframe.contentWindow?.print();

      }, 500);

    };

  }).catch(error => {

    console.error('Error while generating print PDF:', error);

  });
}
  getJobCardPrintReportListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        nEntityRowId: oGbThis.data.ID
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getJobCardPrintDetails",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {

        if (oApiResponse.Result > 0) {
          oGbThis.oJobCardHead = oApiResponse.oDataOutPackets.Result1[0];
          oGbThis.oJobCardDetail = oApiResponse.oDataOutPackets.Result2;
          oGbThis.oJobCardParts = oApiResponse.oDataOutPackets.Result3;
          oGbThis.oServiceRepairOrder = oApiResponse.oDataOutPackets.Result4 || [];
          console.log(oApiResponse);
          oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;
        }
      }
    );
    oGbThis.lPageDataLoaded = Promise.resolve(true);
  }

  formatDisplayDateTime(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate);
  }
  getTotalLabourCharge(): number {
    return this.oJobCardDetail?.reduce((sum: number, x: any) =>
      sum + (Number(x?.LabourCharge) || 0), 0);
  }

  getTotalPartsAmount(): number {
    return this.oJobCardParts?.reduce((sum: number, x: any) =>
      sum + (Number(x?.Amount) || 0), 0);
  }

getTaskCharge(): number {

  return (this.oJobCardDetail || []).reduce(
    (sum: number, x: any) =>
      sum + (Number(x?.LabourCharge) || 0),
    0
  );

}


getTaskTax(): number {

  // Tax amount is not currently returned by Task Details SP
  return 0;

}


getTaskTotal(): number {

  return this.getTaskCharge() + this.getTaskTax();

}

getPartsCharge(): number {

  return this.oJobCardParts?.reduce(
    (sum: number, x: any) =>
      sum + (Number(x?.Amount || x?.DetailAmount) || 0),
    0
  ) || 0;

}


getPartsTax(): number {

  return this.oJobCardParts?.reduce(
    (sum: number, x: any) =>
      sum + (Number(x?.TaxAmount || x?.tax_amount) || 0),
    0
  ) || 0;

}


getPartsTotal(): number {

  return this.getPartsCharge() + this.getPartsTax();

}


getSroAmount(): number {
  return (this.oServiceRepairOrder || []).reduce(
    (total, sro) => total + Number(sro?.Amount || 0),
    0
  );
}

// // getSroTax(): number {
// //   return (this.oServiceRepairOrder || []).reduce(
// //     (total, sro) => total + Number(sro?.TaxAmount || 0),
// //     0
// //   );
// }

getSroTax(): number {
  return (this.oServiceRepairOrder || []).reduce(
    (total: number, sro: any) =>
      total + (Number(sro?.TaxAmount) || 0),
    0
  );
}

getSroTotal(): number {
  return (this.oServiceRepairOrder || []).reduce(
    (total, sro) => total + Number(sro?.GrandAmount || 0),
    0
  );
}


getTotalChargeAmount(): number {

  return  this.getTaskCharge() +
          this.getPartsCharge() +
         this.getSroAmount();

}


getTotalTaxAmount(): number {

  return  this.getTaskTax() +
         this.getPartsTax() +
         this.getSroTax();

}


getGrandTotal(): number {

  return this.getTaskTotal() +
  this.getPartsTotal() +
         this.getSroTotal();

}
    
  }
