import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

const COMPONENT_ID = 'LGT_SUBMISSION';

@Component({
  selector: 'app-submission-list',
  templateUrl: './SubmissionList.component.html',
  styleUrls: ['./SubmissionList.component.css']
})
export class SubmissionListComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;

  sGbLegacySessionId = '';
  lIsShowOpenSubmissionList = true;
  sUmbrellaSearchText = '';
  lIsProcessEnterKey = true;
  nNoOfSubmissionEntriedLoaded = 0;
  rowData: any[] = [];
  columnDefs: ColDef[] = [];
  defaultColDef: ColDef = {
    floatingFilter: true,
    resizable: true,
    sortable: true,
    filter: true,
    minWidth: 150
  };

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar
  ) { }

  ngOnInit(): void {
    this.oActivatedRoute.queryParams.subscribe(params => {
      this.sGbLegacySessionId = params['LegacySessionId'] || '';
    });
    this.getSubmissionListData();
  }

  ngAfterViewChecked(): void {
    if (this.lIsShowOpenSubmissionList) {
      $('#OpenSubmissionViewList').removeClass('add-pointer');
      $('#ClosedSubmissionViewList').addClass('add-pointer');
    } else {
      $('#OpenSubmissionViewList').addClass('add-pointer');
      $('#ClosedSubmissionViewList').removeClass('add-pointer');
    }
  }

  onClickTab(oEvent: any): void {
    const clickedTabId = oEvent.currentTarget.id;
    const showOpen = clickedTabId === 'OpenSubmissionViewList';

    if (this.lIsShowOpenSubmissionList !== showOpen) {
      this.lIsShowOpenSubmissionList = showOpen;
      this.rowData = [];
      this.getSubmissionListData();
    }
  }

  onSearchSubmissionEntries(): void {
    this.lIsProcessEnterKey = false;
    this.getSubmissionListData();
  }

  onSearchClick(): void {
    this.getSubmissionListData();
  }

  onClickGoToSumbissionEntry(sEntityRowId: number | string): void {
    this.oRouter.navigate(['SubmissionEntry'], {
      queryParams: {
        LegacySessionId: this.sGbLegacySessionId,
        EntityRowId: sEntityRowId
      }
    });
  }

  getSubmissionListData(): void {
    const searchParams = {
      sUmbrellaSearchText: this.sUmbrellaSearchText.trim(),
      lIsShowOpenSubmissionList: this.lIsShowOpenSubmissionList.toString()
    };
    const dataInPackets = {
      SubmissionViewListSearchParms: JSON.stringify(searchParams)
    };

    this.oRestApiService.getPostApiResponse(
      COMPONENT_ID,
      'GetViewList',
      dataInPackets,
      true,
      (apiResponse: any) => {
        const submissionPacket = apiResponse?.DataOutPackets?.['SubmissionList'];
        const result = submissionPacket ? JSON.parse(submissionPacket) : [];

        this.rowData = Array.isArray(result) ? result : [];
        this.nNoOfSubmissionEntriedLoaded = this.rowData.length;
        this.lIsProcessEnterKey = true;
        this.setupGridColumns();
      }
    );
  }

  setupGridColumns(): void {
    this.columnDefs = [
      {
        headerName: 'Action',
        field: 'edit',
        width: 70,
        minWidth: 70,
        maxWidth: 70,
        pinned: 'left',
        cellRenderer: () => `
          <span style="cursor: pointer;">
            <i class="mdi mdi-pencil text-primary" title="View / Edit"></i>
          </span>`,
        onCellClicked: params => this.onClickGoToSumbissionEntry(params.data?.RowId),
        sortable: false,
        filter: false,
        floatingFilter: false
      },
      { headerName: 'Submission ID', field: 'SubmissionID' },
      { headerName: 'Date', field: 'SubmissionDate' },
      { headerName: 'Party', field: 'Party' },
      { headerName: 'Sender', field: 'Sender' },
      { headerName: 'Receiver Name', field: 'ReceiverName' },
      { headerName: 'Receiver No', field: 'ReceiverNo' },
      { headerName: 'Remark', field: 'Remark' },
      { headerName: 'Acknowledgement Date', field: 'AcknowledgementDate' },
      { headerName: 'Status', field: 'Status' }
    ];

    setTimeout(() => {
      const allColumns = this.agGrid?.columnApi?.getAllColumns()?.map(column => column.getColId()) || [];
      if (allColumns.length > 0) {
        this.agGrid.columnApi.autoSizeColumns(allColumns, false);
      }
    }, 200);
  }

  handleExportList(): void {
    this.oRafaiMimetypeHandlar.exportToCSV(this.rowData, 'SubmissionList');
  }
}
