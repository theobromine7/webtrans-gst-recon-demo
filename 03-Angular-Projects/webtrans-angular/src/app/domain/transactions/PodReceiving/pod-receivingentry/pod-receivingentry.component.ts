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

let sGbComponentId = 'LGT_PODFWD';
let oGbThis: any;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';

@Component({
  selector: 'app-pod-receivingentry',
  templateUrl: './pod-receivingentry.component.html',
  styleUrls: ['./pod-receivingentry.component.css']
})

export class PodReceivingentryComponent implements OnInit {
  @ViewChildren('LrNo,Sender,Receiver,PodToBranch,PodFromBranch', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  lPageDataLoaded: Promise<boolean>;

  //agGrid
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 295,
  };


  oDataEntity: any;
  entityRowId: string = null;
  legacySessionId: any = null;
  sDetailEmptyRecord: any;
  oAppDataLists: any = {};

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

  ngOnInit(): void {
    oGbThis = this;

    console.log('sessiondata', oGbThis.oLogisticSessionData);

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
    });
    oGbThis.getEntryPageData();

  }

  onApplistDropchange(dp: string) {
    switch (dp) {
      case 'DOCUMENT_SENT':
        const DOCUMENT_SENT = oGbThis.oAppDataLists.DOCUMENT_SENT.find(
          (option) => option.Code === oGbThis.oDataEntity.PodForwardedHead?.TransportMode.Code
        );
        if (DOCUMENT_SENT) {
          oGbThis.oDataEntity.PodForwardedHead.TransportMode.Text = DOCUMENT_SENT.Text;
        }
        console.log('Transport Mode', oGbThis.oDataEntity.PodForwardedHead?.TransportMode.Code, oGbThis.oDataEntity.PodForwardedHead.TransportMode.Text);
        break;

      default:
    }
  }


  onGridReady(params: GridReadyEvent) {
    params.api.sizeColumnsToFit();
  }


  loadReceiptList() {

    let oDataInPackets = {
      context: 'getReceiptList'
    };
    oGbThis.oCommonService.getData(oDataInPackets).subscribe((response: any) => {

      if (response && response.ReceiptList) {
        oGbThis.oReceiptList = response.ReceiptList;
        // Bind data to AG Grid
        oGbThis.rowData = [...oGbThis.oReceiptList];
        oGbThis.nNoOfReceiptEntriedLoaded = oGbThis.rowData.length;
      }

    });
  }

  onClickBackToPodReceivingList1($event: any) {
    throw new Error('Method not implemented.');
  }

  onClickBackToPodReceivingList($event: any) {
    let sRoutePath: string = "PodReceivinglist";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
      {
        LegacySessionId: sGbLegacySessionId
      }, queryParamsHandling: null
    }
    );

  }


  onClickCancel() {
    throw new Error('Method not implemented.');
  }
  onClickSaveReceiving() {
    throw new Error('Method not implemented.');
  }



  // onSubmitForm(oEvent: any): void {
  //   // if (this.isSubmitting) {
  //   //   return;
  //   // }
  //   const invalidField = "";
  //   // if (invalidField !== "") {
  //   //   console.log(invalidField);
  //   //   ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
  //   //   this.isSubmitting = false;
  //   //   return;
  //   // }
  //   this.isSubmitting = true;
  //   let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),

  //     oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
  //     sContext = 'saveEntityGraph';
  //   console.log(sUserEntryEntityGraph);
  //   let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);
  //   if (confirm('Are you sure you want to Save Entry?')) {
  //     oGbThis.oRestApiService.getPostApiResponse('LGT_PODFWD', sContext, oDataInPackets, true, (oApiResponse: any) => {
  //       if (oApiResponse.Result < 0) {
  //         console.error(oApiResponse.ErrorMsg);
  //       } else {
  //         console.log("datapass", oApiResponse)
  //         oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
  //         console.log('Data saved successfully:', oApiResponse.DataOutPackets);


  //         this.oRouter.navigate(['PodReceivinglist'], {
  //           queryParams: {
  //             LegacySessionId: oGbThis.sGbLegacySessionId,

  //             message: 'Successful addition!',
  //           },
  //           queryParamsHandling: 'merge',
  //         });
  //       }
  //       this.isSubmitting = false;
  //     });
  //   } else {
  //     this.isSubmitting = false;
  //   }
  // }


  isSubmitting: boolean;

  onSubmitForm(oEvent: any): void {

    if (this.isSubmitting) {
      return;
    }
    // Get selected rows from AG Grid
    const selectedRows = this.agGrid.api.getSelectedRows();
    const today = new Date().toISOString().split('T')[0];

    // Update Received flag for each LR
    oGbThis.oDataEntity.PodForwardedDetails.forEach(detail => {

      const selected = selectedRows.find(x => x.RowId === detail.RowId);

      if (selected) {
        detail.Received = true;          // since DB column is BIT
        detail.ReceivedDate = today;
      }
      else {
        detail.Received = false;
        detail.ReceivedDate = null;
      }

    });

    oGbThis.isSubmitting = true;
    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);

    let oDataInPackets: any = { DataEntity: sUserEntryEntityGraph },
      sContext = 'saveEntityGraph';
    console.log("Final Data Sending in saveEntityGraph:", sUserEntryEntityGraph);
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity);


    if (confirm('Are you sure you want to Save Entry?')) {
      // Check if at least one record is not marked as delete (DBAction !== 3)
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        if (oApiResponse.Result < 0) {
          console.error(oApiResponse.ErrorMsg);
          //   const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          //  ManageMsgPanel.showScreenMessage(MsgType.Error, statusMessage, oGbThis);            
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, oGbThis);

        } else {
          console.log("datapass", oApiResponse);
          oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
          const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
          const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
          //confirm(oApiResponse.DataOutPackets["StatusMsg"]);
          console.log('Data saved successfully:', oApiResponse.DataOutPackets);
          //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
          let sRoutePath: string = "/PodReceivingentry";
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
            .afterClosed().subscribe(() => {
              if (sGbEntityRowId === '-1') {
                oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
                  oGbThis.oRouter.navigate(
                    [sRoutePath], {
                    queryParams: { EntityRowId: sGbEntityRowId, LegacySessionId: sGbLegacySessionId },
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

  onCheckboxChange(event: Event): void {
    const isChecked = (event.target as HTMLInputElement).checked;
    this.oDataEntity.PodForwardedHead.IsFinal = isChecked ? 1 : 0;

    // if (isChecked) {
    //   const today = new Date();
    //   const formattedDate = today.toISOString().split('T')[0]; // yyyy-MM-dd format for input[type="date"]
    //   oGbThis.oDataEntity.PodForwardedHead.ReceivedDate = formattedDate;
    // }
  }

  get isSaveDisabled(): boolean {
    const head = oGbThis.oDataEntity?.PodForwardedHead;
    return head?.RowId > -1 && head?.IsFinal === true;
  }

  get isFinalDisabled(): boolean {
    const head = oGbThis.oDataEntity?.PodForwardedHead;

    // disable if:
    // 1. checkbox is checked (true)
    // 2. OR already saved record (RowId != -1) AND checked
    return head?.IsFinal === true && head?.RowId !== -1;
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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.PodForwardedHead)) {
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
      case 'SelectLRNo':
      case 'SelectLRNoCombo':
        if ((oSearchDataSpec.UserSearchText.length > 0) && (oSearchDataSpec.ConfigId === 'SelectLRNoCombo')) {
          oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        }

        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectSender':
        break;
      case 'SelectReceiver':
        break;
      case 'SelectPodFromBr':
        break;
      case 'SelectPodToBr':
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
      case 'SelectLRNo': case 'SelectLRNoCombo':
        aSelectedRecords.forEach(oSelectedRecord => {

          oGbThis.podforwardeddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
          oGbThis.podforwardeddetailemptyrecord.RowId = UtilityService.getRandomRowId();

          oGbThis.podforwardeddetailemptyrecord.PodToLrHead.Code = oSelectedRecord.Code;
          oGbThis.podforwardeddetailemptyrecord.PodToLrHead.Text = oSelectedRecord.Text;
          oGbThis.addDetail();


        })
        sComboTargetId = 'LrNo';


        break;

      case 'SelectSender':
        oGbThis.oDataEntity.PodForwardedHead.SenderContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.SenderContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Sender';
        break;
      case 'SelectReceiver':
        oGbThis.oDataEntity.PodForwardedHead.ReceiverContact.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.ReceiverContact.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Receiver';
        break;
      case 'SelectPodFromBr':
        oGbThis.oDataEntity.PodForwardedHead.PodFromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.PodFromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'PodFromBranch';
        break;
      case 'SelectPodToBr':
        oGbThis.oDataEntity.PodForwardedHead.PodToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.PodForwardedHead.PodToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'PodToBranch';
        break;


      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }


  }

  onClickBackToPodForwardingList($event: any) {
    throw new Error('Method not implemented.');
  }

  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    console.log('getTollTaxDetailEntryPageData called with', sGbEntityRowId, typeof sGbEntityRowId);

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "DOCUMENT_SENT",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_PODFWD', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

      let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;
      console.log("fetching", oApiResponse);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log(oGbThis.oDataEntity, "oDataEntity");

      oGbThis.sDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["PodForwardedDetailEmptyRecord"]);
      oGbThis.podforwardeddetailemptyrecord = JSON.parse(JSON.stringify(oGbThis.sDetailEmptyRecord));
      console.log(oGbThis.podforwardeddetailemptyrecord);



      oGbThis.rowData = oGbThis.oDataEntity.PodForwardedDetails || [];
      //oGbThis.setupGridColumns();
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

  getGridData(): void {

    let details = oGbThis.oDataEntity?.PodForwardedDetails || [];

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
        checkboxSelection: true,
        headerCheckboxSelection: true,
        sortable: false,
        filter: false
      },

      {
        headerName: 'LR Number',
        field: 'PodToLrHead.Text',
        minWidth: 200
      },

     {
        headerName: 'Lr Date',
        field: 'LrDate',
        minWidth: 200  
      },

       {
        headerName: 'Billing Party',
        field: 'BillingParty.Text',
        minWidth: 200
      },
  {
        headerName: 'Consignor',
        field: 'Consignor.Text',
        minWidth: 200
      },
{
        headerName: 'Consignee',
        field: 'Consignee.Text',
        minWidth: 200
      },

      {
        headerName: 'From Branch',
        valueGetter: () =>
          oGbThis.oDataEntity?.PodForwardedHead?.PodFromBranch?.Text,
        minWidth: 200
      },

      {
        headerName: 'To Branch',
        valueGetter: () =>
          oGbThis.oDataEntity?.PodForwardedHead?.PodToBranch?.Text,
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

  // getSelectedRows() {
  //   const selectedRows = oGbThis.agGrid.api.getSelectedRows();
  //   console.log("Selected Rows", selectedRows);
  // }

  getSelectedRows() {

    const selectedRows = oGbThis.agGrid.api.getSelectedRows();

    console.log("Selected Rows", selectedRows);

    const today = new Date().toISOString().split('T')[0];

    selectedRows.forEach(row => {
      row.Received = 1;
      row.ReceivedDate = today;
    });

  }

  onSelectionChanged() {

    const selectedRows = this.agGrid.api.getSelectedRows();
    const today = new Date().toISOString().split('T')[0];

    this.oDataEntity.PodForwardedDetails.forEach(detail => {

      const selected = selectedRows.find(x => x.RowId === detail.RowId);

      if (selected) {
        detail.Received = true;
        detail.ReceivedDate = today;
      }
      else {
        detail.Received = false;
        detail.ReceivedDate = null;
      }

    });

    console.log("Updated Details", this.oDataEntity.PodForwardedDetails);
  }
  formatHeaderName(key: string): string {
    return key.replace(/([A-Z])/g, ' $1').replace(/^./, str => str.toUpperCase());
  }

}


let ManageMsgPanel: any = {};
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

