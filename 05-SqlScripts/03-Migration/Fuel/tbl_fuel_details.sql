
CREATE TABLE [dbo].[tbl_fuel_details](
	[row_id]                [int] NOT NULL,
	[fuel_id]                varchar(25)  NULL,
	[vehicle2vehicle]       [int] NULL,
	[fuel_date]             [datetime] NULL,
	[trip_id2trip_head]     [int] NULL,
	[lhs_id2lhs_head]       [int] NULL,
	[fuel_type2app_elm]     [int] NULL,
	[openodo_meter]             [int] NULL,
	[closedoldodo_meter]             [int] NULL,
	[vendor2bus_cust]       [int] NULL,
	[liter]                 [float] NULL,
	[rate]                  [float] NULL,
	[total_amount]          [float] NULL,
	[ref_no]          varchar(100) NULL,
	[payment_method2app_elm][int] NULL,
	[driver2driver]         [int] NULL,
	[status2app_elm]        [int] NULL,
	[create_branch2branch] int null,
	dept2dept int null,
	bus_acc2acc int null,
	fin_year2fin_year varchar(15)  null,
	create_date datetime2 null,
	create_user int null,
	modify_date datetime2 null,
	modify_user int null
	
 CONSTRAINT [PK_tbl_fuel_details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH 
(PAD_INDEX = OFF, 
STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] 
GO

