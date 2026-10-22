IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_MATHADICNTRDETAIL'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_MATHADICNTRDETAIL](
	    [row_id] INT NOT NULL,
	    [loadamount] FLOAT NULL,
	    [isload] INT NULL,
	    [isunload] INT NULL,
	    [unloadamount] FLOAT NULL,
	    [colltype2app_elm] INT NULL,
	    [mathadichrghead2chrg_head] INT NULL,
	    [mathadiunit2app_elm] INT NULL,
	    [mathadicntrdtl2mathadihead] INT NULL,
	    [matahdibusproc2app_elm] INT NULL,
	    [amount] FLOAT NULL,

     CONSTRAINT [PK_tbl_mathadicntrdetail] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_MATHADICNTRDETAIL table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='loadamount',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='isload',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='isunload',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='unloadamount',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='colltype2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='mathadichrghead2chrg_head',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='mathadiunit2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='mathadicntrdtl2mathadihead',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='matahdibusproc2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRDETAIL',@ColumnName='amount',@DataType='FLOAT',@IsNullable=1;

    PRINT 'TBL_MATHADICNTRDETAIL table already exists. Missing columns checked.'

END

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_MATHADICNTRDETAIL'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_MATHADICNTRDETAIL', 
        @sSeqName   = 'seq_MATHADICNTRDETAIL';

    GRANT UPDATE ON OBJECT::seq_MATHADICNTRDETAIL TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_MATHADICNTRDETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADICNTRDETAIL
    ADD CONSTRAINT DF_TBL_MATHADICNTRDETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_MATHADICNTRDETAIL) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_MATHADICNTRDETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_MATHADICNTRDETAIL;

    SET @sql = 'ALTER SEQUENCE seq_MATHADICNTRDETAIL RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO