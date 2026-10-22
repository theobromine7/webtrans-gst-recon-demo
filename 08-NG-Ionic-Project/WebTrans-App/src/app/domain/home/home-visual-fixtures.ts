import { HomeDashboardData } from './home-dashboard.service';

/** Development-only visual fixtures. Replaced by a no-op in production. */
export const HOME_VISUAL_SCENARIOS=['real','statuses','zero','long-labels','large','month-spikes','five-rows'];
export function homeVisualLabels(scenario:string,rows:{name:string;value:number}[]){return scenario==='long-labels'?rows.map(p=>({...p,name:p.name+' — very long operational status description for layout testing'})):rows;}
export function homeVisualFixture(scenario:string,real:HomeDashboardData):HomeDashboardData {
  if(scenario==='real')return real;
  const data:HomeDashboardData=JSON.parse(JSON.stringify(real));
  data.deliveryStatus={Delivered:17,InTransit:11,PendingPod:5,PendingConnection:7,PendingDelivery:0,OutForDelivery:3,Other:0};
  const month=scenario==='month-spikes';
  data.bookingTrend=Array.from({length:month?31:7},(_,i)=>({Date:`2026-10-${String(i+1).padStart(2,'0')}`,Count:month?[0,2,5,1,18,0,3][i%7]:[1,0,3,2,0,4,1][i]}));
  if(scenario==='zero'){data.deliveryStatus={Delivered:0,InTransit:0,PendingPod:0,PendingConnection:0,PendingDelivery:0,OutForDelivery:0,Other:0};data.bookingTrend.forEach(p=>p.Count=0);data.pendingActions=[];data.recentActivity=[];}
  if(scenario==='large'){data.deliveryStatus={Delivered:12345,InTransit:3456,PendingPod:789,PendingConnection:1111,PendingDelivery:0,OutForDelivery:156,Other:0};data.bookingTrend.forEach((p,i)=>p.Count=[12345,0,2345,340,0,9800,1][i]);}
  if(scenario==='five-rows'){
    data.pendingActions=Array.from({length:5},(_,i)=>({Id:String(2605500128+i),Party:'A very long customer name for the single-line overflow check',ActionType:'Connect to hub / GDM',AgeDays:5-i,TargetRoute:'/domain/CNList'}));
    data.recentActivity=Array.from({length:5},(_,i)=>({Id:String(2605500128+i),Module:'CN',Party:'A very long customer name for the single-line overflow check',CreatedAt:`2026-10-0${i+1}T10:00:00`,TargetRoute:'/domain/CNList'}));
  }
  return data;
}
