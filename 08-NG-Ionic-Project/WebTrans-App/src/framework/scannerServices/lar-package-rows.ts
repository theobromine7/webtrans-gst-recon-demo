import {activeRows,rowCn,rowQuantity,scanCount} from './package-scan';

/** A sticker identifies a CN. LAR persists separate item rows within that CN. */
export function larPackageRows(entity:any):any[]{
 const groups=new Map<string,any[]>();
 for(const row of activeRows(entity?.lardetails)){const key=rowCn(row).toLowerCase();const rows=groups.get(key)||[];rows.push(row);groups.set(key,rows);}
 return [...groups.values()].map(items=>{
  items.sort((a,b)=>Number(a.lar_details2gdm_details||0)-Number(b.lar_details2gdm_details||0));
  const group:any={LrText:rowCn(items[0]),LrQuantity:items.reduce((n,r)=>n+rowQuantity(r),0),_scanItems:items};
  const distribute=(packages:number[])=>{let start=0;for(const row of items){const end=start+rowQuantity(row);row._ScanPackages=packages.filter(n=>n>start&&n<=end);start=end;}};
  Object.defineProperties(group,{
   ScannedQty:{enumerable:true,get:()=>items.reduce((n,r)=>n+scanCount(r),0),set:(count:number)=>{if(items.reduce((n,r)=>n+(r._ScanPackages||[]).length,0)===count){for(const row of items)row.ScannedQty=(row._ScanPackages||[]).length;return;}let pending=count;for(const row of items){row.ScannedQty=Math.min(rowQuantity(row),pending);pending-=row.ScannedQty;}}},
   _ScanPackages:{get:()=>items.flatMap(r=>r._ScanPackages||[]),set:(packages:number[])=>{distribute(packages);for(const row of items)row.ScannedQty=row._ScanPackages.length;}},
   _ScanTimes:{get:()=>Object.assign({},...items.map(r=>r._ScanTimes||{})),set:(times:any)=>{for(const row of items)row._ScanTimes=Object.fromEntries((row._ScanPackages||[]).map((n:number)=>[n,times[n]]));}}
  });
  return group;
 });
}
