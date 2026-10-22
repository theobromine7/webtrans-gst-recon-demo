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
  selector: 'app-requisition-print',
  templateUrl: './requisition-print.component.html',
  styleUrls: ['./requisition-print.component.css']
})
export class RequisitionPrintComponent implements OnInit {
 
    oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    lPageDataLoaded: Promise<boolean>;
    oData: any[] = [{}];
    oRequisitionHead: any={}; 
    oRequisitionDetail: any=[{}]; 
    
  
    constructor(@Inject(MAT_DIALOG_DATA) public data: any,
      private oRouter: Router,
      public oRestApiService: RestApiService,
      private oComboDialogService: ComboDialogService,
      private oRenderer: Renderer2,
      private oManageClientData: ManageClientData,
      private oLocalStorageService: LocalStorageService,
      public oRafaiOrmWrapper: RafaiOrmWrapper,
      public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
      public dialogRef: MatDialogRef<RequisitionPrintComponent>
    ) { }
  
  
  
    ngOnInit(): void {
      oGbThis = this;
      console.log("Dialog received ID:", oGbThis.data.ID);
      oGbThis.getRequisitionPrintReportListData();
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
  
        pdf.save(`Requisition_Print_${this.data.ID}.pdf`);
      });
    }
    closepage(): void {
      oGbThis.dialogRef.close();
    }
  
    getRequisitionPrintReportListData(): void {
      const sGbComponentId = 'LGT_TOOLS';
      let sContext = 'executesp',
        oInputParms: any = {
          nEntityRowId: oGbThis.data.ID
        },
        oDataInPackets: any = {
          "ProcedureName": "lgt_sp_getRequisitionPrintDetails",
          "Parms": JSON.stringify(oInputParms),
          "SendSessionData": "False"
        };
  
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
        (oApiResponse: any) => {
          
          if (oApiResponse.Result > 0) {
            oGbThis.oRequisitionHead  = oApiResponse.oDataOutPackets.Result1[0];
            oGbThis.oRequisitionDetail = oApiResponse.oDataOutPackets.Result2;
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
    getTotalRate(): number {
      return this.oRequisitionDetail?.reduce((sum: number, x: any) =>
        sum + (Number(x?.Rate) || 0), 0);
    }
    
    getTotalPartsAmount(): number {
      return this.oRequisitionDetail?.reduce((sum: number, x: any) =>
        sum + (Number(x?.Amount) || 0), 0);
    }
    
  }
