// Exercise the actual presentation class, without a browser, API or Angular host.
// Angular decorators are stubbed only to load the class; its algorithms are real.
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const ts = require('typescript');
const source = fs.readFileSync(path.join(__dirname, '../src/app/domain/home/home-charts.component.ts'), 'utf8');
const compiled = ts.transpileModule(source, { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022, experimentalDecorators: true } }).outputText;
const context = { exports: {}, require: name => {
  if (name === '@angular/core') return { Component: () => target => target, Input: () => () => {} };
  if (name === '@angular/common') return { CommonModule: {} };
  if (name === '@swimlane/ngx-charts') return { NgxChartsModule: {}, ScaleType: {Ordinal:'ordinal'} };
  if (name === 'd3-shape') return {curveMonotoneX:()=>{}};
  throw new Error(`Unexpected dependency: ${name}`);
}};
vm.runInNewContext(compiled, context);
const Chart = context.exports.HomeChartsComponent;
const chart = new Chart({}, {}, {});
const checks = [];
function test(name, run) { run(); checks.push({ check: name, result: 'PASS' }); }
function delivery(values) { chart.kind = 'delivery'; chart.data = values.map((value,i) => ({ name: `Status ${i}`, value })); chart.ngOnChanges(); }
test('Largest-remainder shares sum to 100', () => { delivery([1,1,1,1,1,1,0]); assert.equal(chart.legend.reduce((n,p) => n+p.percent,0),100); });
test('Counts descending, including measured zeros', () => { delivery([0,17,11,5,7,0,3]); assert.equal(chart.legend.length,7); assert.ok(chart.legend.every((p,i,a) => !i || a[i-1].value>=p.value)); });
test('Zero total retains measured zeros and uses neutral empty-ring decoration', () => { delivery([0,0,0,0,0,0,0]); assert.equal(chart.total,0); assert.ok(chart.legend.every(p => p.value===0&&p.percent===0));assert.equal(chart.pieResults[0].name,'No delivery records'); });
test('Single positive status passed to ngx-charts without zero slices', () => { delivery([0,0,1,0,0,0,0]); assert.equal(chart.pieResults.length,1);assert.equal(chart.pieResults[0].value,1); });
test('More than seven statuses grouped and re-sorted without losing records', () => { delivery([10,9,8,7,6,5,4,4,4,4]); assert.equal(chart.legend.length,7); assert.equal(chart.total,61); assert.equal(chart.legend[0].name,'Other'); assert.equal(chart.legend[0].value,16); assert.equal(chart.legend.reduce((n,p)=>n+p.percent,0),100); });
test('Small counts use integer 0–4 ticks', () => { chart.kind='booking';chart.data=[{name:'27 Sep',value:1}];chart.ngOnChanges();assert.equal(chart.ticks.join(','),'0,1,2,3,4'); });
test('Large counts use integer nice ticks', () => { chart.data=[{name:'01 Oct',value:12345}];chart.ngOnChanges();assert.ok(chart.ticks.every(Number.isInteger));assert.ok(chart.yMax>=12345); });
test('Month selects six evenly-spaced library X-axis ticks',()=>{chart.data=Array.from({length:31},(_,i)=>({name:'Day '+i,value:i}));chart.ngOnChanges();assert.equal(chart.xTicks.length,6);assert.equal(chart.xTicks[0],'Day 0');assert.equal(chart.xTicks[5],'Day 30');});
test('Templates use actual ngx-charts and contain no custom SVG',()=>{
  const template=fs.readFileSync(path.join(__dirname,'../src/app/domain/home/home-charts.component.html'),'utf8');
  assert.ok(template.includes('<ngx-charts-area-chart'));assert.ok(template.includes('<ngx-charts-pie-chart'));
  assert.ok(!/<svg|<path|<circle/.test(template));assert.ok(!source.includes('.animate('));
});
test('Area series preserves daily values and order without interpolation records',()=>{
  chart.kind='booking';chart.data=[{name:'01 Oct',value:2},{name:'02 Oct',value:0},{name:'03 Oct',value:7}];chart.ngOnChanges();
  assert.equal(JSON.stringify(chart.bookingSeries[0].series),JSON.stringify(chart.data));
});
test('Reduced motion disables native ngx-charts animations',()=>{
  context.matchMedia=()=>({matches:true,addEventListener:()=>{},removeEventListener:()=>{}});
  context.ResizeObserver=class {observe(){} disconnect(){}};
  const reduced=new Chart({nativeElement:{}},{run:run=>run()},{markForCheck:()=>{}});
  reduced.ngAfterViewInit();assert.equal(reduced.animations,false);reduced.ngOnDestroy();
});
console.table(checks);
