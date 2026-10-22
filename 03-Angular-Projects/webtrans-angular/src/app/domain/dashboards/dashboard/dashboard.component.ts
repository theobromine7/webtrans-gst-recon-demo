import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { LocalStorageService } from '../../../framework/core/localstorage.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
//import { Chart, registerables } from 'chart.js';

@Component({
  selector: 'app-dashboard',
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.css']
})
export class DashboardComponent implements OnInit {
 oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
    oLocalIP: any = this.oLocalStorageService.getData('LocalIp');
  constructor(private oRouter: Router,
    private oLocalStorageService: LocalStorageService,
  ) {
    //Chart.register(...registerables); // Register Chart.js components
   }

  ngOnInit(): void {
    // this.createPieCharts();
    // this.createBarChart();
    // this.createLineChart();
  }

  // createPieCharts() {
  //   // First Pie Chart
  //   const ctx1 = document.getElementById('pieChart1') as HTMLCanvasElement;
  //   new Chart(ctx1.getContext('2d'), {
  //     type: 'pie',
  //     data: {
  //       labels: ['Route A', 'Route B', 'Route C'],
  //       datasets: [{
  //         label: 'Riders',
  //         data: [300, 50, 100],
  //         backgroundColor: ['#FF6384', '#36A2EB', '#FFCE56']
  //       }]
  //     },
  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false
  //     }
  //   });

  //   // Second Pie Chart
  //   const ctx2 = document.getElementById('pieChart2') as HTMLCanvasElement;
  //   new Chart(ctx2.getContext('2d'), {
  //     type: 'pie',
  //     data: {
  //       labels: ['Route D', 'Route E', 'Route F'],
  //       datasets: [{
  //         label: 'Riders',
  //         data: [120, 150, 90],
  //         backgroundColor: ['#FF6384', '#36A2EB', '#FFCE56']
  //       }]
  //     },
  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false
  //     }
  //   });
  // }

  navigateTo(route: string): void {
    const rawData = localStorage.getItem("LegacySessionData");
    const sessionData = rawData ? JSON.parse(rawData) : {};
    const sessionId = sessionData?.LegacySessionId ?? 'fursungi';

    this.oRouter.navigate([route], {
      queryParams: { LegacySessionId: sessionId }
    });
  }
  LOGOUT(route: string): void {
    if (confirm("Are you sure you want to log out?")) {
      this.oLocalStorageService.clearData();
      // const rawData = localStorage.getItem("LegacySessionData");
      // const sessionData = rawData ? JSON.parse(rawData) : {};
      // const sessionId = sessionData?.LegacySessionId ?? 'fursungi';
  
      this.oRouter.navigate([route], {
       // queryParams: { LegacySessionId: sessionId }
      });
     // window.location.replace('/angular/');
      console.log("User logged out");
    }
   
  }

  // createBarChart() {
  //   const ctxBar = document.getElementById('barChart') as HTMLCanvasElement;
  //   new Chart(ctxBar.getContext('2d'), {
  //     type: 'bar',
  //     data: {
  //       labels: ['January', 'February', 'March', 'April', 'May', 'June'],
  //       datasets: [{
  //         label: 'Riders',
  //         data: [1200, 1900, 3000, 5000, 2400, 3400],
  //         backgroundColor: 'rgba(75, 192, 192, 0.6)',
  //         borderColor: 'rgba(75, 192, 192, 1)',
  //         borderWidth: 1
  //       }]
  //     },
  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false,
  //       plugins: {
  //         legend: {
  //           display: false // Disable the legend
  //         }
  //       },
  //       scales: {
  //         y: {
  //           beginAtZero: true
  //         }
  //       }
  //     }
  //   });
  // }

  // createLineChart() {
  //   const ctxLine = document.getElementById('lineChart') as HTMLCanvasElement;
  //   new Chart(ctxLine.getContext('2d'), {
  //     type: 'line',
  //     data: {
  //       labels: ['0h', '1h', '2h', '3h', '4h', '5h', '6h', '7h', '8h', '9h', '10h'],
  //       datasets: [{
  //         label: 'Riders',
  //         data: [12, 19, 3, 5, 2, 3, 9, 15, 20, 25, 30],
  //         backgroundColor: 'rgba(75, 192, 192, 0.6)',
  //         borderColor: 'rgba(75, 192, 192, 1)',
  //         borderWidth: 2,
  //         fill: true // Fill under the line
  //       }]
  //     },
  //     options: {
  //       responsive: true,
  //       maintainAspectRatio: false,
  //       plugins: {
  //         legend: {
  //           display: false // Disable the legend
  //         }
  //       },
  //       scales: {
  //         y: {
  //           beginAtZero: true
  //         }
  //       }
  //     }
  //   });
  // }
}
