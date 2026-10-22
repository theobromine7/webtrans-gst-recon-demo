IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_RFQ_CHARGES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_RFQ_CHARGES](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
	[row_id2rfq_entry] [int] NULL,
	[row_id2chrg_head] [int] NULL,
	[row_id2rfq_head] [int] NULL,
	[row_id2bus_cust] [int] NULL,
 CONSTRAINT [PK_TBL_RFQ_CHARGES] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

END
GO
