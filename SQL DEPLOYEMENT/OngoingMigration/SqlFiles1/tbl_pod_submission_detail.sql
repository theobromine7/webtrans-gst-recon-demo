IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_pod_submission_detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE tbl_pod_submission_detail(
	[row_id] [int] NOT NULL,
	[submissiondet2_submissionhd] [int] NOT NULL,
	[pod2lr_head] [int] NULL,
	[received_date] [datetime] NULL,
	[remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
END
GO



