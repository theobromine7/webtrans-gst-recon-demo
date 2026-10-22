IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_FIRSTMILE_DET'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_FIRSTMILE_DET](
	[row_id] [int] NOT NULL,
	[linked_dt] [datetime2](7) NULL,
	[ts_det2ts_head] [int] NULL,
	[ts_det2lr_head] [int] NULL,
	[walkin_partyname] [varchar](max) NULL,
	[ts_walkinparty2lr_head] [int] NULL,
	[ts_challen2challen_head] [int] NULL,
	[LR_OPS_STATUS2APP_ELM] [int] NULL,
	[ret_reason2reason_Master] [int] NULL,
 CONSTRAINT [PK_tbl_firstmile_det] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

END
GO

