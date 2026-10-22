import { Chart, registerables } from 'chart.js';

import { Component, OnInit, Renderer2, ViewChild, ViewChildren, ElementRef, QueryList } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LogisticSessionData, ObjectReference } from 'src/app/framework/core/core-models';
import { ColDef, GridReadyEvent } from 'ag-grid-community';
import { AgGridAngular } from 'ag-grid-angular';
import { RafaiMimetypeHandlar } from '../../../framework/core/rafaiMimeTypeHandlar-service';
import { DomSanitizer } from '@angular/platform-browser';
import { buildLegacyUrl } from '../../../framework/core/legacy-navigation.utils';


let sGbComponentId = 'LGT_TOOLS';
let oGbThis: any = null;
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-operationaldashboard',
  templateUrl: './operationaldashboard.component.html',
  styleUrls: ['./operationaldashboard.component.css']
})
export class OperationaldashboardComponent implements OnInit {
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  columnDefs: ColDef[] = [];
  rowData: any[] = [];
  defaultColDef: ColDef = {
    floatingFilter: false,
    resizable: true,
    sortable: true,
    filter: false,
    minWidth: 300,
  };
  selectedStockStatus: string = "";
  sGbLegacySessionId: string = '';

  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  searchText: string = '';
  barChart: any;
  pieChart: any;
  parkedVehicles: any[] = [];
  selectedSummaryCard: string = '';
  selectedCardStatuses: string[] = [];

