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
using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain;
using RafaiWFCore.DataModel.ComboDialog;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PerContract;

namespace LogisticsCoreApi.DataServices.Transactions.PreContract
{
    internal class PreCntrListDataAccess
    {
        public static ApiOutputWrap GetPreCntrList(string sPreCntrViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oPreCntrViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenPreCntrList = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<PreCntrList> oResult = new List<PreCntrList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oPreCntrViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sPreCntrViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetPreCntrList() 01", JsonConvert.SerializeObject(oPreCntrViewListSearchParms));

                sUmbrellaSearchText = oPreCntrViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenPreCntrList = Boolean.Parse(oPreCntrViewListSearchParms["lIsShowOpenPreCntrList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetPreCntrList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenPreCntrList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPreCntrList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenPreCntrList", lIsShowOpenPreCntrList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PreCntrList), typeof(PreCntrList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<PreCntrList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("PreCntrList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetPreCntrList() 03", String.Format("No of Pre Cntr Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Pre Cntr API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetPreCntrList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
