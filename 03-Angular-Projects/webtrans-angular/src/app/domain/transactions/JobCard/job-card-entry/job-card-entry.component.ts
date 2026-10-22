import { Component, OnInit, Renderer2, AfterViewInit, Input, ElementRef, ViewChild, ViewChildren, QueryList, ViewContainerRef, ComponentRef } from '@angular/core';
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
import { TaskmasterentryComponent } from 'src/app/domain/Master/TaskMaster/taskmasterentry/taskmasterentry.component';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { JobCardPrintComponent } from 'src/app/Components/Print/job-card-print/job-card-print.component';
// import { JobCardPrintComponentComponent } from 'src/app/Components/Print/job-card-print-component/job-card-print-component.component';

let sGbComponentId = 'LGT_JobCard';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';
let sGbEntityWorkOrderRowId: string = '-1';
let oGbJobCardEnableDisableDataMatrix: any = {};
let ManageJobCardTypeState: any = {};
let ManageJobCardGcDataActions: any = {};
let ManageJobCardClientValidations: any = {};
let sGbMediaURL: string = 'http://37.27.143.246:8998/';
let sGbMediaComponentId = 'LGT_MEDIA';
let ManageMsgPanel: any = {};
let ManageDataActions: any = {};
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-job-card-entry',
  templateUrl: './job-card-entry.component.html',
  styleUrls: ['./job-card-entry.component.css']
})

