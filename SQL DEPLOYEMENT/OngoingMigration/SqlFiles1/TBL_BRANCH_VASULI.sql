

CREATE TABLE dbo.TBL_BRANCH_VASULI(
	[row_id] [int] NOT NULL,
	[vasuli_no] [varchar](100) NULL,
	[vasulidate] [datetime2](7) NULL,
	[vasulitime] [datetime2](7) NULL,
	[drivername] [varchar](100) NULL,
	[remarks] [varchar](max) NULL,
	[createdatetime] [datetime2](7) NULL,
	[branchvas_vehicle2vehicle] [int] NULL,
	[branchvas_from2branch] [int] NULL,
	[branchvas_create2user] [int] NULL,
	[branchvas_status2app_elm] [int] NULL,
	[branchvas_tobr2branch] [int] NULL,
	[branchvas_Eway_Bill_No] [varchar](100) NULL,
	[branchvas_Driver_Mob_No] [varchar](50) NULL,
	[branchvas_Veh_Arrived] [varchar](10) NULL,
	[branchvas_Veh_Not_Arrived] [varchar](10) NULL,
	[branchvas_Expc_Del_Date] [date] NULL,
	[delfrom2Area] [int] NULL,
	[delto2Area] [int] NULL,
	[ConsolidateEwayBills] [varchar](500) NULL,
	[vehicle_type] [varchar](50) NULL,
	[branchvas2driver_hd] [int] NULL,
	[partyagent2bus_cust] [int] NULL,
 CONSTRAINT [PK_tbl_branch_vasuli] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


