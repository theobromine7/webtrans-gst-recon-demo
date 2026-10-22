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
import { ObjectReference, LogisticSessionData, MsgType, EnableDisableEntry, ControlType } from 'src/app/framework/core/core-models';
import { DomSanitizer } from '@angular/platform-browser';

let sGbComponentId = 'LGT_SUBMISSION';   // Submission Entry and View list both
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let ManageSubmissionGcDataActions: any = {};
let ManageSubmissionSummary: any = {};
let ManageMsgPanel: any = {};
let oGbSubmissionEnableDisableDataMatrix: any = {};
let sGbEntityRowId: string = '';
let sGbImageSize: number = 0   // Submission Entry Media Size
let sGbMediaComponentId = 'LGT_MEDIA';   // Submission Entry Media
let sGbMediaURL: string = '';

@Component({
  selector: 'app-submission-entry',
  templateUrl: './SubmissionEntry.component.html',
  styleUrls: ['./SubmissionEntry.component.css']
})

export class SubmissionEntryComponent implements OnInit {

  constructor(
    private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService,
    private domSanitizer: DomSanitizer,
  ) { }

  @ViewChildren('PartyName,InvoiceNo, Sender, SentVia,btnSelectGcListAvailableForSubmission', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  @ViewChildren('stickyMenu', { read: ElementRef }) menuElement: QueryList<ElementRef>;
  @ViewChild('ImageAttach') ImageAttach: ElementRef;
  sticky: boolean = false;
  elementPosition: any;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = JSON.parse(this.oLocalStorageService.getData('LegacySessionData'));

  /* Each page will have these data sets by sure just change 'oSubmissionDataEntity' to 'o<componentid>DataEntity' */
  oSubmissionDataEntity: any = {};
  oBookingDataEntity: any = {};
  oCalulateGST: any = {};
  oSubmissionDetailEmptyRecord: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  oAppLrDataLists: any = {};
  nEnableCounter: number = 0;
  ISShow: boolean = true;
  ISDisable: boolean = true;
  ISPartyDisable: boolean = false;
  oInvoiceAmount: number = 0;
  ISEDIT: boolean = false;
  isMODdisable: boolean = false;
  IsSaveClick: boolean = false;
  ISVarFinal: boolean = false;
  IsPostDone: number = 0;
  oLRData: any = {};
  oInvoiceNo: string = '';
  fileStatus: string = 'No file chosen';
  isFileSelected: boolean = false;
  oSelectedSentVia: string = '';
  oListUploadImageEmptyRecord: any = {};
  oListUploadImageRecord: any = {};
  oUploadImageEmptyRecord: any = {};
  // selectedInvoiceType: string = 'party'; // default
  selectedInvoiceType: string = 'party';

  // onInvoiceTypeChange(type: string) {
  //   this.selectedInvoiceType = type;

  //   $("input[name='PartyName_input']").val('');
  //   $("input[name='PartyName_input']").parent().find(".k-clear-value").addClass('k-hidden');
  // }
onInvoiceTypeChange(type: string) {

  this.selectedInvoiceType = type;

  if (type === 'bulk') {

    this.oSubmissionDataEntity.billsubmissionHead.Party.Code = -1;
    this.oSubmissionDataEntity.billsubmissionHead.Party.Text = '';

    $("input[name='PartyName_input']").val('');

    // FULL DISABLE
    this.oComboDialogService.enableOrDisableComboInputs(
      'PartyName',
      false
    );

  } else {

    // ENABLE AGAIN
    this.oComboDialogService.enableOrDisableComboInputs(
      'PartyName',
      true
    );
  }

  $("input[name='PartyName_input']")
    .parent()
    .find(".k-clear-value")
    .addClass('k-hidden');
}

  Submissonshortslides = [
    // {image: 'https://fastly.picsum.photos/id/984/900/500.jpg?hmac=5lXoZkTSzifDN1Z4RBbBcpHj8DZBmyjhNdLsp9vi3kg', description: 'Image 00'},
    // {image: 'https://images.unsplash.com/photo-1598729512070-b2ee1524ce13?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', description: 'Image 01'},
    // {image: 'https://fastly.picsum.photos/id/1/5000/3333.jpg?hmac=Asv2DU3rA_5D1xSe22xZK47WEAN0wjWeFOhzd13ujW4', description: 'Image 02'},
    // {image: 'https://fastly.picsum.photos/id/11/2500/1667.jpg?hmac=xxjFJtAPgshYkysU_aqx2sZir-kIOjNR9vx0te7GycQ', description: 'Image 03'},
    // {image: 'https://fastly.picsum.photos/id/14/2500/1667.jpg?hmac=ssQyTcZRRumHXVbQAVlXTx-MGBxm6NHWD3SryQ48G-o', description: 'Image 04'}
  ];

  @HostListener('body:scroll', ['$event']) handleScroll() {
    const windowScroll = $("body")[0].scrollTop;
    if (this.menuElement.first.nativeElement.scrollHeight + 100 <= windowScroll) {
      this.sticky = true;
    }
    else {
      this.sticky = false;
    }
  }

  @HostListener('document:keydown.control.s', ['$event']) onKeydownHandler(event: KeyboardEvent) {
    event.preventDefault();
    let sUserEntrySubmissionEntityGraph: string = JSON.stringify(oGbThis.oSubmissionDataEntity);
    console.log(sUserEntrySubmissionEntityGraph);
    // if(oGbThis.IsPostDone!=1)
    // {
    //   this.CalculateGST('1');
    // }
    // else
    // {
    //     oGbThis.oComboDialogService.openConfirmDialog('dummy','Save Status', "Challen Final and not allow to change from cash Invoice.",['ok']);
    // }
  }

  @HostListener('document:keydown.control.a', ['$event']) onKeydownHandler1(event: KeyboardEvent) {
    console.log('Submitted');
    event.preventDefault();
    // this.addLrtoGrid(event);
  }

  url1 = [];

  onSelectImage(event) {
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
        oGbThis.oListUploadImageEmptyRecord.length = 0;
        var l = 0;
        for (let i = 0; i < filesAmount; i++) {

          var fileName = event.target.files[i].name;
          var reader = new FileReader();

          // reader.onload = (event: any) => {
          //   console.log(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
          //   console.log(fileName);
          //   this.url1.push(event.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));

          // }; 

          reader.onload = (event1: any) => {
            console.log(event1.target.result.replace(/^data:image\/[a-z]+;base64,/, ""));
            console.log(event.target.files[l].name);
            //alert(event.target.files[l].name);
            let oNewSubmissionUploadImageEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oUploadImageEmptyRecord));
            oNewSubmissionUploadImageEmptyRecord.title = event.target.files[l].name;
            oNewSubmissionUploadImageEmptyRecord.ImageData = event1.target.result.replace(/^data:image\/[a-z]+;base64,/, "");
            oNewSubmissionUploadImageEmptyRecord.ImgType = "SubmissionHead";
            oNewSubmissionUploadImageEmptyRecord.FolderID = oGbThis.oFolderId.toString();


            oNewSubmissionUploadImageEmptyRecord.RootFolderName = "submission";

            oGbThis.oListUploadImageEmptyRecord.push(oNewSubmissionUploadImageEmptyRecord);
            oGbThis.url1.push(oNewSubmissionUploadImageEmptyRecord);
            l++;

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


  UploadSubImage() {

    // console.log(this.ImageAttach.nativeElement.files);
    // this.ImageAttach.nativeElement.value = "";
    // this.url1=[];
    // console.log(this.ImageAttach.nativeElement.files);


    console.log(this.ImageAttach.nativeElement.files);
    console.log(JSON.stringify(oGbThis.oListUploadImageEmptyRecord));
    let lReadyToCallApi = false, sContext = 'UploadImage';
    let oDataInPackets: any = {
      "UploadImages": JSON.stringify(oGbThis.oListUploadImageEmptyRecord)

    };

    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity)
      oGbThis.oListUploadImageRecord.length = 0;
      oGbThis.oListUploadImageEmptyRecord = oGbThis.oListUploadImageRecord;
      oGbThis.ImageAttach.nativeElement.value = "";
      oGbThis.url1 = [];

      //oGbThis.GetUploadImageData('SubmissionHead', oGbThis.oFolderId.toString());
      console.log("SUBMISSION LIST:", oGbThis.oSubmissionList);


    });
  }

