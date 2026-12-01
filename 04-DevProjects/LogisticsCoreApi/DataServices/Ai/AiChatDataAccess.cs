using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.ExternalDataServices;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;

namespace LogisticsCoreApi.DataServices.Ai
{
    /// <summary>The server-resolved caller identity. NEVER built from client-supplied ids.</summary>
    public sealed class AiUserScope
    {
        public string ClientCode { get; set; } = "";
        public string UserCode { get; set; } = "";
        public string UserName { get; set; } = "";
        public string BranchCode { get; set; } = "";
        public string DepartmentCode { get; set; } = "";
        public string FinancialYearCode { get; set; } = "";
        public string FinancialYear { get; set; } = "";
        /// <summary>TBL_ACCESS_CLASS.row_id of the user's role (from LoginUserAccessClass.Code). "" when none.</summary>
        public string AccessClassId { get; set; } = "";
        public string RoleTitle { get; set; } = "";
        public bool IsValid => !string.IsNullOrEmpty(UserCode);
    }

    /// <summary>
    /// Data access for AI config + chat. All DB work runs against the instance's client DB
    /// (RafaiWFOrmConfig.Main_MSSQL_Conn) - one API deployment per client, so "client DB" is this
    /// instance's database, exactly like every other DataAccess class here.
    ///
    /// Config is read through the existing app-variable mechanism (UtilityDataAccess.getAppVariables);
    /// chat uses the lgt_sp_ai_* procedures from 05-SqlScripts/ai-platform/ai-platform-schema.sql.
    /// Every chat proc is scoped by @UserCode, so a user can only ever touch their own conversations.
    /// </summary>
    public static class AiChatDataAccess
    {
        private const string CONFIG_VAR_NAME = "AI_FEATURE_CONFIG";
        private static string Conn => RafaiWFOrmConfig.Main_MSSQL_Conn;

        // ---- identity -------------------------------------------------------------------------

        /// <summary>
        /// Resolves the user from the SERVER-SIDE session (keyed by the validated
        /// CoreSessionData), not from request fields a client could forge. Falls back to the
        /// dispatcher-attached LogisticSessionData only if the stored session is unavailable.
        /// </summary>
        public static AiUserScope resolveUserScope(CoreSessionData oCore, LogisticSessionData oLogisticFromRequest, HttpContext oHttpContext)
        {
            LogisticSessionData? oSession = null;
            try { oSession = AppDataAccess.retrieveLegacyLoginSessionData(oCore); }
            catch (Exception ex) { ApiLogService.writeApiLog(LogType.Debug, "AiChatDataAccess.resolveUserScope", ex.Message); }

            oSession ??= oLogisticFromRequest;

            var scope = new AiUserScope
            {
                UserCode = oSession?.LoginUser?.Code ?? "",
                UserName = oSession?.LoginUser?.Text ?? "",
                BranchCode = oSession?.LoginBranch?.Code ?? "",
                DepartmentCode = oSession?.LoginDept?.Code ?? "",
                FinancialYearCode = oSession?.FinancialYearObj?.Code ?? "",
                FinancialYear = oSession?.FinancialYear ?? "",
                AccessClassId = oSession?.LoginUserAccessClass?.Code ?? "",
                RoleTitle = oSession?.LoginUserAccessClass?.Text ?? "",
                ClientCode = oSession?.LoginAccount?.Text ?? "",
            };
            if (!scope.IsValid)
                throw new InvalidOperationException("No authenticated user in session for AI request.");
            return scope;
        }

        // ---- config ---------------------------------------------------------------------------

        /// <summary>
        /// Returns the client's AI config as the envelope the mobile AiFeatureConfigService expects:
        /// { "status": true, "clientCode": "..", "ai": { ... } }. Source: app-variable
        /// AI_FEATURE_CONFIG (TBL_APP_CONFIG_VAR). Missing/blank/invalid => master switch OFF.
        /// </summary>
        public static string getAiFeatureConfigJson(AiUserScope scope)
        {
            string storedJson = "";
            try
            {
                Dictionary<string, string> vars = UtilityDataAccess.getAppVariables(CONFIG_VAR_NAME);
                if (vars != null && vars.TryGetValue(CONFIG_VAR_NAME, out string? v)) storedJson = v ?? "";
            }
            catch (Exception ex) { ApiLogService.writeApiLog(LogType.Debug, "AiChatDataAccess.getAiFeatureConfigJson", ex.Message); }

            JObject ai;
            try { ai = string.IsNullOrWhiteSpace(storedJson) ? defaultAiConfig() : JObject.Parse(storedJson); }
            catch { ai = defaultAiConfig(); }

            // Role (access-class) layer: further restrict features for THIS user's role.
            applyRoleGating(ai, scope);

            var envelope = new JObject
            {
                ["status"] = true,
                ["clientCode"] = scope.ClientCode,
                ["ai"] = ai,
            };
            return envelope.ToString(Formatting.None);
        }

        /// <summary>
        /// Maps an AI feature key to the Tbl_Mobile_FeaturesAccess.Features name that gates it per
        /// access class. A feature with no row here is unrestricted by role (client config applies).
        /// </summary>
        private static readonly Dictionary<string, string> RoleGateFeature = new(StringComparer.OrdinalIgnoreCase)
        {
            ["chatAssistant"] = "AiChat",
            ["documentScanner"] = "AiScan",
        };

        /// <summary>
        /// Turns OFF any client-enabled feature the user's role is not allowed, using the existing
        /// mobile feature-access table (Tbl_Mobile_FeaturesAccess: Features -> comma list of
        /// TBL_ACCESS_CLASS.row_id). No row for a feature, or a list of "0"/empty, means no role
        /// restriction. This never ENABLES anything the client config left off.
        /// </summary>
        private static void applyRoleGating(JObject ai, AiUserScope scope)
        {
            if (ai["features"] is not JObject features) return;
            try
            {
                using var conn = new SqlConnection(Conn);
                conn.Open();
                foreach (var kv in RoleGateFeature)
                {
                    if (features[kv.Key] is not JObject node) continue;
                    if (node["enabled"]?.Type != JTokenType.Boolean || node["enabled"]!.Value<bool>() != true) continue;
                    string? allowList = readMobileFeatureAccess(conn, kv.Value);
                    if (allowList == null) continue;                 // no row -> unrestricted
                    if (!roleAllowed(allowList, scope.AccessClassId)) node["enabled"] = false;
                }
            }
            catch (Exception ex) { ApiLogService.writeApiLog(LogType.Debug, "AiChatDataAccess.applyRoleGating", ex.Message); }
        }

        private static string? readMobileFeatureAccess(SqlConnection conn, string featureName)
        {
            using var cmd = new SqlCommand("SELECT TOP 1 Features2Access_Class FROM Tbl_Mobile_FeaturesAccess WHERE Features=@f", conn);
            cmd.Parameters.AddWithValue("@f", featureName);
            object? v = cmd.ExecuteScalar();
            return v == null || v == DBNull.Value ? null : v.ToString();
        }

