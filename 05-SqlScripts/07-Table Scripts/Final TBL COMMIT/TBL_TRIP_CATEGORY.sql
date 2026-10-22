IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRIP_CATEGORY'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE dbo.TBL_TRIP_CATEGORY (
        [row_id] INT NOT NULL,
        category VARCHAR(MAX) NULL,
        prefix VARCHAR(MAX) NULL,
        create_date DATETIME,
        modify_date DATETIME,
        create_user INT,
        modify_user INT,
        createdIP VARCHAR(50),
        UpdatedIP VARCHAR(50),
        created_branch INT,
        updated_branch INT
    )
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','category','VARCHAR(MAX)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','prefix','VARCHAR(MAX)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','create_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','modify_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','create_user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','modify_user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','createdIP','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','UpdatedIP','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','created_branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRIP_CATEGORY','updated_branch','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TRIP_CATEGORY'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_TRIP_CATEGORY', 
        @sSeqName   = 'seq_TRIP_CATEGORY';

    GRANT UPDATE ON OBJECT::seq_TRIP_CATEGORY TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_TRIP_CATEGORY')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CATEGORY
    ADD CONSTRAINT DF_TBL_TRIP_CATEGORY_ROWID
    DEFAULT (NEXT VALUE FOR seq_TRIP_CATEGORY) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_TRIP_CATEGORY)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_TRIP_CATEGORY;

    SET @sql = 'ALTER SEQUENCE seq_TRIP_CATEGORY RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO