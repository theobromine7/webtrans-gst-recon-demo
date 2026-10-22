import { Component, OnInit, Renderer2, ElementRef, ViewChildren, QueryList, HostListener } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData, ObjectReference, MsgType } from 'src/app/framework/core/core-models';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';
import { BaseBranch, SiteBranch } from 'src/app/domain/global/global-domain-models';


let sGbComponentId = 'LGT_BRANCH_MASTER';
let oGbThis: any = null;
let sGbEntityRowId: string = '-1';
let ManageMsgPanel: any = {};
let sGbLegacySessionId: string = '';
let ManageStandard: any = {};
let ManageMisc: any = {};

@Component({
  selector: 'app-branchentry',
  templateUrl: './branchentry.component.html',
  styleUrls: ['./branchentry.component.css']
})
export class BranchentryComponent implements OnInit {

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

  @ViewChildren('BookingAgent,DeliveryAgent,Area,BranchCity,BranchState,BranchDistrict,BranchCountry,LinkLedger,LinkLedgerBank,BranchRegion,btnaddbusinessdepartment,btnaddmultiarea', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @HostListener('paste', ['$event'])
  selectedTab: string = 'Main';

  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  DetailEmptyRecord: any;
  MultiAreaRecord: any;
  BranchTargetRecord: any;
  BookingAgentRecord: any;
  DeliveryAgentRecord: any;
  sDetailEmpty: any = {};
  currentDateTime: string;
  isEditMode: boolean = false;

  lIsSelectAllFromBranches: boolean = false;
  lIsSelectAllToBranches: boolean = false;
  aSelectedFromBranches: any[] = [];
  editingIndexTarget: number | null = null;

  target = {
    YearMonth: '',
    Amount: ''
  };

  targetList: any[] = [];

  editIndex: number | null = null;


  ngOnInit(): void {

    oGbThis = this;
    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'] || '-1';
      sGbLegacySessionId = params['LegacySessionId'] || '';
    });

    oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
    oGbThis.getEntryPageData();

    console.log('oLocalIP', oGbThis.oLocalIP)

    if (!this.BranchTargetRecord) {
      this.BranchTargetRecord = {
        YearMonth: '',
        Amount: ''
      };
    }

  }
  showDefaultPageMessage(): void {

    let sLoadMsg: string = '';

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.branchHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }

    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');

  }

  addBranchTarget(): void {

    if (!this.BranchTargetRecord.YearMonth) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Please select YearMonth.', 'head');
      return;
    }

    if (!this.BranchTargetRecord.Amount) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, 'Please enter Amount.', 'head');
      return;
    }

    const parts = this.BranchTargetRecord.YearMonth.split('-');

    const year = parseInt(parts[0]);
    const month = parseInt(parts[1]);

    if (this.editingIndexTarget !== null) {

      let record = this.oDataEntity.branchTarget[this.editingIndexTarget];

      record.Year = year;
      record.Month = month;
      record.Amount = oGbThis.BranchTargetRecord.Amount;

      // IMPORTANT
      record.DataState.DBAction = 2; // Update

      this.editingIndexTarget = null;

    }
    else {

      let newRecord: any = JSON.parse(oGbThis.sBranchTarget);

      newRecord.Year = year;
      newRecord.Month = month;
      newRecord.Amount = this.BranchTargetRecord.Amount;

      this.oDataEntity.branchTarget.push(newRecord);

    }

    this.BranchTargetRecord = {
      YearMonth: '',
      Amount: ''
    };

    oGbThis.showDefaultPageMessage();

  }

  onEditBranchTarget(index: number, record: any): void {

    const month = record.Month.toString().padStart(2, '0');

    this.BranchTargetRecord = {
      YearMonth: record.Year + '-' + month,
      Amount: record.Amount
    };

    this.editingIndexTarget = index;

  }

  // onRemoveBranchTarget(index: number): void {

  //   const confirmation = window.confirm('Are you sure you want to delete this record?');

  //   if (confirmation) {
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
  //       index,
  //       oGbThis.oDataEntity.branchTarget
  //     );
  //   }

  // }

  onRemoveBranchTarget(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.branchTarget);


  }


  toggleTab(tab: string) {
    oGbThis.selectedTab = tab;
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.branchHead);
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }

  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.branchHead)) {
      sLoadMsg = "Please enter data to create new entry";
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
  }

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

    switch (sControlId) {

      case 'Company':
        if (this.isEditMode) {
          lRetValue = true;
        }
        break;
      default:
    }
    return lRetValue;
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromCity':
        break;
      case 'SelectDistrictForBranch_Master':
        break;
      case 'SelectStateLocationMaster':
        break;
      case 'SelectRegionForBranchMaster':
        break;
      case 'SelectAreaForBranchMaster':
        break;
      case 'SelectCountryForBranchMaster':
        break;
      case 'SelectDepartmentForUser':
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsFor();
        break;
      case 'SelectBooking_Agent_ForBranch_Master':
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForBookingAgent();

        break;
      case 'SelectMultiAreaForBranchMaster':
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForMultiArea();

        break;

      case 'SelectDelivery_Agent_ForBranch_Master':
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIdsForDeliveryAgent();

        break;

      default:
    }

    return oSearchDataSpec;
  }
  ManageLhsEntityState = {
    reloadAllComboData: function () {
      oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.branchAddress[0], 'BranchCity,BranchDistrict,BranchState,BranchCountry', 'BranchCity,BranchDistrict,BranchState,BranchCountry');
    },

  };
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {

      case 'SelectRegionForBranchMaster':
        oGbThis.oDataEntity.branchHead.BranchRegion.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchHead.BranchRegion.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BranchRegion';
        break;

      case 'SelectDepartmentForUser':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDepartmentRecord: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
          oNewDepartmentRecord.RowId = UtilityService.getRandomRowId();

          oNewDepartmentRecord.DeptToDept.Code = oSelectedRecord.Code;
          oNewDepartmentRecord.DeptToDept.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.businessdepartments.push(oNewDepartmentRecord);
          console.log("Details", oGbThis.oDataEntity.businessdepartments.DeptToDept);
          console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnaddbusinessdepartment';
        break;


      case 'SelectAreaForBranchMaster':

        console.log('🟢 AREA SELECTED RECORD:', aSelectedRecords[0]);

        oGbThis.oDataEntity.branchAddress[0].BranchArea.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchAddress[0].BranchArea.Text = aSelectedRecords[0].Text;
        console.log('📌 Area Set:', oGbThis.oDataEntity.branchAddress[0].BranchArea);
        oGbThis.oDataEntity.branchAddress[0].PinCode = aSelectedRecords[0].pincode;

        oGbThis.oDataEntity.branchAddress[0].BranchCity.Code = aSelectedRecords[0].city_Code;
        oGbThis.oDataEntity.branchAddress[0].BranchCity.Text = aSelectedRecords[0].cityname_Text;
        console.log('🏙 City Set From Area:',
          'Code =', aSelectedRecords[0].city_Code,
          'Text =', aSelectedRecords[0].cityname_Text
        );
        oGbThis.oDataEntity.branchAddress[0].BranchDistrict.Code = aSelectedRecords[0].district_Code;
        oGbThis.oDataEntity.branchAddress[0].BranchDistrict.Text = aSelectedRecords[0].districtname_Text;
        console.log('🏘 District Set From Area:',
          'Code =', aSelectedRecords[0].district_Code,
          'Text =', aSelectedRecords[0].districtname_Text
        );
        oGbThis.oDataEntity.branchAddress[0].BranchState.Code = aSelectedRecords[0].state_Code;
        oGbThis.oDataEntity.branchAddress[0].BranchState.Text = aSelectedRecords[0].state_Text;
        console.log('🗺 State Set From Area:',
          'Code =', aSelectedRecords[0].state_Code,
          'Text =', aSelectedRecords[0].state_Text
        );
        oGbThis.oDataEntity.branchAddress[0].BranchCountry.Code = aSelectedRecords[0].country_Code;
        oGbThis.oDataEntity.branchAddress[0].BranchCountry.Text = aSelectedRecords[0].country_Text;
        console.log('🌍 Country Set From Area:',
          'Code =', aSelectedRecords[0].country_Code,
          'Text =', aSelectedRecords[0].country_Text
        );

        // ENTITY BEFORE AUTOPOPULATE
        console.log('⏳ BEFORE autoPopulateComboTexts:',
          JSON.parse(JSON.stringify(oGbThis.oDataEntity.branchAddress[0]))
        );


        // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.branchAddress[0], 'BranchCity,BranchDistrict,BranchState,BranchCountry', 'BranchCity,BranchDistrict,BranchState,BranchCountry');
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.branchAddress[0], 'BranchCity,BranchDistrict,BranchState,BranchCountry', 'BranchCity,BranchDistrict,BranchState,BranchCountry');
        console.log('✅ AFTER autoPopulateComboTexts:',
          JSON.parse(JSON.stringify(oGbThis.oDataEntity.branchAddress[0]))
        );
        sComboTargetId = 'Area';
        break;
      case 'SelectFromCity':
        oGbThis.oDataEntity.branchAddress[0].BranchCity.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchAddress[0].BranchCity.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BranchCity';
        break;
      case 'SelectStateLocationMaster':
        oGbThis.oDataEntity.branchAddress[0].BranchState.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchAddress[0].BranchState.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BranchState';
        break;
      case 'SelectDistrictForBranch_Master':
        oGbThis.oDataEntity.branchAddress[0].BranchDistrict.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchAddress[0].BranchDistrict.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BranchDistrict';
        break;
      case 'SelectCountryForBranchMaster':
        oGbThis.oDataEntity.branchAddress[0].BranchCountry.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchAddress[0].BranchCountry.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BranchCountry';
        break;
      case 'SelectLedgerForBranchMaster':
        oGbThis.oDataEntity.branchHead.LinkLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchHead.LinkLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'LinkLedger';
        break;
      case 'SelectLedgerForBankBranchMaster':
        oGbThis.oDataEntity.branchHead.LinkLedgerBank.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.branchHead.LinkLedgerBank.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'LinkLedgerBank';
        break;
      // case 'SelectBooking_Agent_ForBranch_Master':  
      // oGbThis.oDataEntity.branchHead.BookingAgent.Code = aSelectedRecords[0].Code;
      // oGbThis.oDataEntity.branchHead.BookingAgent.Text = aSelectedRecords[0].Text;
      // sComboTargetId = 'BookingAgent';
      // break;

      case 'SelectMultiAreaForBranchMaster':

        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewMultiRecord: any = JSON.parse(JSON.stringify(oGbThis.MultiAreaRecord));
          oNewMultiRecord.RowId = UtilityService.getRandomRowId();

          oNewMultiRecord.AreaToArea.Code = oSelectedRecord.Code;
          oNewMultiRecord.AreaToArea.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.multiarea.push(oNewMultiRecord);
          console.log("Details", oGbThis.oDataEntity.multiarea.AreaToArea);
          console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'btnaddmultiarea';
        //console.log(sSearchDataConfigId + ' #selected records ' + JSON.stringify(oGbThis.aSelectedToBranches));        
        break;


      case 'SelectBooking_Agent_ForBranch_Master':
        // if (sSearchDataConfigId.indexOf('1') > 0) {
        //   oGbThis.aSelectedFromBranches = aSelectedRecords;
        // } else {
        //   oGbThis.aSelectedFromBranches = aSelectedRecords;
        // }       
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewBookingAgentRecord: any = JSON.parse(JSON.stringify(oGbThis.BookingAgentRecord));
          oNewBookingAgentRecord.RowId = UtilityService.getRandomRowId();

          oNewBookingAgentRecord.PartyToBus.Code = oSelectedRecord.Code;
          oNewBookingAgentRecord.PartyToBus.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.bookingagent.push(oNewBookingAgentRecord);
          console.log("Details", oGbThis.oDataEntity.bookingagent.PartyToBus);
          console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'BookingAgent';
        //console.log(sSearchDataConfigId + ' #selected records ' + JSON.stringify(oGbThis.aSelectedToBranches));        
        break;
      // case 'SelectBooking_Agent_ForBranch_Master':
      //   aSelectedRecords.forEach(oSelectedRecord => {
      //     let oNewBookingAgentRecord: any = JSON.parse(JSON.stringify(oGbThis.BookingAgentRecord));
      //     oNewBookingAgentRecord.RowId = UtilityService.getRandomRowId();

      //     oNewBookingAgentRecord.PartyToBus.Code = oSelectedRecord.Code;
      //     oNewBookingAgentRecord.PartyToBus.Text = oSelectedRecord.Text;

      //     oGbThis.oDataEntity.bookingagent.push(oNewBookingAgentRecord);
      //     console.log("Details", oGbThis.oDataEntity.bookingagent.PartyToBus);
      //     console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
      //   })
      //   sComboTargetId = 'BookingAgent';
      //   break;


      // case 'SelectDelivery_Agent_ForBranch_Master':  
      // oGbThis.oDataEntity.branchHead.DeliveryAgent.Code = aSelectedRecords[0].Code;
      // oGbThis.oDataEntity.branchHead.DeliveryAgent.Text = aSelectedRecords[0].Text;
      // sComboTargetId = 'DeliveryAgent';
      // break;

      case 'SelectDelivery_Agent_ForBranch_Master':
        aSelectedRecords.forEach(oSelectedRecord => {
          let oNewDeliveryAgentRecord: any = JSON.parse(JSON.stringify(oGbThis.DeliveryAgentRecord));
          oNewDeliveryAgentRecord.RowId = UtilityService.getRandomRowId();

          oNewDeliveryAgentRecord.PartyToBus.Code = oSelectedRecord.Code;
          oNewDeliveryAgentRecord.PartyToBus.Text = oSelectedRecord.Text;

          oGbThis.oDataEntity.deliveryagent.push(oNewDeliveryAgentRecord);
          console.log("Details", oGbThis.oDataEntity.deliveryagent.PartyToBus);
          console.log("Selectedrecord", oGbThis.oDataEntity.aSelectedRecords);
        })
        sComboTargetId = 'DeliveryAgent';
        break;
      default:
    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text": null };

    switch (sSearchDataConfigId) {
      case 'SelectRegionForBranchMaster':
        oGbThis.oDataEntity.branchHead.BranchRegion = oEmptyFk;
        sFieldName = 'BranchRegion';
        break;

      case 'SelectAreaForBranchMaster':
        oGbThis.oDataEntity.branchAddress[0].BranchArea = oEmptyFk;
        oGbThis.oDataEntity.branchAddress[0].PinCode = null;

        oGbThis.oDataEntity.branchAddress[0].BranchCity = oEmptyFk;
        oGbThis.oDataEntity.branchAddress[0].BranchDistrict = oEmptyFk;
        oGbThis.oDataEntity.branchAddress[0].BranchState = oEmptyFk;
        oGbThis.oDataEntity.branchAddress[0].BranchCountry = oEmptyFk;

        sFieldName = 'Area';
        break;

      case 'SelectFromCity':
        oGbThis.oDataEntity.branchAddress[0].BranchCity = oEmptyFk;
        sFieldName = 'BranchCity';
        break;

      case 'SelectDistrictForBranch_Master':
        oGbThis.oDataEntity.branchAddress[0].BranchDistrict = oEmptyFk;
        sFieldName = 'BranchDistrict';
        break;

      case 'SelectStateLocationMaster':
        oGbThis.oDataEntity.branchAddress[0].BranchState = oEmptyFk;
        sFieldName = 'BranchState';
        break;

      case 'SelectCountryForBranchMaster':
        oGbThis.oDataEntity.branchAddress[0].BranchCountry = oEmptyFk;
        sFieldName = 'BranchCountry';
        break;

      case 'SelectLedgerForBranchMaster':
        oGbThis.oDataEntity.branchHead.LinkLedger = oEmptyFk;
        sFieldName = 'LinkLedger';
        break;

      case 'SelectLedgerForBankBranchMaster':
        oGbThis.oDataEntity.branchHead.LinkLedgerBank = oEmptyFk;
        sFieldName = 'LinkLedgerBank';
        break;


      /* =======================
         MULTI SELECT COMBOS
      ======================== */

      case 'SelectDepartmentForUser':
        oGbThis.oDataEntity.businessdepartments = [];
        sFieldName = 'btnaddbusinessdepartment';
        break;

      case 'SelectMultiAreaForBranchMaster':
        oGbThis.oDataEntity.multiarea = [];
        sFieldName = 'btnaddmultiarea';
        break;

      case 'SelectBooking_Agent_ForBranch_Master':
        oGbThis.oDataEntity.bookingagent = [];
        sFieldName = 'BookingAgent';
        break;

      case 'SelectDelivery_Agent_ForBranch_Master':
        oGbThis.oDataEntity.deliveryagent = [];
        sFieldName = 'DeliveryAgent';
        break;


      default:
    }


    return oPageFkFieldsKeys;
  }
  onChangeSelectAllBranchesCheckBox(oEvent: any): void {
    if (oEvent.target.id === 'SelectAllFromBranches') {
      if (oGbThis.lIsSelectAllFromBranches) {
        oGbThis.oDataEntity.bookingagent = oGbThis.aUserAssignedBranches;
      } else {
        oGbThis.oDataEntity.bookingagent = [];
      }
    } else {
      if (oGbThis.lIsSelectAllToBranches) {
        oGbThis.aSelectedToBranches = oGbThis.aToBranches;
      } else {
        oGbThis.aSelectedToBranches = [];
      }
    }
  }
  removeClickedBranch(sBranchRowId: string): void {
    ManageMisc.removeClickedBranch(sBranchRowId);
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "COMPANY,BRANCH_TYPES,CONTROLLINGBRANCH,OBJECT_STATUS,LEDGER",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      console.log("fetching", oApiResponse);
      console.log("SD", oGbThis.oLogisticSessionData);

      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("DataEntity", oGbThis.oDataEntity);

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["BusinessDeptDetailEmptyRecord"];
      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
      console.log("BusinessDeptDetailEmptyRecord:-", oGbThis.DetailEmptyRecord);


      oGbThis.sBookingAgent = oApiResponse.DataOutPackets["BookingEmptyRecord"];
      oGbThis.BookingAgentRecord = JSON.parse(oGbThis.sBookingAgent);
      console.log("BookingEmptyRecord:-", oGbThis.BookingAgentRecord);


      oGbThis.sDeliveryAgent = oApiResponse.DataOutPackets["DeliveryEmptyRecord"];
      oGbThis.DeliveryAgentRecord = JSON.parse(oGbThis.sDeliveryAgent);
      console.log("DeliveryEmptyRecord:-", oGbThis.DeliveryAgentRecord);

      oGbThis.sMultiArea = oApiResponse.DataOutPackets["AreaEmptyRecord"];
      oGbThis.MultiAreaRecord = JSON.parse(oGbThis.sMultiArea);
      console.log("AreaEmptyRecord:-", oGbThis.MultiAreaRecord);

      oGbThis.sBranchTarget = oApiResponse.DataOutPackets["BranchTargetEmptyRecord"];
      oGbThis.BranchTargetRecord = JSON.parse(oGbThis.sBranchTarget);
      console.log("BranchTargetRecord:-", oGbThis.BranchTargetRecord);


      if (!oGbThis.oDataEntity.branchTarget) {
        oGbThis.oDataEntity.branchTarget = [];
      }


      if (sGbEntityRowId === '-1') {
        // oGbThis.oDataEntity.branchHead.CreateDate = oGbThis.Currentdatetime;
        // oGbThis.oDataEntity.branchAddress.CreateDate = oGbThis.Currentdatetime;
      } else {
        // oGbThis.oDataEntity.branchHead.UpdateDate = oGbThis.Currentdatetime;
        // oGbThis.oDataEntity.branchAddress.UpdateDate = oGbThis.Currentdatetime;
      }
oGbThis.oDataEntity.branchHead.CreatedDateDisplay =
  formatAuditDateForDisplay(oGbThis.oDataEntity.branchHead.CreateDate);
oGbThis.oDataEntity.branchHead.UpdatedDateDisplay =
  formatAuditDateForDisplay(oGbThis.oDataEntity.branchHead.UpdateDate );
      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  isSubmitting: boolean = false;
  SaveEntity(oEvent: any): void {
    if (oGbThis.isSubmitting) {
      return;
    }


    console.log('oGbThis.oDataEntity?.branchHead?.BranchRegion', oGbThis.oDataEntity?.branchHead?.BranchRegion);

    if (oGbThis.oDataEntity?.branchHead?.BranchRegion) {
      oGbThis.oDataEntity.branchAddress[0].Region = {
        Code: oGbThis.oDataEntity.branchHead.BranchRegion.Code,
        Text: oGbThis.oDataEntity.branchHead.BranchRegion.Text
      };
    }
      const drv = oGbThis.oDataEntity.branchHead;
  if (sGbEntityRowId === '-1') {
    drv.CreatedBy = {
      Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      Text: oGbThis.oLogisticSessionData.LoginUser.Text
    };
    drv.CreateDate = oGbThis.Currentdatetime;
    drv.CreatedIP = oGbThis.oLocalIP;
  } else {
    drv.UpdatedBy = {
      Code: oGbThis.oLogisticSessionData.LoginUser.Code,
      Text: oGbThis.oLogisticSessionData.LoginUser.Text
    };
    drv.UpdateDate = oGbThis.Currentdatetime;
    drv.UpdatedIP = oGbThis.oLocalIP;
  }

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = "saveEntityGraph";

    const invalidField = oGbThis.validateForm();
    if (invalidField) {
      oGbThis.isSubmitting = false;
      ManageMsgPanel.showScreenMessage(MsgType.Error, `Please select ${invalidField}.`, 'head');
      return;
    }
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          //  ManageMsgPanel.showScreenMessage('error', oApiResponse.DataOutPackets["StatusMsg"] + '' + oApiResponse.ErrorMsg, 'head');
          // ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, 'head');
          ManageMsgPanel.showScreenMessage(MsgType.Error, oApiResponse.ErrorMsg, 'head');

        } else {
          ManageMsgPanel.showScreenMessage(MsgType.Info, oApiResponse.DataOutPackets["StatusMsg"], 'head');
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);

          const updatedrowid = oApiResponse.DataOutPackets["DocRowId"];
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              }
              else {
                oGbThis.onClickGoToNewEntry(oEvent, updatedrowid);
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

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'COMPANY':
        const COMPANY = oGbThis.oAppDataLists.COMPANY.find(
          (option) => option.Code === oGbThis.oDataEntity.branchHead?.CompanyName.Code
        );
        if (COMPANY) {
          oGbThis.oDataEntity.branchHead.CompanyName.Text = COMPANY.Text;
        }
        console.log('service type', oGbThis.oDataEntity.branchHead?.CompanyName.Code, oGbThis.oDataEntity.branchHead.CompanyName.Text);
        break;

      case 'BRANCH_TYPES':
        const BRANCH_TYPES = oGbThis.oAppDataLists.BRANCH_TYPES.find(
          (option) => option.Code === oGbThis.oDataEntity.branchHead?.Type.Code
        );
        if (BRANCH_TYPES) {
          oGbThis.oDataEntity.branchHead.Type.Text = BRANCH_TYPES.Text;
        }
        console.log('service type', oGbThis.oDataEntity.branchHead?.Type.Code, oGbThis.oDataEntity.branchHead.Type.Text);
        break;

      case 'CONTROLLINGBRANCH':
        const CONTROLLINGBRANCH = oGbThis.oAppDataLists.CONTROLLINGBRANCH.find(
          (option) => option.Code === oGbThis.oDataEntity.branchHead?.ControllingBranch.Code
        );
        if (CONTROLLINGBRANCH) {
          oGbThis.oDataEntity.branchHead.ControllingBranch.Text = CONTROLLINGBRANCH.Text;
        }
        console.log('service type', oGbThis.oDataEntity.branchHead?.ControllingBranch.Code, oGbThis.oDataEntity.branchHead.ControllingBranch.Text);
        break;

      case 'FM_MAIN_BRANCH':
        const FMMAINBRANCH = oGbThis.oAppDataLists.CONTROLLINGBRANCH.find(
          (option) => option.Code === oGbThis.oDataEntity.branchHead?.FmMainBranch.Code
        );
        if (FMMAINBRANCH) {
          oGbThis.oDataEntity.branchHead.FmMainBranch.Text = FMMAINBRANCH.Text;
        }
        console.log('service type', oGbThis.oDataEntity.branchHead?.FmMainBranch.Code, oGbThis.oDataEntity.branchHead.FmMainBranch.Text);
        break;

      case 'OBJECT_STATUS':
        const OBJECT_STATUS = oGbThis.oAppDataLists.OBJECT_STATUS.find(
          (option) => option.Code === oGbThis.oDataEntity.branchHead?.BranchStatus.Code
        );
        if (OBJECT_STATUS) {
          oGbThis.oDataEntity.branchHead.BranchStatus.Text = OBJECT_STATUS.Text;
        }
        console.log('service type', oGbThis.oDataEntity.branchHead?.BranchStatus.Code, oGbThis.oDataEntity.branchHead.BranchStatus.Text);
        break;

      default:
    }
  }

  getExcludeRowIdsFor(): string {
    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.businessdepartments),
      aPartyRowIds: string[] = [],
      sPartyRowIds: string = "";

    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.DeptToDept?.Code) {
        aPartyRowIds.push(oDeptDetail.DeptToDept.Code);
      }
    });
    sPartyRowIds = aPartyRowIds.join(',');
    return sPartyRowIds;
  }
  getExcludeRowIdsForBookingAgent(): string {
    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.bookingagent),
      aPartyRowIds: string[] = [],
      sPartyRowIds: string = "";

    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.PartyToBus?.Code) {
        aPartyRowIds.push(oDeptDetail.PartyToBus.Code);
      }
    });
    sPartyRowIds = aPartyRowIds.join(',');
    return sPartyRowIds;
  }
  getExcludeRowIdsForDeliveryAgent(): string {
    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.deliveryagent),
      aPartyRowIds: string[] = [],
      sPartyRowIds: string = "";

    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.PartyToBus?.Code) {
        aPartyRowIds.push(oDeptDetail.PartyToBus.Code);
      }
    });
    sPartyRowIds = aPartyRowIds.join(',');
    return sPartyRowIds;
  }
  getExcludeRowIdsForMultiArea(): string {
    let aDeptDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.multiarea),
      aPartyRowIds: string[] = [],
      sPartyRowIds: string = "";

    aDeptDetails.forEach(function (oDeptDetail: any) {
      if (oDeptDetail?.PartyToBus?.Code) {
        aPartyRowIds.push(oDeptDetail.PartyToBus.Code);
      }
    });
    sPartyRowIds = aPartyRowIds.join(',');
    return sPartyRowIds;
  }
  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.businessdepartments);
    }
  }
  onRemoveBookinAgent(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.bookingagent);
    }
  }
  onRemoveDeliveryAgent(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.deliveryagent);
    }
  }
  onRemoveMultiArea(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.multiarea);
    }
  }
  get deliveryAgentCount(): number {
    if (!this.oDataEntity?.deliveryagent) {
      return 0;
    }

    return this.oDataEntity.deliveryagent.filter(
      (x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    ).length;
  }
  get bookingAgentCount(): number {
    if (!this.oDataEntity?.bookingagent) {
      return 0;
    }

    return this.oDataEntity.bookingagent.filter(
      (x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    ).length;
  }
  get departmentCount(): number {
    if (!this.oDataEntity?.businessdepartments) {
      return 0;
    }

    return this.oDataEntity.businessdepartments.filter(
      (x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    ).length;
  }
  get multiareaCount(): number {
    if (!this.oDataEntity?.multiarea) {
      return 0;
    }

    return this.oDataEntity.multiarea.filter(
      (x: any) => !this.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(x)
    ).length;
  }
  lIsClearAllDeliveryAgents: boolean = false;
  lIsClearAllBookingAgents: boolean = false;

  // onClearAllDeliveryAgents(): void {

  //   console.log('✔ Clear All Delivery Agents clicked');

  //   if (!this.lIsClearAllDeliveryAgents) {
  //     console.log('❌ Checkbox unchecked');
  //     return;
  //   }

  //   const list = oGbThis.oDataEntity?.deliveryagent;

  //   if (!list || list.length === 0) {
  //     console.log('⚠ No delivery agents');
  //     return;
  //   }

  //   console.log(
  //     '🟡 Before clear:',
  //     JSON.parse(JSON.stringify(list))
  //   );

  //   // 🔥 IMPORTANT: use ORM delete ONLY
  //   for (let i = list.length - 1; i >= 0; i--) {
  //     console.log('🟥 Deleting record via ORM:', list[i]);
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, list);
  //   }

  //   console.log(
  //     '🟢 After clear (ORM state):',
  //     JSON.parse(JSON.stringify(list))
  //   );

  //   this.lIsClearAllDeliveryAgents = false;
  // }
  onClearAllDeliveryAgents(): void {
    console.log('✔ Clear All Delivery Agents clicked');

    const list = oGbThis.oDataEntity?.deliveryagent;

    if (!list || list.length === 0) {
      console.log('⚠ No delivery agents');
      return;
    }

    console.log('🟡 Before clear:', JSON.parse(JSON.stringify(list)));

    for (let i = list.length - 1; i >= 0; i--) {
      console.log('🟥 Deleting record via ORM:', list[i]);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, list);
    }

    console.log('🟢 After clear:', JSON.parse(JSON.stringify(list)));
  }

  // onClearAllBookingAgents(): void {

  //   console.log('✔ Clear All Booking Agents clicked');

  //   if (!this.lIsClearAllBookingAgents) {
  //     console.log('❌ Checkbox unchecked');
  //     return;
  //   }

  //   const list = oGbThis.oDataEntity?.bookingagent;

  //   if (!list || list.length === 0) {
  //     console.log('⚠ No Booking agents');
  //     return;
  //   }

  //   console.log(
  //     '🟡 Before clear:',
  //     JSON.parse(JSON.stringify(list))
  //   );

  //   // 🔥 IMPORTANT: use ORM delete ONLY
  //   for (let i = list.length - 1; i >= 0; i--) {
  //     console.log('🟥 Deleting record via ORM:', list[i]);
  //     oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, list);
  //   }

  //   console.log(
  //     '🟢 After clear (ORM state):',
  //     JSON.parse(JSON.stringify(list))
  //   );

  //   this.lIsClearAllBookingAgents = false;
  // }

  onClearAllBookingAgents(): void {

    console.log('✔ Clear All Booking Agents clicked');

    const list = oGbThis.oDataEntity?.bookingagent;

    if (!list || list.length === 0) {
      console.log('⚠ No Booking agents');
      return;
    }

    console.log(
      '🟡 Before clear:',
      JSON.parse(JSON.stringify(list))
    );

    // 🔥 IMPORTANT: use ORM delete ONLY
    for (let i = list.length - 1; i >= 0; i--) {
      console.log('🟥 Deleting record via ORM:', list[i]);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, list);
    }

    console.log(
      '🟢 After clear (ORM state):',
      JSON.parse(JSON.stringify(list))
    );
  }
  onClearAllDepartments(): void {

    console.log('✔ Clear All Department clicked');

    const list = oGbThis.oDataEntity?.businessdepartments;

    if (!list || list.length === 0) {
      console.log('⚠ No Department');
      return;
    }

    console.log(
      '🟡 Before clear:',
      JSON.parse(JSON.stringify(list))
    );

    // 🔥 IMPORTANT: use ORM delete ONLY
    for (let i = list.length - 1; i >= 0; i--) {
      console.log('🟥 Deleting record via ORM:', list[i]);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, list);
    }

    console.log(
      '🟢 After clear (ORM state):',
      JSON.parse(JSON.stringify(list))
    );
  }
  onClearAllMultiArea(): void {

    console.log('✔ Clear All Area clicked');

    const list = oGbThis.oDataEntity?.multiarea;

    if (!list || list.length === 0) {
      console.log('⚠ No Area');
      return;
    }

    console.log(
      '🟡 Before clear:',
      JSON.parse(JSON.stringify(list))
    );

    // 🔥 IMPORTANT: use ORM delete ONLY
    for (let i = list.length - 1; i >= 0; i--) {
      console.log('🟥 Deleting record via ORM:', list[i]);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(i, list);
    }

    console.log(
      '🟢 After clear (ORM state):',
      JSON.parse(JSON.stringify(list))
    );
  }
  allowOnlyDigits(event: KeyboardEvent): boolean {
    const charCode = event.which ? event.which : event.keyCode;
    if (charCode < 48 || charCode > 57) {
      event.preventDefault();
      return false;
    }
    return true;
  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "branchmasterlist";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams: { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null }
    );
  }

  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "branchmasterentry";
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

    let IsvalidDept: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
    const phoneRegex = /^\d{10}$/;
    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;

    const deliveryNo = oGbThis.oDataEntity?.branchHead?.DeliveryPhoneNo;
    const bookingNo = oGbThis.oDataEntity?.branchHead?.BookingPhoneNo;
    const emailId = oGbThis.oDataEntity?.branchHead?.EmailId;

    // Delivery Phone (optional)
    if (deliveryNo && !phoneRegex.test(deliveryNo.toString().trim())) {
      return 'Delivery Phone No (must be 10 digits)';
    }

    // Booking Phone (optional)
    if (bookingNo && !phoneRegex.test(bookingNo.toString().trim())) {
      return 'Booking Phone No (must be 10 digits)';
    }

    // Email (optional)
    if (emailId && !emailRegex.test(emailId.toString().trim())) {
      return 'Email ID (invalid format)';
    }

    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.branchHead?.BranchId, name: 'Branch Id' },
      { textValue: oGbThis.oDataEntity?.branchHead?.BranchName, name: 'Branch Name' },

      { textValue: oGbThis.oDataEntity?.branchHead?.CompanyName?.Text, codeValue: oGbThis.oDataEntity?.branchHead?.CompanyName?.Code, name: 'Company' },

      { textValue: oGbThis.oDataEntity?.branchHead?.Type?.Text, codeValue: oGbThis.oDataEntity?.branchHead?.Type?.Code, name: 'Branch Type' },

      { textValue: oGbThis.oDataEntity?.branchHead?.BranchRegion?.Text, codeValue: oGbThis.oDataEntity?.branchHead?.BranchRegion?.Code, name: 'Region' },

      { textValue: oGbThis.oDataEntity?.branchAddress[0].PrimaryAddress, name: 'Primary Address' },

      { textValue: oGbThis.oDataEntity?.branchHead?.BranchStatus?.Text, codeValue: oGbThis.oDataEntity?.branchHead?.BranchStatus?.Code, name: 'Branch Status' },

      { textValue: oGbThis.oDataEntity?.branchAddress[0].BranchArea?.Text, codeValue: oGbThis.oDataEntity?.branchAddress[0].BranchArea?.Code, name: 'Area' },

      { textValue: oGbThis.oDataEntity?.branchHead?.LinkLedger?.Text, codeValue: oGbThis.oDataEntity?.branchHead?.LinkLedger?.Code, name: 'Link Ledger' },

      //  { textValue: oGbThis.oDataEntity?.branchHead?.FmMainBranch?.Text, codeValue: oGbThis.oDataEntity?.branchHead?.FmMainBranch?.Code, name: 'Fm Main Branch' },
    ];

    for (const field of requiredFields) {

      const { textValue, codeValue, name } = field;

      if (
        textValue === undefined ||
        textValue === null ||
        textValue === '' ||
        textValue === 'Please select' ||
        textValue?.trim() === ''
      ) {
        return name;
      }

      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name;
      }
    }

    // ✅ Conditional validation for Controlling Branch
    const branchTypeText = oGbThis.oDataEntity?.branchHead?.Type?.Text?.toLowerCase();
    const controllingBranchCode = oGbThis.oDataEntity?.branchHead?.ControllingBranch?.Code;

    // If Branch Type is NOT "controlling branch" then make it mandatory
    if (branchTypeText !== 'controlling branch') {

      if (
        controllingBranchCode === undefined ||
        controllingBranchCode === null ||
        controllingBranchCode === -1 ||
        controllingBranchCode === 0 ||
        controllingBranchCode === "-1"
      ) {
        return 'Controlling Branch';
      }

    }

    const activeDepts = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.businessdepartments);

    if (!activeDepts || activeDepts.length === 0) {
      return 'Business Department';
    }

    return null;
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
ManageMisc = {
  setup: function (): void {
    let aPayTypeDropdownList: any[] = oGbThis.oAppDataLists['LR_PAYMENT_TYPES'], nIndexToDelete: number = 0;

    aPayTypeDropdownList.forEach(function (oPayTypeDataRecord: any, nIndex: number) {
      if (oPayTypeDataRecord.Code === '-1') { nIndexToDelete = nIndex; }
    });
    aPayTypeDropdownList.splice(nIndexToDelete, 1);
    oGbThis.oAppDataLists['LR_PAYMENT_TYPES'] = aPayTypeDropdownList;

    oGbThis.oDefaultColDef = {
      filter: true,
      floatingFilter: true,
      resizable: true,
      sortable: true,
      minWidth: 150,
      flex: 1
    };


  },
  // removeClickedBranch: function(sBranchRowId: string): void {
  //   let nWhichIndexToRemove: number = -1;


  //     oGbThis.oDataEntity.bookingagent.forEach(function (bagent: any, nIndex: number) {
  //       if (bagent.RowId.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
  //     });
  //     oGbThis.oDataEntity.bookingagent.splice(nWhichIndexToRemove, 1);  

  // },
  removeClickedBranch: function (index: number): void {

    const record = oGbThis.oDataEntity.bookingagent[index];

    if (!record) {
      return;
    }

    // ✅ ORM-safe delete
    oGbThis.oRafaiOrmWrapper.markDataRecordAsDeleted(record);

  }
  ,
  getReportSpParameters: function (): any {
    let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [],
      oInputParms: any = {
        sFromDate: oGbThis.sFromDate,
        sToDate: oGbThis.sToDate,
        sPayType: oGbThis.aSelectedPayTypes.join(),
        sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
        sFromBranches: '',
        sToBranches: ''
      };

    oGbThis.aSelectedFromBranches.forEach(function (bagent: any, nIndex: number) {
      aSelectedFromBranches.push(bagent.Code);
    });

    oGbThis.aSelectedToBranches.forEach(function (bagent: any, nIndex: number) {
      aSelectedToBranches.push(bagent.Code);
    });
    oInputParms.sFromBranches = aSelectedFromBranches.join();
    oInputParms.sToBranches = aSelectedToBranches.join();
    oInputParms.sPayType = oGbThis.aSelectedPayTypes.join();

    return oInputParms;
  }
}
function formatAuditDateForDisplay(raw: any): string {
  if (!raw) return '';

  let s = raw.toString().trim();
  if (!s || s === '0001-01-01T00:00:00') return '';   // guard against .NET default DateTime

  s = s.replace(' ', 'T');
  s = s.replace(/(\.\d{3})\d+/, '$1');

  const d = new Date(s);
  if (isNaN(d.getTime())) return '';

  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  const yyyy = d.getFullYear();

  return `${dd}-${mm}-${yyyy}`;
}