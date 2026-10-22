IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_route_file_detail'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_route_file_detail](
	    [row_id] INT NOT NULL,
	    [route_file_master_id] INT NULL,
	    [route_file_gdm_master_id] INT NULL,
	    [to_allowed_station_branch_id] INT NULL,
	    [create_date] DATETIME NULL,
	    [created_by] INT NULL,

     CONSTRAINT [PK_tbl_route_file_detail] PRIMARY KEY CLUSTERED 
    (
	    row_id ASC
    )
    WITH 
    (
	    PAD_INDEX = OFF,
	    STATISTICS_NORECOMPUTE = OFF,
	    IGNORE_DUP_KEY = OFF,
	    ALLOW_ROW_LOCKS = ON,
	    ALLOW_PAGE_LOCKS = ON,
	    FILLFACTOR = 90
    )

    ) ON [PRIMARY]

    PRINT 'tbl_route_file_detail table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='route_file_master_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='route_file_gdm_master_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='to_allowed_station_branch_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='create_date', @DataType='DATETIME', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='created_by', @DataType='INT', @IsNullable=1;

    PRINT 'tbl_route_file_detail table already exists. Missing columns checked.'

END

GO  

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_route_file_detail'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_route_file_detail', 
        @sSeqName   = 'seq_route_file_detail';

    GRANT UPDATE ON OBJECT::seq_route_file_detail TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID COLUMN)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_route_file_detail')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_route_file_detail
    ADD CONSTRAINT DF_tbl_route_file_detail_row_id
    DEFAULT (NEXT VALUE FOR seq_route_file_detail) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.tbl_route_file_detail)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_route_file_detail;

    SET @sql = 'ALTER SEQUENCE seq_route_file_detail RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO