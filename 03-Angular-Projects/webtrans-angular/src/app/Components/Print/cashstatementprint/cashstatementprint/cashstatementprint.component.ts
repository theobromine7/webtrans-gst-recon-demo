import { Component, Inject, OnInit, Renderer2 } from '@angular/core';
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

let oGbThis: any = null;
let sGbComponentId = 'LGT_TOOLS';

@Component({
  selector: 'app-cashstatementprint',
  templateUrl: './cashstatementprint.component.html',
  styleUrls: ['./cashstatementprint.component.css']
})
export class CashstatementprintComponent implements OnInit {

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lPageDataLoaded: Promise<boolean>;
  oData: any[] = [{}];
  // oGrnHead: any={}; 
  // oGrnDetail: any=[{}]; 
  aPrintData: any[] = [];
  sBranches: string = '';
  sFromDate: string = '';
  sToDate: string = '';
  sDepartment: string = '';
  sLoginUser: string = '';
  todayDate = new Date();
  pagedData: any[][] = [];

  constructor(
    @Inject(MAT_DIALOG_DATA) public data: any,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    public dialogRef: MatDialogRef<CashstatementprintComponent>
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    console.log("Print Data :", this.data);
    this.aPrintData = this.data.reportData || [];
    this.sFromDate = this.data.fromDate;
    this.sToDate = this.data.toDate;
    this.sBranches = this.data.branches;
    this.sDepartment = this.oLogisticSessionData?.LoginDept?.Text;
    this.sLoginUser = this.oLogisticSessionData?.LoginUser?.Text;
  }

  downloadPDF(): void {
    const element = document.querySelector('.grn-format') as HTMLElement;
    if (!element) return;

    const pdf = new jsPDF('p', 'mm', 'a4');

    pdf.html(element, {
      x: 10,
      y: 10,
      width: 190, // fit inside A4
      windowWidth: element.scrollWidth,
      callback: (pdf) => {
        pdf.save(`CashStatement_Print`);
      }
    });
  }

  closepage(): void {
    oGbThis.dialogRef.close();
  }

  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  printPage(): void {
    const element = document.querySelector('.grn-format') as HTMLElement;
    if (!element) return;

    const pdf = new jsPDF('p', 'mm', 'a4');

    pdf.html(element, {
      x: 10,
      y: 10,
      width: 190,
      windowWidth: element.scrollWidth,
      callback: (doc) => {

        const pdfBlob = doc.output('blob');
        const blobUrl = URL.createObjectURL(pdfBlob);

        const iframe = document.createElement('iframe');
        iframe.style.display = 'none';
        iframe.src = blobUrl;

        document.body.appendChild(iframe);

        iframe.onload = function () {
          iframe.contentWindow?.focus();
          iframe.contentWindow?.print();
        };
      }
    });
  }

}
