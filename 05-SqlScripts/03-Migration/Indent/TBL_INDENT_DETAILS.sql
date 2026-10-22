CREATE TABLE [dbo].[TBL_INDENT_DETAILS](
	[row_id] [int] NOT NULL,
	[item_rate] [float] NULL,
	[item_qty] [float] NULL,
	[item_act_wt] [float] NULL,
	[item_charged_wt] [float] NULL,
	[invoice_no] [varchar](50) NULL,
	[invoice_amt] [float] NULL,
	[distance] [float] NULL,
	[item_length] [float] NULL,
	[item_height] [float] NULL,
	[item_width] [float] NULL,
	[lr_details2lr_head] [int] NULL,
	[lr_items2app_elm] [int] NULL,
	[lr_pkg_type2app_elm] [int] NULL,
	[lr_gen_units2app_elm] [int] NULL,
	[lr_consgmt_charges] [int] NULL,
	[cntr_coll_chrg] [int] NULL,
	[cntr_delv_chrg] [int] NULL,
	[cntr_godwn_chrg] [int] NULL,
	[createdate] [datetime] NULL,
	[updatedate] [datetime] NULL,
	[invoicedate] [datetime] NULL,
	[partno] [varchar](200) NULL,
	[pieces] [varchar](200) NULL,
	[edi_no] [varchar](200) NULL,
	[item_desc] [varchar](300) NULL,
	[serial_no] [varchar](100) NULL,
	[stockId2warehouse] [int] NULL,
	[source_site_id] [varchar](50) NULL,
	[Item2ItemMaster] [int] NULL,
	[remark] [varchar](max) NULL,
	[po_no] [varchar](50) NULL,
	[eway_bill_no] [varchar](50) NULL,
	[eway_bill_date] [datetime] NULL,
	[eway_bill_validupto] [datetime] NULL,
	[Planned_CBM] [float] NULL,
 CONSTRAINT [PK_TBL_Indent_DETAILS] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