//   GetUploadImageData(imgtype, folderID): void {
//  if (!folderID) {
//       console.log('FolderID missing');
//       return;
//    }
//     let lReadyToCallApi = false, sContext = 'GetUploadImage';
//     let oDataInPackets: any = {
//       "FolderID": folderID,
//       "ImageType": imgtype,
//       "RootFolderName": "submission"
//     };
//     console.log('FolderID:', folderID);
// console.log('Media URL:', sGbMediaURL);
// console.log('Context:', sContext);
// console.log('DataPackets:', oDataInPackets);
//     oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
//       //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {

//       let oDataEntity: any = {};
//       oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
//       console.log("img : " + oDataEntity);
//       // oGbThis.Submissonshortslides=[];

//       oGbThis.Submissonshortslides.length = 0;

//       if (oDataEntity != null) {
//         if (oDataEntity.MEDIAImagesList != null) {
//           if (oDataEntity.MEDIAImagesList.length > 0) {
//             for (let i = 0; i < oDataEntity.MEDIAImagesList.length; i++) {
//               let fnameext: string = oGbThis.getFileExtension(oDataEntity.MEDIAImagesList[i].Name);
//               if (fnameext.toLowerCase() == "pdf") {
//                 //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
//                 let nm = 'data:application/pdf;base64,' + oDataEntity.MEDIAImagesList[i].URL;
//                 let srcf = oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
//                 var dd = { image: srcf, description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };
//                 console.log(srcf);
//                 oGbThis.Submissonshortslides.push(dd);
//               }
//               else if (fnameext.toLowerCase() == "txt") {
//                 //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
//                 let nm = 'data:text/plain;base64,' + oDataEntity.MEDIAImagesList[i].URL;
//                 let srcf = oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
//                 var dd = { image: srcf, description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };
//                 console.log(srcf);
//                 oGbThis.Submissonshortslides.push(dd);
//               }
//               else if (fnameext.toLowerCase() == "xlsx") {
//                 //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
//                 let nm = 'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,' + oDataEntity.MEDIAImagesList[i].URL;
//                 let srcf = oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
//                 var dd = { image: srcf, description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };
//                 console.log(srcf);
//                 oGbThis.Submissonshortslides.push(dd);
//               }
//               else if (fnameext.toLowerCase() == "docx") {
//                 //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
//                 let nm = 'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,' + oDataEntity.MEDIAImagesList[i].URL;
//                 let srcf = oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
//                 var dd = { image: srcf, description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };
//                 console.log(srcf);
//                 oGbThis.Submissonshortslides.push(dd);
//               }

//               // else if(fnameext.toLowerCase()=="xlsx || xls")
//               //   {
//               //     //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
//               //     let nm='data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,'+oDataEntity.MEDIAImagesList[i].URL;
//               //     let srcf=oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
//               //     var dd={image: srcf, description: ""+oDataEntity.MEDIAImagesList[i].Name+""};
//               //     console.log(srcf);
//               //     oGbThis.Submissonshortslides.push(dd);
//               //   }

//               else if (fnameext.toLowerCase() == "csv") {
//                 //console.log(oGbThis.domSanitizer.bypassSecurityTrustUrl("data:application/pdf;base64,"+oDataEntity.PODImagesList[i].URL+""));
//                 let nm = 'data:text/csv;base64,' + oDataEntity.MEDIAImagesList[i].URL;
//                 let srcf = oGbThis.domSanitizer.bypassSecurityTrustHtml(nm);
//                 var dd = { image: srcf, description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };
//                 console.log(srcf);
//                 oGbThis.Submissonshortslides.push(dd);
//               }
//               else {
//                 var dd1 = { image: "data:image/jpeg;base64," + oDataEntity.MEDIAImagesList[i].URL + "", description: "" + oDataEntity.MEDIAImagesList[i].Name + "" };

//                 oGbThis.Submissonshortslides.push(dd1);
//               }
//             }
//             //this.preloadImages4();
//           }

//         }
//       }

