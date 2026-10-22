-- Weekly Off --
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_weekly_off'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_weekly_off (
        row_id INT NOT NULL,
		party2bus_cust Int Null,
        day varchar(50) NULL
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_weekly_off','party2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_weekly_off','day','varchar(50)',1;
End
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_weekly_off'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_weekly_off', 
        @sSeqName   = 'seq_weekly_off';

    GRANT UPDATE ON OBJECT::seq_weekly_off TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_weekly_off')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_weekly_off
    ADD CONSTRAINT DF_tbl_weekly_off_ROWID
    DEFAULT (NEXT VALUE FOR seq_weekly_off) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_weekly_off)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_weekly_off;

    SET @sql = 'ALTER SEQUENCE seq_weekly_off RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO