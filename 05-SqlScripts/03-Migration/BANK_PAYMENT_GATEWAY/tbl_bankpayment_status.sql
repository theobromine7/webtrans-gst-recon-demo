CREATE TABLE [dbo].[tbl_bankpayment_status](
	[ROWID] [int] IDENTITY(1,1) NOT NULL,
	[transaction_id] [varchar](200) NULL,
	[document_id] [varchar](max) NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[amount] [float] NULL,
	[otp_reacived] [varchar](6) NULL,
	[payment_status] [varchar](200) NULL,
	[payresponse_code] [varchar](200) NULL,
	[created_date] [datetime] NULL,
	[UTR_NO] [varchar](max) NULL,
	[REF_ID] [varchar](max) NULL,
	[Modified_date] [datetime] NULL,
	[Remark] [varchar](max) NULL,
	[MESSAGE] [varchar](max) NULL,
	[Final_Trans_Status] [nvarchar](max) NULL,
	[IsActive] [bit] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[tbl_bankpayment_status] ADD  DEFAULT ((1)) FOR [IsActive]
GO


