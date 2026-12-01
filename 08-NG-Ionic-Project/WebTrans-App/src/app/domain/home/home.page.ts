import { ClientLogoComponent } from 'src/app/shared/client-logo.component';
import { AppDateTimePipe } from 'src/app/shared/date-time';
import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import { AlertController, IonContent, IonIcon, IonMenuButton, IonRefresher, IonRefresherContent } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { HomeChartsComponent } from './home-charts.component';
import { HOME_VISUAL_SCENARIOS, homeVisualFixture, homeVisualLabels } from './home-visual-fixtures';
import { environment } from 'src/environments/environment';
import { addOutline, alertCircleOutline, calendarOutline, carOutline, checkmarkCircle, checkmarkDoneOutline,
  chevronForward, cloudUploadOutline, cubeOutline, documentTextOutline, flashOutline, gitBranchOutline,
  layersOutline, locationOutline,lockClosedOutline, peopleOutline, qrCodeOutline, refreshOutline, searchOutline,
  sparklesOutline, statsChartOutline, timeOutline, trendingDownOutline, trendingUpOutline } from 'ionicons/icons';
import { Subject, Subscription, catchError, finalize, of, switchMap, tap } from 'rxjs';
import { LogisticSessionData } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { SeedService } from 'src/framework/core/seed.service';
import { HomeDashboardData, HomeDashboardService, HomeRange } from './home-dashboard.service';
import { CnScanService } from '../operations/CN/cn-scan/cn-scan.service';
import { AiFeatureConfigService } from 'src/framework/ai/ai-feature-config.service';
import { PageAccessService } from 'src/framework/core/page-access.service';
import { MenuModelService } from 'src/framework/core/menu-model.service';

type LoadState = 'loading' | 'ready' | 'error';
interface HomeTile { title:string; label?:string; subtitle:string; url:string; newUrl?:string; newLabel?:string; icon:string; tone:string; core?:boolean; count?:number|null; countText?:string; countFull?:string; countLabel?:string; }
interface Kpi { key:string; label:string; value:number|null; detail:string; tone:string; route:string; changePercent?:number|null; }
interface TrendPoint { label:string; value:number; }
interface PendingAction { id:string; party:string; actionType:string; ageDays:number; targetRoute?:string; }
interface RecentItem { id:string; module:string; party:string; createdAt:string; targetRoute?:string; }

@Component({ selector:'app-home', templateUrl:'./home.page.html', styleUrls:['./home.page.scss'], standalone:true,
  imports: [AppDateTimePipe, CommonModule, FormsModule, RouterModule, HomeChartsComponent, IonContent, IonIcon, IonMenuButton, IonRefresher, IonRefresherContent, ClientLogoComponent] })
export class HomePage implements OnInit, OnDestroy {
  oLogisticSessionData:LogisticSessionData|null=null;
  userName=''; userInitials='—'; branchText=''; deptText=''; financialYear=''; searchText=''; showAll=false; range:HomeRange='7_DAYS';
  seedState:LoadState='loading'; seedError:string|null=null; dashboardState:LoadState='loading'; dashboardError='';
  updatedAt:Date|null=null;
  widgetStates:Record<string,LoadState>={trend:'loading',delivery:'loading',actions:'loading',recent:'loading'};
  kpis:Kpi[]=[
    {key:'active',label:'Active CN',value:null,detail:'Today',tone:'blue',route:'/domain/CNList'},
    {key:'pod',label:'Pending POD',value:null,detail:'Action needed',tone:'orange',route:'/domain/podupload'},
    {key:'dispatch',label:'Dispatches',value:null,detail:'In transit',tone:'purple',route:'/domain/GDMList'}];
  trend:TrendPoint[]=[]; delivery={delivered:0,inTransit:0,pendingPod:0}; pendingActions:PendingAction[]=[]; recentActivity:RecentItem[]=[];
  readonly deliveryCustomColors=[{name:'Delivered',value:'#22c55e'},{name:'In Transit',value:'#4f7cff'},
    {name:'Pending POD',value:'#f97316'},{name:'Pending connection',value:'#8b5cf6'},
    {name:'Pending delivery',value:'#eab308'},{name:'Out for delivery',value:'#06b6d4'},{name:'Other',value:'#64748b'}];
  animate=!window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
  private hour=new Date().getHours(); private clockTimer?:ReturnType<typeof setInterval>; private liveRefreshTimer?:ReturnType<typeof setInterval>;
  private readonly dashboardRequests=new Subject<{range:HomeRange;refresh:boolean;event?:any}>();
  private dashboardSubscription?:Subscription;
  private onVisible=()=>{if(document.visibilityState==='visible'){this.tick();if(this.updatedAt)this.loadDashboard(undefined,true);}};

  readonly tiles:HomeTile[]=[
    {title:'CN',subtitle:'Consignment notes',url:'/domain/CNList',newUrl:'/domain/CNEntry',newLabel:'New CN',icon:'document-text-outline',tone:'blue',core:true},
    {title:'Short GC',subtitle:'Short deliveries',url:'/domain/short-gclist',newUrl:'/domain/short-gcentry',newLabel:'New Short GC',icon:'cube-outline',tone:'orange',core:true},
    {title:'Indent',subtitle:'Transport indents',url:'/domain/IndentList',newUrl:'/domain/IndentEntry',newLabel:'New Indent',icon:'layers-outline',tone:'purple',core:true},
    {title:'LAR',subtitle:'Arrival records',url:'/domain/LarList',newUrl:'/domain/LAREntry',newLabel:'New LAR',icon:'location-outline',tone:'green',core:true},
    {title:'Delivery',subtitle:'Delivery and POD',url:'/domain/DeliveryList',newUrl:'/domain/DeliveryEntry',newLabel:'New Delivery',icon:'checkmark-done-outline',tone:'blue',core:true},
    {title:'DRS',subtitle:'Delivery run sheets',url:'/domain/DRSList',newUrl:'/domain/DRSEntry',newLabel:'New DRS',icon:'car-outline',tone:'orange',core:true},
    {title:'LHS',subtitle:'Line haul shipments',url:'/domain/lhslist',newUrl:'/domain/lhsentry',newLabel:'New LHS',icon:'git-branch-outline',tone:'purple'},
    {title:'LHS Approval',subtitle:'LHS with approval',url:'/domain/lhs-approval-list',newUrl:'/domain/lhs-approval-entry',newLabel:'New LHS',icon:'flash-outline',tone:'green'},
    {title:'GDM',subtitle:'Goods dispatch',url:'/domain/GDMList',newUrl:'/domain/GDMEntry',newLabel:'New GDM',icon:'cube-outline',tone:'blue'},
    {title:'Settlement',subtitle:'Settlement records',url:'/domain/SettlementList',newUrl:'/domain/SettlementEntry',newLabel:'New Settlement',icon:'calendar-outline',tone:'orange'},
    {title:'Park Dispatch',subtitle:'Parked dispatches',url:'/domain/ParkDispatch',icon:'time-outline',tone:'green'}];

  get greeting(){return this.hour>=5&&this.hour<12?'Good morning':this.hour>=12&&this.hour<17?'Good afternoon':'Good evening';}
  /* Page visibility: same ComponentList rule as the web (see PageAccessService). */
  /* Tiles come from the same menu model as the sidebar: the user's mapped pages, labelled with the component description.
     `tiles` above is only presentation metadata (subtitle, colour, "New" button, core flag) keyed by URL; a page with no
     metadata still gets a tile. Counts are matched on the metadata title, so renaming a description never breaks them. */
  private tileCache?:{groups:unknown;tiles:HomeTile[]}; private extraTiles=new Map<string,HomeTile>();
  get permittedTiles():HomeTile[]{
    const groups=this.menu.buildGroups(); if(this.tileCache?.groups===groups)return this.tileCache.tiles;
    const items=groups.flatMap(g=>g.items.map(item=>({item,group:g.label})));
    const known=new Set<HomeTile>(); const extra:HomeTile[]=[];
    for(const {item,group} of items){
      const meta=this.tiles.find(t=>t.url.toLowerCase()===item.route.toLowerCase());
      if(meta){meta.label=item.label;known.add(meta);continue;}
      let tile=this.extraTiles.get(item.route.toLowerCase());
      if(!tile){tile={title:item.label,subtitle:group,url:item.route,icon:item.icon,tone:['blue','orange','purple','green'][this.extraTiles.size%4]};this.extraTiles.set(item.route.toLowerCase(),tile);}
      tile.label=item.label;tile.subtitle=group;extra.push(tile);
    }
    const tiles=[...this.tiles.filter(t=>known.has(t)),...extra]; this.tileCache={groups,tiles}; return tiles;
  }
  /** Core tiles first; when the user has no core page mapped (e.g. only LHS Approval) show everything they have. */
  get visibleTiles(){const all=this.permittedTiles;return this.showAll||!all.some(x=>x.core)?all:all.filter(x=>x.core);}
  get hasMoreTiles(){const all=this.permittedTiles;return all.some(x=>x.core)&&all.some(x=>!x.core);}
  get visibleKpis(){return this.kpis.filter(k=>this.access.isUrlAllowed(k.route));}
  get canSearch(){return this.access.isAllowed('CnlistPage');}
  canNew(tile:HomeTile){return !!tile.newUrl&&this.access.isUrlAllowed(tile.newUrl);}
  get maxTrend(){return Math.max(1,...this.trend.map(x=>x.value));}
  get trendTotal(){return this.trend.reduce((total,point)=>total+point.value,0);}
  get deliveryTotal(){return this.deliveryChartData.reduce((total,point)=>total+point.value,0);}
  /* Chart inputs are plain fields set once per dashboard load. As getters they
     returned a new array on every change-detection pass; ngx-charts redraws on
     each new [results] reference, the redraw triggers another pass, and Home
     froze as soon as real data arrived. */
  bookingChartData:{name:string;value:number}[]=[];
  deliveryChartData:{name:string;value:number}[]=[];
  readonly visualScenarios=HOME_VISUAL_SCENARIOS;
  visualScenario=!environment.production && new URLSearchParams(window.location.search).has('homeVisual')?'real':'';
  private liveDashboard?:HomeDashboardData;
  get rangeTitle(){return this.visualScenario==='month-spikes'||this.range==='MONTH'?'This month':this.range==='TODAY'?'Today':'Last 7 days';}
  setVisualScenario(scenario:string){this.visualScenario=scenario;if(this.liveDashboard)this.applyDashboard(this.liveDashboard);}
  /* Module card badge: records CREATED at the login branch in the selected range
     (lgt_sp_home_dashboard ModuleCounts). Count and range used to sit side by
     side ("1 7 days") and read as "17 days". */
  /** Compact so a badge or legend never outgrows its space: 950, 1.2K, 12K, 1.5M. */
  readonly formatCount=(value:number)=>Math.abs(value)<1000?String(Math.round(value)):new Intl.NumberFormat('en',{notation:'compact',maximumFractionDigits:1}).format(value);
  get rangePhrase(){return this.range==='TODAY'?'today':this.range==='7_DAYS'?'in the last 7 days':'this month';}
  get updatedLabel(){if(!this.updatedAt)return'';const seconds=Math.max(0,Math.floor((Date.now()-this.updatedAt.getTime())/1000));return seconds<60?'Updated just now':`Updated ${Math.floor(seconds/60)}m ago`;}

  private cnScan=inject(CnScanService);
  /** Centralized AI gate: the Scan-to-Create CN button shows only when the client has
      the documentScanner feature enabled (see AiFeatureConfigService). */
  readonly aiConfig=inject(AiFeatureConfigService);
  private alerts=inject(AlertController);
  private access=inject(PageAccessService);
  private menu=inject(MenuModelService);
  constructor(private storage:LocalStorageService,private seed:SeedService,private router:Router,private dashboard:HomeDashboardService){
    addIcons({addOutline,alertCircleOutline,calendarOutline,carOutline,checkmarkCircle,checkmarkDoneOutline,chevronForward,
      cloudUploadOutline,cubeOutline,documentTextOutline,flashOutline,gitBranchOutline,layersOutline,locationOutline,lockClosedOutline,
      peopleOutline,qrCodeOutline,refreshOutline,searchOutline,sparklesOutline,statsChartOutline,timeOutline,trendingDownOutline,trendingUpOutline});
    document.addEventListener('visibilitychange',this.onVisible);
    this.dashboardSubscription=this.dashboardRequests.pipe(
      tap(()=>this.beginDashboardLoad()),
      switchMap(request=>this.dashboard.load(this.dashboardContext(),request.range,request.refresh).pipe(
        tap(data=>this.applyDashboard(data)),
        catchError(error=>{this.failDashboard(error instanceof Error?error.message:undefined);return of(null);}),
        finalize(()=>request.event?.target?.complete()),
      )),
    ).subscribe();
  }
  ngOnInit(){this.readSession();}
  ionViewWillEnter(){this.tick();this.stopClock();this.clockTimer=setInterval(()=>this.tick(),60000);this.startLiveRefresh();this.readSession();if(this.seed.seedData)this.seedState='ready';else void this.loadSeed();this.loadDashboard();}
  ionViewDidLeave(){this.stopClock();this.stopLiveRefresh();}
  ngOnDestroy(){this.stopClock();this.stopLiveRefresh();this.dashboardSubscription?.unsubscribe();document.removeEventListener('visibilitychange',this.onVisible);}
  async loadSeed(){this.seedState='loading';this.seedError=null;try{await this.seed.load();this.seedState='ready';}catch(e:any){this.seedState='error';this.seedError=e?.message||'Could not sync branch masters.';}}
  loadDashboard(event?:any,refresh=Boolean(event)){this.dashboardRequests.next({range:this.range,refresh,event});}
  setRange(r:HomeRange){if(this.range!==r){this.range=r;this.dashboardRequests.next({range:r,refresh:false});}}
  go(url?:string){if(url)void this.router.navigateByUrl(url);}
  goNew(url?:string){if(url)void this.router.navigate([url],{queryParams:{EntityRowId:-1}});}
  runSearch(){const q=this.searchText.trim();void this.router.navigate(['/domain/CNList'],{queryParams:q?{search:q}:{}});}
  aiScanBusy=false;
  /**
   * Home AI Scan: capture an invoice / e-way bill, read it with the server-side
   * AI pipeline (context `extractCnFromImage`) and open a NEW CN pre-filled from
   * it for review. Replaces the old scan-to-open-LR button - LR-by-number lookup
   * is now the text search above. Nothing is saved here; the operator reviews and
   * saves on the CN entry page.
   */
  async onAiScan(){
    if(this.aiScanBusy)return;
    this.aiScanBusy=true;
    // Let the processing overlay's Retry re-run a full scan after an error.
    this.cnScan.onRetry(()=>void this.onAiScan());
    try{
      const result=await this.cnScan.captureAndExtract();
      if(!result){this.cnScan.clearStage();return;} // operator cancelled the camera
      this.cnScan.setPending(result);
      // Overlay stays up; the CN entry page advances mapping -> dependents -> completing and dismisses it.
      void this.router.navigate(['/domain/CNEntry'],{queryParams:{EntityRowId:-1,aiPrefill:1}});
    }catch(error:any){
      // Show the failure inside the processing overlay (Retry / Cancel) instead of a bare alert.
      this.cnScan.setStageError(error?.message||'Could not read the document. Please try again.');
    }finally{
      this.aiScanBusy=false;
    }
  }
  private async notice(header:string,message:string){const alert=await this.alerts.create({header,message,buttons:['OK']});await alert.present();}
  private applyDashboard(data:HomeDashboardData){
    this.liveDashboard=data;
    if(this.visualScenario)data=homeVisualFixture(this.visualScenario,data);
    const k=data.kpis,rawChange=k.ActiveCnChangePercent,parsedChange=Number(rawChange),change=rawChange==null||typeof rawChange==='object'||!Number.isFinite(parsedChange)?null:parsedChange;
    this.kpis[0].value=this.num(k.ActiveCn);this.kpis[0].changePercent=change;
    this.kpis[0].detail=change==null?'No previous-period comparison':`${Math.abs(change)}% vs previous period`;
    this.kpis[1].value=this.num(k.PendingPod);this.kpis[2].value=this.num(k.Dispatches);this.dashboardState='ready';
    this.trend=data.bookingTrend.map(x=>({label:this.trendLabel(x.Date),value:Number(x.Count)||0}));
    this.bookingChartData=this.trend.map(point=>({name:point.label,value:point.value}));
    this.widgetStates['trend']='ready';
    const d=data.deliveryStatus;this.delivery={delivered:Number(d.Delivered)||0,inTransit:Number(d.InTransit)||0,pendingPod:Number(d.PendingPod)||0};
    this.deliveryChartData=[{name:'Delivered',value:this.delivery.delivered},{name:'In Transit',value:this.delivery.inTransit},{name:'Pending POD',value:this.delivery.pendingPod},
      {name:'Pending connection',value:Number(d.PendingConnection)||0},{name:'Pending delivery',value:Number(d.PendingDelivery)||0},
      {name:'Out for delivery',value:Number(d.OutForDelivery)||0},{name:'Other',value:Number(d.Other)||0}];
    // Keep every supported status in the legend, including measured zero counts.
    this.deliveryChartData=homeVisualLabels(this.visualScenario,this.deliveryChartData);
    this.widgetStates['delivery']='ready';
    this.pendingActions=data.pendingActions.slice(0,5).map(x=>({id:x.Id,party:x.Party,actionType:x.ActionType,ageDays:Number(x.AgeDays)||0,targetRoute:x.TargetRoute}));this.widgetStates['actions']='ready';
    this.recentActivity=data.recentActivity.slice(0,5).map(x=>({id:x.Id,module:x.Module,party:x.Party,createdAt:x.CreatedAt,targetRoute:x.TargetRoute}));this.widgetStates['recent']='ready';
    this.tiles.forEach(tile=>{tile.count=null;tile.countText=undefined;tile.countFull=undefined;tile.countLabel=undefined;});
    for(const c of data.moduleCounts){const tile=this.tiles.find(x=>x.title.toLowerCase()===String(c.Module||'').toLowerCase());if(tile){tile.count=c.TodayCount==null||typeof c.TodayCount==='object'?null:this.num(c.TodayCount);tile.countLabel=c.CountLabel||'new';if(tile.count!==null){tile.countText=this.formatCount(tile.count);tile.countFull=tile.count.toLocaleString('en-IN');}}}
    this.updatedAt=new Date();
  }
  private beginDashboardLoad(){this.dashboardState='loading';this.dashboardError='';if(!this.updatedAt)Object.keys(this.widgetStates).forEach(k=>this.widgetStates[k]='loading');}
  private failDashboard(message='Dashboard data is not available yet.'){this.dashboardState='error';this.dashboardError=message;Object.keys(this.widgetStates).forEach(k=>this.widgetStates[k]='error');}
  private num(v:any){const n=Number(v);return Number.isFinite(n)?n:null;}
  private readSession(){const s:any=this.storage.getSessionData();this.oLogisticSessionData=s;this.userName=s?.LoginUser?.Text||'User';this.branchText=s?.LoginBranch?.Text||'';this.deptText=s?.LoginDept?.Text||'';this.financialYear=s?.FinancialYear||s?.FinancialYearObj?.Text||'';const p=this.userName.trim().split(/\s+/).filter(Boolean);this.userInitials=p.length?`${p[0][0]}${p.length>1?p[p.length-1][0]:''}`.toUpperCase():'—';}
  private dashboardContext(){const s:any=this.oLogisticSessionData;return{branchCode:Number(s?.LoginBranch?.Code),departmentCode:this.optionalNumber(s?.LoginDept?.Code),financialYearCode:this.optionalNumber(s?.FinancialYearObj?.Code),loginUser:this.optionalNumber(s?.LoginUser?.Code)};}
  private optionalNumber(value:any){const number=Number(value);return Number.isFinite(number)&&number>0?number:null;}
  private trendLabel(value:string){const date=new Date(value);return Number.isNaN(date.getTime())?value:new Intl.DateTimeFormat('en-GB',{day:'2-digit',month:'short'}).format(date).replace('Sept','Sep');}
  private tick(){this.hour=new Date().getHours();}
  private stopClock(){if(this.clockTimer)clearInterval(this.clockTimer);this.clockTimer=undefined;}
  private startLiveRefresh(){this.stopLiveRefresh();this.liveRefreshTimer=setInterval(()=>{if(document.visibilityState==='visible')this.loadDashboard(undefined,true);},60000);}
  private stopLiveRefresh(){if(this.liveRefreshTimer)clearInterval(this.liveRefreshTimer);this.liveRefreshTimer=undefined;}
}
