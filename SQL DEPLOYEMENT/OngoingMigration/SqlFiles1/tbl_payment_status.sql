

CREATE TABLE [dbo].[tbl_payment_status](
	[ROWID] [int] IDENTITY(1,1) NOT NULL,
	[transaction_id] [varchar](200) NULL,
	[amount] [float] NULL,
	[QR_string] [varchar](max) NULL,
	[payment_status] [varchar](200) NULL,
	[payresponse_code] [varchar](200) NULL,
	[order_id] [varchar](200) NULL,
	[created_date] [datetime] NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[xml_dataforPosting] [nvarchar](max) NULL,
	[modified_date] [datetime] NULL,
	[vmaster_row_id] [int] NULL,
	[document_id] [varchar](200) NULL,
	[UTR_NO] [varchar](200) NULL,
	[REF_ID] [varchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[ROWID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY],
 CONSTRAINT [transaction_id] UNIQUE NONCLUSTERED 
(
	[transaction_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


