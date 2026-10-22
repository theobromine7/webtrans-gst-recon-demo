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
let sGbComponentId = 'LGT_DRIVER';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};

let sGbLegacySessionId: string = '';
@Component({
  selector: 'app-driverentry',
  templateUrl: './driverentry.component.html',
  styleUrls: ['./driverentry.component.css']
})
export class DriverentryComponent implements OnInit {
  editingIndex: number | null = null;
  DetailEmptyRecord: any;
  uploadedDocs: { name: string, path: string }[] = [];
  

  onFormChangeEvent($event: Event) {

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

  onRemoveDriverDocument(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.driverDocuments)


  }
  onEditDriverDocument(index: number, driDetail: any) {
    this.editingIndex = index;

    this.DetailEmptyRecord = { ...driDetail };
  }
  selectedDocType: string = '';
  selectedFile: File | null = null;
  uploadDocument() {
    let msg: string[] = [];

    if (
      !oGbThis.DetailEmptyRecord.DocType2AppList ||
      !oGbThis.DetailEmptyRecord.DocType2AppList.Code ||
      oGbThis.DetailEmptyRecord.DocType2AppList.Code === "-1"
    ) {
      console.log("1check", oGbThis.DetailEmptyRecord.DocType2AppList.Code);
      msg.push(" Document Type");
    }

    if (!oGbThis.DetailEmptyRecord.DocPath || oGbThis.DetailEmptyRecord.DocPath.trim() === "") {
      console.log(oGbThis.DetailEmptyRecord.DocPath, "check");
      console.log("2check", oGbThis.DetailEmptyRecord.DocType2AppList.Code);
      msg.push(" upload Document File");
    }

    if (msg.length > 0) {
      console.log("check", oGbThis.DetailEmptyRecord.DocType2AppList.Code);
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, oGbThis);
      return;
    }

    // oGbThis.oDataEntity.vehicleDocuments.push(oGbThis.DetailEmptyRecord);
    if (this.editingIndex != null) {
      // update existing record
      this.oDataEntity.driverDocuments[this.editingIndex] = {
        ...this.DetailEmptyRecord
      };
      this.editingIndex = null; // reset edit mode
    } else {
      // add new record
      this.oDataEntity.driverDocuments.push({ ...this.DetailEmptyRecord });
    }
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();

    console.log("Document added:", oGbThis.oDataEntity.driverDocuments);

    this.refreshUploadedDocs();

    // Reset inputs
    this.selectedDocType = '';
    this.selectedFile = null;