        private static bool roleAllowed(string allowList, string accessClassId)
        {
            var ids = allowList.Split(new[] { ',', '~' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(s => s.Trim()).Where(s => s.Length > 0).ToList();
            if (ids.Count == 0 || ids.Contains("0")) return true;     // unrestricted / catch-all
            return !string.IsNullOrEmpty(accessClassId) && ids.Contains(accessClassId);
        }

        private static JObject defaultAiConfig() => new JObject
        {
            ["enabled"] = false,
            ["assistantName"] = "WebTrans AI",
            ["features"] = new JObject(),
        };

        // ---- chat -----------------------------------------------------------------------------

        public static string getConversations(AiUserScope scope)
        {
            JArray rows = execReaderToJArray("lgt_sp_ai_get_conversations", cmd =>
                cmd.Parameters.AddWithValue("@UserCode", scope.UserCode));
            return rows.ToString(Formatting.None);
        }

        public static string createConversation(AiUserScope scope, string title)
        {
            JArray rows = execReaderToJArray("lgt_sp_ai_create_conversation", cmd =>
            {
                cmd.Parameters.AddWithValue("@UserCode", scope.UserCode);
                cmd.Parameters.AddWithValue("@BranchCode", (object?)scope.BranchCode ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Title", string.IsNullOrWhiteSpace(title) ? "New chat" : title);
            });
            return (rows.FirstOrDefault() as JObject)?.ToString(Formatting.None) ?? "{}";
        }

        public static string getMessages(AiUserScope scope, string conversationId, string before)
        {
            Guid cid = parseConversationId(conversationId);
            JArray rows = execReaderToJArray("lgt_sp_ai_get_messages", cmd =>
            {
                cmd.Parameters.AddWithValue("@UserCode", scope.UserCode);
                cmd.Parameters.AddWithValue("@ConversationId", cid);
                cmd.Parameters.AddWithValue("@BeforeId", long.TryParse(before, out long b) ? b : (object)DBNull.Value);
                cmd.Parameters.AddWithValue("@PageSize", 50);
            });
            return rows.ToString(Formatting.None);
        }

        public static string sendMessage(AiUserScope scope, string conversationId, string userMessage, IConfiguration? config, CoreSessionData core)
        {
            if (string.IsNullOrWhiteSpace(userMessage))
                throw new InvalidOperationException("Empty message.");
            Guid cid = parseConversationId(conversationId);

            // 1) persist the user turn (proc enforces ownership of the conversation).
            addMessage(scope, cid, "user", userMessage);

            // 2) build the model history from the stored conversation (oldest first).
            List<ChatTurn> history = loadHistory(scope, cid);

            // 3) ask Claude, with the WebTrans context + curated read-only tools (scoped to this user).
            IChatProvider provider = ChatProviderFactory.Create(config);
            if (!provider.IsConfigured())
                throw new InvalidOperationException("The assistant is not configured on the server.");
            string systemPrompt = AiContextBuilder.BuildSystemPrompt(scope);

            // Capture the last tool call that produced tabular rows, so the UI can render a
            // table / chart / export card alongside the narrative answer.
            JObject? resultData = null;
            ChatResult result = provider.CompleteWithToolsAsync(
                history, systemPrompt, AiTools.Definitions(),
                (toolName, inputJson) =>
                {
                    string res = AiTools.Execute(toolName, inputJson, scope, core);
                    JObject? extracted = AiTools.ExtractResult(res, toolName);
                    if (extracted != null) resultData = extracted;   // keep the latest tool with rows
                    return res;
                }
            ).GetAwaiter().GetResult();
            string replyText = string.IsNullOrWhiteSpace(result.Text) ? "(no response)" : result.Text;

            // 4) persist the assistant turn and return it.
            string replyId = addMessage(scope, cid, "assistant", replyText);

            // 5) flat audit log: one row per Q&A (user, question, answer). Never breaks the chat.
            logQuery(scope, cid, userMessage, replyText);

            var reply = new JObject
            {
                ["id"] = replyId,
                ["conversationId"] = conversationId,
                ["role"] = "assistant",
                ["content"] = replyText,
                ["createdAt"] = DateTime.UtcNow.ToString("o"),
                ["status"] = "done",
            };
            if (resultData != null) reply["data"] = resultData;
            return reply.ToString(Formatting.None);
        }

        public static void deleteConversation(AiUserScope scope, string conversationId)
        {
            Guid cid = parseConversationId(conversationId);
            using var conn = new SqlConnection(Conn);
            using var cmd = new SqlCommand("lgt_sp_ai_delete_conversation", conn) { CommandType = CommandType.StoredProcedure };
            cmd.Parameters.AddWithValue("@UserCode", scope.UserCode);
            cmd.Parameters.AddWithValue("@ConversationId", cid);
            conn.Open();
            cmd.ExecuteNonQuery();
        }

        // ---- helpers --------------------------------------------------------------------------

        /// <summary>
        /// Flat audit log (TBL_AI_QUERY_LOG): one row per question/answer with the user, so every
        /// query is traceable in a single table. Best-effort — a logging failure never fails the chat.
        /// </summary>
        private static void logQuery(AiUserScope scope, Guid conversationId, string question, string answer)
        {
            try
            {
                using var conn = new SqlConnection(Conn);
                using var cmd = new SqlCommand("lgt_sp_ai_log_query", conn) { CommandType = CommandType.StoredProcedure };
                cmd.Parameters.AddWithValue("@UserCode", (object?)scope.UserCode ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@UserName", (object?)scope.UserName ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@ClientCode", (object?)scope.ClientCode ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@BranchCode", (object?)scope.BranchCode ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@ConversationId", conversationId);
                cmd.Parameters.AddWithValue("@Question", (object?)question ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Answer", (object?)answer ?? DBNull.Value);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                ApiLogService.writeApiLog(LogType.Debug, "AiChatDataAccess.logQuery", ex.Message);
            }
        }

        private static string addMessage(AiUserScope scope, Guid conversationId, string role, string content)
        {
            using var conn = new SqlConnection(Conn);
            using var cmd = new SqlCommand("lgt_sp_ai_add_message", conn) { CommandType = CommandType.StoredProcedure };
            cmd.Parameters.AddWithValue("@UserCode", scope.UserCode);
            cmd.Parameters.AddWithValue("@ConversationId", conversationId);
            cmd.Parameters.AddWithValue("@Role", role);
            cmd.Parameters.AddWithValue("@Content", content);
            conn.Open();
            object? id = cmd.ExecuteScalar();
            return id?.ToString() ?? "";
        }

        private static List<ChatTurn> loadHistory(AiUserScope scope, Guid conversationId)
        {
            var turns = new List<ChatTurn>();
            JArray rows = execReaderToJArray("lgt_sp_ai_get_messages", cmd =>
            {
                cmd.Parameters.AddWithValue("@UserCode", scope.UserCode);
                cmd.Parameters.AddWithValue("@ConversationId", conversationId);
                cmd.Parameters.AddWithValue("@BeforeId", DBNull.Value);
                cmd.Parameters.AddWithValue("@PageSize", 30);
            });
            foreach (JObject row in rows.OfType<JObject>())
            {
                turns.Add(new ChatTurn
                {
                    Role = row["role"]?.ToString() == "assistant" ? "assistant" : "user",
                    Content = row["content"]?.ToString() ?? "",
                });
            }
            return turns;
        }

        private static Guid parseConversationId(string id)
        {
            if (!Guid.TryParse(id, out Guid g))
                throw new InvalidOperationException("Invalid conversation id.");
            return g;
        }

        /// <summary>Runs an SP and maps its single result set to a JSON array (column names as keys).</summary>
        private static JArray execReaderToJArray(string spName, Action<SqlCommand> addParams)
        {
            var arr = new JArray();
            using var conn = new SqlConnection(Conn);
            using var cmd = new SqlCommand(spName, conn) { CommandType = CommandType.StoredProcedure };
            addParams(cmd);
            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            while (reader.Read())
            {
                var obj = new JObject();
                for (int i = 0; i < reader.FieldCount; i++)
                {
                    string name = reader.GetName(i);
                    object value = reader.IsDBNull(i) ? "" : reader.GetValue(i);
                    obj[name] = value is DateTime dt
                        ? dt.ToString("o")
                        : JToken.FromObject(value?.ToString() ?? "");
                }
                arr.Add(obj);
            }
            return arr;
        }
    }
}
