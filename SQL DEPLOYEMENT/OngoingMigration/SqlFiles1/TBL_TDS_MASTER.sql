SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TDS_MASTER'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_TDS_MASTER](
	[row_id] [int] NOT NULL,
	[effectivedate] [datetime2](7) NULL,
	[tds] [float] NULL,
	[schrg] [float] NULL,
	[edu_cess] [float] NULL,
	[hedu_cess] [float] NULL,
	[totalpercentage] [float] NULL,
	[tds_master2tds_nature] [int] NULL,
	[tdsmaster2app_elm] [int] NULL,
	[title] [varchar](100) NULL,
	[taxrate] [float] NULL,
	[single_threshold] [float] NULL,
	[cumulative_threshold] [float] NULL,
	[tds2ledger] [int] NULL,
	[create_date] [datetime] NULL,
	[modify_date] [datetime] NULL,
	[create_user] [int] NULL,
	[modify_user] [int] NULL,
	[createdIP] [varchar](50) NULL,
	[UpdatedIP] [varchar](50) NULL,
	[createdby_branch] [varchar](50) NULL,
	[updatedby_branch] [varchar](50) NULL,
	[category_id] [bigint] NULL,
 CONSTRAINT [UQ_TDS_MASTER_Title] UNIQUE NONCLUSTERED 
(
	[title] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
END
GO


