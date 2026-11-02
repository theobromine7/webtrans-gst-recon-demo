-- =============================================================================
-- App releases for ONE client (testing, staged rollout).  Run against WEBTRANS_API.  Safe to re-run.
--
--   TBL_APP_RELEASE.ClientCode   NULL (default, every existing row) = the release applies to every client, as before.
--                                'X' = only installs registered to client X see it (MINOR prompt / MAJOR block).
--   Sp_App_CheckUpdate           picks the newest live release / MAJOR among global rows + rows for the caller's client.
--   MIGRATIONQA                  a second registration code for the MIGRATIONTEST test client (same API, same DB, same
--                                logins). Register a phone with it to try MAJOR/MINOR updates without touching the
--                                MIGRATIONTEST installs (e.g. the Google Play reviewer).
-- =============================================================================
SET NOCOUNT ON;
GO

IF COL_LENGTH('dbo.TBL_APP_RELEASE', 'ClientCode') IS NULL
    ALTER TABLE dbo.TBL_APP_RELEASE ADD ClientCode varchar(64) NULL;
GO

ALTER PROCEDURE dbo.Sp_App_CheckUpdate
    @ClientCode  varchar(64),
    @InstallId   uniqueidentifier,
    @VersionCode int,
    @VersionName varchar(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- the registry spelling, so "a3UAT" and "A3uat" are recorded as one client
    SELECT TOP 1 @ClientCode = ClientCode FROM dbo.TBL_CLIENT WHERE ClientCode = @ClientCode;
    IF @@ROWCOUNT = 0 RETURN;

    DECLARE @now datetime = GETDATE();

    BEGIN TRAN;
    UPDATE dbo.TBL_APP_INSTALL WITH (UPDLOCK, SERIALIZABLE)
    SET    ClientCode = @ClientCode, VersionCode = @VersionCode, VersionName = @VersionName,
           LastSeenOn = @now, CheckCount = CheckCount + 1
    WHERE  InstallId = @InstallId;

    IF @@ROWCOUNT = 0
        INSERT dbo.TBL_APP_INSTALL (InstallId, ClientCode, VersionCode, VersionName, FirstSeenOn, LastSeenOn, CheckCount)
        VALUES (@InstallId, @ClientCode, @VersionCode, @VersionName, @now, @now, 1);

    UPDATE dbo.TBL_CLIENT
    SET    AppLastVersionCode = @VersionCode, AppLastVersionName = @VersionName, AppLastSeenOn = @now
    WHERE  ClientCode = @ClientCode;
    COMMIT;

    -- global releases (ClientCode NULL) plus releases aimed at this client only
    SELECT  latest.VersionCode  AS LatestVersionCode,
            latest.VersionName  AS LatestVersionName,
            latest.UpdateType   AS LatestUpdateType,
            latest.ReleaseNotes AS LatestReleaseNotes,
            major.VersionCode   AS MinRequiredVersionCode,
            major.VersionName   AS MinRequiredVersionName,
            major.ReleaseNotes  AS MajorReleaseNotes
    FROM    (SELECT 1 AS one) x
    OUTER APPLY (SELECT TOP 1 VersionCode, VersionName, UpdateType, ReleaseNotes
                 FROM dbo.TBL_APP_RELEASE
                 WHERE IsLive = 1 AND (ClientCode IS NULL OR ClientCode = @ClientCode)
                 ORDER BY VersionCode DESC) latest
    OUTER APPLY (SELECT TOP 1 VersionCode, VersionName, ReleaseNotes
                 FROM dbo.TBL_APP_RELEASE
                 WHERE IsLive = 1 AND UpdateType = 'MAJOR' AND (ClientCode IS NULL OR ClientCode = @ClientCode)
                 ORDER BY VersionCode DESC) major;
END
GO

-- MIGRATIONQA = exact copy of the MIGRATIONTEST registry row under a new code
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'MIGRATIONQA')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, StickerPrintJson, GAPI_PodUrl, AppVersion, ForceUpdate, IconUrl)
    SELECT 'MIGRATIONQA', ClientName, ServiceUrl, LogoImage, PodUrl, StickerPrintJson, GAPI_PodUrl, AppVersion, ForceUpdate, IconUrl
    FROM dbo.TBL_CLIENT WHERE ClientCode = 'MIGRATIONTEST';
GO
