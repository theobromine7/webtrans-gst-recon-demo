IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_FIRSTMILE_CHARGES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_FIRSTMILE_CHARGES](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[remark] [varchar](max) NULL,
	[ts_purchase_chrg2ts_head] [int] NULL,
	[ts_purchase_chrg2chrg_head] [int] NULL,
	[ts_purchase_chrg2challen_head] [int] NULL,
	[ts_chrg_bill_rec2bil_receipt] [int] NULL,
	[ts_against_bp2app_elm] [int] NULL,
	[ts_charges2reason] [int] NULL,
 CONSTRAINT [PK_tbl_FIRSTMILE_charges] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

