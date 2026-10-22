
IF NOT EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_LEDGERS_DEPT]')
      AND type = N'U'
)
BEGIN
    CREATE TABLE [dbo].[TBL_LEDGERS_DEPT] (
        [row_id] INT NOT NULL,
        [ledger2ledgers] INT NULL,
        [dept2bus_dept] INT NULL
    ) ON [PRIMARY];

    PRINT 'Table TBL_LEDGERS_DEPT created successfully';
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS_DEPT','ledger2ledgers','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS_DEPT','dept2bus_dept','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_LEDGERS_DEPT'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_LEDGERS_DEPT', 
        @sSeqName   = 'seq_LEDGERS_DEPT';

    GRANT UPDATE ON OBJECT::seq_LEDGERS_DEPT TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_LEDGERS_DEPT')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_LEDGERS_DEPT
    ADD CONSTRAINT DF_TBL_LEDGERS_DEPT_ROWID
    DEFAULT (NEXT VALUE FOR seq_LEDGERS_DEPT) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_LEDGERS_DEPT)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_LEDGERS_DEPT;

    SET @sql = 'ALTER SEQUENCE seq_LEDGERS_DEPT RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
