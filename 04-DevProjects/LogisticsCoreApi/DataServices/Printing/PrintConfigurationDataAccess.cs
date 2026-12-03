using LogisticsCoreApi.DataServices.Domain;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text.RegularExpressions;

namespace LogisticsCoreApi.DataServices.Printing
{
    public static class PrintConfigurationDataAccess
    {
        private const int MaxPreviewRowsPerResult = 500;
        private const int MaxPreviewResultSets = 12;
        private const int MaxTemplateCharacters = 2 * 1024 * 1024;

        private static readonly Regex UnsafeTemplatePattern = new(
            @"<\s*(script|iframe|object|embed|base|form|link)\b|<\s*meta\b[^>]*http-equiv|\son[a-z]+\s*=|javascript\s*:|vbscript\s*:|data\s*:\s*text/html|expression\s*\(|@import\b",
            RegexOptions.IgnoreCase | RegexOptions.Singleline | RegexOptions.Compiled);

        public static ApiOutputWrap GetConfigurationList(Dictionary<string, string> oInput, CoreSessionData oSession) =>
            ExecuteConfigurationProcedure("lgt_sp_getPrintConfigurationList", oInput, oSession);

        public static ApiOutputWrap GetConfiguration(Dictionary<string, string> oInput, CoreSessionData oSession) =>
            ExecuteConfigurationProcedure("lgt_sp_getPrintConfiguration", oInput, oSession);

        public static ApiOutputWrap GetConfigurationVersions(Dictionary<string, string> oInput, CoreSessionData oSession) =>
            ExecuteConfigurationProcedure("lgt_sp_getPrintConfigurationVersions", oInput, oSession);

        public static ApiOutputWrap DuplicateConfiguration(Dictionary<string, string> oInput, CoreSessionData oSession) =>
            ExecuteConfigurationProcedure("lgt_sp_duplicatePrintConfiguration", oInput, oSession, true);

        public static ApiOutputWrap RestoreConfigurationVersion(Dictionary<string, string> oInput, CoreSessionData oSession) =>
            ExecuteConfigurationProcedure("lgt_sp_restorePrintConfigurationVersion", oInput, oSession, true);

        public static ApiOutputWrap PublishConfiguration(Dictionary<string, string> oInput, CoreSessionData oSession) =>
            ExecuteConfigurationProcedure("lgt_sp_publishPrintConfiguration", oInput, oSession, true);

        public static ApiOutputWrap SaveConfiguration(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            ValidateTemplate(Get(oInput, "HTMLTemplate"));
            return ExecuteConfigurationProcedure("lgt_sp_savePrintConfiguration", oInput, oSession, true);
        }

        public static ApiOutputWrap GetProcedureMetadata(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            string sProcedureName = Get(oInput, "SPUsed").Trim();
            using var oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            oConnection.Open();
            EnsureConfiguredStoredProcedure(oConnection, sProcedureName);

            var oOutput = new ApiOutputWrap { Result = 1 };
            oOutput.oDataOutPackets["Parameters"] = ReadProcedureParameters(oConnection, sProcedureName);
            return oOutput;
        }

