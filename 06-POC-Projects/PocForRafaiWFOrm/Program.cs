using System.ComponentModel.DataAnnotations.Schema;
using RafaiWFOrm.RafaiWFOrm.Design;
using System.Collections;
using System.Data;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;
using RafaiWFOrm;
using Newtonsoft.Json;
using PocForRafaiWFOrm;
using System.Net.NetworkInformation;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        string? sMainConn = System.Environment.GetEnvironmentVariable("WEBTRANS_MAIN_MSSQL_CONN");
        if (string.IsNullOrWhiteSpace(sMainConn))
        {
            Console.WriteLine("Set WEBTRANS_MAIN_MSSQL_CONN before running this POC.");
            return;
        }

        RafaiWFOrmConfig.Main_MSSQL_Conn = sMainConn;
        Console.WriteLine("Check JWF Log and DB conn" + RafaiWFOrmConfig.Main_MSSQL_Conn);

        try
        {
            LrEntity? oLrEntity = null;
            string sFinYear = "2022-2023";

            Console.WriteLine(String.Format("Required year value is '{0}'", sFinYear.Substring(sFinYear.Length - 2)));


            /* POC / Testing example 1 read branch object into poco by row id */
            //testRafaiWFOrmRead(268436356);

            /* POC / Testing example 2 Insert 6 tbl_app_list rows */
            /*
            for (int i = 0; i < 5; i++) {
                testRafaiWFOrmSave(i);
            }
            */

            /* POC / Testing example 3 save LR entity in various combinations (in progress) */
            //oLrEntity = getLrEntityGraph(268441518);
            //testRafaiWFOrmSaveEntity(oLrEntity);
        }
        catch (Exception oException)
        {
            Console.WriteLine(oException.Message + "\n" + oException.StackTrace);
        }
    }

    /* Testing of Rafai ORM CRUD R = Read SQL data and cast to POCO */
    private static Branch testRafaiWFOrmRead(int nEntityRowId)
    {
        List<object> aDataObjects = new List<object>();
        string? sBranch = "";
        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        {
            using (SqlCommand oSqlCmd = new SqlCommand("lg_sp_brn_getEntityGraph", oSqlConn))
            {
                SqlDataReader oSqlReader = null!;
                oSqlCmd.CommandType = CommandType.StoredProcedure;
                oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                oSqlConn.Open();

                oSqlReader = oSqlCmd.ExecuteReader();
                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Branch), typeof(Branch).GetProperties(), oSqlReader);
            }
        }
        Branch oBranch = (Branch)aDataObjects[0];
        sBranch = JsonConvert.SerializeObject(oBranch);
        Branch? oBranchClone = JsonConvert.DeserializeObject<Branch>(sBranch);
        Console.WriteLine(JsonConvert.SerializeObject(oBranchClone));
        Console.WriteLine("enum value of 'DBActionState.Delete' casted as 'int' is " + ((int)DBActionState.Delete).ToString());
        
        return oBranch;
    }

    private static void testRafaiWFOrmSave(int nSaveCtr)
    {
        Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
        string sSaveSql = ""; string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE;
        object[] aTableObjects = { };

        AppList oAppList = new AppList();

        oAppList.DataState = new DataState() { DBAction = DBActionState.Create, Filtered = false, Valid = true };
        oAppList.RowId = 268437663;
        oAppList.Name = String.Format("RowId_BySeqTest_{0}", nSaveCtr);
        oAppList.ListReference = String.Format("ROWID_BYSEQTEST_{0}", nSaveCtr);
        oAppList.CreateDate = DateTime.Now;
        oAppList.UpdatedDate = DateTime.Now;

        aTableObjects = new List<AppList>() { oAppList }.ToArray();
        oSaveSqls.Add("AppList", 
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(AppList)),
                    aTableObjects,
                    typeof(AppList).GetProperties(), -1)
                );
        sSaveSql = sSaveSql + oSaveSqls["AppList"].InsertSql;
        sSaveSql = sSaveSql + oSaveSqls["AppList"].DeleteSql;
        sSaveSql = sSaveSql + oSaveSqls["AppList"].UpdateSql;

        sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
        sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", "select max(row_id) from tbl_app_list as RowId;");
        sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

        Console.WriteLine("Generated SQL is \n{0}\nNo of records saved = {1}", sSaveBlock, RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock));
    }

    private static LrEntity getLrEntityGraph(int nEntityRowId)
    {
        string sEntityJson = "";
        var oLrEntity = new LrEntity();
        List<object> aDataObjects = new List<object>();
        SqlDataReader oSqlReader = null!;

        try
        {
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lg_sp_lr_getEntityGraph", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);

                    if (aDataObjects.Count > 0)
                    {
                        oLrEntity.lrHead = (LrHead)aDataObjects[0];

                        // Read 2nd result i.e. LrDetails
                        oSqlReader.NextResult();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                        oLrEntity.lrDetails = aDataObjects.Cast<LrDetail>().ToList();

                        // Read 3nd result i.e. LrCharges
                        oSqlReader.NextResult();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                        oLrEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                    }
                    sEntityJson = JsonConvert.SerializeObject(oLrEntity);
                    Console.WriteLine("getLrEntityGraph 01 \n" + sEntityJson);
                }
            }
        }
        catch (Exception oException)
        {
            Console.WriteLine("getLrEntityGraph 99 " + String.Format("{0}\n{1}", oException.Message, oException.StackTrace));
        }
        return oLrEntity;
    }

    private static void testRafaiWFOrmSaveEntity(LrEntity oLrEntity)
    {
        Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
        string sSaveSql = ""; string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE;
        object[] aTableObjects = { };

        LrHead? oLrHead = oLrEntity.lrHead!;

        oLrHead.DataState = new DataState() { DBAction = DBActionState.Update, Filtered = false, Valid = true };
        oLrHead.Directory = String.Format("Value of Directory {0}", DateTime.Now);

        aTableObjects = new List<LrHead>() { oLrHead }.ToArray();
        oSaveSqls.Add("LrHead",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(LrHead)),
                    aTableObjects,
                    typeof(LrHead).GetProperties(), -1)
                );
        
        oLrEntity.lrDetails[0].Distance = 50.00;
        oLrEntity.lrDetails[0].InvoiceNo = "INV No 100";
        oLrEntity.lrDetails[0].DataState.DBAction = DBActionState.Update;

        aTableObjects = oLrEntity.lrDetails.ToArray();
        oSaveSqls.Add("LrDetails",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(LrDetail)),
                    aTableObjects,
                    typeof(LrDetail).GetProperties(), -1)
                );

        sSaveSql = sSaveSql + oSaveSqls["LrHead"].DeleteSql;
        sSaveSql = sSaveSql + oSaveSqls["LrHead"].InsertSql;
        sSaveSql = sSaveSql + oSaveSqls["LrHead"].UpdateSql;

        sSaveSql = sSaveSql + oSaveSqls["LrDetails"].DeleteSql;
        sSaveSql = sSaveSql + oSaveSqls["LrDetails"].InsertSql;
        sSaveSql = sSaveSql + oSaveSqls["LrDetails"].UpdateSql;

        sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
        sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", "select 1 as Result;");
        sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

        Console.WriteLine("Generated SQL is \n{0}\nNo of records saved = {1}", sSaveBlock, RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock));
    }
}
