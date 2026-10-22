import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, OnChanges } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, MsgType, ControlType, EnableDisableEntry, ObjectDateTime } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { MatDialog } from '@angular/material/dialog';
import { DomSanitizer } from '@angular/platform-browser';
let sGbComponentId = 'LGT_EMPLOYEE';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-employeeentry',
  templateUrl: './employeeentry.component.html',
  styleUrls: ['./employeeentry.component.css']
})
export class EmployeeentryComponent implements OnInit {
  oDataEntity: any = {};
  DetailEmptyRecord: any={};
  nComboSetupStage: number = 0;
  lPageDataLoaded:any;
  editingIndex:number;
  uploadedDocs: { name: string, path: string }[] = [];
  showModal: boolean;
selectedTab: string="basic";
DocEmptyRecord: any={};
sUxMsg: any;
  isSubmitting: boolean;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,

    private sanitizer: DomSanitizer,
    private dialog: MatDialog
  ) { }
  @ViewChildren('VendorVehicle,VehicleType,VehicleOwner,CostCenter,VehicleRegisterState,BankName2Bank,Branch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInput') fileInput!: ElementRef;
  ngOnInit(): void {

    oGbThis = this;
    //oGbThis.getEntryPageData();
    
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params);
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      if (sGbEntityRowId === '-1') {
        oGbThis.isEditMode = false;
      }
      console.log("reached employeeentry with",sGbEntityRowId);
      //oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getEntryPageData();


    });
  }
  fileUrl: any;
    currentFileName: string = "";
  openDocument(base64Data: string, fileName: string) {
    let ext = this.getFileExtension(fileName);
    let dataUrl = "";
  
    if (ext === "pdf") {
      dataUrl = "data:application/pdf;base64," + base64Data;
    } else if (ext === "txt") {
      dataUrl = "data:text/plain;base64," + base64Data;
    } else if (ext === "xlsx" || ext === "xls") {
      dataUrl = "data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64," + base64Data;
    } else if (ext === "docx" || ext === "doc") {
      dataUrl = "data:application/msword;base64," + base64Data;
    } else if (ext === "csv") {
      dataUrl = "data:text/csv;base64," + base64Data;
    } else {
      dataUrl = "data:image/jpeg;base64," + base64Data;
    }
  
    this.fileUrl = this.sanitizer.bypassSecurityTrustResourceUrl(dataUrl);
    this.currentFileName = fileName;
    this.showModal = true;
  }
  
   onRemoveEmployeeDocument(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.EmployeeDocuments)
  
  
  }
  onEditEmployeeDocument(index: number,empDetail: any) {
    this.editingIndex = index;
  
    this.DocEmptyRecord = { ...empDetail };
  }
  selectedDocType: string = '';
  selectedFile: File | null = null;
  uploadDocument() {
  let msg: string[] = [];
    
      if (
        !oGbThis.DocEmptyRecord.DocType2AppList ||
        !oGbThis.DocEmptyRecord.DocType2AppList.Code ||
        oGbThis.DocEmptyRecord.DocType2AppList.Code === "-1"
      ) {
        console.log("1check",oGbThis.DocEmptyRecord.DocType2AppList.Code);
        msg.push(" Document Type");
      }
    
      if (!oGbThis.DocEmptyRecord.DocPath || oGbThis.DocEmptyRecord.DocPath.trim() === "") {
        console.log(oGbThis.DocEmptyRecord.DocPath,"check");
        console.log("2check",oGbThis.DocEmptyRecord.DocType2AppList.Code);
        msg.push(" upload Document File");
      }
    
      if (msg.length > 0) {
        console.log("check",oGbThis.DocEmptyRecord.DocType2AppList.Code);
        const finalMsg = `Please select ${msg.join(", ")}.`;
        ManageMsgPanel.showScreenMessage("error", finalMsg, oGbThis);
        return;
      }
    
     // oGbThis.oDataEntity.vehicleDocuments.push(oGbThis.DetailEmptyRecord);
     if (this.editingIndex != null) {
      // update existing record
      this.oDataEntity.EmployeeDocuments[this.editingIndex] = {
        ...this.DocEmptyRecord
      };
      this.editingIndex = null; // reset edit mode
    } else {
      // add new record
      this.oDataEntity.EmployeeDocuments.push({ ...this.DocEmptyRecord });
    }
      oGbThis.DocEmptyRecord = JSON.parse(oGbThis.sDocEmpty);
      console.log(oGbThis.DocEmptyRecord,'document record');
      oGbThis.DocEmptyRecord.RowId = UtilityService.getRandomRowId();
    
      console.log("Document added:", oGbThis.oDataEntity.EmployeeDocuments);
    
      this.refreshUploadedDocs();
    
      // Reset inputs
      this.selectedDocType = '';
      this.selectedFile = null;
    
      // Clear file input UI also
      if (this.fileInput) {
        this.fileInput.nativeElement.value = '';
      }
  }
  oAppVariables: any = {};
  oAppDataLists: any = {};
  documentPaths: any = {
    AdharPath: '',
    DlPath: '',
    PanPath: ''
  };
    refreshUploadedDocs() {
      this.uploadedDocs = [];
      if (this.documentPaths.AdharPath) {
        this.uploadedDocs.push({ name: "Adhar", path: this.documentPaths.AdharPath });
      }
      if (this.documentPaths.RCPath) {
        this.uploadedDocs.push({ name: "DL", path: this.documentPaths.DlPath });
      }
      if (this.documentPaths.InsurancePath) {
        this.uploadedDocs.push({ name: "Pan", path: this.documentPaths.PanPath });
      }
    }
  
    onFileSelected(event: any) {
      if (event.target.files && event.target.files[0]) {
        const file = event.target.files[0];
        const reader = new FileReader();
  
        reader.onload = (event1: any) => {
          let base64String = event1.target.result.split(',')[1]; // remove "data:...;base64,"
  
          // create new record for vehicle document
          let oNewDoc: any = JSON.parse(JSON.stringify(oGbThis.DocEmptyRecord));
          oNewDoc.DocPath = base64String; // store as base64
          oNewDoc.FileName = file.name;
          oNewDoc.FileExt = this.getFileExtension(file.name);
  
          oGbThis.DocEmptyRecord = oNewDoc;
        };
  
        reader.readAsDataURL(file);
        this.selectedFile = file;
      }
    }
    getFileExtension(filename) {
      var ext = /^.+\.([^.]+)$/.exec(filename);
      return ext == null ? "" : ext[1];
    }
  onDocTypeChange(event: any) {
    const selectedCode = event.target.value;
    const selectedObj = this.oAppDataLists.EMPLOYEE_DOCTYPE
      .find(x => x.Code === selectedCode);
  
    if (selectedObj) {
      this.DocEmptyRecord.DocType2AppList.Text = selectedObj.Text;
    }
  }
    DRIVERstatus: any;
  
  
    onClickBackToDriverViewList(oEvent: any) {
      let sRoutePath: string = "driverlist";
      oGbThis.oRouter.navigate([sRoutePath], {
        queryParams:
        {
          LegacySessionId: sGbLegacySessionId
        }, queryParamsHandling: null
      }
      );
  
    }



  getEntryPageData(): void {
    const sContext = 'getEntryPageData';

    const oDataInPackets: any = {
     "AppVariableNames": "",
      "AppListRefNames": "DRIVER_STATUS,SALARY_TYPE,DRIVER_DOCTYPE,EMPLOYEE_DOCTYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_EMPLOYEE', sContext, oDataInPackets, true, (oApiResponse: any) => {
      console.log("API Response:", oApiResponse);

      // Safely parse AppVariables and DropdownList
      oGbThis.oAppVariables = oApiResponse.DataOutPackets?.AppVariables
        ? JSON.parse(oApiResponse.DataOutPackets.AppVariables)
        : {};
      oGbThis.oAppDataLists = oApiResponse.DataOutPackets?.DropdownList
        ? JSON.parse(oApiResponse.DataOutPackets.DropdownList)
        : {};

      // Safely parse DataEntity
      oGbThis.oDataEntity =
        JSON.parse(oApiResponse.DataOutPackets.DataEntity);

      //   if (oGbThis.oDataEntity?.TaskDetail) {

      // } else {
      //     oGbThis.oDataEntity.TaskDetail = [];
      // }
      
      console.log("DataEntity:", oGbThis.oDataEntity);

let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets.TaskDetailEmptyRecord;
oGbThis.sDocEmpty=oApiResponse.DataOutPackets.DetailEmptyRecord;
console.log(oGbThis.sDetailEmpty," jjj",oGbThis.sDocEmpty);
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      console.log(oGbThis.DetailEmptyRecord,'from be');
      oGbThis.DocEmptyRecord=JSON.parse(oGbThis.sDocEmpty)
      console.log(oGbThis.DocEmptyRecord,'from be 2');
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.EmployeeHead)) {
        oGbThis.oDataEntity.EmployeeHead.RowId = UtilityService.getRandomRowId();
      }


      oGbThis.lPageDataLoaded = Promise.resolve(true);

      // Determine if it’s a new entity
      let lIsNewEntity = false;
      let sLoadMsg = "";

      if (oGbThis.oDataEntity?.EmployeeHead?.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.EmployeeHead);
        sLoadMsg = lIsNewEntity
          ? "Please enter employee data to create a new entry"
          : "Existing employee data loaded on page";
      } else {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.timeSheetHead);
        sLoadMsg = "Employee data not found or incomplete.";
      }

      console.log(sLoadMsg);
    });
  }
  onGoToEmployeeList(): void {
    let sRoutePath: string = "/App/employeelist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        {},
      queryParamsHandling: null
    })

  }

  onAddTaskDetail(): void {
    if (this.editingIndex != null) {
      // Update existing task
      this.oDataEntity.TaskDetails[this.editingIndex] = { ...this.DetailEmptyRecord };
      this.editingIndex = null;
    } else {
      // Add new task
      const newTask = { ...this.DetailEmptyRecord };
      if (!newTask.RowId) {
        newTask.RowId = UtilityService.getRandomRowId();
      }

      if (!this.oDataEntity.TaskDetails) {
        this.oDataEntity.TaskDetails = [];
      }
      this.oDataEntity.TaskDetails.push(newTask);
    }

    // Reset form
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    console.log(oGbThis.DetailEmptyRecord,'detail');
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  }
  onRemoveTaskDetail(index: number): void {


   

      // If it already exists in DB, mark it as deleted so ORM will remove it on save
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.TaskDetails);

    
  }
  onEditTaskDetail(index: number): void {
   
    const task = oGbThis.oDataEntity.TaskDetails[index];
    

    // Format date for editing
    if (task.AssignedDate) {
      task.AssignedDate = task.AssignedDate.split('T')[0];
    }

    // Load values into form
    oGbThis.DetailEmptyRecord = { ...task };
    console.log(oGbThis.DetailEmptyRecord)

    // Remember which row we’re editing
    oGbThis.editingIndex = index;
  }

  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "employeentry";
    // let sRoutePath: string = "PreCntrEntry";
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
  onSubmitEmployeeForm(): void {

    if (this.isSubmitting) {
      return;
    }
  
    this.isSubmitting = true;
  
    const sUserEntryLhsEntityGraph = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets = { DataEntity: sUserEntryLhsEntityGraph };
    const sContext = "saveEntityGraph";
  
    const lIsNewDataEntity = oGbThis.oRafaiOrmWrapper
      .isDataRecordMarkedAsCreate(oGbThis.oDataEntity.EmployeeHead);
  
    let sValidationsFailedMsg = "";  // your validation logic goes here
  
    // If validation fails
    if (sValidationsFailedMsg !== "") {
      ManageMsgPanel.showScreenMessage('error', sValidationsFailedMsg, oGbThis);
      this.isSubmitting = false;
      return;
    }
  
    // User Confirmation
    if (confirm('Are you sure you want to Save Entry?')) {
  
      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_EMPLOYEE',
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
  
          // After server response → open dialog and wait for action
          oGbThis.oComboDialogService.openInfoDialog(
            lIsNewDataEntity ? 'Save Entry' : 'Update Entry',
            lIsNewDataEntity ? 'Entry Saved Successfully' : 'Entry Updated Successfully',
            oApiResponse.DataOutPackets?.StatusMsg ?? '',
            ['ok']
          ).afterClosed().subscribe(() => {
  
            if (oApiResponse.Result < 0) {
              // Negative Result → Show error
              console.error(oApiResponse.ErrorMsg);
            } else {
              // Success → Update Entity
              console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          console.log(statusMessage,"let's see");
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
  
              // Navigate to correct page
              oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
              .afterClosed().subscribe(() => {
                if (sGbEntityRowId == '-1') {
                  ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
  
                  oGbThis.onClickGoToNewEntry('-1');
                }
                else {
                  ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
  
                  oGbThis.onClickGoToNewEntry(updatedrowid);
                }
              });
  
              // Toast message
              // ManageMsgPanel.showScreenMessage(
              //   'success',
              //   lIsNewDataEntity ? "Record added successfully" : "Record updated successfully",
              //   oGbThis
              // );
            }
  
            // Allow next save
            this.isSubmitting = false;
          });
        }
      );
    } else {
      // User clicked Cancel
      this.isSubmitting = false;
    }
  }
  
  
  ngAfterViewChecked() {
    oGbThis = this;

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    //ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');


    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);

  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      // case 'SelectParty':
      //   //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectParty':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectCustomerLocation':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      case 'SelectCustomerBusinessUnit':
        oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.LrHead.Location.Code;
        break;
      // case 'SelectBuyer':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectParty':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectFromBranchForRoute':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // case 'SelectToBranchForRoute':
      //   // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      // default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectEmployee':
        oGbThis.oDataEntity.AssignedToEmployee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.AssignedToEmployee.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'AssignedToEmployee';
        break;
      case 'SelectDeveloper':
        oGbThis.oDataEntity.DeveloperToEmployee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.DeveloperToEmployee.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'DeveloperToEmployee';
        break;

      case 'SelectTester':
        oGbThis.oDataEntity.TesterToEmployee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.TesterToEmployee.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'TesterToEmployee';
        break;

      case 'SelectSupport':
        oGbThis.oDataEntity.SupportToEmployee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.SupportToEmployee.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'SupportToEmployee';
        break;
      case 'SelectDesignation':
        oGbThis.oDataEntity.EmployeeHead.DepartmentId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.EmployeeHead.DepartmentId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'DepartmentId';
        break;
      case 'SelectClient':
        oGbThis.oDataEntity.Client.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.Client.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Client';
        break;
      case 'SelectCustomerLocation':
        oGbThis.oDataEntity.LrHead.Location.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.LrHead.Location.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustLocation';
        break;
      case 'SelectCustomerBusinessUnit':
        oGbThis.oDataEntity.LrHead.BusinessUnit.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.LrHead.BusinessUnit.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BusinessUnit';
        break;
      case 'selectparty_consignee':
        oGbThis.oDataEntity.LrHead.consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.LrHead.consignee.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'consignee';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.LrHead.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.LrHead.Consignor.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'consignor';
        break;
      default:
    }


  }
  // processcnEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbCNEnableDisableDataMatrix[sControlId],
  //     lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

  //   if (sControlId === 'ToCity') {
  //     sCurrentGdmType = UtilityService.getAppDropdownListElementByCode(
  //       oGbThis.oAppDataLists, 'TRANSPORT_MODE', oGbThis.oDataEntity.LrHead.TransportMode.Code
  //     ).RefText;
  //   }

  //   if (oSpecification) {
  //     lRetValue = eval(oSpecification.Condition);
  //     // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
  //     if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
  //       lTelrikEnableState = (lRetValue) ? false : true;
  //       oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
  //     }
  //     //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
  //   }
  //   return lRetValue;
  // }



}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, oComponentRefObj: any): void {
    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    $('p.msg-panel').attr('data-xtype', sMsgType);

    if (sMsgType === 'error') {
      $('p.msg-panel i').addClass("fa fa-times-circle");

    } else if (sMsgType === 'info') {
      $('p.msg-panel i').addClass("fa fa-info-circle");
    }
  }
}
