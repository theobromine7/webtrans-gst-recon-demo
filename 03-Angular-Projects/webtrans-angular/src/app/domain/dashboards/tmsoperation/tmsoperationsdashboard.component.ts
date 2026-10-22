import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, ViewContainerRef, QueryList, AfterContentChecked } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { GridReportParameters, GridReportApiContext } from 'src/app/framework/core/core-models';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef, ICellRendererParams } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import {
  BaseBranch, SiteBranch, ColumnDrilldownSpec, DashboardPortletApiParms, ReportViewColumn,
  DashboardPortletConfig, ReportDashboardDataConfig
} from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';
import Chart from 'chart.js/auto';
import { ChartData, ChartType } from 'chart.js';
import { FLOAT } from 'html2canvas/dist/types/css/property-descriptors/float';

/*
  import { ShipmentdataComponent } from 'src/app/Components/dashboardportlets/shipmentdata/shipmentdata.component';
  import { ShipmenttrendComponent } from 'src/app/Components/dashboardportlets/shipmenttrend/shipmenttrend.component';
	
  interface TmsOpsPortlet {
    portletName: string;
    containerRef: ViewContainerRef
  }

  const COMPONENTS: Record<string, any> = {
    shipmentdata: ShipmentdataComponent,
    shipmenttrend: ShipmenttrendComponent
  };	
*/

let oGbThis: any = null;
let sGbComponentId = 'LGT_DASHBOARDS_ALL';
let sGbDashboardId = 'tms_operations';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
  selector: 'app-tmsoperationsdashboard',
  templateUrl: './tmsoperationsdashboard.component.html',
  styleUrls: ['./tmsoperationsdashboard.component.css']
})

