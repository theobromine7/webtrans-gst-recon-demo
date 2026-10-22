CREATE TABLE [dbo].[TBL_CREDIT_RECOVERY_HEAD](
	[row_id] [int] NOT NULL,
	[recovery_id] [varchar](50) NULL,
	[remarks] [varchar](50) NULL,
	[create_dt] [datetime2] null,
	[recovery_date] [datetime2] null,
	[assignperson2contact] [int] NULL,
	[recovery_org_br2branch] [int] NULL,
 CONSTRAINT [PK_TBL_CREDIT_RECOVERY_HEAD] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
GO
