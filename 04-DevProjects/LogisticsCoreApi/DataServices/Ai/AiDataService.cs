using System;
using System.Collections.Generic;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using LogisticsCoreApi.DomainDesign;

namespace LogisticsCoreApi.DataServices.Ai
{
    /// <summary>
    /// LGT_AI - the single backend component for ALL AI features (config + chat), reached
    /// through the existing UiFlowDispatcher. Register it in
    /// AppGlobalConfigData.APP_COMPONENTS_LIST:
    ///
    ///   new Component() { ComponentId = "LGT_AI",
    ///       ApiDataServiceClass = "LogisticsCoreApi.DataServices.Ai.AiDataService", Active = true },
    ///
    /// Contexts (FlowContext) - the mobile AiFeatureConfigService / AiChatService call these:
    ///   getAiConfig          -> DataOutPackets["AiConfig"]      (JSON root AI config for this client)
    ///   getConversations     -> DataOutPackets["Conversations"] (JSON array)
    ///   createConversation   -> DataOutPackets["Conversation"]  (JSON object)
    ///   getMessages          -> DataOutPackets["Messages"]      (JSON array; supports paging)
    ///   sendMessage          -> DataOutPackets["Message"]       (assistant reply JSON object)
    ///   deleteConversation   -> Result (>= 0 ok)
    ///
    /// ISOLATION: the user + client are resolved SERVER-SIDE from the validated session
    /// (CoreSessionData.SecurityToken / LegacySessionId), never from a client-supplied id, so a
    /// user can only ever see their own conversations within their own client database.
    ///
    /// NOTE: This is the reference implementation to wire to the chat tables (see
    /// 05-SqlScripts/ai-platform/ai-platform-schema.sql). The data-access methods in
    /// AiChatDataAccess are marked TODO where the SP/ORM calls must be filled in.
    /// </summary>
    public class AiDataService : BaseUiDataServicesHandler
    {
        private static IConfiguration? Configuration => AiRuntime.Configuration;

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                // Resolve the caller's scope (client DB + user) from the validated session.
                AiUserScope oScope = AiChatDataAccess.resolveUserScope(oPostData.CoreSessionData!, oPostData.LogisticSessionData!, oHttpContext);

                switch (oPostData.FlowContext)
                {
                    case "getAiConfig":
                        oApiOutputWrap.DataOutPackets.Add("AiConfig",
                            AiChatDataAccess.getAiFeatureConfigJson(oScope));
                        break;

                    case "getConversations":
                        oApiOutputWrap.DataOutPackets.Add("Conversations",
                            AiChatDataAccess.getConversations(oScope));
                        break;

                    case "createConversation":
                        oApiOutputWrap.DataOutPackets.Add("Conversation",
                            AiChatDataAccess.createConversation(oScope, val(oPostData, "Title")));
                        break;

                    case "getMessages":
                        oApiOutputWrap.DataOutPackets.Add("Messages",
                            AiChatDataAccess.getMessages(oScope, val(oPostData, "ConversationId"), val(oPostData, "Before")));
                        break;

                    case "sendMessage":
                        oApiOutputWrap.DataOutPackets.Add("Message",
                            AiChatDataAccess.sendMessage(oScope, val(oPostData, "ConversationId"), val(oPostData, "Message"), Configuration, oPostData.CoreSessionData!));
                        break;

                    case "deleteConversation":
                        AiChatDataAccess.deleteConversation(oScope, val(oPostData, "ConversationId"));
                        oApiOutputWrap.Result = 1;
                        break;

                    default:
                        oApiOutputWrap.Result = -1;
                        oApiOutputWrap.ErrorMsg = "Unknown AI context: " + oPostData.FlowContext;
                        break;
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeApiLog(LogType.Debug, "AiDataService", oException.ToString());
                oApiOutputWrap = ApiResult.Failed(oException, "Error in AI Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }

        private static string val(ApiInputWrap oPostData, string key)
        {
            return (oPostData.DataInPackets != null && oPostData.DataInPackets.ContainsKey(key))
                ? oPostData.DataInPackets[key] ?? "" : "";
        }
    }

    /// <summary>
    /// Holds the server IConfiguration so the (parameterless, reflection-instantiated) data
    /// service can reach the Anthropic key. Set once at startup in Program.cs, next to the
    /// existing AppGlobalConfigData.initializeAppGlobalConfigurations call:
    ///     AiRuntime.Configuration = builder.Configuration;
    /// </summary>
    public static class AiRuntime
    {
        public static IConfiguration? Configuration { get; set; }
    }
}
