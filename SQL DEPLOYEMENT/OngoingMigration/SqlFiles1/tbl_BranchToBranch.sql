
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_BranchToBranch'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[tbl_BranchToBranch](
	[row_id] [int] NOT NULL,
	[From_branch2branch] [int] NOT NULL,
	[To_branch2branch] [int] NOT NULL,
	[Distance] [float] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
END
GO

ALTER TABLE [dbo].[tbl_BranchToBranch]  WITH CHECK ADD  CONSTRAINT [FK_OriginBranch] FOREIGN KEY([From_branch2branch])
REFERENCES [dbo].[TBL_BRANCH] ([row_id])
GO

ALTER TABLE [dbo].[tbl_BranchToBranch] CHECK CONSTRAINT [FK_OriginBranch]
GO