export class TmsoperationsdashboardComponent implements OnInit, AfterContentChecked {
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
    private oWaitDialogService: WaitDialogService
  ) { }


  //  @ViewChild('dynShipmentData', { read: ViewContainerRef, static: false }) dynShipmentData!: ViewContainerRef;
  //  @ViewChild('dynShipmentTrend', { read: ViewContainerRef, static: false }) dynShipmentTrend!: ViewContainerRef;
  @ViewChild('drilldownDialog', { read: ViewContainerRef, static: false }) drilldownDialog!: ViewContainerRef;


  lPageDataLoaded: Promise<boolean>;
  nPagePortletsCount: number = 2;

  lAllConainersInitialized: boolean = false;
  lInitialPortletsDataLoadApiInProcess: boolean = false;
  lInitialPortletsDataLoadDone: boolean = false;

  oDashboardConfigMetaData: ReportDashboardDataConfig = null;
  oDashboardTitles: any = {};
  oDashboardPortletData: any = {};
  aDashboardPortletApiParms: DashboardPortletApiParms[] = [];


  oShipmentTrendChart: any = null;
  oGodownStockChart: any = null;
  oBranchTargetChart: any = null;
  oKPIChart: any = null;
  
  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
    oGbThis.getTmsOpsDashboardPageData();
  }

  getTmsOpsDashboardPageData(): void {
    let sContext = 'getDashboardPageData', oDataInPackets: any = { "DashboardId": sGbDashboardId };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
      oGbThis.oLogisticSessionData = oRefinedSessionData;

      oGbThis.oDashboardConfigMetaData = JSON.parse(oApiResponse.DataOutPackets['DashboardConfigMetaData']);
      oGbThis.aDashboardPortletApiParms = JSON.parse(oApiResponse.DataOutPackets['DashboardPortletApiParms']);

      console.log(
        'getTmsOpsDashboardPageData() 02 Portlet Ids list sizes = [{0}],[{1}],[{2}]'
          .replace('{0}', oGbThis.oDashboardConfigMetaData.dashboardPortletsConfig.length)
          .replace('{1}', oGbThis.aDashboardPortletApiParms.length)
          .replace('{2}', JSON.stringify(oGbThis.oDashboardConfigMetaData.dashboardPortletsConfig[0]))
      );

      /* to avoid hard coding at least in few more places */
      oGbThis.oDashboardTitles['tms_base_statistics'] = GlobalDomainUtilityService.getPortletTitleById('tms_base_statistics', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_shipment_trend'] = GlobalDomainUtilityService.getPortletTitleById('tms_shipment_trend', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_godown_stock'] = GlobalDomainUtilityService.getPortletTitleById('tms_godown_stock', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_parked_vehicles'] = GlobalDomainUtilityService.getPortletTitleById('tms_parked_vehicles', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_expected_vehicles'] = GlobalDomainUtilityService.getPortletTitleById('tms_expected_vehicles', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_operational_alerts'] = GlobalDomainUtilityService.getPortletTitleById('tms_operational_alerts', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_branch_target'] = GlobalDomainUtilityService.getPortletTitleById('tms_branch_target', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_billing_statistics'] = GlobalDomainUtilityService.getPortletTitleById('tms_billing_statistics', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_recovery_statistics'] = GlobalDomainUtilityService.getPortletTitleById('tms_recovery_statistics', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_kpi_statistics'] = GlobalDomainUtilityService.getPortletTitleById('tms_kpi_statistics', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_costing_statistics'] = GlobalDomainUtilityService.getPortletTitleById('tms_costing_statistics', oGbThis.oDashboardConfigMetaData);
      oGbThis.oDashboardTitles['tms_payable_statistics'] = GlobalDomainUtilityService.getPortletTitleById('tms_payable_statistics', oGbThis.oDashboardConfigMetaData);

      oGbThis.lPageDataLoaded = Promise.resolve(true);
    });
  }

  ngAfterViewChecked() {
    oGbThis.lAllConainersInitialized = oGbThis.isAllPortletContainerInitialized();
  }

  ngAfterContentChecked(): void {
    if (!oGbThis.lAllConainersInitialized) {
      oGbThis.lAllConainersInitialized = oGbThis.isAllPortletContainerInitialized();

    } else if ((oGbThis.lPageDataLoaded) && (!oGbThis.lInitialPortletsDataLoadApiInProcess) && (!oGbThis.lInitialPortletsDataLoadDone)) {
      oGbThis.lInitialPortletsDataLoadApiInProcess = true;
      oGbThis.getTmsOpsDashboardPortletsData();
    }
  }

  isAllPortletContainerInitialized(): boolean {
    return (oGbThis.drilldownDialog) ? true : false;
  }

  getTmsOpsDashboardPortletsData(sPortletIds: string): void {
    let sContext = 'getDashboardPorletsData', oDataInPackets: any = {
      "DashboardId": sGbDashboardId, "DashboardPortletApiParms": ""
    };
    let aPortletApiParms: DashboardPortletApiParms[] = [],
      aClickedPortletIds: string[] = (sPortletIds) ? sPortletIds.split(',') : [],
      lCallApiForAllPortlets: boolean = (aClickedPortletIds.length === 0) ? true : false,
      aRefreshedPortletIds: string[] = [];

    console.log('getTmsOpsDashboardPortletsData() 01 call context data load for all portlets (true) or just clicked? (false) = ' + lCallApiForAllPortlets);

    oGbThis.aDashboardPortletApiParms.forEach(function (oDashboardPortletApiParms: DashboardPortletApiParms): void {
      let oPortletApiParms: DashboardPortletApiParms = new DashboardPortletApiParms("", "", "", "", ""),
        lCallApiForThisPortlet: boolean = (lCallApiForAllPortlets) ? true : (aClickedPortletIds.indexOf(oDashboardPortletApiParms.PortletId) > -1);

      if (lCallApiForThisPortlet) {
        aPortletApiParms.push(oDashboardPortletApiParms);
        aRefreshedPortletIds.push(oDashboardPortletApiParms.PortletId);
      }
    });
    oDataInPackets.DashboardPortletApiParms = JSON.stringify(aPortletApiParms);
    console.log('getTmsOpsDashboardPortletsData() 02 dispatched with ' + aRefreshedPortletIds.join());

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let aRefreshDataForPortlets: string[] = Object.keys(oApiResponse.oDataOutPackets);
      oGbThis.lInitialPortletsDataLoadDone = true;

      aRefreshDataForPortlets.forEach(function (sPortletId: string) {
        oGbThis.oDashboardPortletData[sPortletId] = oApiResponse.oDataOutPackets[sPortletId];
      });
      ManageStandard.setup();
      console.log("JSON.stringify(oGbThis.oDashboardPortletData['tms_parked_vehicles']) " + JSON.stringify(oGbThis.oDashboardPortletData['tms_expected_vehicles']));
    });
  }

  onRefreshPortletData(oEvent: any, sPortletId: string) {
    oGbThis.getTmsOpsDashboardPortletsData(sPortletId);
  }

  processChartOnClick(oEvent: Event, sPortletId: string, oChart: Chart) {
    let aClickedDataPoints = oChart.getElementsAtEventForMode(oEvent, 'nearest', { intersect: true }, true),
      oClickedPoint: any = {}, nDataSetIndex: number = -1, sClickedChartTitle: string = '',
      nDataRowIndex: number = -1, sClickedLabel: string = '', sClickedDataValue: string = '',
      sDebugMsg: string = "[nDataSetIndex = '{0}'][sClickedChartTitle = '{1}'][nDataRowIndex = '{2}'][sClickedLabel = '{3}'][sClickedDataValue = '{4}']";

    // Check if any data points were clicked
    if (aClickedDataPoints.length > 0) {
      oClickedPoint = aClickedDataPoints[0];

      nDataSetIndex = oClickedPoint.datasetIndex;
      sClickedChartTitle = oChart.data.datasets[nDataSetIndex].label;

      nDataRowIndex = oClickedPoint.index;
      sClickedLabel = oChart.data.labels[nDataRowIndex].toString();
      sClickedDataValue = oChart.data.datasets[nDataSetIndex].data[nDataRowIndex].toString();

      sDebugMsg = sDebugMsg
        .replace('{0}', nDataSetIndex.toString())
        .replace('{1}', sClickedChartTitle)
        .replace('{2}', nDataRowIndex.toString())
        .replace('{3}', sClickedLabel)
        .replace('{4}', sClickedDataValue);

      console.log('processChartOnClick() ' + sDebugMsg);
      ManageStandard.processLowLevelDrilldownClick(sPortletId, oGbThis.oDashboardPortletData[sPortletId], nDataRowIndex, sClickedDataValue, oChart);
    } else {
      console.log('processChartOnClick() Generic click on area no exact chart point got clicked');
    }
  }

  processHighLevelDrilldownClick(oEvent: Event, sWhichPortlet: string) {
    let aPortletData: any[] = oGbThis.oDashboardPortletData[sWhichPortlet];
    ManageStandard.processHighLevelDrilldownClick(oEvent, sWhichPortlet, aPortletData);
  }

  processLowLevelDrilldownClick(oEvent: Event, sWhichPortlet: string, nDataRowIndex: number, sClickedValue: string, oChart: Chart) {
    let aPortletData: any[] = oGbThis.oDashboardPortletData[sWhichPortlet];
    ManageStandard.processLowLevelDrilldownClick(sWhichPortlet, aPortletData, nDataRowIndex, sClickedValue, oChart);
  }
}

