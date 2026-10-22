

CREATE TABLE [dbo].[TBL_Settlement_Head](
	[row_id] [int] NOT NULL,
	[settlement_no] [varchar](50) NULL,
	[create_dt] [datetime2](7) NULL,
	[financialyer2finyear] [int] NULL,
	[entry_date] [datetime2](7) NULL,
	[settlement_by] [int] NULL,
	[set_createdby2branch] [int] NULL,
	[set_createdfor2bus_acc] [int] NULL,
	[set_createdfor2bus_dept] [int] NULL,
	[set_createdby2user] [int] NULL,
	[remark] [varchar](150) NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[isFinal] [int] NULL,
	[payment_status2app_elm] [int] NULL,
	[bank2Ledger] [int] NULL,
	[transaction_id] [varchar](50) NULL,
	[transaction_date] [date] NULL,
	[set_for2bus_cust] [int] NULL,
	[set_for2ts_head] [int] NULL,
	[SaveThrAngularPage] [int] NULL,
	[set2godown] [int] NULL
)


