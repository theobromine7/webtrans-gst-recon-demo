IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_route_file_gdm_master'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_route_file_gdm_master](
	    [row_id] INT NOT NULL,
	    [route_file_master_id] INT NULL,
	    [gdm_from_branch_id] INT NULL,
	    [gdm_to_branch_id] INT NULL
    ) ON [PRIMARY]

    PRINT 'tbl_route_file_gdm_master table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_gdm_master', @ColumnName='route_file_master_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_gdm_master', @ColumnName='gdm_from_branch_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_gdm_master', @ColumnName='gdm_to_branch_id', @DataType='INT', @IsNullable=1;

    PRINT 'tbl_route_file_gdm_master table already exists. Missing columns checked.'

END

GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_route_file_gdm_master'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_route_file_gdm_master', 
        @sSeqName   = 'seq_route_file_gdm_master';

    GRANT UPDATE ON OBJECT::seq_route_file_gdm_master TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_route_file_gdm_master')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_route_file_gdm_master
    ADD CONSTRAINT DF_tbl_route_file_gdm_master_rowid
    DEFAULT (NEXT VALUE FOR seq_route_file_gdm_master) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.tbl_route_file_gdm_master)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_route_file_gdm_master;

    SET @sql = 'ALTER SEQUENCE seq_route_file_gdm_master RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO  