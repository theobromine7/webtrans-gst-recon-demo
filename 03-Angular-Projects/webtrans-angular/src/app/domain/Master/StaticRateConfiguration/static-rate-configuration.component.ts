import { Component } from '@angular/core';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
interface StaticRateRule { id:string; head:string; basis:'km'|'day'|'duty-day'|'operating-day'|'day-or-km'; basisLabel:string; why:string; rate:number|null; unit:string; active:boolean; custom?:boolean; }
@Component({selector:'app-static-rate-configuration',templateUrl:'./static-rate-configuration.component.html',styleUrls:['./static-rate-configuration.component.css']})
export class StaticRateConfigurationComponent {
  rules:StaticRateRule[]=[]; adding=false; savedMessage=''; newHead=''; newBasis:'km'|'day'|'duty-day'|'operating-day'|'day-or-km'='km'; newRate:number|null=null; newUnit='₹ / km';
  constructor(private storage: LocalStorageService){ this.rules=this.loadRules(); }
  save(){ this.storage.saveData('vehicle-indirect-expense-rate-rules-v1',JSON.stringify(this.rules)); this.savedMessage='Configuration saved'; setTimeout(()=>this.savedMessage='',2500); }
  reset(){ this.rules=this.defaultRules(); this.save(); this.savedMessage='Standard values restored'; }
  addExpense(){ const head=this.newHead.trim(); if(!head)return; const id='custom-'+Date.now(); this.rules.push({id,head,basis:this.newBasis,basisLabel:this.newBasis==='km'?'Per kilometre':this.newBasis==='day'?'Per calendar day':this.newBasis==='duty-day'?'Per duty day':this.newBasis==='operating-day'?'Per operating day':'Per day or kilometre',why:'Custom fleet expense allocation rule',rate:this.newRate,unit:this.newUnit||'₹ / unit',active:true,custom:true}); this.newHead='';this.newRate=null;this.adding=false; this.save(); }
  removeExpense(rule:StaticRateRule){ if(rule.custom)this.rules=this.rules.filter(r=>r!==rule); }
  private defaultRules():StaticRateRule[]{ return [
    {id:'maintenance',head:'Maintenance and repairs',basis:'km',basisLabel:'Per kilometre',why:'More running generally means more wear and tear',rate:8,unit:'₹ / km',active:true},
    {id:'tyres',head:'Tyres',basis:'km',basisLabel:'Per kilometre',why:'Based on expected tyre life',rate:2.5,unit:'₹ / km',active:true},
    {id:'insurance',head:'Insurance',basis:'day',basisLabel:'Per calendar day',why:'Coverage applies even when the truck is idle',rate:350,unit:'₹ / day',active:true},
    {id:'road-tax',head:'Road tax, permit, fitness',basis:'day',basisLabel:'Per validity day',why:'These are time-based expenses',rate:100,unit:'₹ / day',active:true},
    {id:'finance-interest',head:'Vehicle finance interest',basis:'day',basisLabel:'Per day',why:'Financing cost accrues over time',rate:250,unit:'₹ / day',active:true},
    {id:'depreciation',head:'Depreciation',basis:'day-or-km',basisLabel:'Per day or kilometre',why:'Depends on accounting policy and vehicle usage',rate:6,unit:'₹ / km',active:true},
    {id:'driver-salary',head:'Driver fixed salary',basis:'duty-day',basisLabel:'Per duty day',why:'Based on driver assignment',rate:900,unit:'₹ / duty day',active:true},
    {id:'overhead',head:'Vehicle overhead',basis:'operating-day',basisLabel:'Per operating day or suitable activity driver',why:'Depends on nature of overhead',rate:300,unit:'₹ / operating day',active:true}
  ]; }
  private loadRules():StaticRateRule[]{ try { const raw=this.storage.getData('vehicle-indirect-expense-rate-rules-v1') || this.storage.getData('vehicle-profitability-rate-rules-v2'); return raw?JSON.parse(raw):this.defaultRules(); } catch { return this.defaultRules(); } }
}
