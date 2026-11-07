import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
import { AfterViewInit, CUSTOM_ELEMENTS_SCHEMA, Component, ElementRef, OnDestroy, OnInit,QueryList,ViewChildren } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RestApiService } from 'src/services/api.service'; 
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
// import {
//   IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons,
//   IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
//   IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment
// } from '@ionic/angular';
import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline ,cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle, saveOutline
} from 'ionicons/icons';
import {
  IonContent, IonHeader, IonTitle, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
  IonDatetime, IonDatetimeButton, IonModal, IonSelect, IonSelectOption, IonRow, IonCol, IonMenuButton, IonFooter
} from '@ionic/angular';
import { LocalStorageService } from 'src/framework/core/localstorage.service';

import { Subscription } from 'rxjs';
import { filter } from 'rxjs/operators';
import { featuresService } from 'src/framework/core/features.service';
import { LogisticSessionData, MsgType, ObjectListReference, ObjectReference } from 'src/framework/core/core-models';
import { ComponentsModule } from "../../../../components/components.module";
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { NavController } from '@ionic/angular';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { AlertController } from '@ionic/angular';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';
import { BodyPortalDirective } from 'src/app/shared/body-portal.directive';

let sGbComponentId = 'LGT_INDENT';   // Indent Entry and View list both
let oGbThis: any = null;
//let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let oGbIndentEnableDisableDataMatrix: any = {};
let ManageIndentTypeState: any = {};
let ManageIndentGcDataActions: any = {};
let ManageIndentSummary: any = {};
let ManageIndentClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageGcScanFlow: any = {};
let ManageMsgPanel: any = {};
let ManageControllingBranchFilter: any = {};
const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-indenentryt',
  templateUrl: './indenentryt.page.html',
  styleUrls: ['./indenentryt.page.scss'],
  standalone: true,
  imports: [EntryHeaderCardComponent, EntryActionBarComponent, 
    CommonModule,
    FormsModule,
    IonContent, IonHeader, IonTitle,RouterModule, IonToolbar, IonButtons, IonBackButton, IonButton, IonIcon,
    IonDatetime, IonDatetimeButton, IonModal, IonSelect, IonSelectOption, IonRow, IonCol, IonMenuButton, IonFooter,
    BodyPortalDirective
  ]
})
export class IndenentrytPage implements OnInit {
  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;
  @ViewChildren('Consignor,Consignee,Location,CBusinessUnit,Buyers,Customer,FromBranch,ToBranch,Part', { read: ElementRef }) aComboDlgControls!: QueryList<ElementRef>;
 

  isModalVisible: boolean = false;
  isCancelModalVisible: boolean = false;
  isEnabled: boolean = false;
  formData = {
    customer: '',
    location: '',
    businessUnit: '',
    movement: '',
    consignor: '',
    consignee: '',
    service: '',
    tariff: 'Standard',
    transport: '',
    vehicle: '',
    collectionDate: ''
  };
 
  oLogisticSessionData: LogisticSessionData | null = this.oLocalStorageService.getSessionData();
  constructor( private alertController: AlertController,private navCtrl: NavController, public oRafaiOrmWrapper: RafaiOrmWrapper,private oComboDialogService: ComboDialogService, private oActivatedRoute: ActivatedRoute, private featuresService: featuresService,private oRestApiService: RestApiService, private router: Router,private oLocalStorageService: LocalStorageService) 
    {
      addIcons({ businessOutline, documentTextOutline,addCircleOutline, call, settings, cloudUploadOutline, trashOutline, addOutline, add, attach, calendarOutline, heart, cubeOutline, pieChartOutline, calendar, searchOutline, downloadOutline, locationOutline, receiptOutline, personCircleOutline,closeCircle, wallet, saveOutline });
    }
    LoginBranch: ObjectReference | null = null;
    searchText: string = '';
    Username: string = '';
    UserCode: string = '';
    isLoading: boolean = false;
    
