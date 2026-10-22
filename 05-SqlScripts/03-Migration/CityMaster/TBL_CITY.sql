
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_CITY'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_CITY](
	[row_id] [int] NOT NULL,
	[city_name] [varchar](50) NULL,
	[reserv1] [varchar](50) NULL,
	[reserv2] [varchar](50) NULL,
	[reserv3] [varchar](50) NULL,
	[city2district] [int] NULL,
	[city2region] [int] NULL,
	[city2state] [int] NULL,
	[city2country] [int] NULL,
 CONSTRAINT [PK_tbl_city] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
GO


