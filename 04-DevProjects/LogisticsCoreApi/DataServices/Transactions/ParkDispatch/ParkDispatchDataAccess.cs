using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ParkDispatch;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.ParkDispatch
{
    public class ParkDispatchDataAccess
    {
        public static Dictionary<string, string> GetPArkDispatchList(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oParkdispatchViewListSearchParms = new Dictionary<string, string>();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<ParkDispatchList> oParkResult = new List<ParkDispatchList>();
            List<ParkDispatchList> oDispatchResult = new List<ParkDispatchList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            string sUmbrellaSearchText = "";
            try
            {

                string sAppVariableNames = oPageDataSpec["AppVariableNames"];
                string sAppListRefNames = oPageDataSpec["AppListRefNames"];
                sUmbrellaSearchText = oPageDataSpec["sUmbrellaSearchText"];
                string sLhsSearchDate = "";
                if (oPageDataSpec.ContainsKey("sLhsSearchDate"))
                {
                    sLhsSearchDate = oPageDataSpec["sLhsSearchDate"];
                }

                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
                oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);



                ApiLogService.writeApiLog(LogType.Debug, "GetParkdispatchList() 02", String.Format("{0}", oLogisticSessionData.LoginBranch.Code));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_geParktDispachLHS", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@LoginBranchID", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@sLhsSearchDate", sLhsSearchDate);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ParkDispatchList), typeof(ParkDispatchList).GetProperties(), oSqlReader);
                        oParkResult = aDataObjects.Cast<ParkDispatchList>().ToList();

                        oSqlReader.NextResult();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ParkDispatchList), typeof(ParkDispatchList).GetProperties(), oSqlReader);
                        oDispatchResult = aDataObjects.Cast<ParkDispatchList>().ToList();


                    }
                }

                oApiOutputWrap.DataOutPackets.Add("ParkList", JsonConvert.SerializeObject(oParkResult));
                oApiOutputWrap.DataOutPackets.Add("DispatchList", JsonConvert.SerializeObject(oDispatchResult));

                oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
                oRetValue.Add("ParkList", JsonConvert.SerializeObject(oParkResult));
                oRetValue.Add("DispatchList", JsonConvert.SerializeObject(oDispatchResult));

                oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

                //ApiLogService.writeApiLog(LogType.Debug, "GetParkdispatchList() 03", String.Format("No of Park Entries selected {0}", oParkResult.Count));
                //ApiLogService.writeApiLog(LogType.Debug, "GetParkdispatchList() 03", String.Format("No of Dispatch Entries selected {0}", oDispatchResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Parkdispatch API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
               // oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                //oApiOutputWrap.DataOutPackets.Add("GetParkdispatchList", sExceptionMsg);
            }

            return oRetValue;
        }


        public static ApiOutputWrap CheckSequesnce_LHS_PARK(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oParkdispatchViewListSearchParms = new Dictionary<string, string>();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            int LHSID = Int32.Parse(oPageDataSpec["LHSID"]);
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            int retrunStatus = 0;

            try
            {

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);





                ApiLogService.writeApiLog(LogType.Debug, "CheckSequesnce_LHS_PARK() 02", String.Format("{0}", oLogisticSessionData.LoginBranch.Code));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_checkDispatch_LHS_GDM", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@LoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@LHSId", LHSID);

                        SqlParameter IsOk = new SqlParameter();
                        IsOk.ParameterName = "@IsOk";
                        IsOk.DbType = DbType.Int32;
                        IsOk.Direction = ParameterDirection.Output;
                        oSqlCmd.Parameters.Add(IsOk);


                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        if (oSqlCmd.Parameters["@IsOk"].Value.ToString() == "1")
                        {
                            retrunStatus = 1;
                        }


                    }
                }

                oApiOutputWrap.DataOutPackets.Add("IsSequence", retrunStatus.ToString());

            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Parkdispatch API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("CheckSequesnce_LHS_PARK", sExceptionMsg);
            }

            return oApiOutputWrap;
        }


        public static ApiOutputWrap CheckLHSGDMClosed(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oParkdispatchViewListSearchParms = new Dictionary<string, string>();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            int LHSID = Int32.Parse(oPageDataSpec["LHSID"]);
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            int retrunStatus = 0;

            try
            {

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);





                ApiLogService.writeApiLog(LogType.Debug, "CheckLHSGDMClosed() 02", String.Format("{0}", oLogisticSessionData.LoginBranch.Code));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_CheckLHSGDMClosed", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@LoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@LHSId", LHSID);

                        SqlParameter IsOk = new SqlParameter();
                        IsOk.ParameterName = "@IsOk";
                        IsOk.DbType = DbType.Int32;
                        IsOk.Direction = ParameterDirection.Output;
                        oSqlCmd.Parameters.Add(IsOk);


                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        if (oSqlCmd.Parameters["@IsOk"].Value.ToString() == "1")
                        {
                            retrunStatus = 1;
                        }


                    }
                }

                oApiOutputWrap.DataOutPackets.Add("IsSequence", retrunStatus.ToString());

            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Parkdispatch API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("CheckLHSGDMClosed", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

        public static ApiOutputWrap UpdateParkLHSGraphMain(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavecashData = new Dictionary<string, string>();

            int LHSID = Int32.Parse(oPageDataSpec["LHSID"]);
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();


            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string sSaveSql = "", sPostSaveSql = "";
                string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "UpdateParkLHS Save Block");

                /* Name the save block for expection error handling, declare and pre not needed in cash */
                sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "UpdateParkLHS Save Block");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

                /* Setup template for post save once all dynamics insert,update, delete are generated */
                sPostSaveSql = @"
            exec lgt_UpdateParkLHS 
                @LoginBranch = {0},
                @LHSId = '{1}'";

                sPostSaveSql = String.Format(sPostSaveSql,
                 oLogisticSessionData.LoginBranch.Code, LHSID
             );

                sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
                sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


                ApiLogService.writeApiLog(LogType.Debug, "UpdateParkLHSGraphMain() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

                RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                Dictionary<string, string> oPageDataSpec1 = new Dictionary<string, string>();
                oPageDataSpec1.Add("AppVariableNames", "IsRouteComp");
                oPageDataSpec1.Add("AppListRefNames", "LHS_STATUS,GDM_OPS_STATUS");
                oPageDataSpec1.Add("sUmbrellaSearchText", "");

                // oRetData.Add("DataEntity", JsonConvert.SerializeObject(GetPArkDispatchList(oPageDataSpec1,oCoreSessionData)));
                oRetData = GetPArkDispatchList(oPageDataSpec1, oCoreSessionData);
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** UpdateParkLHSGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("UpdateParkLHSGraphMain()", oException);
            }
            return oRetResponse;
        }

        public static ApiOutputWrap UpdateDISPATCHEDLHSGraphMain(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavecashData = new Dictionary<string, string>();

            int LHSID = Int32.Parse(oPageDataSpec["LHSID"]);
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();


            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string sSaveSql = "", sPostSaveSql = "";
                string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "UpdateDISPATCHEDLHS Save Block");

                /* Name the save block for expection error handling, declare and pre not needed in cash */
                sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "UpdateDISPATCHEDLHS Save Block");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

                /* Setup template for post save once all dynamics insert,update, delete are generated */
                sPostSaveSql = @"
            exec lgt_UpdateDISPATCHEDLHS 
                @LoginBranch = {0},
                @LHSId = '{1}'";

                sPostSaveSql = String.Format(sPostSaveSql,
                 oLogisticSessionData.LoginBranch.Code, LHSID
             );

                sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
                sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


                ApiLogService.writeApiLog(LogType.Debug, "UpdateDISPATCHEDLHSGraphMain() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

                RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                // oRetData.Add("DataEntity", JsonConvert.SerializeObject(GetPArkDispatchList(oCoreSessionData)));
                Dictionary<string, string> oPageDataSpec1 = new Dictionary<string, string>();
                oPageDataSpec1.Add("AppVariableNames", "IsRouteComp");
                oPageDataSpec1.Add("AppListRefNames", "LHS_STATUS,GDM_OPS_STATUS");
                oPageDataSpec1.Add("sUmbrellaSearchText", "");

                // oRetData.Add("DataEntity", JsonConvert.SerializeObject(GetPArkDispatchList(oPageDataSpec1, oCoreSessionData)));
                oRetData = GetPArkDispatchList(oPageDataSpec1, oCoreSessionData);
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** UpdateDISPATCHEDLHSGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("UpdateDISPATCHEDLHSGraphMain()", oException);
            }
            return oRetResponse;
        }
    }
}
