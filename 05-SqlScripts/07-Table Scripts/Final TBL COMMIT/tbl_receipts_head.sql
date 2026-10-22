IF NOT EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE object_id = OBJECT_ID(N'[dbo].[tbl_receipts_head]')
    AND type = 'U'
)
BEGIN
    --IF EXISTS
    --(
    --    SELECT 1
    --    FROM sys.key_constraints
    --    WHERE name = 'uniquePayRec_id'
    --)
    --BEGIN
    --    ALTER TABLE dbo.TBL_BILL_RECEIPTS
    --    DROP CONSTRAINT uniquePayRec_id
    --END
-- TBL_BILL_RECEIPTS  to  tbl_receipts_head
CREATE TABLE [dbo].[tbl_receipts_head](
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
	[entry_date] [datetime] NULL,
	[isFinal] [bit] NULL,
	[OnAccount] [bit] NULL,
	[OnAccountAmt] [float] NULL,
	[on_account_settled_amount] [float] NULL,
	[createdDate] [datetime] NULL,
	[updatedDate] [datetime] NULL,
	[createdBy] [int] NULL,
	[updatedBy] [int] NULL,
	[createdIp] [varchar](1) NULL,
	[updatedIp] [varchar](1) NULL,
	[createdBranch] [int] NULL,
	[updatedBranch] [int] NULL,
	[doc_approval_status2app_elm] [int] NULL,
	[IFSC_code] [varchar](30) NULL,
	[adv_type2app_list] [int] NULL,
	[uploadimg_cnt] [int] NULL,
	[attachment_id] [varchar](50) NULL,
	[not_allow] [int] NULL,
	[net_pay] [float] NULL,
	[assignee_person2user] [int] NULL,
	[is_posting_dn] [int] NULL,
	[is_super_biling] [int] NULL,
 CONSTRAINT [PK_tbl_receipts_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
print 'Add Succesfully'
end 
else
begin
print 'Alredy Added'

end
GO


