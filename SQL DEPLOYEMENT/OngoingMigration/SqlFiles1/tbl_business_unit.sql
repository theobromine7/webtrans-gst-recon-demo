

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[tbl_business_unit](
	[business_unit] [varchar](500) NULL,
	[location2location] [int] NULL,
	[address2address] [int] NULL,
	[unit_code] [nvarchar](100) NULL,
	[Location_code] [varchar](200) NULL,
	[row_id] [int] IDENTITY(1,1) NOT NULL
) ON [PRIMARY]
GO

