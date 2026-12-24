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
