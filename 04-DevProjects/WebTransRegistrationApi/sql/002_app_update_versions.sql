-- =============================================================================
-- Mobile app MAJOR / MINOR updates.  Run against WEBTRANS_API (the common registry DB).  Safe to re-run.
--
--   TBL_APP_RELEASE   one row per app build (Android versionCode). The app is one APK shared by every client, so a
--                     release applies to all clients.
--                       UpdateType MAJOR -> mandatory: an installed version below the newest LIVE major is blocked
--                                           until the user updates.
--                       UpdateType MINOR -> optional: the user is offered the update once and may ignore it.
--                     IsLive = 1 ONLY after Google Play has finished publishing that version. A live MAJOR that Play
--                     does not serve yet would block every user with no way to update.
--   TBL_APP_INSTALL   one row per app install (random InstallId generated on the device, no personal data):
--                     which client it is registered to, which version it runs, when it was last seen.
--   TBL_CLIENT        + AppLastVersionCode / AppLastVersionName / AppLastSeenOn: the version that last checked in for
--                     that client (quick glance; the view below has the full picture).
--   VW_CLIENT_APP_VERSIONS  per client and version: installs, installs active in the last 30 days, last seen.
--   Sp_App_CheckUpdate      called by POST /api/v1/app/update-check: records the report, returns the release info.
--
-- The legacy columns TBL_CLIENT.AppVersion / ForceUpdate are left alone (the old app and the registration
-- response still read them).
-- =============================================================================
SET NOCOUNT ON;
GO

