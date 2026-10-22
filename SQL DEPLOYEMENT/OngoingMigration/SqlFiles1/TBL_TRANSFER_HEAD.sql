IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRANSFER_HEAD'
)
BEGIN

CREATE TABLE [dbo].[TBL_TRANSFER_HEAD](
	[row_id] [int] NOT NULL,
	[transferno] [varchar](50) NULL,
	[transdate] [datetime2](7) NULL,
	[reason] [varchar](200) NULL,
	[vehicleno] [varchar](20) NULL,
	[remark] [varchar](200) NULL,
	[parkdatetime] [datetime2](7) NULL,
	[trans_from_1br2branch] [int] NULL,
	[trans_to_br2branch] [int] NULL,
	[trans_loader2contact] [int] NULL,
	[trans_vendors2bus_cust] [int] NULL,
	[resp_from_person2contact] [int] NULL,
	[resp_to_person2contact] [int] NULL,
	[trans_created2bus_acc] [int] NULL,
	[trans_created2bus_dept] [int] NULL,
	[trans_vehicle2vehicle] [int] NULL,
	[trans_vehicletype2vehicle_type] [int] NULL,
	[trans_veh_own2app_elm] [int] NULL,
	[trans_create2user] [int] NULL,
	[trans_gdn2branch] [int] NULL,
	[ConsolidateEwayBills] [varchar](500) NULL,
	[isFinal] [bit] NULL,
	[receive_date] [datetime2](7) NULL,
	[isReceived] [bit] NULL,
 CONSTRAINT [PK_tbl_transfer_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
)
END
GO