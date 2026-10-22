/** Use the existing eligible lookup/API contracts; never construct an LR from sticker data. */
export function prepareScannedDetail(row:any):any{
 row.DataState={...row.DataState,DBAction:0};row.ScannedQty=0;
 delete row._ScanPackages;delete row._ScanTimes;
 return row;
}
export function scanApi(rest:any,component:string,context:string,packets:any):Promise<any>{
 return new Promise((resolve,reject)=>{
  let settled=false;
  const timer=setTimeout(()=>{settled=true;reject(new Error('LR lookup timed out. Check the connection and scan again.'));},15000);
  rest.getPostApiResponse(component,context,packets,false,(response:any)=>{
   if(settled)return;settled=true;clearTimeout(timer);
   if(!response||response.Result<0){reject(new Error(response?.ErrorMsg||'Could not load eligible LR data.'));return;}
   resolve(response.DataOutPackets||{});
  });
 });
}
export async function scanSearch(rest:any,config:string,lr:string,custom:any={}):Promise<any[]>{
 const packets=await scanApi(rest,'SYS_COMBO_DIALOGS','Get_SearchDataList',{SearchSpec:JSON.stringify({ConfigId:config,ComboDialogMode:0,UserSearchText:'%'+lr+'%',UmbrellaSearchText:'%%',ExcludeRowIds:'',ProcessExcludeRowIds:true,CustomSearchParms:custom})});
 if(!packets.Get_SearchDataList)throw new Error('LR search response is missing.');
 return JSON.parse(packets.Get_SearchDataList)?.SearchDataResult?.resultDataRows||[];
}
export function exactScanMatch(rows:any[],lr:string):any{
 const matches=rows.filter(row=>[row.Text,...String(row.Text||'').split('|'),row.LRId,row.LRNO,row.LrText,row.lr_id].some(value=>String(value||'').trim().toLowerCase()===lr.toLowerCase()));
 if(matches.length!==1)throw new Error(matches.length?'More than one eligible LR matches this barcode. Select the LR manually.':'LR is not eligible for this entry.');
 return matches[0];
}
