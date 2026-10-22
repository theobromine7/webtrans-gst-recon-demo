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

using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreAseet.DomainDesign;
using RafaiWFCore.DataModel.ComboDialog;

namespace LogisticsCoreAseet.DataServices.Domain
{
    public class AppDataAccess
    {
        public static string getAppVariables(string sAppVarForScreen)
        {
            Dictionary<string, string> oScreenAppVars = UtilityDataAccess.getAppVariables(sAppVarForScreen);
            string sRetValue = JsonSerializer.Serialize(oScreenAppVars);

            foreach (string sAppVarName in oScreenAppVars.Keys) {
                if (!AppGlobalConfigData.CATCHED_APP_VAR_DATA.ContainsKey(sAppVarName)) {
                    AppGlobalConfigData.CATCHED_APP_VAR_DATA.Add(sAppVarName, oScreenAppVars[sAppVarName]);
                }
            }

            ApiLogService.writeApiLog(LogType.Debug, "getAppVariables() 01",
                String.Format("{0} {1}",
                DateTime.Now, JsonSerializer.Serialize(AppGlobalConfigData.CATCHED_APP_VAR_DATA)
                )
            );

            return sRetValue;
        }

        public static string getLegacyLoginSessionData(string sLegacySessionId)
        {
            string sRetValue = "";
            LogisticSessionData? oLogisticSessionData = new LogisticSessionData();

            try
            {
                ApiLogService.writeApiLog(LogType.Debug, "getLegacyLoginSessionData 01", sLegacySessionId);
                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("rwf_sp_getLegacySessionData", oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@sLegacySessionId", sLegacySessionId);

                        oConnection.Open();
                        SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();
                        while (oSqlReader.Read())
                        {
                            oLogisticSessionData = JsonSerializer.Deserialize<LogisticSessionData>(oSqlReader.GetString("legacy_session_data"));
                            oLogisticSessionData.LegacySessionId = sLegacySessionId;
                        }
                        oSqlReader.Close();
                    }
                }
                sRetValue = JsonSerializer.Serialize(oLogisticSessionData);

                if (AppGlobalConfigData.LogisticSessionData.ContainsKey(sLegacySessionId)) {
                    AppGlobalConfigData.LogisticSessionData[sLegacySessionId] = oLogisticSessionData;
                } else {
                    AppGlobalConfigData.LogisticSessionData.Add(sLegacySessionId, oLogisticSessionData);
                }
                ApiLogService.writeApiLog(LogType.Debug, "getLegacyLoginSessionData 02", sRetValue);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getLegacyLoginSessionData()", oException);
            }
            return sRetValue;
        }

        public static LogisticSessionData retrieveLegacyLoginSessionData(CoreSessionData oCoreSessionData)
        {
            //LogisticSessionData oLogisticSessionData = (LogisticSessionData)AppGlobalConfigData.LogisticSessionData[oCoreSessionData.LegacySessionId!];
            string sStrSessionData = getLegacyLoginSessionData(oCoreSessionData.LegacySessionId!);
            LogisticSessionData? oLogisticSessionData = JsonSerializer.Deserialize<LogisticSessionData>(sStrSessionData);
                
            return oLogisticSessionData!;
        }
    }
}