    oLocalIP: any = '0.1.M'//this.oLocalStorageService.getData('LocalIp');

  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode_detail: string = ''; sUxMsgMode_head: string = ''; sUxMsgMode_Cancle: string = '';
  sUxMsgDetail: string = ''; sUxMsgHead: string = ''; sUxMsg_Cancle: string = '';
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false); 
  nComboSetupStage: number = 0;

  lDirectPrintNewIndent: boolean = true;
  DocDate: string = '';
  oDataEntity: any = { IndentDetails: [] };
  isshowaccept: boolean = false;
  isReject: boolean = false;
  DetailEmptyRecord: any = {};
  oIndentDetailEmptyRecord: any = {};
  sIndentDetailEmptyRecord: string = '';
  oAppVariables: any = {};
  oAppDataLists: any = {};
  lIsIndentTypeDisabled: boolean = false;
  oIndentDetailsList: any[] = [{}];
  itemDetailsForm: any = {};
  TotalWeight: number = 0;
  TotalQty: number = 0;
  TotalPlannedCBM: number = 0;
  // TenderLoadRowId: String;
  // TenderShipmentNumber: String;
  // LrId: String;
  // GcId: String;
  // savedLrType: string;
  // OperationalStatus: String;
  isSubmitting: boolean = false;
  totalInvoiceAmount: number = 0;
  invoiceNos = [];
  isEditMode = true;
  Currentdatetime: string = '';

  async ngOnInit(): Promise<void>{
     
      oGbThis = this;
      oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
        sGbEntityRowId = params['EntityRowId'] ?? '-1';
       // console.log('Entity Row ID:', sGbEntityRowId);
      }); 
      
       // Fetch session data properly
    const sessionData = await oGbThis.oLocalStorageService.getSessionData();
    
    if (!sessionData) {
      console.error('No session data found!');
      return;
    }
    oGbThis.oLogisticSessionData = sessionData;
    console.log('Session Data:', sessionData);
      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      console.log('locsess', oGbThis.oLogisticSessionData);
      if (sGbEntityRowId === '-1') {
        oGbThis.isEditMode = false;
      }
      oGbThis.getEntryPageData();
    }
    getEntryPageData(): void {
      let lReadyToCallApi = false, sContext = 'getEntryPageData';
      let oDataInPackets: any = {
        "AppVariableNames": "AllConrForGodownBranchwise,ADDRESS_COMPARE,ActWt_cond_chk,Arco_STAX_cond,AutoWeight,BII_RECEIPTDATELOCK,CFT_BASE_FT_OR_INCH,COD_Amount,Chargedwt_cond_chk,Chk_Party_CreditPeriod,Clear_lr_Party_flds,Cntr_toBranch,ContractRateCompare,DelAtDisabled,FOV_Branch,FOV_value,GCPayableCond,GC_payable_by_Cond,GcPayableByEnable,IS_DATA_ACCESS_APPL,InvValue_cond_chk,Inv_No_cmp,Inv_Value_cmp,IsRouteComp,Jumping_Lr,LRChargesAmount,LR_INVNO_LENGTH,LR_INVNo_Duplicate,LR_InvNo_Val,LR_SP,LrUpdate,MAX_ITEM_IN_LR,MAX_SEARCH_PAGE_ROWS,MENUXML,Manually_Del_At,ODASALESCONTRACTKMWISE,ODC_BRANCH,PAIDLRSERTAXFORBATCO,PARTYWISE,PartyContractUnit,PreventDoublePrint,ReverseCollDel,SERIES_LENGTH,SaleCntrODA,ScheduledDateLog,Service_tax,TBBHide_cond_chk,Tolerance,Tolerance_Enable,UPDATE_LR_SP,consgmt_contract_unitwise,default_contract_chrge,hideTBBrateFromLR,lr_CFT_default_value,lr_cc_attach,lr_fov_Self_value,lr_fov_Transporter_value,lr_self,removepostback,sale_freight_0_applicable,shedule_date_masterwise,JWF-LR-SAVE-QUEUE,JWF-LR-PAGE-TYPE,JWF-LRDTLS-CUSTOM-ITEMDESC,JWF-LRDTLS-CUSTOM-ONKAR,JWF-LRDTLS-CUSTOM-CHIRAG,JWF-MANUAL-PINCODE,GST_EFFECTIVE_DATE,E_WAY_BILL_SAME_STATE,E_WAY_BILL,JWF-SHOW-PARKED-VEHICLES,JWF-CANCEL-GC-ENTRY-ENABLED,MALL,MODERN TRADE,CHECKEWAYBINNNO,JWF_COMPARE_EWAYBILL_GST,JWF_LR_GENERATE_EWAYBILLNO",
        "AppListRefNames": "INDENT_TYPE,MOVEMENT_TYPE,TARRIF_TYPE,DELIVERY_TYPE,TRANSPORT_MODE,BILL_RECEIPT_TYPES,GC_PAYABLE_BY,PACKAGING_TYPES,LR_TYPES,LR_PAYMENT_TYPES,LR_STATE,COLLECTION_TYPE,INDENT_MODE,ETA_REASON,VEHICLE_TYPES,LR_OPS_STATUS",
        "EntityRowId": sGbEntityRowId
      }
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
        let lIsNewEntity: boolean = false, sLoadMsg: string = '';
        oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
        oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
        oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
        console.log("Data", oGbThis.oDataEntity);
        if (sGbEntityRowId != '-1') {
          if (oGbThis.oDataEntity.IndentHead.OperationalStatus.Text === 'Indent Initiated' || oGbThis.oDataEntity.IndentHead.OperationalStatus.Text === 'Rejected') {
            oGbThis.isshowaccept = true;
            oGbThis.isReject = true;
          }
          else if (oGbThis.oDataEntity.IndentHead.OperationalStatus.Text === 'Cancelled' || oGbThis.oDataEntity.IndentHead.OperationalStatus.Text === 'Accepted') {
            oGbThis.isshowaccept = false;
            oGbThis.isReject = false;
          }
        }
        oGbThis.oIndentDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["DetailEmptyRecord"]);
        oGbThis.sIndentDetailEmptyRecord = oApiResponse.DataOutPackets["DetailEmptyRecord"];
        console.log("DetailEmptyRecord", oGbThis.oIndentDetailEmptyRecord);
        //default value set on page load
        if (sGbEntityRowId == '-1') {
          lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.IndentHead);
          oGbThis.oDataEntity.IndentHead.CreationDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.IndentHead.CreationDate);
          oGbThis.DocDate = oGbThis.oDataEntity.IndentHead.CreationDate.split('T')[0];
          oGbThis.oDataEntity.IndentHead.EntryDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.IndentHead.EntryDate);
          oGbThis.oDataEntity.IndentHead.CargoReadyDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.IndentHead.CargoReadyDate);
          oGbThis.oDataEntity.IndentHead.ExpectedCollectionDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.IndentHead.ExpectedCollectionDate);
          oGbThis.oDataEntity.IndentHead.ReportingDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.IndentHead.ReportingDate);
          oGbThis.oDataEntity.IndentHead.CrtuserIP = oGbThis.oLocalIP;
          oGbThis.oDataEntity.IndentHead.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.IndentHead.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
          oGbThis.oDataEntity.IndentHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
          oGbThis.oDataEntity.IndentHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
  
          const defaultOptionnormal = oGbThis.oAppDataLists.LR_TYPES.find((option: any) => option.Text === 'NORMAL');
          if (defaultOptionnormal) {
            oGbThis.oDataEntity.IndentHead.LrType.Code = defaultOptionnormal.Code;
            oGbThis.oDataEntity.IndentHead.LrType.Text = defaultOptionnormal.Text;
          }
  
          const defaultOption = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find((option: any)=> option.Text === 'TBB');
          if (defaultOption) {
            oGbThis.oDataEntity.IndentHead.PaymentType.Code = defaultOption.Code;
            oGbThis.oDataEntity.IndentHead.PaymentType.Text = defaultOption.Text;
          }
  
  
          const defaultOptioninbound = oGbThis.oAppDataLists.MOVEMENT_TYPE.find((option: any)=> option.Text === 'Inbound');
          if (defaultOptioninbound) {
            oGbThis.oDataEntity.IndentHead.MovementType.Code = defaultOptioninbound.Code;
            oGbThis.oDataEntity.IndentHead.MovementType.Text = defaultOptioninbound.Text;
          }
  
          const defaultOptionstatus = oGbThis.oAppDataLists.LR_OPS_STATUS.find((option: any) => option.Text === 'Indent Initiated');
          if (defaultOptionstatus) {
            oGbThis.oDataEntity.IndentHead.OperationalStatus.Code = defaultOptionstatus.Code;
            oGbThis.oDataEntity.IndentHead.OperationalStatus.Text = defaultOptionstatus.Text;
          }
  
          const defaultOptiontarrifType = oGbThis.oAppDataLists.TARRIF_TYPE.find((option: any) => option.Text === 'Standard');
          if (defaultOptiontarrifType) {
            oGbThis.oDataEntity.IndentHead.TarrifType.Code = defaultOptiontarrifType.Code;
            oGbThis.oDataEntity.IndentHead.TarrifType.Text = defaultOptiontarrifType.Text;
          }
  
  
          const defaultOptionserviceType = oGbThis.oAppDataLists.LR_TYPES.find((option: any) => option.Text === 'NORMAL');
          if (defaultOptionserviceType) {
            oGbThis.oDataEntity.IndentHead.LrType.Code = defaultOptionserviceType.Code;
            oGbThis.oDataEntity.IndentHead.LrType.Text = defaultOptionserviceType.Text;
          }
  
        }
        else {
          oGbThis.savedLrType = oGbThis.oDataEntity.IndentHead.LrType.Text
          oGbThis.oDataEntity.IndentHead.UpduserIP = oGbThis.oLocalIP;
          oGbThis.oDataEntity.IndentHead.updatedBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.IndentHead.updatedBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
          oGbThis.oDataEntity.IndentHead.UpdatedDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.IndentHead.UpdatedDate);
          oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.IndentHead)
        }
  
        oGbThis.lPageDataLoaded = Promise.resolve(true);
  
  
  
      });
  
      oGbThis.calculateTotalsAndInvoiceNos();
  
    }
    getAppElm(text: string, refeml: string): { Code: string | number; Text: string } | null {
      const data = oGbThis.oAppDataLists[refeml]?.find((option: any)=> option.Text === text);
      return data ? { Code: data.Code, Text: data.Text } : null;
    }
     /* 
     *** Section 2 - All combo and dialogs on page to be setup  ***     
   */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }
  ngAfterViewChecked() {
    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls?.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
        oGbThis.comboDialogSetupDoneCallBack, oGbThis.comboDialogResetValueCallBack);
    }
  }
 async onOpencancleModel() {
    const display = `Are you sure you want to Cancel Indent Id: ${oGbThis.oDataEntity.IndentHead.LrId} ?.`
    //ManageMsgPanel.showScreenMessage(MsgType.Warning, display, 'CancelIndent');
    const alertEl = await this.alertController.create({
      header: MsgType.Warning,
      message: `${display}.`,
      buttons: [
        {
          text: 'No',
          role: 'cancel'
        },
        {
          text: 'CancelIndent',
          handler: () => {
            this.CancelIndent('CancelIndent');
          }
        }
      ]

     // buttons: ['CancelIndent']
    });
  
    await alertEl.present();
  }
 
  // onClickAddItems() {
  //   const invalidField = oGbThis.ValidationsForDetails();
  //   if (invalidField) {
  //     oGbThis.isSubmitting = false;
  //     alert(`${invalidField}.`);
  //     return;
  //   } else {

  //     const existingIndex = oGbThis.oDataEntity.IndentDetails.findIndex(
  //       (record:any) => record.RowId === oGbThis.oIndentDetailEmptyRecord.RowId
  //     );

  //     if (existingIndex === -1) {
  //       const newRecord = { ...oGbThis.oIndentDetailEmptyRecord };
  //       newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.IndentDetails.length + 1;
  //       //newRecord.CreatedDate = new Date().toISOString(); // Set current date and time
  //       console.log('newRecord', newRecord);
  //       oGbThis.oDataEntity.IndentDetails.push(newRecord);
  //       console.log('oGbThis.oDataEntity.IndentDetails', oGbThis.oDataEntity.IndentDetails);

  //     } else {
  //       // Update the existing record
  //       oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oIndentDetailEmptyRecord)
  //       oGbThis.oDataEntity.IndentDetails[existingIndex] = { ...oGbThis.oIndentDetailEmptyRecord };
  //       console.log('Record updated', oGbThis.oDataEntity.IndentDetails[existingIndex]);
  //     }

  //     oGbThis.calculateTotalsAndInvoiceNos();
  //     oGbThis.oIndentDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);
  //     //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oIndentDetailEmptyRecord, 'Part', 'Part');

  //     // Reset form UI (very important for ion-select, inputs, etc.)
  //     oGbThis.oIndentDetailEmptyRecord = {};
  //     oGbThis.isModalVisible = false;
  //     // const modalCloseButton = document.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
  //     // if (modalCloseButton) {
  //     //   modalCloseButton.click(); // Trigger the click event on the close button
  //     // }
  //   }
  // }
  async onClickAddItems() {
    const invalidField = oGbThis.ValidationsForDetails();
    if (invalidField) {
      oGbThis.isSubmitting = false;
  
      // Validation popup
      const alertEl = await this.alertController.create({
        header: 'Validation Error',
        message: `Please select ${invalidField}.`,
        buttons: ['OK']
      });
  
      await alertEl.present();
      return;
    } else {
      // Confirmation before adding/updating
      const confirmEl = await this.alertController.create({
        header: 'Confirm Add',
        message: 'Are you sure you want to add this item?',
        buttons: [
          {
            text: 'Cancel',
            role: 'cancel',
            handler: () => {
              oGbThis.isSubmitting = false;
            }
          },
          {
            text: 'Yes',
            handler: () => {
              const existingIndex = oGbThis.oDataEntity.IndentDetails.findIndex(
                (record: any) => record.RowId === oGbThis.oIndentDetailEmptyRecord.RowId
              );
  
              if (existingIndex === -1) {
                const newRecord = { ...oGbThis.oIndentDetailEmptyRecord };
                newRecord.RowId = newRecord.RowId || oGbThis.oDataEntity.IndentDetails.length + 1;
                console.log('newRecord', newRecord);
  
                oGbThis.oDataEntity.IndentDetails.push(newRecord);
                console.log('IndentDetails after push', oGbThis.oDataEntity.IndentDetails);
  
              } else {
                // Update existing record
                oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oIndentDetailEmptyRecord)
                oGbThis.oDataEntity.IndentDetails[existingIndex] = { ...oGbThis.oIndentDetailEmptyRecord };
                console.log('Record updated', oGbThis.oDataEntity.IndentDetails[existingIndex]);
              }
  
              // Totals + reset
              oGbThis.calculateTotalsAndInvoiceNos();
              oGbThis.oIndentDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);
              oGbThis.oIndentDetailEmptyRecord = {};
              oGbThis.isModalVisible = false;
            }
          }
        ]
      });
  
      await confirmEl.present();
    }
  }
  
  onPackingCodeChange(code: any) {
    const sel = this.oAppDataLists.PACKAGING_TYPES.find((x:any) => x.Code === code);
    this.oIndentDetailEmptyRecord.PackingType = sel ? { Code: sel.Code, Text: sel.Text } : { Code: '', Text: '' };
  }
  ValidationsForDetails(): string | null {
    const requiredFields = [
      { value: oGbThis.oIndentDetailEmptyRecord?.ItemDescription, name: 'Part Description' },
      //{ value: oGbThis.oIndentDetailEmptyRecord?.Pieces, name: 'Part Qty', isNumeric: true, minValue: 1 },
      { value: oGbThis.oIndentDetailEmptyRecord?.PackingType?.Code, name: 'Packaging Type', isNumeric: true, minValue: 1 },
      //{ value: oGbThis.oIndentDetailEmptyRecord?.ItemQty, name: 'Package Qty', isNumeric: true, minValue: 1 },
      //{ value: oGbThis.oIndentDetailEmptyRecord?.ItemActualWeight, name: 'Weight', isNumeric: true, minValue: 1 },
      //{ value: oGbThis.oIndentDetailEmptyRecord?.ItemChargedWeight, name: 'Charged Weight', isNumeric: true, minValue: 1 },
      //{ value: oGbThis.oIndentDetailEmptyRecord?.InvoiceNo, name: 'InvoiceNo', isNumeric: false, minValue: 1 },
      //{ value: oGbThis.oIndentDetailEmptyRecord?.InvoiceAmount, name: 'Invoice Amount', isNumeric: true, minValue: 1 },
    ];

    let consolidatedMessage = '';

    // Validate each required field
    for (const field of requiredFields) {
      const { value, name, isNumeric, minValue } = field;

      if (value === null || value === undefined || (typeof value === 'string' && value.trim() === '')) {
        consolidatedMessage += `${name}, `;
      } else if (isNumeric && (isNaN(value) || value < (minValue || 0))) {
        consolidatedMessage += `${name}, `;
      }
    }
    // Additional condition: ItemChargedWeight should be greater than ItemActualWeight
    const itemActualWeight = oGbThis.oIndentDetailEmptyRecord?.ItemActualWeight;
    const itemChargedWeight = oGbThis.oIndentDetailEmptyRecord?.ItemChargedWeight;

    // if (itemActualWeight !== undefined && itemChargedWeight !== undefined) {
    //   if (itemChargedWeight <= itemActualWeight) {
    //     consolidatedMessage += 'Charged Weight should be greater than Actual Weight, ';
    //   }
    // }
    if (itemActualWeight !== undefined && itemChargedWeight !== undefined) {
      if (itemChargedWeight < itemActualWeight) {
        consolidatedMessage += 'Charged Weight should be greater than or equal to Actual Weight, ';
      }
    }
    // Formatting consolidated message
    if (consolidatedMessage) {
      consolidatedMessage = `enter all the required fields:(${consolidatedMessage.trim().replace(/,\s*$/, ').')}`;
    }

    return consolidatedMessage || null;
  }
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.IndentDetails.find(
      (record:any, index:any) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oIndentDetailEmptyRecord = { ...recordToEdit };
      // ✅ Format date to yyyy-MM-dd (for input[type="date"])
      // if (oGbThis.oIndentDetailEmptyRecord.InvoiceDate) {
      //   oGbThis.oIndentDetailEmptyRecord.InvoiceDate =
      //     oGbThis.formatDateOnly(oGbThis.oIndentDetailEmptyRecord.InvoiceDate);
      // }
      // if (oGbThis.oIndentDetailEmptyRecord.EwayBillDate) {
      //   oGbThis.oIndentDetailEmptyRecord.EwayBillDate =
      //     oGbThis.formatDateOnly(oGbThis.oIndentDetailEmptyRecord.EwayBillDate);
      // }
      // if (oGbThis.oIndentDetailEmptyRecord.EwayBillValidupto) {
      //   oGbThis.oIndentDetailEmptyRecord.EwayBillValidupto =
      //     oGbThis.formatDateOnly(oGbThis.oIndentDetailEmptyRecord.EwayBillValidupto);
      // }

     // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oIndentDetailEmptyRecord, 'Part', 'Part');
      // if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oIndentDetailEmptyRecord)) {
      //   sLoadMsg = "Please enter part details";
      //   alert(sLoadMsg);
      // }
      // else {
      //   sLoadMsg = "Selected record is open, data can be modified ";
      //   alert(sLoadMsg);
      // }
       // Open modal for editing
    oGbThis.isModalVisible = true;
    } else {
      console.error('Record not found with RowId:', RowId);
    }
  }
  closeCancelModal() {
    this.isCancelModalVisible = false;
  }
  
  ClearList() {
    let sLoadMsg: string = '';
    // if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oIndentDetailEmptyRecord)) {
    //   sLoadMsg = "Please enter part details";
    //  alert(sLoadMsg);
    // }
    // else {
    //   sLoadMsg = "Selected record is open, data can be modified";
    //   alert(sLoadMsg);
    // }
    oGbThis.oIndentDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);
    const result = oGbThis.getAppElm('Boxes', 'PACKAGING_TYPES');
    if (result) {
      oGbThis.oIndentDetailEmptyRecord.PackingType = { Code: result.Code, Text: result.Text };
    }
    oGbThis.isModalVisible = false;
   // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oIndentDetailEmptyRecord, 'Part', 'Part');
  }
  calculateTotalsAndInvoiceNos() {

    oGbThis.oDataEntity = oGbThis.oDataEntity || {};
    oGbThis.oDataEntity.IndentHead = oGbThis.oDataEntity.IndentHead || {};
    oGbThis.oDataEntity.IndentDetails = oGbThis.oDataEntity.IndentDetails || [];
    // Initialize totals to 0
    oGbThis.TotalPlannedCBM = 0;
    oGbThis.TotalQty = 0;
    oGbThis.TotalWeight = 0;
    oGbThis.totalInvoiceAmount = 0;

    // Initialize InvoiceNo tracking
    oGbThis.invoiceNosSet = new Set();


    if (Array.isArray(oGbThis.oDataEntity.IndentDetails)) {
      oGbThis.oDataEntity.IndentDetails.forEach((record:any) => {
        if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(record)) {
          console.log('Skipping deleted record:', record);
          return;
        }
        console.log('Processing record:', record);
        oGbThis.TotalPlannedCBM += parseFloat(record.PlannedCBM || 0);
        oGbThis.TotalQty += parseFloat(record.ItemQty || 0);
        oGbThis.TotalWeight += parseFloat(record.ItemActualWeight || 0);
        oGbThis.totalInvoiceAmount += parseFloat(record.InvoiceAmount || 0);

        if (record.InvoiceNo) {
          oGbThis.invoiceNosSet.add(record.InvoiceNo);
        }
      });
    } else {
      console.error('oGbThis.oDataEntity.IndentDetails is not an array:', oGbThis.oDataEntity.IndentDetails);
    }

    // Convert Set to Array and create comma-separated InvoiceNos
    oGbThis.invoiceNos = Array.from(oGbThis.invoiceNosSet);
    const commaSeparatedInvoiceNos = oGbThis.invoiceNos.join(', ');


    oGbThis.oDataEntity.IndentHead.TotalPlannedCBM = oGbThis.TotalPlannedCBM;
    oGbThis.oDataEntity.IndentHead.TotalQty = oGbThis.TotalQty;
    oGbThis.oDataEntity.IndentHead.TotalWeight = oGbThis.TotalWeight;
    oGbThis.oDataEntity.IndentHead.InvoiceValue = oGbThis.totalInvoiceAmount;
    oGbThis.oDataEntity.IndentHead.InvoiceNumber = commaSeparatedInvoiceNos;

    // Log results for debugging
    console.log('Calculated Totals:', {
      TotalPlannedCBM: oGbThis.oDataEntity.IndentHead.TotalPlannedCBM,
      TotalQty: oGbThis.oDataEntity.IndentHead.TotalQty,
      TotalWeight: oGbThis.oDataEntity.IndentHead.TotalWeight,
      InvoiceValue: oGbThis.oDataEntity.IndentHead.InvoiceValue,
      InvoiceNumber: oGbThis.oDataEntity.IndentHead.InvoiceNumber,
    });
  }
  deletedetailrecord(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.IndentDetails);
    oGbThis.calculateTotalsAndInvoiceNos();
  }
  /* 
     *** Section 2 - All combo and dialogs on page to be setup  ***     
   */
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
    let oStatus: boolean = oGbThis.oDataEntity.IndentHead.IsLrEntryEditable;

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.IndentHead)) {
      sLoadMsg = "Please enter data to create new Indent entry";
    }
    else if (!oStatus) {
      if (oGbThis.oDataEntity.IndentHead.OperationalStatus.Text == 'Cancelled') {
        sLoadMsg = "Selected Indents is Cancelled, loaded data cannot be modified and saved";
      } else {
        sLoadMsg = "Selected Indents CN is Created, loaded data cannot be modified and saved";
      }
    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');

  }
  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCustomerBusinessUnit':
        oSearchDataSpec.CustomSearchParms['nLocation'] = oGbThis.oDataEntity.IndentHead.Location.Code;
        break;
      case 'SelectCustomerLocation':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.IndentHead.Customer.Code;
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        console.log("Customer")
        break;
      case 'selectparty_consignee':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.IndentHead.Customer.Code;
        break;
      case 'selectparty_consignor':
        oSearchDataSpec.CustomSearchParms['nCustomer'] = oGbThis.oDataEntity.IndentHead.Customer.Code;
        break;
      // case 'SelectFromBranch':
      //   oSearchDataSpec.CustomSearchParms['BrRowid'] = oGbThis.oDataEntity.IndentHead.FromBranch.Code;
      //   break;
      // case 'SelectToBranch':
      //   oSearchDataSpec.CustomSearchParms['BrRowid'] = oGbThis.oDataEntity.IndentHead.ToBranch.Code;
      //   break;
      case 'selectparty_customer':
        oSearchDataSpec.CustomSearchParms['LoginUserid'] = oGbThis.oLogisticSessionData.LoginUser.Code;
        break;

    }

    return oSearchDataSpec;
  }
  comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode): void {
    let sShowInDebug: string = '', lDataSelected: boolean = (aSelectedRecords.length > 0) ? true : false;
    let lHeaderFieldChanged: boolean = true, sComboTargetId: string = 'Dummy';

    if (!lDataSelected) { sSearchDataConfigId = "ignore processing"; }

    switch (sSearchDataConfigId) {
      case 'selectparty_customer':
        oGbThis.oDataEntity.IndentHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.Customer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Customer';
        break;
      case 'SelectCustomerLocation':
        oGbThis.oDataEntity.IndentHead.Location = { Code: aSelectedRecords[0].Code, Text: aSelectedRecords[0].Text };

        oGbThis.oDataEntity.IndentHead.BillingParty = { Code: aSelectedRecords[0].BillingParty_Code, Text: aSelectedRecords[0].BillingParty_Text };
        oGbThis.oDataEntity.IndentHead.CustomerAddress = { Code: aSelectedRecords[0].BillingPartyAddress_Code, Text: aSelectedRecords[0].BillingPartyAddress_Text };
        oGbThis.oDataEntity.IndentHead.BillingBranch = { Code: aSelectedRecords[0].Branch_Code, Text: aSelectedRecords[0].Branch_Text };

        if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Inbound') {

          oGbThis.oDataEntity.IndentHead.Consignee = { Code: aSelectedRecords[0].LocParty_Code, Text: aSelectedRecords[0].LocParty_Text };
          oGbThis.oDataEntity.IndentHead.DeliveryAddress = { Code: aSelectedRecords[0].LocPartyAddress_Code, Text: aSelectedRecords[0].LocPartyAddress_Text };
          oGbThis.oDataEntity.IndentHead.ToBranch = { Code: aSelectedRecords[0].LocBranch_Code, Text: aSelectedRecords[0].LocBranch_Text };
          oGbThis.oDataEntity.IndentHead.DeliveryArea = { Code: aSelectedRecords[0].LocArea_Code, Text: aSelectedRecords[0].LocArea_Text };

          oGbThis.oDataEntity.IndentHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.IndentHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.IndentHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.IndentHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };

        } else if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Outbound') {
          oGbThis.oDataEntity.IndentHead.Consignor = { Code: aSelectedRecords[0].LocParty_Code, Text: aSelectedRecords[0].LocParty_Text };
          oGbThis.oDataEntity.IndentHead.CollectionAddress = { Code: aSelectedRecords[0].LocPartyAddress_Code, Text: aSelectedRecords[0].LocPartyAddress_Text };
          oGbThis.oDataEntity.IndentHead.FromBranch = { Code: aSelectedRecords[0].LocBranch_Code, Text: aSelectedRecords[0].LocBranch_Text };
          oGbThis.oDataEntity.IndentHead.CollectionArea = { Code: aSelectedRecords[0].LocArea_Code, Text: aSelectedRecords[0].LocArea_Text };

          oGbThis.oDataEntity.IndentHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.IndentHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.IndentHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.IndentHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };

        }
        // oGbThis.onApplistDropchange('MOVEMENT_TYPE');
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.IndentHead, 'Consignee,Consignor,ToBranch,FromBranch', 'Consignee,Consignor,ToBranch,FromBranch');
        sComboTargetId = 'Location';

        break;
      case 'SelectCustomerBusinessUnit':
        oGbThis.oDataEntity.IndentHead.CBusinessUnit.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.CBusinessUnit.Text = aSelectedRecords[0].Text;

        sComboTargetId = 'CBusinessUnit';
        break;
      case 'selectparty_consignor':
        oGbThis.oDataEntity.IndentHead.Consignor.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.Consignor.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.IndentHead.CollectionAddress.Text = aSelectedRecords[0].AddressText;
        oGbThis.oDataEntity.IndentHead.CollectionAddress.Code = aSelectedRecords[0].AddressCode;

        oGbThis.oDataEntity.IndentHead.CollectionArea.Text = aSelectedRecords[0].AreaText;
        oGbThis.oDataEntity.IndentHead.CollectionArea.Code = aSelectedRecords[0].AreaCode;

        oGbThis.oDataEntity.IndentHead.FromBranch.Code = aSelectedRecords[0].Branch_code;
        oGbThis.oDataEntity.IndentHead.FromBranch.Text = aSelectedRecords[0].Branch_Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.IndentHead.FromBranch);
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.IndentHead, 'FromBranch', 'FromBranch');
        sComboTargetId = 'Consignor';
        break;

      case 'selectparty_consignee':
        oGbThis.oDataEntity.IndentHead.Consignee.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.Consignee.Text = aSelectedRecords[0].Text;

        oGbThis.oDataEntity.IndentHead.DeliveryAddress.Text = aSelectedRecords[0].AddressText;
        oGbThis.oDataEntity.IndentHead.DeliveryAddress.Code = aSelectedRecords[0].AddressCode;

        oGbThis.oDataEntity.IndentHead.DeliveryArea.Text = aSelectedRecords[0].AreaText;
        oGbThis.oDataEntity.IndentHead.DeliveryArea.Code = aSelectedRecords[0].AreaCode;

        oGbThis.oDataEntity.IndentHead.ToBranch.Code = aSelectedRecords[0].Branch_code;
        oGbThis.oDataEntity.IndentHead.ToBranch.Text = aSelectedRecords[0].Branch_Text;

        sShowInDebug = JSON.stringify(oGbThis.oDataEntity.IndentHead.ToBranch);
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.IndentHead, 'ToBranch', 'ToBranch');
        sComboTargetId = 'Consignee';
        break;

      case 'SelectBuyer':
        oGbThis.oDataEntity.IndentHead.Buyer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.Buyer.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'Buyers';
        break;

      case 'SelectFromBranch':
        oGbThis.oDataEntity.IndentHead.FromBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.FromBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'FromBranch';

        break;

      case 'SelectToBranch':
        oGbThis.oDataEntity.IndentHead.ToBranch.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.IndentHead.ToBranch.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'ToBranch';
        break;
      case 'SelectSupplierParts':
        oGbThis.oIndentDetailEmptyRecord.Part.Code = aSelectedRecords[0].Code;
        oGbThis.oIndentDetailEmptyRecord.Part.Text = aSelectedRecords[0].Text;
        oGbThis.oIndentDetailEmptyRecord.PartNo = aSelectedRecords[0].Text;
        oGbThis.oIndentDetailEmptyRecord.ItemDescription = aSelectedRecords[0].part_discription;
        sComboTargetId = 'Part';
        break;

      default:

    }
  }
  comboDialogResetValueCallBack(sSearchDataConfigId: string, sFieldName: string): any {
    let oPageFkFieldsKeys: any = {};  // to be expanded more later
    let oEmptyFk: ObjectReference = { "Code": "-1", "Text":"" };

    switch (sSearchDataConfigId) {
      case 'selectparty_customer':
        oGbThis.oDataEntity.IndentHead.Customer = oEmptyFk;
        sFieldName = 'Customer';
        break;

      case 'SelectCustomerLocation':
        oGbThis.oDataEntity.IndentHead.Location = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.BillingParty = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.CustomerAddress = oEmptyFk;
        oGbThis.onApplistDropchange('MOVEMENT_TYPE');
        sFieldName = 'CustLocation';
        break;
      case 'SelectCustomerBusinessUnit':
        oGbThis.oDataEntity.IndentHead.CBusinessUnit = oEmptyFk;
        sFieldName = 'BusinessUnit';
        break;

      case 'selectparty_consignor':
        oGbThis.oDataEntity.IndentHead.Consignor = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.FromBranch = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.CollectionAddress = '';
        oGbThis.oDataEntity.IndentHead.CollectionArea = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.IndentHead, 'FromBranch', 'FromBranch');
        sFieldName = 'Consignor';
        break;
      case 'selectparty_consignee':
        oGbThis.oDataEntity.IndentHead.Consignee = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.ToBranch = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.DeliveryAddress = '';
        oGbThis.oDataEntity.IndentHead.DeliveryArea = '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.IndentHead, 'ToBranch', 'ToBranch');
        sFieldName = 'Consignee';
        break;


      case 'SelectBuyer':
        oGbThis.oDataEntity.IndentHead.Buyer.Code = oEmptyFk;
        oGbThis.oDataEntity.IndentHead.Buyer.Text = oEmptyFk;
        sFieldName = 'Buyers';
        break;

      case 'SelectSupplierParts':
        oGbThis.oIndentDetailEmptyRecord.Part = oEmptyFk;
        oGbThis.oIndentDetailEmptyRecord.PartNo = '';
        oGbThis.oIndentDetailEmptyRecord.ItemDescription = '';
        sFieldName = 'Part';
        break;

      default:
    }


    return oPageFkFieldsKeys;
  }
  processIndentEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false;
    if (!oGbThis.oDataEntity.IndentHead?.IsLrEntryEditable) {
      lRetValue = true;
    } else {
      switch (sControlId) {
        case 'rfq':
          // if (oGbThis.savedLrType != 'Adhoc') {
          //   lRetValue = true
          // }
          if (!oGbThis.oDataEntity.IndentHead.LrId) {
            return  lRetValue = true
            
          }
          if (oGbThis.oDataEntity.IndentHead.GcId) {
            return lRetValue = true
          }   //Indent Initiated
          if (oGbThis.oDataEntity.IndentHead.OperationalStatus.Text != 'Accepted') {
            return  lRetValue = true
          }
          
          break;
        case 'CancelIndent':
          if (!oGbThis.oDataEntity.IndentHead.LrId) {
            lRetValue = true
          }
          break;
        default:
      }
    }
    return lRetValue;
  }
  // Class properties to hold filtered suggestions
  
filteredCustomers: ObjectReference[] = [];
filteredLocations: ObjectReference[] = [];
filteredBusinessUnits: ObjectReference[] = [];
filteredConsignors: ObjectReference[] = [];
filteredConsignees: ObjectReference[] = [];
filteredItemDescriptions: any[] = [];

// General input handler
// onInputChange(event: any, fieldType: string) {
//   const input = (event?.target?.value || '').toLowerCase();

//   if (input && input.trim().length >= 3) {
//     const sGbComponentId = 'LGT_TOOLS';
//     const sContext = 'executesp';

//     let procedureName = '';
//     let oInputParms: any = {};

//     switch (fieldType) {
//       case 'Customer':
//         procedureName = 'lgt_sp_SelectPartyCustomer';
//         oInputParms = {
//           nTopRows: 10,
//           sUserSearchText: `${input}%`,
//           sUmbrellaSearchText: '',
//           sExcludeRowIds: '',
//           LoginUserid: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%',
//           sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
//         };
//         break;

//       case 'Location':
//         procedureName = 'lgt_sp_SelectCustomerLocation';
//         oInputParms = {
//           nTopRows: 10,
//           sUserSearchText: `${input}`,
//           sUmbrellaSearchText: '',
//           sExcludeRowIds: '',
//           LoginUserid: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%',
//           nCustomer:oGbThis.oDataEntity?.IndentHead?.Customer?.Code
//         };
//         break;

