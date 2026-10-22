IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_REPAIR_ISSUE_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_REPAIR_ISSUE_HEAD](
	[row_id] [int] NOT NULL,
	[repair_issue_no] [varchar](50) NULL,
	[repair_issue_dt] [datetime2](7) NULL,
	[repair_iss_vendor2bus_cust] [int] NULL,
	[remarks] [varchar](500) NULL,
	[create_date] [datetime2](7) NULL,
	[update_date] [datetime2](7) NULL,
	[createdBy] [int] NULL,
	[updatedBy] [int] NULL,
	[createdIP] [nvarchar](50) NULL,
	[updatedIP] [nvarchar](50) NULL,
	[createdByBranch] [nvarchar](50) NULL,
	[updatedByBranch] [nvarchar](50) NULL,
 CONSTRAINT [PK_tbl_repair_issue_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO


