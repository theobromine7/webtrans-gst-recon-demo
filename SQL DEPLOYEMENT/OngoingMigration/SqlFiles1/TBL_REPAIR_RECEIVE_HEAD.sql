-- drop table TBL_REPAIR_RECEIVE_HEAD
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_REPAIR_RECEIVE_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_REPAIR_RECEIVE_HEAD](
	[row_id] [int] NOT NULL,
	[reprec_id] [varchar](50) NULL,
	[reprec_date] [datetime2](7) NULL,
	[repair_rec_head2bus_cust] [int] NULL,
	[reprcv_2state] [int] NULL,
	[total_amount] [float] NULL,
	[total_discount] [float] NULL,
	[net_amount] [float] NULL,
	[remarks] [varchar](500) NULL,
	[cgst] [float] NULL,
	[sgst] [float] NULL,
	[igst] [float] NULL,
	[ugst] [float] NULL,
	[extra_amount] [float] NULL,
	[item_type] [varchar](100) NULL,
	[tds_per_row_id] [int] NULL,
	[total_tds] [float] NULL,
	[tds_per] [float] NULL,	
	[tdsnature2tds_detail] [int] NULL,
	[final_grand_amount] [float] NULL,
	[created_date] [datetime2](7) NULL,
	[updated_date] [datetime2](7) NULL,
	[createdByUser] [int] NULL,
	[updatedByUser] [int] NULL,
	[createdIP] [nvarchar](50) NULL,
	[updatedIP] [nvarchar](50) NULL,
	[createdByBranch] [nvarchar](50) NULL,
	[updatedByBranch] [nvarchar](50) NULL,
 CONSTRAINT [PK_tbl_repair_receive_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO


