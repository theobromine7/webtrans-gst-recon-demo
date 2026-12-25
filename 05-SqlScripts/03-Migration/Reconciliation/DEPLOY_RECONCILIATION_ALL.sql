/* ============================================================================
   Webtrans GST/TDS Reconciliation - full additive deployment script
   ----------------------------------------------------------------------------
   Run once (or repeatedly) on a database that has the pre-change Webtrans
   schema (legacy like WEBTRANS_FTCUAT, or migrated like WEBTRANS_NCCGROUPTEST).

   Adds only reconciliation objects:
     - TBL_RECON_* tables / indexes
     - seq_RECON_* sequences
     - dbo.fn_recon_tax_year / dbo.fn_recon_quarter
     - lgt_sp_recon_* procedures
     - default TBL_RECON_SETTING rows (new table)
   Reads pre-existing business tables (TBL_BUS_ACC, TBL_VMASTER, sales tables,
   bills) but never alters or deletes them.

   The only writes to a pre-existing table are additive menu rows in
   TBL_COMPONENT_MASTER / TBL_COMPONENT_ROLE_MAPPING when those tables exist
   (main application DB), guarded with IF NOT EXISTS.

   The MIGRATED and LEGACY GST book adapters are each created only when their
   source schema/columns are actually present, so this script deploys cleanly
   on either database generation.

   Safe to re-run. No connection strings or secrets are included.
   ============================================================================ */
SET NOCOUNT ON;
GO
/* ===== BEGIN 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_GST.sql ===== */
/* ============================================================================
   GST Reconciliation MVP - schema, sequences and menu seed
   Target : WEBTRANS_NCCGROUPTEST (and any migrated schema with *_SALES tables)
   Naming : TBL_RECON_* / seq_RECON_* / lgt_sp_recon_*
   Safe   : idempotent - safe to run repeatedly
   ========================================================================== */

SET NOCOUNT ON;
GO

/* --------------------------------------------------------------------------
   Sequences
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_IMPORT')
    CREATE SEQUENCE seq_RECON_IMPORT AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_BOOK_DOC')
    CREATE SEQUENCE seq_RECON_BOOK_DOC AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_GST_DOC')
    CREATE SEQUENCE seq_RECON_GST_DOC AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_GST_DOC_LINE')
    CREATE SEQUENCE seq_RECON_GST_DOC_LINE AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_GSTR3B_SUMMARY')
    CREATE SEQUENCE seq_RECON_GSTR3B_SUMMARY AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_GST_MATCH')
    CREATE SEQUENCE seq_RECON_GST_MATCH AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_AUDIT')
    CREATE SEQUENCE seq_RECON_AUDIT AS INT START WITH 1 INCREMENT BY 1;
GO

/* --------------------------------------------------------------------------
   TBL_RECON_IMPORT - one row per uploaded portal file
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_IMPORT', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_IMPORT
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_IMPORT PRIMARY KEY,
        company2bus_acc       INT           NOT NULL,
        recon_type            VARCHAR(10)   NOT NULL,          -- GST / TDS
        source_type           VARCHAR(20)   NOT NULL,          -- GSTR1 / GSTR2B / GSTR3B
        fy                    VARCHAR(7)    NULL,              -- 2026-27
        return_period         VARCHAR(7)    NULL,              -- 2026-10
        period_from           DATE          NULL,
        period_to             DATE          NULL,
        gstin                 VARCHAR(20)   NULL,
        file_name             VARCHAR(260)  NULL,
        file_hash             VARCHAR(64)   NULL,
        file_path             VARCHAR(500)  NULL,
        parser_version        VARCHAR(20)   NULL,
        status                VARCHAR(20)   NOT NULL,          -- IMPORTED / PARTIAL / FAILED
        total_rows            INT           NOT NULL CONSTRAINT DF_TBL_RECON_IMPORT_TOTAL DEFAULT (0),
        success_rows          INT           NOT NULL CONSTRAINT DF_TBL_RECON_IMPORT_SUCCESS DEFAULT (0),
        error_rows            INT           NOT NULL CONSTRAINT DF_TBL_RECON_IMPORT_ERROR DEFAULT (0),
        error_report          NVARCHAR(MAX) NULL,
        imported_by           INT           NULL,
        imported_on           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_IMPORT_ON DEFAULT (SYSUTCDATETIME()),
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_IMPORT_CRDATE DEFAULT (SYSUTCDATETIME()),
        create_user           INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_IMPORT_LOOKUP' AND object_id = OBJECT_ID('TBL_RECON_IMPORT'))
    CREATE INDEX IX_TBL_RECON_IMPORT_LOOKUP ON TBL_RECON_IMPORT (company2bus_acc, recon_type, source_type, return_period);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_BOOK_DOC - normalised book side (adapter output)
   Matcher, workbench and reports read this table, never the transaction tables.
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_BOOK_DOC', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_BOOK_DOC
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_BOOK_DOC PRIMARY KEY,
        company2bus_acc       INT           NOT NULL,
        dept_row_id           INT           NULL,
        gstin                 VARCHAR(20)   NULL,              -- our GSTIN
        schema_variant        VARCHAR(10)   NOT NULL,          -- MIGRATED / LEGACY
        book_source           VARCHAR(30)   NOT NULL,          -- SALES / PURCHASE / TDS_RECEIPT
        source_table          VARCHAR(100)  NULL,
        source_row_id         INT           NULL,
        doc_type              VARCHAR(10)   NULL,              -- INV / CRN / DBN
        doc_no                VARCHAR(50)   NULL,
        doc_no_raw            VARCHAR(50)   NULL,
        doc_date              DATE          NULL,
        fy                    VARCHAR(7)    NULL,
        period                VARCHAR(7)    NULL,              -- yyyy-MM
        counterparty_name     VARCHAR(200)  NULL,
        counterparty_gstin    VARCHAR(20)   NULL,
        counterparty_pan      VARCHAR(15)   NULL,
        counterparty_tan      VARCHAR(15)   NULL,
        taxable_value         DECIMAL(18,2) NULL,
        igst                  DECIMAL(18,2) NULL,
        cgst                  DECIMAL(18,2) NULL,
        sgst                  DECIMAL(18,2) NULL,
        cess                  DECIMAL(18,2) NULL,
        invoice_value         DECIMAL(18,2) NULL,
        tds_amount            DECIMAL(18,2) NULL,
        tds_rate              DECIMAL(18,4) NULL,
        section_code          VARCHAR(20)   NULL,
        place_of_supply       VARCHAR(10)   NULL,
        reverse_charge        BIT           NULL,
        irn                   VARCHAR(64)   NULL,
        match_key             VARCHAR(250)  NULL,
        raw_ref               NVARCHAR(MAX) NULL,
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_BOOK_DOC_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date           DATETIME2     NULL,
        create_user           INT           NULL,
        modify_user           INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_BOOK_DOC_FILTER' AND object_id = OBJECT_ID('TBL_RECON_BOOK_DOC'))
    CREATE INDEX IX_TBL_RECON_BOOK_DOC_FILTER ON TBL_RECON_BOOK_DOC (company2bus_acc, schema_variant, book_source, period, doc_date);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_BOOK_DOC_MATCHKEY' AND object_id = OBJECT_ID('TBL_RECON_BOOK_DOC'))
    CREATE INDEX IX_TBL_RECON_BOOK_DOC_MATCHKEY ON TBL_RECON_BOOK_DOC (match_key);
GO
/* Key used by the normalized / date-tolerance match. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_BOOK_DOC_KEY' AND object_id = OBJECT_ID('TBL_RECON_BOOK_DOC'))
    CREATE INDEX IX_TBL_RECON_BOOK_DOC_KEY ON TBL_RECON_BOOK_DOC (company2bus_acc, schema_variant, book_source, period, doc_no, doc_type);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_GST_DOC - imported GSTR-1 / GSTR-2B document
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GST_DOC', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_GST_DOC
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_GST_DOC PRIMARY KEY,
        import2recon_import   INT           NULL,
        company2bus_acc       INT           NOT NULL,
        return_type           VARCHAR(10)   NOT NULL,          -- GSTR1 / GSTR2B
        section               VARCHAR(20)   NULL,              -- B2B / B2BA / CDNR / B2CS ...
        doc_type              VARCHAR(10)   NULL,              -- INV / CRN / DBN
        our_gstin             VARCHAR(20)   NULL,
        return_period         VARCHAR(7)    NULL,              -- 2026-10
        counterparty_gstin    VARCHAR(20)   NULL,
        counterparty_name     VARCHAR(200)  NULL,
        doc_no                VARCHAR(50)   NULL,              -- normalised
        doc_no_raw            VARCHAR(50)   NULL,
        doc_date              DATE          NULL,
        original_doc_no       VARCHAR(50)   NULL,
        original_doc_date     DATE          NULL,
        place_of_supply       VARCHAR(10)   NULL,
        reverse_charge        BIT           NULL,
        taxable_value         DECIMAL(18,2) NULL,
        igst                  DECIMAL(18,2) NULL,
        cgst                  DECIMAL(18,2) NULL,
        sgst                  DECIMAL(18,2) NULL,
        cess                  DECIMAL(18,2) NULL,
        invoice_value         DECIMAL(18,2) NULL,
        gst_rate              DECIMAL(18,4) NULL,
        hsn_sac               VARCHAR(12)   NULL,
        irn                   VARCHAR(64)   NULL,
        itc_available         BIT           NULL,
        itc_eligibility       VARCHAR(20)   NULL,
        itc_period            VARCHAR(7)    NULL,
        match_key             VARCHAR(250)  NULL,
        raw_json              NVARCHAR(MAX) NULL,
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_GST_DOC_CRDATE DEFAULT (SYSUTCDATETIME()),
        create_user           INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_DOC_FILTER' AND object_id = OBJECT_ID('TBL_RECON_GST_DOC'))
    CREATE INDEX IX_TBL_RECON_GST_DOC_FILTER ON TBL_RECON_GST_DOC (company2bus_acc, return_type, return_period, counterparty_gstin);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_DOC_MATCHKEY' AND object_id = OBJECT_ID('TBL_RECON_GST_DOC'))
    CREATE INDEX IX_TBL_RECON_GST_DOC_MATCHKEY ON TBL_RECON_GST_DOC (match_key);
GO
/* Keys used by the normalized / date-tolerance match and by B2C aggregation. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_DOC_KEY' AND object_id = OBJECT_ID('TBL_RECON_GST_DOC'))
    CREATE INDEX IX_TBL_RECON_GST_DOC_KEY ON TBL_RECON_GST_DOC (company2bus_acc, return_type, return_period, doc_no, doc_type);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_DOC_SECTION' AND object_id = OBJECT_ID('TBL_RECON_GST_DOC'))
    CREATE INDEX IX_TBL_RECON_GST_DOC_SECTION ON TBL_RECON_GST_DOC (company2bus_acc, return_type, return_period, section);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_GST_DOC_LINE - rate/HSN lines inside a portal document
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GST_DOC_LINE', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_GST_DOC_LINE
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_GST_DOC_LINE PRIMARY KEY,
        doc2recon_gst_doc     INT           NOT NULL,
        line_no               INT           NULL,
        hsn_sac               VARCHAR(12)   NULL,
        gst_rate              DECIMAL(18,4) NULL,
        taxable_value         DECIMAL(18,2) NULL,
        igst                  DECIMAL(18,2) NULL,
        cgst                  DECIMAL(18,2) NULL,
        sgst                  DECIMAL(18,2) NULL,
        cess                  DECIMAL(18,2) NULL,
        itc_available         BIT           NULL,
        itc_eligibility       VARCHAR(20)   NULL,
        raw_json              NVARCHAR(MAX) NULL,
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_GST_DOC_LINE_CRDATE DEFAULT (SYSUTCDATETIME())
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_DOC_LINE_DOC' AND object_id = OBJECT_ID('TBL_RECON_GST_DOC_LINE'))
    CREATE INDEX IX_TBL_RECON_GST_DOC_LINE_DOC ON TBL_RECON_GST_DOC_LINE (doc2recon_gst_doc);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_GSTR3B_SUMMARY - filed 3B table/row totals
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GSTR3B_SUMMARY', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_GSTR3B_SUMMARY
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_GSTR3B_SUMMARY PRIMARY KEY,
        import2recon_import   INT           NULL,
        company2bus_acc       INT           NOT NULL,
        our_gstin             VARCHAR(20)   NULL,
        return_period         VARCHAR(7)    NULL,
        table_no              VARCHAR(10)   NULL,
        description           VARCHAR(200)  NULL,
        taxable_value         DECIMAL(18,2) NULL,
        igst                  DECIMAL(18,2) NULL,
        cgst                  DECIMAL(18,2) NULL,
        sgst                  DECIMAL(18,2) NULL,
        cess                  DECIMAL(18,2) NULL,
        itc_available         DECIMAL(18,2) NULL,
        itc_reversed          DECIMAL(18,2) NULL,
        itc_net               DECIMAL(18,2) NULL,
        paid_cash             DECIMAL(18,2) NULL,
        paid_credit           DECIMAL(18,2) NULL,
        raw_json              NVARCHAR(MAX) NULL,
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_GSTR3B_SUMMARY_CRDATE DEFAULT (SYSUTCDATETIME()),
        create_user           INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GSTR3B_SUMMARY_FILTER' AND object_id = OBJECT_ID('TBL_RECON_GSTR3B_SUMMARY'))
    CREATE INDEX IX_TBL_RECON_GSTR3B_SUMMARY_FILTER ON TBL_RECON_GSTR3B_SUMMARY (company2bus_acc, return_period, table_no);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_GST_MATCH - book-to-return and return-to-return control rows
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_GST_MATCH', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_GST_MATCH
    (
        row_id                    INT           NOT NULL CONSTRAINT PK_TBL_RECON_GST_MATCH PRIMARY KEY,
        company2bus_acc           INT           NOT NULL,
        match_scope               VARCHAR(30)   NOT NULL,      -- BOOK_VS_GSTR1 / GSTR1_VS_3B ...
        return_period             VARCHAR(7)    NULL,
        book_source               VARCHAR(30)   NULL,
        book_row_id               INT           NULL,
        gst_doc2recon_gst_doc     INT           NULL,
        section                   VARCHAR(20)   NULL,
        book_value                DECIMAL(18,2) NULL,
        return_value              DECIMAL(18,2) NULL,
        book_tax                  DECIMAL(18,2) NULL,
        return_tax                DECIMAL(18,2) NULL,
        difference_value          DECIMAL(18,2) NULL,
        difference_tax            DECIMAL(18,2) NULL,
        match_status              VARCHAR(40)   NULL,
        match_type                VARCHAR(20)   NULL,          -- AUTO_EXACT / AUTO_NORMALIZED / MANUAL / AUTO_NONE
        match_score               INT           NULL,
        reason_code               VARCHAR(40)   NULL,
        action_status             VARCHAR(20)   NULL,          -- OPEN / ACCEPTED / IGNORED / RESOLVED
        assigned_to               INT           NULL,
        resolved_by               INT           NULL,
        resolved_on               DATETIME2     NULL,
        remarks                   VARCHAR(500)  NULL,
        create_date               DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_GST_MATCH_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date               DATETIME2     NULL,
        create_user               INT           NULL,
        modify_user               INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_MATCH_FILTER' AND object_id = OBJECT_ID('TBL_RECON_GST_MATCH'))
    CREATE INDEX IX_TBL_RECON_GST_MATCH_FILTER ON TBL_RECON_GST_MATCH (company2bus_acc, match_scope, return_period, match_status, action_status);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_MATCH_BOOK' AND object_id = OBJECT_ID('TBL_RECON_GST_MATCH'))
    CREATE INDEX IX_TBL_RECON_GST_MATCH_BOOK ON TBL_RECON_GST_MATCH (book_row_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_MATCH_DOC' AND object_id = OBJECT_ID('TBL_RECON_GST_MATCH'))
    CREATE INDEX IX_TBL_RECON_GST_MATCH_DOC ON TBL_RECON_GST_MATCH (gst_doc2recon_gst_doc);
GO

/* Aggregate-match bookkeeping (added for legacy GSTR-2B matching).
   Existing installations get the columns without a rebuild. */
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'book_doc_count') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD book_doc_count INT NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'return_doc_count') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD return_doc_count INT NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'counterparty_gstin') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD counterparty_gstin VARCHAR(20) NULL;
GO
IF COL_LENGTH('TBL_RECON_GST_MATCH', 'counterparty_name') IS NULL
    ALTER TABLE TBL_RECON_GST_MATCH ADD counterparty_name VARCHAR(200) NULL;
