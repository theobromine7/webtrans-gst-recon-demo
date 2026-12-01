import {scanApi,scanSearch,exactScanMatch,prepareScannedDetail} from 'src/framework/scannerServices/scan-lookup';
import {PackageQuantityComponent} from 'src/framework/scannerServices/package-quantity.component';
import {inject,NgZone as ScanNgZone} from '@angular/core';
import {MatDialog as ScanMatDialog} from '@angular/material/dialog';
import {ClientConfigService} from 'src/framework/core/client-config.service';
import {ScannerService} from 'src/framework/scannerServices/scanner.service';
import {PackageScanController} from 'src/framework/scannerServices/package-scan-controller';
import {PackageScanPanelComponent} from 'src/framework/scannerServices/package-scan-panel.component';
import {larPackageRows} from 'src/framework/scannerServices/lar-package-rows';
import { AppDatePipe } from 'src/app/shared/date-time';
import { PrintMenuButtonComponent, PrintMenuOption } from 'src/app/shared/print-menu-button.component';
import { statusColorKey } from 'src/app/shared/entry-status';
import { EntryHeaderCardComponent } from 'src/app/shared/entry-header-card.component';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList, HostListener, Input, NgModule, ApplicationModule } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';




import { BrowserModule } from '@angular/platform-browser';
import { FormsModule } from '@angular/forms';
// import * as $ from 'jquery';
import { DomSanitizer } from '@angular/platform-browser';
import {OperationDialogService as AlertController} from 'src/app/shared/operation-dialog.service';
import { ToastController } from '@ionic/angular';

import { CommonModule } from '@angular/common';
import {
  IonChip,
  IonContent, IonHeader, IonTitle, IonToolbar, IonCardTitle, IonCard, IonCardHeader, IonCardContent, IonButton, IonIcon, IonButtons, IonRefresher, IonRefresherContent,
  IonBackButton, IonTextarea, IonItem, IonLabel, IonInput, IonCol, IonGrid, IonRow, IonDatetimeButton, IonDatetime, IonModal, IonList,
  IonText, IonImg, IonSelect, IonSelectOption, ModalController, IonTab, IonTabButton, IonTabs, IonTabBar, IonSegmentButton, IonSegment,
  IonMenuButton, IonFooter
} from '@ionic/angular';

import { addIcons } from 'ionicons';
import {
  arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, personCircleOutline,
  pieChartOutline, qrCodeOutline, wallet, receiptOutline, searchOutline, addCircleOutline, downloadOutline, calendar, heart, add, attach, trashOutline,
  cloudUploadOutline, addOutline, call, settings,
  closeCircle, printOutline, saveOutline, imageOutline
} from 'ionicons/icons';
import { ControlType, EnableDisableEntry, LogisticSessionData, ObjectReference } from 'src/framework/core/core-models';
import { UtilityService } from 'src/framework/core/utility.service';
import { SearchDataMode, SearchDataSpec } from 'src/framework/dialogs/combo-dialog-model';
import { RestApiService } from 'src/services/api.service';
import { RafaiOrmWrapper } from 'src/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { LookupService } from 'src/framework/core/lookup.service';
import { LookupFieldComponent, LookupItem } from 'src/app/shared/lookup-field.component';
import { EntryActionBarComponent } from 'src/app/shared/entry-action-bar.component';

let sGbComponentId = 'LGT_LAR';   // Lar Entry and View list both
let sGbMediaComponentId = 'LGT_MEDIA';   // Lar Entry Media
let sGbPODComponentId = 'LGT_POD';   // Lar Entry POD
let sGbMediaURL: string = 'http://localhost:5164';   // Lar Entry Media URL
let sGbPODURL: string = 'http://localhost:5164';   // Lar Entry POD URL
let sGbImageSize: number = 0   // Lar Entry Media Size
let sGbClientCode: string = '';   // Lar Entry POD URL
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let sGbGDMId: string = '';

let ManageLarGcDataActions: any = {};
let ManageLarSummary: any = {};
let ManageLarClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageMsgPanel: any = {};
let oGbLarEnableDisableDataMatrix: any = {};
let ManagelarTypeState: any = {};
let ManageControllingBranchFilter: any = {};

const EMPTY_OBJECTREF_DATA: ObjectReference = { "Code": "-1", "Text": "" };

@Component({
  selector: 'app-larentrypage',
  templateUrl: './larentrypage.page.html',
  styleUrls: ['./larentrypage.page.scss'],
  standalone: true,
  imports: [PackageQuantityComponent,PackageScanPanelComponent,AppDatePipe, PrintMenuButtonComponent, EntryHeaderCardComponent, EntryActionBarComponent, IonFooter, IonMenuButton, IonSegment, IonSegmentButton, IonList, RouterModule, IonRow, IonCol, IonInput, IonLabel, IonItem, IonBackButton, IonButtons, IonIcon, IonRefresher, IonRefresherContent
    , IonButton, IonContent, IonHeader, IonChip, IonTitle, IonDatetimeButton, IonDatetime, IonModal, IonToolbar, IonSelect, IonSelectOption, CommonModule,
    FormsModule, LookupFieldComponent],
})
export class LARentrypagePage implements OnInit {
 isCardView=true;
 private pageLoadSequence=0;
 private gdmLoadSequence=0;
 private routeSubscription?: {unsubscribe():void};
 private scanScanner=inject(ScannerService);private scanDialog=inject(ScanMatDialog);private scanZone=inject(ScanNgZone);private scanConfig=inject(ClientConfigService);
 scan=new PackageScanController({saveConfirmation:'api',module:'LAR',head:'larhead',details:'lardetails',serviceUrl:()=>this.scanConfig.apiUrl,
 entity:()=>this.oLARDataEntity,setEntity:entity=>this.oLARDataEntity=entity,
 context:()=>({variables:this.oAppVariables,lists:this.oAppDataLists,empty:this.oLARDetailEmptyRecord,scanEmpty:this.packageDetailTemplate,extra:this.oLARExtraEmptyRecord,entityEmpty:this.oLARDataEntityEmpty,cases:this.oDropdownCaseList,post:this.IsPostDone}),setContext:c=>{this.oAppVariables=c?.variables||{};this.oAppDataLists=c?.lists||{};this.oLARDetailEmptyRecord=c?.empty||{};this.packageDetailTemplate=c?.scanEmpty||c?.empty;this.oLARExtraEmptyRecord=c?.extra||{};this.oLARDataEntityEmpty=c?.entityEmpty||{};this.oDropdownCaseList=c?.cases||[];this.IsPostDone=c?.post||0;},
 session:()=>this.oLogisticSessionData,newDraftToken:()=>this.oActivatedRoute.snapshot.queryParamMap.get('ScanDraftId') || (sGbGDMId ? 'park-gdm-'+sGbGDMId : null),record:()=>sGbEntityRowId||'-1',setRecord:id=>sGbEntityRowId=id,editable:()=>this.IsPostDone!=1,
 quantityValidationEnabled:()=>String(this.oAppVariables?.['LGT_IS_SCANN_VALIDATION_LAR']??'1').trim()==='1',
 scanRows:larPackageRows,
 lookup:lr=>this.lookupPackageCn(lr),mark:row=>{for(const item of row._scanItems||[row])this.oRafaiOrmWrapper.markDataRecordAsUpdated(item);},reload:()=>this.getLarEntryPageData()
 },this.scanScanner,this.scanDialog,this.scanZone);

 private async lookupPackageCn(lr:string):Promise<any[]>{
  const gdm=this.oLARDataEntity?.larhead?.Lar_gdm2gdm;
  if(!(Number(gdm?.Code)>0))throw new Error('Select a GDM before scanning its LRs.');
  const packets=await scanApi(this.oRestApiService,sGbComponentId,'GetGDMData',{GDMID:String(gdm.Code)});
  const rows=(JSON.parse(packets.GDMData)||[]).filter((row:any)=>String(row.lr_id).trim().toLowerCase()===lr.toLowerCase());
  if(!rows.length)throw new Error('LR is not eligible for the selected GDM.');
  return rows.map((oSelectedLr:any)=>{
        let oNewLARDetailEmptyRecord: any = JSON.parse(JSON.stringify(this.packageDetailTemplate||this.oLARDetailEmptyRecord));

        oNewLARDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewLARDetailEmptyRecord.qty_disp = oSelectedLr.item_qty;



        oNewLARDetailEmptyRecord.CreateDate = (new Date()).toISOString().substring(0, 10);

        oNewLARDetailEmptyRecord.lar_details2gdm_head = this.oLARDataEntity.larhead.Lar_gdm2gdm.Code;
        oNewLARDetailEmptyRecord.lar_details2gdm_details = oSelectedLr.GDMDt_rowId;
        oNewLARDetailEmptyRecord.upload_path = (Date.now() + ((Math.random() * 100000).toFixed())).toString();
        //oNewLARDetailEmptyRecord.rpkupload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
        oNewLARDetailEmptyRecord.LRNO = oSelectedLr.lr_id;
        oNewLARDetailEmptyRecord.LrConsinee_Route = oSelectedLr.consinee_route;
        oNewLARDetailEmptyRecord.LrConsinee = oSelectedLr.consinee;
        oNewLARDetailEmptyRecord.GDMNO = this.oLARDataEntity.larhead.Lar_gdm2gdm.Text;
        oNewLARDetailEmptyRecord.InvoiceNo = oSelectedLr.invoice_no;
        oNewLARDetailEmptyRecord.PackageType.Code = oSelectedLr.PackageType.Code;
        oNewLARDetailEmptyRecord.PackageType.Text = oSelectedLr.PackageType.Text;
        oNewLARDetailEmptyRecord.Item.Code = oSelectedLr.Item.Code;
        oNewLARDetailEmptyRecord.Item.Text = oSelectedLr.Item.Text;
        var Case = this.oDropdownCaseList.find((x: any) => x.RefText === 'Open')
        oNewLARDetailEmptyRecord.lar_item_status2app_elm.Code = Case.Code;
        oNewLARDetailEmptyRecord.lar_item_status2app_elm.Text = Case.Text;
        let oGodownDelivery: any = this.oAppDataLists.DELIVERY_TYPE.find((x: any) => x.RefText === 'GODOWN_DELIVERY');
        oNewLARDetailEmptyRecord.lar_details_del_type2app_elm.Code = oGodownDelivery.Code;
        oNewLARDetailEmptyRecord.lar_details_del_type2app_elm.Text = oGodownDelivery.Text;
        oNewLARDetailEmptyRecord.good_qty_rec = oSelectedLr.item_qty;
        oNewLARDetailEmptyRecord.bad_qty_rec = 0;
        oNewLARDetailEmptyRecord.ShortQuantity = 0;
        oNewLARDetailEmptyRecord.IsImageUpload = 0;
        oNewLARDetailEmptyRecord.Remark = '';
        oNewLARDetailEmptyRecord.IsPodUpload = oSelectedLr.is_pod_upload;
        
   return prepareScannedDetail(oNewLARDetailEmptyRecord);
  });
 }
 ionViewWillLeave(){this.scan.leave();}
 ionViewDidEnter(){if(!this.scan.ready&&this.scan.key&&this.scan.restore())this.lPageDataLoaded=Promise.resolve(true);}
 ngOnDestroy(){this.routeSubscription?.unsubscribe();this.pageLoadSequence++;this.gdmLoadSequence++;this.scan.leave();}

  /** One print type: the top-right printer icon prints it directly. */
  readonly printOptions: PrintMenuOption[] = [
    { label: 'LAR print', icon: 'document-text-outline', tone: 'blue', action: () => this.openPrintUrl(this.oLARDataEntity?.larhead?.LarPrintUrl) },
  ];
  /** Status pill colour, from the status text (shared rule). */
  readonly statusColor = statusColorKey;
  constructor(

    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    private alertController: AlertController,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private domSanitizer: DomSanitizer,
    private toastController: ToastController,
    private oLookupService: LookupService
  ) {
    addIcons({ printOutline, saveOutline, closeCircle, documentTextOutline, calendarOutline, cloudUploadOutline, imageOutline });
  }

  @ViewChildren('Loader,Supervisor,GDMNo,Godown,Item,Pkgtype', { read: ElementRef }) aComboDlgControls?: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement?: QueryList<ElementRef>;
  @ViewChild('ImageLarShort') ImageLarShort?: ElementRef;
  @ViewChild('ImageLarDamage') ImageLarDamage?: ElementRef;
  @ViewChild('ImageLarRepacking') ImageLarRepacking?: ElementRef;
  @ViewChild('ImageExtraShort') ImageExtraShort?: ElementRef;
  @ViewChild('ImageExtraDamage') ImageExtraDamage?: ElementRef;
  @ViewChild('ImageExtraRepacking') ImageExtraRepacking?: ElementRef;
  @ViewChild('ImagePodLar') ImagePodLar?: ElementRef;
  onPaste(event: ClipboardEvent) {
    const input = event.target as HTMLInputElement;
    const clipboardData = event.clipboardData?.getData('text');
    if (!input || !clipboardData) return;

    const isDateInput = input.type === 'date';
    const isDatetimeInput = input.type === 'datetime-local';
    if (!isDateInput && !isDatetimeInput) return;

    const rawText = clipboardData.trim();
    const parsedDate = this.oRafaiOrmWrapper.parseDateString(rawText);
    if (!parsedDate) return;

    // Use shared formatter
    let formattedValue = '';
    if (isDateInput) {
      formattedValue = parsedDate.toISOString().slice(0, 10); // YYYY-MM-DD
    } else if (isDatetimeInput) {
      formattedValue = this.oRafaiOrmWrapper.formatDateForDatetimeLocal(parsedDate); // ✅ USE IT HERE
    }

    event.preventDefault();
    input.value = formattedValue;
    input.dispatchEvent(new Event('input', { bubbles: true }));
  }

  isLoading = false;

  private readonly baseGdmSearch = this.oLookupService.fromComboConfig(
    'SelectGDMForLAR',
    () => ({ sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 })
  );

  readonly searchGdm = async (term: string): Promise<LookupItem[]> => {
    const rows = await this.baseGdmSearch(term);
    const details = this.oRafaiOrmWrapper.getNonDeletedDataRecords(this.oLARDataEntity?.lardetails || []);
    const used = new Set(details.map((detail: any) => detail.lar_details2gdm_head).filter((id: any) => id != null && id > 0));
    return rows.filter((row) => !used.has(row.Code));
  };

