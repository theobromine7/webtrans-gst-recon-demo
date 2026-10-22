import { Component, OnInit, Renderer2 } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

let oGbThis: any = null;

@Component({
  selector: 'app-route-list',
  templateUrl: './route-list.component.html',
  styleUrls: ['./route-list.component.css']
})

export class RouteListComponentt implements OnInit {
  message: string | null = null;
  searchTerm: string = '';
  sGbLegacySessionId: string = '';
  sRouteSearchText: string = ''; 
  nNoOfRoutesLoaded: number = 0; // Property for number of routes loaded
  oRouteList: any[] = [];
  sSearchText: string = '';
  sGbEntityRowId: string = '';
  sDebugInfo: string = '';
  lIsProcessEnterKey: boolean = true;
    constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService
  ) { }

  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
    });
    const navigation = this.oRouter.getCurrentNavigation();
    this.message = navigation?.extras.state?.['message'] || null;
    oGbThis.getRouteListData();
  }
  onSearchChange(){
    oGbThis.getRouteListData();
  }
  ngAfterViewChecked() {
  }
  onSearchRoutes(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    oGbThis.getRouteListData();
  }
  onClickGoToRouteEntry(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "App/RouteEntry";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }
  onSearchRouteEntries(oEvent: any) {
    this.getRouteListData(); 
  }
  getRouteListData(): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sUmbrellaSearchText: `%${this.searchTerm}%` 
       },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_getRoutetList",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };
    console.log('datainpackets:', oDataInPackets);
    this.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse) {
          console.log('DataOutPackets:', oApiResponse.oDataOutPackets);
          this.oRouteList = oApiResponse.oDataOutPackets.Result1;
          this.nNoOfRoutesLoaded = this.oRouteList.length;
        } else {
          console.error('No API response received');
        }
      }
    );
  }
  exportTableData(): void {
    try {
      console.log('Starting exportTableData function');
  
      if (!this.oRouteList || this.oRouteList.length === 0) {
        alert('No data available to export');
        console.warn('Export failed: No data to export');
        return;
      }
      console.log('Data to export:', this.oRouteList);
  
     
      const allHeaders = Object.keys(this.oRouteList[0]);
      console.log('All headers:', allHeaders);
  
     
      const excludedColumns = ['row_id', 'route_id'];
      const headers = allHeaders.filter(header => !excludedColumns.includes(header));
      console.log('Filtered headers:', headers);
  
      if (headers.length === 0) {
        alert('Error: No table headers found');
        console.warn('Export failed: No headers in data after filtering');
        return;
      }
  
      
      let csvContent = headers.join(',') + '\n'; 
      console.log('CSV headers:', csvContent);
  
     
      this.oRouteList.forEach(row => {
        const rowData = headers.map(header => {
          const value = row[header];
          console.log(`Processing row: ${JSON.stringify(row)}, Value for "${header}":`, value);
        return value !== null && value !== undefined ? value.toString().replace(/,/g, '') : ''; 
        });
        csvContent += rowData.join(',') + '\n'; // Add row to CSV
      });
      console.log('Final CSV content:', csvContent);
  
    
      const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
      console.log('Blob created:', blob);
  
    
      const link = document.createElement('a');
      if (link.download !== undefined) {
        const url = URL.createObjectURL(blob);
        link.setAttribute('href', url);
        link.setAttribute('download', 'table-data.csv'); // Set filename
        link.style.visibility = 'hidden';
  
        
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
  
        console.log('Table data successfully exported as CSV');
      } else {
        throw new Error('Browser does not support the download attribute');
      }
    } catch (error) {
      console.error('Error exporting table data:', error);
      alert('An error occurred while exporting data. Please try again.');
    }
  }
  
}
