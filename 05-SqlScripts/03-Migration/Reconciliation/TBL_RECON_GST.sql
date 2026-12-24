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
