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

namespace LogisticsCoreApi.DataServices.Printing
{
    public static class PrintConfigurationDataAccess
    {
        public static ApiOutputWrap GetConfigurationList(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            return ExecuteConfigurationProcedure("lgt_sp_getPrintConfigurationList", oInput, oSession);
        }

        public static ApiOutputWrap GetConfiguration(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            return ExecuteConfigurationProcedure("lgt_sp_getPrintConfiguration", oInput, oSession);
        }

        public static ApiOutputWrap SaveConfiguration(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            return ExecuteConfigurationProcedure("lgt_sp_savePrintConfiguration", oInput, oSession, true);
        }

        public static ApiOutputWrap GetPrintDocument(Dictionary<string, string> oInput, CoreSessionData oSession)
        {
            var oOutput = new ApiOutputWrap();
            var oLogisticSession = AppDataAccess.retrieveLegacyLoginSessionData(oSession);
            int nBranchRowId = ToInt(Get(oInput, "BranchRowID"), ToInt(oLogisticSession.LoginBranch.Code));
            string sClientName = Get(oInput, "ClientName").Trim().ToUpperInvariant();
            string sComponentId = Get(oInput, "ComponentID");

            if (String.IsNullOrWhiteSpace(sClientName)) sClientName = "DEFAULT";

            if (String.IsNullOrWhiteSpace(sComponentId))
                throw new ArgumentException("ComponentID is required.");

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
            if (!IsConfiguredStoredProcedure(oConnection, sProcedureName))
                throw new InvalidOperationException("The configured print data procedure is invalid or unavailable.");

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

        private static ApiOutputWrap ExecuteConfigurationProcedure(string sProcedure, Dictionary<string, string> oInput, CoreSessionData oSession, bool lIncludeUser = false)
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

        private static void AddDeclaredParameters(SqlConnection oConnection, SqlCommand oCommand, JObject oValues, string sBranch, string sUser)
        {
            var aParameters = new List<(string Name, string TypeName)>();
            using (var oMetadata = new SqlCommand(@"
                select prm.name, typ.name
                from sys.parameters prm
                join sys.types typ on typ.user_type_id = prm.user_type_id
                where prm.object_id = object_id(@ProcedureName) and prm.is_output = 0", oConnection))
            {
                oMetadata.Parameters.AddWithValue("@ProcedureName", oCommand.CommandText);
                using var oReader = oMetadata.ExecuteReader();
                while (oReader.Read()) aParameters.Add((oReader.GetString(0), oReader.GetString(1)));
            }

            foreach (var oParameter in aParameters)
            {
                string sKey = oParameter.Name.TrimStart('@');
                JToken? oToken = oValues.Properties().FirstOrDefault(p => String.Equals(p.Name, sKey, StringComparison.OrdinalIgnoreCase))?.Value;
                object oValue = oToken == null || oToken.Type == JTokenType.Null ? DBNull.Value : ((JValue)oToken).Value!;

                if (oToken == null && sKey.Equals("nLoginBranch", StringComparison.OrdinalIgnoreCase)) oValue = sBranch;
                if (oToken == null && sKey.Equals("nLoginUser", StringComparison.OrdinalIgnoreCase)) oValue = sUser;

                var oSqlParameter = oCommand.Parameters.AddWithValue(oParameter.Name, oValue);
                if (oParameter.TypeName == "date" || oParameter.TypeName.StartsWith("datetime"))
                    oSqlParameter.SqlDbType = oParameter.TypeName == "date" ? SqlDbType.Date : SqlDbType.DateTime2;
            }
        }

        private static bool IsConfiguredStoredProcedure(SqlConnection oConnection, string sProcedureName)
        {
            using var oCommand = new SqlCommand("select count(1) from sys.procedures where object_id = object_id(@Name)", oConnection);
            oCommand.Parameters.AddWithValue("@Name", sProcedureName);
            return Convert.ToInt32(oCommand.ExecuteScalar()) == 1;
        }

        private static List<Dictionary<string, object>> ReadRows(SqlDataReader oReader)
        {
            var aRows = new List<Dictionary<string, object>>();
            while (oReader.Read())
            {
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
            return JObject.Parse(sJson);
        }

        private static string Get(Dictionary<string, string> oInput, string sKey)
        {
            return oInput.FirstOrDefault(p => String.Equals(p.Key, sKey, StringComparison.OrdinalIgnoreCase)).Value ?? String.Empty;
        }

        private static int ToInt(string? sValue, int nDefault = 0) => Int32.TryParse(sValue, out int nValue) ? nValue : nDefault;
    }
}
