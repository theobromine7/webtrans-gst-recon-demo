IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_PURCHASE_ORDER_DETAILS]') 
    AND type = N'U'
)
BEGIN

CREATE TABLE TBL_PURCHASE_ORDER_DETAILS(  
	[row_id] [int] NOT NULL,
	[row_id2purchase_order_head] [int] NULL,
	[row_id2item_master] [int] NULL,
	[unit2app_list_elm] [int] NULL,
	[quantity] float NULL,
	[rate] float NULL,
	[amount] float NULL,
	[discount] float NULL,
	[cgst] float NULL,
	[sgst] float NULL,
	[igst] float NULL,
	[ugst] float NULL,
	[grand_amount] float NULL,
	[PerSGST] float NULL,
	[PerIGST] float NULL,
	[PerCGST] float NULL,
	[PerUGST] float NULL,
	[hsn] [varchar](30) NULL,
	[cost_center][int] NULL,
	[taxable_Amount] float NULL,
    [net_Amount] float NULL,
    
 CONSTRAINT [PK_Tbl_Purchase_Order_Details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END


