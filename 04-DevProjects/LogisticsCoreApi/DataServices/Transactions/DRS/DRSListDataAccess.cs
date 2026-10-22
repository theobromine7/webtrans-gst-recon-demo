using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.DRS
{
    internal class DRSListDataAccess
    {
        public static ApiOutputWrap GetDRSList(string sDRSViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oDRSViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenDRSList = false;
            Dictionary<string, string>? oAppVars = null; Boolean lIsCommonMigratedDrsVersion = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<DRSList> oResult = new List<DRSList>();
            
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oDRSViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sDRSViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oAppVars = JsonConvert.DeserializeObject<Dictionary<string, string>>(AppDataAccess.getAppVariables("LGT_MIGRATED_DRS_VERSION"));
                if (oAppVars.ContainsKey("LGT_MIGRATED_DRS_VERSION")) {
                    lIsCommonMigratedDrsVersion = (oAppVars["LGT_MIGRATED_DRS_VERSION"] == "1" ? true : false);
                } else {
                    lIsCommonMigratedDrsVersion = false;
                }

                ApiLogService.writeApiLog(LogType.Debug, "GetDRSList() 01", JsonConvert.SerializeObject(oDRSViewListSearchParms));

                sUmbrellaSearchText = oDRSViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenDRSList = Boolean.Parse(oDRSViewListSearchParms["lIsShowOpenDRSList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetDRSList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenDRSList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getDRSList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenDRSList", lIsShowOpenDRSList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSList), typeof(DRSList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<DRSList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("IsCommonMigratedVersion", lIsCommonMigratedDrsVersion.ToString());
                oApiOutputWrap.DataOutPackets.Add("DRSList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetDRSList() 03", String.Format(
                    "No of DRS Entries selected {0} Is Common Migrated Version {1}", 
                    oResult.Count, lIsCommonMigratedDrsVersion));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in DRS API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetDRSList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
