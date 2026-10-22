
CREATE TABLE [dbo].[tbl_sp_Phonepe_payment_log](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[transactionId] [nvarchar](50) NULL,
	[amount] [float] NULL,
	[paystatus] [nvarchar](50) NULL,
	[payresponse] [nvarchar](50) NULL,
	[order_id] [nvarchar](50) NULL,
	[QR_string] [nvarchar](max) NULL,
	[Transaction_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[xml_dataforposting] [nvarchar](max) NULL,
	[UTR_NO] [varchar](max) NULL,
	[REF_ID] [varchar](max) NULL,
	[doc_id] [varchar](max) NULL,
	[create_date] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