//     });
//   }
  // https://docs.google.com/gview?url=http://index-of.co.uk/Google/googlehacking.pdf&embedded=true

  openImagePDF(Base64Data, fname) {
    let ext = oGbThis.getFileExtension(fname);
    let sanitizedUrl = Base64Data.toString().replace('SafeValue must use [property]=binding: ', '').replace(' (see https://g.co/ng/security#xss)', '');

    const newTab = window.open();
    if (ext.toLowerCase() == 'pdf') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'txt') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'xlsx') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'docx') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else if (ext.toLowerCase() == 'csv') {
      newTab.document.body.innerHTML = `<iframe height="800px" width="100%" src="${sanitizedUrl}"></iframe>`;
    }
    else {
      newTab.document.body.innerHTML = `<img src="${Base64Data}">`;
    }
  }


  getFileExtension(filename) {
    var ext = /^.+\.([^.]+)$/.exec(filename);
    return ext == null ? "" : ext[1];
  }


  downloadFile(Base64Data, fname) {
    const linkSource = Base64Data.toString().replace('SafeValue must use [property]=binding: ', '').replace(' (see https://g.co/ng/security#xss)', '');
    const downloadLink = document.createElement('a');

    const fileName = `${fname}`;
    let ext = oGbThis.getFileExtension(fname);
    downloadLink.href = linkSource;
    downloadLink.download = fileName;
    downloadLink.click();
  }



  DeleteUploadImageData(imgname): void {

    let lReadyToCallApi = false, sContext = 'DeleteUploadImage';
    let oDataInPackets: any = {
      "FolderID": oGbThis.oFolderId,
      "ImageType": "SubmissionHead",
      "ImageName": imgname,
      "RootFolderName": "submission"
    };
    oGbThis.oRestApiService.getPostApiMediaResponse(sGbMediaURL, sGbMediaComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //oGbThis.oRestApiService.getPostApiResponse("LGT_MEDIA", sContext, oDataInPackets, true, function(oApiResponse: any) {

      let oDataEntity: any = {};
      oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      console.log("img : " + oDataEntity);
      // oGbThis.GetUploadImageData('SubmissionHead', oGbThis.oFolderId.toString());

      // oGbThis.Submissonshortslides=[];

    });
  }


  IsAcknowledge(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {
      let SatatusId: any;
      SatatusId = oGbThis.oAppDataLists.BILLSUBMISSION.find(x => x.RefText == 'ACKNOWLEDGED_BILLING')
      if (SatatusId) {
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Code = SatatusId.Code;
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Text = SatatusId.Text;
      }
      oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement = 1;
    }
    else {
      oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement = 0;
      let SatatusId: any;
      SatatusId = oGbThis.oAppDataLists.BILLSUBMISSION.find(x => x.RefText == 'SUBMITTED_BILLING')
      if (SatatusId) {
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Code = SatatusId.Code;
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Text = SatatusId.Text;
      }
    }

  }

  finalChange(values: any): void {
    console.log(values.currentTarget.checked);
    if (values.currentTarget.checked) {
      oGbThis.oSubmissionDataEntity.billsubmissionHead.isFinal = 1;
    }
    else {
      oGbThis.oSubmissionDataEntity.billsubmissionHead.isFinal = 0;
    }
  }

  /* Section 3 - Angular ngDoCheck() life cycle hook to be used as refresh meachnism for refresh page state based on data changes */
  ngDoCheck() {
    // if ((oGbThis.lPageDataLoadCompleted) && (oGbThis.nComboSetupStage > 1)) {       

    //   ManageSubmissionSummary.refreshCashSummaryData(); 
    // }
  }


  ngOnInit(): void {
    oGbThis = this;
    oGbThis.oActivatedRoute.queryParams.subscribe(params => {
      sGbEntityRowId = params['EntityRowId'];
      sGbLegacySessionId = params['LegacySessionId'];
      oGbThis.getSubmissionEntryPageData();
    });
  }


  getSubmissionEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    //LGT_CASH_PRINT_URL BILLSUBMISSION
    let oDataInPackets: any = {
      "AppVariableNames": "JWF_GST_STATE_COMPARE,ONELRONECASHBILL,JWF-BUS-ACC-STATE,JWF-APPLY-GST,LGT_CS_PRINT_URL,MediaApiUrl,LarImageUploadsize",
      "AppListRefNames": "BILLSUBMISSION,BILL_SENT_THROUGH",
      "EntityRowId": sGbEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      //let oSessionData: LogisticSessionData = JSON.parse(oApiResponse.DataOutPackets["LogisticSessionData"]);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oSubmissionDataEntity = JSON.parse(oApiResponse.DataOutPackets["SubmissionDataEntity"]);
      oGbThis.oSubmissionDetailEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["BillSubmRemarkEmptyRecord"]);
      oGbThis.oListUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SubmissionListUploadImageEmptyRecord"]);
      oGbThis.oListUploadImageRecord = JSON.parse(oApiResponse.DataOutPackets["SubmissionListUploadImageEmptyRecord"]);
      oGbThis.oUploadImageEmptyRecord = JSON.parse(oApiResponse.DataOutPackets["SubmissionUploadImageEmptyRecord"]);
      sGbMediaURL = oGbThis.oAppVariables['MEDIAAPIURL'];
      console.log('MEDIA URL:', sGbMediaURL);
      sGbImageSize = parseInt(oGbThis.oAppVariables['LARIMAGEUPLOADSIZE']);
      if (sGbEntityRowId == "-1") {
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Attachment = (Date.now() + ((Math.random() * 100000).toFixed())).toString();
        oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement = 0;
        oGbThis.oSubmissionDataEntity.billsubmissionHead.SubmissionDate = oGbThis.oRafaiOrmWrapper.formatInputDateTime(oGbThis.oSubmissionDataEntity.billsubmissionHead.SubmissionDate);
        let SatatusId: any;
        SatatusId = oGbThis.oAppDataLists.BILLSUBMISSION.find(x => x.RefText == 'SUBMITTED_BILLING')
        if (SatatusId) {
          oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Code = SatatusId.Code;
          oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Text = SatatusId.Text;
        }
      }
      else {

    //--------------------------------------------------
    // SET INVOICE TYPE ON EDIT
    //--------------------------------------------------
    if (
      parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) <= 0
    ) {

      // BULK ENTRY
      oGbThis.selectedInvoiceType = 'bulk';

      oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code = -1;
      oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Text = '';

      // disable combo
      setTimeout(() => {
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          'PartyName',
          false
        );
      }, 100);

    } else {

      // PARTY ENTRY
      oGbThis.selectedInvoiceType = 'party';

      setTimeout(() => {
        oGbThis.oComboDialogService.enableOrDisableComboInputs(
          'PartyName',
          true
        );
      }, 100);
    }

    //--------------------------------------------------
    // EXISTING CODE
    //--------------------------------------------------
  
        let SentViaRef: any;
        SentViaRef = oGbThis.oAppDataLists.BILL_SENT_THROUGH.find(x => x.Code == oGbThis.oSubmissionDataEntity.billsubmissionHead.SentVia.Code)
        if (SentViaRef) {
          oGbThis.oSelectedSentVia = SentViaRef.RefText;
        }
       if (
   !oGbThis.oSubmissionDataEntity.billsubmissionHead.Attachment ||
   oGbThis.oSubmissionDataEntity.billsubmissionHead.Attachment == ''
) {
          oGbThis.oSubmissionDataEntity.billsubmissionHead.Attachment = (Date.now() + ((Math.random() * 100000).toFixed())).toString();
        }
        // oGbThis.GetUploadImageData('SubmissionHead', oGbThis.oSubmissionDataEntity.billsubmissionHead.Attachment.toString());
      }
      oGbThis.oFolderId = oGbThis.oSubmissionDataEntity.billsubmissionHead.Attachment;
      // oGbThis.GetUploadImageData('SubmissionHead',oGbThis.oFolderId.toString());
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      //oGbThis.addDebugInfo(JSON.stringify(oSessionData));
      //oGbThis.oLocalStorageService.saveData("LegacySessionData", JSON.stringify(oSessionData));
      oGbThis.setupSubmissionPageFieldDataMatrix();
      oGbThis.setupSubmissionEnableDisableDataMatrix();
    });
  }

  /* 
    *** Section 2 - All combo and dialogs on page to be setup  ***     
  */
  ngAfterViewInit() {
    console.log('from ngAfterViewInit()');
  }


  ngAfterViewChecked() {
    oGbThis = this;
    if (oGbThis.menuElement.length > 0) {
      oGbThis.elementPosition = oGbThis.menuElement.first.nativeElement.offsetTop;
    }

    if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
      console.log('comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length);
      oGbThis.nComboSetupStage = 1;
      oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
        oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer, oGbThis.comboDialogSetupDoneCallBack);
    }
  }


  comboDialogSetupDoneCallBack(): void {
    oGbThis.nComboSetupStage = 2;
    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {

      case 'SelectSubmissionPartyList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        console.log('sLoginBranchRowId' + oSearchDataSpec.CustomSearchParms['sLoginBranchRowId']);
        break;

      case 'SelectSubmissionSenderList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      case 'SelectSubmissionSentViaList':
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;

      // case 'SelectInvoiceAvailableforSubmission': 
      // console.log('oSessionData.LoginBranch.Code:'+oSessionData.LoginBranch.Code);
      // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      // oSearchDataSpec.UserSearchText =  '%'+oSearchDataSpec.UserSearchText + '%';
      // oSearchDataSpec.ExcludeRowIds =ManageSubmissionGcDataActions.getExistingSubmissionGcRowIds();
      // oSearchDataSpec.CustomSearchParms['sCustRowId'] = parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) <= 0? '':oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code;
      //   oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec)); 
      // console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));         
      // break;

      // case 'SelectInvoiceAvailableforSubmission':


        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageSubmissionGcDataActions.getExistingSubmissionGcRowIds();

        //  KEY LOGIC
        if (oGbThis.selectedInvoiceType === 'party') {
          oSearchDataSpec.CustomSearchParms['sCustRowId'] =
            parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) > 0
              ? oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code
              : '';
        } else {
          // BULK → no filter
          oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
        }

        console.log("Invoice Filter Params:", oSearchDataSpec.CustomSearchParms);
        break;
case 'SelectInvoiceAvailableforSubmission':

  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] =
    oSessionData.LoginBranch.Code;

  oSearchDataSpec.UserSearchText =
    '%' + oSearchDataSpec.UserSearchText + '%';

  // PARTY MODE
  if (oGbThis.selectedInvoiceType === 'party') {

    let partyCode =
      oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code;

    // no party selected = no data
    oSearchDataSpec.CustomSearchParms['sCustRowId'] =
      parseInt(partyCode) > 0 ? partyCode : '-1';
  }

  // BULK MODE
  else {

    // show all
    oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
  }

  break;

  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] =
    oSessionData.LoginBranch.Code;

  oSearchDataSpec.UserSearchText =
    '%' + oSearchDataSpec.UserSearchText + '%';

  oSearchDataSpec.ExcludeRowIds =
    ManageSubmissionGcDataActions.getExistingSubmissionGcRowIds();

  //--------------------------------------------------
  // PARTY MODE
  //--------------------------------------------------
  if (oGbThis.selectedInvoiceType === 'party') {

    let nPartyCode = parseInt(
      oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code
    );

    // NO PARTY SELECTED → RETURN NO DATA
    if (nPartyCode <= 0 || isNaN(nPartyCode)) {

      // impossible value
      oSearchDataSpec.CustomSearchParms['sCustRowId'] = '-999999';

    } else {

      // selected party only
      oSearchDataSpec.CustomSearchParms['sCustRowId'] = nPartyCode;
    }

  }

  //--------------------------------------------------
  // BULK MODE
  //--------------------------------------------------
  else {

    // all invoices
    oSearchDataSpec.CustomSearchParms['sCustRowId'] = '';
  }

  console.log(
    'Invoice Filter Params:',
    oSearchDataSpec.CustomSearchParms
  );

  break;
      case 'SelectInvoiceAvailableforSubmissionModal':
        console.log('oSessionData.LoginBranch.Code:' + oSessionData.LoginBranch.Code);
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        oSearchDataSpec.UserSearchText = '%' + oSearchDataSpec.UserSearchText + '%';
        oSearchDataSpec.ExcludeRowIds = ManageSubmissionGcDataActions.getExistingSubmissionGcRowIds();
        oSearchDataSpec.CustomSearchParms['sCustRowId'] = parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) <= 0 ? '' : oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code;
        oGbThis.addDebugInfo("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
        console.log("Parameters sent to GC Selection Combo/Dialog " + JSON.stringify(oSearchDataSpec));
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

      case 'SelectSubmissionPartyList':
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code = aSelectedRecords[0].Code;
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Text = aSelectedRecords[0].Text;
        sShowInDebug = JSON.stringify(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party);
        console.log(JSON.stringify(aSelectedRecords[0].Text))
        break;
      case 'SelectSubmissionSenderList':
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Sender.Code = aSelectedRecords[0].Code;
        oGbThis.oSubmissionDataEntity.billsubmissionHead.Sender.Text = aSelectedRecords[0].Text;
        sShowInDebug = JSON.stringify(oGbThis.oSubmissionDataEntity.billsubmissionHead.Sender.Code);
        break;

      case 'SelectSubmissionSentViaList':

        oGbThis.oSubmissionDataEntity.billsubmissionHead.SentVia.Code = aSelectedRecords[0].Code;
        oGbThis.oSubmissionDataEntity.billsubmissionHead.SentVia.Text = aSelectedRecords[0].Text;
        sShowInDebug = JSON.stringify(oGbThis.oSubmissionDataEntity.billsubmissionHead.SentVia.Code);
        oGbThis.oSelectedSentVia = aSelectedRecords[0].Elm_Ref_Text;

        break;

      // case 'SelectInvoiceAvailableforSubmission':
      //   console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
      //   oGbThis.oAppLrDataLists = aSelectedRecords;
      //   console.log('Selected Records:', aSelectedRecords);
      //   console.log('select G ' + oGbThis.oAppLrDataLists);

      //   lHeaderFieldChanged = false;
      //   break;

      case 'SelectInvoiceAvailableforSubmission':

        console.log('Raw Selected:', aSelectedRecords);

        //  Always convert to array
        if (!Array.isArray(aSelectedRecords)) {
          oGbThis.oAppLrDataLists = [aSelectedRecords];
        } else {
          oGbThis.oAppLrDataLists = aSelectedRecords;
        }

        console.log('Final List:', oGbThis.oAppLrDataLists);

        oGbThis.addLrtoGrid();

        break;

      case 'SelectInvoiceAvailableforSubmissionModal':
        console.log('select GC event for ' + sSearchDataConfigId + ',' + aSelectedRecords.length);
        // oGbThis.oAppLrDataLists.length=0;
        oGbThis.oAppLrDataLists = aSelectedRecords;

        console.log('select G ' + oGbThis.oAppLrDataLists);
        let lIsGcNoAlreadyExists: boolean = false,
          lIssSingleLr: boolean = false,
          sDuplicateMsg: string = "Gc No '{0}' already added to Submission, cannot add again",
          sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
        for (var i = 0; i < aSelectedRecords.length; i++) {
          lIsGcNoAlreadyExists = ManageSubmissionGcDataActions.isGcNoAlreadyExists(aSelectedRecords[i]);
          //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
          if (lIsGcNoAlreadyExists) {
            sDuplicateMsg = sDuplicateMsg.replace('{0}', aSelectedRecords[i].Text);
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
            break;
          }
        }
        if (!lIsGcNoAlreadyExists) {
          let lFeatureOnViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['ONELRONECASHBILL']) > 0 ? true : false)
          if (oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code < 0) {
            let aSubmissionDetailsRecordsChk: any[] = ManageSubmissionGcDataActions.getNonDeletedSubmissionDetails();
            if (aSubmissionDetailsRecordsChk.length > 0) {

              if (lFeatureOnViaAppVar) {
                lIssSingleLr = true;
                oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
              }
            }
          }
          if (!lIssSingleLr) {
            if (lFeatureOnViaAppVar) {
              if (aSelectedRecords.length > 1) {
                lIssSingleLr = true;
                oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Single LR', sSingleLrMsg, ['Ok']);
              }

            }
            if (!lIssSingleLr) {

              if (!lIsGcNoAlreadyExists) {
                ManageSubmissionGcDataActions.addSelectedGcsToSubmissionEntity();

              }
            }

          }
        }
        console.log('select G ' + oGbThis.oAppLrDataLists);
        lHeaderFieldChanged = false;
        break;

      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    //if (lHeaderFieldChanged) { oGbThis.onFormChangeEvent({"target": { "id": sComboTargetId}}); }
    oGbThis.addDebugInfo(sShowInDebug);
  }

  onCancelBtnClick(oEvent: any) {
    oGbThis.nEnableCounter = oGbThis.nEnableCounter + 1;
    // oGbThis.oComboDialogService.enableOrDisableComboInputs('PartyName,InvoiceNo', ((oGbThis.nEnableCounter % 2) === 1 ? true: false));
  }

  onFormChangeEvent(oEvent: any) {
    let sTargetField: string = (oEvent.target.id) ? oEvent.target.id : '';
    oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(oGbThis.oSubmissionDataEntity.billsubmissionHead);

  }

  onClickRemovedGcNo(oEvent: any) {
    let oTarget: any = oEvent.target, sTargetId: string = oTarget.id;
    ManageSubmissionGcDataActions.removeSelectedGcFromSubmissionEntity(sTargetId);
  }


  onClickBackToSubmissionViewList(oEvent: any) {
    let sRoutePath: string = "SubmissionList";
    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }


  setupSubmissionPageFieldDataMatrix(): void {

    if (sGbEntityRowId != "-1") {
      if (oGbThis.oSubmissionDataEntity.billsubmissionHead.AcknowledgementDate != null) {
        var date = new Date(oGbThis.oSubmissionDataEntity.billsubmissionHead.AcknowledgementDate.toString())
        oGbThis.oSubmissionDataEntity.billsubmissionHead.AcknowledgementDate = new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().substring(0, 10);
      }
    }
    else {
      oGbThis.oSubmissionDataEntity.billsubmissionHead.AcknowledgementDate = (new Date()).toISOString().substring(0, 10);

    }
    oGbThis.IsPostDone = oGbThis.oSubmissionDataEntity.billsubmissionHead.isFinal;

    if (oGbThis.IsPostDone == 1) {
      oGbThis.ISVarFinal = true;
    }
  }


  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */

  setupSubmissionEnableDisableDataMatrix(): void {
    oGbSubmissionEnableDisableDataMatrix = {
      // "PartyName" : new EnableDisableEntry(ControlType.TelrikJqCombo, "(sGbEntityRowId!='-1') || sParty==='TRUE' || (oGbThis.IsPostDone==1)  ? true : false"),
      "PartyName": new EnableDisableEntry(ControlType.TelrikJqCombo, "sParty==='TRUE' || (oGbThis.IsPostDone==1)  ? true : false"),
      "SubmissionSave": new EnableDisableEntry(ControlType.Html, "(oGbThis.IsPostDone==1)  ? true : false"),
      "AwbNo": new EnableDisableEntry(ControlType.TelrikJqCombo, "sSentViaText==='TRUE'  ? true : false"),
      "AcknowledgementData": new EnableDisableEntry(ControlType.TelrikJqCombo, "sAcknowledgementInput==='TRUE'  ? true : false"),

      //       "PartyName" : new EnableDisableEntry(
      //   ControlType.TelrikJqCombo,
      //   "oGbThis.selectedInvoiceType === 'bulk' || (oGbThis.IsPostDone==1) ? true : false"
      // ),
    };
  }


  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processSubmissionEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbSubmissionEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sParty: string = '', sFinal: string = '', sSentViaText: string = '', sAcknowledgementInput: string = '';

    if (sControlId == 'SubmissionSave') {
      // alert(oGbThis.oSubmissionDataEntity.billsubmissionHead.isFinal);
      if (oGbThis.IsPostDone == 1) {
        sFinal = 'TRUE'
      }
    }

    if (sControlId == 'AwbNo') {

      if ((oGbThis.oSelectedSentVia != "COURIER")) {
        sSentViaText = 'TRUE'
      }

    }

    if (sControlId == 'AcknowledgementData') {
      // alert(oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement);
      if (oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement != 1) {
        sAcknowledgementInput = 'TRUE'
      }
    }




    // sParty=''

    // let aSubmissionDetailsRecords: any[] = ManageSubmissionGcDataActions.getNonDeletedSubmissionDetails();
    // if(aSubmissionDetailsRecords.length > 0)
    //   {
    //     sParty='TRUE';
    //   }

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



  // addLrtoGrid(oEvent: any): void {

  //   if (ManageSubmissionGcDataActions.isAllowGcsToAddInNewMode()) {

  //     let lIsGcNoAlreadyExists: boolean = false,
  //       lIssSingleLr: boolean = false,
  //       sDuplicateMsg: string = "Gc No '{0}' already added to Submission, cannot add again",
  //       sSingleLrMsg: string = "Party needs to be selected to add  as selected invoice wise, cannot add";
  //     if (parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) < 0) {
  //       lIssSingleLr = true;
  //       oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Party LR', sSingleLrMsg, ['Ok']);
  //     }
  //     if (!lIssSingleLr) {
  //       //getNonDeletedSubmissionDetails
  //       lIsGcNoAlreadyExists = ManageSubmissionGcDataActions.isGcNoAlreadyExists(oGbThis.oAppLrDataLists[0]);
  //       //console.log('addSelectedGcsToDRSEntity() 01 Search results for LR id duplicate ' + oGbThis.oAppLrDataLists[0].Text + ',' + lIsGcNoAlreadyExists);
  //       if (lIsGcNoAlreadyExists) {
  //         sDuplicateMsg = sDuplicateMsg.replace('{0}', oGbThis.oAppLrDataLists[0].Text);
  //         oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Duplicate GC', sDuplicateMsg, ['Ok']);
  //       }
  //       if (!lIsGcNoAlreadyExists) {
  //         ManageSubmissionGcDataActions.addSelectedGcsToSubmissionEntity();

  //       }
  //       oGbThis.oAppLrDataLists.length = 0;

  //     }

  //     if (this.selectedInvoiceType === 'party' &&
  //       parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) <= 0) {

  //       oGbThis.oComboDialogService.openConfirmDialog(
  //         'dummy',
  //         'Validation',
  //         'Please select Party first',
  //         ['Ok']
  //       );
  //       return;
  //     }
  //     $("input[name='InvoiceNo_input']").val('');
  //     $("input[name='InvoiceNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
  //     $("input[name='InvoiceNo_input']").focus();
  //   }

  // }

  addLrtoGrid(oEvent: any): void {

    console.log('ADD BUTTON CLICKED');
    console.log('Before Add:', oGbThis.oAppLrDataLists);

    if (!oGbThis.oAppLrDataLists || oGbThis.oAppLrDataLists.length === 0) {
      console.log('No invoices selected');
      return;
    }

    ManageSubmissionGcDataActions.addSelectedGcsToSubmissionEntity();

    // CLEAR AFTER ADD (NOT BEFORE)
    oGbThis.oAppLrDataLists = [];

    $("input[name='InvoiceNo_input']").val('');
    $("input[name='InvoiceNo_input']").parent().find(".k-clear-value").addClass('k-hidden');
  }


  onClickSave(oEvent: any) {
    let isval: boolean = true;

    oGbThis.IsSaveClick = true;
    isval = this.SubmissionError();
    if (isval) {
      oGbThis.SubmissionEntrySave();
      oGbThis.Submissonshortslides = [];
    }
  }



  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    let sRoutePath: string = "SubmissionEntry";
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
        queryParams:
          { LegacySessionId: sGbLegacySessionId, EntityRowId: sEntityRowId },
        queryParamsHandling: null
      }
      );
    });
  }
  SubmissionEntrySave(): void {
    oGbThis.IsSaveClick = true;

    let sUserEntrySubmissionEntityGraph: string = JSON.stringify(oGbThis.oSubmissionDataEntity),
      oDataInPackets: any = { "saveEntityGraph": sUserEntrySubmissionEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSubmissionDataEntity.billsubmissionHead)
    let isval: boolean = true;
    //isval=this.cashError(); 
    //this.CalculateGST();
    if (isval) {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);

      if (confirm("Are you sure you want to Save Submission Entry?")) {
        oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
          if (oApiResponse.Result < 0) {
            ManageMsgPanel.showScreenMessage('error', oApiResponse.ErrorMsg, oGbThis);
          }
          else if (lIsNewDataEntity) {
            oGbThis.oComboDialogService.openConfirmDialog('dummy', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok']);
            oGbThis.oSubmissionDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);

            oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement = 0;
            let SatatusId: any;
            SatatusId = oGbThis.oAppDataLists.BILLSUBMISSION.find(x => x.RefText == 'SUBMITTED_BILLING')
            if (SatatusId) {
              oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Code = SatatusId.Code;
              oGbThis.oSubmissionDataEntity.billsubmissionHead.Status.Text = SatatusId.Text;
            }

            oGbThis.setupSubmissionPageFieldDataMatrix();
            ManageSubmissionGcDataActions.reloadAllComboData();
            oGbThis.IsSaveClick = false;
            ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);

          }
          else {
            oGbThis.sUxMsg = oApiResponse.DataOutPackets["StatusMsg"];
            oGbThis.oSubmissionDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
            oGbThis.setupSubmissionPageFieldDataMatrix();
            ManageSubmissionGcDataActions.reloadAllComboData();
            ManageMsgPanel.showScreenMessage('info', oApiResponse.DataOutPackets["StatusMsg"], oGbThis);
            oGbThis.IsSaveClick = false;
          }

        });
      }
    }
  }

  IntFilter(event: any) {
    const reg = /^\d*$/;
    let input = event.target.value + String.fromCharCode(event.charCode);

    if (!reg.test(input)) {
      event.preventDefault();
    }
  }


  SubmissionPrint(): void {
    let sSubmissionPrintUrl: string = oGbThis.oAppVariables['LGT_CASH_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;
    console.log('oSessionData:' + oSessionData);
    // sSubmissionPrintUrl = sSubmissionPrintUrl.replace('{0}', oGbThis.oSubmissionDataEntity.billsubmissionHead.Invoice).replace('{1}', oSessionData.LoginUser.Code);
    // sSubmissionPrintUrl = sSubmissionPrintUrl.replace('{2}', oSessionData.LoginUser.Text).replace('{3}', oSessionData.LoginBranch.Code);
    oGbThis.addDebugInfo(sSubmissionPrintUrl);
    window.open(sSubmissionPrintUrl);
  }

  addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }

  onPrintClick(oEntityInfo: any): void {
    console.log('onPrintClick')
    let sId: string = '';
    // (Object.keys(oEntityInfo).length < 1) ? oGbThis.oSubmissionDataEntity.billsubmissionHead.InvoiceNo : oEntityInfo.SubmissionNo;
    let sPrintUrl: string = oGbThis.oAppVariables['LGT_CS_PRINT_URL'],
      oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    // sPrintUrl = sPrintUrl.replace('{0}', sId).replace('{1}', oSessionData.LoginBranch.Code);
    // sPrintUrl = sPrintUrl.replace('{2}', oSessionData.LoginUser.Text);
    console.log('sPrintUrl:' + sPrintUrl);
    oGbThis.addDebugInfo('PrintURL', sPrintUrl);
    window.open(sPrintUrl);
  }

  SubmissionError(): boolean {

    let strString: string = "";
    let isval: boolean = true;

    if (strString.length < 1) {
      if (oGbThis.selectedInvoiceType === 'party' && parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) <= 0) {
        isval = false;
        strString = "{Please select Party}";
      }
    }
    if (oGbThis.selectedInvoiceType === 'bulk') {
      oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code = -1;
      oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Text = '';
    }
    console.log("TYPE:", oGbThis.selectedInvoiceType);
    if (strString.length < 1) {
      if (parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Sender.Code) < 0) {
        isval = false;
        strString = "{Please select Sender}";
      }
    }

    if (strString.length < 1) {
      if (parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.SentVia.Code) < 0) {
        isval = false;
        strString = "{Please select SentVia}";
      }
      else {
        if (oGbThis.oSelectedSentVia === 'COURIER') {
          // if(oGbThis.oSubmissionDataEntity.billsubmissionHead.AwbNo=='')
          // {
          //   isval = false;
          //   strString = "{Please Enter Awb No}";
          // }

          if (
            !oGbThis.oSubmissionDataEntity.billsubmissionHead.AwbNo ||
            oGbThis.oSubmissionDataEntity.billsubmissionHead.AwbNo.trim() === ''
          ) {
            isval = false;
            strString = "{Please Enter Awb No}";
          }

        }
      }
    }
    if (strString.length < 1) {
      if (parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement) == 1) {
        if (oGbThis.oSubmissionDataEntity.billsubmissionHead.AcknowledgementDate == "") {
          isval = false;
          strString = "{Please Enter Acknowledgement Date.}";
        }
        if (strString.length < 1) {
          if (oGbThis.oSubmissionDataEntity.billsubmissionHead.ReceiverName == "") {
            isval = false;
            strString = "{Please Enter ReceiverName.}";
          }
        }
        if (strString.length < 1) {
          if (oGbThis.oSubmissionDataEntity.billsubmissionHead.ReceiverNo == "") {
            isval = false;
            strString = "{Please Enter Receiver Number.}";
          }
          else {
            if (oGbThis.oSubmissionDataEntity.billsubmissionHead.ReceiverNo != null && (oGbThis.oSubmissionDataEntity.billsubmissionHead.ReceiverNo != "" && oGbThis.oSubmissionDataEntity.billsubmissionHead.ReceiverNo.toString().length < 10)) {
              isval = false;
              strString = "{Please Enter Valid Receiver Number.}";

            }
          }
        }
      }
    }

    // oGbThis.oSubmissionDataEntity.billsubmissionHead.IsAcknowledgement

    if (strString.length < 1) {

      if (!ManageSubmissionGcDataActions.isSubmissionContainsAtLeastOneGC()) {
        isval = false;
        strString = "{Please select alteast one Invoice}";
      }
    }

    if (!isval) {
      ManageMsgPanel.showScreenMessage('error', "Errors Found:  " + strString, oGbThis);
    }
    else {
      ManageMsgPanel.showScreenMessage('error', "", oGbThis);
    }
    return isval;
  }
}

ManageSubmissionGcDataActions = {
  reloadAllComboData: function () {
    oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oSubmissionDataEntity.billsubmissionHead, 'Party,Sender,SentVia', 'PartyName,Sender,SentVia');
  },
  isAllowGcsToAddInNewMode: function (): boolean {
    let lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oSubmissionDataEntity.billsubmissionHead)

    return true;
  },
  getNonDeletedSubmissionDetails: function (): any[] {
    let aSubmissionDetailsRecords: any[] = [];

    oGbThis.oSubmissionDataEntity.billsubmissionRemark.forEach(oSubmissionDetailRow => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oSubmissionDetailRow)) {
        aSubmissionDetailsRecords.push(oSubmissionDetailRow);
      }
    });

    return aSubmissionDetailsRecords;
  },
  isSubmissionContainsAtLeastOneGC: function (): boolean {
    let aSubmissionGCRecords: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oSubmissionDataEntity.billsubmissionRemark),
      lRetValue: boolean = (aSubmissionGCRecords.length > 0) ? true : false;
    return lRetValue
  },
  getExistingSubmissionGcRowIds: function (): string {
    let aRetValue: string[] = [], aSubmissionDetailsRecords: any[] = ManageSubmissionGcDataActions.getNonDeletedSubmissionDetails();

    return aRetValue.join();
  },
  isGcNoAlreadyExists(oSelectedGcRecord: any): boolean {
    let lRetValue: boolean = false, sLrId: string = oSelectedGcRecord.Code,
      aSubmissionDetailsRecords: any[] = ManageSubmissionGcDataActions.getNonDeletedSubmissionDetails();

    lRetValue = aSubmissionDetailsRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (parseInt(oDataRecord.InvoiceNo.Code) === parseInt(sLrId)) ? true : false;
      //console.log('isGcNoAlreadyExists() 01 Searching for LR id duplicate for '  + oDataRecord.DispatchedLr.Text + ',' + oSelectedGcRecord.Text);
      return lFound;
    });

    return lRetValue;
  },
  // addSelectedGcsToSubmissionEntity: function (): void {
  //   let lIsGcNoAlreadyExists: boolean = false,
  //     lIssSingleLr: boolean = false,
  //     sDuplicateMsg: string = "Gc No '{0}' already added to Submission, cannot add again",
  //     sSingleLrMsg: string = "Only one Lr Allow to add as selected GC wise, cannot add";
  //   if (!lIsGcNoAlreadyExists) {
  //     oGbThis.oAppLrDataLists.forEach(oSelectedLr => {
  //       let oNewSubmissionDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSubmissionDetailEmptyRecord));
  //       oNewSubmissionDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
  //       if (oGbThis.sGbEntityRowId != "-1") {
  //         oNewSubmissionDetailEmptyRecord.ParentRowId = sGbEntityRowId;
  //       }

  //       oNewSubmissionDetailEmptyRecord.InvoiceNo.Code = oSelectedLr.Code;
  //       oNewSubmissionDetailEmptyRecord.InvoiceNo.Text = oSelectedLr.Text;
  //       oNewSubmissionDetailEmptyRecord.InvoiceDate = oSelectedLr.InvoiceDate;
  //       oNewSubmissionDetailEmptyRecord.InvoiceAmount = oSelectedLr.InvoiceAmount;
  //       oNewSubmissionDetailEmptyRecord.Remark = oSelectedLr.Remark;

  //       oGbThis.oSubmissionDataEntity.billsubmissionRemark.push(oNewSubmissionDetailEmptyRecord);
  //     });
  //     // ManageCashSummary.refreshCashSummaryData();          

  //   }

  //   return;
  // },

  // addSelectedGcsToSubmissionEntity: function (): void {

  //   let sDuplicateMsg: string = "Invoice '{0}' already added, cannot add again";
  //   let sSingleLrMsg: string = "Only one invoice allowed as per configuration";

  //   let lFeatureOnViaAppVar: boolean = (parseInt(oGbThis.oAppVariables['ONELRONECASHBILL']) > 0 ? true : false);

  //   let aSelectedRecords: any[] = oGbThis.oAppLrDataLists;

  //   if (!aSelectedRecords || aSelectedRecords.length === 0) {
  //     return;
  //   }

  //   //--------------------------------------------------
  //   // 🔴 Single LR restriction check
  //   //--------------------------------------------------
  //   if (lFeatureOnViaAppVar) {
  //     let aExisting = ManageSubmissionGcDataActions.getNonDeletedSubmissionDetails();

  //     if (aExisting.length > 0 || aSelectedRecords.length > 1) {
  //       oGbThis.oComboDialogService.openConfirmDialog(
  //         'dummy',
  //         'Validation',
  //         sSingleLrMsg,
  //         ['Ok']
  //       );
  //       return;
  //     }
  //   }

  //   //--------------------------------------------------
  //   // 🟢 LOOP FOR MULTI SELECT
  //   //--------------------------------------------------
  //   aSelectedRecords.forEach(oSelectedLr => {

  //     //--------------------------------------------------
  //     // 🔴 Duplicate check per record
  //     //--------------------------------------------------
  //     let lIsGcNoAlreadyExists = ManageSubmissionGcDataActions.isGcNoAlreadyExists(oSelectedLr);

  //     if (lIsGcNoAlreadyExists) {
  //       let msg = sDuplicateMsg.replace('{0}', oSelectedLr.Text);

  //       oGbThis.oComboDialogService.openConfirmDialog(
  //         'dummy',
  //         'Duplicate Invoice',
  //         msg,
  //         ['Ok']
  //       );
  //       return; // skip only this record
  //     }

  //     //--------------------------------------------------
  //     // 🟢 Create new record
  //     //--------------------------------------------------
  //     let oNewSubmissionDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.oSubmissionDetailEmptyRecord));

  //     oNewSubmissionDetailEmptyRecord.RowId = UtilityService.getRandomRowId();

  //     if (sGbEntityRowId != "-1") {
  //       oNewSubmissionDetailEmptyRecord.ParentRowId = sGbEntityRowId;
  //     }

  //     //--------------------------------------------------
  //     // 🟢 Assign values
  //     //--------------------------------------------------
  //     oNewSubmissionDetailEmptyRecord.InvoiceNo.Code = oSelectedLr.Code;
  //     oNewSubmissionDetailEmptyRecord.InvoiceNo.Text = oSelectedLr.Text;
  //     oNewSubmissionDetailEmptyRecord.InvoiceDate = oSelectedLr.InvoiceDate;
  //     oNewSubmissionDetailEmptyRecord.InvoiceAmount = oSelectedLr.InvoiceAmount;
  //     oNewSubmissionDetailEmptyRecord.Remark = '';

  //     //--------------------------------------------------
  //     //  Push to grid
  //     //--------------------------------------------------
  //     oGbThis.oSubmissionDataEntity.billsubmissionRemark.push(oNewSubmissionDetailEmptyRecord);

  //   });

  //   //--------------------------------------------------
  //   //  Clear selection after adding
  //   //--------------------------------------------------
  //   oGbThis.oAppLrDataLists = [];

  // },

  addSelectedGcsToSubmissionEntity: function (): void {

    //--------------------------------------------------
    // 🔥 PARTY VALIDATION BEFORE ADD
    //--------------------------------------------------
    if (
      oGbThis.selectedInvoiceType === 'party' &&
      parseInt(oGbThis.oSubmissionDataEntity.billsubmissionHead.Party.Code) <= 0
    ) {
      oGbThis.oComboDialogService.openConfirmDialog(
        'dummy',
        'Validation',
        'Please select Party first',
        ['Ok']
      );
      return;
    }

    //--------------------------------------------------
    // 🔹 NORMAL FLOW
    //--------------------------------------------------
    let aSelectedRecords: any[] = oGbThis.oAppLrDataLists;

    if (!aSelectedRecords || aSelectedRecords.length === 0) {
      return;
    }

    aSelectedRecords.forEach(oSelectedLr => {

      let isDuplicate = ManageSubmissionGcDataActions.isGcNoAlreadyExists(oSelectedLr);

      if (isDuplicate) {
        return;
      }

      let oNewRecord = JSON.parse(JSON.stringify(oGbThis.oSubmissionDetailEmptyRecord));

      oNewRecord.RowId = UtilityService.getRandomRowId();

      if (sGbEntityRowId != "-1") {
        oNewRecord.ParentRowId = sGbEntityRowId;
      }

      oNewRecord.InvoiceNo.Code = oSelectedLr.Code;
      oNewRecord.InvoiceNo.Text = oSelectedLr.Text;
      oNewRecord.Party = {};
      oNewRecord.Party.Code = oSelectedLr.PartyCode;
      oNewRecord.Party.Text = oSelectedLr.PartyName;
      oNewRecord.InvoiceDate = oSelectedLr.InvoiceDate;
      oNewRecord.InvoiceAmount = oSelectedLr.InvoiceAmount;
      oNewRecord.Remark = '';

      oGbThis.oSubmissionDataEntity.billsubmissionRemark.push(oNewRecord);

    });

    oGbThis.oAppLrDataLists = [];
  },
  removeSelectedGcFromSubmissionEntity: function (sTargetId: string): void {
    let nSubmissionDtlRowId: number = parseInt(sTargetId.split('-')[1], 10),
      nRecordIndex: number = UtilityService.getDataRecordIndexByRowId(nSubmissionDtlRowId, oGbThis.oSubmissionDataEntity.billsubmissionRemark);
    let oDataRecord: any = oGbThis.oSubmissionDataEntity.billsubmissionRemark[nRecordIndex];

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(nRecordIndex, oGbThis.oSubmissionDataEntity.billsubmissionRemark);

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

