import {LookupFieldComponent} from 'src/app/shared/lookup-field.component';
import {scanApi,scanSearch,exactScanMatch,prepareScannedDetail} from 'src/framework/scannerServices/scan-lookup';
import {PackageQuantityComponent} from 'src/framework/scannerServices/package-quantity.component';
import {inject,NgZone as ScanNgZone} from '@angular/core';
import {MatDialog as ScanMatDialog} from '@angular/material/dialog';
import {ClientConfigService} from 'src/framework/core/client-config.service';
import {ScannerService} from 'src/framework/scannerServices/scanner.service';
import {PackageScanController} from 'src/framework/scannerServices/package-scan-controller';
import {PackageScanPanelComponent} from 'src/framework/scannerServices/package-scan-panel.component';
import {larPackageRows} from 'src/framework/scannerServices/lar-package-rows';
import { IonMenuButton } from '@ionic/angular';
import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
import { CommonModule } from '@angular/common';
import { AfterViewInit, HostListener, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit, QueryList, ViewChildren, ViewChild, ViewContainerRef, ComponentRef, NgZone } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { RestApiService } from 'src/services/api.service';
import { FormsModule } from '@angular/forms';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle
} from 'ionicons/icons';
import { IonChip, IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent, IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList, IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment, IonToggle, IonCheckbox, IonRadioGroup, IonRadio } from '@ionic/angular';
import { LocalStorageService } from 'src/framework/core/localstorage.service';

import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference, EnableDisableEntry, ControlType, ObjectDateTime } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import {OperationDialogService as AlertController} from 'src/app/shared/operation-dialog.service';
// import { VehiclePage } from 'src/app/domain/Masters/vehicle/vehicle.page';
import { MatDialog } from '@angular/material/dialog';
import { UtilityService } from 'src/framework/core/utility.service';
import { UxMsgService } from 'src/framework/core/uxmsg.service';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';

interface SettlementSummaryRecord {
  GCCount: number,
  Quantity: number,
  Weight: number,
  Amount: number
}

let sGbComponentId = 'LGT_SET';   // Settlement Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageSettlementTypeState: any = {};
let ManageSettlementGcDataActions: any = {};
let ManageSettlementSummary: any = {};
let ManageSettlementClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageMsgPanel: any = {};
let oGbSettlementEnableDisableDataMatrix: any = {};
declare var $: any;

@Component({
  selector: 'app-settlemententry',
  templateUrl: './settlemententry.page.html',
  styleUrls: ['./settlemententry.page.scss'],
  standalone: true,
  imports: [LookupFieldComponent,PackageQuantityComponent,PackageScanPanelComponent,IonMenuButton, EntryHeaderCardComponent, EntryActionBarComponent, IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent,
    IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, IonToggle, IonCheckbox, IonRadioGroup, IonRadio],
})
export class SettlemententryPage implements OnInit {
  IsPostDone=0;
 private scanScanner=inject(ScannerService);private scanDialog=inject(ScanMatDialog);private scanZone=inject(ScanNgZone);private scanConfig=inject(ClientConfigService);
 scan=new PackageScanController({saveConfirmation:'api',module:'Settlement',head:'SettlementHead',details:'SettlementDetail',serviceUrl:()=>this.scanConfig.apiUrl,
 entity:()=>this.oSettlementDataEntity,setEntity:entity=>this.oSettlementDataEntity=entity,
 context:()=>({variables:this.oAppVariables,lists:this.oAppDataLists,empty:this.oSettlementDetailEmptyRecord,banks:this.oDropdownBankList,type:this.oSelectedSettlementType,post:this.IsPostDone}),setContext:c=>{this.oAppVariables=c?.variables||{};this.oAppDataLists=c?.lists||{};this.oSettlementDetailEmptyRecord=c?.empty||{};this.oDropdownBankList=c?.banks||{};this.oSelectedSettlementType=c?.type||'Temposheet';this.IsPostDone=c?.post||0;},
 session:()=>this.oLogisticSessionData,record:()=>sGbEntityRowId||'-1',setRecord:id=>sGbEntityRowId=id,editable:()=>this.IsPostDone!=1||this.oLogisticSessionData?.LoginUserAccessClass?.Text==='Admin',
 quantityValidationEnabled:()=>String(this.oAppVariables?.['LGT_IS_SCANN_VALIDATION_SETTELMENT']??'1').trim()==='1',

 lookup:lr=>this.lookupPackageCn(lr),mark:row=>{for(const item of row._scanItems||[row])this.oRafaiOrmWrapper.markDataRecordAsUpdated(item);},reload:()=>this.getSettlementEntryPageData()
 },this.scanScanner,this.scanDialog,this.scanZone);

