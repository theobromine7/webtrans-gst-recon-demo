using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions;
using LogisticsCoreApi.DataServices.Domain;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageUser;
using LogisticsCoreApi.DataServices.Tools;
using System.Text.Json;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;


namespace LogisticsCoreApi.DataServices.Auth
{
    internal class AuthDataAccess
    {
        
        public static ApiOutputWrap ValidateUser(Dictionary<string, string> oPageDataSpec)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sUserName = oPageDataSpec["username"];
            string sUserPassword = oPageDataSpec["password"];

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            User oEntity = new User();
            

            (oEntity) = Getuser(sUserName);

            try
            {
                if (oEntity != null && !string.IsNullOrEmpty(oEntity.Password))
                {
                    ToolsDataAccess oTools = new ToolsDataAccess();
                    string decryptedPassword = oTools.GetDecryptedPassword(oEntity.Password);

                    if (decryptedPassword == sUserPassword)
                    {
                        //oRetValue.Add("LoginStatus", "Success");
                        //oRetValue.Add("Message", "Logged in Succesfully.");

                        // var sessionWithComponentData = AppDataAccess.getLoginSessionData(oEntity.RowId);
                       string sCombinedConfig = AppDataAccess.getLoginSessionData(oEntity.RowId,oEntity.LoginId);
                        //string sCombinedConfig = JsonConvert.SerializeObject(sessionWithComponentData);

                        // Deserialize and check for error from login session
                        var configDict = JsonSerializer.Deserialize<Dictionary<string, object>>(sCombinedConfig);

                        if (configDict != null && configDict.ContainsKey("Error"))
                        {
                            oRetValue.Add("LoginStatus", "Failed");
                            oRetValue.Add("Message", configDict["Error"].ToString());
                        }
                        else
                        {
                            oRetValue.Add("LoginStatus", "Success");
                            oRetValue.Add("Message", "Logged in Successfully.");
                            oRetValue.Add("Configuration", sCombinedConfig);
                        }
                    }
                    else
                    {
                        oRetValue.Add("LoginStatus", "Failed");
                        oRetValue.Add("Message", "Invalid password. Login Failed.");
                    }
                }
                else
                {
                    // User not found
                    oRetValue.Add("LoginStatus", "Failed");
                    oRetValue.Add("Message", "User not found.");
                }
                oRetResponse = new ApiOutputWrap()
                {
                    Result = oRetValue["LoginStatus"] == "Success" ? 1 : -1,
                    ErrorMsg = oRetValue.ContainsKey("Message") ? oRetValue["Message"] : "",
                    DataOutPackets = oRetValue["LoginStatus"] == "Success" ? oRetValue : null
                };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Indent saveEntityGraphMain() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("Indent saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static User Getuser(string sUserName)
        {
            User oEntity = new User();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {
                if (!string.IsNullOrEmpty(sUserName))
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getUserCred", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nUserId", sUserName);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(User), typeof(User).GetProperties(), oSqlReader);

                            oEntity = (User)aDataObjects[0];

                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in Getuser()", oException);
            }
            finally
            {
                oSqlReader?.Close();
            }

            return (oEntity);
        }


        public static Dictionary<string, string> ChangePassword(Dictionary<string, string> oPageDataSpec)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();

            string sUserId = oPageDataSpec["userid"];
            string sOldPassword = oPageDataSpec["oldpassword"];
            string sNewPassword = oPageDataSpec["newpassword"];

            try
            {
                User oEntity = Getuser(sUserId);

                if (oEntity != null && !string.IsNullOrEmpty(oEntity.Password))
                {
                    ToolsDataAccess oTools = new ToolsDataAccess();
                    string decryptedPassword = oTools.GetDecryptedPassword(oEntity.Password);

                    if (decryptedPassword == sOldPassword)
                    {

                        string encryptedNewPassword = oTools.EncryptedPassword(sNewPassword);


                        bool isUpdated = UpdatePasswordInDB(sUserId, encryptedNewPassword);

                        if (isUpdated)
                        {
                            oRetValue.Add("ChangePasswordStatus", "Success");
                            oRetValue.Add("Message", "Password updated successfully.");
                        }
                        else
                        {
                            oRetValue.Add("ChangePasswordStatus", "Failed");
                            oRetValue.Add("Message", "Password update failed. Please try again.");
                        }
                    }
                    else
                    {
                        oRetValue.Add("ChangePasswordStatus", "Failed");
                        oRetValue.Add("Message", "Old password is incorrect.");
                    }
                }
                else
                {
                    oRetValue.Add("ChangePasswordStatus", "Failed");
                    oRetValue.Add("Message", "User not found.");
                }

                oRetResponse = new ApiOutputWrap()
                {
                    Result = oRetValue["ChangePasswordStatus"] == "Success" ? 1 : -1,
                    ErrorMsg = oRetValue.ContainsKey("Message") ? oRetValue["Message"] : "",
                    DataOutPackets = oRetValue["ChangePasswordStatus"] == "Success" ? oRetValue : null
                };
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                oRetValue.Add("StatusMsg", $"Error occurred: {sErrorMsg}");
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("ChangePassword()", ex);
            }

            return oRetValue;
        }

        private static bool UpdatePasswordInDB(string sUserId, string sEncryptedPassword)
        {
            bool isUpdated = false;
            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_updateUserPassword", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nUserId", sUserId);
                        oSqlCmd.Parameters.AddWithValue("@sNewPassword", sEncryptedPassword);

                        oSqlConn.Open();
                        int rowsAffected = oSqlCmd.ExecuteNonQuery();
                        isUpdated = rowsAffected > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("UpdatePasswordInDB()", ex);
            }

            return isUpdated;
        }


    }
}
