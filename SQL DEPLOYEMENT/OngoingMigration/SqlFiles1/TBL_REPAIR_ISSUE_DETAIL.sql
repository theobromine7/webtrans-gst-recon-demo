IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_REPAIR_ISSUE_DETAIL'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_REPAIR_ISSUE_DETAIL](
	[row_id] [int] NOT NULL,
	[row_id2repairIssueHead] [int] Null,
	[category][varchar] (30)Null,
	[repair_iss2item_master] [int] NULL,
	[quantity] [float] NULL,
	[running_km] [float] NULL


CONSTRAINT [PK_Tbl_Repair_Issue_Details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO

