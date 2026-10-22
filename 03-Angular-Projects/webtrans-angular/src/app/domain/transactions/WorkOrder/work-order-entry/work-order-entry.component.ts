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
import { VehicleentryComponent } from 'src/app/domain/Master/Vehicle/vehicleentry/vehicleentry.component';
import { Modal } from 'bootstrap';
import { PartyentryshortComponent } from 'src/app/domain/Master/Party/partyentryshort/partyentryshort.component';
import { JobSubTypeEntryComponent } from 'src/app/domain/Master/JobSubType/job-sub-type-entry/job-sub-type-entry.component';
import { ServicesubJobEntryComponent } from 'src/app/domain/Master/ServicesubJobs/servicesub-job-entry/servicesub-job-entry.component';

let sGbComponentId = 'LGT_WorkOrder';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '-1';

let oGbWorkOrderEnableDisableDataMatrix: any = {};
let ManageWorkOrderTypeState: any = {};
let ManageWorkOrderGcDataActions: any = {};
let ManageWorkOrderClientValidations: any = {};

let ManageMsgPanel: any = {};

const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };


@Component({
  selector: 'app-work-order-entry',
  templateUrl: './work-order-entry.component.html',
  styleUrls: ['./work-order-entry.component.css']
})
export class WorkOrderEntryComponent implements OnInit {
  @ViewChildren('VehicleNo,WorkLocation,DriverName,AssignedTo,Priority,JobType,ServiceReminder,ServiceSubJobs,JobSubType', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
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
  oWorkOrderDetailsEmptyRecord: any = {};
  sWorkOrderDetailsEmptyRecord: any = {};
  //oWorkOrderHeadReminderEmptyRecord: any = {};
  oJobSubtypeEmptyRecord: any = {};
  sJobSubtypeEmptyRecord: any = {};
  oServiceSubJobEmptyRecord: any = {};
  sServiceSubJobEmptyRecord: any = {};
  oWorkOrderDetailsList: any[] = [{}];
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
        sGbLegacySessionId = params['LegacySessionId']
    });
    oGbThis.isAdmin = oGbThis.oLogisticSessionData.LoginUserAccessClass.Text === 'Admin';
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());

    if (sGbEntityRowId) {
      // Case where EntityRowId is present
      oGbThis.getEntryPageData();
    } else {
      console.error("No valid identifiers found in query parameters.");
    }
  }

  ValidateType(type: any) {

    if (type == 'JobType') {
  
      if (this.oWorkOrderDetailsEmptyRecord?.JobType?.Code == '-1') {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select Job Type first!.`,
          'detail'
        );
        return ;
      }
    }
    else if (type == 'ServiceType') {
  
      if (this.oWorkOrderDetailsEmptyRecord?.ServiceJobType?.Code == '-1') {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select Service Type first!.`,
          'detail'
        );
        return ;
      }
    }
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
    const sGbComponentId = 'LGT_JOBSUBTYPE';
    const sContext = 'saveEntityGraph';
    const sUserEntryLhsEntityGraph = JSON.stringify(this.oJobSubtypeEmptyRecord);
    const oDataInPackets = { DataEntity: sUserEntryLhsEntityGraph };
  
    if (!this.oJobSubtypeEmptyRecord.SubtypeName || this.oJobSubtypeEmptyRecord.SubtypeName.trim() === '') {
      alert('Please enter Job Sub Type name');
      return;
    }
  
    if (confirm('Are you sure you want to Save Entry?')) {
      this.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse?.Result > 0) {
            // Update your data
            this.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
  
            // Reset record
            this.oJobSubtypeEmptyRecord = { ...this.sJobSubtypeEmptyRecord };
  
            // ✅ Close modal properly and trigger change detection
            const modalEl = document.getElementById('jobSubTypeModal');
            if (modalEl) {
              const modalInstance = (window as any).bootstrap.Modal.getInstance(modalEl);
              modalInstance?.hide();
            }
  
            // ✅ Force UI refresh so nothing stays stuck
            this.cdr.detectChanges();
  
            alert(oApiResponse.DataOutPackets["StatusMsg"] || 'Job Sub Type saved successfully');
          } else {
            alert(oApiResponse?.DataOutPackets?.["StatusMsg"] || 'Failed to save Job Sub Type');
          }
        },
        (error: any) => {
          console.error('API Error:', error);
        }
      );
    }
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
  openVehicleEntry(): void {
    const dialogRef = oGbThis.dialog.open(VehicleentryComponent, {
      width: '70vw',
      disableClose: true,
      data: {
        isModal: true
      }
    });

    dialogRef.afterClosed().subscribe(result => {
      console.log('The Vehicle Entry Short dialog was closed', result);

      if (result && result.newVehicleSaved && result.Vehicle_Code) {
        console.log(`New Vehicle created: Code = ${result.Vehicle_Code}, Text = ${result.Vehicle_Text}`);

        oGbThis.oDataEntity.LrHead.VehicleNo.Code = result.Vehicle_Code;
        oGbThis.oDataEntity.LrHead.VehicleNo.Text = result.Vehicle_Text;
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.LrHead, 'VehicleNo', 'VehicleNo');

      }
    });
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "PRIORITY_OPSSTATUS,JOB_TYPES",
      "EntityRowId": sGbEntityRowId
      //"flag": "1"
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

      oGbThis.oWorkOrderDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      //oGbThis.oWorkOrderHeadReminderEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["WorkOrderHeadReminderEmptyRecord"]);
      oGbThis.sWorkOrderDetailsEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
      oGbThis.oJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);
      oGbThis.sJobSubtypeEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["JobSubtypeEmptyRecord"]);
      oGbThis.oServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      oGbThis.sServiceSubJobEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["ServiceSubJobEmptyRecord"]);
      console.log('oDataEntity', oGbThis.oDataEntity);
      console.log('DetailEmptyRecord', oGbThis.oWorkOrderDetailsEmptyRecord);
      //console.log('WorkOrderHeadReminderEmptyRecord', oGbThis.oWorkOrderHeadReminderEmptyRecord);

      if (sGbEntityRowId === '-1') {
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.WorkOrderHead.CreatedDate);
        oGbThis.oDataEntity.WorkOrderHead.CreatedDate = fullDateTime.split('T')[0];

        oGbThis.oDataEntity.WorkOrderHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.WorkOrderHead.CreatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.WorkOrderHead.CreatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.WorkOrderHead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.WorkOrderHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
        oGbThis.oDataEntity.WorkOrderHead.CreatedBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
        // if (!oGbThis.oDataEntity.WorkOrderHeadReminders) {
        //   oGbThis.oDataEntity.WorkOrderHeadReminders = [];
        // }

        // // Push one empty reminder record (for UI binding)
        // oGbThis.oDataEntity.WorkOrderHeadReminders.push(
        //   JSON.parse(JSON.stringify(oGbThis.oWorkOrderHeadReminderEmptyRecord))
        // );

        const defaultPRIORITY_OPSSTATUS = oGbThis.oAppDataLists.PRIORITY_OPSSTATUS.find(option => option.Text === 'Normal');
        if (defaultPRIORITY_OPSSTATUS) {
          oGbThis.oDataEntity.WorkOrderHead.Priority.Code = defaultPRIORITY_OPSSTATUS.Code;
          oGbThis.oDataEntity.WorkOrderHead.Priority.Text = defaultPRIORITY_OPSSTATUS.Text;
        }
      }
      else {
        //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrHead);
        const fullDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.WorkOrderHead.CreatedDate);
        oGbThis.oDataEntity.WorkOrderHead.CreatedDate = fullDateTime.split('T')[0];
        oGbThis.oDataEntity.WorkOrderHead.StartDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.WorkOrderHead?.StartDate))?.split('T')[0];
        oGbThis.oDataEntity.WorkOrderHead.DueDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.WorkOrderHead?.DueDate))?.split('T')[0];
        oGbThis.oDataEntity.WorkOrderHead.CreatedIP = oGbThis.oLocalIP;
        oGbThis.oDataEntity.WorkOrderHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.WorkOrderHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
        oGbThis.oDataEntity.WorkOrderHead.UpdatedDate = (oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity?.WorkOrderHead?.UpdatedDate))?.split('T')[0];
        // oGbThis.serviceReminderList=oGbThis.oDataEntity.WorkOrderHeadReminders.ServiceReminder;//.filter(r =>oGbThis.oDataEntity.WorkOrderHeadReminders.includes(r.ServiceReminder));
        if (oGbThis.oDataEntity?.WorkOrderHeadReminders?.length > 0) {
          const reminders = oGbThis.oDataEntity.WorkOrderHeadReminders.map(r => r.ServiceReminder);
          oGbThis.serviceReminderList = reminders;
          oGbThis.selectedServiceReminder = reminders.map(r => r.Code);
        }
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      console.log(' oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Code', oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Code);
      if (oGbThis.oDataEntity.WorkOrderHead.RowId === '-1') {
      }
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
      if (sGbEntityRowId == '-1' && oGbThis.oDataEntity.WorkOrderHead.RowId <= 0) {
        ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Save', 'detail');

      }
      else {
        ManageMsgPanel.showScreenMessage(MsgType.Info, 'Ready To Update', 'detail');

      }

      const existingIndex = oGbThis.oDataEntity.WorkOrderDetails.findIndex(
        (record) => record.RowId === oGbThis.oWorkOrderDetailsEmptyRecord.RowId
      );

      // Assign index as RowId if RowId is not present
      if (existingIndex === -1) {
        const newRecord = { ...oGbThis.oWorkOrderDetailsEmptyRecord };
        newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.WorkOrderDetails.length + 1;
        //newRecord.CreatedDate = new Date().toISOString(); // Set current date and time
        console.log('newRecord', newRecord);
        oGbThis.oDataEntity.WorkOrderDetails.push(newRecord);
        console.log('oGbThis.oDataEntity.WorkOrderDetails', oGbThis.oDataEntity.WorkOrderDetails
        );

      } else {
        // Update the existing record
        oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oWorkOrderDetailsEmptyRecord)
        oGbThis.oDataEntity.WorkOrderDetails[existingIndex] = { ...oGbThis.oWorkOrderDetailsEmptyRecord };
        console.log('Record updated', oGbThis.oDataEntity.WorkOrderDetails[existingIndex]);
      }

      // ✅ Clear selected dropdown values after adding/updating
      oGbThis.selectedJobSubType = [];
      oGbThis.selectedServiceSubJobs = [];
      oGbThis.jobSubTypes = { Code: '', Text: '' };
      oGbThis.serviceSubJobs = { Code: '', Text: '' };

      oGbThis.isEditMode = false;
      //console.log(JSON.parse('sWorkOrderDetailEmptyRecord' ,oGbThis.sWorkOrderDetailEmptyRecord))
      oGbThis.oWorkOrderDetailsEmptyRecord = JSON.parse(JSON.stringify(oGbThis.sWorkOrderDetailsEmptyRecord));
      oGbThis.oWorkOrderDetailsEmptyRecord.JobType = { Code: '-1', Text: '' };

      oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oWorkOrderDetailsEmptyRecord, 'Part', 'Part');


    }
  }
  isEditMode: boolean = false;
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.WorkOrderDetails.find(
      (record, index) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oWorkOrderDetailsEmptyRecord = { ...recordToEdit };
      // 🟢 Deserialize ServiceSubJobs JSON
      if (oGbThis.oWorkOrderDetailsEmptyRecord.ServiceSubJobs) {
        try {
          const parsedSubJobs = JSON.parse(oGbThis.oWorkOrderDetailsEmptyRecord.ServiceSubJobs);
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
      if (oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType) {
        try {
          const parsedJobSubTypes = JSON.parse(oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType);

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


      //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oWorkOrderDetailsEmptyRecord, 'Part', 'Part');
      //console.log('Editing Record:', oGbThis.oLRDetailEmptyRecord);
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oWorkOrderDetailsEmptyRecord)) {
        sLoadMsg = "Please enter  details";
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
      }
      else {
        sLoadMsg = "Selected record is open, data can be modified ";
        ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'detail');
      }
    } else {
      console.error('Record not found with RowId:', RowId);
    }

  }

  ClearList() {
    let sLoadMsg: string = '';
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oWorkOrderDetailsEmptyRecord)) {
      sLoadMsg = "Please enter part details";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified";
      ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'detail');
    }
    oGbThis.oWorkOrderDetailsEmptyRecord = [];
    oGbThis.oWorkOrderDetailsEmptyRecord = JSON.parse(JSON.stringify(oGbThis.sWorkOrderDetailsEmptyRecord));
    oGbThis.oWorkOrderDetailsEmptyRecord.JobType = { Code: '-1', Text: '' };
    oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType = { Code: '-1', Text: '' };
  }

  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.WorkOrderDetails);

  }

   openJobSubTypeEntryModal(fieldToUpdate: string): void {
      oGbThis.isPartyModal = true;
  
      const dialogConfig = new MatDialogConfig();
      dialogConfig.width = '70vw';
      dialogConfig.panelClass = 'custom-dialog-container';
  
      dialogConfig.data = {
        oWorkOrderDetailsEmptyRecord: oGbThis.oWorkOrderDetailsEmptyRecord,
        sWorkOrderDetailsEmptyRecord: oGbThis.sWorkOrderDetailsEmptyRecord,
        oAppDataLists: oGbThis.oAppDataLists,
        oJobSubtypeEmptyRecord:oGbThis.oJobSubtypeEmptyRecord,
        //fieldToUpdate: fieldToUpdate
      };
  
      const dialogRef = this.dialog.open(JobSubTypeEntryComponent, dialogConfig);
  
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

   openServicesubJobEntryModal(fieldToUpdate: string): void {
       oGbThis.isPartyModal = true;
   
       const dialogConfig = new MatDialogConfig();
       dialogConfig.width = '70vw';
       dialogConfig.panelClass = 'custom-dialog-container';
   
       dialogConfig.data = {
        oWorkOrderDetailsEmptyRecord: oGbThis.oWorkOrderDetailsEmptyRecord,
        sWorkOrderDetailsEmptyRecord: oGbThis.sWorkOrderDetailsEmptyRecord,
         oAppDataLists: oGbThis.oAppDataLists,
         oServiceSubJobEmptyRecord:oGbThis.oServiceSubJobEmptyRecord,
         fieldToUpdate: 'WorkOrder'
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
  /* 
  *** Section 2 - All combo and dialogs on page to be setup  ***     
*/

  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.WorkOrderHead)) {
      sLoadMsg = "Please enter data to create new entry";
    } else {
      sLoadMsg = "Selected Work Order  entry loaded as open, data can be modified and saved";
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
      case 'SelectPriority':
        // oSearchDataSpec.CustomSearchParms['BrRowid'] = oGbThis.oDataEntity.lrHead.FromBranch.Code;
        //oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;
      case 'SelectReminders':
        // oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        break;
      case 'SelectJobSubType':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oWorkOrderDetailsEmptyRecord.JobType.Code;
        // oSearchDataSpec.CustomSearchParms['ExcludeCode'] = oGbThis.customer.Code;
        //oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeCustomerRowIds();
        break;
      case 'SelectServiceSubJobs':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['nJobTypeRowId'] = oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType.Code;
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
        oGbThis.oDataEntity.WorkOrderHead.VehicleNo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.WorkOrderHead.VehicleNo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'VehicleNo';
        break;

      case 'SelectFromLocation':
        oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.WorkOrderHead.WorkLocation.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'WorkLocation';
        break;
      case 'SelectAssignedTo':
        oGbThis.oDataEntity.WorkOrderHead.AssignedTo.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.WorkOrderHead.AssignedTo.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AssignedTo';
        break;

      case 'SelectPriority':
        oGbThis.oDataEntity.WorkOrderHead.Priority = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'Priority';
        break;
      case 'SelectDriverName':
        oGbThis.oDataEntity.WorkOrderHead.DriverName = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };
        sComboTargetId = 'DriverName';
        break;
      // case 'SelectServiceReminder': {
      //   oGbThis.serviceReminders.Text = "";

      //   // Step 1: Remove "-1" and collect unique codes
      //   const existingCodesSet = new Set(oGbThis.selectedServiceReminder || []);
      //   existingCodesSet.delete("-1");

      //   // Step 2: Add newly selected codes
      //   aSelectedRecords.forEach(record => {
      //     existingCodesSet.add(record.Code);
      //   });

      //   // Step 3: Update tracking list (remove "-1")
      //   const existingList = (oGbThis.serviceReminderList || []).filter(item => item.Code !== "-1");
      //   aSelectedRecords.forEach(record => {
      //     if (!existingList.some(item => item.Code === record.Code)) {
      //       existingList.push(record);
      //     }
      //   });

      //   // Step 4: Update local selections
      //   oGbThis.selectedServiceReminder = Array.from(existingCodesSet);
      //   oGbThis.serviceReminderList = existingList;
      //   oGbThis.serviceReminders.Code = oGbThis.selectedServiceReminder.join(',');

      //   // ✅ Step 5: Ensure array exists
      //   if (!oGbThis.oDataEntity.WorkOrderHeadReminders) {
      //     oGbThis.oDataEntity.WorkOrderHeadReminders = [];
      //   }

      //   // ✅ Step 6: Remove any unselected reminders (cleanup)
      //   oGbThis.oDataEntity.WorkOrderHeadReminders = oGbThis.oDataEntity.WorkOrderHeadReminders
      //     .filter(r => oGbThis.selectedServiceReminder.includes(r.ServiceReminder.Code));

      //   // ✅ Step 7: Add each newly selected record as a separate entry
      //   aSelectedRecords.forEach(record => {
      //     const alreadyExists = oGbThis.oDataEntity.WorkOrderHeadReminders
      //       .some(r => r.ServiceReminder && r.ServiceReminder.Code === record.Code);

      //     if (!alreadyExists) {
      //       // Create a fresh copy for each selected record
      //       const newReminderRecord = {
      //         ...oGbThis.oWorkOrderHeadReminderEmptyRecord, // base structure clone
      //         ServiceReminder: {
      //           Code: record.Code,
      //           Text: record.Text
      //         }
      //       };

      //       // Push into WorkOrderHeadReminders
      //       oGbThis.oDataEntity.WorkOrderHeadReminders.push(newReminderRecord);
      //     }
      //   });

      //   // ✅ Optional Step 8: Logging for debug
      //   //  console.log("Updated WorkOrderHeadReminders:", JSON.stringify(oGbThis.oDataEntity.WorkOrderHeadReminders, null, 2));

      //   sComboTargetId = 'ServiceReminder';
      //   break;
      // }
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

        oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType = JSON.stringify(
          (oGbThis.JobSubTypeList || []).filter(x => oGbThis.selectedJobSubType?.includes(x.Code))
        );

        console.log(oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType);
        // oGbThis.JobSubTypeList = JSON.parse(oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType || '[]');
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
        oGbThis.oWorkOrderDetailsEmptyRecord.ServiceSubJobs = JSON.stringify(
          (oGbThis.ServiceSubJobsList || []).filter(x => oGbThis.selectedServiceSubJobs?.includes(x.Code))
        );

        console.log(oGbThis.oWorkOrderDetailsEmptyRecord.ServiceSubJobs);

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
        oGbThis.oDataEntity.WorkOrderHead.WorkLocation = oEmptyFk;
        sFieldName = 'WorkLocation';
        break;
      case 'SelectAssignedTo':
        oGbThis.oDataEntity.WorkOrderHead.AssignedTo = oEmptyFk;
        sFieldName = 'AssignedTo';
        break;
      case 'SelectPriority':
        oGbThis.oDataEntity.WorkOrderHead.Priority = oEmptyFk;
        sFieldName = 'Priority';
        break;
      case 'SelectDriverName':
        oGbThis.oDataEntity.WorkOrderHead.DriverName = oEmptyFk;
        sFieldName = 'DriverName';
        break;
      case 'SelectVehicleRtoNumberForLhs':
        oGbThis.oDataEntity.WorkOrderHead.VehicleNo = oEmptyFk;

        sFieldName = 'VehicleNo';
        break;
      case 'SelectSupplierParts':
        oGbThis.oLRDetailEmptyRecord.Part = oEmptyFk;
        oGbThis.oLRDetailEmptyRecord.PartNo = '';
        oGbThis.oLRDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'Part';
        break;
      case 'SelectServiceReminder':

        //oGbThis.Customer_Code = '',
        oGbThis.serviceReminders = oEmptyFk,
          oGbThis.selectedServiceReminder = [];
        oGbThis.serviceReminderList = [];
        oGbThis.oDataEntity.WorkOrderHeadReminders = [];
        sFieldName = 'ServiceReminder';
        break;
      case 'SelectJobSubType':

        oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType = '';
        sFieldName = 'JobSubType';
        break;
      case 'SelectServiceSubJobs':

        oGbThis.oWorkOrderDetailsEmptyRecord.ServiceSubJobs = '';
        sFieldName = 'ServiceSubJobs';
        break;
      default:
    }


    return oPageFkFieldsKeys;
  }
  clearmultiselect(sControlId: string) {
    switch (sControlId) {

      case 'ServiceReminder':
        oGbThis.serviceReminderList = [{ Code: "-1", Text: "Please Select" }];

        oGbThis.selectServiceReminder = ["-1"];
        oGbThis.serviceReminders.Code = '';
        oGbThis.serviceReminders.Text = '';
        oGbThis.oDataEntity.WorkOrderHeadReminders = [];
        break;

      case 'JobSubType':
        oGbThis.JobSubTypeList = [{ Code: "-1", Text: "Please Select" }];
        oGbThis.selectedJobSubType = ["-1"];
        oGbThis.oWorkOrderDetailsEmptyRecord.JobSubType = '';
        break;
      case 'ServiceSubJobs':
        oGbThis.ServiceSubJobsList = [{ Code: "-1", Text: "Please Select" }];
        oGbThis.selectedServiceSubJobs = ["-1"];
        oGbThis.oWorkOrderDetailsEmptyRecord.ServiceSubJobs = '';
        break;
      default:
    }


  }

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,

      lTelrikEnableState: boolean = null;
    const workOrderHead = oGbThis.oDataEntity?.WorkOrderHead;

    const isEditMode = workOrderHead?.RowId > -1;
    const isNewMode = workOrderHead?.RowId === -1;

    return lRetValue;
  }
  onClickGoToWorkOrderEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "workorderentry";
    oGbThis.oRouter.navigate(
      [sRoutePath], {
      queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }, queryParamsHandling: null
    });
  }

  isSubmitting: boolean = false;
  onSubmitWorkOrderForm(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }

    oGbThis.isSubmitting = true;
    let sUserEntryLhsEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryLhsEntityGraph },
      sContext = 'saveEntityGraph';
    console.log('save WorkOrder', oGbThis.oDataEntity.WorkOrderHead);
    console.log('save detail', oGbThis.oDataEntity.WorkOrderDetails);
    console.log('save WorkOrder', oGbThis.oDataEntity);
    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }
     const detailInvalid = oGbThis.validateworkorderDetailsOnSave();
        if (detailInvalid) {
          oGbThis.isSubmitting = false;
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            `Please select ${detailInvalid}.`,
            'head'
          );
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
        } else {
          //console.log("datapass", oApiResponse);
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
          //  confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/workorderlist";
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
                oGbThis.oDataEntity.WorkOrderHead.UpduserIP = oGbThis.oLocalIP;
                oGbThis.oDataEntity.WorkOrderHead.UpdatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
                oGbThis.oDataEntity.WorkOrderHead.UpdatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
                oGbThis.oDataEntity.WorkOrderHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.WorkOrderHead.UpdatedDate);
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
      { textValue: oGbThis.oDataEntity?.WorkOrderHead?.VehicleNo.Text, codeValue: oGbThis.oDataEntity?.WorkOrderHead?.VehicleNo.Code, name: 'VehicleNo' },
      { textValue: oGbThis.oDataEntity?.WorkOrderHead?.DriverName.Text, codeValue: oGbThis.oDataEntity?.WorkOrderHead?.DriverName.Code, name: 'DriverName' },
      { textValue: oGbThis.oDataEntity?.WorkOrderHead?.AssignedTo.Text, codeValue: oGbThis.oDataEntity?.WorkOrderHead?.AssignedTo.Code, name: 'AssignedTo' },
      { textValue: oGbThis.oDataEntity?.WorkOrderHead?.WorkLocation.Text, codeValue: oGbThis.oDataEntity?.WorkOrderHead?.WorkLocation.Code, name: 'WorkLocation' }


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
      { value: oGbThis.oWorkOrderDetailsEmptyRecord?.JobSubType, name: 'Job Sub Type' },
      // { textValue: oGbThis.oWorkOrderDetailsEmptyRecord?.ServiceJobType?.Text, codeValue: oGbThis.oWorkOrderDetailsEmptyRecord?.ServiceJobType?.Code, name: 'Service Job Type' },
      { value: oGbThis.oWorkOrderDetailsEmptyRecord?.ServiceSubJobs, name: 'Service Sub Jobs' },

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

  validateworkorderDetailsOnSave(): string | null {

    const details = this.oDataEntity.WorkOrderDetails || [];


    if (details.length === 0) {
      return 'At least one Task Detail';
    }

    for (let i = 0; i < details.length; i++) {

      // Skip deleted rows
      if (details[i].DBAction === 3) continue;

      if (!details[i]?.JobSubType?.Code || details[i].JobSubType.Code <= 0) {
        return `JobSub Type (Row ${i + 1})`;
      }

      if (!details[i]?.ServiceSubJobs || details[i].ServiceSubJobs.length === 0) {
        return `Service Sub Job (Row ${i + 1})`;
      }


    }

    return null;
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
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.WorkOrderHead);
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
          (option) => option.Code === oGbThis.oWorkOrderDetailsEmptyRecord.JobType.Code
        );
        if (JOB_TYPES) {
          oGbThis.oWorkOrderDetailsEmptyRecord.JobType.Text = JOB_TYPES.Text;
        }
        console.log('job types', oGbThis.oWorkOrderDetailsEmptyRecord.JobType.Code, oGbThis.oWorkOrderDetailsEmptyRecord.JobType.Text);
        break;
      case 'SERVICEJOB_TYPES':
        const SERVICEJOB_TYPES = oGbThis.oAppDataLists.JOB_TYPES.find(
          (option) => option.Code === oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType.Code
        );
        if (SERVICEJOB_TYPES) {
          oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType.Text = SERVICEJOB_TYPES.Text;
        }
        console.log('Service job types', oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType.Code, oGbThis.oWorkOrderDetailsEmptyRecord.ServiceJobType.Text);
        break;
      case 'PRIORITY_OPSSTATUS':
        const PRIORITY_OPSSTATUS = oGbThis.oAppDataLists.PRIORITY_OPSSTATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.WorkOrderHead?.Priority?.Code
        );
        if (PRIORITY_OPSSTATUS) {
          oGbThis.oDataEntity.WorkOrderHead.Priority.Text = PRIORITY_OPSSTATUS.Text;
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



  onClickGoToWorkOrderList(oEvent: any) {
    let sRoutePath: string = "workorderlist";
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
