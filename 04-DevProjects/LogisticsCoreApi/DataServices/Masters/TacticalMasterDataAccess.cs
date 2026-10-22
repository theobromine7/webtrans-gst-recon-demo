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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Vehicle;

namespace LogisticsCoreApi.DataServices.Masters
{
    public class TacticalMasterDataAccess
    {
        public static ApiOutputWrap saveNewVehicle(Dictionary<string, string> oVehicleData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };            
            TactVehicleMaster oTactVehicleMaster = new TactVehicleMaster();
            string sSqlMainRetValue = "";   ObjectReference oRetVehicle = new ObjectReference();  Boolean lSaveSuccess = false;
            string sSqlSubRetValue = ""; ObjectReference oRetSubInfo = new ObjectReference(); 

            try {
                oTactVehicleMaster = JsonConvert.DeserializeObject<TactVehicleMaster>(oVehicleData["saveNewVehicle"])!;
                ApiLogService.writeApiLog(LogType.Debug, "saveNewVehicle() 01", JsonConvert.SerializeObject(oTactVehicleMaster));

                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oCmd = new SqlCommand("lgt_sp_saveNewVehicle", oDBConnection))
                    {
                        oCmd.CommandType = CommandType.StoredProcedure;
                        oCmd.Parameters.Add("@sVehiclePocoAsJson", SqlDbType.NVarChar, -1).Value = JsonConvert.SerializeObject(oTactVehicleMaster);

                        SqlParameter oOutParm1 = oCmd.Parameters.Add("@sNewVehicleObject", SqlDbType.VarChar, 500);
                        oOutParm1.Direction = ParameterDirection.Output;

                        SqlParameter oOutParm2 = oCmd.Parameters.Add("@sNewVehicleData", SqlDbType.VarChar, 500);
                        oOutParm2.Direction = ParameterDirection.Output;

                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
                        oDBConnection.Open();
                        oCmd.ExecuteNonQuery();

                        /* Return value: <row_id>,<rto_no> if row_id < 0 then rto_no contains error message for failed save */
                        sSqlMainRetValue = (string)(oOutParm1.Value);
                        oRetVehicle.Code = sSqlMainRetValue.Split(',')[0];
                        oRetVehicle.Text = sSqlMainRetValue.Split(',')[1];

                        lSaveSuccess = Int32.Parse(oRetVehicle.Code) > 0 ? true : false;
                        if (lSaveSuccess) { sSqlSubRetValue = (string)(oOutParm2.Value); }

                        oDBConnection.Close();
                    }
                }

                // main data add without relation to success or not as it carry error info for failures
                oRetData.Add("NewVehicle", JsonConvert.SerializeObject(oRetVehicle));

                // if success add all 3 return values
                if (lSaveSuccess) {
                    oRetData.Add("StatusMsg", "New vehicle saved successfully");
                    
                    oRetSubInfo.Code = sSqlSubRetValue.Split(',')[0];
                    oRetSubInfo.Text = sSqlSubRetValue.Split(',')[1];
                    oRetData.Add("NewVehicleType", JsonConvert.SerializeObject(oRetSubInfo));

                    oRetSubInfo.Code = sSqlSubRetValue.Split(',')[2];
                    oRetSubInfo.Text = sSqlSubRetValue.Split(',')[3];
                    oRetData.Add("NewVehicleVendor", JsonConvert.SerializeObject(oRetSubInfo));
                // if failure just send status message for error and return code is in NewVehicle.Code (-1 or -2)
                } else {
                    oRetData.Add("StatusMsg", oRetVehicle.Text);
                }
                oRetResponse.DataOutPackets = oRetData;
                ApiLogService.writeApiLog(LogType.Debug, "saveNewVehicle() 02", JsonConvert.SerializeObject(oRetResponse));
            } catch (Exception oException)  {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveNewVehicle() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveNewVehicle()", oException);
            }
            return oRetResponse;
        }
    }
}
