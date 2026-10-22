IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_pod_submission_head'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE tbl_pod_submission_head(
	[row_id] [int] NOT NULL,
	[pod_submission_no] [varchar](50) NOT NULL,
	[pod_submission_date] [datetime] NOT NULL,
	[party] [int] NULL,
	[pod_submitted_sender] [int] NULL,
	[pod_submitted_receiver] [int] NULL,
	[remarks] [varchar](255) NULL,
	[created_on] [datetime] NULL,
	[is_submitted] [bit] NULL,
	[pod_status2appelm_list] [int] NULL,
	[tracking_no] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
--UNIQUE NONCLUSTERED 
--(
--	[pod_submission_no] ASC
--)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
END
GO



