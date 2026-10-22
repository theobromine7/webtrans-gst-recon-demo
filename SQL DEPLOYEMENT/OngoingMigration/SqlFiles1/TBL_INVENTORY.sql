IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_INVENTORY' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_INVENTORY]
(
	row_id INT PRIMARY KEY,
	[quantity] FLOAT NULL,
	[amount] FLOAT NULL,
	[rate] FLOAT NULL,
	[cgst] FLOAT NULL,
	[sgst] FLOAT NULL,
	[igst] FLOAT NULL,
	[ugst] FLOAT NULL,
	[discount] FLOAT NULL,
	[stock_det2item_master] INT NULL,
	[stock_det2stock_head] INT NULL,
	[stock_det2unitapp_list] INT NULL,
	[tyre_no] VARCHAR(500) NULL,
	[tcs] FLOAT NULL,
	[cost_center2cost_centres] VARCHAR(500) NULL,
	[serial_no] INT NOT NULL,
	[poqty2pohead] INT NULL,
	[balancepoqty2pohead] INT NULL,
	[assigneeType] INT NULL,
	[assignee] INT NULL,
	[stock_det2purchase_master] INT NULL,
	[row_id2purchase_order_head] INT NULL,
	[inv2grndet] INT NULL,
	[inv2grnhead] INT NULL,
	[_f_obj_id] INT NULL,
	[_f_row_id] INT NULL,
	[_f_det_row_id] INT NULL,
	[_f_obj] VARCHAR(100) NULL,
	[branch2branch] INT NULL,
	[quantity_out] FLOAT NULL,
	[create_date] DATETIME2(7) NULL,
	[stock_status2app_list_elm] INT NULL
)

ALTER TABLE [dbo].[TBL_INVENTORY]
ADD DEFAULT ((0)) FOR [serial_no]

END