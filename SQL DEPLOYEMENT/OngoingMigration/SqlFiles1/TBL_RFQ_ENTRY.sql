IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_RFQ_ENTRY'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_RFQ_ENTRY](
	[row_id] [int] NOT NULL,
	[row_id2rfq_head] [int] NULL,
	[row_id2bus_cust] [int] NULL,
	[round] [int] NULL,
	[create_date] [datetime] NULL,
	[approve_status] [int] NULL,
	[row_id2rfq_vendor_email] [int] NULL,
	[submit_status] [int] NULL,
	[Remark] [varchar](200) NULL,
	[vendor_email] [nvarchar](1000) NULL,
	[OpsStatus] [int] NULL,
	[approve_user] [int] NULL,
	[approve_date] [datetime] NULL,
 CONSTRAINT [PK_TBL_RFQ_ENTRY] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO

