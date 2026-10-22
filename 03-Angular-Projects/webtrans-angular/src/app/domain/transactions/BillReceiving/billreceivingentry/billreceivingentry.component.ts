import { Component, ElementRef, Input, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
//import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ChangeDetectorRef, SimpleChanges } from '@angular/core';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
let ManageMsgPanel: any = {};
let sGbLegacySessionId: string = '';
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

let oGbThis: any;
let sGbEntityRowId: string = '';

@Component({
  selector: 'app-billreceivingentry',
  templateUrl: './billreceivingentry.component.html',
  styleUrls: ['./billreceivingentry.component.css']
})
export class BillreceivingentryComponent implements OnInit {

  lPageDataLoaded: Promise<boolean>;

 oAppDataLists: any = {};
  isSubmitting: boolean;
  oDataEntity: any;
  onClickCancel() {
    throw new Error('Method not implemented.');
  }
  onClickSaveReceiving() {
    throw new Error('Method not implemented.');
  }

  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    const invalidField = "";
    // if (invalidField !== "") {
    //   console.log(invalidField);
    //   ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
    //   this.isSubmitting = false;
    //   return;
    // }
    this.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

      oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log(sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
    if (confirm('Are you sure you want to Save Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse('LGT_BILLFWD', sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
        } else {
          console.log("datapass", oApiResponse)
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);


          this.oRouter.navigate(['BillReceivinglist'], {
            queryParams: {
              LegacySessionId: sGbLegacySessionId,

              message: 'Successful addition!',
            },
            queryParamsHandling: 'merge',
          });
        }
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }
  onCheckboxChange(event: Event): void {
    const isChecked = (event.target as HTMLInputElement).checked;
    this.oDataEntity.BillForwardedHead.Received = isChecked ? 1 : 0;

    if (isChecked) {
      const today = new Date();
      const formattedDate = today.toISOString().split('T')[0]; // yyyy-MM-dd format for input[type="date"]
      oGbThis.oDataEntity.BillForwardedHead.ReceivedEntryDate = formattedDate;
    }
  }

   onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DOCUMENT_SENT':
        const DOCUMENT_SENT = oGbThis.oAppDataLists.DOCUMENT_SENT.find(
          (option) => option.Code === oGbThis.oDataEntity.BillForwardedHead?.TransportMode.Code
        );
        if (DOCUMENT_SENT) {
          oGbThis.oDataEntity.BillForwardedHead.TransportMode.Text = DOCUMENT_SENT.Text;
        }
        console.log('Transport Mode', oGbThis.oDataEntity.BillForwardedHead?.TransportMode.Code, oGbThis.oDataEntity.BillForwardedHead.TransportMode.Text);
        break;

      default:
    }
  }


  onClickBackToBillReceivingList($event: any) {
    let sRoutePath: string = "BillReceivinglist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );
  }
  entityRowId: string = null;
  legacySessionId: any = null;
  sDetailEmptyRecord: any;
  lIsForwarded: boolean = false;

  lIsRecordLocked: boolean = false;

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private cd: ChangeDetectorRef
  ) { }

  @ViewChildren('ChallenNo,Sender,Receiver,BillToBranch,BillFromBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 295,
  };

  ngOnInit(): void {
    oGbThis = this;
    if (oGbThis.entityRowId != null && oGbThis.legacySessionId != null) {
      sGbEntityRowId = this.entityRowId;
      oGbThis.sGbLegacySessionId = this.legacySessionId;


      // Pre-fill tripId and vehicleNo for new entries
      //   if (!this.oDataEntity) this.oDataEntity = {};
      //   if (!this.oDataEntity.TripId2TripHead) {
      //     this.oDataEntity.TripId2TripHead = { Code: null, Text: '' };
      // }
      //   // Assuming you pass vehicleNo as Input to modaloData
      //   this.oDataEntity.TripId2TripHead.Code=this.tripid;
      //   this.oDataEntity.TripId2TripHead.Text=this.triptext;

      console.log('next target', sGbEntityRowId);
      oGbThis.getEntryPageData();
    }
    // Fallback: Read from query params if not coming from modal
    else {
      oGbThis.oActivatedRoute.queryParams.subscribe(params => {
        sGbEntityRowId = params['EntityRowId'] || '-1';
        sGbLegacySessionId = params['LegacySessionId'] || '';

        // Pre-fill tripId if needed


        oGbThis.getEntryPageData();
      });
    }
  }
  nComboSetupStage: number = 0;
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
      case 'SelectChallenNo': case 'SelectChallenNoCombo':
        if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectChallenNoCombo')) {
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        }


        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectSender':
        break;
      case 'SelectReceiver':
        break;
      case 'SelectBillFromBr':
        break;
      case 'SelectBillToBr':
        break;
      // case 'SelectToBranchForRoute':
      // ////  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      //   case 'SelectVisitingBranchToSite':
      //    // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //     break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }
    // console.log(this.podforwardeddetailemptyrecord,"yo");
    switch (sSearchDataConfigId) {
      case 'SelectChallenNo': case 'SelectChallenNoCombo':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        aSelectedRecords.forEach(oSelectedRecord => {

          oGbThis.billforwardeddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
          oGbThis.billforwardeddetailemptyrecord.RowId = UtilityService.getRandomRowId();

          oGbThis.billforwardeddetailemptyrecord.BillToChallenHeadSales.Code = oSelectedRecord.Code;
          oGbThis.billforwardeddetailemptyrecord.BillToChallenHeadSales.Text = oSelectedRecord.Text;
          oGbThis.addDetail();
          sComboTargetId = 'ChallenNo';
        })

        break;
      case 'SelectSender':
        oGbThis.oDataEntity.BillForwardedHead.SenderContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.SenderContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDataEntity.BillForwardedHead.ReceiverContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.ReceiverContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;
      case 'SelectBillFromBr':
        oGbThis.oDataEntity.BillForwardedHead.BillFromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.BillFromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillFromBranch';
        break;
      case 'SelectBillToBr':
        oGbThis.oDataEntity.BillForwardedHead.BillToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.BillForwardedHead.BillFromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'BillToBranch';
        break;


      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }


  }
  onGridReady(params: GridReadyEvent) {
    params.api.sizeColumnsToFit();
  }
  getGridData(): void {

    let details = oGbThis.oDataEntity?.BillForwardedDetails || [];

    if (!details.length) {
      oGbThis.rowData = [];
      return;
    }
    const excludeFields = ['ParentRowId', 'RowId'];

    const dynamicCols: ColDef[] = Object.keys(details[0])
      .filter(key => !excludeFields.includes(key))
      .map((key) => {

        const isDate = oGbThis.isDateColumn ? oGbThis.isDateColumn(key) : false;

        return {
          headerName: oGbThis.formatHeaderName ? oGbThis.formatHeaderName(key) : key,
          field: key,

          valueFormatter: isDate
            ? (params) => oGbThis.oRafaiOrmWrapper.formatDisplayDate(params.value)
            : undefined,
        };
      });

    oGbThis.columnDefs = [
      // {
      //   headerName: 'Select All',
      //   field: 'select',
      //   width: 60,
      //   minWidth: 60,
      //   pinned: 'left',
      //   checkboxSelection: true,
      //   headerCheckboxSelection: true,
      //   headerCheckboxSelectionFilteredOnly: false,
      //   sortable: false,
      //   filter: false
      // },

      // ...dynamicCols



      {
        headerName: 'Select Phycally received',
        width: 120,
        pinned: 'left',

        checkboxSelection: () => !oGbThis.lIsRecordLocked,
        headerCheckboxSelection: !oGbThis.lIsRecordLocked,

        sortable: false,
        filter: false
      },

      {
        headerName: 'Challen Number',
        field: 'BillToChallenHeadSales.Text',
        minWidth: 200
      },
         {
        headerName: 'Invoice Date',
        field: 'InvoiceDate',
        minWidth: 200
      },
         {
        headerName: 'Billing Party',
        field: 'BillingParty.Text',
        minWidth: 200
      },
            {
        headerName: 'Invoice Value',
        field: 'InvoiceValue',
        minWidth: 200
      },

      {
        headerName: 'From Branch',
        valueGetter: () =>
          oGbThis.oDataEntity?.BillForwardedHead?.BillFromBranch?.Text,
        minWidth: 200
      },

      {
        headerName: 'To Branch',
        valueGetter: () =>
          oGbThis.oDataEntity?.BillForwardedHead?.BillToBranch?.Text,
        minWidth: 200
      },

      {
        headerName: 'Remarks',
        field: 'Remarks',
        minWidth: 200
      }

    ];


    oGbThis.rowData = details;

    setTimeout(() => {

      // Auto select rows where Received = true
      oGbThis.agGrid.api.forEachNode((node) => {
        if (node.data?.Received === true) {
          node.setSelected(true);
        }
      });

      // Auto-size columns
      const allCols =
        oGbThis.agGrid?.columnApi?.getAllColumns()?.map(col => col.getColId()) || [];

      oGbThis.agGrid?.columnApi?.autoSizeColumns(allCols, false);

    }, 200);

  }

  //   onSelectionChanged() {

  //   const selectedRows = this.agGrid.api.getSelectedRows();
  //   const today = new Date().toISOString().split('T')[0];

  //   this.oDataEntity.BillForwardedDetails.forEach(detail => {

  //     const selected = selectedRows.find(x => x.RowId === detail.RowId);

  //     if (selected) {
  //       detail.Received = true;
  //       detail.ReceivedDate = today;
  //     } 
  //     else {
  //       detail.Received = false;
  //       detail.ReceivedDate = null;
  //     }

  //   });

  //   console.log("Updated Details", this.oDataEntity.BillForwardedDetails);
  // }
  onSelectionChanged() {

    const selectedRows = this.agGrid.api.getSelectedRows();
    const today = new Date().toISOString().split('T')[0];

    // First reset all
    this.oDataEntity.BillForwardedDetails.forEach(detail => {
      detail.Received = false;
      detail.ReceivedDate = null;
    });

    // Then mark only selected
    selectedRows.forEach(selected => {

      const detail = this.oDataEntity.BillForwardedDetails.find(
        x => x.RowId === selected.RowId
      );

      if (detail) {
        detail.Received = true;
        detail.ReceivedDate = today;
      }

    });

    console.log("Updated Details", this.oDataEntity.BillForwardedDetails);
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    console.log('getTollTaxDetailEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DOCUMENT_SENT",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_BILLFWD', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      const receivedValue = oGbThis.oDataEntity?.BillForwardedHead?.Received;

      oGbThis.lIsRecordLocked =
        receivedValue === true ||
        receivedValue === 1 ||
        receivedValue === '1' ||
        receivedValue === 'true';
      console.log(oGbThis.oDataEntity, "yo");


      oGbThis.sDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["BillForwardedDetailEmptyRecord"]);
      oGbThis.billreceiveddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));

      console.log(oGbThis.billforwardeddetailemptyrecord)
      oGbThis.getGridData();

      if (sGbEntityRowId == '-1') {

        // oGbThis.oDataEntity.CreateUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.CreateDate= oGbThis.Currentdatetime;







      }
      else {
        //lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.partyMaster);
        // oGbThis.oDataEntity.ModifyUser = oGbThis.oLogisticSessionData.LoginUser.Code;
        // oGbThis.oDataEntity.ModifyDate = oGbThis.Currentdatetime;


      }

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      if (oGbThis.oDataEntity?.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
        sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";

      }
      else if (oGbThis.oDataEntity?.DataState) {
        lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.routeMaster);
        sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";

      }
      else {
        sLoadMsg = "Route data not found or incomplete.";
      }

      sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";
    });
  }


}
