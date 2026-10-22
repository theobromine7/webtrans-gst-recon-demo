IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_RFQ_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_RFQ_HEAD](
	[row_id] [int] NOT NULL,
	[rfq_id] [nchar](50) NULL,
	[rfq_date] [date] NULL,
	[row_id2indent_head] [int] NULL,
	[from_city_id2city] [int] NULL,
	[to_city_id2city] [int] NULL,
	[row_id2veh_type] [int] NULL,
	[service_type2app_list_elm] [int] NULL,
	[cargo_diamention] [float] NULL,
	[cargo_weight] [float] NULL,
	[row_id2branch] [int] NULL,
	[row_id2bus_dept] [int] NULL,
	[row_id2bus_acc] [int] NULL,
	[create_user2user] [int] NULL,
	[create_date] [datetime] NULL,
	[update_user2user] [int] NULL,
	[update_date] [datetime] NULL,
	[rfq_status] [int] NULL,
	[rfq_round] [int] NULL,
	[approve_user] [int] NULL,
	[approve_date] [datetime] NULL,
	[Rfq_Cancel_By] [int] NULL,
	[Rfq_Cancel_At] [datetime] NULL,
	[Rfq_Cancel_Reason] [varchar](max) NULL,
 CONSTRAINT [PK_TBL_RFQ_HEAD] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