 private async lookupPackageCn(lr:string):Promise<any>{
  const head=this.oSettlementDataEntity.SettlementHead;
  if(this.oSelectedSettlementType==='Temposheet'){
   if(!(Number(head.Temposheet?.Code)>0))throw new Error('Select a DRS before scanning its LRs.');
   const packets=await scanApi(this.oRestApiService,sGbComponentId,'getTemposheetChallenData',{TemposheetID:String(head.Temposheet.Code),LoginID:String(this.oLogisticSessionData?.LoginBranch?.Code)});
   const row=exactScanMatch(JSON.parse(packets.TemposheetChallenData)?.oChallenData||[],lr);
   return this.buildTempoScanRow(row);
  }
  const matches=await this.lookupSearch('LRId')(lr);
  const selected=exactScanMatch(matches,lr);
  const packets=await scanApi(this.oRestApiService,sGbComponentId,'getGCChallenData',{ChallenID:String(selected.InvoiceNo),LoginID:String(this.oLogisticSessionData?.LoginBranch?.Code)});
  const row=exactScanMatch(JSON.parse(packets.GCChallenData)?.oGCChallenData||[],lr);
  return this.buildGCScanRow(row);
 }
 lookupSearch(field:string):(term:string)=>Promise<any[]> {
  return term=>{
   const parameters:any={sLoginBranchRowId:this.oLogisticSessionData?.LoginBranch?.Code||0};
   if(field==='DRS')parameters.sDrsId=term;
   if(field==='LRId')parameters.sCustRowId=Number(this.oSettlementDataEntity?.SettlementHead?.Customer?.Code)>0?this.oSettlementDataEntity.SettlementHead.Customer.Code:'';
   return scanSearch(this.oRestApiService,({DRS:'SelectTemposheetApp',Bank:'SelectCommonBank',Party:'SelectCommonCustomer',LRId:'SelectChallenHeadForSettlementApp'} as any)[field],term,parameters);
  };
 }
 selectDetailOption(row:any,field:string,item:any){row[field]={Code:item.Code,Text:item.Text};this.oRafaiOrmWrapper.markDataRecordAsUpdated(row);if(field==='ops_status2app_elm')this.OpsChange({target:{value:item.Code}},row);this.scan.persist();}
private buildGCScanRow(source:any):any{
let oNewSettlementDetEmptyRecord: any = JSON.parse(JSON.stringify(this.oSettlementDetailEmptyRecord));
              oNewSettlementDetEmptyRecord.RowId = UtilityService.getRandomRowId();
              ;
              if (sGbEntityRowId != "-1") {
                oNewSettlementDetEmptyRecord.ParentRowId = sGbEntityRowId;
              }
              oNewSettlementDetEmptyRecord.challen2challen_head = source.Code;
              oNewSettlementDetEmptyRecord.lr2lr_head = source.LRRowID;

              oNewSettlementDetEmptyRecord.InvoiceNo = source.InvoiceNo;
              oNewSettlementDetEmptyRecord.transaction_date = this.oSettlementDataEntity.SettlementHead.transaction_date;

              oNewSettlementDetEmptyRecord.LRId = source.Text.split('|')[1];
              oNewSettlementDetEmptyRecord.LrPayType = source.LrPayType;

              oNewSettlementDetEmptyRecord.LrTotalWeight = parseFloat(source.LrTotalWeight.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.LrQuantity = source.LrQuantity;
              oNewSettlementDetEmptyRecord.Consignee = source.Consignee;
              oNewSettlementDetEmptyRecord.Consignee_Route = source.Consignee_Route;
              //  oNewSettlementDetEmptyRecord.Consignee_Route = this.oTemposheetChallenData.oChallenData[i].Consignee_Route;

              oNewSettlementDetEmptyRecord.LrPayType = source.LrPayType;
              oNewSettlementDetEmptyRecord.LrDeliveryType = source.LrDeliveryType;

              oNewSettlementDetEmptyRecord.Total_Received_Amount = parseFloat(source.Total_Received_Amount.toString()).toFixed(2);
              if (source.TDS != null) {
                oNewSettlementDetEmptyRecord.TDS = parseFloat(source.TDS.toString()).toFixed(2);
              }
              else {
                oNewSettlementDetEmptyRecord.TDS = 0;
              }
              if (source.Deduction != null) {
                oNewSettlementDetEmptyRecord.Deduction = parseFloat(source.Deduction.toString()).toFixed(2);
              }
              else {
                oNewSettlementDetEmptyRecord.Deduction = 0;
              }
              //oNewSettlementDetEmptyRecord.set_for2ts_head = 0;
              oNewSettlementDetEmptyRecord.createdate = this.oSettlementDataEntity.SettlementHead.EntryDate;
              if (this.oAppVariables?.['LGT_ISDEFAULT_CASHGC'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = this.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = this.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;
              }
              // oNewSettlementDetEmptyRecord.ModeOfPayment.Code = this.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;
              // oNewSettlementDetEmptyRecord.ModeOfPayment.Text = this.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;

              oNewSettlementDetEmptyRecord.CGST = parseFloat(source.CGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.SGST = parseFloat(source.SGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.IGST = parseFloat(source.IGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.CSAMOUNT = parseFloat(source.WithoutGSTtotal_amount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.TotalAmount = parseFloat(source.total_amount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.transaction_id = this.oSettlementDataEntity.SettlementHead.transaction_id;
              oNewSettlementDetEmptyRecord.Bank.Code = this.oSettlementDataEntity.SettlementHead.Bank.Code;
              oNewSettlementDetEmptyRecord.Bank.Text = this.oSettlementDataEntity.SettlementHead.Bank.Text;


              
return prepareScannedDetail(oNewSettlementDetEmptyRecord);
}
private buildTempoScanRow(source:any):any{
let oNewSettlementDetEmptyRecord: any = JSON.parse(JSON.stringify(this.oSettlementDetailEmptyRecord));
              oNewSettlementDetEmptyRecord.RowId = UtilityService.getRandomRowId();
              ;
              if (sGbEntityRowId != "-1") {
                oNewSettlementDetEmptyRecord.ParentRowId = sGbEntityRowId;
              }
              oNewSettlementDetEmptyRecord.challen2challen_head = source.row_id;
              oNewSettlementDetEmptyRecord.lr2lr_head = source.lr_head;
              oNewSettlementDetEmptyRecord.LrQuantity = source.LrQuantity;
              oNewSettlementDetEmptyRecord.Consignee = source.Consignee;
              oNewSettlementDetEmptyRecord.Consignee_Route = source.Consignee_Route;
              oNewSettlementDetEmptyRecord.LrPayType = source.LrPayType;
              oNewSettlementDetEmptyRecord.LrDeliveryType = source.LrDeliveryType;

              oNewSettlementDetEmptyRecord.InvoiceNo = source.challen_id;
              oNewSettlementDetEmptyRecord.IsRec = source.IsRec;
              oNewSettlementDetEmptyRecord.transaction_date = (new Date()).toISOString().substring(0, 10);

              oNewSettlementDetEmptyRecord.DoorDeliveryAmount = parseFloat(
                (source.DoorDeliveryAmount === null ? 0.0 : source.DoorDeliveryAmount)
              );
              oNewSettlementDetEmptyRecord.HamaliAmount = parseFloat(
                (source.HamaliAmount === null ? 0.0 : source.HamaliAmount)
              );
              oNewSettlementDetEmptyRecord.ChargeDetailsRowId = parseInt(source.ChargeDetailsRowId)

              oNewSettlementDetEmptyRecord.LrPayType = source.LrPayType;
              oNewSettlementDetEmptyRecord.LrTotalWeight = parseFloat(source.LrTotalWeight);
              oNewSettlementDetEmptyRecord.LrQuantity = parseFloat(source.LrQuantity);
              oNewSettlementDetEmptyRecord.Consignee = source.Consignee;
              oNewSettlementDetEmptyRecord.Consignee_Route = source.Consignee_Route;

              oNewSettlementDetEmptyRecord.LrDeliveryType = source.LrDeliveryType;

              oNewSettlementDetEmptyRecord.LRId = source.lr_id;
              oNewSettlementDetEmptyRecord.Total_Received_Amount = parseFloat(source.TotalAmount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.TDS = 0
              oNewSettlementDetEmptyRecord.Deduction = 0
              oNewSettlementDetEmptyRecord.set_for2ts_head = this.oSettlementDataEntity.SettlementHead.Temposheet.Code;
              oNewSettlementDetEmptyRecord.createdate = this.oSettlementDataEntity.SettlementHead.EntryDate;
              oNewSettlementDetEmptyRecord.CGST = parseFloat(source.CGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.SGST = parseFloat(source.SGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.IGST = parseFloat(source.IGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.TotalAmount = parseFloat(source.TotalAmount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.CSAMOUNT = parseFloat(source.WithoutGSTtotal_amount.toString()).toFixed(2);
              var MOT = this.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === 'CASH');
              var MOTCREDIT = this.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === 'CREDIT');
              var MOTCHEQUE = this.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === 'CHEQUE');
              var MOTUPICREDIT = this.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === "UPI CREDIT");
              if (this.oAppVariables?.['LGT_ISDEFAULT_CASH'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOT.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOT.Text;
              }
              if (this.oAppVariables?.['LGT_IS_COM_MODE_UPI_CRED'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTUPICREDIT.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTUPICREDIT.Text;
              }
              if (this.oAppVariables?.['LGT_IS_COM_MODE_CRED'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTCREDIT.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTCREDIT.Text;
              }
              if (this.oAppVariables?.['LGT_ISDEFAULT_CHEQUE'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTCHEQUE.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTCHEQUE.Text;
              }
              var OPS = this.oAppDataLists.SETTLEMENT_STATUS.find((x: { RefText: string; }) => x.RefText == "DELIVERY_DONE")
              oNewSettlementDetEmptyRecord.ops_status2app_elm.Code = OPS.Code;
              oNewSettlementDetEmptyRecord.ops_status2app_elm.Text = OPS.Text;
              oNewSettlementDetEmptyRecord.LrRemark = '';
              
return prepareScannedDetail(oNewSettlementDetEmptyRecord);
}
 ionViewWillLeave(){this.scan.leave();}
 ionViewDidEnter(){if(!this.scan.ready&&this.scan.key&&this.scan.restore())this.lPageDataLoaded=Promise.resolve(true);}
 ngOnDestroy(){this.scan.leave();}

  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;

  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  oSettlementDataEntity: any = {};
  oSettlementDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oDropdownBankList: any = {};
  ISShow: boolean = true;
  ISTempo: boolean = true;
  ISGC: boolean = false;
  ISParty: boolean = false;
  ISPartyModl: boolean = true;
  ISVarFinal: boolean = false;
  oSelectedSettlementType: string = 'Temposheet';
  sDebugInfo: string = '';
  settlementSearchModel: any = { Code: '', Text: '' };
  filteredDRSID: ObjectReference[] = [];
  filteredBank: ObjectReference[] = [];
  filteredParty: ObjectReference[] = [];
  filteredLrId: ObjectReference[] = [];
  isCardView = true;
  private requestedDrsRowId: string = '';
  private requestedDrsNo: string = '';

  constructor(
    public dialog: MatDialog,
    public ngZone: NgZone,
    private modalController: ModalController,
    private alertController: AlertController,
    private navCtrl: NavController,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oActivatedRoute: ActivatedRoute,
    private featuresService: featuresService,
    private oRestApiService: RestApiService,
    private router: Router,
    private oLocalStorageService: LocalStorageService) {
    addIcons({ closeCircle, documentTextOutline, businessOutline, addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline, wallet });
  }

  async ngOnInit(): Promise<void> {
    oGbThis = this;
    oGbThis.oSelectedSettlementType = 'Temposheet';
    oGbThis.ISShow = true;
    oGbThis.ISPartyModl = true;
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.requestedDrsRowId = params['DrsRowId'] || '';
      oGbThis.requestedDrsNo = params['DrsNo'] || '';
      oGbThis.getSettlementEntryPageData();
    });
  }

  fieldsChange(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {
      oGbThis.oSettlementDataEntity.SettlementHead.isFinal = 1;
    }
    else {
      oGbThis.oSettlementDataEntity.SettlementHead.isFinal = 0;
    }
  }

  toggleView(event: any): void {
    oGbThis.isCardView = event.detail.checked;

    console.log(
      'Settlement View switched:',
      oGbThis.isCardView ? 'Card View' : 'Table View'
    );
  }

  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageSettlementGcDataActions.removeSelectedGcFromSettlementEntity(sTargetId);
  }

  processSettlementDynamicEnableDisableDataMatrix(item: any): boolean {
    let sPayOPSRefText: string = '', lRetValue: boolean = false;
    lRetValue = false;
    if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
      let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(item)
      if (!lIsNewDataEntity) {
        var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === item.ops_status2app_elm.Code)

        sPayOPSRefText = OPS.RefText;
        // if(sPayOPSRefText!='DELIVERY_DONE')
        //   {
        //     lRetValue=true;
        //   }
        //   else
        //   {
        if (oGbThis.IsPostDone == 1) {
          lRetValue = true;
        }
        // }

      }

    }

    return lRetValue;
  }


  onInputChange(event: any, fieldType: string) {
    const input = (event?.target?.value || '').toLowerCase();
    if (!input) {
      this.clearFilteredLists(fieldType);

      return;
    }
    if (input && input.trim().length >= 3) {
      const sGbComponentId = 'SYS_COMBO_DIALOGS';
      const sContext = 'Get_SearchDataList';

      let configId = '';
      let customParms: any = {};
      let userSearchText = `%${input}%`; // default with wildcards

      switch (fieldType) {
        case 'DRS':
          configId = 'SelectTemposheetApp';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0,
            sDrsId: oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Text
          };
          break;
        case 'Bank':
          configId = 'SelectCommonBank';
          customParms = { sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;
        case 'Party':
          configId = 'SelectCommonCustomer';
          customParms = { sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;
        case 'LRId':
          configId = 'SelectChallenHeadForSettlementApp';
          customParms = {
            sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0,
            sCustRowId: parseInt(oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code) <= 0 ? '' : oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code
          };
          break;
      }

      // Prepare SearchSpec
      const oSearchSpec: any = {
        ConfigId: configId,
        ComboDialogMode: 1,
        UserSearchText: userSearchText,
        UmbrellaSearchText: '%%',
        ExcludeRowIds: '',
        ProcessExcludeRowIds: true,
        CustomSearchParms: customParms
      };

      const oDataInPackets: any = {
        SearchSpec: JSON.stringify(oSearchSpec)
      };

      oGbThis.oRestApiService.getPostApiResponse(
        sGbComponentId,
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse?.oDataOutPackets) {
            const aServerConfigs = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);
            const suggestions = aServerConfigs?.SearchDataResult?.resultDataRows || [];

            switch (fieldType) {
              case 'DRS':
                oGbThis.filteredDRSID = suggestions;
                break;
              case 'Bank':
                oGbThis.filteredBank = suggestions;
                break;
              case 'Party':
                oGbThis.filteredParty = suggestions;
                break;
              case 'LRId':
                oGbThis.filteredLrId = suggestions;
                break;
            }

          }
          else {
            oGbThis.clearFilteredLists(fieldType);
          }
        }
      );
    } else {
      oGbThis.clearFilteredLists(fieldType);
    }
  }

  // Clear list when no input
  clearFilteredLists(fieldType: string) {
    switch (fieldType) {
      case 'DRS': oGbThis.filteredDRSID = []; break;
      case 'Bank': oGbThis.filteredBank = []; break;
      case 'Party': oGbThis.filteredParty = []; break;
      case 'LRId': oGbThis.filteredLrId = []; break;
    }
  }

  clearField(fieldType: string) {
    switch (fieldType) {
      case 'DRS':
        this.oSettlementDataEntity.SettlementHead.Temposheet = { Code: '', Text: '' };
        this.filteredDRSID = [];
        break;
      case 'Bank':
        this.oSettlementDataEntity.SettlementHead.Bank = { Code: '', Text: '' };
        this.filteredBank = [];
        break;
      case 'Party':
        this.oSettlementDataEntity.SettlementHead.Customer = { Code: '', Text: '' };
        this.filteredParty = [];
        break;
      case 'LRId':
        this.settlementSearchModel = { Code: '', Text: '' };
        this.filteredLrId = [];
        break;
    }
  }

  // Select suggestion
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'DRS':
        oGbThis.oSettlementDataEntity.SettlementHead.Temposheet = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.addLrtoGrid();
        oGbThis.filteredDRSID = [];
        break;
      case 'Bank':
        oGbThis.oSettlementDataEntity.SettlementHead.Bank = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredBank = [];
        break;
      case 'Party':
        oGbThis.oSettlementDataEntity.SettlementHead.Customer = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredParty = [];
        break;
      case 'LRId':
        oGbThis.settlementSearchModel = { Code: suggestion.Code, Text: suggestion.Text };
        oGbThis.oAppLrDataLists = suggestion;
        oGbThis.addLrtoGrid();
        let lHeaderFieldChanged = false;
        oGbThis.filteredLrId = [];
        break;
    }
  }

  addLrtoGrid(): void {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    if (oGbThis.ISShow) {
      let oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails(),
        sDuplicateMsg: string = "Temposheet No '{0}' already added to Settlement, cannot add again";

      let lRetValue = oSettlementRowDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
        let lFound = (oDataRecord.set_for2ts_head === oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code) ? true : false;
        //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
        return lFound;
      });


      if (!lRetValue) {
        oGbThis.GetTemposheetChallen(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code, oSessionData.LoginBranch.Code);
        oGbThis.settlementSearchModel = {
          Code: '',
          Text: ''
        };
        oGbThis.filteredLrId = [];
      }
      else {
        sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Text);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
        oGbThis.settlementSearchModel = { Code: '', Text: '' };
        oGbThis.filteredLrId = [];
      }
    }
    else {


      let oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails(),
        sDuplicateMsg: string = "GC No '{0}' already added to Settlement, cannot add again";

      let lRetValue = oSettlementRowDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
        let lFound = (parseInt(oDataRecord.challen2challen_head) === parseInt(oGbThis.oAppLrDataLists.Code)) ? true : false;
        //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
        return lFound;
      });


