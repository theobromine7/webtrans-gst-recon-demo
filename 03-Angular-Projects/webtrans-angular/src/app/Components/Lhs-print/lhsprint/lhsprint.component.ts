import { Component, AfterViewChecked, OnInit, Renderer2, ViewChildren, ElementRef, QueryList, Inject } from '@angular/core';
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

let oGbThis: any = null;
let sGbComponentId = 'LGT_TOOLS';
let sGbLegacySessionId: string = '';
import jsPDF from 'jspdf';
import html2canvas from 'html2canvas';

@Component({
  selector: 'app-lhsprint',
  templateUrl: './lhsprint.component.html',
  styleUrls: ['./lhsprint.component.css']
})
export class LhsprintComponent implements OnInit {


  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lPageDataLoaded: Promise<boolean>;
  oData: any[] = [{}];
  oLrHead: any = {};
  oLrDetail: any = [{}];
  autoPrintMode = false;
  currentDate = new Date();
  freightAmount: number = 0;
  balanceAmount: number = 0;
  private hasPrinted = false;
  constructor(@Inject(MAT_DIALOG_DATA) public data: any,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oActivatedRoute: ActivatedRoute,
  ) { this.autoPrintMode = data?.autoPrint === true; }

  ngOnInit(): void {
    oGbThis = this;
    //console.log("Dialog received ID:", oGbThis.data.ID);
    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbLegacySessionId = oParams['LegacySessionId'];
    });
    oGbThis.getGdmPrintReportListData();
  }
  ngAfterViewChecked(): void {
    if (this.autoPrintMode && this.oLrDetail?.length > 0 && !this.hasPrinted) {
      this.hasPrinted = true;
      setTimeout(() => {
        this.printPage();
      }, 100);
    }
  }

  downloadPDF(): void {
    const element = document.querySelector('.print-area') as HTMLElement;
    if (!element) return;

    html2canvas(element, {
      scale: 2, // higher scale = better quality
      useCORS: true
    }).then(canvas => {
      const imgData = canvas.toDataURL('image/png');
      const pdf = new jsPDF('p', 'mm', 'a4');

      const imgWidth = 210; // A4 width in mm
      const pageHeight = 295; // A4 height in mm
      const imgHeight = canvas.height * imgWidth / canvas.width;

      let heightLeft = imgHeight;
      let position = 0;

      pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
      heightLeft -= pageHeight;

      while (heightLeft > 0) {
        position = heightLeft - imgHeight;
        pdf.addPage();
        pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
        heightLeft -= pageHeight;
      }

      pdf.save(`LHS_Print_${this.data.ID}.pdf`);
    });
  }
  printPage(): void {
    const printContents = document.querySelector('.print-area')?.innerHTML;
    if (!printContents) return;

    const printWindow = window.open('', '', 'height=800,width=1000');
    if (printWindow) {
      printWindow.document.write(`
        <html>
          <head>
            <title> </title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
              body {
                margin: 0;
                padding: 0;
                font-family: Arial, sans-serif;
                display: flex;
                justify-content: center;
                background-color: white;
              }
              .form-container {
	font-family: Arial, sans-serif;
	max-width: 900px;
	margin: auto;
	padding: 20px;
	/* border: 1px solid #000; */
 }
 
 h2, h3 {
	text-align: center;
	margin: 4px 0;
 }
 
 p {
	text-align: center;
	margin: 2px 0;
 }
 
 table {
	width: 100%;
	border-collapse: collapse;
	margin: 15px 0;
	font-size: 14px;
 }
 
 .info-table td {
	border: 1px solid #000;
	padding: 4px 8px;
 }
 
 .grid-table th, .grid-table td,
 .amount-table th, .amount-table td {
	border: 1px solid #000;
	padding: 6px;
	text-align: center;
 }
 
 .bold-row {
	font-weight: bold;
 }
 
 .footer {
	display: flex;
	justify-content: space-between;
	margin-top: 30px;
	font-weight: bold;
 }
 
            </style>
          </head>
          <body onload="window.print(); window.close();">
            <div class="manifest-container">
              ${printContents}
            </div>
          </body>
        </html>
      `);
      printWindow.document.close();
    }
  }



  closepage(): void {
    oGbThis.dialogRef.close();
  }

  // getGdmPrintReportListData(): void {
  //   const sGbComponentId = 'LGT_TOOLS';
  //   let sContext = 'executesp',
  //     oInputParms: any = {
  //      // nEntityRowId: oGbThis.data.ID
  //       nEntityRowId: 271608586
  //     },
  //     oDataInPackets: any = {
  //       "ProcedureName": "lgt_sp_getGdmPrintDetails_New",
  //       "Parms": JSON.stringify(oInputParms),
  //       "SendSessionData": "False"
  //     };

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
  //     (oApiResponse: any) => {

  //       if (oApiResponse.Result > 0) {
  //         oGbThis.oLrHead  = oApiResponse.oDataOutPackets.Result1[0];
  //         oGbThis.oLrDetail  = oApiResponse.oDataOutPackets.Result2;
  //         console.log("oLrDetail:", oGbThis.oLrDetail); // 👈 Add this to verify it’s an array


  //         oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;
  //       }
  //     }
  //   );
  //   oGbThis.lPageDataLoaded = Promise.resolve(true);
  // }
  totalGCCount: number = 0;
