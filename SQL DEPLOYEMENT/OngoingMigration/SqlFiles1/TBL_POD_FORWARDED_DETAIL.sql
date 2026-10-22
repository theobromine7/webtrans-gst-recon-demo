
IF NOT EXISTS (
    SELECT 1   FROM sys.tables   WHERE name = 'TBL_POD_FORWARDED_DETAIL'  AND schema_id = SCHEMA_ID('dbo')
)
BEGIN


CREATE TABLE [dbo].[TBL_POD_FORWARDED_DETAIL](
	[row_id] [int] NOT NULL,
	[remarks] [varchar](150) NULL,
	[detailid2pod_forwarded] [int] NULL,
	[pod2lr_head] [int] NULL,
	[status2app_elm] [int] NULL,
	[lr_to2branch] [int] NULL,
	[lr_frm2branch] [int] NULL,
	[Forwardeddet2ds_head] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

END
GO



