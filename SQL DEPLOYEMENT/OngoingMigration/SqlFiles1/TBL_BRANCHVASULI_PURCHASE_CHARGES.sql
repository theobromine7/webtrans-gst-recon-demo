
CREATE TABLE [dbo].[TBL_BRANCHVASULI_PURCHASE_CHARGES](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[remark] [varchar](max) NULL,
	[branchvas_purchase_chrg2branchvas_head] [int] NULL,
	[branchvas_purchase_chrg2chrg_head] [int] NULL,
	[branchvas_purchase_chrg2challen_head] [int] NULL,
 CONSTRAINT [PK_tbl_branchvasuli_purchase_charges] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


