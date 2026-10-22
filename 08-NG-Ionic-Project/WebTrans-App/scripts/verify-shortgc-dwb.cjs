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
  for(const bytes of [await printer.buildDwbStickerTspl(data,2,2),await printer.buildDwbCoverTspl({...data,copyLabel:'LR Copy'})]){
   const text=new TextDecoder().decode(bytes);
   assert.equal((text.match(/^BARCODE /gm)||[]).length,1);
   assert.equal((text.match(/^PRINT /gm)||[]).length,1);
   assert(text.includes(`DIRECTION ${direction},0`));assert(text.includes('CLS'));assert(text.includes('SHIFT 0'));
   assert(!text.includes('QRCODE'));
   if(templateId.startsWith('CTS_'))assert(!/^BOX |CTS EXPRESS/gm.test(text));
  }
 }
 const shifted=new TextDecoder().decode(await printer.buildDwbStickerTspl({dwbNo:'1',barcodeUrl:'1',origin:'PUNE',destination:'DELHI',offsetXmm:1,offsetYmm:2,gapMm:2},1,2));
 assert(shifted.includes('TEXT 238,250'));assert(shifted.includes('GAP 2 mm,0 mm'));
 await assert.rejects(()=>printer.buildDwbStickerTspl({templateId:'WRONG'},1,1),/Unsupported/);
 const page=fs.readFileSync('src/app/domain/operations/ShortGC/short-gcentry/short-gcentry.page.ts','utf8');
 const html=fs.readFileSync('src/app/domain/operations/ShortGC/short-gcentry/short-gcentry.page.html','utf8');
 assert(!page.includes("label: 'QR Print'"));assert(!page.includes('setTimeout(() => oGbThis.showQrLabels()'));
 assert(html.includes('(saveAndPrint)="saveAndPrintDwb()"'));assert(page.includes("oAppVariables?.['DWB_STICKER_TEMPLATE']"));
 console.log('PASS CTS/generic package and cover formats, both orientations, one barcode per label, offsets/gap, invalid template rejection and DWB-only entry/list routing');
})().catch(e=>{console.error(e);process.exitCode=1;});