  totalOprCount: number = 0;
  totalGodownStock: number = 0;
  totalShipmentcount: number = 0;
  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
        private _sanitizer: DomSanitizer,  
    public oRafaiMimetypeHandlar: RafaiMimetypeHandlar) {
    Chart.register(...registerables); // Register Chart.js components
  }
  summaryCards = [];
  //  summaryCards = [
  //   { title: "Booking", row_id: "268435473", number: 0, color: "bg-primary-soft" },
  //   { title: "Dispatched", row_id: "268435474", number: 0, color: "bg-info-soft" },
  //   { title: "Unloaded", row_id: "268435475", number: 0, color: "bg-warning-soft" },
  //   { title: "Delivery Planned", row_id: "268435476", number: 0, color: "bg-secondary-soft" },
  //   { title: "Delivered", row_id: "268435477", number: 0, color: "bg-success-soft" },
  //   { title: "Cancelled", row_id: "268435478", number: 0, color: "bg-danger-soft" },
  //   { title: "Crossing", row_id: "268435479", number: 0, color: "bg-dark-soft" },
  //   { title: "Closed", row_id: "268435480", number: 0, color: "bg-success-soft" },
  //   { title: "Link to GDM", row_id: "268435629", number: 0, color: "bg-info-soft" },
  //   { title: "Returned", row_id: "268435663", number: 0, color: "bg-warning-soft" },
  //   { title: "LINK TO TRANSFER", row_id: "268437456", number: 0, color: "bg-secondary-soft" },
  //   { title: "Indent Initiated", row_id: "898435921", number: 0, color: "bg-primary-soft" },
  //   { title: "Accepted", row_id: "898435922", number: 0, color: "bg-success-soft" },
  //   { title: "Rejected", row_id: "898435923", number: 0, color: "bg-danger-soft" }
  // ];
  // summaryCards = [
  //   { title: 'At Loading', number: 0, color: 'secondary' },
  //   { title: 'Running', number: 0, color: 'warning' },
  //   { title: 'Border Clearence', number: 0, color: 'info' },
  //   { title: 'Awaiting offload', number: 0, color: 'secondary' },
  //   { title: 'Under Maintenance', number: 0, color: 'warning' },
  //   { title: 'Breakdown', number: 0, color: 'info' },
  //   { title: 'Ready For Loading', number: 0, color: 'warning' },
  //   { title: 'Total Vehicles', number: 0, color: 'success' }
  // ];
  fullscreenTable = false;

  showFullscreenTable() {
    this.fullscreenTable = true;
  }

  toggleFullscreenTable() {
    this.fullscreenTable = false;
  }
  
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });

    this.getDashboardData('OprCountNew');
    this.getDashboardData('ShipmentTrend');
    this.getDashboardData('GodownStock');
    this.getDashboardData('Vehicle');


  }
  handleExportTable(): void {
    const excludeFields = ['RowId', 'Rfq_Code', 'Action', 'url'];

    const filteredNodes = oGbThis.agGrid.api.getModel().rowsToDisplay;

    const filteredData = filteredNodes.map((node: any) => {
      const row = node.data;
      const newRow: any = {};
      Object.keys(row).forEach((key) => {
        if (!excludeFields.includes(key)) {
          newRow[key] = row[key];
        }
      });
      return newRow;
    });

    oGbThis.oRafaiMimetypeHandlar.exportToCSV(filteredData, 'Operational Report');
  }
  openVehicle(vehicle: any) {

  console.log("Vehicle clicked:", vehicle);

  this.oRouter.navigate(['App/LAREntry'], {
    queryParams: {
      LegacySessionId: this.sGbLegacySessionId,
      EntityRowId: -1,
      GDMID: vehicle.gdm_id,
      LHSID: vehicle.gdm_head2fleet_lhs_head
    }
  });

}
  openOperationalGrid(statusRowId: string) {

    console.log("Card clicked:", statusRowId);

    this.selectedCardStatuses = [statusRowId];

    const modal = new (window as any).bootstrap.Modal(
      document.getElementById("operationalModal")
    );

    modal.show();
  }
  // openOperationalGrid(statusTitle: string) {

  //   console.log("🟢 Card clicked:", statusTitle);

  //   let sRoutePath: string = "lrdashboardreport";

  //   this.oRouter.navigate([sRoutePath], {
  //     queryParams: {
  //       LegacySessionId: this.sGbLegacySessionId
  //     },
  //     state: {
  //       selectedStatuses: [statusTitle]
  //     },
  //     queryParamsHandling: null
  //   });

  // }
  // openOperationalGrid(description: string) {
  //   this.selectedSummaryCard = description;   // ✅ mark selected

  //   let sContext = 'executesp';

  //   let oInputParms = {
  //     Description: description
  //   };

  //   let oDataInPackets = {
  //     ProcedureName: "lgt_sp_Get_OperationalDetails",
  //     Parms: JSON.stringify(oInputParms),
  //     SendSessionData: "False"
  //   };

  //   this.oRestApiService.getPostApiResponse(
  //     sGbComponentId,
  //     sContext,
  //     oDataInPackets,
  //     true,
  //     (response: any) => {

  //       const result = response?.oDataOutPackets?.Result1 || [];

  //       this.rowData = result;

  //       if (result.length === 0) return;

  //       const dynamicCols: ColDef[] = Object.keys(result[0]).map(key => {
  //         return {
  //           headerName: this.formatHeaderName(key),
  //           field: key,
  //           sortable: true,
  //           filter: true
  //         };
  //       });

  //       this.columnDefs = dynamicCols;

  //       // open modal
  //       const modal = new (window as any).bootstrap.Modal(
  //         document.getElementById("operationalModal")
  //       );

  //       modal.show();

  //     }
  //   );

  // }
  formatHeaderName(key: string): string {
    return key.replace(/([a-z])([A-Z])/g, '$1 $2');
  }
  isDateColumn(header: string): boolean {
    return oGbThis.oRafaiOrmWrapper.isDateColumn(header);
  }
  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  // getDashboardData(oprType: string): void {

  //   let sContext = 'executesp';

  //   let oInputParms: any = {
  //     opr: oprType
  //   };

  //   let oDataInPackets: any = {
  //     ProcedureName: "lgt_sp_Get_Operational_DashboardData",
  //     Parms: JSON.stringify(oInputParms),
  //     SendSessionData: "False"
  //   };

  //   this.oRestApiService.getPostApiResponse(
  //     sGbComponentId,
  //     sContext,
  //     oDataInPackets,
  //     true,
  //     (oApiResponse: any) => {

  //       const result = oApiResponse?.oDataOutPackets?.Result1;

  //       if (!result || result.length === 0) return;

  //       // ===============================
  //       // OPERATIONAL COUNT
  //       // ===============================
  //       if (oprType === 'OprCount') {

  //         this.summaryCards = result.map((x: any, index: number) => {

  //           const colors = [
  //             'secondary',
  //             'warning',
  //             'success',
  //             'info',
  //             'danger',
  //             'primary',
  //             'dark'
  //           ];

  //           return {
  //             title: x.Description,
  //             number: x.Count,
  //             color: colors[index % colors.length]
  //           };

  //         });

  //       }

  //       // ===============================
  //       // SHIPMENT TREND
  //       // ===============================
  //       if (oprType === 'ShipmentTrend') {

  //         const labels = result.map((x: any) => x.Month);
  //         const values = result.map((x: any) => x.Count);

  //         setTimeout(() => {
  //           this.createBarChart(labels, values);
  //         });

  //       }

  //       // ===============================
  //       // GODOWN STOCK
  //       // ===============================
  //       if (oprType === 'GodownStock') {

  //         const labels = result.map((x: any) => x.ItemName);
  //         const values = result.map((x: any) => x.Quantity);

  //         setTimeout(() => {
  //           this.createPieChart(labels, values);
  //         });

  //       }
  //       if (oprType === 'Vehicle') {

  //         this.parkedVehicles = result;

  //       }
  //     }
  //   );
  // }
  ParkGDMID(IDS:any,LHSID:any){
  let GDMID:string='';
  if(IDS!='')
    {
  var gIDS=IDS.split(',');
    if(gIDS.length > 0)
     {
        for(let i=0;i<gIDS.length;i++)
          {
            var gdm=gIDS[i];
            var spltgdm=gdm.split('|');
            var MOT = oGbThis.oAppDataLists.GDM_OPS_STATUS.find(x => x.Code === spltgdm[1])
           var classnm='';
            if(MOT.RefText=='GDM_STATUS_CLOSED'|| MOT.RefText=='UNLOADING')
              {
                classnm=' badgeGreen';
              }
              else
              {
                classnm=' badgeOrange';
                //GDMID=GDMID+'<a class="parkBadge badgeGreen"  href="LAREntry?LegacySessionId=690e735f-aab1-48ea-8bc8-7ff32812a399&EntityRowId=-1"  rel="noopener noreferrer">'+spltgdm[0]+'</a>';
              }
            // if (MOT) { 
            //   if (MOT.RefText === 'GDM_STATUS_CLOSED' || MOT.RefText === 'UNLOADING') {
            //     classnm = 'badgeGreen';
            //   } else {
            //     classnm = 'badgeOrange';
            //   }
            // } else {
              
            //   console.warn("No matching GDM_OPS_STATUS found for code:", spltgdm[1]);
            //   classnm = 'badgeOrange'; // or any default value if needed
            // }

              GDMID=GDMID+'<a class="parkBadge '+classnm+'"  href="LAREntry?LegacySessionId='+oGbThis.sGbLegacySessionId+'&EntityRowId=-1&GDMID='+spltgdm[0]+'&LHSID='+LHSID+'" rel="noopener noreferrer">'+spltgdm[0]+'</a>';
          }
      }
    }
  //  return GDMID;   
  return this._sanitizer.bypassSecurityTrustHtml(GDMID);
}
onDispatchClick(oEvent: any) {
    // oGbThis.lIsProcessEnterKey = false;
    let GDMID:string='';
    let IDS:string=oEvent.GDMIds;
    let isProcess:boolean=true;
   
    if(IDS!='')
    {
        var gIDS=IDS.split(',');
        if(gIDS.length > 0)
        {
            for(let i=0;i<gIDS.length;i++)
            {
                var gdm=gIDS[i];
                var spltgdm=gdm.split('|');
                var MOT = oGbThis.oAppDataLists.GDM_OPS_STATUS.find(x => x.Code === spltgdm[1])
                if(MOT.RefText=='GDM_STATUS_CLOSED'|| MOT.RefText=='UNLOADING')
                  {
                   
                  }
                  else
                  {
                    isProcess=false;
                    GDMID=GDMID+","+GDMID; 
                  }
              }

              if(isProcess)
                {
                    oGbThis.UpdateVehicleDispatch(oEvent);
                }
                else
                {
                    ManageMsgPanel.showScreenMessage('error', "Please Unload all GDM to dispatch. "+GDMID, oGbThis);
                    //oGbThis.oComboDialogService.openConfirmDialog('dummy','Error Save Status', "Please Unload all GDM to dispatch.",['ok']);
                }
        }
    }
    else
    {
      if(parseInt(oGbThis.oAppVariables['ISROUTECOMP'])==1)
      {
        oGbThis.UpdateVehicleDispatch(oEvent);
      }
    }


    
   }
  getDashboardData(oprType: string): void {

    let sContext = 'executesp';

    let oInputParms: any = {
      opr: oprType,
      iLoginBranchRowId: oGbThis.oLogisticSessionData.LoginBranch.Code,

    };
    console.log("oGbThis.oLogisticSessionData", oGbThis.oLogisticSessionData)
    console.log('Input Parameters for getTripReportData:', oInputParms);
    let oDataInPackets: any = {
      ProcedureName: "lgt_sp_Get_Operational_DashboardData",
      Parms: JSON.stringify(oInputParms),
      SendSessionData: "False"
    };

    this.oRestApiService.getPostApiResponse(
      sGbComponentId,
      sContext,
      oDataInPackets,
      true,
      (oApiResponse: any) => {

        const result = oApiResponse?.oDataOutPackets?.Result1;

        if (!result || result.length === 0) return;

        console.log("📊 Dashboard Result:", result);

        // ===============================
        // OPERATIONAL COUNT
        // ===============================
        if (oprType === 'OprCountNew') {

          let total = 0;

          this.summaryCards = result.map((x: any, index: number) => {

            const colors = [
              'secondary',
              'warning',
              'success',
              'info',
              'danger',
              'primary',
              'dark'
            ];

            console.log(`📌 ${x.Description} Count =`, x.Count);

            total += Number(x.Count);

            return {
              title: x.Description,
              number: x.Count,
              color: colors[index % colors.length]
            };

          });

          this.totalOprCount = total;

          console.log("✅ Total Operational Count =", this.totalOprCount);

        }

        // ===============================
        // SHIPMENT TREND
        // ===============================
        if (oprType === 'ShipmentTrend') {

          const labels = result.map((x: any) => x.Month);
          const values = result.map((x: any) => Number(x.Count));

          // ✅ calculate total shipment trend count
          this.totalShipmentcount = values.reduce((a: number, b: number) => a + b, 0);

          console.log("📈 Shipment Trend Labels:", labels);
          console.log("📈 Shipment Trend Values:", values);
          console.log("✅ Total Shipment Trend =", this.totalShipmentcount);

          setTimeout(() => {
            this.createBarChart(labels, values);
          });

        }

        // ===============================
        // GODOWN STOCK
        // ===============================
        if (oprType === 'GodownStock') {

          const labels = result.map((x: any) => x.ItemName);
          const values = result.map((x: any) => x.Quantity);

          this.totalGodownStock = values.reduce((a: number, b: number) => a + Number(b), 0);

          console.log("📦 Godown Stock Labels:", labels);
          console.log("📦 Godown Stock Values:", values);
          console.log("✅ Total Godown Stock =", this.totalGodownStock);

          setTimeout(() => {
            this.createPieChart(labels, values);
          });

        }

        // ===============================
        // VEHICLE
        // ===============================
        if (oprType === 'Vehicle') {

          console.log("🚚 Vehicle Data:", result);

          this.parkedVehicles = result;

        }

      }
    );
  }
  // createPieChart(labels: string[], values: any[]) {

  //   const ctx = document.getElementById('pieChart1') as HTMLCanvasElement;

  //   // ✅ Remove null / 0 values
  //   const filteredLabels: string[] = [];
  //   const filteredValues: number[] = [];

  //   labels.forEach((label, index) => {
  //     const val = Number(values[index]);

  //     if (val && val > 0) {
  //       filteredLabels.push(label);
  //       filteredValues.push(val);
  //     }
  //   });

  //   // 🎨 Dynamic color generator
  //   const colors = filteredLabels.map((_, i) =>
  //     `hsl(${(i * 360) / filteredLabels.length}, 70%, 55%)`
  //   );

  //   // ♻ Destroy old chart
  //   if (this.pieChart) {
  //     this.pieChart.destroy();
  //   }

  //   this.pieChart = new Chart(ctx.getContext('2d'), {
  //     type: 'pie',
  //     data: {
  //       labels: filteredLabels,
  //       datasets: [
  //         {
  //           data: filteredValues,
  //           backgroundColor: colors
  //         }
  //       ]
  //     },
  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false,
  //       plugins: {
  //         legend: {
  //           position: 'bottom'
  //         }
  //       }
  //     }
  //   });
  // }
  //   createPieChart(labels: string[], values: any[]) {

  //   const pieCtx = document.getElementById('pieChart1') as HTMLCanvasElement;

  //   if (!pieCtx) {
  //     console.log("Pie chart canvas not found");
  //     return;
  //   }

  //   const filteredLabels: string[] = [];
  //   const filteredValues: number[] = [];

  //   labels.forEach((label, index) => {

  //     const val = Number(values[index]);

  //     if (val && val > 0) {
  //       filteredLabels.push(label);
  //       filteredValues.push(val);
  //     }

  //   });

  //   const colors = filteredLabels.map((_, i) =>
  //     `hsl(${(i * 360) / filteredLabels.length},70%,55%)`
  //   );

  //   if (this.pieChart) {
  //     this.pieChart.destroy();
  //   }

  //   this.pieChart = new Chart(pieCtx.getContext('2d'), {

  //     type: 'pie',

  //     data: {
  //       labels: filteredLabels,
  //       datasets: [{
  //         data: filteredValues,
  //         backgroundColor: colors
  //       }]
  //     },

  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false,
  //       plugins: {
  //         legend: {
  //           position: 'bottom'
  //         }
  //       }
  //     }

  //   });

  // }
  createPieChart(labels: string[], values: any[]) {

    const ctxBar = document.getElementById('pieChart1') as HTMLCanvasElement;

    if (this.pieChart) {
      this.pieChart.destroy();
    }

    this.pieChart = new Chart(ctxBar.getContext('2d'), {
      type: 'bar',
      data: {
        labels: labels,
        datasets: [{
          label: '',
          data: values,
          backgroundColor: 'rgba(75, 192, 192, 0.6)',
          borderColor: 'rgba(75, 192, 192, 1)',
          borderWidth: 1
        }]
      },
      // options: {
      //   responsive: true,
      //   maintainAspectRatio: false,
      //   plugins: {
      //     legend: { display: false }
      //   },
      //   scales: {
      //     y: {
      //       beginAtZero: true
      //     }
      //   }
      // }
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false }
        },
        scales: {
          y: {
            beginAtZero: true,   // 🔥 automatically sets max based on highest value
            ticks: {
              autoSkip: true
            }
          }
        }
      }
    });
    console.log("📊 Dynamic Chart Created");
  }
 
