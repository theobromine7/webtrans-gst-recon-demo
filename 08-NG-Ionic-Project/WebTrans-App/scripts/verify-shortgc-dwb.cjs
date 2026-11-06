const fs=require('fs'),ts=require('typescript'),vm=require('vm'),assert=require('assert/strict');
const source=fs.readFileSync('src/services/tsc-printer.service.ts','utf8');
const ast=ts.createSourceFile('printer.ts',source,ts.ScriptTarget.Latest,true);
const klass=ast.statements.find(ts.isClassDeclaration);
const names=['buildDwbStickerTspl','buildDwbCoverTspl','buildCtsPreprintedDwbTspl','buildCtsPreprintedDwbCoverTspl','buildGenericDwbTspl','buildGenericDwbCoverTspl','cleanText','wrapText'];
const body=klass.members.filter(n=>ts.isMethodDeclaration(n)&&names.includes(n.name.getText(ast))).map(n=>n.getText(ast)).join('\n');
const sandbox={module:{exports:{}},TextEncoder,TextDecoder,DEFAULT_DWB_STICKER_TEMPLATE:'CTS_PREPRINTED_70X70'};
vm.runInNewContext(ts.transpileModule('class Printer{'+body+'}\nmodule.exports=new Printer();',{compilerOptions:{target:ts.ScriptTarget.ES2020}}).outputText,sandbox);
(async()=>{
 const printer=sandbox.module.exports;
 for(const templateId of ['CTS_PREPRINTED_70X70','GENERIC_70X70','CTS_PREPRINTED_70X65','GENERIC_70X65']){
  const data={dwbNo:'2600500908',barcodeUrl:'2600500908',origin:'PUNE CITY',destination:'KASHMIRIGATE',templateId};
  for(const bytes of [await printer.buildDwbStickerTspl(data,2,2),await printer.buildDwbCoverTspl({...data,copyLabel:'LR Copy'})]){
   const text=new TextDecoder().decode(bytes);
   assert.equal((text.match(/^BARCODE /gm)||[]).length,1);
   assert.equal((text.match(/^PRINT /gm)||[]).length,1);
   assert(text.includes('SIZE 70 mm,70 mm'));assert(text.includes('GAP 2 mm,0 mm'));
   assert(text.includes('DIRECTION 0'));assert(text.includes('CLS'));
   assert(!/^SHIFT |^OFFSET /m.test(text));
   assert(!text.includes('QRCODE'));
   if(templateId.startsWith('CTS_'))assert(!/^BOX |CTS EXPRESS/gm.test(text));
  }
  if(templateId.startsWith('CTS_')){
   const packageLabel=new TextDecoder().decode(await printer.buildDwbStickerTspl(data,1,1));
   const packageBarcodeX=packageLabel.match(/^BARCODE (\d+),310,"128"/m)?.[1];
   for(const copyLabel of ['LR Copy','Invoice Copy']){
    const cover=new TextDecoder().decode(await printer.buildDwbCoverTspl({...data,copyLabel}));
    const copyLabelFont=copyLabel.length>10?'1':'2';
    const copyLabelCharWidth=copyLabelFont==='2'?16:8;
    const copyLabelX=Math.max(16,445-Math.floor(copyLabel.length*copyLabelCharWidth/2));
    assert(cover.includes('TEXT 200,276,"2",0,1,1,"2600500908"'));
    assert(cover.includes(`TEXT ${copyLabelX},276,"${copyLabelFont}",0,1,1,"${copyLabel}"`));
    assert(cover.includes(`BARCODE ${packageBarcodeX},310,"128"`));
    assert.equal((cover.match(/^PRINT 1,1$/gm)||[]).length,1);
   }
   assert(packageLabel.includes('TEXT 138,370,'));
   assert(packageLabel.includes('TEXT 360,370,'));
   assert(packageLabel.includes('"1/1"'));
  }
 }
 await assert.rejects(()=>printer.buildDwbStickerTspl({templateId:'WRONG'},1,1),/Unsupported/);
 const page=fs.readFileSync('src/app/domain/operations/ShortGC/short-gcentry/short-gcentry.page.ts','utf8');
 const html=fs.readFileSync('src/app/domain/operations/ShortGC/short-gcentry/short-gcentry.page.html','utf8');
 assert(!page.includes("label: 'QR Print'"));assert(!page.includes('setTimeout(() => oGbThis.showQrLabels()'));
 assert(!page.includes('shortgc-dwb-print-settings-v2'));assert(!html.includes('dwb-printer-settings'));
 assert(!/offset|direction|gapMm/i.test(page));
 for(const setting of ['offsetXmm','offsetYmm','barcodeOffsetYmm','fromToOffsetYmm','packageOffsetYmm','totalOffsetYmm','gapMm','direction?:'])
  assert(!source.includes(setting),`DWB printer should not expose ${setting}`);
 assert(!html.toLowerCase().includes('offset'));
 assert(html.includes('(saveAndPrint)="saveAndPrintDwb()"'));assert(page.includes("oAppVariables?.['DWB_STICKER_TEMPLATE']"));
 console.log('PASS 70x70 mm / 2 mm gap on package and cover labels, legacy template aliases, no offsets, one barcode per label, invalid template rejection and DWB-only entry/list routing');
})().catch(e=>{console.error(e);process.exitCode=1;});
