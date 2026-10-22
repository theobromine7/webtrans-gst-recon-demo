import { Component, ElementRef, OnInit, QueryList, Renderer2, ViewChild, ViewChildren } from '@angular/core';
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

import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry } from 'src/app/framework/core/core-models';


interface GdmSummaryRecord {
  GCCount: number,
  Quantity: number,
  Weight: number,
  Amount: number
}

// interface ScannedGcNo {
//   Filtered: boolean,
//   GcNo: string,
//   Index: number
// }

interface RouteMaster {
  RowId: number,
  RouteId:number,
  RouteName: string,
  LengthRoute:number,
  FromBranch: ObjectReference,
  ToBranch: ObjectReference,
  FromBranchArea:ObjectReference,
  ToBranchArea: ObjectReference,
  ChkWtLose: number,
  WtLosePercent:number,
  ArrivalTime:string,
  DepartureTime:string,
  ValidationMsg:string
}
interface RouteDetail{
  RowId:number,
  SequenceId:number,
  Distance:number,
  VisitingBranchToSite:ObjectReference,
  VisitingBranchToArea:ObjectReference,
  ParentRowId:number

}

let sGbComponentId = 'LGT_ROUTE';  
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';

let oGbGdmEnableDisableDataMatrix: any = {};

let ManageGdmTypeState: any = {};
let ManageGdmGcDataActions: any = {};
let ManageGdmSummary: any = {};
let ManageGdmClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
const ROUTE_MASTER_VALUE: RouteMaster = {
  RowId: 0,
  RouteId:0,
  RouteName: "string",
  LengthRoute:0,
  FromBranch: { "Code": "-1", "Text": "" },
  ToBranch: { "Code": "-1", "Text": "" },
  FromBranchArea:{ "Code": "-1", "Text": "" },
  ToBranchArea: { "Code": "-1", "Text": "" },
  ChkWtLose: 0,
  WtLosePercent:0,
  ArrivalTime:"",
  DepartureTime:"",
  ValidationMsg: ""
};
// const ROUTE_DETAIL_VALUE: RouteDetail={
//   RowId:0,
//   SequenceId:0,
//   Distance:0,
//   VisitingBranchToSite:{ "Code": "-1", "Text": "" },
//   VisitingBranchToArea:{ "Code": "-1", "Text": "" },
//   ParentRowId:0
// }
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-route-entry',
  templateUrl: './route-entry.component.html',
  styleUrls: ['./route-entry.component.css']
})
export class RouteEntryComponentt implements OnInit {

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
  
