
/****** Object:  Table [dbo].[TBL_PAYMENT_CHALLANS_DET]    Script Date: 6/5/2025 12:04:57 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_PAYMENT_CHALLANS_DET'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_PAYMENT_CHALLANS_DET](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[bill_chal_det2bill_receipt] [int] NULL,
	[bill_chal2challan] [int] NULL,
	[balance] [float] NULL,
	[tds] [float] NULL,
	[excess_amt] [float] NULL,
	[recd_amt] [float] NULL,
	[bill_rec2trip_head] [int] NULL,
	[bill_rec2trip_close] [int] NULL,
	[pay_type2app_elm] [int] NULL,
	[deduction] [float] NULL,
	[_f_row_id] [int] NULL,
	[f_obj_id] [int] NULL,
	[_f_obj_id] [int] NULL,
 CONSTRAINT [PK_tbl_payment_challans_det] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO



