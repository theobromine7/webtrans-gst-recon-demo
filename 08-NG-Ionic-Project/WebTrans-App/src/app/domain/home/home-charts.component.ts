import { CommonModule } from '@angular/common';
import { AfterViewInit, ChangeDetectorRef, Component, ElementRef, Input, NgZone, OnChanges, OnDestroy } from '@angular/core';
import { Color, NgxChartsModule, ScaleType } from '@swimlane/ngx-charts';
import { curveMonotoneX } from 'd3-shape';

export interface ChartDatum { name:string; value:number; }
interface LegendDatum extends ChartDatum { color:string; percent:number; }

/** ngx-charts owns chart geometry, tooltips and animations. No custom SVG. */
@Component({selector:'app-home-charts',standalone:true,imports:[CommonModule,NgxChartsModule],
  templateUrl:'./home-charts.component.html',styleUrls:['./home-charts.component.scss']})
export class HomeChartsComponent implements AfterViewInit, OnChanges, OnDestroy {
  @Input() kind:'booking'|'delivery'='booking';
  @Input() data:ChartDatum[]=[];
  @Input() colors:{name:string;value:string}[]=[];
  view:[number,number]=[300,220]; donutView:[number,number]=[110,110];
  ticks:number[]=[]; xTicks:string[]=[]; yMax=4;
  bookingSeries:{name:string;series:ChartDatum[]}[]=[];
  readonly bookingCurve=curveMonotoneX;
  legend:LegendDatum[]=[]; total=0; active=''; tooltip='';
  pieResults:ChartDatum[]=[]; pieColors:{name:string;value:string}[]=[]; activeEntries:ChartDatum[]=[];
  readonly pieMargins=[2,2,2,2];
  bookingScheme:Color={name:'home-bookings',selectable:false,group:ScaleType.Ordinal,domain:['#4f7cff']};
  pieScheme:Color={name:'home-status',selectable:false,group:ScaleType.Ordinal,domain:[]};
  animations=true;
  private observer?:ResizeObserver; private motion?:MediaQueryList; private neutralColor='#dce2ef';
  private readonly motionChange=(event:MediaQueryListEvent)=>this.zone.run(()=>{this.animations=!event.matches;this.cd.markForCheck();});
  constructor(private host:ElementRef<HTMLElement>,private zone:NgZone,private cd:ChangeDetectorRef){}
  ngAfterViewInit(){
    this.motion=matchMedia('(prefers-reduced-motion: reduce)');this.animations=!this.motion.matches;
    this.motion.addEventListener('change',this.motionChange);
    this.observer=new ResizeObserver(entries=>{
      const {width,height}=entries[0].contentRect;if(width<1||height<1)return;
      this.zone.run(()=>{
        this.view=[width,height];const diameter=width>=440?160:110;this.donutView=[diameter,diameter];
        const styles=getComputedStyle(this.host.nativeElement);
        this.neutralColor=styles.getPropertyValue('--app-border').trim()||this.neutralColor;
        this.bookingScheme={...this.bookingScheme,domain:[styles.getPropertyValue('--home-booking-color').trim()||'#4f7cff']};
        this.updatePie();this.cd.markForCheck();
      });
    });this.observer.observe(this.host.nativeElement);
  }
  ngOnChanges(){this.rebuild();}
  ngOnDestroy(){this.observer?.disconnect();this.motion?.removeEventListener('change',this.motionChange);}
  private rebuild(){
    this.tooltip='';this.active='';this.activeEntries=[];
    if(this.kind==='booking'){
      // Only change the library's series shape; preserve every daily observation.
      this.bookingSeries=[{name:'Bookings',series:this.data.map(p=>({...p}))}];
      const max=Math.max(1,...this.data.map(p=>p.value)),raw=max/4,power=10**Math.floor(Math.log10(raw));
      const step=Math.max(1,[1,2,5,10].map(n=>n*power).find(n=>n>=raw)||Math.ceil(raw));
      this.ticks=Array.from({length:5},(_,i)=>i*step);this.yMax=this.ticks[4];
      const indices=this.data.length<=7?this.data.map((_,i)=>i):Array.from({length:6},(_,i)=>Math.round(i*(this.data.length-1)/5));
      this.xTicks=indices.map(i=>this.data[i]?.name).filter(Boolean);return;
    }
    const sorted=this.data.map((p,index)=>({...p,value:Math.max(0,p.value),index,color:this.colors.find(c=>p.name===c.name||p.name.startsWith(c.name+' —'))?.value||'#64748b'}))
      .sort((a,b)=>b.value-a.value||a.index-b.index);
    if(sorted.length>7){const tail=sorted.splice(6);const existing=sorted.find(p=>p.name==='Other');
      const value=tail.reduce((n,p)=>n+p.value,0);if(existing)existing.value+=value;else sorted.push({name:'Other',value,index:sorted.length,color:'#64748b'});}
    sorted.sort((a,b)=>b.value-a.value||a.index-b.index);this.total=sorted.reduce((n,p)=>n+p.value,0);
    const shares=sorted.map(p=>this.total?p.value/this.total*100:0),percent=shares.map(Math.floor);
    const remaining=this.total?100-percent.reduce((a,b)=>a+b,0):0;
    const order=shares.map((p,i)=>({i,remainder:p-percent[i]})).sort((a,b)=>b.remainder-a.remainder||a.i-b.i);
    for(let i=0;i<remaining;i++)percent[order[i].i]++;
    this.legend=sorted.map((p,i)=>({...p,percent:percent[i]}));this.updatePie();
  }
  private updatePie(){
    // Neutral library-rendered ring: an empty-state decoration, not a record.
    this.pieResults=this.total?this.legend.filter(p=>p.value>0).map(({name,value})=>({name,value})):[{name:'No delivery records',value:1}];
    this.pieColors=this.total?this.legend.map(p=>({name:p.name,value:p.color})):[{name:'No delivery records',value:this.neutralColor}];
    this.pieScheme={...this.pieScheme,domain:this.pieColors.map(p=>p.value)};
  }
  readonly integerTick=(value:number)=>Math.round(value).toLocaleString('en-GB');
  number(value:number){return value.toLocaleString('en-GB');}
  select(name:string){this.active=name;this.activeEntries=this.pieResults.filter(p=>p.name===name);}
  activate(event:{value:ChartDatum}){if(this.total)this.select(event.value.name);}
  clearActive(){this.active='';this.activeEntries=[];}
  showBooking(point:ChartDatum){this.tooltip=point.name+': '+this.number(point.value)+' booking'+(point.value===1?'':'s');}
}
