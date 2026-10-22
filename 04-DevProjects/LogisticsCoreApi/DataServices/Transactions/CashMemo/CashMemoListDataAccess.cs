using Microsoft.Data.SqlClient;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Text.Json;
using Newtonsoft.Json;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain;
using RafaiWFCore.DataModel.ComboDialog;


namespace LogisticsCoreApi.DataServices.Transactions.CashMemo
{
    internal class CashMemoListDataAccess
    {
        public static ApiOutputWrap GetCashMemoList(string sCashMemoViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oCashMemoViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = "";  Boolean lIsShowOpenCashMemoList = false;
            //string AppVariable = "";
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<CashMemoList> oResult = new List<CashMemoList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oCashMemoViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sCashMemoViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetCashMemoList() 01", JsonConvert.SerializeObject(oCashMemoViewListSearchParms));

                sUmbrellaSearchText = oCashMemoViewListSearchParms["sUmbrellaSearchText"];
                //AppVariable = oCashMemoViewListSearchParms["AppVariable"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenCashMemoList = Boolean.Parse(oCashMemoViewListSearchParms["lIsShowOpenCashMemoList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetCashMemoList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenCashMemoList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCashMemoList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenCashMemoList", lIsShowOpenCashMemoList);
                        //oSqlCmd.Parameters.AddWithValue("@AppVariable", AppVariable);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CashMemoList), typeof(CashMemoList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<CashMemoList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("CashMemoList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetCashMemoList() 03", String.Format("No of CashMemo Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in CashMemo API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetCashMemoList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
