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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain;
using RafaiWFCore.DataModel.ComboDialog;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;

namespace LogisticsCoreApi.DataServices.Transactions.AdditionalCharges
{
    internal class ADDITIONALCHARGEListDataAccess
    {
        public static ApiOutputWrap GetAdditionalChargeList(string sAdditionalChargeViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oAdditionalChargeViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenAdditionalChargeList = false;
            string FromDate ;
            string ToDate ;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<AdditionalChargeList> oResult = new List<AdditionalChargeList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oAdditionalChargeViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sAdditionalChargeViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 01", JsonConvert.SerializeObject(oAdditionalChargeViewListSearchParms));


                sUmbrellaSearchText = oAdditionalChargeViewListSearchParms["sUmbrellaSearchText"];
                FromDate = oAdditionalChargeViewListSearchParms["dFromDate"];
                ToDate = oAdditionalChargeViewListSearchParms["dToDate"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenAdditionalChargeList = Boolean.Parse(oAdditionalChargeViewListSearchParms["lIsShowOpenAdditionalChargeList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenAdditionalChargeList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getAdditionalChargeList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@dFromDate", FromDate);
                        oSqlCmd.Parameters.AddWithValue("@dToDate", ToDate);
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenAdditionalChargeList", lIsShowOpenAdditionalChargeList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AdditionalChargeList), typeof(AdditionalChargeList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<AdditionalChargeList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("AdditionalChargeList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 03", String.Format("No of Gdm Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Gdm API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetGDMList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
