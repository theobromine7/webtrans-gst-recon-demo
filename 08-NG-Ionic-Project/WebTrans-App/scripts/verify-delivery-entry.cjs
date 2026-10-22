// Execute the actual Delivery handlers with mocked API responses; no DB writes.
const fs=require('fs'),ts=require('typescript'),vm=require('vm'),assert=require('assert/strict');
const file='src/app/domain/operations/DeliveryEntry/deliveryentry/deliveryentry.page.ts';
const source=fs.readFileSync(file,'utf8');
const ast=ts.createSourceFile(file,source,ts.ScriptTarget.Latest,true);
const klass=ast.statements.find(ts.isClassDeclaration);
const methods=['serializeDeliveryForSave','isUsableBusinessDate','deliveryBusy','deliveryEditable','lookupPackageCn','onLrQrScanned','onSubmitForm','resetNewDeliveryEntry','onClickGoToNewEntry'];
const body=klass.members.filter(n=>(ts.isMethodDeclaration(n)||ts.isGetAccessorDeclaration(n))&&methods.includes(n.name.getText(ast))).map(n=>n.getText(ast)).join('\n');
const helpers=fs.readFileSync('src/framework/scannerServices/scan-lookup.ts','utf8')+'\n'+fs.readFileSync('src/framework/scannerServices/package-scan.ts','utf8');
function page(){
 const sandbox={module:{exports:{}},exports:{},setTimeout,clearTimeout,sGbComponentId:'LGT_POD_ENTRY',sGbEntityRowId:'-1',sGbLegacySessionId:'session',oGbThis:null,UtilityService:{getRandomRowId:()=>-99},deliveryQuantity:r=>Number(r.LrTotalQuantity||0)};
 const code=ts.transpileModule(helpers+'\nclass Page{'+body+'}\nmodule.exports.Page=Page;',{compilerOptions:{target:ts.ScriptTarget.ES2020,module:ts.ModuleKind.CommonJS}}).outputText;
 vm.runInNewContext(code,sandbox);const p=new sandbox.module.exports.Page();sandbox.oGbThis=p;
 Object.assign(p,{pageReady:true,isSubmitting:false,addingQrLr:false,scannerBusy:false,oDataEntity:{PodEntryHead:{RowId:-1,DataState:{DBAction:0}},PodEntryDetail:[]},oDetailEmptyRecord:{DelDate:'2026-10-12T10:00'},sDetailEmptyRecord:JSON.stringify({DataState:{DBAction:0}}),oAppDataLists:{LR_OPS_STATUS:[{Code:'9',Text:'Delivered'}]},selectedLrRowIds:'',selectedFiles:[],RefreshSelectedLrRowIds(){},ManagePreSaveValidation:()=>'',oRafaiOrmWrapper:{isDataRecordMarkedAsCreate:r=>r.DataState.DBAction===0}});
 p.messages=[];p.alertController={create:async options=>{p.messages.push(options);return {present:async()=>{}};}};
 p.loads=0;p.getEntryPageData=()=>{p.loads++;};p.oRouter={navigate:async()=>true};
 return p;
}
(async()=>{
 const comboSource=fs.readFileSync('src/framework/dialogs/combo-dialog.service.ts','utf8');
 const comboAst=ts.createSourceFile('combo.ts',comboSource,ts.ScriptTarget.Latest,true);
 const comboClass=comboAst.statements.find(ts.isClassDeclaration);
 const comboMethods=comboClass.members.filter(n=>ts.isMethodDeclaration(n)&&['setComboText','autoPopulateComboTexts','clearComboTexts'].includes(n.name.getText(comboAst))).map(n=>n.getText(comboAst)).join('\n');
 const input={value:''};const comboSandbox={module:{exports:{}},document:{getElementById:()=>input}};
 vm.runInNewContext(ts.transpileModule('class Combo{'+comboMethods+'}\nmodule.exports=new Combo();',{compilerOptions:{target:ts.ScriptTarget.ES2020}}).outputText,comboSandbox);
 comboSandbox.module.exports.autoPopulateComboTexts({LR:{Text:'LR1'}},'LR','lr');assert.equal(input.value,'LR1');
 comboSandbox.module.exports.clearComboTexts('lr');assert.equal(input.value,'');
 console.log('PASS combo populate/reset works without Kendo or jQuery');
 const qr=page();qr.scannerBusy=true;
 qr.scan={unconfirmed:true,ready:false,saving:true}; // Legacy draft state must not affect Delivery.
 let calls=0;
 qr.oRestApiService={getPostApiResponse:(component,context,packets,loading,callback)=>{calls++;const spec=JSON.parse(packets.SearchSpec);assert.equal(spec.ConfigId,'SelectLRNoPodEntry');assert.equal(spec.UserSearchText,'%2600500932%');callback({Result:1,DataOutPackets:{Get_SearchDataList:JSON.stringify({SearchDataResult:{resultDataRows:[{Code:'806087519',Text:'2600500932',LrTotalQuantity:2}]}})}});}};
 await qr.onLrQrScanned('2600500932-1/2');assert.equal(qr.oDataEntity.PodEntryDetail.length,1);assert.equal(qr.oDataEntity.PodEntryDetail[0].PODlrTolrHead.Code,'806087519');assert.equal(qr.oDataEntity.PodEntryDetail[0].PODStatus.Code,'9');assert.equal(qr.oDataEntity.PodEntryDetail[0].DelDate,'2026-10-12T10:00');assert.equal(qr.oDataEntity.PodEntryDetail[0].ScannedQty,undefined);
 await qr.onLrQrScanned('2600500932-2/2');assert.equal(calls,1);assert.match(qr.messages.at(-1).message,/already/);
 await qr.onLrQrScanned('2600500932-0/2');assert.equal(calls,1);
 console.log('PASS CN sticker adds LR while scanner emits busy; stale package draft does not block; duplicates and malformed stickers rejected');
 const dates=page();dates.sDetailEmptyRecord=JSON.stringify({ChequeDate:'0001-01-01T00:00:00'});dates.oDataEntity.PodEntryDetail=[{ChequeDate:null}];assert.equal(JSON.parse(dates.serializeDeliveryForSave()).PodEntryDetail[0].ChequeDate,'0001-01-01T00:00:00');assert.equal(dates.oDataEntity.PodEntryDetail[0].ChequeDate,null);console.log('PASS save uses API date template without changing blank UI');
 const p=page();p.oDataEntity.PodEntryDetail=[{PODlrTolrHead:{Code:'1',Text:'LR1'},PODStatus:{Code:'9',Text:'Delivered'},DataState:{DBAction:0}}];p.scan={canSave:()=>{throw Error('Package guard must not run');}};
 let callback,saves=0;p.oRestApiService={getPostApiResponse:(component,context,packets,loading,cb)=>{assert.equal(context,'saveEntityGraph');assert.equal(JSON.parse(packets.DataEntity).PodEntryDetail.length,1);callback=cb;saves++;}};
 await p.onSubmitForm(null);const yes=p.messages.at(-1).buttons.find(b=>b.text==='Yes');yes.handler();yes.handler();assert.equal(saves,1);
 await callback({Result:1,DataOutPackets:{StatusMsg:'Saved'}});assert.equal(p.isSubmitting,false);assert.equal(p.oDataEntity.PodEntryDetail.length,0);assert.equal(p.selectedLrRowIds,'');assert.equal(p.loads,1);assert.equal(p.entityRowId,'-1');
 assert(p.messages.some(m=>m.header==='Save Status'));assert(!p.messages.some(m=>String(m.message).includes('Finish scanning')));
 console.log('PASS ordinary create save, double-submit guard, success popup and empty new-entry reset without scan confirmations');
 const failure=page();failure.oDataEntity.PodEntryDetail=[{id:1}];failure.oRestApiService={getPostApiResponse:(a,b,c,d,cb)=>callback=cb};await failure.onSubmitForm(null);failure.messages.at(-1).buttons.find(b=>b.text==='Yes').handler();await callback({Result:-1,ErrorMsg:'Server validation'});assert.equal(failure.oDataEntity.PodEntryDetail.length,1);assert.equal(failure.isSubmitting,false);assert.equal(failure.loads,0);
 console.log('PASS API failure preserves entered rows and releases the save lock');
 const transport=page();transport.oDataEntity.PodEntryDetail=[{id:1}];let saveOptions;
 transport.oRestApiService={getPostApiResponse:(a,b,c,d,cb,options)=>saveOptions=options};
 await transport.onSubmitForm(null);transport.messages.at(-1).buttons.find(b=>b.text==='Yes').handler();
 assert.equal(saveOptions.retryCount,0);assert.equal(transport.isSubmitting,true);
 await saveOptions.onError();assert.equal(transport.isSubmitting,false);assert.equal(transport.oDataEntity.PodEntryDetail.length,1);assert.equal(transport.loads,0);
 assert.equal(transport.messages.at(-1).header,'Save response unavailable');
 console.log('PASS HTTP failure releases save lock, retains rows and disables automatic save retries');
 const edit=page();edit.oDataEntity.PodEntryHead={RowId:55,DataState:{DBAction:1}};edit.oDataEntity.PodEntryDetail=[{id:1}];edit.oRestApiService={getPostApiResponse:(a,b,c,d,cb)=>callback=cb};await edit.onSubmitForm(null);edit.messages.at(-1).buttons.find(b=>b.text==='Yes').handler();await callback({Result:1,DataOutPackets:{StatusMsg:'Updated',DataEntity:JSON.stringify({PodEntryHead:{RowId:55},PodEntryDetail:[{id:2}]})}});assert.equal(edit.oDataEntity.PodEntryDetail[0].id,2);assert.equal(edit.loads,0);assert.equal(edit.isSubmitting,false);
 console.log('PASS edit save accepts server graph without requiring scanned counts');
 const fresh=page();fresh.oDataEntity.PodEntryDetail=[{id:1}];fresh.oDetailEmptyRecord={old:'value'};fresh.selectedFiles=[{}];fresh.selectedLrRowIds='1';fresh.resetNewDeliveryEntry();assert.equal(fresh.oDataEntity.PodEntryDetail.length,0);assert.deepEqual(Object.keys(fresh.oDetailEmptyRecord),[]);assert.equal(fresh.selectedFiles.length,0);assert.equal(fresh.selectedLrRowIds,'');assert.equal(fresh.pageReady,false);
 assert(!source.includes('PackageScanController'));assert(!source.includes('this.scan.'));assert(!source.includes('scan.restore()'));
 console.log('PASS explicit New clears form/files/details and Delivery no longer restores package drafts');
})().catch(error=>{console.error(error);process.exitCode=1;});

