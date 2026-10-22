using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using Microsoft.Data.SqlClient;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFCore.ApiLogger;

namespace LogisticsCoreApi.DataServices.Transactions.Poc
{
    public class PocDataAccess
    {
        /* Example 2 - Testing of Rafai ORM CRUD R = Read SQL data and cast to POCO */
        public static string example2RafaiWFOrmRead(int nEntityRowId)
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

            if (aDataObjects.Count > 0) {
                Branch oBranch = (Branch)aDataObjects[0];

                /* POC of to and fro serialize and deserialize using microsoft JSON library */
                sBranch = JsonSerializer.Serialize(oBranch);
                Branch? oBranchClone = JsonSerializer.Deserialize<Branch>(sBranch);
            } else {
                sBranch = String.Format("No branch with Row Id as '{0}' found.", nEntityRowId);
            }
            return sBranch;
        }

        /* Example 3 - Testing of Rafai ORM CRUD C = Create record with row id by sequence */
        public static string example3RafaiWFOrmInsert()
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            string sSaveSql = ""; string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE;
            object[] aTableObjects = { };
            string sTimeStamp = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss.fff tt");
            string sRetValue = "";

            AppList oAppList = new AppList();

            oAppList.DataState = new DataState() { DBAction = DBActionState.Create, Filtered = false, Valid = true };
            oAppList.RowId = 268437663;
            oAppList.Name = String.Format("RowId_BySeqTest_{0}", sTimeStamp);
            oAppList.ListReference = String.Format("ROWID_BYSEQTEST_{0}", sTimeStamp);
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

            sRetValue = String.Format("Generated SQL is \n{0}\nNo of records saved = {1}", sSaveBlock, RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock)); 
            return sRetValue;
        }

        /* Example 4 - Testing of Rafai ORM CRUD all = get LR Entry entity and update it in various combinations */
        public static string example4RafaiWFOrmEntityCrud(int nEntityRowId)
        {
            string sRetValue = "";
            LrEntity1 oLrEntity = getLrEntityGraph(nEntityRowId);
            sRetValue = testRafaiWFOrmSaveEntity(oLrEntity);            
            return sRetValue;
        }

        private static LrEntity1 getLrEntityGraph(int nEntityRowId)
        {
            LrEntity1 oLrEntity = new LrEntity1();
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
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead1), typeof(LrHead1).GetProperties(), oSqlReader);

                        if (aDataObjects.Count > 0)
                        {
                            oLrEntity.lrHead = (LrHead1)aDataObjects[0];

                            // Read 2nd result i.e. LrDetails
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail1), typeof(LrDetail1).GetProperties(), oSqlReader);
                            oLrEntity.lrDetails = aDataObjects.Cast<LrDetail1>().ToList();

                            // Read 3nd result i.e. LrCharges
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge1), typeof(LrCharge1).GetProperties(), oSqlReader);
                            oLrEntity.lrCharges = aDataObjects.Cast<LrCharge1>().ToList();
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                Console.WriteLine("getLrEntityGraph 99 " + String.Format("{0}\n{1}", oException.Message, oException.StackTrace));
            }
            return oLrEntity;
        }

        private static string testRafaiWFOrmSaveEntity(LrEntity1 oLrEntity)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            string sSaveSql = ""; string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE;
            object[] aTableObjects = { };
            string sRetValue = "";

            LrHead1? oLrHead = oLrEntity.lrHead!;

            oLrHead.DataState = new DataState() { DBAction = DBActionState.Update, Filtered = false, Valid = true };
            oLrHead.Directory = String.Format("Value of Directory {0}", DateTime.Now);

            aTableObjects = new List<LrHead1>() { oLrHead }.ToArray();
            oSaveSqls.Add("LrHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LrHead1)),
                        aTableObjects,
                        typeof(LrHead1).GetProperties(), -1)
                    );

            oLrEntity.lrDetails[0].Distance = 50.00;
            oLrEntity.lrDetails[0].InvoiceNo = "INV No 100";
            oLrEntity.lrDetails[0].DataState.DBAction = DBActionState.Update;

            aTableObjects = oLrEntity.lrDetails.ToArray();
            oSaveSqls.Add("LrDetails",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LrDetail1)),
                        aTableObjects,
                        typeof(LrDetail1).GetProperties(), -1)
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

            sRetValue = String.Format("Generated SQL is \n{0}\nNo of records saved = {1}", sSaveBlock, RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock));
            return sRetValue;
        }

        public static GdmEntity getGdmEntityGraph(int nEntityRowId)
        {
            GdmEntity oGdmEntity = new GdmEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", String.Format("{0}", nEntityRowId));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGdmEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmHead), typeof(GdmHead).GetProperties(), oSqlReader);

                        if (aDataObjects.Count > 0)
                        {
                            oGdmEntity.gdmHead = (GdmHead)aDataObjects[0];

                            // Read 2nd result i.e. gdmDetails
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmScreenDetail), typeof(GdmScreenDetail).GetProperties(), oSqlReader);
                            //oGdmEntity.gdmScreenDetail = aDataObjects.Cast<GdmScreenDetail>().ToList();
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getGdmEntityGraph()", oException);
            }
            return oGdmEntity;
        }
    }
}