IF OBJECT_ID('dbo.TBL_APP_RELEASE', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_APP_RELEASE
    (
        VersionCode   int            NOT NULL,
        VersionName   varchar(20)    NOT NULL,
        UpdateType    varchar(5)     NOT NULL,
        ReleaseNotes  nvarchar(1000) NULL,
        IsLive        bit            NOT NULL CONSTRAINT DF_TBL_APP_RELEASE_IsLive DEFAULT (0),
        BuiltOn       datetime       NOT NULL CONSTRAINT DF_TBL_APP_RELEASE_BuiltOn DEFAULT (GETDATE()),
        LiveOn        datetime       NULL,
        CONSTRAINT PK_TBL_APP_RELEASE PRIMARY KEY CLUSTERED (VersionCode),
        CONSTRAINT CK_TBL_APP_RELEASE_UpdateType CHECK (UpdateType IN ('MAJOR', 'MINOR'))
    );
    PRINT 'created TBL_APP_RELEASE';
END
GO

IF OBJECT_ID('dbo.TBL_APP_INSTALL', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_APP_INSTALL
    (
        InstallId    uniqueidentifier NOT NULL,
        ClientCode   varchar(64)      NOT NULL,
        VersionCode  int              NOT NULL,
        VersionName  varchar(20)      NULL,
        FirstSeenOn  datetime         NOT NULL CONSTRAINT DF_TBL_APP_INSTALL_FirstSeenOn DEFAULT (GETDATE()),
        LastSeenOn   datetime         NOT NULL CONSTRAINT DF_TBL_APP_INSTALL_LastSeenOn DEFAULT (GETDATE()),
        CheckCount   int              NOT NULL CONSTRAINT DF_TBL_APP_INSTALL_CheckCount DEFAULT (1),
        CONSTRAINT PK_TBL_APP_INSTALL PRIMARY KEY CLUSTERED (InstallId)
    );
    CREATE INDEX IX_TBL_APP_INSTALL_Client ON dbo.TBL_APP_INSTALL (ClientCode, VersionCode) INCLUDE (LastSeenOn);
    PRINT 'created TBL_APP_INSTALL';
END
GO

IF COL_LENGTH('dbo.TBL_CLIENT', 'AppLastVersionCode') IS NULL ALTER TABLE dbo.TBL_CLIENT ADD AppLastVersionCode int NULL;
IF COL_LENGTH('dbo.TBL_CLIENT', 'AppLastVersionName') IS NULL ALTER TABLE dbo.TBL_CLIENT ADD AppLastVersionName varchar(20) NULL;
IF COL_LENGTH('dbo.TBL_CLIENT', 'AppLastSeenOn') IS NULL ALTER TABLE dbo.TBL_CLIENT ADD AppLastSeenOn datetime NULL;
GO

IF OBJECT_ID('dbo.VW_CLIENT_APP_VERSIONS', 'V') IS NOT NULL DROP VIEW dbo.VW_CLIENT_APP_VERSIONS;
GO
CREATE VIEW dbo.VW_CLIENT_APP_VERSIONS
AS
SELECT  i.ClientCode,
        c.ClientName,
        i.VersionCode,
        MAX(i.VersionName)                                                         AS VersionName,
        r.UpdateType,
        COUNT(*)                                                                   AS Installs,
        SUM(CASE WHEN i.LastSeenOn >= DATEADD(DAY, -30, GETDATE()) THEN 1 ELSE 0 END) AS ActiveLast30Days,
        MAX(i.LastSeenOn)                                                          AS LastSeenOn
FROM    dbo.TBL_APP_INSTALL i
LEFT JOIN dbo.TBL_CLIENT      c ON c.ClientCode  = i.ClientCode
LEFT JOIN dbo.TBL_APP_RELEASE r ON r.VersionCode = i.VersionCode
GROUP BY i.ClientCode, c.ClientName, i.VersionCode, r.UpdateType;
GO

IF OBJECT_ID('dbo.Sp_App_CheckUpdate', 'P') IS NOT NULL DROP PROCEDURE dbo.Sp_App_CheckUpdate;
GO
/*
   Records that an install of @ClientCode runs @VersionCode, then returns ONE row:
     LatestVersionCode / LatestVersionName / LatestUpdateType / LatestReleaseNotes   newest live release
     MinRequiredVersionCode / MinRequiredVersionName                                  newest live MAJOR (NULL if none)
     MajorReleaseNotes                                                                notes of that MAJOR
   Returns NO row when @ClientCode is not a registered client (nothing is recorded then).
*/
CREATE PROCEDURE dbo.Sp_App_CheckUpdate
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

    SELECT  latest.VersionCode  AS LatestVersionCode,
            latest.VersionName  AS LatestVersionName,
            latest.UpdateType   AS LatestUpdateType,
            latest.ReleaseNotes AS LatestReleaseNotes,
            major.VersionCode   AS MinRequiredVersionCode,
            major.VersionName   AS MinRequiredVersionName,
            major.ReleaseNotes  AS MajorReleaseNotes
    FROM    (SELECT 1 AS one) x
    OUTER APPLY (SELECT TOP 1 VersionCode, VersionName, UpdateType, ReleaseNotes
                 FROM dbo.TBL_APP_RELEASE WHERE IsLive = 1 ORDER BY VersionCode DESC) latest
    OUTER APPLY (SELECT TOP 1 VersionCode, VersionName, ReleaseNotes
                 FROM dbo.TBL_APP_RELEASE WHERE IsLive = 1 AND UpdateType = 'MAJOR' ORDER BY VersionCode DESC) major;
END
GO

-- ---- seed: the builds already shipped (see 08-NG-Ionic-Project/WebTrans-App/app-versions.json) --------------------
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_RELEASE WHERE VersionCode = 1)
    INSERT dbo.TBL_APP_RELEASE (VersionCode, VersionName, UpdateType, ReleaseNotes, IsLive, LiveOn)
    VALUES (1, '1.0.0', 'MAJOR', N'Baseline release (no in-app update checks).', 1, GETDATE());
GO

-- ---- useful queries ---------------------------------------------------------------------------------------------
-- Which client is on which version:      SELECT * FROM dbo.VW_CLIENT_APP_VERSIONS ORDER BY ClientCode, VersionCode;
-- Quick glance per client:               SELECT ClientCode, AppLastVersionName, AppLastSeenOn FROM dbo.TBL_CLIENT;
-- Make a release live (after Play):      UPDATE dbo.TBL_APP_RELEASE SET IsLive = 1, LiveOn = GETDATE() WHERE VersionCode = <n>;
-- Withdraw a release (e.g. bad build):   UPDATE dbo.TBL_APP_RELEASE SET IsLive = 0 WHERE VersionCode = <n>;



-- select * from TBL_APP_RELEASE
-- select * from TBL_APP_INSTALL
-- select * from VW_CLIENT_APP_VERSIONS


