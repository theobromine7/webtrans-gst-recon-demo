IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_COST_CATEGORY' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_COST_CATEGORY](
	[row_id] [int] NOT NULL,
	[category] [varchar](200) NULL,
 CONSTRAINT [PK_tbl_cost_category] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
  PRINT 'Table TBL_COST_CATEGORY created successfully.';
end
begin 
PRINT 'Table TBL_COST_CATEGORY already exists.';
end
GO

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_COST_CATEGORY', @ColumnName = 'category', @DataType = 'VARCHAR(200)', @IsNullable = 1;