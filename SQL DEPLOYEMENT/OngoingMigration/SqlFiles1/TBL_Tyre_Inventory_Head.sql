IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_Tyre_Inventory_Head'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE TBL_Tyre_Inventory_Head (
	[row_id] [int] NOT NULL,
	tyre_inv_number  VARCHAR( max),
    --tyre_id INT  NULL,                    
    --tyre_size VARCHAR(50)  NULL,             
    [status] INT NULL,
	warehouse_location INT NULL,
    vendor [int] NULL,
    invoice_no VARCHAR(max),
    invoice_date DATE NULL,
	invoice_amt [int]  NULL,
    payment_mode2app_elm INT NULL,
	cash_trans_no VARCHAR( max) NULL,
	cash_trans_date DATE NULL,
	manual_indent_no VARCHAR( max) NULL,	
    total_quantity INT,
    unit_cost FLOAT  NULL,
	amount FLOAT  NULL,
    discount FLOAT DEFAULT 0,
	taxable_Amount   FLOAT  NULL,
	[cgst] [float] NULL,
	[sgst] [float] NULL,
	[igst] [float] NULL,
	[ugst] [float] NULL,	
	net_Amount   FLOAT  NULL,
	rounding_amount FLOAT  NULL,
	grand_total   FLOAT  NULL,    	
    create_date DATETIME ,
	modify_date DATETIME ,
	create_user int,
	modify_user int,
	createdIP  VARCHAR(50),
	UpdatedIP VARCHAR(50),
	createdby_branch VARCHAR(50),
	updatedby_branch VARCHAR(50)
	
);

END
