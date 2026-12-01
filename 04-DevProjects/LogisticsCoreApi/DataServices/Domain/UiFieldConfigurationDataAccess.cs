using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using System;
using System.Collections.Generic;
using System.Data;

namespace LogisticsCoreApi.DataServices.Domain
{
    /// <summary>
    /// Reads client-owned UI field configuration.  Each deployed client database owns its
    /// values, so no client identifier has to be sent by or trusted from the browser.
    /// </summary>
    internal static class UiFieldConfigurationDataAccess
    {
        internal static string getUiFieldConfiguration(string sComponentKey)
        {
            List<UiFieldConfiguration> aConfigurations = new List<UiFieldConfiguration>();

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    oSqlConn.Open();

                    // A missing migration must not prevent an existing entry page from loading.
                    using (SqlCommand oExistsCmd = new SqlCommand(
                        "select case when object_id(N'dbo.lgt_sp_getUiFieldConfiguration', N'P') is null then 0 else 1 end",
                        oSqlConn))
                    {
                        if (Convert.ToInt32(oExistsCmd.ExecuteScalar()) != 1)
                        {
                            return "[]";
                        }
                    }

                    using (SqlCommand oSqlCmd = new SqlCommand("dbo.lgt_sp_getUiFieldConfiguration", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.Add("@ComponentKey", SqlDbType.NVarChar, 100).Value = sComponentKey;

                        using (SqlDataReader oReader = oSqlCmd.ExecuteReader())
                        {
                            while (oReader.Read())
                            {
                                aConfigurations.Add(new UiFieldConfiguration
                                {
                                    FieldKey = Convert.ToString(oReader["FieldKey"]) ?? String.Empty,
                                    LabelText = oReader["LabelText"] == DBNull.Value
                                        ? null
                                        : Convert.ToString(oReader["LabelText"]),
                                    IsActive = Convert.ToBoolean(oReader["IsActive"]),
                                    IsRequired = Convert.ToBoolean(oReader["IsRequired"])
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                // Configuration is an optional presentation layer. Preserve the legacy UI if
                // the table/procedure is unavailable or a row is malformed.
                ApiLogService.writeExceptionApiLog("getUiFieldConfiguration()", oException);
                return "[]";
            }

            return JsonConvert.SerializeObject(aConfigurations);
        }

        private sealed class UiFieldConfiguration
        {
            public string FieldKey { get; set; } = String.Empty;
            public string? LabelText { get; set; }
            public bool IsActive { get; set; }
            public bool IsRequired { get; set; }
        }
    }
}