  currentIndex1 = 0;
  Extrashortslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];

  preloadImages1() {
    this.Extrashortslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('Extrashortslides: ', this.Extrashortslides)
  }
  setCurrentSlideIndex1(index: any) {
    this.currentIndex1 = index;
  }
  isCurrentSlideIndex1(index: any) {
    return this.currentIndex1 === index;
  }
  prevSlide1() {
    this.currentIndex1 = (this.currentIndex1 < this.Extrashortslides.length - 1) ? ++this.currentIndex1 : 0;
  }
  nextSlide1() {
    this.currentIndex1 = (this.currentIndex1 > 0) ? --this.currentIndex1 : this.Extrashortslides.length - 1;
  }

  currentIndex2 = 0;
  Extradamageslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];
  preloadImages2() {
    this.Extradamageslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('Extradamageslides: ', this.Extradamageslides)
  }
  setCurrentSlideIndex2(index: any) {
    this.currentIndex2 = index;
  }
  isCurrentSlideIndex2(index: any) {
    return this.currentIndex2 === index;
  }
  prevSlide2() {
    this.currentIndex2 = (this.currentIndex2 < this.Extradamageslides.length - 1) ? ++this.currentIndex2 : 0;
  }
  nextSlide2() {
    this.currentIndex2 = (this.currentIndex2 > 0) ? --this.currentIndex2 : this.Extradamageslides.length - 1;
  }
  async showMessage(type: string, msg: string) {

    const toast = await this.toastController.create({
      message: msg,
      duration: 3000,
      color: type === 'error' ? 'danger' : 'primary',
      position: 'top'
    });

    await toast.present();
  }

  currentIndex3 = 0;
  Extrarepackingslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];
  preloadImages3() {
    this.Extrarepackingslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('Extrarepackingslides: ', this.Extrarepackingslides)
  }
  setCurrentSlideIndex3(index: any) {
    this.currentIndex3 = index;
  }
  isCurrentSlideIndex3(index: any) {
    return this.currentIndex3 === index;
  }
  prevSlide3() {
    this.currentIndex3 = (this.currentIndex3 < this.Extrarepackingslides.length - 1) ? ++this.currentIndex3 : 0;
  }
  nextSlide3() {
    this.currentIndex3 = (this.currentIndex3 > 0) ? --this.currentIndex3 : this.Extrarepackingslides.length - 1;
  }

  currentIndex4 = 0;

  Larshortslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];

  preloadImages4() {

    this.Larshortslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('Larshortslides: ', this.Larshortslides)
  }
  setCurrentSlideIndex4(index: any) {
    this.currentIndex4 = index;
  }
  isCurrentSlideIndex4(index: any) {
    return this.currentIndex4 === index;
  }
  prevSlide4() {
    this.currentIndex4 = (this.currentIndex4 < this.Larshortslides.length - 1) ? ++this.currentIndex4 : 0;
  }
  nextSlide4() {
    this.currentIndex4 = (this.currentIndex4 > 0) ? --this.currentIndex4 : this.Larshortslides.length - 1;
  }

  currentIndex5 = 0;
  Lardamageslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];
  preloadImages5() {
    this.Lardamageslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('Lardamageslides: ', this.Lardamageslides)
  }
  setCurrentSlideIndex5(index: any) {
    this.currentIndex5 = index;
  }
  isCurrentSlideIndex5(index: any) {
    return this.currentIndex5 === index;
  }
  prevSlide5() {
    this.currentIndex5 = (this.currentIndex5 < this.Lardamageslides.length - 1) ? ++this.currentIndex5 : 0;
  }
  nextSlide5() {
    this.currentIndex5 = (this.currentIndex5 > 0) ? --this.currentIndex5 : this.Lardamageslides.length - 1;
  }

  currentIndex6 = 0;
  Larrepackingslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];
  preloadImages6() {
    this.Larrepackingslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('Larrepackingslides: ', this.Larrepackingslides)
  }
  setCurrentSlideIndex6(index: any) {
    this.currentIndex6 = index;
  }
  isCurrentSlideIndex6(index: any) {
    return this.currentIndex6 === index;
  }
  prevSlide6() {
    this.currentIndex6 = (this.currentIndex6 < this.Larrepackingslides.length - 1) ? ++this.currentIndex6 : 0;
  }
  nextSlide6() {
    this.currentIndex6 = (this.currentIndex6 > 0) ? --this.currentIndex6 : this.Larrepackingslides.length - 1;
  }

  currentIndex7 = 0;
  PodLarslides: { image: string }[] = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];
  preloadImages7() {
    this.PodLarslides.forEach(slide => {
      (new Image()).src = slide.image;
    });
    console.log('PodLarslides: ', this.PodLarslides)
  }
  setCurrentSlideIndex7(index: any) {
    this.currentIndex6 = index;
  }
  isCurrentSlideIndex7(index: any) {
    return this.currentIndex6 === index;
  }
  prevSlide7() {
    this.currentIndex6 = (this.currentIndex6 < this.PodLarslides.length - 1) ? ++this.currentIndex6 : 0;
  }
  nextSlide7() {
    this.currentIndex6 = (this.currentIndex6 > 0) ? --this.currentIndex6 : this.PodLarslides.length - 1;
  }

  sticky: boolean = false;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  // lPageDataLoaded:any= Promise<boolean>;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(false);
  //lComboSetupDone: boolean = false;
  nComboSetupStage: number = 0;
  // oLogisticSessionData: LogisticSessionData	= JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));
  oLogisticSessionData: LogisticSessionData =
    JSON.parse(this.oLocalStorageService.getData('LegacySessionData') || '{}');

  /* Each page will have these data sets by sure just change 'oLARDataEntity' to 'o<componentid>DataEntity' */
  oLARDataEntity: any = {};
  oLARDataEntityEmpty: any = {};
  private packageDetailTemplate:any;
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oLARDetailEmptyRecord: any = {};
  oLARExtraEmptyRecord: any = {};
  oLARUploadImageEmptyRecord: any = {};
  oLARImagesListEmptyRecord: any = {};
  oLARListUploadImageEmptyRecord: any = {};
  oLARListUploadImageRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  lIsLarTypeDisabled: boolean = false;
  ISShow: boolean = true;
  ISPartyDisable: boolean = false;
  ISDisable: boolean = true;
  oReceiver: string = "";
  IsSaveClick: boolean = false;
  oTotal: number = 0;
  oGDMData: any = {};
  isCancelModalVisible: boolean = false;
  oELRNO: string = '';
  oEInvoice: string = '';
  oERemark: string = '';
  oEItemCode: string = '';
  oEItemText: string = '';
  oEPkgTypeCode: string = '';
  oEPkgTypeText: string = '';
  oERQty: number = 0;
  oEDQty: number = 0;
  IsPostDone: number = 0;
  IsLAROKDone: number = 0;
  ISVarFinal: boolean = false;
  ISLAROK: boolean = false;
  ocreate_date: string = '';
  oFolderId: string = '';
  isEnabled: boolean = false;
  oPODLR: string = '';
  filteredLoader: ObjectReference[] = [];
  filteredGDMNo: ObjectReference[] = [];
  filteredLocations: ObjectReference[] = [];
  filteredBusinessUnits: ObjectReference[] = [];
  filteredConsignors: ObjectReference[] = [];
  filteredConsignees: ObjectReference[] = [];
  filteredVehicle: ObjectReference[] = [];
  filteredItemDescriptions: any[] = [];
  filteredFromLocation: ObjectReference[] = [];
  filteredToLocation: ObjectReference[] = [];
  filteredToBranch: ObjectReference[] = [];
  filteredVehicleType: ObjectReference[] = [];
  filteredItemType: ObjectReference[] = [];
  larSearchModel: any = { Code: '', Text: '' };
  isModalVisible: boolean = false;
  aLhsNoToLink: ObjectReference[] = [{ "Code": "-1", "Text": "Lhs No Not Found" }];


  //Larshortslides:any =[];
  url1 = [];
  oDropdownCaseList: any = {};
  IsSaveClicked: boolean = false;
  onSelectExtraShort(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oLARListUploadImageEmptyRecord.length = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url1.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // };

          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "ExtraShort";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName = "LAR";

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url1.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url1 = [];
      }
      //event.target.value=null;
    }
  }

  UploadIamgeExtraShort() {

    // console.log(this.ImageExtraShort.nativeElement.files);
    // this.ImageExtraShort.nativeElement.value = "";
    // this.url1=[];
    // console.log(this.ImageExtraShort.nativeElement.files);


    // console.log(this.ImageExtraShort.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImageExtraShort.nativeElement.value = "";
      oGbThis.url1 = [];
      oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(), 'Extra');
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetUploadImageData('ExtraShort', oGbThis.oFolderId.toString());


    });
  }

  url2 = [];
  onSelectExtraDamage(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oLARListUploadImageEmptyRecord.length = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url2.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // };
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "ExtraDamage";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName = "LAR";

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url2.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url2 = [];
      }
      //event.target.value=null;
    }
  }

  UploadIamgeExtraDamage() {
    // console.log(this.ImageExtraDamage.nativeElement.files);
    // this.ImageExtraDamage.nativeElement.value = "";
    // this.url2=[];
    // console.log(this.ImageExtraDamage.nativeElement.files);

    // console.log(this.ImageExtraDamage.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImageExtraDamage.nativeElement.value = "";
      oGbThis.url2 = [];
      oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(), 'Extra');
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetUploadImageData('ExtraDamage', oGbThis.oFolderId.toString());


    });
  }

  url3 = [];
  onSelectExtraRepacking(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oLARListUploadImageEmptyRecord.length = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url3.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // };
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "ExtraRepacking";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName = "LAR";

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url3.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url3 = [];
      }
      //event.target.value=null;
    }
  }

  UploadIamgeExtraRepacking() {
    // console.log(this.ImageExtraRepacking.nativeElement.files);
    // this.ImageExtraRepacking.nativeElement.value = "";
    // this.url3=[];
    // console.log(this.ImageExtraRepacking.nativeElement.files);

    // console.log(this.ImageExtraRepacking.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImageExtraRepacking.nativeElement.value = "";
      oGbThis.url3 = [];
      oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(), 'Extra');
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetUploadImageData('ExtraRepacking', oGbThis.oFolderId.toString());


    });
  }

  url4 = [];
  onSelectLarShort(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oLARListUploadImageEmptyRecord.length = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "Short";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName = "LAR";

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url4.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }


      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url4 = [];
      }
      //event.target.value=null;
    }
  }

  UploadIamgeLarShort() {
    // console.log(this.ImageLarShort.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImageLarShort.nativeElement.value = "";
      oGbThis.url4 = [];
      oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(), 'Image');
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetUploadImageData('Short', oGbThis.oFolderId.toString());


    });


  }



  url5 = [];
  onSelectLarDamage(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {

        oGbThis.oLARListUploadImageEmptyRecord.length = 0;

        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "Damage";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName = "LAR";

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url4.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url4 = [];
      }
      //event.target.value=null;
    }
  }

  UploadIamgeLarDamage() {
    // console.log(this.ImageLarDamage.nativeElement.files);

    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImageLarDamage.nativeElement.value = "";
      oGbThis.url5 = [];
      oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(), 'Image');
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetUploadImageData('Damage', oGbThis.oFolderId.toString());


    });
  }

  url6 = [];
  onSelectLarRepacking(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oLARListUploadImageEmptyRecord.length = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url6.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // };

          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "Repacking";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName = "LAR";

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url6.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        this.url6 = [];
      }
      //event.target.value=null;
    }
  }
  openPrintUrl(url: string | null | undefined): void {
    if (url) {
      window.open(url, '_blank');
    } else {
      console.warn('Print URL is not available.');
    }
  }

  UploadIamgeLarRepacking() {
    // console.log(this.ImageLarRepacking.nativeElement.files);
    // this.ImageLarRepacking.nativeElement.value = "";
    // this.url6=[];
    // console.log(this.ImageLarRepacking.nativeElement.files);
    // console.log(this.ImageLarRepacking.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImageLarRepacking.nativeElement.value = "";
      oGbThis.url4 = [];
      oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(), 'Image');
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetUploadImageData('Repacking', oGbThis.oFolderId.toString());


    });
  }

  url7 = [];
  onSelectPodLar(event: any) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile: boolean = false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile = true;
          break;
        }
      }
      if (!isbigFile) {
        oGbThis.oLARListUploadImageEmptyRecord.length = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();
          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url7.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // };
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title = fileName;
            oNewLARUploadImageEmptyRecord.ImageData = event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType = "POD";
            oNewLARUploadImageEmptyRecord.FolderID = oGbThis.oPODLR;
            oNewLARUploadImageEmptyRecord.RootFolderName = sGbClientCode;

            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url7.push(oNewLARUploadImageEmptyRecord);

          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else {
        alert('image size is greater than 500KB');
        event.target.value = null;
        oGbThis.url7 = [];
      }
      //event.target.value=null;
    }
  }

  UploadImagePodLar() {
    // console.log(oGbThis.ImagePodLar.nativeElement.files);
    // oGbThis.ImagePodLar.nativeElement.value = "";
    // this.url7=[];
    // console.log(oGbThis.ImagePodLar.nativeElement.files);

    console.log(oGbThis.ImagePodLar.nativeElement.files);

    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbPODURL, sGbPODComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oLARListUploadImageEmptyRecord = oGbThis.oLARListUploadImageRecord;
      oGbThis.ImagePodLar.nativeElement.value = "";
      oGbThis.url7 = [];
      oGbThis.MarkAsPODUploaded();
      //console.log(this.ImageLarShort.nativeElement.files);
      oGbThis.GetPODUploadImageData('POD', oGbThis.oPODLR.toString());


    });
  }

  MarkAsImageUploaded(type: any) {
    if (type == 'Extra') {
      let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.larextradetails);
      aoLArDataEntity.forEach(element => {

        if (element.upload_path.toString() == oGbThis.oFolderId.toString()) {
          if (element.IsImageUpload != 1) {
            element.IsImageUpload = 1;
          }
        }
      });
    }
    else {
      let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
      aoLArDataEntity.forEach(element => {

        if (element.upload_path.toString() == oGbThis.oFolderId.toString()) {
          if (parseInt(element.IsImageUpload) != 1) {
            element.IsImageUpload = 1;
          }
        }
      });
    }
  }

  MarkAsPODUploaded() {

    let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
    aoLArDataEntity.forEach(element => {

      if (element.LRNO.toString() == oGbThis.oPODLR.toString()) {
        if (parseInt(element.IsPodUpload) != 1) {
          element.IsPodUpload = 1;
        }
      }
    });

  }

  // openImage(Base64Data:any) {

  //   const newTab = window.open();
  //  // newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${Base64Data.toString().replace('SafeValue must use [property]=binding: ','').replace(' (see https://g.co/ng/security#xss)','')}"></iframe>`;
  //  newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
  // }
  openImage(Base64Data: any) {

    const newTab = window.open();

    if (newTab) {
      newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
    }
  }

  // openImagePDF(Base64Data:any,fname:any) {
  //       let ext= oGbThis.getFileExtension(fname);

  //   const newTab = window.open();
  //   if(ext.toLowerCase()=='pdf')
  //   {
  //   newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${Base64Data.toString().replace('SafeValue must use [property]=binding: ','').replace(' (see https://g.co/ng/security#xss)','')}"></iframe>`;
  //   }
  //   else{
  //     newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
  //   }
  // }
  openImagePDF(Base64Data: any, fname: any) {
    let ext = oGbThis.getFileExtension(fname);

    const newTab = window.open();

    if (!newTab) {
      console.error('Unable to open new tab');
      return;
    }

    if (ext.toLowerCase() == 'pdf') {
      newTab.document.body.innerHTML =
        `<iframe height="800px" width="100%" src="${Base64Data.toString()
          .replace('SafeValue must use [property]=binding: ', '')
          .replace(' (see https://g.co/ng/security#xss)', '')
        }"></iframe>`;
    } else {
      newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
    }
  }
  DisplayImagePDF(Base64Data: any, fname: any) {
    let ext = oGbThis.getFileExtension(fname);


    if (ext.toLowerCase() == 'pdf') {

      return "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/4gHYSUNDX1BST0ZJTEUAAQEAAAHIAAAAAAQwAABtbnRyUkdCIFhZWiAH4AABAAEAAAAAAABhY3NwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAA9tYAAQAAAADTLQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlkZXNjAAAA8AAAACRyWFlaAAABFAAAABRnWFlaAAABKAAAABRiWFlaAAABPAAAABR3dHB0AAABUAAAABRyVFJDAAABZAAAAChnVFJDAAABZAAAAChiVFJDAAABZAAAAChjcHJ0AAABjAAAADxtbHVjAAAAAAAAAAEAAAAMZW5VUwAAAAgAAAAcAHMAUgBHAEJYWVogAAAAAAAAb6IAADj1AAADkFhZWiAAAAAAAABimQAAt4UAABjaWFlaIAAAAAAAACSgAAAPhAAAts9YWVogAAAAAAAA9tYAAQAAAADTLXBhcmEAAAAAAAQAAAACZmYAAPKnAAANWQAAE9AAAApbAAAAAAAAAABtbHVjAAAAAAAAAAEAAAAMZW5VUwAAACAAAAAcAEcAbwBvAGcAbABlACAASQBuAGMALgAgADIAMAAxADb/2wBDABALDA4MChAODQ4SERATGCgaGBYWGDEjJR0oOjM9PDkzODdASFxOQERXRTc4UG1RV19iZ2hnPk1xeXBkeFxlZ2P/2wBDARESEhgVGC8aGi9jQjhCY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2P/wAARCACxASwDASIAAhEBAxEB/8QAGwABAAIDAQEAAAAAAAAAAAAAAAQGAgMFAQf/xAA/EAEAAQMCAAkICAUEAwAAAAAAAQIDBAURBhITITFRU5HBFDJBRHODkrEiNDVDUmFxgRUjQlShM2LC8HLR4f/EABoBAQADAQEBAAAAAAAAAAAAAAABAgMEBQb/xAAnEQEAAgEDAwQBBQAAAAAAAAAAAQIRAxIhBDEyE0FRcaEUM2GB4f/aAAwDAQACEQMRAD8A+gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIeRFVzKiiLlyiOJv8ARnbfnTEav677vxBqmxMes3/jYzan+6vfGrfCeZ/ie3Vbj5y4tTKdTE4w9DS6L1KRbd3/AIX2bdX91e+NjNNUes3vjUjBxJzs61jcficpO3G2325k+/wejj12sTOs5F+3EzVa24tXN1dJF5n2Vt0laTib/hZpiuPWbvxsZm5HrN341UwtFs5OneWZGdRjUcpNvaqjfn/XdE1LSL+n02666rdyzd8y5bnemU75+Efpa527ufpd7d69br40Xarm3TTVVvvDpWL1u/bi5bqiYn/CjZPBvCxbvJZGs2rVe2/Fqtc/zV27RTTcqppq40RMxFXWTfHeEV6WL+Nvw+vD47NMPoHAX7Bn21XyhNbZU1en9OM5WMBdzAAAAAAAAAAAAAAAAAAAAAAAACNV9e6Pu/FJRp+v+78QVThP9q+7j5y40uzwn5tW93Hzlxqpjrhy38pfQdN+zVN0D7bxf/KflLqVXtN0zVsnNnKru5MTVtZpomNpnrnocTTsujCz7WRXHGptzvMRPPPM0Z+RTk5l6/TzRcqmqImehMTiFNTS36nPbDo3OfgdTPXmf8ZZUTXVwLq5TfanK2t79XN0fvu14WqYFvSvIc3GrvUxcm5HFr4vPtsjanq/ltu1j2rVGPi2fMt0zvz9cytmGW20zjHvl0+FVGnTqlc5F3JpvcnG0UURNPRzc+6qy6Wu6jb1PUJybdM0UzTFO1U8/M5kzHXCJnMr6VdtIiXkr7wE+wZ9tV8oUGao64WngbqEYuPNuqvmqrn6E+n9PzWp3c3V+C8jGium5RFdE70z0SybPNAAAAAAAAAAAAAAAAAAAAAAAAEefr3u/FIR/X/d+IImfo2Nn3uVuxPG223hFngvhenjd7uCMQvGpeOIlwZ4LYP+7vacrg7p2NjXL9cTxbdM1TzrHsg61am7o+XRHTNqZ8UTELVvabREzKqYGnWL+JYzL2NFOPeu8n9GZ3o3naKp/LfmdieCmB+Ge9nwZrs3eDdm3d2mmKptzE+mZq3j5w7mxWIwvrXmLzEe0q9PBTT/AMM97GeCen/gnvWKYYzCcQx32+Vdngnp/wCCe9PwtMx8HHmzaojiVTvMTz7ujMMZgwibTPeXmmxFNq5THRFyYj/CYiYHmXfaz4JaUAAAAAAAAAAAAAAAAAAAAAAAACP697vxSEf173fiDeAAwvW6b1mu1V5tdM0z+ks3kzERMzO0R0yCj8HL12NQx9LrpmIs5FdyqNuiYpmPmu+yhYWrWrPCu5mUURRjX7k0TO3on+rviJlfumN46FKdnZ1kTuiZjvDF5sy2F3GwmGMw2bPJgGrB8297WfBKRcLove1nwSgAAAAAAAAAAAAAAAAAAAAAAAAEf173fikI/r3u/EEgAHjicK9Q8j0ubVuf52T9CmI6dvTP/et25naN5VPCpnX+EtzMqjfExOajfomfR/7Vt8N9CsZ327Q3VcGor4NW8XaIy6f5sVf7p6af025v2beDGr1XqP4dmRNGXY+jHG6aojxh1srU8HEmYyMq1RMeiaufuVrWr+DqdyjI0+zmTlx5l6zZmImY6ImZ270Tx2bUm2rE1vHE85+FweKfXwm1XT8ei1m4MRe9Fy5vEVft/wDUvH1XXsy3FeNi4VynrpuRP/JO6GU9NeIzOMfayPNnBr1PXMOnls3TbdVinz5tV71RHX0y78c8RPWmJyyvSatOF0Xvaz4JKNh/f+1nwSUqAAAAAAAAAAAAAAAAAAAAAAAACP697vxSEf173fiCQ8mdo3l5crptW6rlyqKaKYmapn0Qrn8QnPi7qGVVVZ0qx/p2+ib9XXP5fkiZw0ppzblv4VahVZwacPG+lkZc8SmKeeeL6e/oaNO4OZVGFTjZWbVas77zax/o8aZ6d6umfk84P2Lup59zWsunannpx6J6KY6Ob/vWsysRnlte86UenX+/v/EDE0bTsOYmzi2+PE78eqONVv8ArPOnRERG0RtD0Xc02m3My13rNrItzbvW6blE9NNUbw4V/gni8ryuDkXsSuOeOJVMxH6en/KwCJiJWpqXp4y4mJpeq25poyNXruWI6aYojjVflxp53bAiMIvebTmUfD+/9rPgko2H9/7WfBJSqAAAAAAAAAAAAAAAAAAAAAAAANHr3u/FvRa7lFvN3rqimJt9Mzt6QR9fwr+oaTdx8auKblW07T/Vt6HEjRNR1K9ZtZlunDwMfbiWaa4qmY/b0/nPWs/lWP21v4oPKsftrfxQrNYltTWtSuIZ27dFq3Tbt0xTRTERTERzRDNp8qx+2t/FB5Vj9tb+KFmLcNPlWP21v4oPKsftrfxQDc8avKsftrfxQeVY/bW/igG0avKsftrfxQeVY/bW/igGGH9/7WfBJRcKYqi9NMxMTdnaY/ZKAAAAAAAAAAAAAAAAAAAAAAAAAY1UU1edTE/rDIBhyVvs6e45K32dPczAYclb7OnuOSt9nT3MwGHJW+zp7jkrfZ09zMBhyVvs6e45K32dPczAYclb7OnuOSt9nT3MwHlNMUxtTERH5Q9AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH//Z"

    }
    else {
      return Base64Data
    }
  }


  @Input() Name: string = '';

  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = document.scrollingElement?.scrollTop || 0;
    if (this.menuElement?.first.nativeElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  // @HostListener('document:keydown.control.s', ['$event']) onKeydownHandler(event: KeyboardEvent) {
  //     console.log('Submitted');
  //     event.preventDefault();
  //     let sUserEntryLarEntityGraph:string = JSON.stringify(oGbThis.oLARDataEntity);
  //     console.log(sUserEntryLarEntityGraph);
  //     this.CalculateGST('1');
  //     // todo
  // }
  // @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
  //     console.log('Submitted');
  //     event.preventDefault();
  //     this.addLrtoGrid(event);
  //     // todo
  // }

  callGetUploadImageData(eve: any) {
    oGbThis.oFolderId = eve.upload_path;
    oGbThis.GetUploadImageData('Short', eve.upload_path);
    oGbThis.GetUploadImageData('Damage', eve.upload_path);
    oGbThis.GetUploadImageData('Repacking', eve.upload_path);

    // if(eve.IsImageUpload!=1)
    // {
    //   if(oGbThis.Larshortslides.length > 0)
    //   {
    //     eve.IsImageUpload=1;
    //   }
    //   if(oGbThis.Lardamageslides.length > 0)
    //     {
    //       eve.IsImageUpload=1;
    //     }
    //     if(oGbThis.Larrepackingslides.length > 0)
    //       {
    //         eve.IsImageUpload=1;
    //       }
    // }
  }

  callGetPODUploadImageData(eve: any) {
    oGbThis.oPODLR = eve.LRNO;
    oGbThis.GetPODUploadImageData('POD', oGbThis.oPODLR);

    // if(eve.IsPodUpload!=1)
    //   {
    //     if(oGbThis.PodLarslides.length > 0)
    //     {
    //       eve.IsPodUpload=1;
    //     }

    //   }

  }

  callGetExtraUploadImageData(eve: any) {
    oGbThis.oFolderId = eve.upload_path;
    oGbThis.GetUploadImageData('ExtraShort', eve.upload_path);
    oGbThis.GetUploadImageData('ExtraDamage', eve.upload_path);
    oGbThis.GetUploadImageData('ExtraRepacking', eve.upload_path);

    // if(eve.IsImageUpload!=1)
    //   {
    //     if(oGbThis.Extrashortslides.length > 0)
    //     {
    //       eve.IsImageUpload=1;
    //     }
    //     if(oGbThis.Extradamageslides.length > 0)
    //       {
    //         eve.IsImageUpload=1;
    //       }
    //       if(oGbThis.Extrarepackingslides.length > 0)
    //         {
    //           eve.IsImageUpload=1;
    //         }
    //   }
  }

  decimalFilter(event: any) {
    const reg = /^\d*(\.\d{0,2})?$/;
    let input = event.target.value + String.fromCharCode(event.charCode);


    if (!reg.test(input)) {

      event.preventDefault();
      //event.target.value=0;
    }
  }

  defaultFilter(event: any) {

    if (oGbThis.oLARDataEntity.larhead.PenalityAmt == '') {
      oGbThis.oLARDataEntity.larhead.PenalityAmt = 0;
    }
  }


  GetUploadImageData(imgtype: any, folderID: any): void {

    let lReadyToCallApi = false, sContext = 'GetUploadImage';
    let oDataInPackets: any = {
      "FolderID": folderID,
      "ImageType": imgtype,
      "RootFolderName": "LAR"
    };
    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity);
      // oGbThis.Larshortslides=[];
      if (imgtype == 'Short') {
        oGbThis.Larshortslides.length = 0;
      }
      else if (imgtype == 'Damage') {
        oGbThis.Lardamageslides.length = 0;
      }
      else if (imgtype == 'Repacking') {
        oGbThis.Larrepackingslides.length = 0;
      }
      else if (imgtype == 'ExtraShort') {
        oGbThis.Extrashortslides.length = 0;
      }
      else if (imgtype == 'ExtraDamage') {
        oGbThis.Extradamageslides.length = 0;
      }
      else if (imgtype == 'ExtraRepacking') {
        oGbThis.Extrarepackingslides.length = 0;
      }

      if (oDataEntity != null) {
        if (oDataEntity.MEDIAImagesList != null) {
          if (oDataEntity.MEDIAImagesList.length > 0) {
            for (let i = 0; i < oDataEntity.MEDIAImagesList.length; i++) {
              var dd = { image: "data:image/jpeg;base64," + oDataEntity.MEDIAImagesList[i].URL + "", description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };
              if (imgtype == 'Short') {
                oGbThis.Larshortslides.push(dd);
              }
              else if (imgtype == 'Damage') {
                oGbThis.Lardamageslides.push(dd);
              }

              else if (imgtype == 'Repacking') {
                oGbThis.Larrepackingslides.push(dd);
              }
              else if (imgtype == 'ExtraShort') {
                oGbThis.Extrashortslides.push(dd);
              }
              else if (imgtype == 'ExtraDamage') {
                oGbThis.Extradamageslides.push(dd);
              }

              else if (imgtype == 'ExtraRepacking') {
                oGbThis.Extrarepackingslides.push(dd);
              }
            }
            //this.preloadImages4();
          }

        }
      }
    });
  }

  getFileExtension(filename: any) {
    var ext = /^.+\.([^.]+)$/.exec(filename);
    return ext == null ? "" : ext[1];
  }
  GetPODUploadImageData(imgtype: any, folderID: any): void {

    let lReadyToCallApi = false, sContext = 'GetUploadImage';
    let oDataInPackets: any = {
      "FolderID": folderID,
      "ImageType": imgtype,
      "RootFolderName": sGbClientCode
    };
    oGbThis.oRestApiService.getPostApiMediaResponse(sGbPODURL, sGbPODComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity);
      // oGbThis.Larshortslides=[];
      if (imgtype == 'POD') {
        oGbThis.PodLarslides.length = 0;
      }


      if (oDataEntity != null) {
        if (oDataEntity.PODImagesList != null) {
          if (oDataEntity.PODImagesList.length > 0) {
            for (let i = 0; i < oDataEntity.PODImagesList.length; i++) {

              let fnameext: string = oGbThis.getFileExtension(oDataEntity.PODImagesList[i].Name);
              if (fnameext.toLowerCase() == "pdf") {
                //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
                let nm = 'data:application/pdf;base64,' + oDataEntity.PODImagesList[i].URL;
                let srcf = oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
                var dd = { image: srcf, description: "" + oDataEntity.PODImagesList[i].Name + "" };
                console.log(srcf);
                if (imgtype == 'POD') {
                  oGbThis.PodLarslides.push(dd);
                }
              }
              else {
                var dd1 = { image: "data:image/jpeg;base64," + oDataEntity.PODImagesList[i].URL + "", description: "" + oDataEntity.PODImagesList[i].Name + "" };
                if (imgtype == 'POD') {
                  oGbThis.PodLarslides.push(dd1);
                }
              }

            }
            //this.preloadImages4();
          }

        }
      }
    });
  }

  SaveUploadImageData(imgtype: any, folderID: any): void {

    let lReadyToCallApi = false, sContext = 'GetUploadImage';
    let oDataInPackets: any = {
      "FolderID": folderID,
      "ImageType": imgtype
    };

    oGbThis.oRestApiService(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)

    });
  }
  async ngOnInit1(): Promise<void> {


    //this.isLoading = true;
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe((params: any) => {
      console.log('LAR Entry Params =>', params);

      console.log('EntityRowId =>', params['EntityRowId']);
      console.log('GDMID =>', params['GDMID']);
      console.log('LegacySessionId =>', params['LegacySessionId']);
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.Currentdatetime = oGbThis.oRafaiOrmWrapper.formatInputDateTime(new Date());
      if (params['GDMID'] != null) {
        sGbGDMId = params['GDMID'];
        if (sGbGDMId == "-1") {
          sGbGDMId = '';
        }
      }
      else {
        sGbGDMId = '';
      }
      oGbThis.getLarEntryPageData();
    });
  }

  ngOnInit(): void {
    //this.isLoading = true;
    oGbThis = this;
    const sessionData: any = oGbThis.oLocalStorageService.getSessionData();
    const storedLegacySessionId = sessionData?.LegacySessionId || sessionData?.CoreSessionData?.LegacySessionId || '';
    this.routeSubscription = this.oActivatedRoute.queryParams.subscribe((params: any) => {
      sGbEntityRowId = String(params['EntityRowId'] ?? '-1');
      const routeSessionId = params['LegacySessionId'];
      sGbLegacySessionId = routeSessionId && routeSessionId !== 'undefined' && routeSessionId !== 'null'
        ? routeSessionId
        : storedLegacySessionId;
      if ((params['GDMID'] ?? params['GDM']) != null) {
        sGbGDMId = String(params['GDMID'] ?? params['GDM']);
        if (sGbGDMId == "-1") {
          sGbGDMId = '';
        }
      }
      else {
        sGbGDMId = '';
      }
      oGbThis.getLarEntryPageData();
    });
  }
  async LAREntrySave(oEvent: any): Promise<void> {
    if(!this.scan.canSave())return;
    if (oGbThis.IsSaveClicked === true) return;

    if (oGbThis.oLARDataEntity.larhead.UnloadingComplete == '0000-12-31') {
      oGbThis.oLARDataEntity.larhead.UnloadingComplete = '0001-01-01T00:00:00';
    }
    let sValidationsFailedMsg: string = oGbThis.LARError();

    if (sValidationsFailedMsg.length > 0) {
      const validationAlert = await this.alertController.create({
        header: 'Validation Error',
        message: `${sValidationsFailedMsg}. Cannot save LAR.`,
        buttons: ['OK']
      });

      await validationAlert.present();
      return;
    }
    else {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);
      let sUserEntryLAREntityGraph: string = JSON.stringify(oGbThis.oLARDataEntity),
        oDataInPackets: any = { "saveLAREntityGraphMain": sUserEntryLAREntityGraph },
        oDataSaveInfo: any = {}, sContext = "saveLAREntityGraphMain",
        lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLARDataEntity.larhead)
      //let isSaveEntry:boolean=true;
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);
      // if (lIsNewDataEntity)
      // {
      //   isSaveEntry=oGbThis.CheckGDMLAR(oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text)


      // }

      // if(isSaveEntry)
      // {
      const confirmAlert = await this.alertController.create({
        header: 'Confirm Save',
        message: 'Are you sure you want to Save LAR Entry?',
        buttons: [
          {
            text: 'Cancel',
            role: 'cancel',
            handler: () => {
              oGbThis.IsSaveClicked = false;
            }
          },
          {
            text: 'Yes',
            handler: () => {

              if(!oGbThis.scan.beginSave())return;
              oDataInPackets.saveLAREntityGraphMain=oGbThis.scan.payload();
              oGbThis.IsSaveClicked = true;

              oGbThis.oRestApiService.getPostApiResponse(
                sGbComponentId,
                sContext,
                oDataInPackets,
                true,
                function (oApiResponse: any) {
                  oGbThis.IsSaveClicked=false;
                  if(!oGbThis.scan.saveResponse(oApiResponse)&&!(oApiResponse?.Result<0))return;


                  oGbThis.IsSaveClicked = false;

                  if (oApiResponse.Result < 0) {

                    oGbThis.alertController.create({
                      header: 'Error',
                      message: oApiResponse.ErrorMsg,
                      buttons: ['OK']
                    }).then((alert: { present: () => any; }) => alert.present());

                  }
                  else if (lIsNewDataEntity) {

                    if (sGbGDMId != null) {

                      if (sGbGDMId != '') {

                        oGbThis.oLARDataEntity =
                          JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

                        oGbThis.alertController.create({
                          header: 'Save Status',
                          message: oApiResponse.DataOutPackets["StatusMsg"],
                          buttons: ['OK']
                        }).then((alert: { present: () => any; }) => alert.present());

                      }
                      else {

                        oGbThis.oLARDataEntity =
                          JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

                        ManageLarGcDataActions.reloadAllComboData();
                      }

                    }
                    else {

                      oGbThis.oLARDataEntity =
                        JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

                      ManageLarGcDataActions.reloadAllComboData();
                    }

                    oGbThis.setupLoad();
                    oGbThis.scan.loaded();



                    oGbThis.alertController.create({
                      header: 'Save Status',
                      message: oApiResponse.DataOutPackets["StatusMsg"],
                      buttons: ['OK']
                    }).then((alert: { present: () => any; }) => alert.present());

                    oGbThis.oComboDialogService
                      .enableOrDisableComboInputs('GDMNo', true);

                  }
                  else {

                    oGbThis.sUxMsg =
                      oApiResponse.DataOutPackets["StatusMsg"];

                    oGbThis.oLARDataEntity =
                      JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

                    oGbThis.alertController.create({
                      header: 'Update Status',
                      message: oApiResponse.DataOutPackets["StatusMsg"],
                      buttons: ['OK']
                    }).then((alert: { present: () => any; }) => alert.present());

                    oGbThis.setupLoad();
                    oGbThis.scan.loaded();
                  }
                }
              );
            }
          }
        ]
      });

      await confirmAlert.present();
      // }
      // else
      // {
      //   alert("LAR of GDM ID { "+oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text+" } already process.")
      // }

    }
  }
  LARError(): string {

    let strString: string = "";
    let isval: boolean = true;
    // if(oGbThis.oLARDataEntity.larhead.Unloader.Code==-1)
    // {
    //   isval=false;
    //   strString="{Please select Unloader.}";
    //   //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    // }
    // else if(oGbThis.oLARDataEntity.larhead.Supervisor.Code==-1)
    // {
    //   isval=false;
    //   strString="{Please select Supervisor.}";
    //   //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
    // }

    if (oGbThis.oLARDataEntity.larhead.UnloadDate == "") {

      isval = false;
      strString = "{Please select unload start date.}";

    }
    else if (
      !oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm ||
      !oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code ||
      oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code <= 0 ||
      !oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text ||
      oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text.trim() === ''
    ) {
      isval = false;
      strString = "{Please select GDM No.}";
      //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);

    }

    if (strString.length < 1) {
      if (oGbThis.oLARDataEntity.larhead.is_edit == 1) {
        if (oGbThis.oLARDataEntity.larhead.UnloadingComplete < oGbThis.oLARDataEntity.larhead.UnloadDate) {
          strString = "{Please Enter unload complete date greater that unload start date.}";
        }
      }
    }


    if (strString.length < 1) {

      if (!ManageLarGcDataActions.isLARContainsAtLeastOneGC()) {
        isval = false;
        strString = "{Please select alteast one GDM}";
      }
    }

    if (strString.length < 1) {

      let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
      aoLArDataEntity.forEach(element => {
        if (strString.length < 1) {
          //if(oGbThis.oSettlementDataEntity.SettlementHead.settlement_by==1)
          {


            if (element.lar_details_del_type2app_elm.Code <= 0) {
              strString = "{Please select Delivery Type.}";
            }

            if (strString.length < 1) {
              // if(parseFloat(element.good_qty_rec) == 0)
              //   {
              //     strString="{Please input Recieved quantity.}";
              //   }else
              if (!(parseFloat(element.qty_disp) >= parseFloat(element.good_qty_rec))) {
                strString = "{Recieved quantity should be less than or equal to dispatch Quantity .}";

              }
              else if (parseFloat(element.good_qty_rec) < parseFloat(element.bad_qty_rec)) {
                strString = "{Damage quantity should be less than or equal to Recieved quantity.}";

              }

            }

          }

        }

      });

    }

    return strString;
  }

  IntFilter(event: any) {

    const reg = /^\d*$/;
    let input = event.target.value + String.fromCharCode(event.charCode);

    if (!reg.test(input)) {
      event.preventDefault();
    }
  }


  getLarEntryPageData(): void {
    const loadSequence=++this.pageLoadSequence;
    this.gdmLoadSequence++;
    if(this.scan.restore()){this.lPageDataLoaded=Promise.resolve(true);return;}
    //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', 'oApiResponse.DataOutPackets["StatusMsg"]',['ok']);
    let lReadyToCallApi = false, sContext = 'getLAREntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "LGT_IS_SHOW_CONSINEE_ROUTE,LGT_IS_SCANN_VALIDATION_LAR,JWF_GST_STATE_COMPARE,JWF-BUS-ACC-STATE,LGT_GDM_PRINT_URL,LarImageUpload,PODApiUrl,MediaApiUrl,ClientCode,LarImageUploadsize,UPDATETRANSPORTER_EWAYBILLUTILITY",
      "AppListRefNames": "LR_PAYMENT_TYPES,GDM_STATE,GDM_OPS_STATUS,VEHICLE_OWNER_TYPE,VASULI_MEMO_TYPE,GDM_TYPE,LAR_ITEM_STATUS,DELIVERY_TYPE,LAR_STATUS,PACKAGING_TYPES,ITEM_LIST",
      "EntityRowId": sGbEntityRowId,
      "GDMID": sGbGDMId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if(loadSequence!==this.pageLoadSequence || oGbThis!==this)return;
      let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oLARDataEntityEmpty = JSON.parse(oApiResponse.DataOutPackets["LAREmptyEntity"]);
      oGbThis.oLARDataEntity = JSON.parse(oApiResponse.DataOutPackets["LARDataEntity"]);
      oGbThis.oLARDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARDetailEmptyRecord"]);
      oGbThis.packageDetailTemplate = JSON.parse(oApiResponse.DataOutPackets["LARDetailEmptyRecord"]);
      oGbThis.oLARExtraEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARExtraEmptyRecord"]);
      oGbThis.oLARUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARUploadImageEmptyRecord"]);
      oGbThis.oLARImagesListEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARImagesListEmptyRecord"]);
      oGbThis.oLARListUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARListUploadImageEmptyRecord"]);
      oGbThis.oLARListUploadImageRecord = JSON.parse(oApiResponse.DataOutPackets["LARListUploadImageEmptyRecord"]);

      if (sGbEntityRowId === '-1') {
        oGbThis.oLARDataEntity.larhead.CreateDate = oGbThis.oLARDataEntity.larhead.CreateDate ? oGbThis.oLARDataEntity.larhead.CreateDate.split('T')[0] : '';
      }

      oGbThis.oDropdownCaseList = JSON.parse(oApiResponse.DataOutPackets["DropdownCaseList"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      oGbThis.setupLoad();
      oGbThis.oLocalStorageService.updateSessionData({
        ...oSessionData,
        LegacySessionId: (oSessionData as any)?.LegacySessionId
          || oSessionData?.CoreSessionData?.LegacySessionId
          || sGbLegacySessionId
      } as any);

      oGbThis.scan.loaded();
      const selectedGdm=oGbThis.oLARDataEntity?.larhead?.Lar_gdm2gdm?.Code;
      if(Number(oGbThis.oLARDataEntity?.larhead?.RowId)===-1 && Number(selectedGdm)>0) this.GetGDMData(selectedGdm);
      console.log('Start Date=', oGbThis.oLARDataEntity.larhead.UnloadingStartDate);

      console.log('Complete Date=', oGbThis.oLARDataEntity.larhead.UnloadingCompleteDate);

    });

  }
  setupLoad(): void {



    sGbPODURL = oGbThis.oAppVariables['PODAPIURL'];
    sGbMediaURL = oGbThis.oAppVariables['MEDIAAPIURL'];
    sGbClientCode = oGbThis.oAppVariables['CLIENTCODE'];
    sGbImageSize = parseInt(oGbThis.oAppVariables['LARIMAGEUPLOADSIZE']);
    console.log('oLARDataEntity', oGbThis.oLARDataEntity);
    console.log('larhead', oGbThis.oLARDataEntity?.larhead);
    oGbThis.IsPostDone = oGbThis.oLARDataEntity.larhead.is_edit;

    oGbThis.IsLAROKDone = oGbThis.oLARDataEntity.larhead.LarNotOk;

    if (oGbThis.IsPostDone == 1) {
      oGbThis.ISVarFinal = true;
    }

    if (oGbThis.IsLAROKDone == 1) {
      oGbThis.ISLAROK = true;
    }

    if (oGbThis.oLARDataEntity.larhead.RowId != "-1") {
      if (oGbThis.oLARDataEntity.larhead.PenalityAmt == '') {
        oGbThis.oLARDataEntity.larhead.PenalityAmt = 0;
      }
      if (oGbThis.oLARDataEntity.larhead.UnloadDate != null) {
        var date = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString())
        oGbThis.oLARDataEntity.larhead.UnloadDate = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
      }
      if (oGbThis.oLARDataEntity.larhead.UnloadingComplete != null) {
        var date = new Date(oGbThis.oLARDataEntity.larhead.UnloadingComplete.toString())
        oGbThis.oLARDataEntity.larhead.UnloadingComplete = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
      }
      //oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
    }
    else {
      console.log("Emptyrecord", oGbThis.oLARDataEntityEmpty);
      oGbThis.oLARDataEntity.larhead.PenalityAmt = 0;
      oGbThis.oLARDataEntity.larhead.UnloadDate = (new Date()).toISOString().substring(0, 10);
      oGbThis.oLARDataEntity.larhead.UnloadingComplete = (new Date()).toISOString().substring(0, 10);
    }

    oGbThis.setupLarEnableDisableDataMatrix();

  }
  LAROKChange(values: any): void {

    console.log('LAROKChange', values.currentTarget.checked);
    if (values.currentTarget.checked) {

      oGbThis.oLARDataEntity.larhead.LarNotOk = 1;

    }
    else {
      oGbThis.oLARDataEntity.larhead.LarNotOk = 0;
    }
  }

  LARFinalChange(values: any): void {
    console.log('LARFinalChange', values.currentTarget.checked);
    if (values.currentTarget.checked) {

      oGbThis.oLARDataEntity.larhead.is_edit = 1;

    }
    else {
      oGbThis.oLARDataEntity.larhead.is_edit = 0;
    }
  }

  LARUnloadChange(values: any): void {
    //console.log(values.currentTarget.checked);


    var date = new Date();
    date = new Date(oGbThis.oLARDataEntity.larhead.gdm_eta.toString());


    var Cdate = new Date();
    Cdate = new Date(oGbThis.oLARDataEntity.larhead.GDMCreate.toString());


    oGbThis.oLARDataEntity.larhead.gdm_eta = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);


    var Repdate = date;
    var crtdate = Cdate;

    let PlanTrasmitDaysdays = Math.floor((Repdate.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
    var unloadingStart = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString());
    let transmitDelay = 0
    let ActualTrasmitDaysdays = Math.floor((unloadingStart.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
    if (ActualTrasmitDaysdays > PlanTrasmitDaysdays) {
      transmitDelay = ActualTrasmitDaysdays - PlanTrasmitDaysdays;
    }
    oGbThis.oLARDataEntity.larhead.PlannedTransitDays = PlanTrasmitDaysdays;
    oGbThis.oLARDataEntity.larhead.transit_days = ActualTrasmitDaysdays;
    oGbThis.oLARDataEntity.larhead.TransitDelay = transmitDelay;


  }

  GetGDMData(LRID: number): void {
    if(!(Number(LRID)>0))return;
    const sequence=++this.gdmLoadSequence;
    const entity=this.oLARDataEntity;
    this.scan.ready=false;
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let lReadyToCallApi = false, sContext = 'GetGDMData';
    let oDataInPackets: any = {
      "GDMID": LRID.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
      if(sequence!==this.gdmLoadSequence || entity!==this.oLARDataEntity || oGbThis!==this)return;
      if(String(entity?.larhead?.Lar_gdm2gdm?.Code)!==String(LRID))return;
      if(!oApiResponse || oApiResponse.Result<0 || !oApiResponse.DataOutPackets?.GDMData){
        this.scan.loaded();
        this.alertController.create({header:'GDM load error',message:oApiResponse?.ErrorMsg || 'Unable to load GDM details. Select the GDM again to retry.',buttons:['OK']}).then(modal=>modal.present());
        return;
      }

      try {
      oGbThis.oGDMData = JSON.parse(oApiResponse.DataOutPackets["GDMData"]);


      oGbThis.oGDMData.forEach((oSelectedLr: any) => {


        let oNewLARDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARDetailEmptyRecord));

        oNewLARDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
        oNewLARDetailEmptyRecord.qty_disp = oSelectedLr.item_qty;



        oNewLARDetailEmptyRecord.CreateDate = (new Date()).toISOString().substring(0, 10);

        oNewLARDetailEmptyRecord.lar_details2gdm_head = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code;
        oNewLARDetailEmptyRecord.lar_details2gdm_details = oSelectedLr.GDMDt_rowId;
        oNewLARDetailEmptyRecord.upload_path = (Date.now() + ((Math.random() * 100000).toFixed())).toString();
        //oNewLARDetailEmptyRecord.rpkupload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
        oNewLARDetailEmptyRecord.LRNO = oSelectedLr.lr_id;
        oNewLARDetailEmptyRecord.LrConsinee_Route = oSelectedLr.consinee_route;
        oNewLARDetailEmptyRecord.LrConsinee = oSelectedLr.consinee;
        oNewLARDetailEmptyRecord.GDMNO = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text;
        oNewLARDetailEmptyRecord.InvoiceNo = oSelectedLr.invoice_no;
        oNewLARDetailEmptyRecord.PackageType.Code = oSelectedLr.PackageType.Code;
        oNewLARDetailEmptyRecord.PackageType.Text = oSelectedLr.PackageType.Text;
        oNewLARDetailEmptyRecord.Item.Code = oSelectedLr.Item.Code;
        oNewLARDetailEmptyRecord.Item.Text = oSelectedLr.Item.Text;
        var Case = oGbThis.oDropdownCaseList.find((x: any) => x.RefText === 'Open')
        oNewLARDetailEmptyRecord.lar_item_status2app_elm.Code = Case.Code;
        oNewLARDetailEmptyRecord.lar_item_status2app_elm.Text = Case.Text;
        let oGodownDelivery: any = oGbThis.oAppDataLists.DELIVERY_TYPE.find((x: any) => x.RefText === 'GODOWN_DELIVERY');
        oNewLARDetailEmptyRecord.lar_details_del_type2app_elm.Code = oGodownDelivery.Code;
        oNewLARDetailEmptyRecord.lar_details_del_type2app_elm.Text = oGodownDelivery.Text;
        oNewLARDetailEmptyRecord.good_qty_rec = oSelectedLr.item_qty;
        oNewLARDetailEmptyRecord.bad_qty_rec = 0;
        oNewLARDetailEmptyRecord.ShortQuantity = 0;
        oNewLARDetailEmptyRecord.IsImageUpload = 0;
        oNewLARDetailEmptyRecord.Remark = '';
        oNewLARDetailEmptyRecord.IsPodUpload = oSelectedLr.is_pod_upload;
        // Prevent duplicate LR from being added to LAR grid
        let aoExistingLARDetails: any[] =
          oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(
            oGbThis.oLARDataEntity.lardetails
          );

        let bLRAlreadyExists: boolean = aoExistingLARDetails.some(
          (oExistingLARDetail: any) =>
            oExistingLARDetail.lar_details2gdm_details === oNewLARDetailEmptyRecord.lar_details2gdm_details
            && oExistingLARDetail.lar_details2gdm_head === oNewLARDetailEmptyRecord.lar_details2gdm_head
        );

        if (!bLRAlreadyExists) {
          oGbThis.oLARDataEntity.lardetails.push(oNewLARDetailEmptyRecord);
        }


        var date = new Date();
        date = new Date(oSelectedLr.reporting_date.toString());


        var Cdate = new Date();
        Cdate = new Date(oSelectedLr.create_date.toString());
        oGbThis.oLARDataEntity.larhead.GDMCreate = oSelectedLr.create_date.toString();

        oGbThis.oLARDataEntity.larhead.gdm_eta = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);


        var Repdate = date;
        var crtdate = Cdate;

        let PlanTrasmitDaysdays = Math.floor((Repdate.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
        var unloadingStart = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString());
        let transmitDelay = 0
        let ActualTrasmitDaysdays = Math.floor((unloadingStart.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
        if (ActualTrasmitDaysdays > PlanTrasmitDaysdays) {
          transmitDelay = ActualTrasmitDaysdays - PlanTrasmitDaysdays;
        }
        oGbThis.oLARDataEntity.larhead.PlannedTransitDays = PlanTrasmitDaysdays;
        oGbThis.oLARDataEntity.larhead.transit_days = ActualTrasmitDaysdays;
        oGbThis.oLARDataEntity.larhead.TransitDelay = transmitDelay;

        oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);


      });



      } catch(error:any) {
        this.alertController.create({header:'GDM load error',message:error.message || 'Unable to load GDM details.',buttons:['OK']}).then(modal=>modal.present());
      } finally { this.scan.loaded();this.scan.persist(); }
      //oGbThis.oAppLrDataLists= oGbThis.oLRData;

      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus();

    });

  }

  filterDelOfType() {

    return oGbThis.oAppDataLists.DELIVERY_TYPE.filter((x: any) => x.RefText === 'PLEASE SELECT' || x.RefText === 'DIRECT_DELIVERY' || x.RefText === 'GODOWN_DELIVERY');


  }

  CheckLRData(LRID: string, InvoiceNO: string): void {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let lReadyToCallApi = false, sContext = 'CheckLRData';
    let oDataInPackets: any = {
      "LRID": LRID.toString(),
      "InvoiceNO": InvoiceNO.toString()
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      oGbThis.oGDMData = JSON.parse(oApiResponse.DataOutPackets["LRData"]);


      oGbThis.oGDMData.forEach((oSelectedLr: any) => {

        if (parseInt(oSelectedLr.isExists) == 1) {
          oGbThis.oELRNO = oSelectedLr.lr_id;
          oGbThis.oEInvoice = oSelectedLr.invoice_no;

          let oNewLARExtraEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARExtraEmptyRecord));

          oNewLARExtraEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewLARExtraEmptyRecord.invoice_no = oGbThis.oEInvoice;
          oNewLARExtraEmptyRecord.consinee = oSelectedLr.consinee;
          oNewLARExtraEmptyRecord.consinee_route = oSelectedLr.consinee_route;
          oNewLARExtraEmptyRecord.lar_extra2lr_head = oSelectedLr.LD_rowId;
          oNewLARExtraEmptyRecord.extra_damqty = oGbThis.oEDQty;
          oNewLARExtraEmptyRecord.extra_qty = oGbThis.oERQty;
          oNewLARExtraEmptyRecord.remarks = oGbThis.oERemark;
          // oNewLARExtraEmptyRecord.ShortQuantity = 0;


          // oNewLARExtraEmptyRecord.CreateDate = (new Date()).toISOString().substring(0,10);

          oNewLARExtraEmptyRecord.lar_extra2gdm_head = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code;
          //oNewLARExtraEmptyRecord.lar_details2gdm_details = oSelectedLr.GDMDt_rowId;
          oNewLARExtraEmptyRecord.upload_path = (Date.now() + ((Math.random() * 100000).toFixed())).toString();
          //oNewLARDetailEmptyRecord.rpkupload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
          oNewLARExtraEmptyRecord.LRNO = oGbThis.oELRNO;
          //oNewLARExtraEmptyRecord.upload_path = '';
          oNewLARExtraEmptyRecord.GDMNO = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text;
          oNewLARExtraEmptyRecord.lar_extraitem2app_elm.Code = oGbThis.oEItemCode;
          oNewLARExtraEmptyRecord.lar_extraitem2app_elm.Text = oGbThis.oEItemText;
          oNewLARExtraEmptyRecord.lar_extrapkgtype2app_elm.Code = oGbThis.oEPkgTypeCode;
          oNewLARExtraEmptyRecord.lar_extrapkgtype2app_elm.Text = oGbThis.oEPkgTypeText;

          var Case = oGbThis.oDropdownCaseList.find((x: any) => x.RefText === 'Open')
          oNewLARExtraEmptyRecord.lar_extraitem_status2app_elm.Code = Case.Code;
          oNewLARExtraEmptyRecord.lar_extraitem_status2app_elm.Text = Case.Text;


          oGbThis.oLARDataEntity.larextradetails.push(oNewLARExtraEmptyRecord);

          oGbThis.oELRNO = '';
          oGbThis.oEInvoice = '';
          oGbThis.oERemark = '';
          oGbThis.oEItemCode = -1;
          oGbThis.oEItemText = '';
          oGbThis.oEPkgTypeCode = -1;
          oGbThis.oEPkgTypeText = '';
          oGbThis.oERQty = 0;
          oGbThis.oEDQty = 0;


          document.querySelector<HTMLInputElement>('input[name="LRNo"]')?.focus();
        }
        else {
          alert("Please input valid LRNo or Invoice No");
        }


      });



      //oGbThis.oAppLrDataLists= oGbThis.oLRData;

      // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
      // $("input[name='TemposheetNo_input']").focus();

    });
    oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
  }
  selectSuggestion(suggestion: any, fieldType: string) {
    switch (fieldType) {
      case 'Loader':

        oGbThis.oLARDataEntity.larhead.Unloader = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredLoader = [];
        break;

      case 'GDMNo':

        oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };

        if (suggestion.LHSHEADID) {
          oGbThis.oLARDataEntity.larhead.lar_lhs2lhs_head =
            suggestion.LHSHEADID;
        }

        oGbThis.filteredGDMNo = [];

        // same as web
        oGbThis.GetGDMData(suggestion.Code);

        break;

      case 'Location':
        oGbThis.oDataEntity.larhead.Location = { Code: suggestion.Code, Text: suggestion.Text };

        oGbThis.oDataEntity.larhead.BillingParty = { Code: suggestion.BillingParty_Code, Text: suggestion.BillingParty_Text };
        oGbThis.oDataEntity.larhead.CustomerAddress = { Code: suggestion.BillingPartyAddress_Code, Text: suggestion.BillingPartyAddress_Text };
        oGbThis.oDataEntity.larhead.BillingBranch = { Code: suggestion.Branch_Code, Text: suggestion.Branch_Text };

        if (oGbThis.oDataEntity.larhead.MovementType.Text === 'Inbound') {
          oGbThis.oDataEntity.larhead.Consignee = { Code: suggestion.LocParty_Code, Text: suggestion.LocParty_Text };
          oGbThis.oDataEntity.larhead.DeliveryAddress = { Code: suggestion.LocPartyAddress_Code, Text: suggestion.LocPartyAddress_Text };
          oGbThis.oDataEntity.larhead.ToBranch = { Code: suggestion.LocBranch_Code, Text: suggestion.LocBranch_Text };
          oGbThis.oDataEntity.larhead.DeliveryArea = { Code: suggestion.LocArea_Code, Text: suggestion.LocArea_Text };

          oGbThis.oDataEntity.larhead.Consignor = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.larhead.FromBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.larhead.CollectionAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.larhead.CollectionArea = { ...EMPTY_OBJECTREF_DATA };
        } else if (oGbThis.oDataEntity.larhead.MovementType.Text === 'Outbound') {
          oGbThis.oDataEntity.larhead.Consignor = { Code: suggestion.LocParty_Code, Text: suggestion.LocParty_Text };
          oGbThis.oDataEntity.larhead.CollectionAddress = { Code: suggestion.LocPartyAddress_Code, Text: suggestion.LocPartyAddress_Text };
          oGbThis.oDataEntity.larhead.FromBranch = { Code: suggestion.LocBranch_Code, Text: suggestion.LocBranch_Text };
          oGbThis.oDataEntity.larhead.CollectionArea = { Code: suggestion.LocArea_Code, Text: suggestion.LocArea_Text };

          oGbThis.oDataEntity.larhead.Consignee = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.larhead.ToBranch = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.larhead.DeliveryAddress = { ...EMPTY_OBJECTREF_DATA };
          oGbThis.oDataEntity.larhead.DeliveryArea = { ...EMPTY_OBJECTREF_DATA };
        }

        oGbThis.filteredLocations = [];
        break;

      case 'BusinessUnit':
        oGbThis.oDataEntity.larhead.BusinessUnit = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredBusinessUnits = [];
        break;

      case 'Consignor':
        oGbThis.oDataEntity.larhead.Consignor = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };

        oGbThis.oDataEntity.larhead.CollectionAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
        oGbThis.oDataEntity.larhead.CollectionArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
        oGbThis.oDataEntity.larhead.FromBranch = { Code: suggestion.Branch_code, Text: suggestion.Branch_Text };

        oGbThis.filteredConsignors = [];
        break;

      case 'Consignee':
        oGbThis.oDataEntity.larhead.Consignee = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };

        oGbThis.oDataEntity.larhead.DeliveryAddress = { Code: suggestion.AddressCode, Text: suggestion.AddressText };
        oGbThis.oDataEntity.larhead.DeliveryArea = { Code: suggestion.AreaCode, Text: suggestion.AreaText };
        oGbThis.oDataEntity.larhead.ToBranch = { Code: suggestion.Branch_code, Text: suggestion.Branch_Text };

        oGbThis.filteredConsignees = [];
        break;


      case 'VehicleNo':
        oGbThis.oDataEntity.larhead.VehicleNo = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        // oGbThis.oDataEntity.larhead.VehicleNo.Code = aSelectedRecords[0].Code;
        // oGbThis.oDataEntity.larhead.VehicleNo.Text = aSelectedRecords[0].Text;


        oGbThis.filteredVehicle = [];
        break;
      case 'ItemDescription':
        oGbThis.oLRDetailEmptyRecord.Part.Code = suggestion.Code;
        oGbThis.oLRDetailEmptyRecord.Part.Text = suggestion.Text;
        oGbThis.oLRDetailEmptyRecord.PartNo = suggestion.Text;
        oGbThis.oLRDetailEmptyRecord.ItemDescription = suggestion.part_discription;

        oGbThis.filteredItemDescriptions = [];
        break;
      case 'ItemType':
        oGbThis.oLRDetailEmptyRecord.ItemType = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredItemType = [];
        break;
      case 'FromLoc':
        oGbThis.oDataEntity.larhead.CollectionArea = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredFromLocation = [];
        break;

      case 'ToLoc':
        oGbThis.oDataEntity.larhead.DeliveryArea = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredToLocation = [];
        break;

      case 'ToBranch':
        oGbThis.oDataEntity.larhead.ToBranch = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredToBranch = [];
        break;

      case 'VehicleType':
        oGbThis.oDataEntity.larhead.VehicleType = {
          Code: suggestion.Code,
          Text: suggestion.Text
        };
        oGbThis.filteredVehicleType = [];
        break;
    }
  }
  clearField(fieldType: string) {
    switch (fieldType) {
      case 'Loader':
        this.oLARDataEntity.larhead.Unloader = { Code: '', Text: '' };
        this.filteredLoader = [];
        break;
      case 'GDMNo':
        this.oLARDataEntity.larhead.Lar_gdm2gdm = { Code: '-1', Text: '' };
        this.filteredLoader = [];
        break;

      case 'Location':
        this.oLARDataEntity.larhead.Location = { Code: '', Text: '' };
        this.filteredLocations = [];
        break;

      case 'BusinessUnit':
        this.oLARDataEntity.larhead.BusinessUnit = { Code: '', Text: '' };
        this.filteredBusinessUnits = [];
        break;

      case 'Consignor':
        this.oLARDataEntity.larhead.Consignor = { Code: '', Text: '' };
        this.filteredConsignors = [];
        break;

      case 'Consignee':
        this.oLARDataEntity.larhead.Consignee = { Code: '', Text: '' };
        this.filteredConsignees = [];
        break;

      case 'VehicleNo':
        this.oLARDataEntity.larhead.VehicleNo = { Code: '', Text: '' };
        this.filteredVehicle = [];
        break;

      case 'FromLoc':
        this.oLARDataEntity.larhead.CollectionArea = { Code: '', Text: '' };
        this.filteredFromLocation = [];
        break;

      case 'ToLoc':
        this.oLARDataEntity.larhead.DeliveryArea = { Code: '', Text: '' };
        this.filteredToLocation = [];
        break;

      case 'ToBranch':
        this.oLARDataEntity.larhead.ToBranch = { Code: '', Text: '' };
        this.filteredToBranch = [];
        break;

      case 'VehicleType':
        this.oLARDataEntity.larhead.VehicleType = { Code: '', Text: '' };
        this.filteredVehicleType = [];
        break;

      case 'ItemDescription':
        this.oLARDetailEmptyRecord.Part = { Code: '', Text: '' };
        this.oLARDetailEmptyRecord.PartNo = '';
        this.oLARDetailEmptyRecord.ItemDescription = '';
        this.filteredItemDescriptions = [];
        break;

      case 'ItemType':
        this.oLARDetailEmptyRecord.ItemType.Text = { Code: '', Text: '' };
        this.filteredItemType = [];
        break;

    }
  }

  async deletedetailrecord(index: number): Promise<void> {
    const deleteAlert = await this.alertController.create({
      header: 'Confirm Delete',
      message: 'Are you sure you want to delete this record?',
      buttons: [
        {
          text: 'Cancel',
          role: 'cancel'
        },
        {
          text: 'Delete',
          handler: () => {
            oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
              index,
              oGbThis.oLARDataEntity.gdmScreenDetail
            );
            // optional
            // oGbThis.calculateTotalsAndInvoiceNos();
          }
        }
      ]
    });

    await deleteAlert.present();
  }

  CheckGDMLAR(GDMID: string): boolean {
    let ret: boolean = true;
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let lReadyToCallApi = false, sContext = 'CheckGDMLAR';
    let oDataInPackets: any = {
      "GDMID": GDMID.toString()

    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let resp: string = oApiResponse.DataOutPackets["isExist"].toString();

      if (resp == "1") {
        ret = false;
      }


    });

    return ret;
    //oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
  }
  ClearList() {
    let sLoadMsg: string = '';
    oGbThis.isModalVisible = false;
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
    oGbThis.oLRDetailEmptyRecord = JSON.parse(oGbThis.sLRDetailEmptyRecord);
    const result = oGbThis.getAppElm('Boxes', 'PACKAGING_TYPES');
    if (result) {
      oGbThis.oLRDetailEmptyRecord.PackingType = { Code: result.Code, Text: result.Text };
    }
  }
  closeModal() {
    oGbThis.isModalVisible = false;
  }
  cancelopenModal() {
    oGbThis.isCancelModalVisible = true;

  }
  closeCancelModal() {
    this.isCancelModalVisible = false;
  }
  goBack() {
    this.oRouter.navigate(['/domain/cnviewlist']); // navigate back to view list
  }
  Cancellar(Operation: string): void {
    const sGbComponentId = 'LGT_TOOLS';
    let sContext = 'executesp',
      oInputParms: any = {
        sOpr: Operation,
        sDoc: oGbThis.oDataEntity.larhead.RowId,
        sLoginUser: oGbThis.oLogisticSessionData.LoginUser.Code,
        sRemark: oGbThis.oDataEntity.larhead.Cancel_Remark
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
          const modal = document.getElementById('Cancellar'); // Make sure this matches your modal ID
          if (modal) {
            const modalCloseButton = modal.querySelector('[data-bs-dismiss="modal"]') as HTMLButtonElement;
            if (modalCloseButton) {
              modalCloseButton.click();
            }
          }
          // setTimeout(() => {
          oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', `Consignment ID: ${oGbThis.oLARDataEntity.larhead.LarId} Canceled Succesfully`, ['ok'])
            .afterClosed().subscribe(() => {
              //oGbThis.getEntryPageData();
              //sGbEntityRowId = oApiResponse.DataOutPackets["DocRowId"];
              oGbThis.router.navigate(['/domain/LARList']);
              // let sRoutePath: string = "/App/consignment-entry";
              // oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
              //   oGbThis.oRouter.navigate(
              //     [sRoutePath], {
              //     queryParams: { EntityRowId: sGbEntityRowId }, queryParamsHandling: null
              //   }
              //   );
              // });
            });
          /// }, 2000); // 2000 milliseconds = 2 seconds delay
        }
      }
    );
  }
  clearFilteredLists(fieldType: string) {
    switch (fieldType) {
      case 'Loader': oGbThis.filteredLoader = []; break;

      case 'Location': oGbThis.filteredLocations = []; break;
      case 'BusinessUnit': oGbThis.filteredBusinessUnits = []; break;
      case 'Consignor': oGbThis.filteredConsignors = []; break;
      case 'Consignee': oGbThis.filteredConsignees = []; break;
      case 'VehicleNo': oGbThis.filteredVehicle = []; break;
      case 'ItemDescription': oGbThis.filteredItemDescriptions = []; break;
      case 'FromLoc': oGbThis.filteredFromLocation = []; break;
      case 'ToLoc': oGbThis.filteredToLocation = []; break;
      case 'ToBranch': oGbThis.filteredToBranch = []; break;
      case 'VehicleType': oGbThis.filteredVehicleType = []; break;
      case 'ItemType': oGbThis.filteredItemType = []; break;
    }
  }
  public async refreshData(event: any) {
    oGbThis.oActivatedRoute.queryParams.subscribe((params: { [key: string]: string }) => {
      sGbEntityRowId = params['EntityRowId']
      // console.log('Entity Row ID:', sGbEntityRowId);
    })

    if (sGbEntityRowId) {
      // Case where EntityRowId is present
      oGbThis.getLarEntryPageData();
    } else {
      console.error("No valid identifiers found in query parameters.");
    }
    event.target.complete(); // Complete the refresh event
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
        case 'ToBranch':
          configId = 'SelectGdmToBranch';
          customParms = { sLoginBranchRowId: oGbThis.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;
        case 'ToCity':
          configId = 'SelectGdmToCity';
          customParms = {};
          break;
        case 'VehicleRtoNo':
          configId = 'SelectGdmVehicle';
          customParms = {};
          break;
        case 'VehicleVendor':
          configId = 'SelectCommonVehicleVendor';
          customParms = {};
          break;
        case 'VehicleType':
          configId = 'SelectCommonVehicleType';
          customParms = {};
          break;
        case 'Loader':
          configId = 'SelectCommonContactLoader';
          customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;
        case 'GDMNo':
          configId = 'SelectGDMForLAR';
          customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;

        case 'Supervisor':
          configId = 'SelectCommonContactSupervisor';
          customParms = { sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0 };
          break;

        case 'LrForGdm':
          configId = 'SelectGcListAvailableForGdm_App';
          customParms = {
            sLoginBranchRowId: this.oLogisticSessionData?.LoginBranch?.Code || 0,
            sGdmFromBranchRowId:
              this.oLogisticSessionData?.LoginBranch?.Code || 0,
            sGdmToBranchRowId:
              this.oLARDataEntity?.gdmHead?.ToBranch?.Code || 0,
            sGdmTypeRefText:
              ManagelarTypeState.CodeWiseRefText[
              this.oLARDataEntity?.gdmHead?.GdmType?.Code
              ] || 'REGULAR_GDM',
            sScannedGcNos: '',
            sReportingBranchRowIds:
              ManageControllingBranchFilter.getReportingBranchRowIds() || ''
          };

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
          if (oApiResponse?.DataOutPackets) {
            const aServerConfigs = JSON.parse(oApiResponse.DataOutPackets["Get_SearchDataList"]);
            const suggestions = aServerConfigs?.SearchDataResult?.resultDataRows || [];
            switch (fieldType) {
              case 'ToBranch':
                oGbThis.filteredToBranch = suggestions;
                break;
              case 'ToCity':
                oGbThis.filteredToCity = suggestions;
                break;
              case 'VehicleRtoNo':
                oGbThis.filteredVehicleRtoNo = suggestions;
                break;
              case 'VehicleVendor':
                oGbThis.filteredVehicleVendor = suggestions;
                break;
              case 'VehicleType':
                oGbThis.filteredVehicleType = suggestions;
                break;
              case 'Loader':
                oGbThis.filteredLoader = suggestions;
                break;
              case 'GDMNo':
                const aoExistingLARDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
                const aoUsedGDMIds: any[] = aoExistingLARDetails.map((oLARDetail: any) => oLARDetail.lar_details2gdm_head).filter((gdmId: any) => gdmId != null && gdmId > 0);
                oGbThis.filteredGDMNo = suggestions.filter((oGDM: any) => !aoUsedGDMIds.includes(oGDM.Code));
                break;
              case 'Supervisor':
                oGbThis.filteredSupervisor = suggestions;
                break;
              case 'LrForGdm':
                oGbThis.filteredLrForGdm = suggestions;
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




  ValChange(values: any): void {

    let oShortQuantity: number = 0;
    if (!(parseFloat(values.qty_disp) >= parseFloat(values.good_qty_rec))) {
      alert("{Recieved quantity should be less than or equal to dispatch Quantity .}");
      values.good_qty_rec = 0;
    }
    else {



      if (parseFloat(values.good_qty_rec) >= parseFloat(values.qty_disp)) {
        oShortQuantity = parseFloat(values.good_qty_rec) - (parseFloat(values.qty_disp));
      }
      else {
        oShortQuantity = parseFloat(values.qty_disp) - (parseFloat(values.good_qty_rec));
      }
    }
    values.ShortQuantity = oShortQuantity;
    oGbThis.DamageChange(values)
  }

  DamageChange(values: any): void {



    let oShortQuantity: number = 0;
    if (parseFloat(values.good_qty_rec) < parseFloat(values.bad_qty_rec)) {
      alert("Damage quantity should be less than or equal to Recieved quantity");
      values.bad_qty_rec = 0;
    }


  }

  /*
    *** Section 2 - All combo and dialogs on page to be setup  ***
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }

  ngAfterViewChecked() {
    oGbThis = this;

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 01: setup to be invoked');
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
      //console.log((new Date()).getTime() + ' subscribeComboDialogs() 03: next line post setup invoked');
    }
  }

  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    // ManageGdmTypeState.manageLarTypeState('ngAfterViewChecked() Combo setups are done');
    const label=document.getElementById('SingleGcNoToAdd_label');
    if(label){label.style.pointerEvents='none';label.style.opacity='0.3';}
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectCommonContactLoader': case 'SelectCommonContactSupervisor':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectGDMForLAR':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectBranchGodown':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonPkgList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectCommonItemList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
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

      case 'SelectCommonContactLoader':
        oGbThis.oLARDataEntity.larhead.Unloader.Code = aSelectedRecords[0].Code;
        oGbThis.oLARDataEntity.larhead.Unloader.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Unloader);

        break;

      case 'SelectCommonContactSupervisor':
        oGbThis.oLARDataEntity.larhead.Supervisor.Code = aSelectedRecords[0].Code;
        oGbThis.oLARDataEntity.larhead.Supervisor.Text = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Supervisor);

        break;

      case 'SelectCommonItemList':
        oGbThis.oEItemCode = aSelectedRecords[0].Code;
        oGbThis.oEItemText = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Supervisor);

        break;

      case 'SelectCommonPkgList':
        oGbThis.oEPkgTypeCode = aSelectedRecords[0].Code;
        oGbThis.oEPkgTypeText = aSelectedRecords[0].Text;

        sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Supervisor);

        break;

      case 'SelectGDMForLAR':
        if (oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code < 0) {
          oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code = aSelectedRecords[0].Code;
          oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text = aSelectedRecords[0].Text;
          // oGbThis.oLARDataEntity.larhead.gdm_eta=aSelectedRecords[0].reporting_date;
          oGbThis.oLARDataEntity.larhead.lar_lhs2lhs_head = aSelectedRecords[0].LHSHEADID;

          oGbThis.GetGDMData(aSelectedRecords[0].Code);
        }
        break;

      case 'SelectBranchGodown':
        oGbThis.oLARDataEntity.larhead.lar_godown2branch.Code = aSelectedRecords[0].Code;
        oGbThis.oLARDataEntity.larhead.lar_godown2branch.Text = aSelectedRecords[0].Text;

        // sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Supervisor);

        break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    // if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    // oGbThis.addDebugInfo(sShowInDebug);
  }
  onAddClick(oEvent: any): void {
    if (oGbThis.oELRNO != '' || oGbThis.oEInvoice != '') {
      if (parseInt(oGbThis.oERQty) > 0) {
        if (parseInt(oGbThis.oERQty) >= parseInt(oGbThis.oEDQty)) {
          if (parseInt(oGbThis.oEItemCode) > 0) {
            if (parseInt(oGbThis.oEPkgTypeCode) > 0) {

              oGbThis.CheckLRData(oGbThis.oELRNO, oGbThis.oEInvoice);

            }
            else {
              alert("Please select Packaging type.");
            }

          }
          else {
            alert("Please select Item type.");
          }
        }
        else {
          alert("Damage Quantity should be less than or equal to Recieved Quntity.");
        }
      }
      else {
        alert("Please input Recieved Quntity greater than 0.");
      }
    }
    else {
      alert("Please input LRNO or Invoice");
    }
    // oGbThis.oELRNO
    // oGbThis.oEInvoice
    // oGbThis.oERemark
    // oGbThis.oEItemCode
    // oGbThis.oEItemText
    // oGbThis.oEPkgTypeCode
    // oGbThis.oEPkgTypeText
    // oGbThis.oERQty
    // oGbThis.oEDQty



    // oGbThis.oLARDataEntity.larextradetails.push(oNewLARExtraEmptyRecord);
    //console.log('Push');
  }
  /*
    *** Section 3 - All UI handlers  ***
  */
  onCancelBtnClick(oEvent: any) {
    oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
    oGbThis.oComboDialogService.enableOrDisableComboInputs('Loader,Supervisor,GDMNo', ((oGbThis.nEnableCounter % 2) === 1 ? true : false));
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oLARDataEntity.larhead);
    //oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oDataEntity.lrDetails);
  }
  processcnEnableDisableDataMatrixCharges(sControlId: string): boolean {
    let lRetValue: boolean = false;

    if (!oGbThis || !oGbThis.oLARDataEntity || !oGbThis.oLARDataEntity.larhead) {
      return false; // or true, depending on default state
    }

    if (!oGbThis.oLARDataEntity.larhead.IsLrEntryEditable) {
      if (oGbThis.isAdmin) {
        if (!oGbThis.oLARDataEntity.larhead.IsChallanPrepared) {
          lRetValue = false;
        } else {
          lRetValue = true;
        }
      } else {
        lRetValue = true;
      }
    }

    return lRetValue;
  }
  //   processcnEnableDisableDataMatrix(sControlId: string): boolean {
  //   let lRetValue: boolean = false,
  //     lTelrikEnableState: boolean | null = null, sCurrentGdmType: string = '';
  //   if (!oGbThis.olarDataEntity.larhead.IsLrEntryEditable) {
  //     lRetValue = true;
  //   } else {
  //     switch (sControlId) {
  //       case 'ExpectedCollectionDate':
  //         lRetValue = sGbEntityRowId != '-1'
  //         break;

  //       case 'CancelCN':
  //         if (!oGbThis.olarDataEntity.larhead.LrId) {
  //           lRetValue = true
  //         }
  //         else if (oGbThis.olarDataEntity.larhead.OperationalStatus.Code != '268435473') {
  //           lRetValue = true
  //         }
  //         break;
  //       default:
  //     }
  //   }
  //   return lRetValue;
  // }

  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageLarGcDataActions.removeSelectedGcFromLarEntity1(sTargetId);
  }
  openEditRecord(RowId: number) {
    let sLoadMsg: string = '';
    const recordToEdit = oGbThis.oDataEntity.lardetails.find(
      (record: any, index: any) => record.RowId === RowId || index === RowId
    );

    if (recordToEdit) {
      oGbThis.oLARDetailEmptyRecord = { ...recordToEdit };


      oGbThis.isModalVisible = true;
    } else {
      console.error('Record not found with RowId:', RowId);

    }
  }
  onClickBackToLarViewList(oEvent: any) {
    let sRoutePath: string = "LARList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }

  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
  setupLarEnableDisableDataMatrix(): void {
    oGbLarEnableDisableDataMatrix = {

      "LARImage": new EnableDisableEntry(ControlType.Html, "(ImageShow=='TRUE')? false : true"),
      "GDMNO": new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.IsPostDone == 1) || (oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code > 0 )? true : false"),
      "Save": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1)  ? true : false"),


    };
  }

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLarEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: any = null, oSpecification: EnableDisableEntry = oGbLarEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: any = null, ImageShow: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
    ImageShow = 'FALSE';
    if (oGbThis.oAppVariables['LARIMAGEUPLOAD'] == '1') {
      ImageShow = 'TRUE';
    }
    if (sControlId == 'GDMNO') {
      // alert(oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code);
    }
    //alert(oGbThis.oAppVariables['LarImageUpload']);


    if (oSpecification) {
      lRetValue = eval(oSpecification.Condition);
      // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
      if (oSpecification.ControlType === ControlType.TelrikJqCombo) {

        lTelrikEnableState = (lRetValue) ? false : true;
        oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
      }

      //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
    }
    return lRetValue;
  }

  LARPrint(): void {
    // let sLarPrintUrl: string = oGbThis.oAppVariables['LGT_Lar_PRINT_URL'],
    //   oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    // sLarPrintUrl = sLarPrintUrl.replace('{0}', oGbThis.oLARDataEntity.larhead.LarId).replace('{1}', oSessionData.LoginUser.Code);
    // sLarPrintUrl = sLarPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);

    // oGbThis.addDebugInfo(sLarPrintUrl);
    // window.open(sLarPrintUrl);
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
}



