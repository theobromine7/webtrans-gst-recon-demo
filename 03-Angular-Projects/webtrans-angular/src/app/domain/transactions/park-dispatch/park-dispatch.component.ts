import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';
import { DomSanitizer } from '@angular/platform-browser';

let sGbComponentId = 'LGT_PARK';
let oGbThis: any = null;
let ManageMsgPanel: any = {};

@Component({
  selector: 'app-park-dispatch',
  templateUrl: './park-dispatch.component.html',
  styleUrls: ['./park-dispatch.component.css']
})
export class ParkDispatchComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private _sanitizer: DomSanitizer,
    private elem: ElementRef
  ) { }

  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;

  sGbLegacySessionId: string = '';
  sGbEntityRowId: string = '-1';
  lIsShowOpenSettlementList: boolean = true;
  sUmbrellaSearchTextParked: string = '';
  sLhsSearchDateDate: string = '';
  lPageDataLoaded: Promise<boolean>;
  sUmbrellaSearchTextInwardVehicle: string = '';
  lIsProcessEnterKey: boolean = true;
  nNoOfSettlementEntriedLoaded: number = 0;
  nNoOfSettlementEntriedLoaded1: number = 0;
  oSettlementList: any[] = [{}];
  option1 = true;
  option2 = false;
  sticky: boolean = false;
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  sDebugInfo: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oParkList: any[] = [];
  oDispatchList: any[] = [];
  anchors: any;


  @HostListener('body:scroll', ['$event']) handleScroll(event: any) {
    const windowScroll = $("body")[0].scrollTop;
    if (this.menuElement.first.nativeElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  // changediv(divid) {
  //   if (divid === "Inwardvehicle") {
  //     this.option1 = true;
  //     this.option2 = false;
  //   }
  //   else if (divid === "Parked") {
  //     this.option1 = false;
  //     this.option2 = true;
  //   }

  // }
  changediv(divid: string): void {
    if (divid === "Inwardvehicle") {
      this.option1 = true;
      this.option2 = false;
    } else if (divid === "Parked") {
      this.option1 = false;
      this.option2 = true;
    }


    this.sLhsSearchDateDate = '';
    this.onParkedSearchEntries(null);
  }


  InwardGDMID(IDS): string {
    let GDMID: string = '';
    if (IDS != '') {
      var gIDS = IDS.split(',');
      if (gIDS.length > 0) {
        for (let i = 0; i < gIDS.length; i++) {
          var gdm = gIDS[i];
          var spltgdm = gdm.split('|');
          if (GDMID == '') {
            GDMID = spltgdm[0]
          }
          else {
            GDMID = GDMID + "," + spltgdm[0]
          }
        }
      }
    }
    return GDMID;
  }
  Calc(US: any, Cap: any, CL: any) {
    return parseInt(Cap) - (parseInt(CL) - parseInt(US))
  }
  ParkGDMID(IDS: any, LHSID: any) {
    let GDMID: string = '';
    if (IDS != '') {
      var gIDS = IDS.split(',');
      if (gIDS.length > 0) {
        for (let i = 0; i < gIDS.length; i++) {
          var gdm = gIDS[i];
          var spltgdm = gdm.split('|');
          var MOT = oGbThis.oAppDataLists.GDM_OPS_STATUS.find(x => x.Code === spltgdm[1])
          var classnm = '';
          if (MOT.RefText == 'GDM_STATUS_CLOSED' || MOT.RefText == 'UNLOADING') {
            classnm = ' badgeGreen';
          }
          else {
            classnm = ' badgeOrange';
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

          GDMID = GDMID + '<a class="parkBadge ' + classnm + '"  href="LAREntry?LegacySessionId=' + oGbThis.sGbLegacySessionId + '&EntityRowId=-1&GDMID=' + spltgdm[0] + '&LHSID=' + LHSID + '" rel="noopener noreferrer">' + spltgdm[0] + '</a>';
        }
      }
    }
    //  return GDMID;   
    return this._sanitizer.bypassSecurityTrustHtml(GDMID);
  }

  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getParkEntryPageData();
    });

    //oGbThis.getSettlementListData()
  }
  //sLhsSearchDateDate: string = '';
  selectedRadioMode: string = '';  // Optional tracking if needed

  getParkEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'GetPArkDispatchList';
    let oDataInPackets: any = {
      "sUmbrellaSearchText": oGbThis.sUmbrellaSearchTextParked,
      "sLhsSearchDate": oGbThis.sLhsSearchDateDate,
      "AppVariableNames": "IsRouteComp",
      "AppListRefNames": "LHS_STATUS,GDM_OPS_STATUS"

    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oParkList = oGbThis.decorateParkDispatchRows(JSON.parse(oApiResponse.DataOutPackets["ParkList"]));
      oGbThis.oDispatchList = oGbThis.decorateParkDispatchRows(JSON.parse(oApiResponse.DataOutPackets["DispatchList"]));
      console.log("oGbThis.oParkList", oGbThis.oParkList)
      console.log("oGbThis.oDispatchList", oGbThis.oDispatchList)
      oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oParkList.length;
      oGbThis.nNoOfSettlementEntriedLoaded1 = oGbThis.oDispatchList.length;

      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.addDebugInfo(JSON.stringify(oSessionData));

      // oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));





    });
  }

  ngAfterViewChecked() {

  }

  ngAfterViewInit() {

    // Solution for catching click events on anchors using querySelectorAll:

  }

  private decorateParkDispatchRows(list: any[]): any[] {
    if (!Array.isArray(list)) {
      return list;
    }

    return list.map(item => {
      const row = { ...item };
      row.InwardGDMText = this.buildInwardGdmText(row.GDMIds);
      row.ParkGDMHtml = this.buildParkGdmHtml(row.GDMIds, row.RowId);
      row.ShowPark = this.isParkRow(row);
      row.ShowDispatch = this.isDispatchRow(row);
      return row;
    });
  }

  private buildInwardGdmText(IDS: string): string {
    if (!IDS) {
      return '';
    }
    const parts = IDS.split(',').map(gdm => gdm.split('|')[0]);
    return parts.join(',');
  }

  private buildParkGdmHtml(IDS: string, LHSID: any): any {
    if (!IDS) {
      return '';
    }

    let html = '';
    const gIDS = IDS.split(',');
    for (const gdm of gIDS) {
      const spltgdm = gdm.split('|');
      const code = spltgdm[0];
      const statusCode = spltgdm[1];
      const MOT = oGbThis.oAppDataLists?.GDM_OPS_STATUS?.find(x => x.Code === statusCode);
      const classnm = MOT && (MOT.RefText === 'GDM_STATUS_CLOSED' || MOT.RefText === 'UNLOADING') ? ' badgeGreen' : ' badgeOrange';
      const idValue = code || '';
      const href = `LAREntry?LegacySessionId=${oGbThis.sGbLegacySessionId}&EntityRowId=-1&GDMID=${idValue}&LHSID=${LHSID}`;
      html += `<a class="parkBadge ${classnm}" href="${href}" rel="noopener noreferrer">${idValue}</a>`;
    }

    return this._sanitizer.bypassSecurityTrustHtml(html);
  }

  private isParkRow(Item: any): boolean {
    if (!Item || !Item.LHSStatus) {
      return false;
    }
    const MOT = oGbThis.oAppDataLists?.LHS_STATUS?.find(x => x.Code === Item.LHSStatus.Code);
    return MOT?.RefText === 'PARKED';
  }

  private isDispatchRow(Item: any): boolean {
    return Item && Item.CurrentBranch?.Code === Item.ToBranch?.Code;
  }

  IsShowPark(Item: any): boolean {
    return !!Item?.ShowPark;
  }

  IsShowDispatch(Item: any): boolean {
    return !!Item?.ShowDispatch;
  }

  onParkClick(oEvent: any) {
    //alert(parseInt(oGbThis.oAppVariables['ISROUTECOMP']));
    if (confirm("Have you checked vehicle number?")) {


      if (parseInt(oGbThis.oAppVariables['ISROUTECOMP']) == 1) {

        let lReadyToCallApi = false, sContext = 'CheckSequesnceLHSPARK';
        let oDataInPackets: any = {
          "LHSID": oEvent.RowId.toString()
        };

        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

          let IsSequence: any = JSON.parse(oApiResponse.DataOutPackets["IsSequence"]);
          if (IsSequence.toString() != '') {

            if (IsSequence.toString() == '1') {

              oGbThis.UpdateVehiclePark(oEvent);
            }
            else {
              ManageMsgPanel.showScreenMessage('error', "Please check sequence.", oGbThis);
            }
          }

        });

      }
      else {
        ManageMsgPanel.showScreenMessage('error', '', oGbThis);
        oGbThis.UpdateVehiclePark(oEvent);
      }
    }
  }
  UpdateVehiclePark(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'UpdateParkLHSGraphMain';
    let oDataInPackets: any = {
      "LHSID": oEvent.RowId.toString()


    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      if (oApiResponse.Result < 0) {
        ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('error', '', oGbThis);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', 'Vehicle Park Successfully', ['ok']);
        //oGbThis.getParkEntryPageData();

        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oParkList = JSON.parse(oApiResponse.DataOutPackets["ParkList"]);
        oGbThis.oDispatchList = JSON.parse(oApiResponse.DataOutPackets["DispatchList"]);
        oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oParkList.length;
        oGbThis.nNoOfSettlementEntriedLoaded1 = oGbThis.oDispatchList.length;
      }





    });
  }

  UpdateVehicleDispatch(oEvent: any): void {
    let lReadyToCallApi = false, sContext = 'UpdateDISPATCHEDLHSGraphMain';
    let oDataInPackets: any = {
      "LHSID": oEvent.RowId.toString()


    };



    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      if (oApiResponse.Result < 0) {
        ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);

      }
      else {
        ManageMsgPanel.showScreenMessage('error', '', oGbThis);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', 'Vehicle Dispatch Successfully', ['ok']);
        //oGbThis.getParkEntryPageData();
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oParkList = JSON.parse(oApiResponse.DataOutPackets["ParkList"]);
        oGbThis.oDispatchList = JSON.parse(oApiResponse.DataOutPackets["DispatchList"]);
        oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oParkList.length;
        oGbThis.nNoOfSettlementEntriedLoaded1 = oGbThis.oDispatchList.length;
      }





    });
  }

  onDispatchClick(oEvent: any) {
    // oGbThis.lIsProcessEnterKey = false;
    let GDMID: string = '';
    let IDS: string = oEvent.GDMIds;
    let isProcess: boolean = true;

    if (IDS != '') {
      var gIDS = IDS.split(',');
      if (gIDS.length > 0) {
        for (let i = 0; i < gIDS.length; i++) {
          var gdm = gIDS[i];
          var spltgdm = gdm.split('|');
          var MOT = oGbThis.oAppDataLists.GDM_OPS_STATUS.find(x => x.Code === spltgdm[1]);
          if (MOT.RefText == 'GDM_STATUS_CLOSED' || MOT.RefText == 'UNLOADING') {

          } else {
            isProcess = false;
            GDMID = GDMID ? GDMID + "," + spltgdm[0] : spltgdm[0];
          }
        }

        if (isProcess) {
          oGbThis.UpdateVehicleDispatch(oEvent);
        } else {
          ManageMsgPanel.showScreenMessage('error', "Please Unload all GDM to dispatch. " + GDMID, oGbThis);
          //oGbThis.oComboDialogService.openConfirmDialog('dummy','Error Save Status', "Please Unload all GDM to dispatch.",['ok']);
        }
      }
    } else {
      if (parseInt(oGbThis.oAppVariables['ISROUTECOMP']) == 1) {
        oGbThis.UpdateVehicleDispatch(oEvent);
      }
    }



  }

  onInwardVehSearchEntries(oEvent: any) {
    oGbThis.lIsProcessEnterKey = false;
    //oGbThis.getSettlementListData();
  }


  onClickGDMEntry(GDMID: any, LHSID: any) {
    let sRoutePath: string = "LAREntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: -1, GDM: GDMID, LHS: LHSID },
      queryParamsHandling: null
    }
    );
  }


  onParkedSearchEntries(oEvent: any) {
    // oGbThis.lIsProcessEnterKey = false;
    oGbThis.getParkEntryPageData();
  }

  onClickGoToSettlementEntry(oEvent: any, sEntityRowId: any) {
    let sRoutePath: string = "SettlementEntry";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling: null
    }
    );
  }

  //   getSettlementListData(): void {        
  //     let lReadyToCallApi = false, sContext = 'GetSettlementList', 
  //       oInputParms: any = { 
  //         "sUmbrellaSearchText": oGbThis.sUmbrellaSearchText, 
  //         "lIsShowOpenCashMemoList": oGbThis.lIsShowOpenSettlementList.toString()
  //       },  
  //       oDataInPackets: any = { "SettlementViewListSearchParms" : JSON.stringify(oInputParms)  };

  //   oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
  //     oGbThis.oSettlementList = JSON.parse(oApiResponse.DataOutPackets["SettlementList"]);       
  //     //oGbThis.addDebugInfo(JSON.stringify(oGbThis.oSettlementList));
  //     oGbThis.lIsProcessEnterKey = true;
  //     oGbThis.nNoOfSettlementEntriedLoaded = oGbThis.oSettlementList.length;
  //   }); 

  // }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = oGbThis.sDebugInfo + "\n" + sDebugText;
  }

}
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