// onClickGoToGodownStock(): void {

//   const rawData = localStorage.getItem('LegacySessionData');
//   const sessionData = rawData ? JSON.parse(rawData) : {};
//   const sessionId = sessionData?.LegacySessionId ?? '';
//   const routePath = ['/App', 'GodownStock'];

//   let url = this.oRouter.serializeUrl(
//     this.oRouter.createUrlTree(
//       routePath,
//       {
//         queryParams: {
//           LegacySessionId: this.sGbLegacySessionId || sessionId
//         }
//       }
//     )
//   );

//   // Get base href from DOM
//   const baseHref = document.getElementsByTagName('base')[0]?.getAttribute('href') || '/';
//   // Ensure baseHref ends with a single slash
//   const normalizedBase = baseHref.endsWith('/') ? baseHref.slice(0, -1) : baseHref;
//   // Prepend baseHref if not present
//   if (!url.startsWith(normalizedBase)) {
//     url = normalizedBase + (url.startsWith('/') ? '' : '/') + url;
//   }

//   window.open(url, '_blank');
// }
  onClickGoToGodownStock(): void {
    const url = buildLegacyUrl(this.oRouter, ['/App', 'GodownStock'], this.sGbLegacySessionId);
    window.open(url, '_blank');
  }

  createBarChart(labels: string[], values: any[]) {

    const ctxBar = document.getElementById('barChart') as HTMLCanvasElement;

    if (this.barChart) {
      this.barChart.destroy();
    }

    this.barChart = new Chart(ctxBar.getContext('2d'), {
      type: 'bar',
      data: {
        labels: labels,
        datasets: [{
          label: '',
          data: values,
          backgroundColor: 'rgba(75, 192, 192, 0.6)',
          borderColor: 'rgba(75, 192, 192, 1)',
          borderWidth: 1
        }]
      },
      // options: {
      //   responsive: true,
      //   maintainAspectRatio: false,
      //   plugins: {
      //     legend: { display: false }
      //   },
      //   scales: {
      //     y: {
      //       beginAtZero: true
      //     }
      //   }
      // }
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false }
        },
        scales: {
          y: {
            beginAtZero: true,   // 🔥 automatically sets max based on highest value
            ticks: {
              autoSkip: true
            }
          }
        }
      }
    });
    console.log("📊 Dynamic Chart Created");
  }

}

ManageMsgPanel = {
  showScreenMessage: function(sMsgType: string, sMsg: string, oComponentRefObj: any): void {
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
