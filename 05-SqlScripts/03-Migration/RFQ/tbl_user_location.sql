IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_user_location'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[tbl_user_location](
	[row_id] [int] NOT NULL,
	[user2user] [int] NULL,
	[loation2location] [int] NULL,
	[remark] [varchar](50) NULL
) ON [PRIMARY]
END
GO
