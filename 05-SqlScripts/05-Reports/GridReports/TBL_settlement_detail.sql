

CREATE TABLE [dbo].[TBL_settlement_detail](
	[row_id] [int] NOT NULL,
	[set_for2st_head] [int] NOT NULL,
	[challen2challen_head] [int] NULL,
	[lr2lr_head] [int] NULL,
	[ops_status2app_elm] [int] NULL,
	[payment_status2app_elm] [int] NULL,
	[transaction_id] [varchar](50) NULL,
	[transaction_date] [date] NULL,
	[bank2Ledger] [int] NULL,
	[Total_Received_Amount] [float] NULL,
	[createdate] [datetime] NULL,
	[TDS] [float] NULL,
	[Deduction] [float] NULL,
	[DeductionReason] [varchar](max) NULL,
	[CGST] [float] NULL,
	[SGST] [float] NULL,
	[IGST] [float] NULL,
	[CSAMOUNT] [float] NULL,
	[set_for2ts_head] [int] NULL,
	[settlement_by] [int] NULL,
	[ReturnReason] [varchar](8000) NULL,
	[hamali_amount] [float] NULL,
	[ddr_amount] [float] NULL,
	[chrg_dtls_row_id] [int] NULL,
	[additionalcharge] [float] NULL,
	[remark] [varchar](max) NULL)


