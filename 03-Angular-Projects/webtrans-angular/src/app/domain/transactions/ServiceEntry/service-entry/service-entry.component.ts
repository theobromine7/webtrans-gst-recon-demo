import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, ViewContainerRef, ComponentRef } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ChangeDetectorRef } from '@angular/core';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';

import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, MsgType, ObjectDateTime } from 'src/app/framework/core/core-models';

import { Modal } from 'bootstrap';
import { JobSubTypeEntryComponent } from 'src/app/domain/Master/JobSubType/job-sub-type-entry/job-sub-type-entry.component';
import { ServicesubJobEntryComponent } from 'src/app/domain/Master/ServicesubJobs/servicesub-job-entry/servicesub-job-entry.component';

let sGbComponentId = 'LGT_ServiceEntry';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let sGbEntityWorkOrderRowId: string = '-1';
let oGbServiceEntryEnableDisableDataMatrix: any = {};
let ManageServiceEntryTypeState: any = {};
let ManageServiceEntryGcDataActions: any = {};
let ManageServiceEntryClientValidations: any = {};

let ManageMsgPanel: any = {};

const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-service-entry',
  templateUrl: './service-entry.component.html',
  styleUrls: ['./service-entry.component.css']
})

export class ServiceEntryComponent implements OnInit {
  @ViewChildren('VenderName,ServiceRepaireResonType,VehicleNo,WorkLocation,DriverName,AssignedTo,Priority,JobType,ServiceReminder,ServiceSubJobs,JobSubType', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('jobSubTypeEntryContainer', { read: ViewContainerRef, static: true })
  jobSubTypeEntryContainer!: ViewContainerRef;
  jobSubTypeEntryComponentRef!: ComponentRef<JobSubTypeEntryComponent>;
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
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private cdr: ChangeDetectorRef,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oUxMsgService: UxMsgService,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public dialog: MatDialog) { }

  ngOnInit(): void {
    oGbThis = this;
    console.log('sessiondata', oGbThis.oLogisticSessionData);
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'],
        sGbLegacySessionId = params['LegacySessionId'],
        sGbEntityWorkOrderRowId = params['EntityWorkOrderRowId'];
    });
    oGbThis.isAdmin = oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    if (sGbEntityWorkOrderRowId) {
      if (sGbEntityWorkOrderRowId === '-1') {

        sGbEntityRowId = sGbEntityWorkOrderRowId;
        oGbThis.getEntryPageData();
      } else {
        // Case where EntityIndentRowId exists and is not -1
        oGbThis.getEntryPageDataWorkOrderForService();
      }
    }
    else if (sGbEntityRowId) {
      // Case where EntityRowId is present
      oGbThis.getEntryPageData();
    } else {
      console.error("No valid identifiers found in query parameters.");
    }
  }

  openServicesubJobEntryModal(fieldToUpdate: string): void {
    oGbThis.isPartyModal = true;

    const dialogConfig = new MatDialogConfig();
    dialogConfig.width = '70vw';
    dialogConfig.panelClass = 'custom-dialog-container';

    dialogConfig.data = {
      oServiceEntryDetailsEmptyRecord: oGbThis.oServiceEntryDetailsEmptyRecord,
      sServiceEntryDetailsEmptyRecord: oGbThis.sServiceEntryDetailsEmptyRecord,
      oAppDataLists: oGbThis.oAppDataLists,
      oServiceSubJobEmptyRecord:oGbThis.oServiceSubJobEmptyRecord,
      fieldToUpdate: 'ServiceEntry'
    };

    const dialogRef = this.dialog.open(ServicesubJobEntryComponent, dialogConfig);

    dialogRef.afterClosed().subscribe(result => {
      console.log('The Party Entry Short dialog was closed', result);

      // if (result && result.newPartySaved && result.Cust_Code) {
      //   console.log(`New party created: Code = ${result.Cust_Code}, Text = ${result.Cust_Text}`);

        
      //     oGbThis.oDataEntity.LrHead.Consignor.Code = result.Cust_Code;
      //     oGbThis.oDataEntity.LrHead.Consignor.Text = result.Cust_Text;
      //     oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'Consignor', 'Consignor');
       
      // }
    });
  }
  openJobsubtypeEntryModal(): void {
    oGbThis.oJobSubtypeEmptyRecord = oGbThis.sJobSubtypeEmptyRecord;
    const modalEl = document.getElementById('jobSubTypeModal');
    const modal = new (window as any).bootstrap.Modal(modalEl);
    modal.show();
  }

  // saveNewJobSubType(): void {

  //   this.isSubmitting = true;
  //   let sGbComponentId = 'LGT_JOBSUBTYPE';
  //   let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oJobSubtypeEmptyRecord),
  //     oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
  //     sContext = 'saveEntityGraph';
  //   const lIsNewDataEntity: boolean =
  //     oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oJobSubtypeEmptyRecord);

  //   if (!oGbThis.oJobSubtypeEmptyRecord.SubtypeName || oGbThis.oJobSubtypeEmptyRecord.SubtypeName.trim() === '') {
  //     alert('Please enter Job Sub Type name');
  //     return;
  //   }

  //   if (confirm('Are you sure you want to Save Entry?')) {
  //     // Check if at least one record is not marked as delete (DBAction !== 3)
  //     oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
  //       if (oApiResponse.Result > 0) {

  //         // ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
  //         oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
  //         sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];

  //         // Reset field and close modal
  //         oGbThis.oJobSubtypeEmptyRecord = oGbThis.sJobSubtypeEmptyRecord;
  //         const modalEl = document.getElementById('jobSubTypeModal');
  //         const modal = (window as any).bootstrap.Modal.getInstance(modalEl!);
  //         modal?.hide();
  //       }
  //       oGbThis.isSubmitting = false;
  //     });
  //   } else {
  //     oGbThis.isSubmitting = false;
  //   }


  // }

  saveNewJobSubType(): void {
    this.isSubmitting = true;
  
    // Validate input
    if (!this.oJobSubtypeEmptyRecord.SubtypeName?.trim()) {
      alert('Please enter Job Sub Type name');
      this.isSubmitting = false;
      return;
    }
    if (!this.oJobSubtypeEmptyRecord.JobType?.Code) {
      alert('Please select Job Type');
      this.isSubmitting = false;
      return;
    }
  
    if (!confirm('Are you sure you want to Save Entry?')) {
      this.isSubmitting = false;
      return;
    }
  
    const sGbComponentId = 'LGT_JOBSUBTYPE';
    const sContext = 'saveEntityGraph';
    const oDataInPackets: any = { DataEntity: JSON.stringify(this.oJobSubtypeEmptyRecord) };
  
    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        if (oApiResponse.Result > 0) {
          // ✅ Instead of resetting the whole page, just update the dropdown list
          const newJobSubType = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
  
          // Add the new Job Sub Type to your list
          this.ServiceSubJobsList = [...this.ServiceSubJobsList, newJobSubType];
  
          // Reset the modal form
          this.oJobSubtypeEmptyRecord = { JobType: {}, SubtypeName: '' };
  
          // Close modal
          const modalEl = document.getElementById('jobSubTypeModal');
          if (modalEl) {
            let modalInstance = (window as any).bootstrap.Modal.getInstance(modalEl);
            if (!modalInstance) {
              modalInstance = new (window as any).bootstrap.Modal(modalEl);
            }
            modalInstance.hide();
          }
          document.body.classList.remove('modal-open');
          document.querySelector('.modal-backdrop')?.remove();
        }
  
        this.isSubmitting = false;
      }
    );
  }
  
  getCommaSeparatedTexts(jsonArray: any): string {
    if (!jsonArray) return '';
    
    let arr;
    try {
      arr = typeof jsonArray === 'string' ? JSON.parse(jsonArray) : jsonArray;
    } catch (e) {
      return '';
    }
  
    return arr.map((item: any) => item.Text).join(', ');
  }
  saveNewServiceSubJob() {
    this.isSubmitting = true;
    let sGbComponentId = 'LGT_SERVICESUBJOB';
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oServiceSubJobEmptyRecord),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    const lIsNewDataEntity: boolean =
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oServiceSubJobEmptyRecord);
    if (!oGbThis.oServiceSubJobEmptyRecord?.JobType.Code || oGbThis.oServiceSubJobEmptyRecord?.JobType?.Code.trim() === '-1') {
      alert('Please enter Job  Type name');
      return;
    }
    else if (!oGbThis.oServiceSubJobEmptyRecord.SubJobName || oGbThis.oServiceSubJobEmptyRecord.SubJobName.trim() === '') {
      alert('Please enter Job Sub Type name');
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result > 0) {

          // ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];

          // Reset field and close modal
          oGbThis.oServiceSubJobEmptyRecord = oGbThis.sServiceSubJobEmptyRecord;
          const modalEl = document.getElementById('jobSubTypeModal');
          const modal = (window as any).bootstrap.Modal.getInstance(modalEl!);
          modal?.hide();
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }

  }


  // openJobsubtypeEntryModal(fieldToUpdate: string): void {
  //   oGbThis.isPartyModal = true;

  //   const dialogConfig = new MatDialogConfig();
  //   dialogConfig.width = '70vw';
  //   dialogConfig.panelClass = 'custom-dialog-container';    

  //   dialogConfig.data = {
  //     oDataEntity: this.oDataEntity,
  //     oAppDataLists: this.oAppDataLists,
  //     fieldToUpdate: fieldToUpdate
  //   };

  //   const dialogRef = this.dialog.open(JobSubTypeEntryComponent, dialogConfig);

  //   dialogRef.afterClosed().subscribe(result => {
  //     console.log('The Party Entry Short dialog was closed', result);

  //     if (result && result.newPartySaved && result.Cust_Code) {
  //       console.log(`New party created: Code = ${result.Cust_Code}, Text = ${result.Cust_Text}`);

  //       if (result.fieldToUpdate === 'Consignor') {
  //           oGbThis.oDataEntity.LrHead.Consignor.Code = result.Cust_Code;
  //           oGbThis.oDataEntity.LrHead.Consignor.Text = result.Cust_Text;
  //           oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'Consignor', 'Consignor');
  //       } else if (result.fieldToUpdate === 'Consignee') {
  //           oGbThis.oDataEntity.LrHead.Consignee.Code = result.Cust_Code;
  //           oGbThis.oDataEntity.LrHead.Consignee.Text = result.Cust_Text;
  //           oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'Consignee', 'Consignee');
  //       }
  //     }
  //   });
  // }
  // openServicesubjobEntryModal(fieldToUpdate: string): void {
  //   oGbThis.isPartyModal = true;

  //   const dialogConfig = new MatDialogConfig();
  //   dialogConfig.width = '70vw';
  //   dialogConfig.panelClass = 'custom-dialog-container';    

  //   dialogConfig.data = {
  //     oDataEntity: this.oDataEntity,
  //     oAppDataLists: this.oAppDataLists,
  //     fieldToUpdate: fieldToUpdate
  //   };

  //   const dialogRef = this.dialog.open(ServicesubJobEntryComponent, dialogConfig);

  //   dialogRef.afterClosed().subscribe(result => {
  //     console.log('The Party Entry Short dialog was closed', result);

  //     if (result && result.newPartySaved && result.Cust_Code) {
  //       console.log(`New party created: Code = ${result.Cust_Code}, Text = ${result.Cust_Text}`);

  //       if (result.fieldToUpdate === 'Consignor') {
  //           oGbThis.oDataEntity.LrHead.Consignor.Code = result.Cust_Code;
  //           oGbThis.oDataEntity.LrHead.Consignor.Text = result.Cust_Text;
  //           oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'Consignor', 'Consignor');
  //       } else if (result.fieldToUpdate === 'Consignee') {
  //           oGbThis.oDataEntity.LrHead.Consignee.Code = result.Cust_Code;
  //           oGbThis.oDataEntity.LrHead.Consignee.Text = result.Cust_Text;
  //           oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'Consignee', 'Consignee');
  //       }
  //     }
  //   });
  // }


  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "PRIORITY_OPSSTATUS,JOB_TYPES,BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityRowId
      //"flag": "1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oServiceEntryDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
     // oGbThis.oServiceEntryHeadReminderEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceEntryHeadReminderEmptyRecord"]);
      oGbThis.sServiceEntryDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);
      oGbThis.sJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);
      oGbThis.oServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      oGbThis.sServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oServiceEntryDetailsEmptyRecord);
      //console.log('ServiceEntryHeadReminderEmptyRecord', oGbThis.oServiceEntryHeadReminderEmptyRecord);

      if (sGbEntityRowId === '-1') {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.serviceEntryHead.CreatedDate);
        oGbThis.oDataEntity.serviceEntryHead.CreatedDate = fullDateTime.split('T')[0];

        oGbThis.oDataEntity.serviceEntryHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.serviceEntryHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.serviceEntryHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.serviceEntryHead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.serviceEntryHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.serviceEntryHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        // if (!oGbThis.oDataEntity.serviceEntryHeadReminders) {
        //   oGbThis.oDataEntity.serviceEntryHeadReminders = [];
        // }

        // Push one empty reminder record (for UI binding)
        // oGbThis.oDataEntity.serviceEntryHeadReminders.push(
        //   JSON.parse(JSON.stringify(oGbThis.oServiceEntryHeadReminderEmptyRecord))
        // );

        // const defaultPRIORITY_OPSSTATUS = oGbThis.oAppDataLists.PRIORITY_OPSSTATUS.find(option => option.Text === 'Normal');
        // if (defaultPRIORITY_OPSSTATUS) {
        //   oGbThis.oDataEntity.serviceEntryHead.Priority.Code = defaultPRIORITY_OPSSTATUS.Code;
        //   oGbThis.oDataEntity.serviceEntryHead.Priority.Text = defaultPRIORITY_OPSSTATUS.Text;
        // }
      }
      else {
        //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.serviceEntryHead.CreatedDate);
        oGbThis.oDataEntity.serviceEntryHead.CreatedDate = fullDateTime.split('T')[0];
        oGbThis.oDataEntity.serviceEntryHead.InvoiceDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.serviceEntryHead?.InvoiceDate))?.split('T')[0];
        oGbThis.oDataEntity.serviceEntryHead.PaidDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.serviceEntryHead?.PaidDate))?.split('T')[0];
        oGbThis.oDataEntity.serviceEntryHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.serviceEntryHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.serviceEntryHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.serviceEntryHead.UpdatedDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.serviceEntryHead?.UpdatedDate))?.split('T')[0];
        // oGbThis.serviceReminderList=oGbThis.oDataEntity.ServiceEntryReminders.ServiceReminder;//.filter(r =>oGbThis.oDataEntity.WorkOrderHeadReminders.includes(r.ServiceReminder));
        // if (oGbThis.oDataEntity?.serviceEntryHeadReminders?.length > 0) {
        //   const reminders = oGbThis.oDataEntity.serviceEntryHeadReminders.map(r => r.ServiceReminder);
        //   oGbThis.serviceReminderList = reminders;
        //   oGbThis.selectedServiceReminder = reminders.map(r => r.Code);
        // }
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      //console.log(' oGbThis.oDataEntity.serviceEntryHead.WorkLocation.Code', oGbThis.oDataEntity.serviceEntryHead.WorkLocation.Code);
      if (oGbThis.oDataEntity.serviceEntryHead.RowId === '-1') {
      }
    });

  }

  getEntryPageDataWorkOrderForService(): void {
    let lReadyToCallApi = false, sContext = 'getEntityGraph_workorder_for_service';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "PRIORITY_OPSSTATUS,JOB_TYPES,BILL_RECEIPT_TYPES",
      "EntityRowId": sGbEntityWorkOrderRowId
      //"flag": "1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);


      oGbThis.oServiceEntryDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sServiceEntryDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      //oGbThis.oServiceEntryHeadReminderEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceEntryHeadReminderEmptyRecord"]);

      oGbThis.oJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);
      oGbThis.sJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);

      oGbThis.oServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      oGbThis.sServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      //console.log('oAppVariables' , oGbThis.oAppVariables );
      //console.log('oAppDataLists' , oGbThis.oAppDataLists );
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oServiceEntryDetailsEmptyRecord);
      //console.log('ServiceEntryHeadReminderEmptyRecord', oGbThis.oServiceEntryHeadReminderEmptyRecord);


      const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.serviceEntryHead.CreatedDate);
      oGbThis.oDataEntity.serviceEntryHead.CreatedDate = fullDateTime.split('T')[0];

      oGbThis.oDataEntity.serviceEntryHead.CreatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.serviceEntryHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.serviceEntryHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      oGbThis.oDataEntity.serviceEntryHead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
      oGbThis.oDataEntity.serviceEntryHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
      oGbThis.oDataEntity.serviceEntryHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
      
      // if (oGbThis.oDataEntity?.serviceEntryHeadReminders?.length > 0) {
      //   const reminders = oGbThis.oDataEntity.serviceEntryHeadReminders.map(r => r.ServiceReminder);
      //   oGbThis.serviceReminderList = reminders;
      //   oGbThis.selectedServiceReminder = reminders.map(r => r.Code);
      // }
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(oGbThis.oDataEntity.serviceEntryHead);
      oGbThis.oDataEntity.serviceEntryDetails.forEach(element => {
        oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(element);
      });
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });

  }

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }



  onClickAddItems() {
    const invalidField = oGbThis.ValidationsForDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'detail');
      return;
    } else {
      if (sGbEntityRowId == '-1' && oGbThis.oDataEntity.serviceEntryHead.RowId <= 0) {
        ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Save', 'detail');

      }
      else {
        ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Update', 'detail');

      }

      const existingIndex = oGbThis.oDataEntity.serviceEntryDetails.findIndex(
        (record) => record.RowId === oGbThis.oServiceEntryDetailsEmptyRecord.RowId
      );

      // Assign index as RowId if RowId is not present
      if (existingIndex === -1) {
        const newRecord = { ...oGbThis.oServiceEntryDetailsEmptyRecord };
        newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.serviceEntryDetails.length + 1;
        //newRecord.CreatedDate = new Date().toISOString(); // Set current date and time
        console.log('newRecord', newRecord);
        oGbThis.oDataEntity.serviceEntryDetails.push(newRecord);
        console.log('oGbThis.oDataEntity.ServiceEntryDetails', oGbThis.oDataEntity.serviceEntryDetails
        );

      } else {
        // Update the existing record
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oServiceEntryDetailsEmptyRecord)
        oGbThis.oDataEntity.serviceEntryDetails[existingIndex] = { ...oGbThis.oServiceEntryDetailsEmptyRecord };
        console.log('Record updated', oGbThis.oDataEntity.serviceEntryDetails[existingIndex]);
      }

      // ✅ Clear selected dropdown values after adding/updating
      oGbThis.selectedJobSubType = [];
      oGbThis.selectedServiceSubJobs = [];
      oGbThis.jobSubTypes = { Code: '', Text: '' };
      oGbThis.serviceSubJobs = { Code: '', Text: '' };

      oGbThis.isEditMode = false;
      //console.log(JSON.parse('sWorkOrderDetailEmptyRecord' ,oGbThis.sWorkOrderDetailEmptyRecord))
      oGbThis.oServiceEntryDetailsEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oServiceEntryDetailsEmptyRecord));
      oGbThis.oServiceEntryDetailsEmptyRecord.JobType = { Code: '-1', Text: '' };
      oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
      oGbThis.oServiceEntryDetailsEmptyRecord.Remarks ='';
      oGbThis.oServiceEntryDetailsEmptyRecord.ServiceRepaireResonType = { Code: '-1', Text: '' };
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oServiceEntryDetailsEmptyRecord, 'Part', 'Part');

    }
  }
  
  isEditMode: boolean = false;
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.serviceEntryDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oServiceEntryDetailsEmptyRecord = { ...recordToEdit };

      // 🟢 Deserialize ServiceSubJobs JSON
      if (oGbThis.oServiceEntryDetailsEmptyRecord.ServiceSubJobs) {
        try {
          const parsedSubJobs = JSON.parse(oGbThis.oServiceEntryDetailsEmptyRecord.ServiceSubJobs);
          oGbThis.ServiceSubJobsList = parsedSubJobs;
          oGbThis.selectedServiceSubJobs = parsedSubJobs.map(x => x.Code);
        } catch (e) {
          console.error("Error parsing ServiceSubJobs JSON:", e);
          oGbThis.ServiceSubJobsList = [];
          oGbThis.selectedServiceSubJobs = [];
        }
      } else {
        oGbThis.ServiceSubJobsList = [];
        oGbThis.selectedServiceSubJobs = [];
      }
      // 🟢 Deserialize JobSubType JSON
      if (oGbThis.oServiceEntryDetailsEmptyRecord.JobSubType) {
        try {
          const parsedJobSubTypes = JSON.parse(oGbThis.oServiceEntryDetailsEmptyRecord.JobSubType);

          // Assign parsed data back to UI bindings
          oGbThis.JobSubTypeList = parsedJobSubTypes;                 // used to populate dropdown
          oGbThis.selectedJobSubType = parsedJobSubTypes.map(x => x.Code); // for selected codes in multi-select

        } catch (e) {
          console.error("Error parsing JobSubType JSON:", e);
          oGbThis.JobSubTypeList = [];
          oGbThis.selectedJobSubType = [];
        }
      } else {
        oGbThis.JobSubTypeList = [];
        oGbThis.selectedJobSubTypes = [];
      }

      //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oServiceEntryDetailsEmptyRecord, 'Part', 'Part');
    
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oServiceEntryDetailsEmptyRecord)) {
        sLoadMsg = "Please enter ServiceRepaireResonType details";
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
      }
      else {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oServiceEntryDetailsEmptyRecord, 'ServiceRepaireResonType', 'ServiceRepaireResonType');
        sLoadMsg = "Selected record is open, data can be modified ";
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }

  }

  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oServiceEntryDetailsEmptyRecord)) {
      sLoadMsg = "Please enter part details";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oServiceEntryDetailsEmptyRecord = [];
    oGbThis.oServiceEntryDetailsEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oServiceEntryDetailsEmptyRecord));
    oGbThis.oServiceEntryDetailsEmptyRecord.JobType = { Code: '-1', Text: '' };
    oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
    oGbThis.oServiceEntryDetailsEmptyRecord.ServiceRepaireResonType = { Code: '-1', Text: '' };
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.serviceEntryDetails);

  }



  /* 
  *** Section 2 - All combo and dialogs on page to be setup  ***     
*/

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.serviceEntryHead)) {
      sLoadMsg = "Please enter data to create new entry";
    } else {
      sLoadMsg = "Selected service  entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVehicleRtoNumberForLhs':
        // oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Code;
        break;
      case 'SelectFromLocation':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
      case 'SelectAssignedTo':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
      case 'SelectDriverName':
        //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        break;
        case 'SelectVenderName':
        //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        break;
      case 'SelectPriority':
        // oSearchDataSpec.CustomSearchParms['BrRowid'] = oGbThis.oDataEntity.lrHead.FromBranch.Code;
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;
      case 'SelectReminders':
        
        break;
      case 'SelectJobSubType':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oServiceEntryDetailsEmptyRecord.JobType.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        break;
      case 'SelectServiceSubJobs':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oServiceEntryDetailsEmptyRecord.ServiceJobType.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        break;
        case 'SelectServiceRepaireResonType':
        // oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        break;
      default:
    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    switch (sSearchDataConfigId) {

      case 'SelectVehicleRtoNumberForLhs':
        oGbThis.oDataEntity.serviceEntryHead.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.serviceEntryHead.VehicleNo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleNo';
        break;

      case 'SelectFromLocation':
        oGbThis.oDataEntity.serviceEntryHead.WorkLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.serviceEntryHead.WorkLocation.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'WorkLocation';
        break;
      case 'SelectAssignedTo':
        oGbThis.oDataEntity.serviceEntryHead.AssignedTo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.serviceEntryHead.AssignedTo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AssignedTo';
        break;

      case 'SelectPriority':
        oGbThis.oDataEntity.serviceEntryHead.Priority = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'Priority';
        break;
      case 'SelectDriverName':
        oGbThis.oDataEntity.serviceEntryHead.DriverName = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'DriverName';
        break;
        case 'SelectVenderName':
        oGbThis.oDataEntity.serviceEntryHead.VenderName = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'VenderName';
        break;
      case 'SelectServiceReminder': {
        oGbThis.serviceReminders.Text = "";

        // Step 1: Remove "-1" and collect unique codes
        const existingCodesSet = new Set(oGbThis.selectedServiceReminder || []);
        existingCodesSet.delete("-1");

        // Step 2: Add newly selected codes
        aSelectedRecords.forEach(record => {
          existingCodesSet.add(record.Code);
        });

        // Step 3: Update tracking list (remove "-1")
        const existingList = (oGbThis.serviceReminderList || []).filter(item => item.Code !== "-1");
        aSelectedRecords.forEach(record => {
          if (!existingList.some(item => item.Code === record.Code)) {
            existingList.push(record);
          }
        });

        // Step 4: Update local selections
        oGbThis.selectedServiceReminder = Array.from(existingCodesSet);
        oGbThis.serviceReminderList = existingList;
        oGbThis.serviceReminders.Code = oGbThis.selectedServiceReminder.join(',');

        // ✅ Step 5: Ensure array exists
        if (!oGbThis.oDataEntity.serviceEntryHeadReminders) {
          oGbThis.oDataEntity.serviceEntryHeadReminders = [];
        }

        // ✅ Step 6: Remove any unselected reminders (cleanup)
        oGbThis.oDataEntity.serviceEntryHeadReminders = oGbThis.oDataEntity.serviceEntryHeadReminders
          .filter(r => oGbThis.selectedServiceReminder.includes(r.ServiceReminder.Code));

        // ✅ Step 7: Add each newly selected record as a separate entry
        aSelectedRecords.forEach(record => {
          const alreadyExists = oGbThis.oDataEntity.serviceEntryHeadReminders
            .some(r => r.ServiceReminder && r.ServiceReminder.Code === record.Code);

          if (!alreadyExists) {
            // Create a fresh copy for each selected record
            const newReminderRecord = {
              ...oGbThis.oServiceEntryHeadReminderEmptyRecord, // base structure clone
              ServiceReminder: {
                Code: record.Code,
                Text: record.Text
              }
            };

            // Push into WorkOrderHeadReminders
            oGbThis.oDataEntity.serviceEntryHeadReminders.push(newReminderRecord);
          }
        });

        // ✅ Optional Step 8: Logging for debug
        //  console.log("Updated WorkOrderHeadReminders:", JSON.stringify(oGbThis.oDataEntity.WorkOrderHeadReminders, null, 2));

        sComboTargetId = 'ServiceReminder';
        break;
      }
      case 'SelectJobSubType': {
        oGbThis.jobSubTypes.Text = "";

        // Step 1: Remove "-1" and collect unique codes
        const existingCodesSet = new Set(oGbThis.selectedJobSubType || []);
        existingCodesSet.delete("-1");

        // Step 2: Add newly selected codes
        aSelectedRecords.forEach(record => {
          existingCodesSet.add(record.Code);
        });

        // Step 3: Update tracking list (remove "-1")
        const existingList = (oGbThis.JobSubTypeList || []).filter(item => item.Code !== "-1");
        aSelectedRecords.forEach(record => {
          if (!existingList.some(item => item.Code === record.Code)) {
            existingList.push(record);
          }
        });

        // Step 4: Update local selections
        oGbThis.selectedJobSubType = Array.from(existingCodesSet);
        oGbThis.JobSubTypeList = existingList;
        oGbThis.jobSubTypes.Code = oGbThis.selectedJobSubType.join(',');

        oGbThis.oServiceEntryDetailsEmptyRecord.JobSubType = JSON.stringify(
          (oGbThis.JobSubTypeList || []).filter(x => oGbThis.selectedJobSubType?.includes(x.Code))
        );

        console.log(oGbThis.oServiceEntryDetailsEmptyRecord.JobSubType);
        // oGbThis.JobSubTypeList = JSON.parse(oGbThis.oServiceoEntryDetailsEmptyRecord.JobSubType || '[]');
        // oGbThis.selectedJobSubType = oGbThis.JobSubTypeList.map(x => x.Code);
        sComboTargetId = 'JobSubType';
        break;
      }

      case 'SelectServiceSubJobs': {
        oGbThis.serviceSubJobs.Text = "";

        // Step 1: Remove "-1" and collect unique codes
        const existingCodesSet = new Set(oGbThis.selectedServiceSubJobs || []);
        existingCodesSet.delete("-1");

        // Step 2: Add newly selected codes
        aSelectedRecords.forEach(record => {
          existingCodesSet.add(record.Code);
        });

        // Step 3: Update tracking list (remove "-1")
        const existingList = (oGbThis.ServiceSubJobsList || []).filter(item => item.Code !== "-1");
        aSelectedRecords.forEach(record => {
          if (!existingList.some(item => item.Code === record.Code)) {
            existingList.push(record);
          }
        });

        // Step 4: Update local selections
        oGbThis.selectedServiceSubJobs = Array.from(existingCodesSet);
        oGbThis.ServiceSubJobsList = existingList;
        oGbThis.serviceSubJobs.Code = oGbThis.selectedServiceSubJobs.join(',');
        oGbThis.oServiceEntryDetailsEmptyRecord.ServiceSubJobs = JSON.stringify(
          (oGbThis.ServiceSubJobsList || []).filter(x => oGbThis.selectedServiceSubJobs?.includes(x.Code))
        );
        console.log(oGbThis.oServiceEntryDetailsEmptyRecord.ServiceSubJobs);
        sComboTargetId = 'ServiceSubJobs';
        break;
      }
      case 'SelectServiceRepaireResonType': {
        oGbThis.oServiceEntryDetailsEmptyRecord.ServiceRepaireResonType.Code = aSelectedRecords[0].Code;
        oGbThis.oServiceEntryDetailsEmptyRecord.ServiceRepaireResonType.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ServiceRepaireResonType';
        break;
      }


      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sSearchDataConfigId) {


      case 'SelectFromLocation':
        oGbThis.oDataEntity.serviceEntryHead.WorkLocation = oEmptyFk;
        sFieldName = 'WorkLocation';
        break;
      case 'SelectAssignedTo':
        oGbThis.oDataEntity.serviceEntryHead.AssignedTo = oEmptyFk;
        sFieldName = 'AssignedTo';
        break;
      case 'SelectPriority':
        oGbThis.oDataEntity.serviceEntryHead.Priority = oEmptyFk;
        sFieldName = 'Priority';
        break;
      case 'SelectDriverName':
        oGbThis.oDataEntity.serviceEntryHead.DriverName = oEmptyFk;
        sFieldName = 'DriverName';
        break;
        case 'SelectVenderName':
        oGbThis.oDataEntity.serviceEntryHead.VenderName = oEmptyFk;
        sFieldName = 'VenderName';
        break;
      case 'SelectVehicleRtoNumberForLhs':
        oGbThis.oDataEntity.serviceEntryHead.VehicleNo = oEmptyFk;

        sFieldName = 'VehicleNo';
        break;

      case 'SelectServiceReminder':

        //oGbThis.Customer_Code = '',
        oGbThis.serviceReminders = oEmptyFk,
          oGbThis.selectedServiceReminder = [];
        oGbThis.serviceReminderList = [];
        oGbThis.oDataEntity.serviceEntryHeadReminders = [];
        sFieldName = 'ServiceReminder';
        break;
      case 'SelectJobSubType':

        oGbThis.oServiceEntryDetailsEmptyRecord.JobSubType = '';
        sFieldName = 'JobSubType';
        break;
      case 'SelectServiceSubJobs':
        oGbThis.oServiceEntryDetailsEmptyRecord.ServiceSubJobs = '';
        sFieldName = 'ServiceSubJobs';
        break;

        case 'SelectServiceRepaireResonType': 
          oGbThis.oServiceEntryDetailsEmptyRecord.ServiceRepaireResonType = oEmptyFk;
          sFieldName = 'ServiceRepaireResonType';
          break;
      default:
    }


    return oPageFkFieldsKeys;
  }
  clearmultiselect(sControlId: string) {
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };
    switch (sControlId) {

      case 'ServiceReminder':
        oGbThis.serviceReminderList = [{ Code: "-1", Text: "Please Select" }];

        oGbThis.selectServiceReminder = ["-1"];
        oGbThis.serviceReminders.Code = '';
        oGbThis.serviceReminders.Text = '';
        oGbThis.oDataEntity.serviceEntryHeadReminders = [];
        break;

      case 'JobSubType':
        oGbThis.JobSubTypeList = [{ Code: "-1", Text: "Please Select" }];
        oGbThis.selectedJobSubType = ["-1"];
        oGbThis.oServiceEntryDetailsEmptyRecord.JobSubType = '';
        break;
      case 'ServiceSubJobs':
        oGbThis.ServiceSubJobsList = [{ Code: "-1", Text: "Please Select" }];
        oGbThis.selectedServiceSubJobs = ["-1"];
        oGbThis.oServiceEntryDetailsEmptyRecord.ServiceSubJobs = '';
        break;
        case 'SelectServiceRepaireResonType':
        oGbThis.oServiceEntryDetailsEmptyRecord.ServiceRepaireResonType = oEmptyFk;
        break;
      default:
    }


  }
  validateServiceType() {
    if (this.oServiceEntryDetailsEmptyRecord?.ServiceJobType?.Code =='-1') {
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select Service Type first!.`, 'detail');
    }
  }
  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null;
    const serviceHead = oGbThis.oDataEntity?.serviceEntryHead;

    const isEditMode = serviceHead?.RowId > -1;
    const isNewMode = serviceHead?.RowId === -1;

    return lRetValue;
  }
  onClickGoToServiceEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "serviceentry";
    oGbThis.oRouter.navigate(
      [sRoutePath], {
      queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }, queryParamsHandling: null
    });
  }

  isSubmitting: boolean = false;
  onSubmitServiceEntryForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    console.log('save serviceEntryHead', oGbThis.oDataEntity.serviceEntryHead);
    console.log('save serviceEntryDetails', oGbThis.oDataEntity.serviceEntryDetails);
    //console.log('save serviceEntryHeadReminders', oGbThis.oDataEntity.serviceEntryHeadReminders);

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }
    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
          //oGbThis.UxMsgServices.showUxMessage( 'error', oApiResponse.DataOutPackets["StatusMsg"], oGbThis)
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
          oGbThis.isSubmitting = false;
        } else {
          //console.log("datapass", oApiResponse);
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
          //  confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/servicelist";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: {
                      EntityRowId: sGbEntityRowId,
                      LegacySessionId: sGbLegacySessionId
                    }, queryParamsHandling: null
                  }
                  );
                });
              }
              else {
                oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                  // ✅overriding / update the parameter correctly
                  //let updatedQueryParams = {...params, EntityRowId: sGbEntityRowId };// Update the EntityRowId dynamically               
                  let updatedQueryParams = { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }; // Overwrite with new EntityRowId
                  oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
                });
                oGbThis.oDataEntity.serviceEntryHead.UpduserIP = oGbThis.oLocalIP;
                oGbThis.oDataEntity.serviceEntryHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.serviceEntryHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.serviceEntryHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.serviceEntryHead.UpdatedDate);
              }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    } else {
      oGbThis.isSubmitting = false;
    }
  }


  validateForm(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.serviceEntryHead?.VehicleNo.Text, codeValue: oGbThis.oDataEntity?.serviceEntryHead?.VehicleNo.Code, name: 'VehicleNo' },
      { textValue: oGbThis.oDataEntity?.serviceEntryHead?.DriverName.Text, codeValue: oGbThis.oDataEntity?.serviceEntryHead?.DriverName.Code, name: 'DriverName' },
      { textValue: oGbThis.oDataEntity?.serviceEntryHead?.VenderName.Text, codeValue: oGbThis.oDataEntity?.serviceEntryHead?.VenderName.Code, name: 'VenderName' },
      { textValue: oGbThis.oDataEntity?.serviceEntryHead?.ModeOfPayment.Text, codeValue: oGbThis.oDataEntity?.serviceEntryHead?.ModeOfPayment.Code, name: 'PaymentMode' }


    ];

    // Check required fields
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      // Check for empty or invalid text fields
      if (textValue === null || textValue.trim() === '' || textValue.trim() === 'Please select') {
        return name; // Return the first invalid text field name
      }

      // Check for invalid code fields (e.g., -1 or 0)
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name; // Return the first invalid code field name
      }
    }

    return null;
  }
  ValidationsForDetails(): string | null {
    const requiredFields = [
      //{ textValue: oGbThis.oWorkOrderDetailsEmptyRecord?.JobType?.Text, codeValue: oGbThis.oWorkOrderDetailsEmptyRecord?.JobType?.Code, name: 'Job Type' },
      //{ value: oGbThis.oServiceEntryDetailsEmptyRecord?.JobSubType, name: 'Job Sub Type' },
    //  { textValue: oGbThis.oServiceEntryDetailsEmptyRecord?.ServiceJobType?.Text, codeValue: oGbThis.oServiceEntryDetailsEmptyRecord?.ServiceJobType?.Code, name: 'Service Job Type' },
      { value: oGbThis.oServiceEntryDetailsEmptyRecord?.ServiceSubJobs, name: 'Service Sub Jobs' },

    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { value, name } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      }
    }

    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `Please select or enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.serviceEntryHead);
  }

  // Toggle selection
  toggleServiceType(code: string, event: any) {
    // if (event.target.checked) {
    //   this.oDataEntity.lrHead.LrType.Codes.push(code);
    // } else {
    //   this.oDataEntity.lrHead.LrType.Codes =
    //     this.oDataEntity.lrHead.LrType.Codes.filter(c => c !== code);
    // }
    // this.onApplistDropchange('LR_TYPES');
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
      case 'PRIORITY_OPSSTATUS':
        const PRIORITY_OPSSTATUS = oGbThis.oAppDataLists.PRIORITY_OPSSTATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.serviceEntryHead?.Priority?.Code
        );
        if (PRIORITY_OPSSTATUS) {
          oGbThis.oDataEntity.serviceEntryHead.Priority.Text = PRIORITY_OPSSTATUS.Text;
        }
        break;
        case 'BILL_RECEIPT_TYPES':
        const BILL_RECEIPT_TYPES = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.serviceEntryHead.ModeOfPayment.Code
        );
        if (BILL_RECEIPT_TYPES) {
          oGbThis.oDataEntity.serviceEntryHead.ModeOfPayment.Text = BILL_RECEIPT_TYPES.Text;
        }
      
        break;
     
      default:
    }
  }
  ondatechangeValidation(df: string) {
    switch (df) {
      case 'ExpectedCollectionDate':
        const inputElement = document.getElementById('ExpectedCollectionDate') as HTMLInputElement;

        // Check if input is cleared
        if (!inputElement || !inputElement.value) {
          oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
          return; // Exit function if cleared
        }

        // Format the selected date
        const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.lrHead.ExpectedCollectionDate);

        if (sGbEntityRowId === '-1') {
          if (selectedDateTime < oGbThis.Currentdatetime) {
            ManageMsgPanel.showScreenMessage(
              MsgType.Error,
              'Expected Collection Date must be (<=) to the current date and time.',
              'head'
            );
            // Reset invalid value
            oGbThis.oDataEntity.lrHead.ExpectedCollectionDate = '';
            if (inputElement) {
              inputElement.value = '';
            }
          } else {
            (inputElement as HTMLInputElement).blur();
            ManageMsgPanel.showScreenMessage(MsgType.Info, 'Expected Collection Date is valid', 'head');
          }
        }
        break;

      default:
        break;
    }
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }



  onClickGoToServiceEntryList(oEvent: any) {
    let sRoutePath: string = "servicelist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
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
