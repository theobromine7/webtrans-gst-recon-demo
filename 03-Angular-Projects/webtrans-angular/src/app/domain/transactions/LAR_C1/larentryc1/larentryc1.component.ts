//import { Component, OnInit } from '@angular/core';
import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UtilityService } from 'src/app/framework/core/utility.service';
//import { UTIL } from 'path-to-utils';
//import { ViewChild, ElementRef } from '@angular/core';
import { ObjectReference, LogisticSessionData, ControlType, EnableDisableEntry, CoreSessionData, CoreSessionService } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
interface LARDetailGroup {
  DoNumber: string;
  DoDateTime: string;
  ReceiverName: string;
  items: any[]; // replace `any` with a proper LARDetail model if available
}
let sGbComponentId = 'LGT_LARC1';
let oGbThis: any = null;
let sGbLegacySessionId: string = '';
let sGbEntityRowId: string = '';
let ManageGstCalc: any = {};

let ManageMsgPanel: any = {};
let ManageGdmSummary: any = {};
let sGbLarEntityRowId: string = '';
let sGbLhsEntityRowId: string = '';
let ManageGdmGcDataActions: any = {};
let ManageControllingBranchFilter: any = {};
let ManageGdmTypeState: any = {};
let ManageGdmClientValidations: any = {};

let ManageLinkLhsNo: any = {};
let oGbGdmEnableDisableDataMatrix: any = {};
let oGbLhsEnableDisableDataMatrix: any = {};
let ManageLhsEntityState: any = {};

@Component({
  selector: 'app-larentryc1',
  templateUrl: './larentryc1.component.html',
  styleUrls: ['./larentryc1.component.css']
})
export class Larentryc1Component implements OnInit {

  constructor(private oActivatedRoute: ActivatedRoute,
    private oRouter: Router,
    public oRestApiService: RestApiService,
    public oRafaiOrmWrapper: RafaiOrmWrapper,
    private oComboDialogService: ComboDialogService,
    private oRenderer: Renderer2,
    private oManageClientData: ManageClientData,
    private oLocalStorageService: LocalStorageService) { }
    @ViewChild('doContainer') doContainerRef!: ElementRef;

