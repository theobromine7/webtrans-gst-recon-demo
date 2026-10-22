import {activeRows,scanCount,rowQuantity} from './package-scan';

/** Reconstruct a read-only CN projection only from complete, consistent server item counts. */
export function restoreGdmScreenCounts(entity:any):boolean{
 if(!entity?.gdmHead||!Array.isArray(entity.gdmDetail)||!Array.isArray(entity.gdmScreenDetail))return false;
 const items=activeRows(entity.gdmDetail),screens=activeRows(entity.gdmScreenDetail);
 if(!items.length||!screens.length)return false;
 const validCount=(value:any)=>value!==null&&value!==undefined&&Number.isSafeInteger(Number(value))&&Number(value)>=0;
 if(!items.every(item=>validCount(item.ScannedQty)&&validCount(item.LrItemQty)&&Number(item.ScannedQty)<=Number(item.LrItemQty)))return false;
 const total=items.reduce((sum,item)=>sum+Number(item.ScannedQty),0);
 if(!validCount(entity.gdmHead.ScannedTotalQty)||total!==Number(entity.gdmHead.ScannedTotalQty))return false;
 const updates:{row:any;count:number}[]=[];
 const seen=new Set<string>();
 for(const screen of screens){
  const cn=String(screen.DispatchedLr?.Code||'');
  if(!cn||seen.has(cn))return false;seen.add(cn);
  const rows=items.filter(item=>String(item.LrHeadRowId)===cn);
  if(!rows.length||rows.reduce((sum,item)=>sum+Number(item.LrItemQty),0)!==rowQuantity(screen))return false;
  updates.push({row:screen,count:rows.reduce((sum,item)=>sum+Number(item.ScannedQty),0)});
 }
 if(items.some(item=>!seen.has(String(item.LrHeadRowId))))return false;
 for(const update of updates)update.row.ScannedQty=update.count;
 return true;
}

/** Keep existing physical item rows in the submitted graph consistent with the CN screen. */
export function mapGdmItemScans(entity:any,mark:(row:any)=>void):void{
 if(!Array.isArray(entity?.gdmDetail))return;
 const changes:{row:any;count:number}[]=[];
 for(const screen of activeRows(entity.gdmScreenDetail)){
  const items=activeRows(entity.gdmDetail).filter(item=>String(item.LrHeadRowId)===String(screen.DispatchedLr?.Code))
   .sort((a,b)=>Number(a.LrDetailsRowId)-Number(b.LrDetailsRowId)||Number(a.RowId)-Number(b.RowId));
  // New CNs have no physical rows yet; their creation belongs to the existing API converter.
  if(!items.length)continue;
  const total=rowQuantity(screen),count=scanCount(screen);
  if(!Number.isSafeInteger(total)||!Number.isSafeInteger(count)||count<0||count>total
   ||items.some(item=>!Number.isSafeInteger(Number(item.LrItemQty))||Number(item.LrItemQty)<0)
   ||items.reduce((n,item)=>n+Number(item.LrItemQty),0)!==total)
   throw new Error('GDM item quantities do not match the CN. Reload and reconcile details before saving.');
  let remaining=count;
  for(const row of items){const allocated=Math.min(remaining,Number(row.LrItemQty));changes.push({row,count:allocated});remaining-=allocated;}
 }
 for(const change of changes)if(scanCount(change.row)!==change.count){change.row.ScannedQty=change.count;mark(change.row);}
}