ManageLarGcDataActions = {
  reloadAllComboData: function () {
    // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLARDataEntity.larhead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');
    //  oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLARDataEntity.larhead,'Unloader,Supervisor,lar_godown2branch,Lar_gdm2gdm' ,'Loader,Supervisor,Godown,GDMNo');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLARDataEntity.larhead),
      lLarTypeAndToBranchSelected: boolean = true;
    //     ((oGbThis.oLARDataEntity.larhead.LarType.Code !== '-1') && (oGbThis.oLARDataEntity.larhead.ToBranch.Code !== '-1')) ? true : false;

    // if (!lLarTypeAndToBranchSelected) {
    //   oGbThis.oComboDialogService.openConfirmDialog('dummy','Add GCs Check', 'Cannot add GC in new Lar without both Lar type and to branch selected',[' Ok ']);
    // }
    return lLarTypeAndToBranchSelected;
  },
  isLARContainsAtLeastOneGC: function (): boolean {
    let aLARGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails),
      lRetValue: boolean = (aLARGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getNonDeletedlardetails: function (): any[] {
    let alardetailsRecords: any[] = [];

    oGbThis.oLARDataEntity.lardetails.forEach((oLarDetailRow: any) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oLarDetailRow)) {
        alardetailsRecords.push(oLarDetailRow);
      }
    });

    return alardetailsRecords;
  },

  getExistingLarGcRowIds: function (): string {
    let aRetValue: string[] = [], alardetailsRecords: any[] = ManageLarGcDataActions.getNonDeletedlardetails();

    return aRetValue.join();
  },

  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Text,
      alardetailsRecords: any[] = ManageLarGcDataActions.getNonDeletedlardetails();

    lRetValue = alardetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (oDataRecord.DispatchedLr.Text === sLrId) ? true : false;
      console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for ' + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
      return lFound;
    });

    return lRetValue;
  },

  addSelectedGcsToLarEntity: function (aSelectedGcRecords: any[], oSearchDataMode: SearchDataMode): void {
    let lIsGcNoAlreadyExists: boolean = false,
      lIssSingleLr: boolean = false,
      sDuplicateMsg: string = "Gc No '{0}' already added to Lar, cannot add again",
      sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";



    //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
    return;
  },

  removeSelectedGcFromLarEntity: function (sTargetId: string): void {
    //let nLarDtlRowId: number = (sTargetId.split('-')[0]);
    //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nLarDtlRowId, oGbThis.oLARDataEntity.lardetails);
    //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nLarDtlRowId, oGbThis.oLARDataEntity.CashScreenDetail);
    //let oDataRecord: any = oGbThis.oLARDataEntity.CashScreenDetail[nRecordIndex];
    //let IsDatabase:boolean=true;

    let aoLARDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
    let arrID: any = [];
    aoLARDataEntity.forEach((element, index) => {
      if (element.GDMNO == (sTargetId.split('-')[0])) {
        arrID.push(parseInt(element.RowId));
      }
    });
    arrID.forEach((element: any) => {

      let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oLARDataEntity.lardetails);
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oLARDataEntity.lardetails)

    });

    let aDeloLARDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
    if (!(aDeloLARDataEntity.length > 0)) {

      oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', true);

      oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code = '-1';
      oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text = '';
      //alert(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code);
      document.querySelector<HTMLInputElement>('input[name="GDMNo"]')?.focus();


    }
  },

  removeSelectedGcFromLarEntity1: function (sTargetId: string): void {
    let nDrsDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nDrsDtlRowId, oGbThis.oDRSDataEntity.drsDetails);
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nDrsDtlRowId, oGbThis.oLARDataEntity.lardetails);
    let oDataRecord: any = oGbThis.oLARDataEntity.lardetails[nRecordIndex];


    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oLARDataEntity.lardetails);
    let nDrsDtlLrId: number = parseInt(sTargetId.split('-')[0], 10)

    // let item : any;
    // item=oGbThis.oDRSDataEntity.drsDetails.find(x => x.RowId === nDrsDtlRowId);
    //         if(item)
    //         {
    //             if(item.drsSalesCharge.length > 0)
    //             {
    //                 item.drsSalesCharge.forEach((element, index) => {
    //                   oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, item.drsSalesCharge);
    //               });
    //             }
    //         }

  }
}




ManageLarClientValidations = {
}

// ManageMsgPanel = {
//   showScreenMessage: function(sMsgType: string, sMsg: string, oComponentRefObj: any): void {
//     oComponentRefObj.sUxMsgMode = sMsgType;
//     oComponentRefObj.sUxMsg = sMsg;

//     $('p.msg-panel').attr('data-xtype', sMsgType);

//     if (sMsgType === 'error') {
//       $('p.msg-panel i').addClass("fa fa-times-circle");

//     } else if (sMsgType === 'info') {
//       $('p.msg-panel i').addClass("fa fa-info-circle");
//     }
//   }

// }
ManageMsgPanel = {
  showScreenMessage: (
    sMsgType: string,
    sMsg: string,
    oComponentRefObj: any
  ): void => {

    oComponentRefObj.sUxMsgMode = sMsgType;
    oComponentRefObj.sUxMsg = sMsg;

    console.log(`[${sMsgType}] ${sMsg}`);
  }
};