  @ViewChildren('ChequeBankLedger,Transporter,Party,Location,btnSelectRecieptBtnAdd,Buisness,Vehicle,Customer,btnSelectPendingForInvoice', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
  sDebugInfo: string = '';
  sUxMsg: string = '';
  sUxMsgMode: string = '';
  AllDOs: any[] = [];
  sUxMsga: string = '';
  sUxMsgModea: string = '';
  //AddDoCheckArray: any[] = [];

  Currentdatetime: string = '';
  doNumber: string = '';
  doDateTime: string | null = null;
  receiverName: string = '';
  transformedDetails: any[] = []
  lPageDataLoaded: Promise<boolean>;
  nComboSetupStage: number = 0;
  oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();
  lDirectPrintNewPart: boolean = true;
  oDataEntity: any = {};
  oAppVariables: any = {};
  oAppDataLists: any = {};
  RemainingLrDetails: any[] = [];
  AddDoCheckArray: string[] = [];
  // Totals (to match backend model fields)
  TAmount: number = 0;
  TTds: number = 0;
  TReceivedAmount: number = 0;
  TDeduction: number = 0;
   public currentSequence = 0;
  isLARDetailsGridDisabled = false;
  ngOnInit(): void {
    oGbThis = this;

    oGbThis.oActivatedRoute.queryParams.subscribe(oParams => {
      sGbLhsEntityRowId = oParams['LhsEntityRowId'],
        sGbLarEntityRowId = oParams['LarEntityRowId']
      sGbLegacySessionId = oParams['LegacySessionId'];

      oGbThis.getEntryPageData();
      oGbThis.updateFilteredGroupedArray();

      if (sGbLarEntityRowId >= '0') {
        this.AddDoCheckArray = [];

        Object.values(this.groupedLARDetails || {}).forEach((group: any) => {
          if (Array.isArray(group.items)) {
            group.items.forEach((item: any) => {
              const key = item.RowId > 0 ? `RID-${item.RowId}` : `P-${item.PartNo}-LR-${item.LRNO}`;
              this.AddDoCheckArray.push(key);
            });
          }
        });
        
        
        console.log("AddDoCheckArray", this.AddDoCheckArray);
      }
      oGbThis.calculateTotals();


    });
  }



  groupedLARDetails: { [doNumber: string]: LARDetailGroup } = {};
  originalGroupedLARDetails: { [doNumber: string]: LARDetailGroup } = {};
  originalGroupedLARDetailsArray: any[] = [];
  filteredGroupedLARDetailsArray: any[] = [];
  groupedLARDetailsArray: any[] = [];


  groupLARDetailsByDoNumber(): void {
    const grouped: any = {};
  
    for (const det of oGbThis.oDataEntity.lardetails) {
      const doNo = det.DoNumber || '';
  
      if (!grouped[doNo]) {
        grouped[doNo] = {
          DoNumber: doNo,
          DoDateTime: det.DoDateTime,
          ReceiverName: det.ReceiverName,
          items: [],
          SequenceNo: det.SequenceNo || 0, // Collect sequence for sorting
          IsEditable: false // default to false
        };
      }
  
      grouped[doNo].items.push(det);
  
      // Update only if not already set
      if (!grouped[doNo].DoDateTime && det.DoDateTime) {
        grouped[doNo].DoDateTime = det.DoDateTime;
      }
  
      if (!grouped[doNo].ReceiverName && det.ReceiverName) {
        grouped[doNo].ReceiverName = det.ReceiverName;
      }
  
      // Update SequenceNo if this det has higher value
      if ((det.SequenceNo || 0) > grouped[doNo].SequenceNo) {
        grouped[doNo].SequenceNo = det.SequenceNo || 0;
      }
    }
  
    // Convert to array and sort descending by SequenceNo
    const groupedArray = Object.values(grouped) as any[];
  
    groupedArray.sort((a, b) => (b.SequenceNo || 0) - (a.SequenceNo || 0));
  
    // Mark the first group (max sequence) as editable
    if (groupedArray.length > 0) {
      groupedArray[0].IsEditable = true;
    }
  
    this.groupedLARDetailsArray = groupedArray;
  
    if (this.originalGroupedLARDetailsArray.length === 0) {
      this.originalGroupedLARDetailsArray = JSON.parse(JSON.stringify(this.groupedLARDetailsArray));
    }
    if (Object.keys(this.originalGroupedLARDetails).length === 0) {
      this.originalGroupedLARDetails = JSON.parse(JSON.stringify(this.groupedLARDetailsArray));
    }
  
    this.filteredGroupedLARDetailsArray = this.groupedLARDetailsArray;
  
    console.log("Grouped & Sorted DOs:", this.groupedLARDetailsArray);
  }
  

  
  removeGroupedDO1(doKey: string): void {
    const groupIndex = this.groupedLARDetailsArray.findIndex(group => group.DoNumber === doKey);
  
    if (groupIndex !== -1) {
      const group = this.groupedLARDetailsArray[groupIndex];
  
      // Mark all items with DBAction = 3
      group.items.forEach(item => {
        if (item.DataState) {
          item.DataState.DBAction = 3;
        } else {
          item.DataState = { DBAction: 3, Valid: true, Filtered: false };
        }
      });
  
      // Don't remove from original array; just update the filtered array
      console.log("this.groupedLARDetailsArray",this.groupedLARDetailsArray)
      this.updateFilteredGroupedArray();
      console.log(`Group '${doKey}' marked for removal.`);
    } else {
      console.log(`Group '${doKey}' not found.`);
    }
  }
 
  removeGroupedDO(doKey: string): void {
    const groupIndex = this.groupedLARDetailsArray.findIndex(group => group.DoNumber === doKey);
  
    if (groupIndex !== -1) {
      const group = this.groupedLARDetailsArray[groupIndex];
  
      // 🔒 Mark all items with DBAction = 3
      group.items.forEach(item => {
        if (!item.DataState) {
          item.DataState = { DBAction: 0, Valid: true, Filtered: false };
        }
        item.DataState.DBAction = 3;
      });
  
      // Refresh filtered array
      this.updateFilteredGroupedArray();
  
      // Reset editability for all groups
      this.filteredGroupedLARDetailsArray.forEach((grp: any) => {
        grp.IsEditable = false;   // ✅ FIX: no .value
      });
  
      // ✅ Find previous group (SequenceNo - 1) and set IsEditable
      const prevGroup = this.filteredGroupedLARDetailsArray.find(
        (grp: any) =>
          grp.SequenceNo === (group.SequenceNo - 1) &&
          grp.items.some((i: any) => i.DataState.DBAction !== 3)
      );
  
      if (prevGroup) {
        prevGroup.IsEditable = true;
      } else {
        // If no previous exists, make the next non-deleted group editable
        const nextGroup = this.filteredGroupedLARDetailsArray.find(
          (grp: any) =>
            grp.SequenceNo === (group.SequenceNo + 1) &&
            grp.items.some((i: any) => i.DataState.DBAction !== 3)
        );
  
        if (nextGroup) {
          nextGroup.IsEditable = true;
        }
      }
  
      console.log("this.groupedLARDetailsArray", this.groupedLARDetailsArray);
      console.log(`Group '${doKey}' marked for removal.`);
    } else {
      console.log(`Group '${doKey}' not found.`);
    }
  }
  
  
  
  
  
  
  updateFilteredGroupedArray(): void {
    this.filteredGroupedLARDetailsArray = this.groupedLARDetailsArray.filter(group =>
      group.items.some(item => item.DataState?.DBAction !== 3)
    );
  }
  
  // removeDOBlock(index: number): void {
  //   this.AllDOs.splice(index, 1);
  // } 
  removeDOBlock(index: number): void {
    this.AllDOs.splice(index, 1);
  
    if (this.AllDOs.length > 0) {
      // Get the last DO after deletion
      const lastDO = this.AllDOs[this.AllDOs.length - 1];
  
      // Update currentSequence to last DO’s sequence
      this.currentSequence = lastDO.LineItemList[0]?.SequenceNo || 1;
  
      // Reset IsGridDisabled so only last block is editable
      this.AllDOs.forEach(doItem => doItem.IsGridDisabled = 0);
      lastDO.IsGridDisabled = this.currentSequence;
    } else {
      // No DOs left
      this.currentSequence = 0;
    }
  }
  
  
  onHeaderChange(
    doIndex: number,
    fieldName: 'DoNumber' | 'DoDateTime' | 'ReceiverName',
    value: any
  ): void {
    const doBlock = this.AllDOs[doIndex];

    if (!doBlock || !doBlock.LineItemList) return;

    // Update only this block's items
    doBlock.LineItemList.forEach(item => {
      item[fieldName] = value;
    });

    console.log(`Updated ${fieldName} for DO block ${doIndex + 1}`);
    console.log("this.AllDOs", this.AllDOs);
  }


  applyDOHeaderToAll() {
    oGbThis.DOList.forEach(item => {
      item.DoNumber = this.doNumber;
      item.DoDateTime = this.doDateTime;
      item.ReceiverName = this.receiverName;
    });
    console.log(" oGbThis.DOList", oGbThis.DOList);
  }
  onDOFieldChange(entry: any) {
    entry.value.items.forEach((lardet: any) => {
      lardet.DoNumber = entry.value.DoNumber;
      lardet.DoDateTime = entry.value.DoDateTime;
      lardet.ReceiverName = entry.value.ReceiverName;
    });
    console.log("entry", entry);
  }


  
  lIsOnAccount: boolean = false;

  onToggleOnAccount(): void {
    if (this.lIsOnAccount) {
     
      oGbThis.oDataEntity.PaymentReceiptDetails = [];

    
      this.TAmount = 0;
      this.TReceivedAmount = 0;
      this.TTds = 0;
      this.TDeduction = 0;
    }
  }
  getEntryPageData(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';

    let oDataInPackets: any = {
      "AppVariableNames": "",
      "AppListRefNames": "",
      "LarEntityRowId": sGbLarEntityRowId,
      "LhsEntityRowId": sGbLhsEntityRowId
    };

    oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
      console.log('API Response:', oApiResponse.DataOutPackets);
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';

     // console.log('Raw Backend Response:', oApiResponse.DataOutPackets['DataEntity']);

     // console.log("API Response in UI:", oApiResponse);
     // console.log("AppVariables:", oApiResponse.DataOutPackets?.AppVariables);

      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
     // console.log('Dropdown Values:', oGbThis.oAppDataLists.DOC_NOT_OK_REASON);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      oGbThis.AddDoCheckArray = oGbThis.oDataEntity.lardetails;
     // console.log("oGbThis.AddDoCheckArray", oGbThis.AddDoCheckArray)
     // console.log('Loaded Data:', oGbThis.oDataEntity);
      oGbThis.RemainingLrDetails = oGbThis.oDataEntity.lardetails;
      oGbThis.groupLARDetailsByDoNumber();
      //oGbThis.updateBalanceQty(oGbThis.oDataEntity.lardetails);

     // console.log("RemainingLrDetails", oGbThis.oDataEntity.lardetails)
      
      let rawDate = oGbThis.oDataEntity.larhead.CreateDate; // "2025/05/29"
      if (sGbLarEntityRowId === '-1') { 
         if (rawDate) {
          const date = new Date(rawDate); // parse ISO string
          const year = date.getFullYear();
          const month = (date.getMonth() + 1).toString().padStart(2, '0');
          const day = date.getDate().toString().padStart(2, '0');
          const hours = date.getHours().toString().padStart(2, '0');
          const minutes = date.getMinutes().toString().padStart(2, '0');

          oGbThis.oDataEntity.larhead.CreateDate = `${year}-${month}-${day}T${hours}:${minutes}`;
          ManageMsgPanel.showScreenMessage('info', 'Please enter LAR data to create new LAR entry', oGbThis);
          console.log("oGbThis.oLogisticSessionData.LoginUser",oGbThis.oLogisticSessionData);
          oGbThis.oDataEntity.larhead.CreatedByUser.Code = oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.larhead.CreatedByDept.Code = oGbThis.oLogisticSessionData.LoginDept.Code;
          oGbThis.oDataEntity.larhead.CreatedForAccount.Code = oGbThis.oLogisticSessionData.LoginAccount.Code;


        }

      }      
else {
  ManageMsgPanel.showScreenMessage('info', 'Existing LAR data loaded on page', oGbThis);

}
      const larDetails = oGbThis.oDataEntity?.larDetails;
      oGbThis.lPageDataLoaded = Promise.resolve(true);
      lIsNewEntity = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.larHead);
      sLoadMsg = (lIsNewEntity) ? "Please enter LAR data to create new LAR entry" : "Existing LAR data loaded on page";
      ManageMsgPanel.showScreenMessage('info', 'Existing LAR data loaded on page', oGbThis);
    });
  }

  // updateBalanceQty(lardet: any) {
  //   const qty = parseFloat(lardet.BalanceQty) || 0;
  //   const good = parseFloat(lardet.GoodQtyrec) || 0;
  //   if (good > qty) {
  //     alert("Received qty cannot be greater than Balance qty!");
  //     lardet.GoodQtyrec = qty;  // reset back to max allowed
  //     return;
  //   }
  //   lardet.BalanceQty = qty - good;
  // }

  // updateBalanceQty(row: any) {
  //   const balance = Number(row.BalanceQty) || 0; 
  //  const good = Number(row.GoodQtyrec) || 0;
  //   if (good > balance) 
  //  { 
  //   alert("Received Quantity cannot be greater than Balance Quantity!");
  //    row.GoodQtyrec = 0;
  //  return;
  //   } 
  //  // if valid, deduct from balance
  //   row.BalanceQty = balance - good;
  //   if(row.GoodQtyrec==0){
  //   if(row.GoodQtyrec == 0  && row.SequenceNo == 0 ){
  //     row.BalanceQty=row.QuantityDisplay;
  //   }
  //   else{
  //     row.BalanceQty=row.BalanceQtyoriginal
  //   }
  // }
  //   }
 
  
  updateBalanceQty(row: any) {
    //const good = Number(row.GoodQtyrec) || 0;
    const good = row.GoodQtyrec != null ? Number(row.GoodQtyrec) : 0;

    // 1) Reset balance according to condition before applying new received qty
    if (row.SequenceNo == 0) {
      row.BalanceQty = row.QuantityDisplay;
    } else {
      row.BalanceQty = row.BalanceQtyoriginal;
    }
  
    // 2) Validation
    if (good > row.BalanceQty) {
      alert("Received Quantity cannot be greater than Balance Quantity!");
      row.GoodQtyrec = 0;
      return;
    }
  
    // 3) Apply new received qty
    row.BalanceQty = row.BalanceQty - good;
  }
  
  DOList: any[] = [];

 
  addDOItemschn(): void {
    if (sGbLarEntityRowId < '0') {
      const recordsWithBalance = oGbThis.oDataEntity.lardetails.filter(
        (lr: any) => +lr.BalanceQty > 0
      );

      if (recordsWithBalance.length === 0) return;

      const allPreviousRecords = this.AllDOs.flatMap(doBlock => doBlock.LineItemList);

      const uniqueNewRecords = recordsWithBalance.filter(newRec => {
        return !allPreviousRecords.some(existing =>
          existing.PartNo === newRec.PartNo &&
          existing.QuantityDisplay === newRec.QuantityDisplay &&
          existing.GoodQtyrec === newRec.GoodQtyrec
        );
      });

      if (uniqueNewRecords.length === 0) {
        alert("No new records found to add.");
        return;
      }

      const newDOBlock = {
        DoNumber: this.doNumber || '',
        DoDateTime: this.doDateTime || null,
        ReceiverName: this.receiverName || '',
        LineItemList: [] as any[]
      };

      uniqueNewRecords.forEach((record: any) => {
        const clonedRecord = {
          ...record,
          RowId: -1,
          DataState: {
            DBAction: 0,
            Valid: true,
            Filtered: false
          }
        };
        newDOBlock.LineItemList.push(clonedRecord);
      });

      oGbThis.AllDOs.push(newDOBlock);

      // Clear form fields
      this.doNumber = '';
      this.doDateTime = null;
      this.receiverName = '';

      console.log("New DO Block Added", newDOBlock);
      console.log("oGbThis.oDataEntity.lardetails", oGbThis.oDataEntity.lardetails);
    }
    else {
      const recordsWithBalance = oGbThis.oDataEntity.lardetails.filter(
        (lr: any) => +lr.BalanceQty > 0
      );
    
      if (recordsWithBalance.length === 0) return;
    
      // Filter based on RowId (stable and unique per DB record)
      const uniqueNewRecords = recordsWithBalance.filter(newRec => {
        const key = newRec.RowId > 0 ? `RID-${newRec.RowId}` : `P-${newRec.PartNo}-LR-${newRec.LRNO}`;
        return !this.AddDoCheckArray.includes(key);
      });
    
      if (uniqueNewRecords.length === 0) {
        alert("No new records found to add.");
        return;
      }
    
      const newDOBlock = {
        DoNumber: this.doNumber || '',
        DoDateTime: this.doDateTime || null,
        ReceiverName: this.receiverName || '',
        LineItemList: [] as any[]
      };
    
      uniqueNewRecords.forEach((record: any) => {
        const clonedRecord = {
          ...record,
          RowId: -1,
          DataState: {
            DBAction: 0,
            Valid: true,
            Filtered: false
          }
        };
      
        const isDuplicate = Object.values(this.originalGroupedLARDetails || {}).some(group => {
          return group.items.some((item: any) =>
            item.PartNo === clonedRecord.PartNo &&
            item.QuantityDisplay === clonedRecord.QuantityDisplay &&
            item.GoodQtyrec === clonedRecord.GoodQtyrec &&
            item.ShortQuantity === clonedRecord.ShortQuantity &&
            item.LRNO === clonedRecord.LRNO
          );
        });
      
       
        if (!isDuplicate) {
          console.log("Adding NEW record", clonedRecord);
      
          newDOBlock.LineItemList.push(clonedRecord);
      
          const key = record.RowId > 0 ? `RID-${record.RowId}` : `P-${record.PartNo}-LR-${record.LRNO}`;
          this.AddDoCheckArray.push(key);
        } else {
          console.log("Skipping duplicate record", clonedRecord);
        }
      });
      if (!newDOBlock.LineItemList || newDOBlock.LineItemList.length === 0) {
        alert('There is no record to add in DO List.');
        return;
      }
      oGbThis.AllDOs.push(newDOBlock);
    
    
      this.doNumber = '';
      this.doDateTime = null;
      this.receiverName = '';
    
      console.log("New DO Block Added", newDOBlock);
    }
  }
  addDOItems(): void {
    const allLARDetails:any[] =    oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.lardetails);
    
    const allDOs = oGbThis.AllDOs || [];
  
    let sourceRecords: any[] = [];
  
    if (allDOs.length === 0) {
      const maxLARSequence = Math.max(...allLARDetails.map(lr => lr.SequenceNo || 0), 0);
      sourceRecords = allLARDetails.filter(lr => +lr.BalanceQty > 0 && lr.SequenceNo === maxLARSequence);
    } else {
      const lastDO = allDOs[allDOs.length - 1];
      sourceRecords = lastDO.LineItemList.filter(lr => +lr.BalanceQty > 0);
    }
    if (sourceRecords.length === 0) {
      alert("No records with remaining balance qty to process.");
      return;
    }
  
    // Step 2: Calculate correct new sequence number
    let maxSequence = 0;
  
    if (allDOs.length === 0) {
      // Get from LAR Details
      maxSequence = Math.max(...allLARDetails.map(lr => lr.SequenceNo || 0), 0);
    } else {
      // Get from existing DOs
      maxSequence = Math.max(...allDOs.map(doItem =>
        Math.max(...(doItem.LineItemList || []).map(lr => lr.SequenceNo || 0), 0)
      ), 0);
    }
  
    const newSequence = maxSequence + 1;
    this.currentSequence = newSequence;
  
    // Step 3: Create new DO block
    const newDOBlock = {
      DoNumber: this.doNumber || '',
      DoDateTime: this.doDateTime || null,
      ReceiverName: this.receiverName || '',
      LineItemList: [] as any[],
      IsGridDisabled: newSequence  // Mark current as enabled
    };
  
    // Step 4: Clone records
    console.log("filteredGroupedLARDetailsArray",this.filteredGroupedLARDetailsArray)
    sourceRecords.forEach((record: any) => {
      const clonedRecord = {
        ...record,
        RowId: -1,
        SequenceNo: newSequence,
        isAddedToDO: true,
        GoodQtyrec: 0,
        BalanceQtyoriginal:record.BalanceQty,
        DataState: {
          DBAction: 0,
          Valid: true,
          Filtered: false
        }
      };
      newDOBlock.LineItemList.push(clonedRecord);
    });
  
    // Step 5: Disable previous DOs
    allDOs.forEach(doItem => {
      doItem.IsGridDisabled = 0;
    });
  
    // Step 6: Add new DO block
    allDOs.push(newDOBlock);
  
    // Step 7: Clear inputs
    this.doNumber = '';
    this.doDateTime = null;
    this.receiverName = '';
  
    console.log('New DO Block Added:', newDOBlock);
    setTimeout(() => {
      if (this.doContainerRef?.nativeElement) {
        this.doContainerRef.nativeElement.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }, 100);
  }
  
  

 
  getEntryPageData1(): void {
    let lReadyToCallApi = false, sContext = 'getEntryPageData';
    let oDataInPackets: any = {
      "AppVariableNames": "AllConrForGodownBranchwise,ADDRESS_COMPARE,ActWt_cond_chk,Arco_STAX_cond,AutoWeight,BII_RECEIPTDATELOCK,CFT_BASE_FT_OR_INCH,COD_Amount,Chargedwt_cond_chk,Chk_Party_CreditPeriod,Clear_lr_Party_flds,Cntr_toBranch,ContractRateCompare,DelAtDisabled,FOV_Branch,FOV_value,GCPayableCond,GC_payable_by_Cond,GcPayableByEnable,IS_DATA_ACCESS_APPL,InvValue_cond_chk,Inv_No_cmp,Inv_Value_cmp,IsRouteComp,Jumping_Lr,LRChargesAmount,LR_INVNO_LENGTH,LR_INVNo_Duplicate,LR_InvNo_Val,LR_SP,LrUpdate,MAX_ITEM_IN_LR,MAX_SEARCH_PAGE_ROWS,MENUXML,Manually_Del_At,ODASALESCONTRACTKMWISE,ODC_BRANCH,PAIDLRSERTAXFORBATCO,PARTYWISE,PartyContractUnit,PreventDoublePrint,ReverseCollDel,SERIES_LENGTH,SaleCntrODA,ScheduledDateLog,Service_tax,TBBHide_cond_chk,Tolerance,Tolerance_Enable,UPDATE_LR_SP,consgmt_contract_unitwise,default_contract_chrge,hideTBBrateFromLR,lr_CFT_default_value,lr_cc_attach,lr_fov_Self_value,lr_fov_Transporter_value,lr_self,removepostback,sale_freight_0_applicable,shedule_date_masterwise,JWF-LR-SAVE-QUEUE,JWF-LR-PAGE-TYPE,JWF-LRDTLS-CUSTOM-ITEMDESC,JWF-LRDTLS-CUSTOM-ONKAR,JWF-LRDTLS-CUSTOM-CHIRAG,JWF-MANUAL-PINCODE,GST_EFFECTIVE_DATE,E_WAY_BILL_SAME_STATE,E_WAY_BILL,JWF-SHOW-PARKED-VEHICLES,JWF-CANCEL-GC-ENTRY-ENABLED,MALL,MODERN TRADE,CHECKEWAYBINNNO,JWF_COMPARE_EWAYBILL_GST,JWF_LR_GENERATE_EWAYBILLNO",
      "AppListRefNames": "INDENT_TYPE,MOVEMENT_TYPE,TARRIF_TYPE,DELIVERY_TYPE,TRANSPORT_MODE,BILL_RECEIPT_TYPES,GC_PAYABLE_BY,PACKAGING_TYPES,LR_TYPES,LR_PAYMENT_TYPES,LR_STATE,COLLECTION_TYPE,INDENT_MODE,ETA_REASON,VEHICLE_TYPES,LR_OPS_STATUS",
      "EntityRowId": sGbEntityRowId
    }
    oGbThis.oRestApiService.getPostApiResponse('LGT_PAYMENTRECEIPT', sContext, oDataInPackets, true, function (oApiResponse: any) {
      let lIsNewEntity: boolean = false, sLoadMsg: string = '';
      oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);
      oGbThis.oAppDataLists = JSON.parse(oApiResponse.DataOutPackets["DropdownList"]);
      oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets["DataEntity"]);
      let rawDate = oGbThis.oDataEntity.paymentReceiptHead.BillDate; // "2025/05/29"
     // oGbThis.updateBalanceQty(oGbThis.oDataEntity.lardetails);
      console.log("oGbThis.oDataEntity.lardetails", oGbThis.oDataEntity.lardetails)

      if (rawDate) {
        const date = new Date(rawDate); // parse ISO string
        const year = date.getFullYear();
        const month = (date.getMonth() + 1).toString().padStart(2, '0');
        const day = date.getDate().toString().padStart(2, '0');
        const hours = date.getHours().toString().padStart(2, '0');
        const minutes = date.getMinutes().toString().padStart(2, '0');

        oGbThis.oDataEntity.paymentReceiptHead.BillDate = `${year}-${month}-${day}T${hours}:${minutes}`;
      }
      console.log("Data", oGbThis.oDataEntity);

      oGbThis.sDetailEmpty = oApiResponse.DataOutPackets["DetailEmptyRecord"];

      oGbThis.DetailEmptyRecord = JSON.parse(oGbThis.sDetailEmpty);


      console.log("RemainingLrDetails", this.RemainingLrDetails)
      oGbThis.DetailEmptyRecord.RowId = UtilityService.getRandomRowId();
      oGbThis.calculateTotals();
      if (sGbEntityRowId === '-1') {
        ManageMsgPanel.showScreenMessage('info', 'Please Create new Payment receipt entry', oGbThis);
      }
      else {
        ManageMsgPanel.showScreenMessage('info', 'Existing data load on page', oGbThis);
      }
      //oGbThis.setupLhsEnableDisableDataMatrix();
      oGbThis.lPageDataLoaded = Promise.resolve(true);


    });
  }


  isSubmitting: boolean = false;
  onSubmitForm(oEvent: any): void {
    if (this.isSubmitting) {
      return;
    }
    // // ✅ Push DOList into lardetails before saving
    // this.DOList.forEach(doItem => {
    //   const alreadyInLardetails = oGbThis.oDataEntity.lardetails.some(ld =>
    //     ld.LRNO === doItem.LRNO && ld.PartNo === doItem.PartNo
    //   );

    //   oGbThis.oDataEntity.lardetails.push({ ...doItem });
    //   console.log(" oGbThis.oDataEntity.lardetails", oGbThis.oDataEntity.lardetails);

    //});
    // Push all DO Line Items into lardetails (avoiding duplicates)
    const invalidField1 = oGbThis.ValidateInvoiceDetails();
    if (invalidField1 !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField1}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    oGbThis.AllDOs.forEach(doBlock => {
      doBlock.LineItemList.forEach((doItem: any) => {
        const alreadyExists = oGbThis.oDataEntity.lardetails.some(ld =>
          ld.LRNO === doItem.LRNO &&
          ld.PartNo === doItem.PartNo
        );
        oGbThis.oDataEntity.lardetails.push({ ...doItem });

      });
    });
    oGbThis.oDataEntity.lardetails = oGbThis.oDataEntity.lardetails.filter(item => {
      return typeof item === 'object' && item !== null && !Array.isArray(item);
    });

    console.log("Updated lardetails after saving:", oGbThis.oDataEntity.lardetails);

    let sUserEntryEntityGraph: string = JSON.stringify(oGbThis.oDataEntity),
      oDataInPackets: any = { "DataEntity": sUserEntryEntityGraph },
      oDataSaveInfo: any = {}, sContext = "saveEntityGraph",
      lIsNewDataEntity: boolean = oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.larhead);
      let operationMessage = lIsNewDataEntity

      ? "Record saved successfully"
      : "Record updated successfully";
    const invalidField = oGbThis.ValidateInvoiceDetails();
    //sValidationsFailedMsg = oGbThis.ManagePresaveValidations();
    if (invalidField !== "") {
      ManageMsgPanel.showScreenMessage('error', `${invalidField}.`, oGbThis);
      this.isSubmitting = false;
      return;
    }
    else if (confirm('Are you sure you want to Save Entry?')) {
      console.log("Post Data", oDataInPackets);
      console.log("Data", oGbThis.oDataEntity);
      oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, (oApiResponse: any) => {
        oGbThis.oComboDialogService.openInfoDialog('Save', 'Save Status', oApiResponse.DataOutPackets["StatusMsg"], ['ok'])
          .afterClosed().subscribe(() => {
            if (oApiResponse.Result < 0) {
              console.error(oApiResponse.ErrorMsg);
            } else {
              console.log("datapass", oApiResponse)
              oGbThis.oDataEntity = JSON.parse(oApiResponse.DataOutPackets['DataEntity']);
              const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
              const updatedrowid = oApiResponse.DataOutPackets.DocRowId;

              // confirm(statusMessage);

              console.log('Data saved successfully:', oApiResponse.DataOutPackets);
              if (sGbEntityRowId == '-1') {
                oGbThis.onClickGoToNewEntry(oEvent, '-1');
              }
              else { oGbThis.onClickGoToNewEntry(oEvent, updatedrowid); }

              console.log('Data saved successfully:', oApiResponse.DataOutPackets);
              if (lIsNewDataEntity) {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
                // ManageMsgPanel.showScreenMessage('info', sLoadMsg, oGbThis);


              } else {
                ManageMsgPanel.showScreenMessage('info', statusMessage, oGbThis);
              }
              //oGbThis.onClickGoToLhsList();
            }
          });
        this.isSubmitting = false;
      });
    } else {
      this.isSubmitting = false;
    }
  }
  onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";   
    const LhsEntityRowId='-1'
    let sRoutePath: string = "LarEntryC1";
   // let sRoutePath: string = "PreCntrEntry";
    this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
      this.oRouter.navigate(
        [sRoutePath], {
          queryParams:
            { LegacySessionId: sGbLegacySessionId,LhsEntityRowId:'-1', LarEntityRowId: sEntityRowId },
          queryParamsHandling: null
        }
    
      );
    });
  }
  // --LhsEntityRowId=-1&LarEntityRowId=268806459
  // onClickGoToNewEntry(oEvent: any, sEntityRowId: any) {
  //   // let sRoutePath: string = "/App/lhs-entry";   
  //   let sRoutePath: string = "/ReceiptEntry";
  //   oGbThis.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
  //     oGbThis.oRouter.navigate(
  //       [sRoutePath], {
  //       queryParams: { EntityRowId: sEntityRowId }, queryParamsHandling: null
  //     }

  //     );
  //   });
  // }

  validateMaxLength(event: KeyboardEvent, maxLength: number): boolean {
    let input = event.target as HTMLInputElement;

    if (input.value.length >= maxLength) {
      event.preventDefault(); // Prevent entering more characters
      return false;
    }
    return true;
  }

  ValidateInvoiceDetails1(): string {
    let msg = '';
    let rowNumber = 1;
  
   
    const groupedEntries = Object.values(this.filteredGroupedLARDetailsArray || {});
    groupedEntries.forEach((entry: any) => {
      let missingFields: string[] = [];
  
      if (!entry.DoNumber || entry.DoNumber.trim() === '') {
        missingFields.push("DO Number");
      }
      if (!entry.DoDateTime) {
        missingFields.push("DO Date");
      }
      if (!entry.ReceiverName || entry.ReceiverName.trim() === '') {
        missingFields.push("Receiver Name");
      }
  
      if (missingFields.length > 0) {
        msg += `Row ${rowNumber}: (${missingFields.join(', ')}) is required in existing DO.\n`;
      }
  
      rowNumber++;
    });
  
   
    (this.AllDOs || []).forEach((doBlock: any) => {
      let missingFields: string[] = [];
  
      if (!doBlock.DoNumber || doBlock.DoNumber.trim() === '') {
        missingFields.push("DO Number");
      }
      if (!doBlock.DoDateTime) {
        missingFields.push("DO Date");
      }
      if (!doBlock.ReceiverName || doBlock.ReceiverName.trim() === '') {
        missingFields.push("Receiver Name");
      }
  
      if (missingFields.length > 0) {
        msg += `Row ${rowNumber}: (${missingFields.join(', ')}) is required in added DO.\n`;
      }
  
      rowNumber++;
    });
  
    return msg.trim();
  }
  ValidateInvoiceDetails(): string {
    let msg = '';
    let rowNumber = 1;
  
    // First validate ADDED DOs (AllDOs comes first now)
    (this.AllDOs || []).forEach((doBlock: any) => {
      let missingFields: string[] = [];
  
      if (!doBlock.DoNumber || doBlock.DoNumber.trim() === '') {
        missingFields.push("DO Number");
      }
      if (!doBlock.DoDateTime) {
        missingFields.push("DO Date");
      }
      if (!doBlock.ReceiverName || doBlock.ReceiverName.trim() === '') {
        missingFields.push("Receiver Name");
      }
  
      if (missingFields.length > 0) {
        msg += `Row ${rowNumber}: (${missingFields.join(', ')}) is required in added DO.\n`;
      }
  
      rowNumber++;
    });
  
    // Then validate EXISTING DOs
    const groupedEntries = Object.values(this.filteredGroupedLARDetailsArray || {});
    groupedEntries.forEach((entry: any) => {
      let missingFields: string[] = [];
  
      if (!entry.DoNumber || entry.DoNumber.trim() === '') {
        missingFields.push("DO Number");
      }
      if (!entry.DoDateTime) {
        missingFields.push("DO Date");
      }
      if (!entry.ReceiverName || entry.ReceiverName.trim() === '') {
        missingFields.push("Receiver Name");
      }
  
      if (missingFields.length > 0) {
        msg += `Row ${rowNumber}: (${missingFields.join(', ')}) is required in existing DO.\n`;
      }
  
      rowNumber++;
    });
  
    return msg.trim();
  }
  trackBySeq = (_: number, block: any) => block?.SequenceNo ?? _;
