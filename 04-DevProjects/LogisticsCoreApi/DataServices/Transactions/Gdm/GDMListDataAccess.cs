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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain;
using RafaiWFCore.DataModel.ComboDialog;

namespace LogisticsCoreApi.DataServices.Transactions.Gdm
{
    internal class GDMListDataAccess
    {
        public static ApiOutputWrap GetGDMList(string sGdmViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oGdmViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = "";  Boolean lIsShowOpenGdmList = false;
            DateTime? fromDate = null;
            DateTime? toDate = null;
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<GdmList> oResult = new List<GdmList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oGdmViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sGdmViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 01", JsonConvert.SerializeObject(oGdmViewListSearchParms));

                sUmbrellaSearchText = oGdmViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenGdmList = Boolean.Parse(oGdmViewListSearchParms["lIsShowOpenGdmList"]);
                if (oGdmViewListSearchParms.ContainsKey("fromDate") &&
           DateTime.TryParse(oGdmViewListSearchParms["fromDate"], out DateTime fd))
                {
                    fromDate = fd;
                }

                if (oGdmViewListSearchParms.ContainsKey("toDate") &&
                    DateTime.TryParse(oGdmViewListSearchParms["toDate"], out DateTime td))
                {
                    toDate = td;
                }
                string sIsFromApp = "";

                if (oGdmViewListSearchParms.ContainsKey("bIsFromApp"))
                {
                    sIsFromApp = oGdmViewListSearchParms["bIsFromApp"];
                }
                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenGdmList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGdmList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenGdmList", lIsShowOpenGdmList);
                        oSqlCmd.Parameters.AddWithValue("@fromDate", (object?)fromDate ?? DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@toDate", (object?)toDate ?? DBNull.Value);
                        //oSqlCmd.Parameters.AddWithValue("@bIsFromApp", Convert.ToBoolean(Convert.ToInt32(sIsFromApp)));
                        if (!string.IsNullOrEmpty(sIsFromApp))
                        {
                            oSqlCmd.Parameters.AddWithValue("@bIsFromApp",
                                Convert.ToBoolean(Convert.ToInt32(sIsFromApp)));
                        }
                        else
                        {
                            oSqlCmd.Parameters.AddWithValue("@bIsFromApp", DBNull.Value);
                        }
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmList), typeof(GdmList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<GdmList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("GdmList", JsonConvert.SerializeObject(oResult));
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