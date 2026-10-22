SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TBL_USER_ROLE](
	[row_id] [int] NOT NULL,
	[role] [varchar](100) NULL,
	[description] [varchar](255) NULL,
	[isActive] [int] NULL,
	[createdBy] [int] NULL,
	[createdDate] [datetime] NULL,
	[updatedBy] [int] NULL,
	[updatedDate] [datetime] NULL,
	[createdIp] [varchar](20) NULL,
	[updatedIp] [varchar](20) NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