GO

/* --------------------------------------------------------------------------
   TBL_RECON_SETTING - tolerances (never hardcode in code or SQL)
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_SETTING', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_SETTING
    (
        row_id                     INT           NOT NULL CONSTRAINT PK_TBL_RECON_SETTING PRIMARY KEY,
        company2bus_acc            INT           NOT NULL,
        recon_type                 VARCHAR(10)   NOT NULL,
        date_tolerance_days        INT           NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_DATE DEFAULT (0),
        amount_tolerance_abs       DECIMAL(18,2) NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_ABS DEFAULT (1.00),
        amount_tolerance_percent   DECIMAL(9,4)  NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_PCT DEFAULT (0.5000),
        rounding_writeoff_limit    DECIMAL(18,2) NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_ROUND DEFAULT (1.00),
        allow_fuzzy_invoice_no     BIT           NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_FUZZY DEFAULT (0),
        allow_aggregate_match      BIT           NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_AGG DEFAULT (0),
        active                     BIT           NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_ACTIVE DEFAULT (1),
        create_date                DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_SETTING_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date                DATETIME2     NULL
    );
END
GO

/* Default GST setting for every existing company */
INSERT INTO TBL_RECON_SETTING
    (row_id, company2bus_acc, recon_type)
SELECT
    (SELECT ISNULL(MAX(row_id), 0) FROM TBL_RECON_SETTING) + ROW_NUMBER() OVER (ORDER BY ba.row_id),
    ba.row_id,
    'GST'
FROM TBL_BUS_ACC ba
WHERE NOT EXISTS
(
    SELECT 1 FROM TBL_RECON_SETTING s
    WHERE s.company2bus_acc = ba.row_id AND s.recon_type = 'GST'
);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_AUDIT - append-only decision trail
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_AUDIT', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_AUDIT
    (
        row_id            INT           NOT NULL CONSTRAINT PK_TBL_RECON_AUDIT PRIMARY KEY,
        company2bus_acc   INT           NOT NULL,
        entity_type       VARCHAR(30)   NOT NULL,
        entity_row_id     INT           NOT NULL,
        action            VARCHAR(30)   NOT NULL,
        old_value         NVARCHAR(MAX) NULL,
        new_value         NVARCHAR(MAX) NULL,
        reason            VARCHAR(500)  NULL,
        action_by         INT           NULL,
        action_on         DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_AUDIT_ON DEFAULT (SYSUTCDATETIME()),
        ip                VARCHAR(50)   NULL
    );
END
GO

