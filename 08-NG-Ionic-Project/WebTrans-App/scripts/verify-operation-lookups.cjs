const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict'),ts=require('typescript');
(async()=>{let checks=0;for(const mod of ['GDM','DRS']){
const stem=mod.toLowerCase()+'entry',base=`src/app/domain/operations/${mod}/${stem}/${stem}.page`,source=fs.readFileSync(base+'.ts','utf8');
const ast=ts.createSourceFile('page.ts',source,ts.ScriptTarget.Latest,true);
const cls=ast.statements.find(n=>ts.isClassDeclaration(n));
const names=['modalSearchCache','lookupSearch','pickLookup','selectSuggestion','clearField','lookupScanCn'];
const members=cls.members.filter(n=>names.includes(n.name?.getText(ast))).map(n=>n.getText(ast)).join('\n');
const js=ts.transpileModule('class Page {'+members+'}\nthis.Page=Page;', {compilerOptions:{target:ts.ScriptTarget.ES2020}}).outputText;
const sandbox={console,setTimeout,clearTimeout,ManageGdmTypeState:{CodeWiseRefText:{1:'REGULAR_GDM'}},ManageGdmGcDataActions:{getExistingGdmGcRowIds:()=> 'existing'},ManageDrsGcDataActions:{getExistingDrsGcRowIds:()=> 'existing'},ManageControllingBranchFilter:{getReportingBranchRowIds:()=> 'branches'}};
vm.createContext(sandbox);vm.runInContext(js,sandbox);const page=new sandbox.Page();sandbox.oGbThis=page;
const head={ToBranch:{Code:'5'},GdmType:{Code:1}},entity={gdmHead:head,drsHead:head};page.oGdmDataEntity=page.oDRSDataEntity=entity;page.oLogisticSessionData={LoginBranch:{Code:7}};
page.oGdmDetailEmptyRecord={};let request;page.oRestApiService={getPostApiResponse:(component,context,data,blocking,cb)=>{request=JSON.parse(data.SearchSpec);cb({DataOutPackets:{Get_SearchDataList:JSON.stringify({SearchDataResult:{resultDataRows:[{Code:'9',Text:'Vehicle',VehicleVendor_Code:'10',VehicleVendor_Text:'Vendor',VehicleType_Code:'11',VehicleType_Text:'Truck',VehicleNature_Code:'12',VehicleNature_Text:'Owned'}]}})}});}};
const vehicle=page.lookupSearch('VehicleRtoNo');assert.equal(vehicle,page.lookupSearch('VehicleRtoNo'));const rows=await vehicle('ABC');assert.equal(rows.length,1);assert.equal(request.ConfigId,'SelectGdmVehicle');assert.equal(request.UserSearchText,'%abc%');checks++;
let marked=0,persisted=0;page.oRafaiOrmWrapper={markDataRecordAsUpdated:()=>marked++};page.scan={persist:()=>persisted++};page.pickLookup(rows[0],'VehicleRtoNo');assert.equal(head.VehicleVendor.Code,'10');assert.equal(head.VehicleRtoNo.Code,'9');assert.equal(marked,1);assert.equal(persisted,1);checks++;
await page.lookupSearch(mod==='GDM'?'LrForGdm':'LRId')('CN1');assert.equal(request.CustomSearchParms.sLoginBranchRowId,7);assert.equal(request.ExcludeRowIds,'existing');checks++;
if(mod==='GDM'){await page.lookupSearch('LrForGdm')('Vehicle');const manual=JSON.stringify(request);const row=await page.lookupScanCn('Vehicle');assert.equal(row.DispatchedLr.Code,'9');assert.equal(JSON.stringify(request),manual);assert.equal(await page.lookupScanCn('Unknown'),null);checks++;}
page.oRestApiService.getPostApiResponse=(a,b,c,d,cb)=>cb({Result:-10,ErrorMsg:'Rejected'});await assert.rejects(page.lookupSearch('VehicleVendor')('ABC'),/Rejected/);checks++;
const html=fs.readFileSync(base+'.html','utf8');assert.ok(html.includes('app-lookup-field'));assert.ok(html.includes('app-entry-action-bar'));assert.ok(!html.includes('onInputChange'));assert.ok(!html.includes('sticky-buttons'));checks++;
}console.log(`PASS: ${checks} lookup/filter/selection/footer checks across GDM and DRS`);})().catch(e=>{console.error(e);process.exitCode=1});
