import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList,HostListener, Input, NgModule, ApplicationModule } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';

import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { ObjectReference, LogisticSessionData, EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';
import { BrowserModule } from '@angular/platform-browser';
import { FormsModule } from '@angular/forms';
import { slideAnimation1 } from './slide.animation';
import { DomSanitizer } from '@angular/platform-browser';



let sGbComponentId = 'LGT_LAR';   // Lar Entry and View list both
let sGbMediaComponentId = 'LGT_MEDIA';   // Lar Entry Media
let sGbPODComponentId = 'LGT_POD';   // Lar Entry POD
let sGbMediaURL: string = 'http://localhost:5164';   // Lar Entry Media URL
let sGbPODURL: string = 'http://localhost:5164';   // Lar Entry POD URL
let sGbImageSize: number = 0   // Lar Entry Media Size
let sGbClientCode: string = '';   // Lar Entry POD URL
let oGbThis: any = null;
let sGbLegacySessionId:string = '';
let sGbEntityRowId:string = '';
let sGbGDMId:string = '';
let ManageLarTypeState: any = {};
let ManageLarGcDataActions: any = {};
let ManageLarSummary: any = {};
let ManageLarClientValidations: any = {};
let ManageLinkLhsNo: any = {};
let ManageMsgPanel: any = {};
let oGbLarEnableDisableDataMatrix: any = {};

@Component({
  selector: 'app-larentry',
  templateUrl: './larentry.component.html',
  styleUrls: ['./larentry.component.css'],
  animations: [slideAnimation1]
})



export class LAREntryComponent implements OnInit {
  
  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private domSanitizer: DomSanitizer
   ) { }

  @ViewChildren('Loader,Supervisor,GDMNo,Godown,Item,Pkgtype', {read: ElementRef}) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', {read: ElementRef}) menuElement: QueryList<ElementRef>;
  @ViewChild('ImageLarShort') ImageLarShort: ElementRef;
  @ViewChild('ImageLarDamage') ImageLarDamage: ElementRef;
  @ViewChild('ImageLarRepacking') ImageLarRepacking: ElementRef;
  @ViewChild('ImageExtraShort') ImageExtraShort: ElementRef;
  @ViewChild('ImageExtraDamage') ImageExtraDamage: ElementRef;
  @ViewChild('ImageExtraRepacking') ImageExtraRepacking: ElementRef;
  @ViewChild('ImagePodLar') ImagePodLar: ElementRef;

  isLoading = false;
  private isGdmDetailsLoadInProgress: boolean = false;
  private pendingGdmDetailsRowId: string = '';
  
  currentIndex1 = 0;
  Extrashortslides = [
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
  setCurrentSlideIndex1(index) {
    this.currentIndex1 = index;
  }
  isCurrentSlideIndex1(index) {
    return this.currentIndex1 === index;
  }
  prevSlide1() {
    this.currentIndex1 = (this.currentIndex1 < this.Extrashortslides.length - 1) ? ++this.currentIndex1 : 0;
  }
  nextSlide1() {
    this.currentIndex1 = (this.currentIndex1 > 0) ? --this.currentIndex1 : this.Extrashortslides.length - 1;
  }

  currentIndex2 = 0;
  Extradamageslides = [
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
  setCurrentSlideIndex2(index) {
    this.currentIndex2 = index;
  }
  isCurrentSlideIndex2(index) {
    return this.currentIndex2 === index;
  }
  prevSlide2() {
    this.currentIndex2 = (this.currentIndex2 < this.Extradamageslides.length - 1) ? ++this.currentIndex2 : 0;
  }
  nextSlide2() {
    this.currentIndex2 = (this.currentIndex2 > 0) ? --this.currentIndex2 : this.Extradamageslides.length - 1;
  }

  currentIndex3 = 0;
  Extrarepackingslides = [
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
  setCurrentSlideIndex3(index) {
    this.currentIndex3 = index;
  }
  isCurrentSlideIndex3(index) {
    return this.currentIndex3 === index;
  }
  prevSlide3() {
    this.currentIndex3 = (this.currentIndex3 < this.Extrarepackingslides.length - 1) ? ++this.currentIndex3 : 0;
  }
  nextSlide3() {
    this.currentIndex3 = (this.currentIndex3 > 0) ? --this.currentIndex3 : this.Extrarepackingslides.length - 1;
  }

  currentIndex4 = 0;

  Larshortslides = [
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
  setCurrentSlideIndex4(index) {
    this.currentIndex4 = index;
  }
  isCurrentSlideIndex4(index) {
    return this.currentIndex4 === index;
  }
  prevSlide4() {
    this.currentIndex4 = (this.currentIndex4 < this.Larshortslides.length - 1) ? ++this.currentIndex4 : 0;
  }
  nextSlide4() {
    this.currentIndex4 = (this.currentIndex4 > 0) ? --this.currentIndex4 : this.Larshortslides.length - 1;
  }

  currentIndex5 = 0;
  Lardamageslides = [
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
  setCurrentSlideIndex5(index) {
    this.currentIndex5 = index;
  }
  isCurrentSlideIndex5(index) {
    return this.currentIndex5 === index;
  }
  prevSlide5() {
    this.currentIndex5 = (this.currentIndex5 < this.Lardamageslides.length - 1) ? ++this.currentIndex5 : 0;
  }
  nextSlide5() {
    this.currentIndex5 = (this.currentIndex5 > 0) ? --this.currentIndex5 : this.Lardamageslides.length - 1;
  }

  currentIndex6 = 0;
  Larrepackingslides = [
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
  setCurrentSlideIndex6(index) {
    this.currentIndex6 = index;
  }
  isCurrentSlideIndex6(index) {
    return this.currentIndex6 === index;
  }
  prevSlide6() {
    this.currentIndex6 = (this.currentIndex6 < this.Larrepackingslides.length - 1) ? ++this.currentIndex6 : 0;
  }
  nextSlide6() {
    this.currentIndex6 = (this.currentIndex6 > 0) ? --this.currentIndex6 : this.Larrepackingslides.length - 1;
  }

  currentIndex7 = 0;
  PodLarslides = [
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
  setCurrentSlideIndex7(index) {
    this.currentIndex6 = index;
  }
  isCurrentSlideIndex7(index) {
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
  lPageDataLoaded: Promise<boolean>;
  //lComboSetupDone: boolean = false;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData	= JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  /* Each page will have these data sets by sure just change 'oLARDataEntity' to 'o<componentid>DataEntity' */
  oLARDataEntity: any = {};
  oLARDataEntityEmpty: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oLARDetailEmptyRecord: any = {};
  oLARExtraEmptyRecord : any = {};
  oLARUploadImageEmptyRecord : any = {};
  oLARImagesListEmptyRecord : any = {}; 
  oLARListUploadImageEmptyRecord : any = {};
  oLARListUploadImageRecord : any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  lIsLarTypeDisabled: boolean = false;
  ISShow:boolean =true;
  ISPartyDisable:boolean =false;
  ISDisable:boolean =true;
  oReceiver:string ="";
  IsSaveClick:boolean =false;
  oTotal: number=0;
  oGDMData: any={};

  oELRNO: string='';
  oEInvoice: string='';
  oERemark: string='';
  oEItemCode: string='';
  oEItemText: string='';
  oEPkgTypeCode: string='';
  oEPkgTypeText: string='';
  oERQty: number=0;
  oEDQty: number=0;
  IsPostDone:number=0;
  IsLAROKDone:number=0;
  ISVarFinal:boolean =false;
  ISLAROK:boolean =false;
  ocreate_date: string='';
  oFolderId:string='';
   oPODLR:string='';
  //Larshortslides:any =[];
  url1 = [];
  oDropdownCaseList: any = {};
  IsSaveClicked:boolean=false;
  onSelectExtraShort(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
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
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="ExtraShort";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName="LAR";
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url1.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        } 
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        oGbThis.url1=[];
      }
        //event.target.value=null;
    }
  }

  UploadIamgeExtraShort()
  {
    
    // console.log(this.ImageExtraShort.nativeElement.files);
    // this.ImageExtraShort.nativeElement.value = "";
    // this.url1=[];
    // console.log(this.ImageExtraShort.nativeElement.files);


    console.log(this.ImageExtraShort.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImageExtraShort.nativeElement.value = "";
    oGbThis.url1=[];
    oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(),'Extra');
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetUploadImageData('ExtraShort',oGbThis.oFolderId.toString());
    

  });
  }

  url2 = [];
  onSelectExtraDamage(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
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
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="ExtraDamage";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName="LAR";
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url2.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        oGbThis.url2=[];
      }
        //event.target.value=null;
    }
  }

  UploadIamgeExtraDamage()
  {
    // console.log(this.ImageExtraDamage.nativeElement.files);
    // this.ImageExtraDamage.nativeElement.value = "";
    // this.url2=[];
    // console.log(this.ImageExtraDamage.nativeElement.files);

    console.log(this.ImageExtraDamage.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImageExtraDamage.nativeElement.value = "";
    oGbThis.url2=[];
    oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(),'Extra');
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetUploadImageData('ExtraDamage',oGbThis.oFolderId.toString());
    

  });
  }

  url3 = [];
  onSelectExtraRepacking(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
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
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="ExtraRepacking";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName="LAR";
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url3.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        oGbThis.url3=[];
      }
        //event.target.value=null;
    }
  }

  UploadIamgeExtraRepacking()
  {
    // console.log(this.ImageExtraRepacking.nativeElement.files);
    // this.ImageExtraRepacking.nativeElement.value = "";
    // this.url3=[];
    // console.log(this.ImageExtraRepacking.nativeElement.files);

    console.log(this.ImageExtraRepacking.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImageExtraRepacking.nativeElement.value = "";
    oGbThis.url3=[];
    oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(),'Extra');
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetUploadImageData('ExtraRepacking',oGbThis.oFolderId.toString());
    

  });
  }

  url4 = [];
  onSelectLarShort(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
          var reader = new FileReader();
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="Short";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName="LAR";
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url4.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        }

       
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        oGbThis.url4=[];
      }
        //event.target.value=null;
    }
  }

  UploadIamgeLarShort()
  {
    console.log(this.ImageLarShort.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImageLarShort.nativeElement.value = "";
    oGbThis.url4=[];
    oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(),'Image');
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetUploadImageData('Short',oGbThis.oFolderId.toString());
    

  });
   
  
  }

  

  url5 = [];
  onSelectLarDamage(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
          var reader = new FileReader();
          reader.onload = (event: any) => {
            console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(fileName);
            let oNewLARUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARUploadImageEmptyRecord));
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="Damage";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName="LAR";
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url4.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        oGbThis.url4=[];
      }
        //event.target.value=null;
    }
  }

  UploadIamgeLarDamage()
  {
    console.log(this.ImageLarDamage.nativeElement.files);

    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImageLarDamage.nativeElement.value = "";
    oGbThis.url5=[];
    oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(),'Image');
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetUploadImageData('Damage',oGbThis.oFolderId.toString());
    

  });
  }

  url6 = [];
  onSelectLarRepacking(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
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
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="Repacking";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oFolderId.toString();
            oNewLARUploadImageEmptyRecord.RootFolderName="LAR";
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url6.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        this.url6=[];
      }
        //event.target.value=null;
    }
  }

  UploadIamgeLarRepacking()
  {
    // console.log(this.ImageLarRepacking.nativeElement.files);
    // this.ImageLarRepacking.nativeElement.value = "";
    // this.url6=[];
    // console.log(this.ImageLarRepacking.nativeElement.files);
    console.log(this.ImageLarRepacking.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImageLarRepacking.nativeElement.value = "";
    oGbThis.url4=[];
    oGbThis.MarkAsImageUploaded(oGbThis.oFolderId.toString(),'Image');
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetUploadImageData('Repacking',oGbThis.oFolderId.toString());
    

  });
  }

  url7 = [];
  onSelectPodLar(event) {
    if (event.target.files && event.target.files[0]) {
      var filesAmount = event.target.files.length;
      let isbigFile:boolean=false;
      for (let i = 0; i < filesAmount; i++) {
        var imgsize = event.target.files[i].size;
        if (imgsize > sGbImageSize) {
          isbigFile=true;
          break;
        }
      }
      if(!isbigFile)
      {
        oGbThis.oLARListUploadImageEmptyRecord.length=0;
        for (let i = 0; i < filesAmount; i++) {
        
          var fileName=event.target.files[i].name;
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
            oNewLARUploadImageEmptyRecord.title=fileName;
            oNewLARUploadImageEmptyRecord.ImageData=event.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewLARUploadImageEmptyRecord.ImgType="POD";
            oNewLARUploadImageEmptyRecord.FolderID=oGbThis.oPODLR;
            oNewLARUploadImageEmptyRecord.RootFolderName=sGbClientCode;
            
            oGbThis.oLARListUploadImageEmptyRecord.push(oNewLARUploadImageEmptyRecord);
            oGbThis.url7.push(oNewLARUploadImageEmptyRecord);
            
          };
          reader.readAsDataURL(event.target.files[i]);
        }
      }
      else
      {
        alert('image size is greater than 500KB'); 
        event.target.value=null;
        oGbThis.url7=[];
      }
        //event.target.value=null;
    }
  }

  UploadImagePodLar()
  {
    // console.log(oGbThis.ImagePodLar.nativeElement.files);
    // oGbThis.ImagePodLar.nativeElement.value = "";
    // this.url7=[];
    // console.log(oGbThis.ImagePodLar.nativeElement.files);

    console.log(oGbThis.ImagePodLar.nativeElement.files);

    console.log(JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
  let oDataInPackets:any = {
          "UploadImages":JSON.stringify(oGbThis.oLARListUploadImageEmptyRecord)
          
        };

  oGbThis.oRestApiService.getPostApiMediaResponse(sGbPODURL,sGbPODComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity)
    oGbThis.oLARListUploadImageEmptyRecord=oGbThis.oLARListUploadImageRecord;
    oGbThis.ImagePodLar.nativeElement.value = "";
    oGbThis.url7=[];
    oGbThis.MarkAsPODUploaded();
    //console.log(this.ImageLarShort.nativeElement.files);
    oGbThis.GetPODUploadImageData('POD',oGbThis.oPODLR.toString());
    

  });
  }

MarkAsImageUploaded(foldID,type)
{
  if(type=='Extra')
  {
    let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.larextradetails);
    aoLArDataEntity.forEach(element => {
        
                  if(element.upload_path.toString()==oGbThis.oFolderId.toString())
                    {
                      if(element.IsImageUpload!=1)
                      {
                        element.IsImageUpload=1;
                      }
                    }
              });
  }
  else
  {
    let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
    aoLArDataEntity.forEach(element => {
        
                  if(element.upload_path.toString()==oGbThis.oFolderId.toString())
                    {
                      if(parseInt(element.IsImageUpload)!=1)
                      {
                        element.IsImageUpload=1;
                      }
                    }
              });
  }
}

MarkAsPODUploaded()
{
  
    let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
    aoLArDataEntity.forEach(element => {
        
                  if(element.LRNO.toString()==oGbThis.oPODLR.toString())
                    {
                      if(parseInt(element.IsPodUpload)!=1)
                      {
                        element.IsPodUpload=1;
                      }
                    }
              });
  
}

openImage(Base64Data) {
       
  const newTab = window.open();
 // newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${Base64Data.toString().replace('SafeValue must use [property]=binding: ','').replace(' (see https://g.co/ng/security#xss)','')}"></iframe>`;
 newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
}

openImagePDF(Base64Data,fname) {
      let ext= oGbThis.getFileExtension(fname);

  const newTab = window.open();
  if(ext.toLowerCase()=='pdf')
  {
  newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${Base64Data.toString().replace('SafeValue must use [property]=binding: ','').replace(' (see https://g.co/ng/security#xss)','')}"></iframe>`;
  }
  else{
    newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
  }
}
DisplayImagePDF(Base64Data,fname) {
  let ext= oGbThis.getFileExtension(fname);


if(ext.toLowerCase()=='pdf')
{
  
  return "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/4gHYSUNDX1BST0ZJTEUAAQEAAAHIAAAAAAQwAABtbnRyUkdCIFhZWiAH4AABAAEAAAAAAABhY3NwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAA9tYAAQAAAADTLQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlkZXNjAAAA8AAAACRyWFlaAAABFAAAABRnWFlaAAABKAAAABRiWFlaAAABPAAAABR3dHB0AAABUAAAABRyVFJDAAABZAAAAChnVFJDAAABZAAAAChiVFJDAAABZAAAAChjcHJ0AAABjAAAADxtbHVjAAAAAAAAAAEAAAAMZW5VUwAAAAgAAAAcAHMAUgBHAEJYWVogAAAAAAAAb6IAADj1AAADkFhZWiAAAAAAAABimQAAt4UAABjaWFlaIAAAAAAAACSgAAAPhAAAts9YWVogAAAAAAAA9tYAAQAAAADTLXBhcmEAAAAAAAQAAAACZmYAAPKnAAANWQAAE9AAAApbAAAAAAAAAABtbHVjAAAAAAAAAAEAAAAMZW5VUwAAACAAAAAcAEcAbwBvAGcAbABlACAASQBuAGMALgAgADIAMAAxADb/2wBDABALDA4MChAODQ4SERATGCgaGBYWGDEjJR0oOjM9PDkzODdASFxOQERXRTc4UG1RV19iZ2hnPk1xeXBkeFxlZ2P/2wBDARESEhgVGC8aGi9jQjhCY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2P/wAARCACxASwDASIAAhEBAxEB/8QAGwABAAIDAQEAAAAAAAAAAAAAAAQGAgMFAQf/xAA/EAEAAQMCAAkICAUEAwAAAAAAAQIDBAURBhITITFRU5HBFDJBRHODkrEiNDVDUmFxgRUjQlShM2LC8HLR4f/EABoBAQADAQEBAAAAAAAAAAAAAAABAgMEBQb/xAAnEQEAAgEDAwQBBQAAAAAAAAAAAQIRAxIhBDEyE0FRcaEUM2GB4f/aAAwDAQACEQMRAD8A+gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIeRFVzKiiLlyiOJv8ARnbfnTEav677vxBqmxMes3/jYzan+6vfGrfCeZ/ie3Vbj5y4tTKdTE4w9DS6L1KRbd3/AIX2bdX91e+NjNNUes3vjUjBxJzs61jcficpO3G2325k+/wejj12sTOs5F+3EzVa24tXN1dJF5n2Vt0laTib/hZpiuPWbvxsZm5HrN341UwtFs5OneWZGdRjUcpNvaqjfn/XdE1LSL+n02666rdyzd8y5bnemU75+Efpa527ufpd7d69br40Xarm3TTVVvvDpWL1u/bi5bqiYn/CjZPBvCxbvJZGs2rVe2/Fqtc/zV27RTTcqppq40RMxFXWTfHeEV6WL+Nvw+vD47NMPoHAX7Bn21XyhNbZU1en9OM5WMBdzAAAAAAAAAAAAAAAAAAAAAAAACNV9e6Pu/FJRp+v+78QVThP9q+7j5y40uzwn5tW93Hzlxqpjrhy38pfQdN+zVN0D7bxf/KflLqVXtN0zVsnNnKru5MTVtZpomNpnrnocTTsujCz7WRXHGptzvMRPPPM0Z+RTk5l6/TzRcqmqImehMTiFNTS36nPbDo3OfgdTPXmf8ZZUTXVwLq5TfanK2t79XN0fvu14WqYFvSvIc3GrvUxcm5HFr4vPtsjanq/ltu1j2rVGPi2fMt0zvz9cytmGW20zjHvl0+FVGnTqlc5F3JpvcnG0UURNPRzc+6qy6Wu6jb1PUJybdM0UzTFO1U8/M5kzHXCJnMr6VdtIiXkr7wE+wZ9tV8oUGao64WngbqEYuPNuqvmqrn6E+n9PzWp3c3V+C8jGium5RFdE70z0SybPNAAAAAAAAAAAAAAAAAAAAAAAAEefr3u/FIR/X/d+IImfo2Nn3uVuxPG223hFngvhenjd7uCMQvGpeOIlwZ4LYP+7vacrg7p2NjXL9cTxbdM1TzrHsg61am7o+XRHTNqZ8UTELVvabREzKqYGnWL+JYzL2NFOPeu8n9GZ3o3naKp/LfmdieCmB+Ge9nwZrs3eDdm3d2mmKptzE+mZq3j5w7mxWIwvrXmLzEe0q9PBTT/AMM97GeCen/gnvWKYYzCcQx32+Vdngnp/wCCe9PwtMx8HHmzaojiVTvMTz7ujMMZgwibTPeXmmxFNq5THRFyYj/CYiYHmXfaz4JaUAAAAAAAAAAAAAAAAAAAAAAAACP697vxSEf173fiDeAAwvW6b1mu1V5tdM0z+ks3kzERMzO0R0yCj8HL12NQx9LrpmIs5FdyqNuiYpmPmu+yhYWrWrPCu5mUURRjX7k0TO3on+rviJlfumN46FKdnZ1kTuiZjvDF5sy2F3GwmGMw2bPJgGrB8297WfBKRcLove1nwSgAAAAAAAAAAAAAAAAAAAAAAAAEf173fikI/r3u/EEgAHjicK9Q8j0ubVuf52T9CmI6dvTP/et25naN5VPCpnX+EtzMqjfExOajfomfR/7Vt8N9CsZ327Q3VcGor4NW8XaIy6f5sVf7p6af025v2beDGr1XqP4dmRNGXY+jHG6aojxh1srU8HEmYyMq1RMeiaufuVrWr+DqdyjI0+zmTlx5l6zZmImY6ImZ270Tx2bUm2rE1vHE85+FweKfXwm1XT8ei1m4MRe9Fy5vEVft/wDUvH1XXsy3FeNi4VynrpuRP/JO6GU9NeIzOMfayPNnBr1PXMOnls3TbdVinz5tV71RHX0y78c8RPWmJyyvSatOF0Xvaz4JKNh/f+1nwSUqAAAAAAAAAAAAAAAAAAAAAAAACP697vxSEf173fiCQ8mdo3l5crptW6rlyqKaKYmapn0Qrn8QnPi7qGVVVZ0qx/p2+ib9XXP5fkiZw0ppzblv4VahVZwacPG+lkZc8SmKeeeL6e/oaNO4OZVGFTjZWbVas77zax/o8aZ6d6umfk84P2Lup59zWsunannpx6J6KY6Ob/vWsysRnlte86UenX+/v/EDE0bTsOYmzi2+PE78eqONVv8ArPOnRERG0RtD0Xc02m3My13rNrItzbvW6blE9NNUbw4V/gni8ryuDkXsSuOeOJVMxH6en/KwCJiJWpqXp4y4mJpeq25poyNXruWI6aYojjVflxp53bAiMIvebTmUfD+/9rPgko2H9/7WfBJSqAAAAAAAAAAAAAAAAAAAAAAAANHr3u/FvRa7lFvN3rqimJt9Mzt6QR9fwr+oaTdx8auKblW07T/Vt6HEjRNR1K9ZtZlunDwMfbiWaa4qmY/b0/nPWs/lWP21v4oPKsftrfxQrNYltTWtSuIZ27dFq3Tbt0xTRTERTERzRDNp8qx+2t/FB5Vj9tb+KFmLcNPlWP21v4oPKsftrfxQDc8avKsftrfxQeVY/bW/igG0avKsftrfxQeVY/bW/igGGH9/7WfBJRcKYqi9NMxMTdnaY/ZKAAAAAAAAAAAAAAAAAAAAAAAAAY1UU1edTE/rDIBhyVvs6e45K32dPczAYclb7OnuOSt9nT3MwGHJW+zp7jkrfZ09zMBhyVvs6e45K32dPczAYclb7OnuOSt9nT3MwHlNMUxtTERH5Q9AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH//Z"

}
else{
return Base64Data
}
}


  @Input() name: string;

  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = $("body")[0].scrollTop;
     if(this.menuElement.first.nativeElement.scrollHeight+100 <= windowScroll)
     {
        this.sticky = true;
     } 
     else 
     {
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

callGetUploadImageData(eve)
{
  oGbThis.oFolderId=eve.upload_path;
  oGbThis.GetUploadImageData('Short',eve.upload_path);
  oGbThis.GetUploadImageData('Damage',eve.upload_path);
  oGbThis.GetUploadImageData('Repacking',eve.upload_path);
 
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

callGetPODUploadImageData(eve)
{
  oGbThis.oPODLR=eve.LRNO;
  oGbThis.GetPODUploadImageData('POD',oGbThis.oPODLR);

  // if(eve.IsPodUpload!=1)
  //   {
  //     if(oGbThis.PodLarslides.length > 0)
  //     {
  //       eve.IsPodUpload=1;
  //     }
      
  //   }
 
}

callGetExtraUploadImageData(eve)
{
  oGbThis.oFolderId=eve.upload_path;
  oGbThis.GetUploadImageData('ExtraShort',eve.upload_path);
  oGbThis.GetUploadImageData('ExtraDamage',eve.upload_path);
  oGbThis.GetUploadImageData('ExtraRepacking',eve.upload_path);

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

  if(oGbThis.oLARDataEntity.larhead.PenalityAmt=='')
  {
  oGbThis.oLARDataEntity.larhead.PenalityAmt=0;
  }
}


GetUploadImageData(imgtype,folderID): void {

  let lReadyToCallApi = false, sContext = 'GetUploadImage';
  let oDataInPackets:any = {
          "FolderID":folderID,
          "ImageType": imgtype,
          "RootFolderName":"LAR"
        };
        oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL,sGbMediaComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
  //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {
    
    let oDataEntity: any = {};
    oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
    console.log("img : "+oDataEntity);
   // oGbThis.Larshortslides=[];
   if(imgtype=='Short')
   {
    oGbThis.Larshortslides.length=0;
   }
   else if(imgtype=='Damage')
    {
     oGbThis.Lardamageslides.length=0;
    }
    else if(imgtype=='Repacking')
      {
       oGbThis.Larrepackingslides.length=0;
      }
      else if(imgtype=='ExtraShort')
        {
         oGbThis.Extrashortslides.length=0;
        }
        else if(imgtype=='ExtraDamage')
         {
          oGbThis.Extradamageslides.length=0;
         }
         else if(imgtype=='ExtraRepacking')
           {
            oGbThis.Extrarepackingslides.length=0;
           }
   
    if(oDataEntity!=null)
      {
        if(oDataEntity.MEDIAImagesList!=null)
          {
            if(oDataEntity.MEDIAImagesList.length > 0)
              {
                for(let i=0;i<oDataEntity.MEDIAImagesList.length;i++)
                  {
                     var dd={image: "data:image/jpeg;base64,"+oDataEntity.MEDIAImagesList[i].URL+"", description: ""+oDataEntity.MEDIAImagesList[i].Name+""};
                   if(imgtype=='Short')
                   {
                     oGbThis.Larshortslides.push(dd);
                   }
                   else if(imgtype=='Damage')
                    {
                      oGbThis.Lardamageslides.push(dd);
                    }
                   
                      else if(imgtype=='Repacking')
                        {
                         oGbThis.Larrepackingslides.push(dd);
                        }
                        else if(imgtype=='ExtraShort')
                          {
                            oGbThis.Extrashortslides.push(dd);
                          }
                          else if(imgtype=='ExtraDamage')
                           {
                             oGbThis.Extradamageslides.push(dd);
                           }
                          
                             else if(imgtype=='ExtraRepacking')
                               {
                                oGbThis.Extrarepackingslides.push(dd);
                               }
                  }
                  //this.preloadImages4();
              }

          }
    }
  });
  }

   getFileExtension(filename)
  {
    var ext = /^.+\.([^.]+)$/.exec(filename);
    return ext == null ? "" : ext[1];
  }
  GetPODUploadImageData(imgtype,folderID): void {

    let lReadyToCallApi = false, sContext = 'GetUploadImage';
    let oDataInPackets:any = {
            "FolderID":folderID,
            "ImageType": imgtype,
            "RootFolderName":sGbClientCode
          };
          oGbThis.oRestApiService.getPostApiMediaResponse(sGbPODURL,sGbPODComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
    //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {
      
      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : "+oDataEntity);
     // oGbThis.Larshortslides=[];
     if(imgtype=='POD')
     {
      oGbThis.PodLarslides.length=0;
     }
     
     
      if(oDataEntity!=null)
        {
          if(oDataEntity.PODImagesList!=null)
            {
              if(oDataEntity.PODImagesList.length > 0)
                {
                  for(let i=0;i<oDataEntity.PODImagesList.length;i++)
                    {

                      let fnameext:string=oGbThis.getFileExtension(oDataEntity.PODImagesList[i].Name);
                      if(fnameext.toLowerCase()=="pdf")
                      {
                        //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
                        let nm='data:application/pdf;base64,'+oDataEntity.PODImagesList[i].URL;
                        let srcf=oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
                        var dd={image: srcf, description: ""+oDataEntity.PODImagesList[i].Name+""};
                        console.log(srcf);
                        if(imgtype=='POD')
                        {
                          oGbThis.PodLarslides.push(dd);
                        }
                      }
                      else
                      {
                        var dd1={image: "data:image/jpeg;base64,"+oDataEntity.PODImagesList[i].URL+"", description: ""+oDataEntity.PODImagesList[i].Name+""};
                        if(imgtype=='POD')
                        {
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

  SaveUploadImageData(imgtype,folderID): void {

    let lReadyToCallApi = false, sContext = 'GetUploadImage';
    let oDataInPackets:any = {
            "FolderID":folderID,
            "ImageType": imgtype
          };
  
    oGbThis.oRestApiService(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
      
      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : "+oDataEntity)
    
    });
    }
  ngOnInit(): void {
    //this.isLoading = true;
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      if(params['GDMID']!=null)
        {
          sGbGDMId= params['GDMID'];
          if(sGbGDMId=="-1")
            {
              sGbGDMId='';
            }
        }
        else
        {
          sGbGDMId='';
        }
      oGbThis.getLarEntryPageData();
    });
  }
  LAREntrySave(): void {
    if  (oGbThis.IsSaveClicked === true) return;

    if(oGbThis.oLARDataEntity.larhead.UnloadingComplete=='0000-12-31')
      {
        oGbThis.oLARDataEntity.larhead.UnloadingComplete='0001-01-01T00:00:00';
      }
  let sValidationsFailedMsg: string = oGbThis.LARError();

        if (sValidationsFailedMsg.length > 0) {
          //oGbThis.oUxMsgService.showUxMessage(MsgType.Error, `${sValidationsFailedMsg}.  Cannot save DRS.`, oGbThis);
          ManageMsgPanel.showScreenMessage('error', `${sValidationsFailedMsg}.  Cannot save LAR.`, oGbThis);
        } 
        else
        {
          ManageMsgPanel.showScreenMessage('error', "", oGbThis);
          let sUserEntryLAREntityGraph:string = JSON.stringify(oGbThis.oLARDataEntity), 
          oDataInPackets:any = { "saveLAREntityGraphMain": sUserEntryLAREntityGraph },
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
            if (confirm("Are you sure you want to Save LAR Entry?")) {
              oGbThis.IsSaveClicked = true;
              oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {      
                oGbThis.IsSaveClicked = false;
                if (oApiResponse.Result < 0) {
                  ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
                }
                else if (lIsNewDataEntity) {
                 
                  if(sGbGDMId!=null)
                  {
                    if(sGbGDMId!='')
                      {
                         oGbThis.oLARDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                         alert(oApiResponse.DataOutPackets["StatusMsg"]);
                      }
                      else
                      {
                        
                        //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
                        oGbThis.oLARDataEntity = oGbThis.oLARDataEntityEmpty;
                        ManageLarGcDataActions.reloadAllComboData();
                       
                      
                     //   oGbThis.setupLoad();
                        //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
                      }
                  }
                  else
                  {
                   // oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', true);
                   // oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
                    oGbThis.oLARDataEntity = oGbThis.oLARDataEntityEmpty;
                    ManageLarGcDataActions.reloadAllComboData();
                 
                   // oGbThis.setupLoad();
                    //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', oApiResponse.DataOutPackets["StatusMsg"],['ok']);
                  }
                  //ManageLarGcDataActions.reloadAllComboData();
                  oGbThis.setupLoad();
                  if(sGbGDMId!=null)
                    {
                      if(sGbGDMId!='')
                      {
                        let sRoutePath: string = "ParkDispatch";   

                        oGbThis.oRouter.navigate([sRoutePath], { queryParams:
                          { LegacySessionId: sGbLegacySessionId },
                          queryParamsHandling :null}
                        );

                        
                      }
                    }
                  //oGbThis.SetPurchasechargeValue();
                  ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                  //oGbThis.oTotal=0;
                  oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', true);
                }
                else 
                {
                  oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
                  oGbThis.oLARDataEntity= JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
                  ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
                  //oGbThis.SetPurchasechargeValue();
                  oGbThis.setupLoad();
                  
                } 
              }); 
            }
          // }
          // else
          // {
          //   alert("LAR of GDM ID { "+oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text+" } already process.")
          // }

        }
      }
  LARError():string{
  
    let strString: string="";
    let isval: boolean=true;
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
  
     if(oGbThis.oLARDataEntity.larhead.UnloadDate=="" )
        {
    
            isval=false;
            strString= "{Please select unload start date.}"; 
      
    }
    else if(oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code==-1)
      {
        isval=false;
        strString="{Please Enter GDM.}"; 
        //ManageMsgPanel.showScreenMessage('error', "Errors Found:  "+strString, oGbThis);
      }
   
      if(strString.length < 1)
        {
          if(oGbThis.oLARDataEntity.larhead.is_edit==1)
          {
              if(oGbThis.oLARDataEntity.larhead.UnloadingComplete < oGbThis.oLARDataEntity.larhead.UnloadDate)
              {
                strString="{Please Enter unload complete date greater that unload start date.}"; 
              }
          }
        }
    
  
    if(strString.length < 1)
    {
  
      if(!ManageLarGcDataActions.isLARContainsAtLeastOneGC())
      {
        isval=false;
        strString="{Please select alteast one GDM}";
      }
    }
  
    if(strString.length < 1)
    {
  
      let aoLArDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);
      aoLArDataEntity.forEach(element => {
          if (strString.length < 1) {
                //if(oGbThis.oSettlementDataEntity.SettlementHead.settlement_by==1)
                {
                  
                  
                    if(element.lar_details_del_type2app_elm.Code <= 0)
                      {
                        strString="{Please select Delivery Type.}";
                      }
                     
                      if (strString.length < 1) 
                    {
                      // if(parseFloat(element.good_qty_rec) == 0)
                      //   {
                      //     strString="{Please input Recieved quantity.}";
                      //   }else
                         if(!(parseFloat(element.qty_disp)>=parseFloat(element.good_qty_rec)))
                          {
                            strString="{Recieved quantity should be less than or equal to dispatch Quantity .}";
                           
                          }
                      else if(parseFloat(element.good_qty_rec)<parseFloat(element.bad_qty_rec))
                        {
                          strString="{Damage quantity should be less than or equal to Recieved quantity.}";
                          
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
    //oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', 'oApiResponse.DataOutPackets["StatusMsg"]',['ok']);
    let lReadyToCallApi = false, sContext = 'getLAREntryPageData';
    let oDataInPackets:any = {
            "AppVariableNames":"LGT_IS_SHOW_CONSINEE_ROUTE,JWF_GST_STATE_COMPARE,JWF-BUS-ACC-STATE,LGT_GDM_PRINT_URL,LarImageUpload,PODApiUrl,MediaApiUrl,ClientCode,LarImageUploadsize,UPDATETRANSPORTER_EWAYBILLUTILITY",
            "AppListRefNames": "LR_PAYMENT_TYPES,GDM_STATE,GDM_OPS_STATUS,VEHICLE_OWNER_TYPE,VASULI_MEMO_TYPE,GDM_TYPE,LAR_ITEM_STATUS,DELIVERY_TYPE,LAR_STATUS,PACKAGING_TYPES,ITEM_LIST",
            "EntityRowId": sGbEntityRowId,
            "GDMID": sGbGDMId
          };
  
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oLARDataEntityEmpty = JSON.parse(oApiResponse.DataOutPackets["LAREmptyEntity"]);
      oGbThis.oLARDataEntity = JSON.parse(oApiResponse.DataOutPackets["LARDataEntity"]);
      oGbThis.oLARDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARDetailEmptyRecord"]);
      oGbThis.oLARExtraEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARExtraEmptyRecord"]);
      oGbThis.oLARUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARUploadImageEmptyRecord"]);
      oGbThis.oLARImagesListEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARImagesListEmptyRecord"]);
      oGbThis.oLARListUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["LARListUploadImageEmptyRecord"]);
      oGbThis.oLARListUploadImageRecord = JSON.parse(oApiResponse.DataOutPackets["LARListUploadImageEmptyRecord"]);
      
      oGbThis.oDropdownCaseList=JSON.parse(oApiResponse.DataOutPackets["DropdownCaseList"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
       oGbThis.setupLoad();
      //oGbThis.oLocalStorageService.saveData("LegacySessionData",JSON.stringify(oSessionData));
  
    });
    
  }
setupLoad():void{

  

  sGbPODURL=oGbThis.oAppVariables['PODAPIURL'];
  sGbMediaURL=oGbThis.oAppVariables['MEDIAAPIURL'];
  sGbClientCode=oGbThis.oAppVariables['CLIENTCODE'];
  sGbImageSize=parseInt(oGbThis.oAppVariables['LARIMAGEUPLOADSIZE']);

  oGbThis.IsPostDone=oGbThis.oLARDataEntity.larhead.is_edit;
      oGbThis.IsLAROKDone=oGbThis.oLARDataEntity.larhead.LarNotOk;
      
      if(oGbThis.IsPostDone==1)
        {
          oGbThis.ISVarFinal=true;
        }

        if(oGbThis.IsLAROKDone==1)
          {
            oGbThis.ISLAROK=true;
          }
  
      if(oGbThis.oLARDataEntity.larhead.RowId!="-1")
        { 
          if(oGbThis.oLARDataEntity.larhead.PenalityAmt=='')
          {
            oGbThis.oLARDataEntity.larhead.PenalityAmt=0;
          }
          if(oGbThis.oLARDataEntity.larhead.UnloadDate !=null)
            {
            var date = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString())
            oGbThis.oLARDataEntity.larhead.UnloadDate =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10);  
            }
            if(oGbThis.oLARDataEntity.larhead.UnloadingComplete !=null)
              {
              var date = new Date(oGbThis.oLARDataEntity.larhead.UnloadingComplete.toString())
              oGbThis.oLARDataEntity.larhead.UnloadingComplete =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10);  
              }
            //oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
        }
        else
        {
          console.log("Emptyrecord",oGbThis.oLARDataEntityEmpty);
          oGbThis.oLARDataEntity.larhead.PenalityAmt=0;
          oGbThis.oLARDataEntity.larhead.UnloadDate =(new Date()).toISOString().substring(0,10);
          oGbThis.oLARDataEntity.larhead.UnloadingComplete =(new Date()).toISOString().substring(0,10);
        }
        if(oGbThis.oLARDataEntity.larhead.RowId=="-1")
        {
          if(sGbGDMId)
          {
            oGbThis.GetGDMData(oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code);
          }
        }
        oGbThis.setupLarEnableDisableDataMatrix();
      
}

  private getReferenceCode(value: any): string {
    if (value === null || value === undefined) {
      return '';
    }

    if (typeof value === 'object') {
      return this.getReferenceCode(value.Code ?? value.code ?? value.RowId ?? value.row_id);
    }

    return value.toString();
  }

  private hasLarDetailForGdmDetail(gdmDetailRowId: any): boolean {
    const sGdmDetailRowId = this.getReferenceCode(gdmDetailRowId);
    if (!sGdmDetailRowId) {
      return false;
    }

    const aLarDetails = this.oLARDataEntity?.lardetails || [];
    return aLarDetails.some(oLarDetail =>
      this.getReferenceCode(oLarDetail?.lar_details2gdm_details) === sGdmDetailRowId
    );
  }

  LAROKChange(values:any):void {
    
    console.log('LAROKChange',values.currentTarget.checked);
    if(values.currentTarget.checked)
    {
     
      oGbThis.oLARDataEntity.larhead.LarNotOk = 1;
      
    }
    else
    {
      oGbThis.oLARDataEntity.larhead.LarNotOk = 0;
    }
  }

  LARFinalChange(values:any):void {
    console.log('LARFinalChange',values.currentTarget.checked);
    if(values.currentTarget.checked)
    {
     
      oGbThis.oLARDataEntity.larhead.is_edit = 1;
      
    }
    else
    {
      oGbThis.oLARDataEntity.larhead.is_edit = 0;
    }
  }

  LARUnloadChange(values:any):void {
    //console.log(values.currentTarget.checked);
  
     
    var date = new Date();
    date = new Date(oGbThis.oLARDataEntity.larhead.gdm_eta.toString());
  
   
     var Cdate = new Date();
     Cdate = new Date(oGbThis.oLARDataEntity.larhead.GDMCreate.toString());
     
               
               oGbThis.oLARDataEntity.larhead.gdm_eta =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10); 
              
   
               var Repdate = date;
               var crtdate = Cdate;
              
               let PlanTrasmitDaysdays = Math.floor((Repdate.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
               var unloadingStart = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString());
               let transmitDelay = 0
               let ActualTrasmitDaysdays = Math.floor((unloadingStart.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
               if(ActualTrasmitDaysdays > PlanTrasmitDaysdays)
                 {
                   transmitDelay=ActualTrasmitDaysdays-PlanTrasmitDaysdays;
                 }
                 oGbThis.oLARDataEntity.larhead.PlannedTransitDays=PlanTrasmitDaysdays;
                 oGbThis.oLARDataEntity.larhead.transit_days=ActualTrasmitDaysdays;
                 oGbThis.oLARDataEntity.larhead.TransitDelay=transmitDelay; 
      
    
  }

  GetGDMData(LRID:number):void{
    const sGdmRowId = oGbThis.getReferenceCode(LRID);
    if (!sGdmRowId || sGdmRowId === '-1' || sGdmRowId === '0') {
      return;
    }

    if (oGbThis.isGdmDetailsLoadInProgress && oGbThis.pendingGdmDetailsRowId === sGdmRowId) {
      return;
    }

    oGbThis.isGdmDetailsLoadInProgress = true;
    oGbThis.pendingGdmDetailsRowId = sGdmRowId;
    console.log("LRID",LRID);
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let lReadyToCallApi = false, sContext = 'GetGDMData';
    let oDataInPackets:any = { 
            "GDMID": sGdmRowId
          };
  
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
     
      oGbThis.oGDMData = JSON.parse(oApiResponse.DataOutPackets["GDMData"]);
      oGbThis.oLARDataEntity.lardetails = oGbThis.oLARDataEntity.lardetails || [];


      oGbThis.oGDMData.forEach(oSelectedLr => {
        if (oGbThis.hasLarDetailForGdmDetail(oSelectedLr.GDMDt_rowId)) {
          return;
        }
       

        let oNewLARDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oLARDetailEmptyRecord));

      oNewLARDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oNewLARDetailEmptyRecord.qty_disp = oSelectedLr.item_qty;
      


      oNewLARDetailEmptyRecord.CreateDate = (new Date()).toISOString().substring(0,10);

      oNewLARDetailEmptyRecord.lar_details2gdm_head = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code;
      oNewLARDetailEmptyRecord.lar_details2gdm_details = oSelectedLr.GDMDt_rowId;
      oNewLARDetailEmptyRecord.upload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
      //oNewLARDetailEmptyRecord.rpkupload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
      oNewLARDetailEmptyRecord.LRNO = oSelectedLr.lr_id;
      oNewLARDetailEmptyRecord.LrConsinee_Route = oSelectedLr.consinee_route;
      oNewLARDetailEmptyRecord.LrConsinee = oSelectedLr.consinee;
      oNewLARDetailEmptyRecord.GDMNO = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text;
      oNewLARDetailEmptyRecord.InvoiceNo = oSelectedLr.invoice_no;
      oNewLARDetailEmptyRecord.PackageType.Code=oSelectedLr.PackageType.Code;
      oNewLARDetailEmptyRecord.PackageType.Text=oSelectedLr.PackageType.Text;
      oNewLARDetailEmptyRecord.Item.Code=oSelectedLr.Item.Code;
      oNewLARDetailEmptyRecord.Item.Text=oSelectedLr.Item.Text;
      var Case = oGbThis.oDropdownCaseList.find(x => x.RefText === 'Open')
      oNewLARDetailEmptyRecord.lar_item_status2app_elm.Code=Case.Code;
      oNewLARDetailEmptyRecord.lar_item_status2app_elm.Text=Case.Text;
      let oGodownDelivery : any = oGbThis.oAppDataLists.DELIVERY_TYPE.find(x => x.RefText === 'GODOWN_DELIVERY');
      oNewLARDetailEmptyRecord.lar_details_del_type2app_elm.Code=oGodownDelivery.Code;
      oNewLARDetailEmptyRecord.lar_details_del_type2app_elm.Text=oGodownDelivery.Text;
      oNewLARDetailEmptyRecord.good_qty_rec = oSelectedLr.item_qty;
      oNewLARDetailEmptyRecord.bad_qty_rec = 0;
      oNewLARDetailEmptyRecord.ShortQuantity = 0;
      oNewLARDetailEmptyRecord.IsImageUpload = 0;
      oNewLARDetailEmptyRecord.Remark = '';
      oNewLARDetailEmptyRecord.IsPodUpload = oSelectedLr.is_pod_upload;
        oGbThis.oLARDataEntity.lardetails.push(oNewLARDetailEmptyRecord);  


        var date = new Date();
         date = new Date(oSelectedLr.reporting_date.toString());
       
        
          var Cdate = new Date();
          Cdate = new Date(oSelectedLr.create_date.toString());
          oGbThis.oLARDataEntity.larhead.GDMCreate=oSelectedLr.create_date.toString();
                    
                    oGbThis.oLARDataEntity.larhead.gdm_eta =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10); 
                   
        
                    var Repdate = date;
                    var crtdate = Cdate;
                   
                    let PlanTrasmitDaysdays = Math.floor((Repdate.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
                    var unloadingStart = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString());
                    let transmitDelay = 0
                    let ActualTrasmitDaysdays = Math.floor((unloadingStart.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
                    if(ActualTrasmitDaysdays > PlanTrasmitDaysdays)
                      {
                        transmitDelay=ActualTrasmitDaysdays-PlanTrasmitDaysdays;
                      }
                      oGbThis.oLARDataEntity.larhead.PlannedTransitDays=PlanTrasmitDaysdays;
                      oGbThis.oLARDataEntity.larhead.transit_days=ActualTrasmitDaysdays;
                      oGbThis.oLARDataEntity.larhead.TransitDelay=transmitDelay; 

                      oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
        
        
      });

      oGbThis.isGdmDetailsLoadInProgress = false;
      oGbThis.pendingGdmDetailsRowId = '';

      

      //oGbThis.oAppLrDataLists= oGbThis.oLRData;
      
     // $("input[name='TemposheetNo_input']").val('');
      //$("input[name='TemposheetNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
     // $("input[name='TemposheetNo_input']").focus(); 
      
    });
    oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
  }

  filterDelOfType(){
    
      return oGbThis.oAppDataLists.DELIVERY_TYPE.filter(x => x.RefText === 'PLEASE SELECT'|| x.RefText === 'DIRECT_DELIVERY' || x.RefText === 'GODOWN_DELIVERY');
    
    
  }

  CheckLRData(LRID:string,InvoiceNO:string):void{
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let lReadyToCallApi = false, sContext = 'CheckLRData';
    let oDataInPackets:any = { 
            "LRID": LRID.toString(),
            "InvoiceNO": InvoiceNO.toString()
          };
  
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
     
      oGbThis.oGDMData = JSON.parse(oApiResponse.DataOutPackets["LRData"]);


      oGbThis.oGDMData.forEach(oSelectedLr => {
       
        if(parseInt(oSelectedLr.isExists)==1)
          {
            oGbThis.oELRNO=oSelectedLr.lr_id;
            oGbThis.oEInvoice=oSelectedLr.invoice_no;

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
            oNewLARExtraEmptyRecord.upload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
            //oNewLARDetailEmptyRecord.rpkupload_path = (Date.now() + ( (Math.random()*100000).toFixed())).toString();
            oNewLARExtraEmptyRecord.LRNO = oGbThis.oELRNO;
            //oNewLARExtraEmptyRecord.upload_path = '';
            oNewLARExtraEmptyRecord.GDMNO = oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text;
            oNewLARExtraEmptyRecord.lar_extraitem2app_elm.Code=oGbThis.oEItemCode;
            oNewLARExtraEmptyRecord.lar_extraitem2app_elm.Text=oGbThis.oEItemText;
            oNewLARExtraEmptyRecord.lar_extrapkgtype2app_elm.Code=oGbThis.oEPkgTypeCode;
            oNewLARExtraEmptyRecord .lar_extrapkgtype2app_elm.Text=oGbThis.oEPkgTypeText;
            
            var Case = oGbThis.oDropdownCaseList.find(x => x.RefText === 'Open')
            oNewLARExtraEmptyRecord.lar_extraitem_status2app_elm.Code=Case.Code;
            oNewLARExtraEmptyRecord.lar_extraitem_status2app_elm.Text=Case.Text;
            
           
            oGbThis.oLARDataEntity.larextradetails.push(oNewLARExtraEmptyRecord);

            oGbThis.oELRNO='';
            oGbThis.oEInvoice='';
            oGbThis.oERemark='';
            oGbThis.oEItemCode=-1;
            oGbThis.oEItemText='';
            oGbThis.oEPkgTypeCode=-1;
            oGbThis.oEPkgTypeText='';
            oGbThis.oERQty=0;
            oGbThis.oEDQty=0;
           
  $("input[name='Item_input']").val('');
      $("input[name='Item_input']").parent().find(".k-clear-value").addClass('k-hidden');
   
       $("input[name='Pkgtype_input']").val('');
      $("input[name='Pkgtype_input']").parent().find(".k-clear-value").addClass('k-hidden');
     $("input[name='LRNo']").focus(); 
          }
          else
          {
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


  CheckGDMLAR(GDMID:string):boolean{
    let ret :boolean=true;
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    let lReadyToCallApi = false, sContext = 'CheckGDMLAR';
    let oDataInPackets:any = { 
            "GDMID": GDMID.toString()
            
          };
  
    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function(oApiResponse: any) {          
     
      let resp :string=oApiResponse.DataOutPackets["isExist"].toString();

      if(resp=="1")
      {
        ret=false;
      }

      
    });

    return ret;
    //oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', false);
  }

  ValChange(values:any):void {

    let oShortQuantity : number=0;
     if(!(parseFloat(values.qty_disp)>=parseFloat(values.good_qty_rec)))
      {
        alert("{Recieved quantity should be less than or equal to dispatch Quantity .}");
        values.good_qty_rec=0;
      }
      else{

      
    
      if(parseFloat(values.good_qty_rec)>=parseFloat(values.qty_disp))
        {
          oShortQuantity=parseFloat(values.good_qty_rec)-(parseFloat(values.qty_disp) );
        }
        else
        {
          oShortQuantity=parseFloat(values.qty_disp)-(parseFloat(values.good_qty_rec) );
        }
      } 
      values.ShortQuantity=oShortQuantity;
      oGbThis.DamageChange(values)
    }
  
    DamageChange(values:any):void {

    
      
      let oShortQuantity : number=0;
      if(parseFloat(values.good_qty_rec)< parseFloat(values.bad_qty_rec))
        {
          alert("Damage quantity should be less than or equal to Recieved quantity");
          values.bad_qty_rec=0;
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
    $('label#SingleGcNoToAdd_label').css('pointer-events','none');
    $('label#SingleGcNoToAdd_label').css('opacity','0.3');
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
  
    if (!lDataSelected) { sSearchDataConfigId = "ignore processing";  }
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
                oGbThis.oEItemText= aSelectedRecords[0].Text;
    
              sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Supervisor);
              
              break;

              case 'SelectCommonPkgList':
               oGbThis.oEPkgTypeCode = aSelectedRecords[0].Code;
                oGbThis.oEPkgTypeText= aSelectedRecords[0].Text;
      
                sShowInDebug = JSON.stringify(oGbThis.oLARDataEntity.larhead.Supervisor);
                
                break;
          
          case 'SelectGDMForLAR':
            if(oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code < 0)
              {
            oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code = aSelectedRecords[0].Code;
            oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Text = aSelectedRecords[0].Text;
            // oGbThis.oLARDataEntity.larhead.gdm_eta=aSelectedRecords[0].reporting_date;
            oGbThis.oLARDataEntity.larhead.lar_lhs2lhs_head=aSelectedRecords[0].LHSHEADID;
            //var date = new Date(aSelectedRecords[0].reporting_date.toString());
//             var date = new Date();
// var rpd=aSelectedRecords[0].reporting_date.split(' ');
// if(rpd.length > 0)
//   {
//     var rpdsplt=rpd[0].split('-');
//     date=new Date(rpdsplt[2]+'-'+rpdsplt[1]+'-'+rpdsplt[0]);
//   }

//   var Cdate = new Date();
//   var crd=aSelectedRecords[0].create_date.split(' ');
//   if(crd.length > 0)
//     {
//       var crdsplt=crd[0].split('-');
//       Cdate=new Date(crdsplt[2]+'-'+crdsplt[1]+'-'+crdsplt[0]);
//     }
            
//             oGbThis.oLARDataEntity.larhead.gdm_eta =new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0,10); 
//             //var Cdate = new Date(aSelectedRecords[0].create_date.toString());

//             var Repdate = date;
//             var crtdate = Cdate;
           
//             let PlanTrasmitDaysdays = Math.floor((Repdate.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
//             var unloadingStart = new Date(oGbThis.oLARDataEntity.larhead.UnloadDate.toString());
//             let transmitDelay = 0
//             let ActualTrasmitDaysdays = Math.floor((unloadingStart.getTime() - crtdate.getTime()) / 1000 / 60 / 60 / 24);
//             if(ActualTrasmitDaysdays > PlanTrasmitDaysdays)
//               {
//                 transmitDelay=ActualTrasmitDaysdays-PlanTrasmitDaysdays;
//               }
//               oGbThis.oLARDataEntity.larhead.PlannedTransitDays=PlanTrasmitDaysdays;
//               oGbThis.oLARDataEntity.larhead.transit_days=ActualTrasmitDaysdays;
//               oGbThis.oLARDataEntity.larhead.TransitDelay=transmitDelay;  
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
    if(oGbThis.oELRNO!='' || oGbThis.oEInvoice!='')
      {
        if( parseInt(oGbThis.oERQty) > 0)
        {
        if( parseInt(oGbThis.oERQty)>= parseInt(oGbThis.oEDQty))
          {
            if(parseInt(oGbThis.oEItemCode)> 0)
              {
                if(parseInt(oGbThis.oEPkgTypeCode)> 0)
                  {

                    oGbThis.CheckLRData(oGbThis.oELRNO,oGbThis.oEInvoice);
                   
                  }
                  else
                  {
                  alert("Please select Packaging type.");
                  }

              }
              else
              {
              alert("Please select Item type.");
              }
          }
          else
          {
            alert("Damage Quantity should be less than or equal to Recieved Quntity.");
          }
        }
        else
        {
          alert("Please input Recieved Quntity greater than 0.");
        }
      }
      else
      {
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
    oGbThis.oComboDialogService.enableOrDisableComboInputs('Loader,Supervisor,GDMNo', ((oGbThis.nEnableCounter % 2) === 1 ? true: false));
  }
  
  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
  
  }
  
  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageLarGcDataActions.removeSelectedGcFromLarEntity(sTargetId);
  }
  
  onClickBackToLarViewList(oEvent: any) {
    let sRoutePath: string = "LARList";
    oGbThis.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: sGbLegacySessionId },  queryParamsHandling :null}
    );
  }
  
  /* Setup called from page load to initialize global matrix with one entry for each control to enable/disable control */
 setupLarEnableDisableDataMatrix(): void {
  oGbLarEnableDisableDataMatrix = {
   
    "LARImage" : new EnableDisableEntry(ControlType.Html, "(ImageShow=='TRUE')? false : true"),
    "GDMNO" : new EnableDisableEntry(ControlType.TelrikJqCombo, "(oGbThis.IsPostDone == 1) || (oGbThis.oLARDataEntity.larhead.Lar_gdm2gdm.Code > 0 )? true : false"),
    "Save": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone == 1)  ? true : false"),
   
    
  };    
}

  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLarEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbLarEnableDisableDataMatrix[sControlId], 
      lTelrikEnableState: boolean = null, ImageShow: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId','ChequeOrTransactionDate','BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */  
    ImageShow='FALSE'; 
  if(oGbThis.oAppVariables['LARIMAGEUPLOAD']=='1')
  {
    ImageShow='TRUE';
  }
 if(sControlId=='GDMNO')
  {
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
  //   let sLarPrintUrl: string = oGbThis.oAppVariables['LGT_Lar_PRINT_URL'],
  //     oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
  
  //   sLarPrintUrl = sLarPrintUrl.replace('{0}', oGbThis.oLARDataEntity.larhead.LarId).replace('{1}', oSessionData.LoginUser.Code);
  //   sLarPrintUrl = sLarPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);
  
  //   oGbThis.addDebugInfo(sLarPrintUrl);
  //   window.open(sLarPrintUrl);
   }

  LARReportPrint(): void {
    const oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    const oLarHead = oGbThis.oLARDataEntity?.larhead || {};
    const sLarRowId = String(oLarHead.RowId || sGbEntityRowId || '').trim();
    const sLARNo = sLarRowId && sLarRowId !== '-1' && sLarRowId !== '0'
      ? sLarRowId
      : String(oLarHead.LARNo || '').trim();
    if (!sLARNo || sLARNo === '-1') {
      ManageMsgPanel.showScreenMessage('error', 'Please save the LAR before printing.', oGbThis);
      return;
    }

    const sPrintUrl = oGbThis.oRouter.serializeUrl(oGbThis.oRouter.createUrlTree(['/App/DynamicPrint'], {
      queryParams: {
        componentId: 'LGT_LAR_PRINT',
        branchRowId: oSessionData.LoginBranch.Code,
        parameters: JSON.stringify({ LARNo: sLARNo }),
        LegacySessionId: sGbLegacySessionId
      }
    }));
    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl, '_blank');
  }
  
  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
}

ManageLarGcDataActions = {
  reloadAllComboData: function() {
   // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLARDataEntity.larhead, 'VehicleRtoNo,Loader,Supervisor,VehicleVendor', 'VehicleRtoNo,Loader,Supervisor,VehicleVendor');
   oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLARDataEntity.larhead,'Unloader,Supervisor,lar_godown2branch,Lar_gdm2gdm' ,'Loader,Supervisor,Godown,GDMNo');
  },
  isAllowGcsToAddInNewMode: function(): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLARDataEntity.larhead),
      lLarTypeAndToBranchSelected: boolean = true;
    //     ((oGbThis.oLARDataEntity.larhead.LarType.Code !== '-1') && (oGbThis.oLARDataEntity.larhead.ToBranch.Code !== '-1')) ? true : false;

    // if (!lLarTypeAndToBranchSelected) {
    //   oGbThis.oComboDialogService.openConfirmDialog('dummy','Add GCs Check', 'Cannot add GC in new Lar without both Lar type and to branch selected',[' Ok ']);
    // }
    return lLarTypeAndToBranchSelected;
  },
  isLARContainsAtLeastOneGC: function(): boolean {
    let aLARGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails),
      lRetValue: boolean = (aLARGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getNonDeletedLarDetails: function(): any[] {
    let aLarDetailsRecords: any[] = [];

    oGbThis.oLARDataEntity.LarDetails.forEach(oLarDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oLarDetailRow)) {
        aLarDetailsRecords.push(oLarDetailRow);
      }
    });

    return aLarDetailsRecords;
  },

  getExistingLarGcRowIds: function(): string {
    let aRetValue:string[] = [], aLarDetailsRecords: any[] = ManageLarGcDataActions.getNonDeletedLarDetails();

    return aRetValue.join();
  },

  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue:boolean = false, sLrId: string = oSelectedGcRecord.Text,
      aLarDetailsRecords: any[] = ManageLarGcDataActions.getNonDeletedLarDetails();

    lRetValue = aLarDetailsRecords.some( function(oDataRecord, nIndex, aArray) {
      let lFound = (oDataRecord.DispatchedLr.Text === sLrId) ? true : false;
      console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
      return lFound;
    });

    return lRetValue;
  },

  addSelectedGcsToLarEntity: function(aSelectedGcRecords:any[], oSearchDataMode: SearchDataMode) : void {
    let lIsGcNoAlreadyExists: boolean = false, 
    lIssSingleLr: boolean = false, 
      sDuplicateMsg: string = "Gc No '{0}' already added to Lar, cannot add again",
      sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";

   

    //oGbThis.sDebugInfo = JSON.stringify(aSelectedGcRecords);
    return;
  },

  removeSelectedGcFromLarEntity: function(sTargetId: string): void {
    //let nLarDtlRowId: number = (sTargetId.split('-')[0]);
      //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nLarDtlRowId, oGbThis.oLARDataEntity.LarDetails);
      //nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nLarDtlRowId, oGbThis.oLARDataEntity.CashScreenDetail);
      //let oDataRecord: any = oGbThis.oLARDataEntity.CashScreenDetail[nRecordIndex];
      //let IsDatabase:boolean=true;

      let aoLARDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);  
      let arrID:any=[];
      aoLARDataEntity.forEach((element, index) => {
        if(element.GDMNO==(sTargetId.split('-')[0])) {
          arrID.push(parseInt(element.RowId));
        }
      });
      arrID.forEach((element) => {
        
          let nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(parseInt(element), oGbThis.oLARDataEntity.lardetails);      
         oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex , oGbThis.oLARDataEntity.lardetails)
        
      });

      let aDeloLARDataEntity: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oLARDataEntity.lardetails);      
      if(!(aDeloLARDataEntity.length > 0))
        {
          
              oGbThis.oComboDialogService.enableOrDisableComboInputs('GDMNo', true);
             
              oGbThis.oLARDataEntity.larhead.lar_gdm2gdm.Code=-1;
              oGbThis.oLARDataEntity.larhead.lar_gdm2gdm.Text='';
              //alert(oGbThis.oSettlementDataEntity.SettlementHead.Temposheet.Code);
               $("input[name='GDMNo_input']").val('');
               $("input[name='GDMNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
               $("input[name='GDMNo_input']").focus(); 
              
            
        }
  }
}

ManageLarClientValidations = {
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
