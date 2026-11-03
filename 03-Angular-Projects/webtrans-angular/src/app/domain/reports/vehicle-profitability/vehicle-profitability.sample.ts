import { Entry, ReportData } from './vehicle-profitability.models';

// Deliberately synthetic. Loaded only by the explicit sample preview action.
export function sampleReport(): ReportData {
  const vehicles = ['MH 12 AB 4101','MH 12 AB 4102','MH 12 AB 4103','MH 12 AB 4104'].map((vehicleNo,i) => ({vehicleId:i+1,vehicleNo,vehicleType:i%2 ? '32 ft • multi axle' : '20 ft • rigid',branch:i<2?'Pune':'Mumbai',ownership:'Company'}));
  const trips: ReportData['trips'] = [
    {tripId:101,tripNo:'SAMPLE-101',vehicleId:1,reportDate:'2026-10-04',status:'Closed',totalKm:1200,loadedKm:960,emptyKm:240},
    {tripId:102,tripNo:'SAMPLE-102',vehicleId:1,reportDate:'2026-10-12',status:'Closed',totalKm:1400,loadedKm:1260,emptyKm:140},
    {tripId:103,tripNo:'SAMPLE-103',vehicleId:2,reportDate:'2026-10-06',status:'Closed',totalKm:1800,loadedKm:1080,emptyKm:720},
    {tripId:104,tripNo:'SAMPLE-104',vehicleId:3,reportDate:'2026-10-09',status:'Closed',totalKm:900,loadedKm:810,emptyKm:90},
    {tripId:105,tripNo:'SAMPLE-105',vehicleId:3,reportDate:'2026-10-18',status:'Open',totalKm:null,loadedKm:null,emptyKm:null}
  ];
  const entries: Entry[]=[];
  const add=(tripId:number,kind:Entry['kind'],category:string,amount:number,table:string,approval='Approved') => entries.push({entryId:`sample-${entries.length+1}`,tripId,kind,category,document:`SAMPLE-${tripId}`,amount,quantity:category==='Fuel'?amount/95:null,sourceTable:table,sourceRowId:entries.length+1,approval,note:'Synthetic example for design review; not company transactions.'});
  [[101,72000,31000,6800,8200],[102,85000,37000,7400,9200],[103,65000,42000,10500,17500],[104,58000,21000,4300,6100],[105,0,9500,2000,1800]].forEach(([id,r,f,t,o])=>{
    if(r){add(id,'Freight','Freight proxy',r,'tbl_lhs_charges');add(id,'LR','Allocated LR total',r*1.12,'TBL_LR_HEAD');}
    add(id,'Expense','Fuel',f,'tbl_fuel_details');add(id,'Expense','Toll / FASTag',t,'tbl_toll_tax_detail');add(id,'Expense','Driver allowance',o,'TBL_TRIP_EXPENSE_DETAILS',id===105?'Pending':'Approved');add(id,'Advance','Advance',15000,'tbl_lhs_advance');
  });
  return {vehicles,trips,entries,asOfUtc:new Date().toISOString(),warnings:['Sample values only. Full vehicle profit is unavailable until maintenance and ownership costs are integrated.']};
}
