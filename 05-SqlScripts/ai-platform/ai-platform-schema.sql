/* ============================================================================
   AI Platform schema - client-wise AI config + AI chat
   Target: SQL Server. Run PER CLIENT DATABASE (each client has its own DB).
   Idempotent: safe to re-run.

   Part 1 - Centralized AI feature config (reuses the existing app-config-var table)
   Part 2 - Chat conversation + message tables
   Part 3 - Stored procedures used by LogisticsCoreApi.DataServices.Ai.AiChatDataAccess
   ============================================================================ */

SET NOCOUNT ON;

/* ---------------------------------------------------------------------------
   PART 1: AI feature config as ONE app-config-var row (structured JSON).
   The mobile AiFeatureConfigService reads this via LGT_AI/getAiConfig.
   Edit def_value to enable/disable features for THIS client - no APK release.
   Master switch is "ai.enabled"; a feature is only live when BOTH ai.enabled
   and its own enabled flag are true.
   --------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM TBL_APP_CONFIG_VAR WHERE var_name = 'AI_FEATURE_CONFIG')
BEGIN
    INSERT INTO TBL_APP_CONFIG_VAR (var_name, def_value, remark, createdate)
    VALUES (
        'AI_FEATURE_CONFIG',
        N'{
  "enabled": true,
  "assistantName": "WebTrans AI",
  "features": {
    "chatAssistant": { "enabled": true, "floatingButton": true, "chatHistory": true, "fileAttachment": false },
    "documentScanner": { "enabled": true, "autoCapture": true, "documentEnhancement": true, "fieldAutofill": true },
    "voiceAssistant": { "enabled": false },
    "aiLrCreation": { "enabled": false },
    "aiDocumentVerification": { "enabled": false },
    "aiAnalytics": { "enabled": false }
  }
}',
        'Centralized client-wise AI feature configuration (JSON). Master switch = enabled.',
        GETDATE()
    );
END
GO

/* ---------------------------------------------------------------------------
   PART 2: Chat tables. Conversations + messages are per user (user_code), so a
   user only ever sees their own history; the backend never trusts a client id.
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.TBL_AI_CONVERSATION', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_AI_CONVERSATION (
        conversation_id  UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_AI_CONV_ID DEFAULT NEWID(),
        user_code        VARCHAR(64)      NOT NULL,
        branch_code      VARCHAR(64)      NULL,
        title            NVARCHAR(200)    NOT NULL CONSTRAINT DF_AI_CONV_TITLE DEFAULT (N'New chat'),
        created_date     DATETIME         NOT NULL CONSTRAINT DF_AI_CONV_CREATED DEFAULT GETUTCDATE(),
        updated_date     DATETIME         NOT NULL CONSTRAINT DF_AI_CONV_UPDATED DEFAULT GETUTCDATE(),
        is_deleted       BIT              NOT NULL CONSTRAINT DF_AI_CONV_DEL DEFAULT (0),
        CONSTRAINT PK_AI_CONVERSATION PRIMARY KEY CLUSTERED (conversation_id)
    );
    CREATE INDEX IX_AI_CONV_USER ON dbo.TBL_AI_CONVERSATION (user_code, is_deleted, updated_date DESC);
END
GO

IF OBJECT_ID('dbo.TBL_AI_MESSAGE', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_AI_MESSAGE (
        message_id       BIGINT           IDENTITY(1,1) NOT NULL,
        conversation_id  UNIQUEIDENTIFIER NOT NULL,
        role             VARCHAR(16)       NOT NULL,   -- 'user' | 'assistant'
        content          NVARCHAR(MAX)     NOT NULL,
        created_date     DATETIME          NOT NULL CONSTRAINT DF_AI_MSG_CREATED DEFAULT GETUTCDATE(),
        CONSTRAINT PK_AI_MESSAGE PRIMARY KEY CLUSTERED (message_id),
        CONSTRAINT FK_AI_MSG_CONV FOREIGN KEY (conversation_id)
            REFERENCES dbo.TBL_AI_CONVERSATION (conversation_id) ON DELETE CASCADE,
        CONSTRAINT CK_AI_MSG_ROLE CHECK (role IN ('user','assistant'))
    );
    CREATE INDEX IX_AI_MSG_CONV ON dbo.TBL_AI_MESSAGE (conversation_id, message_id);
END
GO

/* ---------------------------------------------------------------------------
   PART 3: Stored procedures (names referenced by AiChatDataAccess).
   Every proc takes @UserCode and enforces ownership so cross-user access is
   impossible even if a conversation id is guessed.
   --------------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE dbo.lgt_sp_ai_get_conversations
    @UserCode VARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  conversation_id AS id,
            title,
            created_date    AS createdAt,
            updated_date    AS updatedAt
    FROM    dbo.TBL_AI_CONVERSATION
    WHERE   user_code = @UserCode AND is_deleted = 0
    ORDER BY updated_date DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_ai_create_conversation
    @UserCode   VARCHAR(64),
    @BranchCode VARCHAR(64) = NULL,
    @Title      NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id UNIQUEIDENTIFIER = NEWID();
    INSERT INTO dbo.TBL_AI_CONVERSATION (conversation_id, user_code, branch_code, title)
    VALUES (@id, @UserCode, @BranchCode, ISNULL(NULLIF(LTRIM(RTRIM(@Title)), N''), N'New chat'));
    SELECT conversation_id AS id, title, created_date AS createdAt, updated_date AS updatedAt
    FROM   dbo.TBL_AI_CONVERSATION WHERE conversation_id = @id;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_ai_get_messages
    @UserCode        VARCHAR(64),
    @ConversationId  UNIQUEIDENTIFIER,
    @BeforeId        BIGINT = NULL,
    @PageSize        INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.TBL_AI_CONVERSATION
                   WHERE conversation_id = @ConversationId AND user_code = @UserCode AND is_deleted = 0)
    BEGIN RAISERROR('Conversation not found for user.', 16, 1); RETURN; END

    SELECT * FROM (
        SELECT TOP (@PageSize)
               CAST(message_id AS VARCHAR(32)) AS id,
               conversation_id AS conversationId,
               role, content, created_date AS createdAt
        FROM   dbo.TBL_AI_MESSAGE
        WHERE  conversation_id = @ConversationId
          AND (@BeforeId IS NULL OR message_id < @BeforeId)
        ORDER BY message_id DESC
    ) q ORDER BY q.createdAt ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_ai_add_message
    @UserCode       VARCHAR(64),
    @ConversationId UNIQUEIDENTIFIER,
    @Role           VARCHAR(16),
    @Content        NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.TBL_AI_CONVERSATION
                   WHERE conversation_id = @ConversationId AND user_code = @UserCode AND is_deleted = 0)
    BEGIN RAISERROR('Conversation not found for user.', 16, 1); RETURN; END

    INSERT INTO dbo.TBL_AI_MESSAGE (conversation_id, role, content)
    VALUES (@ConversationId, @Role, @Content);

    UPDATE dbo.TBL_AI_CONVERSATION SET updated_date = GETUTCDATE()
    WHERE  conversation_id = @ConversationId;

    SELECT CAST(SCOPE_IDENTITY() AS VARCHAR(32)) AS id;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_ai_delete_conversation
    @UserCode       VARCHAR(64),
    @ConversationId UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.TBL_AI_CONVERSATION SET is_deleted = 1, updated_date = GETUTCDATE()
    WHERE  conversation_id = @ConversationId AND user_code = @UserCode;
END
GO

/* ---------------------------------------------------------------------------
   PART 4: Flat audit log — one row per Q&A, so every query a user asks and the
   answer the assistant gave are traceable in a SINGLE table (user, question,
   answer), independent of the conversation/message tables above. Append-only.
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.TBL_AI_QUERY_LOG', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_AI_QUERY_LOG (
        log_id           BIGINT           IDENTITY(1,1) NOT NULL,
        user_code        VARCHAR(64)      NULL,   -- the user's row_id / login code
        user_name        NVARCHAR(128)    NULL,
        client_code      VARCHAR(64)      NULL,
        branch_code      VARCHAR(64)      NULL,
        conversation_id  UNIQUEIDENTIFIER NULL,
        question         NVARCHAR(MAX)    NULL,   -- what the user asked
        answer           NVARCHAR(MAX)    NULL,   -- what the assistant replied
        created_date     DATETIME         NOT NULL CONSTRAINT DF_AI_LOG_CREATED DEFAULT GETUTCDATE(),
        CONSTRAINT PK_AI_QUERY_LOG PRIMARY KEY CLUSTERED (log_id)
    );
    CREATE INDEX IX_AI_LOG_USER ON dbo.TBL_AI_QUERY_LOG (user_code, created_date DESC);
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_ai_log_query
    @UserCode       VARCHAR(64)      = NULL,
    @UserName       NVARCHAR(128)    = NULL,
    @ClientCode     VARCHAR(64)      = NULL,
    @BranchCode     VARCHAR(64)      = NULL,
    @ConversationId UNIQUEIDENTIFIER = NULL,
    @Question       NVARCHAR(MAX)    = NULL,
    @Answer         NVARCHAR(MAX)    = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.TBL_AI_QUERY_LOG
        (user_code, user_name, client_code, branch_code, conversation_id, question, answer)
    VALUES
        (@UserCode, @UserName, @ClientCode, @BranchCode, @ConversationId, @Question, @Answer);
END
GO
