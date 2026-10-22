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