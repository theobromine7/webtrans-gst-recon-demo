export interface PackageCode { lrNo: string; packageNo: number; total: number; }
export interface ScanCompletionIssue { cn: string; pending?: number; invalidQuantity?: 'required'|'scanned'; }
export function parsePackageCode(raw: string): PackageCode {
 const match=String(raw||'').replace(/^\][A-Za-z][0-9]/, '').trim().match(/^([A-Za-z0-9][A-Za-z0-9/_.-]*)(?:\s+|-)(\d+)\/(\d+)#?$/);
 if(!match)throw new Error('Scan a package sticker containing CN number and package/total. No valid package identity was read.');
 const packageNo=Number(match[2]),total=Number(match[3]);
 if(!Number.isSafeInteger(total)||total<1||!Number.isSafeInteger(packageNo)||packageNo<1||packageNo>total)throw new Error('Invalid package number or Total QTY.');
 return {lrNo:match[1],packageNo,total};
}
export function rowCn(row:any):string{return String(row.DispatchedLr?.Text??row.PODlrTolrHead?.Text??row.LrText??row.LRNO??row.LRId??'').trim();}
export function rowQuantity(row:any):number{return Number(row.LrQuantity??row.qty_disp??0);}
export function scanCount(row:any):number{return Number(row.ScannedQty??row.Scanned_Qty??0);}
export function parsePackageHistory(input:string,count:number,total:number,known:number[]=[]):number[]{
 if(!Number.isSafeInteger(total)||total<1||!Number.isSafeInteger(count)||count<0||count>total)throw new Error('Saved package quantity is invalid.');
 const tokens=String(input||'').trim().split(/[\s,;]+/).filter(Boolean);
 const numbers=tokens.map(token=>{const match=token.match(/^(\d+)(?:\/(\d+))?$/);if(!match||match[2]&&Number(match[2])!==total)throw new Error('Enter package numbers separated by commas, for example 1, 3.');const number=Number(match[1]);if(!Number.isSafeInteger(number)||number<1||number>total)throw new Error('Package numbers must be between 1 and '+total+'.');return number;});
 if(new Set(numbers).size!==numbers.length)throw new Error('Each package number must appear only once.');
 if(numbers.length!==count)throw new Error('Enter exactly '+count+' previously scanned package number'+(count===1?'':'s')+'.');
 if(known.some(number=>!numbers.includes(number)))throw new Error('Keep every package number already recorded on this device.');
 return numbers.sort((a,b)=>a-b);
}
export function activeRows(rows:any[]):any[]{return (rows||[]).filter(r=>r.DataState?.DBAction!==3);}
export function remainingQty(row:any):number{return Math.max(0,rowQuantity(row)-scanCount(row));}
export function scanCompletionIssues(rows:any[]):ScanCompletionIssue[]{
 const issues:ScanCompletionIssue[]=[];
 for(const row of activeRows(rows)){
  const cn=rowCn(row)||'LR/GC',requiredValue=row.LrQuantity??row.qty_disp;
  if(requiredValue===null||requiredValue===undefined||(typeof requiredValue==='string'&&!requiredValue.trim())){issues.push({cn,invalidQuantity:'required'});continue;}
  const required=Number(requiredValue),scanned=scanCount(row);
  if(!Number.isFinite(required)||required<0){issues.push({cn,invalidQuantity:'required'});continue;}
  if(!Number.isFinite(scanned)||scanned<0){issues.push({cn,invalidQuantity:'scanned'});continue;}
  const pending=required-scanned;
  if(pending>0)issues.push({cn,pending});
 }
 return issues;
}
/** Display an individual item while retaining its package range within the LR. */
export function itemPackageView(row:any,group?:any):any{
 const items:any[]=group?._scanItems||[row];
 const index=items.indexOf(row);
 const offset=index<0?0:items.slice(0,index).reduce((sum,item)=>sum+rowQuantity(item),0);
 return {...row,LrQuantity:rowQuantity(row),_PackageRangeStart:offset+1,_PackageTotal:group?rowQuantity(group):rowQuantity(row)};
}
export function quantitySummary(rows:any[]){return activeRows(rows).reduce((s,r)=>({lrs:s.lrs+1,scannedLrs:s.scannedLrs+(scanCount(r)>0?1:0),remainingLrs:s.remainingLrs+(scanCount(r)>0?0:1),total:s.total+rowQuantity(r),scanned:s.scanned+scanCount(r),partial:s.partial+remainingQty(r)}),{lrs:0,scannedLrs:0,remainingLrs:0,total:0,scanned:0,partial:0});}
export function packageInfo(row:any,remaining=false):string{
 const total=rowQuantity(row),known:number[]=row._ScanPackages||[];
 const packageTotal=Number(row._PackageTotal||total),start=Number(row._PackageRangeStart||1);
 if(scanCount(row)!==known.length)return 'Package identities are unavailable for previously saved scans. Scanned QTY: '+scanCount(row)+'. Remaining QTY: '+remainingQty(row)+'. Known packages on this device: '+(known.map(n=>n+'/'+packageTotal).join(', ')||'None')+'. Reconcile package history before counting further packages.';
 const displayLimit=1000;
 const numbers=remaining?Array.from({length:Math.min(total,displayLimit)},(_,i)=>start+i).filter(n=>!known.includes(n)):[...known].sort((a,b)=>a-b);
 if(remaining&&total>displayLimit)return 'Remaining QTY: '+remainingQty(row)+'. Package numbers within the first '+displayLimit+': '+numbers.map(n=>n+'/'+packageTotal).join(', ')+'. Further package numbers are not displayed.';
 return (remaining?'Remaining: ':'Scanned: ')+(numbers.map(n=>n+'/'+packageTotal).join(', ')||'None');
}
export function applyPackage(row:any,code:PackageCode,module:'GDM'|'DRS'|'Settlement'|'LAR'|'Delivery',mark:(row:any)=>void,now=new Date()):{ok:boolean;message:string}{
 const total=Number(row.LrQuantity),count=scanCount(row),packages:number[]=row._ScanPackages||[];
 if(!Number.isSafeInteger(total)||total<1||!Number.isSafeInteger(count)||count<0||count>total)return {ok:false,message:'The CN quantity is missing or invalid.'};
 if(!Array.isArray(packages)||packages.some(n=>!Number.isSafeInteger(n)||n<1||n>total)||new Set(packages).size!==packages.length)return {ok:false,message:'Local package history is invalid. Keep the draft and reconcile it before scanning.'};
 if(code.total!==total)return {ok:false,message:'Sticker Total QTY does not match this CN.'};
 if(packages.includes(code.packageNo))return {ok:false,message:'Already scanned: '+code.lrNo+' '+code.packageNo+'/'+total};
 if(count>=total)return {ok:false,message:'This CN is complete. Scanned QTY cannot exceed Total QTY.'};
 if(count!==packages.length)return {ok:false,message:'Saved scan quantities have no complete package history on this device. Reconcile before scanning further packages.'};
 row._ScanPackages=[...packages,code.packageNo];row.ScannedQty=count+1;delete row.Scanned_Qty;delete row.Pending_Qty;
 const timestamp=new Date(now.getTime()-now.getTimezoneOffset()*60000).toISOString().slice(0,19);
 row._ScanTimes={...(row._ScanTimes||{}),[code.packageNo]:timestamp};
 const first=module==='GDM'?['ArrivedAtOrigin','GateinAtOrigin']:module==='DRS'?['ArrivedDest']:[],final=module==='GDM'?['DepartFromOrigin']:module==='DRS'?['UnloadDest']:[];
 for(const field of count===0?first:[])if(Object.prototype.hasOwnProperty.call(row,field))row[field]=timestamp;
 for(const field of row.ScannedQty===total?final:[])if(Object.prototype.hasOwnProperty.call(row,field))row[field]=timestamp;
 mark(row);return {ok:true,message:code.lrNo+' '+code.packageNo+'/'+total+' — Scanned QTY '+row.ScannedQty+'/'+total};
}
export function aggregatePayload(entity:any,headName:string,detailsName:string):string{
 entity[headName].ScannedTotalQty=quantitySummary(entity[detailsName]).scanned;
 return JSON.stringify(entity,(key,value)=>key.startsWith('_Scan')||key==='Scanned_Qty'||key==='Pending_Qty'?undefined:value);
}

