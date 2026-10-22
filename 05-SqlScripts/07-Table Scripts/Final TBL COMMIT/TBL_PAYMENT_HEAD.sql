IF NOT EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_PAYMENT_HEAD]')
    AND type = 'U'
)
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM sys.key_constraints
        WHERE name = 'uniquePayRec_id'
    )
    BEGIN
        ALTER TABLE dbo.TBL_PAYMENT_RECEIPTS
        DROP CONSTRAINT uniquePayRec_id
    END
	-- tbl_Payment_receipts to  tbl_payment_head
CREATE TABLE [dbo].[TBL_PAYMENT_HEAD](
	[row_id] [int] NOT NULL,
	[billdate] [datetime2](7) NULL,
	[receipt_type] [varchar](50) NULL,
	[chq_dt] [datetime2](7) NULL,
	[chq_no] [varchar](50) NULL,
	[chq_bank] [varchar](100) NULL,
	[bill_number] [varchar](50) NULL,
	[status] [int] NULL,
	[reserv1] [varchar](50) NULL,
	[reserv3] [int] NULL,
	[reserv4] [float] NULL,
	[receipt_type2app_elm] [int] NULL,
	[bill_for2bus_cust] [int] NULL,
	[bill_type2app_elm] [int] NULL,
	[bill_createdfor2bus_acc] [int] NULL,
	[bill_createdfor2bus_dept] [int] NULL,
	[bill_createdby2user] [int] NULL,
	[trans_against] [int] NULL,
	[trans_nature] [int] NULL,
	[total_inv_rec_amt] [float] NULL,
	[total_inv_est_amt] [float] NULL,
	[note] [varchar](max) NULL,
	[chq_bank2ledgers] [int] NULL,
	[is_edit] [int] NULL,
	[bill_recfor2branch] [int] NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[deposit_slip] [varchar](max) NULL,
	[slip_date] [datetime2](7) NULL,
	[payment_advise] [varchar](max) NULL,
	[payment_date] [datetime2](7) NULL,
	[trans_no] [varchar](150) NULL,
	[pos_id] [varchar](150) NULL,
	[chqamount] [float] NULL,
	[bill_remarks] [varchar](max) NULL,
	[bankchrgamt] [float] NULL,
	[createdDate] [datetime] NULL,
	[updatedDate] [datetime] NULL,
	[createdBy] [int] NULL,
	[updatedBy] [int] NULL,
	[createdIp] [varchar](1) NULL,
	[updatedIp] [varchar](1) NULL,
	[createdBranch] [int] NULL,
	[updatedBranch] [int] NULL,
	[entry_date] [datetime] NULL,
	[isFinal] [bit] NULL,
	[OnAccount] [bit] NULL,
	[OnAccountAmt] [float] NULL,
	[on_account_settled_amount] [float] NULL,
	[uploadimg_cnt] [int] NULL,
	[attachment_id] [varchar](50) NULL,
	[not_allow] [int] NULL,
	[net_pay] [float] NULL,
	[is_posting_dn] [int] NULL,
 CONSTRAINT [PK_tbl_payment_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [uniquePayRec_id] UNIQUE NONCLUSTERED 
(
	[bill_number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
print 'Add Succesfully'
end
else
begin
print 'Alredy Added '

end
GO


