const fs=require('fs'),ts=require('typescript'),vm=require('vm'),assert=require('assert/strict');
const source=fs.readFileSync('src/services/tsc-printer.service.ts','utf8');
const ast=ts.createSourceFile('printer.ts',source,ts.ScriptTarget.Latest,true);
const klass=ast.statements.find(ts.isClassDeclaration);
const names=['buildDwbStickerTspl','buildDwbCoverTspl','configureDwbPrint','buildCtsPreprintedDwbTspl','buildCtsPreprintedDwbCoverTspl','buildGenericDwbTspl','buildGenericDwbCoverTspl','cleanText','wrapText'];
const body=klass.members.filter(n=>ts.isMethodDeclaration(n)&&names.includes(n.name.getText(ast))).map(n=>n.getText(ast)).join('\n');
const sandbox={module:{exports:{}},TextEncoder,TextDecoder,DEFAULT_DWB_STICKER_TEMPLATE:'CTS_PREPRINTED_70X65'};
vm.runInNewContext(ts.transpileModule('class Printer{'+body+'}\nmodule.exports=new Printer();',{compilerOptions:{target:ts.ScriptTarget.ES2020}}).outputText,sandbox);
(async()=>{
 const printer=sandbox.module.exports;
 for(const templateId of ['CTS_PREPRINTED_70X65','GENERIC_70X65'])for(const direction of [0,1]){
  const data={dwbNo:'2600500908',barcodeUrl:'2600500908',origin:'PUNE CITY',destination:'KASHMIRIGATE',templateId,direction};
  for(const bytes of [
   await printer.buildDwbStickerTspl(data,2,2),
   await printer.buildDwbCoverTspl({...data,copyLabel:'LR Copy'}),
   await printer.buildDwbCoverTspl({...data,copyLabel:'Invoice Copy'}),
  ]){
   const text=new TextDecoder().decode(bytes);
   assert.equal((text.match(/^BARCODE /gm)||[]).length,1);
   assert.equal((text.match(/^PRINT /gm)||[]).length,1);
   assert(text.includes(`DIRECTION ${direction},0`));assert(text.includes('CLS'));assert(text.includes('SHIFT 0'));
   assert(text.includes('GAP 1 mm,0 mm'));
   assert(!text.includes('QRCODE'));
   if(templateId.startsWith('CTS_'))assert(!/^BOX |CTS EXPRESS/gm.test(text));
   const copyLabel=['LR Copy','Invoice Copy'].find(label=>text.includes(label));
   if(copyLabel){
    assert(!text.includes('PUNE CITY'));
    assert(!text.includes('KASHMIRIGATE'));
    assert(!text.includes('1/2'));
    if(templateId.startsWith('CTS_')){
     assert(text.includes('TEXT 230,298,"3"'));
     assert(text.includes(`TEXT 415,286,"1",0,1,1,"${copyLabel}"`));
     const barcode=text.match(/^BARCODE (\d+),310,"128",32,0,0,1,1/m);
     assert(barcode);
     assert(Number(barcode[1])>=395);
     assert(Number(barcode[1])+145<=540);
    }
   }else if(templateId.startsWith('CTS_')){
    assert(text.includes('TEXT 230,276,"3"'));
    assert(text.includes('TEXT 80,414,"2",0,1,1,"PUNE CITY"'));
    assert(text.includes('TEXT 318,414,"2",0,1,1,"KASHMIRIGATE"'));
    assert(text.includes('TEXT 196,494,"2",0,1,1,"2/2"'));
    assert.match(text,/BARCODE \d+,300,"128",40/);
   }
  }
 }
 const shifted=new TextDecoder().decode(await printer.buildDwbStickerTspl({dwbNo:'1',barcodeUrl:'1',origin:'PUNE',destination:'DELHI',offsetXmm:1,offsetYmm:2,gapMm:2},1,2));
 assert(shifted.includes('TEXT 158,228,"3"'));assert(shifted.includes('GAP 2 mm,0 mm'));
 await assert.rejects(()=>printer.buildDwbStickerTspl({templateId:'WRONG'},1,1),/Unsupported/);
 const page=fs.readFileSync('src/app/domain/operations/ShortGC/short-gcentry/short-gcentry.page.ts','utf8');
 const html=fs.readFileSync('src/app/domain/operations/ShortGC/short-gcentry/short-gcentry.page.html','utf8');
 assert(!page.includes("label: 'QR Print'"));assert(!page.includes('setTimeout(() => oGbThis.showQrLabels()'));
 assert(html.includes('(saveAndPrint)="saveAndPrintDwb()"'));assert(page.includes("oAppVariables?.['DWB_STICKER_TEMPLATE']"));
 assert(page.includes('offsetXmm: 10, offsetYmm: 8, gapMm: 1'));
 assert(html.includes('Roll orientation'));assert(!html.includes('Horizontal offset (mm)'));assert(!html.includes('Label gap (mm)'));
 console.log('PASS CTS/generic package and LR/Invoice-only copies, enlarged package text, fixed alignment, both orientations and DWB-only routing');
})().catch(e=>{console.error(e);process.exitCode=1;});