export class JobCardEntryComponent implements OnInit {
  @ViewChildren('ServiceJobTypes,TrailerNo,Customer,PartNo,VenderName,ServiceRepaireResonType,VehicleNoJob,WorkLocation,DriverName,AssignedTo,Currency,Priority,ServiceJobType,ServiceSubJobs,JobType,ServiceReminder,JobSubType', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  //@ViewChild('jobSubTypeEntryContainer', { read: ViewContainerRef, static: true })
  @ViewChild('fileInput') fileInput!: ElementRef<HTMLInputElement>;
  @Input() entityRowId: string = '';
  @Input() legacySessionId: string = '';
  jobSubTypeEntryContainer!: ViewContainerRef;
  jobSubTypeEntryComponentRef!: ComponentRef<JobSubTypeEntryComponent>;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  sUxMsgMode_detail: string = ''; sUxMsgMode_partdetail: string = ''; sUxMsgMode_parthead: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgPartDetail: string = ''; sUxMsgPartHead: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  clockTime = '00:00:00';
  isClockRunning = false;
  isPaused = false;
  private timerInterval: any;
  private elapsedSeconds = 0;
  SubJobresult: any = [];
  isAdmin: boolean = false;
  IsJobcardComplite: boolean = false;
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  /* Each page will have these data sets by sure just change 'oDataEntity' to 'o<componentid>DataEntity' */
  oDataEntity: any = {};
  oJobCardDetailsEmptyRecord: any = {};
  sJobCardDetailsEmptyRecord: any = {};
  oRequisionDetailEmptyRecord: any = {};
  sRequisionDetailEmptyRecord: any = {};
  oJobCardHeadReminderEmptyRecord: any = {};
  oJobSubtypeEmptyRecord: any = {};
  sJobSubtypeEmptyRecord: any = {};
  oServiceSubJobEmptyRecord: any = {};
  sServiceSubJobEmptyRecord: any = {};
  oJobCardDetailsList: any[] = [{}];
  oAppVariables: any = {};
  oAppDataLists: any = {};
  expectedDateError: boolean = false;
  isCompleted = false;
  Currentdatetime: string = '';

  entryId: string;
  jobNumber: any;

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
  ServiceRepairOrders: any[] = [];
  RequisitionCommonResults: any[] = [];
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private cdr: ChangeDetectorRef,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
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
    //this.startClock();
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

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_HOME_CURRENCY",
      "AppListRefNames": "CURRENCY,PRIORITY_OPSSTATUS,JOB_TYPES,PARTS_REQUIRED,REQUISION_STATUS,JOBCARD_OPSSTATUS,VEHICLE_PARKING_BAY",
      "EntityRowId": sGbEntityRowId
      //"flag": "1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.oJobCardDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      // oGbThis.oJobCardHeadReminderEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobCardHeadReminderEmptyRecord"]);
      oGbThis.sJobCardDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oRequisionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["RequisionDetailEmptyRecord"]);
      oGbThis.sRequisionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["RequisionDetailEmptyRecord"]);

      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oJobCardDetailsEmptyRecord);
      //console.log('JobCardHeadReminderEmptyRecord', oGbThis.oJobCardHeadReminderEmptyRecord);

      if (sGbEntityRowId === '-1') {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.CreatedDate);
        oGbThis.oDataEntity.JobCardHead.CreatedDate = fullDateTime.substring(0, 16);
        //oGbThis.oDataEntity.JobCardHead.EntryDateTime = fullDateTime.split('T')[0];
        oGbThis.oDataEntity.JobCardHead.EntryDateTime = fullDateTime.substring(0, 16);
        oGbThis.oDataEntity.JobCardHead.ClockTime = oGbThis.oRafaiOrmWrapper.formatTimeOnly(oGbThis.oDataEntity?.JobCardHead?.ClockTime);

        oGbThis.oDataEntity.JobCardHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.JobCardHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.JobCardHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.JobCardHead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.JobCardHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.JobCardHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        // if (!oGbThis.oDataEntity.JobCardHeadReminders) {
        //   oGbThis.oDataEntity.JobCardHeadReminders = [];
        // }

        // Push one empty reminder record (for UI binding)
        // oGbThis.oDataEntity.JobCardHeadReminders.push(
        //   JSON.parse(JSON.stringify(oGbThis.oJobCardHeadReminderEmptyRecord))
        // );

        const defaultJobCard_OPSSTATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(option => option.Text === 'Initiated');
        if (defaultJobCard_OPSSTATUS) {
          oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code = defaultJobCard_OPSSTATUS.Code;
          oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text = defaultJobCard_OPSSTATUS.Text;
        }

        const homeCurrencyCode = String(oGbThis.oAppVariables?.['LGT_HOME_CURRENCY'] ?? '');
        if (homeCurrencyCode && sGbEntityRowId === '-1') {
          const currency = oGbThis.oAppDataLists?.CURRENCY?.find(
            (option: any) => String(option.Code) === homeCurrencyCode
          );
          if (currency) {
            oGbThis.oDataEntity.JobCardHead.Currency = { Code: currency.Code, Text: currency.Text };
            setTimeout(() => {
              oGbThis.oComboDialogService.setComboDisplayValue(oGbThis.aComboDlgControls, 'Currency', currency.Text);
            }, 100);
          }
        }
        //oGbThis.oRequisionDetailEmptyRecord.Attachmentid = UtilityService.getRandomRowId();
      }
      else {

        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.CreatedDate);

        oGbThis.oDataEntity.JobCardHead.CreatedDate = fullDateTime.substring(0, 16);
        const EstimatedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.EstimatedDateTime);
        oGbThis.oDataEntity.JobCardHead.EstimatedDateTime = EstimatedDateTime.substring(0, 16);
        const outDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.OutDateTime);
        oGbThis.oDataEntity.JobCardHead.OutDateTime = outDateTime.substring(0, 16);
        oGbThis.oDataEntity.JobCardHead.EntryDateTime = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.JobCardHead?.EntryDateTime))?.substring(0, 16);
        console.log(EstimatedDateTime)
        oGbThis.oDataEntity.JobCardHead.ClockTime = oGbThis.oRafaiOrmWrapper.formatTimeOnly(oGbThis.oDataEntity?.JobCardHead?.ClockTime);
        console.log(oGbThis.oDataEntity.JobCardHead.ClockTime)
        oGbThis.oDataEntity.JobCardHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.JobCardHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.JobCardHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.JobCardHead.UpdatedDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.JobCardHead?.UpdatedDate))?.split('T')[0];
        // =================================================
        // ✅ ADD THIS BLOCK (AUTO CLOCK INIT)
        // =================================================
        oGbThis.initializeClockAfterLoad();
        oGbThis.GetPartImages(oGbThis.oDataEntity.RequisitionDetails);
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      //console.log(' oGbThis.oDataEntity.JobCardHead.WorkLocation.Code', oGbThis.oDataEntity.JobCardHead.WorkLocation.Code);
      if (oGbThis.oDataEntity.JobCardHead.RowId === '-1') {
      }
    });

  }
  // async GetPartImages(requisitionDetails: any[]): Promise<void> {

  //   if (!Array.isArray(requisitionDetails) || requisitionDetails.length === 0) {
  //     return;
  //   }

  //   for (const row of requisitionDetails) {

  //     // ✅ Skip deleted part rows
  //     if (row?.DataState?.DBAction === 3) {
  //       row.ImagePaths = [];
  //       continue;
  //     }

  //     // const partNo = row?.PartNo?.Text;

  //     // if (!partNo) {
  //     //   row.ImagePaths = [];
  //     //   continue;
  //     // }
  //     const attachmentId = row?.Attachmentid;

  //     if (!attachmentId) {
  //       row.ImagePaths = [];
  //       continue;
  //     }
  //     try {
  //       // ⚠️ API already returns files for this DOC
  //       const result = await oGbThis.oRafaiMimetypeHandlar.Getimg(attachmentId);

  //       if (result.success) {

  //         // row.ImagePaths = (result.files || []).filter((img: any) => {

  //         //   if (img?.DataState?.DBAction === 3) {
  //         //     return false;
  //         //   }
  //         //   const fileName = (img.FName || '').toString();

  //         //   // 🔥 EXACT MATCH with save rule

  //         //   return fileName.startsWith(`${partNo}_`);
  //         // });
  //         row.ImagePaths = (result.files || []).filter((img: any) => {
  //           return img?.DataState?.DBAction !== 3;
  //         });
  //         console.log('Images for row1:', row.ImagePaths);

  //       } else {
  //         row.ImagePaths = [];
  //         console.error(`Failed to load images for ${attachmentId}`, result.errorMsg);
  //       }

  //     } catch (error) {
  //       row.ImagePaths = [];
  //       console.error(`Error loading images for AttachmentId ${attachmentId}`, error);
  //     }
  //   }
  // }

  async GetPartImages(requisitionDetails: any[]): Promise<void> {

    if (!Array.isArray(requisitionDetails) || requisitionDetails.length === 0) {
      return;
    }

    // for (const row of requisitionDetails) {

    //   // ✅ Skip deleted part rows
    //   if (row?.DataState?.DBAction === 3) {
    //     row.ImagePaths = [];
    //     continue;
    //   }

    //   const partNo = row?.PartNo?.Text;

    //   if (!partNo) {
    //     row.ImagePaths = [];
    //     continue;
    //   }

    //   try {
    //     // ⚠️ API already returns files for this DOC
    //     const result = await oGbThis.oRafaiMimetypeHandlar.Getimg(partNo);

    //     if (result.success) {

    //       row.ImagePaths = (result.files || []).filter((img: any) => {

    //         if (img?.DataState?.DBAction === 3) {
    //           return false;
    //         }
    //         const fileName = (img.FName || '').toString();

    //         // 🔥 EXACT MATCH with save rule

    //         return fileName.startsWith(`${partNo}_`);
    //       });
    //       console.log('Images for row1:', row.ImagePaths);

    //     } else {
    //       row.ImagePaths = [];
    //       console.error(`Failed to load images for ${partNo}`, result.errorMsg);
    //     }

    //   } catch (error) {
    //     row.ImagePaths = [];
    //     console.error(`Error loading images for ${partNo}`, error);
    //   }
    // }

    for (const row of requisitionDetails) {

      if (row?.DataState?.DBAction === 3) {
        row.ImagePaths = [];
        continue;
      }

      const attachmentId = row.Attachmentid;

      if (!attachmentId) {
        row.ImagePaths = [];
        continue;
      }

      const result = await oGbThis.oRafaiMimetypeHandlar.Getimg(attachmentId);

      if (result.success) {

        row.ImagePaths = (result.files || []).filter((img: any) => {

          const fileName = img.FName || '';

          return fileName.startsWith(`${attachmentId}_`);
        });

      } else {
        row.ImagePaths = [];
      }
    }
  }


  isRequisitionClosed(): boolean {
    const jobStatus = this.oDataEntity?.JobCardHead?.OperationalStatus?.Text;
    const reqStatus = this.oDataEntity?.Requisition?.ReqStatusId?.Text;

    return jobStatus === 'Complete' || reqStatus === 'Close';
    //|| reqStatus === 'Approved';
  }
  isRequisitionApproved(): boolean {
    const reqStatus = this.oDataEntity?.Requisition?.ReqStatusId?.Text?.trim()?.toLowerCase();
    return reqStatus === 'approved' || reqStatus === 'close';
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


      oGbThis.oJobCardDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.sJobCardDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      //oGbThis.oJobCardHeadReminderEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobCardHeadReminderEmptyRecord"]);

      oGbThis.oJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);
      oGbThis.sJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);

      oGbThis.oServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      oGbThis.sServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      //console.log('oAppVariables' , oGbThis.oAppVariables );
      //console.log('oAppDataLists' , oGbThis.oAppDataLists );
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oJobCardDetailsEmptyRecord);
      //console.log('JobCardHeadReminderEmptyRecord', oGbThis.oJobCardHeadReminderEmptyRecord);


      const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.CreatedDate);
      oGbThis.oDataEntity.JobCardHead.CreatedDate = fullDateTime.split('T')[0];

      oGbThis.oDataEntity.JobCardHead.CreatedIP = oGbThis.oLocalIP;
      oGbThis.oDataEntity.JobCardHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
      oGbThis.oDataEntity.JobCardHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
      oGbThis.oDataEntity.JobCardHead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
      oGbThis.oDataEntity.JobCardHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
      oGbThis.oDataEntity.JobCardHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;

      // if (oGbThis.oDataEntity?.JobCardHeadReminders?.length > 0) {
      //   const reminders = oGbThis.oDataEntity.JobCardHeadReminders.map(r => r.ServiceReminder);
      //   oGbThis.serviceReminderList = reminders;
      //   oGbThis.selectedServiceReminder = reminders.map(r => r.Code);
      // }
      oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(oGbThis.oDataEntity.JobCardHead);
      oGbThis.oDataEntity.JobCardDetails.forEach(element => {
        oGbThis.oRafaiOrmWrapper.markDataRecordAsCreate(element);
      });
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });

  }
  onJobCardPrintClick(): void {
    if (!sGbEntityRowId || sGbEntityRowId === '-1') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Please save the entry before printing the JobCard.',
        'head'
      );
      return;
    }
    oGbThis.openJobCardPrint(sGbEntityRowId);
  }
  openJobCardPrint(id: string): void {
    if (!id || id === '') return;
    const dialogConfig = new MatDialogConfig();
    dialogConfig.width = '80vw';
    dialogConfig.autoFocus = false;
    dialogConfig.panelClass = 'custom-dialog-container';
    dialogConfig.data = { ID: id };
    this.dialog.open(JobCardPrintComponent, dialogConfig);
  }
  isEditClockInitialized = false;
  isClockEverStarted = false;
  startClock() {

    // ⛔ Block start if already started once
    if (oGbThis.isClockEverStarted) return;

    const head = oGbThis.oDataEntity?.JobCardHead;

    // =================================================
    // ✅ SAVE START DATETIME (ONLY ONCE EVER)
    // =================================================
    if (!head.StartDateTime) {
      head.StartDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTimeWithSeconds(new Date());
    }

    // =================================================
    // ✅ EDIT MODE → calculate elapsed ONLY ON FIRST LOAD
    // =================================================
    if (sGbEntityRowId !== '-1' && head.StartDateTime && !oGbThis.isEditClockInitialized) {

      const startDate = new Date(head.StartDateTime);
      const now = new Date();

      if (!isNaN(startDate.getTime())) {
        const diffSeconds = Math.floor(
          (now.getTime() - startDate.getTime()) / 1000
        );
        oGbThis.elapsedSeconds = diffSeconds > 0 ? diffSeconds : 0;
      }

      oGbThis.isEditClockInitialized = true;
    }
    // =================================================
    // ✅ NEW MODE
    // =================================================
    else if (sGbEntityRowId === '-1') {
      oGbThis.elapsedSeconds = oGbThis.elapsedSeconds || 0;
    }

    // =================================================
    // ▶ START CLOCK (ONCE)
    // =================================================
    oGbThis.isClockEverStarted = true;
    oGbThis.isClockRunning = true;
    oGbThis.isPaused = false;

    oGbThis.updateClockDisplay();

    oGbThis.timerInterval = setInterval(() => {
      if (!oGbThis.isPaused) {
        oGbThis.elapsedSeconds++;
        oGbThis.updateClockDisplay();
      }
    }, 1000);
  }

  timeToSeconds(time: any): number {

    if (!time) return 0;

    // If full datetime string → extract time
    if (typeof time === 'string' && time.includes('T')) {
      time = time.split('T')[1];
    }

    const parts = time.split(':');

    if (parts.length < 2) return 0;

    const h = parseInt(parts[0], 10) || 0;
    const m = parseInt(parts[1], 10) || 0;
    const s = parseInt(parts[2], 10) || 0;

    return (h * 3600) + (m * 60) + s;
  }
  toggleclockPause() {

    const isEditMode = sGbEntityRowId !== '-1';
    const head = oGbThis.oDataEntity.JobCardHead;
    const now =
      oGbThis.oRafaiOrmWrapper.formatInputDateTimeWithSeconds(new Date());

    // ▶ RESUME
    if (oGbThis.isPaused) {

      oGbThis.isPaused = false;

      const runningStatus =
        oGbThis.oAppDataLists.JOBCARD_OPSSTATUS
          .find(x => x.Text === 'Active-Inprogress');

      if (runningStatus) {
        head.OperationalStatus.Code = runningStatus.Code;
        head.OperationalStatus.Text = runningStatus.Text;
      }

      // ✅ Set ResumeTime (saved later on final Save)
      head.ResumeTime = now;

      // 🔥 IMPORTANT: restart interval (NOT startClock)
      if (oGbThis.isClockRunning) return;

      oGbThis.isClockRunning = true;

      oGbThis.timerInterval = setInterval(() => {
        if (!oGbThis.isPaused) {
          oGbThis.elapsedSeconds++;
          oGbThis.updateClockDisplay();
        }
      }, 1000);
    }
    // ⏸ PAUSE
    else {

      oGbThis.isPaused = true;

      const pausedStatus =
        oGbThis.oAppDataLists.JOBCARD_OPSSTATUS
          .find(x => x.Text === 'Paused-Inprogress');

      if (pausedStatus) {
        head.OperationalStatus.Code = pausedStatus.Code;
        head.OperationalStatus.Text = pausedStatus.Text;
      }

      // ✅ Set PauseTime
      head.PauseTime = now;

      // ⛔ Stop interval (clock frozen)
      if (oGbThis.timerInterval) {
        clearInterval(oGbThis.timerInterval);
        oGbThis.timerInterval = null;
      }
      oGbThis.isClockRunning = false;

      // 💾 Save immediately ONLY in edit mode
      if (isEditMode) {
        oGbThis.onSaveJobCardPauseTime();
      }
    }
  }

  isSave: boolean = false;
  onSaveJobCardPauseTime(): void {
    if (oGbThis.isSave) {
      return;
    }

    oGbThis.isSave = true;

    oGbThis.oDataEntity.JobCardHead.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.JobCardHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.JobCardHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

    oGbThis.oDataEntity.Requisition.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.Requisition.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
    oGbThis.oDataEntity.Requisition.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;


    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }

    const detailInvalid = oGbThis.validateJobCardDetailsOnSave();
    if (detailInvalid) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${detailInvalid}.`,
        'head'
      );
      return;
    }
    const partdetailInvalid = oGbThis.validatePartDetailsOnSave();
    if (partdetailInvalid) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${partdetailInvalid}.`,
        'head'
      );
      return;
    }
    oGbThis.SaveUploadImages(oGbThis.oDataEntity.RequisitionDetails);
    // Check if at least one record is not marked as delete (DBAction !== 3)
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result < 0) {
        console.error(oApiResponse.ErrorMsg);
        oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
        //oGbThis.UxMsgServices.showUxMessage( 'error', oApiResponse.DataOutPackets["StatusMsg"], oGbThis)
        ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');
        oGbThis.isSave = false;
      } else {
        //console.log("datapass", oApiResponse);

        // ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
        // oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
        // sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
        // let sRoutePath: string = "/jobcardentry";
        // oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
        //   .afterClosed().subscribe(() => {
        //     if (sGbEntityRowId === '-1') {
        //       oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
        //         oGbThis.oRouter.navigate(
        //           [sRoutePath], {
        //           queryParams: {
        //             EntityRowId: sGbEntityRowId,
        //             LegacySessionId: sGbLegacySessionId
        //           }, queryParamsHandling: null
        //         }
        //         );
        //       });
        //     }
        //     else {
        //       oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        //         // ✅overriding / update the parameter correctly
        //         //let updatedQueryParams = {...params, EntityRowId: sGbEntityRowId };// Update the EntityRowId dynamically               
        //         let updatedQueryParams = { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }; // Overwrite with new EntityRowId
        //         oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
        //       });
        //       oGbThis.oDataEntity.JobCardHead.UpduserIP = oGbThis.oLocalIP;
        //       oGbThis.oDataEntity.JobCardHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        //       oGbThis.oDataEntity.JobCardHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        //       oGbThis.oDataEntity.JobCardHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.UpdatedDate);
        //     }
        //   });
        // console.log('Data saved successfully:', oApiResponse.DataOutPackets);
      }
      oGbThis.isSave = false;
    });

  }

  calculateClockFromStartDateTime(): void {

    const startDT = oGbThis.oDataEntity?.JobCardHead?.StartDateTime;
    if (!startDT) return;

    const startDate = new Date(startDT);
    const now = new Date();

    if (isNaN(startDate.getTime())) return;

    const diffSeconds = Math.floor(
      (now.getTime() - startDate.getTime()) / 1000
    );

    oGbThis.elapsedSeconds = diffSeconds > 0 ? diffSeconds : 0;
    oGbThis.updateClockDisplay();
  }

  updateClockDisplay() {

    if (isNaN(oGbThis.elapsedSeconds)) {
      oGbThis.elapsedSeconds = 0;
    }

    const h = Math.floor(oGbThis.elapsedSeconds / 3600);
    const m = Math.floor((oGbThis.elapsedSeconds % 3600) / 60);
    const s = oGbThis.elapsedSeconds % 60;

    oGbThis.clockDisplay =
      `${this.pad(h)}:${this.pad(m)}:${this.pad(s)}`;

    oGbThis.oDataEntity.JobCardHead.ClockTime = oGbThis.clockDisplay;
  }


  initializeClockAfterLoad(): void {

    const head = oGbThis.oDataEntity?.JobCardHead;

    // ================================
    // ✏ EDIT MODE ONLY
    // ================================
    if (sGbEntityRowId !== '-1' && head?.StartDateTime) {

      // 🔒 Start already used earlier
      oGbThis.isClockEverStarted = true;

      // ================================
      // ⏱ RESTORE FROM ClockTime (PRIORITY)
      // ================================
      if (head.ClockTime) {

        const parts = head.ClockTime.split(':').map(Number);

        if (parts.length === 3 && parts.every(x => !isNaN(x))) {
          const h = parts[0];
          const m = parts[1];
          const s = parts[2];
          oGbThis.elapsedSeconds = (h * 3600) + (m * 60) + s;
        } else {
          oGbThis.elapsedSeconds = 0;
        }

        oGbThis.updateClockDisplay();
      }
      // ================================
      // ⛑ FALLBACK → calculate from StartDateTime
      // ================================
      else {
        oGbThis.calculateClockFromStartDateTime();
      }

      // ================================
      // ▶ ACTIVE → continue running
      // ================================
      if (head.OperationalStatus?.Text === 'Active-Inprogress') {

        oGbThis.isPaused = false;

        if (!oGbThis.isClockRunning) {
          oGbThis.isClockRunning = true;

          oGbThis.timerInterval = setInterval(() => {
            if (!oGbThis.isPaused) {
              oGbThis.elapsedSeconds++;
              oGbThis.updateClockDisplay();
            }
          }, 1000);
        }
      }
      // ================================
      // ▶ ACTIVE → continue running
      // ================================
      if (head.OperationalStatus?.Text === 'Initiated') {

        oGbThis.isPaused = false;

        if (!oGbThis.isClockRunning) {
          oGbThis.isClockRunning = true;

          oGbThis.timerInterval = setInterval(() => {
            if (!oGbThis.isPaused) {
              oGbThis.elapsedSeconds++;
              oGbThis.updateClockDisplay();
            }
          }, 1000);
        }
      }
      // ================================
      // ⏸ PAUSED → stay frozen
      // ================================
      else if (head.OperationalStatus?.Text === 'Paused-Inprogress') {

        oGbThis.isPaused = true;
        oGbThis.isClockRunning = false;

        if (oGbThis.timerInterval) {
          clearInterval(oGbThis.timerInterval);
          oGbThis.timerInterval = null;
        }
      }
    }
  }


  saveJobCardStartTime() {

    const payload = {
      JobCardRowId: oGbThis.oDataEntity.JobCardHead.RowId,
      StartTime: oGbThis.oDataEntity.JobCardHead.StartTime
    };


  }


  pad(val: number): string {
    return val < 10 ? '0' + val : val.toString();
  }

  ngOnDestroy() {
    if (this.timerInterval) {
      clearInterval(this.timerInterval);
      this.timerInterval = null;
    }
  }

  openTaskMaster() {
    oGbThis.isPartyModal = true;

    const dialogConfig = new MatDialogConfig();
    dialogConfig.width = '70vw';
    dialogConfig.panelClass = 'custom-dialog-container';

    dialogConfig.data = {
      oJobCardDetailsEmptyRecord: oGbThis.oJobCardDetailsEmptyRecord,
      sJobCardDetailsEmptyRecord: oGbThis.sJobCardDetailsEmptyRecord,
      oAppDataLists: oGbThis.oAppDataLists,
      oServiceSubJobEmptyRecord: oGbThis.oServiceSubJobEmptyRecord,
      fieldToUpdate: 'JobCard'
    };

    const dialogRef = this.dialog.open(TaskmasterentryComponent, dialogConfig);

    dialogRef.afterClosed().subscribe(result => {
      console.log('The Party Entry Short dialog was closed', result);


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

    // 🔹 Validation
    const invalidField = oGbThis.ValidationsForDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `${invalidField}.`,
        'detail'
      );
      return;
    }

    // // 🔹 Info message
    // if (sGbEntityRowId === '-1' && oGbThis.oDataEntity.JobCardHead.RowId <= 0) {
    //   ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Save', 'detail');
    // } else {
    //   ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Update', 'detail');
    // }

    // 🔹 Prepare ServiceSubJobs (IMPORTANT)
    oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = JSON.stringify(
      (oGbThis.ServiceSubJobsList || []).filter(x =>
        oGbThis.selectedServiceSubJobs?.includes(x.Code)
      )
    );

    // 🔹 Find existing record
    const existingIndex = oGbThis.oDataEntity.JobCardDetails.findIndex(
      record => record.RowId === oGbThis.oJobCardDetailsEmptyRecord.RowId
    );

    if (existingIndex === -1) {

      // 🟢 ADD MODE
      const newRecord = {
        ...oGbThis.oJobCardDetailsEmptyRecord,
        RowId:
          oGbThis.oJobCardDetailsEmptyRecord.RowId ||
          oGbThis.oDataEntity.JobCardDetails.length + 1
      };

      // ✅ IMPORTANT: new array reference for Angular
      oGbThis.oDataEntity.JobCardDetails = [
        ...oGbThis.oDataEntity.JobCardDetails,
        newRecord
      ];

    } else {

      // 🟡 UPDATE MODE
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(
        oGbThis.oJobCardDetailsEmptyRecord
      );

      oGbThis.oDataEntity.JobCardDetails[existingIndex] = {
        ...oGbThis.oJobCardDetailsEmptyRecord
      };
    }

    // 🔹 Reset multi-select & form controls
    oGbThis.selectedJobSubType = [];
    oGbThis.selectedServiceSubJobs = [];
    oGbThis.jobSubTypes = { Code: '', Text: '' };
    oGbThis.serviceSubJobs = { Code: '', Text: '' };

    // 🔹 Reset detail object
    oGbThis.oJobCardDetailsEmptyRecord = JSON.parse(
      JSON.stringify(oGbThis.sJobCardDetailsEmptyRecord)
    );

    oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = '';
    oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
    oGbThis.oJobCardDetailsEmptyRecord.Remarks = '';
    oGbThis.oJobCardDetailsEmptyRecord.IsBillable = false;

    oGbThis.isEditMode = false;
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oJobCardDetailsEmptyRecord, 'ServiceJobType', 'ServiceJobType');
    oGbThis.oDataEntity.JobCardHead.LabourCharges = oGbThis.calculateTotalLabourCharges();
    oGbThis.oDataEntity.JobCardHead.TotalCharges = oGbThis.calculateTotalCharges();

  }
  getServiceTypeOptions() {
    if (!oGbThis.oDataEntity?.JobCardDetails?.length) {
      return [];
    }

    const list = oGbThis.oDataEntity.JobCardDetails
      .filter(d => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d))
      .map(d => d.ServiceJobType)
      .filter(st => st && st.Code && st.Text);

    // Remove duplicates by Code
    const unique = new Map();
    list.forEach(item => unique.set(item.Code, item));

    return Array.from(unique.values());
  }


  calculateTotalLabourCharges(): number {
    if (!oGbThis.oDataEntity?.JobCardDetails?.length) {
      return 0;
    }

    return oGbThis.oDataEntity.JobCardDetails
      .filter(d => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d))
      .reduce((sum, item) => {
        return sum + (Number(item.LabourCharge) || 0);
      }, 0);
  }


  onClickAddPartItems() {


    const defaultPARTS_REQUIRED = oGbThis.oAppDataLists.PARTS_REQUIRED.find(option => option.Text === 'Initiated');

    if (defaultPARTS_REQUIRED) {
      oGbThis.oRequisionDetailEmptyRecord.ReqDetailStatus.Code = defaultPARTS_REQUIRED?.Code;
      oGbThis.oRequisionDetailEmptyRecord.ReqDetailStatus.Text = defaultPARTS_REQUIRED?.Text;
    }
    // ================================
    // ✅ Calculate Amount before save
    // ================================
    oGbThis.recalculateAmount();
    const invalidField = oGbThis.ValidationsForAddPartDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `${invalidField}.`, 'partdetail');
      return;
    }
    else {
      //   if (sGbEntityRowId == '-1' && oGbThis.oDataEntity.JobCardHead.RowId <= 0) {
      //     ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Save', 'partdetail');

      //   }
      //   else {
      //     ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Update', 'partdetail');

      //   }

      const existingIndex = oGbThis.oDataEntity.RequisitionDetails.findIndex(
        (record) => record.RowId === oGbThis.oRequisionDetailEmptyRecord.RowId
      );

      // Assign index as RowId if RowId is not present
      if (existingIndex === -1) {
        const newRecord = { ...oGbThis.oRequisionDetailEmptyRecord };
        newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.RequisitionDetails.length + 1;
        if (sGbEntityRowId !== '-1' && oGbThis.oDataEntity.JobCardHead.RowId !== 0) {
          // Update parent row reference
          newRecord.JobCardRowId = oGbThis.oDataEntity.JobCardHead.RowId;
          newRecord.ParentRowId = oGbThis.oDataEntity.Requisition.RowId;
        }
        //newRecord.CreatedDate = new Date().toISOString(); // Set current date and time
        console.log('newRecord', newRecord);
        newRecord.AttachmentId = oGbThis.oRequisionDetailEmptyRecord.AttachmentId;
        oGbThis.oDataEntity.RequisitionDetails.push(newRecord);
        console.log('oGbThis.oDataEntity.RequisitionDetails', oGbThis.oDataEntity.RequisitionDetails);

      } else {
        // Update the existing record
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oRequisionDetailEmptyRecord)
        oGbThis.oDataEntity.RequisitionDetails[existingIndex] = { ...oGbThis.oRequisionDetailEmptyRecord };
        console.log('Record updated', oGbThis.oDataEntity.RequisitionDetails[existingIndex]);
      }

      // ✅ Clear selected dropdown values after adding/updating

      // oGbThis.serviceSubJobs = { Code: '', Text: '' };

      oGbThis.ispartEditMode = false;
      //console.log(JSON.parse('sWorkOrderDetailEmptyRecord' ,oGbThis.sWorkOrderDetailEmptyRecord))
      oGbThis.oRequisionDetailEmptyRecord = JSON.parse(JSON.stringify(oGbThis.sRequisionDetailEmptyRecord));
      oGbThis.oRequisionDetailEmptyRecord.ReqDetailStatus = { Code: '-1', Text: '' };
      oGbThis.selectedPartImageFile = null;
      oGbThis.oRequisionDetailEmptyRecord.AttachmentId = null;
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oRequisionDetailEmptyRecord, 'PartNo', 'PartNo');
      oGbThis.oDataEntity.JobCardHead.PartsCharges = oGbThis.calculateTotalPartsCharges();
      this.oDataEntity.JobCardHead.TotalCharges = this.calculateTotalCharges();
    }
  }

  openImagePreview(img: any): void {
    if (!img) return;

    // Use Bytes
    let src = '';
    if (typeof img === 'string') {
      // Old code where ImagePaths was just string
      src = img;
    } else if (img.Bytes) {
      src = img.Bytes.startsWith('data:image')
        ? img.Bytes
        : `data:image/${img.FileType?.replace('.', '') || 'png'};base64,${img.Bytes}`;
    }

    if (!src) return;

    const win = window.open();
    if (!win) return;

    win.document.write(`
      <html>
        <head>
          <title>${img.FName || 'Image'}</title>
          <style>
            body { margin: 0; background: #000; display: flex; justify-content: center; align-items: center; }
            img { max-width: 100%; max-height: 100vh; }
          </style>
        </head>
        <body>
          <img src="${src}" />
        </body>
      </html>
    `);

    win.document.close();
  }


  calculateTotalPartsCharges(): number {
    if (!oGbThis.oDataEntity?.RequisitionDetails?.length) {
      return 0;
    }

    return oGbThis.oDataEntity.RequisitionDetails
      .filter(d => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(d))
      .reduce((sum, item) => {
        return sum + (Number(item.Amount) || 0);
      }, 0);
  }

  calculateTotalCharges(): number {
    const labour = Number(oGbThis.oDataEntity.JobCardHead.LabourCharges) || 0;
    const parts = Number(oGbThis.oDataEntity.JobCardHead.PartsCharges) || 0;
    const sro = Number(oGbThis.oDataEntity.JobCardHead.SROCharges) || 0;

    return labour + parts + sro;
  }

  ispartEditMode: boolean = false;

  PartEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.RequisitionDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oRequisionDetailEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      oGbThis.ispartEditMode = true;
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oRequisionDetailEmptyRecord)) {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oRequisionDetailEmptyRecord, 'PartNo', 'PartNo');
        sLoadMsg = "Please enter PartNo";
        ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      }
      else {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oRequisionDetailEmptyRecord, 'PartNo', 'PartNo');
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }

  }

  // PartEditRecord(RowId: number) {
  //   let sLoadMsg = '';

  //   const recordToEdit = oGbThis.oDataEntity.RequisitionDetails.find(
  //     (record, index) => record.RowId === RowId || index === RowId
  //   );

  //   if (!recordToEdit) {
  //     console.error('Record not found with RowId:', RowId);
  //     return;
  //   }

  //   oGbThis.oRequisionDetailEmptyRecord = { ...recordToEdit };
  //   oGbThis.ispartEditMode = true;

  //   if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oRequisionDetailEmptyRecord)) {
  //     sLoadMsg = 'Please enter PartNo';
  //   } else {
  //     oGbThis.oComboDialogService.autoPopulateComboTexts(
  //       oGbThis.oRequisionDetailEmptyRecord,
  //       'PartNo',
  //       'PartNo'
  //     );
  //     sLoadMsg = 'Selected record is open, data can be modified';
  //   }

  //   ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
  // }

  isEditMode: boolean = false;
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.JobCardDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );
    // 🔹 Enable edit mode
    this.isEditMode = true;

    if (recordToEdit) {
      //oGbThis.oJobCardDetailsEmptyRecord = { ...recordToEdit };
      oGbThis.oJobCardDetailsEmptyRecord = JSON.parse(JSON.stringify(recordToEdit));
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oJobCardDetailsEmptyRecord)) {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oJobCardDetailsEmptyRecord, 'ServiceJobType', 'ServiceJobType');
        sLoadMsg = "Please enter details";
        ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
      }
      else {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oJobCardDetailsEmptyRecord, 'ServiceJobType', 'ServiceJobType');
      }
      // 🟢 Deserialize ServiceSubJobs JSON
      if (oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs) {
        try {
          const parsedSubJobs = JSON.parse(oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs);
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


      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oJobCardDetailsEmptyRecord)) {
        // sLoadMsg = "Please enter Service SubJobType details";
        //  ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
      }
      else {
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oJobCardDetailsEmptyRecord, 'ServiceSubJobType', 'ServiceSubJobType');
        sLoadMsg = "Selected record is open, data can be modified ";
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }

  }

  // isCompleted = false;

  // completeJob() {
  //   if (this.isCompleted) {

  //     const defaultJobCard_OPSSTATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(option => option.Text === 'Complete');
  //     if (defaultJobCard_OPSSTATUS) {
  //       oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code = defaultJobCard_OPSSTATUS.Code;
  //       oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text = defaultJobCard_OPSSTATUS.Text;
  //     }
  //     return;
  //   }

  //   // change status only on click
  //   this.oDataEntity.JobCardHead.Status = 'Completed';
  //   this.isCompleted = true;

  // }

  onWaitingForPartChange(event: any): void {
    const isChecked = event.target.checked;

    if (isChecked) {
      // Waiting For Part
      const defaultJobCard_OPSSTATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(option => option.Text === 'Waiting For Part');
      if (defaultJobCard_OPSSTATUS) {
        oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code = defaultJobCard_OPSSTATUS.Code;
        oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text = defaultJobCard_OPSSTATUS.Text;
      }
      oGbThis.oDataEntity.JobCardHead.IsWaitingForPart = 1;
      // Optional: capture datetime
      oGbThis.oDataEntity.JobCardHead.WaitingForPartDateTime = new Date();

    }
    else {
      // Back to Initiated
      const defaultJobCard_OPSSTATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(option => option.Text === 'Initiated');
      if (defaultJobCard_OPSSTATUS) {
        oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code = defaultJobCard_OPSSTATUS.Code;
        oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text = defaultJobCard_OPSSTATUS.Text;
      }
      oGbThis.oDataEntity.JobCardHead.IsWaitingForPart = null;
      this.oDataEntity.JobCardHead.WaitingForPartDateTime = null;
    }
  }


  clearSelectedImages(input?: any) {
    oGbThis.selectedPartImageFiles = [];

    if (oGbThis.fileInput) {
      oGbThis.fileInput.nativeElement.value = '';
    }
  }

  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oJobCardDetailsEmptyRecord)) {
      sLoadMsg = "Please enter part details";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
    }
    oGbThis.oJobCardDetailsEmptyRecord = [];
    oGbThis.oJobCardDetailsEmptyRecord = JSON.parse(JSON.stringify(oGbThis.oJobCardDetailsEmptyRecord));
    oGbThis.oJobCardDetailsEmptyRecord.JobType = { Code: '-1', Text: '' };
    oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
    oGbThis.oJobCardDetailsEmptyRecord.ServiceRepaireResonType = { Code: '-1', Text: '' };
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.JobCardDetails);

  }
  deletepartdetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.RequisitionDetails);

  }


  /* 
  *** Section 2 - All combo and dialogs on page to be setup  ***     
*/

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.JobCardHead)) {
      sLoadMsg = "Please enter data to create new entry";
    } else {
      sLoadMsg = "Selected service  entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVehiclesForJobCard':
        // oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Code;
        break;
      case 'SelectFromLocation':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
      case 'SelectAssignedTechnician':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
      case 'SelectDriverNameForJobCard':
        //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        break;
      case 'SelectTrailerNo':
        //oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.lrHead.Customer.Code;
        break;
      case 'SelectCustomerName':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;
      case 'SelectCurrency':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        break;

      case 'SelectPartsForJobCard':
        //  oSearchDataSpec.CustomSearchParms['@sUserSearchText'] = '%';
        // oSearchDataSpec.CustomSearchParms['@sUmbrellaSearchText'] = '%%';
        break;
      case 'ServiceJobType':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oJobCardDetailsEmptyRecord.JobType.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        break;
      case 'selectedServiceSubJobs':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExistingServiceSubJobCodes();
        break;
      case 'ServiceJobTypes':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oJobCardDetailsEmptyRecord.JobType.Code;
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

      case 'SelectVehiclesForJobCard':
        oGbThis.oDataEntity.JobCardHead.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.JobCardHead.VehicleNo.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.JobCardHead.VehicleType.Code = aSelectedRecords[0].VehicleType_Code;
        oGbThis.oDataEntity.JobCardHead.VehicleType.Text = aSelectedRecords[0].VehicleType_Text;
        oGbThis.oDataEntity.JobCardHead.VehicleModel.Code = aSelectedRecords[0].VehicleModel_Code;
        oGbThis.oDataEntity.JobCardHead.VehicleModel.Text = aSelectedRecords[0].VehicleModel_Text;
        oGbThis.oDataEntity.JobCardHead.TrailerNo.Text = aSelectedRecords[0].TrailerNo_Text;
        oGbThis.oDataEntity.JobCardHead.TrailerNo.Code = aSelectedRecords[0].TrailerNo_Code;

        oGbThis.oDataEntity.JobCardHead.Customer.Code = aSelectedRecords[0].Customer_Code;
        oGbThis.oDataEntity.JobCardHead.Customer.Text = aSelectedRecords[0].Customer_Text;

        // oGbThis.oDataEntity.Requisition.VehicleNo.Code = aSelectedRecords[0].Code;
        // oGbThis.oDataEntity.Requisition.VehicleNo.Text = aSelectedRecords[0].Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.oDataEntity.JobCardHead,
          'TrailerNo,Customer',
          'TrailerNo,Customer'
        );
        sComboTargetId = 'VehicleNoJob';
        break;
      case 'SelectTrailerNo':
        oGbThis.oDataEntity.JobCardHead.TrailerNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.JobCardHead.TrailerNo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TrailerNo';
        break;
      case 'SelectFromLocation':
        oGbThis.oDataEntity.JobCardHead.WorkLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.JobCardHead.WorkLocation.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'WorkLocation';
        break;
      case 'SelectAssignedTechnician':
        oGbThis.oDataEntity.JobCardHead.AssignedTo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.JobCardHead.AssignedTo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AssignedTo';
        break;

      case 'SelectPriority':
        oGbThis.oDataEntity.JobCardHead.Priority = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'Priority';
        break;
      case 'SelectDriverNameForJobCard':
        oGbThis.oDataEntity.JobCardHead.DriverName = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'DriverName';
        break;
      case 'SelectCustomerName':
        oGbThis.oDataEntity.JobCardHead.Customer = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'Customer';
        break;
      case 'SelectCurrency':
        oGbThis.oDataEntity.JobCardHead.Currency.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.JobCardHead.Currency.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Currency';
        break;

      case 'SelectPartsForJobCard':
        oGbThis.oRequisionDetailEmptyRecord.PartNo.Code = aSelectedRecords[0].Code;
        //oGbThis.oRequisionDetailEmptyRecord.PartNo.Text = aSelectedRecords[0].Text;
        oGbThis.oRequisionDetailEmptyRecord.PartNo.Text = aSelectedRecords[0].Text;
        oGbThis.oRequisionDetailEmptyRecord.ItemDescription = aSelectedRecords[0].part_name;
        oGbThis.oRequisionDetailEmptyRecord.Rate = aSelectedRecords[0].rate;
        //  oGbThis.oRequisionDetailEmptyRecord.Quantity = aSelectedRecords[0].quantity;
        oGbThis.oRequisionDetailEmptyRecord.AvailableQty = aSelectedRecords[0].quantity;
        oGbThis.oRequisionDetailEmptyRecord.ItemNature.Code = aSelectedRecords[0].ITEM_NATURE_Code;
        oGbThis.oRequisionDetailEmptyRecord.UnitId.Code = aSelectedRecords[0].UnitCode;
        oGbThis.oRequisionDetailEmptyRecord.UnitId.Text = aSelectedRecords[0].UnitText;
        sComboTargetId = 'PartNo';
        break;

      case 'SelectServiceJobTypes': {
        oGbThis.oDataEntity.JobCardHead.ServiceJobTypes.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.JobCardHead.ServiceJobTypes.Text = aSelectedRecords[0].Text;
        oGbThis.serviceSubJobs = { Code: "-1", Text: "" };
        sComboTargetId = 'ServiceJobTypes';
        break;
      }
      case 'SelectServiceJobType': {
        oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Code = aSelectedRecords[0].Code;
        oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Text = aSelectedRecords[0].Text;
        oGbThis.oJobCardDetailsEmptyRecord.Hours = aSelectedRecords[0].Hours_Text;
        oGbThis.oJobCardDetailsEmptyRecord.LabourCharge = aSelectedRecords[0].Cost_Text;
        // FORCE CLEAR PREVIOUS SUB JOBS
        oGbThis.selectedServiceSubJobs = ["-1"];

        oGbThis.ServiceSubJobsList = [
          { Code: "-1", Text: "Please Select" }
        ];

        oGbThis.serviceSubJobs = { Code: "-1", Text: "" };

        oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = '';

        sComboTargetId = 'ServiceJobType';

        //  CALL SUB-TYPE HERE
        // oGbThis.loadServiceJobSubType(aSelectedRecords[0].Code);
        //console.log(oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType);
        sComboTargetId = 'ServiceJobType';
        break;
      }

      case 'selectedServiceSubJobs': {

        //  AUTO-SELECT if only one sub job
        // if (aSelectedRecords?.length === 1) {

        //   const record = aSelectedRecords[0];

        //   oGbThis.selectedServiceSubJobs = [record.Code];
        //   oGbThis.ServiceSubJobsList = [record];

        //   oGbThis.serviceSubJobs.Code = record.Code;
        //   oGbThis.serviceSubJobs.Text = record.Text;

        //   oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = JSON.stringify([record]);

        //   sComboTargetId = 'ServiceSubJobs';
        //   break;
        // }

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
        oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = JSON.stringify(
          (oGbThis.ServiceSubJobsList || []).filter(x => oGbThis.selectedServiceSubJobs?.includes(x.Code))
        );
        console.log(oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs);
        sComboTargetId = 'ServiceSubJobs';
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
        oGbThis.oDataEntity.JobCardHead.WorkLocation = oEmptyFk;
        sFieldName = 'WorkLocation';
        break;
      case 'SelectAssignedTechnician':
        oGbThis.oDataEntity.JobCardHead.AssignedTo = oEmptyFk;
        sFieldName = 'AssignedTo';
        break;

      case 'SelectDriverNameForJobCard':
        oGbThis.oDataEntity.JobCardHead.DriverName = oEmptyFk;
        sFieldName = 'DriverName';
        break;
      case 'SelectTrailerNo':
        oGbThis.oDataEntity.JobCardHead.TrailerNo = oEmptyFk;
        sFieldName = 'TrailerNo';
        break;
      case 'SelectCurrency':
        oGbThis.oDataEntity.JobCardHead.Currency = oEmptyFk;
        sFieldName = 'Currency';
        break;
      case 'SelectCustomerName':
        oGbThis.oDataEntity.JobCardHead.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;
      case 'SelectVehiclesForJobCard':
        oGbThis.oDataEntity.JobCardHead.VehicleNo = oEmptyFk;
        // oGbThis.oDataEntity.Requisition.VehicleNo = oEmptyFk;
        oGbThis.oDataEntity.JobCardHead.VehicleType = oEmptyFk;
        oGbThis.oDataEntity.JobCardHead.VehicleModel = oEmptyFk;
        oGbThis.oDataEntity.JobCardHead.Customer = oEmptyFk;
        oGbThis.oDataEntity.JobCardHead.TrailerNo = oEmptyFk;
        sFieldName = 'VehicleNoJob';
        break;
      case 'SelectPartsForJobCard':
        oGbThis.oRequisionDetailEmptyRecord.PartNo = oEmptyFk;
        oGbThis.oRequisionDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'PartNo';
        break;

      case 'SelectServiceJobType':
        oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType = '';
        sFieldName = 'ServiceJobType';
        break;
      case 'selectedServiceSubJobs':
        oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = '';
        sFieldName = 'ServiceSubJobs';
        break;


      default:
    }


    return oPageFkFieldsKeys;
  }
  getExistingServiceSubJobCodes(): string {
    if (!oGbThis.ServiceSubJobsList || oGbThis.ServiceSubJobsList.length === 0) {
      return '';
    }

    return oGbThis.ServiceSubJobsList
      .map(x => x.Code)
      .join(',');
  }
  /* Section 6 - Complex and critical business logic methods in type script in closure pattern */
  ManageDataActions = {
    getExistingRowIds: function (): string {
      let aJobCardDetailsRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs),
        aRetValue: string[] = [];
      aJobCardDetailsRecords.forEach(ocardRow => {
        aRetValue.push(ocardRow.ServiceSubJobs.Code);
      });

      return aRetValue.join();
    }
  }
  // loadServiceJobSubType(serviceJobTypeCode: any) {
  //   if (!serviceJobTypeCode) return;
  //   const sGbComponentId = 'LGT_TOOLS';
  //   let sContext = 'executesp',
  //     oInputParms: any = {

  //       "sUmbrellaSearchText": serviceJobTypeCode,
  //       "nBranchRowId": oGbThis.oLogisticSessionData.LoginBranch.Code,
  //     },
  //     oDataInPackets: any = {
  //       "ProcedureName": "lgt_sp_SelectServiceSubJobType",
  //       "Parms": JSON.stringify(oInputParms),
  //       "SendSessionData": "False"
  //     };
  //   console.log('oInputParms:', oInputParms);
  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
  //     (oApiResponse: any) => {
  //       console.log('API Response:', oApiResponse);
  //       if (oApiResponse) {
  //         console.log('DataOutPackets:', oApiResponse.oDataOutPackets);

  //         oGbThis.SubJobresult = oApiResponse.oDataOutPackets.Result1;

  //         console.log("result", oGbThis.SubJobresult)


  //       } else {
  //         console.error('No API response received');
  //       }
  //     }
  //   );
  // };

  ValidateType() {


    if (oGbThis.oJobCardDetailsEmptyRecord?.ServiceJobType?.Code == '-1') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select Service Type first!.`,
        'detail'
      );
      return;
    }


  }


  validateServiceType() {
    if (this.oJobCardDetailsEmptyRecord?.ServiceJobType?.Code == '-1') {
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select Service Type first!.`, 'detail');
    }
  }
  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null;
    const serviceHead = oGbThis.oDataEntity?.JobCardHead;

    const isEditMode = serviceHead?.RowId > -1;
    const isNewMode = serviceHead?.RowId === -1;

    return lRetValue;
  }

  onClickGoToJobCard(sEntityRowId: any) {

    let sRoutePath: string = "jobcardentry";

    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }
  isSubmitting: boolean = false;
  onSubmitJobCardForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    //  oGbThis.oDataEntity.JobCardHead.LabourCharges = oGbThis.oLogisticSessionData.LoginUser.Code;
    //  oGbThis.oDataEntity.JobCardHead.PartsCharges = oGbThis.oLogisticSessionData.LoginUser.Text;
    // oGbThis.oDataEntity.JobCardHead.TotalCharges = oGbThis.oLogisticSessionData.LoginUser.Text;
    oGbThis.oDataEntity.JobCardHead.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.JobCardHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.JobCardHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;

    oGbThis.oDataEntity.Requisition.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.Requisition.CreatedByUser.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
    oGbThis.oDataEntity.Requisition.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;


    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';

    //console.log('save JobCardHeadReminders', oGbThis.oDataEntity.JobCardHeadReminders);

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }

    const detailInvalid = oGbThis.validateJobCardDetailsOnSave();
    if (detailInvalid) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `Please select ${detailInvalid}.`,
        'head'
      );
      return;
    }
    // const partdetailInvalid = oGbThis.validatePartDetailsOnSave();
    // if (partdetailInvalid) {
    //   oGbThis.isSubmitting = false;
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     `Please select ${partdetailInvalid}.`,
    //     'head'
    //   );
    //   return;
    // }
    oGbThis.SaveUploadImages(oGbThis.oDataEntity.RequisitionDetails);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.IsJobcardComplite = true;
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
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/jobcardentry";
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                // oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                //   oGbThis.oRouter.navigate(
                //     [sRoutePath], {
                //     queryParams: {
                //       EntityRowId: sGbEntityRowId,
                //       LegacySessionId: sGbLegacySessionId
                //     }, queryParamsHandling: null
                //   }
                //   );
                // });
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                oGbThis.onClickGoToNewEntry('-1');
              }
              else {
                // oGbThis.oActivatedRoute.queryParams.subscribe(params => {
                //   // ✅overriding / update the parameter correctly
                //   //let updatedQueryParams = {...params, EntityRowId: sGbEntityRowId };// Update the EntityRowId dynamically               
                //   let updatedQueryParams = { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }; // Overwrite with new EntityRowId
                //   oGbThis.oRouter.navigate([sRoutePath], { queryParams: updatedQueryParams, queryParamsHandling: null }); //  "merge"  (for merging) 
                // });
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                oGbThis.onClickGoToNewEntry(updatedrowid);
                oGbThis.oDataEntity.JobCardHead.UpduserIP = oGbThis.oLocalIP;
                oGbThis.oDataEntity.JobCardHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.JobCardHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.JobCardHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.JobCardHead.UpdatedDate);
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
  onClickGoToNewEntry(sEntityRowId: any) {

    let sRoutePath: string = "jobcardentry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }

  validateForm(): string | null {

    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.JobCardHead?.VehicleNo?.Text, codeValue: oGbThis.oDataEntity?.JobCardHead?.VehicleNo?.Code, name: 'VehicleNoJob' },
      //{ textValue: oGbThis.oDataEntity?.JobCardHead?.TrailerNo?.Text, codeValue: oGbThis.oDataEntity?.JobCardHead?.TrailerNo?.Code, name: 'TrailerNo' },
      // { textValue: oGbThis.oDataEntity?.JobCardHead?.DriverName?.Text, codeValue: oGbThis.oDataEntity?.JobCardHead?.DriverName?.Code, name: 'DriverName' },
      { textValue: oGbThis.oDataEntity?.JobCardHead?.Customer?.Text, codeValue: oGbThis.oDataEntity?.JobCardHead?.Customer?.Code, name: 'Customer' }
    ];

    // 🔹 Common required field validation
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      if (!textValue || textValue.trim() === '' || textValue === 'Please select') {
        return name;
      }

      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === '-1')) {
        return name;
      }
    }


    if (oGbThis.oDataEntity.JobCardHead.Odometer !== null && oGbThis.oDataEntity.JobCardHead.Odometer === 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Odometer is required.',
        'head'
      );
      return 'Odometer';
    }
    // =================================================
    // 🔴 Entry DateTime – COMPULSORY VALIDATION
    // =================================================
    const entryDate = oGbThis.oDataEntity?.JobCardHead?.EntryDateTime;
    const SelectedestDate = oGbThis.oDataEntity?.JobCardHead?.EstimatedDateTime;
    if (!entryDate || entryDate.toString().trim() === '') {
      // ManageMsgPanel.showScreenMessage(
      //   MsgType.Error,
      //   'Entry DateTime is required.',
      //   'head'
      // );
      return 'EntryDateTime';
    }

    const selectedEntryDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(entryDate);

    if (!selectedEntryDateTime || isNaN(new Date(selectedEntryDateTime).getTime())) {
      // ManageMsgPanel.showScreenMessage(
      //   MsgType.Error,
      //   'Invalid Entry DateTime.',
      //   'head'
      // );
      return ',Invalid Entry DateTime.';
    }

    // 🔹 Past date validation (only for new record)
    if (sGbEntityRowId === '-1' && selectedEntryDateTime < oGbThis.SelectedestDate) {
      // ManageMsgPanel.showScreenMessage(
      //   MsgType.Error,
      //   ',Entry DateTime must be greater than or equal to the current date and time.',
      //   'head'
      // );

      oGbThis.oDataEntity.JobCardHead.EntryDateTime = '';
      // const inputElement = document.getElementById('EntryDateTime') as HTMLInputElement;
      // if (inputElement) {
      //   inputElement.value = '';
      // }

      return ',Entry DateTime must be greater than or equal to the current date and time.';
    }


    // =================================================
    // 🔴 Estimated DateTime – COMPULSORY VALIDATION
    // =================================================
    const estDate = oGbThis.oDataEntity?.JobCardHead?.EstimatedDateTime;

    if (!estDate || estDate.toString().trim() === '') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Estimated DateTime is required.',
        'head'
      );
      return 'EstimatedDateTime';
    }

    const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(estDate);

    if (!selectedDateTime || isNaN(new Date(selectedDateTime).getTime())) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Invalid Estimated DateTime.',
        'head'
      );
      return 'EstimatedDateTime';
    }
    const selected = new Date(selectedDateTime);
    const current = new Date(oGbThis.Currentdatetime);

    // Remove time part
    selected.setHours(0, 0, 0, 0);
    current.setHours(0, 0, 0, 0);
    // 🔹 Past date validation (only for new record)
    if (sGbEntityRowId === '-1' && selected < current) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Estimated DateTime must be greater than or equal to the current date and time.',
        'head'
      );

      oGbThis.oDataEntity.JobCardHead.EstimatedDateTime = '';
      const inputElement = document.getElementById('EstimatedDateTime') as HTMLInputElement;
      if (inputElement) {
        inputElement.value = '';
      }

      return 'EstimatedDateTime';
    }

    // =================================================
    // 🔴 EntryDateTime <= EstimatedDateTime VALIDATION
    // =================================================
    const entryDT = new Date(oGbThis.oDataEntity?.JobCardHead?.EntryDateTime);
    const estDT =
      oGbThis.oDataEntity?.JobCardHead?.EstimatedDateTime
        ? new Date(
          oGbThis.oRafaiOrmWrapper.formatInputDateTime(
            oGbThis.oDataEntity.JobCardHead.EstimatedDateTime
          )
        )
        : null;

    if (estDT && entryDT > estDT) {
      // ManageMsgPanel.showScreenMessage(
      //   MsgType.Error,
      //   'Entry DateTime cannot be greater than Estimated DateTime.',
      //   'head'
      // );

      oGbThis.oDataEntity.JobCardHead.EntryDateTime = '';

      return ',Entry DateTime cannot be greater than Estimated DateTime.';
    }

    return null; // ✅ All validations passed
  }

  validateJobCardDetailsOnSave(): string | null {

    const details = this.oDataEntity?.JobCardDetails || [];

    // ✅ consider only non-deleted rows
    const activeRows = details.filter(
      d => d?.DataState?.DBAction !== 3
    );

    if (activeRows.length === 0) {
      return 'At least one Job Card Detail';
    }

    for (let i = 0; i < activeRows.length; i++) {

      const row = activeRows[i];

      if (!row?.ServiceJobType?.Code || row.ServiceJobType.Code <= 0) {
        return `Service Type (Row ${i + 1})`;
      }

      if (!row?.ServiceSubJobs || row.ServiceSubJobs.length === 0) {
        return `Service Sub Job (Row ${i + 1})`;
      }
    }

    return null;
  }

  validatePartDetailsOnSave(): string | null {

    const details = this.oDataEntity?.RequisitionDetails || [];

    // ✅ consider only non-deleted rows
    const activeRows = details.filter(
      d => d?.DataState?.DBAction !== 3
    );

    if (activeRows.length === 0) {
      return 'At least one Part Detail';
    }

    for (let i = 0; i < activeRows.length; i++) {

      const row = activeRows[i];

      if (!row?.PartNo?.Code || row.PartNo.Code <= 0) {
        return `Part No (Row ${i + 1})`;
      }
      // 🔴 Req Qty mandatory (> 0)
      const reqQty = Number(row.Quantity);
      if (!reqQty || reqQty <= 0) {
        return `Req Qty (Row ${i + 1})`;
      }
    }

    return null;
  }

  ValidationsForDetails(): string | null {
    const requiredFields = [
      //{ textValue: oGbThis.oWorkOrderDetailsEmptyRecord?.JobType?.Text, codeValue: oGbThis.oWorkOrderDetailsEmptyRecord?.JobType?.Code, name: 'Job Type' },
      { value: oGbThis.oJobCardDetailsEmptyRecord?.ServiceJobType, name: 'Service JobType' },

      // { textValue: oGbThis.oJobCardDetailsEmptyRecord?.ServiceJobType?.Text, codeValue: oGbThis.oJobCardDetailsEmptyRecord?.ServiceJobType?.Code, name: 'Service Job Type' },
      { value: oGbThis.oJobCardDetailsEmptyRecord?.ServiceSubJobs, name: 'Service Sub Jobs' },

    ];
    // const detailsList = this.oDataEntity?.JobCardDetails || [];
    let consolidatedMessage = '';
    // /* ===============================
    //      DUPLICATE SERVICE TYPE CHECK
    //      =============================== */

    // const isDuplicateServiceType = detailsList.some((d: any) =>
    //   d?.ServiceJobType?.Code === oGbThis.oJobCardDetailsEmptyRecord?.ServiceJobType?.Code &&
    //   d?.RowId !== oGbThis.oJobCardDetailsEmptyRecord?.RowId &&          // 👈 ignore same row (edit mode)
    //   d?.DataState?.DBAction !== 3           // 👈 ignore deleted rows
    // );

    // if (isDuplicateServiceType) {
    //   return 'This Service Job Type is already added. Please choose a different Service Job Type.';
    // }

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

  ValidationsForPartDetails(): string | null {
    const requiredFields = [
      { value: oGbThis.oRequisionDetailEmptyRecord?.PartNo, name: 'PartNo' },
      { value: oGbThis.oRequisionDetailEmptyRecord?.ItemDescription, name: 'Description' },
      { value: oGbThis.oRequisionDetailEmptyRecord?.Quantity, name: 'Quantity' },
      { value: oGbThis.oRequisionDetailEmptyRecord?.ReqDetailStatus?.Code, name: 'Status' },

      //{ textValue: oGbThis.oRequisionDetailEmptyRecord?.ReqDetailStatus?.Text, codeValue: oGbThis.oRequisionDetailEmptyRecord?.ReqDetailStatus?.Code, name: 'Status' },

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
  ValidationsForAddPartDetails(): string | null {
    const requiredFields = [
      { value: oGbThis.oRequisionDetailEmptyRecord?.PartNo.Text, name: 'PartNo' },
      { value: oGbThis.oRequisionDetailEmptyRecord?.Quantity, name: 'Req Qty' }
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
    // 2️⃣ Duplicate Part Validation
    const selectedPartCode = oGbThis.oRequisionDetailEmptyRecord?.PartNo?.Code;
    const currentRowId = oGbThis.oRequisionDetailEmptyRecord?.RowId;

    // 🔥 Show duplicate message ONLY when NOT in edit mode
    const isEditMode = !!currentRowId;

    if (!isEditMode) {
      const isDuplicate = oGbThis.oDataEntity.RequisitionDetails?.some(
        (x: any) =>
          x.PartNo?.Code === selectedPartCode &&
          x.DataState?.DBAction !== 3   // ignore deleted rows
      );

      if (isDuplicate) {
        return 'This part is already added. Please update the quantity instead.';
      }
    }
    return consolidatedMessage || null;
  }
  recalculateAmount(): void {

    const qty = Number(oGbThis.oRequisionDetailEmptyRecord.Quantity) || 0;
    const rate = Number(oGbThis.oRequisionDetailEmptyRecord.Rate) || 0;

    oGbThis.oRequisionDetailEmptyRecord.Amount =
      +(qty * rate).toFixed(2); // 2 decimal rounding
  }
  onRateQtyChange(item: any) {
    const qty = Number(item.Quantity) || 0;
    const rate = Number(item.Rate) || 0;
    item.Amount = +(qty * rate).toFixed(2);
    this.oDataEntity.JobCardHead.PartsCharges = this.calculateTotalPartsCharges();
    this.oDataEntity.JobCardHead.TotalCharges = this.calculateTotalCharges();
  }
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.JobCardHead);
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
          (option) => option.Code === oGbThis.oJobCardDetailsEmptyRecord.JobType.Code
        );
        if (JOB_TYPES) {
          oGbThis.oJobCardDetailsEmptyRecord.JobType.Text = JOB_TYPES.Text;
        }
        console.log('job types', oGbThis.oJobCardDetailsEmptyRecord.JobType.Code, oGbThis.oJobCardDetailsEmptyRecord.JobType.Text);
        break;
      case 'SERVICEJOB_TYPES':
        const SERVICEJOB_TYPES = oGbThis.oAppDataLists.JOB_TYPES.find(
          (option) => option.Code === oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Code
        );
        if (SERVICEJOB_TYPES) {
          oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Text = SERVICEJOB_TYPES.Text;
        }
        console.log('Service job types', oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Code, oGbThis.oJobCardDetailsEmptyRecord.ServiceJobType.Text);
        break;
      case 'PRIORITY_OPSSTATUS':
        const PRIORITY_OPSSTATUS = oGbThis.oAppDataLists.PRIORITY_OPSSTATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.JobCardHead?.Priority?.Code
        );
        if (PRIORITY_OPSSTATUS) {
          oGbThis.oDataEntity.JobCardHead.Priority.Text = PRIORITY_OPSSTATUS.Text;
        }
        break;

      case 'JOBCARD_OPSSTATUS':
        const JOBCARD_STATUS = oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(
          (option) =>
            option.Code === oGbThis.oDataEntity.JobCardHead.OperationalStatus?.Code
        );

        if (JOBCARD_STATUS) {
          oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text =
            JOBCARD_STATUS.Text;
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

  clearmultiselect(sControlId: string) {
    switch (sControlId) {

      case 'ServiceSubJobs':
        oGbThis.ServiceSubJobsList = [{ Code: "-1", Text: "Please Select" }];
        oGbThis.selectedServiceSubJobs = ["-1"];
        oGbThis.oJobCardDetailsEmptyRecord.ServiceSubJobs = '';
        break;
      default:
    }


  }

  iscompleteJob(): boolean {
    return oGbThis.oDataEntity?.JobCardHead?.OperationalStatus?.Text === 'Complete';
  }
  completeJob() {

    // 🔴 If already completed → only set operational status
    const head = oGbThis.oDataEntity?.JobCardHead;
    //const reqhead = oGbThis.oDataEntity?.Requisition;
    const prevJobStatus = { ...head.OperationalStatus };

    if (!head) return;

    // =================================================
    // 🔴 Already completed → do nothing
    // =================================================
    if (head.OperationalStatus?.Text === 'Complete') {
      return;
    }
    // 🔴 Waiting for Part → block
    if (head?.OperationalStatus?.Text === 'Waiting For Part') {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Job cannot be completed while status is "Waiting For Part".',
        'head'
      );
      return;
    }
    // =================================================
    // ✅ 1️⃣ JobCard HEAD validation
    // =================================================
    const headError = this.validateForm();
    if (headError) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `${headError} is required.`,
        'head'
      );
      return;
    }

    // =================================================
    // ✅ 2️⃣ JobCard DETAILS validation
    // =================================================
    const detailError = this.validateJobCardDetailsOnSave();
    if (detailError) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        `${detailError} is required.`,
        'details'
      );
      return;
    }

    // =================================================
    // ✅ 3️⃣ PART DETAILS validation (COMPULSORY)
    // =================================================
    // const partError = this.validatePartDetailsOnSave();
    // if (partError) {
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     `${partError} is required.`,
    //     'partdetails'
    //   );
    //   return;
    // }

    // =================================================
    // ✅ 4️⃣ OUT DATE validation (COMPULSORY)
    // =================================================
    if (!head?.OutDateTime) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Out DateTime is mandatory to complete job.',
        'head'
      );
      return;
    }
    // // =================================================
    // // ✅ 4️⃣ NextServiceDue validation (COMPULSORY)
    // // =================================================
    // if (!head?.NextServiceDue) {
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     'Next Service Due is mandatory to complete job.',
    //     'head'
    //   );
    //   return;
    // }
    // // =================================================
    // // ✅ 4️⃣ NextService DATE validation (COMPULSORY)
    // // =================================================
    // if (!head?.NextServiceDateTime) {
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     'Next Service Date is mandatory to complete job.',
    //     'head'
    //   );
    //   return;
    // }
    // =================================================
    // ✅ 5️⃣ Requisition must be Approved
    // =================================================
    // const reqHead = oGbThis.oDataEntity?.Requisition;

    // if (!reqHead || reqHead.ReqStatusId?.Text !== 'Approved') {
    //   ManageMsgPanel.showScreenMessage(
    //     MsgType.Error,
    //     'Requisition must be Approved before completing the job.',
    //     'head'
    //   );
    //   return;
    // }
    // =================================================
    // ✅ ALL VALIDATIONS PASSED → COMPLETE JOB
    // =================================================
    const defaultJobCard_OPSSTATUS =
      oGbThis.oAppDataLists.JOBCARD_OPSSTATUS.find(
        option => option.Text === 'Complete'
      );

    if (defaultJobCard_OPSSTATUS) {
      oGbThis.oDataEntity.JobCardHead.OperationalStatus.Code =
        defaultJobCard_OPSSTATUS.Code;
      oGbThis.oDataEntity.JobCardHead.OperationalStatus.Text =
        defaultJobCard_OPSSTATUS.Text;
    }
    oGbThis.isCompleted = true;
    const defaultReq_OPSSTATUS = oGbThis.oAppDataLists.REQUISION_STATUS.find(option => option.Text === 'Close');
    if (defaultReq_OPSSTATUS) {
      oGbThis.oDataEntity.Requisition.ReqStatusId.Code = defaultReq_OPSSTATUS.Code;
      oGbThis.oDataEntity.Requisition.ReqStatusId.Text = defaultReq_OPSSTATUS.Text;
    }
    oGbThis.onSubmitJobCardForm();
    if (!oGbThis.IsJobcardComplite) {
      head.OperationalStatus = { ...prevJobStatus };
    }
  }

  onClickGoToJobCardList(oEvent: any) {
    let sRoutePath: string = "jobcardlist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId },
      queryParamsHandling: null
    }
    );
  }


  getStatusClass(status: string | undefined): string {
    switch (status) {
      case 'Active-Inprogress':
        return 'status-inprogress';

      case 'Paused-Inprogress':
        return 'status-inprogress';

      case 'Waiting For Part':
        return 'status-waiting';

      case 'Complete':
        return 'status-complete';

      case 'Initiated':
      default:
        return 'status-initiated';
    }
  }

  isActionDisabledByStatus(row: any): boolean {
    const status = row?.ReqDetailStatus?.Text;
    //const parentRowId = this.oDataEntity?.Requisition?.ParentRowId;

    // 🔒 Child requisition → always disabled
    // if (parentRowId && parentRowId !== 0) {
    //   return true;
    // }

    // 🔒 Issued items in main requisition → disabled
    if (status === 'Issued' || status === 'Ordered') {
      return true;
    }

    // ✅ Otherwise allowed
    return false;
  }

  selectedPartImageFiles: File[] = [];

  // onPartImageSelected(event: any) {
  //   const files: FileList = event.target.files;
  //   if (!files || files.length === 0) return;

  //   this.selectedPartImageFiles = Array.from(files);
  //   oGbThis.oRequisionDetailEmptyRecord.ImagePaths = [];
  //   const attachmentId = UtilityService.getRandomRowId();
  //   oGbThis.oRequisionDetailEmptyRecord.AttachmentId = attachmentId;
  //   //const UploadCount = oGbThis.oDataEntity?.purchaseOrderHead?.UploadImgCount;
  //   Array.from(files).forEach((file: File, index) => {
  //     const reader = new FileReader();

  //     reader.onload = () => {
  //       const base64 = reader.result?.toString().split(',')[1]; // remove prefix
  //       const extension = file.name.split('.').pop() || '';

  //       const newName = `${attachmentId}_${index + 1}.${extension}`;
  //       oGbThis.oRequisionDetailEmptyRecord.ImagePaths.push({
  //         // FName: file.name,
  //         FName: newName,
  //         FileType: '.' + file.name.split('.').pop(),
  //         Bytes: base64,
  //         //DataState: { DBAction: 1 } // mark as new image
  //       });
  //     };

  //     reader.readAsDataURL(file);
  //   });
  // }

  // onPartImageSelected(event: any) {
  //   const files: FileList = event.target.files;
  //   if (!files || files.length === 0) return;

  //   this.selectedPartImageFiles = Array.from(files);
  //   oGbThis.oRequisionDetailEmptyRecord.SelectedPartImageFiles = [
  //     ...this.selectedPartImageFiles
  //   ];
  //   oGbThis.oRequisionDetailEmptyRecord.ImagePaths = [];

  //   Array.from(files).forEach((file: File, index) => {
  //     const reader = new FileReader();

  //     reader.onload = () => {
  //       const base64 = reader.result?.toString().split(',')[1]; // remove prefix
  //       oGbThis.oRequisionDetailEmptyRecord.ImagePaths.push({
  //         FName: file.name,
  //         FileType: '.' + file.name.split('.').pop(),
  //         Bytes: base64,
  //         DataState: { DBAction: 1 } // mark as new image
  //       });
  //     };

  //     reader.readAsDataURL(file);
  //   });
  // }

  onPartImageSelected(event: any): void {

    const files: File[] = Array.from(event.target.files || []);

    if (files.length === 0) {
      return;
    }

    // Generate AttachmentId only once for this part
    if (!this.oRequisionDetailEmptyRecord.AttachmentId) {
      this.oRequisionDetailEmptyRecord.AttachmentId = this.generateAttachmentId();
    }

    // Store selected files
    this.selectedPartImageFiles = files;
    oGbThis.selectedPartImageFile = files[0];
    this.oRequisionDetailEmptyRecord.SelectedPartImageFiles = [...files];

    // Clear old preview
    this.oRequisionDetailEmptyRecord.ImagePaths = [];

    files.forEach((file: File) => {

      const reader = new FileReader();

      reader.onload = () => {

        const base64 = reader.result?.toString().split(',')[1];

        this.oRequisionDetailEmptyRecord.ImagePaths.push({
          AttachmentId: this.oRequisionDetailEmptyRecord.AttachmentId,
          FName: file.name,
          FileType: '.' + file.name.split('.').pop(),
          Bytes: base64,
          DataState: {
            DBAction: 1,
            Valid: true,
            Filtered: false
          }
        });

      };

      reader.readAsDataURL(file);

    });

    console.log('Generated AttachmentId :', this.oRequisionDetailEmptyRecord.AttachmentId);
  }
  // async SaveUploadImages(RequisitionDetails: any[]): Promise<any[]> {

  //   if (!this.selectedPartImageFiles?.length || !RequisitionDetails?.length) {
  //     return [];
  //   }

  //   const uploadedImages: any[] = [];

  //   for (let rowIndex = 0; rowIndex < RequisitionDetails.length; rowIndex++) {

  //     const detail = RequisitionDetails[rowIndex];

  //     if (!detail?.PartNo?.Text) {
  //       continue;
  //     }

  //     const partNo = detail.PartNo.Text;

  //     // Rename files for this row
  //     const renamedFiles = this.selectedPartImageFiles.map((file, fileIndex) => {
  //       const ext = file.name.split('.').pop();
  //       //const newName = `${partNo}_${fileIndex + 1}.${ext}`;
  //       const newName = `${detail?.Attachmentid}_${fileIndex + 1}.${ext}`;
  //       return new File([file], newName, {
  //         type: file.type,
  //         lastModified: file.lastModified
  //       });
  //     });

  //     // Upload
  //     const result = await this.oRafaiMimetypeHandlar.uploadimg(
  //       renamedFiles,
  //       partNo
  //     );

  //     if (!result?.success) {
  //       throw new Error(`Upload failed for PartNo ${partNo}`);
  //     }

  //     // // Map uploaded files back to row
  //     // result.files?.forEach((file: any, index: number) => {
  //     //   uploadedImages.push({
  //     //     RequisitionDetailRowId: detail.RowId,
  //     //     PartNo: partNo,
  //     //     ImageName: file.fileName || `${partNo}_${index + 1}`,
  //     //     ImagePath: file.filePath,
  //     //     DBAction: 1
  //     //   });
  //     // });
  //   }

  //   return uploadedImages;
  // }


  async SaveUploadImages(RequisitionDetails: any[]): Promise<any[]> {

    if (!this.selectedPartImageFiles?.length || !RequisitionDetails?.length) {
      return [];
    }

    const uploadedImages: any[] = [];

    // for (let rowIndex = 0; rowIndex < RequisitionDetails.length; rowIndex++) {

    //   const detail = RequisitionDetails[rowIndex];

    //   if (!detail?.PartNo?.Text) {
    //     continue;
    //   }

    //   const partNo = detail.PartNo.Text;

    //   // Rename files for this row
    //   // const renamedFiles = this.selectedPartImageFiles.map((file, fileIndex) => {
    //   //   const ext = file.name.split('.').pop();
    //   //   const newName = `${partNo}_${fileIndex + 1}.${ext}`;

    //   //   return new File([file], newName, {
    //   //     type: file.type,
    //   //     lastModified: file.lastModified
    //   //   });
    //   // });

    //   const files = detail.SelectedPartImageFiles;

    //   if (!files?.length) {
    //     continue;
    //   }

    //   const renamedFiles = files.map((file: File, index: number) => {
    //     const ext = file.name.split('.').pop();

    //     return new File(
    //       [file],
    //       `${partNo}_${index + 1}.${ext}`,
    //       {
    //         type: file.type,
    //         lastModified: file.lastModified
    //       }
    //     );
    //   });

    //   // Upload
    //   const result = await this.oRafaiMimetypeHandlar.uploadimg(
    //     renamedFiles,
    //     partNo
    //   );

    //   if (!result?.success) {
    //     throw new Error(`Upload failed for PartNo ${partNo}`);
    //   }


    // }

    for (const detail of RequisitionDetails) {

      const files = detail.SelectedPartImageFiles;

      if (!files?.length) {
        continue;
      }

      const attachmentId = detail.AttachmentId;

      const renamedFiles = files.map((file: File, index: number) => {

        const ext = file.name.split('.').pop();

        return new File(
          [file],
          `${attachmentId}_${index + 1}.${ext}`,
          {
            type: file.type,
            lastModified: file.lastModified
          }
        );
      });

      const result = await this.oRafaiMimetypeHandlar.uploadimg(
        renamedFiles,
        attachmentId
      );

      if (!result.success) {
        throw new Error(`Upload failed for ${attachmentId}`);
      }
    }

    return uploadedImages;
  }

  private renameFilesWithPartNo(files: File[], partNo: string): File[] {
    return files.map((file, index) => {
      const extension = file.name.split('.').pop();
      const newFileName = `${partNo}_${index + 1}.${extension}`;

      return new File([file], newFileName, {
        type: file.type,
        lastModified: file.lastModified
      });
    });
  }
  showImages(rowData: any) {
    const docNumber = rowData?.['PartNo'];
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
      .then((result: any) => {
        if (!result.success) {
          console.log(result);
          // oGbThis.ReadFile(result.files);
          // Show error from service
          ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

      })
      .catch((error: any) => {
        console.error("Unexpected error in Getimg:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch  files", 'head');
      });
  }

  ReadFile(file: any) {
    const reader = new FileReader();

    reader.onload = () => {
      const base64Content = reader.result?.toString().split(',')[1]; // Extract Base64 content
      const fileData = {
        name: file.name,
        content: base64Content || '',
      };

      // this.attachedFiles.push(fileData); // Add the file to the array

    };

    reader.readAsDataURL(file); // Read the file as Base64
  }


  generateAttachmentId(): string {
    return 'ATT_' + Date.now() + '_' + Math.floor(Math.random() * 1000000);
  }

  // GoToAssetEntry(sEntityRowId: string) {
  //   let sCommonRoutePath: string = "AssetRepairEntry"

  //   oGbThis.oRouter.navigate([sCommonRoutePath], {
  //     queryParams:
  //     {
  //       // LegacySessionId: oGbThis.sGbLegacySessionId, 
  //       LegacySessionId: oGbThis.oLogisticSessionData.LegacySessionId,

  //       EntityRowId: sEntityRowId
  //     },
  //     queryParamsHandling: null
  //   }
  //   );
  // }

GoToAssetEntry(sEntityRowId: any) {

  console.log('========== ASSET REPAIR MODAL ==========');
  console.log('Clicked Asset Repair RowId:', sEntityRowId);
  console.log('Clicked Asset Repair Row:', 
    oGbThis.oDataEntity?.ServiceRepairOrders?.find(
      x => String(x.RowId) === String(sEntityRowId)
    )
  );

  if (!sEntityRowId || String(sEntityRowId) === '-1') {
    console.error('Invalid Asset Repair RowId:', sEntityRowId);
    return;
  }

  // Job Card Number
  oGbThis.jobNumber =
    oGbThis.oDataEntity?.JobCardHead?.JobNumber;

  // IMPORTANT: existing Asset Repair ID
  oGbThis.entityRowId = String(sEntityRowId);

  // Legacy Session
  oGbThis.legacySessionId =
    oGbThis.oLogisticSessionData?.LegacySessionId || sGbLegacySessionId;

  console.log('Modal EntityRowId:', oGbThis.entityRowId);
  console.log('Modal LegacySessionId:', oGbThis.legacySessionId);
  console.log('Job Number:', oGbThis.jobNumber);

  // Open modal
  oGbThis.showAssetRepairModal = true;
}

  GoToAssetEntry1(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "AssetRepairEntry";
    const currentRoute = this.oRouter.url;
    // Navigate to a temporary route, then back to the original route
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }

      );
    });
  }


  //  GoToRequisitionEntry( sEntityRowId: string) {
  //     let sCommonRoutePath: string = "partrequisitionentry"

  //     oGbThis.oRouter.navigate([sCommonRoutePath], { queryParams:
  //       { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
  //       queryParamsHandling :null}
  //     );
  //   }


