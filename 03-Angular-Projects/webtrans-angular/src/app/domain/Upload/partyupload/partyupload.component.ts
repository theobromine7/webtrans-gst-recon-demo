import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { HttpClient } from '@angular/common/http';
import { Component, OnInit, Renderer2 } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { LogisticSessionData, MsgType } from 'src/app/framework/core/core-models';

let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-partyupload',
  templateUrl: './partyupload.component.html',
  styleUrls: ['./partyupload.component.css']
})
export class PartyuploadComponent implements OnInit {
  Jsondata: string = '';
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sUxMsgHead: string = '';
  sUxMsgMode_head: string = '';
  lPageDataLoaded: Promise<boolean> | undefined;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  today: Date = new Date();
  selectedWeekCode: any = {};
  weeksList: any = {};
  Selectedweek: any = {};
  nNoOfEntriesLoaded: number = 0;
  public tableHeaders: string[] = [];
  oData: any[] = [];
  week: string = '';

  constructor(
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private route: ActivatedRoute
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    ManageMsgPanel.showScreenMessage(MsgType.Info, "Please select an Excel file.", 'head');
    this.oData = [];
    this.tableHeaders = [];
    this.nNoOfEntriesLoaded = 0;
  }

  onDownloadTemplate(): void {    
      const filePath = 'assets/Templatefile/Party_Import_Template_Mig.xlsx', FileName = 'Party_Import_Template_Mig.xlsx';
      oGbThis.oRafaiMimetypeHandlar.DownloadTemplatefile(filePath, FileName);
  }

  onFileSelected(event: any) {
    const file: File = event.target.files[0];
    if (file) {
      this.oRafaiMimetypeHandlar.readExcelFile(event)
        .then((result: string) => {
          try {
            const parsedData = JSON.parse(result);
            this.Jsondata = JSON.stringify(parsedData);
            console.log("Parsed Data (local file):", parsedData);

            // Do NOT update table data here. The table will be populated after API response.
            this.oData = [];
            this.tableHeaders = [];
            this.nNoOfEntriesLoaded = 0;
            
          } catch (e) {
            console.error("Error parsing Excel data to JSON:", e);
            alert("Error reading file. Please check the file format.");
          }
        })
        .catch((error) => {
          console.error("Error reading file:", error);
          alert("Error reading file. Please check the file format.");
        });
    }
  }

  isSubmitting: boolean = false;

  onPartyUpload(): void {
      const sContext = "PartyUpload"; 
  
      if (this.isSubmitting) {
        console.log('Upload in progress. Please wait.');
        return;
      }
  
      if (!this.Jsondata || this.Jsondata.trim() === "") {
        console.error("Jsondata is empty. Please select a file before uploading.");
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Please select a file before uploading.", 'head');
        return;
      }
  
      this.isSubmitting = true;
  
      ManageMsgPanel.showScreenMessage(MsgType.Info, 'Processing...', 'head');
  
      const oDataInPackets = {
        jsonData: this.Jsondata
      };
  
  
      this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        this.isSubmitting = false;
        this.oData = [];
        this.tableHeaders = [];
        this.nNoOfEntriesLoaded = 0;
  
        if (oApiResponse.Result === 1) {
          if (oApiResponse.DataOutPackets && oApiResponse.DataOutPackets["ResultData"]) {
            try {
              const responseData = JSON.parse(oApiResponse.DataOutPackets["ResultData"]);
              this.oData = responseData;
  
              if (this.oData.length > 0 && typeof this.oData[0] === 'object') {
                this.tableHeaders = Object.keys(this.oData[0]);
                this.nNoOfEntriesLoaded = this.oData.length;
              } else {
                this.tableHeaders = [];
                this.oData = [];
                this.nNoOfEntriesLoaded = 0;
              }
  
              const successMessage = oApiResponse.ErrorMsg || `${this.oData.length} records processed successfully.`;
              ManageMsgPanel.showScreenMessage(MsgType.Info, successMessage, 'head');
              this.oComboDialogService.openInfoDialog('Success', 'Import Status', successMessage, ['ok']).afterClosed().subscribe(() => { });
  
            } catch (e) {
              console.error("Failed to parse API response data:", e);
              ManageMsgPanel.showScreenMessage(MsgType.Error, 'An unexpected error occurred while processing the response.', 'head');
              this.tableHeaders = [];
              this.oData = [];
              this.nNoOfEntriesLoaded = 0;
            }
          } else {
            const defaultSuccessMsg = oApiResponse.ErrorMsg || 'Operation completed successfully.';
            ManageMsgPanel.showScreenMessage(MsgType.Info, defaultSuccessMsg, 'head');
            this.oComboDialogService.openInfoDialog('Success', 'Import Status', defaultSuccessMsg, ['ok']).afterClosed().subscribe(() => { });
            this.tableHeaders = [];
            this.oData = [];
            this.nNoOfEntriesLoaded = 0;
          }
        } else {
          console.error("API Error:", oApiResponse.ErrorMsg);
          if (oApiResponse.DataOutPackets && oApiResponse.DataOutPackets["ResultData"]) {
            try {
              const errorData = JSON.parse(oApiResponse.DataOutPackets["ResultData"]);
              this.oData = errorData;
              if (this.oData.length > 0 && typeof this.oData[0] === 'object') {
                this.tableHeaders = Object.keys(this.oData[0]);
                this.nNoOfEntriesLoaded = this.oData.length;
              } else {
                this.tableHeaders = [];
                this.oData = [];
                this.nNoOfEntriesLoaded = 0;
              }
            } catch (e) {
              console.error("Failed to parse error response data:", e);
              this.tableHeaders = [];
              this.oData = [];
              this.nNoOfEntriesLoaded = 0;
            }
          } else {
            this.tableHeaders = [];
            this.oData = [];
            this.nNoOfEntriesLoaded = 0;
          }
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        }
  
        this.clearFileInput();
        this.Jsondata = "";
      });
    }

    clearFileInput(): void {
      const fileInput = document.getElementById("party-upload") as HTMLInputElement; 
      
      if (fileInput) {
        fileInput.value = "";
      }
    }
  
  formatDisplayDate(dDate: any): string {
    return this.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }

  isDate(value: any): boolean {
    const isoDateRegex = /^\d{4}-\d{2}-\d{2}([T\s]\d{2}:\d{2}:\d{2})?/;
    return typeof value === 'string' && isoDateRegex.test(value) && !isNaN(Date.parse(value));
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      // Logic for detail page messages
    } else {
      if (oGbThis) {
        oGbThis.sUxMsgMode_head = sMsgType;
        oGbThis.sUxMsgHead = sMsg;
      }
    }
  }
};