

/****** Object:  Table [dbo].[TBL_STOCK_MASTER]    Script Date: 08-04-2025 12:20:14 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TBL_GRN_HEAD](
	[row_id] [int] NOT NULL,
    [stock_id] [varchar](20) NULL,
	[bill_no] [varchar](20) NULL,
	[bill_date] [datetime] NULL,
	[grn_date] [datetime] NULL,
    [remark] [varchar](500) NULL,
	[isopening] [bit] NULL,
	[stock2bus_cust] [int] NULL,
	[stock2createdbranch] [int] NULL,
	[Rounding_amount] [float] NULL,
	[tyre_no] [varchar](100) NULL,
	[supplier_contact_person] [varchar](100) NULL,
	[ship_from_address] [varchar](100) NULL,
	[po_number] [varchar](100) NULL,
	[row_id2po_head] [int] NULL,
	[stock_status2app_list_elm] [int] NULL,
	[IsFinal] [bit] NULL,
	[tdsnature2party_tdscat][int]NULL,
	[total_amount] [float] NULL,
	[createdDate] [datetime] NULL,
	[updatedDate] [datetime] NULL,
	[createdBy] [int] NULL,
	[updatedBy] [int] NULL,
	[createdIp] [varchar](20) NULL,
    [updatedIp] [varchar](20) NULL,
	[createdBranch] [int] NULL,
	[updatedBranch] [int] NULL,

CONSTRAINT [PK_TBL_GRN_HEAD] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
GO


