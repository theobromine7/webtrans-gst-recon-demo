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