GoToRequisitionEntry(sEntityRowId: any) {

	console.log('========== PART REQUISITION MODAL ==========');
	console.log('Received Requisition Head RowId:', sEntityRowId);

	// if (!sEntityRowId || String(sEntityRowId) === '-1') {
	// 	console.error('Invalid Requisition Head RowId:', sEntityRowId);
	// 	return;
	// }

	// Find the clicked requisition record
	const oReqRecord = oGbThis.oDataEntity?.RequisitionCommonResults?.find(
		x => String(x.RowId) === String(sEntityRowId)
	);

	console.log('Clicked Requisition Record:', oReqRecord);

	// Job Card Number
	oGbThis.jobNumber =
		oGbThis.oDataEntity?.JobCardHead?.JobNumber;

	// IMPORTANT:
	// This must be REQUISITION HEAD row_id
	oGbThis.entityRowId = String(sEntityRowId);

	// Legacy Session
	oGbThis.legacySessionId =
		oGbThis.oLogisticSessionData?.LegacySessionId ||
		sGbLegacySessionId;

	console.log('Modal EntityRowId:', oGbThis.entityRowId);
	console.log('Modal LegacySessionId:', oGbThis.legacySessionId);
	console.log('Job Number:', oGbThis.jobNumber);

	// Open modal
	oGbThis.showpartReqModal = true;
}





  

  showAssetRepairModal = false;
  openAssetRepairModal() {
   // oGbThis.jobNumber = oGbThis.oDataEntity.JobCardHead.RowId;
   oGbThis.jobNumber =
    oGbThis.oDataEntity?.JobCardHead?.JobNumber;
    oGbThis.entityRowId = '-1';
    oGbThis.legacySessionId = sGbLegacySessionId;
    oGbThis.showAssetRepairModal = true;
  }
  closeAssetRepairModal(lRefreshData: boolean = false) {
    this.showAssetRepairModal = false;
    if (lRefreshData) {
      oGbThis.getEntryPageData();
    }
  }


  //  editDiesel(rowId: string) {
  //   // Existing record: just set the entityRowId for the modal to fetch

  //   this.tripId = this.oDataEntity.TripDetail.RowId;

  //   this.entityRowId = rowId.toString();
  //   this.triptext = this.oDataEntity.TripDetail.TripId;
  //   this.vehicleId = this.oDataEntity.TripDetail.VehicleNo.Code;
  //   this.vehicleNo = this.oDataEntity.TripDetail.VehicleNo.Text;
  //   this.legacySessionId = sGbLegacySessionId;

  //   this.showDieselModal = true;
  // }
  deleteDiesel(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.Diesels,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Fuel');
  }



