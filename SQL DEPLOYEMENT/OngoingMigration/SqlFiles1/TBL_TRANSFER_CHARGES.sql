IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRANSFER_CHARGES'
)
BEGIN

CREATE TABLE [dbo].[TBL_TRANSFER_CHARGES](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[paid_dt] [datetime2](7) NULL,
	[billedas_type_id] [int] NULL,
	[paid_status] [int] NULL,
	[foc_row_id] [int] NULL,
	[foc_obj_id] [int] NULL,
	[trans_chrg2challen_head] [int] NULL,
	[trans_chrg_hd2chrg_hd] [int] NULL,
	[trans_chrg_det2trans_head] [int] NULL,
	[trans_chrg_to_be_paidby2bus_cust] [int] NULL,
	[trans_chrg_owner2branch] [int] NULL,
	[trans_chrg_bp2app_elm] [int] NULL,
	[trans_chrg_bill_rec2bil_receipt] [int] NULL,
	[trans_against_bp2app_elm] [int] NULL,
	[trans_charges2reason] [int] NULL,
 CONSTRAINT [PK_tbl_transfer_charges] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
End
GO


