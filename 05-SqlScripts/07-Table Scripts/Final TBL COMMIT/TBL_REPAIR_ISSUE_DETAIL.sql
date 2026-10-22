IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_REPAIR_ISSUE_DETAIL'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_REPAIR_ISSUE_DETAIL](
        [row_id] INT NOT NULL,
        [row_id2repairIssueHead] INT NULL,
        [category] INT NULL,
        [repair_iss2item_master] INT NULL,
        [quantity] FLOAT NULL,
        [running_km] FLOAT NULL,
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_DETAIL','row_id2repairIssueHead','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_DETAIL','category','VARCHAR(30)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_DETAIL','repair_iss2item_master','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_DETAIL','quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_DETAIL','running_km','FLOAT',1;
END
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_REPAIR_ISSUE_DETAIL'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_REPAIR_ISSUE_DETAIL', 
        @sSeqName   = 'seq_REPAIR_ISSUE_DETAIL';

    GRANT UPDATE ON OBJECT::seq_REPAIR_ISSUE_DETAIL TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_REPAIR_ISSUE_DETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_REPAIR_ISSUE_DETAIL
    ADD CONSTRAINT DF_TBL_REPAIR_ISSUE_DETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_REPAIR_ISSUE_DETAIL) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_REPAIR_ISSUE_DETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_REPAIR_ISSUE_DETAIL;

    SET @sql = 'ALTER SEQUENCE seq_REPAIR_ISSUE_DETAIL RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO