IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE t.name = 'Tbl_REQUISITION_HEAD'
     
)
CREATE TABLE Tbl_REQUISITION_HEAD
([row_id] [int] NOT NULL,
	[jobcard2head] [int] NOT NULL,
	[req_no] [nvarchar](100) NULL,
	[req2created_branch] [bigint] NULL,
	[req_status2app_list_elm] [bigint] NULL,
	[create_date] [datetime] NULL,
	[update_date] [datetime] NULL,
	[createdby_user] [int] NULL,
	[updatedby_user] [int] NULL,
	[createdIP] [nvarchar](50) NULL,
	[updatedIP] [nvarchar](50) NULL,
	[updatedby_branch] [int] NULL,
	[remarks] [nvarchar](500) NULL,
	[requisition_date] [datetime] NULL,
	[po_number] [nvarchar](50) NULL,
	[po_status2app_list_elm] [bigint] NULL,
	[vehicle2vehicle] [bigint] NULL,
	[requisition2jobcard] [int] NULL,
);