IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_RFQ_VENDOR_EMAIL'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_RFQ_VENDOR_EMAIL](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[row_id2rfq_head] [int] NULL,
	[vendor2bus_cust] [int] NULL,
	[vendor_email] [nvarchar](1000) NULL,
	[round_counter] [int] NULL,
	[approve_status] [int] NULL,
	[OpsStatus] [int] NULL,
	[approve_user] [int] NULL,
	[approve_date] [datetime] NULL,
 CONSTRAINT [PK_TBL_RFQ_VENDOR_EMAIL] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO
