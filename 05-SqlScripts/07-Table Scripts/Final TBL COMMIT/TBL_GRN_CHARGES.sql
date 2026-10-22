IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_GRN_CHARGES'
)
BEGIN

CREATE TABLE [dbo].[TBL_GRN_CHARGES](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[paid_dt] [datetime2](7) NULL,
	[billedas_type_id] [int] NULL,
	[paid_status] [int] NULL,
	[foc_row_id] [int] NULL,
	[foc_obj_id] [int] NULL,
	[grn_chrg2challen_head] [int] NULL,
	[grn_chrg_hd2chrg_hd] [int] NULL,
	[grn_chrg_det2grn_head] [int] NULL,
	[grn_chrg_to_be_paidby2bus_cust] [int] NULL,
	[grn_chrg_owner2branch] [int] NULL,
	[grn_chrg_bp2app_elm] [int] NULL,
	[grn_chrg_bill_rec2bil_receipt] [int] NULL,
	[grn_against_bp2app_elm] [int] NULL,
	[grn_charges2reason] [int] NULL,
 CONSTRAINT [PK_TBL_GRN_CHARGES] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
End
GO