//       case 'BusinessUnit':
//         procedureName = 'lgt_sp_SelectCustomerBusinessUnit';
//         oInputParms = {
//           nTopRows: 10,
//           sUserSearchText: `%${input}%`,
//          // LoginUserid: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%',
//           sUmbrellaSearchText: '',
//           sExcludeRowIds: '',
//           nLocation:oGbThis.oDataEntity?.IndentHead?.Location?.Code
//         };
//         break;

//       case 'Consignor':
//         procedureName = 'lgt_sp_SelectParty';
//         oInputParms = {
//           nTopRows: 10,
//           sUserSearchText: `%${input}%`,
//          // LoginUserid: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%',
//           sUmbrellaSearchText: '',
//           sExcludeRowIds: '',
//         };
//         break;

//       case 'Consignee':
//         procedureName = 'lgt_sp_SelectParty';
//         oInputParms = {
//           nTopRows: 10,
//           sUserSearchText: `%${input}%`,
//          // LoginUserid: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%',
//           sUmbrellaSearchText: '',
//           sExcludeRowIds: '',
//         };
//         break;
//         case 'ItemDescription':
//           procedureName = 'lgt_sp_SelectSupplierParts';
//           oInputParms = {
//             nTopRows: 10,
//             sUserSearchText: `${input}`,
//            // LoginUserid: oGbThis.oLogisticSessionData!.LoginUser?.Code || '%',
//             sUmbrellaSearchText: '',
//             sExcludeRowIds: '',
//             nPartyRowId:0
//           };
//           break;
//     }

