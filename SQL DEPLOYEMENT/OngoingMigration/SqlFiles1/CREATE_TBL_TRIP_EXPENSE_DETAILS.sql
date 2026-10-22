
CREATE TABLE [dbo].[TBL_TRIP_EXPENSE_DETAILS](
	[row_id] [int] NOT NULL,
	[vehicle2vehicle_master] [int] NULL,
	[lhs_id2lhs_head] [int] NULL,
	[trip_id2trip_head] [int] NULL,
	[charge2charge_head] [int] NULL,
	[description] [varchar](500) NULL,
	[amount] [float] NULL,
	[payment_mode2app_elm] [int] NULL,
	[transaction_date] [date] NULL,
	[transaction_id] [varchar](100) NULL,
	[approval_status2app_elm] [int] NULL,
	[status2app_elm] [int] NULL,
	[remark] [varchar](500) NULL,
	[create_branch2branch] [int] NULL,
	[dept2dept] [int] NULL,
	[bus_acc2acc] [int] NULL,
	[fin_year2fin_year] [int] NULL,
	[create_date] [datetime] NULL,
	[create_user] [int] NULL,
	[modify_date] [datetime] NULL,
	[modify_user] [int] NULL,
	[createdIp] [varchar](100) NULL,
	[updatedIp] [varchar](100) NULL,
	[expense_id] [varchar](20) NULL,
	[IsExcluded] [bit] NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


