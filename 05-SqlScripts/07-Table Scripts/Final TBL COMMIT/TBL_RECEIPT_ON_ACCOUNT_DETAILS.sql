IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_RECEIPT_ON_ACCOUNT_DETAILS'
)
BEGIN
-- TBL_BILL_RECEIPT_ON_ACCOUNT_DETAILS to TBL_RECEIPT_ON_ACCOUNT_DETAILS
CREATE TABLE [dbo].[TBL_RECEIPT_ON_ACCOUNT_DETAILS](
	[row_id] [int] NOT NULL,
	[on_account_details2receipt_head] [int] NULL,
	[balance_amount] [float] NULL,
	[settled_amount] [float] NULL,
	[on_account_id2receipt_head] [int] NULL,
	[is_payment] [int] NULL,
	[set_amt_sup_bp] [float] NULL,
	[balance_amt] [float] NULL,
 CONSTRAINT [PK_TBL_RECEIPT_ON_ACCOUNT_DETAILS] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO


