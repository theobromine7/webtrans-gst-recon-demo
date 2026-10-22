using System.Reflection;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataServices.Transactions.Gdm;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;

int passed = 0;
void Check(bool ok, string message) { if (!ok) throw new Exception(message); }
void Test(string name, Action action) { action(); passed++; Console.WriteLine("PASS " + name); }
void Map(GdmEntity entity) {
    try { typeof(GdmDataAccess).GetMethod("MapGdmScanCounts", BindingFlags.NonPublic | BindingFlags.Static)!.Invoke(null, new object[] {entity}); }
    catch (TargetInvocationException ex) { throw ex.InnerException!; }
}
void Reject(GdmEntity e) { try { Map(e); } catch (InvalidOperationException) { return; } throw new Exception("Invalid input accepted"); }
GdmEntity Entity(int scanned, DBActionState action, params double[] quantities) {
    var head = new GdmHead { RowId=10, ScannedTotalQty=999 }; head.DataState.DBAction=action;
    var screen = new GdmScreenDetail { LrQuantity=quantities.Sum(), ScannedQty=scanned }; screen.DispatchedLr.Code="100"; screen.DataState.DBAction=action;
    var items=quantities.Select((q,i)=> { var r=new GdmDetail {RowId=20+i, ParentRowId=10, LrHeadRowId=100, LrDetailsRowId=30+i, LrItemQty=q};r.DataState.DBAction=action;return r;}).ToList();
    return new GdmEntity {gdmHead=head, gdmScreenDetail=new() {screen},gdmDetail=items};
}
foreach (int count in new[] {0,1,2,3}) Test("new entry " + count + "/3",()=> {var e=Entity(count,DBActionState.Create,3);Map(e);Check(e.gdmHead.ScannedTotalQty==count && e.gdmDetail[0].ScannedQty==count,"Counts lost");Check(e.gdmDetail[0].DataState.DBAction==DBActionState.Create,"Create lost");});
foreach (int count in new[] {0,1,2,3}) Test("edit entry " + count + "/3",()=> {var e=Entity(count,(DBActionState)1,3);Map(e);Check(e.gdmDetail[0].ScannedQty==count && e.gdmDetail[0].DataState.DBAction==DBActionState.Update,"Update lost");Check(e.gdmHead.ScannedTotalQty==count && e.gdmHead.DataState.DBAction==DBActionState.Update,"Header update lost");});
Test("multi-item CN distributes 3 across 2+3",()=>{var e=Entity(3,(DBActionState)1,2,3);Map(e);Check(e.gdmDetail[0].ScannedQty==2 && e.gdmDetail[1].ScannedQty==1,"Allocation wrong");});
Test("repeat save idempotent",()=>{var e=Entity(2,(DBActionState)1,1,2);Map(e);Map(e);Check(e.gdmHead.ScannedTotalQty==2 && e.gdmDetail.Sum(x=>x.ScannedQty)==2,"Double counted");});
Test("deleted CN contributes zero and preserves delete",()=>{var e=Entity(3,(DBActionState)1,3);e.gdmScreenDetail[0].DataState.DBAction=DBActionState.Delete;e.gdmDetail[0].DataState.DBAction=DBActionState.Delete;Map(e);Check(e.gdmHead.ScannedTotalQty==0 && e.gdmDetail[0].DataState.DBAction==DBActionState.Delete,"Delete damaged");});
Test("mixed new and existing CN",()=>{var e=Entity(1,(DBActionState)1,3);var n=Entity(2,DBActionState.Create,4);n.gdmScreenDetail[0].DispatchedLr.Code="200";n.gdmDetail[0].LrHeadRowId=200;e.gdmScreenDetail.Add(n.gdmScreenDetail[0]);e.gdmDetail.Add(n.gdmDetail[0]);Map(e);Check(e.gdmHead.ScannedTotalQty==3 && e.gdmDetail[1].DataState.DBAction==DBActionState.Create,"Mixed save wrong");});
Test("negative scan",()=>Reject(Entity(-1,DBActionState.Create,3)));
Test("over capacity",()=>Reject(Entity(4,DBActionState.Create,3)));
Test("fractional quantity",()=>Reject(Entity(1,DBActionState.Create,3.5)));
Test("NaN quantity",()=>Reject(Entity(1,DBActionState.Create,double.NaN)));
Test("infinite quantity",()=>Reject(Entity(1,DBActionState.Create,double.PositiveInfinity)));
Test("negative quantity",()=>Reject(Entity(0,DBActionState.Create,-3)));
Test("invalid CN identity",()=>{var e=Entity(1,DBActionState.Create,3);e.gdmScreenDetail[0].DispatchedLr.Code="bad";Reject(e);});
Test("duplicate CN",()=>{var e=Entity(1,DBActionState.Create,3);e.gdmScreenDetail.Add(e.gdmScreenDetail[0]);Reject(e);});
Test("changed capacity",()=>{var e=Entity(1,DBActionState.Create,3);e.gdmScreenDetail[0].LrQuantity=4;Reject(e);});
Test("unmatched physical detail",()=>{var e=Entity(1,DBActionState.Create,3);e.gdmDetail.Add(new GdmDetail {LrHeadRowId=999,LrItemQty=1});Reject(e);});
Test("missing physical detail",()=>{var e=Entity(1,DBActionState.Create,3);e.gdmDetail.Clear();Reject(e);});
Test("missing graph",()=>Reject(new GdmEntity()));
Test("actual ORM edit SQL includes detail scanned count",()=>{
    var e=Entity(2,(DBActionState)1,3);Map(e);
    var sql=RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(GdmDetail)),e.gdmDetail.Cast<object>().ToArray(),typeof(GdmDetail).GetProperties(),10);
    Check(sql.UpdateSql.Contains("Scanned_QTY",StringComparison.OrdinalIgnoreCase),"ORM did not map scan column");
    Check(sql.UpdateSql.Contains("2"),"Count absent");
});
Console.WriteLine($"PASS: {passed} backend scenarios; no database writes");
if (args.Contains("--read-db")) {
    var apiBin=@"C:\Users\admin\Desktop\Migration App\04-DevProjects\04-DevProjects\LogisticsUI\bin\Debug\net6.0";
    System.Runtime.Loader.AssemblyLoadContext.Default.Resolving += (context,name) => {
        var file=System.IO.Path.Combine(apiBin,"runtimes","win","lib","net6.0",name.Name+".dll");
        if (!System.IO.File.Exists(file)) file=System.IO.Path.Combine(apiBin,name.Name+".dll");
        return System.IO.File.Exists(file)?context.LoadFromAssemblyPath(file):null;
    };
    foreach (var file in System.IO.Directory.GetFiles(apiBin,"Microsoft.Data.SqlClient.SNI.dll",System.IO.SearchOption.AllDirectories).Where(p=>p.Contains("win-x64")))
        System.IO.File.Copy(file,System.IO.Path.Combine(AppContext.BaseDirectory,"Microsoft.Data.SqlClient.SNI.dll"),true);
    var config=System.IO.File.ReadAllText(@"C:\Users\admin\Desktop\Migration App\04-DevProjects\04-DevProjects\LogisticsUI\appsettings.json");
    var match=System.Text.RegularExpressions.Regex.Match(config,"(?m)^\\s*\"Webtrans_Main_MSSQL_Conn\"\\s*:\\s*\"([^\"]+)\"");
    if (!match.Success) throw new Exception("Active database configuration not found");
    RafaiWFOrm.RafaiWFOrm.Configuration.RafaiWFOrmConfig.Main_MSSQL_Conn=match.Groups[1].Value;
    var rows=(List<GdmDetail>)typeof(GdmDataAccess).GetMethod("ReadGdmScanDetails",BindingFlags.NonPublic|BindingFlags.Static)!.Invoke(null,new object[] {500017072})!;
    Check(rows.Count==1 && rows[0].RowId==500182343 && rows[0].LrHeadRowId==806087516,"Read identity mismatch");
    Console.WriteLine($"PASS read-only physical detail: {rows[0].RowId}, quantity {rows[0].LrItemQty}, scanned {rows[0].ScannedQty}");
    var e=Entity(1,(DBActionState)1,3);e.gdmHead.RowId=500017072;e.gdmScreenDetail[0].DispatchedLr.Code="806087516";e.gdmDetail=rows;
    Map(e);
    var sql=RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(GdmDetail)),rows.Cast<object>().ToArray(),typeof(GdmDetail).GetProperties(),500017072);
    Check(sql.UpdateSql.Contains("Scanned_QTY",StringComparison.OrdinalIgnoreCase) && sql.UpdateSql.Contains("500182343"),"Real detail update SQL missing");
    Console.WriteLine("PASS real saved detail maps to Update with ScannedQty=1; generated SQL only, not executed");
    var saved=(GdmEntity)typeof(GdmDataAccess).GetMethod("getGdmEntityGraph",BindingFlags.NonPublic|BindingFlags.Static)!.Invoke(null,new object[] {500017072})!;
    Check(saved.gdmHead.RowId==500017072 && saved.gdmHead.ScannedTotalQty==1 && saved.gdmDetail.Count==1 && saved.gdmScreenDetail.Count==1,"Saved graph incomplete");
    Check(saved.gdmScreenDetail[0].ScannedQty==saved.gdmDetail.Sum(d=>d.ScannedQty),"Screen count not hydrated from physical details");
    Console.WriteLine("PASS read-only full saved graph: actual header count, physical detail identities, grouped CN scan count");
}
