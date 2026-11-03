import { Component, HostListener, OnDestroy, OnInit } from '@angular/core';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { LogisticSessionData } from 'src/app/framework/core/core-models';
import { readReportResponse } from './vehicle-profitability.response';
import { Subscription } from 'rxjs';
import { Entry, Filters, ReportData, totals, Trip, VehicleRow, vehicleRows, csvCell } from './vehicle-profitability.models';
import { sampleReport } from './vehicle-profitability.sample';
interface StaticRateRule { basis:'km'|'day'|'duty-day'|'operating-day'|'day-or-km'; basisLabel:string; rate:number|null; active:boolean; id:string; head:string; unit:string; }

@Component({
  selector: 'app-vehicle-profitability',
  templateUrl: './vehicle-profitability.component.html',
  styleUrls: ['./vehicle-profitability.component.css']
})
export class VehicleProfitabilityComponent implements OnInit, OnDestroy {
  private request?: Subscription;
  private returnFocus: HTMLElement | null = null;
  data: ReportData | null = null;
  loading=false; sample=false; error=''; missing: {tableName:string;columnName:string}[]=[];
  tab:'vehicles'|'trips'|'expenses'|'method'='vehicles'; selected: number | null=null;
  prototypeView:'trips'|'expenses'|'vehicles'|'stats'='trips';
  sort='contribution'; ascending=true;
  filters: Filters={from: this.localDate(new Date(new Date().setDate(new Date().getDate()-180))),to:this.localDate(new Date()),basis:'Freight',status:'Closed',search:'',branch:'',docType:'',vehicleNo:'',vehicleType:''};
  includeIncomplete=false;
  oLogisticSessionData: LogisticSessionData;
  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  constructor(public oRestApiService: RestApiService, private oLocalStorageService: LocalStorageService) {
    this.oLogisticSessionData = this.oLocalStorageService.getSessionData();
  }
  ngOnInit(){this.load();}
  ngOnDestroy(){this.request?.unsubscribe();}
  openVehicle(id:number){this.returnFocus=document.activeElement as HTMLElement;this.selected=id;setTimeout(()=>document.getElementById('vehicle-detail-dialog')?.focus());}
  closeVehicle(){this.selected=null;this.returnFocus?.focus();}
  @HostListener('document:keydown',['$event'])
  dialogKeys(event:KeyboardEvent){
    if(this.selected===null)return;
    if(event.key==='Escape'){event.preventDefault();this.closeVehicle();}
    if(event.key==='Tab'){
      const nodes=document.getElementById('vehicle-detail-dialog')?.querySelectorAll<HTMLElement>('button, a[href], input, select, [tabindex="0"]');
      if(!nodes?.length)return;
      const first=nodes[0],last=nodes[nodes.length-1],active=document.activeElement;
      if(event.shiftKey&&(active===first||active?.id==='vehicle-detail-dialog')){event.preventDefault();last.focus();}
      else if(!event.shiftKey&&(active===last||active?.id==='vehicle-detail-dialog')){event.preventDefault();first.focus();}
    }
  }
  dateChanged(){if(!this.sample){this.request?.unsubscribe();this.loading=false;this.data=null;this.selected=null;this.error='';this.missing=[];}}
  private localDate(d:Date){return `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`;}
  load(){
    this.request?.unsubscribe(); this.error=''; this.missing=[]; this.data=null;this.selected=null;
    if(!this.filters.from || !this.filters.to || this.filters.from>this.filters.to || (Date.parse(this.filters.to)-Date.parse(this.filters.from))/86400000>366){this.loading=false;this.error='Choose an ordered date range of up to 366 days.';return;}
    this.sample=false;this.loading=true;
    // Shared service supplies the active legacy session and configured API URL.
    // Tools injects nLoginBranch/nLoginUser from the server-side session.
    const oDataInPackets = {
      ProcedureName: 'lgt_sp_vehicle_profitability_report',
      Parms: JSON.stringify({ FromDate: this.filters.from, ToDate: this.filters.to }),
      SendSessionData: 'True'
    };
    this.request = this.oRestApiService.getPostApiResponse2(
      'LGT_TOOLS', 'executesp', oDataInPackets, this
    ).subscribe({
      next: (response: any) => {
        this.loading = false;
        try {
          const result = readReportResponse(response);
          this.data = this.withConfiguredRates(result.data);
          this.error = result.message;
          this.missing = result.missing;
        } catch (error) {
          this.error = error instanceof Error ? error.message : 'Unable to read report response.';
        }
      },
      error: () => {
        this.loading = false;
        this.error = 'Unable to load the report through the Tools API. Check the session, API connection and report stored procedure.';
      }
    });
  }
  private withConfiguredRates(data: ReportData): ReportData {
    const rules = this.readStaticRules().filter(r => r.active && r.rate !== null && Number.isFinite(Number(r.rate)) && Number(r.rate) > 0);
    if (!rules.length) return data;
    const generated: Entry[] = [];
    data.trips.forEach(trip => rules.forEach(rule => {
      const amount = this.allocatedAmount(trip, rule);
      if (amount <= 0) return;
      generated.push({ entryId: `static-${rule.id}-${trip.tripId}`, tripId: trip.tripId, kind: 'Expense', category: rule.head, document: 'Static rate allocation', docType: 'TRIP', amount, quantity: rule.basis === 'km' || rule.basis === 'day-or-km' ? trip.totalKm : 1, sourceTable: 'STATIC_RATE_CONFIGURATION', sourceRowId: 0, approval: 'Configured', note: `${rule.basisLabel}: ${rule.rate} ${rule.unit}` });
    }));
    return { ...data, entries: [...data.entries.filter(e => e.sourceTable !== 'STATIC_RATE_CONFIGURATION'), ...generated] };
  }
  private readStaticRules(): StaticRateRule[] { try { const raw=this.oLocalStorageService.getData('vehicle-indirect-expense-rate-rules-v1') || this.oLocalStorageService.getData('vehicle-profitability-rate-rules-v2'); return raw ? JSON.parse(raw) : []; } catch { return []; } }
  private allocatedAmount(trip: Trip, rule: StaticRateRule): number {
    const rate = Number(rule.rate || 0);
    if (rule.basis === 'km' || rule.basis === 'day-or-km') return Math.max(0, Number(trip.totalKm || 0)) * rate;
    return rate;
  }
  preview(){this.request?.unsubscribe();this.loading=false;this.sample=true;this.error='';this.missing=[];this.selected=null;this.filters={...this.filters,from:'2026-10-01',to:'2026-10-31',branch:'',search:''};this.data=sampleReport();}
  get branches(){return [...new Set(this.data?.vehicles.map(v=>v.branch)||[])].sort();}
  get vehicleTypes(){return [...new Set(this.data?.vehicles.map(v=>v.vehicleType)||[])].sort();}
  get vehicleNumbers(){return [...new Set(this.data?.vehicles.map(v=>v.vehicleNo)||[])].sort();}
  get docTypes(){return ['LHS','DRS','FIRSTMILE'];}
  get rows():VehicleRow[]{
    const rows=this.data?vehicleRows(this.data,{...this.filters,status:this.includeIncomplete?'':'Closed'}):[];
    return rows.sort((a,b)=>{const x=a[this.sort as keyof VehicleRow], y=b[this.sort as keyof VehicleRow];if(x===null)return y===null?0:1;if(y===null)return -1;return (typeof x==='number' && typeof y==='number'?x-y:String(x).localeCompare(String(y)))*(this.ascending?1:-1);});
  }
  get trips():Trip[]{const ids=new Set(this.rows.map(v=>v.vehicleId));return (this.data?.trips||[]).filter(t=>ids.has(t.vehicleId)&&t.reportDate>=this.filters.from&&t.reportDate<=this.filters.to&&(this.includeIncomplete||t.status==='Closed')&&(!this.filters.status||t.status===this.filters.status));}
  get summary(){return totals(this.trips,this.data?.entries||[],this.filters.basis);}
  get allocatedIndirectExpenses(){return this.sumAmount(this.entries.filter(e=>e.sourceTable==='STATIC_RATE_CONFIGURATION'));}
  get recordedDirectExpenses(){return this.sumAmount(this.entries.filter(e=>e.sourceTable!=='STATIC_RATE_CONFIGURATION' && e.kind==='Expense'));}
  get entries():Entry[]{const ids=new Set(this.trips.map(t=>t.tripId));return (this.data?.entries||[]).filter(e=>ids.has(e.tripId)&&(e.kind==='Expense'||e.kind==='Advance'||e.kind==='Freight'||e.kind==='LR') && (!this.filters.docType || e.docType===this.filters.docType));}
  get ledger(){return this.entries.filter(e=>e.kind==='Expense'||e.kind==='Advance');}
  get selectedVehicle(){return this.rows.find(v=>v.vehicleId===this.selected);}
  get selectedTrips(){return this.trips.filter(t=>t.vehicleId===this.selected);}
  get selectedEntries(){const ids=new Set(this.selectedTrips.map(t=>t.tripId));return this.entries.filter(e=>ids.has(e.tripId));}
  get losses(){return this.rows.filter(v=>v.contribution!==null&&v.contribution<0).length;}
  get issues(){return this.rows.filter(v=>v.issues.length>0).length;}
  get costMix(){const s=this.summary;return [{name:'Fuel',value:s.fuel,color:'#087f8c'},{name:'Toll / FASTag',value:s.toll,color:'#789bb7'},{name:'Other trip expenses',value:s.other,color:'#c4a778'}];}
  costMixSize(value:number){const total=this.costMix.reduce((sum,item)=>sum+Math.max(0,item.value),0);return total>0?Math.max(0,value)/total:0;}
  get trends(){return [...new Set(this.trips.map(t=>t.reportDate.slice(0,7)))].sort().map(month=>({month,...totals(this.trips.filter(t=>t.reportDate.startsWith(month)),this.data?.entries||[],this.filters.basis)}));}
  get maxTrend(){return Math.max(1,...this.trends.flatMap(t=>[Math.abs(t.revenue||0),Math.abs(t.cost||0)]));}
  trendWidth(value:number|null){return Math.min(100,Math.abs(value||0)/this.maxTrend*100);}
  tripTotals(t:Trip){return totals([t],this.data?.entries||[],this.filters.basis);}
  tripStaticCost(t:Trip){return this.sumAmount((this.data?.entries||[]).filter(e=>e.tripId===t.tripId&&e.sourceTable==='STATIC_RATE_CONFIGURATION'));}
  tripRecordedCost(t:Trip){return this.sumAmount((this.data?.entries||[]).filter(e=>e.tripId===t.tripId&&e.sourceTable!=='STATIC_RATE_CONFIGURATION'&&e.kind==='Expense'));}
  vehicleStaticCost(vehicleId:number){return this.sumAmount((this.data?.entries||[]).filter(e=>e.sourceTable==='STATIC_RATE_CONFIGURATION'&&this.data?.trips.some(t=>t.tripId===e.tripId&&t.vehicleId===vehicleId)));}
  private sumAmount(entries:Entry[]){return entries.reduce((sum,e)=>sum+this.amountNumber(e.amount),0);}
  private amountNumber(value:any):number {
    if (typeof value === 'number' && Number.isFinite(value)) return value;
    if (typeof value === 'string' && value.trim() !== '' && Number.isFinite(Number(value))) return Number(value);
    if (Array.isArray(value)) return value.reduce((sum,item)=>sum+this.amountNumber(item),0);
    if (value && typeof value === 'object') {
      for (const key of ['amount','total_amount','value','total','result']) {
        const parsed=this.amountNumber(value[key]);
        if (Number.isFinite(parsed)) return parsed;
      }
    }
    return 0;
  }
  vehicleName(id:number){return this.data?.vehicles.find(v=>v.vehicleId===id)?.vehicleNo||String(id);}
  tripName(id:number){return this.data?.trips.find(t=>t.tripId===id)?.tripNo||String(id);}
  n(value:any,decimals=0){
    if (value === null || value === undefined || value === '') return '—';
    if (Array.isArray(value)) {
      const numbers = value.map(v => this.numeric(v)).filter(v => v !== null) as number[];
      return numbers.length ? numbers.reduce((a,b) => a+b, 0).toLocaleString('en-IN',{maximumFractionDigits:decimals,minimumFractionDigits:decimals}) : this.text(value);
    }
    if (typeof value === 'object') {
      const number = this.numeric(value);
      return number === null ? this.text(value) : number.toLocaleString('en-IN',{maximumFractionDigits:decimals,minimumFractionDigits:decimals});
    }
    const number = Number(value);
    return Number.isFinite(number) ? number.toLocaleString('en-IN',{maximumFractionDigits:decimals,minimumFractionDigits:decimals}) : this.text(value);
  }
  text(value:any): string {
    if (value === null || value === undefined || value === '') return '—';
    if (Array.isArray(value)) return value.map(v => this.text(v)).filter(Boolean).join(', ');
    if (typeof value === 'object') {
      const candidate = value.name ?? value.title ?? value.label ?? value.value ?? value.amount ?? value.total_amount ?? value.id ?? value.row_id;
      return candidate !== undefined && candidate !== value ? this.text(candidate) : '—';
    }
    return String(value);
  }
  private numeric(value:any): number|null {
    if (typeof value === 'number' && Number.isFinite(value)) return value;
    if (typeof value === 'string' && value.trim() !== '' && Number.isFinite(Number(value))) return Number(value);
    if (Array.isArray(value)) { const ns=value.map(v=>this.numeric(v)).filter(v=>v!==null) as number[]; return ns.length ? ns.reduce((a,b)=>a+b,0) : null; }
    if (value && typeof value === 'object') {
      for (const key of ['amount','total_amount','value','total','result']) { const n=this.numeric(value[key]); if(n!==null)return n; }
    }
    return null;
  }
  pct(value:number|null){return value===null?'—':`${this.n(value*100,1)}%`;}
  order(key:string){if(this.sort===key)this.ascending=!this.ascending;else{this.sort=key;this.ascending=true;}}
  export(){
    const meta=[['Vehicle profitability',this.sample?'SYNTHETIC SAMPLE':'LIVE DATABASE'],['Period',this.filters.from,this.filters.to],['Revenue basis',this.filters.basis],['Status',this.filters.status||'All'],['Branch',this.filters.branch||'All'],['Search',this.filters.search],['Scope','Own / Owned / Company only; recorded trip contribution; full profit unavailable']];
    const rows=this.tab==='expenses'?[['Trip','Kind','Category','Document','Amount','Approval','Source table','Source row','Note'],...this.ledger.map(e=>[this.tripName(e.tripId),e.kind,e.category,e.document,e.amount,e.approval,e.sourceTable,e.sourceRowId,e.note])]:this.tab==='trips'?[['Vehicle','Trip','Date','Status','Revenue','Recorded cost','Contribution','KM','Issues'],...this.trips.map(t=>{const s=this.tripTotals(t);return [this.vehicleName(t.vehicleId),t.tripNo,t.reportDate,t.status,s.revenue,s.cost,s.contribution,s.km,s.issues.join('; ')];})]:[['Vehicle','Type','Branch','Trips','Revenue','Fuel','Toll','Other','Recorded cost','Contribution','Margin','KM','Cost/KM','Empty ratio','Advances (not expense)','Issues'],...this.rows.map(v=>[v.vehicleNo,v.vehicleType,v.branch,v.trips,v.revenue,v.fuel,v.toll,v.other,v.cost,v.contribution,v.margin,v.km,v.costPerKm,v.emptyPercent,v.advances,v.issues.join('; ')])];
    const csv=[...meta,[],...rows].map(row=>row.map(csvCell).join(',')).join('\r\n');
    const url=URL.createObjectURL(new Blob(['\uFEFF'+csv],{type:'text/csv;charset=utf-8;'}));const a=document.createElement('a');a.href=url;a.download=`${this.sample?'SAMPLE-':''}vehicle-profitability-${this.tab}-${this.filters.from}.csv`;a.click();URL.revokeObjectURL(url);
  }
}