      if (!lRetValue) {
        oGbThis.GetGCChallen(oGbThis.oAppLrDataLists.InvoiceNo, oSessionData.LoginBranch.Code)
        oGbThis.settlementSearchModel = { Code: '', Text: '' };
        oGbThis.filteredLrId = [];

      }
      else {
        sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists.lrid);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
      }
      oGbThis.settlementSearchModel = { Code: '', Text: '' };
      oGbThis.filteredLrId = [];
    }
  }

  GetGCChallen(ChalID: number, LoginId: number): void {
    let lReadyToCallApi = false, sContext = 'getGCChallenData';
    let oDataInPackets: any = {
      "ChallenID": ChalID.toString(),
      "LoginID": LoginId.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oGCChallenEntityData = JSON.parse(oApiResponse.DataOutPackets["GCChallenData"]);

      if (oGbThis.oGCChallenEntityData != null) {
        if (oGbThis.oGCChallenEntityData.oGCChallenData != null) {
          if (oGbThis.oGCChallenEntityData.oGCChallenData.length > 0) {
            for (let i = 0; i < oGbThis.oGCChallenEntityData.oGCChallenData.length; i++) {
              let oNewSettlementDetEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSettlementDetailEmptyRecord));
              oNewSettlementDetEmptyRecord.RowId = UtilityService.getRandomRowId();
              ;
              if (sGbEntityRowId != "-1") {
                oNewSettlementDetEmptyRecord.ParentRowId = sGbEntityRowId;
              }
              oNewSettlementDetEmptyRecord.challen2challen_head = oGbThis.oGCChallenEntityData.oGCChallenData[i].Code;
              oNewSettlementDetEmptyRecord.lr2lr_head = oGbThis.oGCChallenEntityData.oGCChallenData[i].LRRowID;

              oNewSettlementDetEmptyRecord.InvoiceNo = oGbThis.oGCChallenEntityData.oGCChallenData[i].InvoiceNo;
              oNewSettlementDetEmptyRecord.transaction_date = oGbThis.oSettlementDataEntity.SettlementHead.transaction_date;

              oNewSettlementDetEmptyRecord.LRId = oGbThis.oGCChallenEntityData.oGCChallenData[i].Text.split('|')[1];
              oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrPayType;

              oNewSettlementDetEmptyRecord.LrTotalWeight = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].LrTotalWeight.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.LrQuantity = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrQuantity;
              oNewSettlementDetEmptyRecord.Consignee = oGbThis.oGCChallenEntityData.oGCChallenData[i].Consignee;
              oNewSettlementDetEmptyRecord.Consignee_Route = oGbThis.oGCChallenEntityData.oGCChallenData[i].Consignee_Route;
              //  oNewSettlementDetEmptyRecord.Consignee_Route = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee_Route;

              oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrPayType;
              oNewSettlementDetEmptyRecord.LrDeliveryType = oGbThis.oGCChallenEntityData.oGCChallenData[i].LrDeliveryType;

              oNewSettlementDetEmptyRecord.Total_Received_Amount = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].Total_Received_Amount.toString()).toFixed(2);
              if (oGbThis.oGCChallenEntityData.oGCChallenData[0].TDS != null) {
                oNewSettlementDetEmptyRecord.TDS = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].TDS.toString()).toFixed(2);
              }
              else {
                oNewSettlementDetEmptyRecord.TDS = 0;
              }
              if (oGbThis.oGCChallenEntityData.oGCChallenData[0].Deduction != null) {
                oNewSettlementDetEmptyRecord.Deduction = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].Deduction.toString()).toFixed(2);
              }
              else {
                oNewSettlementDetEmptyRecord.Deduction = 0;
              }
              //oNewSettlementDetEmptyRecord.set_for2ts_head = 0;
              oNewSettlementDetEmptyRecord.createdate = oGbThis.oSettlementDataEntity.SettlementHead.EntryDate;
              if (oGbThis.oAppVariables?.['LGT_ISDEFAULT_CASHGC'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;
              }
              // oNewSettlementDetEmptyRecord.ModeOfPayment.Code = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code;
              // oNewSettlementDetEmptyRecord.ModeOfPayment.Text = oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Text;

              oNewSettlementDetEmptyRecord.CGST = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].CGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.SGST = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].SGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.IGST = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].IGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.CSAMOUNT = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].WithoutGSTtotal_amount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.TotalAmount = parseFloat(oGbThis.oGCChallenEntityData.oGCChallenData[i].total_amount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.transaction_id = oGbThis.oSettlementDataEntity.SettlementHead.transaction_id;
              oNewSettlementDetEmptyRecord.Bank.Code = oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code;
              oNewSettlementDetEmptyRecord.Bank.Text = oGbThis.oSettlementDataEntity.SettlementHead.Bank.Text;


              oGbThis.oSettlementDataEntity.SettlementDetail.push(oNewSettlementDetEmptyRecord);

            }
          }
        }
      }

      // $("input[name='TemposheetNo_input']").val('');
      // $("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus();

    });
  }

  GetTemposheetChallen(TemposheetID: number, LoginId: number): void {
    let lReadyToCallApi = false, sContext = 'getTemposheetChallenData';
    let oDataInPackets: any = {
      "TemposheetID": TemposheetID.toString(),
      "LoginID": LoginId.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let sDebugMsg: string = 'GetTemposheetChallen() API with DRS Row Id, Branch Row Id {0} {1} as parameters. #Records and 20th data row returned from API = ';
      oGbThis.oTemposheetChallenData = JSON.parse(oApiResponse.DataOutPackets["TemposheetChallenData"]);

      console.log(sDebugMsg.replace('{0}', TemposheetID.toString()).replace('{1}', LoginId.toString())
        + oGbThis.oTemposheetChallenData.oChallenData.length + ' , '
        + JSON.stringify(oGbThis.oTemposheetChallenData.oChallenData[0]) + ' , '
        + Object.keys(oGbThis.oSettlementDetailEmptyRecord) + ' , '
        + JSON.stringify(oGbThis.oTemposheetData));
      if (oGbThis.oTemposheetChallenData != null) {
        if (oGbThis.oTemposheetChallenData.oChallenData != null) {
          if (oGbThis.oTemposheetChallenData.oChallenData.length > 0) {
            for (let i = 0; i < oGbThis.oTemposheetChallenData.oChallenData.length; i++) {
              let oNewSettlementDetEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSettlementDetailEmptyRecord));
              oNewSettlementDetEmptyRecord.RowId = UtilityService.getRandomRowId();
              ;
              if (sGbEntityRowId != "-1") {
                oNewSettlementDetEmptyRecord.ParentRowId = sGbEntityRowId;
              }
              oNewSettlementDetEmptyRecord.challen2challen_head = oGbThis.oTemposheetChallenData.oChallenData[i].row_id;
              oNewSettlementDetEmptyRecord.lr2lr_head = oGbThis.oTemposheetChallenData.oChallenData[i].lr_head;
              oNewSettlementDetEmptyRecord.LrQuantity = oGbThis.oTemposheetChallenData.oChallenData[i].LrQuantity;
              oNewSettlementDetEmptyRecord.Consignee = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee;
              oNewSettlementDetEmptyRecord.Consignee_Route = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee_Route;
              oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oTemposheetChallenData.oChallenData[i].LrPayType;
              oNewSettlementDetEmptyRecord.LrDeliveryType = oGbThis.oTemposheetChallenData.oChallenData[i].LrDeliveryType;

              oNewSettlementDetEmptyRecord.InvoiceNo = oGbThis.oTemposheetChallenData.oChallenData[i].challen_id;
              oNewSettlementDetEmptyRecord.IsRec = oGbThis.oTemposheetChallenData.oChallenData[i].IsRec;
              oNewSettlementDetEmptyRecord.transaction_date = (new Date()).toISOString().substring(0, 10);

              oNewSettlementDetEmptyRecord.DoorDeliveryAmount = parseFloat(
                (oGbThis.oTemposheetChallenData.oChallenData[i].DoorDeliveryAmount === null ? 0.0 : oGbThis.oTemposheetChallenData.oChallenData[i].DoorDeliveryAmount)
              );
              oNewSettlementDetEmptyRecord.HamaliAmount = parseFloat(
                (oGbThis.oTemposheetChallenData.oChallenData[i].HamaliAmount === null ? 0.0 : oGbThis.oTemposheetChallenData.oChallenData[i].HamaliAmount)
              );
              oNewSettlementDetEmptyRecord.ChargeDetailsRowId = parseInt(oGbThis.oTemposheetChallenData.oChallenData[i].ChargeDetailsRowId)

              oNewSettlementDetEmptyRecord.LrPayType = oGbThis.oTemposheetChallenData.oChallenData[i].LrPayType;
              oNewSettlementDetEmptyRecord.LrTotalWeight = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].LrTotalWeight);
              oNewSettlementDetEmptyRecord.LrQuantity = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].LrQuantity);
              oNewSettlementDetEmptyRecord.Consignee = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee;
              oNewSettlementDetEmptyRecord.Consignee_Route = oGbThis.oTemposheetChallenData.oChallenData[i].Consignee_Route;

              oNewSettlementDetEmptyRecord.LrDeliveryType = oGbThis.oTemposheetChallenData.oChallenData[i].LrDeliveryType;

              oNewSettlementDetEmptyRecord.LRId = oGbThis.oTemposheetChallenData.oChallenData[i].lr_id;
              oNewSettlementDetEmptyRecord.Total_Received_Amount = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].TotalAmount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.TDS = 0
              oNewSettlementDetEmptyRecord.Deduction = 0
              oNewSettlementDetEmptyRecord.set_for2ts_head = oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code;
              oNewSettlementDetEmptyRecord.createdate = oGbThis.oSettlementDataEntity.SettlementHead.EntryDate;
              oNewSettlementDetEmptyRecord.CGST = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].CGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.SGST = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].SGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.IGST = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].IGST.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.TotalAmount = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].TotalAmount.toString()).toFixed(2);
              oNewSettlementDetEmptyRecord.CSAMOUNT = parseFloat(oGbThis.oTemposheetChallenData.oChallenData[i].WithoutGSTtotal_amount.toString()).toFixed(2);
              var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === 'CASH');
              var MOTCREDIT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === 'CREDIT');
              var MOTCHEQUE = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === 'CHEQUE');
              var MOTUPICREDIT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Text: string; }) => x.Text.toUpperCase() === "UPI CREDIT");
              if (oGbThis.oAppVariables?.['LGT_ISDEFAULT_CASH'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOT.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOT.Text;
              }
              if (oGbThis.oAppVariables?.['LGT_IS_COM_MODE_UPI_CRED'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTUPICREDIT.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTUPICREDIT.Text;
              }
              if (oGbThis.oAppVariables?.['LGT_IS_COM_MODE_CRED'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTCREDIT.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTCREDIT.Text;
              }
              if (oGbThis.oAppVariables?.['LGT_ISDEFAULT_CHEQUE'] == '1') {
                oNewSettlementDetEmptyRecord.ModeOfPayment.Code = MOTCHEQUE.Code;
                oNewSettlementDetEmptyRecord.ModeOfPayment.Text = MOTCHEQUE.Text;
              }
              var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { RefText: string; }) => x.RefText == "DELIVERY_DONE")
              oNewSettlementDetEmptyRecord.ops_status2app_elm.Code = OPS.Code;
              oNewSettlementDetEmptyRecord.ops_status2app_elm.Text = OPS.Text;
              oNewSettlementDetEmptyRecord.LrRemark = '';
              oGbThis.oSettlementDataEntity.SettlementDetail.push(oNewSettlementDetEmptyRecord);

            }
          }
        }
      }
      oGbThis.ManageMaxWeight();
      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus();

    });
  }

  ManageMaxWeight() {
    if (oGbThis.ISTempo) {
      let dThresholdWightToLockDdr: number = parseFloat(oGbThis.oAppVariables['WEIGHTOFGCLOCKFOREXPS']);
      oGbThis.oSettlementDataEntity.SettlementDetail.forEach((element: { LrTotalWeight: number; DoorDeliveryAmount: number; HamaliAmount: number; }) => {
        if (element.LrTotalWeight >= dThresholdWightToLockDdr) {
          element.DoorDeliveryAmount = 0;
          element.HamaliAmount = 0;
        }
      });
    }
  }

  OpsChange(values: any, settlement: any): void {
    const selectedCode = values.target.value;

    const selectedOption = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find(
      (x: any) => x.Code == selectedCode
    );

    if (selectedOption) {
      settlement.ops_status2app_elm.Code = selectedOption.Code;
      settlement.ops_status2app_elm.Text = selectedOption.Text;
    }
    console.log("value", values.currentTarget?.checked);
    let reset: boolean = false;
    if (values.target.value == "-1") {
      reset = true;
    }
    else {
      var OPS = selectedOption;
      if (OPS?.RefText == "RETURN_T" || OPS?.RefText == "RTO_T") {
        reset = true;
      }
    }
    if (reset) {
      //var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(x => x.Code === "-1");
      var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { RefText: string; }) => x.RefText === 'CASH') || {Code:'-1',Text:'Please Select'};
      settlement.ModeOfPayment.Code = MOT.Code;
      settlement.ModeOfPayment.Text = MOT.Text;
      settlement.transaction_id = 0;
      settlement.transaction_date = (new Date()).toISOString().substring(0, 10);
      var Bank = oGbThis.oDropdownBankList.find((x: { Code: number|string; }) => String(x.Code) === '-1') || {Code:'-1',Text:'Please Select'};

      settlement.Bank.Code = Bank.Code;
      settlement.Bank.Text = Bank.Text;

      settlement.Total_Received_Amount = settlement.TotalAmount;
      settlement.TDS = 0;
      settlement.Deduction = 0;
      var Reasondata = oGbThis.oSettlementDataEntity.reasondata.find((x: { Code: number|string; }) => String(x.Code) === '-1') || {Code:'-1',Text:'Please Select'};

      settlement.DeductionReason.Code = Reasondata.Code;
      settlement.DeductionReason.Text = Reasondata.Text;

      var RetReasondata = oGbThis.oSettlementDataEntity.returnreasondata.find((x: { Code: number|string; }) => String(x.Code) === '-1') || {Code:'-1',Text:'Please Select'};

      settlement.ReturnReason.Code = RetReasondata.Code;
      settlement.ReturnReason.Text = RetReasondata.Text;

    }

  }

  isHamaliAndDdrDisabled(oSettlementDetail: any, sColumnId: string) {
    let lRetValue: boolean = false, lGotContractRate: boolean = (oSettlementDetail.ChargeDetailsRowId > 0 ? true : false),
      dHamaliAmount: number = parseFloat(oSettlementDetail.HamaliAmount), dDdrAmount: number = parseFloat(oSettlementDetail.DoorDeliveryAmount),
      lNoManualEntryAllowed: boolean = parseInt(oGbThis.oAppVariables['ISCOMPUSORYTSHAMALIANDDOORDEL']) > 0 ? true : false,
      dThresholdWightToLockDdr: number = parseFloat(oGbThis.oAppVariables['WEIGHTOFGCLOCKFOREXPS']);

    if (lNoManualEntryAllowed) {
      lRetValue = false;
    } else if (oSettlementDetail.LrPayType === 'TBB') {
      lRetValue = true;
    }
    // else if (sColumnId === 'DDR' && !this.isDoorDelivery(oSettlementDetail.LrDeliveryType)){
    //   lRetValue = true;
    // }
    else {
      if (lGotContractRate) {
        if ((sColumnId === 'DDR')) {//&& (dDdrAmount > 0)
          lRetValue = true;
        } else if ((sColumnId === 'HML')) {//&& (dHamaliAmount > 0)
          lRetValue = true;
        }
      } else if ((sColumnId === 'DDR')) {
        lRetValue = true;
        if ((oSettlementDetail.LrTotalWeight >= dThresholdWightToLockDdr)) {
          oSettlementDetail.DoorDeliveryAmount = 0;
        }

      } else if ((sColumnId === 'DDR') || (sColumnId === 'HML')) {
        lRetValue = true;
      }
    }
    return lRetValue;
  }

  TDSChange(values: any): void {
    if (values.Deduction === '' || values.Deduction == null) values.Deduction = 0;
    if (values.TDS === '' || values.TDS == null) values.TDS = 0;
    if (values.AdditionalCharge === '' || values.AdditionalCharge == null) values.AdditionalCharge = 0;

    // Always take CSAMOUNT as the original base
    let baseAmount = Number(values.CSAMOUNT) || 0;
    let additional = Number(values.AdditionalCharge) || 0;
    let tds = Number(values.TDS) || 0;
    let deduction = Number(values.Deduction) || 0;

    // New total = CSAMOUNT + AdditionalCharge
    let adjustedTotal = baseAmount + additional;

    // Received = adjustedTotal - (TDS + Deduction)
    let received = adjustedTotal - (tds + deduction);

    if (received < 0) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'TDS Val',
        "TDS and Deduction should be less than CSAmount + AdditionalCharge",
        ['Ok']
      );

      values.TDS = 0;
      values.Deduction = 0;
      values.AdditionalCharge = 0;

      adjustedTotal = baseAmount;
      received = baseAmount;
    }

    values.TotalAmount = adjustedTotal;
    values.Total_Received_Amount = received;
  }

  isTBBLr(oSettlementDetail: any) {
    return oSettlementDetail.LrPayType === 'TBB' ? true : false;
  }
  isToPay(oSettlementDetail: any) {
    return (oSettlementDetail.LrPayType === 'TO_PAY' || oSettlementDetail.LrPayType === 'To Pay') ? true : false;
  }

  public async refreshData(event: any) {
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId']
    });


    if (sGbEntityRowId) {
      if (sGbEntityRowId === '-1') {
        sGbEntityRowId = sGbEntityRowId;
        oGbThis.getSettlementEntryPageData();
      }
    }
    else {
      console.error("No valid identifiers found in query parameters.");
    }
    event.target.complete();
  }

  // onSettlementTypeChange(event: any) {
  //   oGbThis.oSelectedSettlementType = event.detail.value;
  // }

  // onFormChangeEvent(oEvent: any) {
  //   let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  //   oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oSettlementDataEntity.SettlementHead);
  //   //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrDetails);
  // }


  onFormChangeEvent(oEvent: any): void {

    const selectedType = oEvent?.detail?.value || 'Temposheet';

    oGbThis.oSelectedSettlementType = selectedType;

    if (selectedType === 'Temposheet') {

      oGbThis.ISShow = true;
      oGbThis.ISPartyModl = true;

      oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 1;

      oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code = '-1';
      oGbThis.oSettlementDataEntity.SettlementHead.Customer.Text = '';

    }

    else if (selectedType === 'GCWise') {

      oGbThis.ISShow = false;
      oGbThis.ISPartyModl = false;

      oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 2;

      oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code = '-1';
      oGbThis.oSettlementDataEntity.SettlementHead.Customer.Text = '';

    }

    else if (selectedType === 'PartyWise') {

      oGbThis.ISShow = false;
      oGbThis.ISPartyModl = true;

      oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 3;

    }
  }



  processSettlementEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false, oSpecification: EnableDisableEntry = oGbSettlementEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = false, sTsTempo: string = '', sPsRadio: string = '', sSettled: string = '', sPayModeRefText: string = '', scomboParty: string = '',
      aNonSettleAdvanceFields: string[] = ['CheqTransNo', 'CheqTransDate', 'Bank'],
      aNonsettleRadioAdvanceFields: string[] = ['TempoWiseRadio', 'GCWiseRadio', 'PartyWiseRadio'];;
    //console.log("oSelectedSettlementType "+oGbThis.oSelectedSettlementType);
    /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */

    if ((aNonSettleAdvanceFields.indexOf(sControlId) > -1)) {
      var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Code: any; }) => x.Code === oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code)

      sPayModeRefText = MOT.RefText;
    }
    if ((aNonsettleRadioAdvanceFields.indexOf(sControlId) > -1)) {
      if (ManageSettlementGcDataActions.isSettlementContainsAtLeastOneGC()) {
        sPsRadio = 'TRUE';
      }
    }

    if (sControlId == 'IsTempoCheck') {
      if (oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code > -1) {
        sTsTempo = 'TRUE';
      }
      else {
        sTsTempo = '';
      }
      //console.log('sTsTempo '+sTsTempo);
    }
    if (sControlId == 'IsTempoCheck') {
      if (oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code > -1) {
        sTsTempo = 'TRUE';
      }
      else {
        sTsTempo = '';
      }
      //console.log('sTsTempo '+sTsTempo);
    }
    // if(oGbThis.oSelectedSettlementType === 'PartyWise' && parseInt(oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code) < 0 )
    // {
    //   oGbThis.ISPartyModl=true;
    // }
    // else
    // {
    //   oGbThis.ISPartyModl=false;
    // }

    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {

        lTelrikEnableState = lRetValue ? false : true;
        if (typeof ($) !== 'undefined' && oGbThis.oComboDialogService) {
          oGbThis.oComboDialogService.enableOrDisableComboInputs(
            sControlId,
            lTelrikEnableState
          );
        }
      }
      //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
    }
    return lRetValue;
  }


  getSettlementEntryPageData(): void {
    if(this.scan.restore()){this.lPageDataLoaded=Promise.resolve(true);return;}
    let lReadyToCallApi = false, sContext = 'getSettlementEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_SHOW_CONSINEE_ROUTE,LGT_IS_SCANN_VALIDATION_SETTELMENT,LGT_IS_COM_MODE_CRED,LGT_IS_PARTIAL_DS,LGT_IS_COM_MODE_UPI,LGT_IS_COM_MODE_UPI_CRED,LGT_ISDEFAULT_CHEQUE,ISCOMPUSORYTSHAMALIANDDOORDEL,LGT_ISDEFAULT_CASH,LGT_IS_DISABLEFINALNONADMIN,LGT_ISDEFAULT_CASHGC,LGT_IS_EDITADMINFINAL,WEIGHTOFGCLOCKFOREXPS,LGT_DRS_SETTLEMENT_PRINT_URL,Lgt_disableCSdrs_Deducton,Lgt_disableTds",
      "AppListRefNames": "BILL_RECEIPT_TYPES,SETTLEMENT_STATUS",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oSettlementDataEntity = JSON.parse(oApiResponse.DataOutPackets["SettlementDataEntity"]);
      if (sGbEntityRowId === '-1' && oGbThis.requestedDrsRowId) {
        oGbThis.oSelectedSettlementType = 'Temposheet';
        oGbThis.oSettlementDataEntity.SettlementHead.settlement_by = 1;
        oGbThis.oSettlementDataEntity.SettlementHead.Temposheet = {
          Code: oGbThis.requestedDrsRowId,
          Text: oGbThis.requestedDrsNo
        };
      }
      console.log("Settlement Data:-", oGbThis.oSettlementDataEntity);
      console.log("oSettlementDataEntity.SettlementHead.EntryDate", oGbThis.oSettlementDataEntity.SettlementHead.EntryDate);
      // ✅ Convert date only when creating a new record
      if (sGbEntityRowId === '-1') {

        const backendDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.CreateDate);
        const local = new Date(backendDate.getTime() - backendDate.getTimezoneOffset() * 60000).toISOString().slice(0, 16); // "yyyy-MM-ddTHH:mm"
        oGbThis.oSettlementDataEntity.SettlementHead.EntryDate = local;
        oGbThis.oSettlementDataEntity.SettlementHead.CreateDate = local;
      }
      let sCompCredit: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_CRED']
      let sCompUpi: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_UPI']
      let sCompUpiCred: string = oGbThis.oAppVariables['LGT_IS_COM_MODE_UPI_CRED']
      const cashobj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
        (x: { Text: string; }) => x.Text.toUpperCase() === "CASH"
      );
      if (sGbEntityRowId == '-1') {
        if (sCompCredit == "1") {
          const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            (x: { Text: string; }) => x.Text.toUpperCase() === "CREDIT"
          );

          if (cardswapObj) {
            oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cardswapObj;
          } else {
            oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cashobj;

          }
        }
        else if (sCompUpi == "1") {
          const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            (x: { Text: string; }) => x.Text.toUpperCase() === "UPI"
          );

          if (cardswapObj) {
            oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cardswapObj;
          } else {
            oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cashobj;

          }
        }
        else if (sCompUpiCred == "1") {
          const cardswapObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find(
            (x: { Text: string; }) => x.Text.toUpperCase() === "UPI CREDIT"
          );

          if (cardswapObj) {
            oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cardswapObj;
          } else {
            oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = cashobj;

          }
        }

      }
      oGbThis.checkApproveAccess(oGbThis.oLogisticSessionData.LoginUser.Code);
      oGbThis.checkApproveAccessfortds(oGbThis.oLogisticSessionData.LoginUser.Code);
      oGbThis.checkApproveAccessforfinalandclose(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code);


      oGbThis.oSettlementDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SettlementDetailEmptyRecord"]);
      oGbThis.oDropdownBankList = JSON.parse(oApiResponse.DataOutPackets["DropdownBankList"]);
      oGbThis.setupSettlementVariable();
      oGbThis.onModeOfReceiptChange(oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code);
      oGbThis.scan.loaded();
      oGbThis.lPageDataLoaded = Promise.resolve(true);

      oGbThis.setupSettlementEnableDisableDataMatrix();
      if (sGbEntityRowId === '-1' && oGbThis.requestedDrsRowId) {
        oGbThis.addLrtoGrid();
        oGbThis.requestedDrsRowId = '';
        oGbThis.requestedDrsNo = '';
      }
      oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      ManageSettlementSummary.refreshSettlementSummaryData();
    });
  }
  isApproveAccessfinalandclose: boolean = false;

  checkApproveAccessforfinalandclose(loginUserRowId: number): void {
    const rfqControl = oGbThis.oAppVariables?.LGT_IS_DISABLEFINALNONADMIN;

    if (rfqControl) {
      const controlIds = rfqControl.split(',').map((id: string) => id.trim());
      this.isApproveAccessfinalandclose = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
    } else {
      this.isApproveAccessfinalandclose = false;
    }
    // if(rfqControl===undefined)
    //   {
    //     this.isApproveAccessfinalandclose = true;

    //   }
    console.log("isApproveAccesstds", this.isApproveAccessfinalandclose)
  }
  shouldDisableFinalClose: boolean = false;

  onModeOfReceiptChange(selectedCode: string) {
    const Code = selectedCode;
    const selectedObj = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES
      .find((x: { Code: string; }) => x.Code === Code);

    if (selectedObj) {
      //  oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment = selectedObj.Text;
    }
    const selectedOption = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES
      .find((x: { Code: string; }) => x.Code === selectedCode);

    // if (selectedOption && selectedOption.Text === "Cash") {
    //   this.ISVarFinal = true;
    // } else {
    //   //this.ISVarFinal = false;
    // }
    if (!oGbThis.isApproveAccessfinalandclose && oGbThis.oSelectedSettlementType == 'GCWise') {
      if (selectedOption.Text !== "Cash" && selectedOption.Text !== "Credit") {
        oGbThis.ISVarFinal = false;
        oGbThis.shouldDisableFinalClose = true;
      } else {
        this.shouldDisableFinalClose = false;
      }
    }
    oGbThis.oSettlementDataEntity.SettlementHead.isFinal = oGbThis.ISVarFinal ? 1 : 0;

  }
  isApproveAccessdeduction: boolean = false;

  checkApproveAccess(loginUserRowId: number): void {
    // const rfqControl = oGbThis.oAppVariables?.Lgt_disableCSdrs_Deducton;

    const rfqControl = oGbThis.oAppVariables?.LGT_DISABLECSDRS_DEDUCTON;
    if (rfqControl) {
      const controlIds = rfqControl.split(',').map((id: string) => id.trim());
      this.isApproveAccessdeduction = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
    } else {
      this.isApproveAccessdeduction = false;
    }
    if (rfqControl === undefined) {
      this.isApproveAccessdeduction = true;

    }
  }
  isApproveAccesstds: boolean = false;

  checkApproveAccessfortds(loginUserRowId: number): void {
    //const rfqControl = oGbThis.oAppVariables?.Lgt_disableTds;
    const rfqControl = oGbThis.oAppVariables?.LGT_DISABLETDS;

    if (rfqControl) {
      const controlIds = rfqControl.split(',').map((id: string) => id.trim());
      this.isApproveAccesstds = controlIds.includes(oGbThis.oLogisticSessionData.LoginUserAccessClass.Code.toString());
    } else {
      this.isApproveAccesstds = false;
    }
    if (rfqControl === undefined) {
      this.isApproveAccesstds = true;

    }
    console.log("isApproveAccesstds", this.isApproveAccesstds)
  }

  decimalFilter(event: any) {
    const reg = /^\d*(\.\d{0,2})?$/;
    let input = event.target.value + String.fromCharCode(event.charCode);


    if (!reg.test(input)) {

      event.preventDefault();
      //event.target.value=0;
    }
  }

  defaultFilter(event: any, item: any, values: any) {

    if (item == 'TDS') {
      if (values.TDS == '') {
        values.TDS = 0;
      }
    }
    else if (item == 'DED') {
      if (values.Deduction == '') {
        values.Deduction = 0;
      }
    }

  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  setupSettlementVariable(): void {
    if (sGbEntityRowId != "-1") {
      console.log("tdate : " + oGbThis.oSettlementDataEntity.SettlementHead.transaction_date.toString());
      var date = new Date(oGbThis.oSettlementDataEntity.SettlementHead.transaction_date.toString())

      oGbThis.oSettlementDataEntity.SettlementHead.transaction_date = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
      console.log("tdate cnvrt: " + new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10));

      // var backendDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.EntryDate);

      // const local = new Date(
      //   backendDate.getTime() - backendDate.getTimezoneOffset() * 60000
      // ).toISOString().slice(0, 16); // yyyy-MM-ddTHH:mm
      // var EntryDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.EntryDate)

      //oGbThis.oSettlementDataEntity.SettlementHead.EntryDate = new Date(EntryDate.getTime() - EntryDate.getTimezoneOffset() * 60000).toISOString().substring(0,10); ;
    }
    else {
      oGbThis.oSettlementDataEntity.SettlementHead.transaction_date = (new Date()).toISOString().substring(0, 10);
    }

    oGbThis.IsPostDone = oGbThis.oSettlementDataEntity.SettlementHead.isFinal;

    if (oGbThis.IsPostDone == 1) {
      oGbThis.ISVarFinal = true;
    }

    oGbThis.oSettlementDataEntity.SettlementDetail.forEach((element: { transaction_date: string; }) => {
      //element.transaction_date =(new Date(element.transaction_date.toString())).toISOString().substring(0,10)
      var date = new Date(element.transaction_date.toString())

      element.transaction_date = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);

    });

    if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
      oGbThis.oSelectedSettlementType = 'Temposheet';
      oGbThis.ISTempo = true;
      oGbThis.ISGC = false;
      oGbThis.ISParty = false;
      oGbThis.ISShow = true;
      oGbThis.ISPartyModl = true;

    }
    else if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 2) {
      oGbThis.oSelectedSettlementType = 'GCWise';

      oGbThis.ISTempo = false;
      oGbThis.ISGC = true;
      oGbThis.ISParty = false;
      oGbThis.ISShow = false;
      oGbThis.ISPartyModl = false;
    }
    else if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 3) {

      oGbThis.oSelectedSettlementType = 'PartyWise';

      oGbThis.ISTempo = false;
      oGbThis.ISGC = false;
      oGbThis.ISParty = true;
      oGbThis.ISShow = false;
      oGbThis.ISPartyModl = true;


    }
  }

  setupSettlementEnableDisableDataMatrix(): void {
    const isEditAdminFinal = oGbThis.oAppVariables?.['LGT_IS_EDITADMINFINAL'] === '1';
    let allRecords = oGbThis.oRafaiOrmWrapper
      .getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);

    let hasAnyUnselected = allRecords.some(
      (x: { IsRec: any; ops_status2app_elm: { Text: string; }; }) => Number(x.IsRec) === 0 && x.ops_status2app_elm?.Text !== "RETURN"
    );

    oGbSettlementEnableDisableDataMatrix = {
      "CustomerName": new EnableDisableEntry(ControlType.Html, "(sGbEntityRowId!='-1') || sParty==='TRUE' || scomboParty==='TRUE' ? true : false"),
      "ModeofReceipt": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) ? true : false"),
      "CheqTransNo": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT'   ? true : false"),
      "CheqTransDate": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT'  ? true : false"),
      "Bank": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.IsPostDone == 1) || sPayModeRefText === 'CASH' || sPayModeRefText === 'CREDIT'  ? true : false"),
      "TempoWiseRadio": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1') || sPsRadio==='TRUE'  ? true : false"),
      "GCWiseRadio": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1') || sPsRadio==='TRUE'  ? true : false"),
      "PartyWiseRadio": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1') || sPsRadio==='TRUE'  ? true : false"),
      // "Challencntrl": new EnableDisableEntry(ControlType.Html, "(((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')   ? true : false"),
      "Challencntrl": isEditAdminFinal
        ? new EnableDisableEntry(ControlType.Html,
          "(((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false"
        )
        : new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) ? true : false"),

      // ADDTNL CHRGE
      "ChallencntrlAC": isEditAdminFinal
        ? new EnableDisableEntry(ControlType.Html,
          "(((oGbThis.IsPostDone == 1 )) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false"
        )
        : new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1 )) ? true : false"),

      //
      //"Challencntrltds": new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1)  || !this.isApproveAccesstds)  ? true : false"),
      "Challencntrltds": isEditAdminFinal
        ? new EnableDisableEntry(ControlType.Html, "(((oGbThis.IsPostDone == 1 ) || (!this.isApproveAccesstds)) && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false")
        : new EnableDisableEntry(ControlType.Html, "((oGbThis.IsPostDone == 1 ) || (oGbThis.oSelectedSettlementType !='Temposheet')) ? true : false"),

      "deduction": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1)   ? true : false"),
      "ChallencntrlHide": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSelectedSettlementType !='Temposheet')  ? true : false"),
      "ChallencntrlHideremove": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSelectedSettlementType =='Temposheet')  ? true : false"),

      //"Save": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1  && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin')  ? true : false"),
      "Save": isEditAdminFinal
        ? new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1  && oGbThis.oLogisticSessionData.LoginUserAccessClass.Text != 'Admin') ? true : false")
        : new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1 ) ? true : false"),
      "IsTempoCheck": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSettlementDataEntity.SettlementHead.settlement_by === 1)  ? false : true"),
      "IsPartyCheck": new EnableDisableEntry(ControlType.Html, "(oGbThis.oSettlementDataEntity.SettlementHead.settlement_by === 3)  ? false : true"),
      "TempoCheck": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code > -1)  ? true : false"),
      "PartyCheck": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.oSelectedSettlementType === 'PartyWise' && oGbThis.oSettlementDataEntity.SettlementHead.Customer.Code < 0 )  ? true : false"),
      "PartyLoadCheck": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.IsPostDone == 1) || (sGbEntityRowId!='-1')  ? true : false")
    };
  }

  async SettlementEntrySave(oEvent: any): Promise<void> {
    if(!this.scan.canSave())return;

    if (oGbThis.IsSaveClicked === true) return;

    // if(oGbThis.IsPostDone == 1  && oGbThis.oSelectedSettlementType =='Temposheet' && oGbThis.oSettlementDataEntity.SettlementHead.IsDisableTemposheetForCredit ){
    //   oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', 'Settlement already final and close.',['ok']);
    // return;
    // }

    if (oGbThis.IsPostDone != 1 || oGbThis.oLogisticSessionData.LoginUserAccessClass.Text == 'Admin') {

      let sUserEntrySettlementEntityGraph: string =
        oGbThis.scan.payload(),

        oDataInPackets: any = { "saveSettlementEntityGraph": sUserEntrySettlementEntityGraph },

        oDataSaveInfo: any = {},
        sContext = "saveSettlementEntityGraph",

        lIsNewDataEntity: boolean =
          oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSettlementDataEntity.SettlementHead),
        sValidationsFailedMsg: string = ManageSettlementClientValidations.isSettlementEntryReadyToSave();


      if (sValidationsFailedMsg.length > 0) {

        const validationAlert = await this.alertController.create({
          header: 'Validation Error',
          message: sValidationsFailedMsg,
          buttons: ['OK']
        });
        await validationAlert.present();
        return;
      }

      let sConfirmMessage: string =
        oGbThis.oSettlementDataEntity.SettlementHead.isFinal ? "Are you sure to Save Settlement Entry?" : "Final & Close Not Tick, Do you want to Save without Final & Close?";

      const confirmAlert = await this.alertController.create({
        header: 'Confirm Save',
        message: sConfirmMessage,
        buttons: [
          {
            text: 'Cancel',
            role: 'cancel',
            handler: () => { oGbThis.IsSaveClicked = false; }
          },
          {
            text: 'Yes',
            handler: () => {
              if(!oGbThis.scan.beginSave())return;
              oDataInPackets.saveSettlementEntityGraph=oGbThis.scan.payload();
              oGbThis.IsSaveClicked = true;
              oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,

                async function (oApiResponse: any) {
                  oGbThis.IsSaveClicked=false;
                  if(!oGbThis.scan.saveResponse(oApiResponse)&&!(oApiResponse?.Result<0))return;


                  oGbThis.IsSaveClicked = false;
                  if (oApiResponse.Result < 0) {
                    const errorAlert = await oGbThis.alertController.create({ header: 'Save Error', message: oApiResponse.ErrorMsg, buttons: ['OK'] });
                    await errorAlert.present();
                  }
                  else if (lIsNewDataEntity) {
                    oGbThis.oSettlementDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                    //oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', true);
                    //ManageSettlementGcDataActions.reloadAllComboData();
                    oGbThis.IsPostDone = oGbThis.oSettlementDataEntity.SettlementHead.isFinal;

                    oGbThis.setupSettlementVariable();
                    oGbThis.lPageDataLoaded = Promise.resolve(true);
                    oGbThis.setupSettlementEnableDisableDataMatrix();
                    ManageSettlementSummary.refreshSettlementSummaryData();

                    const successAlert = await oGbThis.alertController.create({
                      header: 'Save Successful',
                      message: oApiResponse.DataOutPackets["StatusMsg"],
                      buttons: ['OK']
                    });

                    await successAlert.present();

                    if (oGbThis.IsDirectPrint == true) {

                      oGbThis.onPrintSettlementClick(oApiResponse.DataOutPackets["DocEntityId"]);
                    }
                    oGbThis.scan.loaded();
                  }

                  else {

                    oGbThis.sUxMsg =
                      oApiResponse.DataOutPackets["StatusMsg"];

                    oGbThis.oSettlementDataEntity =
                      JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

                    oGbThis.IsPostDone =
                      oGbThis.oSettlementDataEntity.SettlementHead.isFinal;

                    oGbThis.setupSettlementVariable();

                    oGbThis.setupSettlementEnableDisableDataMatrix();

                    ManageSettlementSummary.refreshSettlementSummaryData();

                    const updateAlert = await oGbThis.alertController.create({
                      header: 'Update Successful',
                      message: oApiResponse.DataOutPackets["StatusMsg"],
                      buttons: ['OK']
                    });

                    await updateAlert.present();

                    oGbThis.scan.loaded();
                  }
                }
              );
            }
          }
        ]
      });

      await confirmAlert.present();
    }

    else {

      const finalAlert = await this.alertController.create({
        header: 'Save Status',
        message: 'Settlement already final and close.',
        buttons: ['OK']
      });

      await finalAlert.present();
    }
  }

  DisableforPayment(MOTId: any): boolean {
    let ret: boolean = false;
    if (oGbThis.oSelectedSettlementType == 'Temposheet') {
      var MOT = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === MOTId)

      if (MOT.RefText == "RETURN_T") {
        ret = true;
      }
      else if (MOT.RefText == "RTO_T") {
        ret = true;
      }
      else if (MOT.RefText == "PLEASE SELECT") {
        ret = true;
      }
      if (oGbThis.IsPostDone == 1 && oGbThis.oAppVariables?.['LGT_IS_EDITADMINFINAL'] != '1') {
        ret = true;
      }
    }
    return ret;

  }

  onClickBackToSettlementViewList(oEvent: any) {
    let sRoutePath: string = "SettlementList";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

}

