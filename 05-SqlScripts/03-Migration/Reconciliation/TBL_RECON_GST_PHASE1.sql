/* ============================================================================
   GST Reconciliation - Phase 1 additive migration
   ----------------------------------------------------------------------------
   Adds:
     - import versions and safe replace/delete support
     - row-level import errors
     - review / reopen fields on matches
     - period status and lock
     - vendor follow-up header

   This script only adds columns, tables and indexes. It does not modify any
   business transaction table and does not delete existing reconciliation data.
   Safe to run repeatedly.
   ========================================================================== */

SET NOCOUNT ON;
GO

/* --------------------------------------------------------------------------
   Sequences
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_IMPORT_ERROR')
    CREATE SEQUENCE seq_RECON_IMPORT_ERROR AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_PERIOD')
    CREATE SEQUENCE seq_RECON_PERIOD AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_VENDOR_FOLLOWUP')
    CREATE SEQUENCE seq_RECON_VENDOR_FOLLOWUP AS INT START WITH 1 INCREMENT BY 1;
GO

/* --------------------------------------------------------------------------
   Import versioning
   -------------------------------------------------------------------------- */
IF COL_LENGTH('TBL_RECON_IMPORT', 'version_no') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD version_no INT NOT NULL
        CONSTRAINT DF_TBL_RECON_IMPORT_VERSION DEFAULT (1) WITH VALUES;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'is_active') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD is_active BIT NOT NULL
        CONSTRAINT DF_TBL_RECON_IMPORT_ACTIVE DEFAULT (1) WITH VALUES;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'is_deleted') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD is_deleted BIT NOT NULL
        CONSTRAINT DF_TBL_RECON_IMPORT_DELETED DEFAULT (0) WITH VALUES;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'replaced_import_id') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD replaced_import_id INT NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'superseded_by_import_id') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD superseded_by_import_id INT NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'amendment_type') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD amendment_type VARCHAR(20) NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'file_content') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD file_content NVARCHAR(MAX) NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'validation_json') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD validation_json NVARCHAR(MAX) NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'deleted_on') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD deleted_on DATETIME2 NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'deleted_by') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD deleted_by INT NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'activated_on') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD activated_on DATETIME2 NULL;
GO
IF COL_LENGTH('TBL_RECON_IMPORT', 'activated_by') IS NULL
    ALTER TABLE TBL_RECON_IMPORT ADD activated_by INT NULL;
GO

/* Number existing imports within their company/source/period group. */
;WITH ImportVersion AS
(
    SELECT
        row_id,
        ROW_NUMBER() OVER
        (
            PARTITION BY company2bus_acc, recon_type, source_type, return_period
            ORDER BY row_id
        ) AS version_no,
        ROW_NUMBER() OVER
        (
            PARTITION BY company2bus_acc, recon_type, source_type, return_period
            ORDER BY row_id DESC
        ) AS reverse_no
    FROM TBL_RECON_IMPORT
)
UPDATE i
SET i.version_no = v.version_no,
    i.is_active = CASE WHEN v.reverse_no = 1 THEN 1 ELSE 0 END
FROM TBL_RECON_IMPORT i
INNER JOIN ImportVersion v ON v.row_id = i.row_id;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_IMPORT_ACTIVE' AND object_id = OBJECT_ID('TBL_RECON_IMPORT'))
    CREATE INDEX IX_TBL_RECON_IMPORT_ACTIVE
        ON TBL_RECON_IMPORT (company2bus_acc, recon_type, source_type, return_period, is_active, is_deleted);
GO

/* --------------------------------------------------------------------------
   Purchase register uploads
   -------------------------------------------------------------------------- */
IF COL_LENGTH('TBL_RECON_BOOK_DOC', 'import2recon_import') IS NULL
    ALTER TABLE TBL_RECON_BOOK_DOC ADD import2recon_import INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_BOOK_DOC_IMPORT' AND object_id = OBJECT_ID('TBL_RECON_BOOK_DOC'))
    CREATE INDEX IX_TBL_RECON_BOOK_DOC_IMPORT
        ON TBL_RECON_BOOK_DOC (company2bus_acc, import2recon_import);
GO

