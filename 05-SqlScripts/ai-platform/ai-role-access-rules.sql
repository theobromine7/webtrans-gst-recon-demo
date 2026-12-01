/* ============================================================================
   AI role (access-class) access rules  -  OPTIONAL, per client DB
   ----------------------------------------------------------------------------
   Two layers decide if a user sees an AI feature:
     1) CLIENT layer  : TBL_APP_CONFIG_VAR row AI_FEATURE_CONFIG  (is it available
        for the client at all).  See ai-platform-schema.sql.
     2) ROLE layer    : Tbl_Mobile_FeaturesAccess (this file) - which access
        classes (roles) may use each AI feature.

   Effective for a user = client feature ON  AND
        ( no role row for that feature  OR  user's access class is in the list ).

   Feature names the backend looks up (AiChatDataAccess.RoleGateFeature):
       AiChat  -> chatAssistant
       AiScan  -> documentScanner

   Tbl_Mobile_FeaturesAccess.Features2Access_Class = comma-separated
   TBL_ACCESS_CLASS.row_id values. A list of '0' (or empty) = no restriction.

   IMPORTANT: if you do NOT add a row for a feature, it stays open to every role
   (gated only by the client config). That is the dev/test default - leave this
   file UNRUN on Webtrans_NG_CTS so every role keeps full access while testing.

   To list this client's roles:
       SELECT row_id, title, user_role FROM TBL_ACCESS_CLASS WHERE status=1 ORDER BY title;
   ============================================================================ */

SET NOCOUNT ON;

/* ---- Example A: AI CHAT only for Admin -----------------------------------
   (Admin row_id 268435456 on this DB - confirm with the query above.) */
IF NOT EXISTS (SELECT 1 FROM Tbl_Mobile_FeaturesAccess WHERE Features='AiChat')
    INSERT INTO Tbl_Mobile_FeaturesAccess (Features, Features2Access_Class)
    VALUES ('AiChat', '268435456');
-- else: UPDATE Tbl_Mobile_FeaturesAccess SET Features2Access_Class='268435456' WHERE Features='AiChat';

/* ---- Example B: AI SCAN (Vision for LR) for Admin + booking roles ----------
   Admin 268435456, Br. Booking 268435481, Br.Booking & Accounts 268435479,
   new booking 268435502, BILLING 268435504  (confirm ids per client). */
IF NOT EXISTS (SELECT 1 FROM Tbl_Mobile_FeaturesAccess WHERE Features='AiScan')
    INSERT INTO Tbl_Mobile_FeaturesAccess (Features, Features2Access_Class)
    VALUES ('AiScan', '268435456,268435481,268435479,268435502,268435504');
-- else: UPDATE Tbl_Mobile_FeaturesAccess SET Features2Access_Class='268435456,268435481,268435479,268435502,268435504' WHERE Features='AiScan';

/* To REMOVE a restriction (reopen a feature to all roles), delete its row:
   DELETE FROM Tbl_Mobile_FeaturesAccess WHERE Features IN ('AiChat','AiScan'); */
