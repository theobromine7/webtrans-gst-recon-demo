IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_Tyre_Inventory_Detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

Create TABLE [dbo].TBL_Tyre_Inventory_Detail(
	[row_id] [int] NOT NULL,
	[tyre_det2tyre_head] [int] NULL,	
	[tyre_id] [varchar](max) NULL,
	[tyre_no] [varchar](500) NULL,
	[tyre_size] [varchar](500) NULL,
	[tyre_expence] [float] NULL,
	[tyre_expence_date] [date] NULL,
	[tyre_det2item_master] [int] NULL,	
	[tyre_det2unitapp_list] [int] NULL,	
	[model_no] [varchar](max) NULL,
	[brand_name] [varchar](500) NULL,
	[serial_no] [varchar](500) NULL,
	[quantity] [float] NULL,
	--[amount] [float] NULL,
	--[rate] [float] NULL,
	--[cgst] [float] NULL,
	--[sgst] [float] NULL,
	--[igst] [float] NULL,
	--[ugst] [float] NULL,
	--[discount] [float] NULL,	
	--[tcs] [float] NULL,
	--[cost_center] [varchar](500) NULL,
 CONSTRAINT [PK_TBL_Tyre_Inventory_Detail] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]


END