trackByRowId = (_: number, row: any) => row?.RowId ?? _;

getTotalBal(block: any): number {
  return (block?.LineItemList || []).reduce((sum: number, r: any) => sum + (+r.BalanceQty || 0), 0);
}

onHeaderChangeBySeq(seq: number, key: string, value: any) {
  const idx = this.AllDOs.findIndex((b: any) => (b.SequenceNo || 0) === seq);
  if (idx >= 0) {
    this.AllDOs[idx][key] = value;
  }
}

removeDOBlockBySeq(seq: number) {
  const idx = this.AllDOs.findIndex((b: any) => (b.SequenceNo || 0) === seq);
  if (idx >= 0) {
    this.removeDOBlock(idx);
  }
}

  processcnEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = false,
      lTelrikEnableState: boolean = null, sCurrentGdmType: string = '';

    if (oGbThis.oDataEntity.larhead.IsDisable) {
      lRetValue = true;
    }
    
    else {
      switch (sControlId) {
        case 'ExpectedCollectionDate':

          lRetValue = sGbEntityRowId != '-1'
          break;
        default:
      }
    }
    return lRetValue;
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
    let sLoadMsg: string = '';
    oGbThis.nComboSetupStage = 2;
    //ManageGdmTypeState.manageGdmTypeState('ngAfterViewChecked() Combo setups are done');

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.paymentReceiptHead)) {
      sLoadMsg = "Please enter data to create new entry";

    }
    else {
      sLoadMsg = "Selected record is open, data can be modified and saved";
    }
    ManageMsgPanel.showScreenMessage('info', sLoadMsg, 'head');

  }
  setupLhsEnableDisableDataMatrix(): void {
    oGbLhsEnableDisableDataMatrix = {
      "LhsType": new EnableDisableEntry(ControlType.Html, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      "FinalBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      "Party": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageLhsEntityState.isLockGdmSelectionFields()"),
      "DestinationCity": new EnableDisableEntry(ControlType.TelrikJqCombo, "sLhsType === 'FTL_GDM' ? false : true"),
      "DemandAmount": new EnableDisableEntry(ControlType.Html, "ManageDemandProcess.isDemandDisabled()"),
      "btnSelectGdmListAvailableForLhs": new EnableDisableEntry(ControlType.Html, "ManageLhsGdmDataActions.canGdmsAddedToLhs(0)"),
      "btnSaveLhsEntry": new EnableDisableEntry(ControlType.Html, "(oGbThis.oLhsDataEntity.lhsHead.IsDisableModify === true && !oGbThis.IsAdmin()) ? true : false"),
      "btnApplyPurchaseContract": new EnableDisableEntry(ControlType.Html, "ManageLhsApplyContract.isApplyButtonDisabled() "),
      "ChequeOrTransactionId": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
      "ChequeOrTransactionDate": new EnableDisableEntry(ControlType.Html, "sPayModeRefText === 'CASH' ? true : false"),
      "BankName": new EnableDisableEntry(ControlType.TelrikJqCombo, "sPayModeRefText === 'CASH' ? true : false"),
      "DirectPrintNewLhs": new EnableDisableEntry(ControlType.Html, "!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)"),
      "PetrolPumpVendor": new EnableDisableEntry(ControlType.TelrikJqCombo, "!ManagePetrolPumpVendor.isInputDisabled()"),
      "TouchingBranch": new EnableDisableEntry(ControlType.TelrikJqCombo, "ManageAddManualRoutes.isInputDisabled()"),
      "btnPrint": new EnableDisableEntry(ControlType.Html, "oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oLhsDataEntity.lhsHead)")
    };
  }
  ManageLhsEntityState = {
    reloadAllComboData: function () {
      // oGbThis.oComboDialogService.autoPopulateComboTexts(oGbThis.oLhsDataEntity.lhsHead, 
      //   'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch', 'FinalBranch,DestinationCity,VehicleRtoNo,VehicleVendor,VehicleType,PetrolPumpVendor,BalancePayableAtBranch');
    },
    isLockGdmSelectionFields() {
      let aLhsDetails: any[] = oGbThis.oRafaiOrmWrapper.getNonDeletedDataRecords(oGbThis.oDataEntity.PaymentReceiptDetails),
        lRetValue: boolean = ((aLhsDetails.length > 0)

          //||(oGbThis.oLhsDataEntity.lhsHead.IsDisableModify)
        ) ? true : false;
      return lRetValue;
    }
  };
  /* Centralized method which evaluates enable/disable condition and return value to angular for [disabled]=condition feature */
  processLhsEnableDisableDataMatrix(sControlId: string): boolean {
    let lRetValue: boolean = null, oSpecification: EnableDisableEntry = oGbLhsEnableDisableDataMatrix[sControlId],
      lTelrikEnableState: boolean = null, sLhsType: string = '', sPayModeRefText: string = '',
      aNonCashAdvanceFields: string[] = ['ChequeOrTransactionId', 'ChequeOrTransactionDate', 'BankName'];

    /* Type script variable 'sLhsType' in condition expression for 'DestinationCity' must be avaialble in scope when eval(condition) done */
    if (sControlId === 'DestinationCity') {
      sLhsType = UtilityService.getAppDropdownListElementByCode(oGbThis.oAppDataLists,
        'BILL_RECEIPT_TYPES',
        oGbThis.oDataEntity.paymentReceiptHead.ReceiptTypeObj.Code
      ).RefText;
    }

    // /* Type script variable 'sPayModeRefText' in condition expression for 'non cash mandatory fields' must be avaialble in scope when eval(condition) done */  
    // if ((oGbThis.oLhsDataEntity.lhsAdvances.length > 0) && (aNonCashAdvanceFields.indexOf(sControlId) > -1)) {
    //   sPayModeRefText = UtilityService.getAppDropdownListElementByCode(
    //     oGbThis.oAppDataLists,
    //     'BILL_RECEIPT_TYPES',
    //     oGbThis.oLhsDataEntity.lhsAdvances[oGbThis.nLhsAdvanceActiveRecord].PayMode.Code
    //   ).RefText; 
    // }

    try {
      if (oSpecification) {
        lRetValue = eval(oSpecification.Condition);
        // for Telrik control value to be reversed for Telrik API call, disabled = true means lTelrikEnableState = true
        if (oSpecification.ControlType === ControlType.TelrikJqCombo) {
          lTelrikEnableState = (lRetValue) ? false : true;
          oGbThis.oComboDialogService.enableOrDisableComboInputs(sControlId, lTelrikEnableState);
        }
        //console.log(' sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oSpecification.ControlType + ' , ' + lRetValue + ' , ' + lTelrikEnableState);
      }
    } catch (oError) {
      console.log('sControlId , oSpecification.Type, lRetValue ' + sControlId + ' , ' + oError.message);
    }
    return lRetValue;
  }


  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectFromBranchForRoute':
        //  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToBranchForRoute':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromBranchForB2A':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectPendingForInvoicing':
        // oSearchDataSpec.CustomSearchParms['nLoginUserRowId '] = oGbThis.oLogisticSessionData.LoginUser.Code;
        oSearchDataSpec.CustomSearchParms['nCustomerRowId'] = oGbThis.oDataEntity.custInvoiceHead.ChallenFor.Code;

        oSearchDataSpec.CustomSearchParms['Prov_Month'] = oGbThis.oDataEntity.custInvoiceHead?.ProvisionMonth.Code;
        oSearchDataSpec.CustomSearchParms['Prov_Year'] = oGbThis.oDataEntity.custInvoiceHead?.ProvisionYear.Code;
        oSearchDataSpec.ExcludeRowIds = oGbThis.getExcludeRowIds();
        break;


      case 'SelectToAreaForB2A':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromPincodeP2P':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
        break;
      case 'SelectToPincodeP2P':
        // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;@PartyRowId
        break;
      case 'SelectBillReciept':
        oSearchDataSpec.CustomSearchParms['PartyRowId'] = oGbThis.oDataEntity.paymentReceiptHead.Customer.Code;
        break;

      case 'SelectCommonBank':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oGbThis.oLogisticSessionData.LoginBranch.Code;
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
      case 'select_Party':
        oGbThis.oDataEntity.paymentReceiptHead.Customer.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.paymentReceiptHead.Customer.Text = aSelectedRecords[0].Text;
        // sShowInDebug = JSON.stringify(oGbThis.DistanceMasterEntity.FromBranch);
        sComboTargetId = 'Party';
        break;
      case 'SelectCommonBank':
        oGbThis.oDataEntity.paymentReceiptHead.ChequeBankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.paymentReceiptHead.ChequeBankLedger.Text = aSelectedRecords[0].Text;
        //sShowInDebug = JSON.stringify(oGbThis.oCashDataEntity.cashchallenHead.Bank.Code);
        sComboTargetId = 'ChequeBankLedger';
        break;
      case 'SelectBillReciept':
        oGbThis.transformedDetails = [];
        aSelectedRecords.forEach(oSelectedRecord => {

          let oNewLhsDetailEmptyRecord: any = JSON.parse(JSON.stringify(oGbThis.DetailEmptyRecord));
          oNewLhsDetailEmptyRecord.RowId = UtilityService.getRandomRowId();
          oNewLhsDetailEmptyRecord.ChallanId.Code = oSelectedRecord.Code;
          oNewLhsDetailEmptyRecord.ChallanId.Text = oSelectedRecord.Text;
          oNewLhsDetailEmptyRecord.PayType.Code = '1001';
          oNewLhsDetailEmptyRecord.Amount = oSelectedRecord['Total_amount'];
          oNewLhsDetailEmptyRecord.Balance = oSelectedRecord['balance'];
          oNewLhsDetailEmptyRecord.ReceivedAmount = oSelectedRecord['recd_amt'];
          oNewLhsDetailEmptyRecord.Branch = oSelectedRecord['Chal_createdby_branch_BRANCH_NAME'];
          oNewLhsDetailEmptyRecord.Tds = oSelectedRecord['tds'];
          oNewLhsDetailEmptyRecord.ExcessAmount = oSelectedRecord['excess_amt'];
          oNewLhsDetailEmptyRecord.Deduction = oSelectedRecord['deduction'];





          oGbThis.oDataEntity.PaymentReceiptDetails.push(oNewLhsDetailEmptyRecord);
          oGbThis.ManageLhsEntityState.isLockGdmSelectionFields()
          console.log("Updated Invoice Details:", oGbThis.oDataEntity.PaymentReceiptDetails);



        });
        // let ltransformedDetails = oGbThis.TransformChallenDetails(oGbThis.oDataEntity.PaymentReceiptDetails);

        // oGbThis.transformedDetails.push(...ltransformedDetails) ;

        //console.log("Transformed Details",oGbThis.transformedDetails)

        setTimeout(() => {
          oGbThis.calculateTotals(); // Call your totals method
        }, 0);
        sComboTargetId = 'btnSelectRecieptBtnAdd';
        break;


      default:
    }







  }
  get isPartyDisabled(): boolean {
    return oGbThis.oDataEntity?.PaymentReceiptDetails?.length > 0;
  }
  // calculateTotals(): void {
  //   // Reset totals
  //   this.TAmount = 0;
  //   this.TTds = 0;
  //   this.TReceivedAmount = 0;
  //   this.TDeduction = 0;

  //   oGbThis.oDataEntity.PaymentReceiptDetails.forEach(detail => {
  //     this.TAmount += Number(detail.Amount) || 0;
  //     this.TTds += Number(detail.Tds) || 0;
  //     this.TReceivedAmount += Number(detail.ReceivedAmount) || 0;
  //     this.TDeduction += Number(detail.Deduction) || 0;

  //   });

  //   // Optionally assign to parent entity if it's part of payload
  //   oGbThis.oDataEntity.paymentReceiptHead.TAmount = this.TAmount;
  //   oGbThis.oDataEntity.paymentReceiptHead.TTds = this.TTds;
  //   oGbThis.oDataEntity.paymentReceiptHead.TReceivedAmount = this.TReceivedAmount;
  //   oGbThis.oDataEntity.paymentReceiptHead.TDeduction = this.TDeduction;
  // }
  calculateTotals(): void {
    // Reset totals
    this.TAmount = 0;
    this.TTds = 0;
    this.TReceivedAmount = 0;
    this.TDeduction = 0;

    oGbThis.oDataEntity.PaymentReceiptDetails.forEach(detail => {
      const amount = Number(detail.Amount) || 0;
      const received = Number(detail.ReceivedAmount) || 0;
      const tds = Number(detail.Tds) || 0;
      const deduction = Number(detail.Deduction) || 0;
      const excess = Number(detail.ExcessAmount) || 0;

      // Update totals
      this.TAmount += amount;
      this.TTds += tds;
      this.TReceivedAmount += received;
      this.TDeduction += deduction;

      // Calculate and update balance for each record
      detail.Balance = amount - (received + tds + deduction + excess);
    });

    // Assign totals to paymentReceiptHead if needed
    oGbThis.oDataEntity.paymentReceiptHead.TAmount = this.TAmount;
    oGbThis.oDataEntity.paymentReceiptHead.TTds = this.TTds;
    oGbThis.oDataEntity.paymentReceiptHead.TReceivedAmount = this.TReceivedAmount;
    oGbThis.oDataEntity.paymentReceiptHead.TDeduction = this.TDeduction;
  }


  onRemoveDepartmentDetail(index: number): void {
    const confirmation = window.confirm('Are you sure you want to delete this record?');
    if (confirmation) {
      oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index, oGbThis.oDataEntity.PaymentReceiptDetails);
    }
  }
  onFormChangeEvent(oEvent: any) {
  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = "LarViewListC1";

    oGbThis.oRouter.navigate([sRoutePath], {
      queryParams:
        { LegacySessionId: sGbLegacySessionId }, queryParamsHandling: null
    }
    );
  }
}

ManageMsgPanel = {
  showScreenMessage: function (sMsgType: string, sMsg: string, page: string): void {
    if (page === 'advance') {
      oGbThis.sUxMsgModeAD = sMsgType;
      oGbThis.sUxMsgAD = sMsg;

    } else {
      oGbThis.sUxMsgMode = sMsgType;
      oGbThis.sUxMsg = sMsg;
    }
  }
};
