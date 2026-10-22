

CREATE TABLE [dbo].[tbl_trip_empty_run](
	[row_id] [int] NOT NULL,
	[trip2trip] [int] NULL,
	[km] [float] NULL,
	[remarks] [nvarchar](255) NULL,
	[fromarea2_area] [int] NULL,
	[toarea2_area] [int] NULL,
	[isFinal] [bit] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



