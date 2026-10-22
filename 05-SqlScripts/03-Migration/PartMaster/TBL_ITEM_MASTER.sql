IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_ITEM_MASTER' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN


CREATE TABLE [dbo].[TBL_ITEM_MASTER](
	[row_id] [int] NOT NULL,
	[shortname] [varchar](100) NULL,
	[remarks] [varchar](300) NULL,
	[itemname] [varchar](300) NULL,
	[item2category] [int] NULL,
	[itemcategorytype] [varchar](50) NULL,
	[model_no] [varchar](20) NULL,
	[brand_name] [varchar](100) NULL,
	[item2hsn_head] [int] NULL,
	[IsNonGSTItem] [int] NULL,
	[new_master_row_id] [bigint] NULL,
	[HSN_CODE] [nvarchar](50) NULL,
	[IsCapitalItem] [int] NULL,
	[item_nature] [nvarchar](100) NULL,
	[is_gst_exempted] [bit] NULL,
	[Make] [nvarchar](max) NULL,
	[Part_no] [varchar](50) NULL,
	[Description] [varchar](max) NULL,
	[rate] [float] NOT NULL,
	status2app_elm INT,
 CONSTRAINT [PK_tbl_item_master] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
 
  PRINT 'Table TBL_ITEM_MASTER created successfully.';
end
begin 
PRINT 'Table TBL_ITEM_MASTER already exists.';
end
GO



-- Add columns to TBL_ITEM_MASTER if not exists
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'shortname', @DataType = 'VARCHAR(100)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'remarks', @DataType = 'VARCHAR(300)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'itemname', @DataType = 'VARCHAR(300)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'item2category', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'itemcategorytype', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'model_no', @DataType = 'VARCHAR(20)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'brand_name', @DataType = 'VARCHAR(100)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'item2hsn_head', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'IsNonGSTItem', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'new_master_row_id', @DataType = 'BIGINT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'HSN_CODE', @DataType = 'NVARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'IsCapitalItem', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'item_nature', @DataType = 'NVARCHAR(100)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'is_gst_exempted', @DataType = 'BIT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'Make', @DataType = 'NVARCHAR(MAX)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'Part_no', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'Description', @DataType = 'VARCHAR(MAX)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'rate', @DataType = 'FLOAT', @IsNullable = 0;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_ITEM_MASTER', @ColumnName = 'status2app_elm', @DataType = 'INT', @IsNullable = 1;