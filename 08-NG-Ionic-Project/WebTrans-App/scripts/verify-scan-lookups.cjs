/* Execute the actual page lookup methods without UI or database writes. */
const fs=require('fs'),vm=require('vm'),assert=require('assert/strict'),ts=require('typescript');
const helper=fs.readFileSync('src/framework/scannerServices/scan-lookup.ts','utf8');
function page(file,methods,extras={}){
 const source=ts.createSourceFile(file,fs.readFileSync(file,'utf8'),ts.ScriptTarget.Latest,true);
 const klass=source.statements.find(node=>ts.isClassDeclaration(node));
 const body=klass.members.filter(node=>ts.isMethodDeclaration(node)&&methods.includes(node.name.getText(source))).map(node=>node.getText(source)).join('\n');
 const code=ts.transpileModule(helper+'\nclass TestPage{'+body+'}\nmodule.exports.TestPage=TestPage;',{compilerOptions:{target:ts.ScriptTarget.ES2020,module:ts.ModuleKind.CommonJS}}).outputText;
 const module={exports:{}};let id=0;
 vm.runInNewContext(code,{module,exports:module.exports,UtilityService:{getRandomRowId:()=>--id},sGbComponentId:'test-page',sGbEntityRowId:'-1',setTimeout,clearTimeout,...extras});
 return new module.exports.TestPage();
}
const root='src/app/domain/operations/';
(async()=>{
 const controls=[{id:'GDMNo',disabled:false},{id:'Other',disabled:false}];const labels=[{id:'GDMNo',htmlFor:'GDMNo',style:{}}];
 const combos=page('src/framework/dialogs/combo-dialog.service.ts',['enableOrDisableComboInputs'],{document:{querySelectorAll:selector=>selector==='label'?labels:controls}});
 combos.enableOrDisableComboInputs('GDMNo',false);assert.equal(controls[0].disabled,true);assert.equal(controls[1].disabled,false);assert.equal(labels[0].style.opacity,'0.5');
 combos.enableOrDisableComboInputs('GDMNo',true);assert.equal(controls[0].disabled,false);assert.equal(labels[0].style.opacity,'1');
 console.log('PASS LAR native combo state changes without a jQuery runtime');
 const p=page(root+'Settlement/settlemententry/settlemententry.page.ts',['lookupSearch']);
 p.oLogisticSessionData={LoginBranch:{Code:'12'}};p.oSettlementDataEntity={SettlementHead:{Customer:{Code:'15'}}};
 const calls=[];
 p.oRestApiService={getPostApiResponse:(component,context,packets,loading,callback)=>{calls.push(JSON.parse(packets.SearchSpec));callback({Result:1,DataOutPackets:{Get_SearchDataList:JSON.stringify({SearchDataResult:{resultDataRows:[{Code:'1',Text:'260'}]}})}});}};
 for(const field of ['DRS','Bank','Party','LRId'])await p.lookupSearch(field)('260');
 assert.deepEqual(Object.keys(calls[0].CustomSearchParms).sort(),['sDrsId','sLoginBranchRowId']);
 assert.deepEqual(Object.keys(calls[1].CustomSearchParms),['sLoginBranchRowId']);
 assert.deepEqual(Object.keys(calls[2].CustomSearchParms),['sLoginBranchRowId']);
 assert.deepEqual(Object.keys(calls[3].CustomSearchParms).sort(),['sCustRowId','sLoginBranchRowId']);
 console.log('PASS Settlement DRS, bank, party and LR dropdowns send their specific parameter contracts');
 const d=page(root+'DeliveryEntry/deliveryentry/deliveryentry.page.ts',['lookupPackageCn'],{deliveryQuantity:r=>Number(r.LrTotalQuantity||0)});
 d.oDetailEmptyRecord={DataState:{DBAction:2},oldAttachment:'must not copy'};d.sDetailEmptyRecord=JSON.stringify({DataState:{DBAction:0}});d.oAppDataLists={LR_OPS_STATUS:[{Code:'9',Text:'Delivered'}]};
 d.oRestApiService={getPostApiResponse:(component,context,packets,loading,callback)=>{assert.equal(JSON.parse(packets.SearchSpec).ConfigId,'SelectLRNoPodEntry');callback({Result:1,DataOutPackets:{Get_SearchDataList:JSON.stringify({SearchDataResult:{resultDataRows:[{Code:'25',Text:'CN1',LrTotalQuantity:3}]}})}});}};
 const detail=await d.lookupPackageCn('CN1');assert.equal(detail.PODlrTolrHead.Code,'25');assert.equal(detail.LrQuantity,3);assert.equal(detail.ScannedQty,undefined);assert.equal(detail.PODStatus.Code,'9');
 assert.equal(detail.DataState.DBAction,0);assert.equal(detail.oldAttachment,undefined);assert.equal(d.oDetailEmptyRecord.DataState.DBAction,2);
 console.log('PASS Delivery scan lookup builds the eligible POD detail with authoritative quantity and existing status default');

 const drs=page(root+'DRS/drsentry/drsentry.page.ts',['lookupPackageCn']);
 drs.oLogisticSessionData={LoginBranch:{Code:'12'}};drs.oDRSDataEntity={drsHead:{EntryDate:'2026-10-07',DRSStatus:{Code:'9'}}};drs.oDRSDetailEmptyRecord={DataState:{DBAction:0},DocumentStatus:{},LrPaymentType:{}};drs.oDRSDetailSaleChargeEmptyRecord={};
 drs.oRestApiService={getPostApiResponse:(component,context,packets,loading,callback)=>{assert.equal(context,'getExtendedInfoForScannedGcs');const parms=JSON.parse(packets.getExtendedInfoForScannedGcs);assert.equal(parms.sScannedGcNos,'CN1');assert.equal(parms.sLoginBranchRowId,'12');callback({Result:1,DataOutPackets:{Data:JSON.stringify([{Text:'CN1',Code:'10',LrTotalQuantity:3}])}});}};
 const drsRow=await drs.lookupPackageCn('CN1');assert.equal(drsRow.LrText,'CN1');assert.equal(drsRow.LrQuantity,3);assert.equal(drsRow.DataState.DBAction,0);
 console.log('PASS DRS direct scan uses its existing eligible barcode endpoint and builds a clean detail');
 // Assign the page through ngOnInit's global setup in this isolated context.
 const larInit=page(root+'LAR/larentrypage/larentrypage.page.ts',['ngOnInit','GetGDMData'],{oGbThis:null,sGbGDMId:'',sGbLegacySessionId:'',sGbEntityRowId:'-1'});
 larInit.oLocalStorageService={getSessionData:()=>({LegacySessionId:'session'})};larInit.oActivatedRoute={queryParams:{subscribe:fn=>{fn({EntityRowId:-1,GDM:'2600500247'});return {unsubscribe(){}};}}};
 let headerLoads=0;larInit.getLarEntryPageData=()=>headerLoads++;larInit.ngOnInit();assert.equal(headerLoads,1);
 larInit.gdmLoadSequence=0;larInit.oLARDataEntity={larhead:{Lar_gdm2gdm:{Code:'55'}},lardetails:[]};let loaded=0,persistedRace=0;
 larInit.scan={loaded:()=>loaded++,persist:()=>persistedRace++};larInit.alertController={create:async()=>({present:async()=>{}})};
 const pending=[];larInit.oRestApiService={getPostApiResponse:(...args)=>pending.push(args[4])};
 larInit.GetGDMData(55);larInit.oLARDataEntity.larhead.Lar_gdm2gdm.Code='56';larInit.GetGDMData(56);
 pending[0]({Result:1,DataOutPackets:{GDMData:'[]'}});assert.equal(loaded,0);
 pending[1]({Result:1,DataOutPackets:{GDMData:'[]'}});assert.equal(loaded,1);assert.equal(persistedRace,1);
 console.log('PASS LAR accepts Park route alias and ignores stale GDM responses while persisting the current load');
 const l=page(root+'LAR/larentrypage/larentrypage.page.ts',['lookupPackageCn']);l.oLARDataEntity={larhead:{Lar_gdm2gdm:{Code:'-1'}}};
 await assert.rejects(()=>l.lookupPackageCn('CN1'),/Select a GDM/);
 console.log('PASS LAR requires its GDM context before querying LR items');
 l.oLARDataEntity.larhead.Lar_gdm2gdm={Code:'55',Text:'GDM1'};
 l.packageDetailTemplate={DataState:{DBAction:0},Item:{},PackageType:{},lar_item_status2app_elm:{},lar_details_del_type2app_elm:{}};
 l.oLARDetailEmptyRecord={DataState:{DBAction:2},oldAttachment:'must not copy'};
 l.oDropdownCaseList=[{RefText:'Open',Code:'7',Text:'Open'}];l.oAppDataLists={DELIVERY_TYPE:[{RefText:'GODOWN_DELIVERY',Code:'8',Text:'Godown'}]};
 l.oRestApiService={getPostApiResponse:(component,context,packets,loading,callback)=>{assert.equal(context,'GetGDMData');assert.equal(packets.GDMID,'55');callback({Result:1,DataOutPackets:{GDMData:JSON.stringify([2,1].map((quantity,index)=>({lr_id:'CN1',item_qty:quantity,GDMDt_rowId:index+1,PackageType:{Code:'1',Text:'Box'},Item:{Code:'2',Text:'Item'},is_pod_upload:0})))}});}};
 const items=await l.lookupPackageCn('CN1');assert.equal(items.length,2);assert.equal(items[0].good_qty_rec,2);assert.equal(items[1].good_qty_rec,1);for(const item of items){assert.equal(item.DataState.DBAction,0);assert.equal(item.ScannedQty,0);assert.equal(item.oldAttachment,undefined);}
 console.log('PASS LAR creates clean physical item rows from the selected GDM while a different detail is being edited');
 const s=page(root+'Settlement/settlemententry/settlemententry.page.ts',['lookupPackageCn']);s.oSettlementDataEntity={SettlementHead:{Temposheet:{Code:'-1'}}};s.oSelectedSettlementType='Temposheet';
 await assert.rejects(()=>s.lookupPackageCn('CN1'),/Select a DRS/);
 console.log('PASS Settlement requires its DRS context before querying LR details');
 const app={oAppDataLists:{SETTLEMENT_STATUS:[{Code:'20',RefText:'RETURN_T',Text:'Return'}],BILL_RECEIPT_TYPES:[{Code:'21',RefText:'CASH',Text:'Cash'}]},oDropdownBankList:[{Code:'-1',Text:'No bank'}],oSettlementDataEntity:{reasondata:[{Code:'-1',Text:'No deduction'}],returnreasondata:[{Code:'-1',Text:'No return reason'}]}};
 const ops=page(root+'Settlement/settlemententry/settlemententry.page.ts',['selectDetailOption','OpsChange'],{oGbThis:app});let marked=0,persisted=0;ops.oRafaiOrmWrapper={markDataRecordAsUpdated:()=>marked++};ops.scan={persist:()=>persisted++};
 const settlement={ops_status2app_elm:{},ModeOfPayment:{},Bank:{},DeductionReason:{},ReturnReason:{},TotalAmount:100,TDS:5,Deduction:2,ScannedQty:1};
 ops.selectDetailOption(settlement,'ops_status2app_elm',app.oAppDataLists.SETTLEMENT_STATUS[0]);assert.equal(settlement.ModeOfPayment.Code,'21');assert.equal(settlement.Bank.Code,'-1');assert.equal(settlement.Total_Received_Amount,100);assert.equal(settlement.ScannedQty,1);assert.equal(marked,1);assert.equal(persisted,1);
 console.log('PASS Settlement status modal preserves return/payment reset behavior without requiring a native DOM event');
})().catch(error=>{console.error(error);process.exitCode=1;});
