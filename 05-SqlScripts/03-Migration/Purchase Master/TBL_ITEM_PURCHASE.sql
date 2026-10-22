IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_ITEM_PURCHASE' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_ITEM_PURCHASE](
	[ROW_ID] [int] NULL,
	[ITEM_NAME] [nvarchar](50) NULL,
	[SHORT_NAME] [nvarchar](50) NULL,
	[REMARK] [text] NULL,
	[MAKE] [nvarchar](100) NULL,
	[MODEL] [nvarchar](50) NULL,
	[ITEM_CATEGORY_ID] [int] NULL,
	[HSN_CODE] [int] NULL,
	[IS_GST_EXEMPTED] [bit] NOT NULL,
	[CREATED_BY] [int] NULL,
	[CREATED_DATE] [datetime] NOT NULL,
	[LAST_MODIFIED_BY] [bigint] NULL,
	[LAST_MODIFIED_DATE] [datetime] NULL,
	[ITEM_NATURE] [int] NULL,
	[UPDATED_BY] [int] NULL,
	[Part_no] [varchar](50) NULL,
	[Description] [varchar](max) NULL,
	[rate] [float]  NULL,
	[brand_name] [varchar](max) NULL,
	[min_qty] [int] NULL,
	[Unit2unit] [int] NULL,
	[Bin_number] [varchar](100) NULL,
	status2app_elm INT)

	end


-- Add missing columns dynamically using stored procedure
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'ITEM_NAME', @DataType = 'NVARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'SHORT_NAME', @DataType = 'NVARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'REMARK', @DataType = 'TEXT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'MAKE', @DataType = 'NVARCHAR(100)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'MODEL', @DataType = 'NVARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'ITEM_CATEGORY_ID', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'HSN_CODE', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'IS_GST_EXEMPTED', @DataType = 'BIT', @IsNullable = 0;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'CREATED_BY', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'CREATED_DATE', @DataType = 'DATETIME', @IsNullable = 0;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'LAST_MODIFIED_BY', @DataType = 'BIGINT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'LAST_MODIFIED_DATE', @DataType = 'DATETIME', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'ITEM_NATURE', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'UPDATED_BY', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'Part_no', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'Description', @DataType = 'VARCHAR(MAX)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'rate', @DataType = 'FLOAT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'brand_name', @DataType = 'VARCHAR(MAX)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'min_qty', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'Unit2unit', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'Bin_number', @DataType = 'VARCHAR(100)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_PURCHASE', @ColumnName = 'status2app_elm', @DataType = 'INT', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'updatedate', @DataType   = 'datetime', @IsNullable = 1;


