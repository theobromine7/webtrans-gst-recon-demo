
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_POD_FORWARDED_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_POD_FORWARDED_HEAD](
	[row_id] [int] NOT NULL,
	[podfwd_no] [varchar](50) NULL,
	[st_date] [datetime2](7) NULL,
	[forwarded] [int] NULL,
	[received] [int] NULL,
	[recvd_entrydate] [datetime2](7) NULL,
	[remarks] [varchar](150) NULL,
	[pod_frm2branch] [int] NULL,
	[pod_to2branch] [int] NULL,
	[pod_fwd2user] [int] NULL,
	[courier_name] [varchar](100) NULL,
	[courier_id] [varchar](50) NULL,
	[ut_date] [date] NULL,
	[sender2contact] [int] NULL,
	[receiver2contact] [int] NULL,
	[fwd_date] [datetime] NULL,
	[recvd_date] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

END
GO