ManageStandard = {
  setup: function (): void {
    ManageStandard.createShipmentTrendChart('tms_shipment_trend');
    ManageStandard.createGodownStockChart('tms_godown_stock');
    ManageStandard.createBranchTargetChart('tms_branch_target');
    ManageStandard.createKPIChart('tms_kpi_statistics');

    
  },
  createShipmentTrendChart: function (sPortletId: string): void {
    if (oGbThis.oShipmentTrendChart) {
      oGbThis.oShipmentTrendChart.destroy();
    }
    oGbThis.oShipmentTrendChart = new Chart("ShipmentTrendChart", {
      type: 'bar', //this denotes tha type of chart

      data: {
        labels: oGbThis.oDashboardPortletData[sPortletId].map(row => row.month_name),
        datasets: [
          {
            label: oGbThis.oDashboardTitles[sPortletId],
            data: oGbThis.oDashboardPortletData[sPortletId].map(row => row.gc_count),
            backgroundColor: '#00ace6'
          }
        ]
      },
      options: {
        aspectRatio: 2.5,
        plugins: { legend: { display: false } },
        onClick: (oEvent: any) => {
          oGbThis.processChartOnClick(oEvent, sPortletId, oGbThis.oShipmentTrendChart);
        }
      }
    });
  },
  createGodownStockChart: function (sPortletId: string): void {
    if (oGbThis.oGodownStockChart) {
      oGbThis.oGodownStockChart.destroy();
    }
    oGbThis.oGodownStockChart = new Chart("GodownStockChart", {
      type: 'bar', //this denotes tha type of chart

      data: {
        labels: oGbThis.oDashboardPortletData[sPortletId].map(row => row.gc_status_text),
        datasets: [
          {
            label: oGbThis.oDashboardTitles[sPortletId],
            data: oGbThis.oDashboardPortletData[sPortletId].map(row => row.gc_count),
            backgroundColor: '#00ace6'
          }
        ]
      },
      options: {
        aspectRatio: 2.5,
        plugins: { legend: { display: false } },
        onClick: (oEvent: any) => {
          oGbThis.processChartOnClick(oEvent, sPortletId, oGbThis.oGodownStockChart);
        }
      }
    });
  },
  createBranchTargetChart: function (sPortletId: string): void {
    if (oGbThis.oBranchTargetChart) {
      oGbThis.oBranchTargetChart.destroy();
    }
    oGbThis.oBranchTargetChart = new Chart("BranchTargetChart", {
      type: 'bar', //this denotes tha type of chart

      data: {
        labels: oGbThis.oDashboardPortletData[sPortletId].map(row => row.month_target),

        datasets: [
          {
            label:  oGbThis.oDashboardTitles[sPortletId],
            data: oGbThis.oDashboardPortletData[sPortletId].map(row => row.remaining),
            backgroundColor: '#00ace6'
          }
        ]


      },
      options: {
        aspectRatio: 2.5,
        plugins: { legend: { display: false } },
        onClick: (oEvent: any) => {
          oGbThis.processChartOnClick(oEvent, sPortletId, oGbThis.oBranchTargetChart);
        }
      }
    });
  },

   createKPIChart: function (sPortletId: string): void {
    if (oGbThis.oKPIChart) {
      oGbThis.oKPIChart.destroy();
    }
    oGbThis.oKPIChart = new Chart("oKPIChart", {
      type: 'bar', //this denotes tha type of chart

      data: {
        labels: oGbThis.oDashboardPortletData[sPortletId].map(row => row.title),

        datasets: [
          {
            label: oGbThis.oDashboardTitles[sPortletId],
            data: oGbThis.oDashboardPortletData[sPortletId].map(row => row.value),
            backgroundColor: '#00ace6'
          }
        ]


      },
      options: {
        aspectRatio: 2.5,
        plugins: { legend: { display: false } },
        onClick: (oEvent: any) => {
          oGbThis.processChartOnClick(oEvent, sPortletId, oGbThis.oKPIChart);
        }
      }
    });
  },
  processHighLevelDrilldownClick(sWhichPortlet: string, aPortletData: any[]) {
    let sDebugMsg: string = "[sWhichPortlet = '{0}'],[aPortletData length '{1}'][aPortletData[0] keys '{2}']";

    sDebugMsg = sDebugMsg
      .replace('{0}', sWhichPortlet)
      .replace('{1}', aPortletData.length.toString())
      .replace('{2}', (aPortletData.length > 0 ? Object.keys(aPortletData[0]).join() : 'empty portlet data'));
    console.log('ManageStandard.processHighLevelDrilldownClick() ' + sDebugMsg);
    const rawData = localStorage.getItem('LegacySessionData');
  const sessionData = rawData ? JSON.parse(rawData) : {};
 const sessionId = sessionData?.LegacySessionId ?? '';
const allowedPortlets = [
  'tms_godown_stock',
  'tms_billing_statistics',
  'tms_costing_statistics'
];

const Reidirect = allowedPortlets.includes(aPortletData.toString()) ? 1 : 0;
  const url = oGbThis.oRouter.serializeUrl(
    oGbThis.oRouter.createUrlTree(
      ['TmsSubReports'],
      {
        queryParams: {
          LegacySessionId: sessionId,
          sGbDashboardId:aPortletData.toString()
        }
      }
    )
  );
if (Reidirect )
{
  window.open(url, '_blank');
}
  },
  processLowLevelDrilldownClick(sWhichPortlet: string, aPortletData: any[], nDataRowIndex: number, sClickedValue: string, oChart: Chart) {
    let sDebugMsg: string = "[sWhichPortlet = '{0}'][nDataRowIndex = '{1}'][sClickedDataValue = '{2}']";

    sDebugMsg = sDebugMsg
      .replace('{0}', sWhichPortlet)
      .replace('{1}', nDataRowIndex.toString())
      .replace('{2}', sClickedValue);
    console.log('ManageStandard.processLowLevelDrilldownClick() ' + sDebugMsg);
  }
}