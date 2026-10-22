SET QUOTED_IDENTIFIER ON
GO

if not exists (select 1 from sys.objects where type = 'U' and lower(name) = 'tbl_route_file_gdm_master')
	CREATE TABLE [dbo].[tbl_route_file_gdm_master](
		[row_id] [int] NOT NULL,
		[route_file_master_id] [int] NULL,
		[gdm_from_branch_id] [int] NULL,
		[gdm_to_branch_id] [int] NULL
	) ON [PRIMARY]
else 
	print 'tbl_route_file_gdm_master already exists not created again';

GO

/****** Object:  Table [dbo].[tbl_route_file_detail]    Script Date: 7/19/2024 2:03:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

if not exists (select 1 from sys.objects where type = 'U' and lower(name) = 'tbl_route_file_detail')
	CREATE TABLE [dbo].[tbl_route_file_detail](
		[row_id] [int] NOT NULL,
		[route_file_master_id] [int] NULL,
		[route_file_gdm_master_id] [int] NULL,
		[to_allowed_station_branch_id] [int] NULL,
		[create_date] [datetime] NULL,
		[created_by] [int] NULL,
	 CONSTRAINT [PK_tbl_route_file_detail] PRIMARY KEY CLUSTERED 
	(
		[row_id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
	) ON [PRIMARY]
else 
	print 'tbl_route_file_detail already exists not created again';
	
GO


