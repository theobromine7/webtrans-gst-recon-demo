IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'TBL_COST_CENTERS' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_COST_CENTERS](
	[row_id] [int] NOT NULL,
	[name] [varchar](200) NULL,
	[center2cost_category] [int] NULL,
 CONSTRAINT [PK_tbl_cost_centers] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
end
GO

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_COST_CENTERS', @ColumnName = 'name', @DataType ='varchar(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_COST_CENTERS', @ColumnName = 'center2cost_category', @DataType ='int', @IsNullable = 1;
