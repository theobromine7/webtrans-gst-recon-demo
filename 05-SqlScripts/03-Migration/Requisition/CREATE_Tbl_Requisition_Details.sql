
CREATE TABLE Tbl_Requisition_Details
(
   [row_id] [int] NOT NULL,
	[req_det2jobcard_head] [int] NOT NULL,
	[req_det2req_head] [int] NOT NULL,
	[IsBillable] [bit] NOT NULL,
	[item_desc] [nvarchar](300) NULL,
	[req_det2partno] [nvarchar](100) NULL,
	[remarks] [nvarchar](500) NULL,
	[quantity] [float] NULL,
	[rate] [float] NULL,
	[amount] [float] NULL,
	[reqdet_status2app_list_elm] [bigint] NULL,
	[ImagePath] [nvarchar](500) NULL,
	[reqdetstock_status2app_list_elm] [bigint] NULL,
	[issue_quantity] [float] NULL,
	po_number NVARCHAR(50) NULL,
	po_status2app_list_elm BIGINT NULL
);
