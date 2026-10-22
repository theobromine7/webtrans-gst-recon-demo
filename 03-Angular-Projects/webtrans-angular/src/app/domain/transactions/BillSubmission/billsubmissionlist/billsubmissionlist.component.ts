import { Component, OnInit } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { CellClickedEvent } from 'ag-grid-community';
import { RestApiService } from 'src/app/framework/core/restapi.service';
let oGbThis:any;
@Component({
  selector: 'app-billsubmissionlist',
  templateUrl: './billsubmissionlist.component.html',
  styleUrls: ['./billsubmissionlist.component.css']
})
export class BillsubmissionlistComponent implements OnInit {
onClickGoToBillSubmissionEntry($event: any,sEntityRowId: any) {
  let sRoutePath: string = "BillSubmissionentry";   
  this.oRouter.navigate([sRoutePath], { queryParams:
    { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId }
  });
} sGbLegacySessionId: string='';
oBillSubmissionList: any;
 
exportBillSubmissionData() {
throw new Error('Method not implemented.');
}
selectedTab: 'Open' | 'Closed' = 'Open';

onTabChange(tab: 'Open' | 'Closed') {
  this.selectedTab = tab;
  const showReceived = tab === 'Closed' ? 1 : 0;
  this.getListData(showReceived);
}




onSearchChange() {
this.getListData
();
}
onSearchBill($event: Event) {
  this.getListData
  ();
}
searchTerm: string='';
onClickGoToBillForwardingEntry(oEvent: any, sEntityRowId:any) {
  let sRoutePath: string = "BillSubmissionentry";   
  this.oRouter.navigate([sRoutePath], { queryParams:
    { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId }
  });
}

   constructor(
      private oActivatedRoute: ActivatedRoute,
      private oRouter: Router,
      private oRestApiService: RestApiService
    ) {}

  ngOnInit(): void {
  oGbThis=this;
  oGbThis.oActivatedRoute.queryParams.subscribe(params => {
  oGbThis.sGbLegacySessionId = params['LegacySessionId'];
  });
  oGbThis.getListData
  ();
  }
  getListData(showReceived: number = 0) {
    const sContext = 'GetPodForwardingList';
    const sGbComponentId = "LGT_TOOLS";
    const oGbThis = this;
  
    // Input parameters for stored procedure
    let oInputParms: any = { 
      sUmbrellaSearchText: `%${this.searchTerm}%`,
     
    };
  
    let oDataInPackets: any = {
      "ProcedureName": "lgt_sp_getBillSubmissionList",
      "Parms": JSON.stringify(oInputParms),
      "SendSessionData": "False"
    };
  
    this.oRestApiService.getPostApiResponse(sGbComponentId, 'executesp', oDataInPackets, true,
      (oApiResponse: any) => {
        if (oApiResponse?.oDataOutPackets?.Result1?.length != 0) {
          oGbThis.oBillSubmissionList = oApiResponse.oDataOutPackets.Result1;
          console.log("POD Forwarding List:", oApiResponse);
        } else {
          console.log("Empty Result:", oApiResponse);
          oGbThis.oBillSubmissionList = [];
        }
      }
    );
  }

}
