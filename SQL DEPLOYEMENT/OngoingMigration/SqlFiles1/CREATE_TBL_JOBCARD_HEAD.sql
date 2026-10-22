


IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE t.name = 'TBL_JOBCARD_HEAD'
     
)
CREATE TABLE [dbo].[TBL_JOBCARD_HEAD](
	[row_id] [int] NOT NULL,
	[job_no] [nvarchar](100) NULL,
	[vehicle2vehicle] [bigint] NOT NULL,
	[trailer_no] [nvarchar](50) NULL,
	[vehicle_model2app_elm] [bigint] NULL,
	[vehicle_type2app_elm] [bigint] NULL,
	[driver_to2driver_master] [bigint] NULL,
	[assigned_to2user] [int] NULL,
	[entry_datetime] [datetime] NULL,
	[estimated_datetime] [datetime] NULL,
	[out_datetime] [datetime] NULL,
	[invoice_date] [datetime] NULL,
	[payment_mode2app_elm] [bigint] NULL,
	[paid_date] [datetime] NULL,
	[transactionid] [nvarchar](100) NULL,
	[created_br2branch] [bigint] NULL,
	[odometer] [int] NULL,
	[workorderid2WorkOrder_Head] [int] NULL,
	[initial_notes] [nvarchar](max) NULL,
	[service_job_type] [bigint] NULL,
	[labour_charges] [decimal](18, 2) NULL,
	[parts_charges] [decimal](18, 2) NULL,
	[total_charges] [decimal](18, 2) NULL,
	[currency] [nvarchar](10) NULL,
	[is_approved] [bit] NULL,
	[approved_by2user] [bigint] NULL,
	[approved_date] [datetime] NULL,
	[created_for2account] [bigint] NULL,
	[created2bus_dept] [bigint] NULL,
	[createdIp] [nvarchar](100) NULL,
	[created_by2user] [int] NULL,
	[created_date] [datetime] NULL,
	[updated_by2user] [int] NULL,
	[updated_date] [datetime] NULL,
	[jobcard_cust2bc_cust] [bigint] NULL,
	[remarks] [nvarchar](max) NULL,
	[vender_to2vender_master] [bigint] NULL,
	[parkslot_to2app_elm] [bigint] NULL,
	[clocktime] [datetime] NULL,
	[pausetime] [DATETIME2] NULL,
	[resumetime] [DATETIME2] NULL,
	[ops_status2app_elm] [int] NULL,
	[is_waiting_for_part] [bit] NULL,
	[waiting_for_part_datetime] [datetime] NULL,
	[start_datetime] [datetime] NULL
	)
GO










