-- Route Master --
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_ROUTE_MasTER_SUPPLIER'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE TBL_ROUTE_MasTER_SUPPLIER (
        row_id INT NOT NULL,
        tarriftype_trans2app_elm INT NULL,
        route_id varchar(100) NULL,
        route_description nvarchar(1000) Null,
		zone int Null,
		area_covered ntext Null,
		created_by int Null,
		created_on datetime Null,
		modify_by int Null,
		modify_on datetime Null,
		is_active bit Null
    );
END
ELSE
BEGIN
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','tarriftype_trans2app_elm','INT',1;
	EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','route_id','varchar(100)',0;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','route_description','nvarchar(1000)',1;
	EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','zone','int',0;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','area_covered','ntext',1;
	EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','created_by','INT',0;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','created_on','datetime',1;
	EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','modify_by','int',0;
	EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','modify_on','datetime',0;
	EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_ROUTE_MasTER_SUPPLIER','is_active','bit',0;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TBL_ROUTE_MasTER_SUPPLIER'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_ROUTE_MasTER_SUPPLIER', 
        @sSeqName   = 'seq_TBL_ROUTE_MasTER_SUPPLIER';

    GRANT UPDATE ON OBJECT::seq_TBL_ROUTE_MasTER_SUPPLIER TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_ROUTE_MasTER_SUPPLIER')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_ROUTE_MasTER_SUPPLIER
    ADD CONSTRAINT DF_TBL_ROUTE_MasTER_SUPPLIER_ROWID
    DEFAULT (NEXT VALUE FOR seq_TBL_ROUTE_MasTER_SUPPLIER) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_ROUTE_MasTER_SUPPLIER)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_ROUTE_MasTER_SUPPLIER;

    SET @sql = 'ALTER SEQUENCE seq_TBL_ROUTE_MasTER_SUPPLIER RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO