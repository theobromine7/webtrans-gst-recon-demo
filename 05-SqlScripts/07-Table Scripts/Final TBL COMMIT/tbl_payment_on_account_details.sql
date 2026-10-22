
IF NOT EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[tbl_payment_on_account_details]')
    AND type = 'U'
)
BEGIN
 -- tbl_bill_payment_on_account_details  to   tbl_payment_on_account_details
-- on_account_details2receipt_head  to  on_account_details2payment_head
-- on_account_id2receipt_head  to  on_account_id2payment_id


CREATE TABLE [dbo].[tbl_payment_on_account_details](
	[row_id] [int] NOT NULL,
	[on_account_details2payment_head] [int] NULL,
	[on_account_id2payment_id] [int] NULL,
	[balance_amount] [float] NULL,
	[settled_amount] [float] NULL,
	[is_payment] [int] NULL,
	[set_amt_sup_bp] [float] NULL,
	[balance_amt] [float] NULL,
 CONSTRAINT [PK_tbl_payment_on_account_details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
print 'Table Add'
end
else
begin
print 'Table Alredy Added'

end
GO


