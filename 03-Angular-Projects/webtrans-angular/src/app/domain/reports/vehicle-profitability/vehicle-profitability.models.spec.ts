import { csvCell, totals, vehicleRows, Filters } from './vehicle-profitability.models';
import { sampleReport } from './vehicle-profitability.sample';

describe('vehicle profitability financial rules',()=>{
  const filters:Filters={from:'2026-10-01',to:'2026-10-31',basis:'Freight',status:'Closed',branch:'',search:''};
  it('reconciles vehicle detail to fleet and never expenses advances',()=>{
    const data=sampleReport();const trips=data.trips.filter(t=>t.status==='Closed');
    const s=totals(trips,data.entries,'Freight');const rows=vehicleRows(data,filters);
    expect(s.revenue).toBe(280000);expect(s.cost).toBe(201000);expect(s.contribution).toBe(79000);expect(s.advances).toBe(60000);
    expect(rows.reduce((a,r)=>a+(r.contribution??0),0)).toBe(s.contribution);
    expect(s.costPerKm).toBeCloseTo(201000/5300);
    expect(s.emptyPercent).toBeCloseTo(1190/5300);
  });
  it('selects one revenue source, retaining valid zero revenue',()=>{
    const d=sampleReport(),t=d.trips.slice(0,1);
    expect(totals(t,d.entries,'LR').revenue).toBeCloseTo(80640);
    d.entries.find(e=>e.tripId===101&&e.kind==='Freight')!.amount=0;
    const s=totals(t,d.entries,'Freight');expect(s.revenue).toBe(0);expect(s.contribution).toBe(-46000);expect(s.margin).toBeNull();
  });
  it('blocks contribution when even one selected trip lacks revenue',()=>{
    const d=sampleReport();const s=totals(d.trips,d.entries,'Freight');
    expect(s.missingRevenue).toBe(1);expect(s.revenue).toBeNull();expect(s.contribution).toBeNull();expect(s.km).toBeNull();expect(s.costPerKm).toBeNull();
  });
  it('does not turn null expenses into zero expense totals',()=>{
    const d=sampleReport();d.entries.find(e=>e.kind==='Expense')!.amount=null;
    const s=totals(d.trips.slice(0,1),d.entries,'Freight');expect(s.cost).toBeNull();expect(s.contribution).toBeNull();
  });
  it('excludes hired vehicles but retains company vehicles with no selected trips',()=>{
    const d=sampleReport();d.vehicles[0].ownership='Market hired';const rows=vehicleRows(d,filters);
    expect(rows.map(r=>r.vehicleId)).toEqual([2,3,4]);expect(rows[2].trips).toBe(0);expect(rows[2].costPerKm).toBeNull();
  });
  it('applies branch, vehicle search, status and inclusive dates consistently',()=>{
    const d=sampleReport();const rows=vehicleRows(d,{...filters,branch:'Pune',search:'4101',to:'2026-10-04'});
    expect(rows.length).toBe(1);expect(rows[0].trips).toBe(1);expect(rows[0].revenue).toBe(72000);
  });
  it('does not report infinity or invalid empty running percentages',()=>{
    const d=sampleReport();d.trips[0].totalKm=0;d.trips[0].emptyKm=240;
    const s=totals(d.trips.slice(0,1),d.entries,'Freight');expect(s.costPerKm).toBeNull();expect(s.emptyPercent).toBeNull();
  });
  it('escapes spreadsheet formula injection while keeping numeric negatives',()=>{
    expect(csvCell('=HYPERLINK("x")')).toBe('"\'=HYPERLINK(""x"")"');expect(csvCell(-10)).toBe('"-10"');expect(csvCell(null)).toBe('""');
  });
});