/* --------------------------------------------------------------------------
   Menu seed (Angular sidebar reads CustomData.ComponentList from
   rwf_sp_getLoginSessionData, which is driven by TBL_COMPONENT_MASTER +
   TBL_COMPONENT_ROLE_MAPPING).  Additive only.
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_COMPONENT_MASTER', 'U') IS NOT NULL
   AND OBJECT_ID('TBL_COMPONENT_ROLE_MAPPING', 'U') IS NOT NULL
BEGIN
    /* Dynamic SQL so this script also deploys to databases (FTCUAT) that do
       not have the migrated component master tables. */
    EXEC(N'
IF NOT EXISTS (SELECT 1 FROM TBL_COMPONENT_MASTER WHERE name = ''GstReconciliationComponent'')
BEGIN
    DECLARE @nComponentRowId INT = (SELECT ISNULL(MAX(row_id), 2000) + 1 FROM TBL_COMPONENT_MASTER);
    INSERT INTO TBL_COMPONENT_MASTER (row_id, name, description, NavManuHead, IsActive, position)
    VALUES (@nComponentRowId, ''GstReconciliationComponent'', ''GST Reconciliation'', 2004, 1, 99);
END;

IF NOT EXISTS
(
    SELECT 1
    FROM TBL_COMPONENT_ROLE_MAPPING m
    JOIN TBL_COMPONENT_MASTER cm ON cm.row_id = m.comp_rol_map2component_master
    WHERE cm.name = ''GstReconciliationComponent''
      AND m.comp_rol_map2user_role = 268435456
)
BEGIN
    INSERT INTO TBL_COMPONENT_ROLE_MAPPING (row_id, comp_rol_map2user_role, comp_rol_map2component_master)
    SELECT (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_COMPONENT_ROLE_MAPPING), 268435456, cm.row_id
    FROM TBL_COMPONENT_MASTER cm
    WHERE cm.name = ''GstReconciliationComponent'';
END;

IF NOT EXISTS
(
    SELECT 1
    FROM TBL_COMPONENT_ROLE_MAPPING m
    JOIN TBL_COMPONENT_MASTER cm ON cm.row_id = m.comp_rol_map2component_master
    WHERE cm.name = ''GstReconciliationComponent''
      AND m.comp_rol_map2user_role = 268435540
)
BEGIN
    INSERT INTO TBL_COMPONENT_ROLE_MAPPING (row_id, comp_rol_map2user_role, comp_rol_map2component_master)
    SELECT (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_COMPONENT_ROLE_MAPPING), 268435540, cm.row_id
    FROM TBL_COMPONENT_MASTER cm
    WHERE cm.name = ''GstReconciliationComponent'';
END;
');
END
GO

PRINT 'TBL_RECON_GST schema deployed.';
GO
/* ===== END 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_GST.sql ===== */
/* ===== BEGIN 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_GST_PHASE1.sql ===== */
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
/* ===== END 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_GST_PHASE1.sql ===== */
/* ===== BEGIN 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_TDS.sql ===== */
/* ============================================================================
   TDS Reconciliation (Receivable MVP) - schema, sequences and menu seed
   Target : WEBTRANS_FTCUAT (legacy) and WEBTRANS_NCCGROUPTEST (migrated)
   Naming : TBL_RECON_TDS_* / seq_RECON_TDS_* / lgt_sp_recon_tds_*
   Safe   : idempotent - safe to run repeatedly
   ========================================================================== */

SET NOCOUNT ON;
GO

/* --------------------------------------------------------------------------
   Sequences
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_TDS_BOOK')
    CREATE SEQUENCE seq_RECON_TDS_BOOK AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_TDS_ENTRY')
    CREATE SEQUENCE seq_RECON_TDS_ENTRY AS INT START WITH 1 INCREMENT BY 1;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_RECON_TDS_MATCH')
    CREATE SEQUENCE seq_RECON_TDS_MATCH AS INT START WITH 1 INCREMENT BY 1;
GO

/* --------------------------------------------------------------------------
   Date helpers (Indian financial year: April-March)
   -------------------------------------------------------------------------- */
CREATE OR ALTER FUNCTION dbo.fn_recon_tax_year(@d DATE)
RETURNS VARCHAR(7)
AS
BEGIN
    IF @d IS NULL RETURN NULL;
    RETURN CASE
        WHEN MONTH(@d) >= 4
            THEN CAST(YEAR(@d) AS VARCHAR(4)) + '-' + RIGHT(CAST(YEAR(@d) + 1 AS VARCHAR(4)), 2)
        ELSE CAST(YEAR(@d) - 1 AS VARCHAR(4)) + '-' + RIGHT(CAST(YEAR(@d) AS VARCHAR(4)), 2)
    END;
END
GO
CREATE OR ALTER FUNCTION dbo.fn_recon_quarter(@d DATE)
RETURNS VARCHAR(7)
AS
BEGIN
    IF @d IS NULL RETURN NULL;
    DECLARE @ty INT = CASE WHEN MONTH(@d) >= 4 THEN YEAR(@d) ELSE YEAR(@d) - 1 END;
    RETURN CAST(@ty AS VARCHAR(4)) + '-Q' + CASE
        WHEN MONTH(@d) BETWEEN 4 AND 6  THEN '1'
        WHEN MONTH(@d) BETWEEN 7 AND 9  THEN '2'
        WHEN MONTH(@d) BETWEEN 10 AND 12 THEN '3'
        ELSE '4'
    END;
END
GO

/* --------------------------------------------------------------------------
   TBL_RECON_TDS_BOOK - normalised book-side TDS (adapter output)
   book_source: RECEIPT (bill receipt TDS) / LEDGER (TDS Receivable ledger)
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_TDS_BOOK', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_TDS_BOOK
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_TDS_BOOK PRIMARY KEY,
        company2bus_acc       INT           NOT NULL,
        schema_variant        VARCHAR(10)   NOT NULL,          -- MIGRATED / LEGACY
        book_source           VARCHAR(20)   NOT NULL,          -- RECEIPT / LEDGER
        source_table          VARCHAR(100)  NULL,
        source_row_id         INT           NULL,
        doc_no                VARCHAR(60)   NULL,
        doc_date              DATE          NULL,
        fy                    VARCHAR(7)    NULL,              -- 2026-27
        tax_year              VARCHAR(7)    NULL,              -- 2025-26
        quarter               VARCHAR(7)    NULL,              -- 2025-Q3
        period                VARCHAR(7)    NULL,              -- yyyy-MM
        counterparty_name     VARCHAR(200)  NULL,
        counterparty_tan      VARCHAR(15)   NULL,
        counterparty_pan      VARCHAR(15)   NULL,
        section_code          VARCHAR(20)   NULL,
        gross_amount          DECIMAL(18,2) NULL,
        tds_amount            DECIMAL(18,2) NULL,
        tds_rate              DECIMAL(9,4)  NULL,
        match_key             VARCHAR(250)  NULL,
        raw_ref               NVARCHAR(MAX) NULL,
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_TDS_BOOK_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date           DATETIME2     NULL,
        create_user           INT           NULL,
        modify_user           INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_TDS_BOOK_FILTER' AND object_id = OBJECT_ID('TBL_RECON_TDS_BOOK'))
    CREATE INDEX IX_TBL_RECON_TDS_BOOK_FILTER ON TBL_RECON_TDS_BOOK (company2bus_acc, book_source, tax_year, quarter, doc_date);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_TDS_BOOK_KEY' AND object_id = OBJECT_ID('TBL_RECON_TDS_BOOK'))
    CREATE INDEX IX_TBL_RECON_TDS_BOOK_KEY ON TBL_RECON_TDS_BOOK (company2bus_acc, match_key);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_TDS_ENTRY - imported TDS statement (26AS / AIS / 16A / template)
   One row per statement line (deductor + section + transaction).
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_TDS_ENTRY', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_TDS_ENTRY
    (
        row_id                INT           NOT NULL CONSTRAINT PK_TBL_RECON_TDS_ENTRY PRIMARY KEY,
        import2recon_import   INT           NULL,
        company2bus_acc       INT           NOT NULL,
        source_type           VARCHAR(20)   NOT NULL,          -- 26AS / AIS / 16A / TEMPLATE
        tax_year              VARCHAR(7)    NULL,              -- 2025-26
        quarter               VARCHAR(7)    NULL,              -- 2025-Q3
        return_period         VARCHAR(7)    NULL,              -- yyyy-MM (best-effort)
        deductor_tan          VARCHAR(15)   NULL,
        deductor_pan          VARCHAR(15)   NULL,
        deductor_name         VARCHAR(200)  NULL,
        section_code          VARCHAR(20)   NULL,
        transaction_date      DATE          NULL,
        gross_amount          DECIMAL(18,2) NULL,
        tds_amount            DECIMAL(18,2) NULL,
        certificate_no        VARCHAR(60)   NULL,
        status                VARCHAR(20)   NULL,              -- MATCHED / UNMATCHED / ...
        match_key             VARCHAR(250)  NULL,
        raw_json              NVARCHAR(MAX) NULL,
        create_date           DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_TDS_ENTRY_CRDATE DEFAULT (SYSUTCDATETIME()),
        create_user           INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_TDS_ENTRY_FILTER' AND object_id = OBJECT_ID('TBL_RECON_TDS_ENTRY'))
    CREATE INDEX IX_TBL_RECON_TDS_ENTRY_FILTER ON TBL_RECON_TDS_ENTRY (company2bus_acc, tax_year, quarter, deductor_tan);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_TDS_ENTRY_KEY' AND object_id = OBJECT_ID('TBL_RECON_TDS_ENTRY'))
    CREATE INDEX IX_TBL_RECON_TDS_ENTRY_KEY ON TBL_RECON_TDS_ENTRY (company2bus_acc, match_key);
GO

/* --------------------------------------------------------------------------
   TBL_RECON_TDS_MATCH - book-to-statement and receipt-to-ledger controls
   match_scope : BOOK_VS_STATEMENT / RECEIPT_VS_LEDGER
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_RECON_TDS_MATCH', 'U') IS NULL
BEGIN
    CREATE TABLE TBL_RECON_TDS_MATCH
    (
        row_id                    INT           NOT NULL CONSTRAINT PK_TBL_RECON_TDS_MATCH PRIMARY KEY,
        company2bus_acc           INT           NOT NULL,
        match_scope               VARCHAR(30)   NOT NULL,
        tax_year                  VARCHAR(7)    NULL,
        quarter                   VARCHAR(7)    NULL,
        return_period             VARCHAR(7)    NULL,
        section_code              VARCHAR(20)   NULL,
        book_row_id               INT           NULL,
        tds_entry_row_id          INT           NULL,
        counterparty_name         VARCHAR(200)  NULL,
        counterparty_tan          VARCHAR(15)   NULL,
        counterparty_pan          VARCHAR(15)   NULL,
        book_gross                DECIMAL(18,2) NULL,
        book_tds                  DECIMAL(18,2) NULL,
        statement_gross           DECIMAL(18,2) NULL,
        statement_tds             DECIMAL(18,2) NULL,
        difference_gross          DECIMAL(18,2) NULL,
        difference_tds            DECIMAL(18,2) NULL,
        match_status              VARCHAR(40)   NULL,
        match_type                VARCHAR(20)   NULL,          -- AUTO_EXACT / AUTO_AGGREGATE / MANUAL
        match_score               INT           NULL,
        reason_code               VARCHAR(40)   NULL,
        action_status             VARCHAR(20)   NULL,          -- OPEN / ACCEPTED / IGNORED / RESOLVED
        book_doc_count            INT           NULL,
        entry_doc_count           INT           NULL,
        assigned_to               INT           NULL,
        resolved_by               INT           NULL,
        resolved_on               DATETIME2     NULL,
        remarks                   VARCHAR(500)  NULL,
        create_date               DATETIME2     NOT NULL CONSTRAINT DF_TBL_RECON_TDS_MATCH_CRDATE DEFAULT (SYSUTCDATETIME()),
        modify_date               DATETIME2     NULL,
        create_user               INT           NULL,
        modify_user               INT           NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_TDS_MATCH_FILTER' AND object_id = OBJECT_ID('TBL_RECON_TDS_MATCH'))
    CREATE INDEX IX_TBL_RECON_TDS_MATCH_FILTER ON TBL_RECON_TDS_MATCH (company2bus_acc, match_scope, tax_year, quarter, match_status, action_status);
GO

/* --------------------------------------------------------------------------
   Default TDS setting per company (reuse TBL_RECON_SETTING, recon_type = 'TDS')
   -------------------------------------------------------------------------- */
INSERT INTO TBL_RECON_SETTING
    (row_id, company2bus_acc, recon_type)
SELECT
    (SELECT ISNULL(MAX(row_id), 0) FROM TBL_RECON_SETTING) + ROW_NUMBER() OVER (ORDER BY ba.row_id),
    ba.row_id,
    'TDS'
FROM TBL_BUS_ACC ba
WHERE NOT EXISTS
(
    SELECT 1 FROM TBL_RECON_SETTING s
    WHERE s.company2bus_acc = ba.row_id AND s.recon_type = 'TDS'
);
GO

/* --------------------------------------------------------------------------
   Menu seed (additive) for the Angular TDS reconciliation component
   -------------------------------------------------------------------------- */
IF OBJECT_ID('TBL_COMPONENT_MASTER', 'U') IS NOT NULL
   AND OBJECT_ID('TBL_COMPONENT_ROLE_MAPPING', 'U') IS NOT NULL
BEGIN
    EXEC(N'
IF NOT EXISTS (SELECT 1 FROM TBL_COMPONENT_MASTER WHERE name = ''TdsReconciliationComponent'')
BEGIN
    DECLARE @nComponentRowId INT = (SELECT ISNULL(MAX(row_id), 2000) + 1 FROM TBL_COMPONENT_MASTER);
    INSERT INTO TBL_COMPONENT_MASTER (row_id, name, description, NavManuHead, IsActive, position)
    VALUES (@nComponentRowId, ''TdsReconciliationComponent'', ''TDS Reconciliation'', 2004, 1, 100);
END;

IF NOT EXISTS
(
    SELECT 1
    FROM TBL_COMPONENT_ROLE_MAPPING m
    JOIN TBL_COMPONENT_MASTER cm ON cm.row_id = m.comp_rol_map2component_master
    WHERE cm.name = ''TdsReconciliationComponent''
      AND m.comp_rol_map2user_role = 268435456
)
BEGIN
    INSERT INTO TBL_COMPONENT_ROLE_MAPPING (row_id, comp_rol_map2user_role, comp_rol_map2component_master)
    SELECT (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_COMPONENT_ROLE_MAPPING), 268435456, cm.row_id
    FROM TBL_COMPONENT_MASTER cm
    WHERE cm.name = ''TdsReconciliationComponent'';
END;

IF NOT EXISTS
(
    SELECT 1
    FROM TBL_COMPONENT_ROLE_MAPPING m
    JOIN TBL_COMPONENT_MASTER cm ON cm.row_id = m.comp_rol_map2component_master
    WHERE cm.name = ''TdsReconciliationComponent''
      AND m.comp_rol_map2user_role = 268435540
)
BEGIN
    INSERT INTO TBL_COMPONENT_ROLE_MAPPING (row_id, comp_rol_map2user_role, comp_rol_map2component_master)
    SELECT (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_COMPONENT_ROLE_MAPPING), 268435540, cm.row_id
    FROM TBL_COMPONENT_MASTER cm
    WHERE cm.name = ''TdsReconciliationComponent'';
END;
');
END
GO

PRINT 'TBL_RECON_TDS schema deployed.';
GO
/* ===== END 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_TDS.sql ===== */
/* ===== BEGIN 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_AI_EXCEPTIONS.sql ===== */
/* ============================================================================
   GST and TDS reconciliation - AI exception review (additive)

   Stores the exception classification and recommended action produced by the
   rule-based exception agent for each match row. The agent only suggests; a
   user still accepts, ignores or resolves the row.

   Safe to run repeatedly. Does not modify any business table.
   ========================================================================== */

SET NOCOUNT ON;
GO

IF OBJECT_ID('TBL_RECON_GST_MATCH', 'U') IS NOT NULL
BEGIN
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_type') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_type VARCHAR(40) NULL;
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_action') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_action VARCHAR(120) NULL;
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_detail') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_detail NVARCHAR(1000) NULL;
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_confidence') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_confidence DECIMAL(5,2) NULL;
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_candidate_row_id') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_candidate_row_id INT NULL;
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_candidate_side') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_candidate_side VARCHAR(10) NULL;
    IF COL_LENGTH('TBL_RECON_GST_MATCH', 'exception_analyzed_on') IS NULL
        ALTER TABLE TBL_RECON_GST_MATCH ADD exception_analyzed_on DATETIME2 NULL;
END
GO

IF OBJECT_ID('TBL_RECON_GST_MATCH', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_GST_MATCH_EXCEPTION' AND object_id = OBJECT_ID('TBL_RECON_GST_MATCH'))
    CREATE INDEX IX_TBL_RECON_GST_MATCH_EXCEPTION
        ON TBL_RECON_GST_MATCH (company2bus_acc, match_scope, return_period, exception_type, action_status);
GO

IF OBJECT_ID('TBL_RECON_TDS_MATCH', 'U') IS NOT NULL
BEGIN
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_type') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_type VARCHAR(40) NULL;
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_action') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_action VARCHAR(120) NULL;
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_detail') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_detail NVARCHAR(1000) NULL;
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_confidence') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_confidence DECIMAL(5,2) NULL;
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_candidate_row_id') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_candidate_row_id INT NULL;
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_candidate_side') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_candidate_side VARCHAR(10) NULL;
    IF COL_LENGTH('TBL_RECON_TDS_MATCH', 'exception_analyzed_on') IS NULL
        ALTER TABLE TBL_RECON_TDS_MATCH ADD exception_analyzed_on DATETIME2 NULL;
END
GO

IF OBJECT_ID('TBL_RECON_TDS_MATCH', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_RECON_TDS_MATCH_EXCEPTION' AND object_id = OBJECT_ID('TBL_RECON_TDS_MATCH'))
    CREATE INDEX IX_TBL_RECON_TDS_MATCH_EXCEPTION
        ON TBL_RECON_TDS_MATCH (company2bus_acc, match_scope, tax_year, quarter, exception_type, action_status);
GO

PRINT 'AI exception columns deployed.';
GO
/* ===== END 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_AI_EXCEPTIONS.sql ===== */
/* ===== BEGIN 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_GSTIN_EMAIL.sql ===== */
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
/* ===== END 05-SqlScripts\03-Migration\Reconciliation\TBL_RECON_GSTIN_EMAIL.sql ===== */
/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_book_extract.sql ===== */
/* lgt_sp_recon_gst_book_extract is created only when the MIGRATED source schema is present. */
IF COL_LENGTH('TBL_BUS_ACC','gstin') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','challen_id') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','create_dt') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','chal_sale_sub_type') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','partygstno') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','total_amount') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','IRNNo') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','part2state') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','chal_for2bus_cust') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_HEAD_SALES','TDS') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','chal_for2chal_head') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','CGST') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','SGST') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','IGST') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','UGST') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','grand_Total') IS NOT NULL
   AND COL_LENGTH('TBL_CHALLEN_DETAILS_SALES','Rate') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','billing_party_gst_no') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','cust_name') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','pan') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','tan') IS NOT NULL
   AND COL_LENGTH('TBL_STATE','state_code') IS NOT NULL
BEGIN
    DECLARE @sql_recon_adapter NVARCHAR(MAX) = N'/* ============================================================================
   lgt_sp_recon_gst_book_extract
   Adapter: MIGRATED schema (*_SALES tables) -> TBL_RECON_BOOK_DOC
   Idempotent for a company / date window.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_book_extract
