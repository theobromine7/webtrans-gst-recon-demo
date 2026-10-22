
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_POD_DETAILS'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_POD_DETAILS](
	[row_id] [int] NOT NULL,
	[pod_link] [varchar](max) NULL,
	[pod_lr2lr_head] [int] NULL,
	[pod_status2app_elm] [int] NULL,
	[del_date] [datetime2](7) NULL,
	[rcpt_type2app_elm] [int] NULL,
	[lr_deltype2app_elm] [int] NULL,
	[pay_type2app_elm] [int] NULL,
	[cheque] [varchar](20) NULL,
	[cheque_date] [datetime2](7) NULL,
	[chq_bank] [varchar](100) NULL,
	[remarks] [varchar](max) NULL,
	[pod_sender2contact] [int] NULL,
	[pod_receiver2contact] [int] NULL,
	[pod_date] [datetime2](7) NULL,
	[is_settled] [int] NULL,
	[pod_details2ds_head] [int] NULL,
	[is_clean] [int] NULL,
	[pod_details2user] [int] NULL,
	[pod_details2reason_master] [int] NULL,
	[stamp] [varchar](2) NULL,
	[signature] [varchar](2) NULL,
	[arr_date] [datetime] NULL,
	[acknoldged_date] [datetime] NULL,
	[is_pod_upload] [int] NULL,
 CONSTRAINT [PK_tbl_pod_details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


