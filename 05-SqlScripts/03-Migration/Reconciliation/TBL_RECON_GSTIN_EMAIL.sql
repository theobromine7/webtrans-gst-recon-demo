/* ============================================================================
   GST Reconciliation - Phase 2 additive migration
   ----------------------------------------------------------------------------
   Adds:
     - multiple GSTIN registrations per client company
     - our_gstin on reconciliation match rows and vendor follow-up rows
     - vendor email contacts
     - email follow-up audit log

   Additive only: no existing business table is altered or deleted.
   Safe to run repeatedly.
   ========================================================================== */

SET NOCOUNT ON;
GO

/* --------------------------------------------------------------------------
   Sequences
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_GST_REGISTRATION')
    CREATE SEQUENCE seq_RECON_GST_REGISTRATION AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_VENDOR_CONTACT')
    CREATE SEQUENCE seq_RECON_VENDOR_CONTACT AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_EMAIL_LOG')
    CREATE SEQUENCE seq_RECON_EMAIL_LOG AS INT START WITH 1 INCREMENT BY 1;
GO

/* --------------------------------------------------------------------------
   GSTIN registrations belonging to a client company
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GST_REGISTRATION', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_GST_REGISTRATION
    (
        row_id              INT           NOT NULL CONSTRAINT PK_TBL_RECON_GST_REGISTRATION PRIMARY KEY
                                          CONSTRAINT DF_TBL_RECON_GST_REGISTRATION_ID DEFAULT (NEXT VALUE FOR seq_RECON_GST_REGISTRATION),
        company2bus_acc     INT           NOT NULL,
        gstin               VARCHAR(20)   NOT NULL,
        legal_name          VARCHAR(250)  NULL,
        trade_name          VARCHAR(250)  NULL,
        state_code          VARCHAR(2)    NULL,
        is_default          BIT           NOT NULL CONSTRAINT DF_TBL_RECON_GST_REGISTRATION_DEFAULT DEFAULT (0),
        active              BIT           NOT NULL CONSTRAINT DF_TBL_RECON_GST_REGISTRATION_ACTIVE DEFAULT (1),
        create_date         DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_GST_REGISTRATION_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date         DATETIME2     NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_TBL_RECON_GST_REGISTRATION_COMPANY_GSTIN' AND object_id = OBJECT_ID('TBL_RECON_GST_REGISTRATION'))
    CREATE UNIQUE INDEX UX_TBL_RECON_GST_REGISTRATION_COMPANY_GSTIN
        ON TBL_RECON_GST_REGISTRATION (company2bus_acc, gstin);
GO

/* --------------------------------------------------------------------------
   GSTIN context on match rows and vendor follow-up
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GST_MATCH', 'U') IS NOT NULL
   AND COL_LENGTH('TBL_RECON_GST_MATCH', 'our_gstin') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD our_gstin VARCHAR(20) NULL;
GO
IF OBJECT_ID('TBL_RECON_GST_MATCH', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_MATCH_GSTIN' AND object_id = OBJECT_ID('TBL_RECON_GST_MATCH'))
    CREATE INDEX IX_TBL_RECON_GST_MATCH_GSTIN
        ON TBL_RECON_GST_MATCH (company2bus_acc, our_gstin, match_scope, return_period);
GO
IF OBJECT_ID('TBL_RECON_VENDOR_FOLLOWUP', 'U') IS NOT NULL
   AND COL_LENGTH('TBL_RECON_VENDOR_FOLLOWUP', 'our_gstin') IS NULL
    ALTER TABLE TBL_RECON_VENDOR_FOLLOWUP ADD our_gstin VARCHAR(20) NULL;
GO

/* --------------------------------------------------------------------------
   Supplier email contacts (per client company + supplier GSTIN)
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_VENDOR_CONTACT', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_VENDOR_CONTACT
    (
        row_id              INT           NOT NULL CONSTRAINT PK_TBL_RECON_VENDOR_CONTACT PRIMARY KEY
                                          CONSTRAINT DF_TBL_RECON_VENDOR_CONTACT_ID DEFAULT (NEXT VALUE FOR seq_RECON_VENDOR_CONTACT),
        company2bus_acc     INT           NOT NULL,
        supplier_gstin      VARCHAR(20)   NOT NULL,
        supplier_name       VARCHAR(250)  NULL,
        contact_name        VARCHAR(200)  NULL,
        email_to            VARCHAR(1000) NULL,
        email_cc            VARCHAR(1000) NULL,
        active              BIT           NOT NULL CONSTRAINT DF_TBL_RECON_VENDOR_CONTACT_ACTIVE DEFAULT (1),
        create_date         DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_VENDOR_CONTACT_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date         DATETIME2     NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_TBL_RECON_VENDOR_CONTACT_COMPANY_GSTIN' AND object_id = OBJECT_ID('TBL_RECON_VENDOR_CONTACT'))
    CREATE UNIQUE INDEX UX_TBL_RECON_VENDOR_CONTACT_COMPANY_GSTIN
        ON TBL_RECON_VENDOR_CONTACT (company2bus_acc, supplier_gstin);
GO

/* --------------------------------------------------------------------------
   Email follow-up audit log
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_EMAIL_LOG', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_EMAIL_LOG
    (
        row_id              INT           NOT NULL CONSTRAINT PK_TBL_RECON_EMAIL_LOG PRIMARY KEY
                                          CONSTRAINT DF_TBL_RECON_EMAIL_LOG_ID DEFAULT (NEXT VALUE FOR seq_RECON_EMAIL_LOG),
        company2bus_acc     INT           NOT NULL,
        our_gstin           VARCHAR(20)   NULL,
        return_period       VARCHAR(7)    NULL,
        supplier_gstin      VARCHAR(20)   NULL,
        supplier_name       VARCHAR(250)  NULL,
        email_to            VARCHAR(1000) NULL,
        email_cc            VARCHAR(1000) NULL,
        subject             VARCHAR(500)  NULL,
        template_code       VARCHAR(50)   NULL,
        invoice_count       INT           NOT NULL CONSTRAINT DF_TBL_RECON_EMAIL_LOG_COUNT DEFAULT (0),
        invoice_numbers     NVARCHAR(MAX) NULL,
        body_html           NVARCHAR(MAX) NULL,
        provider            VARCHAR(20)   NULL,
        status              VARCHAR(20)   NOT NULL,
        error_message       NVARCHAR(2000) NULL,
        sent_by             INT           NULL,
        sent_on             DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_EMAIL_LOG_SENTON DEFAULT (SYSUTCDATETIME()),
        create_date         DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_EMAIL_LOG_CRDATE DEFAULT (SYSUTCDATETIME())
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_EMAIL_LOG_FILTER' AND object_id = OBJECT_ID('TBL_RECON_EMAIL_LOG'))
    CREATE INDEX IX_TBL_RECON_EMAIL_LOG_FILTER
        ON TBL_RECON_EMAIL_LOG (company2bus_acc, our_gstin, return_period, supplier_gstin, sent_on);
GO

/* --------------------------------------------------------------------------
   Seed registrations from existing company / reconciliation desk data
   -------------------------------------------------------------------------- */