        public static ApiOutputWrap InspectProcedure(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            var oOutput = new ApiOutputWrap();
            var oLogisticSession = AppDataAccess.retrieveLegacyLoginSessionData(oSession);
            string sProcedureName = Get(oInput, "SPUsed").Trim();
            JObject oParameters = ParseObject(Get(oInput, "Parameters"));

            using var oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            oConnection.Open();
            EnsureConfiguredStoredProcedure(oConnection, sProcedureName);

            var aParameterMetadata = ReadProcedureParameters(oConnection, sProcedureName);
            oOutput.oDataOutPackets["Parameters"] = aParameterMetadata;

            using var oCommand = new SqlCommand(sProcedureName, oConnection)
            {
                CommandType = CommandType.StoredProcedure,
                CommandTimeout = 120
            };
            AddDeclaredParameters(oConnection, oCommand, oParameters,
                oLogisticSession.LoginBranch.Code ?? String.Empty,
                oLogisticSession.LoginUser.Code ?? String.Empty);

            using var oReader = oCommand.ExecuteReader();
            var aSchema = new List<Dictionary<string, object>>();
            int nResultIndex = 0;
            do
            {
                nResultIndex++;
                if (nResultIndex > MaxPreviewResultSets)
                    throw new InvalidOperationException($"Preview supports up to {MaxPreviewResultSets} result sets.");

                string sResultName = $"Result{nResultIndex}";
                var aColumns = ReadColumns(oReader);
                var aRows = ReadRows(oReader, MaxPreviewRowsPerResult, out int nTotalRows);
                oOutput.oDataOutPackets[sResultName] = aRows;
                aSchema.Add(new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase)
                {
                    ["Name"] = sResultName,
                    ["Index"] = nResultIndex,
                    ["RowCount"] = nTotalRows,
                    ["ReturnedRowCount"] = aRows.Count,
                    ["Columns"] = aColumns
                });
            } while (oReader.NextResult());

            oOutput.oDataOutPackets["Schema"] = aSchema;
            oOutput.Result = 1;
            return oOutput;
        }

        public static ApiOutputWrap GetPrintDocument(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            var oOutput = new ApiOutputWrap();
            var oLogisticSession = AppDataAccess.retrieveLegacyLoginSessionData(oSession);
            int nBranchRowId = ToInt(Get(oInput, "BranchRowID"), ToInt(oLogisticSession.LoginBranch.Code));
            string sClientName = Get(oInput, "ClientName").Trim().ToUpperInvariant();
            string sComponentId = Get(oInput, "ComponentID").Trim().ToUpperInvariant();

            if (String.IsNullOrWhiteSpace(sClientName)) sClientName = "STANDARD";
            if (String.IsNullOrWhiteSpace(sComponentId))
                throw new ArgumentException("Component ID is required.");

            using var oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            oConnection.Open();

            Dictionary<string, object>? oConfiguration;
            using (var oCommand = new SqlCommand("lgt_sp_getActivePrintConfiguration", oConnection))
            {
                oCommand.CommandType = CommandType.StoredProcedure;
                oCommand.Parameters.AddWithValue("@ComponentID", sComponentId);
                oCommand.Parameters.AddWithValue("@BranchRowID", nBranchRowId > 0 ? nBranchRowId : DBNull.Value);
                oCommand.Parameters.AddWithValue("@ClientName", sClientName);
                using var oReader = oCommand.ExecuteReader();
                oConfiguration = ReadRows(oReader).FirstOrDefault();
            }

            if (oConfiguration == null)
            {
                oOutput.Result = 0;
                oOutput.ErrorMsg = $"No active print configuration was found for '{sComponentId}'.";
                return oOutput;
            }

            string sProcedureName = Convert.ToString(oConfiguration["SPUsed"]) ?? String.Empty;
            EnsureConfiguredStoredProcedure(oConnection, sProcedureName);

            JObject oParameters = ParseObject(Get(oInput, "Parameters"));
            using (var oCommand = new SqlCommand(sProcedureName, oConnection))
            {
                oCommand.CommandType = CommandType.StoredProcedure;
                oCommand.CommandTimeout = 360;
                AddDeclaredParameters(oConnection, oCommand, oParameters,
                    oLogisticSession.LoginBranch.Code ?? String.Empty,
                    oLogisticSession.LoginUser.Code ?? String.Empty);

                using var oReader = oCommand.ExecuteReader();
                int nResultIndex = 0;
                do
                {
                    nResultIndex++;
                    oOutput.oDataOutPackets[$"Result{nResultIndex}"] = ReadRows(oReader);
                } while (oReader.NextResult());
            }

            oOutput.oDataOutPackets["Configuration"] = oConfiguration;
            oOutput.Result = 1;
            return oOutput;
        }

        private static ApiOutputWrap ExecuteConfigurationProcedure(
            string sProcedure, Dictionary<string, string> oInput, CoreSessionData oSession, bool lIncludeUser = false)
        {
            var oOutput = new ApiOutputWrap();
            var oLogisticSession = AppDataAccess.retrieveLegacyLoginSessionData(oSession);
            using var oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oCommand = new SqlCommand(sProcedure, oConnection) { CommandType = CommandType.StoredProcedure };

            foreach (var oPair in oInput)
            {
                if (String.Equals(oPair.Key, "Parameters", StringComparison.OrdinalIgnoreCase)) continue;
                oCommand.Parameters.AddWithValue("@" + oPair.Key, String.IsNullOrWhiteSpace(oPair.Value) ? DBNull.Value : oPair.Value);
            }

            if (lIncludeUser && !oCommand.Parameters.Contains("@ModifiedBy"))
                oCommand.Parameters.AddWithValue("@ModifiedBy", ToInt(oLogisticSession.LoginUser.Code));

            oConnection.Open();
            using var oReader = oCommand.ExecuteReader();
            int nIndex = 0;
            do
            {
                nIndex++;
                oOutput.oDataOutPackets[$"Result{nIndex}"] = ReadRows(oReader);
            } while (oReader.NextResult());
            oOutput.Result = 1;
            return oOutput;
        }

        private static List<Dictionary<string, object>> ReadProcedureParameters(SqlConnection oConnection, string sProcedureName)
        {
            var aParameters = new List<Dictionary<string, object>>();
            using var oCommand = new SqlCommand(@"
                SELECT prm.parameter_id, prm.name, typ.name AS type_name,
                       prm.max_length, prm.precision, prm.scale, prm.is_output,
                       prm.has_default_value, prm.default_value, typ.is_table_type
                FROM sys.parameters prm
                JOIN sys.types typ ON typ.user_type_id = prm.user_type_id
                WHERE prm.object_id = OBJECT_ID(@ProcedureName)
                ORDER BY prm.parameter_id", oConnection);
            oCommand.Parameters.AddWithValue("@ProcedureName", sProcedureName);
            using var oReader = oCommand.ExecuteReader();
            while (oReader.Read())
            {
                aParameters.Add(new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase)
                {
                    ["Position"] = oReader.GetInt32(0),
                    ["Name"] = oReader.GetString(1).TrimStart('@'),
                    ["SqlName"] = oReader.GetString(1),
                    ["DataType"] = oReader.GetString(2),
                    ["MaxLength"] = oReader.GetInt16(3),
                    ["Precision"] = oReader.GetByte(4),
                    ["Scale"] = oReader.GetByte(5),
                    ["IsOutput"] = oReader.GetBoolean(6),
                    ["HasDefault"] = oReader.GetBoolean(7),
                    ["DefaultValue"] = oReader.IsDBNull(8) ? String.Empty : oReader.GetValue(8),
                    ["IsTableType"] = oReader.GetBoolean(9)
                });
            }
            return aParameters;
        }