  @ViewChildren('ToBranch,FromBranch,VisitingBranchToSite', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewGdm: boolean = true;

  
  oToControllingBranch: ObjectReference = EMPTY_OBJECTREF_DATA;
  aReportingBranches: ObjectReference[] = [];

 
  lIsGcAddingWithScanner: boolean = false;
  sScannedGcNo: string = '';  
  
   RouteDetailList: RouteDetail[] = [];     
   DetailEmptyRecord:any;
   sDetailEmpty:string;
  
  sFilterGcBy: string = "";
  sSearchGcInGdmTable: string = "";
  oGdmDataEntity: any = {};
  oGdmDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oRouteDetail:any={};

  lIsGdmTypeDisabled: boolean = false;
   oDataEntity: any = {};
  oRouteMaster: RouteMaster = ROUTE_MASTER_VALUE;
  
  ngOnInit(): void {
    oGbThis = this;

  
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      console.log('Received query params:', params); 
      sGbEntityRowId = params['EntityRowId']  
      
      oGbThis.sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getRouteEntryPageData();
    });
 
  }
 
  onAddRouteDetail(): void {
console.log(oGbThis.oDataEntity);
   
    oGbThis.oDataEntity.routeDetail.push( oGbThis.DetailEmptyRecord);
    oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
    oGbThis.DetailEmptyRecord.RowId =  UtilityService.getRandomRowId();
}

  onRemoveRouteDetail(index: number): void {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index,oGbThis.oDataEntity.routeDetail)
   
  
  }
  onEditRouteDetail(RowId: any): void {
    const filteredRoutes = oGbThis.oDataEntity.routeDetail.filter(r => r.RowId === RowId);

      if (filteredRoutes.length > 0) {
      oGbThis.DetailEmptyRecord  = { ...filteredRoutes[0] }; 
    }
}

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

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.routeMaster)) {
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
      case 'SelectFromBranchForRoute':
       // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
        case 'SelectToBranchForRoute':
        ////  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
          break;
          case 'SelectVisitingBranchToSite':
           // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
            break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'SelectFromBranchForRoute':
        oGbThis.oDataEntity.routeMaster.FromBranch.Code = aSelectedRecords[0].Code;
          oGbThis.oDataEntity.routeMaster.FromBranch.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'FromBranch';
        break;
        case 'SelectToBranchForRoute':
          oGbThis.oDataEntity.routeMaster.ToBranch.Code = aSelectedRecords[0].Code;
          oGbThis.oDataEntity.routeMaster.ToBranch.Text = aSelectedRecords[0].Text;
          sComboTargetId = 'ToBranch';
          break;
          case 'SelectVisitingBranchToSite':
            oGbThis.DetailEmptyRecord.VisitingBranchToSite.Code = aSelectedRecords[0].Code;
            oGbThis.DetailEmptyRecord.VisitingBranchToSite.Text = aSelectedRecords[0].Text;
            sComboTargetId = 'VisitingBranchToSite';
            break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({ "target": { "id": sComboTargetId } }); }
    oGbThis.addDebugInfo(sShowInDebug);
    
  }
  onFormChangeEvent(oEvent: any) {
 }
  onClickGoToRouteList(oEvent: any, sEntityRowId:any) {
    let sRoutePath: string = "App/RouteList";   

    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: oGbThis.sGbLegacySessionId, EntityRowId: sEntityRowId },
      queryParamsHandling :null}
    );
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  getRouteEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
        "AppVariableNames": "",
        "AppListRefNames": "",
        "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse('LGT_ROUTE', 'getEntryPageData', oDataInPackets, true, function (oApiResponse: any) {
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';

        let oRefinedSessionData = oGbThis.oLocalStorageService.getSessionData();
        oGbThis.oLogisticSessionData = oRefinedSessionData;
        console.log("fetching", oApiResponse);
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        oGbThis.sDetailEmpty =oApiResponse.DataOutPackets["DetailEmptyRecord"];
     oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);
     oGbThis.DetailEmptyRecord.RowId =  UtilityService.getRandomRowId();
   
   oGbThis.lPageDataLoaded = Promise.resolve(true);

        if (oGbThis.oDataEntity?.routeMaster?.DataState) {
            lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.routeMaster);
            sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";
        
          } 
          else if(oGbThis.oDataEntity?.routeMaster?.DataState) {
            lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsUpdate(oGbThis.oDataEntity.routeMaster);
            sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";
        
          }
        else {
            sLoadMsg = "Route data not found or incomplete.";
        }

        sLoadMsg = (lIsNewEntity) ? "Please enter Route data to create new Route entry" : "Existing Route data loaded on page";
    });
}
isSubmitting: boolean = false;
onSubmitRouteForm(oEvent: any): void {
  if (this.isSubmitting) {
    return; 
  }
  this.isSubmitting = true;  
  let sUserEntryRouteEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
  
      oDataInPackets: any = { DataEntity: sUserEntryRouteEntityGraph },
      sContext = 'saveEntityGraph';

  let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.routeMaster);
  if (confirm('Are you sure you want to Save Entry?')) {
    oGbThis.oRestApiService.getPostApiResponse('LGT_ROUTE', sContext, oDataInPackets, true, (oApiResponse: any) => {
      if (oApiResponse.Result < 0) {
        console.error(oApiResponse.ErrorMsg);
      } else {
        console.log("datapass",oApiResponse)
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
        console.log('Data saved successfully:', oApiResponse.DataOutPackets);

        
        this.oRouter.navigate(['routeList'], {
          queryParams: {
            LegacySessionId: oGbThis.sGbLegacySessionId,
            EntityRowId: oGbThis.oDataEntity.routeMaster?.RowId || '-1',
            message: 'Route added successfully!', 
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
Managepresavevalidation(): string {
  let msg = "";

  const routeDetail = oGbThis.oDataEntity.routeDetail;

  // Validate Assignee
  if (
    !oGbThis.oDataEntity.routeMaster.FromBranch.Text ||
    oGbThis.oDataEntity.routeMaster.FromBranch.Code === '-1'
  ) {
    msg += "Please select From Branch. ";
  }
  if (
    !oGbThis.oDataEntity.routeMaster.ToBranch.Text ||
    oGbThis.oDataEntity.routeMaster.ToBranch.Code === '-1'
  ) {
    msg += "Please select From Branch. ";
  }
  if (!routeDetail || routeDetail.length === 0) {
    msg += "Please add at least one challan in detail. ";
  } else {
    // Filter out records with DBAction = 3
    const validDetails = routeDetail.filter(
      (d: any) => d.DataState && d.DataState.DBAction !== 3
    );

    if (validDetails.length === 0) {
      msg += "Please add at least one Route Sequence in detail. ";
    }
  }

  return msg.trim();
}
onSubmit(){
  const success = true; 

    if (success) {
      this.oRouter.navigate(['routeList'], {
        queryParams: {
          LegacySessionId: oGbThis.sGbLegacySessionId,
          EntityRowId: oGbThis.oDataEntity.routeMaster?.RowId || '-1',
         
        },
        queryParamsHandling: 'merge',
      });
          } else {
            this.oRouter.navigate(['routeList'], {
              queryParams: {
                LegacySessionId: oGbThis.sGbLegacySessionId,
                EntityRowId: oGbThis.oDataEntity.routeMaster?.RowId || '-1',
                message: 'Route Not Added!', 
              },
              queryParamsHandling: 'merge',
            });     
    }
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