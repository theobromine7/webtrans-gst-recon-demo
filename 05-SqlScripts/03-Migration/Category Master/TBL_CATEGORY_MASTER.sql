IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_CATEGORY_MASTER' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_CATEGORY_MASTER](
	[row_id] [int] NOT NULL,
	[category_name] [varchar](100) NULL,
	[description] [varchar](300) NULL,
	[category2ledger] [int] NULL,
	[category2busproc_app_list_elm] [int] NULL,
	[isperson] [int] NULL,
	[isvehicle] [int] NULL,
	[isbranch] [int] NULL,
 CONSTRAINT [PK_tbl_category_master] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
  PRINT 'Table TBL_CATEGORY_MASTER created successfully.';
end
begin 
PRINT 'Table TBL_CATEGORY_MASTER already exists.';
end
GO


EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'category_name', @DataType = 'VARCHAR(100)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'description', @DataType = 'VARCHAR(300)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'category2ledger', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'category2busproc_app_list_elm', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'isperson', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'isvehicle', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'isbranch', @DataType = 'INT', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'createdBy', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_CATEGORY_MASTER', @ColumnName = 'updatedBy', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CATEGORY_MASTER', @ColumnName = 'createdate', @DataType   = 'datetime', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CATEGORY_MASTER', @ColumnName = 'updatedate', @DataType   = 'datetime', @IsNullable = 1;

