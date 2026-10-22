

/****** Object:  Table [dbo].[TBL_BILL_FORWARDED_HEAD]    Script Date: 11/19/2025 1:57:34 PM ******/


CREATE TABLE [dbo].[TBL_BILL_FORWARDED_HEAD](
	[row_id] [int] NOT NULL,
	[billfwd_no] [nvarchar](50) NULL,
	[st_date] [datetime] NULL,
	[ut_date] [datetime] NULL,
	[forwarded] [int] NULL,
	[received] [int] NULL,
	[recvd_entrydate] [datetime] NULL,
	[remarks] [nvarchar](255) NULL,
	[bill_frm2branch] [int] NULL,
	[bill_to2branch] [int] NULL,
	[courier_name] [nvarchar](100) NULL,
	[courier_id] [nvarchar](50) NULL,
	[bill_fwd2user] [int] NULL,
	[sender2contact] [int] NULL,
	[receiver2contact] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO




