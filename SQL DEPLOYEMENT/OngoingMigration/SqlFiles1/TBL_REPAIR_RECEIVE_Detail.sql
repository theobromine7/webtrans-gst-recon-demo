IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_REPAIR_RECEIVE_Detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_REPAIR_RECEIVE_Detail](  
	[row_id] [int] NOT NULL,
	[row_id2rpr_rcv_head] [int] NULL,
	[row_id2item_master] [int] NULL,
	[hsn] [varchar](30) NULL,
	[unit2app_list_elm] [int] NULL,
	[quantity] float NULL,
	[rate] float NULL,
	[amount] float NULL,
	[discount] float NULL,
	[taxable_Amount] float NULL,
	[cgst] float NULL,
	[sgst] float NULL,
	[igst] float NULL,
	[ugst] float NULL,	
	[PerSGST] float NULL,
	[PerIGST] float NULL,
	[PerCGST] float NULL,
	[PerUGST] float NULL,	
	[cost_center][int] NULL,	
    [extra_Amount] float NULL,
	[grand_amount] float NULL,
    
 CONSTRAINT [PK_TBL_REPAIR_RECEIVE_Detail] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
GO