ManageSettlementSummary = {

  refreshSettlementSummaryData: function (): void {
    oGbThis.GCRTO = 0; oGbThis.GCRETURN = 0; oGbThis.GCDELIVERY_DONE = 0; oGbThis.GCCash = 0; oGbThis.GCBank = 0; oGbThis.GCCredit = 0;
    oGbThis.GCRTOCSAmount = 0; oGbThis.GCRETURNCSAmount = 0; oGbThis.GCDELIVERY_DONECSAmount = 0; oGbThis.GCCashCSAmount = 0; oGbThis.GCBankCSAmount = 0; oGbThis.GCCreditCSAmount = 0;
    oGbThis.GCRTOdedAmount = 0; oGbThis.GCRETURNdedAmount = 0; oGbThis.GCDELIVERY_DONEdedAmount = 0; oGbThis.GCCashdedAmount = 0; oGbThis.GCBankdedAmount = 0; oGbThis.GCCreditdedAmount = 0;
    oGbThis.GCRTOTDSAmount = 0;
    oGbThis.GCRTOHamaliAmount = 0;
    oGbThis.GCRTODdelAmount = 0;
    //  GCRTOHamaliAmount GCRTODdelAmount

    oGbThis.GCRETURNTDSAmount = 0;
    // GCRETURNHamaliAmount GCRETURNDdelAmount
    oGbThis.GCRETURNHamaliAmount = 0; oGbThis.GCRETURNDdelAmount = 0;
    oGbThis.GCDELIVERY_DONETDSAmount = 0; oGbThis.GCCashTDSAmount = 0;
    oGbThis.GCCashhamaliAmount = 0;
    oGbThis.GCCashDdelAmount = 0; oGbThis.GCBankTDSAmount = 0;
    // GCBankHamaliAmount  GCBankDdelAmount

    oGbThis.GCBankHamaliAmount = 0;
    oGbThis.GCBankDdelAmount = 0;
    oGbThis.GCCreditTDSAmount = 0;
    oGbThis.GCCreditDDelAmount = 0;
    oGbThis.GCCreditHamaliAmount = 0;
    oGbThis.GCRTOTotalAmount = 0; oGbThis.GCRETURNTotalAmount = 0; oGbThis.GCDELIVERY_DONETotalAmount = 0; oGbThis.GCCashTotalAmount = 0; oGbThis.GCBankTotalAmount = 0; oGbThis.GCCreditTotalAmount = 0;
    oGbThis.GCTotalAmount = 0; oGbThis.GCDedTotalAmount = 0; oGbThis.GCAmount = 0; oGbThis.GCCount = 0; oGbThis.GCTDSTotalAmount = 0;
    oGbThis.GCDdelTotalAmount = 0; oGbThis.GCHamaliTotalAmount = 0;

    oGbThis.amounttoberecived = 0; oGbThis.MainDeduction = 0; oGbThis.NetAmount = 0; oGbThis.MainTDS = 0;

    oGbThis.MainDDel = 0;
    oGbThis.MainHamali = 0;

    //oGbThis.sDebugInfo = JSON.stringify(oGbThis.oSettlementSummary) + '[' + sRowIdList + ']';
    let aoSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);

    aoSettlementDataEntity.forEach(element => {
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
        var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === element.ops_status2app_elm.Code)
        if (OPS.RefText == "DELIVERY_DONE") {
          oGbThis.GCDELIVERY_DONE = oGbThis.GCDELIVERY_DONE + 1;
          oGbThis.GCDELIVERY_DONECSAmount = oGbThis.GCDELIVERY_DONECSAmount + parseFloat(element.TotalAmount);
          var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Code: any; }) => x.Code === element.ModeOfPayment.Code)

          if (MOT.RefText == "CASH") {
            oGbThis.GCCash = oGbThis.GCCash + 1;
            oGbThis.GCCashCSAmount = oGbThis.GCCashCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCCashdedAmount = oGbThis.GCCashdedAmount + parseFloat(element.Deduction);
            oGbThis.GCCashTDSAmount = oGbThis.GCCashTDSAmount + parseFloat(element.TDS);
            oGbThis.GCCashhamaliAmount = oGbThis.GCCashhamaliAmount + parseFloat(element.HamaliAmount);
            oGbThis.GCCashDdelAmount = oGbThis.GCCashDdelAmount + parseFloat(element.DoorDeliveryAmount);
            oGbThis.GCCashTotalAmount = parseFloat(oGbThis.GCCashCSAmount.toString()) + parseFloat(oGbThis.GCCashhamaliAmount.toString()) + parseFloat(oGbThis.GCCashDdelAmount.toString()) - parseFloat(oGbThis.GCCashdedAmount.toString()) - parseFloat(oGbThis.GCCashTDSAmount.toString());
          }
          else if (MOT.RefText == "CREDIT") {
            oGbThis.GCCredit = oGbThis.GCCredit + 1;
            oGbThis.GCCreditCSAmount = oGbThis.GCCreditCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCCreditdedAmount = oGbThis.GCCreditdedAmount + parseFloat(element.Deduction);
            oGbThis.GCCreditTDSAmount = oGbThis.GCCreditTDSAmount + parseFloat(element.TDS);
            oGbThis.GCCreditDDelAmount = oGbThis.GCCreditDDelAmount + parseFloat(element.DoorDeliveryAmount);
            oGbThis.GCCreditHamaliAmount = oGbThis.GCCreditHamaliAmount + parseFloat(element.HamaliAmount);
            oGbThis.GCCreditTotalAmount = parseFloat(oGbThis.GCCreditDDelAmount.toString()) + parseFloat(oGbThis.GCCreditHamaliAmount.toString()) + parseFloat(oGbThis.GCCreditCSAmount.toString()) - parseFloat(oGbThis.GCCreditdedAmount.toString()) - parseFloat(oGbThis.GCCreditTDSAmount.toString());
          }
          else if (MOT.RefText == "PLEASE SELECT") {

          }
          else {
            oGbThis.GCBank = oGbThis.GCBank + 1;
            oGbThis.GCBankCSAmount = oGbThis.GCBankCSAmount + parseFloat(element.TotalAmount);
            oGbThis.GCBankdedAmount = oGbThis.GCBankdedAmount + parseFloat(element.Deduction);
            oGbThis.GCBankTDSAmount = oGbThis.GCBankTDSAmount + parseFloat(element.TDS);
            oGbThis.GCBankDdelAmount = oGbThis.GCBankDdelAmount + parseFloat(element.DoorDeliveryAmount);
            oGbThis.GCBankHamaliAmount = oGbThis.GCBankHamaliAmount + parseFloat(element.HamaliAmount);
            oGbThis.GCBankTotalAmount = parseFloat(oGbThis.GCBankDdelAmount.toString()) + parseFloat(oGbThis.GCBankHamaliAmount.toString()) + parseFloat(oGbThis.GCBankCSAmount.toString()) - parseFloat(oGbThis.GCBankdedAmount.toString()) - parseFloat(oGbThis.GCBankTDSAmount.toString());

            //oGbThis.GCBankTotalAmount= parseFloat(oGbThis.GCBankCSAmount.toString())- parseFloat(oGbThis.GCBankdedAmount.toString())- parseFloat(oGbThis.GCBankTDSAmount.toString());
          }

        }
        if (OPS.RefText == "RETURN_T") {
          oGbThis.GCRETURN = oGbThis.GCRETURN + 1;
          oGbThis.GCRETURNCSAmount = oGbThis.GCRETURNCSAmount + parseFloat(element.TotalAmount);
          oGbThis.GCRETURNdedAmount = oGbThis.GCRETURNdedAmount + parseFloat(element.Deduction);
          oGbThis.GCRETURNTDSAmount = oGbThis.GCRETURNTDSAmount + parseFloat(element.TDS);
          oGbThis.GCRETURNDdelAmount = oGbThis.GCRETURNDdelAmount + parseFloat(element.DoorDeliveryAmount);
          oGbThis.GCRETURNHamaliAmount = oGbThis.GCRETURNHamaliAmount + parseFloat(element.HamaliAmount);
          // GCRETURNHamaliAmount GCRETURNDdelAmount

          oGbThis.GCRETURNTotalAmount = parseFloat(oGbThis.GCRETURNCSAmount.toString()) - parseFloat(oGbThis.GCRETURNdedAmount.toString()) - parseFloat(oGbThis.GCRETURNTDSAmount.toString());
        }
        if (OPS.RefText == "RTO_T") {
          oGbThis.GCRTO = oGbThis.GCRTO + 1;
          oGbThis.GCRTOCSAmount = oGbThis.GCRTOCSAmount + parseFloat(element.TotalAmount);
          oGbThis.GCRTOdedAmount = oGbThis.GCRTOdedAmount + parseFloat(element.Deduction);
          oGbThis.GCRTOTDSAmount = oGbThis.GCRTOTDSAmount + parseFloat(element.TDS);
          oGbThis.GCRTOHamaliAmount = oGbThis.GCRTOHamaliAmount + parseFloat(element.HamaliAmount);
          oGbThis.GCRTODdelAmount = oGbThis.GCRTODdelAmount + parseFloat(element.DoorDeliveryAmount);
          //  GCRTOHamaliAmount GCRTODdelAmount

          oGbThis.GCRTOTotalAmount = parseFloat(oGbThis.GCRTOCSAmount.toString()) - parseFloat(oGbThis.GCRTOdedAmount.toString()) - parseFloat(oGbThis.GCRTOTDSAmount.toString());
        }

      }
      else {
        oGbThis.GCDELIVERY_DONE = oGbThis.GCDELIVERY_DONE + 1;
        oGbThis.GCDELIVERY_DONECSAmount = oGbThis.GCDELIVERY_DONECSAmount + parseFloat(element.TotalAmount);
        var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Code: any; }) => x.Code === element.ModeOfPayment.Code)

        if (MOT.RefText == "CASH") {

          oGbThis.GCCash = oGbThis.GCCash + 1;
          oGbThis.GCCashCSAmount = oGbThis.GCCashCSAmount + parseFloat(element.TotalAmount);
          oGbThis.GCCashdedAmount = oGbThis.GCCashdedAmount + parseFloat(element.Deduction);
          oGbThis.GCCashTDSAmount = oGbThis.GCCashTDSAmount + parseFloat(element.TDS);
          oGbThis.GCCashhamaliAmount = oGbThis.GCCashhamaliAmount + parseFloat(element.HamaliAmount) || 0;
          oGbThis.GCCashDdelAmount = oGbThis.GCCashDdelAmount + parseFloat(element.DoorDeliveryAmount) || 0;
          oGbThis.GCCashTotalAmount = parseFloat(oGbThis.GCCashCSAmount.toString()) + parseFloat(oGbThis.GCCashhamaliAmount.toString()) + parseFloat(oGbThis.GCCashDdelAmount.toString()) - parseFloat(oGbThis.GCCashdedAmount.toString()) - parseFloat(oGbThis.GCCashTDSAmount.toString());
          // oGbThis.GCCashTotalAmount= parseFloat(oGbThis.GCCashCSAmount.toString())- parseFloat(oGbThis.GCCashdedAmount.toString())-parseFloat(oGbThis.GCCashTDSAmount.toString());
        }
        else if (MOT.RefText == "CREDIT") {
          oGbThis.GCCredit = oGbThis.GCCredit + 1;
          oGbThis.GCCreditCSAmount = oGbThis.GCCreditCSAmount + parseFloat(element.TotalAmount);
          oGbThis.GCCreditdedAmount = oGbThis.GCCreditdedAmount + parseFloat(element.Deduction);
          oGbThis.GCCreditTDSAmount = oGbThis.GCCreditTDSAmount + parseFloat(element.TDS);
          oGbThis.GCCreditDDelAmount = oGbThis.GCCreditDDelAmount + parseFloat(element.DoorDeliveryAmount) || 0;
          oGbThis.GCCreditHamaliAmount = oGbThis.GCCreditHamaliAmount + parseFloat(element.HamaliAmount) || 0;
          oGbThis.GCCreditTotalAmount = parseFloat(oGbThis.GCCreditDDelAmount.toString()) + parseFloat(oGbThis.GCCreditHamaliAmount.toString()) + parseFloat(oGbThis.GCCreditCSAmount.toString()) - parseFloat(oGbThis.GCCreditdedAmount.toString()) - parseFloat(oGbThis.GCCreditTDSAmount.toString());

          // oGbThis.GCCreditTotalAmount= parseFloat(oGbThis.GCCreditCSAmount.toString())- parseFloat(oGbThis.GCCreditdedAmount.toString())-parseFloat(oGbThis.GCCreditTDSAmount.toString());
        }
        else if (MOT.RefText == "PLEASE SELECT") {

        }
        else {
          oGbThis.GCBank = oGbThis.GCBank + 1;
          oGbThis.GCBankCSAmount = oGbThis.GCBankCSAmount + parseFloat(element.TotalAmount);
          oGbThis.GCBankdedAmount = oGbThis.GCBankdedAmount + parseFloat(element.Deduction);
          oGbThis.GCBankTDSAmount = oGbThis.GCBankTDSAmount + parseFloat(element.TDS);
          // oGbThis.GCBankTotalAmount= parseFloat(oGbThis.GCBankCSAmount.toString())- parseFloat(oGbThis.GCBankdedAmount.toString())- parseFloat(oGbThis.GCBankTDSAmount.toString());
          oGbThis.GCBankDdelAmount = oGbThis.GCBankDdelAmount + parseFloat(element.DoorDeliveryAmount) || 0;
          oGbThis.GCBankHamaliAmount = oGbThis.GCBankHamaliAmount + parseFloat(element.HamaliAmount) || 0;
          oGbThis.GCBankTotalAmount = parseFloat(oGbThis.GCBankDdelAmount.toString()) + parseFloat(oGbThis.GCBankHamaliAmount.toString()) + parseFloat(oGbThis.GCBankCSAmount.toString()) - parseFloat(oGbThis.GCBankdedAmount.toString()) - parseFloat(oGbThis.GCBankTDSAmount.toString());

        }
      }



    });

    oGbThis.GCTotalAmount = oGbThis.GCRETURNTotalAmount + oGbThis.GCRTOTotalAmount + oGbThis.GCCashTotalAmount + oGbThis.GCCreditTotalAmount + oGbThis.GCBankTotalAmount;
    oGbThis.GCDedTotalAmount = oGbThis.GCRETURNdedAmount + oGbThis.GCRTOdedAmount + oGbThis.GCCashdedAmount + oGbThis.GCCreditdedAmount + oGbThis.GCBankdedAmount;

    oGbThis.GCHamaliTotalAmount = oGbThis.GCCashhamaliAmount + oGbThis.GCBankHamaliAmount + oGbThis.GCCreditHamaliAmount + oGbThis.GCRETURNHamaliAmount + oGbThis.GCRTOHamaliAmount;
    oGbThis.GCDdelTotalAmount = oGbThis.GCCashDdelAmount + oGbThis.GCBankDdelAmount + oGbThis.GCCreditDDelAmount + oGbThis.GCRETURNDdelAmount + oGbThis.GCRTODdelAmount;


    oGbThis.GCTDSTotalAmount = oGbThis.GCRETURNTDSAmount + oGbThis.GCRTOTDSAmount + oGbThis.GCCashTDSAmount + oGbThis.GCCreditTDSAmount + oGbThis.GCBankTDSAmount;
    oGbThis.GCAmount = oGbThis.GCRETURNCSAmount + oGbThis.GCRTOCSAmount + oGbThis.GCCashCSAmount + oGbThis.GCCreditCSAmount + oGbThis.GCBankCSAmount;
    oGbThis.GCCount = oGbThis.GCRETURN + oGbThis.GCRTO + oGbThis.GCCash + oGbThis.GCCredit + oGbThis.GCBank;


    oGbThis.amounttoberecived = parseFloat(oGbThis.GCCashTotalAmount.toString()) + parseFloat(oGbThis.GCBankTotalAmount.toString());
    oGbThis.MainDeduction = parseFloat(oGbThis.GCCashdedAmount.toString()) + parseFloat(oGbThis.GCBankdedAmount.toString());
    oGbThis.MainTDS = parseFloat(oGbThis.GCCashTDSAmount.toString()) + parseFloat(oGbThis.GCBankTDSAmount.toString());
    oGbThis.MainDDel = parseFloat(oGbThis.GCCashDdelAmount.toString()) + parseFloat(oGbThis.GCBankDdelAmount.toString());
    oGbThis.MainHamali = parseFloat(oGbThis.GCCashhamaliAmount.toString()) + parseFloat(oGbThis.GCBankHamaliAmount.toString());


    oGbThis.NetAmount = parseFloat(oGbThis.amounttoberecived.toString()) + parseFloat(oGbThis.MainDeduction.toString()) + parseFloat(oGbThis.MainTDS.toString()) - parseFloat(oGbThis.MainDDel.toString()) - parseFloat(oGbThis.MainHamali.toString());

  }
};

ManageSettlementGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSettlementDataEntity.SettlementHead, 'Customer,Bank,Temposheet', 'PartyWise,Bank,TemposheetNo');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSettlementDataEntity.SettlementHead),
      lSettlementTypeAndToBranchSelected: boolean = false;

    return lSettlementTypeAndToBranchSelected;
  },
  getNonDeletedSettlementDetails: function (): any[] {
    let oSettlementRowDetailsRecords: any[] = [];

    oGbThis.oSettlementDataEntity.SettlementDetail.forEach((oSettlementRow: any) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oSettlementRow)) {
        oSettlementRowDetailsRecords.push(oSettlementRow);
      }
    });

    return oSettlementRowDetailsRecords;
  },
  getExistingSettlementGcRowIds: function (): string {
    let aRetValue: string[] = [], oSettlementRowDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails();

    oSettlementRowDetailsRecords.forEach(oSettlementRow => {
      aRetValue.push(oSettlementRow.lr2lr_head);
    });

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sChalHeadId: string = oSelectedGcRecord.Code,
      aSettlementDetailsRecords: any[] = ManageSettlementGcDataActions.getNonDeletedSettlementDetails();

    lRetValue = aSettlementDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.challen2challen_head) === parseInt(sChalHeadId)) ? true : false;
      console.log('isGcNoAlreadyExists() 01 Searching for Challen id duplicate for ' + oDataRecord.InvoiceNo);
      return lFound;
    });

    return lRetValue;
  },
  addSelectedGcsToSettlementEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lIsGcNoAlreadyExists: boolean = false,
      sDuplicateMsg: string = "Gc No '{0}' already added to Settlement, cannot add again";

    if ((oSearchDataMode === SearchDataMode.Combo) && (aSelectedGcRecords.length === 1)) {
      lIsGcNoAlreadyExists = ManageSettlementGcDataActions.isGcNoAlreadyExists(aSelectedGcRecords[0]);
      console.log('addSelectedGcsToSettlementEntity() 01 Search results for LR id duplicate ' + aSelectedGcRecords[0].Text + ',' + lIsGcNoAlreadyExists);
      if (lIsGcNoAlreadyExists) {
        sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedGcRecords[0].Text);
        oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
      }
    }

    if (!lIsGcNoAlreadyExists) {
      aSelectedGcRecords.forEach(oSelectedLr => {
        let oNewSettlementDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSettlementDetailEmptyRecord));

        oNewSettlementDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewSettlementDetailEmptyRecord.DispatchedLr.Code = oSelectedLr.Code;
        oNewSettlementDetailEmptyRecord.DispatchedLr.Text = oSelectedLr.Text;
        oNewSettlementDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewSettlementDetailEmptyRecord.LrDate = oSelectedLr.LrCreatedDate;
        oNewSettlementDetailEmptyRecord.LrInvoiceValue = oSelectedLr.LrInvoiceValue;
        oNewSettlementDetailEmptyRecord.LrAmount = oSelectedLr.LrAmount;
        oNewSettlementDetailEmptyRecord.LrQuantity = oSelectedLr.LrTotalQuantity;
        oNewSettlementDetailEmptyRecord.LrWeight = oSelectedLr.LrTotalWeight;
        oNewSettlementDetailEmptyRecord.LrChargedWeight = oSelectedLr.LrChargedWeight;
        oNewSettlementDetailEmptyRecord.LrActualWeight = oSelectedLr.LrActualWeight;
        oNewSettlementDetailEmptyRecord.LrConsignor = oSelectedLr.LrConsinor;
        oNewSettlementDetailEmptyRecord.LrConsignee = oSelectedLr.LrConsignee;
        oNewSettlementDetailEmptyRecord.LrPaymentType = oSelectedLr.LrPaymentType;
        oNewSettlementDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewSettlementDetailEmptyRecord.LrDeliveryArea = oSelectedLr.LrDeliveryArea;
        oNewSettlementDetailEmptyRecord.LrToBranch = oSelectedLr.LrToBranch;
        oNewSettlementDetailEmptyRecord.LrPaymentType.Code = oSelectedLr.LrPaymentType_Code;
        oNewSettlementDetailEmptyRecord.LrPaymentType.Text = oSelectedLr.LrPaymentType_Text;
        oNewSettlementDetailEmptyRecord.LrDeliveryType = oSelectedLr.LrDeliveryType;
        oNewSettlementDetailEmptyRecord.LrOrginalQuantity = oSelectedLr.LrOrginalQuantity;
        oNewSettlementDetailEmptyRecord.LrRemark = '';
        oNewSettlementDetailEmptyRecord.DirectDelivery = false;

        oGbThis.oSettlementDataEntity.SettlementDetail.push(oNewSettlementDetailEmptyRecord);

      });
      ManageSettlementSummary.refreshSettlementSummaryData();
      //ManageSettlementTypeState.manageSettlementTypeState('new GCs added');
    }

    //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
    return;
  },
  isSettlementContainsAtLeastOneGC: function (): boolean {
    let aCashGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail),
      lRetValue: boolean = (aCashGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  removeSelectedGcFromSettlementEntity: function (sTargetId: string): void {
    let nSettlementDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      nChallenId: number = parseInt(sTargetId.split('-')[0], 10);
    //let aoSettlementDataEntity: any[] = oGbThis.oSettlementDataEntity.SettlementDetail;
    let aoSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
    //set_for2ts_head
    if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
      let arrID: any = [];
      aoSettlementDataEntity.forEach((element, index) => {
        if (element.set_for2ts_head == parseInt(sTargetId.split('-')[2], 10)) {
          arrID.push(parseInt(element.RowId));
        }
      });
      arrID.forEach((element: string) => {

        let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oSettlementDataEntity.SettlementDetail);
        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oSettlementDataEntity.SettlementDetail)

      });
    }
    else {
      let arrID: any = [];
      aoSettlementDataEntity.forEach((element, index) => {
        if (element.challen2challen_head == nChallenId) {
          arrID.push(parseInt(element.RowId));
        }
      });
      arrID.forEach((element: string) => {

        let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oSettlementDataEntity.SettlementDetail);
        oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oSettlementDataEntity.SettlementDetail)

      });
    }
    let aDeloSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
    if (!(aDeloSettlementDataEntity.length > 0)) {
      if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
        oGbThis.oComboDialogService.enableOrDisableComboInputs('TemposheetNo', true);
        oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code = -1;
        oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Text = '';
        //alert(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code);
        $("input[name='TemposheetNo_input']").val('');
        $("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
        $("input[name='TemposheetNo_input']").focus();

      }
    }
    //for(let i=0;i<oGbThis.oSettlementDataEntity.SettlementDetail.length;i)

    ManageSettlementSummary.refreshSettlementSummaryData();
  }
};

ManageSettlementClientValidations = {
  isSettlementEntryReadyToSave: function (): string {
    let sValidationResult: string = '';
    sValidationResult = ManageSettlementClientValidations.checkSettlementHeaderData();

    if (sValidationResult.length < 1) {
      // let aoSettlementDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
      let allRecords = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);

      let aoSettlementDataEntity = allRecords.filter((x: { IsRec: number; }) => x.IsRec == 1);
      aoSettlementDataEntity.forEach((element: { ops_status2app_elm: { Code: number; }; Total_Received_Amount: { toString: () => string; }; ModeOfPayment: { Code: number; }; transaction_date: string; transaction_id: string | number; Bank: { Code: number; }; Deduction: string | number; DeductionReason: { Code: number; }; ReturnReason: { Code: number; }; }) => {
        if (sValidationResult.length < 1) {

          if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
            if (element.ops_status2app_elm.Code <= 0) {
              sValidationResult = "{Please select OPS Status}";
            }
            else if (element.Total_Received_Amount.toString() == "") {
              sValidationResult = "{Please enter Received Amount}";
            }
            if (sValidationResult.length < 1) {
              if (element.ModeOfPayment.Code <= 0) {
                var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === element.ops_status2app_elm.Code)
                if (OPS.RefText == "DELIVERY_DONE") {
                  sValidationResult = "{Please select Payment Status}";
                }
              }
              else if (element.ModeOfPayment.Code > 0) {
                var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === element.ops_status2app_elm.Code)
                if (OPS.RefText == "DELIVERY_DONE") {
                  var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Code: any; }) => x.Code === element.ModeOfPayment.Code)

                  if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {
                    if (element.transaction_date == "") {
                      sValidationResult = "{Please Enter Payment date}";
                    }
                    else if (element.transaction_id == "") {
                      sValidationResult = "{Please Enter Transaction Id}";
                    }
                    else if (element.transaction_id == 0) {
                      sValidationResult = "{Please Enter Transaction Id}";
                    }
                    else if (element.Bank.Code <= 0) {
                      sValidationResult = "{Please Select Bank }";
                    }
                  }

                }
              }

            }

            if (sValidationResult.length < 1) {
              var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === element.ops_status2app_elm.Code)
              if (OPS.RefText == "DELIVERY_DONE") {

                if (element.Deduction != '') {
                  if (element.Deduction != 0) {
                    if (element.DeductionReason.Code < 0) {
                      sValidationResult = "{Please Select Deduction Reason.}";
                    }
                  }
                }

              }
            }
            if (sValidationResult.length < 1) {
              var OPS = oGbThis.oAppDataLists.SETTLEMENT_STATUS.find((x: { Code: any; }) => x.Code === element.ops_status2app_elm.Code)
              if (OPS.RefText == "RETURN_T") {
                if (element.ReturnReason.Code < 0) {
                  sValidationResult = "{Please Select Return Reason.}";
                }
              }
            }




          }
          if (sValidationResult.length < 1) {


            if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by != 1) {
              if (element.ModeOfPayment.Code <= 0) {
                sValidationResult = "{Please select Payment Status}";
              }
              else if (element.ModeOfPayment.Code > 0) {
                var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Code: any; }) => x.Code === element.ModeOfPayment.Code)

                if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {
                  if (element.transaction_date == "") {
                    sValidationResult = "{Please Enter Payment date}";
                  }
                  else if (element.transaction_id == "") {
                    sValidationResult = "{Please Enter Transaction Id}";
                  }
                  else if (element.transaction_id == 0) {
                    sValidationResult = "{Please Enter Transaction Id}";
                  }
                  else if (element.Bank.Code <= 0) {
                    sValidationResult = "{Please Select Bank }";
                  }
                }
              }
            }

          }
        }

      });
    }

    return sValidationResult;
  },
  checkSettlementHeaderData: function (): string {
    let sValidationResult: string = '';
    if (!oGbThis.oSettlementDataEntity.SettlementHead.EntryDate) {
      sValidationResult = "{Please select Final and close date}";
    } else {
      // Convert EntryDate to Date
      const selectedDate = new Date(oGbThis.oSettlementDataEntity.SettlementHead.EntryDate);

      // Get today's date without time
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      // Get selected date without time
      const compareDate = new Date(selectedDate);
      compareDate.setHours(0, 0, 0, 0);

      if (compareDate > today) {
        sValidationResult = "{Future dates are not allowed For Final Date}";
      }



    }
    if (oGbThis.oSettlementDataEntity.SettlementHead.settlement_by == 1) {
      let allRecords = oGbThis.oRafaiOrmWrapper
        .getNonDeletedDataRecords(oGbThis.oSettlementDataEntity.SettlementDetail);
      let hasAnyUnselected = allRecords.some(
        (x: { IsRec: any; ops_status2app_elm: { Text: string; }; }) => Number(x.IsRec) === 0 && x.ops_status2app_elm?.Text !== "RETURN"
      );
      if (hasAnyUnselected && oGbThis.oSettlementDataEntity.SettlementHead.isFinal == 1) {
        sValidationResult = "{Please receive all LRs before final submission}";

      }
      if (!hasAnyUnselected && oGbThis.oSettlementDataEntity.SettlementHead.isFinal == 0 && oGbThis.oAppVariables['LGT_IS_PARTIAL_DS'] == '1') {
        sValidationResult = "{Please select final & Close}";

      }


    }
    else {
      if (oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code <= 0) {
        sValidationResult = "{Please select Mode Of Payment}";
      }
      else if (oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code > 0) {
        var MOT = oGbThis.oAppDataLists.BILL_RECEIPT_TYPES.find((x: { Code: any; }) => x.Code === oGbThis.oSettlementDataEntity.SettlementHead.ModeOfPayment.Code)

        if (MOT.RefText != "CASH" && MOT.RefText != "CREDIT") {


          if (oGbThis.oSettlementDataEntity.SettlementHead.Bank.Code == "") {
            sValidationResult = "{Please select Bank},";
          }
          else if (oGbThis.oSettlementDataEntity.SettlementHead.transaction_date == "") {
            sValidationResult = "{Please Enter TransactionDate},";
          }
          else if (oGbThis.oSettlementDataEntity.SettlementHead.transaction_id <= 0) {
            sValidationResult = "{Please Enter Transaction No},";
          }
        }
      }
    }

    if (sValidationResult.length < 1) {
      if (!ManageSettlementGcDataActions.isSettlementContainsAtLeastOneGC()) {
        sValidationResult = "{Please select alteast one LR}";
      }

    }

    return sValidationResult;
  }
};