INSERT INTO TBL_RECON_GST_REGISTRATION
    (company2bus_acc, gstin, legal_name, state_code, is_default, active)
SELECT
    src.company2bus_acc,
    UPPER(LTRIM(RTRIM(src.gstin))),
    MAX(ISNULL(src.legal_name, '')),
    LEFT(UPPER(LTRIM(RTRIM(src.gstin))), 2),
    CAST(1 AS BIT),
    CAST(1 AS BIT)
FROM
(
    SELECT company2bus_acc, gstin, '' AS legal_name
    FROM TBL_RECON_BOOK_DOC
    WHERE ISNULL(gstin, '') <> ''
    UNION ALL
    SELECT company2bus_acc, our_gstin, ''
    FROM TBL_RECON_GST_DOC
    WHERE ISNULL(our_gstin, '') <> ''
    UNION ALL
    SELECT company2bus_acc, our_gstin, ''
    FROM TBL_RECON_GSTR3B_SUMMARY
    WHERE ISNULL(our_gstin, '') <> ''
) src
WHERE NOT EXISTS
(
    SELECT 1 FROM TBL_RECON_GST_REGISTRATION r
    WHERE r.company2bus_acc = src.company2bus_acc
      AND r.gstin = UPPER(LTRIM(RTRIM(src.gstin)))
)
GROUP BY src.company2bus_acc, UPPER(LTRIM(RTRIM(src.gstin)));
GO