(
    @nCompanyRowId     INT,
    @sFromDate         VARCHAR(10),
    @sToDate           VARCHAR(10),
    @nLoginUserRowId   INT = -1,
    @sOurGstin         VARCHAR(20) = ''''
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @dFrom DATE = TRY_CONVERT(DATE, @sFromDate);
    DECLARE @dTo   DATE = TRY_CONVERT(DATE, @sToDate);

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR(''A valid company is required.'', 16, 1);
        RETURN;
    END
    IF @dFrom IS NULL OR @dTo IS NULL OR @dFrom > @dTo
    BEGIN
        RAISERROR(''A valid From/To date range is required.'', 16, 1);
        RETURN;
    END

    DECLARE @dToExclusive DATE = DATEADD(DAY, 1, @dTo);
    DECLARE @sGstin VARCHAR(20) = NULLIF(LTRIM(RTRIM(ISNULL(@sOurGstin, ''''))), '''');

    IF @sGstin IS NULL
        SELECT TOP (1) @sGstin = NULLIF(LTRIM(RTRIM(gstin)), '''')
        FROM TBL_BUS_ACC
        WHERE row_id = @nCompanyRowId;

    IF @sGstin IS NULL SET @sGstin = '''';

    BEGIN TRANSACTION;

    /* Replace only the adapter''s own output for this period. */
    DELETE FROM TBL_RECON_BOOK_DOC
    WHERE company2bus_acc = @nCompanyRowId
      AND schema_variant = ''MIGRATED''
      AND book_source = ''SALES''
      AND doc_date >= @dFrom
      AND doc_date < @dToExclusive;

    ;WITH Base AS
    (
        SELECT
            h.row_id,
            h.challen_id,
            h.create_dt,
            CASE
                WHEN UPPER(ISNULL(h.chal_sale_sub_type, '''')) IN (''CN'', ''CR'', ''CRN'', ''CREDIT'') THEN ''CRN''
                WHEN UPPER(ISNULL(h.chal_sale_sub_type, '''')) IN (''DN'', ''DBN'', ''DEBIT'')  THEN ''DBN''
                ELSE ''INV''
            END AS doc_type,
            ISNULL(NULLIF(LTRIM(RTRIM(h.partygstno)), ''''), NULLIF(LTRIM(RTRIM(c.billing_party_gst_no)), '''')) AS counterparty_gstin,
            ISNULL(c.cust_name, '''') AS counterparty_name,
            ISNULL(c.pan, '''') AS counterparty_pan,
            ISNULL(c.tan, '''') AS counterparty_tan,
            CONVERT(VARCHAR(10), st.state_code) AS place_of_supply,
            COUNT(d.row_id) AS line_count,
            SUM(ISNULL(d.CGST, 0)) AS cgst,
            SUM(ISNULL(d.SGST, 0)) AS sgst,
            SUM(ISNULL(d.IGST, 0)) AS igst,
            SUM(ISNULL(d.UGST, 0)) AS cess,
            SUM(ISNULL(d.grand_Total, 0)) AS line_total,
            MAX(CASE WHEN ISNULL(d.Rate, 0) > 0 THEN d.Rate ELSE 0 END) AS gst_rate,
            MAX(ISNULL(h.IRNNo, '''')) AS irn
        FROM TBL_CHALLEN_HEAD_SALES h
        LEFT JOIN TBL_BUS_CUST c
               ON c.row_id = h.chal_for2bus_cust
        LEFT JOIN TBL_STATE st
               ON st.row_id = h.part2state
        LEFT JOIN TBL_CHALLEN_DETAILS_SALES d
               ON d.chal_for2chal_head = h.row_id
        WHERE h.create_dt >= @dFrom
          AND h.create_dt < @dToExclusive
        GROUP BY
            h.row_id, h.challen_id, h.create_dt, h.chal_sale_sub_type,
            h.partygstno, h.total_amount, h.IRNNo,
            c.billing_party_gst_no, c.cust_name, c.pan, c.tan,
            st.state_code
    ),
    Prepared AS
    (
        SELECT
            b.*,
            CASE
                WHEN b.line_count = 0 THEN ISNULL(h.total_amount, 0)
                ELSE b.line_total
            END AS invoice_value,
            CASE
                WHEN b.line_count = 0 THEN ISNULL(h.total_amount, 0) - (b.cgst + b.sgst + b.igst + b.cess)
                ELSE b.line_total - (b.cgst + b.sgst + b.igst + b.cess)
            END AS taxable_value,
            /* Same normalisation as Gstr1Parser.NormalizeDocNo: uppercase, strip
               whitespace, then drop leading zeros only for purely numeric numbers. */
            CASE
                WHEN n.v <> '''' AND n.v NOT LIKE ''%[^0-9]%'' THEN
                    CASE
                        WHEN PATINDEX(''%[^0]%'', n.v + ''X'') > LEN(n.v) THEN ''0''
                        ELSE SUBSTRING(n.v, PATINDEX(''%[^0]%'', n.v + ''X''), LEN(n.v))
                    END
                ELSE n.v
            END AS doc_no_norm
        FROM Base b
        JOIN TBL_CHALLEN_HEAD_SALES h ON h.row_id = b.row_id
        CROSS APPLY
        (
            SELECT UPPER(REPLACE(LTRIM(RTRIM(ISNULL(b.challen_id, ''''))), '' '', '''')) AS v
        ) n
    )
    INSERT INTO TBL_RECON_BOOK_DOC
    (
        row_id, company2bus_acc, dept_row_id, gstin, schema_variant, book_source,
        source_table, source_row_id, doc_type, doc_no, doc_no_raw, doc_date, fy, period,
        counterparty_name, counterparty_gstin, counterparty_pan, counterparty_tan,
        taxable_value, igst, cgst, sgst, cess, invoice_value,
        tds_amount, tds_rate, section_code, place_of_supply, reverse_charge, irn,
        match_key, raw_ref, create_date, create_user
    )
    SELECT
        /* Use the source sales row id so a refresh reinserts the same row id
           and manual match decisions stay attached. */
        p.row_id,
        @nCompanyRowId,
        NULL,
        @sGstin,
        ''MIGRATED'',
        ''SALES'',
        ''TBL_CHALLEN_HEAD_SALES'',
        p.row_id,
        p.doc_type,
        p.doc_no_norm,
        ISNULL(p.challen_id, ''''),
        CONVERT(DATE, p.create_dt),
        CASE
            WHEN MONTH(p.create_dt) >= 4
                THEN CAST(YEAR(p.create_dt) AS VARCHAR(4)) + ''-'' + RIGHT(CAST(YEAR(p.create_dt) + 1 AS VARCHAR(4)), 2)
            ELSE CAST(YEAR(p.create_dt) - 1 AS VARCHAR(4)) + ''-'' + RIGHT(CAST(YEAR(p.create_dt) AS VARCHAR(4)), 2)
        END,
        FORMAT(p.create_dt, ''yyyy-MM''),
        p.counterparty_name,
        p.counterparty_gstin,
        p.counterparty_pan,
        p.counterparty_tan,
        p.taxable_value,
        p.igst,
        p.cgst,
        p.sgst,
        p.cess,
        p.invoice_value,
        ISNULL(h.TDS, 0),
        NULL,   -- TDS rate is not a GST field; the TDS adapter populates it separately.
        NULL,
        p.place_of_supply,
        0,
        NULLIF(LTRIM(RTRIM(p.irn)), ''''),
        CONCAT(
            @sGstin, ''|'',
            ISNULL(p.counterparty_gstin, ''''), ''|'',
            p.doc_no_norm, ''|'',
            CONVERT(VARCHAR(10), p.create_dt, 23), ''|'',
            p.doc_type
        ),
        CONCAT(''TBL_CHALLEN_HEAD_SALES:'', p.row_id),
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Prepared p
    JOIN TBL_CHALLEN_HEAD_SALES h ON h.row_id = p.row_id;

    COMMIT TRANSACTION;

    SELECT
        COUNT(*)                      AS BookRows,
        ISNULL(SUM(taxable_value), 0) AS TaxableValue,
        ISNULL(SUM(igst), 0)          AS Igst,
        ISNULL(SUM(cgst), 0)          AS Cgst,
        ISNULL(SUM(sgst), 0)          AS Sgst,
        ISNULL(SUM(cess), 0)          AS Cess
    FROM TBL_RECON_BOOK_DOC
    WHERE company2bus_acc = @nCompanyRowId
      AND schema_variant = ''MIGRATED''
      AND book_source = ''SALES''
      AND doc_date >= @dFrom
      AND doc_date < @dToExclusive;
END';
    EXEC sys.sp_executesql @sql_recon_adapter;
    PRINT 'lgt_sp_recon_gst_book_extract created (MIGRATED schema detected).';
END
ELSE
BEGIN
    PRINT 'lgt_sp_recon_gst_book_extract skipped (MIGRATED schema not present).';
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_book_extract.sql ===== */

/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_book_extract_legacy.sql ===== */
/* lgt_sp_recon_gst_book_extract_legacy is created only when the LEGACY source schema is present. */
IF COL_LENGTH('TBL_BUS_ACC','GST_NO') IS NOT NULL
   AND COL_LENGTH('TBL_VMASTER','vch_date') IS NOT NULL
   AND COL_LENGTH('TBL_VMASTER','doc_num') IS NOT NULL
   AND COL_LENGTH('TBL_VMASTER','vch_remarks') IS NOT NULL
   AND COL_LENGTH('TBL_VMASTER','vmaster2vouchertype') IS NOT NULL
   AND COL_LENGTH('TBL_VOUCHER_DETAIL','voucherdetail2vmaster') IS NOT NULL
   AND COL_LENGTH('TBL_VOUCHER_DETAIL','voucherdetail2ledgers') IS NOT NULL
   AND COL_LENGTH('TBL_VOUCHER_DETAIL','amount') IS NOT NULL
   AND COL_LENGTH('TBL_LEDGERS','sub_name') IS NOT NULL
   AND COL_LENGTH('TBL_LEDGERS','groupname') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','bus_cust_ledger2ledgers') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','billing_party_gst_no') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','cust_name') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','pan') IS NOT NULL
   AND COL_LENGTH('TBL_BUS_CUST','tan') IS NOT NULL
BEGIN
    DECLARE @sql_recon_adapter NVARCHAR(MAX) = N'/* ============================================================================
   lgt_sp_recon_gst_book_extract_legacy
   Adapter: LEGACY schema (TBL_VMASTER / TBL_VOUCHER_DETAIL / TBL_LEDGERS)
            -> TBL_RECON_BOOK_DOC

   Used when the database does not have the migrated *_SALES tables (FTCUAT).

   @sBookSource = ''SALES''    -> sales vouchers + sales credit/debit notes
                  ''PURCHASE'' -> GST-bearing purchase vouchers + purchase
                                credit/debit notes

   Purchase invoice numbers live in TBL_VMASTER.vch_remarks, not in doc_num.
   The SQL adapter copies the remarks into raw_ref; the C# normaliser then
   extracts BILL NO / bill date and rewrites doc_no / doc_date / match_key.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_book_extract_legacy
(
    @nCompanyRowId     INT,
    @sFromDate         VARCHAR(10),
    @sToDate           VARCHAR(10),
    @sBookSource       VARCHAR(20) = ''PURCHASE'',
    @nLoginUserRowId   INT = -1,
    @sOurGstin         VARCHAR(20) = ''''
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @dFrom DATE = TRY_CONVERT(DATE, @sFromDate);
    DECLARE @dTo   DATE = TRY_CONVERT(DATE, @sToDate);
    DECLARE @sSource VARCHAR(20) = UPPER(LTRIM(RTRIM(ISNULL(@sBookSource, ''PURCHASE''))));

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR(''A valid company is required.'', 16, 1);
        RETURN;
    END
    IF @dFrom IS NULL OR @dTo IS NULL OR @dFrom > @dTo
    BEGIN
        RAISERROR(''A valid From/To date range is required.'', 16, 1);
        RETURN;
    END
    IF @sSource NOT IN (''SALES'', ''PURCHASE'')
    BEGIN
        RAISERROR(''Book source must be SALES or PURCHASE.'', 16, 1);
        RETURN;
    END

    DECLARE @dToExclusive DATE = DATEADD(DAY, 1, @dTo);
    DECLARE @sPartyGroup VARCHAR(30) =
        CASE WHEN @sSource = ''SALES'' THEN ''Sundry Debtors'' ELSE ''Sundry Creditors'' END;
    DECLARE @sGstin VARCHAR(20) = NULLIF(LTRIM(RTRIM(ISNULL(@sOurGstin, ''''))), '''');

    IF @sGstin IS NULL
        SELECT TOP (1) @sGstin = NULLIF(LTRIM(RTRIM(GST_NO)), '''')
        FROM TBL_BUS_ACC
        WHERE row_id = @nCompanyRowId;
    IF @sGstin IS NULL SET @sGstin = '''';

    BEGIN TRANSACTION;

    /* Replace only this adapter''s output for the same voucher window. */
    DELETE b
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND b.schema_variant = ''LEGACY''
      AND b.book_source = @sSource
      AND EXISTS
      (
          SELECT 1
          FROM TBL_VMASTER v
          WHERE v.row_id = b.source_row_id
            AND v.vch_date >= @dFrom
            AND v.vch_date < @dToExclusive
      );

    ;WITH Party AS
    (
        SELECT
            d.voucherdetail2vmaster AS voucher_row_id,
            MAX(l.row_id)           AS party_ledger_id,
            MAX(l.sub_name)         AS party_name,
            SUM(ISNULL(d.amount, 0)) AS party_amount
        FROM TBL_VOUCHER_DETAIL d
        JOIN TBL_LEDGERS l ON l.row_id = d.voucherdetail2ledgers
        WHERE l.groupname = @sPartyGroup
        GROUP BY d.voucherdetail2vmaster
    ),
    Tax AS
    (
        SELECT
            d.voucherdetail2vmaster AS voucher_row_id,
            SUM(CASE WHEN l.sub_name LIKE ''%IGST%'' THEN ISNULL(d.amount, 0) ELSE 0 END) AS igst,
            SUM(CASE WHEN l.sub_name LIKE ''%CGST%'' THEN ISNULL(d.amount, 0) ELSE 0 END) AS cgst,
            SUM(CASE WHEN l.sub_name LIKE ''%SGST%'' OR l.sub_name LIKE ''%UTGST%'' THEN ISNULL(d.amount, 0) ELSE 0 END) AS sgst,
            SUM(CASE WHEN l.sub_name LIKE ''%CESS%'' THEN ISNULL(d.amount, 0) ELSE 0 END) AS cess
        FROM TBL_VOUCHER_DETAIL d
        JOIN TBL_LEDGERS l ON l.row_id = d.voucherdetail2ledgers
        WHERE
        (
            (@sSource = ''SALES'' AND l.groupname = ''GST'')
            OR
            (@sSource = ''PURCHASE'' AND l.groupname IN (''GST'', ''GST (D&T)'')
                AND (l.sub_name LIKE ''INPUT%'' OR l.sub_name IN (''CGST'', ''SGST'', ''IGST'', ''UTGST'', ''CESS'')))
        )
        GROUP BY d.voucherdetail2vmaster
    ),
    Vouchers AS
    (
        SELECT
            v.row_id,
            v.vch_date,
            v.doc_num,
            v.vch_remarks,
            p.party_ledger_id,
            p.party_name,
            ISNULL(p.party_amount, 0) AS party_amount,
            ISNULL(t.igst, 0) AS igst,
            ISNULL(t.cgst, 0) AS cgst,
            ISNULL(t.sgst, 0) AS sgst,
            ISNULL(t.cess, 0) AS cess,
            CASE
                WHEN v.vmaster2vouchertype = 268435458 THEN ''CRN''
                WHEN v.vmaster2vouchertype = 268435459 THEN ''DBN''
                ELSE ''INV''
            END AS doc_type
        FROM TBL_VMASTER v
        JOIN Party p ON p.voucher_row_id = v.row_id
        LEFT JOIN Tax t ON t.voucher_row_id = v.row_id
        WHERE v.vch_date >= @dFrom
          AND v.vch_date < @dToExclusive
          AND
          (
              (@sSource = ''SALES''    AND v.vmaster2vouchertype IN (268435462, 268435458, 268435459))
              OR
              (@sSource = ''PURCHASE'' AND v.vmaster2vouchertype IN (268435461, 268435458, 268435459))
          )
          /* GSTR-2B only contains GST-bearing purchases. */
          AND (@sSource = ''SALES'' OR EXISTS (SELECT 1 FROM Tax tt WHERE tt.voucher_row_id = v.row_id))
    ),
    Master AS
    (
        SELECT
            bc.bus_cust_ledger2ledgers AS party_ledger_id,
            MAX(bc.cust_name) AS master_name,
            MAX(bc.pan) AS pan,
            MAX(bc.tan) AS tan,
            MAX(
                CASE
                    WHEN UPPER(REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(ISNULL(bc.billing_party_gst_no, ''''))), '' '', ''''), ''-'', ''''), '':'', ''''), CHAR(9), ''''))
                         LIKE ''[0-9][0-9][A-Z][A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9][A-Z][0-9A-Z]Z[0-9A-Z]''
                    THEN UPPER(REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(bc.billing_party_gst_no)), '' '', ''''), ''-'', ''''), '':'', ''''), CHAR(9), ''''))
                END
            ) AS gstin
        FROM TBL_BUS_CUST bc
        WHERE bc.bus_cust_ledger2ledgers IS NOT NULL
        GROUP BY bc.bus_cust_ledger2ledgers
    ),
    Prepared AS
    (
        SELECT
            v.*,
            m.gstin AS counterparty_gstin,
            ISNULL(NULLIF(m.master_name, ''''), v.party_name) AS counterparty_name,
            m.pan AS counterparty_pan,
            m.tan AS counterparty_tan,
            CASE
                WHEN v.party_amount = 0 THEN v.igst + v.cgst + v.sgst + v.cess
                ELSE v.party_amount
            END AS invoice_value,
            CASE
                WHEN v.party_amount = 0 THEN 0
                ELSE v.party_amount - (v.igst + v.cgst + v.sgst + v.cess)
            END AS taxable_value,
            /* Normalise the fallback document number the same way as the
               Gstr1Parser: upper-case, strip spaces, drop leading zeros only
               for a purely numeric reference. */
            CASE
                WHEN n.v <> '''' AND n.v NOT LIKE ''%[^0-9]%'' THEN
                    CASE
                        WHEN PATINDEX(''%[^0]%'', n.v + ''X'') > LEN(n.v) THEN ''0''
                        ELSE SUBSTRING(n.v, PATINDEX(''%[^0]%'', n.v + ''X''), LEN(n.v))
                    END
                ELSE n.v
            END AS doc_no_norm
        FROM Vouchers v
        LEFT JOIN Master m ON m.party_ledger_id = v.party_ledger_id
        CROSS APPLY
        (
            SELECT UPPER(REPLACE(LTRIM(RTRIM(ISNULL(v.doc_num, ''''))), '' '', '''')) AS v
        ) n
    )
    INSERT INTO TBL_RECON_BOOK_DOC
    (
        row_id, company2bus_acc, dept_row_id, gstin, schema_variant, book_source,
        source_table, source_row_id, doc_type, doc_no, doc_no_raw, doc_date, fy, period,
        counterparty_name, counterparty_gstin, counterparty_pan, counterparty_tan,
        taxable_value, igst, cgst, sgst, cess, invoice_value,
        tds_amount, tds_rate, section_code, place_of_supply, reverse_charge, irn,
        match_key, raw_ref, create_date, create_user
    )
    SELECT
        /* Use the source voucher id so a refresh reinserts the same row id and
           manual match decisions stay attached. TBL_VMASTER.row_id is unique
           and far above the sequence range used by the MIGRATED adapter. */
        p.row_id,
        @nCompanyRowId,
        NULL,
        @sGstin,
        ''LEGACY'',
        @sSource,
        ''TBL_VMASTER'',
        p.row_id,
        p.doc_type,
        NULLIF(p.doc_no_norm, ''''),
        ISNULL(p.doc_num, ''''),
        CONVERT(DATE, p.vch_date),
        CASE
            WHEN MONTH(p.vch_date) >= 4
                THEN CAST(YEAR(p.vch_date) AS VARCHAR(4)) + ''-'' + RIGHT(CAST(YEAR(p.vch_date) + 1 AS VARCHAR(4)), 2)
            ELSE CAST(YEAR(p.vch_date) - 1 AS VARCHAR(4)) + ''-'' + RIGHT(CAST(YEAR(p.vch_date) AS VARCHAR(4)), 2)
        END,
        FORMAT(p.vch_date, ''yyyy-MM''),
        p.counterparty_name,
        p.counterparty_gstin,
        NULLIF(p.counterparty_pan, ''''),
        NULLIF(p.counterparty_tan, ''''),
        p.taxable_value,
        p.igst,
        p.cgst,
        p.sgst,
        p.cess,
        p.invoice_value,
        0,
        NULL,
        NULL,
        LEFT(p.counterparty_gstin, 2),
        0,
        NULL,
        CONCAT(
            @sGstin, ''|'',
            ISNULL(p.counterparty_gstin, ''''), ''|'',
            ISNULL(p.doc_no_norm, ''''), ''|'',
            CONVERT(VARCHAR(10), p.vch_date, 23), ''|'',
            p.doc_type
        ),
        p.vch_remarks,
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Prepared p;

    COMMIT TRANSACTION;

    SELECT
        @sSource AS BookSource,
        COUNT(*) AS BookRows,
        ISNULL(SUM(b.taxable_value), 0) AS TaxableValue,
        ISNULL(SUM(b.igst), 0) AS Igst,
        ISNULL(SUM(b.cgst), 0) AS Cgst,
        ISNULL(SUM(b.sgst), 0) AS Sgst,
        ISNULL(SUM(b.cess), 0) AS Cess
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND b.schema_variant = ''LEGACY''
      AND b.book_source = @sSource
      AND EXISTS
      (
          SELECT 1 FROM TBL_VMASTER v
          WHERE v.row_id = b.source_row_id
            AND v.vch_date >= @dFrom
            AND v.vch_date < @dToExclusive
      );
END';
    EXEC sys.sp_executesql @sql_recon_adapter;
    PRINT 'lgt_sp_recon_gst_book_extract_legacy created (LEGACY schema detected).';
END
ELSE
BEGIN
    PRINT 'lgt_sp_recon_gst_book_extract_legacy skipped (LEGACY schema not present).';
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_book_extract_legacy.sql ===== */

/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_match_run.sql ===== */
/* ============================================================================
   lgt_sp_recon_gst_match_run
   Set-based match for BOOK_VS_GSTR1.  Preserves MANUAL decisions.

   Pass 1: exact match on the stored match_key (GSTIN + counterparty + doc no
           + date + doc type).
   Pass 2: key match on GSTIN + counterparty + doc no + doc type with the
           configured date tolerance.  This prevents a date drift from turning
           an otherwise correct invoice into a missing item.
   B2C / B2CL / B2CS / NIL are aggregate sections. They are included in the
   GSTR-1 vs 3B control but are not invoice-matched against sales books.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_match_run
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
    @sMatchScope     VARCHAR(30) = 'BOOK_VS_GSTR1',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF ISNULL(@sReturnPeriod, '') = ''
    BEGIN
        RAISERROR('A return period (yyyy-MM) is required.', 16, 1);
        RETURN;
    END
    IF @sMatchScope <> 'BOOK_VS_GSTR1'
    BEGIN
        RAISERROR('MVP supports BOOK_VS_GSTR1 only. Other scopes run through the 2B / 3B control procedures.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    DECLARE @nPctTolerance DECIMAL(9,4) = 0.5000;
    DECLARE @nDateTolerance INT = 0;
    SELECT TOP (1)
        @nAbsTolerance  = ISNULL(amount_tolerance_abs, 1.00),
        @nPctTolerance  = ISNULL(amount_tolerance_percent, 0.5000),
        @nDateTolerance = ISNULL(date_tolerance_days, 0)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    /* Auto matches are rebuilt. Manual decisions are never touched. */
    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    /* Drop decisions whose underlying book/portal document no longer exists. */
    DELETE m
    FROM TBL_RECON_GST_MATCH m
    WHERE m.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
      AND m.match_scope = @sMatchScope
      AND m.return_period = @sReturnPeriod
      AND
      (
          (m.book_row_id IS NOT NULL AND NOT EXISTS
              (SELECT 1 FROM TBL_RECON_BOOK_DOC b WHERE b.row_id = m.book_row_id))
          OR
          (m.gst_doc2recon_gst_doc IS NOT NULL AND NOT EXISTS
              (SELECT 1 FROM TBL_RECON_GST_DOC d WHERE d.row_id = m.gst_doc2recon_gst_doc))
      );

    /* 1. Exact match on the document key, paired by value/tax.
          A customer may reuse a document number (for example a generic
          E0000001 series).  Pairing one portal row per key would let one
          portal document satisfy several book rows and leave the remaining
          portal documents falsely missing. */
    ;WITH Book AS
    (
        SELECT
            b.row_id,
            b.match_key,
            b.taxable_value,
            ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0) AS tax_value
        FROM TBL_RECON_BOOK_DOC b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
          AND b.book_source = 'SALES'
          AND b.schema_variant IN ('MIGRATED', 'LEGACY')
          AND b.period = @sReturnPeriod
    ),
    Portal AS
    (
        SELECT
            d.row_id,
            d.match_key,
            d.taxable_value,
            ISNULL(d.igst, 0) + ISNULL(d.cgst, 0) + ISNULL(d.sgst, 0) + ISNULL(d.cess, 0) AS tax_value
        FROM TBL_RECON_GST_DOC d
        WHERE d.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
          AND d.return_type = 'GSTR1'
          AND d.return_period = @sReturnPeriod
    ),
    Candidate AS
    (
        SELECT
            b.row_id AS book_row_id,
            p.row_id AS portal_row_id,
            ROW_NUMBER() OVER
            (
                PARTITION BY b.row_id
                ORDER BY ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)),
                         ABS(p.tax_value - b.tax_value),
                         p.row_id
            ) AS book_rank,
            ROW_NUMBER() OVER
            (
                PARTITION BY p.row_id
                ORDER BY ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)),
                         ABS(p.tax_value - b.tax_value),
                         b.row_id
            ) AS portal_rank
        FROM Book b
        JOIN Portal p
          ON p.match_key = b.match_key
        WHERE ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= @nAbsTolerance
          AND ABS(p.tax_value - b.tax_value) <= @nAbsTolerance
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.book_row_id = b.row_id
                AND m.match_type = 'MANUAL'
          )
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.gst_doc2recon_gst_doc = p.row_id
                AND m.match_type = 'MANUAL'
          )
    )
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        @sMatchScope,
        @sReturnPeriod,
        b.book_source,
        b.row_id,
        p.row_id,
        p.section,
        ISNULL(b.taxable_value, 0),
        ISNULL(p.taxable_value, 0),
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0),
        ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0),
        ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0),
        (ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
            - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0)),
        'MATCHED',
        'AUTO_EXACT',
        100,
        NULL,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Candidate c
    JOIN TBL_RECON_BOOK_DOC b ON b.row_id = c.book_row_id
    JOIN TBL_RECON_GST_DOC p ON p.row_id = c.portal_row_id
    WHERE c.book_rank = 1
      AND c.portal_rank = 1;

    /* 1b. Key match with date tolerance.  The key excludes the date so a small
           date drift does not create a false missing invoice. */
    ;WITH BookCandidate AS
    (
        SELECT
            b.*,
            ROW_NUMBER() OVER
            (
                PARTITION BY b.gstin, b.counterparty_gstin, b.doc_no, b.doc_type
                ORDER BY b.row_id
            ) AS rn
        FROM TBL_RECON_BOOK_DOC b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
          AND b.book_source = 'SALES'
          AND b.schema_variant IN ('MIGRATED', 'LEGACY')
          AND b.period = @sReturnPeriod
          AND ISNULL(b.doc_no, '') <> ''
          AND ISNULL(b.counterparty_gstin, '') <> ''
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.book_row_id = b.row_id
          )
    ),
    PortalCandidate AS
    (
        SELECT
            d.*,
            ROW_NUMBER() OVER
            (
                PARTITION BY d.our_gstin, d.counterparty_gstin, d.doc_no, d.doc_type
                ORDER BY d.row_id
            ) AS rn
        FROM TBL_RECON_GST_DOC d
        WHERE d.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
          AND d.return_type = 'GSTR1'
          AND d.return_period = @sReturnPeriod
          AND ISNULL(d.doc_no, '') <> ''
          AND ISNULL(d.counterparty_gstin, '') <> ''
          AND d.section NOT IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.gst_doc2recon_gst_doc = d.row_id
          )
    )
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        @sMatchScope,
        @sReturnPeriod,
        b.book_source,
        b.row_id,
        p.row_id,
        p.section,
        ISNULL(b.taxable_value, 0),
        ISNULL(p.taxable_value, 0),
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0),
        ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0),
        ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0),
        (ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
            - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0)),
        CASE
            WHEN ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= @nAbsTolerance
             AND ABS((ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
                   - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0))) <= @nAbsTolerance
             AND ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) <= @nDateTolerance
                THEN 'MATCHED'
            ELSE 'MATCHED_WITH_DIFFERENCE'
        END,
        'AUTO_NORMALIZED',
        90,
        CASE
            WHEN ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) > @nDateTolerance THEN 'DATE_DIFFERENCE'
            WHEN ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) > @nAbsTolerance
              OR ABS((ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
                   - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0))) > @nAbsTolerance
                THEN 'VALUE_DIFFERENCE'
            ELSE NULL
        END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM BookCandidate b
    JOIN PortalCandidate p
      ON p.our_gstin = b.gstin
     AND p.counterparty_gstin = b.counterparty_gstin
     AND p.doc_no = b.doc_no
     AND p.doc_type = b.doc_type
     AND p.rn = b.rn;

    /* 2. Book rows with no portal document. */
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        @sMatchScope,
        @sReturnPeriod,
        b.book_source,
        b.row_id,
        NULL,
        'B2B',
        ISNULL(b.taxable_value, 0),
        NULL,
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0),
        NULL,
        NULL,
        NULL,
        'MISSING_IN_GSTR1',
        'AUTO_NONE',
        0,
        'NOT_IN_GSTR1',
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
      AND b.book_source = 'SALES'
      AND b.schema_variant IN ('MIGRATED', 'LEGACY')
      AND b.period = @sReturnPeriod
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.book_row_id = b.row_id
      );

    /* 3. Portal documents with no book row.  B2C/B2CL/B2CS/NIL are aggregate
          sections and are not invoice-matched against sales books. */
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        @sMatchScope,
        @sReturnPeriod,
        NULL,
        NULL,
        d.row_id,
        d.section,
        NULL,
        ISNULL(d.taxable_value, 0),
        NULL,
        ISNULL(d.igst, 0) + ISNULL(d.cgst, 0) + ISNULL(d.sgst, 0) + ISNULL(d.cess, 0),
        NULL,
        NULL,
        'MISSING_IN_BOOKS',
        'AUTO_NONE',
        0,
        'NOT_IN_BOOKS',
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_GST_DOC d
    WHERE d.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
      AND d.return_type = 'GSTR1'
      AND d.return_period = @sReturnPeriod
      AND ISNULL(d.section, '') NOT IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.gst_doc2recon_gst_doc = d.row_id
      );

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS MatchRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status = 'MATCHED_WITH_DIFFERENCE' THEN 1 ELSE 0 END) AS DifferenceRows,
        SUM(CASE WHEN match_status = 'MISSING_IN_GSTR1' THEN 1 ELSE 0 END) AS MissingInGstr1,
        SUM(CASE WHEN match_status = 'MISSING_IN_BOOKS' THEN 1 ELSE 0 END) AS MissingInBooks,
        (SELECT COUNT(*)
         FROM TBL_RECON_GST_DOC d
         WHERE d.company2bus_acc = @nCompanyRowId
           AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
           AND d.return_type = 'GSTR1'
           AND d.return_period = @sReturnPeriod
           AND d.section IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')) AS B2cRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod;
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_match_run.sql ===== */
/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_match_run_2b.sql ===== */
/* ============================================================================
   lgt_sp_recon_gst_match_run_2b
   BOOK_VS_GSTR2B match.

   Two passes:
     1. Document match on our GSTIN + supplier GSTIN + normalised invoice no
        + doc type. Date is compared with a tolerance, not part of the key.
     2. If TBL_RECON_SETTING.allow_aggregate_match = 1, the remaining book and
        portal documents are grouped by supplier GSTIN for the period and
        compared as supplier-period totals. This is required for legacy books
        where the invoice number is missing or free text.

   Manual decisions are preserved, exactly like the GSTR-1 match procedure.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_match_run_2b
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
    @sMatchScope     VARCHAR(30) = 'BOOK_VS_GSTR2B',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF ISNULL(@sReturnPeriod, '') = ''
    BEGIN
        RAISERROR('A return period (yyyy-MM) is required.', 16, 1);
        RETURN;
    END
    IF @sMatchScope <> 'BOOK_VS_GSTR2B'
    BEGIN
        RAISERROR('This procedure supports BOOK_VS_GSTR2B only.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    DECLARE @nPctTolerance DECIMAL(9,4) = 0.5000;
    DECLARE @nDateTolerance INT = 0;
    DECLARE @bAggregate BIT = 0;

    SELECT TOP (1)
        @nAbsTolerance  = ISNULL(amount_tolerance_abs, 1.00),
        @nPctTolerance  = ISNULL(amount_tolerance_percent, 0.5000),
        @nDateTolerance = ISNULL(date_tolerance_days, 0),
        @bAggregate     = ISNULL(allow_aggregate_match, 0)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    /* Drop decisions whose underlying book/portal document no longer exists. */
    DELETE m
    FROM TBL_RECON_GST_MATCH m
    WHERE m.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
      AND m.match_scope = @sMatchScope
      AND m.return_period = @sReturnPeriod
      AND
      (
          (m.book_row_id IS NOT NULL AND NOT EXISTS
              (SELECT 1 FROM TBL_RECON_BOOK_DOC b WHERE b.row_id = m.book_row_id))
          OR
          (m.gst_doc2recon_gst_doc IS NOT NULL AND NOT EXISTS
              (SELECT 1 FROM TBL_RECON_GST_DOC d WHERE d.row_id = m.gst_doc2recon_gst_doc))
      );

    /* ------------------------------------------------------------------
       Stage the book purchase side.
       ------------------------------------------------------------------ */
    IF OBJECT_ID('tempdb..#Book') IS NOT NULL DROP TABLE #Book;
    SELECT
        b.row_id,
        b.gstin,
        b.counterparty_gstin,
        b.doc_no,
        b.doc_type,
        b.doc_date,
        ISNULL(b.taxable_value, 0) AS taxable_value,
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0) AS tax,
        b.counterparty_name,
        CASE
            WHEN ISNULL(b.doc_no, '') <> '' AND ISNULL(b.counterparty_gstin, '') <> ''
            THEN ROW_NUMBER() OVER
                 (
                     PARTITION BY b.gstin, b.counterparty_gstin, b.doc_no, b.doc_type
                     ORDER BY b.row_id
                 )
            ELSE NULL
        END AS key_rn
    INTO #Book
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
      AND b.book_source = 'PURCHASE'
      AND b.period = @sReturnPeriod;

    /* ------------------------------------------------------------------
       Stage the GSTR-2B side.
       ------------------------------------------------------------------ */
    IF OBJECT_ID('tempdb..#Portal') IS NOT NULL DROP TABLE #Portal;
    SELECT
        d.row_id,
        d.our_gstin,
        d.counterparty_gstin,
        d.doc_no,
        d.doc_type,
        d.doc_date,
        ISNULL(d.taxable_value, 0) AS taxable_value,
        ISNULL(d.igst, 0) + ISNULL(d.cgst, 0) + ISNULL(d.sgst, 0) + ISNULL(d.cess, 0) AS tax,
        d.counterparty_name,
        d.section,
        CASE
            WHEN ISNULL(d.doc_no, '') <> '' AND ISNULL(d.counterparty_gstin, '') <> ''
            THEN ROW_NUMBER() OVER
                 (
                     PARTITION BY d.our_gstin, d.counterparty_gstin, d.doc_no, d.doc_type
                     ORDER BY d.row_id
                 )
            ELSE NULL
        END AS key_rn
    INTO #Portal
    FROM TBL_RECON_GST_DOC d
    WHERE d.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
      AND d.return_type = 'GSTR2B'
      AND d.return_period = @sReturnPeriod;

    /* ------------------------------------------------------------------
       1. Document match.
       ------------------------------------------------------------------ */
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, counterparty_gstin, counterparty_name,
        book_doc_count, return_doc_count,
        create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        @sMatchScope,
        @sReturnPeriod,
        'PURCHASE',
        b.row_id,
        p.row_id,
        p.section,
        b.taxable_value,
        p.taxable_value,
        b.tax,
        p.tax,
        p.taxable_value - b.taxable_value,
        p.tax - b.tax,
        CASE
            WHEN ABS(p.taxable_value - b.taxable_value)
                 <= @nAbsTolerance + (ABS(p.taxable_value) * @nPctTolerance / 100.0)
             AND ABS(p.tax - b.tax)
                 <= @nAbsTolerance + (ABS(p.tax) * @nPctTolerance / 100.0)
             AND ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) <= @nDateTolerance
                THEN 'MATCHED'
            ELSE 'MATCHED_WITH_DIFFERENCE'
        END,
        'AUTO_EXACT',
        100,
        CASE
            WHEN ABS(p.taxable_value - b.taxable_value)
                 <= @nAbsTolerance + (ABS(p.taxable_value) * @nPctTolerance / 100.0)
             AND ABS(p.tax - b.tax)
                 <= @nAbsTolerance + (ABS(p.tax) * @nPctTolerance / 100.0)
             AND ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) <= @nDateTolerance
                THEN NULL
            WHEN ABS(p.taxable_value - b.taxable_value)
                 <= @nAbsTolerance + (ABS(p.taxable_value) * @nPctTolerance / 100.0)
             AND ABS(p.tax - b.tax)
                 <= @nAbsTolerance + (ABS(p.tax) * @nPctTolerance / 100.0)
                THEN 'DATE_DIFFERENCE'
            ELSE 'VALUE_DIFFERENCE'
        END,
        'OPEN',
        b.counterparty_gstin,
        b.counterparty_name,
        1,
        1,
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM #Book b
    JOIN #Portal p
      ON p.our_gstin = b.gstin
     AND p.counterparty_gstin = b.counterparty_gstin
     AND p.doc_no = b.doc_no
     AND p.doc_type = b.doc_type
     AND p.key_rn = 1
    WHERE b.key_rn = 1
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.book_row_id = b.row_id
            AND m.match_type = 'MANUAL'
      )
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.gst_doc2recon_gst_doc = p.row_id
            AND m.match_type = 'MANUAL'
      );

    /* ------------------------------------------------------------------
       2a. Aggregate fallback.
       ------------------------------------------------------------------ */
    IF @bAggregate = 1
    BEGIN
        IF OBJECT_ID('tempdb..#UnmatchedBook') IS NOT NULL DROP TABLE #UnmatchedBook;
        SELECT b.*
        INTO #UnmatchedBook
        FROM #Book b
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.book_row_id = b.row_id
        );

        IF OBJECT_ID('tempdb..#UnmatchedPortal') IS NOT NULL DROP TABLE #UnmatchedPortal;
        SELECT p.*
        INTO #UnmatchedPortal
        FROM #Portal p
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.gst_doc2recon_gst_doc = p.row_id
        );

        ;WITH BookGroup AS
        (
            SELECT
                gstin,
                counterparty_gstin,
                MAX(counterparty_name) AS counterparty_name,
                COUNT(*) AS doc_count,
                SUM(taxable_value) AS taxable_value,
                SUM(tax) AS tax
            FROM #UnmatchedBook
            WHERE ISNULL(counterparty_gstin, '') <> ''
            GROUP BY gstin, counterparty_gstin
        ),
        PortalGroup AS
        (
            SELECT
                our_gstin AS gstin,
                counterparty_gstin,
                MAX(counterparty_name) AS counterparty_name,
                COUNT(*) AS doc_count,
                SUM(taxable_value) AS taxable_value,
                SUM(tax) AS tax
            FROM #UnmatchedPortal
            WHERE ISNULL(counterparty_gstin, '') <> ''
            GROUP BY our_gstin, counterparty_gstin
        ),
        Grouped AS
        (
            SELECT
                COALESCE(b.gstin, p.gstin) AS gstin,
                COALESCE(b.counterparty_gstin, p.counterparty_gstin) AS counterparty_gstin,
                COALESCE(b.counterparty_name, p.counterparty_name) AS counterparty_name,
                ISNULL(b.doc_count, 0) AS book_count,
                ISNULL(p.doc_count, 0) AS portal_count,
                ISNULL(b.taxable_value, 0) AS book_value,
                ISNULL(p.taxable_value, 0) AS portal_value,
                ISNULL(b.tax, 0) AS book_tax,
                ISNULL(p.tax, 0) AS portal_tax
            FROM BookGroup b
            FULL OUTER JOIN PortalGroup p
              ON p.gstin = b.gstin
             AND p.counterparty_gstin = b.counterparty_gstin
        )
        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            'PURCHASE',
            NULL,
            NULL,
            'AGG',
            g.book_value,
            g.portal_value,
            g.book_tax,
            g.portal_tax,
            g.portal_value - g.book_value,
            g.portal_tax - g.book_tax,
            CASE
                WHEN g.book_count > 0 AND g.portal_count > 0
                 AND ABS(g.portal_value - g.book_value)
                     <= @nAbsTolerance + (ABS(g.portal_value) * @nPctTolerance / 100.0)
                 AND ABS(g.portal_tax - g.book_tax)
                     <= @nAbsTolerance + (ABS(g.portal_tax) * @nPctTolerance / 100.0)
                    THEN 'MATCHED'
                WHEN g.book_count > 0 AND g.portal_count > 0
                    THEN 'MATCHED_WITH_DIFFERENCE'
                WHEN g.book_count > 0
                    THEN 'MISSING_IN_GSTR2B'
                ELSE 'MISSING_IN_BOOKS'
            END,
            'AUTO_AGGREGATE',
            50,
            CASE
                WHEN g.book_count > 0 AND g.portal_count > 0 THEN 'AGGREGATE_SUPPLIER_PERIOD'
                WHEN g.book_count > 0 THEN 'NOT_IN_GSTR2B'
                ELSE 'NOT_IN_BOOKS'
            END,
            'OPEN',
            g.counterparty_gstin,
            g.counterparty_name,
            g.book_count,
            g.portal_count,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Grouped g
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.match_type = 'MANUAL'
              AND m.counterparty_gstin = g.counterparty_gstin
        );

        /* Rows without a supplier GSTIN cannot be aggregated safely. */
        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            'PURCHASE',
            b.row_id,
            NULL,
            'B2B',
            b.taxable_value,
            NULL,
            b.tax,
            NULL,
            NULL,
            NULL,
            'MISSING_IN_GSTR2B',
            'AUTO_NONE',
            0,
            'COUNTERPARTY_GSTIN_MISSING',
            'OPEN',
            NULL,
            b.counterparty_name,
            1,
            0,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #UnmatchedBook b
        WHERE ISNULL(b.counterparty_gstin, '') = '';

        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            NULL,
            NULL,
            p.row_id,
            p.section,
            NULL,
            p.taxable_value,
            NULL,
            p.tax,
            NULL,
            NULL,
            'MISSING_IN_BOOKS',
            'AUTO_NONE',
            0,
            'COUNTERPARTY_GSTIN_MISSING',
            'OPEN',
            NULL,
            p.counterparty_name,
            0,
            1,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #UnmatchedPortal p
        WHERE ISNULL(p.counterparty_gstin, '') = '';
    END
    ELSE
    BEGIN
        /* No aggregate fallback: report every residual document. */
        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            'PURCHASE',
            b.row_id,
            NULL,
            'B2B',
            b.taxable_value,
            NULL,
            b.tax,
            NULL,
            NULL,
            NULL,
            'MISSING_IN_GSTR2B',
            'AUTO_NONE',
            0,
            CASE WHEN ISNULL(b.counterparty_gstin, '') = '' THEN 'COUNTERPARTY_GSTIN_MISSING' ELSE 'NOT_IN_GSTR2B' END,
            'OPEN',
            b.counterparty_gstin,
            b.counterparty_name,
            1,
            0,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #Book b
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.book_row_id = b.row_id
        );

        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            NULL,
            NULL,
            p.row_id,
            p.section,
            NULL,
            p.taxable_value,
            NULL,
            p.tax,
            NULL,
            NULL,
            'MISSING_IN_BOOKS',
            'AUTO_NONE',
            0,
            'NOT_IN_BOOKS',
            'OPEN',
            p.counterparty_gstin,
            p.counterparty_name,
            0,
            1,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #Portal p
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.gst_doc2recon_gst_doc = p.row_id
        );
    END

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS MatchRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status = 'MATCHED_WITH_DIFFERENCE' THEN 1 ELSE 0 END) AS DifferenceRows,
        SUM(CASE WHEN match_status = 'MISSING_IN_GSTR2B' THEN 1 ELSE 0 END) AS MissingInGstr2B,
        SUM(CASE WHEN match_status = 'MISSING_IN_BOOKS' THEN 1 ELSE 0 END) AS MissingInBooks,
        SUM(CASE WHEN match_type = 'AUTO_AGGREGATE' THEN 1 ELSE 0 END) AS AggregateRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod;
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gst_match_run_2b.sql ===== */
/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gstr3b_control_run.sql ===== */
/* ============================================================================
   lgt_sp_recon_gstr3b_control_run
   Summary-level control: GSTR-1 aggregate vs filed GSTR-3B rows.
   Never invoice-matched.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gstr3b_control_run
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF ISNULL(@sReturnPeriod, '') = ''
    BEGIN
        RAISERROR('A return period (yyyy-MM) is required.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    SELECT TOP (1) @nAbsTolerance = ISNULL(amount_tolerance_abs, 1.00)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR1_VS_3B'
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    ;WITH Gstr1 AS
    (
        SELECT
            SUM(CASE
                    WHEN section IN ('B2B', 'B2BA', 'B2CL', 'B2CLA', 'B2CS', 'B2CSA')
                        THEN ISNULL(taxable_value, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'DBN'
                        THEN ISNULL(taxable_value, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'CRN'
                        THEN -ISNULL(taxable_value, 0)
                    ELSE 0
                END) AS osup_taxable,
            SUM(CASE
                    WHEN section IN ('B2B', 'B2BA', 'B2CL', 'B2CLA', 'B2CS', 'B2CSA')
                        THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'DBN'
                        THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'CRN'
                        THEN -(ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0))
                    ELSE 0
                END) AS osup_tax,
            SUM(CASE WHEN section IN ('EXP', 'EXPA') THEN ISNULL(taxable_value, 0) ELSE 0 END) AS exp_taxable,
            SUM(CASE WHEN section IN ('EXP', 'EXPA') THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0) ELSE 0 END) AS exp_tax,
            SUM(CASE WHEN section IN ('NIL') THEN ISNULL(taxable_value, 0) ELSE 0 END) AS nil_taxable
        FROM TBL_RECON_GST_DOC
        WHERE company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
          AND return_type = 'GSTR1'
          AND return_period = @sReturnPeriod
    )
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        'GSTR1_VS_3B',
        @sReturnPeriod,
        'GSTR1',
        NULL,
        NULL,
        s.table_no,
        b.book_value,
        ISNULL(s.taxable_value, 0),
        b.book_tax,
        ISNULL(s.igst, 0) + ISNULL(s.cgst, 0) + ISNULL(s.sgst, 0) + ISNULL(s.cess, 0),
        ISNULL(s.taxable_value, 0) - ISNULL(b.book_value, 0),
        (ISNULL(s.igst, 0) + ISNULL(s.cgst, 0) + ISNULL(s.sgst, 0) + ISNULL(s.cess, 0)) - ISNULL(b.book_tax, 0),
        CASE
            WHEN b.book_value IS NULL THEN 'NOT_COMPARABLE'
            WHEN ABS(ISNULL(s.taxable_value, 0) - b.book_value) <= @nAbsTolerance
             AND ABS((ISNULL(s.igst, 0) + ISNULL(s.cgst, 0) + ISNULL(s.sgst, 0) + ISNULL(s.cess, 0)) - b.book_tax) <= @nAbsTolerance
                THEN 'MATCHED'
            WHEN ISNULL(s.taxable_value, 0) < b.book_value THEN 'UNDER_REPORTED_IN_3B'
            ELSE 'OVER_REPORTED_IN_3B'
        END,
        'AUTO_EXACT',
        CASE WHEN b.book_value IS NULL THEN 0 ELSE 100 END,
        CASE WHEN b.book_value IS NULL THEN 'NO_GSTR1_BASELINE' ELSE NULL END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_GSTR3B_SUMMARY s
    CROSS JOIN Gstr1 g
    CROSS APPLY
    (
        SELECT
            CASE s.table_no
                WHEN '3.1(a)' THEN g.osup_taxable
                WHEN '3.1(b)' THEN g.exp_taxable
                WHEN '3.1(c)' THEN g.nil_taxable
                ELSE NULL
            END AS book_value,
            CASE s.table_no
                WHEN '3.1(a)' THEN g.osup_tax
                WHEN '3.1(b)' THEN g.exp_tax
                ELSE 0
            END AS book_tax
    ) b
    WHERE s.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR s.our_gstin = @sOurGstin)
      AND s.return_period = @sReturnPeriod;

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS ControlRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status IN ('UNDER_REPORTED_IN_3B', 'OVER_REPORTED_IN_3B') THEN 1 ELSE 0 END) AS DifferenceRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR1_VS_3B'
      AND return_period = @sReturnPeriod;
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gstr3b_control_run.sql ===== */
/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gstr2b_3b_control_run.sql ===== */
/* ============================================================================
   lgt_sp_recon_gstr2b_3b_control_run
   Summary-level control: GSTR-2B ITC vs the ITC tables filed in GSTR-3B.

   GSTR-3B is never invoice-matched.  The control compares:
     4A  ITC available      vs GSTR-2B eligible ITC
     4B  ITC reversed       vs GSTR-2B reversed ITC
     4D  Ineligible ITC     vs GSTR-2B blocked/ineligible ITC
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gstr2b_3b_control_run
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF ISNULL(@sReturnPeriod, '') = ''
    BEGIN
        RAISERROR('A return period (yyyy-MM) is required.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    SELECT TOP (1) @nAbsTolerance = ISNULL(amount_tolerance_abs, 1.00)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR2B_VS_3B'
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    ;WITH Itc2B AS
    (
        SELECT
            SUM(CASE WHEN ISNULL(itc_eligibility, '') NOT IN ('INELIGIBLE', 'BLOCKED_17_5', 'REVERSED')
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_available,
            SUM(CASE WHEN ISNULL(itc_eligibility, '') = 'REVERSED'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_reversed,
            SUM(CASE WHEN ISNULL(itc_eligibility, '') IN ('INELIGIBLE', 'BLOCKED_17_5')
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_ineligible
        FROM TBL_RECON_GST_DOC
        WHERE company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
          AND return_type = 'GSTR2B'
          AND return_period = @sReturnPeriod
    ),
    Itc3B AS
    (
        SELECT
            SUM(CASE WHEN table_no LIKE '4A%'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_available,
            SUM(CASE WHEN table_no LIKE '4B%'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_reversed,
            SUM(CASE WHEN table_no LIKE '4D%'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_ineligible
        FROM TBL_RECON_GSTR3B_SUMMARY
        WHERE company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
          AND return_period = @sReturnPeriod
    ),
    ControlRows AS
    (
        SELECT '4A' AS TableNo, 'ITC available' AS Description, 1 AS Seq
        UNION ALL SELECT '4B', 'ITC reversed', 2
        UNION ALL SELECT '4D', 'Ineligible ITC', 3
    ),
    Compared AS
    (
        SELECT
            c.TableNo,
            c.Description,
            CASE c.TableNo WHEN '4A' THEN ISNULL(b.itc_available, 0)
                           WHEN '4B' THEN ISNULL(b.itc_reversed, 0)
                           ELSE ISNULL(b.itc_ineligible, 0) END AS BookItc,
            CASE c.TableNo WHEN '4A' THEN ISNULL(s.itc_available, 0)
                           WHEN '4B' THEN ISNULL(s.itc_reversed, 0)
                           ELSE ISNULL(s.itc_ineligible, 0) END AS ReturnItc
        FROM ControlRows c
        CROSS JOIN Itc2B b
        CROSS JOIN Itc3B s
    )
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        'GSTR2B_VS_3B',
        @sReturnPeriod,
        'GSTR2B',
        NULL,
        NULL,
        v.TableNo,
        NULL,
        NULL,
        v.BookItc,
        v.ReturnItc,
        NULL,
        v.ReturnItc - v.BookItc,
        CASE
            WHEN ABS(v.ReturnItc - v.BookItc) <= @nAbsTolerance THEN 'MATCHED'
            WHEN v.TableNo = '4A' AND v.ReturnItc < v.BookItc THEN 'ITC_SHORT_CLAIMED'
            WHEN v.TableNo = '4A' AND v.ReturnItc > v.BookItc THEN 'ITC_EXCESS_CLAIMED'
            WHEN v.TableNo = '4B' THEN 'REVERSAL_MISMATCH'
            ELSE 'INELIGIBLE_CLAIMED'
        END,
        'AUTO_EXACT',
        100,
        CASE
            WHEN ABS(v.ReturnItc - v.BookItc) <= @nAbsTolerance THEN NULL
            WHEN v.TableNo = '4A' AND v.ReturnItc < v.BookItc THEN 'ITC_SHORT_CLAIMED'
            WHEN v.TableNo = '4A' AND v.ReturnItc > v.BookItc THEN 'ITC_EXCESS_CLAIMED'
            WHEN v.TableNo = '4B' THEN 'REVERSAL_MISMATCH'
            ELSE 'INELIGIBLE_CLAIMED'
        END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Compared v
    WHERE NOT EXISTS
    (
        SELECT 1 FROM TBL_RECON_GST_MATCH m
        WHERE m.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
          AND m.match_scope = 'GSTR2B_VS_3B'
          AND m.return_period = @sReturnPeriod
          AND m.match_type = 'MANUAL'
          AND m.section = v.TableNo
    );

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS ControlRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status IN ('ITC_SHORT_CLAIMED', 'ITC_EXCESS_CLAIMED', 'REVERSAL_MISMATCH', 'INELIGIBLE_CLAIMED')
                 THEN 1 ELSE 0 END) AS DifferenceRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR2B_VS_3B'
      AND return_period = @sReturnPeriod;
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_gstr2b_3b_control_run.sql ===== */
/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_tds_book_extract.sql ===== */
/* ============================================================================
   lgt_sp_recon_tds_book_extract
   Adapter: book-side TDS receivable -> TBL_RECON_TDS_BOOK

   Works on both schema generations (the source tables exist in both):
     @sBookSource = 'RECEIPT' -> TBL_BILL_RECEIPTS + TBL_BILL_CHALLANS_DET
     @sBookSource = 'LEDGER'  -> TBL_VMASTER + TBL_VOUCHER_DETAIL + TBL_LEDGERS
                                  (TDS Receivable ledger lines)

   The receipt TDS is the primary Phase-1 source.  The ledger is kept
   separately so the receipt-vs-ledger control can highlight the gap.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_tds_book_extract
(
    @nCompanyRowId   INT,
    @sFromDate       VARCHAR(10),
    @sToDate         VARCHAR(10),
    @sBookSource     VARCHAR(20) = 'ALL',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @dFrom DATE = TRY_CONVERT(DATE, @sFromDate);
    DECLARE @dTo   DATE = TRY_CONVERT(DATE, @sToDate);
    DECLARE @sSource VARCHAR(20) = UPPER(LTRIM(RTRIM(ISNULL(@sBookSource, 'ALL'))));

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF @dFrom IS NULL OR @dTo IS NULL OR @dFrom > @dTo
    BEGIN
        RAISERROR('A valid From/To date range is required.', 16, 1);
        RETURN;
    END

    DECLARE @dToExclusive DATE = DATEADD(DAY, 1, @dTo);
    DECLARE @sVariant VARCHAR(10) =
        CASE WHEN OBJECT_ID('TBL_CHALLEN_HEAD_SALES', 'U') IS NOT NULL
               OR OBJECT_ID('TBL_CHALLEN_DETAILS_SALES', 'U') IS NOT NULL THEN 'MIGRATED'
             WHEN OBJECT_ID('TBL_VMASTER', 'U') IS NOT NULL THEN 'LEGACY'
             ELSE 'UNKNOWN' END;

    BEGIN TRANSACTION;

    /* ---- Receipt TDS ---------------------------------------------------- */
    IF @sSource IN ('ALL', 'RECEIPT')
    BEGIN
        DELETE b
        FROM TBL_RECON_TDS_BOOK b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND b.book_source = 'RECEIPT'
          AND b.doc_date >= @dFrom
          AND b.doc_date < @dToExclusive;

        ;WITH Rec AS
        (
            SELECT
                r.row_id                    AS receipt_row_id,
                r.bill_number               AS doc_no,
                CONVERT(DATE, r.billdate)   AS doc_date,
                r.bill_for2bus_cust         AS cust_id,
                SUM(ISNULL(d.tds, 0))       AS tds_amount,
                SUM(ISNULL(d.amount, 0))    AS gross_amount,
                COUNT(*)                    AS line_count
            FROM TBL_BILL_RECEIPTS r
            JOIN TBL_BILL_CHALLANS_DET d ON d.bill_chal_det2bill_receipt = r.row_id
            WHERE r.billdate >= @dFrom
              AND r.billdate < @dToExclusive
            GROUP BY r.row_id, r.bill_number, CONVERT(DATE, r.billdate), r.bill_for2bus_cust
            HAVING SUM(ISNULL(d.tds, 0)) <> 0
        )
        INSERT INTO TBL_RECON_TDS_BOOK
        (
            row_id, company2bus_acc, schema_variant, book_source, source_table, source_row_id,
            doc_no, doc_date, fy, tax_year, quarter, period,
            counterparty_name, counterparty_tan, counterparty_pan, section_code,
            gross_amount, tds_amount, tds_rate, match_key, raw_ref, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_BOOK,
            @nCompanyRowId,
            @sVariant,
            'RECEIPT',
            'TBL_BILL_RECEIPTS',
            r.receipt_row_id,
            r.doc_no,
            r.doc_date,
            dbo.fn_recon_tax_year(r.doc_date),
            dbo.fn_recon_tax_year(r.doc_date),
            dbo.fn_recon_quarter(r.doc_date),
            FORMAT(r.doc_date, 'yyyy-MM'),
            ISNULL(NULLIF(bc.cust_name, ''), ''),
            NULLIF(UPPER(LTRIM(RTRIM(ISNULL(bc.tan, '')))), ''),
            NULLIF(UPPER(LTRIM(RTRIM(ISNULL(bc.pan, '')))), ''),
            NULL,
            r.gross_amount,
            r.tds_amount,
            CASE WHEN r.gross_amount <> 0 THEN CONVERT(DECIMAL(9,4), r.tds_amount * 100.0 / r.gross_amount) END,
            CONCAT(
                ISNULL(NULLIF(UPPER(LTRIM(RTRIM(bc.tan))), ''), ISNULL(NULLIF(UPPER(LTRIM(RTRIM(bc.pan))), ''), UPPER(ISNULL(bc.cust_name, '')))),
                '|', dbo.fn_recon_quarter(r.doc_date)
            ),
            CONCAT('Receipt ', ISNULL(r.doc_no, ''), ' / ', r.line_count, ' TDS line(s)'),
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Rec r
        LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = r.cust_id;
    END

    /* ---- Ledger TDS ----------------------------------------------------- */
    IF @sSource IN ('ALL', 'LEDGER') AND OBJECT_ID('TBL_LEDGERS', 'U') IS NOT NULL
    BEGIN
        DELETE b
        FROM TBL_RECON_TDS_BOOK b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND b.book_source = 'LEDGER'
          AND b.doc_date >= @dFrom
          AND b.doc_date < @dToExclusive;

        ;WITH Led AS
        (
            SELECT
                v.row_id                    AS vch_row_id,
                v.doc_num                   AS doc_no,
                CONVERT(DATE, v.vch_date)   AS doc_date,
                MAX(l.sub_name)             AS ledger_name,
                SUM(ISNULL(d.amount, 0))    AS tds_amount,
                COUNT(*)                    AS line_count
            FROM TBL_VOUCHER_DETAIL d
            JOIN TBL_LEDGERS l ON l.row_id = d.voucherdetail2ledgers
            JOIN TBL_VMASTER  v ON v.row_id = d.voucherdetail2vmaster
            WHERE v.vch_date >= @dFrom
              AND v.vch_date < @dToExclusive
              AND l.sub_name LIKE 'TDS Receivable%'
            GROUP BY v.row_id, v.doc_num, CONVERT(DATE, v.vch_date)
        )
        INSERT INTO TBL_RECON_TDS_BOOK
        (
            row_id, company2bus_acc, schema_variant, book_source, source_table, source_row_id,
            doc_no, doc_date, fy, tax_year, quarter, period,
            counterparty_name, counterparty_tan, counterparty_pan, section_code,
            gross_amount, tds_amount, tds_rate, match_key, raw_ref, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_BOOK,
            @nCompanyRowId,
            @sVariant,
            'LEDGER',
            'TBL_VMASTER',
            l.vch_row_id,
            l.doc_no,
            l.doc_date,
            dbo.fn_recon_tax_year(l.doc_date),
            dbo.fn_recon_tax_year(l.doc_date),
            dbo.fn_recon_quarter(l.doc_date),
            FORMAT(l.doc_date, 'yyyy-MM'),
            l.ledger_name,
            NULL,
            NULL,
            NULL,
            NULL,
            l.tds_amount,
            NULL,
            CONCAT('LEDGER|', dbo.fn_recon_quarter(l.doc_date)),
            CONCAT('Ledger voucher ', ISNULL(l.doc_no, ''), ' / ', l.line_count, ' line(s)'),
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Led l;
    END

    COMMIT TRANSACTION;

    SELECT
        book_source                 AS BookSource,
        COUNT(*)                    AS BookRows,
        ISNULL(SUM(tds_amount), 0)  AS TdsAmount,
        ISNULL(SUM(gross_amount), 0) AS GrossAmount
    FROM TBL_RECON_TDS_BOOK
    WHERE company2bus_acc = @nCompanyRowId
      AND doc_date >= @dFrom
      AND doc_date < @dToExclusive
    GROUP BY book_source;
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_tds_book_extract.sql ===== */
/* ===== BEGIN 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_tds_match_run.sql ===== */
/* ============================================================================
   lgt_sp_recon_tds_match_run
   Set-based TDS receivable controls.  Preserves MANUAL decisions.

   @sMatchScope:
     BOOK_VS_STATEMENT -> receipt TDS aggregated by deductor+quarter vs the
                          imported 26AS/AIS/16A/template statement lines.
     RECEIPT_VS_LEDGER -> receipt TDS total vs the TDS Receivable ledger total
                          for the quarter (a data-quality control).
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_tds_match_run
(
    @nCompanyRowId   INT,
    @sTaxYear        VARCHAR(7),
    @sQuarter        VARCHAR(7),
    @sMatchScope     VARCHAR(30) = 'BOOK_VS_STATEMENT',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @sScope VARCHAR(30) = UPPER(LTRIM(RTRIM(ISNULL(@sMatchScope, 'BOOK_VS_STATEMENT'))));
    DECLARE @sTy VARCHAR(7) = NULLIF(LTRIM(RTRIM(ISNULL(@sTaxYear, ''))), '');
    DECLARE @sQ  VARCHAR(7) = NULLIF(LTRIM(RTRIM(ISNULL(@sQuarter, ''))), '');

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    SELECT TOP (1) @nAbsTolerance = ISNULL(amount_tolerance_abs, 1.00)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'TDS'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    /* Clear this scope's automatic rows (manual decisions survive). */
    DELETE FROM TBL_RECON_TDS_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND match_scope = @sScope
      AND (@sTy IS NULL OR tax_year = @sTy OR tax_year IS NULL)
      AND (@sQ  IS NULL OR quarter  = @sQ  OR quarter  IS NULL)
      AND ISNULL(match_type, '') <> 'MANUAL';

    IF @sScope = 'BOOK_VS_STATEMENT'
    BEGIN
        ;WITH BookKey AS
        (
            SELECT
                COALESCE(NULLIF(counterparty_tan, ''),
                         NULLIF(counterparty_pan, ''),
                         UPPER(ISNULL(counterparty_name, ''))) AS deductor_key,
                MAX(counterparty_name) AS deductor_name,
                MAX(counterparty_tan)  AS deductor_tan,
                MAX(counterparty_pan)  AS deductor_pan,
                tax_year,
                quarter,
                SUM(ISNULL(tds_amount, 0))   AS book_tds,
                SUM(ISNULL(gross_amount, 0)) AS book_gross,
                COUNT(*)                     AS book_doc_count
            FROM TBL_RECON_TDS_BOOK
            WHERE company2bus_acc = @nCompanyRowId
              AND book_source = 'RECEIPT'
              AND (@sTy IS NULL OR tax_year = @sTy)
              AND (@sQ  IS NULL OR quarter  = @sQ)
            GROUP BY
                COALESCE(NULLIF(counterparty_tan, ''),
                         NULLIF(counterparty_pan, ''),
                         UPPER(ISNULL(counterparty_name, ''))),
                tax_year, quarter
        ),
        EntryKey AS
        (
            SELECT
                COALESCE(NULLIF(deductor_tan, ''),
                         NULLIF(deductor_pan, ''),
                         UPPER(ISNULL(deductor_name, ''))) AS deductor_key,
                MAX(deductor_name) AS deductor_name,
                MAX(deductor_tan)  AS deductor_tan,
                MAX(deductor_pan)  AS deductor_pan,
                tax_year,
                quarter,
                SUM(ISNULL(tds_amount, 0))   AS entry_tds,
                SUM(ISNULL(gross_amount, 0)) AS entry_gross,
                COUNT(*)                     AS entry_doc_count
            FROM TBL_RECON_TDS_ENTRY
            WHERE company2bus_acc = @nCompanyRowId
              AND (@sTy IS NULL OR tax_year = @sTy)
              AND (@sQ  IS NULL OR quarter  = @sQ)
            GROUP BY
                COALESCE(NULLIF(deductor_tan, ''),
                         NULLIF(deductor_pan, ''),
                         UPPER(ISNULL(deductor_name, ''))),
                tax_year, quarter
        ),
        Combined AS
        (
            SELECT
                COALESCE(b.deductor_key, e.deductor_key) AS deductor_key,
                COALESCE(b.tax_year, e.tax_year)         AS tax_year,
                COALESCE(b.quarter, e.quarter)           AS quarter,
                COALESCE(b.deductor_name, e.deductor_name) AS deductor_name,
                COALESCE(b.deductor_tan, e.deductor_tan) AS deductor_tan,
                COALESCE(b.deductor_pan, e.deductor_pan) AS deductor_pan,
                ISNULL(b.book_tds, 0)      AS book_tds,
                ISNULL(b.book_gross, 0)    AS book_gross,
                ISNULL(b.book_doc_count, 0) AS book_doc_count,
                ISNULL(e.entry_tds, 0)     AS entry_tds,
                ISNULL(e.entry_gross, 0)   AS entry_gross,
                ISNULL(e.entry_doc_count, 0) AS entry_doc_count
            FROM BookKey b
            FULL OUTER JOIN EntryKey e
              ON e.deductor_key = b.deductor_key
             AND e.tax_year = b.tax_year
             AND e.quarter = b.quarter
        )
        INSERT INTO TBL_RECON_TDS_MATCH
        (
            row_id, company2bus_acc, match_scope, tax_year, quarter, return_period,
            section_code, book_row_id, tds_entry_row_id,
            counterparty_name, counterparty_tan, counterparty_pan,
            book_gross, book_tds, statement_gross, statement_tds,
            difference_gross, difference_tds,
            match_status, match_type, match_score, reason_code, action_status,
            book_doc_count, entry_doc_count, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_MATCH,
            @nCompanyRowId,
            'BOOK_VS_STATEMENT',
            c.tax_year,
            c.quarter,
            CASE WHEN c.quarter IS NOT NULL AND LEN(c.quarter) = 7
                 THEN CONCAT(LEFT(c.quarter, 4), '-', RIGHT(c.quarter, 1)) END,
            NULL,
            NULL,
            NULL,
            c.deductor_name,
            c.deductor_tan,
            c.deductor_pan,
            c.book_gross,
            c.book_tds,
            c.entry_gross,
            c.entry_tds,
            c.entry_gross - c.book_gross,
            c.entry_tds - c.book_tds,
            CASE
                WHEN c.book_doc_count = 0 THEN 'MISSING_IN_BOOKS'
                WHEN c.entry_doc_count = 0 THEN 'MISSING_IN_STATEMENT'
                WHEN ABS(c.entry_tds - c.book_tds) <= @nAbsTolerance THEN 'MATCHED'
                WHEN c.entry_tds < c.book_tds THEN 'TDS_SHORT_CREDITED'
                ELSE 'TDS_EXCESS_CREDITED'
            END,
            'AUTO_AGGREGATE',
            90,
            CASE
                WHEN c.book_doc_count = 0 THEN 'TDS_CREDIT_MISSING'
                WHEN c.entry_doc_count = 0 THEN 'TDS_CREDIT_NOT_IN_BOOKS'
                WHEN ABS(c.entry_tds - c.book_tds) <= @nAbsTolerance THEN NULL
                WHEN c.entry_tds < c.book_tds THEN 'TDS_SHORT'
                ELSE 'TDS_EXCESS'
            END,
            'OPEN',
            c.book_doc_count,
            c.entry_doc_count,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Combined c
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_TDS_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND m.match_scope = 'BOOK_VS_STATEMENT'
              AND m.match_type = 'MANUAL'
              AND ISNULL(m.counterparty_tan, '') = ISNULL(c.deductor_tan, '')
              AND ISNULL(m.counterparty_pan, '') = ISNULL(c.deductor_pan, '')
              AND ISNULL(m.quarter, '') = ISNULL(c.quarter, '')
        );
    END

    IF @sScope = 'RECEIPT_VS_LEDGER'
    BEGIN
        ;WITH Totals AS
        (
            SELECT
                tax_year,
                quarter,
                SUM(CASE WHEN book_source = 'RECEIPT' THEN ISNULL(tds_amount, 0) ELSE 0 END) AS receipt_tds,
                SUM(CASE WHEN book_source = 'LEDGER'  THEN ISNULL(tds_amount, 0) ELSE 0 END) AS ledger_tds
            FROM TBL_RECON_TDS_BOOK
            WHERE company2bus_acc = @nCompanyRowId
              AND (@sTy IS NULL OR tax_year = @sTy)
              AND (@sQ  IS NULL OR quarter  = @sQ)
            GROUP BY tax_year, quarter
        )
        INSERT INTO TBL_RECON_TDS_MATCH
        (
            row_id, company2bus_acc, match_scope, tax_year, quarter, return_period,
            section_code, book_row_id, tds_entry_row_id,
            counterparty_name, counterparty_tan, counterparty_pan,
            book_gross, book_tds, statement_gross, statement_tds,
            difference_gross, difference_tds,
            match_status, match_type, match_score, reason_code, action_status,
            book_doc_count, entry_doc_count, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_MATCH,
            @nCompanyRowId,
            'RECEIPT_VS_LEDGER',
            t.tax_year,
            t.quarter,
            CASE WHEN t.quarter IS NOT NULL AND LEN(t.quarter) = 7
                 THEN CONCAT(LEFT(t.quarter, 4), '-', RIGHT(t.quarter, 1)) END,
            NULL, NULL, NULL,
            'Receipt TDS vs TDS Receivable ledger',
            NULL, NULL,
            NULL,
            t.receipt_tds,
            NULL,
            t.ledger_tds,
            NULL,
            t.ledger_tds - t.receipt_tds,
            CASE WHEN ABS(t.ledger_tds - t.receipt_tds) <= @nAbsTolerance
                 THEN 'MATCHED' ELSE 'RECEIPT_LEDGER_GAP' END,
            'AUTO_AGGREGATE',
            90,
            CASE WHEN ABS(t.ledger_tds - t.receipt_tds) <= @nAbsTolerance
                 THEN NULL ELSE 'RECEIPT_LEDGER_GAP' END,
            'OPEN',
            NULL, NULL,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Totals t
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_TDS_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND m.match_scope = 'RECEIPT_VS_LEDGER'
              AND m.match_type = 'MANUAL'
              AND ISNULL(m.quarter, '') = ISNULL(t.quarter, '')
        );
    END

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS MatchRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status IN ('MISSING_IN_BOOKS', 'MISSING_IN_STATEMENT',
                                       'TDS_SHORT_CREDITED', 'TDS_EXCESS_CREDITED',
                                       'RECEIPT_LEDGER_GAP')
                 THEN 1 ELSE 0 END) AS DifferenceRows,
        ISNULL(SUM(book_tds), 0) AS BookTds,
        ISNULL(SUM(statement_tds), 0) AS StatementTds
    FROM TBL_RECON_TDS_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND match_scope = @sScope
      AND (@sTy IS NULL OR tax_year = @sTy OR tax_year IS NULL)
      AND (@sQ  IS NULL OR quarter  = @sQ  OR quarter  IS NULL);
END
GO
/* ===== END 05-SqlScripts\05-Reports\GridReports\lgt_sp_recon_tds_match_run.sql ===== */
