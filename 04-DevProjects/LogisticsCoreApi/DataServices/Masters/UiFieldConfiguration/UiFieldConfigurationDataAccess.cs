using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using System.Data;

namespace LogisticsCoreApi.DataServices.Masters.UiFieldConfiguration
{
    internal static class UiFieldConfigurationDataAccess
    {
        internal static ApiOutputWrap getPageData()
        {
            Dictionary<string, string> oData = new Dictionary<string, string>
            {
                ["Configuration"] = JsonConvert.SerializeObject(readConfiguration())
            };

            return new ApiOutputWrap { Result = 1, ErrorMsg = String.Empty, DataOutPackets = oData };
        }

        internal static ApiOutputWrap saveConfiguration(string sOriginalComponentKey, string sConfigurationJson)
        {
            Dictionary<string, string> oData = new Dictionary<string, string>();

            try
            {
                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oCommand = new SqlCommand("dbo.lgt_sp_upsertUiFieldConfiguration", oConnection))
                {
                    oCommand.CommandType = CommandType.StoredProcedure;
                    oCommand.Parameters.Add("@OriginalComponentKey", SqlDbType.NVarChar, 100).Value =
                        String.IsNullOrWhiteSpace(sOriginalComponentKey) ? DBNull.Value : sOriginalComponentKey.Trim();
                    oCommand.Parameters.Add("@ConfigurationJson", SqlDbType.NVarChar, -1).Value = sConfigurationJson;
                    oConnection.Open();
                    oCommand.ExecuteNonQuery();
                }

                oData["Configuration"] = JsonConvert.SerializeObject(readConfiguration());
                oData["StatusMsg"] = "UI field configuration saved successfully.";
                return new ApiOutputWrap { Result = 1, ErrorMsg = String.Empty, DataOutPackets = oData };
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("saveConfiguration()", oException);
                oData["StatusMsg"] = oException.Message;
                return new ApiOutputWrap { Result = -1, ErrorMsg = oException.Message, DataOutPackets = oData };
            }
        }

        private static List<UiFieldConfigurationRow> readConfiguration()
        {
            List<UiFieldConfigurationRow> aRows = new List<UiFieldConfigurationRow>();

            using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oCommand = new SqlCommand("dbo.lgt_sp_getUiFieldConfigurationAdmin", oConnection))
            {
                oCommand.CommandType = CommandType.StoredProcedure;
                oCommand.Parameters.Add("@ComponentKey", SqlDbType.NVarChar, 100).Value = DBNull.Value;
                oConnection.Open();

                using (SqlDataReader oReader = oCommand.ExecuteReader())
                {
                    while (oReader.Read())
                    {
                        aRows.Add(new UiFieldConfigurationRow
                        {
                            ComponentKey = Convert.ToString(oReader["ComponentKey"]) ?? String.Empty,
                            FieldKey = Convert.ToString(oReader["FieldKey"]) ?? String.Empty,
                            LabelText = oReader["LabelText"] == DBNull.Value
                                ? String.Empty
                                : Convert.ToString(oReader["LabelText"]) ?? String.Empty,
                            IsActive = Convert.ToBoolean(oReader["IsActive"]),
                            IsRequired = Convert.ToBoolean(oReader["IsRequired"]),
                            UpdatedDate = Convert.ToDateTime(oReader["UpdatedDate"])
                        });
                    }
                }
            }

            return aRows;
        }

        private sealed class UiFieldConfigurationRow
        {
            public string ComponentKey { get; set; } = String.Empty;
            public string FieldKey { get; set; } = String.Empty;
            public string LabelText { get; set; } = String.Empty;
            public bool IsActive { get; set; }
            public bool IsRequired { get; set; }
            public DateTime UpdatedDate { get; set; }
        }
    }
}