totalQty: number = 0;
totalWeight: number = 0;
  calculateLrTotals(): void {
    this.totalQty = 0;
    this.totalGCCount = 0;
    this.totalWeight = 0;
   

    this.oLrDetail.forEach(lr => {
      const partType = (lr.Parttype || '').toLowerCase();

      this.totalQty += Number(lr.GDMQTY_Unique || 0);
      this.totalGCCount += Number(lr.GDMGCCount_Unique || 0);
      this.totalWeight += Number(lr.GDMWt_Unique || 0);

     
    });
    // Round to 2 decimals
    this.totalQty = Math.round(this.totalQty * 100) / 100;
    this.totalGCCount = Math.round(this.totalGCCount * 100) / 100;
    this.totalWeight = Math.round(this.totalWeight * 100) / 100;
  }

  getGdmPrintReportListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    const sContext = 'executesp';

    const oInputParms: any = {
      //nEntityRowId: 268545112 // Replace with dynamic ID if needed
      nEntityRowId: oGbThis.data.ID
    };

    const oDataInPackets: any = {
      ProcedureName: 'lgt_sp_getLhsPrintDetails_New',
      Parms: JSON.stringify(oInputParms),
      SendSessionData: 'False'
    };

    // oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
    //   (oApiResponse: any) => {
    //     if (oApiResponse.Result > 0 && oApiResponse.oDataOutPackets?.Result1?.length > 0) {

    //       const lrList = oApiResponse.oDataOutPackets.Result1;

    //       oGbThis.oLrHead = lrList[0];
    //       oGbThis.oLrDetail = lrList;

    //       console.log("✅ oLrDetail loaded:", oGbThis.oLrDetail);

    //       // ✅ Call total calculation here
    //       oGbThis.calculateLrTotals();  // <-- This is what was missing
    //     } else {
    //       console.warn("⚠️ No data returned from SP.");
    //       oGbThis.oLrDetail = [];

    //       // Reset totals to 0 when no data
    //       oGbThis.calculateLrTotals();
    //     }
    //   }
    // );
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        if (oApiResponse.Result > 0 && oApiResponse.oDataOutPackets?.Result1?.length > 0) {
          const lrList = oApiResponse.oDataOutPackets.Result1;
          oGbThis.oLrHead = lrList[0];
          oGbThis.oLrDetail = lrList;
    
          // ✅ Load charges from Result2
          if (oApiResponse.oDataOutPackets?.Result2?.length > 0) {
            oGbThis.charges = oApiResponse.oDataOutPackets.Result2;
    
            // ✅ Find and assign freight amount
            const freightCharge = oGbThis.charges.find(c =>
              c.chrg_code === '@FRT' && c.title?.toUpperCase() === 'FREIGHT'
            );
            oGbThis.freightAmount = freightCharge?.amount || 0;
    
            // ✅ Find and assign balance amount
            const balanceCharge = oGbThis.charges.find(c =>
              c.title?.toUpperCase() === 'BALANCE'
            );
            oGbThis.balanceAmount = balanceCharge?.amount || 0;
          } else {
            oGbThis.charges = [];
            oGbThis.freightAmount = 0;
            oGbThis.balanceAmount = 0;
          }
    
          // ✅ Call totals calculator
          oGbThis.calculateLrTotals();
    
          // ✅ Debug logs
          console.log('✅ oLrDetail loaded:', oGbThis.oLrDetail);
          console.log('✅ Charges:', oGbThis.charges);
          console.log('✅ Freight Amount:', oGbThis.freightAmount);
          console.log('✅ Balance Amount:', oGbThis.balanceAmount);
    
        } else {
          console.warn('⚠️ No data returned from SP.');
          oGbThis.oLrDetail = [];
          oGbThis.charges = [];
          oGbThis.freightAmount = 0;
          oGbThis.balanceAmount = 0;
          oGbThis.calculateLrTotals();
        }
      }
    );
    
  
    oGbThis.lPageDataLoaded = Promise.resolve(true);
  }



  // getGdmPrintReportListData(GDMNO: string, COMPANY_ID: string, nEntityRowId: number): void {
  //   const sGbComponentId = 'LGT_TOOLS';
  //   const sContext = 'executesp';

  //   const oInputParms: any = {
  //     GDMNO: GDMNO,
  //     COMPANY_ID: COMPANY_ID,
  //     nEntityRowId: nEntityRowId
  //   };

  //   const oDataInPackets: any = {
  //     ProcedureName: 'lgt_sp_getGdmPrintDetails_New',
  //     Parms: JSON.stringify(oInputParms),
  //     SendSessionData: 'False'
  //   };

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
  //     (oApiResponse: any) => {
  //       if (oApiResponse.Result > 0) {
  //         oGbThis.oLrHead = oApiResponse.oDataOutPackets.Result1[0];
  //         oGbThis.oLrDetail = oApiResponse.oDataOutPackets.Result2;
  //         oGbThis.nNoOfEntriesLoaded = oGbThis.oData?.length;
  //       }
  //     }
  //   );

  //   oGbThis.lPageDataLoaded = Promise.resolve(true);
  // }

  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

}
