using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;
using static System.Data.Entity.Infrastructure.Design.Executor;

namespace LogisticsCoreApi.DataServices.Transactions.Firstmile
{
    internal class FirstmileListDataAccess
    {

        public static ApiOutputWrap GetList(string sFirstmileViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oFirstmileViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenFirstmileList = false;
            Dictionary<string, string>? oAppVars = null; Boolean lIsCommonMigratedFirstmileVersion = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<FirstmileList> oResult = new List<FirstmileList>();

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oFirstmileViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sFirstmileViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oAppVars = JsonConvert.DeserializeObject<Dictionary<string, string>>(AppDataAccess.getAppVariables("LGT_MIGRATED_DRS_VERSION"));
                if (oAppVars.ContainsKey("LGT_MIGRATED_DRS_VERSION"))
                {
                    lIsCommonMigratedFirstmileVersion = (oAppVars["LGT_MIGRATED_DRS_VERSION"] == "1" ? true : false);
                }
                else
                {
                    lIsCommonMigratedFirstmileVersion = false;
                }

                ApiLogService.writeApiLog(LogType.Debug, "GetFirstmileList() 01", JsonConvert.SerializeObject(oFirstmileViewListSearchParms));

                sUmbrellaSearchText = oFirstmileViewListSearchParms["sUmbrellaSearchText"];
                string FromDate = oFirstmileViewListSearchParms["FromDate"];
                string ToDate = oFirstmileViewListSearchParms["ToDate"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenFirstmileList = Boolean.Parse(oFirstmileViewListSearchParms["lIsShowOpenFirstMileList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetFirstmileList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenFirstmileList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getFirstmileList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@FromDate", FromDate);
                        oSqlCmd.Parameters.AddWithValue("@ToDate", ToDate);

                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenFirstmileList", lIsShowOpenFirstmileList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FirstmileList), typeof(FirstmileList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<FirstmileList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("IsCommonMigratedVersion", lIsCommonMigratedFirstmileVersion.ToString());
                oApiOutputWrap.DataOutPackets.Add("FirstmileList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetFirstmileList() 03", String.Format(
                    "No of Firstmile Entries selected {0} Is Common Migrated Version {1}",
                    oResult.Count, lIsCommonMigratedFirstmileVersion));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Firstmile API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetFirstmileList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
