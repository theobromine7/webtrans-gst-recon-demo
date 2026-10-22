import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';

import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_DASHBOARD';
let oGbThis: any = null;

@Component({
  selector: 'app-ledgerbook',
  templateUrl: './ledgerbook.component.html',
  styleUrls: ['./ledgerbook.component.css']
})
export class LedgerbookComponent implements OnInit {
  orders: any[] = [];
  fullscreenTable = false;
  public tableHeaders: string[] = [];

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenStockList: boolean = true;
  sUmbrellaSearchText: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfGdmEntriedLoaded: number = 0;
  oData: any[] = [{}];

  ngOnInit(): void {
    // Example: Fetch data on component initialization
    //this.fetchStockData('example search parameter');

    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    oGbThis.getData()
  }



  showFullscreenTable(): void {
    this.fullscreenTable = true;
  }

  closeFullscreenTable(): void {
    this.fullscreenTable = false;
  }

  handleEmail(card: any) {
    console.log('Email button clicked for card:', card);
    // Add your email handling logic here
  }

  handleWhatsApp(card: any) {
    console.log('WhatsApp button clicked for card:', card);
    // Add your WhatsApp handling logic here
  }

  handleExport(card: any) {
    console.log('Export button clicked for card:', card);
    // Add your export handling logic here
  }

  handleEmailTable() {
    console.log('Email button clicked for table');
    // Add your email handling logic for the table here
  }

  handleWhatsAppTable() {
    console.log('WhatsApp button clicked for table');
    // Add your WhatsApp handling logic for the table here
  }

  handleExportTable() {
    console.log('Export button clicked for table');
    // Add your export handling logic for the table here
  }
  getData(): void {

    let lReadyToCallApi = false, sContext = 'executesp';
    sGbComponentId='LGT_TOOLS';
    const oParams = {
                      "LID":"268442115",
                      "D1":"09/01/2024",
                      "D2":"10/30/2024",
                      "DEPARTMENTID":"0",
                      "GODOWNID":"0"
                    };

   let  oDataInPackets: any = {
        "ProcedureName": "SP_GetVoucherwiseClosingBalance_ALLdetails",
         "SendSessionData":"False",
         "Parms":JSON.stringify(oParams)
      };

      //oDataInPackets: any =  JSON.stringify(oInputParms);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      if(oApiResponse.Result>0)
      {
      oGbThis.oData = oApiResponse.oDataOutPackets.Result1;
      if (oGbThis.oData.length > 0) {
        oGbThis.tableHeaders = Object.keys(oGbThis.oData[0]);
      }

      
      //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oGdmList));
      oGbThis.lIsProcessEnterKey = true;
      oGbThis.nNoOfGdmEntriedLoaded = oGbThis.oStockList.length;
    }
    else{console.error("getData",oApiResponse.ErrorMsg);}
    });

  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onClickEdit(oEvent: any, sEntityRowId: any) {

  }

}
