using CsvHelper;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DataServices.Transactions.PODEntry;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.DataServices.SmallClasses;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Tools
{
    internal class ToolsDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            LhsEntity oEntity = new LhsEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            //  oEntity = getEntityGraph(nEntityRowId, oLogisticSessionData);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            // oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        public static ApiOutputWrap GetStoredProcedureData(string sSearchParms, CoreSessionData oCoreSessionData, bool IsSendSession=true)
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

                ApiLogService.writeApiLog(LogType.Debug, "GetStoredProcedureData() 01 ", sSearchParms);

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
                        if (IsSendSession)
                        {
                            oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                            oSqlCmd.Parameters.AddWithValue("@nLoginUser", oLogisticSessionData.LoginUser.Code);
                        }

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
               

                oApiOutputWrap.oDataOutPackets.Add("Result", oResult);
                //  oApiOutputWrap.DataOutPackets.Add("GetStoredProcedureData", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetStoredProcedureData() 03", string.Format("No of Stock Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools API DataAccess Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetStoredProcedureData", sExceptionMsg);
            }

            return oApiOutputWrap;
        }
        
        /* Wrapper function to use for business scenarios across customers then wrapper method to be called */
        public static ApiOutputWrap ExecuteProcedureByLogicalSqlName(string sLogicalSqlName, string sSearchParms, CoreSessionData oCoreSessionData, bool IsSendSession = true)
        {
            string sSqlActualName = SmallClassesDataAccess.getActualSqlObjectNameOrQuery(sLogicalSqlName);
            return ExecuteProcedure(sSqlActualName, sSearchParms, oCoreSessionData, IsSendSession);
        }        

        public static ApiOutputWrap ExecuteProcedure(string sStoredProcedure, string sSearchParms, CoreSessionData oCoreSessionData, bool IsSendSession = true)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oSearchParms = new Dictionary<string, string>();
            List<object> aDataObjects = new List<object>();
            List<Dictionary<string, object>> oResult = new List<Dictionary<string, object>>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sSearchParms);
               // string sStoredProcedure = oSearchParms["ProcedureName"];
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "ExecuteProcedure() 01 ", sSearchParms);

                ApiLogService.writeApiLog(LogType.Debug, "ExecuteProcedure() 02", JsonConvert.SerializeObject(oCoreSessionData));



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
                        if (IsSendSession)
                        {
                            oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                            oSqlCmd.Parameters.AddWithValue("@nLoginUser", oLogisticSessionData.LoginUser.Code);
                        }

                        oSqlConn.Open();
                        oSqlCmd.CommandTimeout = 360;  // 6 mins * 60 sec = 360 seconds;
                        //oSqlReader = oSqlCmd.ExecuteReader();
                        int nCounter = 0;
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            do
                            {
                                nCounter++;
                                var oDatatable = new List<Dictionary<string, object>>();
                                while (reader.Read())
                                {
                                    var row = new Dictionary<string, object>();
                                    for (int i = 0; i < reader.FieldCount; i++)
                                    {
                                        row[reader.GetName(i)] = reader.GetValue(i);
                                    }
                                    oDatatable.Add(row);
                                }
                                oApiOutputWrap.oDataOutPackets.Add("Result"+ nCounter.ToString(), oDatatable);
                            } while (reader.NextResult());
                        }
                    }
                }

                oApiOutputWrap.Result = 1;
                //oApiOutputWrap.oDataOutPackets.Add("Result", oResult);
                //  oApiOutputWrap.DataOutPackets.Add("ExecuteProcedure", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "ExecuteProcedure() 03", string.Format("No of Stock Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools API DataAccess Handler "+ oException.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("ExecuteProcedure", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

        public static ApiOutputWrap ExecuteProcedureWithStatus(
    string sStoredProcedure,
    string sSearchParms,
    CoreSessionData oCoreSessionData,
    bool IsSendSession = true)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oSearchParms = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand(sStoredProcedure, oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        // ✅ Add parameters
                        foreach (KeyValuePair<string, string> oParameter in oSearchParms)
                        {
                            if (oParameter.Key != "ProcedureName")
                                oSqlCmd.Parameters.AddWithValue("@" + oParameter.Key, oParameter.Value);
                        }

                        // ✅ Add session params
                        if (IsSendSession)
                        {
                            oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                            oSqlCmd.Parameters.AddWithValue("@nLoginUser", oLogisticSessionData.LoginUser.Code);
                        }

                        oSqlConn.Open();
                        oSqlCmd.CommandTimeout = 360;

                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                int status = 0;
                                string message = "No message";

                                // ✅ Read Status
                                if (HasColumn(reader, "Status") && reader["Status"] != DBNull.Value)
                                    status = Convert.ToInt32(reader["Status"]);

                                // ✅ Read Message
                                if (HasColumn(reader, "Message") && reader["Message"] != DBNull.Value)
                                    message = reader["Message"].ToString();

                                oApiOutputWrap.Result = status;
                                oApiOutputWrap.ErrorMsg = message;
                            }
                            else
                            {
                                oApiOutputWrap.Result = 0;
                                oApiOutputWrap.ErrorMsg = "No data returned from SP";
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Exception: " + ex.Message;
            }

            return oApiOutputWrap;
        }
        private static bool HasColumn(SqlDataReader reader, string columnName)
        {
            for (int i = 0; i < reader.FieldCount; i++)
            {
                if (reader.GetName(i).Equals(columnName, StringComparison.OrdinalIgnoreCase))
                    return true;
            }
            return false;
        }
        public string GetDecryptedPassword(string cipherText)
        {
            string EncryptionKey = "MAKV2SPBNI99212";
            Byte[] cipherBytes = Convert.FromBase64String(cipherText);
            string sEncryptedPassword = "";

            try
            {
                using (Aes encryptor = Aes.Create())
                {
                    var pdb = new Rfc2898DeriveBytes(EncryptionKey, new Byte[] { 0x49, 0x76, 0x61, 0x6E, 0x20, 0x4D, 0x65, 0x64, 0x76, 0x65, 0x64, 0x65, 0x76 });
                    encryptor.Key = pdb.GetBytes(32);
                    encryptor.IV = pdb.GetBytes(16);

                    using (MemoryStream ms = new MemoryStream())
                    {
                        using (CryptoStream cs = new CryptoStream(ms, encryptor.CreateDecryptor(), CryptoStreamMode.Write))
                        {
                            cs.Write(cipherBytes, 0, cipherBytes.Length);
                            cs.Close();
                        }
                        cipherText = Encoding.Unicode.GetString(ms.ToArray());
                    }
                }
                sEncryptedPassword = cipherText;
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools (GetDecryptedP) API DataAccess Handler " + oException.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                sEncryptedPassword = "";
                return oException.Message;
            }
            return sEncryptedPassword;
        }
        public string EncryptedPassword(string plainText)
        {
            string EncryptionKey = "MAKV2SPBNI99212";
            byte[] clearBytes = Encoding.Unicode.GetBytes(plainText);
            string encryptedPassword = "";

            try
            {
                using (Aes encryptor = Aes.Create())
                {
                    var pdb = new Rfc2898DeriveBytes(EncryptionKey, new byte[] { 0x49, 0x76, 0x61, 0x6E, 0x20, 0x4D, 0x65, 0x64, 0x76, 0x65, 0x64, 0x65, 0x76 });
                    encryptor.Key = pdb.GetBytes(32);
                    encryptor.IV = pdb.GetBytes(16);

                    using (MemoryStream ms = new MemoryStream())
                    {
                        using (CryptoStream cs = new CryptoStream(ms, encryptor.CreateEncryptor(), CryptoStreamMode.Write))
                        {
                            cs.Write(clearBytes, 0, clearBytes.Length);
                            cs.Close();
                        }
                        encryptedPassword = Convert.ToBase64String(ms.ToArray());
                    }
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools (EncryptedP) API DataAccess Handler " + oException.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                encryptedPassword = "";
                return oException.Message;
            }
            return encryptedPassword;
        }
        public static string exportGridReportDataToCsvWrapper(Dictionary<string, string> oPostData, CoreSessionData oCoreSessionData)
        {
            string sReportName = "", sReportUniqueField = "", sRetValue = "";

            List<Dictionary<string, object>> aReportData = null;
            List<Dictionary<string, string>> aExportColumnInfo = null;

            try
            {
                sReportName = oPostData["ReportName"];
                sReportUniqueField = oPostData["ReportUniqueField"];
                aReportData = JsonConvert.DeserializeObject<List<Dictionary<string, object>>>(oPostData["ReportResultData"])!.ToList();
                aExportColumnInfo = JsonConvert.DeserializeObject<List<Dictionary<string, string>>>(oPostData["ReportDisplayColumns"])!.ToList();

                sRetValue = exportGridReportDataToCsv(oPostData["ReportName"], oPostData["ReportUniqueField"], aReportData, aExportColumnInfo);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog(oException.Message, oException);
                sRetValue = String.Format("{0},{1}", -1, oException.Message);
            }
            return sRetValue;
        }        

        public static string exportGridReportDataToCsv(string sReportName, string sReportUniqueField,
                List<Dictionary<string, object>> aReportData, List<Dictionary<string, string>> aExportColumnInfo)
        {
            string sDownloadFileName = "", sTimeStamp = "", sFullDownloadFileName = "";
            DateTime oCurrentTimeStamp = DateTime.Now;
            int nStatus = 1; string sRetValue = "";

            List<string> aDataFieldKeys = new List<string>();
            Dictionary<string, object> oHeaderTitles = new Dictionary<string, object>();
            int nDataErrorCount = 0;

            try
            {
                sTimeStamp = String.Format("{0:yyyy}{1:MM}{2:dd}_{3:hh}{4:mm}{5:ss}{6:fff}",
                        oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp);
                sDownloadFileName = String.Format("{0}_{1}.csv", sReportName, sTimeStamp);
                sFullDownloadFileName = String.Format("{0}\\{1}", AppGlobalConfigData.DOWNLOAD_FILES_FOLDER, sDownloadFileName);

                ApiLogService.writeApiLog(LogType.Debug, "exportGridReportDataToCsv() 01",
                    String.Format("Begin writting '{0}' report result #records '{1}' to CSV file '{2}'", sReportName, aReportData.Count, sDownloadFileName));

                foreach (Dictionary<string, string> oColumnInfo in aExportColumnInfo)
                {
                    aDataFieldKeys.Add(oColumnInfo["field"]);
                    oHeaderTitles.Add(oColumnInfo["headerName"], oColumnInfo["headerName"]);
                }

                using (var oStreamWriter = new StreamWriter(sFullDownloadFileName))
                using (var oCsvWriter = new CsvWriter(oStreamWriter, CultureInfo.InvariantCulture))
                {
                    oCsvWriter.WriteRecord(oHeaderTitles);
                    oCsvWriter.NextRecord();
                    Dictionary<string, object> oCsvDataRecord = new Dictionary<string, object>();

                    foreach (Dictionary<string, object> oFullData in aReportData)
                    {
                        oCsvDataRecord = new Dictionary<string, object>();
                        foreach (string sField in aDataFieldKeys)
                        {
                            oCsvDataRecord.Add(sField, oFullData[sField]);
                        }
                        try
                        {
                            oCsvWriter.WriteRecord(oCsvDataRecord);
                            oCsvWriter.NextRecord();
                        }
                        catch (Exception oException)
                        {
                            nDataErrorCount++;
                            ApiLogService.writeApiLog(LogType.Debug,
                                "exportReportDataToCsv() 99", String.Format("Error for Unique Field '{0}' = '{1}' '{2}'",
                                    sReportUniqueField, oFullData[sReportUniqueField], oException.Message));
                        }
                    }
                }
                sRetValue = String.Format("{0},{1}/DownloadFiles/{2}", nStatus, AppGlobalConfigData.BASE_URL, sDownloadFileName);
                ApiLogService.writeApiLog(LogType.Debug, "exportGridReportDataToCsv() 02",
                    String.Format("Completed writting '{0}' report result #records '{1}' to CSV file '{2}' data errors = {3}",
                        sReportName, aReportData.Count, sDownloadFileName, nDataErrorCount));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog(oException.Message, oException);
                sRetValue = String.Format("{0},{1}", -1, oException.Message);
            }
            return sRetValue;
        }

        public static ApiOutputWrap StockImport(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>();

            string sCondition = DataInPackets.ContainsKey("sCondition") ? DataInPackets["sCondition"] : string.Empty;
            string jsonData = DataInPackets.ContainsKey("jsonData") ? DataInPackets["jsonData"] : string.Empty;

            int totalRecords = 0;
            JArray jsonArray = null;

            try
            {
                jsonArray = JArray.Parse(jsonData);
                totalRecords = jsonArray.Count;
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error parsing JSON data: " + ex.Message;
                return oApiOutputWrap;
            }

            using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand cmd = new SqlCommand("lgt_stock_Import_Operation", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 120;

                    cmd.Parameters.AddWithValue("@sCondition", (object)sCondition ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@jsonData", (object)jsonData ?? DBNull.Value);

                    try
                    {
                        con.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (sCondition.ToUpper() == "INSERT")
                            {
                                var stockImportResults = new List<Dictionary<string, object>>();

                                if (reader.HasRows)
                                {
                                    List<string> columnNames = new List<string>();
                                    for (int i = 0; i < reader.FieldCount; i++)
                                    {
                                        columnNames.Add(reader.GetName(i));
                                    }

                                    while (reader.Read())
                                    {
                                        var row = new Dictionary<string, object>();
                                        foreach (string colName in columnNames)
                                        {
                                            row[colName] = reader[colName] != DBNull.Value ? reader[colName] : null;
                                        }
                                        stockImportResults.Add(row);
                                    }
                                }

                                int unsuccessfulCount = stockImportResults.Count;
                                int successfulCount = totalRecords - unsuccessfulCount;

                                if (unsuccessfulCount > 0)
                                {
                                    string jsonResult = JsonConvert.SerializeObject(stockImportResults);
                                    oApiOutputWrap.DataOutPackets.Add("ResultData", jsonResult);
                                    oApiOutputWrap.Result = -1;
                                    oApiOutputWrap.ErrorMsg = $"{successfulCount} records were successfully inserted. {unsuccessfulCount} records failed validation.";
                                }
                                else
                                {
                                    oApiOutputWrap.Result = 1;
                                    oApiOutputWrap.ErrorMsg = $"All {totalRecords} records were successfully inserted.";
                                }
                            }
                            else if (sCondition.ToUpper() == "UPDATE")
                            {
                             
                                if (reader.HasRows)
                                {                         
                                    reader.Read();
                                    string message = reader["Message"].ToString();
                                    oApiOutputWrap.ErrorMsg = message;
                                    oApiOutputWrap.Result = 1;
                                }
                                else
                                {                                   
                                    oApiOutputWrap.ErrorMsg = "Update operation completed, but no records were returned.";
                                    oApiOutputWrap.Result = 1;
                                }
                            }
                        }
                    }
                    catch (SqlException ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "SQL Error: " + ex.Message;
                    }
                    catch (Exception ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "General Error: " + ex.Message;
                    }
                }
            }
            return oApiOutputWrap;
        }

        public static ApiOutputWrap VehicleImport(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>();

            string jsonData = DataInPackets.ContainsKey("jsonData") ? DataInPackets["jsonData"] : string.Empty;

            int totalRecords = 0;
            JArray jsonArray = null;

            try
            {
                jsonArray = JArray.Parse(jsonData);
                totalRecords = jsonArray.Count;
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error parsing JSON data: " + ex.Message;
                return oApiOutputWrap;
            }

            using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand cmd = new SqlCommand("lgt_Vehicle_Import_Operation", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 120;

                    cmd.Parameters.AddWithValue("@jsonData", (object)jsonData ?? DBNull.Value);

                    try
                    {
                        con.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {

                            var vehicleImportResults = new List<Dictionary<string, object>>();

                            if (reader.HasRows)
                            {
                                List<string> columnNames = new List<string>();

                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    columnNames.Add(reader.GetName(i));
                                }

                                while (reader.Read())
                                {
                                    var row = new Dictionary<string, object>();

                                    foreach (string colName in columnNames)
                                    {
                                        row[colName] = reader[colName] != DBNull.Value ? reader[colName] : null;
                                    }
                                    vehicleImportResults.Add(row);
                                }
                            }

                            int unsuccessfulCount = vehicleImportResults.Count;
                            int successfulCount = totalRecords - unsuccessfulCount;

                            if (unsuccessfulCount > 0)
                            {
                                string jsonResult = JsonConvert.SerializeObject(vehicleImportResults);
                                oApiOutputWrap.DataOutPackets.Add("ResultData", jsonResult);
                                oApiOutputWrap.Result = -1;
                                oApiOutputWrap.ErrorMsg = $"{successfulCount} records were successfully inserted. {unsuccessfulCount} records failed validation.";
                            }
                            else
                            {
                                oApiOutputWrap.Result = 1;
                                oApiOutputWrap.ErrorMsg = $"All {totalRecords} records were successfully inserted.";
                            }
                        }
                    }
                    catch (SqlException ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "SQL Error: " + ex.Message;
                    }
                    catch (Exception ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "General Error: " + ex.Message;
                    }
                }
            }
            return oApiOutputWrap;
        }
        public static ApiOutputWrap BranchUpload(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>();

            string jsonData = DataInPackets.ContainsKey("jsonData") ? DataInPackets["jsonData"] : string.Empty;

            int totalRecords = 0;
            JArray jsonArray = null;

            if (string.IsNullOrWhiteSpace(jsonData) || jsonData.Trim() == "[]")
            {
                oApiOutputWrap.Result = 0;
                oApiOutputWrap.ErrorMsg = "No valid records received for upload.";
                return oApiOutputWrap;
            }

            try
            {
                jsonArray = JArray.Parse(jsonData);
                totalRecords = jsonArray.Count;
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error parsing JSON data: " + ex.Message;
                return oApiOutputWrap;
            }
           
                     List<string> requiredBranchColumns = new List<string> {
                           "Branch ID",
                           "Branch Name "
                      };

            if (jsonArray.Count > 0)
            {
                JObject firstRecord = jsonArray[0] as JObject;
                bool missingRequiredColumn = false;

                foreach (string requiredCol in requiredBranchColumns)
                {
                    if (firstRecord == null || firstRecord.Property(requiredCol) == null)
                    {
                        missingRequiredColumn = true;
                        break;
                    }
                }

                if (missingRequiredColumn)
                {
                    oApiOutputWrap.Result = -1; 
                    oApiOutputWrap.ErrorMsg = $"ERROR: File Mismatch: This isn't the Branch Upload template. Mandatory columns are missing. like: {string.Join(", ", requiredBranchColumns)}";
                    return oApiOutputWrap; 
                }
            }           

            var unsuccessfulRecords = new List<Dictionary<string, object>>();
            bool spExecutedSuccessfully = false; 

            using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand cmd = new SqlCommand("lgt_sp_branch_Import_Operation", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 120;

                    cmd.Parameters.AddWithValue("@jsonData", (object)jsonData ?? DBNull.Value);

                    try
                    {
                        con.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.HasRows)
                            {
                                List<string> columnNames = new List<string>();
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    columnNames.Add(reader.GetName(i));
                                }

                                while (reader.Read())
                                {
                                    var row = new Dictionary<string, object>();
                                    foreach (string colName in columnNames)
                                    {
                                        row[colName] = reader[colName] != DBNull.Value ? reader[colName] : null;
                                    }
                                    unsuccessfulRecords.Add(row);
                                }
                            }
                            spExecutedSuccessfully = true; 
                        }

                        int unsuccessfulCount = unsuccessfulRecords.Count;
                        int successfulCount = totalRecords - unsuccessfulCount;

                        if (unsuccessfulCount > 0)
                        {
                            string jsonResult = JsonConvert.SerializeObject(unsuccessfulRecords);
                            oApiOutputWrap.DataOutPackets.Add("ResultData", jsonResult);

                            oApiOutputWrap.Result = -1;
                            oApiOutputWrap.ErrorMsg = $"{successfulCount} records were successfully inserted. {unsuccessfulCount} records failed validation.";
                        }
                        else if (spExecutedSuccessfully)
                        {
                            oApiOutputWrap.Result = 1;
                            oApiOutputWrap.ErrorMsg = $"All {totalRecords} records were successfully inserted.";
                        }

                    }
                    catch (SqlException ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "SQL Error during import: " + ex.Message;
                    }
                    catch (Exception ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "General Error during import: " + ex.Message;
                    }
                }
            }
            return oApiOutputWrap;
        }

        public static ApiOutputWrap PartyUpload(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>();

            string jsonData = DataInPackets.ContainsKey("jsonData") ? DataInPackets["jsonData"] : string.Empty;

            int totalRecords = 0;
            JArray jsonArray = null;
            string jsonForSP = jsonData;

            if (string.IsNullOrWhiteSpace(jsonData) || jsonData.Trim() == "[]")
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "No valid records received for upload.";
                return oApiOutputWrap;
            }

            try
            {
                JToken topLevelToken = JToken.Parse(jsonData);

                if (topLevelToken.Type == JTokenType.Array)
                {
                    jsonArray = (JArray)topLevelToken;

                    JObject newJson = new JObject();
                    newJson["INSERT"] = jsonArray;

                    jsonForSP = newJson.ToString(Formatting.None);
                }
                else if (topLevelToken.Type == JTokenType.Object)
                {                   
                    JObject jsonObject = (JObject)topLevelToken;
                    JToken insertToken = jsonObject["INSERT"];

                    if (insertToken == null || insertToken.Type != JTokenType.Array)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "JSON structure is incorrect. Expected an array under the 'INSERT' key in the object format.";
                        return oApiOutputWrap;
                    }
                    jsonArray = (JArray)insertToken;
                    jsonForSP = jsonData;
                }
                else
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = "JSON data must be a valid object or array.";
                    return oApiOutputWrap;
                }

                totalRecords = jsonArray.Count;

                if (totalRecords == 0)
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = "No records found in the JSON data for import.";
                    return oApiOutputWrap;
                }
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error parsing JSON data: " + ex.Message;
                return oApiOutputWrap;
            }

            List<string> requiredPartyColumns = new List<string> {
                   "CUST_NAME",
                   "CUST_CODE"
                   };

            if (jsonArray.Count > 0)
            {
                JObject firstRecord = jsonArray[0] as JObject;
                bool missingRequiredColumn = false;

                foreach (string requiredCol in requiredPartyColumns)
                {
                    if (firstRecord == null || firstRecord.Property(requiredCol) == null)
                    {
                        missingRequiredColumn = true;
                        break;
                    }
                }

                if (missingRequiredColumn)
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = $"ERROR: File Mismatch: This isn't the Party Upload template. Mandatory columns are missing. like: {string.Join(", ", requiredPartyColumns)}";
                    return oApiOutputWrap;
                }
            }

            var unsuccessfulRecords = new List<Dictionary<string, object>>();
            bool spExecutedSuccessfully = false;

            using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand cmd = new SqlCommand("lgt_Sp_PARTY_IMPORT_Operation", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 180;

                    cmd.Parameters.AddWithValue("@jsonData", (object)jsonForSP ?? DBNull.Value);

                    try
                    {
                        con.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.HasRows)
                            {
                                List<string> columnNames = new List<string>();
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    columnNames.Add(reader.GetName(i));
                                }

                                while (reader.Read())
                                {
                                    var row = new Dictionary<string, object>();
                                    foreach (string colName in columnNames)
                                    {
                                        row[colName] = reader[colName] != DBNull.Value ? reader[colName] : null;
                                    }
                                    unsuccessfulRecords.Add(row);
                                }
                            }
                            spExecutedSuccessfully = true;
                        }

                        int unsuccessfulCount = unsuccessfulRecords.Count;
                        int successfulCount = totalRecords - unsuccessfulCount;

                        if (unsuccessfulCount > 0)
                        {
                            string jsonResult = JsonConvert.SerializeObject(unsuccessfulRecords);
                            oApiOutputWrap.DataOutPackets.Add("ResultData", jsonResult);

                            oApiOutputWrap.Result = -1;
                            oApiOutputWrap.ErrorMsg = $"{successfulCount} records were successfully inserted. {unsuccessfulCount} records failed validation.";
                        }
                        else if (spExecutedSuccessfully)
                        {
                            oApiOutputWrap.Result = 1;
                            oApiOutputWrap.ErrorMsg = $"All {totalRecords} records were successfully inserted.";
                        }                      

                    }
                    catch (SqlException ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "SQL Error during import: " + ex.Message;
                    }
                    catch (Exception ex)
                    {
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "General Error during import: " + ex.Message;
                    }
                }
            }
            return oApiOutputWrap;
        }

        //   new code added for pod auto entry

        private static (bool IsEntryCreated, int LRRowId) CheckAndUpdatePodUploadStatus(string sLrCode, LogisticSessionData oLogisticSessionData)
        {
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_POD_Master", oSqlConn))
            {
                oSqlCmd.CommandType = CommandType.StoredProcedure;
                oSqlCmd.Parameters.AddWithValue("@opr", "POD_UPLOAD");
                oSqlCmd.Parameters.AddWithValue("@Doc", sLrCode);
                oSqlCmd.Parameters.AddWithValue("@TAB", "");
                oSqlCmd.Parameters.AddWithValue("@LoginUser", 0);
                oSqlCmd.Parameters.AddWithValue("@Loginbr", 0);

                oSqlConn.Open();
                using (var oReader = oSqlCmd.ExecuteReader())
                {
                    if (oReader.Read())
                    {
                        bool isCreated = Convert.ToBoolean(oReader["IsEntryCreated"]);
                        int lrRowId = Convert.ToInt32(oReader["LRRowId"]);
                        return (isCreated, lrRowId);
                    }
                }
            }
            return (false, 0);
        }

        //   new code added for pod auto entry

        private static void AutoCreatePodEntryForLr(string sLrCode, int nLrRowId, LogisticSessionData oLogisticSessionData)
        {
            // Pass all 3 parameters down to the ORM DataAccess layer
            PODEntryDataAccess.AutoCreatePodEntryForLr(sLrCode, nLrRowId, oLogisticSessionData);
        }

        public static async Task<ApiOutputWrap> UploadPOD(Dictionary<string, string> filedata, LogisticSessionData oLogisticSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["MEDIAURL"];
                string CCode = configuration["ClientCode"];

                string docNo = filedata.ContainsKey("DOC") ? filedata["DOC"] : string.Empty;
                string flowContext = docNo == "BULK_UPLOAD" ? "BulkUploadImages" : "UploadImages";

                var payload = new
                {
                    ClientCode = CCode,
                    ComponentId = "LGT_POD",
                    FlowContext = flowContext,
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"🔵 Sending request to: {apiUrl}");
                Console.WriteLine($"🔵 Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                //   new code added for pod auto entry

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                if (apiOutputWrap != null && apiOutputWrap.Result == 1)
                {
                    string sLrCode = filedata.ContainsKey("DOC") ? filedata["DOC"] : string.Empty;
                    // Default to 'PODEntryPage' if SourcePage is not passed in filedata
                    string sSourcePage = filedata.ContainsKey("SourcePage") ? filedata["SourcePage"] : "PODEntryPage";

                    if (!string.IsNullOrEmpty(sLrCode) && sLrCode != "BULK_UPLOAD")
                    {
                        var (lIsEntryCreated, nLRRowId) = CheckAndUpdatePodUploadStatus(sLrCode, oLogisticSessionData);

                        // Auto-create POD entry ONLY when explicitly triggered from the POD Upload page
                        if (!lIsEntryCreated && string.Equals(sSourcePage, "PODUploadPage", StringComparison.OrdinalIgnoreCase))
                        {
                            AutoCreatePodEntryForLr(sLrCode, nLRRowId, oLogisticSessionData);
                        }
                    }
                }

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }
        public static async Task<ApiOutputWrap> GetUploadPOD(Dictionary<string, string> filedata, LogisticSessionData oLogisticSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["MEDIAURL"];
                string CCode = configuration["ClientCode"];

                var payload = new
                {
                    ClientCode = CCode,
                    ComponentId = "LGT_POD",
                    FlowContext = "GetUploadedImages",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"🔵 Sending request to: {apiUrl}");
                Console.WriteLine($"🔵 Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }
        public static async Task<ApiOutputWrap> DeleteUploadPOD(Dictionary<string, string> filedata, LogisticSessionData oLogisticSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["MEDIAURL"];
                string CCode = configuration["ClientCode"];

                var payload = new
                {
                    ClientCode = CCode,
                    ComponentId = "LGT_POD",
                    FlowContext = "DeleteUploadImage",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"Sending request to: {apiUrl}");
                Console.WriteLine($"Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }

        public static async Task<ApiOutputWrap> UploadOTHER(Dictionary<string, string> filedata, LogisticSessionData oLogisticSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["MEDIAURL"];
                string CCode = configuration["ClientCode"];

                string docNo = filedata.ContainsKey("DOC") ? filedata["DOC"] : string.Empty;
                string flowContext = docNo == "BULK_UPLOAD" ? "BulkUploadImages" : "UploadImages";

                var payload = new
                {
                    ClientCode = CCode,
                    ComponentId = "LGT_MEDIA",
                    FlowContext = flowContext,
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"🔵 Sending request to: {apiUrl}");
                Console.WriteLine($"🔵 Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }
        public static async Task<ApiOutputWrap> GetUploadOTHER(Dictionary<string, string> filedata, LogisticSessionData oLogisticSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["MEDIAURL"];
                string CCode = configuration["ClientCode"];

                var payload = new
                {
                    ClientCode = CCode,
                    ComponentId = "LGT_MEDIA",
                    FlowContext = "GetUploadedImages",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"🔵 Sending request to: {apiUrl}");
                Console.WriteLine($"🔵 Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }
        public static async Task<ApiOutputWrap> DeleteUploadOTHER(Dictionary<string, string> filedata, LogisticSessionData oLogisticSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["MEDIAURL"];
                string CCode = configuration["ClientCode"];

                var payload = new
                {
                    ClientCode = CCode,
                    ComponentId = "LGT_MEDIA",
                    FlowContext = "DeleteUploadImage",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"Sending request to: {apiUrl}");
                Console.WriteLine($"Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }

    }
}
