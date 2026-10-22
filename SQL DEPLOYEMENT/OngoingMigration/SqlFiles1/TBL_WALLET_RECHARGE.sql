CREATE TABLE TBL_WALLET_RECHARGE (
    row_id INT PRIMARY KEY,
    agent2bus_cust INT,
	[transaction_id] [varchar](200) NULL,
    amount FLOAT,
    payment_mode2app_elm int, -- CASH, UPI, BANK
	[QR_string] [varchar](max) NULL,
    reference_no VARCHAR(100),
    status VARCHAR(20), -- PENDING, APPROVED
    created_by INT,
    created_on DATE NULL,
	UTR_NO VARCHAR(100) NULL,
	order_id VARCHAR(100) NULL,
	_f_row_id INT NULL,
	_f_obj_id INT NULL,
	xml_dataforPosting NVARCHAR(MAX) NULL,
	modified_date DATETIME NULL
)