//     const oDataInPackets: any = {
//       ProcedureName: procedureName,
//       Parms: JSON.stringify(oInputParms),
//       SendSessionData: 'False'
//     };

//     oGbThis.oRestApiService.getPostApiResponse(
//       sGbComponentId,
//       sContext,
//       oDataInPackets,
//       true,
//       (oApiResponse: any) => {
//         if (oApiResponse?.oDataOutPackets?.Result1) {
//           const suggestions = oApiResponse?.oDataOutPackets?.Result1 as any[];

//           switch (fieldType) {
//             case 'Customer': oGbThis.filteredCustomers = suggestions; break;
//             case 'Location': oGbThis.filteredLocations = suggestions; break;
//             case 'BusinessUnit': oGbThis.filteredBusinessUnits = suggestions; break;
//             case 'Consignor': oGbThis.filteredConsignors = suggestions; break;
//             case 'Consignee': oGbThis.filteredConsignees = suggestions; break;
//             case 'ItemDescription': oGbThis.filteredItemDescriptions = suggestions; break;
//           }
//         } else {
//           oGbThis.clearFilteredLists(fieldType);
//         }
//       }
//     );
//   } else {
//     oGbThis.clearFilteredLists(fieldType);
//   }
// }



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
      case 'Customer':
        configId = 'selectparty_customer';
        customParms = {
          LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
          // sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0
        };
        break;

      case 'Location':
        configId = 'SelectCustomerLocation';
        customParms = {
          nCustomer: oGbThis.oDataEntity?.IndentHead?.Customer?.Code,
          LoginUserid: oGbThis.oLogisticSessionData?.LoginUser?.Code
        };
        userSearchText = `${input}`; // no % at end
        break;

      case 'BusinessUnit':
        configId = 'SelectCustomerBusinessUnit';
        customParms = {
          nLocation: oGbThis.oDataEntity?.IndentHead?.Location?.Code
        };
        break;

      case 'Consignor':
        configId = 'selectparty_consignor';
        customParms = {
          nCustomer: oGbThis.oDataEntity?.IndentHead?.Customer?.Code
        };
        break;

      case 'Consignee':
        configId = 'selectparty_consignee';
        customParms = {
          nCustomer: oGbThis.oDataEntity?.IndentHead?.Customer?.Code
        };
        break;

      case 'ItemDescription':
        configId = 'SelectSupplierParts';
        customParms = { };
        userSearchText = `${input}%`; 
        break;
    }

    // Prepare SearchSpec
    const oSearchSpec: any = {
      ConfigId: configId,
      ComboDialogMode: 0,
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
  case 'Customer':
    oGbThis.filteredCustomers = suggestions;
    
    break;

    case 'Location':
      oGbThis.filteredLocations = suggestions;
     
      break;
    
  case 'BusinessUnit':
    oGbThis.filteredBusinessUnits = suggestions;
    
    break;

    case 'Consignor':
      oGbThis.filteredConsignors = suggestions;
     
      break;
    
    case 'Consignee':
      oGbThis.filteredConsignees = suggestions;
      
      break;
    
    case 'ItemDescription':
      oGbThis.filteredItemDescriptions = suggestions;
      
      break;
      }    

        } 
        else
        {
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
    case 'Customer': oGbThis.filteredCustomers = []; break;
    case 'Location': oGbThis.filteredLocations = []; break;
    case 'BusinessUnit': oGbThis.filteredBusinessUnits = []; break;
    case 'Consignor': oGbThis.filteredConsignors = []; break;
    case 'Consignee': oGbThis.filteredConsignees = []; break;
    case 'ItemDescription': oGbThis.filteredItemDescriptions = []; break;
  }
}

// Select suggestion
selectSuggestion(suggestion: any, fieldType: string) {
  switch (fieldType) {
    case 'Customer':
      oGbThis.oDataEntity.IndentHead.Customer = {
        Code: suggestion.Code,
        Text: suggestion.Text
      };
      oGbThis.filteredCustomers = [];
      break;

    case 'Location':
      oGbThis.oDataEntity.IndentHead.Location = { Code: suggestion.Code, Text: suggestion.Text };

      oGbThis.oDataEntity.IndentHead.BillingParty = { Code: suggestion.BillingParty_Code, Text: suggestion.BillingParty_Text };
      oGbThis.oDataEntity.IndentHead.CustomerAddress = { Code: suggestion.BillingPartyAddress_Code, Text: suggestion.BillingPartyAddress_Text };
      oGbThis.oDataEntity.IndentHead.BillingBranch = { Code: suggestion.Branch_Code, Text: suggestion.Branch_Text };

      if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Inbound') {
        oGbThis.oDataEntity.IndentHead.Consignee = { Code: suggestion.LocParty_Code, Text: suggestion.LocParty_Text };
        oGbThis.oDataEntity.IndentHead.DeliveryAddress = { Code: suggestion.LocPartyAddress_Code, Text: suggestion.LocPartyAddress_Text };
        oGbThis.oDataEntity.IndentHead.ToBranch = { Code: suggestion.LocBranch_Code, Text: suggestion.LocBranch_Text };
        oGbThis.oDataEntity.IndentHead.DeliveryArea = { Code: suggestion.LocArea_Code, Text: suggestion.LocArea_Text };

        oGbThis.oDataEntity.IndentHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
        oGbThis.oDataEntity.IndentHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
        oGbThis.oDataEntity.IndentHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
        oGbThis.oDataEntity.IndentHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };
      } else if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Outbound') {
        oGbThis.oDataEntity.IndentHead.Consignor = { Code: suggestion.LocParty_Code, Text: suggestion.LocParty_Text };
        oGbThis.oDataEntity.IndentHead.CollectionAddress = { Code: suggestion.LocPartyAddress_Code, Text: suggestion.LocPartyAddress_Text };
        oGbThis.oDataEntity.IndentHead.FromBranch = { Code: suggestion.LocBranch_Code, Text: suggestion.LocBranch_Text };
        oGbThis.oDataEntity.IndentHead.CollectionArea = { Code: suggestion.LocArea_Code, Text: suggestion.LocArea_Text };

        oGbThis.oDataEntity.IndentHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
        oGbThis.oDataEntity.IndentHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
        oGbThis.oDataEntity.IndentHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
        oGbThis.oDataEntity.IndentHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
      }

      oGbThis.filteredLocations = [];
      break;

    case 'BusinessUnit':
      oGbThis.oDataEntity.IndentHead.CBusinessUnit = {
        Code: suggestion.Code,
        Text: suggestion.Text
      };
      oGbThis.filteredBusinessUnits = [];
      break;

    case 'Consignor':
      oGbThis.oDataEntity.IndentHead.Consignor = {
        Code: suggestion.Code,
        Text: suggestion.Text
      };

      oGbThis.oDataEntity.IndentHead.CollectionAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
      oGbThis.oDataEntity.IndentHead.CollectionArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
      oGbThis.oDataEntity.IndentHead.FromBranch = { Code: suggestion.Branch_code, Text: suggestion.Branch_Text };

      oGbThis.filteredConsignors = [];
      break;

    case 'Consignee':
      oGbThis.oDataEntity.IndentHead.Consignee = {
        Code: suggestion.Code,
        Text: suggestion.Text
      };

      oGbThis.oDataEntity.IndentHead.DeliveryAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
      oGbThis.oDataEntity.IndentHead.DeliveryArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
      oGbThis.oDataEntity.IndentHead.ToBranch = { Code: suggestion.Branch_code, Text: suggestion.Branch_Text };

      oGbThis.filteredConsignees = [];
      break;

    case 'ItemDescription':
      oGbThis.oIndentDetailEmptyRecord.Part.Code = suggestion.Code;
      oGbThis.oIndentDetailEmptyRecord.Part.Text = suggestion.Text;
      oGbThis.oIndentDetailEmptyRecord.PartNo = suggestion.Text;
      oGbThis.oIndentDetailEmptyRecord.ItemDescription = suggestion.part_discription;

      oGbThis.filteredItemDescriptions = [];
      break;
  }
}
clearField(fieldType: string) {
  switch (fieldType) {
    case 'Customer':
      this.oDataEntity.IndentHead.Customer = { Code: '', Text: '' };
      this.filteredCustomers = [];
      break;

    case 'Location':
      this.oDataEntity.IndentHead.Location = { Code: '', Text: '' };
      this.filteredLocations = [];
      break;

    case 'BusinessUnit':
      this.oDataEntity.IndentHead.CBusinessUnit = { Code: '', Text: '' };
      this.filteredBusinessUnits = [];
      break;

    case 'Consignor':
      this.oDataEntity.IndentHead.Consignor = { Code: '', Text: '' };
      this.filteredConsignors = [];
      break;

    case 'Consignee':
      this.oDataEntity.IndentHead.Consignee = { Code: '', Text: '' };
      this.filteredConsignees = [];
      break;

    case 'ItemDescription':
      this.oIndentDetailEmptyRecord.Part = { Code: '', Text: '' };
      this.oIndentDetailEmptyRecord.PartNo = '';
      this.oIndentDetailEmptyRecord.ItemDescription = '';
      this.filteredItemDescriptions = [];
      break;
  }
}


onWeightChanged(newWeight: number): void {
  oGbThis.oIndentDetailEmptyRecord.ItemChargedWeight = newWeight;
}
  
  
    onApplistDropchange(dp: string) {
      switch (dp) {
        case 'MOVEMENT_TYPE':
          const MOVEMENT_TYPE = oGbThis.oAppDataLists.MOVEMENT_TYPE.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead.MovementType.Code
          );
          if (MOVEMENT_TYPE) {
            oGbThis.oDataEntity.IndentHead.MovementType.Text = MOVEMENT_TYPE.Text;
            if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Inbound') {
              if (oGbThis.oDataEntity?.IndentHead?.BillingParty?.Code != -1) {
  
                // if (oGbThis.oDataEntity.IndentHead.Consignee.Code > 0) {
                //   oGbThis.oDataEntity.IndentHead.Consignor.Code = oGbThis.oDataEntity.IndentHead.Consignee.Code;
                //   oGbThis.oDataEntity.IndentHead.Consignor.Text = oGbThis.oDataEntity.IndentHead.Consignee.Text;
                //   oGbThis.oDataEntity.IndentHead.CollectionAddress.Code = oGbThis.oDataEntity.IndentHead.DeliveryAddress.Code;
                //   oGbThis.oDataEntity.IndentHead.CollectionAddress.Text = oGbThis.oDataEntity.IndentHead.DeliveryAddress.Text;
                //   oGbThis.oDataEntity.IndentHead.FromBranch = oGbThis.oDataEntity.IndentHead.ToBranch;
                // }
                // if (oGbThis.oDataEntity.IndentHead.Consignee.Code < 0) {
                oGbThis.oDataEntity.IndentHead.Consignee = { Code: oGbThis.oDataEntity.IndentHead.Consignor.Code, Text: oGbThis.oDataEntity.IndentHead.Consignor.Text };
                oGbThis.oDataEntity.IndentHead.DeliveryAddress = { Code: oGbThis.oDataEntity.IndentHead.CollectionAddress.Code, Text: oGbThis.oDataEntity.IndentHead.CollectionAddress.Text };
                oGbThis.oDataEntity.IndentHead.ToBranch = { Code: oGbThis.oDataEntity.IndentHead.FromBranch.Code, Text: oGbThis.oDataEntity.IndentHead.FromBranch.Text };
                oGbThis.oDataEntity.IndentHead.DeliveryArea = { Code: oGbThis.oDataEntity.IndentHead.CollectionArea.Code, Text: oGbThis.oDataEntity.IndentHead.CollectionArea.Text };
  
                oGbThis.oDataEntity.IndentHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
                oGbThis.oDataEntity.IndentHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
                oGbThis.oDataEntity.IndentHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
                oGbThis.oDataEntity.IndentHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };
                // }
                // oGbThis.oDataEntity.IndentHead.Consignee.Code = oGbThis.oDataEntity.IndentHead.BillingParty.Code;
                // oGbThis.oDataEntity.IndentHead.Consignee.Text = oGbThis.oDataEntity.IndentHead.BillingParty.Text;
                // oGbThis.oDataEntity.IndentHead.DeliveryAddress.Code = oGbThis.oDataEntity.IndentHead.CustomerAddress.Code;
                // oGbThis.oDataEntity.IndentHead.DeliveryAddress.Text = oGbThis.oDataEntity.IndentHead.CustomerAddress.Text;
                // oGbThis.oDataEntity.IndentHead.ToBranch = oGbThis.oDataEntity.IndentHead.BillingBranch;
  
  
              }
            } else if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Outbound') {
              if (oGbThis.oDataEntity?.IndentHead?.BillingParty?.Code != -1) {
                // if (oGbThis.oDataEntity.IndentHead.Consignor.Code > 0) {
                //   oGbThis.oDataEntity.IndentHead.Consignee.Code = oGbThis.oDataEntity.IndentHead.Consignor.Code;
                //   oGbThis.oDataEntity.IndentHead.Consignee.Text = oGbThis.oDataEntity.IndentHead.Consignor.Text;
                //   oGbThis.oDataEntity.IndentHead.DeliveryAddress.Code = oGbThis.oDataEntity.IndentHead.CollectionAddress.Code;
                //   oGbThis.oDataEntity.IndentHead.DeliveryAddress.Text = oGbThis.oDataEntity.IndentHead.CollectionAddress.Text;
                //   oGbThis.oDataEntity.IndentHead.ToBranch = oGbThis.oDataEntity.IndentHead.FromBranch;
                // }
                // if (oGbThis.oDataEntity.IndentHead.Consignor.Code < 0) {
                oGbThis.oDataEntity.IndentHead.Consignor = { Code: oGbThis.oDataEntity.IndentHead.Consignee.Code, Text: oGbThis.oDataEntity.IndentHead.Consignee.Text };
                oGbThis.oDataEntity.IndentHead.CollectionAddress = { Code: oGbThis.oDataEntity.IndentHead.DeliveryAddress.Code, Text: oGbThis.oDataEntity.IndentHead.DeliveryAddress.Text };
                oGbThis.oDataEntity.IndentHead.FromBranch = { Code: oGbThis.oDataEntity.IndentHead.ToBranch.Code, Text: oGbThis.oDataEntity.IndentHead.ToBranch.Text };
                oGbThis.oDataEntity.IndentHead.CollectionArea = { Code: oGbThis.oDataEntity.IndentHead.DeliveryArea.Code, Text: oGbThis.oDataEntity.IndentHead.DeliveryArea.Text };
  
  
                oGbThis.oDataEntity.IndentHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
                oGbThis.oDataEntity.IndentHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
                oGbThis.oDataEntity.IndentHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
                oGbThis.oDataEntity.IndentHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
                // }
                // oGbThis.oDataEntity.IndentHead.Consignor.Code = oGbThis.oDataEntity.IndentHead.BillingParty.Code;
                // oGbThis.oDataEntity.IndentHead.Consignor.Text = oGbThis.oDataEntity.IndentHead.BillingParty.Text;
                // oGbThis.oDataEntity.IndentHead.CollectionAddress.Code = oGbThis.oDataEntity.IndentHead.CustomerAddress.Code;
                // oGbThis.oDataEntity.IndentHead.CollectionAddress.Text = oGbThis.oDataEntity.IndentHead.CustomerAddress.Text;
                // oGbThis.oDataEntity.IndentHead.FromBranch = oGbThis.oDataEntity.IndentHead.BillingBranch;
              }
            }
            else if (oGbThis.oDataEntity.IndentHead.MovementType.Text === 'Supplier to Supplier') {
              console.log('test change Supplier to Supplier');
              oGbThis.oDataEntity.IndentHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.IndentHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.IndentHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.IndentHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.IndentHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
              oGbThis.oDataEntity.IndentHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
            }
            //oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oDataEntity.IndentHead, 'Consignee,Consignor,ToBranch,FromBranch', 'Consignee,Consignor,ToBranch,FromBranch');
          }
          break;
        case 'PACKAGING_TYPES':
          const PACKAGING_TYPES = oGbThis.oAppDataLists.PACKAGING_TYPES.find(
            (option: any) => option.Code === oGbThis.oIndentDetailEmptyRecord.PackingType.Code
          );
          if (PACKAGING_TYPES) {
            oGbThis.oIndentDetailEmptyRecord.PackingType.Text = PACKAGING_TYPES.Text;
          }
          break;
  
        case 'LR_TYPES':
          const LR_TYPES = oGbThis.oAppDataLists.LR_TYPES.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead?.LrType.Code
          );
          if (LR_TYPES) {
            oGbThis.oDataEntity.IndentHead.LrType.Text = LR_TYPES.Text;
          }
          console.log('service type', oGbThis.oDataEntity.IndentHead?.LrType.Code, oGbThis.oDataEntity.IndentHead.LrType.Text);
          break;
        case 'TARRIF_TYPE':
          const TARRIF_TYPE = oGbThis.oAppDataLists.TARRIF_TYPE.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead?.TarrifType.Code
          );
          if (TARRIF_TYPE) {
            oGbThis.oDataEntity.IndentHead.TarrifType.Text = TARRIF_TYPE.Text;
          }
          console.log('tarrif type', oGbThis.oDataEntity.IndentHead?.TarrifType.Code, oGbThis.oDataEntity.IndentHead.TarrifType.Text);
          break;
  
  
  
        case 'INDENT_MODE':
          const INDENT_MODE = oGbThis.oAppDataLists.INDENT_MODE.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead?.IndentMode.Code
          );
          if (INDENT_MODE) {
            oGbThis.oDataEntity.IndentHead.IndentMode.Text = INDENT_MODE.Text;
          }
          console.log('movement type ', oGbThis.oDataEntity.IndentHead?.IndentMode.Code, oGbThis.oDataEntity.IndentHead.IndentMode.Text);
          break;
        case 'TRANSPORT_MODE':
          const TRANSPORT_MODE = oGbThis.oAppDataLists.TRANSPORT_MODE.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead?.TransportMode.Code
          );
          if (TRANSPORT_MODE) {
            oGbThis.oDataEntity.IndentHead.TransportMode.Text = TRANSPORT_MODE.Text;
          }
          console.log('transporter mode ', oGbThis.oDataEntity.IndentHead?.TransportMode.Code, oGbThis.oDataEntity.IndentHead.TransportMode.Text);
          break;
  
        case 'LR_PAYMENT_TYPES':
          const LR_PAYMENT_TYPES = oGbThis.oAppDataLists.LR_PAYMENT_TYPES.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead?.PaymentType.Code
          );
          if (LR_PAYMENT_TYPES) {
            oGbThis.oDataEntity.IndentHead.PaymentType.Text = LR_PAYMENT_TYPES.Text;
          }
          console.log('Billing Type ', oGbThis.oDataEntity.IndentHead?.PaymentType.Code, oGbThis.oDataEntity.IndentHead.PaymentType.Text);
          break;
        case 'VEHICLE_TYPES':
          const VEHICLE_TYPES = oGbThis.oAppDataLists.VEHICLE_TYPES.find(
            (option: any) => option.Code === oGbThis.oDataEntity.IndentHead?.VehicleType.Code
          );
          if (VEHICLE_TYPES) {
            oGbThis.oDataEntity.IndentHead.VehicleType.Text = VEHICLE_TYPES.Text;
          }
          console.log('Billing Type ', oGbThis.oDataEntity.IndentHead?.VehicleType.Code, oGbThis.oDataEntity.IndentHead.VehicleType.Text);
          break;
  
        default:
      }
    }
    // onApplistDropchange(dp: string) {
    //   switch (dp) {
    //     case 'MOVEMENT_TYPE':
    //       if (this.oDataEntity.IndentHead?.MovementType) {
    //         // Text is already bound via ngValue
    //         if (this.oDataEntity.IndentHead.MovementType.Text === 'Inbound') {
    //           if (this.oDataEntity?.IndentHead?.BillingParty?.Code != -1) {
    //             this.oDataEntity.IndentHead.Consignee = { 
    //               Code: this.oDataEntity.IndentHead.Consignor.Code, 
    //               Text: this.oDataEntity.IndentHead.Consignor.Text 
    //             };
    //             this.oDataEntity.IndentHead.DeliveryAddress = { 
    //               Code: this.oDataEntity.IndentHead.CollectionAddress.Code, 
    //               Text: this.oDataEntity.IndentHead.CollectionAddress.Text 
    //             };
    //             this.oDataEntity.IndentHead.ToBranch = { 
    //               Code: this.oDataEntity.IndentHead.FromBranch.Code, 
    //               Text: this.oDataEntity.IndentHead.FromBranch.Text 
    //             };
    //             this.oDataEntity.IndentHead.DeliveryArea = { 
    //               Code: this.oDataEntity.IndentHead.CollectionArea.Code, 
    //               Text: this.oDataEntity.IndentHead.CollectionArea.Text 
    //             };
    
    //             this.oDataEntity.IndentHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
    //             this.oDataEntity.IndentHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
    //             this.oDataEntity.IndentHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
    //             this.oDataEntity.IndentHead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };
    //           }
    //         } else if (this.oDataEntity.IndentHead.MovementType.Text === 'Outbound') {
    //           if (this.oDataEntity?.IndentHead?.BillingParty?.Code != -1) {
    //             this.oDataEntity.IndentHead.Consignor = { 
    //               Code: this.oDataEntity.IndentHead.Consignee.Code, 
    //               Text: this.oDataEntity.IndentHead.Consignee.Text 
    //             };
    //             this.oDataEntity.IndentHead.CollectionAddress = { 
    //               Code: this.oDataEntity.IndentHead.DeliveryAddress.Code, 
    //               Text: this.oDataEntity.IndentHead.DeliveryAddress.Text 
    //             };
    //             this.oDataEntity.IndentHead.FromBranch = { 
    //               Code: this.oDataEntity.IndentHead.ToBranch.Code, 
    //               Text: this.oDataEntity.IndentHead.ToBranch.Text 
    //             };
    //             this.oDataEntity.IndentHead.CollectionArea = { 
    //               Code: this.oDataEntity.IndentHead.DeliveryArea.Code, 
    //               Text: this.oDataEntity.IndentHead.DeliveryArea.Text 
    //             };
    
    //             this.oDataEntity.IndentHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
    //             this.oDataEntity.IndentHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
    //             this.oDataEntity.IndentHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
    //             this.oDataEntity.IndentHead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
    //           }
    //         } else if (this.oDataEntity.IndentHead.MovementType.Text === 'Supplier to Supplier') {
    //           this.oDataEntity.IndentHead.Consignor = { ...EMPTY_OBJECTREF_DATA };
    //           this.oDataEntity.IndentHead.Consignee = { ...EMPTY_OBJECTREF_DATA };
    //           this.oDataEntity.IndentHead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
    //           this.oDataEntity.IndentHead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
    //           this.oDataEntity.IndentHead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
    //           this.oDataEntity.IndentHead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
    //         }
    //       }
    //       break;
    
    //     case 'PACKAGING_TYPES':
    //       // Already bound, no need for .find()
    //       console.log('Packaging Type', this.oIndentDetailEmptyRecord.PackingType);
    //       break;
    
    //     case 'LR_TYPES':
    //       console.log('Service Type', this.oDataEntity.IndentHead?.LrType);
    //       break;
    
    //     case 'TARRIF_TYPE':
    //       console.log('Tariff Type', this.oDataEntity.IndentHead?.TarrifType);
    //       break;
    
    //     case 'INDENT_MODE':
    //       console.log('Indent Mode', this.oDataEntity.IndentHead?.IndentMode);
    //       break;
    
    //     case 'TRANSPORT_MODE':
    //       console.log('Transport Mode', this.oDataEntity.IndentHead?.TransportMode);
    //       break;
    
    //     case 'LR_PAYMENT_TYPES':
    //       console.log('Billing Type', this.oDataEntity.IndentHead?.PaymentType);
    //       break;
    
    //     case 'VEHICLE_TYPES':
    //       console.log('Vehicle Type', this.oDataEntity.IndentHead?.VehicleType);
    //       break;
    
    //     default:
    //       break;
    //   }
    // }
    
    onFormChangeEvent(oEvent: any) {
      let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.IndentHead);
     // oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.IndentDetails);
  
  
    }
   
  
  onCancel() {
    if (sGbEntityRowId && sGbEntityRowId.length > 0) {
      this.isEnabled = false; // Enable if condition is met
    } else {
      this.isEnabled = true;
    }
    oGbThis.isModalVisible = false;
  }
  openModal() {
    oGbThis.isModalVisible = true;
    // oGbThis.isActivityEdit = false;
    // oGbThis.isEnabled = false;
    oGbThis.oIndentDetailEmptyRecord = JSON.parse(oGbThis.sIndentDetailEmptyRecord);
    const result = oGbThis.getAppElm('Boxes', 'PACKAGING_TYPES');
    if (result) {
      oGbThis.oIndentDetailEmptyRecord.PackingType = { Code: result.Code, Text: result.Text };
    }
  }
  closeModal() {
    oGbThis.isModalVisible = false;
  }
  
  cancelopenModal() {
    oGbThis.isCancelModalVisible = true;
    
  }
  cancelcloseModal() {
    oGbThis.isCancelModalVisible = false;
  }
  async onSubmitIndentForm(status: any): Promise<void> {
    
    if (sGbEntityRowId === '-1') {
      oGbThis.oDataEntity.IndentHead.IsFromApp = 1;
      if (status === 'Accept') {
        oGbThis.oDataEntity.IndentHead.OperationalStatus.Code = 898435922;
        oGbThis.oDataEntity.IndentHead.OperationalStatus.Text = 'Accepted';
      } else if (status === 'Reject') {
        oGbThis.oDataEntity.IndentHead.OperationalStatus.Code = 898435923;
        oGbThis.oDataEntity.IndentHead.OperationalStatus.Text = 'Rejected';
      }
    }
    
  
    oGbThis.oDataEntity.IndentHead.createdBy.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
    oGbThis.oDataEntity.IndentHead.createdBy.Text = oGbThis.oLogisticSessionData.LoginUser.Text;
    oGbThis.oDataEntity.IndentHead.FromBranch = oGbThis.oLogisticSessionData.LoginBranch;
    oGbThis.oDataEntity.IndentHead.CreatedByBranch.Code = oGbThis.oLogisticSessionData.LoginBranch.Code;
    oGbThis.oDataEntity.IndentHead.CreatedForBusDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
  
    const sUserEntryIndentEntityGraph: string = JSON.stringify(oGbThis.oDataEntity);
    const oDataInPackets: any = { DataEntity: sUserEntryIndentEntityGraph };
    const sContext = 'saveEntityGraph';
  
    const invalidField = oGbThis.validateForm();
if (invalidField) {
  oGbThis.isSubmitting = false;

  const alertEl = await this.alertController.create({
    header: 'Validation Error',
    message: `Please select ${invalidField}.`,
    buttons: ['OK']
  });

  await alertEl.present();
  return;
}

  
    const alertEl = await this.alertController.create({
      header: 'Confirm Save',
      message: 'Are you sure you want to Save Entry?',
      buttons: [
        {
          text: 'Cancel',
          role: 'cancel',
          handler: () => {
            oGbThis.isSubmitting = false;
          }
        },
        {
          text: 'Yes',
          handler: () => {
            oGbThis.oRestApiService.getPostApiResponse(
              sGbComponentId,
              sContext,
              oDataInPackets,
              true,
              (oApiResponse: any) => {
                if (oApiResponse.Result < 0) {
                  console.error(oApiResponse.ErrorMsg);
                  oGbThis.oComboDialogService.openInfoDialog(
                    MsgType.Error,
                    '',
                    oApiResponse.ErrorMsg,
                    ['ok']
                  );
                } else {
                  console.log("datapass", oApiResponse);
    
                  oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
                  sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
    
                  oGbThis.oComboDialogService.openInfoDialog(
                    'Save',
                    'Save Status',
                    oApiResponse.DataOutPackets["StatusMsg"],
                    ['ok']
                  );
    
                  oGbThis.oDataEntity = {};
                  oGbThis.router.navigate(['/domain/IndentList']);
                  console.log('Data saved successfully:', oApiResponse.DataOutPackets);
                }
                oGbThis.isSubmitting = false;
              }
            );
          }
        }
      ]
    });
    
    await alertEl.present();
    
  }
  validateForm(): string | null {
    const requiredFields = [
      { textValue: oGbThis.oDataEntity?.IndentHead?.CreationDate, codeValue: null, name: 'Indent Receive Date' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.MovementType?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.MovementType?.Code, name: 'Movement Type' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.Customer?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.Customer?.Code, name: 'Customer' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.Location?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.Location?.Code, name: 'Location' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.CBusinessUnit?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.CBusinessUnit?.Code, name: 'Customer Business Units' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.Consignor?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.Consignor?.Code, name: 'Consignor' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.Consignee?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.Consignee?.Code, name: 'Consignee' },
      //{ textValue: oGbThis.oDataEntity?.IndentHead?.ToBranch?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.ToBranch?.Code, name: 'To Branch' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.FromBranch?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.FromBranch?.Code, name: 'From Branch' },
      // { textValue: oGbThis.oDataEntity?.IndentHead?.IndentMode?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.IndentMode?.Code, name: 'Indent Mode' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.TransportMode?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.TransportMode?.Code, name: 'Transport Mode' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.VehicleType?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.VehicleType?.Code, name: 'Vehicle Type' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.LrType?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.LrType?.Code, name: 'Service Type' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.TarrifType?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.TarrifType?.Code, name: 'Tariff Type' },
      //{ textValue: oGbThis.oDataEntity?.IndentHead?.CollectionAddress?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.CollectionAddress?.Code, name: 'Consignor Address' },
     // { textValue: oGbThis.oDataEntity?.IndentHead?.DeliveryAddress?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.DeliveryAddress?.Code, name: 'Consignee Address' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.CargoReadyDate, codeValue: null, name: 'Cargo Readiness Date' },
      { textValue: oGbThis.oDataEntity?.IndentHead?.ExpectedCollectionDate, codeValue: null, name: 'Expected Collection Date ' },
      //{ textValue: oGbThis.oDataEntity?.IndentHead?.PaymentType?.Text, codeValue: oGbThis.oDataEntity?.IndentHead?.PaymentType?.Code, name: 'Indent Mode' },

    ];

    // Check required fields
    for (const field of requiredFields) {
      const { textValue, codeValue, name } = field;

      // Check for empty or invalid text fields
      if (textValue === null || textValue.trim() === '') {
        return name; // Return the first invalid text field name
      }


      // Check for invalid code fields (e.g., -1 or 0)
      if (codeValue !== null && (codeValue === -1 || codeValue === 0 || codeValue === "-1")) {
        return name; // Return the first invalid code field name
      }
    }
    // Additional custom validation (e.g., special remarks length)
    // if (oGbThis.oDataEntity?.LrHead?.Remarks && oGbThis.oDataEntity.LrHead.Remarks.length > 500) {
    //   return 'Special Remarks'; // Return the field name if remarks exceed length
    // }
    // Validate LrDetails for at least one valid record
    const hasValidRecord = Array.isArray(oGbThis.oDataEntity.IndentDetails) &&
      oGbThis.oDataEntity.IndentDetails.some((record:any) => record.DataState.DBAction !== 3);

    if (!hasValidRecord) {
      return 'At least one valid record is required in the details list.'; // Return the issue with LrDetails
    }

    // If all validations pass, return null
    return null;
  }
  CancelIndent(Operation: string): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sOpr: Operation,
        sDoc: oGbThis.oDataEntity.IndentHead.RowId,
        sLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
        sRemark: oGbThis.oDataEntity.IndentHead.Cancel_Remark
      },
      oDataInPackets: any = {
        "ProcedureName": "lgt_sp_CRUD_OPERATION_CANCEL_DELETE",
        "Parms": JSON.stringify(oInputParms),
        "SendSessionData": "False"
      };

    console.log('datainpackets:', oDataInPackets);

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true,
      (oApiResponse: any) => {
        console.log('API Response:', oApiResponse);
        if (oApiResponse.Result != 1) {
          console.log('DataOutPackets:', oApiResponse.ErrorMsg);
        } else {
          const modal = document.getElementById('CancelIndent'); // Make sure this matches your modal ID
          if (modal) {
            const modalCloseButton = modal.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
            if (modalCloseButton) {
              modalCloseButton.click();
            }
          }
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', `Indent ID: ${oGbThis.oDataEntity.IndentHead.LrId} Canceled Succesfully`, ['ok'])
            .afterClosed().subscribe(() => {
             // oGbThis.getEntryPageData();
             //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
            
                oGbThis.router.navigate(['/domain/IndentList']);
            //  let sRoutePath: string = "/domain/IndentList";
            //  oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
            //    oGbThis.oRouter.navigate(
            //      [sRoutePath], {
            //      queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
            //    }
            //    );
            //  });
            });

        }
      }
    );
  }
 
  goBack() {
    this.router.navigate(['/domain/IndentList']); // navigate back to view list
  }
  ondatechangeValidation(df: string) {
    // switch (df) {
    //   case 'ExpectedCollectionDate': 
    //     const inputElement = document.getElementById('ExpectedCollectionDate') as HTMLInputElement;

    //     // Check if input is cleared
    //     if (!inputElement || !inputElement.value) {
    //       oGbThis.oDataEntity.LrHead.ExpectedCollectionDate = '';
    //       return; // Exit function if cleared
    //     }

    //     // Format the selected date
    //     const selectedDateTime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oDataEntity.LrHead.ExpectedCollectionDate);

    //     if (sGbEntityRowId === '-1') {
    //       if (selectedDateTime < oGbThis.Currentdatetime) {
    //         ManageMsgPanel.showScreenMessage(
    //           MsgType.Error,
    //           'Expected Collection Date must be (<=) to the current date and time.',
    //           'head'
    //         );
    //         // Reset invalid value
    //         oGbThis.oDataEntity.LrHead.ExpectedCollectionDate = '';
    //         if (inputElement) {
    //           inputElement.value = '';
    //         }
    //       } else {
    //         (inputElement as HTMLInputElement).blur(); 
    //         ManageMsgPanel.showScreenMessage(MsgType.Info, 'Expected Collection Date is valid', 'head');
    //       } 
    //     }
    //     break;

    //   default:
    //     break;
    // }
  }

  formatDisplayDate(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDisplayDate(dDate)
  }
  formatInputDateTime(dDate: any): string {
    return oGbThis.oRafaiOrmWrapper.formatInputDateTime(dDate)
  }
  formatDateOnly(date: any): string {
    return oGbThis.oRafaiOrmWrapper.formatDateOnly(date)

  }
  handleDateTimePaste(date: any): string {
    return oGbThis.oRafaiOrmWrapper.handleDateTimePaste(date)

  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'detail') {
      oGbThis.sUxMsgMode_detail = sMsgType;
      oGbThis.sUxMsgDetail = sMsg;
    } else if (page === 'CancelIndent') {
      oGbThis.sUxMsgMode_Cancle = sMsgType;
      oGbThis.sUxMsg_Cancle = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  }
};