showpartReqModal = false;
  openpartReqModal() {
   // oGbThis.jobNumber = oGbThis.oDataEntity.JobCardHead.RowId;
   oGbThis.jobNumber =
    oGbThis.oDataEntity?.JobCardHead?.JobNumber;
    oGbThis.entityRowId = '-1';
    oGbThis.legacySessionId = sGbLegacySessionId;
    oGbThis.showpartReqModal = true;
  }
  closepartReqModal(lRefreshData: boolean = false) {
    this.showpartReqModal = false;
    if (lRefreshData) {
      oGbThis.getEntryPageData();
    }
  }


  //  editDiesel(rowId: string) {
  //   // Existing record: just set the entityRowId for the modal to fetch

  //   this.tripId = this.oDataEntity.TripDetail.RowId;

  //   this.entityRowId = rowId.toString();
  //   this.triptext = this.oDataEntity.TripDetail.TripId;
  //   this.vehicleId = this.oDataEntity.TripDetail.VehicleNo.Code;
  //   this.vehicleNo = this.oDataEntity.TripDetail.VehicleNo.Text;
  //   this.legacySessionId = sGbLegacySessionId;

  //   this.showDieselModal = true;
  // }
  deletepartReq(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.PartRequisitions,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Fuel');
  }


}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    }
    if (page === 'parthead') {
      oGbThis.sUxMsgMode_parthead = sMsgType;
      oGbThis.sUxMsgPartHead = sMsg;
    }
    if (page === 'partdetail') {
      oGbThis.sUxMsgMode_partdetail = sMsgType;
      oGbThis.sUxMsgPartDetail = sMsg;
    }
    else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};