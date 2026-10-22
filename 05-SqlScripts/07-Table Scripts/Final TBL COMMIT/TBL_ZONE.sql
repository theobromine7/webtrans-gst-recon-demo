IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_zone'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_zone (
		row_id Int Not Null,
		zone_name text Null
    );
END
ELSE
BEGIN
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_zone','zone_name','text',1;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TBL_zone'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_zone', 
        @sSeqName   = 'seq_TBL_zone';

    GRANT UPDATE ON OBJECT::seq_TBL_zone TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_zone')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_zone
    ADD CONSTRAINT DF_tbl_zone_ROWID
    DEFAULT (NEXT VALUE FOR seq_TBL_zone) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_zone)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_zone;

    SET @sql = 'ALTER SEQUENCE seq_TBL_zone RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO