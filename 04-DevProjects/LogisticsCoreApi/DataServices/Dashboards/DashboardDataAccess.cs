using System;
using Microsoft.Data.SqlClient;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Dashboards;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using RafaiWFCore.CoreDesign;
using Microsoft.AspNetCore.Http;

namespace LogisticsCoreApi.DataServices.Dashboards
{
    public class DashboardDataAccess
    {
        public static ApiOutputWrap GetStoredProcedureData(string sSearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oSearchParms = new Dictionary<string, string>();
            List<object> aDataObjects = new List<object>();
            List<Dictionary<string, object>> oResult = new List<Dictionary<string, object>>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sSearchParms);
                string sStoredProcedure = oSearchParms["ProcedureName"];
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetStoredProcedureData() 01 ", JsonConvert.SerializeObject(oSearchParms));

                ApiLogService.writeApiLog(LogType.Debug, "GetStoredProcedureData() 02", JsonConvert.SerializeObject(oCoreSessionData));



                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand(sStoredProcedure, oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        foreach (KeyValuePair<string, string> oParameter in oSearchParms)
                        {
                            if (oParameter.Key != "ProcedureName")
                                oSqlCmd.Parameters.AddWithValue("@" + oParameter.Key, oParameter.Value);

                        }
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@nLoginUser", oLogisticSessionData.LoginUser.Code);


                        oSqlConn.Open();
                      
                        //oSqlReader = oSqlCmd.ExecuteReader();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            do
                            {
                                var result = new List<Dictionary<string, object>>();
                                while (reader.Read())
                                {
                                    var row = new Dictionary<string, object>();
                                    for (int i = 0; i < reader.FieldCount; i++)
                                    {
                                        row[reader.GetName(i)] = reader.GetValue(i);
                                    }
                                    result.Add(row);
                                }
                                oResult.Add(new Dictionary<string, object> { ["Result"] = result });
                            } while (reader.NextResult());
                        }
                    }
                }
                oApiOutputWrap.DataOutPackets.Add("Result", JsonConvert.SerializeObject(oResult));
                //  oApiOutputWrap.DataOutPackets.Add("GetStoredProcedureData", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetStoredProcedureData() 03", string.Format("No of Stock Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Dashboard API DataAccess Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetStoredProcedureData", sExceptionMsg);
            }

            return oApiOutputWrap;
        }


    }
}