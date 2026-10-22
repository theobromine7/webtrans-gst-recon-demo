
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_INVENTORY_STOCKBALANCE'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_INVENTORY_STOCKBALANCE](
	[row_id] [int] NOT NULL,
	Item2Item_purchase [int]  NULL,
    branch2branch [int]  NULL,
    quantity [float]  NULL,
    status2app_elm [int]  NULL,
    LastUpdated [datetime2]  NULL,
	
 CONSTRAINT [PK_TBL_INVENTORY_STOCKBALANCE] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

 PRINT 'Table TBL_INVENTORY_STOCKBALANCE created successfully.';
END
ELSE
BEGIN
    PRINT 'Table TBL_INVENTORY_STOCKBALANCE already exists. Creation skipped.';
END
GO

