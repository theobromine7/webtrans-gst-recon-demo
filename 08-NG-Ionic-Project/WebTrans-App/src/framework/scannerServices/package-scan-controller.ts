import {CommonModule} from '@angular/common';
import {ScannerService} from './scanner.service';
import {HandheldScannerComponent} from './handheld-scanner.component';
import {PackageHistoryDialogComponent} from './package-history-dialog.component';
import {mapGdmItemScans,restoreGdmScreenCounts} from './gdm-package-mapping';
import {OperationMessageComponent as PackageListDialog} from 'src/app/shared/operation-dialog.service';
import {MatDialog,MatDialogRef} from '@angular/material/dialog';
import {NgZone} from '@angular/core';

import {activeRows,aggregatePayload,applyPackage,packageInfo,parsePackageCode,parsePackageHistory,quantitySummary,remainingQty,rowCn,scanCompletionIssues,scanCount} from './package-scan';
export interface ScanPageAdapter {
 module:'GDM'|'DRS'|'Settlement'|'LAR'|'Delivery'; head:string; details:string;
 scanRows?:(entity:any)=>any[];
 saveConfirmation?:'api'|'quantities';
 quantityValidationEnabled?:()=>boolean;
 setRecord?:(id:string)=>void;
 entity:()=>any; setEntity:(entity:any)=>void; context:()=>any; setContext:(context:any)=>void;
 session:()=>any; record:()=>string; editable:()=>boolean; mark:(row:any)=>void;
 newDraftToken?:()=>string|null;serviceUrl?:()=>string;lookup?:(lr:string)=>Promise<any>; reload:()=>void;
}
/** Per-page instance: never shares draft state between GDM and DRS. */
export class PackageScanController {
 draftError=false;ready=false;busy=false;saving=false;unconfirmed=false;message='';draftStatus='';key='';
 persistenceWarning='';
 private scanQueues=new Map<string,Promise<any>>();private pending=0;private epoch=0;
 private draftAlias='';private routeRecord='';private recordIdentity='';private saveTimer?:ReturnType<typeof setTimeout>;private lookups=new Map<string,Promise<any>>();private timer?:ReturnType<typeof setInterval>;
 private handy?:MatDialogRef<HandheldScannerComponent>;private baseline='';private fingerprint='';
 private reconciling=false;
 constructor(public adapter:ScanPageAdapter,private scanner:ScannerService,private dialog:MatDialog,private zone:NgZone){}
 private rowsOf(entity:any){return this.adapter.scanRows?.(entity)||entity?.[this.adapter.details]||[];}
 get rows(){return this.rowsOf(this.adapter.entity());}
 get summary(){return quantitySummary(this.rows);}
 get canScan(){return !this.draftError&&this.ready&&!this.saving&&!this.unconfirmed&&this.adapter.editable();}
 get sortedRows(){return [...this.rows].sort((a,b)=>Number(scanCount(b)>0&&remainingQty(b)>0)-Number(scanCount(a)>0&&remainingQty(a)>0));}
 private newToken():string{return globalThis.crypto?.randomUUID?.()||Date.now().toString(36)+'-'+Math.random().toString(36).slice(2);}
 private scope(){
  const s=this.adapter.session();if(!s?.LoginUser?.Code)throw new Error('Sign in before storing scans.');
  const routeRecord=this.adapter.record()||'-1';if(this.routeRecord&&this.routeRecord!==routeRecord)this.recordIdentity='';this.routeRecord=routeRecord;
  const record=this.recordIdentity||routeRecord;
  const scope=[this.adapter.serviceUrl?.()||'',s.LoginAccount?.Code,s.LoginUser.Code,s.LoginBranch?.Code,s.FinancialYear,this.adapter.module,record];
  if(record==='-1'){
   const tokenKey='webtrans:new-draft:'+JSON.stringify(scope.slice(0,-1));
   let token=this.adapter.newDraftToken?.()||localStorage.getItem(tokenKey);if(this.adapter.newDraftToken?.())localStorage.setItem(tokenKey,token!);if(!token){token=this.newToken();localStorage.setItem(tokenKey,token);}scope.push(token);
  }
  return 'webtrans:packages:v1:'+JSON.stringify(scope);
 } restore():boolean {
  if(this.reconciling)return false;
  try{this.key=this.scope();let raw=localStorage.getItem(this.key);if(!raw)return false;let draft=JSON.parse(raw);if(draft.redirect){this.draftAlias=this.key;const expected=JSON.parse(this.key.slice('webtrans:packages:v1:'.length)).slice(0,6);const target=JSON.parse(String(draft.redirect).slice('webtrans:packages:v1:'.length)).slice(0,6);if(JSON.stringify(expected)!==JSON.stringify(target))throw new Error('Draft scope does not match this session.');this.key=draft.redirect;raw=localStorage.getItem(this.key);if(!raw)return false;draft=JSON.parse(raw);}
   if(draft.version!==1||!draft.entity?.[this.adapter.head]||!Array.isArray(draft.entity?.[this.adapter.details]))throw new Error('Draft is unreadable. Keep device data and contact support.');
   this.adapter.setEntity(draft.entity);this.adapter.setContext(draft.context);this.unconfirmed=!!draft.unconfirmed;this.persistenceWarning=draft.persistenceWarning||'';this.recordIdentity=draft.recordIdentity||this.recordIdentity;if(Number(this.recordIdentity)>0){this.adapter.setRecord?.(this.recordIdentity);this.routeRecord=this.adapter.record();}this.baseline=draft.baseline||'';this.ready=true;this.draftStatus='Local draft restored';this.track();return true;
  }catch(error:any){this.draftError=true;this.message=error.message;return false;}
 }
 loaded(){const itemCountsVerified=this.adapter.module!=='GDM'||!activeRows(this.adapter.entity()?.gdmDetail||[]).length||restoreGdmScreenCounts(this.adapter.entity());this.key=this.scope();this.baseline=JSON.stringify(this.adapter.entity());this.ready=true;this.lookups.clear();
  if(this.reconciling){
   this.reconciling=false;
   try{const draft=JSON.parse(localStorage.getItem(this.key)||'null');if(draft){
    const localRows=activeRows(this.rowsOf(draft.entity)),savedRows=activeRows(this.rows);
    if(!localRows.every(row=>savedRows.filter(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase()&&Number(saved.LrQuantity)===Number(row.LrQuantity)).length===1))throw new Error('Saved CN details changed. Keep the local draft and reconcile with support.');
    for(const row of localRows){const saved=savedRows.find(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase());if(scanCount(saved)>scanCount(row))throw new Error('The server contains additional scans. Keep both histories and reconcile with support.');}
    const confirmed=itemCountsVerified&&savedRows.length===localRows.length&&Number(this.adapter.entity()?.[this.adapter.head]?.ScannedTotalQty)===quantitySummary(localRows).scanned
     &&localRows.every(row=>{const saved=savedRows.find(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase());return saved.ScannedQty!==undefined&&scanCount(saved)===scanCount(row);});
    for(const row of localRows){const saved=savedRows.find(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase());saved._ScanPackages=row._ScanPackages||[];saved._ScanTimes=row._ScanTimes||{};if(!confirmed){saved.ScannedQty=scanCount(row);this.adapter.mark(saved);}}
    this.unconfirmed=false;
    if(confirmed){
     this.persistenceWarning='';this.message='Saved package quantities verified.';this.draftStatus='Save confirmed';
     localStorage.setItem(this.key+':history',JSON.stringify(localRows.map(row=>({cn:rowCn(row),count:scanCount(row),total:Number(row.LrQuantity),packages:row._ScanPackages||[],times:row._ScanTimes||{}}))));
     localStorage.removeItem(this.key);if(this.draftAlias)localStorage.removeItem(this.draftAlias);this.draftAlias='';
    }else{this.persistenceWarning='Entry exists, but saved detail scan counts differ from this device. Device scans are retained; detail quantities are not yet verified.';this.message='Saved record reloaded. Detail quantities remain unverified.';this.persist();}
   }}catch(error:any){this.unconfirmed=true;this.message=error.message;}
  }
  const history=localStorage.getItem(this.key+':history');if(history){try{for(const saved of JSON.parse(history)){const row=activeRows(this.rows).find(r=>rowCn(r)===saved.cn&&scanCount(r)===saved.count&&Number(r.LrQuantity)===saved.total);if(row){row._ScanPackages=saved.packages;row._ScanTimes=saved.times;}}}catch{this.message='Saved package history could not be read.';}}
  this.sync();this.track();
 }
 private track(){if(this.timer)clearInterval(this.timer);this.fingerprint=JSON.stringify(this.adapter.entity());this.timer=setInterval(()=>{if(this.ready&&!this.saving&&JSON.stringify(this.adapter.entity())!==this.fingerprint)this.persist();},1000);}
 sync(){const head=this.adapter.entity()?.[this.adapter.head];if(head&&head.ScannedTotalQty!==this.summary.scanned){head.ScannedTotalQty=this.summary.scanned;this.adapter.mark(head);}}
 persist():boolean {try{this.sync();const entity=this.adapter.entity();localStorage.setItem(this.key,JSON.stringify({version:1,entity,context:this.adapter.context(),baseline:this.baseline,recordIdentity:this.recordIdentity,unconfirmed:this.unconfirmed,persistenceWarning:this.persistenceWarning,updatedAt:new Date().toISOString()}));this.fingerprint=JSON.stringify(entity);this.draftStatus='Draft saved on this device';return true;}catch{this.message='Local draft could not be stored. Free device storage before continuing.';return false;}}
 packages=()=>activeRows(this.rows).filter(r=>r._ScanPackages?.length).map(r=>rowCn(r)+': '+[...r._ScanPackages].sort((a:number,b:number)=>a-b).map(n=>n+'/'+r.LrQuantity).join(', '));
 scan=(raw:string):Promise<{ok:boolean;message:string}>=>{
  this.pending++;const epoch=this.epoch;let queueKey:string;try{queueKey=parsePackageCode(raw).lrNo.toLowerCase();}catch{queueKey=raw;}
  const previous=this.scanQueues.get(queueKey)||Promise.resolve();
  const work=previous.then(async()=>{
   if(epoch!==this.epoch||!this.canScan)return {ok:false,message:'This entry cannot currently be scanned.'};
   let code:any,packageScan=true;try{code=parsePackageCode(raw);}catch(error:any){
    const lr=String(raw||'').replace(/^\][A-Za-z][0-9]/,'').trim();
    if(!/^[A-Za-z0-9][A-Za-z0-9/_.-]*$/.test(lr)||/(?:\s+|-)\d+\/\d+#?$/.test(lr))return {ok:false,message:error.message};
    code={lrNo:lr};packageScan=false;
   }
   let matches=activeRows(this.rows).filter(r=>rowCn(r).toLowerCase()===code.lrNo.toLowerCase());
   if(matches.length>1)return {ok:false,message:'This CN occurs more than once. Resolve duplicate details first.'};
   let row=matches[0],added=false,physicalRows:any[]|undefined;
   if(row&&!packageScan)return {ok:false,message:'LR is already in the details. Scan a package sticker to update Scanned QTY.'};
   if(!row){
    if(!this.adapter.lookup)return {ok:false,message:'This CN is not in the '+this.adapter.module+' details. Load an eligible CN using the existing Add action first.'};
    if(navigator.onLine===false)return {ok:false,message:'Unknown CN cannot be validated offline. Loaded CNs can still be scanned.'};
    const authorization=JSON.stringify(this.adapter.entity()?.[this.adapter.head],(key,value)=>key==='DataState'||key==='ScannedTotalQty'?undefined:value);
    const lookupKey=code.lrNo.toLowerCase()+'|'+authorization;
    let lookup=this.lookups.get(lookupKey);if(!lookup){lookup=this.adapter.lookup(code.lrNo);this.lookups.set(lookupKey,lookup);}
    try{row=await lookup;}catch(error:any){this.lookups.delete(lookupKey);return {ok:false,message:error.message||'CN lookup failed.'};}
    if(epoch!==this.epoch||!this.canScan)return {ok:false,message:'Entry changed while the CN was being checked.'};
    if(authorization!==JSON.stringify(this.adapter.entity()?.[this.adapter.head],(key,value)=>key==='DataState'||key==='ScannedTotalQty'?undefined:value)){this.lookups.delete(lookupKey);return {ok:false,message:'Entry header changed during lookup. Scan again to validate the CN against the current entry.'};}
    if(Array.isArray(row)){
     physicalRows=row;
     const candidates=activeRows(this.rowsOf({...this.adapter.entity(),[this.adapter.details]:physicalRows})).filter(r=>rowCn(r).toLowerCase()===code.lrNo.toLowerCase());
     if(candidates.length!==1){this.lookups.delete(lookupKey);return {ok:false,message:'CN is not eligible for this '+this.adapter.module+'.'};}
     row=candidates[0];
    }
    if(!row){this.lookups.delete(lookupKey);return {ok:false,message:'CN is not eligible for this '+this.adapter.module+'.'};}
    if(!Number.isSafeInteger(Number(row.LrQuantity))||Number(row.LrQuantity)<1){this.lookups.delete(lookupKey);return {ok:false,message:'The eligible LR has no valid package quantity.'};}
    if(packageScan&&Number(row.LrQuantity)!==code.total){this.lookups.delete(lookupKey);return {ok:false,message:'Sticker Total QTY does not match this CN.'};}
    const existing=activeRows(this.rows).find(r=>rowCn(r).toLowerCase()===code.lrNo.toLowerCase());row=existing||(physicalRows?row:JSON.parse(JSON.stringify(row)));
    if(!existing)added=true;
   }
   if(packageScan&&!added&&Number.isSafeInteger(scanCount(row))&&Number.isSafeInteger(Number(row.LrQuantity))&&scanCount(row)>0&&remainingQty(row)>0
    &&(!row._ScanPackages||Array.isArray(row._ScanPackages))&&!(row._ScanPackages||[]).includes(code.packageNo)&&scanCount(row)!==(row._ScanPackages||[]).length){
    const count=scanCount(row),total=Number(row.LrQuantity),historyEntity=this.adapter.entity();
    const result:any=await new Promise(resolve=>this.dialog.open(PackageHistoryDialogComponent,{data:{cn:rowCn(row),count,total,known:row._ScanPackages||[]},width:'480px',maxWidth:'95vw',maxHeight:'90vh',panelClass:['operation-message-overlay','package-history-overlay'],disableClose:true,autoFocus:'#saved-package-numbers'}).afterClosed().subscribe(resolve));
    if(epoch!==this.epoch||!this.canScan||scanCount(row)!==count||Number(row.LrQuantity)!==total||this.adapter.entity()!==historyEntity||!activeRows(this.rows).some(current=>rowCn(current)===rowCn(row)))return {ok:false,message:'Entry changed during package history reconciliation. Scan again.'};
    if(!Array.isArray(result?.packages))return {ok:false,message:'Package history was not confirmed. No quantity changed.'};
    let packages:number[];try{packages=parsePackageHistory(result.packages.join(','),count,total,row._ScanPackages||[]);}catch(error:any){return {ok:false,message:error.message};}
    const historySnapshot=JSON.stringify(this.adapter.entity());row._ScanPackages=packages;
    if(!this.persist()){this.adapter.setEntity(JSON.parse(historySnapshot));return {ok:false,message:this.message};}
   }
   const snapshot=JSON.stringify(this.adapter.entity());if(added){
    if(physicalRows){this.adapter.entity()[this.adapter.details].push(...physicalRows);row=activeRows(this.rows).find(r=>rowCn(r).toLowerCase()===code.lrNo.toLowerCase());}
    else this.rows.push(row);
   }
   const result=packageScan?this.zone.run(()=>applyPackage(row,code,this.adapter.module,this.adapter.mark)):{ok:true,message:code.lrNo+' added to details. Scan package stickers to update Scanned QTY.'};
   if(!result.ok&&added)this.adapter.setEntity(JSON.parse(snapshot));
   if(result.ok&&!this.persist()){this.adapter.setEntity(JSON.parse(snapshot));return {ok:false,message:this.message};}
   return result;
  }).catch((error:any)=>({ok:false,message:error.message||'Unable to process scan.'})).then(result=>{this.zone.run(()=>this.message=result.message);return result;}).finally(()=>{this.pending--;if(this.scanQueues.get(queueKey)===work)this.scanQueues.delete(queueKey);});
  this.scanQueues.set(queueKey,work);return work;
 };
 async camera(){if(!this.canScan||this.busy)return;this.busy=true;try{await this.scanner.scanContinuously(this.scan,this.packages);}catch(error:any){this.message=error.message||'Unable to start camera.';this.dialog.open(PackageListDialog,{data:{title:'Camera scan',message:this.message},width:'480px',maxWidth:'95vw',panelClass:'operation-message-overlay',disableClose:true});}finally{this.busy=false;}}
 handyScan(){if(!this.canScan||this.busy)return;this.busy=true;this.handy=this.dialog.open(HandheldScannerComponent,{autoFocus:'#handheld-barcode',width:'640px',maxWidth:'95vw',maxHeight:'92vh',data:{scan:this.scan,packages:this.packages}});this.handy.afterClosed().subscribe(()=>{this.busy=false;this.handy=undefined;});}
 info(row:any,remaining=false){const message=packageInfo(row,remaining);this.dialog.open(PackageListDialog,{data:{title:rowCn(row),message},width:'480px',maxWidth:'95vw',panelClass:'operation-message-overlay',disableClose:true});}
 payload():string{this.sync();if(this.adapter.module==='GDM')mapGdmItemScans(this.adapter.entity(),this.adapter.mark);return aggregatePayload(this.adapter.entity(),this.adapter.head,this.adapter.details);}
 private notice(title:string,message:string){this.dialog.open(PackageListDialog,{width:'480px',maxWidth:'95vw',panelClass:'operation-message-overlay',disableClose:true,data:{title,message}});}
 canSave():boolean{
  if(this.draftError){this.message='The local draft is unreadable. Keep device data and reconcile or explicitly discard it before saving.';this.notice('Save validation',this.message);return false;}
  if(!this.adapter.editable()){this.message='This entry cannot currently be saved.';this.notice('Save validation',this.message);return false;}
  if(!this.ready||this.saving||this.unconfirmed||this.busy||this.pending){this.message='Finish scanning before saving. If a save is unconfirmed, check the server record before resuming.';this.notice('Save validation',this.message);return false;}
  if((this.adapter.module==='GDM'||this.adapter.module==='LAR'||this.adapter.module==='DRS'||this.adapter.module==='Settlement')
   &&(this.adapter.quantityValidationEnabled?.()??true)){
   const issues=scanCompletionIssues(this.rows);
   if(issues.length){
    this.message='Complete package scanning before saving:\n'+issues.map(issue=>issue.pending!==undefined
     ?issue.cn+': Pending QTY '+issue.pending+'.'
     :issue.cn+': '+(issue.invalidQuantity==='required'?'required QTY is missing or invalid.':'scanned QTY is invalid.')).join('\n');
    this.notice('Save validation',this.message);return false;
   }
  }
  try{if(this.adapter.module==='GDM')mapGdmItemScans(this.adapter.entity(),this.adapter.mark);}
  catch(error:any){this.message=error.message;this.dialog.open(PackageListDialog,{data:{title:'Save validation',message:this.message},width:'480px',maxWidth:'95vw',panelClass:'operation-message-overlay',disableClose:true});return false;}
  return this.persist();
 }
 beginSave():boolean{if(this.saving||this.unconfirmed||this.pending||this.busy)return false;this.saving=true;this.unconfirmed=true;if(!this.persist()){this.saving=false;this.unconfirmed=false;return false;}this.saveTimer=setTimeout(()=>{this.saving=false;this.message='Save was not confirmed. Check the server record before retrying.';},30000);return true;}
 saveResponse(response:any):boolean {
  if(this.saveTimer)clearTimeout(this.saveTimer);this.saving=false;
  if(this.adapter.saveConfirmation==='api'&&typeof response?.Result==='number'&&response.Result>=0&&response.DataOutPackets){
   try{
    let returned:any;try{returned=JSON.parse(response.DataOutPackets.DataEntity||'null');}catch{}
    const id=String(response.DataOutPackets.DocRowId||returned?.[this.adapter.head]?.RowId||this.adapter.record());
    const scope=JSON.parse(this.key.slice('webtrans:packages:v1:'.length));scope[6]=id;scope.length=7;
    const history=activeRows(this.rows).map(r=>({cn:rowCn(r),count:scanCount(r),total:Number(r.LrQuantity),packages:r._ScanPackages||[],times:r._ScanTimes||{}}));
    if(returned?.[this.adapter.head]&&Number(returned[this.adapter.head].RowId)>0){
     for(const saved of activeRows(this.rowsOf(returned))){const local=activeRows(this.rows).find(row=>rowCn(row).toLowerCase()===rowCn(saved).toLowerCase()&&Number(row.LrQuantity)===Number(saved.LrQuantity));if(local&&saved.ScannedQty===undefined){saved.ScannedQty=scanCount(local);saved._ScanPackages=local._ScanPackages||[];saved._ScanTimes=local._ScanTimes||{};}}
     if(returned[this.adapter.head].ScannedTotalQty===undefined)returned[this.adapter.head].ScannedTotalQty=this.summary.scanned;
     response.DataOutPackets.DataEntity=JSON.stringify(returned);
    }
    localStorage.setItem('webtrans:packages:v1:'+JSON.stringify(scope)+':history',JSON.stringify(history));
    localStorage.removeItem(this.key);if(this.draftAlias)localStorage.removeItem(this.draftAlias);
    this.draftAlias='';this.unconfirmed=false;this.persistenceWarning='';this.message='';this.draftStatus='Saved successfully';
    if(!returned?.[this.adapter.head]){if(Number(id)>0)this.adapter.setRecord?.(id);this.ready=false;this.adapter.reload();this.notice('Save successful',response.DataOutPackets.StatusMsg||'Entry saved successfully.');return false;}
    // A blank Create graph means the API reset the form for the next entry.
    if(returned?.[this.adapter.head]?.DataState?.DBAction===0&&Number(returned[this.adapter.head].RowId)<=0){this.ready=false;this.recordIdentity='';this.adapter.setRecord?.('-1');this.newEntry();this.ready=true;}
    else if(Number(id)>0){this.recordIdentity=id;this.adapter.setRecord?.(id);this.routeRecord=this.adapter.record();}
    return true;
   }catch{this.unconfirmed=false;this.persistenceWarning='';this.message='Entry saved. Local package history could not be stored.';return true;}
  }
  if(!(response?.Result>=0&&response?.DataOutPackets?.DataEntity)){
   if(response?.Result<0){this.unconfirmed=false;this.persist();}
   else{this.message='Save was not confirmed. Check the saved record before retrying.';this.persist();this.notice('Save warning',this.message);}
   return false;
  }
  let entity:any;try{entity=JSON.parse(response.DataOutPackets.DataEntity);}catch{this.message='Save returned an unreadable entity. Check the saved record before retrying.';this.persist();this.notice('Save warning',this.message);return false;}
  const itemCountsVerified=this.adapter.module!=='GDM'||!activeRows(entity.gdmDetail||[]).length||restoreGdmScreenCounts(entity);
  const newId=String(response.DataOutPackets.DocRowId||entity[this.adapter.head]?.RowId||this.adapter.record());
  const savedRows=activeRows(this.rowsOf(entity));
  const confirmed=this.summary.scanned===0||itemCountsVerified&&Number(entity[this.adapter.head]?.ScannedTotalQty)===this.summary.scanned&&activeRows(this.rows).every(row=>{
   const matches=savedRows.filter(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase());
   return matches.length===1&&matches[0].ScannedQty!==undefined&&scanCount(matches[0])===scanCount(row);
  });
  const oldKey=this.key;
  try{
   const scope=JSON.parse(this.key.slice('webtrans:packages:v1:'.length));scope[6]=newId;scope.length=7;
   const savedKey='webtrans:packages:v1:'+JSON.stringify(scope);this.key=savedKey;this.recordIdentity=newId;if(Number(newId)>0){this.adapter.setRecord?.(newId);this.routeRecord=this.adapter.record();}
   if(!confirmed){
    // The server may have created a record but not persisted its scan fields.
    // Keep local changes attached to that real record instead of retrying a new insert.
    const localRows=activeRows(this.rows);
    const canAdopt=Number(entity[this.adapter.head]?.RowId)>0
     &&activeRows(entity[this.adapter.details]).every(row=>Number(row.RowId)>0&&row.DataState?.DBAction!==0)
     &&localRows.every(row=>savedRows.filter(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase()&&Number(saved.LrQuantity)===Number(row.LrQuantity)&&scanCount(saved)<=scanCount(row)).length===1);
    if(canAdopt){
     for(const row of localRows){const saved=savedRows.find(saved=>rowCn(saved).toLowerCase()===rowCn(row).toLowerCase());saved.ScannedQty=scanCount(row);saved._ScanPackages=row._ScanPackages||[];saved._ScanTimes=row._ScanTimes||{};this.adapter.mark(saved);}
     this.adapter.setEntity(entity);this.adapter.mark(entity[this.adapter.head]);this.unconfirmed=false;this.ready=true;
     this.persistenceWarning='Entry exists, but saved detail scan counts differ from this device. Device scans are retained; detail quantities are not yet verified.';
    }else{
     this.adapter.entity()[this.adapter.head].RowId=entity[this.adapter.head]?.RowId;
     this.message='Server response did not confirm the scanned quantities or detail identities. Keep this draft and check the saved record before retrying.';
    }
    const draftStored=this.persist();if(draftStored&&oldKey!==savedKey){localStorage.setItem(oldKey,JSON.stringify({redirect:savedKey}));this.draftAlias=oldKey;}
    if(draftStored&&this.adapter.module==='GDM'&&Number(newId)>0&&!(Number(entity[this.adapter.head]?.RowId)>0)&&!savedRows.length&&this.adapter.setRecord){
     this.message='Entry created. Checking saved detail quantities…';this.reconciling=true;this.ready=false;this.adapter.reload();
    }
    return false;
   }
   const history=activeRows(this.rows).map(r=>({cn:rowCn(r),count:scanCount(r),total:Number(r.LrQuantity),packages:r._ScanPackages||[],times:r._ScanTimes||{}}));
   localStorage.setItem(savedKey+':history',JSON.stringify(history));localStorage.removeItem(oldKey);if(this.draftAlias)localStorage.removeItem(this.draftAlias);this.draftAlias='';
   this.unconfirmed=false;this.persistenceWarning='';this.ready=true;this.draftStatus='Save confirmed';return true;
  }catch{this.message='Server response arrived, but local history could not be stored. Keep the draft and check the saved record.';return false;}
 } async discard(){if(this.saving||this.busy||this.pending)return;if(navigator.onLine===false){this.message='Reconnect before reloading saved data. Your local draft is kept.';return;}if(!await this.confirmAction('Discard draft', 'Discard this device’s unsaved draft and reload saved data?'))return;localStorage.removeItem(this.key);if(this.draftAlias)localStorage.removeItem(this.draftAlias);this.draftAlias='';this.draftError=false;this.ready=false;this.unconfirmed=false;this.persistenceWarning='';this.epoch++;this.adapter.reload();}
 async resume(){if(this.saving)return;const headId=String(this.adapter.entity()?.[this.adapter.head]?.RowId||'');const id=Number(headId)>0?headId:this.recordIdentity;if(Number(id)>0&&this.adapter.setRecord){this.adapter.setRecord(id);this.routeRecord=this.adapter.record();this.recordIdentity=id;this.reconciling=true;this.ready=false;this.adapter.reload();return;}if(await this.confirmAction('Resume draft', 'Check the server record first. Confirm these changes were NOT saved before resuming this draft.')){this.unconfirmed=false;this.persist();}}
 private confirmAction(title:string,message:string):Promise<boolean>{return new Promise(resolve=>this.dialog.open(PackageListDialog,{width:'480px',maxWidth:'95vw',panelClass:'operation-message-overlay',disableClose:true,data:{title,message,confirm:true}}).afterClosed().subscribe(result=>resolve(result===true||result?.role==='confirm')));}
 leave(){if(this.ready)this.persist();this.epoch++;this.ready=false;void this.scanner.stopContinuous();this.handy?.close();if(this.timer)clearInterval(this.timer);}
 newEntry(){this.leave();this.unconfirmed=false;this.saving=false;this.persistenceWarning='';this.message='';this.draftError=false;if(this.saveTimer)clearTimeout(this.saveTimer);this.recordIdentity='';const s=this.adapter.session();const prefix=[this.adapter.serviceUrl?.()||'',s?.LoginAccount?.Code,s?.LoginUser?.Code,s?.LoginBranch?.Code,s?.FinancialYear,this.adapter.module];localStorage.setItem('webtrans:new-draft:'+JSON.stringify(prefix),this.newToken());this.key='';this.lookups.clear();}
}