    // Clear file input UI also
    if (this.fileInput) {
      this.fileInput.nativeElement.value = '';
    }
  }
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
        let oNewDoc: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
        oNewDoc.DocPath = base64String; // store as base64
        oNewDoc.FileName = file.name;
        oNewDoc.FileExt = this.getFileExtension(file.name);

        oGbThis.DetailEmptyRecord = oNewDoc;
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
    const selectedObj = this.oAppDataLists.DRIVER_DOCTYPE
      .find(x => x.Code === selectedCode);

    if (selectedObj) {
      this.DetailEmptyRecord.DocType2AppList.Text = selectedObj.Text;
    }
  }
  DRIVERstatus: any;


  onClickBackToDriverViewList(oEvent: any) {
    let sRoutePath: string = "employeelist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );

  }


  selectedTab: string = 'basic';

  oDataEntity: any = {};
  // Driver object bound to the form inputs
  selectedDriver: any = {};
  showModal: boolean;

  driverdetail: any = {};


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
  @ViewChildren('City,State,LicenseState,DriverArea,Country', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('fileInput') fileInput!: ElementRef;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  AddressEmptyRecord: any = {};
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  //citytext: string = '';
  sDebugInfo: string = '';
  // sUxMsg: string = '';
  // sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];

      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      oGbThis.getEntryPageData();
    });
  }

  ngAfterViewChecked() {
    oGbThis = this;
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;

      oGbThis.oComboDialogService.subscribeComboDialogs(
        oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack,
        oGbThis.comboDialogCloseCallBack,
        oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');          
    }

  }
  getEntryPageData(): void {
    let lReadyToCallApi = false,
      sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DRIVER_STATUS,SALARY_TYPE,DRIVER_DOCTYPE,EMPLOYEE_TYPE",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse('LGT_DRIVER', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("Driver API Response:", oApiResponse);
      console.log("Driver DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      // Load app variables and dropdowns
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      console.log("oGbThis.oAppDataLists:", oGbThis.oAppDataLists);


      // For detail child records (like license / bank / reference) — adapt accordingly

      console.log("Driver DataEntity", oGbThis.oDataEntity);
      console.log("Driver lists", oGbThis.oAppDataLists);
      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.driverMasterModel.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.driverMasterModel.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.driverMasterModel.CreatedIP = oGbThis.oLocalIp;
      }
      else {

        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.driverMasterModel.partyMaster);
        oGbThis.oDataEntity.driverMasterModel.UpdatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.driverMasterModel.UpdateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.driverMasterModel.UpdatedIP = "92380920349021";
        console.log("-1", oGbThis.oDataEntity.driverMasterModel.UpdatedIP)

      }


      if (!oGbThis.isEditMode) {
        // Status: Active (first option in DRIVER_STATUS)
        if (oGbThis.oAppDataLists.DRIVER_STATUS?.length > 0) {
          oGbThis.oDataEntity.driverMasterModel.Status = {
            Code: oGbThis.oAppDataLists.DRIVER_STATUS[1].Code,
            Text: oGbThis.oAppDataLists.DRIVER_STATUS[1].Text
          };
        }

        // SalaryType: Monthly (first option in SALARY_TYPE)
        if (oGbThis.oAppDataLists.SALARY_TYPE?.length > 0) {
          oGbThis.oDataEntity.driverMasterModel.SalaryType = {
            Code: oGbThis.oAppDataLists.SALARY_TYPE[3].Code,
            Text: oGbThis.oAppDataLists.SALARY_TYPE[3].Text
          };
        }
        console.log(oGbThis.oDataEntity.driverMasterModel.Status.Code);
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DRIVER_STATUS':
        const DRIVER_STATUS = oGbThis.oAppDataLists.DRIVER_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.driverMasterModel.Status.Code
        );
        if (DRIVER_STATUS) {
          oGbThis.oDataEntity.driverMasterModel.Status.Text = DRIVER_STATUS.Text;
        }
        console.log('Status', oGbThis.oDataEntity.driverMasterModel.Status.Code, oGbThis.oDataEntity.driverMasterModel.Status.Text);
        break;
        case 'EMPLOYEE_TYPE':
          const EMPLOYEE_TYPE = oGbThis.oAppDataLists.EMPLOYEE_TYPE.find(
            (option) => option.Code === oGbThis.oDataEntity.driverMasterModel.Type.Code
          );
        if (EMPLOYEE_TYPE) {
          oGbThis.oDataEntity.driverMasterModel.Type.Text = EMPLOYEE_TYPE.Text ;
        }
        console.log('Type ', oGbThis.oDataEntity.driverMasterModel.Type.Code, oGbThis.oDataEntity.driverMasterModel.Type.Text);
        break;
      default:
        break;
    }
  }


  isSubmitting: boolean = false;
  saveDriver(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.isSubmitting = true;
    let sUserEntryDriverEntityGraph: string = JSON.stringify(this.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryDriverEntityGraph },
      sContext = "saveEntityGraph"; 

    const invalidField = oGbThis.Managepresavevalidation();
    if (invalidField !== "") {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }
    if (confirm('Are you sure you want to Save Driver Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId,sContext,oDataInPackets,true,(oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            console.error(oApiResponse.ErrorMsg);
            let msg: string = "";
            // If presave validation passed but save failed → uniqueness error
            if (invalidField === "") {
              msg = "Employee / PAN / Aadhaar / Badge / License number already exists.";
              ManageMsgPanel.showScreenMessage(MsgType.Error,(oApiResponse.DataOutPackets?.["StatusMsg"] || "") + " " + msg,'head')
            }
            else {
              oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);
            };

          }

          else {
            console.log("datapass", oApiResponse);
            oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            console.log(statusMessage, "let's see");
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            console.log('Data saved successfully:', oApiResponse.DataOutPackets);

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
            console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          }
          oGbThis.isSubmitting = false;
        }
      );
    } else {
      oGbThis.isSubmitting = false;
    }


  }
  onClickGoToNewEntry(sEntityRowId: any) {  
    let sRoutePath: string = "driverentry";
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

  Managepresavevalidation(): string {
    let msg = "";

    const drv = oGbThis.oDataEntity.driverMasterModel;

    // --- Required Fields ---
    if (!drv.Name || drv.Name.trim() === "") {
      msg += "Please enter Driver Name. ";
    } else if (drv.Name.length > 100) {
      msg += "Driver Name cannot exceed 100 characters. ";
    }

    if (!drv.EmplNo || drv.EmplNo.trim() === "") {
      msg += "Please enter Employee Number. ";
    } else if (drv.EmplNo.length > 50) {
      msg += "Employee Number cannot exceed 50 characters. ";
    }

    if (!drv.SalaryType?.Code || drv.SalaryType.Code === "-1") {
      msg += "Please select Salary Type. ";
    }

    if (!drv.Status?.Code || drv.Status.Code === "-1") {
      msg += "Please select Driver Status. ";
    }

    if (!drv.Mobile || !/^[0-9]{10}$/.test(drv.Mobile)) {
      msg += "Please enter a valid 10-digit Mobile number. ";
    } else if (drv.Mobile.length > 15) {
      msg += "Mobile number cannot exceed 15 digits. ";
    }

    if (!drv.DlNo || drv.DlNo.trim() === "") {
      msg += "Please enter DL No. ";
    } else if (drv.DlNo.length > 50) {
      msg += "DL No cannot exceed 50 characters. ";
    }

    if (!drv.LicenseClass || drv.LicenseClass.trim() === "") {
      msg += "Please enter License Class. ";
    } else if (drv.LicenseClass.length > 20) {
      msg += "License Class cannot exceed 20 characters. ";
    }

    if (!drv.LicenseState?.Text || drv.LicenseState.Text.trim() === "") {
      msg += "Please select License State. ";
    }

    if (drv.AreaPincode?.Text && (!drv.Address || drv.Address.trim() === "")) {
      msg += "Please enter Address when Area/PinCode is selected. ";
    } else if (drv.Address && drv.Address.length > 255) {
      msg += "Address cannot exceed 255 characters. ";
    }

    // --- Email ---
    if (!drv.Email || drv.Email.trim() === "") {
      msg += "Please enter Email. ";
    } else if (!/^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,4}$/i.test(drv.Email)) {
      msg += "Please enter a valid Email. ";
    } else if (drv.Email.length > 100) {
      msg += "Email cannot exceed 100 characters. ";
    }

    // --- Optional Home Phone ---
    if (drv.HomePhone && !/^[0-9]{10}$/.test(drv.HomePhone)) {
      msg += "Please enter a valid 10-digit Home Phone number. ";
    } else if (drv.HomePhone && drv.HomePhone.length > 15) {
      msg += "Home Phone cannot exceed 15 digits. ";
    }

    // --- Other lengths for badge, PAN, Aadhaar ---
    if (drv.PanNo && drv.PanNo.length > 10) {
      msg += "PAN cannot exceed 10 characters. ";
    }
    if (drv.AadhaarNo && drv.AadhaarNo.length > 12) {
      msg += "Aadhaar cannot exceed 12 digits. ";
    }
    if (drv.BadgeNo && drv.BadgeNo.length > 20) {
      msg += "Badge Number cannot exceed 20 characters. ";
    }

    // --- If all frontend validations pass, show DB uniqueness errors if save fails ---
    if (msg.trim() === "") {
      // You can set a flag to show after server save failure
      // Example: msg = "Employee / PAN / Aadhaar / Badge / License number already exists.";
    }

    return msg.trim();
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.driverMasterModel)) {
      sLoadMsg = "Please enter data to create new Employee entry";
    } else if (oGbThis.oDataEntity.driverMasterModel.IsDisableModify) {
      sLoadMsg = "Selected Employee is Link to DocketTAT or closed, loaded data cannot be modified and saved";
    } else {
      sLoadMsg = "Selected Employee Record is open for update";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCityForDriver':
        // Add filters if needed
        break;

      case 'SelectStateForDriver':
        // Add filters if needed
        break;

      case 'SelectLicenseStateForDriver':
        // Example: filter license states if tied to session/branch
        break;

      case 'SelectAreaForEmployee':
        break;

      case 'SelectCountryForEmployee':
        break;

      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(
    sSearchDataConfigId: string,
    sButton: string,
    aSelectedRecords: any[],
    sComboTargetId: string = 'dummy',
    oSearchDataMode: SearchDataMode
  ): void {
    let lDataSelected: boolean = (aSelectedRecords.length > 0);
    if (!lDataSelected) {
      return;
    }

    switch (sSearchDataConfigId) {
      case 'SelectCityForDriver':
        oGbThis.oDataEntity.driverMasterModel.City.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.driverMasterModel.City.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'City';
        break;

      case 'SelectStateForDriver':
        oGbThis.oDataEntity.driverMasterModel.State.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.driverMasterModel.State.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'State';
        break;

      case 'SelectLicenseStateForDriver':
        oGbThis.oDataEntity.driverMasterModel.LicenseState.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.driverMasterModel.LicenseState.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'LicenseState';
        break;

      case 'SelectAreaForEmployee':
        oGbThis.oDataEntity.driverMasterModel.AreaPincode.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.driverMasterModel.AreaPincode.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.driverMasterModel.City.Code = aSelectedRecords[0].city_Code;
        oGbThis.oDataEntity.driverMasterModel.City.Text = aSelectedRecords[0].cityname_Text;



        oGbThis.oDataEntity.driverMasterModel.State.Code = aSelectedRecords[0].state_Code;
        oGbThis.oDataEntity.driverMasterModel.State.Text = aSelectedRecords[0].state_Text;

        oGbThis.oDataEntity.driverMasterModel.Country.Code = aSelectedRecords[0].country_Code;
        oGbThis.oDataEntity.driverMasterModel.Country.Text = aSelectedRecords[0].country_Text;
        sComboTargetId = 'DriverArea';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.driverMasterModel, 'City,State,Country', 'City,State,Country');


        break;
      case 'SelectCountryForEmployee':
        oGbThis.oDataEntity.driverMasterModel.Country.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.driverMasterModel.Country.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Country';
        break;



      default:
    }
  }


  validateForm() {
    throw new Error('Method not implemented.');
  }

  // Initialize/reset driver object

  tabs: string[] = ['basic', 'group', 'contact', 'employment', 'bank', 'reference', 'Document'];
  // start with first tab

  toggleTab(tab: string) {
    this.selectedTab = tab;
  }

  goNextTab() {
    const index = this.tabs.indexOf(this.selectedTab);
    if (index < this.tabs.length - 1) {
      this.selectedTab = this.tabs[index + 1];
    }
  }

  goPrevTab() {
    const index = this.tabs.indexOf(this.selectedTab);
    if (index > 0) {
      this.selectedTab = this.tabs[index - 1];
    }
  }

  isFirstTab(): boolean {
    return this.selectedTab === this.tabs[0];
  }

  isLastTab(): boolean {
    return this.selectedTab === this.tabs[this.tabs.length - 1];
  }


  openModal() {
    this.showModal = true;
  }
  closeModal() {
    this.showModal = false;
  }

  // Save driver (stub)
  OnSubmitDriverEntry(): void {
    console.log('Driver saved:', this.selectedDriver);
    // TODO: Call your service to save/update driver data
  }


}
ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelCN') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
