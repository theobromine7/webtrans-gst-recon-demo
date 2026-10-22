

/****** Object:  Table [dbo].[TBL_BILL_FORWARDED_DETAIL]    Script Date: 11/19/2025 1:58:18 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TBL_BILL_FORWARDED_DETAIL](
	[row_id] [int] NOT NULL,
	[fwd_date] [datetime] NULL,
	[recvd_date] [datetime] NULL,
	[remarks] [nvarchar](255) NULL,
	[detailid2bill_forwarded] [int] NULL,
	[status2app_elm] [int] NULL,
	[bill_frm2branch] [int] NULL,
	[Forwardeddet2ds_head] [int] NULL,
	[bill2chall_head_sales] [int] NULL,
	[challen_from2branch] [int] NULL,
	[challen_to2branch] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

--ALTER TABLE [dbo].[TBL_BILL_FORWARDED_DETAIL] ADD  DEFAULT (NEXT VALUE FOR [seq_BILL_FORWARDED_DETAIL]) FOR [row_id]
--GO