        private static void AddDeclaredParameters(
            SqlConnection oConnection, SqlCommand oCommand, JObject oValues, string sBranch, string sUser)
        {
            var aParameters = new List<(string Name, string TypeName, bool IsTableType)>();
            using (var oMetadata = new SqlCommand(@"
                SELECT prm.name, typ.name, typ.is_table_type
                FROM sys.parameters prm
                JOIN sys.types typ ON typ.user_type_id = prm.user_type_id
                WHERE prm.object_id = OBJECT_ID(@ProcedureName) AND prm.is_output = 0
                ORDER BY prm.parameter_id", oConnection))
            {
                oMetadata.Parameters.AddWithValue("@ProcedureName", oCommand.CommandText);
                using var oReader = oMetadata.ExecuteReader();
                while (oReader.Read())
                    aParameters.Add((oReader.GetString(0), oReader.GetString(1), oReader.GetBoolean(2)));
            }

            foreach (var oParameter in aParameters)
            {
                if (oParameter.IsTableType)
                    throw new InvalidOperationException($"Table-valued parameter '{oParameter.Name}' is not supported by the print designer.");

                string sKey = oParameter.Name.TrimStart('@');
                JToken? oToken = oValues.Properties()
                    .FirstOrDefault(p => String.Equals(p.Name, sKey, StringComparison.OrdinalIgnoreCase))?.Value;
                object oValue = oToken == null || oToken.Type == JTokenType.Null
                    ? DBNull.Value
                    : oToken is JValue oScalar ? oScalar.Value! : oToken.ToString(Formatting.None);

                if (oToken == null && sKey.Equals("nLoginBranch", StringComparison.OrdinalIgnoreCase)) oValue = sBranch;
                if (oToken == null && sKey.Equals("nLoginUser", StringComparison.OrdinalIgnoreCase)) oValue = sUser;

                var oSqlParameter = oCommand.Parameters.AddWithValue(oParameter.Name, oValue);
                if (oParameter.TypeName == "date" || oParameter.TypeName.StartsWith("datetime", StringComparison.OrdinalIgnoreCase))
                    oSqlParameter.SqlDbType = oParameter.TypeName == "date" ? SqlDbType.Date : SqlDbType.DateTime2;
            }
        }

        private static List<Dictionary<string, object>> ReadColumns(SqlDataReader oReader)
        {
            var aColumns = new List<Dictionary<string, object>>();
            for (int i = 0; i < oReader.FieldCount; i++)
            {
                aColumns.Add(new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase)
                {
                    ["Name"] = oReader.GetName(i),
                    ["DataType"] = oReader.GetDataTypeName(i),
                    ["Position"] = i
                });
            }
            return aColumns;
        }

        private static void EnsureConfiguredStoredProcedure(SqlConnection oConnection, string sProcedureName)
        {
            if (String.IsNullOrWhiteSpace(sProcedureName) || sProcedureName.Length > 256)
                throw new ArgumentException("A stored procedure name is required.");
            using var oCommand = new SqlCommand(
                "SELECT COUNT(1) FROM sys.procedures WHERE object_id = OBJECT_ID(@Name)", oConnection);
            oCommand.Parameters.AddWithValue("@Name", sProcedureName);
            if (Convert.ToInt32(oCommand.ExecuteScalar()) != 1)
                throw new InvalidOperationException("The configured print data procedure is invalid or unavailable.");
        }

        private static void ValidateTemplate(string sTemplate)
        {
            if (String.IsNullOrWhiteSpace(sTemplate))
                throw new ArgumentException("HTML template is required.");
            if (sTemplate.Length > MaxTemplateCharacters)
                throw new ArgumentException("HTML template cannot exceed 2 MB.");
            if (UnsafeTemplatePattern.IsMatch(sTemplate))
                throw new ArgumentException("The template contains unsafe HTML, script, event, external stylesheet, or CSS content.");
        }

        private static List<Dictionary<string, object>> ReadRows(SqlDataReader oReader) =>
            ReadRows(oReader, Int32.MaxValue, out _);

        private static List<Dictionary<string, object>> ReadRows(
            SqlDataReader oReader, int nMaximumRows, out int nTotalRows)
        {
            var aRows = new List<Dictionary<string, object>>();
            nTotalRows = 0;
            while (oReader.Read())
            {
                nTotalRows++;
                if (aRows.Count >= nMaximumRows) continue;
                var oRow = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
                for (int i = 0; i < oReader.FieldCount; i++)
                    oRow[oReader.GetName(i)] = oReader.IsDBNull(i) ? String.Empty : oReader.GetValue(i);
                aRows.Add(oRow);
            }
            return aRows;
        }

        private static JObject ParseObject(string sJson)
        {
            if (String.IsNullOrWhiteSpace(sJson)) return new JObject();
            try { return JObject.Parse(sJson); }
            catch (JsonException) { throw new ArgumentException("Stored-procedure parameters must be a valid JSON object."); }
        }

        private static string Get(Dictionary<string, string> oInput, string sKey) =>
            oInput.FirstOrDefault(p => String.Equals(p.Key, sKey, StringComparison.OrdinalIgnoreCase)).Value ?? String.Empty;

        private static int ToInt(string? sValue, int nDefault = 0) =>
            Int32.TryParse(sValue, out int nValue) ? nValue : nDefault;
    }
}
