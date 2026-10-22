

/****** Object:  Table [dbo].[TBL_STOCK_DETAIL]    Script Date: 08-04-2025 12:22:06 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

Create TABLE [dbo].[TBL_GRN_DETAIL](
	[row_id] [int] NOT NULL,
	[stock_quantity] [float] NULL,
	[stock_amount] [float] NULL,
	[rate] [float] NULL,
	[cgst] [float] NULL,
	[sgst] [float] NULL,
	[igst] [float] NULL,
	[ugst] [float] NULL,
	[discount] [float] NULL,
	[stock_det2item_master] [int] NULL,
	[stock_det2stock_head] [int] NULL,
	[stock_det2unitapp_list] [int] NULL,
	[tyre_no] [varchar](500) NULL,
	[tcs] [float] NULL,
	[cost_center] [varchar](500) NULL,
 CONSTRAINT [PK_TBL_GRN_DETAIL] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
GO


