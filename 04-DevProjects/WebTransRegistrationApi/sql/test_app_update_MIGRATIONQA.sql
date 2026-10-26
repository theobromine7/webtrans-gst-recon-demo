-- =============================================================================
-- Try the MINOR / MAJOR update screens on a phone registered with MIGRATIONQA.  Run against WEBTRANS_API.
-- Needs 004_app_release_client_scope.sql. The test rows use versionCodes 900/901 and ClientCode 'MIGRATIONQA', so
-- no other client (MIGRATIONTEST, A3uat, ...) ever sees them. Run ONE block at a time, then fully close and reopen the
-- app (it checks on every start; on resume only every 30 min).
-- =============================================================================

-- ---- 1. MINOR: the phone shows "Update available" with Update / Later ------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_RELEASE WHERE VersionCode = 900)
    INSERT dbo.TBL_APP_RELEASE (VersionCode, VersionName, UpdateType, ReleaseNotes, IsLive, LiveOn, ClientCode)
    VALUES (900, '9.0.0-test', 'MINOR', N'TEST minor update (only MIGRATIONQA).', 1, GETDATE(), 'MIGRATIONQA');

-- ---- 2. MAJOR: the phone shows the full-screen "Update required" block -----------------------------------------
-- IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_RELEASE WHERE VersionCode = 901)
--     INSERT dbo.TBL_APP_RELEASE (VersionCode, VersionName, UpdateType, ReleaseNotes, IsLive, LiveOn, ClientCode)
--     VALUES (901, '9.1.0-test', 'MAJOR', N'TEST mandatory update (only MIGRATIONQA).', 1, GETDATE(), 'MIGRATIONQA');

-- ---- 3. Clean up: the block lifts on the next app start ("Check again" works too) ------------------------------
-- DELETE FROM dbo.TBL_APP_RELEASE WHERE VersionCode IN (900, 901) AND ClientCode = 'MIGRATIONQA';

-- ---- What each client gets right now ---------------------------------------------------------------------------
SELECT VersionCode, VersionName, UpdateType, IsLive, ISNULL(ClientCode, '(all clients)') AS ForClient
FROM dbo.TBL_APP_RELEASE ORDER BY VersionCode;
