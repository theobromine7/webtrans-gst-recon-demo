IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_FIRSTMILE_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_FIRSTMILE_HEAD](
	[row_id] [int] NOT NULL,
	[temposheet_no] [varchar](100) NULL,
	[tdate] [datetime2](7) NULL,
	[ttime] [datetime2](7) NULL,
	[drivername] [varchar](100) NULL,
	[remarks] [varchar](max) NULL,
	[createdatetime] [datetime2](7) NULL,
	[ts_vehicle2vehicle] [int] NULL,
	[ts_from2branch] [int] NULL,
	[ts_create2user] [int] NULL,
	[ts_status2app_elm] [int] NULL,
	[temposheet_loader2contact] [int] NULL,
	[contactno] [varchar](10) NULL,
	[no_of_labour] [int] NULL,
	[start_time] [varchar](20) NULL,
	[end_time] [varchar](20) NULL,
	[start_kms] [varchar](10) NULL,
	[temposheet_superviser2contact] [int] NULL,


	[temofrom2area] [int] NULL,
	[tempoto2area] [int] NULL,
	[ConsolidateEwayBills] [varchar](500) NULL,
	[vendor2bus_Cust] [int] NULL,
	[SaveThrAngularPage] [int] NULL,
 CONSTRAINT [PK_tbl_fisrtmile_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

ALTER TABLE [dbo].[TBL_FIRSTMILE_HEAD] ADD  DEFAULT ((0)) FOR [SaveThrAngularPage]
GO


