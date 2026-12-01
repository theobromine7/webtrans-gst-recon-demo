# AI Platform — client-wise config + AI chat

This describes the centralized AI configuration and the AI chat assistant, and the exact
contract between the Ionic app and the `LogisticsCoreApi` backend. The **frontend is built
and runnable now**; the backend pieces are reference scaffolds to wire next (see
"Backend wiring" below). Until the backend is live, a non-production dev fallback keeps the UI
fully usable.

## 1. Everything goes through the existing dispatcher

No new HTTP endpoints. All AI calls use the current `UiFlowDispatcher`:

```
POST {clientServiceUrl}api/UiFlowDispatcher/Main
{ ComponentId: "LGT_AI", FlowContext: "<context>", DataInPackets: {...}, CoreSessionData, LogisticSessionData }
```

`ComponentId = "LGT_AI"` is one backend component for **all** AI features. The user and client
are resolved **server-side** from the validated session (`CoreSessionData.SecurityToken` /
`LegacySessionId`) — the app never sends a trusted user id, so no user can read another's data.

### Contexts

| FlowContext | DataInPackets | Returns (DataOutPackets) |
|---|---|---|
| `getAiConfig` | `{}` | `AiConfig` — JSON config envelope (see §2) |
| `getConversations` | `{}` | `Conversations` — JSON array of `{id,title,createdAt,updatedAt}` |
| `createConversation` | `{ Title }` | `Conversation` — JSON object |
| `getMessages` | `{ ConversationId, Before? }` | `Messages` — JSON array of `{id,conversationId,role,content,createdAt}` |
| `sendMessage` | `{ ConversationId, Message }` | `Message` — assistant reply `{id,role:'assistant',content,createdAt}` |
| `deleteConversation` | `{ ConversationId }` | `Result >= 0` |

Values in `DataOutPackets` are JSON **strings** (same convention as the rest of the app).

## 2. Centralized config (Part B / D)

One JSON object per client, stored in the client DB as a `TBL_APP_CONFIG_VAR` row
(`var_name = 'AI_FEATURE_CONFIG'`), returned by `getAiConfig`:

```json
{
  "status": true,
  "clientCode": "CLIENT_A",
  "ai": {
    "enabled": true,
    "assistantName": "WebTrans AI",
    "features": {
      "chatAssistant":  { "enabled": true,  "floatingButton": true, "chatHistory": true, "fileAttachment": false },
      "documentScanner":{ "enabled": true,  "autoCapture": true, "documentEnhancement": true, "fieldAutofill": true },
      "voiceAssistant": { "enabled": false },
      "aiLrCreation":   { "enabled": false },
      "aiDocumentVerification": { "enabled": false },
      "aiAnalytics":    { "enabled": false }
    }
  }
}
```

Rules enforced by `AiFeatureConfigService` (frontend):

- `ai.enabled` is the **master switch** — no feature is live when it is `false`.
- Missing features/settings fall back to `AI_FEATURE_REGISTRY` defaults (all off).
- Config is loaded for the **active client only**, cached per client (Capacitor Preferences),
  and cleared on a client switch. It cannot be loaded → **AI stays off** (fail safe).

Adding a future feature = one entry in `src/framework/ai/ai-feature-registry.ts` (+ a JSON key).
No component code changes — pages call `aiConfig.isFeatureEnabled('<key>')`.

### Frontend map

| Concern | File |
|---|---|
| Config model | `src/framework/ai/ai-feature.model.ts` |
| Feature registry + defaults | `src/framework/ai/ai-feature-registry.ts` |
| Config service (load/clear/gate) | `src/framework/ai/ai-feature-config.service.ts` |
| Chat model | `src/framework/ai/chat/ai-chat.model.ts` |
| Chat service (dispatcher + dev fallback) | `src/framework/ai/chat/ai-chat.service.ts` |
| Markdown renderer | `src/framework/ai/chat/markdown.pipe.ts` |
| Floating launcher + config sync | `src/app/shared/ai/ai-launcher.component.ts` |
| Chat UI | `src/app/shared/ai/ai-chat.component.*` |
| Mount point | `src/app/app.component.html` (`<app-ai-launcher>`) |
| Scanner gating (existing AI) | `src/app/domain/home/home.page.*` (`documentScanner`) |

## 3. Backend wiring (to do)

1. **Register the component** in `AppGlobalConfigData.APP_COMPONENTS_LIST`:
   ```csharp
   new Component() { ComponentId = "LGT_AI",
       ApiDataServiceClass = "LogisticsCoreApi.DataServices.Ai.AiDataService", Active = true },
   ```
2. **Expose config** to the AI service in `Program.cs` startup:
   ```csharp
   LogisticsCoreApi.DataServices.Ai.AiRuntime.Configuration = builder.Configuration;
   ```
3. **Run SQL** `05-SqlScripts/ai-platform/ai-platform-schema.sql` in each client DB
   (creates the config row + chat tables + `lgt_sp_ai_*` procs).
4. **Wire the TODOs** in `AiChatDataAccess.cs` to those SPs (identity + Claude call are done).
5. **Config the key** — chat reuses the Anthropic key already set for Scan-to-Create CN:
   `Ai:Chat:ApiKey` (falls back to `Vision:Claude:ApiKey`), `Ai:Chat:Model` (default
   `claude-opus-5-5`). See `ExternalDataServices/ClaudeChatProvider.cs`.

Backend files added: `DataServices/Ai/AiDataService.cs`, `DataServices/Ai/AiChatDataAccess.cs`,
`ExternalDataServices/ClaudeChatProvider.cs`.

## 4. Security

- User/client resolved server-side from the session; never from request fields.
- Conversations are owned by `user_code`; every proc is ownership-checked.
- The Anthropic key stays on the server; the app only ever hits the dispatcher.
- Don't send customer/logistics PII to the model beyond the client's data policy.

## 5. Dev fallback

In non-production builds, `environment.aiDevConfig` seeds the config and a local
Preferences-backed chat store answers `sendMessage`, so the full UI (launcher, chat, history,
markdown, client toggles) works before the backend exists. Both are inert in production
(`environment.prod.ts` has no `aiDevConfig`), where the app fails safe to AI-off until the
backend answers. Remove the dev fallback once `LGT_AI` is live.
