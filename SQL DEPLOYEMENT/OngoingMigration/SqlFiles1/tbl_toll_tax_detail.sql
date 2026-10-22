

/****** Object:  Table [dbo].[tbl_toll_tax_detail]    Script Date: 11/19/2025 2:18:30 PM ******/


CREATE TABLE tbl_toll_tax_detail(
	[row_id] [int] NOT NULL,
	[tax_type2app_elm] [int] NULL,
	[reference_no] [varchar](50) NULL,
	[vehicle2vehicle_master] [int] NULL,
	[lhs_id2lhs_head] [int] NULL,
	[trip_id2trip_head] [int] NULL,
	[fastag_date] [date] NULL,
	[amount] [float] NOT NULL,
	[place] [int] NULL,
	[remark] [varchar](255) NULL,
	[status2app_elm] [int] NULL,
	[create_branch2branch] [int] NULL,
	[dept2dept] [int] NULL,
	[bus_acc2acc] [int] NULL,
	[fin_year2fin_year] [int] NULL,
	[create_date] [datetime] NULL,
	[create_user] [int] NULL,
	[modify_date] [datetime] NULL,
	[modify_user] [int] NULL,
	[trip2trip] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

--ALTER TABLE [dbo].[tbl_toll_tax_detail] ADD  DEFAULT (NEXT VALUE FOR [seq_toll_tax_detail]) FOR [row_id]
--GO

--ALTER TABLE [dbo].[tbl_toll_tax_detail] ADD  DEFAULT (getdate()) FOR [create_date]
--GO

--ALTER TABLE [dbo].[tbl_toll_tax_detail]  WITH CHECK ADD  CONSTRAINT [FK_tbl_toll_tax_detail_trip] FOREIGN KEY([trip2trip])
--REFERENCES [dbo].[tbl_trip] ([row_id])
--GO

--ALTER TABLE [dbo].[tbl_toll_tax_detail] CHECK CONSTRAINT [FK_tbl_toll_tax_detail_trip]
--GO


