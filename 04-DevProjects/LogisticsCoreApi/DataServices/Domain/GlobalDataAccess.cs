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
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using RafaiWFCore.DataModel.ComboDialog;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using Newtonsoft.Json;

namespace LogisticsCoreApi.DataServices.Domain
{
    public class GlobalDataAccess
    {
        public static MigrationDataModelStatus getMigrationDataModelStatus()
        {
            string sMigrationDataModelStatus = AppDataAccess.getAppVariables("LGT_MIGRATION_DATA_MODEL_STATUS");
            MigrationDataModelStatus oMigrationDataModelStatus = JsonConvert.DeserializeObject<MigrationDataModelStatus>(sMigrationDataModelStatus)!;
            return oMigrationDataModelStatus;
        }

        public static List<Dictionary<string, string>> getFromOrToBranches(CoreSessionData oCoreSessionData, string sWhichBranches)
        {
            List<Dictionary<string, string>>? aResultDataRows = new List<Dictionary<string, string>>();
            List<QueryParameter> aQueryParameter = new List<QueryParameter>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsFromBranches = (sWhichBranches == "FROM") ? true : false;
            string sSpName = (lIsFromBranches) ? "lgt_sp_login_user_branches" : "lgt_sp_all_branches";

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand(sSpName, oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                        oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                        oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                        if (lIsFromBranches)
                        {
                            oSqlCmd.Parameters.AddWithValue("@sLoginUserRowId", oLogisticSessionData.LoginUser.Code);
                        }

                        oConnection.Open();
                        SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();
                        string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                        while (oSqlReader.Read())
                        {
                            Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                            for (int i = 0; i < oSqlReader.FieldCount; i++)
                            {
                                oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i)));
                            }
                            aResultDataRows.Add(oResultRow);
                        }
                        oConnection.Close();
                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("retrieveLegacyLoginSessionData()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getBranchesAssignedToLoginUser()", JsonConvert.SerializeObject(aResultDataRows));
            return aResultDataRows;
        }
        public static List<BaseBranch> getAllControllingBranches()
        {
            List<object> aDataObjects = new List<object>(); List<BaseBranch> aBaseBranches = new List<BaseBranch>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getControllingBranches", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                   


                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    aDataObjects = new List<object>();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BaseBranch), typeof(BaseBranch).GetProperties(), oSqlReader);
                    aBaseBranches = aDataObjects.Cast<BaseBranch>().ToList();
                }
                oSqlConn.Close();
            }
            return aBaseBranches;
        }

        public static List<SiteBranch> getAllSiteBranches(string sLoginUserRowId, string sUserAssignedBranchesModelStatus)
        {
            List<object> aDataObjects = new List<object>(); List<SiteBranch> aSiteBranches = new List<SiteBranch>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSiteBranchesForControllingBranches", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sReturnAllSiteBranches", "1");
                    oSqlCmd.Parameters.AddWithValue("@sControllingBranchRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sLoginUserRowId", sLoginUserRowId);
                    oSqlCmd.Parameters.AddWithValue("@sFilterUserAssignedBranches", "0"); 
                    oSqlCmd.Parameters.AddWithValue("@sUserAssignedBranchesModelStatus", sUserAssignedBranchesModelStatus);
                   
                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    aDataObjects = new List<object>();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SiteBranch), typeof(SiteBranch).GetProperties(), oSqlReader);
                    aSiteBranches = aDataObjects.Cast<SiteBranch>().ToList();
                }
                oSqlConn.Close();
            }
            return aSiteBranches;
        }
        public static List<SiteBranch> getAllArea(string sLoginUserRowId, string sUserAssignedBranchesModelStatus)
        {
            List<object> aDataObjects = new List<object>(); List<SiteBranch> aSiteBranches = new List<SiteBranch>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSelectAllAreaForReports", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                   // oSqlCmd.Parameters.AddWithValue("@sReturnAllSiteBranches", "1");
                  //  oSqlCmd.Parameters.AddWithValue("@sControllingBranchRowIds", "");
                   // oSqlCmd.Parameters.AddWithValue("@sLoginUserRowId", sLoginUserRowId);
                   // oSqlCmd.Parameters.AddWithValue("@sFilterUserAssignedBranches", "0");
                   // oSqlCmd.Parameters.AddWithValue("@sUserAssignedBranchesModelStatus", sUserAssignedBranchesModelStatus);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    aDataObjects = new List<object>();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SiteBranch), typeof(SiteBranch).GetProperties(), oSqlReader);
                    aSiteBranches = aDataObjects.Cast<SiteBranch>().ToList();
                }
                oSqlConn.Close();
            }
            return aSiteBranches;
        }



        public static List<Dictionary<string, string>> getAllControllingBranchesCustom()
        {
            List<object> aDataObjects = new List<object>(); List<Dictionary<string, string>> aBaseBranches = new List<Dictionary<string, string>>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getControllingBranchesCustom", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sDivision", "0");
                    oSqlCmd.Parameters.AddWithValue("@sZone", "0");


                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aBaseBranches.Add(oResultRow);
                    }
               
        }
                oSqlConn.Close();
            }
            return aBaseBranches;
        }
        public static List<Dictionary<string, string>> getAllSiteBranchesCustom(string sLoginUserRowId, string sUserAssignedBranchesModelStatus)
        {
            List<object> aDataObjects = new List<object>(); List<Dictionary<string, string>> aSiteBranches = new List<Dictionary<string, string>>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSiteBranchesForControllingBranchesCustom", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sReturnAllSiteBranches", "1");
                    oSqlCmd.Parameters.AddWithValue("@sControllingBranchRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sLoginUserRowId", sLoginUserRowId);
                    oSqlCmd.Parameters.AddWithValue("@sFilterUserAssignedBranches", "0");
                    oSqlCmd.Parameters.AddWithValue("@sUserAssignedBranchesModelStatus", sUserAssignedBranchesModelStatus);
                    oSqlCmd.Parameters.AddWithValue("@sDivision", "0");
                    oSqlCmd.Parameters.AddWithValue("@sZone", "0");
                    

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aSiteBranches.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aSiteBranches;
        }

        public static List<Dictionary<string, string>> getAllLedgerMainGroup()
        {
            List<object> aDataObjects = new List<object>(); List<Dictionary<string, string>> aSiteBranches = new List<Dictionary<string, string>>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLedgerMainGroup", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                  


                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aSiteBranches.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aSiteBranches;
        }

        public static List<Dictionary<string, string>> getAllSiteBranches()
        {
            List<object> aDataObjects = new List<object>(); List<Dictionary<string, string>> aSiteBranches = new List<Dictionary<string, string>>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSelectAllBranchesForReports", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");



                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aSiteBranches.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aSiteBranches;
        }
        public static List<Dictionary<string, string>> getAllVehicleVendors()
        {
            SqlDataReader oSqlReader = null!;
            List<Dictionary<string, string>> aRetList = new List<Dictionary<string, string>>();

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVehicleVendors", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sSelectOnlyActive", "0");

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++) {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aRetList.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aRetList;
        }

        public static List<Dictionary<string, string>> getAllLedgers(string LedgerType)
        {
            SqlDataReader oSqlReader = null!;
            List<Dictionary<string, string>> aRetList = new List<Dictionary<string, string>>();

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getAllLedgersByType", oSqlConn))
                {
                   
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sLedgerType", LedgerType);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aRetList.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aRetList;
        }

        public static List<Dictionary<string, string>> getAllDivision()
        {
            SqlDataReader oSqlReader = null!;
            List<Dictionary<string, string>> aRetList = new List<Dictionary<string, string>>();

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getAllDivisionForReports", oSqlConn))
                {

                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aRetList.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aRetList;
        }

        public static List<Dictionary<string, string>> getAllZone()
        {
            SqlDataReader oSqlReader = null!;
            List<Dictionary<string, string>> aRetList = new List<Dictionary<string, string>>();

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getAllZoneForReports", oSqlConn))
                {

                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                    oSqlCmd.Parameters.AddWithValue("@sDivision", "0");
                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                        }
                        aRetList.Add(oResultRow);
                    }
                }
                oSqlConn.Close();
            }
            return aRetList;
        }
    }
}