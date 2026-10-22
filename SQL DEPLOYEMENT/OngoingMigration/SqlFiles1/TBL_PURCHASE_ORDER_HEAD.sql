
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_PURCHASE_ORDER_HEAD]') 
    AND type = N'U'
)
BEGIN

CREATE TABLE [dbo].[TBL_PURCHASE_ORDER_HEAD](   
	[row_id] [int]  NOT NULL,
	[po_number] [varchar](50) NULL,	
	[row_id2supplier] [int] NULL,
	[supplier_contact2partyContact] [int] NULL,
	[ship_from_address] [varchar](200) NULL,
	[ref_quot_no] [varchar](30) NULL,
	[req_no] [varchar](30) NULL,
	[po2created_branch] [int] NULL,
	[total_amount] [float] NULL,
	[total_discount] [float] NULL,
	[total_cgst] [float] NULL,
	[total_sgst] [float] NULL,
	[total_igst] [float] NULL,
	[total_ugst] [float] NULL,
	[grand_amount] [float] NULL,
	[po_status2app_list_elm] [int] NULL,
	[supply_type] [varchar](100) NULL,
	[item_type] [varchar](100) NULL,
	[tds_per_row_id] [int] NULL,
	[total_tds] [float] NULL,
	[row_id2challen_head] [int] NULL,
	[tds_per] [float] NULL,
	[rounding_amount] INT NULL,
	[final_grand_amount] [float] NULL,
	[IsFinal] [bit] NULL,
	[create_date] [datetime2](7) NULL,
    [update_date] DATETIME2,
    [createdby_user] INT,
    [updatedby_user] INT,
    [createdIP] NVARCHAR(50),
    [updatedIP]NVARCHAR(50),
    [createdby_branch] NVARCHAR(50),
    [updatedby_branch] NVARCHAR(50),
    [po_date] DATETIME2,
    [tdsnature2tds_detail] [INT] NULL,
	[state_2state] [int] NULL

	

 CONSTRAINT [PK_Tbl_Purchase_Order_Head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END


