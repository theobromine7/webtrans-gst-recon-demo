using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.ComboDialog;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Web;

namespace LogisticsCoreApi.DataServices.Domain
{
    public class AppDataAccess
    {
        public static string getAppVariables(string sAppVarForScreen, string sLoggedInAccessClassRowId = "-1")
        {
            Dictionary<string, string> oScreenAppVars = UtilityDataAccess.getAppVariables(sAppVarForScreen);
            string sRetValue = JsonSerializer.Serialize(oScreenAppVars);

            foreach (string sAppVarName in oScreenAppVars.Keys)
            {
                if (!AppGlobalConfigData.CATCHED_APP_VAR_DATA.ContainsKey(sAppVarName))
                {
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
            //var configuration = new ConfigurationBuilder()
            //   .SetBasePath(Directory.GetCurrentDirectory())
            //   .AddJsonFile("appsettings.json").Build();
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
                //string isIntegratedFromConfig = configuration["IsIntegrated"] ?? "0";
                //oLogisticSessionData.CustomData["IsIntegrated"] = isIntegratedFromConfig;
                //// ------------------- UPDATE EMPTY SESSION CUSTOM DATA -------------------
                //oLogisticSessionData.CustomData["IsIntegrated"] = oLogisticSessionData.CustomData["IsIntegrated"];

                sRetValue = JsonSerializer.Serialize(oLogisticSessionData);

                if (AppGlobalConfigData.LogisticSessionData.ContainsKey(sLegacySessionId))
                {
                    AppGlobalConfigData.LogisticSessionData[sLegacySessionId] = oLogisticSessionData;
                }
                else
                {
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

        public static string getLoginSessionData(int userRowId, string userLoginId)
        {
            string sRetValue = "";
            string emptysession = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            LogisticSessionData emptySessionData = new LogisticSessionData();
            List<object> sessionDataList = new List<object>();
            List<object> oBranch = new List<object>();
            List<object> oDepartments = new List<object>();
            List<object> oCompany = new List<object>();
            List<object> oFinancialYear = new List<object>();
            SqlDataReader oSqlReader = null!;
            var configuration = new ConfigurationBuilder()
               .SetBasePath(Directory.GetCurrentDirectory())
               .AddJsonFile("appsettings.json", optional: true, reloadOnChange: false).Build();

            try
            {
                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("rwf_sp_getLoginSessionData", oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", userRowId);

                        oConnection.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        if (oSqlReader.HasRows)
                        {
                            sessionDataList = RafaiWFOrmImplementation.getSqlToObject(
                               typeof(LogisticSessionData),
                               typeof(LogisticSessionData).GetProperties(),
                               oSqlReader);

                            if (sessionDataList.Count > 0)
                            {
                                oLogisticSessionData = (LogisticSessionData)sessionDataList[0];

                                var json = JsonSerializer.Serialize(oLogisticSessionData);
                                emptySessionData = JsonSerializer.Deserialize<LogisticSessionData>(json)!;

                                // Clear CustomData
                                emptySessionData.CustomData = new Dictionary<string, string>();
                            }

                            // Initialize the list to hold multiple dictionaries
                            List<Dictionary<string, string>> componentList = new List<Dictionary<string, string>>();
                            // Handle the next result set
                            if (oSqlReader.NextResult())
                            {



                                while (oSqlReader.Read())
                                {
                                    Dictionary<string, string> componentData = new Dictionary<string, string>();

                                    for (int i = 0; i < oSqlReader.FieldCount; i++)
                                    {
                                        string key = oSqlReader.GetName(i);
                                        string value = oSqlReader[i]?.ToString() ?? "NULL";

                                        // Add key-value pairs to the dictionary
                                        componentData[key] = value;
                                    }

                                    // Add the current dictionary to the list
                                    componentList.Add(componentData);
                                }

                                // Store the list as JSON string in CustomData
                                oLogisticSessionData.CustomData["ComponentList"] = JsonSerializer.Serialize(componentList);
                            }
                            if (oSqlReader.NextResult())
                            {

                                List<object> CompanyList = RafaiWFOrmImplementation.getSqlToObject(
                                    typeof(ObjectReference),
                                    typeof(ObjectReference).GetProperties(),
                                    oSqlReader
                                );

                                oLogisticSessionData.CustomData["Company"] = JsonSerializer.Serialize(CompanyList);
                            }

                            if (oSqlReader.NextResult())
                            {

                                bool hasDepartmentCompany = Enumerable.Range(0, oSqlReader.FieldCount).Any(i => oSqlReader.GetName(i) == "CompanyCode");
                                var departments = new List<Dictionary<string, string>>();
                                while (oSqlReader.Read())
                                {
                                    var department = new Dictionary<string, string>
                                    {
                                        ["Code"] = oSqlReader["Code"].ToString() ?? "",
                                        ["Text"] = oSqlReader["Text"].ToString() ?? ""
                                    };
                                    if (hasDepartmentCompany) department["CompanyCode"] = oSqlReader["CompanyCode"].ToString() ?? "";
                                    departments.Add(department);
                                }
                                oLogisticSessionData.CustomData["Departments"] = JsonSerializer.Serialize(departments);
                            }
                            if (oSqlReader.NextResult())
                            {
                                // 3rd result set: branches
                                List<object> branchList = RafaiWFOrmImplementation.getSqlToObject(
                                    typeof(ObjectReference),
                                    typeof(ObjectReference).GetProperties(),
                                    oSqlReader
                                );

                                oLogisticSessionData.CustomData["Branches"] = JsonSerializer.Serialize(branchList);
                            }


                            if (oSqlReader.NextResult())
                            {

                                List<object> FinancialYears = RafaiWFOrmImplementation.getSqlToObject(
                                    typeof(ObjectReference),
                                    typeof(ObjectReference).GetProperties(),
                                    oSqlReader
                                );

                                oLogisticSessionData.CustomData["FinancialYear"] = JsonSerializer.Serialize(FinancialYears);
                            }


                            // Optional LOGIN GODOWN block: a seventh result set enables selection, even when empty.
                            var godowns = new List<Dictionary<string, string>>();
                            bool loginGodownEnabled = oSqlReader.NextResult();
                            if (loginGodownEnabled)
                            {
                                while (oSqlReader.Read())
                                {
                                    godowns.Add(new Dictionary<string, string>
                                    {
                                        ["Code"] = oSqlReader["Code"].ToString() ?? "",
                                        ["Text"] = oSqlReader["Text"].ToString() ?? "",
                                        ["BranchCode"] = oSqlReader["BranchCode"].ToString() ?? "",
                                        ["CompanyCode"] = oSqlReader["CompanyCode"].ToString() ?? ""
                                    });
                                }
                            }
                            oLogisticSessionData.CustomData["LoginGodownEnabled"] = loginGodownEnabled ? "true" : "false";
                            emptySessionData.CustomData["LoginGodownEnabled"] = oLogisticSessionData.CustomData["LoginGodownEnabled"];
                            if (loginGodownEnabled)
                            {
                                oLogisticSessionData.CustomData["Godowns"] = JsonSerializer.Serialize(godowns);
                                emptySessionData.CustomData["Godowns"] = oLogisticSessionData.CustomData["Godowns"];
                            }

                            //string isIntegratedFromConfig = configuration["IsIntegrated"] ?? "0";
                            //oLogisticSessionData.CustomData["IsIntegrated"] = isIntegratedFromConfig;
                            // ------------------- UPDATE EMPTY SESSION CUSTOM DATA -------------------
                            if (componentList != null)
                                emptySessionData.CustomData["ComponentList"] = JsonSerializer.Serialize(componentList);
                            if (oLogisticSessionData.CustomData.ContainsKey("Company"))
                                emptySessionData.CustomData["Company"] = oLogisticSessionData.CustomData["Company"];

                            if (oLogisticSessionData.CustomData.ContainsKey("Departments"))
                                emptySessionData.CustomData["Departments"] = oLogisticSessionData.CustomData["Departments"];

                            if (oLogisticSessionData.CustomData.ContainsKey("Branches"))
                                emptySessionData.CustomData["Branches"] = oLogisticSessionData.CustomData["Branches"];

                            if (oLogisticSessionData.CustomData.ContainsKey("FinancialYear"))
                                emptySessionData.CustomData["FinancialYear"] = oLogisticSessionData.CustomData["FinancialYear"];



                            emptysession = JsonSerializer.Serialize(emptySessionData);

                            sRetValue = JsonSerializer.Serialize(oLogisticSessionData);
                            try
                            {
                                using (SqlConnection insertConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                                {
                                    using (SqlCommand insertCmd = new SqlCommand("insert into s_legacy_session_data (legacy_session_id, legacy_session_data) VALUES (@sessionId, @sessionData)", insertConn))
                                    {
                                        insertCmd.Parameters.AddWithValue("@sessionId", oLogisticSessionData.LegacySessionId);
                                        insertCmd.Parameters.AddWithValue("@sessionData", emptysession);

                                        insertConn.Open();
                                        int insertedRows = insertCmd.ExecuteNonQuery();
                                        if (insertedRows <= 0)
                                            throw new InvalidOperationException("Legacy session row was not inserted.");
                                    }
                                }
                                ApiLogService.writeApiLog(LogType.Debug, "Session inserted into s_legacy_session_data", oLogisticSessionData.LegacySessionId);
                            }
                            catch (Exception exInsert)
                            {
                                ApiLogService.writeExceptionApiLog("Error inserting LegacySessionData into s_legacy_session_data", exInsert);

                                // Do not report a successful login when the session row could not be
                                // written. Otherwise the next call (SaveLegacySession, i.e. the
                                // branch/department/financial-year Submit) fails with the misleading
                                // "Legacy session not found." Return a clear error now instead. The
                                // underlying DB error is in the API log (e.g. truncation when
                                // s_legacy_session_data.legacy_session_data is still varchar(8000)).
                                sRetValue = JsonSerializer.Serialize(new
                                {
                                    Error = "Login session could not be saved. Please try again or contact your administrator."
                                });
                            }

                        }
                        else if (!oSqlReader.HasRows)
                        {

                            sRetValue = JsonSerializer.Serialize(new { Error = "Incorrect user mapping" });
                        }



                        oSqlReader.Close();
                    }
                }


                ApiLogService.writeApiLog(LogType.Debug, "getLoginSessionWithComponentData", sRetValue);
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Exception in getLoginSessionWithComponentData()", ex);
            }
            finally
            {
                oSqlReader?.Close();
            }

            return sRetValue;
        }

        private static ObjectReference SelectLoginOption(DataTable table, string code, string parentColumn = "", string parentCode = "")
        {
            var row = table.AsEnumerable().FirstOrDefault(item =>
                item["Code"].ToString() == code &&
                (string.IsNullOrEmpty(parentColumn) || !table.Columns.Contains(parentColumn) || item[parentColumn].ToString() == parentCode));
            if (string.IsNullOrWhiteSpace(code) || code == "-1" || code == "0" || row == null)
                throw new InvalidOperationException("A required login selection is missing or no longer mapped. Please sign in again.");
            return new ObjectReference { Code = code, Text = row["Text"].ToString() ?? "" };
        }

        public static ApiOutputWrap getSessionData(Dictionary<string, string> oPageDataSpec)
        {
            ApiOutputWrap oWrap = new ApiOutputWrap();

            try
            {
                string legacySessionId = oPageDataSpec["legacySessionId"];
                string selectedCompany = oPageDataSpec["CompanyCode"];
                string selectedBranch = oPageDataSpec["BranchCode"];
                string selectedDepartment = oPageDataSpec["DepartmentCode"];
                string selectedFinancialYear = oPageDataSpec["FinancialYearCode"];

                string existingSessionJson = "";

                using (SqlConnection conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    conn.Open();

                    using (SqlCommand cmd = new SqlCommand("SELECT legacy_session_data FROM s_legacy_session_data WHERE legacy_session_id = @sessionId", conn))
                    {
                        cmd.Parameters.AddWithValue("@sessionId", legacySessionId);
                        existingSessionJson = cmd.ExecuteScalar()?.ToString() ?? "";

                        if (!string.IsNullOrEmpty(existingSessionJson))
                        {
                            var sessionObj = JsonSerializer.Deserialize<LogisticSessionData>(existingSessionJson);

                            if (sessionObj == null || !int.TryParse(sessionObj.LoginUser.Code, out int userId))
                                throw new InvalidOperationException("Invalid login session. Please sign in again.");

                            // Re-read this client's SP; browser flags cannot disable required godowns.
                            var options = new DataSet();
                            using (var optionsCmd = new SqlCommand("dbo.rwf_sp_getLoginSessionData", conn))
                            {
                                optionsCmd.CommandType = CommandType.StoredProcedure;
                                optionsCmd.Parameters.Add("@nEntityRowId", SqlDbType.Int).Value = userId;
                                using (var adapter = new SqlDataAdapter(optionsCmd)) adapter.Fill(options);
                            }
                            if (options.Tables.Count < 6 || options.Tables[0].Rows.Count == 0)
                                throw new InvalidOperationException("Login mapping is unavailable. Please sign in again.");

                            sessionObj.LoginAccount = SelectLoginOption(options.Tables[2], selectedCompany);
                            sessionObj.LoginDept = SelectLoginOption(options.Tables[3], selectedDepartment, "CompanyCode", selectedCompany);
                            sessionObj.LoginBranch = SelectLoginOption(options.Tables[4], selectedBranch);
                            sessionObj.FinancialYearObj = SelectLoginOption(options.Tables[5], selectedFinancialYear);
                            bool loginGodownEnabled = options.Tables.Count > 6;
                            sessionObj.CustomData["LoginGodownEnabled"] = loginGodownEnabled ? "true" : "false";
                            if (loginGodownEnabled)
                            {
                                if (!options.Tables[6].Columns.Contains("BranchCode"))
                                    throw new InvalidOperationException("Invalid LOGIN GODOWN result set.");
                                oPageDataSpec.TryGetValue("GodownCode", out string godownCode);
                                sessionObj.LoginGodown = SelectLoginOption(options.Tables[6], godownCode, "BranchCode", selectedBranch);
                            }
                            else
                            {
                                sessionObj.LoginGodown = new ObjectReference { Code = "-1", Text = "" };
                                sessionObj.CustomData.Remove("Godowns");
                            }

                            sessionObj.FinancialYear = sessionObj.FinancialYearObj.Text;

                            string updatedJson = JsonSerializer.Serialize(sessionObj);

                            using (SqlCommand updateCmd = new SqlCommand("UPDATE s_legacy_session_data SET legacy_session_data = @sessionData WHERE legacy_session_id = @sessionId", conn))
                            {
                                updateCmd.Parameters.AddWithValue("@sessionId", legacySessionId);
                                updateCmd.Parameters.AddWithValue("@sessionData", updatedJson);
                                updateCmd.ExecuteNonQuery();
                            }

                            oWrap.Result = 1;
                            oWrap.DataOutPackets = new Dictionary<string, string>
                                 {
                                     { "UpdatedSession", updatedJson }
                                   };

                        }
                        else
                        {
                            oWrap.Result = -1;
                            oWrap.ErrorMsg = "Legacy session not found.";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Error in getSessionData(Dictionary)", ex);
                oWrap.Result = -1;
                oWrap.ErrorMsg = "Invalid input or missing data";
                oWrap.DataOutPackets = new Dictionary<string, string>
                  {
                      { "Exception", ex.Message }
                   };
            }
            return oWrap;
        }

    }
}