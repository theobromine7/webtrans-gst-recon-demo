import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, Inject } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';


let sGbComponentId = 'LGT_SERVICESUBJOB';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-servicesub-job-entry',
  templateUrl: './servicesub-job-entry.component.html',
  styleUrls: ['./servicesub-job-entry.component.css']
})
export class ServicesubJobEntryComponent implements OnInit {


  isEditMode: boolean = false;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';

  isAdmin: boolean = false;

  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  /* Each page will have these data sets by sure just change 'oDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  oWorkOrderDetailsEmptyRecord: any = {};
  sWorkOrderDetailsEmptyRecord: any = {};
  oServiceEntryDetailsEmptyRecord: any = {};
  sServiceEntryDetailsEmptyRecord: any = {};
  oServiceEntryHeadReminderEmptyRecord: any = {};
  oJobSubtypeEmptyRecord: any = {};
  sJobSubtypeEmptyRecord: any = {};
  oServiceSubJobEmptyRecord: any = {};
  sServiceSubJobEmptyRecord: any = {};
  oServiceEntryDetailsList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  expectedDateError: boolean = false;
  Currentdatetime: string = '';
  fieldToUpdate: string = '';

  entryId: string;

  serviceReminders: ObjectReference = { "Code": "-1", "Text": "" };
  selectedServiceReminder: string[] = []; // stores selected Codes
  serviceReminderList: ObjectReference[] = [];

  jobSubTypes: ObjectReference = { "Code": "-1", "Text": "" };
  selectedJobSubType: string[] = []; // stores selected Codes
  JobSubTypeList: ObjectReference[] = [];

  serviceSubJobs: ObjectReference = { "Code": "-1", "Text": "" };
  selectedServiceSubJobs: string[] = []; // stores selected Codes
  ServiceSubJobsList: ObjectReference[] = [];

  serviceRepaireResonType: ObjectReference = { "Code": "-1", "Text": "" };
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,

    public dialogRef: MatDialogRef<ServicesubJobEntryComponent>,
    @Inject(MAT_DIALOG_DATA) public data: any) {
    // Retrieve data passed from the opening component

    this.oServiceEntryDetailsEmptyRecord = data.oServiceEntryDetailsEmptyRecord,
    this.sServiceEntryDetailsEmptyRecord = data.sServiceEntryDetailsEmptyRecord,
    this.oAppDataLists = data.oAppDataLists,
    this.oServiceSubJobEmptyRecord = data.oServiceSubJobEmptyRecord,
    this.oWorkOrderDetailsEmptyRecord = data.oWorkOrderDetailsEmptyRecord,
    this.sWorkOrderDetailsEmptyRecord = data.sWorkOrderDetailsEmptyRecord;
     this.fieldToUpdate = data.fieldToUpdate;

  }



  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = '-1';  // params['EntityRowId']; 
    });

    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

  }



  onCloseClickParty(): void {
    this.dialogRef.close();
  }

  processcnEnableDisableDataMatrix(controlId: string): boolean {

    return false; // Default to not disabled
  }


  onApplistDropchange(dp: string) {
    switch (dp) {

      case 'JOB_TYPES':
        const JOB_TYPES = oGbThis.oAppDataLists.JOB_TYPES.find(
          (option) => option.Code === oGbThis.oServiceEntryDetailsEmptyRecord.JobType.Code
        );
        if (JOB_TYPES) {
          oGbThis.oServiceEntryDetailsEmptyRecord.JobType.Text = JOB_TYPES.Text;
        }
        console.log('job types', oGbThis.oServiceEntryDetailsEmptyRecord.JobType.Code, oGbThis.oServiceEntryDetailsEmptyRecord.JobType.Text);
        break;
      case 'SERVICEJOB_TYPES':
        const SERVICEJOB_TYPES = oGbThis.oAppDataLists.JOB_TYPES.find(
          (option) => option.Code === oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType.Code
        );
        if (SERVICEJOB_TYPES) {
          oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType.Text = SERVICEJOB_TYPES.Text;
        }
        console.log('Service job types', oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType.Code, oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType.Text);
        break;

      default:
    }
  }

  ///combo//
  ngAfterViewChecked() {

  }




  onFormChangeEvent(oEvent: any) {
  }


  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }


  isSubmitting: boolean = false;

 
  saveNewServiceSubJob() {
    this.isSubmitting = true;
    let sGbComponentId = 'LGT_SERVICESUBJOB';
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oServiceSubJobEmptyRecord),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oServiceSubJobEmptyRecord);
  
    // 🔹 Validation
    if (!oGbThis.oServiceSubJobEmptyRecord?.JobType?.Code || oGbThis.oServiceSubJobEmptyRecord?.JobType?.Code.trim() === '-1') {
      alert('Please enter Job Type name');
      this.isSubmitting = false;
      return;
    }
    else if (!oGbThis.oServiceSubJobEmptyRecord?.SubJobName || oGbThis.oServiceSubJobEmptyRecord?.SubJobName.trim() === '') {
      alert('Please enter Job Sub Type name');
      this.isSubmitting = false;
      return;
    }
  
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse?.Result > 0) {
  
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
  
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  
          // ✅ Show dialog message
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
              }
  
              // ✅ Clear form after confirmation
              oGbThis.oServiceSubJobEmptyRecord = oGbThis.sServiceSubJobEmptyRecord;
  
              // ✅ Properly close modal
              const modalEl = document.getElementById('serviceSubJobModal');
              if (modalEl) {
                let modalInstance = (window as any).bootstrap.Modal.getInstance(modalEl);
                if (!modalInstance) {
                  modalInstance = new (window as any).bootstrap.Modal(modalEl);
                }
                modalInstance.hide();
              }
  
              // ✅ Remove leftover backdrop
              document.body.classList.remove('modal-open');
              document.querySelector('.modal-backdrop')?.remove();
  
              // ✅ Close Angular dialogRef if applicable
              oGbThis.dialogRef?.close({
                statusMessage: statusMessage
              });
            });
  
        } else {
          alert('Error saving record: ' + (oApiResponse?.DataOutPackets?.StatusMsg || 'Unknown error'));
        }
  
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }
  }
  


}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
