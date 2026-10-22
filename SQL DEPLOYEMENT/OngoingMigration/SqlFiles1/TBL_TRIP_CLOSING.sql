USE [WEBTRANS_NG_Migration]
GO

/****** Object:  Table [dbo].[TBL_TRIP_CLOSING]    Script Date: 11/19/2025 2:31:44 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TBL_TRIP_CLOSING](
	[row_id] [int] NOT NULL,
	[trip_closing_id] [varchar](50) NULL,
	[closing_dt] [datetime2](7) NULL,
	[from_dt] [datetime2](7) NULL,
	[to_dt] [datetime2](7) NULL,
	[receipt_type] [varchar](50) NULL,
	[chq_dt] [datetime2](7) NULL,
	[chq_no] [varchar](50) NULL,
	[chq_bank] [varchar](200) NULL,
	[total_amount] [float] NULL,
	[trip_close2user] [int] NULL,
	[trip_close2branch] [int] NULL,
	[trip_vehicle2vehicle] [int] NULL,
	[receipt_type2app_elm] [int] NULL,
 CONSTRAINT [PK_tbl_trip_closing] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
GO