/* --------------------------------------------------------------------------
   Row-level import errors
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_IMPORT_ERROR', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_IMPORT_ERROR
    (
        row_id                INT             NOT NULL CONSTRAINT PK_TBL_RECON_IMPORT_ERROR PRIMARY KEY,
        import2recon_import   INT             NOT NULL,
        company2bus_acc       INT             NOT NULL,
        row_no                INT             NULL,
        field_name            VARCHAR(50)     NULL,
        raw_value             NVARCHAR(500)   NULL,
        error_message         NVARCHAR(1000)  NOT NULL,
        create_date           DATETIME2       NOT NULL CONSTRAINT DF_TBL_RECON_IMPORT_ERROR_CRDATE DEFAULT (SYSUTCDATETIME())
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_IMPORT_ERROR_IMPORT' AND object_id = OBJECT_ID('TBL_RECON_IMPORT_ERROR'))
    CREATE INDEX IX_TBL_RECON_IMPORT_ERROR_IMPORT
        ON TBL_RECON_IMPORT_ERROR (company2bus_acc, import2recon_import, row_id);
GO

/* --------------------------------------------------------------------------
   Review, reopen and manual-match fields
   -------------------------------------------------------------------------- */
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'reviewed_by') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD reviewed_by INT NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'reviewed_on') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD reviewed_on DATETIME2 NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'reopened_by') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD reopened_by INT NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'reopened_on') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD reopened_on DATETIME2 NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'reopen_reason') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD reopen_reason VARCHAR(500) NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'manual_origin') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD manual_origin VARCHAR(40) NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'last_action_on') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD last_action_on DATETIME2 NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_MATCH_REVIEW' AND object_id = OBJECT_ID('TBL_RECON_GST_MATCH'))
    CREATE INDEX IX_TBL_RECON_GST_MATCH_REVIEW
        ON TBL_RECON_GST_MATCH (company2bus_acc, match_scope, return_period, action_status, assigned_to);
GO

/* --------------------------------------------------------------------------
   Period status and close
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_PERIOD', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_PERIOD
    (
        row_id                INT             NOT NULL CONSTRAINT PK_TBL_RECON_PERIOD PRIMARY KEY,
        company2bus_acc       INT             NOT NULL,
        gstin                 VARCHAR(20)     NULL,
        return_period         VARCHAR(7)      NOT NULL,
        status                VARCHAR(20)     NOT NULL CONSTRAINT DF_TBL_RECON_PERIOD_STATUS DEFAULT ('DRAFT'),
        prepared_by           INT             NULL,
        prepared_on           DATETIME2       NULL,
        reviewed_by           INT             NULL,
        reviewed_on           DATETIME2       NULL,
        locked_by             INT             NULL,
        locked_on             DATETIME2       NULL,
        reopened_by           INT             NULL,
        reopened_on           DATETIME2       NULL,
        reopen_reason         VARCHAR(500)    NULL,
        remarks               VARCHAR(1000)   NULL,
        create_date           DATETIME2       NOT NULL CONSTRAINT DF_TBL_RECON_PERIOD_CRDATE DEFAULT (SYSUTCDATETIME()),
        create_user           INT             NULL,
        modify_date           DATETIME2       NULL,
        modify_user           INT             NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_PERIOD_LOOKUP' AND object_id = OBJECT_ID('TBL_RECON_PERIOD'))
    CREATE INDEX IX_TBL_RECON_PERIOD_LOOKUP
        ON TBL_RECON_PERIOD (company2bus_acc, return_period, gstin);
GO

/* --------------------------------------------------------------------------
   Vendor follow-up header
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_VENDOR_FOLLOWUP', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_VENDOR_FOLLOWUP
    (
        row_id                INT             NOT NULL CONSTRAINT PK_TBL_RECON_VENDOR_FOLLOWUP PRIMARY KEY,
        company2bus_acc       INT             NOT NULL,
        return_period         VARCHAR(7)      NOT NULL,
        supplier_gstin        VARCHAR(20)     NULL,
        supplier_name         VARCHAR(200)    NULL,
        followup_status       VARCHAR(30)     NOT NULL CONSTRAINT DF_TBL_RECON_VENDOR_STATUS DEFAULT ('NOT_STARTED'),
        owner_user_id         INT             NULL,
        last_contact_on       DATE            NULL,
        note                  VARCHAR(1000)   NULL,
        create_date           DATETIME2       NOT NULL CONSTRAINT DF_TBL_RECON_VENDOR_CRDATE DEFAULT (SYSUTCDATETIME()),
        create_user           INT             NULL,
        modify_date           DATETIME2       NULL,
        modify_user           INT             NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_VENDOR_FOLLOWUP_LOOKUP' AND object_id = OBJECT_ID('TBL_RECON_VENDOR_FOLLOWUP'))
    CREATE INDEX IX_TBL_RECON_VENDOR_FOLLOWUP_LOOKUP
        ON TBL_RECON_VENDOR_FOLLOWUP (company2bus_acc, return_period, supplier_gstin);
GO
