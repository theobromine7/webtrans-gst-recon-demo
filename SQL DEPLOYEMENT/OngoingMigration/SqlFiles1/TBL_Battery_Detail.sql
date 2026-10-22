IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_Battery_Detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

Create TABLE [dbo].TBL_Battery_Detail(
	[row_id] [int] NOT NULL,
	[battery_det2battery_head] [int] NULL,	
	[battery_no] [varchar](500) NULL,
	[battery_size] [varchar](500) NULL,
	[battery_expence] [float] NULL,
	[battery_expence_date] [date] NULL,
	[battery_det2item_master] [int] NULL,	
	--[battery_det2unitapp_list] [int] NULL,	
	[model_no] [varchar](max) NULL,
	[brand_name] [varchar](500) NULL,
	[capacityAh ][float] NULL ,
	[voltage][float] NULL  ,
	[manufacture_date]  [date] NULL,
	[expiry_date] [date] NULL,
	[serial_no] [varchar](500) NULL,
	[quantity] [float] NULL,	
	[rate] [float] NULL,
	
 CONSTRAINT [PK_TBL_battery_Inventory_Detail] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

END
GO


