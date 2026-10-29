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
import { ObjectReference, LogisticSessionData, ControlType, MsgType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { LedgersEntryComponent } from '../../Ledger/ledgers-entry/ledgers-entry.component';
import { MAT_DIALOG_DATA, MatDialogRef, MatDialog, MatDialogConfig } from '@angular/material/dialog';
import { MimeViewOtherimgComponent } from 'src/app/Components/mime-view-otherimg/mime-view-otherimg.component';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

let sGbComponentId = 'LGT_VENDOR';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-vendormasterentry',
  templateUrl: './vendormasterentry.component.html',
  styleUrls: ['./vendormasterentry.component.css']
})
export class VendormasterentryComponent implements OnInit {
  isEditMode: boolean = false;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public dialog: MatDialog,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  @ViewChildren('CustBranch,partyMasterArea,CityId,AddressCountryId,AddressStateId,AddressDistrictId,Region,btnadddepartment,BillAddress,Rout,CustLedger,BillingStation,Customer,TDS', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

  oDataEntity: any = {};
  AddressEmptyRecord: any = {};
  DeptDetailRecord: any = {};

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  sDebugInfo: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  Currentdatetime: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = '';
  selectedFiles: File[] = [];
  currentFileName: string = "";
  editingIndex: number | null = null;
  DetailEmptyRecord: any;
  sDetailEmpty: any = {};
  sActiveDataTab: string = 'Basic';

  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];


    });
    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

  }

  ///combo//

  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "VendorList";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }


  getExcludeRowIdsFor(): string {

    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.busCustDept),


      aPartyRowIds: string[] = [],
      sPartyRowIds: string = "";


    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.DeptToBusDeptId?.Code) {
        aPartyRowIds.push(oDeptDetail.DeptToBusDeptId.Code);
      }
    });
    sPartyRowIds = aPartyRowIds.join(',');

    return sPartyRowIds;
  }


  comboDialogSetupDoneCallBack(): void {
    let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;
    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.partyMaster)) {
      sLoadMsg = "Please enter data to create new Vendor entry";
    } else if (oGbThis.oDataEntity.partyMaster.IsDisableModify) {
      sLoadMsg = "Selected Vendor entry is loaded as closed, data can NOT be modified and saved";
    } else {
      sLoadMsg = "Selected Vendor entry loaded as open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectVendorForVehicle':
        break;
      case 'SelectBranchForPartyMaster':
        break;
      case 'selectAreaForPartyMaster':
        break;
      case 'SelectFromCity':

        break;
      case 'SelectDistrictForParty_Master':

        break;
      case 'SelectStateLocationMaster':

        break;

      case 'SelectCountryForParty_Master':

        break;

      case 'SelectRegionForParty_Master':
        break;
      case 'SelectRoutForParty_Master':
        break;

      case 'SelectDepartmentForUser':
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsFor();
        break;
      default:
    }

    return oSearchDataSpec;
  }
  ManageLhsEntityState = {
    reloadAllComboData: function () {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyAddress[0],
        'CityId,AddressDistrictId,AddressStateId,AddressCountryId', 'CityId,AddressDistrictId,AddressStateId,AddressCountryId');
    },

  };
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectBranchForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BusCustBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BusCustBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustBranch';
        break;
      case 'selectAreaForPartyMaster':
        oGbThis.oDataEntity.partyAddress.AddressAreaId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress.AddressAreaId.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.partyAddress.Pincode = aSelectedRecords[0].pincode;

        oGbThis.oDataEntity.partyAddress.CityId.Code = aSelectedRecords[0].city_Code;
        oGbThis.oDataEntity.partyAddress.CityId.Text = aSelectedRecords[0].cityname_Text;

        oGbThis.oDataEntity.partyAddress.AddressDistrictId.Code = aSelectedRecords[0].district_Code;
        oGbThis.oDataEntity.partyAddress.AddressDistrictId.Text = aSelectedRecords[0].districtname_Text;

        oGbThis.oDataEntity.partyAddress.AddressStateId.Code = aSelectedRecords[0].state_Code;
        oGbThis.oDataEntity.partyAddress.AddressStateId.Text = aSelectedRecords[0].state_Text;

        oGbThis.oDataEntity.partyAddress.AddressCountryId.Code = aSelectedRecords[0].country_Code;
        oGbThis.oDataEntity.partyAddress.AddressCountryId.Text = aSelectedRecords[0].country_Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.partyAddress[0]?.CityId);

        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyAddress, 'CityId,AddressDistrictId,AddressStateId,AddressCountryId', 'CityId,AddressDistrictId,AddressStateId,AddressCountryId');


        sComboTargetId = 'partyMasterArea';
        break;
      case 'SelectFromCity':
        oGbThis.oDataEntity.partyAddress.CityId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress.CityId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CityId';
        break;
      case 'SelectStateLocationMaster':
        oGbThis.oDataEntity.partyAddress.AddressStateId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress.AddressStateId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressStateId';
        break;
      case 'SelectDistrictForParty_Master':
        oGbThis.oDataEntity.partyAddress.AddressDistrictId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress.AddressDistrictId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressDistrictId';
        break;
      case 'SelectCountryForParty_Master':
        oGbThis.oDataEntity.partyAddress.AddressCountryId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress.AddressCountryId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'AddressCountryId';
        break;

      case 'SelectRegionForParty_Master':
        oGbThis.oDataEntity.partyAddress.RegionId.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyAddress.RegionId.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Region';
        break;

      case 'SelectBillingAddress_ForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BillingAddress.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BillingAddress.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillAddress';
        break;
      case 'SelectRoutForParty_Master':
        oGbThis.oDataEntity.partyMaster.BusCustRout.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BusCustRout.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Rout';
        break;
      case 'SelectLedgerForParty_Master':
        oGbThis.oDataEntity.partyMaster.BusCustLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BusCustLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'CustLedger';
        break;
      case 'SelectBillingStationForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BillingStationBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.BillingStationBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillingStation';
        break;

      case 'SelectTDSForVendorMaster':
        oGbThis.oDataEntity.partyMaster.TDS.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.partyMaster.TDS.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TDS';
        break;


      case 'SelectDepartmentForUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDepartmentRecord: any = JSON.parse(JSON.stringify(oGbThis.DeptDetailRecord));
          oNewDepartmentRecord.RowId = UtilityService.getRandomRowId();

          oNewDepartmentRecord.DeptToBusDeptId.Code = oSelectedRecord.Code;
          oNewDepartmentRecord.DeptToBusDeptId.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.busCustDept.push(oNewDepartmentRecord);
          console.log("Details", oGbThis.oDataEntity.busCustDept.DeptToBusDeptId);
          console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnadddepartment';
        break;

      default:
    }


    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);

  }

  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectBranchForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BusCustBranch = oEmptyFk;
        sFieldName = 'CustBranch';
        break;
      case 'SelectRegionForParty_Master':
        oGbThis.oDataEntity.partyAddress.RegionId = oEmptyFk;
        sFieldName = 'Region';
        break;

      case 'SelectBillingAddress_ForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BillingAddress = oEmptyFk;
        sFieldName = 'BillAddress';
        break;
      case 'SelectRoutForParty_Master':
        oGbThis.oDataEntity.partyMaster.BusCustRout = oEmptyFk;
        sFieldName = 'Rout';
        break;
      case 'SelectLedgerForParty_Master':
        oGbThis.oDataEntity.partyMaster.BusCustLedger = oEmptyFk;
        sFieldName = 'CustLedger';
        break;
      case 'SelectBillingStationForPartyMaster':
        oGbThis.oDataEntity.partyMaster.BillingStationBranch = oEmptyFk;
        sFieldName = 'BillingStation';
        break;
      case 'SelectFromCity':
        oGbThis.oDataEntity.partyAddress.CityId = oEmptyFk;
        sFieldName = 'City';
        break;
      case 'SelectDistrictForParty_Master':
        oGbThis.oDataEntity.partyAddress.AddressDistrictId = oEmptyFk;
        sFieldName = 'AddressDistrictId';
        break;

      case 'SelectStateLocationMaster':
        oGbThis.oDataEntity.partyAddress.AddressStateId = oEmptyFk;
        sFieldName = 'AddressStateId';
        break;

      case 'SelectCountryForParty_Master':

        oGbThis.oDataEntity.partyAddress.AddressCountryId = oEmptyFk;
        sFieldName = 'AddressCountryId';

        break;

      case 'SelectTDSForVendorMaster':

        oGbThis.oDataEntity.partyMaster.TDS = oEmptyFk;
        sFieldName = 'TDS';

        break;



      case 'selectAreaForPartyMaster':
        oGbThis.oDataEntity.partyAddress.AddressAreaId = oEmptyFk;
        oGbThis.oDataEntity.partyAddress.CityId = oEmptyFk;
        oGbThis.oDataEntity.partyAddress.AddressDistrictId = oEmptyFk;
        oGbThis.oDataEntity.partyAddress.AddressStateId = oEmptyFk;
        oGbThis.oDataEntity.partyAddress.AddressCountryId = oEmptyFk;
        sFieldName = 'partyMasterArea';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }


  onDocTypeChange(event: any) {
    const selectedCode = event.target.value;
    const selectedObj = oGbThis.oAppDataLists.DRIVER_DOCTYPE
      .find(x => x.Code === selectedCode);

    if (selectedObj) {
      oGbThis.DetailEmptyRecord.DocType2AppList.Text = selectedObj.Text;
    }
  }


  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

    switch (sControlId) {
      case 'Gst':
        if (!oGbThis.oDataEntity.partyMaster.IsGstApplicable) {
          lRetValue = true;
        }
        break;
      case 'CUST_BUSSINESS_TYPE':
        if (this.isEditMode) {
          lRetValue = true;
        }
        break;
      default:
    }
    return lRetValue;
  }

  onFilesSelected(event: Event) {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      oGbThis.selectedFiles = [input.files[0]];
    }
  }

  async onUploadBulkPOD(): Promise<void> {

    // if (!oGbThis.selectedFiles.length && oGbThis.editingIndex == null) {
    //   ManageMsgPanel.showScreenMessage(MsgType.Warning, 'Please select files to upload.', 'bulk');
    //   return;
    // }
    await oGbThis.handleFileUpload(oGbThis.selectedFiles);
  }

  async handleFileUpload(files: File[]): Promise<void> {
    let msg: string[] = [];

    if (
      !this.DetailEmptyRecord.DocType2AppList ||
      !this.DetailEmptyRecord.DocType2AppList.Code ||
      this.DetailEmptyRecord.DocType2AppList.Code === "-1"
    ) {
      msg.push("Document Type");
      if (msg.length > 0) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          `Please select: ${msg.join(", ")}`,
          oGbThis
        );
        return;
      }
    }


    //File validation: only if no existing file in edit mode
    if ((!files || files.length === 0) && !oGbThis.DetailEmptyRecord.ImageName) {
      msg.push("upload Document File");
    }

    if (msg.length > 0) {
      const finalMsg = `Please select ${msg.join(", ")}.`;
      ManageMsgPanel.showScreenMessage("error", finalMsg, this);
      return;
    }

    oGbThis.isSubmitting = true;

    try {
      const attachmentId = oGbThis.oDataEntity.partyMaster.Attachmentid;
      if (!attachmentId) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Warning,
          "Attachment ID not found.",
          "head"
        );
        return;
      }

      //let UploadCount = this.oDataEntity.employeeMasterModel.UploadImgCount;
      let UploadCount = oGbThis.getNextUploadCount();

      //  edit → keep same index count
      if (oGbThis.editingIndex != null) {
        UploadCount = oGbThis.oDataEntity.vendorDocuments[oGbThis.editingIndex]
          .ImageName.split("_")[1];
      }

      // ===============================
      //  Prepare files only if user selected new files
      // ===============================
      let renamedFiles: File[] = [];
      let originalFileNameWithoutExt = "";
      let lastExtension = "";
      let originalFileName = '';

      if (files && files.length > 0) {
        originalFileName = files[0].name;
      } else if (oGbThis.editingIndex != null) {
        originalFileName =
          oGbThis.oDataEntity.vendorDocuments[oGbThis.editingIndex]
            .ActualFileName;
      }
      if (files && files.length > 0) {
        renamedFiles = files.map((file) => {
          const extension = file.name.split(".").pop() || "";
          lastExtension = extension;

          const newName = `${attachmentId}_${UploadCount}.${extension}`;
          return new File([file], newName, {
            type: file.type,
            lastModified: file.lastModified,
          });
        });

        // increase count only in add mode
        if (oGbThis.editingIndex == null) {
          oGbThis.oDataEntity.partyMaster.UploadImgCount += 1;
        }
      } else {
        lastExtension = oGbThis.DetailEmptyRecord.ImageExtension;
      }

      // ===============================
      //  Update or Add row
      // ===============================
      if (oGbThis.editingIndex != null) {
        const existingRow = oGbThis.oDataEntity.vendorDocuments[oGbThis.editingIndex];
        oGbThis.oDataEntity.vendorDocuments[oGbThis.editingIndex] = {
          ...existingRow, ...oGbThis.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          ActualFileName: originalFileName,
          DataState: { DBAction: 2 },
        };
        oGbThis.editingIndex = null;
      } else {
        oGbThis.oDataEntity.vendorDocuments.push({
          ...oGbThis.DetailEmptyRecord,
          Attachmentid: attachmentId,
          ImageName: `${attachmentId}_${UploadCount}`,
          ImageExtension: lastExtension,
          ActualFileName: originalFileName,
          ParentRowId: -1,
          DataState: { DBAction: 0 },
        });
      }

      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

      // ===============================
      //  Upload to server only if new files selected
      // ===============================
      if (renamedFiles.length > 0) {
        const result = await oGbThis.oRafaiMimetypeHandlar.uploadimg(
          renamedFiles,
          "BULK_UPLOAD"
        );

        if (!result.success) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            result.message,
            "head"
          );
          return;
        }

        oGbThis.oComboDialogService
          .openInfoDialog("Save", "Save Status", result.message, ["ok"])
          .afterClosed()
          .subscribe(() => {
            ManageMsgPanel.showScreenMessage(
              MsgType.Info,
              result.message,
              "head"
            );
            oGbThis.selectedFiles = [];
            if (oGbThis.fileInputBulk) {
              oGbThis.fileInputBulk.nativeElement.value = "";
            }

          });
      }
      oGbThis.currentFileName = '';
    } catch (err) {
      console.error("Unexpected upload error:", err);
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        "Unexpected upload error",
        "head"
      );
    } finally {
      oGbThis.isSubmitting = false;
    }
  }

  private getNextUploadCount(): number {
    const docs = this.oDataEntity?.vendorDocuments || [];

    if (!docs.length) {
      return 1;
    }

    let max = 0;

    docs.forEach((d: any) => {
      if (d.ImageName) {
        const parts = d.ImageName.split('_');
        const idx = Number(parts[1]);
        if (!isNaN(idx)) {
          max = Math.max(max, idx);
        }
      }
    });

    return max + 1;
  }

  onFormChangeEvent(oEvent: any) {
  }

  onClickGoToPartyList(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "/App/partylist";

    oGbThis.oRouter.navigate([sRoutePath],
      {
        queryParams:
        {

          EntityRowId: sEntityRowId
        },
        queryParamsHandling: null
      }
    );
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getEntryPageData(): void {

    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "ACCOUNT_TYPES,OBJECT_STATUS,CUST_BUSSINESS_TYPE,BANK,DRIVER_DOCTYPE",
      "EntityRowId": sGbEntityRowId
    };
    oGbThis.isEditMode = oDataInPackets.EntityRowId > -1;

    oGbThis.oRestApiService.getPostApiResponse('LGT_VENDOR', sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log("API Response:", oApiResponse);
      console.log("DataEntity:", oApiResponse.DataOutPackets["DataEntity"]);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.sDetailDeptEmpty = oApiResponse.DataOutPackets["DeptDetailEmptyRecord"];
      oGbThis.DeptDetailRecord = JSON.parse(oGbThis.sDetailDeptEmpty);
      oGbThis.setDefaultDepartment();
      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);

      console.log("DropdownList", oGbThis.oAppDataLists);
      console.log("DepartmentEmptyRecord", oGbThis.DeptDetailRecord);
      console.log("DataEntity", oGbThis.oDataEntity);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      // oGbThis.oDataEntity.partyMaster.CustBusAcc.Code = "268435457";

      if (sGbEntityRowId == '-1') {

        oGbThis.oDataEntity.partyMaster.CreatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.partyMaster.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIp;
        oGbThis.oDataEntity.partyMaster.CustBusAcc.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;
        oGbThis.oDataEntity.partyMaster.CustBusAcc.Text = oGbThis.oLogisticSessionData.LoginAccount.Text;
        oGbThis.oDataEntity.partyAddress.CreateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.partyMaster.Attachmentid = UtilityService.getRandomRowId();
        oGbThis.oDataEntity.partyMaster.UploadImgCount = 1;
        console.log("Party Document New Attachmentid", oGbThis.oDataEntity.partyMaster.Attachmentid);

        const defaultOption = oGbThis.oAppDataLists.OBJECT_STATUS.find(option => option.Text === 'Active');
        if (defaultOption) {
          oGbThis.oDataEntity.partyMaster.BcStatus.Code = defaultOption.Code;
        }

      }
      else {
        oGbThis.oDataEntity.partyMaster.UpdatedBy = oGbThis.oLogisticSessionData.LoginUser.Code;
        oGbThis.oDataEntity.partyMaster.UpdateDate = oGbThis.Currentdatetime;
        oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIp;
        oGbThis.oDataEntity.partyAddress.UpdateDate = oGbThis.Currentdatetime;
        // if (oGbThis.oDataEntity.partyMaster.BusCustLedger &&
        //   oGbThis.oDataEntity.partyMaster.BusCustLedger.Code) {
        //   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.partyMaster, 'BusCustLedger', 'CustLedger');
        // }
        if (!oGbThis.oDataEntity.partyMaster.Attachmentid) {
          if (oGbThis.oDataEntity.vendorDocuments?.length) {
            const first = oGbThis.oDataEntity.vendorDocuments[0].ImageName;
            oGbThis.oDataEntity.partyMaster.Attachmentid = first.split('_')[0];
          }
          else {
            oGbThis.oDataEntity.partyMaster.Attachmentid = UtilityService.getRandomRowId();
          }
        }
      }
      oGbThis.lPageDataLoaded = Promise.resolve(true);

    });

  }

  isSubmitting: boolean = false;
  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }
    oGbThis.oDataEntity.partyMaster.CreatedIP = oGbThis.oLocalIP;
    oGbThis.oDataEntity.partyMaster.UpdatedIP = oGbThis.oLocalIP;

    let sUserEntryPartyEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryPartyEntityGraph },
      sContext = "saveEntityGraph";

    const invalidFieldMessage = oGbThis.validateForm();
    if (invalidFieldMessage) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidFieldMessage}.`, 'head');
      return;
    }

    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.DataOutPackets["StatusMsg"] + '' + oApiResponse.ErrorMsg, 'head');
        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          let sRoutePath: string = "VendorEntry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId > '0') {
                sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                  }

                  );
                });
              } else
                if (sGbEntityRowId === '-1') {
                  oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                    oGbThis.oRouter.navigate(
                      [sRoutePath], {
                      queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sGbEntityRowId }, queryParamsHandling: null
                    }
                    );
                  });
                }
            });
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
        }
        oGbThis.isSubmitting = false;
      });
    }
    else {
      oGbThis.isSubmitting = false;
    }
  }

  getFilteredDeviceTypes() {
    return oGbThis.oAppDataLists.ACCOUNT_TYPES.filter(option => option.Text !== 'Corporate Customer' && option.Text !== 'Walk-In Enq.' && option.Text !== 'Octroi Agent'
      && option.Text !== 'Franchise Agent' && option.Text !== 'Other Customer'
    );
  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'CUST_BUSSINESS_TYPE':
        const CUST_BUSSINESS_TYPE = oGbThis.oAppDataLists.CUST_BUSSINESS_TYPE.find(
          (option) => option.Code === oGbThis.oDataEntity.partyMaster.BusType.Code
        );
        if (CUST_BUSSINESS_TYPE) {
          oGbThis.oDataEntity.partyMaster.BusType.Text = CUST_BUSSINESS_TYPE.Text;
        }
        console.log('Bussiness Type ', oGbThis.oDataEntity.partyMaster.BusType.Code, oGbThis.oDataEntity.partyMaster.BusType.Text);
        break;
      case 'ACCOUNT_TYPES':
        const ACCOUNT_TYPES = oGbThis.oAppDataLists.ACCOUNT_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.partyMaster.BcType.Code
        );
        if (ACCOUNT_TYPES) {
          oGbThis.oDataEntity.partyMaster.BcType.Text = ACCOUNT_TYPES.Text;
        }
        console.log('Account Type ', oGbThis.oDataEntity.partyMaster.BcType.Code, oGbThis.oDataEntity.partyMaster.BcType.Text);
        if (
          oGbThis.oDataEntity.partyMaster.BcType.Code === '268435514' ||
          oGbThis.oDataEntity.partyMaster.BcType.Code === '268435669'
        ) {

          oGbThis.oRestApiService.getPostApiResponse(
            sGbComponentId,
            'GetVendorSeriesNumber',
            {
              VendorTypeCode: oGbThis.oDataEntity.partyMaster.BcType.Code
            },
            true,
            function (response: any) {

              if (response?.DataOutPackets?.GeneratedCode) {

                oGbThis.oDataEntity.partyMaster.UserDefId =
                  response.DataOutPackets.GeneratedCode;

                console.log('Generated Vendor Code:',
                  oGbThis.oDataEntity.partyMaster.UserDefId);
              }

            }
          );
        }
        break;
      default:
    }
  }
  allowOnlyDigits(event: KeyboardEvent): boolean {
    const charCode = event.which ? event.which : event.keyCode;
    if (charCode < 48 || charCode > 57) {
      event.preventDefault();
      return false;
    }
    return true;
  }

  validateForm(): string {
    const partyType = oGbThis.oDataEntity.partyMaster.BcType?.Text?.trim();
    const isCustomer = partyType === 'Customer';
    const isVehicleVendor = partyType === 'Vehicle Vendor';

    const partyMaster = oGbThis.oDataEntity.partyMaster;
    const partyAddress = oGbThis.oDataEntity.partyAddress || {};

    // Shared regex
    const emailRegex = /^[^\s@,]+@[^\s@,]+\.[^\s@,]+(?:\s*,\s*[^\s@,]+@[^\s@,]+\.[^\s@,]+)*$/;
    const phoneRegex = /^\d{10}$/;

    // Collect required fields based on type
    const requiredFields: { value: any, name: string, regex?: RegExp }[] = [
      { value: partyMaster.BcType?.Code, name: 'Party Type' },
      { value: partyMaster.CustName, name: 'Party Name' },
      { value: partyMaster.PhoneNo, name: 'Mobile No' },
      { value: partyMaster.EmailId, name: 'Email' },
      { value: partyAddress.AddressAreaId?.Code, name: 'Area' },
      { value: partyAddress.CityId?.Code, name: 'City' },
      { value: partyAddress.AddressDistrictId?.Code, name: 'District' },
      { value: partyAddress.AddressStateId?.Code, name: 'State' },
      // { value: partyAddress.RegionId?.Code, name: 'Region' },
      { value: partyAddress.AddressCountryId?.Code, name: 'Country' },
      // { value: partyMaster.BusCustLedger?.Code, name: 'Ledger' },
      //       { value: partyMaster.BcStatus, name: 'Status' }, 
      { value: oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.busCustDept).length > 0 ? 'valid' : null, name: 'Department' },

    ];

    if (isCustomer) {
      requiredFields.push(
        { value: partyMaster.BusCustBranch?.Code, name: 'Party Belonging Branch' }
      );
    }

    if (!isVehicleVendor) {
      // Status is expected for all except Vehicle Vendor
      requiredFields.push(
        { value: partyMaster.BcStatus?.Code, name: 'Status' }
      );
    }

    // Format validation (only if provided)
    const optionalFieldsWithFormat = [
      { value: partyMaster.EmailId, name: 'Email Id', regex: emailRegex },
      { value: partyMaster.MgmtMailId, name: 'Management Mail Id', regex: emailRegex }
    ];

    let messages = '';

    // 1. CHECK REQUIRED FIELDS FIRST
    for (const field of requiredFields) {
      if (!field.value || field.value === '-1') {
        messages += `${field.name}, `;
      }
    }

    for (const field of optionalFieldsWithFormat) {
      if (field.value && !field.regex?.test(field.value.toString())) {
        messages += `${field.name} (Invalid Format), `;
      }
    }

    // Clean up trailing comma and check if any required errors exist
    messages = messages.replace(/,\s*$/, '');
    if (messages) {
      // If there are missing required fields, return the error message immediately.
      return `required fields or invalid format (${messages})`;
    }

    // const gstNo = partyMaster.GstCustWise ? partyMaster.GstCustWise.trim() : '';

    // if (gstNo.length > 0 && gstNo.length !== 15) {
    //   return `GST No. should be exactly 15`;
    // }


    const panNo = partyMaster.Pan ? partyMaster.Pan.trim() : '';


    if (panNo.length > 0 && panNo.length !== 10) {
      return `Pan No. should be exactly 10`;
    }

    return '';
  }

  openLedgerEntry(fieldToUpdate: string): void {

    const dialogRef = this.dialog.open(LedgersEntryComponent, {
      width: '70vw',
      disableClose: true,
      data: {
        isModal: true,
        fieldToUpdate: fieldToUpdate,
        EntityRowId: '-1'
      }
    });

    dialogRef.afterClosed().subscribe(result => {

      if (!result) return;

      if (result.fieldToUpdate === 'Ledger') {

        this.oDataEntity.partyMaster.BusCustLedger.Code = String(result.Ledger_Code);
        this.oDataEntity.partyMaster.BusCustLedger.Text = result.Ledger_Text;

        this.oComboDialogService.autoPopulateComboTexts(
          this.oDataEntity.partyMaster,
          'BusCustLedger',
          'CustLedger'
        );
      }
    });
  }

  deleteimg(docNumber: string, fileName: string): void {
    docNumber = 'BULK_UPLOAD'
    if (!docNumber || !fileName) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Warning,
        'Invalid document or file name',
        'head'
      );
      return;
    }

    // Optional confirm
    if (!confirm(`Are you sure you want to delete ${fileName}?`)) {
      return;
    }

    oGbThis.oRafaiMimetypeHandlar.deleteimg(docNumber, fileName).then((result) => {
      if (!result.success) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          result.message,
          'head'
        );
        return;
      }

      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        result.message,
        'head'
      );

      // 🔁 Refresh POD list after delete
      // this.showPOD(docNumber);
    })
      .catch((error) => {
        console.error('Unexpected error in deleteimg:', error);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to delete file',
          'head'
        );
      });
  }

  showPOD(rowData: string) {
    const docNumber = rowData;
    if (!docNumber) return alert("Document number not found");

    oGbThis.oRafaiMimetypeHandlar.Getimg(docNumber)
      .then((result) => {
        console.log("Getimg result:", result);
        if (!result.success) {
          // Show error from service
          ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || "Unknown error", 'head');
          return;
        }

        const formattedFiles = result.files!.map((file: any) => ({
          DOC: docNumber,
          fileName: file.FName,
          fileType: file.FileType,
          base64: file.Bytes.replace(/\s/g, '')
        }));

        const dialogRef = oGbThis.dialog.open(MimeViewOtherimgComponent, {
          width: '90vw',
          maxWidth: '95vw',
          height: '90vh',
          panelClass: 'full-image-dialog',
          data: { files: formattedFiles }
        });

        dialogRef.afterClosed().subscribe(() => {
          console.log("POD Viewer popup closed");
          //  oGbThis.getList();
        });
      })
      .catch((error) => {
        console.error("Unexpected error in GetPods:", error);
        ManageMsgPanel.showScreenMessage(MsgType.Error, "Failed to fetch POD files", 'head');
      });
  }

  onEditDriverDocument(index: number, vendorDetail: any) {

    oGbThis.editingIndex = index;

    // deep copy
    oGbThis.DetailEmptyRecord = JSON.parse(JSON.stringify(vendorDetail));

    //  force same attachment id
    oGbThis.DetailEmptyRecord.Attachmentid = oGbThis.oDataEntity.partyMaster.Attachmentid;

    //  show existing file name (for UI only)
    oGbThis.currentFileName = oGbThis.DetailEmptyRecord.ImageName + '.' + oGbThis.DetailEmptyRecord.ImageExtension;

    //  mark update
    if (oGbThis.DetailEmptyRecord.DataState) {
      oGbThis.DetailEmptyRecord.DataState.DBAction = 2;
    }

    // reset file selection
    oGbThis.selectedFiles = [];

    console.log("EDIT EMP DOC:", oGbThis.DetailEmptyRecord);
  }

  onRemoveAttachDoccuments(index: number, imgname: string): void {

    if (!confirm(`Are you sure you want to delete ${imgname}?`)) {
      return;
    }


    oGbThis.deleteimg('', imgname);

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.vendorDocuments
    );
  }

  onDataTabClick(oEvent: any) {
    oGbThis.sActiveDataTab = oEvent.target.id;
  }


  getFilteredDepartmentDetails() {
    return oGbThis.oDataEntity.busCustDept[0]?.DeptToBusDeptId.filter(
      (udepartment) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(udepartment)
    );
  }

  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.busCustDept);
    }
  }

  private setDefaultDepartment(): void {

    if (!oGbThis.oDataEntity.busCustDept) {
      oGbThis.oDataEntity.busCustDept = [];
    }

    const oDept = oGbThis.oLogisticSessionData?.LoginDept;

    if (!oDept ||
      !oDept.Code ||
      oDept.Code == '-1' ||
      !oDept.Text ||
      oDept.Text.trim() == '') {
      return;
    }

    const lExists = oGbThis.oDataEntity.busCustDept.some(
      x => x.DeptToBusDeptId?.Code == oDept.Code
    );

    if (!lExists) {
      let oNewDepartmentRecord = JSON.parse(JSON.stringify(oGbThis.DeptDetailRecord));
      oNewDepartmentRecord.RowId = UtilityService.getRandomRowId();
      oNewDepartmentRecord.DeptToBusDeptId.Code = oDept.Code;
      oNewDepartmentRecord.DeptToBusDeptId.Text = oDept.Text;

      oGbThis.oDataEntity.busCustDept.push(oNewDepartmentRecord);
    }
  }

  onClickGoToPartyEntry(sEntityRowId: any) {
    let sRoutePath: string = "App/VendorEntry";
    oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      oGbThis.oRouter.navigate(
        [sRoutePath], {
        queryParams: { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId }, queryParamsHandling: null
      }
      );
    });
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