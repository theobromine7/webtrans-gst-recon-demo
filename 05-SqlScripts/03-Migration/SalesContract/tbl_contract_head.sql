IF EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_contract_head' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    DROP TABLE [dbo].[tbl_contract_head];
END
GO

CREATE TABLE [dbo].[tbl_contract_head](
	[row_id] [int] NULL,
	[contract_id] [varchar](50) NULL,
	[customer2bus_cust] [int] NULL,
	[description] [varchar](100) NULL,
	[start_date] [datetime] NULL,
	[end_date] [datetime] NULL,
	[create_date] [datetime] NULL,
	[modify_date] [datetime] NULL,
	[create_user] [varchar](50) NULL,
	[modify_user] [varchar](50) NULL,
	[status2app_elm] [int] NULL,
	[branch2branch] [int] NULL,
	[isselfcontract] [bit] NULL,
	[clone_rowid] [int] NULL,
	[reference_no] [varchar](100) NULL,
	[is_item] [bit] NULL,
	[is_lrtype] [bit] NULL,
	[is_pkgtype] [bit] NULL,
	[is_vehicletype] [bit] NULL,
	[is_consignor] [bit] NULL,
	[is_consignee] [bit] NULL,
	[km_slab] [bit] NULL,
	[c_status_2app_list_elm] [int] NULL,
	[ContractType_2app_list_elm] [int] NULL,
	[uploadimg_cnt] [int] NULL,
	[attachment_id] [varchar](300) NULL,
 CONSTRAINT [UQ_tbl_contract_head_sales_contract_id] UNIQUE NONCLUSTERED 
(
	[contract_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