/* Also pick up the company master GSTIN when available (TBL_BUS_ACC). */
IF OBJECT_ID('TBL_BUS_ACC', 'U') IS NOT NULL
BEGIN
    IF COL_LENGTH('TBL_BUS_ACC', 'GST_NO') IS NOT NULL
    BEGIN
        EXEC(N'
            INSERT INTO TBL_RECON_GST_REGISTRATION
                (company2bus_acc, gstin, legal_name, state_code, is_default, active)
            SELECT ba.row_id, UPPER(LTRIM(RTRIM(ba.GST_NO))), ISNULL(ba.name, ''''),
                   LEFT(UPPER(LTRIM(RTRIM(ba.GST_NO))), 2), 1, 1
            FROM TBL_BUS_ACC ba
            WHERE ISNULL(ba.GST_NO, '''') <> ''''
              AND NOT EXISTS
              (
                  SELECT 1 FROM TBL_RECON_GST_REGISTRATION r
                  WHERE r.company2bus_acc = ba.row_id
                    AND r.gstin = UPPER(LTRIM(RTRIM(ba.GST_NO)))
              );
        ');
    END
    ELSE IF COL_LENGTH('TBL_BUS_ACC', 'gstin') IS NOT NULL
    BEGIN
        EXEC(N'
            INSERT INTO TBL_RECON_GST_REGISTRATION
                (company2bus_acc, gstin, legal_name, state_code, is_default, active)
            SELECT ba.row_id, UPPER(LTRIM(RTRIM(ba.gstin))), ISNULL(ba.name, ''''),
                   LEFT(UPPER(LTRIM(RTRIM(ba.gstin))), 2), 1, 1
            FROM TBL_BUS_ACC ba
            WHERE ISNULL(ba.gstin, '''') <> ''''
              AND NOT EXISTS
              (
                  SELECT 1 FROM TBL_RECON_GST_REGISTRATION r
                  WHERE r.company2bus_acc = ba.row_id
                    AND r.gstin = UPPER(LTRIM(RTRIM(ba.gstin)))
              );
        ');
    END
END
GO

/* Keep one default registration per company. */
;WITH PickDefault AS
(
    SELECT row_id,
           ROW_NUMBER() OVER (PARTITION BY company2bus_acc ORDER BY is_default DESC, row_id) AS rn
    FROM TBL_RECON_GST_REGISTRATION
    WHERE active = 1
)
UPDATE r
SET is_default = CASE WHEN p.rn = 1 THEN 1 ELSE 0 END
FROM TBL_RECON_GST_REGISTRATION r
JOIN PickDefault p ON p.row_id = r.row_id
WHERE r.is_default <> CASE WHEN p.rn = 1 THEN 1 ELSE 0 END;
GO

/* --------------------------------------------------------------------------
   Backfill GSTIN on existing match and vendor follow-up rows
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GST_MATCH', 'U') IS NOT NULL
BEGIN
    UPDATE m
    SET our_gstin = COALESCE(NULLIF(UPPER(LTRIM(RTRIM(b.gstin))), ''), NULLIF(UPPER(LTRIM(RTRIM(d.our_gstin))), ''))
    FROM TBL_RECON_GST_MATCH m
    LEFT JOIN TBL_RECON_BOOK_DOC b ON b.row_id = m.book_row_id
    LEFT JOIN TBL_RECON_GST_DOC d ON d.row_id = m.gst_doc2recon_gst_doc
    WHERE ISNULL(m.our_gstin, '') = ''
      AND COALESCE(NULLIF(UPPER(LTRIM(RTRIM(b.gstin))), ''), NULLIF(UPPER(LTRIM(RTRIM(d.our_gstin))), '')) IS NOT NULL;

    UPDATE m
    SET our_gstin = x.gstin
    FROM TBL_RECON_GST_MATCH m
    CROSS APPLY
    (
        SELECT TOP (1) gstin
        FROM TBL_RECON_GST_REGISTRATION r
        WHERE r.company2bus_acc = m.company2bus_acc AND r.active = 1
        ORDER BY r.is_default DESC, r.row_id
    ) x
    WHERE ISNULL(m.our_gstin, '') = '';
END

IF OBJECT_ID('TBL_RECON_VENDOR_FOLLOWUP', 'U') IS NOT NULL
BEGIN
    UPDATE f
    SET our_gstin = x.gstin
    FROM TBL_RECON_VENDOR_FOLLOWUP f
    CROSS APPLY
    (
        SELECT TOP (1) gstin
        FROM TBL_RECON_GST_REGISTRATION r
        WHERE r.company2bus_acc = f.company2bus_acc AND r.active = 1
        ORDER BY r.is_default DESC, r.row_id
    ) x
    WHERE ISNULL(f.our_gstin, '') = '';
END

PRINT 'TBL_RECON GSTIN / vendor email migration deployed.';
GO
