
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TDS_NATURE'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_TDS_NATURE](
	[row_id] [int] NOT NULL,
	[tds_nature] [varchar](50) NULL,
	[tds_nature2app_elm] [int] NULL,
	[tds_nature2ledger] [int] NULL,
	[Create_Date] [datetime] NULL,
	[Modify_Date] [datetime] NULL,
	[Create_User] [bigint] NULL,
	[Modify_User] [bigint] NULL,
	[CreatedIP] [nvarchar](64) NULL,
	[UpdatedIP] [nvarchar](64) NULL,
	[CreatedBy_Branch] [bigint] NULL,
	[UpdatedBy_Branch] [bigint] NULL,
 CONSTRAINT [PK_tbl_tds_nature] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO


