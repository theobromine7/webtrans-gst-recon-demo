
IF NOT EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_RECEIPT_DET]')
    AND type = 'U'
)
BEGIN
--TBL_BILL_RECEIPT_DET to  TBL_RECEIPT_DET
--TBL_BILL_RECEIPT_DET to  TBL_RECEIPT_DET
--bill_chal_det2bill_receipt to  recdet2rec_head
--bill_chal2challan to  recdet2chalen_head
CREATE TABLE [dbo].[TBL_RECEIPT_DET](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[recdet2rec_head] [int] NULL,
	[recdet2chalen_head] [int] NULL,
	[balance] [float] NULL,
	[tds] [float] NULL,
	[excess_amt] [float] NULL,
	[recd_amt] [float] NULL,
	[bill_rec2trip_head] [int] NULL,
	[bill_rec2trip_close] [int] NULL,
	[pay_type2app_elm] [int] NULL,
	[_f_obj_id] [int] NULL,
	[_f_row_id] [int] NULL,
	[f_obj_id] [int] NULL,
	[deduction_reason] [int] NULL,
	[cr_balance] [float] NULL,
	[dr_payed] [float] NULL,
	[deduction] [float] NULL,
	[is_payment] [int] NULL,
	[amt_for_pstng_det] [varchar](max) NULL,
	[row_id_onAcc_setl_amt] [varchar](max) NULL,
	[Setled_amt_onAcc_setl_amt] [varchar](max) NULL,
 CONSTRAINT [PK_tbl_receipt_det] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
end
GO


