using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;

namespace LogisticsCoreApi.DataServices.Masters.Vehicle
{
    internal class VehicleListDataAccess
    {
        public static ApiOutputWrap GetVehicleList1(string sVehicleViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oVehicleViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenVehicleList = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<VehicleList> oResult = new List<VehicleList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oVehicleViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sVehicleViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 01", JsonConvert.SerializeObject(oVehicleViewListSearchParms));

                sUmbrellaSearchText = oVehicleViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                //lIsShowOpenVehicleList = Boolean.Parse(oVehicleViewListSearchParms["lIsShowOpenVehicleList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenVehicleList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVehicleList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                       // oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        //oSqlCmd.Parameters.AddWithValue("@lIsShowOpenVehicleList", lIsShowOpenVehicleList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VehicleList), typeof(VehicleList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<VehicleList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("VehicleList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetGDMList() 03", String.Format("No of Vehicle Entries selected {0}", oResult.Count));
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
        public static ApiOutputWrap GetVehicleList(string sVehicleViewListSearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oSearchParms;
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sVehicleViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                string sUmbrellaSearchText = oSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText)
                    ? "%"
                    : $"%{sUmbrellaSearchText}%";

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVehicleList", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);

                    oSqlConn.Open();

                    using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                    {
                        List<Dictionary<string, object>> oDataTable = new List<Dictionary<string, object>>();

                        while (reader.Read())
                        {
                            var row = new Dictionary<string, object>();

                            for (int i = 0; i < reader.FieldCount; i++)
                            {
                                row[reader.GetName(i)] = reader.GetValue(i);
                            }

                            oDataTable.Add(row);
                        }

                        oApiOutputWrap.DataOutPackets.Add("VehicleList",
                            JsonConvert.SerializeObject(oDataTable));
                    }
                }

                oApiOutputWrap.Result = 1;
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in VehicleList API Service Handler";
                oApiOutputWrap = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sExceptionMsg,
                    DataOutPackets = new Dictionary<string, string>()
                };
                oApiOutputWrap.DataOutPackets.Add("GetVehicleList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
