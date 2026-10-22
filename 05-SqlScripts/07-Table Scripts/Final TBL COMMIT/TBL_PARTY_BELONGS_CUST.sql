-- Party Belongs To Customer -- 
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_party_belongs_cust'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_party_belongs_cust] (
        [row_id] INT  NOT NULL,
        [party2bus_cust] INT NULL,
        [cust2bus_cust] INT NULL,
    );
END
Else
Begin
EXEC lgt_sp_AddColumnIfNotExists 'tbl_party_belongs_cust','party2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_party_belongs_cust','cust2bus_cust','int',1;
End
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_party_belongs_cust'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_party_belongs_cust', 
        @sSeqName   = 'seq_party_belongs_cust';

    GRANT UPDATE ON OBJECT::seq_party_belongs_cust TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_party_belongs_cust')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_party_belongs_cust
    ADD CONSTRAINT DF_tbl_party_belongs_cust_ROWID
    DEFAULT (NEXT VALUE FOR seq_party_belongs_cust) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_party_belongs_cust)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_AREA;

    SET @sql = 'ALTER SEQUENCE seq_party_belongs_cust RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO