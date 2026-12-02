

CREATE TABLE [dbo].[tbl_trip](
	[row_id] [int] NOT NULL,
	[vehicle_no] [nvarchar](50) NULL,
	[driver_name] [nvarchar](100) NULL,
	[empty_run_km] [decimal](18, 2) NULL,
	[gps_km] [decimal](18, 2) NULL,
	[loaded_km] [decimal](18, 2) NULL,
	[operation_km] [decimal](18, 2) NULL,
	[trip_status] [nvarchar](50) NULL,
	[trip_id] [nvarchar](50) NULL,
	[is_final_close] [bit] NULL,
	[createDate] [datetime] NULL,
	[updateDate] [datetime] NULL,
	[createdBy] [int] NULL,
	[updatedBy] [int] NULL,
	[createdIP] [nvarchar](50) NULL,
	[updatedIP] [nvarchar](50) NULL,
	[is_terminated] [bit] NOT NULL,
	[close_date] [datetime] NULL,
	[trip_create2user] [int] NULL,
	[trip_create2branch] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO




